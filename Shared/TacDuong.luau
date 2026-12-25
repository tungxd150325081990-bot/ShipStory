--!strict
-- TacDuong (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server — bước 4.2 (#125)
-- Mức tắc của từng đoạn đường ("TÍNH NĂNG TẮC ĐƯỜNG.md"): 0 Thông thoáng · 1 Đông 35 km/h · 2 Tắc 15 km/h · 3 Tắc cứng 6 km/h
-- (tốc độ × hệ số lách của mẫu xe: xe đạp 1,2 … xe ga 1,0).
-- Mức tắc = lớn nhất của:
--   • NỀN theo giờ (mọi máy tự tính giống nhau từ đồng hồ chung): cao điểm 10–13 và 17–20 giờ đường lớn / phố lớn / phố nhỏ
--     "Đông", đường lớn thêm 07–09 giờ; ngõ KHÔNG BAO GIỜ tắc theo giờ (luôn có đường tránh);
--   • "ĐÁM TẮC" do server quyết định (ServerModules/GiaoThong): tắc lan ngược từ 1 ĐIỂM NGHẼN (ngã tư có đèn lúc cao điểm,
--     xe tải đỗ bốc hàng, cổng trường lúc tan học). Server gửi xuống bằng Attribute workspace.TacDuong (chỉ đổi khi tắc đổi).
--   • Trời mưa: +1 mức (đám tắc tối đa lên "Tắc"; đoạn "Tắc cứng" giữ nguyên ~15 m sát điểm nghẽn).
-- Client dùng để: giới hạn tốc độ xe, vẽ màu tắc lên bản đồ, đặt xe NPC. Server dùng để: thời gian cho phép của đơn,
-- chỉ đường tránh tắc (TimDuong.HeSoCanh), kiểm tra người chạy quá nhanh trong đoạn tắc (GiamSat).

local Shared = script.Parent
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any
local TimDuong = require(Shared:WaitForChild("TimDuong") :: ModuleScript) :: any

local TacDuong = {}

TacDuong.TOC = { [1] = 35, [2] = 15, [3] = 6 } -- km/h (xe hệ số lách 1,0)
TacDuong.TEN = { [0] = "Thông thoáng", [1] = "Đông", [2] = "Tắc", [3] = "Tắc cứng", [4] = "Cấm đường" }
TacDuong.MAU = {
	[1] = Color3.fromRGB(255, 196, 40),
	[2] = Color3.fromRGB(232, 64, 52),
	[3] = Color3.fromRGB(140, 40, 30),
	[4] = Color3.fromRGB(55, 55, 70), -- đoạn bị chặn hẳn (đào đường, cây đổ)
}
-- nguyên nhân tắc: 4.2 (cao điểm, xe tải, tan trường) + 4.3 sự cố giao thông (#126). Emoji chỉ dùng tới Emoji 12 (#104).
TacDuong.TEN_NGHEN = {
	CaoDiem = "Giờ cao điểm", XeTai = "Xe tải đỗ bốc hàng", TanTruong = "Tan trường",
	OtoChetMay = "Ô tô chết máy", BaGac = "Ba gác đổ hàng", ThungLop = "Thủng lốp / tuột xích", DaoDuong = "Đào đường · cấm đi", Ngap = "Đường ngập",
	CayDo = "Cây đổ · cấm đi", ChoHop = "Chợ họp",
}
TacDuong.ICON_NGHEN = { CaoDiem = "🚦", XeTai = "🚚", TanTruong = "🏫", OtoChetMay = "🚗", BaGac = "🛺", ThungLop = "🔧", DaoDuong = "🚧", Ngap = "🌊", CayDo = "🌳", ChoHop = "🧺" }
TacDuong.CHAN = 9 -- mã mức của đám "chặn hẳn" (không phải mức tắc: xe không đi qua được)

export type DamTac = { doan: number, h: number, s0: number, s1: number, m: number } -- h: 1 chiều a→b, -1 chiều b→a, 0 cả 2
export type DiemNghen = { x: number, z: number, loai: string, ten: string }

-- ===================== NỀN THEO GIỜ =====================
function TacDuong.MucNen(loai: number, gio: number, mua: boolean): number
	if loai >= 4 then
		return 0
	end
	local m = 0
	if (gio >= 10 and gio < 13) or (gio >= 17 and gio < 20) then
		m = 1
	elseif loai == 1 and gio >= 7 and gio < 9 then
		m = 1
	end
	if mua then
		-- mưa: đường lớn / phố lớn tăng 1 mức (tối đa Tắc), phố nhỏ chỉ lên Đông (giới hạn 30 km/h nên gần như không đổi)
		m = if loai <= 2 then math.min(m + 1, 2) else math.max(m, 1)
	end
	return m
end

-- ===================== ĐÁM TẮC (server gửi) =====================
local damTheoDoan: { [number]: { DamTac } } = {}
local chanDoan: { [number]: boolean } = {} -- đoạn bị chặn hẳn (4.3)
local diemNghen: { DiemNghen } = {}
local phienBan = 0 -- tăng mỗi khi dữ liệu tắc đổi (bản đồ vẽ lại, chỉ đường tính lại)
local chuoiCu = ""

local function nap(chuoi: string)
	if chuoi == chuoiCu then
		return
	end
	chuoiCu = chuoi
	table.clear(damTheoDoan)
	table.clear(chanDoan)
	table.clear(diemNghen)
	local phanDam, phanNghen = string.match(chuoi, "^(.-)|(.*)$")
	for ban in string.gmatch(phanDam or chuoi, "[^;]+") do
		local d, h, s0, s1, m = string.match(ban, "^(%d+),(-?%d+),([%d%.]+),([%d%.]+),(%d)$")
		if d then
			local dt: DamTac = { doan = tonumber(d) :: number, h = tonumber(h) :: number, s0 = tonumber(s0) :: number, s1 = tonumber(s1) :: number, m = tonumber(m) :: number }
			if dt.m == TacDuong.CHAN then
				chanDoan[dt.doan] = true
			else
				damTheoDoan[dt.doan] = damTheoDoan[dt.doan] or {}
				table.insert(damTheoDoan[dt.doan], dt)
			end
		end
	end
	for ban in string.gmatch(phanNghen or "", "[^;]+") do
		local x, z, loai, ten = string.match(ban, "^(-?[%d%.]+),(-?[%d%.]+),(%a+),(.*)$")
		if x then
			table.insert(diemNghen, { x = tonumber(x) :: number, z = tonumber(z) :: number, loai = loai :: string, ten = ten :: string })
		end
	end
	phienBan += 1
end

-- server: ghi dữ liệu tắc mới (client nhận qua Attribute)
function TacDuong._Dat(dam: { DamTac }, nghen: { DiemNghen })
	local a = {}
	for _, d in dam do
		table.insert(a, string.format("%d,%d,%.0f,%.0f,%d", d.doan, d.h, d.s0, d.s1, d.m))
	end
	local b = {}
	for _, n in nghen do
		table.insert(b, string.format("%.0f,%.0f,%s,%s", n.x, n.z, n.loai, (string.gsub(n.ten, "[;|]", " "))))
	end
	local chuoi = table.concat(a, ";") .. "|" .. table.concat(b, ";")
	if chuoi ~= chuoiCu then
		workspace:SetAttribute("TacDuong", chuoi)
		nap(chuoi)
	end
end

local function docAttribute()
	local v = workspace:GetAttribute("TacDuong")
	nap(if typeof(v) == "string" then v else "")
end
docAttribute()
workspace:GetAttributeChangedSignal("TacDuong"):Connect(docAttribute)

function TacDuong.PhienBan(): number
	return phienBan
end

-- đoạn đang bị chặn hẳn (đào đường / cây đổ): chỉ đường tránh, xe NPC không vào
function TacDuong.BiChan(doan: number): boolean
	return chanDoan[doan] == true
end

function TacDuong.DiemNghen(): { DiemNghen }
	return diemNghen
end

-- 5.8 (#157): các đám tắc hiện có (ServerModules/HangRongTac chọn chỗ cho người bán nước)
function TacDuong.DanhSachDam(): { DamTac }
	local ds: { DamTac } = {}
	for _, nhom in damTheoDoan do
		for _, d in nhom do
			table.insert(ds, d)
		end
	end
	return ds
end

-- mức tắc tại quãng s của đoạn `doan`, đi theo chiều a→b (xuoi) hay ngược lại
function TacDuong.Muc(doan: number, s: number, xuoi: boolean, gio: number?, mua: boolean?): number
	local d = BanDo.doan[doan]
	if not d then
		return 0
	end
	local g = gio or DongHo.Gio()
	local coMua = if mua == nil then DongHo.DangMua() else mua
	local m = TacDuong.MucNen(d[4] or 3, g, coMua)
	local h = if xuoi then 1 else -1
	for _, dt in damTheoDoan[doan] or {} do
		if (dt.h == 0 or dt.h == h) and s >= dt.s0 and s <= dt.s1 then
			local mm = dt.m
			if coMua and mm < 3 then
				mm = math.min(mm + 1, 2)
			end
			m = math.max(m, mm)
		end
	end
	return m
end

-- trần tốc độ (km/h) do tắc, hoặc nil nếu thông thoáng
function TacDuong.TranKmh(muc: number, lach: number?): number?
	if muc <= 0 then
		return nil
	end
	return (TacDuong.TOC[muc] or 35) * (lach or 1)
end

-- ===================== TÌM ĐOẠN ĐƯỜNG GẦN NHẤT (lưới ô 80 studs) =====================
local O = 80
local luoi: { [number]: { { doan: number, k: number } } } = {}
do
	for i, ds in TimDuong.DiemDoan do
		for k = 1, #ds - 1 do
			local a, b = ds[k], ds[k + 1]
			for ox = math.floor(math.min(a.X, b.X) / O), math.floor(math.max(a.X, b.X) / O) do
				for oz = math.floor(math.min(a.Y, b.Y) / O), math.floor(math.max(a.Y, b.Y) / O) do
					local khoa = ox * 100000 + oz
					luoi[khoa] = luoi[khoa] or {}
					table.insert(luoi[khoa], { doan = i, k = k })
				end
			end
		end
	end
end

-- (đoạn, quãng s từ đầu a, đi xuôi a→b?, khoảng cách tới tim đường) — nhìn = hướng xe (để biết đi chiều nào)
function TacDuong.ViTri(p: Vector3, nhin: Vector3?): (number?, number, boolean, number)
	local ox, oz = math.floor(p.X / O), math.floor(p.Z / O)
	local q = Vector2.new(p.X, p.Z)
	local tot, totS, totK, totHuong = nil :: number?, 0, math.huge, Vector2.new(1, 0)
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, m in luoi[(ox + dx) * 100000 + (oz + dz)] or {} do
				local ds, tl = TimDuong.DiemDoan[m.doan], TimDuong.TichLuyDoan[m.doan]
				local a, b = ds[m.k], ds[m.k + 1]
				local ab = b - a
				local L2 = ab:Dot(ab)
				local t = if L2 > 0 then math.clamp((q - a):Dot(ab) / L2, 0, 1) else 0
				local kc = (q - (a + ab * t)).Magnitude
				if kc < totK then
					totK, tot, totS = kc, m.doan, tl[m.k] + math.sqrt(L2) * t
					totHuong = if L2 > 0 then ab / math.sqrt(L2) else totHuong
				end
			end
		end
	end
	local xuoi = true
	if nhin then
		xuoi = Vector2.new(nhin.X, nhin.Z):Dot(totHuong) >= 0
	end
	return tot, totS, xuoi, totK
end

-- mức tắc ngay tại vị trí p theo hướng nhìn (0 nếu xa đường > 40 studs)
function TacDuong.MucTai(p: Vector3, nhin: Vector3?): number
	local doan, s, xuoi, kc = TacDuong.ViTri(p, nhin)
	if not doan or kc > 40 then
		return 0
	end
	return TacDuong.Muc(doan, s, xuoi)
end

-- ===================== CHỈ ĐƯỜNG TRÁNH TẮC =====================
-- Hệ số thời gian của cả đoạn theo 1 chiều (≥ 1): TimDuong nhân vào chi phí cạnh → tự chọn đường tránh.
-- Tính lại khi dữ liệu tắc / giờ (nền) / mưa đổi, nhớ trong bảng.
local boNho: { [number]: number } = {}
local khoaBoNho = ""
-- Sửa 11/12 (soát lại): choQuaChan = false (lượt tìm đầu của TimDuong) → đoạn bị CHẶN trả math.huge = không đi được;
-- chỉ khi không còn tuyến nào khác TimDuong mới tìm lại với choQuaChan = true (đoạn chặn tính ×60 như cũ).
local function heSoDoan(doan: number, xuoi: boolean, choQuaChan: boolean?): number
	local g = DongHo.Gio()
	local mua = DongHo.DangMua()
	local khoa = phienBan .. "|" .. math.floor(g) .. "|" .. tostring(mua)
	if khoa ~= khoaBoNho then
		khoaBoNho = khoa
		table.clear(boNho)
	end
	if chanDoan[doan] then
		-- bị chặn: không đi qua (Sửa 11/12: trước chỉ ×60 nên xe tuần tra / chỉ đường vẫn xuyên rào chắn);
		-- lượt tìm lại khi không còn đường nào khác thì coi như rất chậm (vd nhà ở ngay đoạn đó)
		return if choQuaChan then 60 else math.huge
	end
	local ma = doan * 2 + (if xuoi then 1 else 0)
	local co = boNho[ma]
	if co then
		return co
	end
	local d = BanDo.doan[doan]
	local L = TimDuong.TichLuyDoan[doan][#TimDuong.TichLuyDoan[doan]]
	local vGoc = TimDuong.TocDoDoan(doan)
	local function vMuc(m: number): number
		if m <= 0 then
			return vGoc
		end
		return math.min(vGoc, DonVi.KmhSangStudsGiay(TacDuong.TOC[m]) * 0.9)
	end
	-- chia đoạn thành các mốc theo đám tắc
	local moc = { 0, L }
	for _, dt in damTheoDoan[doan] or {} do
		table.insert(moc, math.clamp(dt.s0, 0, L))
		table.insert(moc, math.clamp(dt.s1, 0, L))
	end
	table.sort(moc)
	local giay = 0
	for i = 1, #moc - 1 do
		local a, b = moc[i], moc[i + 1]
		if b - a > 0.5 then
			giay += (b - a) / vMuc(TacDuong.Muc(doan, (a + b) / 2, xuoi, g, mua))
		end
	end
	local hs = if L > 0 then math.max(1, giay / (L / vGoc)) else 1
	if d == nil then
		hs = 1
	end
	boNho[ma] = hs
	return hs
end
TimDuong.HeSoCanh = heSoDoan

-- ===================== VẼ BẢN ĐỒ =====================
-- các đoạn thẳng cần tô màu tắc: { x1, z1, x2, z2, muc } (gộp cả 2 chiều, lấy mức cao hơn).
-- Chỉ tô chỗ có ĐÁM TẮC (lan từ điểm nghẽn) hoặc chỗ nền đã lên "Tắc" (mưa giờ cao điểm); "Đông" chung cả phố giờ
-- cao điểm thì không tô (phố nào cũng vậy, tô hết chỉ làm rối bản đồ và nặng máy).
local veCache: { { number } } = {}
local khoaVe = ""
function TacDuong.DoanVe(): { { number } }
	local g = DongHo.Gio()
	local mua = DongHo.DangMua()
	local khoa = phienBan .. "|" .. math.floor(g * 2) .. "|" .. tostring(mua)
	if khoa == khoaVe then
		return veCache
	end
	khoaVe = khoa
	table.clear(veCache)
	for i, ds in TimDuong.DiemDoan do
		local loai = BanDo.doan[i][4] or 3
		if chanDoan[i] then
			for k = 1, #ds - 1 do
				table.insert(veCache, { ds[k].X, ds[k].Y, ds[k + 1].X, ds[k + 1].Y, 4 })
			end
			continue
		end
		local coDam = damTheoDoan[i] ~= nil
		if loai >= 4 and not coDam then
			continue
		end
		local nen = TacDuong.MucNen(loai, g, mua)
		if nen < 2 and not coDam then
			continue
		end
		local tl = TimDuong.TichLuyDoan[i]
		-- đoạn có đám tắc: chia nét theo bước ~25 studs để tô đúng phần tắc; còn lại tô nguyên nét
		for k = 1, #ds - 1 do
			local a, b = ds[k], ds[k + 1]
			local L = tl[k + 1] - tl[k]
			local n = if coDam then math.max(1, math.ceil(L / 25)) else 1
			for j = 0, n - 1 do
				local t0, t1 = j / n, (j + 1) / n
				local sMid = tl[k] + L * (t0 + t1) / 2
				local m = math.max(TacDuong.Muc(i, sMid, true, g, mua), TacDuong.Muc(i, sMid, false, g, mua))
				if m >= 2 or (m == 1 and coDam) then
					local p0, p1 = a:Lerp(b, t0), a:Lerp(b, t1)
					table.insert(veCache, { p0.X, p0.Y, p1.X, p1.Y, m })
				end
			end
		end
	end
	return veCache
end

return TacDuong
