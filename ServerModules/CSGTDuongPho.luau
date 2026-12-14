--!strict
-- ============================================================================
-- Explorer: ServerStorage/ServerModules/CSGTDuongPho      (ModuleScript) — CHỈ SERVER
-- Bước 4.10 Phần 2 – tra nhanh "người chơi đang ở đoạn đường nào / gần ngã tư
-- có đèn nào". Chỉ chạy trên server.
--
-- Dữ liệu đã được CSGTCauNoi chuẩn hoá (đơn vị studs, mặt phẳng XZ).
-- Lưới ô 64 studs: mỗi lần tra chỉ xét vài đoạn quanh người chơi, không duyệt
-- hết 587 đoạn → nhẹ cho server.
-- ============================================================================

export type Doan = {
	Ma: string,
	A: Vector3, -- đầu đoạn (Y = 0)
	B: Vector3, -- cuối đoạn; đường một chiều thì chiều cho phép là A → B
	GioiHanKmh: number,
	MotChieu: boolean,
	LaNgo: boolean,
	TenPho: string,
	Rong: number, -- Sửa 11/12 (soát lại): bề rộng lòng đường (studs, BanDoKhu1 cột 7) → bán kính tìm theo bề rộng
}

export type NutDen = {
	Ma: string,
	ViTri: Vector3, -- tâm ngã tư (Y = 0)
	BanKinh: number, -- Sửa 11/12 (soát lại): bán kính LÒNG ngã tư (rongNut/2), vào tới đây mới xét vượt đèn
	BanKinhVach: number, -- Sửa 11/12 (soát lại): bán kính vạch dừng = chỗ xe NPC dừng (rongNut/2 + 3)
	TrucChinh: Vector3, -- hướng trục chính, để chia 2 nhóm đèn
}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Luat = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CSGTLuatChung") :: ModuleScript)

local M = {}

local O = 64 -- cạnh 1 ô lưới (studs)

local oDoan: { [number]: { Doan } } = {}
local theoMa: { [string]: Doan } = {} -- Sửa 11/12 (soát lại): mã đoạn BanDoKhu1 → 1 đoạn con (cùng giới hạn, tên phố)
local oNut: { [number]: { NutDen } } = {}
local daNap = false
local soDoan = 0
local soNut = 0

local function khoa(ix: number, iz: number): number
	-- gộp 2 chỉ số ô thành 1 số (bản đồ Khu 1 nhỏ hơn ±60.000 studs)
	return (ix + 1000) * 2000 + (iz + 1000)
end

local function themVaoO(bang: { [number]: { any } }, ix: number, iz: number, v: any)
	local k = khoa(ix, iz)
	local ds = bang[k]
	if ds == nil then
		ds = {}
		bang[k] = ds
	end
	table.insert(ds, v)
end

