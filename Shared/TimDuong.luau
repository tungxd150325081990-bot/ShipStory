--!strict
-- TimDuong (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server (bước 3.5, #87)
-- Tìm đường TỐI ƯU CHO TÀI XẾ trên mạng lưới đường Khu 1 (Shared/BanDoKhu1), tách ra từ công cụ lái thử (#62):
--   • mỗi đoạn tính theo tốc độ đi được (≈ 80% giới hạn của phố, ngõ chậm hơn) → ưu tiên đường lớn;
--   • phạt thời gian khi rẽ: đi thẳng 0 · rẽ nhẹ 2 giây · rẽ phải 4 · rẽ trái 7 · quay đầu 25;
--   • phạt 12 giây nếu phải quay đầu ngay từ chỗ đang đứng; tôn trọng phố một chiều (#65).
-- Client dùng để vẽ tuyến + chỉ đường; server (OrderService, bước 3.6) dùng để tính quãng đường và thời gian cho phép
-- của đơn theo đường đi thật — client không tự báo quãng đường.

local Shared = script.Parent
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any

export type DiemTuyen = { p: Vector2, ten: string }
export type KetQua = {
	diem: { DiemTuyen }, -- polyline tuyến (điểm đầu = chỗ đứng), kèm tên phố từng đoạn
	dai: number, -- tổng chiều dài (studs)
	giay: number, -- thời gian dự kiến (giây, đã tính tắc nếu Shared/TacDuong đã nạp; chưa tính đèn đỏ)
	diemDen: Vector2, -- điểm đến đã chiếu lên đường
	loiGia: string?, -- 4.4 (#127): mã ngõ cụt nếu tuyến đi qua "lối tắt giả" (app tưởng ngõ thông)
}

local TimDuong = {}
-- 4.2 (#125): hàm (doan, xuoi) → hệ số thời gian ≥ 1 do tắc; Shared/TacDuong gắn vào khi được nạp (tránh nạp vòng)
TimDuong.HeSoCanh = nil :: ((number, boolean) -> number)?

-- ===================== DỰNG ĐỒ THỊ (1 lần khi nạp module) =====================
local diemDoan: { [number]: { Vector2 } } = {} -- polyline mỗi đoạn theo chiều a → b
local tichLuyDoan: { [number]: { number } } = {} -- độ dài cộng dồn tới từng điểm
do
	local nut = BanDo.nut
	for i, d in BanDo.doan do
		local ds = { Vector2.new(nut[d[1]][1], nut[d[1]][2]) }
		local dv = d[9] or {}
		for k = 1, #dv - 1, 2 do
			table.insert(ds, Vector2.new(dv[k], dv[k + 1]))
		end
		table.insert(ds, Vector2.new(nut[d[2]][1], nut[d[2]][2]))
		local tl = { 0 }
		for k = 2, #ds do
			tl[k] = tl[k - 1] + (ds[k] - ds[k - 1]).Magnitude
		end
		diemDoan[i], tichLuyDoan[i] = ds, tl
	end
end
TimDuong.DiemDoan = diemDoan
TimDuong.TichLuyDoan = tichLuyDoan

-- chiếu một điểm lên mạng đường: (chỉ số đoạn, quãng đường từ đầu a, điểm chiếu)
function TimDuong.ChieuLenDuong(p: Vector2): (number, number, Vector2)
	local totDoan, totS, totP, totK = 1, 0, p, math.huge
	for i, ds in diemDoan do
		local tl = tichLuyDoan[i]
		for k = 1, #ds - 1 do
			local a, b = ds[k], ds[k + 1]
			local ab = b - a
			local L2 = ab:Dot(ab)
			local t = if L2 > 0 then math.clamp((p - a):Dot(ab) / L2, 0, 1) else 0
			local q = a + ab * t
			local kc = (p - q).Magnitude
			if kc < totK then
				totK, totDoan, totS, totP = kc, i, tl[k] + math.sqrt(L2) * t, q
			end
		end
	end
	return totDoan, totS, totP
end
local chieuLenDuong = TimDuong.ChieuLenDuong

-- phần polyline của đoạn i từ quãng s1 tới s2 (s1 > s2 = đi ngược b → a)
local function phanDoan(i: number, s1: number, s2: number): { Vector2 }
	local ds, tl = diemDoan[i], tichLuyDoan[i]
	local function diemTai(s: number): Vector2
		for k = 1, #ds - 1 do
			if s <= tl[k + 1] then
				local L = tl[k + 1] - tl[k]
				return if L > 0 then ds[k]:Lerp(ds[k + 1], (s - tl[k]) / L) else ds[k]
			end
		end
		return ds[#ds]
	end
	local kq = { diemTai(s1) }
	if s1 <= s2 then
		for k = 1, #ds do
			if tl[k] > s1 and tl[k] < s2 then
				table.insert(kq, ds[k])
			end
		end
	else
		for k = #ds, 1, -1 do
			if tl[k] < s1 and tl[k] > s2 then
				table.insert(kq, ds[k])
			end
		end
	end
	table.insert(kq, diemTai(s2))
	return kq
end

-- tốc độ đi được trên đoạn i (studs/giây)
local function tocDoDoan(i: number): number
	local d = BanDo.doan[i]
	local v = DonVi.KmhSangStudsGiay(math.min(d[6] or 30, 60)) * 0.8 -- chạy trung bình ~80% giới hạn
	if (d[4] or 3) >= 4 then
		v *= 0.8 -- ngõ hẹp, đông người: chậm hơn
	end
	return math.max(v, 4)
end
TimDuong.TocDoDoan = tocDoDoan

-- cạnh có hướng (≈ 1.200 cạnh) để biết góc rẽ ở mỗi ngã tư
type CanhHuong = { tu: number, toi: number, doan: number, xuoi: boolean, dai: number, giay: number, dauRa: Vector2, cuoiVao: Vector2 }
local dsCanh: { CanhHuong } = {}
local canhRa: { [number]: { number } } = {}
for i, d in BanDo.doan do
	local ds = diemDoan[i]
	local L = tichLuyDoan[i][#tichLuyDoan[i]]
	local n = #ds
	local giay = L / tocDoDoan(i)
	local function huong(a: Vector2, b: Vector2): Vector2
		local v = b - a
		return if v.Magnitude > 0.01 then v.Unit else Vector2.new(1, 0)
	end
	if d[5] ~= -1 then
		table.insert(dsCanh, { tu = d[1], toi = d[2], doan = i, xuoi = true, dai = L, giay = giay, dauRa = huong(ds[1], ds[2]), cuoiVao = huong(ds[n - 1], ds[n]) })
		canhRa[d[1]] = canhRa[d[1]] or {}
		table.insert(canhRa[d[1]], #dsCanh)
	end
	if d[5] ~= 1 then
		table.insert(dsCanh, { tu = d[2], toi = d[1], doan = i, xuoi = false, dai = L, giay = giay, dauRa = huong(ds[n], ds[n - 1]), cuoiVao = huong(ds[2], ds[1]) })
		canhRa[d[2]] = canhRa[d[2]] or {}
		table.insert(canhRa[d[2]], #dsCanh)
	end
end

local function phatRe(vao: Vector2, ra: Vector2): number
	local goc = math.deg(math.atan2(vao.X * ra.Y - vao.Y * ra.X, vao:Dot(ra))) -- dương = rẽ phải
	local g = math.abs(goc)
	if g < 30 then
		return 0
	elseif g > 150 then
		return 25
	elseif g < 60 then
		return 2
	elseif goc > 0 then
		return 4
	else
		return 7
	end
end

-- hướng của đoạn i tại quãng s (theo chiều a → b)
local function huongTai(i: number, s: number): Vector2
	local ds, tl = diemDoan[i], tichLuyDoan[i]
	for k = 1, #ds - 1 do
		if s <= tl[k + 1] or k == #ds - 1 then
			local v = ds[k + 1] - ds[k]
			return if v.Magnitude > 0.01 then v.Unit else Vector2.new(1, 0)
		end
	end
	return Vector2.new(1, 0)
end

-- ===================== TÌM ĐƯỜNG =====================
-- tu / den: toạ độ (x, z); huongXe: hướng mũi xe (để phạt quay đầu), nil = đi bộ / không quan tâm
-- canhGia (4.4, #127): các "lối tắt giả" từ cuối ngõ cụt sang phố bên kia (Shared/NgoCut.CanhGia) — chỉ dùng khi
-- đơn bị dính ngõ cụt; mỗi phần tử { ma, tu, toi, pA, pB, ten, giay }
local GIA = 1000000 -- mã trạng thái của lối tắt giả: GIA + thứ tự
function TimDuong.Tim(tu: Vector2, den: Vector2, huongXe: Vector2?, canhGia: { any }?): KetQua?
	local giaRa: { [number]: { number } } = {}
	if canhGia then
		for k, g in canhGia do
			giaRa[g.tu] = giaRa[g.tu] or {}
			table.insert(giaRa[g.tu], k)
		end
	end
	local dA, sA = chieuLenDuong(tu)
	local dB, sB, pB = chieuLenDuong(den)
	local doanA, doanB = BanDo.doan[dA], BanDo.doan[dB]
	local LA, LB = tichLuyDoan[dA][#tichLuyDoan[dA]], tichLuyDoan[dB][#tichLuyDoan[dB]]
	local vA, vB = tocDoDoan(dA), tocDoDoan(dB)
	local hA = huongTai(dA, sA)
	local function phatQuayDau(h: Vector2): number
		return if huongXe and huongXe:Dot(h) < -0.3 then 12 else 0
	end
	-- trạng thái = cạnh có hướng đã đi hết (tới nút cuối). 2 cạnh ảo đầu tiên: từ chỗ đứng đi về b / về a
	local chiPhi: { [number]: number } = {}
	local truoc: { [number]: number } = {}
	local vaoCuoi: { [number]: Vector2 } = {}
	local nutCuoi: { [number]: number } = {}
	local xong: { [number]: boolean } = {}
	local AO_B, AO_A = -1, -2
	if doanA[5] ~= -1 then
		chiPhi[AO_B] = (LA - sA) / vA + phatQuayDau(hA)
		truoc[AO_B] = 0
		nutCuoi[AO_B] = doanA[2]
		vaoCuoi[AO_B] = huongTai(dA, LA)
	end
	if doanA[5] ~= 1 then
		chiPhi[AO_A] = sA / vA + phatQuayDau(-hA)
		truoc[AO_A] = 0
		nutCuoi[AO_A] = doanA[1]
		vaoCuoi[AO_A] = -huongTai(dA, 0)
	end
	local tot, totTu = math.huge, nil :: number?
	-- đi thẳng trong cùng một đoạn
	local thang = dA == dB and ((sB >= sA and doanA[5] ~= -1) or (sB < sA and doanA[5] ~= 1))
	if thang then
		local h = if sB >= sA then hA else -hA
		tot, totTu = math.abs(sB - sA) / vA + phatQuayDau(h), 0
	end
	while true do
		local u, best = nil :: number?, math.huge
		for k, v in chiPhi do
			if not xong[k] and v < best then
				u, best = k, v
			end
		end
		if not u or best >= tot then
			break
		end
		xong[u] = true
		local n = nutCuoi[u]
		local vao = vaoCuoi[u]
		if n == doanB[1] and doanB[5] ~= -1 then
			local c = best + phatRe(vao, huongTai(dB, 0)) + sB / vB
			if c < tot then
				tot, totTu = c, u
			end
		end
		if n == doanB[2] and doanB[5] ~= 1 then
			local c = best + phatRe(vao, -huongTai(dB, LB)) + (LB - sB) / vB
			if c < tot then
				tot, totTu = c, u
			end
		end
		for _, id in canhRa[n] or {} do
			local e = dsCanh[id]
			-- 4.2 (#125): đoạn đang tắc thì tốn thời gian hơn → tự chọn đường tránh (hệ số do Shared/TacDuong gắn vào)
			local hs = if TimDuong.HeSoCanh then TimDuong.HeSoCanh(e.doan, e.xuoi) else 1
			local c = best + phatRe(vao, e.dauRa) + e.giay * hs
			if not chiPhi[id] or c < chiPhi[id] then
				chiPhi[id] = c
				truoc[id] = u
				nutCuoi[id] = e.toi
				vaoCuoi[id] = e.cuoiVao
			end
		end
		if canhGia then
			for _, k in giaRa[n] or {} do
				local g = canhGia[k]
				local huongG = (g.pB - g.pA)
				huongG = if huongG.Magnitude > 0.01 then huongG.Unit else Vector2.new(1, 0)
				local id = GIA + k
				local c = best + phatRe(vao, huongG) + g.giay
				if not chiPhi[id] or c < chiPhi[id] then
					chiPhi[id] = c
					truoc[id] = u
					nutCuoi[id] = g.toi
					vaoCuoi[id] = huongG
				end
			end
		end
	end
	if not totTu then
		return nil
	end
	-- dựng lại tuyến
	local moi: { DiemTuyen } = {}
	local loiGia: string? = nil
	local function them(ds: { Vector2 }, ten: string)
		for _, p in ds do
			if #moi == 0 or (moi[#moi].p - p).Magnitude > 0.5 then
				table.insert(moi, { p = p, ten = ten })
			end
		end
	end
	local function tenDoan(i: number): string
		local t = BanDo.ten[BanDo.doan[i][3]]
		return if t and t ~= "" then t else "đường không tên"
	end
	if totTu == 0 then
		them(phanDoan(dA, sA, sB), tenDoan(dA))
	else
		local chuoi: { number } = {}
		local k: number? = totTu
		while k and k ~= 0 do
			table.insert(chuoi, 1, k)
			k = truoc[k]
		end
		for _, id in chuoi do
			if id == AO_B then
				them(phanDoan(dA, sA, LA), tenDoan(dA))
			elseif id == AO_A then
				them(phanDoan(dA, sA, 0), tenDoan(dA))
			elseif id >= GIA and canhGia then
				local g = canhGia[id - GIA]
				them({ g.pA, g.pB }, g.ten)
				loiGia = g.ma
			else
				local e = dsCanh[id]
				local L = e.dai
				them(if e.xuoi then phanDoan(e.doan, 0, L) else phanDoan(e.doan, L, 0), tenDoan(e.doan))
			end
		end
		local nCuoi = nutCuoi[totTu :: number]
		them(phanDoan(dB, if nCuoi == doanB[1] then 0 else LB, sB), tenDoan(dB))
	end
	table.insert(moi, 1, { p = tu, ten = moi[1] and moi[1].ten or "" })
	local dai = 0
	for k = 2, #moi do
		dai += (moi[k].p - moi[k - 1].p).Magnitude
	end
	return { diem = moi, dai = dai, giay = tot, diemDen = pB, loiGia = loiGia }
end

return TimDuong
