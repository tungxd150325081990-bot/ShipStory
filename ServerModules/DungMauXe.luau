--!strict
-- DungMauXe (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ DỰNG, chỉ chạy ở chế độ Edit trong Studio (bước 5.4, #161)
-- Nạp mô hình xe đã tải lên Roblox, gắn ảnh màu, thêm các khối ẩn theo "CHUẨN MÔ HÌNH XE" (#82) rồi cất vào ServerStorage/MauXe.
-- Game không gọi file này khi chạy: KhungXe.Dung tự lấy ServerStorage/MauXe/<mã xe>, không có thì dùng khung khối thô.
--   • Dùng:  require(game.ServerStorage.ServerModules.DungMauXe).Dung("LiDon")   ·   bỏ mô hình, về khối thô:  .Bo("LiDon")
-- Ảnh màu: ANH_CHUNG dùng cho mọi xe (lốp, vành, crom, yên, máy…). Mỗi xe có thêm 1 ảnh phủ sơn trong suốt:
--   chỗ trong suốt lộ màu của khối "Than" → đổi màu sơn chỉ cần đổi Than.Color.
-- File gốc (Blender + ảnh): CongCu/MoHinhXe

local ServerStorage = game:GetService("ServerStorage")
local InsertService = game:GetService("InsertService")

local ANH_CHUNG = "rbxassetid://140716893342568"
local ANH_XE_DAP = "rbxassetid://129774625884925" -- lớp phủ sơn chung của 5 xe đạp

type KhoiAn = { ten: string, kt: Vector3, vt: Vector3 } -- khối ẩn: code cũ dựa vào để đặt hàng, mũ, tem
type Mau = { moHinh: number, anhSon: string, an: { KhoiAn }, bien: Vector3?, thung: Vector3, coThung: Vector3, tay: Vector3, chan: CFrame,
	dui: { y: number, z: number, r: number, dien: boolean? }? } -- xe đạp: tâm đĩa, độ dài đùi; dien = chỉ đạp khi hết pin (Client/BanhXeQuay)

-- xe đạp: các số giống nhau gom vào đây (yb = độ cao mặt ba ga)
local function xeDap(moHinh: number, yb: number, dui: { y: number, z: number, r: number, dien: boolean? }): Mau
	local thung, coThung = Vector3.new(0, yb + 0.57, 1.28), Vector3.new(1.3, 1.1, 1.1)
	return {
		moHinh = moHinh, anhSon = ANH_XE_DAP, bien = nil, thung = thung, coThung = coThung, dui = dui,
		an = {
			{ ten = "ChoNgoi", kt = Vector3.new(0.5, 0.2, 0.8), vt = Vector3.new(0, 2.25, 0.12) },
			{ ten = "TayLai", kt = Vector3.new(2, 0.12, 0.12), vt = Vector3.new(0, 2.98, -1.75) }, -- lùi ra trước để túi / mũ treo không chạm gối
			{ ten = "OngYen", kt = Vector3.new(0.1, 0.1, 0.1), vt = Vector3.new(0, 1.9, 0.1) }, -- Client/DenXe nhận ra xe đạp nhờ khối này (đèn sau nhấp nháy)
			{ ten = "ChoTem", kt = coThung + Vector3.new(0.02, 0, 0), vt = thung }, -- khung xe đạp mảnh: tem dán 2 bên thùng (như 5.3)
		},
		tay = Vector3.new(0.88, 2.98, -1.22),
		chan = CFrame.new(0.60, dui.y + 0.38, dui.z - 0.05) * CFrame.Angles(math.rad(8), 0, 0),
	}
end

-- xe số: cùng chỗ ngồi, tay lái, gác chân, biển số; khác độ cao thùng (yThung), bề ngang và độ cao chỗ dán tem bên hông
local function xeSo(moHinh: number, anhSon: number, yThung: number, rongTem: number, yTem: number): Mau
	return {
		moHinh = moHinh,
		anhSon = "rbxassetid://" .. string.format("%d", anhSon),
		an = {
			{ ten = "ChoNgoi", kt = Vector3.new(1.0, 0.35, 2.0), vt = Vector3.new(0, 2.35, 0.6) },
			{ ten = "TayLai", kt = Vector3.new(2.2, 0.15, 0.15), vt = Vector3.new(0, 3.04, -1.52) },
			{ ten = "ChoTem", kt = Vector3.new(rongTem, 0.5, 1.1), vt = Vector3.new(0, yTem, 0.75) }, -- tem dán 2 bên hông
		},
		bien = Vector3.new(0, 1.85, 3.165),
		thung = Vector3.new(0, yThung, 2.0), -- thùng đặt trên baga sau yên
		coThung = Vector3.new(1.5, 1.3, 1.3),
		tay = Vector3.new(1.0, 3.02, -1.4), -- bàn tay phải trên tay lái, bàn chân phải trên gác chân (bên trái tự đảo dấu X)
		chan = CFrame.new(0.78, 1.15, -0.85) * CFrame.Angles(math.rad(12), 0, 0),
	}
end

-- xe ga: chân đặt trên sàn (không phải gác chân), biển số và thùng riêng từng xe; xChan = bàn chân cách giữa xe bao nhiêu
local function xeGa(moHinh: number, anhSon: number, yThung: number, bien: Vector3, rongTem: number, yTem: number, xChan: number): Mau
	local q = xeSo(moHinh, anhSon, yThung, rongTem, yTem)
	q.bien = bien
	q.chan = CFrame.new(xChan, 1.14, -0.89)
	return q
end

local MAU: { [string]: Mau } = {
	LiDon = xeSo(140113101814699, 138893384154312, 3.34, 0.97, 1.98),
	ChuaCoBang50 = xeSo(97776668412408, 127257747535183, 3.26, 0.94, 1.90),
	Retro81 = xeSo(126912769309703, 105914286894859, 3.28, 0.80, 1.92),
	AnItXang = xeSo(109443060716318, 121580026406926, 3.35, 0.76, 2.05),
	LenLoiPro = xeSo(138132032419241, 100605454981774, 3.40, 0.84, 2.08),
	EmNhuRu = xeSo(106189380055469, 107410541808348, 3.39, 1.05, 1.96),
	GetGo = xeSo(102781179962929, 86127411425229, 3.40, 0.88, 2.12),
	PoKeuTo150 = xeSo(90705043588343, 139108085505275, 3.40, 0.92, 2.10),
	ThaXich = xeSo(118404033821208, 94648587157093, 3.40, 0.70, 2.18),
	NheTenh = xeGa(75263522100868, 117441909652024, 3.28, Vector3.new(0, 1.72, 2.91), 1.24, 1.72, 0.48),
	CopVoCuc = xeGa(74475166139448, 98079774299291, 3.42, Vector3.new(0, 1.78, 2.98), 1.39, 1.82, 0.50),
	ImReXanh = xeGa(136464765118853, 87026399695659, 3.36, Vector3.new(0, 1.78, 2.95), 1.26, 1.76, 0.48),
	ChienThanLuot = xeGa(102072963137380, 102098883852895, 3.46, Vector3.new(0, 1.86, 3.00), 1.27, 1.84, 0.56),
	SongAo = xeGa(131408153575506, 138861191031148, 3.25, Vector3.new(0, 1.70, 2.95), 1.44, 1.58, 0.48),
	ChienMaCuaBo = xeDap(128031096189694, 2.23, { y = 0.60, z = -0.56, r = 0.24 }),
	LachKheMini = xeDap(113027610844528, 2.17, { y = 0.60, z = -0.52, r = 0.24 }),
	XeDapOngNgoai = xeDap(105218995869855, 2.33, { y = 0.62, z = -0.56, r = 0.24 }),
	OffroadViaHe = xeDap(123538403012225, 2.25, { y = 0.62, z = -0.56, r = 0.24 }),
	KhoiDapPro = xeDap(89102855401123, 2.19, { y = 0.60, z = -0.54, r = 0.24, dien = true }),
}

local KHOI_LUOI = { "Than", "Khung", "BanhTruoc", "BanhSau", "DenPha", "DenHau", "ChanChong", "DuiDia" }

local M = {}

local function khoi(cha: Instance, ten: string, kt: Vector3, vt: Vector3, mau: Color3?): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = kt
	p.CFrame = CFrame.new(vt)
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if mau then
		p.Color = mau
	else
		p.Transparency = 1
	end
	p.Parent = cha
	return p
end

function M.Dung(ma: string): Model
	local q = MAU[ma]
	assert(q, "Chưa khai báo mẫu xe " .. ma)
	local tho = InsertService:LoadAsset(q.moHinh)
	local m = Instance.new("Model")
	m.Name = ma
	local goc = khoi(m, "Goc", Vector3.new(1, 0.1, 1), Vector3.zero)
	m.PrimaryPart = goc
	for ten, dau in { Trai = -1, Phai = 1 } do -- chỗ đặt tay / chân cho DangNgoiXe
		local t = Instance.new("Attachment")
		t.Name = "Tay" .. ten
		t.Position = Vector3.new(q.tay.X * dau, q.tay.Y, q.tay.Z)
		t.Parent = goc
		local c = Instance.new("Attachment")
		c.Name = "Chan" .. ten
		-- xe đạp: lúc đứng yên 2 đùi nằm ngang, chân phải trước, chân trái sau
		c.CFrame = CFrame.new(q.chan.X * dau, q.chan.Y, q.chan.Z - (if q.dui then q.dui.r * dau else 0)) * q.chan.Rotation
		c.Parent = goc
	end
	if q.dui then
		goc:SetAttribute("DuiDai", q.dui.r)
		goc:SetAttribute("DapKhiHetPin", q.dui.dien == true)
	end
	for _, ten in KHOI_LUOI do
		if ten == "DuiDia" and not q.dui then
			continue
		end
		local p: MeshPart? = nil
		for _, d in tho:GetDescendants() do
			if d:IsA("MeshPart") and d.Name == ten then
				p = d
			end
		end
		assert(p, "Mô hình thiếu khối " .. ten)
		local k = p :: MeshPart
		k.Material = Enum.Material.SmoothPlastic
		k.TextureID = if ten == "Than" or ten == "DenPha" or ten == "DenHau" then "" else ANH_CHUNG
		k.Color = if ten == "DenPha" then Color3.fromRGB(255, 244, 205) elseif ten == "DenHau" then Color3.fromRGB(220, 30, 30) else Color3.new(1, 1, 1)
		k.CollisionFidelity = Enum.CollisionFidelity.Box
		k.RenderFidelity = Enum.RenderFidelity.Precise -- nan hoa, ống mảnh: không để máy tự giảm nét (dễ mất hình)
		if ten == "Than" then
			-- ảnh phủ sơn phải gắn bằng SurfaceAppearance kiểu Overlay: TextureID không để lộ Than.Color ở chỗ trong suốt
			local phu = Instance.new("SurfaceAppearance")
			phu.Name = "PhuSon"
			phu.AlphaMode = Enum.AlphaMode.Overlay
			phu.ColorMap = q.anhSon
			phu.Parent = k
		end
		k.Parent = m
	end
	tho:Destroy()
	for _, a in q.an do
		khoi(m, a.ten, a.kt, a.vt)
	end
	if q.bien then
		khoi(m, "BienSo", Vector3.new(0.95, 0.55, 0.06), q.bien, Color3.new(1, 1, 1))
	end
	khoi(m, "ThungHang", q.coThung, q.thung, Color3.fromRGB(232, 96, 32)) -- thùng giữ nhiệt (không logo)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = false, false, false, false
			d.Massless = true
		end
	end
	M.Bo(ma)
	local kho = ServerStorage:FindFirstChild("MauXe")
	if not kho then
		kho = Instance.new("Folder")
		kho.Name = "MauXe"
		kho.Parent = ServerStorage
	end
	m.Parent = kho
	return m
end

-- bỏ mô hình đẹp của 1 mẫu xe → game tự quay về khung khối thô
function M.Bo(ma: string)
	local kho = ServerStorage:FindFirstChild("MauXe")
	local cu = kho and kho:FindFirstChild(ma)
	if cu then
		cu:Destroy()
	end
end

return M