local function phang(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Khoảng cách từ điểm p tới đoạn AB (trên mặt phẳng XZ) và tham số t (0..1)
function M.KhoangCachDoan(p: Vector3, a: Vector3, b: Vector3): (number, number)
	local ab = b - a
	local dai2 = ab:Dot(ab)
	if dai2 < 1e-6 then
		return (p - a).Magnitude, 0
	end
	local t = math.clamp((p - a):Dot(ab) / dai2, 0, 1)
	return (p - (a + ab * t)).Magnitude, t
end

function M.Nap(dsDoan: { Doan }, dsNut: { NutDen })
	table.clear(oDoan)
	table.clear(oNut)
	table.clear(theoMa)
	soDoan = 0
	soNut = 0
	for _, d in dsDoan do
		d.A = phang(d.A)
		d.B = phang(d.B)
		if theoMa[d.Ma] == nil then
			theoMa[d.Ma] = d
		end
		-- thêm đoạn vào mọi ô mà khung bao của nó đi qua (nới thêm 1 ô)
		local x0 = math.floor(math.min(d.A.X, d.B.X) / O) - 1
		local x1 = math.floor(math.max(d.A.X, d.B.X) / O) + 1
		local z0 = math.floor(math.min(d.A.Z, d.B.Z) / O) - 1
		local z1 = math.floor(math.max(d.A.Z, d.B.Z) / O) + 1
		for ix = x0, x1 do
			for iz = z0, z1 do
				themVaoO(oDoan, ix, iz, d)
			end
		end
		soDoan += 1
	end
	for _, n in dsNut do
		n.ViTri = phang(n.ViTri)
		local ix = math.floor(n.ViTri.X / O)
		local iz = math.floor(n.ViTri.Z / O)
		local r = math.max(1, math.ceil(n.BanKinhVach / O)) -- sửa 13/12: vòng vạch dừng theo vạch sơn thật có thể tới ~64 studs → nới đủ số ô
		for dx = -r, r do
			for dz = -r, r do
				themVaoO(oNut, ix + dx, iz + dz, n)
			end
		end
		soNut += 1
	end
	daNap = soDoan > 0
end

function M.DaNap(): boolean
	return daNap
end

function M.ThongKe(): (number, number)
	return soDoan, soNut
end

-- Đoạn đường gần nhất trong bán kính toiDa
-- Sửa 11/12 (soát lại):
--   • toiDa = nil → mỗi đoạn có bán kính riêng = nửa bề rộng đoạn + DOAN_THEM_LE (người chạy sát lề đường rộng
--     ~46 studs vẫn thuộc đúng phố, trước đây cố định 20 studs nên lúc bắt lúc không). Truyền số = bán kính chung.
--   • huong (hướng xe đang đi, XZ) → ưu tiên các đoạn đi DỌC theo hướng đó (|cos| ≥ DOAN_SONG_SONG); không có
--     đoạn nào song song (đang rẽ, quay đầu) thì lấy đoạn gần nhất như cũ. Nhờ vậy chạy ngang miệng ngõ không bị
--     khớp nhầm sang đoạn ngõ (30 km/h) chĩa vào lòng phố.
--   • gioiHanCao = true (chỉ dùng cho quá tốc độ) → trong các đoạn song song lấy đoạn có GIỚI HẠN CAO NHẤT
--     (ngõ/phố nhỏ chạy dọc sát phố lớn, nhánh rẽ chéo ở ngã ba): nghi ngờ thì có lợi cho người chơi.
-- Trả về: đoạn, khoảng cách, tham số t trên đoạn
function M.DoanGan(pos: Vector3, toiDa: number?, huong: Vector3?, gioiHanCao: boolean?): (Doan?, number, number)
	if not daNap then
		return nil, math.huge, 0
	end
	local p = phang(pos)
	local ds = oDoan[khoa(math.floor(p.X / O), math.floor(p.Z / O))]
	if ds == nil then
		return nil, math.huge, 0
	end
	local h: Vector3? = nil
	if huong then
		local hp = phang(huong)
		if hp.Magnitude > 1e-3 then
			h = hp.Unit
		end
	end
	local tot: Doan? = nil -- gần nhất (bất kể hướng)
	local kcTot = math.huge
	local tTot = 0
	local kcGanNhat = math.huge -- để trả khoảng cách khi không có đoạn nào trong bán kính
	local song: Doan? = nil -- đoạn song song được chọn
	local kcSong = math.huge
	local tSong = 0
	for _, d in ds do
		local kc, t = M.KhoangCachDoan(p, d.A, d.B)
		if kc < kcGanNhat then
			kcGanNhat = kc
		end
		local banKinh = toiDa or (d.Rong / 2 + Luat.DOAN_THEM_LE)
		if kc > banKinh then
			continue
		end
		if kc < kcTot then
			tot, kcTot, tTot = d, kc, t
		end
		if h then
			local ab = d.B - d.A
			if ab.Magnitude > 1e-3 and math.abs(ab.Unit:Dot(h)) >= Luat.DOAN_SONG_SONG then
				local hon = false
				if song == nil then
					hon = true
				elseif gioiHanCao and d.GioiHanKmh ~= (song :: Doan).GioiHanKmh then
					hon = d.GioiHanKmh > (song :: Doan).GioiHanKmh
				else
					hon = kc < kcSong
				end
				if hon then
					song, kcSong, tSong = d, kc, t
				end
			end
		end
	end
	if song then
		return song, kcSong, tSong
	end
	if tot == nil then
		return nil, kcGanNhat, 0
	end
	return tot, kcTot, tTot
end

-- Sửa 11/12 (soát lại): đoạn theo mã đoạn BanDoKhu1 (chốt CSGT ghi sẵn mã đoạn của chính nó, CSGTKhu1.chot cột 2)
function M.DoanTheoMa(ma: string): Doan?
	return theoMa[ma]
end

-- Ngã tư có đèn gần nhất mà người chơi đang ở trong VÒNG VẠCH DỪNG (BanKinhVach) của nó.
-- Sửa 11/12 (soát lại): trả thêm khoảng cách tới tâm để biết đã vào LÒNG ngã tư chưa (kc ≤ BanKinh).
function M.NutDenGan(pos: Vector3): (NutDen?, number)
	if not daNap then
		return nil, math.huge
	end
	local p = phang(pos)
	local ds = oNut[khoa(math.floor(p.X / O), math.floor(p.Z / O))]
	if ds == nil then
		return nil, math.huge
	end
	local tot: NutDen? = nil
	local kcTot = math.huge
	for _, n in ds do
		local kc = (p - n.ViTri).Magnitude
		if kc <= n.BanKinhVach and kc < kcTot then
			tot, kcTot = n, kc
		end
	end
	return tot, kcTot
end

return M
