--!strict
-- GiaoThong (ModuleScript, ServerStorage/ServerModules) — chỉ server — bước 4.2 (#125)
-- Server quyết định "ĐÁM TẮC" (Shared/TacDuong): mỗi đám tắc có 1 ĐIỂM NGHẼN nhìn thấy được, tắc lan ngược từ đó:
--   sát điểm nghẽn ≤ 54 studs (~15 m) "Tắc cứng" (chỉ cao điểm tối), tới ~60% chiều dài "Tắc", xa hơn "Đông".
--   1) Giờ cao điểm (trưa 10–13: 3 ngã tư, tối 17–20: 5 ngã tư có đèn trên đường lớn / phố lớn). Hàng xe dài dần khi
--      vào cao điểm rồi ngắn dần khi hết giờ. Mỗi ngày game chọn ngẫu nhiên ngã tư khác (mọi người cùng thấy).
--   2) Xe tải nhỏ đỗ bốc hàng (08–16 giờ, 2 chỗ trên phố nhỏ phố cổ, đổi chỗ mỗi ~2,7 giờ game): xe tải chắn 1 làn,
--      người khuân thùng; tắc phía sau xe tải, chiều ngược lại hơi đông.
--   3) Tan trường (10:45–11:30, 16:45–17:30, 8 trường): phụ huynh đỗ xe chờ đón trước cổng.
-- 4.3 (#126): thêm 6 sự cố giao thông (xem mục "SỰ CỐ GIAO THÔNG" bên dưới).
-- Vật gây tắc (xe tải, phụ huynh) server dựng, mọi người thấy cùng chỗ; xe máy NPC trong dòng tắc thì mỗi máy tự vẽ
-- (Client/GiaoThong) để nhẹ mạng. Mưa +1 mức do Shared/TacDuong tự tính.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local DiemKhu1 = require(Shared:WaitForChild("DiemKhu1") :: ModuleScript) :: any
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any
local TimDuong = require(Shared:WaitForChild("TimDuong") :: ModuleScript) :: any
local TacDuong = require(Shared:WaitForChild("TacDuong") :: ModuleScript) :: any

local GiaoThong = {}

-- ===================== CẤU HÌNH (cân lại ở 6.7) =====================
local CHU_KY = 5 -- giây giữa 2 lần tính lại
local TAC_CUNG = 54 -- studs ≈ 15 m sát điểm nghẽn
local CAO_DIEM = {
	{ tu = 10, den = 13, so = 3, dai = 220, tacCung = false, ma = 1 }, -- trưa: hàng tắc tối đa ~62 m
	{ tu = 17, den = 20, so = 5, dai = 340, tacCung = true, ma = 2 }, -- tối: ~95 m, có tắc cứng
}
local XE_TAI = { tu = 8, den = 16, so = 2, sau = 110, gan = 45 } -- studs: tắc sau xe tải
local TAN_TRUONG = { { 10.75, 11.5 }, { 16.75, 17.5 } }

local thuMuc: Folder? = nil -- Workspace/SuCoGiaoThong: vật gây tắc
local vatDangCo: { [string]: Instance } = {}

local function ngayGame(): number
	return math.floor((workspace:GetServerTimeNow() * (24 / (DongHo.PHUT_THUC_MOI_NGAY * 60)) + DongHo.LECH_GIO) / 24)
end

local function doDai(doan: number): number
	local tl = TimDuong.TichLuyDoan[doan]
	return tl[#tl]
end

-- điểm + hướng trên đoạn tại quãng s
local function diemTai(doan: number, s: number): (Vector2, Vector2)
	local ds, tl = TimDuong.DiemDoan[doan], TimDuong.TichLuyDoan[doan]
	for k = 1, #ds - 1 do
		if s <= tl[k + 1] or k == #ds - 1 then
			local L = tl[k + 1] - tl[k]
			local h = if L > 0 then (ds[k + 1] - ds[k]) / L else Vector2.new(1, 0)
			return ds[k] + h * math.clamp(s - tl[k], 0, L), h
		end
	end
	return ds[1], Vector2.new(1, 0)
end

-- ===================== DỮ LIỆU ĐƯỜNG =====================
local doanCuaNut: { [number]: { number } } = {}
for i, d in BanDo.doan do
	for _, n in { d[1], d[2] } do
		doanCuaNut[n] = doanCuaNut[n] or {}
		table.insert(doanCuaNut[n], i)
	end
end

-- tên ngã tư: 2 tên phố khác nhau gặp ở nút
local function tenNgaTu(n: number): string
	local ten: { string } = {}
	for _, i in doanCuaNut[n] or {} do
		local t = BanDo.ten[BanDo.doan[i][3]]
		if t and t ~= "" and not table.find(ten, t) then
			table.insert(ten, t)
		end
	end
	if #ten >= 2 then
		return "ngã tư " .. ten[1] .. " – " .. ten[2]
	end
	return if ten[1] then ("phố " .. ten[1]) else "ngã tư"
end

-- ngã tư có đèn trên đường lớn / phố lớn (đọc từ cột đèn tín hiệu có Attribute Nut)
local nutDen: { number } = {}
local function napNutDen()
	table.clear(nutDen)
	local khu = workspace:FindFirstChild("Khu1")
	local f = khu and khu:FindFirstChild("DenTinHieu")
	if not f then
		return
	end
	local co: { [number]: boolean } = {}
	for _, cot in f:GetChildren() do
		local n = cot:GetAttribute("Nut")
		if typeof(n) == "number" and not co[n] then
			local lon = false
			for _, i in doanCuaNut[n] or {} do
				lon = lon or (BanDo.doan[i][4] or 3) <= 2
			end
			if lon then
				co[n] = true
				table.insert(nutDen, n)
			end
		end
	end
	table.sort(nutDen)
end

-- ===================== LAN TẮC NGƯỢC TỪ ĐIỂM NGHẼN =====================
-- dải mức theo khoảng cách x tới điểm nghẽn (studs) trên tổng chiều dài `tong`
local function mucTheoX(x: number, tong: number, coTacCung: boolean): number
	if coTacCung and x < TAC_CUNG then
		return 3
	elseif x < tong * 0.6 then
		return 2
	end
	return 1
end

-- thêm các đám tắc cho xe đi VÀO nút n theo đoạn `doan`, đi ngược ra xa tối đa `conLai` studs (đã đi `daDi`)
local function lanVao(ds: { any }, n: number, doan: number, conLai: number, daDi: number, tong: number, coTacCung: boolean, sau: number)
	local d = BanDo.doan[doan]
	local L = doDai(doan)
	local h: number
	if d[2] == n then
		if d[5] == -1 then
			return -- 1 chiều không đi vào nút này
		end
		h = 1
	elseif d[1] == n then
		if d[5] == 1 then
			return
		end
		h = -1
	else
		return
	end
	local dai = math.min(L, conLai)
	-- chia theo các dải mức: x ∈ [daDi, daDi + dai]
	local moc = { daDi, daDi + dai }
	for _, x in { TAC_CUNG, tong * 0.6 } do
		if x > daDi and x < daDi + dai then
			table.insert(moc, x)
		end
	end
	table.sort(moc)
	for i = 1, #moc - 1 do
		local x0, x1 = moc[i], moc[i + 1]
		local m = mucTheoX((x0 + x1) / 2, tong, coTacCung)
		-- quãng s trên đoạn: đi vào nút ở cuối b (h=1) thì s = L − (x − daDi); ở đầu a (h=-1) thì s = x − daDi
		local s0, s1
		if h == 1 then
			s0, s1 = L - (x1 - daDi), L - (x0 - daDi)
		else
			s0, s1 = x0 - daDi, x1 - daDi
		end
		table.insert(ds, { doan = doan, h = h, s0 = math.max(0, s0), s1 = math.min(L, s1), m = m })
	end
	-- còn dài hơn đoạn: lan tiếp sang đoạn trước (cùng tên phố) đi vào nút bên kia
	if conLai > L + 1 and sau < 4 then
		local nutKia = if h == 1 then d[1] else d[2]
		for _, j in doanCuaNut[nutKia] or {} do
			local dj = BanDo.doan[j]
			if j ~= doan and dj[3] == d[3] and (dj[4] or 3) <= 3 then
				lanVao(ds, nutKia, j, conLai - L, daDi + L, tong, coTacCung, sau + 1)
				break
			end
		end
	end
end

-- 0..1: hàng tắc dài dần trong 35% đầu khung giờ, ngắn dần ở 25% cuối
local function doDam(gio: number, tu: number, den: number): number
	if gio < tu or gio >= den then
		return 0
	end
	local t = (gio - tu) / (den - tu)
	return math.clamp(t / 0.35, 0, 1) * math.clamp((1 - t) / 0.25, 0, 1)
end

-- ===================== VẬT GÂY TẮC (server dựng, mọi người cùng thấy) =====================
local thamSoDat = RaycastParams.new()
thamSoDat.FilterType = Enum.RaycastFilterType.Include

local function matDat(x: number, z: number): number
	local khu = workspace:FindFirstChild("Khu1")
	if khu then
		local ds: { Instance } = {}
		for _, ten in { "Duong", "ViaHe", "BoVia", "NenLot" } do
			local f = khu:FindFirstChild(ten)
			if f then
				table.insert(ds, f)
			end
		end
		thamSoDat.FilterDescendantsInstances = ds
	end
	local kq = workspace:Raycast(Vector3.new(x, 80, z), Vector3.new(0, -120, 0), thamSoDat)
	return if kq then kq.Position.Y else 4
end

local function khoi(m: Model, ten: string, kt: Vector3, cf: CFrame, mau: Color3, vaCham: boolean?, hinh: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = kt
	p.CFrame = cf
	p.Color = mau
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = vaCham == true
	p.CanTouch = false
	p.CastShadow = false
	if hinh then
		p.Shape = hinh
	end
	p.Parent = m
	return p
end

-- người khối thô (thân + đầu), không đồng phục / logo
local function nguoi(m: Model, goc: CFrame, mauAo: Color3)
	khoi(m, "Than", Vector3.new(1.6, 2.6, 0.9), goc * CFrame.new(0, 1.3, 0), mauAo)
	khoi(m, "Dau", Vector3.new(1.0, 1.0, 1.0), goc * CFrame.new(0, 3.1, 0), Color3.fromRGB(234, 196, 160))
end

-- xe máy đỗ khối thô (cho phụ huynh chờ đón)
local function xeMayDo(m: Model, goc: CFrame, mau: Color3)
	khoi(m, "XeThan", Vector3.new(1.0, 1.2, 4.2), goc * CFrame.new(0, 1.4, 0), mau)
	khoi(m, "XeBanh", Vector3.new(0.4, 1.6, 1.6), goc * CFrame.new(0, 0.8, -1.7), Color3.fromRGB(30, 30, 32), false, Enum.PartType.Cylinder)
	khoi(m, "XeBanh", Vector3.new(0.4, 1.6, 1.6), goc * CFrame.new(0, 0.8, 1.7), Color3.fromRGB(30, 30, 32), false, Enum.PartType.Cylinder)
end

local function dungXeTai(doan: number, s: number, h: number): Model
	local d = BanDo.doan[doan]
	local p, huong = diemTai(doan, s)
	local di = huong * h -- hướng xe tải quay đầu (cùng chiều làn)
	local phai = Vector2.new(-di.Y, di.X)
	local tam = p + phai * math.max(1, (d[7] or 20) / 2 - 3.6)
	local y = matDat(tam.X, tam.Y)
	local goc = CFrame.lookAt(Vector3.new(tam.X, y, tam.Y), Vector3.new(tam.X + di.X, y, tam.Y + di.Y))
	local m = Instance.new("Model")
	m.Name = "XeTaiBocHang"
	-- thùng hàng phía sau + cabin phía trước (đầu xe hướng −Z của goc)
	khoi(m, "Thung", Vector3.new(5.6, 6.0, 11), goc * CFrame.new(0, 4.2, 2.2), Color3.fromRGB(70, 120, 90), true)
	khoi(m, "Cabin", Vector3.new(5.4, 5.0, 4.2), goc * CFrame.new(0, 3.7, -5.6), Color3.fromRGB(225, 225, 220), true)
	khoi(m, "KinhLai", Vector3.new(4.6, 1.8, 0.1), goc * CFrame.new(0, 4.6, -7.75), Color3.fromRGB(60, 80, 100))
	for _, z in { -5.2, 4.8 } do
		for _, x in { -2.6, 2.6 } do
			khoi(m, "Banh", Vector3.new(0.8, 2.4, 2.4), goc * CFrame.new(x, 1.2, z), Color3.fromRGB(28, 28, 30), false, Enum.PartType.Cylinder)
		end
	end
	-- người khuân thùng đứng sau xe + 2 thùng đặt trên vỉa hè
	local sauXe = goc * CFrame.new(1.6, 0, 9.4) * CFrame.Angles(0, math.rad(90), 0)
	nguoi(m, sauXe, Color3.fromRGB(70, 90, 140))
	khoi(m, "ThungKhuan", Vector3.new(1.6, 1.2, 1.2), sauXe * CFrame.new(0, 2.2, -0.9), Color3.fromRGB(180, 140, 90))
	for i = 0, 1 do
		local tt = goc * CFrame.new(4.2 + i * 0.2, 0.6 + i * 1.2, 7 + i * 0.1)
		khoi(m, "ThungHang", Vector3.new(1.5, 1.2, 1.5), tt, Color3.fromRGB(190, 150, 95))
	end
	m.PrimaryPart = m:FindFirstChild("Cabin") :: BasePart
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	return m
end

local function dungPhuHuynh(doan: number, s: number): Model
	local d = BanDo.doan[doan]
	local m = Instance.new("Model")
	m.Name = "PhuHuynhCho"
	local mauXe = { Color3.fromRGB(200, 60, 50), Color3.fromRGB(40, 80, 160), Color3.fromRGB(230, 230, 225), Color3.fromRGB(40, 40, 45) }
	local mauAo = { Color3.fromRGB(230, 170, 60), Color3.fromRGB(120, 160, 200), Color3.fromRGB(170, 90, 130), Color3.fromRGB(90, 140, 90) }
	for i = 1, 4 do
		local ben = if i % 2 == 0 then 1 else -1
		local p, huong = diemTai(doan, math.clamp(s + (i - 2.5) * 5, 0, doDai(doan)))
		local phai = Vector2.new(-huong.Y, huong.X) * ben
		local q = p + phai * math.max(1, (d[7] or 20) / 2 - 1.6)
		local y = matDat(q.X, q.Y)
		local goc = CFrame.lookAt(Vector3.new(q.X, y, q.Y), Vector3.new(q.X + huong.X * ben, y, q.Y + huong.Y * ben))
		xeMayDo(m, goc, mauXe[i])
		nguoi(m, goc * CFrame.new(1.4, 0, 0.6), mauAo[i])
	end
	m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart")
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	return m
end

-- giữ đúng tập vật gây tắc đang cần
local function dongBoVat(can: { [string]: () -> Model })
	for khoa, inst in vatDangCo do
		if not can[khoa] then
			inst:Destroy()
			vatDangCo[khoa] = nil
		end
	end
	for khoa, dung in can do
		if not vatDangCo[khoa] then
			local ok, m = pcall(dung)
			if ok and m then
				m.Name = khoa
				m.Parent = thuMuc
				vatDangCo[khoa] = m
			else
				warn("[GiaoThong] không dựng được " .. khoa .. ": " .. tostring(m))
			end
		end
	end
end

-- ===================== TÍNH ĐÁM TẮC =====================
local truongHoc: { { x: number, z: number, ten: string } } = {}
for _, d in DiemKhu1.diem do
	if d[2] == "Nơi giao – trường học" then
		table.insert(truongHoc, { x = d[6], z = d[7], ten = d[3] })
	end
end

local phoNho: { number } = {} -- ứng viên xe tải: phố nhỏ dài ≥ 140 studs
for i, d in BanDo.doan do
	if (d[4] or 3) == 3 and doDai(i) >= 140 then
		table.insert(phoNho, i)
	end
end

-- ===================== 4.3 SỰ CỐ GIAO THÔNG (#126) =====================
-- 6 sự cố, server quyết định, mọi người thấy cùng chỗ:
--   🚗 Ô tô chết máy giữa làn (4–6 phút) / 🛺 Ba gác đổ hàng (3–5 phút): chắn làn, Tắc ~35 / 28 m phía sau, Đông xa hơn;
--   🔧 Thủng lốp – tuột xích (2–4 phút): xe dắt vào lề, chỉ Đông nhẹ ~5 m. Tối đa 3 vụ cùng lúc (bỏ "xe máy chết máy" theo góp ý 04/12).
--   🚧 Đào đường: ban ngày, khoảng 1 lần / ngày game (70%), tới 19:00; CHẶN HẲN 1 phố nhỏ (rào 2 đầu), phải đi vòng.
--   🌊 Ngập: chỉ khi mưa + 4 phút sau khi tạnh; 5 đoạn trũng cố định; "Tắc", xe đạp chậm thêm.
--   🌳 Cây đổ: lúc vừa tạnh mưa (60%), 6–10 phút; CHẶN HẲN 1 phố nhỏ.
--   🧺 Chợ họp: 05:00–08:00 mỗi ngày, 3 đoạn phố quanh chợ Đồng Xuân; sạp lấn 1/3 lòng đường, "Tắc".
-- Đoạn bị chặn gửi bằng mức TacDuong.CHAN: chỉ đường tránh, bản đồ tô xám, xe NPC không vào.
-- Chỉ chặn phố nhỏ có 2 đầu đều là ngã ba / ngã tư (luôn có đường vòng) và không có quán / điểm chức năng sát đoạn đó.
type SuCo = { loai: string, doan: number, s: number, h: number, het: number, khoa: string, s0: number?, s1: number?, thu: boolean? }
local suCo: { SuCo } = {}
local soSuCo = 0
local dangMuaCu = false
local tanhLuc = -1e9
local daDaoNgay: { [number]: boolean } = {}
local NGAP_SAU_TANH = 240 -- giây đường còn ngập sau khi tạnh

local rongNut: { [number]: number } = {}
for _, d in BanDo.doan do
	for _, n in { d[1], d[2] } do
		rongNut[n] = math.max(rongNut[n] or 0, d[7] or 20)
	end
end

local function tenPho(doan: number): string
	local t = BanDo.ten[BanDo.doan[doan][3]]
	if not t or t == "" then
		return "một phố nhỏ"
	end
	if string.find(t, "^Ngõ") or string.find(t, "^Đường") or string.find(t, "^Vòng") then
		return t
	end
	return "phố " .. t
end

-- điểm chức năng (quán, cửa hàng, nhà trọ…) nằm sát đoạn đường?
local diemCN: { Vector2 } = {}
for _, d in DiemKhu1.diem do
	table.insert(diemCN, Vector2.new(d[6], d[7]))
end
local function sat(doan: number, p: Vector2, r: number): boolean
	local ds = TimDuong.DiemDoan[doan]
	for k = 1, #ds - 1 do
		local a, b = ds[k], ds[k + 1]
		local ab = b - a
		local L2 = ab:Dot(ab)
		local t = if L2 > 0 then math.clamp((p - a):Dot(ab) / L2, 0, 1) else 0
		if (p - (a + ab * t)).Magnitude < r then
			return true
		end
	end
	return false
end

local ungVienChan: { number } = {} -- phố nhỏ chặn được (đào đường, cây đổ)
local ungVienXe: { number } = {} -- chỗ xe chết máy / thủng lốp
for i, d in BanDo.doan do
	local loai = d[4] or 3
	local L = doDai(i)
	if loai <= 3 and L >= 60 then
		table.insert(ungVienXe, i)
	end
	if loai == 3 and L >= 80 and L <= 320 and #(doanCuaNut[d[1]] or {}) >= 3 and #(doanCuaNut[d[2]] or {}) >= 3 then
		local coDiem = false
		for _, p in diemCN do
			if sat(i, p, 30) then
				coDiem = true
				break
			end
		end
		if not coDiem then
			table.insert(ungVienChan, i)
		end
	end
end
-- 5 đoạn trũng hay ngập: chọn cố định (mọi server giống nhau)
local doanNgap: { number } = {}
do
	local rng = Random.new(20261204)
	local ds = table.clone(ungVienXe)
	for k = #ds, 2, -1 do
		local j = rng:NextInteger(1, k)
		ds[k], ds[j] = ds[j], ds[k]
	end
	for _, i in ds do
		local L = doDai(i)
		if L >= 70 and L <= 260 and (BanDo.doan[i][4] or 3) >= 2 then
			table.insert(doanNgap, i)
			if #doanNgap >= 5 then
				break
			end
		end
	end
end
-- 3 đoạn phố sát chợ Đồng Xuân
local doanCho: { number } = {}
do
	local cho = Vector2.new(-1099.6, -2537.4)
	for _, d in DiemKhu1.diem do
		if string.find(d[3], "Chợ Đồng Xuân", 1, true) then
			cho = Vector2.new(d[6], d[7])
			break
		end
	end
	local ung: { { i: number, kc: number } } = {}
	for i, d in BanDo.doan do
		if (d[4] or 3) <= 3 then
			local L = doDai(i)
			local giua = diemTai(i, L / 2)
			local kc = (giua - cho).Magnitude
			if kc < 340 and L >= 100 then -- đoạn quá ngắn thì 2 đầu là ngã tư, không còn chỗ bày sạp
				table.insert(ung, { i = i, kc = kc })
			end
		end
	end
	table.sort(ung, function(a, b)
		return a.kc < b.kc
	end)
	for k = 1, math.min(3, #ung) do
		table.insert(doanCho, ung[k].i)
	end
end

local function dangCo(loai: string): number
	local n = 0
	for _, sc in suCo do
		if sc.loai == loai then
			n += 1
		end
	end
	return n
end
local function doanDaDung(doan: number): boolean
	for _, sc in suCo do
		if sc.doan == doan then
			return true
		end
	end
	return false
end
local function themSuCo(loai: string, doan: number, s: number, h: number, het: number, s0: number?, s1: number?, thu: boolean?)
	soSuCo += 1
	table.insert(suCo, { loai = loai, doan = doan, s = s, h = h, het = het, khoa = loai .. "_" .. soSuCo, s0 = s0, s1 = s1, thu = thu })
end
local function chonDoan(ds: { number }, rng: Random): number?
	for _ = 1, 20 do
		local i = ds[rng:NextInteger(1, #ds)]
		if not doanDaDung(i) and not TacDuong.BiChan(i) then
			return i
		end
	end
	return nil
end
local function giayTheoGio(gioGame: number): number
	return gioGame * DongHo.PHUT_THUC_MOI_NGAY * 60 / 24
end

-- ---------- vật dựng cho từng sự cố ----------
local function gocLe(doan: number, s: number, h: number, lech: number): (CFrame, Vector2, Vector2)
	local d = BanDo.doan[doan]
	local p, huong = diemTai(doan, s)
	local di = huong * h
	local phai = Vector2.new(-di.Y, di.X)
	local q = p + phai * math.max(1, (d[7] or 20) / 2 - lech)
	local y = matDat(q.X, q.Y)
	return CFrame.lookAt(Vector3.new(q.X, y, q.Y), Vector3.new(q.X + di.X, y, q.Y + di.Y)), di, phai
end

-- bề ngang từ tim đường tới giữa làn bên phải theo chiều h (đường 2 chiều: giữa nửa phải; 1 chiều: làn bên phải)
local function giuaLanPhai(doan: number, rongXe: number): number
	local d = BanDo.doan[doan]
	local rong = d[7] or 20
	if d[5] == 0 or d[5] == nil then
		return math.max(rongXe / 2 + 0.4, rong / 4)
	end
	return math.max(0, rong / 2 - rongXe / 2 - 1.2)
end

local MAU_OTO_HONG = { Color3.fromRGB(235, 235, 232), Color3.fromRGB(170, 172, 176), Color3.fromRGB(35, 35, 38), Color3.fromRGB(150, 30, 34), Color3.fromRGB(50, 80, 140) }
-- 🚗 ô tô chết máy giữa làn: nháy đèn khẩn cấp, mở nắp ca-pô, tam giác cảnh báo phía sau, tài xế đứng gọi điện
local function dungOtoChetMay(doan: number, s: number, h: number): Model
	local m = Instance.new("Model")
	local d = BanDo.doan[doan]
	local lat = giuaLanPhai(doan, 5.8)
	local goc = gocLe(doan, s, h, (d[7] or 20) / 2 - lat)
	local mau = MAU_OTO_HONG[math.random(1, #MAU_OTO_HONG)]
	khoi(m, "OtoThan", Vector3.new(5.8, 2.2, 13), goc * CFrame.new(0, 2.2, 0), mau, true)
	khoi(m, "Kinh", Vector3.new(5.3, 1.9, 6.6), goc * CFrame.new(0, 4.25, 0.6), Color3.fromRGB(55, 65, 80), true)
	for _, z in { -4.3, 4.3 } do
		khoi(m, "Banh", Vector3.new(6.1, 2.2, 2.2), goc * CFrame.new(0, 1.1, z), Color3.fromRGB(28, 28, 30), false, Enum.PartType.Cylinder)
	end
	-- nắp ca-pô mở (bản lề phía kính, nghiêng lên)
	khoi(m, "NapCapo", Vector3.new(5.4, 0.2, 4.2), goc * CFrame.new(0, 3.3, -3.6) * CFrame.new(0, 0, 2.1) * CFrame.Angles(math.rad(-48), 0, 0) * CFrame.new(0, 0, -2.1), mau)
	-- đèn khẩn cấp màu cam: 4 góc (to, dễ thấy từ xa) + 2 đèn ở gương chiếu hậu (Neon, máy người chơi tự nháy theo Tag)
	for _, v in { Vector3.new(-2.35, 2.75, -6.56), Vector3.new(2.35, 2.75, -6.56), Vector3.new(-2.35, 2.85, 6.56), Vector3.new(2.35, 2.85, 6.56) } do
		local den = khoi(m, "DenKhanCap", Vector3.new(1.3, 0.6, 0.25), goc * CFrame.new(v), Color3.fromRGB(255, 140, 20))
		den.Material = Enum.Material.Neon
		CollectionService:AddTag(den, "DenKhanCap")
	end
	for _, x in { -3.15, 3.15 } do
		khoi(m, "Guong", Vector3.new(0.5, 0.45, 0.7), goc * CFrame.new(x, 3.55, -2.4), mau)
		local den = khoi(m, "DenKhanCap", Vector3.new(0.12, 0.25, 0.6), goc * CFrame.new(x + (if x > 0 then 0.28 else -0.28), 3.5, -2.4), Color3.fromRGB(255, 140, 20))
		den.Material = Enum.Material.Neon
		CollectionService:AddTag(den, "DenKhanCap")
	end
	-- tam giác cảnh báo cách đuôi xe ~3 m: tấm phản quang đỏ đứng thẳng quay về phía xe tới (không tự phát sáng,
	-- chỉ bóng nhẹ khi có đèn chiếu), 3 thanh viền + chân đế đen
	local tgGoc = goc * CFrame.new(0, 0, 17)
	local canh = 1.6
	for k = 0, 2 do
		local goc1 = math.rad(90 + k * 120)
		local tam = Vector3.new(math.cos(goc1), math.sin(goc1), 0) * (canh / (2 * math.sqrt(3)))
		local thanh = khoi(m, "TamGiac", Vector3.new(canh, 0.22, 0.08),
			tgGoc * CFrame.new(0, 0.95 + canh / (2 * math.sqrt(3)), 0) * CFrame.new(-tam) * CFrame.Angles(0, 0, goc1 - math.rad(90) + math.rad(180)),
			Color3.fromRGB(215, 30, 30))
		thanh.Reflectance = 0.35
	end
	khoi(m, "ChanTamGiac", Vector3.new(1.4, 0.12, 0.5), tgGoc * CFrame.new(0, 0.06, 0.15), Color3.fromRGB(30, 30, 32))
	-- tài xế đứng cạnh cửa, tay cầm điện thoại
	local tx = goc * CFrame.new(-4.2, 0, -1) * CFrame.Angles(0, math.rad(60), 0)
	nguoi(m, tx, Color3.fromRGB(240, 240, 235))
	khoi(m, "DienThoai", Vector3.new(0.2, 0.6, 0.35), tx * CFrame.new(0.55, 3.1, -0.2), Color3.fromRGB(20, 20, 22))
	m.PrimaryPart = m:FindFirstChild("OtoThan") :: BasePart
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	return m
end

-- 🛺 xe ba gác chở hàng bị đổ một phần xuống đường, người đang nhặt lại
local function dungBaGac(doan: number, s: number, h: number): Model
	local m = Instance.new("Model")
	local d = BanDo.doan[doan]
	local lat = giuaLanPhai(doan, 4.6)
	local goc = gocLe(doan, s, h, (d[7] or 20) / 2 - lat) * CFrame.Angles(0, math.rad(14), 0)
	local go = Color3.fromRGB(140, 100, 60)
	khoi(m, "BaGac", Vector3.new(4.4, 0.4, 7.5), goc * CFrame.new(0, 1.6, 1.2), go, true) -- thùng xe
	khoi(m, "ThanhBen", Vector3.new(0.25, 1.0, 7.5), goc * CFrame.new(-2.1, 2.3, 1.2), go, true)
	khoi(m, "ThanhBen", Vector3.new(0.25, 1.0, 7.5), goc * CFrame.new(2.1, 2.3, 1.2), go, true)
	for _, x in { -2.3, 2.3 } do
		khoi(m, "Banh", Vector3.new(0.4, 2.2, 2.2), goc * CFrame.new(x, 1.1, 3.2), Color3.fromRGB(28, 28, 30), false, Enum.PartType.Cylinder)
	end
	-- đầu xe máy kéo phía trước
	khoi(m, "DauKeo", Vector3.new(1.0, 1.2, 3.4), goc * CFrame.new(0, 1.6, -4.2), Color3.fromRGB(60, 90, 140), true)
	khoi(m, "Banh", Vector3.new(0.45, 2.0, 2.0), goc * CFrame.new(0, 1.0, -5.6), Color3.fromRGB(28, 28, 30), false, Enum.PartType.Cylinder)
	-- hàng còn trên xe
	khoi(m, "HangDo", Vector3.new(1.8, 1.4, 1.8), goc * CFrame.new(-1, 2.5, 2.5), Color3.fromRGB(190, 150, 95), true)
	khoi(m, "HangDo", Vector3.new(1.8, 1.4, 1.8), goc * CFrame.new(1, 2.5, 0.2), Color3.fromRGB(200, 160, 100), true)
	-- hàng đổ xuống đường (thùng méo, bao tải) lấn ra làn bên cạnh. Attribute "Roi" = số thứ tự để máy người chơi
	-- cho người phụ xe nhặt từng món bốc lại lên thùng
	local roi = { Vector3.new(-3.4, 0.6, 3.8), Vector3.new(-4.6, 0.55, 1.6), Vector3.new(-2.8, 0.5, 6.2), Vector3.new(-5.4, 0.6, 4.6) }
	for k, v in roi do
		local cf = goc * CFrame.new(v) * CFrame.Angles(0, math.rad(k * 37), math.rad(if k % 2 == 0 then 12 else 0))
		local hang: Part
		if k % 2 == 0 then
			hang = khoi(m, "HangDo", Vector3.new(1.4, 1.0, 2.0), cf, Color3.fromRGB(230, 225, 205), true) -- bao tải
		else
			hang = khoi(m, "HangDo", Vector3.new(1.6, 1.2, 1.6), cf, Color3.fromRGB(185, 145, 90), true) -- thùng giấy
		end
		hang:SetAttribute("Roi", k)
	end
	-- người phụ xe (Model riêng "NguoiNhat": 2 chân, thân, đầu, 2 tay) — dáng cúi nhặt; máy người chơi cho cử động
	local nn = Instance.new("Model")
	nn.Name = "NguoiNhat"
	local cn = goc * CFrame.new(-4.2, 0, 3.0) * CFrame.Angles(0, math.rad(-80), 0)
	local hong = cn * CFrame.new(0, 1.4, 0) * CFrame.Angles(math.rad(-60), 0, 0)
	local mauQuan, mauAo = Color3.fromRGB(70, 75, 85), Color3.fromRGB(110, 120, 90)
	khoi(nn, "Chan1", Vector3.new(0.6, 1.4, 0.7), cn * CFrame.new(-0.35, 0.7, 0), mauQuan)
	khoi(nn, "Chan2", Vector3.new(0.6, 1.4, 0.7), cn * CFrame.new(0.35, 0.7, 0), mauQuan)
	khoi(nn, "Than", Vector3.new(1.5, 1.8, 0.9), hong * CFrame.new(0, 0.9, 0), mauAo)
	khoi(nn, "Dau", Vector3.new(1.0, 1.0, 1.0), hong * CFrame.new(0, 2.3, 0), Color3.fromRGB(214, 170, 130))
	khoi(nn, "Tay1", Vector3.new(0.45, 1.5, 0.45), hong * CFrame.new(-0.95, 1.6, 0) * CFrame.Angles(math.rad(60), 0, 0) * CFrame.new(0, -0.75, 0), mauAo)
	khoi(nn, "Tay2", Vector3.new(0.45, 1.5, 0.45), hong * CFrame.new(0.95, 1.6, 0) * CFrame.Angles(math.rad(60), 0, 0) * CFrame.new(0, -0.75, 0), mauAo)
	nn.Parent = m
	m:SetAttribute("GocXe", goc)
	CollectionService:AddTag(m, "BaGacDo")
	m.PrimaryPart = m:FindFirstChild("BaGac") :: BasePart
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	return m
end

-- 🔧 hàng vá xe vỉa hè (sự cố "thủng lốp"): xe đang vá + 2 xe khách đỗ sát bó vỉa dưới đường, thợ ngồi ghế đẩu trên vỉa hè
-- nhúng săm vào chậu nước / ra máy bơm / ráp săm; 2 khách ngồi ghế nhựa chờ. Người là Model riêng (Tag "NguoiDong",
-- Attribute "Kieu" = "Tho" | "Khach", "GocNgoi" = chỗ đặt chân lúc ngồi + hướng nhìn), máy người chơi cho cử động.
-- Khung F: x = 0 ở mép bó vỉa, +X là vỉa hè, −Z dọc phố theo chiều xe chạy.
local function nguoiKhop(ten: string, F: CFrame, mauAo: Color3, mauQuan: Color3, H: number, coMu: Color3?): Model
	-- dáng ngồi ban đầu (máy người chơi sẽ đặt lại mỗi khung hình); khớp hông cao H so với mặt đất
	local nm = Instance.new("Model")
	nm.Name = ten
	local da = Color3.fromRGB(214, 170, 130)
	local f = math.sqrt(math.max(0, 1.69 - (1.3 - H) ^ 2))
	for k, x in { -0.38, 0.38 } do
		local hong = F * CFrame.new(x, H, 0)
		local goi = F * CFrame.new(x, 1.3, -f)
		local giua = (hong.Position + goi.Position) / 2
		khoi(nm, "Dui" .. k, Vector3.new(0.65, 1.3, 0.65), CFrame.lookAt(giua, goi.Position) * CFrame.Angles(-math.pi / 2, 0, 0), mauQuan)
		khoi(nm, "Cang" .. k, Vector3.new(0.6, 1.3, 0.6), F * CFrame.new(x, 0.65, -f), mauQuan)
	end
	khoi(nm, "Than", Vector3.new(1.5, 1.8, 0.8), F * CFrame.new(0, H + 0.9, 0), mauAo)
	khoi(nm, "Dau", Vector3.new(1.0, 1.0, 1.0), F * CFrame.new(0, H + 2.3, 0), da)
	khoi(nm, "Tay1", Vector3.new(0.45, 1.4, 0.45), F * CFrame.new(-0.95, H + 0.9, 0), mauAo)
	khoi(nm, "Tay2", Vector3.new(0.45, 1.4, 0.45), F * CFrame.new(0.95, H + 0.9, 0), mauAo)
	if coMu then
		khoi(nm, "Mu", Vector3.new(1.05, 0.35, 1.05), F * CFrame.new(0, H + 2.9, 0), coMu)
		khoi(nm, "Mu", Vector3.new(0.9, 0.1, 0.6), F * CFrame.new(0, H + 2.75, -0.7), coMu)
	end
	nm:SetAttribute("GocNgoi", F)
	nm:SetAttribute("CaoHong", H)
	return nm
end

-- xe máy đỗ chi tiết hơn: thân, yên, chắn bùn, tay lái, đèn; coBanhSau = false khi đang tháo săm
local function xeMayVa(m: Model, goc: CFrame, mau: Color3)
	local den = Color3.fromRGB(28, 28, 30)
	khoi(m, "XeThan", Vector3.new(1.0, 1.0, 3.2), goc * CFrame.new(0, 1.35, 0.1), mau)
	khoi(m, "Yen", Vector3.new(0.9, 0.3, 1.9), goc * CFrame.new(0, 2.0, 0.5), den)
	khoi(m, "ChanBun", Vector3.new(0.7, 0.25, 1.4), goc * CFrame.new(0, 1.75, -1.75), mau)
	khoi(m, "CoLai", Vector3.new(0.3, 1.4, 0.3), goc * CFrame.new(0, 2.0, -1.6) * CFrame.Angles(math.rad(-20), 0, 0), Color3.fromRGB(70, 70, 75))
	khoi(m, "TayLai", Vector3.new(1.9, 0.18, 0.18), goc * CFrame.new(0, 2.7, -1.4), Color3.fromRGB(70, 70, 75))
	khoi(m, "DenPha", Vector3.new(0.5, 0.4, 0.2), goc * CFrame.new(0, 2.45, -1.95), Color3.fromRGB(235, 235, 220))
	khoi(m, "XeBanh", Vector3.new(0.4, 1.5, 1.5), goc * CFrame.new(0, 0.75, -1.75), den, false, Enum.PartType.Cylinder)
	khoi(m, "XeBanh", Vector3.new(0.4, 1.5, 1.5), goc * CFrame.new(0, 0.75, 1.75), den, false, Enum.PartType.Cylinder)
	khoi(m, "ChanChong", Vector3.new(0.15, 0.9, 0.15), goc * CFrame.new(0.4, 0.45, 0.4) * CFrame.Angles(0, 0, math.rad(25)), Color3.fromRGB(60, 60, 60))
end

-- F0: khung ở mép bó vỉa (+X hướng vào vỉa hè / nhà, Z dọc phố), via: bề rộng vỉa hè (studs)
local function dungHangVaTai(F0: CFrame, via: number): Model
	local m = Instance.new("Model")
	-- vỉa hè hẹp thì cả hàng lùi xuống mép đường cho khỏi đè vào nhà
	local lui = math.max(0, 5.2 - via)
	local F = F0 * CFrame.new(-lui, 0, 0)
	local function tai(x: number, z: number, yaw: number?): CFrame
		local w = F * CFrame.new(x, 0, z)
		local y = matDat(w.X, w.Z)
		return CFrame.new(w.X, y, w.Z) * F.Rotation * CFrame.Angles(0, yaw or 0, 0)
	end
	local den = Color3.fromRGB(28, 28, 30)
	-- 3 xe dưới đường sát bó vỉa
	xeMayVa(m, tai(-1.0, 0, 0), Color3.fromRGB(40, 80, 160))
	xeMayVa(m, tai(-1.1, -6.2, math.rad(4)), Color3.fromRGB(170, 35, 40))
	xeMayVa(m, tai(-1.2, 6.6, math.rad(-5)), Color3.fromRGB(225, 225, 220))
	-- ghế đẩu thợ + chậu nước + săm
	khoi(m, "Ghe", Vector3.new(1.0, 0.8, 1.0), tai(1.9, 1.9) * CFrame.new(0, 0.4, 0), Color3.fromRGB(40, 110, 190))
	local chau = tai(0.75, 1.9)
	khoi(m, "Chau", Vector3.new(0.55, 1.5, 1.5), chau * CFrame.new(0, 0.28, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(175, 178, 182), false, Enum.PartType.Cylinder).Reflectance = 0.2
	local nuoc = khoi(m, "Nuoc", Vector3.new(0.06, 1.3, 1.3), chau * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(120, 150, 160), false, Enum.PartType.Cylinder)
	nuoc.Transparency = 0.35
	-- máy bơm hơi: bình đỏ nằm ngang, mô-tơ, đồng hồ, bánh nhỏ, dây hơi
	local bom = tai(3.7, -0.9)
	khoi(m, "MayBom", Vector3.new(2.2, 1.1, 1.1), bom * CFrame.new(0, 0.75, 0) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(190, 40, 35), false, Enum.PartType.Cylinder)
	khoi(m, "MayBom", Vector3.new(0.8, 0.7, 0.9), bom * CFrame.new(0, 1.6, 0.2), Color3.fromRGB(70, 75, 80))
	khoi(m, "DongHo", Vector3.new(0.12, 0.45, 0.45), bom * CFrame.new(-0.45, 1.6, -0.5) * CFrame.Angles(0, 0, 0), Color3.fromRGB(240, 240, 235), false, Enum.PartType.Cylinder)
	for _, z in { -0.9, 0.9 } do
		khoi(m, "BanhBom", Vector3.new(0.25, 0.4, 0.4), bom * CFrame.new(0.5, 0.2, z), den, false, Enum.PartType.Cylinder)
	end
	local dayA = (bom * CFrame.new(-0.5, 1.1, -0.9)).Position
	local dayB = (tai(2.6, 0.6) * CFrame.new(0, 0.08, 0)).Position
	local dayC = (tai(2.2, 1.0) * CFrame.new(0, 0.08, 0)).Position
	for _, cap in { { dayA, dayB }, { dayB, dayC } } do
		local a, b = cap[1], cap[2]
		khoi(m, "DayHoi", Vector3.new(0.12, 0.12, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), den)
	end
	-- hộp đồ nghề mở nắp + vài dụng cụ
	local hop = tai(1.0, 3.7)
	khoi(m, "DoNghe", Vector3.new(1.4, 0.6, 0.8), hop * CFrame.new(0, 0.3, 0), Color3.fromRGB(200, 50, 40))
	khoi(m, "NapHop", Vector3.new(1.4, 0.08, 0.8), hop * CFrame.new(0, 0.85, 0.55) * CFrame.Angles(math.rad(70), 0, 0), Color3.fromRGB(200, 50, 40))
	for k, x in { -0.4, 0, 0.35 } do
		khoi(m, "DungCu", Vector3.new(0.12, 0.7, 0.12), hop * CFrame.new(x, 0.75, -0.1) * CFrame.Angles(0, 0, math.rad(k * 9 - 9)), Color3.fromRGB(190, 192, 198)).Reflectance = 0.3
	end
	khoi(m, "CayNay", Vector3.new(0.15, 0.08, 1.0), hop * CFrame.new(-0.2, 0.05, -1.0) * CFrame.Angles(0, math.rad(30), 0), Color3.fromRGB(40, 90, 170))
	-- ghế gỗ bày dụng cụ (cờ lê, kìm, tuýp, cuộn keo)
	local ban = tai(3.4, 3.5)
	khoi(m, "BanGo", Vector3.new(1.0, 0.12, 1.8), ban * CFrame.new(0, 0.9, 0), Color3.fromRGB(150, 110, 70))
	for _, z in { -0.7, 0.7 } do
		khoi(m, "ChanBan", Vector3.new(0.9, 0.85, 0.12), ban * CFrame.new(0, 0.42, z), Color3.fromRGB(130, 95, 60))
	end
	khoi(m, "DungCu", Vector3.new(0.15, 0.1, 0.9), ban * CFrame.new(-0.2, 1.0, -0.4) * CFrame.Angles(0, math.rad(20), 0), Color3.fromRGB(190, 192, 198)).Reflectance = 0.3
	khoi(m, "DungCu", Vector3.new(0.15, 0.1, 0.7), ban * CFrame.new(0.25, 1.0, 0.1) * CFrame.Angles(0, math.rad(-15), 0), Color3.fromRGB(30, 30, 30))
	khoi(m, "DungCu", Vector3.new(0.3, 0.3, 0.3), ban * CFrame.new(0, 1.1, 0.6), Color3.fromRGB(240, 200, 60), false, Enum.PartType.Cylinder)
	-- chồng lốp cũ + lốp dựng tường + tấm bìa "VÁ XE · BƠM HƠI"
	for k = 0, 2 do
		local t = tai(4.0, 6.0) * CFrame.new(0, 0.2 + k * 0.38, 0) * CFrame.Angles(0, 0, math.pi / 2)
		khoi(m, "Lop", Vector3.new(0.36, 2.0, 2.0), t, den, false, Enum.PartType.Cylinder)
		khoi(m, "Lop", Vector3.new(0.38, 1.1, 1.1), t, Color3.fromRGB(90, 90, 95), false, Enum.PartType.Cylinder)
	end
	local lopTuong = tai(math.min(via + lui, 9) - 0.6, -3.2) * CFrame.new(0, 1.0, 0) * CFrame.Angles(0, 0, math.rad(-8))
	khoi(m, "Lop", Vector3.new(0.4, 2.0, 2.0), lopTuong, den, false, Enum.PartType.Cylinder)
	khoi(m, "Lop", Vector3.new(0.42, 1.1, 1.1), lopTuong, Color3.fromRGB(150, 150, 155), false, Enum.PartType.Cylinder)
	local bia = khoi(m, "BienVa", Vector3.new(0.1, 1.6, 2.4), tai(math.min(via + lui, 9) - 1.0, -0.6) * CFrame.new(0, 0.85, 0) * CFrame.Angles(0, 0, math.rad(-10)), Color3.fromRGB(196, 160, 110))
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Left -- mặt quay ra đường
	sg.PixelsPerStud = 40
	sg.LightInfluence = 1
	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.fromScale(1, 1)
	tl.BackgroundTransparency = 1
	tl.Text = "VÁ XE\nBƠM HƠI"
	tl.TextScaled = true
	tl.Font = Enum.Font.GothamBlack
	tl.TextColor3 = Color3.fromRGB(150, 25, 25)
	tl.Parent = sg
	sg.Parent = bia
	-- thợ: ngồi ghế đẩu, quay mặt ra bánh sau xe đang vá
	local tho = nguoiKhop("ThoVa", tai(1.9, 1.9, math.pi / 2), Color3.fromRGB(85, 95, 110), Color3.fromRGB(50, 55, 65), 1.1, Color3.fromRGB(40, 60, 90))
	tho:SetAttribute("Kieu", "Tho")
	-- 8 khúc săm (vòng tròn đen), lúc đầu nằm trong chậu nước
	for k = 1, 8 do
		local g = math.rad(k * 45)
		khoi(tho, "Sam", Vector3.new(0.14, 0.14, 0.62), chau * CFrame.new(0, 0.55, 0) * CFrame.Angles(0, g, 0) * CFrame.new(0.55, 0, 0), den)
	end
	tho:SetAttribute("ChauNuoc", chau * CFrame.new(0, 0.55, 0))
	tho:SetAttribute("DiemBom", tai(2.6, -0.9, -math.pi / 2)) -- đứng cạnh máy bơm, quay mặt vào máy
	tho.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	tho.Parent = m
	CollectionService:AddTag(tho, "NguoiDong")
	-- 2 khách ngồi ghế nhựa đỏ chờ, cầm điện thoại
	local khach = {
		{ x = 2.2, z = -6.0, yaw = math.rad(112), ao = Color3.fromRGB(220, 200, 90), quan = Color3.fromRGB(40, 60, 110) },
		{ x = 2.6, z = 6.4, yaw = math.rad(68), ao = Color3.fromRGB(230, 230, 235), quan = Color3.fromRGB(60, 60, 60) },
	}
	for k, kh in khach do
		khoi(m, "Ghe", Vector3.new(1.1, 1.2, 1.1), tai(kh.x, kh.z) * CFrame.new(0, 0.6, 0), Color3.fromRGB(205, 40, 40))
		local nk = nguoiKhop("KhachCho" .. k, tai(kh.x, kh.z, kh.yaw), kh.ao, kh.quan, 1.5, nil)
		khoi(nk, "DienThoai", Vector3.new(0.35, 0.6, 0.08), tai(kh.x, kh.z) * CFrame.new(0, 2.6, -0.8), Color3.fromRGB(20, 20, 25))
		nk:SetAttribute("Kieu", "Khach")
		nk:SetAttribute("XemXe", tai(0.5, if k == 1 then -3.4 else 3.8, math.pi / 2))
		nk.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		nk.Parent = m
		CollectionService:AddTag(nk, "NguoiDong")
	end
	m.PrimaryPart = m:FindFirstChild("XeThan") :: BasePart
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	return m
end

local function dungThungLop(doan: number, s: number, h: number): Model
	local d = BanDo.doan[doan]
	return dungHangVaTai(gocLe(doan, s, h, 0), d[8] or 0)
end

-- 4.7 (#132): hàng vá xe vỉa hè CỐ ĐỊNH (ServerModules/SuaXeService dựng ở các điểm vá xe) — dùng chung bộ dựng với sự cố 🔧
function GiaoThong.DungHangVa(F0: CFrame, via: number): Model
	return dungHangVaTai(F0, via)
end

-- rào chắn ngang cả lòng đường (có va chạm), sọc đỏ – trắng + biển chữ
local function raoNgang(m: Model, doan: number, s: number, chu: string)
	local d = BanDo.doan[doan]
	local p, huong = diemTai(doan, s)
	local rong = (d[7] or 20) + 1
	local y = matDat(p.X, p.Y)
	local goc = CFrame.lookAt(Vector3.new(p.X, y, p.Y), Vector3.new(p.X + huong.X, y, p.Y + huong.Y))
	local so = math.max(3, math.floor(rong / 3.2))
	local w = rong / so
	for k = 0, so - 1 do
		local x = -rong / 2 + w * (k + 0.5)
		khoi(m, "Rao", Vector3.new(w, 1.1, 0.5), goc * CFrame.new(x, 2.6, 0),
			if k % 2 == 0 then Color3.fromRGB(220, 40, 40) else Color3.fromRGB(245, 245, 245), true)
		khoi(m, "ChanRao", Vector3.new(0.35, 2.1, 0.35), goc * CFrame.new(x, 1.05, 0), Color3.fromRGB(90, 90, 95), true)
	end
	-- 2 đèn vàng nhấp nháy ở 2 đầu rào (Neon, không dùng đèn thật; máy người chơi tự cho nhấp nháy theo Tag)
	for _, x in { -rong / 2 + 0.6, rong / 2 - 0.6 } do
		local den = khoi(m, "DenCanhBao", Vector3.new(0.8, 0.8, 0.8), goc * CFrame.new(x, 3.6, 0), Color3.fromRGB(255, 185, 30), false, Enum.PartType.Ball)
		den.Material = Enum.Material.Neon
		CollectionService:AddTag(den, "DenCanhBao")
	end
	-- tấm chắn thấp dưới thanh rào cho xe không chui qua được
	khoi(m, "ChanDuoi", Vector3.new(rong, 1.0, 0.3), goc * CFrame.new(0, 0.6, 0), Color3.fromRGB(240, 200, 40), true)
	local bien = khoi(m, "Bien", Vector3.new(7, 2.2, 0.2), goc * CFrame.new(0, 4.5, 0), Color3.fromRGB(250, 215, 50), true)
	for _, mat in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local g = Instance.new("SurfaceGui")
		g.Face = mat
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 40
		g.Parent = bien
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = chu
		t.TextScaled = true
		t.Font = Enum.Font.GothamBlack
		t.TextColor3 = Color3.fromRGB(30, 30, 30)
		t.Parent = g
	end
end

-- 2 đầu chặn của đoạn (lùi khỏi lòng ngã tư)
local function haiDau(doan: number): (number, number)
	local d = BanDo.doan[doan]
	local L = doDai(doan)
	return math.min(L / 2 - 2, (rongNut[d[1]] or 20) / 2 + 3), math.max(L / 2 + 2, L - (rongNut[d[2]] or 20) / 2 - 3)
end

local function dungDaoDuong(doan: number): Model
	local m = Instance.new("Model")
	local d = BanDo.doan[doan]
	local L = doDai(doan)
	local s0, s1 = haiDau(doan)
	raoNgang(m, doan, s0, "CÔNG TRƯỜNG · CẤM ĐI")
	raoNgang(m, doan, s1, "CÔNG TRƯỜNG · CẤM ĐI")
	-- hố đào ngay sau rào đầu phố (đứng ngoài rào nhìn thấy), đống đất, cọc tiêu, 2 công nhân áo cam (không phù hiệu)
	local dai0 = math.min(28, (s1 - s0) * 0.5)
	local p, huong = diemTai(doan, math.min(s0 + dai0 / 2 + 6, L / 2))
	local y = matDat(p.X, p.Y)
	local goc = CFrame.lookAt(Vector3.new(p.X, y, p.Y), Vector3.new(p.X + huong.X, y, p.Y + huong.Y))
	local rong = d[7] or 20
	local dai = math.min(28, (s1 - s0) * 0.5)
	khoi(m, "Ho", Vector3.new(rong * 0.45, 0.2, dai), goc * CFrame.new(-rong * 0.1, 0.12, 0), Color3.fromRGB(60, 45, 32))
	khoi(m, "DongDat", Vector3.new(5, 3, 7), goc * CFrame.new(rong * 0.25, 1.2, -dai * 0.25), Color3.fromRGB(120, 85, 55), true, Enum.PartType.Ball)
	khoi(m, "DongDat", Vector3.new(4, 2.2, 5), goc * CFrame.new(rong * 0.22, 0.9, dai * 0.2), Color3.fromRGB(130, 95, 60), true, Enum.PartType.Ball)
	for k = -2, 2 do
		khoi(m, "Coc", Vector3.new(0.8, 1.6, 0.8), goc * CFrame.new(-rong * 0.1 + rong * 0.25, 0.8, k * dai / 5), Color3.fromRGB(255, 120, 30))
	end
	nguoi(m, goc * CFrame.new(-rong * 0.15, 0, -dai * 0.3), Color3.fromRGB(255, 130, 30))
	nguoi(m, goc * CFrame.new(rong * 0.05, 0, dai * 0.35) * CFrame.Angles(0, math.rad(140), 0), Color3.fromRGB(255, 130, 30))
	m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart")
	return m
end

local function dungCayDo(doan: number): Model
	local m = Instance.new("Model")
	local d = BanDo.doan[doan]
	local L = doDai(doan)
	local s0, s1 = haiDau(doan)
	raoNgang(m, doan, s0, "CÂY ĐỔ · CẤM ĐI")
	raoNgang(m, doan, s1, "CÂY ĐỔ · CẤM ĐI")
	local p, huong = diemTai(doan, math.min(s0 + 14, L / 2)) -- cây nằm ngay sau rào đầu phố cho dễ thấy
	local y = matDat(p.X, p.Y)
	local goc = CFrame.lookAt(Vector3.new(p.X, y, p.Y), Vector3.new(p.X + huong.X, y, p.Y + huong.Y)) * CFrame.Angles(0, math.rad(12), 0)
	local rong = (d[7] or 20) + 6
	-- thân cây nằm ngang qua lòng đường (trục X của khối trụ = ngang đường), gốc gãy trên vỉa hè, tán lá đè sang bên kia
	khoi(m, "ThanCay", Vector3.new(rong, 2.0, 2.0), goc * CFrame.new(0, 1.0, 0), Color3.fromRGB(95, 70, 45), true, Enum.PartType.Cylinder)
	khoi(m, "GocGay", Vector3.new(2.2, 3.2, 2.2), goc * CFrame.new(-rong / 2 - 0.5, 1.6, 0), Color3.fromRGB(85, 62, 40), true)
	for k, v in { Vector3.new(rong / 2 - 1, 3.2, 0), Vector3.new(rong / 2 - 5, 2.6, 3), Vector3.new(rong / 2 - 4, 2.8, -3.2), Vector3.new(rong / 2 - 9, 2.2, 1.5) } do
		khoi(m, "TanLa", Vector3.new(8 - k, 6 - k * 0.6, 8 - k), goc * CFrame.new(v), Color3.fromRGB(60 + k * 8, 120 + k * 6, 55), k == 1, Enum.PartType.Ball)
	end
	-- công nhân cây xanh áo xanh lá, cầm cưa (khối nhỏ)
	local cn = goc * CFrame.new(-2, 0, 4) * CFrame.Angles(0, math.rad(180), 0)
	nguoi(m, cn, Color3.fromRGB(70, 150, 80))
	khoi(m, "Cua", Vector3.new(0.5, 0.5, 1.6), cn * CFrame.new(0.6, 1.6, -0.9), Color3.fromRGB(230, 120, 30))
	m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart")
	return m
end

local function dungNgap(doan: number, s0: number, s1: number): Model
	local m = Instance.new("Model")
	local d = BanDo.doan[doan]
	local rong = (d[7] or 20) + 2
	local buoc = 24
	local s = s0
	while s < s1 do
		local den = math.min(s1, s + buoc)
		local p, huong = diemTai(doan, (s + den) / 2)
		local y = matDat(p.X, p.Y)
		local goc = CFrame.lookAt(Vector3.new(p.X, y, p.Y), Vector3.new(p.X + huong.X, y, p.Y + huong.Y))
		-- các khúc nối khít nhau, không chồng lên nhau (chỗ chồng 2 lớp nước trong suốt sẽ thành vạch sẫm)
		-- nước ngập phố Hà Nội: đục, xám nâu ngả xanh rêu, gần như không thấy mặt đường bên dưới, có ánh trời phản chiếu
		local nuoc = khoi(m, "Nuoc", Vector3.new(rong, 0.3, den - s + 0.05), goc * CFrame.new(0, 0.2, 0), Color3.fromRGB(108, 104, 82))
		nuoc.Transparency = 0.16
		nuoc.Reflectance = 0.22
		nuoc.Material = Enum.Material.Glass
		s = den
	end
	m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart")
	return m
end

-- 🧺 chợ họp (chợ cóc) – 3 kiểu sạp xen nhau cho khỏi đều tăm tắp (#126, làm đẹp 05/12):
--   A (~55%) bàn sạp + bạt nghiêng thấp dần ra phía đường, 2 cột chống; B (~25%) ô dù tròn sọc màu, mẹt hàng trên kệ thấp;
--   C (~20%) mẹt hàng để sát đất, người bán đội nón ngồi ghế đẩu. Hàng có màu: rau, cà chua, cam, chuối, bắp cải, hành tím, trứng.
local MAU_BAT = { Color3.fromRGB(40, 110, 200), Color3.fromRGB(220, 60, 50), Color3.fromRGB(60, 150, 80), Color3.fromRGB(240, 180, 40),
	Color3.fromRGB(230, 120, 40), Color3.fromRGB(120, 80, 160) }
local MAU_HANG = { Color3.fromRGB(70, 150, 60), Color3.fromRGB(210, 50, 40), Color3.fromRGB(240, 140, 30), Color3.fromRGB(240, 210, 60),
	Color3.fromRGB(160, 205, 120), Color3.fromRGB(150, 80, 130), Color3.fromRGB(240, 232, 212), Color3.fromRGB(110, 170, 70) }
local MAU_AO_CHO = { Color3.fromRGB(180, 70, 90), Color3.fromRGB(90, 130, 170), Color3.fromRGB(200, 170, 110), Color3.fromRGB(120, 150, 90),
	Color3.fromRGB(230, 200, 200), Color3.fromRGB(140, 110, 160) }
local MAU_ME = Color3.fromRGB(200, 168, 108) -- mẹt tre
local DA_CHO = Color3.fromRGB(214, 170, 130)

-- mẹt tre tròn nằm ngang + 3–4 đống hàng màu trên mặt
local function metHang(m: Model, goc: CFrame, y: number, duongKinh: number, k: number)
	khoi(m, "Met", Vector3.new(0.22, duongKinh, duongKinh), goc * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90)), MAU_ME, false, Enum.PartType.Cylinder)
	local r = duongKinh * 0.24
	for i = 0, 3 do
		local gocI = math.rad(i * 90 + k * 23)
		local mau = MAU_HANG[((k * 3 + i) % #MAU_HANG) + 1]
		local cf = goc * CFrame.new(math.cos(gocI) * r, y + 0.35, math.sin(gocI) * r)
		if i % 2 == 0 then
			khoi(m, "Hang", Vector3.new(0.9, 0.65, 0.9), cf, mau, false, Enum.PartType.Ball) -- đống quả tròn
		else
			khoi(m, "Hang", Vector3.new(1.0, 0.45, 0.7), cf * CFrame.Angles(0, gocI, 0), mau) -- bó rau / túi hàng
		end
	end
end

-- người bán ngồi ghế nhựa đỏ thấp, quay mặt ra phía đường. Người bán là 1 Model riêng (Tag "NguoiBanCho", Attribute
-- "GocNgoi") để máy người chơi cho cử động: ngồi đung đưa, thỉnh thoảng đứng dậy đi vòng ra trước sạp xếp hàng / chào khách
local function nguoiBan(m: Model, goc: CFrame, k: number, coNon: boolean)
	khoi(m, "Ghe", Vector3.new(1.2, 0.9, 1.2), goc * CFrame.new(0, 0.45, 0), Color3.fromRGB(200, 40, 40))
	local nb = Instance.new("Model")
	nb.Name = "NguoiBanCho"
	khoi(nb, "Chan", Vector3.new(1.3, 1.5, 0.9), goc * CFrame.new(0, 0.15, 0), Color3.fromRGB(55, 55, 65))
	local than = khoi(nb, "NguoiBan", Vector3.new(1.6, 1.9, 1.1), goc * CFrame.new(0, 1.85, 0), MAU_AO_CHO[(k % #MAU_AO_CHO) + 1])
	khoi(nb, "Dau", Vector3.new(1.0, 1.0, 1.0), goc * CFrame.new(0, 3.3, 0), DA_CHO)
	if coNon then
		-- nón lá: vành rộng + chóp nhỏ
		khoi(nb, "Non", Vector3.new(0.12, 2.2, 2.2), goc * CFrame.new(0, 3.85, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(225, 205, 150), false, Enum.PartType.Cylinder)
		khoi(nb, "Non", Vector3.new(0.4, 0.9, 0.9), goc * CFrame.new(0, 4.05, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(225, 205, 150), false, Enum.PartType.Cylinder)
	end
	nb.PrimaryPart = than
	nb.WorldPivot = goc
	nb:SetAttribute("GocNgoi", goc)
	nb.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	nb.Parent = m
	CollectionService:AddTag(nb, "NguoiBanCho")
end

-- bóng đèn treo (Neon vàng ấm, Tag "DenSap": máy người chơi bật khi trời tối) + dây điện + vũng sáng mờ trên mặt đất
local function denTreo(m: Model, goc: CFrame, x: number, z: number, yTreo: number, coVung: boolean)
	khoi(m, "Day", Vector3.new(0.06, 0.7, 0.06), goc * CFrame.new(x, yTreo - 0.35, z), Color3.fromRGB(25, 25, 25))
	local bong = khoi(m, "BongDen", Vector3.new(0.5, 0.6, 0.5), goc * CFrame.new(x, yTreo - 0.95, z), Color3.fromRGB(200, 195, 170), false, Enum.PartType.Ball)
	CollectionService:AddTag(bong, "DenSap")
	if coVung then
		local vung = khoi(m, "VungSangSap", Vector3.new(0.05, 7.5, 7.5), goc * CFrame.new(x, 0.08, z) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 205, 130), false, Enum.PartType.Cylinder)
		vung.Transparency = 1
		vung.Material = Enum.Material.Neon
		CollectionService:AddTag(vung, "VungDenSap")
	end
end

local function dungChoHop(doan: number): Model
	local m = Instance.new("Model")
	local d = BanDo.doan[doan]
	local rong = d[7] or 20
	local via = d[8] or 0
	local s0, s1 = haiDau(doan)
	local k = 0
	local s = s0 + 4
	while s < s1 - 4 do
		k += 1
		for _, ben in { 1, -1 } do
			if (k + (if ben == 1 then 0 else 1)) % 3 ~= 0 then
				local kk = k * 2 + (if ben == 1 then 0 else 1)
				local sk = s + ((kk * 7) % 5 - 2) * 0.6
				local p, huong = diemTai(doan, sk)
				local phai = Vector2.new(-huong.Y, huong.X) * ben
				local kieu = (kk * 7) % 20
				-- sạp A / B bày trên vỉa hè (đủ rộng); kiểu C (mẹt sát đất) lấn xuống mép lòng đường như chợ cóc
				local lat: number
				if kieu >= 16 or via < 4.5 then
					lat = rong / 2 - 1.8
				else
					lat = rong / 2 + via / 2
				end
				-- +X của goc là phía nhà (người bán ngồi), −X là phía đường
				local q = p + phai * lat
				local y = matDat(q.X, q.Y)
				local goc = CFrame.lookAt(Vector3.new(q.X, y, q.Y), Vector3.new(q.X + huong.X * ben, y, q.Y + huong.Y * ben))
				local mauBat = MAU_BAT[(kk % #MAU_BAT) + 1]
				local sauGhe = math.min(2.6, math.max(1.6, via / 2 - 0.9))
				if kieu < 11 then
					-- A: bàn sạp + bạt nghiêng 2 cột, 2 bóng đèn treo dưới bạt
					khoi(m, "Sap", Vector3.new(3.0, 2.1, 4.0), goc * CFrame.new(-0.2, 1.05, 0), Color3.fromRGB(150, 110, 70), true)
					metHang(m, goc * CFrame.new(-0.2, 0, 0), 2.2, 3.0, kk)
					local caoDuong, caoVia = 4.4, 6.0
					khoi(m, "Cot", Vector3.new(0.22, caoDuong, 0.22), goc * CFrame.new(-2.1, caoDuong / 2, -2.2), Color3.fromRGB(90, 90, 95))
					khoi(m, "Cot", Vector3.new(0.22, caoVia, 0.22), goc * CFrame.new(2.0, caoVia / 2, 2.2), Color3.fromRGB(90, 90, 95))
					local nghieng = math.atan2(caoVia - caoDuong, 4.1)
					khoi(m, "Bat", Vector3.new(5.0, 0.12, 5.6), goc * CFrame.new(0, (caoDuong + caoVia) / 2, 0) * CFrame.Angles(0, 0, nghieng), mauBat)
					denTreo(m, goc, -0.9, -1.0, caoDuong + 0.55, true)
					denTreo(m, goc, 0.6, 1.2, caoDuong + 1.0, false)
					nguoiBan(m, goc * CFrame.new(sauGhe, 0, -0.6) * CFrame.Angles(0, math.rad(90), 0), kk, false)
				elseif kieu < 16 then
					-- B: ô dù tròn sọc màu, mẹt trên kệ thấp, 1 bóng đèn treo dưới dù
					khoi(m, "Sap", Vector3.new(2.8, 0.9, 2.8), goc * CFrame.new(-0.5, 0.45, 0), Color3.fromRGB(120, 90, 60), true)
					metHang(m, goc * CFrame.new(-0.5, 0, 0), 1.0, 3.0, kk)
					khoi(m, "CotDu", Vector3.new(0.2, 6.2, 0.2), goc * CFrame.new(1.2, 3.1, 0), Color3.fromRGB(220, 220, 220))
					khoi(m, "Du", Vector3.new(0.25, 7.0, 7.0), goc * CFrame.new(0.4, 6.0, 0) * CFrame.Angles(0, 0, math.rad(90)), mauBat, false, Enum.PartType.Cylinder)
					khoi(m, "Du", Vector3.new(0.25, 4.0, 4.0), goc * CFrame.new(0.4, 6.25, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(245, 245, 240), false, Enum.PartType.Cylinder)
					khoi(m, "Du", Vector3.new(0.25, 1.4, 1.4), goc * CFrame.new(0.4, 6.5, 0) * CFrame.Angles(0, 0, math.rad(90)), mauBat, false, Enum.PartType.Cylinder)
					denTreo(m, goc, 0.2, 0, 5.9, true)
					nguoiBan(m, goc * CFrame.new(sauGhe, 0, 0) * CFrame.Angles(0, math.rad(90), 0), kk, false)
				else
					-- C: mẹt sát đất lấn mép đường, người bán đội nón ngồi ghế đẩu sát bó vỉa
					khoi(m, "Sap", Vector3.new(2.6, 0.3, 2.6), goc * CFrame.new(-0.6, 0.15, 0), Color3.fromRGB(110, 85, 55), true)
					metHang(m, goc * CFrame.new(-0.6, 0, 0), 0.4, 2.8, kk)
					metHang(m, goc * CFrame.new(-0.4, 0, 2.6), 0.2, 2.0, kk + 1)
					nguoiBan(m, goc * CFrame.new(1.8, 0, 0.8) * CFrame.Angles(0, math.rad(90), 0), kk, true)
				end
				-- khách dừng xe máy sát mép đường mua hàng (chính là cái làm phố tắc)
				if kk % 3 == 1 then
					local qx = p + phai * (rong / 2 - 3.4)
					local yx = matDat(qx.X, qx.Y)
					local hx = if kk % 2 == 0 then huong else -huong
					local gocX = CFrame.lookAt(Vector3.new(qx.X, yx, qx.Y), Vector3.new(qx.X + hx.X, yx, qx.Y + hx.Y))
					xeMayDo(m, gocX, MAU_BAT[((kk + 3) % #MAU_BAT) + 1])
					local nk = p + phai * (rong / 2 - 1.2) + huong * 1.2
					local yk = matDat(nk.X, nk.Y)
					nguoi(m, CFrame.lookAt(Vector3.new(nk.X, yk, nk.Y), Vector3.new(q.X, yk, q.Y)), MAU_AO_CHO[((kk + 2) % #MAU_AO_CHO) + 1])
				end
			end
		end
		s += 9
	end
	m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart")
	return m
end

-- tắc dồn vào 2 đầu đoạn bị chặn (xe đến nơi phải quay đầu / rẽ)
local function tacQuanhChan(dam: { any }, doan: number)
	local d = BanDo.doan[doan]
	for _, nut in { d[1], d[2] } do
		for _, j in doanCuaNut[nut] or {} do
			if j ~= doan and (BanDo.doan[j][4] or 3) <= 3 then
				lanVao(dam, nut, j, 80, 0, 80, false, 4)
			end
		end
	end
end

local function capNhatSuCo(gio: number, ngay: number, dam: { any }, nghen: { any }, can: { [string]: () -> Model })
	local T = workspace:GetServerTimeNow()
	for i = #suCo, 1, -1 do
		if T >= suCo[i].het then
			table.remove(suCo, i)
		end
	end
	local rng = Random.new()
	-- 🚗 ô tô chết máy / 🛺 ba gác đổ hàng / 🔧 thủng lốp: trung bình ~1 vụ mới mỗi 70 giây, tối đa 3 vụ cùng lúc
	if dangCo("OtoChetMay") + dangCo("BaGac") + dangCo("ThungLop") < 3 and rng:NextNumber() < 0.07 and #ungVienXe > 0 then
		local doan = chonDoan(ungVienXe, rng)
		if doan then
			local d = BanDo.doan[doan]
			local h = if d[5] == 1 then 1 elseif d[5] == -1 then -1 elseif rng:NextNumber() < 0.5 then 1 else -1
			local L = doDai(doan)
			local r = rng:NextNumber()
			local rongDu = (d[7] or 20) >= 18 -- ô tô / ba gác chỉ ở đường đủ rộng cho xe khác lách qua
			if rongDu and r < 0.45 then
				themSuCo("OtoChetMay", doan, L * rng:NextNumber(0.3, 0.7), h, T + rng:NextNumber(240, 360))
			elseif rongDu and r < 0.7 then
				themSuCo("BaGac", doan, L * rng:NextNumber(0.3, 0.7), h, T + rng:NextNumber(180, 300))
			else
				themSuCo("ThungLop", doan, L * rng:NextNumber(0.3, 0.7), h, T + rng:NextNumber(120, 240))
			end
		end
	end
	-- 🚧 đào đường: mỗi ngày game ~70% có 1 chỗ, bắt đầu 07–12 giờ, tới 19:00
	if gio >= 7 and gio < 19 and not daDaoNgay[ngay] and #ungVienChan > 0 then
		local r = Random.new(ngay * 13 + 5)
		local co = r:NextNumber() < 0.7
		local batDau = 7 + r:NextNumber() * 5
		if not co then
			daDaoNgay[ngay] = true
		elseif gio >= batDau then
			daDaoNgay[ngay] = true
			local doan = chonDoan(ungVienChan, r)
			if doan then
				themSuCo("DaoDuong", doan, doDai(doan) / 2, 0, T + giayTheoGio(19 - gio))
			end
		end
	end
	-- 🌊 ngập: khi mưa và 4 phút sau khi tạnh. 🌳 cây đổ: lúc vừa tạnh (60%)
	local mua = DongHo.DangMua()
	if dangMuaCu and not mua then
		tanhLuc = T
		if rng:NextNumber() < 0.6 and #ungVienChan > 0 then
			local doan = chonDoan(ungVienChan, rng)
			if doan then
				themSuCo("CayDo", doan, doDai(doan) / 2, 0, T + rng:NextNumber(360, 600))
			end
		end
	end
	dangMuaCu = mua
	local ngap = mua or (T - tanhLuc) < NGAP_SAU_TANH
	if ngap and dangCo("Ngap") == 0 then
		for _, doan in doanNgap do
			if not TacDuong.BiChan(doan) then
				local L = doDai(doan)
				local dai = math.min(L * 0.6, 80)
				themSuCo("Ngap", doan, L / 2, 0, math.huge, L / 2 - dai / 2, L / 2 + dai / 2)
			end
		end
	elseif not ngap then
		for i = #suCo, 1, -1 do
			if suCo[i].loai == "Ngap" and not suCo[i].thu then
				table.remove(suCo, i)
			end
		end
	end
	-- 🧺 chợ họp 05:00–08:00
	local choHop = gio >= 5 and gio < 8
	if choHop and dangCo("ChoHop") == 0 then
		for _, doan in doanCho do
			themSuCo("ChoHop", doan, doDai(doan) / 2, 0, T + giayTheoGio(8 - gio))
		end
	elseif not choHop then
		for i = #suCo, 1, -1 do
			if suCo[i].loai == "ChoHop" and not suCo[i].thu then
				table.remove(suCo, i)
			end
		end
	end

	-- đổi sự cố thành đám tắc + điểm nghẽn + vật dựng
	local daGhimCho = false
	for _, sc in suCo do
		local doan, s, h = sc.doan, sc.s, sc.h
		local L = doDai(doan)
		local p = diemTai(doan, s)
		local ten = tenPho(doan)
		if sc.loai == "OtoChetMay" or sc.loai == "BaGac" or sc.loai == "ThungLop" then
			-- tắc phía sau chỗ chắn (theo chiều đi h): gan = "Tắc" (0 nếu chỉ Đông), xa = "Đông"; chiều ngược lại hơi đông
			local gan, xa, nguoc = 0, 18, 0
			if sc.loai == "OtoChetMay" then
				gan, xa, nguoc = 125, 320, 90
			elseif sc.loai == "BaGac" then
				gan, xa, nguoc = 100, 250, 105
			end
			local function damSau(muc: number, dai: number)
				if dai <= 0 then
					return
				end
				if h == 1 then
					table.insert(dam, { doan = doan, h = 1, s0 = math.max(0, s - dai), s1 = math.min(L, s + 8), m = muc })
				else
					table.insert(dam, { doan = doan, h = -1, s0 = math.max(0, s - 8), s1 = math.min(L, s + dai), m = muc })
				end
			end
			damSau(1, xa)
			damSau(2, gan)
			local d = BanDo.doan[doan]
			if nguoc > 0 and (d[5] == 0 or d[5] == nil) then
				table.insert(dam, { doan = doan, h = -h, s0 = math.max(0, s - nguoc / 2), s1 = math.min(L, s + nguoc / 2), m = 1 })
			end
			-- tắc lan sang đoạn phía sau nếu chỗ chắn gần đầu phố
			local conSau = if h == 1 then s else L - s
			if gan > conSau + 10 then
				local nutSau = if h == 1 then d[1] else d[2]
				for _, j in doanCuaNut[nutSau] or {} do
					local dj = BanDo.doan[j]
					if j ~= doan and dj[3] == d[3] then
						lanVao(dam, nutSau, j, gan - conSau, 0, gan - conSau, false, 4)
					end
				end
			end
			table.insert(nghen, { x = p.X, z = p.Y, loai = sc.loai, ten = ten })
			can[sc.khoa] = function()
				if sc.loai == "OtoChetMay" then
					return dungOtoChetMay(doan, s, h)
				elseif sc.loai == "BaGac" then
					return dungBaGac(doan, s, h)
				end
				return dungThungLop(doan, s, h)
			end
		elseif sc.loai == "DaoDuong" or sc.loai == "CayDo" then
			table.insert(dam, { doan = doan, h = 0, s0 = 0, s1 = L, m = TacDuong.CHAN })
			tacQuanhChan(dam, doan)
			table.insert(nghen, { x = p.X, z = p.Y, loai = sc.loai, ten = ten })
			can[sc.khoa] = function()
				return if sc.loai == "DaoDuong" then dungDaoDuong(doan) else dungCayDo(doan)
			end
		elseif sc.loai == "Ngap" then
			local s0, s1 = sc.s0 :: number, sc.s1 :: number
			table.insert(dam, { doan = doan, h = 0, s0 = s0, s1 = s1, m = 2 })
			table.insert(nghen, { x = p.X, z = p.Y, loai = "Ngap", ten = ten })
			can[sc.khoa] = function()
				return dungNgap(doan, s0, s1)
			end
		elseif sc.loai == "ChoHop" then
			local s0, s1 = haiDau(doan)
			table.insert(dam, { doan = doan, h = 0, s0 = s0, s1 = s1, m = 2 })
			if not daGhimCho then
				daGhimCho = true
				table.insert(nghen, { x = p.X, z = p.Y, loai = "ChoHop", ten = "quanh chợ Đồng Xuân" })
			end
			can[sc.khoa] = function()
				return dungChoHop(doan)
			end
		end
	end
end

local THU_GIAY = 900 -- sự cố thử giữ 15 phút (đủ thời gian lái tới xem)
-- công cụ thử trong Studio: ép 1 sự cố xuất hiện ngay ở chỗ gần vị trí p (Vector3)
function GiaoThong._ThuSuCo(loai: string, p: Vector3?): string
	local T = workspace:GetServerTimeNow()
	local ds = if loai == "DaoDuong" or loai == "CayDo" then ungVienChan else ungVienXe
	local tot, kc = nil :: number?, math.huge
	for _, i in ds do
		if not doanDaDung(i) and (loai ~= "ChoHop" or doDai(i) >= 100)
			and ((loai ~= "OtoChetMay" and loai ~= "BaGac") or (BanDo.doan[i][7] or 20) >= 18) then
			local L = doDai(i)
			local d = if p then (diemTai(i, L / 2) - Vector2.new(p.X, p.Z)).Magnitude else math.random()
			if d < kc then
				tot, kc = i, d
			end
		end
	end
	if not tot then
		return "không tìm được đoạn"
	end
	local L = doDai(tot)
	local h = if BanDo.doan[tot][5] == -1 then -1 else 1
	if loai == "Ngap" then
		themSuCo("Ngap", tot, L / 2, 0, T + THU_GIAY, L * 0.2, L * 0.8, true)
	elseif loai == "ChoHop" then
		themSuCo("ChoHop", tot, L / 2, 0, T + THU_GIAY, nil, nil, true)
	else
		themSuCo(loai, tot, L / 2, if loai == "DaoDuong" or loai == "CayDo" then 0 else h, T + THU_GIAY, nil, nil, true)
	end
	return loai .. " ở " .. tenPho(tot) .. string.format(" (%.0f, %.0f)", diemTai(tot, L / 2).X, diemTai(tot, L / 2).Y)
end

local function tinh()
	local gio = DongHo.Gio()
	local ngay = ngayGame()
	local dam: { any } = {}
	local nghen: { any } = {}
	local can: { [string]: () -> Model } = {}

	-- 1) giờ cao điểm: tắc lan từ ngã tư có đèn
	for _, cd in CAO_DIEM do
		local r = doDam(gio, cd.tu, cd.den)
		if r > 0 and #nutDen > 0 then
			local rng = Random.new(ngay * 31 + cd.ma)
			local ds = table.clone(nutDen)
			for k = #ds, 2, -1 do
				local j = rng:NextInteger(1, k)
				ds[k], ds[j] = ds[j], ds[k]
			end
			local tong = cd.dai * r
			for k = 1, math.min(cd.so, #ds) do
				local n = ds[k]
				for _, i in doanCuaNut[n] or {} do
					if (BanDo.doan[i][4] or 3) <= 3 then
						lanVao(dam, n, i, tong, 0, tong, cd.tacCung, 0)
					end
				end
				local nut = BanDo.nut[n]
				table.insert(nghen, { x = nut[1], z = nut[2], loai = "CaoDiem", ten = tenNgaTu(n) })
			end
		end
	end

	-- 2) xe tải đỗ bốc hàng trên phố nhỏ phố cổ
	if gio >= XE_TAI.tu and gio < XE_TAI.den and #phoNho > 0 then
		local khung = math.floor((gio - XE_TAI.tu) / ((XE_TAI.den - XE_TAI.tu) / 3))
		local rng = Random.new(ngay * 97 + khung)
		for k = 1, XE_TAI.so do
			local doan = phoNho[rng:NextInteger(1, #phoNho)]
			local d = BanDo.doan[doan]
			local L = doDai(doan)
			local s = L * rng:NextNumber(0.35, 0.65)
			local h = if d[5] == 1 then 1 elseif d[5] == -1 then -1 elseif rng:NextNumber() < 0.5 then 1 else -1
			-- tắc phía sau xe tải (cùng chiều làn), chiều ngược lại hơi đông
			local tu, den
			if h == 1 then
				tu, den = math.max(0, s - XE_TAI.sau), s + 6
				table.insert(dam, { doan = doan, h = 1, s0 = math.max(0, s - XE_TAI.gan), s1 = s + 6, m = 2 })
			else
				tu, den = s - 6, math.min(L, s + XE_TAI.sau)
				table.insert(dam, { doan = doan, h = -1, s0 = s - 6, s1 = math.min(L, s + XE_TAI.gan), m = 2 })
			end
			table.insert(dam, { doan = doan, h = h, s0 = tu, s1 = den, m = 1 })
			if d[5] == 0 or d[5] == nil then
				table.insert(dam, { doan = doan, h = -h, s0 = math.max(0, s - 35), s1 = math.min(L, s + 35), m = 1 })
			end
			local p = diemTai(doan, s)
			local ten = BanDo.ten[d[3]] or ""
			table.insert(nghen, { x = p.X, z = p.Y, loai = "XeTai", ten = if ten ~= "" then ("phố " .. ten) else "phố nhỏ" })
			can[string.format("XeTai_%d_%d_%d", ngay, khung, k)] = function()
				return dungXeTai(doan, s, h)
			end
		end
	end

	-- 3) tan trường: phụ huynh đỗ xe chờ đón trước cổng
	for _, w in TAN_TRUONG do
		if gio >= w[1] and gio < w[2] then
			for k, tr in truongHoc do
				local doan, s, _, kc = TacDuong.ViTri(Vector3.new(tr.x, 0, tr.z))
				if doan and kc < 45 and (BanDo.doan[doan][4] or 3) <= 3 then
					local L = doDai(doan)
					table.insert(dam, { doan = doan, h = 0, s0 = math.max(0, s - 130), s1 = math.min(L, s + 130), m = 1 })
					table.insert(dam, { doan = doan, h = 0, s0 = math.max(0, s - 45), s1 = math.min(L, s + 45), m = 2 })
					table.insert(nghen, { x = tr.x, z = tr.z, loai = "TanTruong", ten = tr.ten })
					local dd, ss = doan, s
					can[string.format("TanTruong_%d_%d", k, math.floor(w[1]))] = function()
						return dungPhuHuynh(dd, ss)
					end
				end
			end
		end
	end

	-- 4.3 (#126): sự cố giao thông
	capNhatSuCo(gio, ngay, dam, nghen, can)

	TacDuong._Dat(dam, nghen)
	dongBoVat(can)
end

local daBatDau = false
function GiaoThong.BatDau()
	if daBatDau then
		return
	end
	daBatDau = true
	local f = Instance.new("Folder")
	f.Name = "SuCoGiaoThong"
	f.Parent = workspace
	thuMuc = f
	napNutDen()
	task.spawn(function()
		while true do
			local ok, loi = pcall(tinh)
			if not ok then
				warn("[GiaoThong] " .. tostring(loi))
			end
			task.wait(CHU_KY)
		end
	end)
	-- công cụ thử Studio (lệnh chạy ở thanh lệnh là VM riêng nên gọi qua BindableFunction):
	-- ServerStorage._GiaoThong:Invoke("DaoDuong" | "CayDo" | "Ngap" | "ChoHop" | "OtoChetMay" | "BaGac" | "ThungLop", x, z)
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_GiaoThong"
		bf.OnInvoke = function(loai: string, x: number?, z: number?)
			local kq = GiaoThong._ThuSuCo(loai, if x and z then Vector3.new(x, 0, z) else nil)
			pcall(tinh)
			return kq
		end
		bf.Parent = game:GetService("ServerStorage")
	end
	print(string.format("[GiaoThong] %d ngã tư có đèn làm điểm nghẽn cao điểm · %d trường · %d phố nhỏ cho xe tải · sự cố: %d phố chặn được, %d đoạn ngập, %d đoạn chợ họp",
		#nutDen, #truongHoc, #phoNho, #ungVienChan, #doanNgap, #doanCho))
end

-- công cụ thử Studio
function GiaoThong._TinhNgay()
	tinh()
end

return GiaoThong
