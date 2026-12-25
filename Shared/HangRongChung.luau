--!strict
-- HangRongChung (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server — bước 5.8 Phần 3 + 4 (#157)
-- Bảng số + chỗ đứng của người bán hàng rong.
--   • DS[i]: người bán ở chỗ rao thứ i của AmThanhChung.DIEM_RAO. 8 chỗ bán đồ ăn (có `mon`, mua được, đứng yên ở mép vỉa hè);
--     3 chỗ chỉ để ngắm (đồng nát, chổi) dắt xe đạp đi dọc phố theo `duong`.
--   • Người bán nước cạnh dòng xe tắc (TAC): server chọn chỗ (ServerModules/HangRongTac), gửi xuống bằng Attribute workspace.HangRongTac.
--   • ViTri / ViTriTac tính từ giờ server nên mọi máy (và server) thấy người bán ở cùng một chỗ, không cần gửi vị trí liên tục.
-- Giá do server trừ (ServerModules/NangLuong). Hồi năng lượng = giá / 1.000 × 1,5 như sạp ăn vặt chợ Đồng Xuân (#154).

local Shared = script.Parent
local AT = require(Shared:WaitForChild("AmThanhChung") :: ModuleScript) :: any

export type Mon = { icon: string, ten: string, gia: number, hoi: number }
export type Rong = {
	loai: string, mon: Mon?,
	p: Vector3?, nhin: Vector2?, -- đứng yên: chỗ bày hàng + hướng nhìn (ra lòng đường)
	duong: { Vector2 }?, -- đi dọc phố
}
export type BanTac = { id: number, duong: { Vector2 }, nhin: Vector2 } -- nhin = hướng ra lòng đường

local M = {}

local function mon(icon: string, ten: string, gia: number): Mon
	return { icon = icon, ten = ten, gia = gia, hoi = math.floor(gia / 1000 * 1.5 + 0.5) }
end
M.MON = {
	BanhMi = mon("🥖", "bánh mì", 12000),
	Xoi = mon("🍚", "xôi", 10000),
	BanhBao = mon("🥟", "bánh bao", 12000),
	BongNgo = mon("🍿", "bỏng ngô", 5000),
	HoaQua = mon("🥭", "hoa quả dầm", 10000),
	NuocMia = mon("🥤", "nước mía", 10000),
} :: { [string]: Mon }

M.MA_DIEM = 8000 -- mã điểm mua = 8000 + số thứ tự chỗ rao (điểm phố < 100, sạp chợ ≥ 9000)
M.GIO_TU, M.GIO_DEN = AT.RAO_CAU_HINH.tu, AT.RAO_CAU_HINH.den -- bán đúng giờ có tiếng rao (06:00–21:00)
M.TOC_DI = 2.6 -- studs / giây khi dắt xe đi rao
M.NGHI = 12 -- giây đứng nghỉ ở mỗi đầu đường

local V2 = Vector2.new
-- chỗ đứng dò trong Studio 25/12: mép ngoài vỉa hè (cách lòng đường 1,7 studs), dài 8,4 studs không vướng cột / biển / cây
local function dung(loai: string, x: number, z: number, nx: number, nz: number): Rong
	return { loai = loai, mon = M.MON[loai], p = Vector3.new(x, 4.05, z), nhin = V2(nx, nz) }
end
M.DS = {
	[1] = dung("BanhMi", -230.5, -1015.7, -0.180, 0.984), -- Hàng Bạc
	[2] = dung("HoaQua", -379.6, -803.2, -0.918, 0.396), -- Hàng Đào
	[3] = dung("Xoi", 106.2, -1778.3, -0.227, -0.974), -- Hàng Buồm
	[4] = { loai = "Choi", duong = { V2(-747.7, -170.5), V2(-862.4, -90.2) } }, -- Hàng Gai
	[5] = { loai = "DongNat", duong = { V2(1107.2, 61.5), V2(1139.2, 65.8), V2(1155.4, 65.9), V2(1163.0, 69.0), V2(1245.3, 80.1) } }, -- Lò Sũ
	[6] = dung("BanhBao", 688.3, -439.3, -0.999, 0.034), -- Hàng Bè
	[7] = dung("BongNgo", -1093.4, -2115.0, 0.164, 0.986), -- Hàng Mã
	[8] = dung("BanhMi", -2302.4, 745.7, 0.481, 0.877), -- Hàng Bông
	[9] = { loai = "DongNat", duong = { V2(-1105.7, -963.9), V2(-1244.9, -949.1) } }, -- Hàng Bồ
	[10] = dung("BongNgo", -48.7, -463.7, 1.000, -0.019), -- Đinh Liệt
	[11] = dung("Xoi", -207.6, -2240.1, -0.170, -0.985), -- Hàng Chiếu
} :: { [number]: Rong }

function M.DangBan(gio: number): boolean
	return gio >= M.GIO_TU and gio < M.GIO_DEN
end

-- đi qua đi lại trên 1 đường gấp khúc, nghỉ `nghi` giây ở 2 đầu: (chỗ đứng, hướng đi, đang đi?)
local function diLai(duong: { Vector2 }, toc: number, nghi: number, t: number): (Vector2, Vector2, boolean)
	local dai = 0
	for k = 1, #duong - 1 do
		dai += (duong[k + 1] - duong[k]).Magnitude
	end
	local di = dai / toc
	local u = t % (2 * (di + nghi))
	local xuoi = u < di + nghi
	local v = if xuoi then u else u - di - nghi
	local s = math.min(v * toc, dai)
	if not xuoi then
		s = dai - s
	end
	for k = 1, #duong - 1 do
		local d = duong[k + 1] - duong[k]
		local L = d.Magnitude
		if s <= L or k == #duong - 1 then
			local h = if L > 0 then d / L else V2(1, 0)
			return duong[k] + h * math.clamp(s, 0, L), if xuoi then h else -h, v < di
		end
		s -= L
	end
	return duong[1], V2(1, 0), false
end

-- người bán thứ i lúc t (giờ server): (chỗ đứng trên mặt vỉa hè, hướng nhìn, đang đi?)
function M.ViTri(i: number, t: number): (Vector3, Vector2, boolean)
	local r = M.DS[i]
	if r.p and r.nhin then
		return r.p, r.nhin, false
	end
	local p, h, di = diLai(r.duong :: { Vector2 }, M.TOC_DI, M.NGHI, t + i * 37)
	return Vector3.new(p.X, 4.05, p.Y), h, di
end

-- ===== Người bán nước cạnh dòng xe tắc =====
M.TAC = {
	TOI_DA = 3, -- cả bản đồ
	DAI = 44, -- đi qua lại trong quãng này (studs ≈ 12 m)
	TOC = 2.2,
	NGHI = 9,
	CACH = 150, -- 2 người bán cách nhau ít nhất
	GAN_NGUOI = 700, -- chỉ ra bán ở đám tắc có người chơi trong tầm này
	TAM_MUA = 14, -- client hiện nút khi xe cách người bán chừng này; server cho thêm 3 studs vì trễ mạng
	TOC_DUNG = 2, -- studs / giây: chậm hơn mới tính là xe đang đứng yên
	MON = M.MON.NuocMia,
	-- sửa 25/12 (#158): bấm mua → người bán đi tới cạnh xe, đưa cốc (lúc đó mới trừ tiền), mình cầm lên uống
	TOC_MANG = 5, -- studs / giây lúc mang cốc tới
	CACH_XE = 2.9, -- đứng cách người lái
	DUA = 1.1, -- giây đưa cốc
	NHAN = 0.75, -- cốc sang tay người mua sau chừng này giây kể từ lúc đưa
	NGUM = 3, -- số ngụm, mỗi ngụm hồi 1/3 năng lượng của món
	GIAY_NGUM = 2,
}
-- thời gian người bán đi từ chỗ đang đứng tới cạnh xe
function M.GiayMang(kc: number): number
	return math.max(kc - M.TAC.CACH_XE, 1.5) / M.TAC.TOC_MANG
end
function M.ViTriTac(b: BanTac, t: number): (Vector2, Vector2, boolean)
	local p, h, di = diLai(b.duong, M.TAC.TOC, M.TAC.NGHI, t + b.id * 11)
	return p, if di then h else b.nhin, di
end

-- chuỗi Attribute workspace.HangRongTac: "id,nx,nz,x1,z1,x2,z2,…;…"
function M.GoiTac(ds: { BanTac }): string
	local t = {}
	for _, b in ds do
		local so = { tostring(b.id), string.format("%.3f", b.nhin.X), string.format("%.3f", b.nhin.Y) }
		for _, p in b.duong do
			table.insert(so, string.format("%.1f", p.X))
			table.insert(so, string.format("%.1f", p.Y))
		end
		table.insert(t, table.concat(so, ","))
	end
	return table.concat(t, ";")
end
function M.MoTac(chuoi: any): { BanTac }
	local ds: { BanTac } = {}
	if typeof(chuoi) ~= "string" then
		return ds
	end
	for ban in string.gmatch(chuoi, "[^;]+") do
		local so: { number } = {}
		for v in string.gmatch(ban, "[^,]+") do
			table.insert(so, tonumber(v) or 0)
		end
		if #so >= 7 then
			local duong = {}
			for k = 4, #so - 1, 2 do
				table.insert(duong, V2(so[k], so[k + 1]))
			end
			table.insert(ds, { id = so[1], nhin = V2(so[2], so[3]), duong = duong })
		end
	end
	return ds
end

return M
