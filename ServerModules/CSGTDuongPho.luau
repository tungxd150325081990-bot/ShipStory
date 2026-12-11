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
}

export type NutDen = {
	Ma: string,
	ViTri: Vector3, -- tâm ngã tư (Y = 0)
	BanKinh: number,
	TrucChinh: Vector3, -- hướng trục chính, để chia 2 nhóm đèn
}

local M = {}

local O = 64 -- cạnh 1 ô lưới (studs)

local oDoan: { [number]: { Doan } } = {}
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
	soDoan = 0
	soNut = 0
	for _, d in dsDoan do
		d.A = phang(d.A)
		d.B = phang(d.B)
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
		for dx = -1, 1 do
			for dz = -1, 1 do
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

-- Đoạn đường gần nhất trong bán kính toiDa (mặc định 20 studs ≈ 5,6 m)
-- Trả về: đoạn, khoảng cách, tham số t trên đoạn
function M.DoanGan(pos: Vector3, toiDa: number?): (Doan?, number, number)
	if not daNap then
		return nil, math.huge, 0
	end
	local p = phang(pos)
	local ds = oDoan[khoa(math.floor(p.X / O), math.floor(p.Z / O))]
	if ds == nil then
		return nil, math.huge, 0
	end
	local gioiHan = toiDa or 20
	local tot: Doan? = nil
	local kcTot = math.huge
	local tTot = 0
	for _, d in ds do
		local kc, t = M.KhoangCachDoan(p, d.A, d.B)
		if kc < kcTot then
			tot, kcTot, tTot = d, kc, t
		end
	end
	if kcTot > gioiHan then
		return nil, kcTot, 0
	end
	return tot, kcTot, tTot
end

-- Ngã tư có đèn mà người chơi đang ở bên trong (trong BanKinh của nút)
function M.NutDenGan(pos: Vector3): NutDen?
	if not daNap then
		return nil
	end
	local p = phang(pos)
	local ds = oNut[khoa(math.floor(p.X / O), math.floor(p.Z / O))]
	if ds == nil then
		return nil
	end
	local tot: NutDen? = nil
	local kcTot = math.huge
	for _, n in ds do
		local kc = (p - n.ViTri).Magnitude
		if kc <= n.BanKinh and kc < kcTot then
			tot, kcTot = n, kc
		end
	end
	return tot
end

return M
