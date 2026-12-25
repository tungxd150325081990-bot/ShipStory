--!strict
-- ChoDongXuan (ModuleScript, ServerStorage/ServerModules) — bước 5.6 Phần 5 (#146 D5): CHỢ ĐỒNG XUÂN VÀO ĐƯỢC
-- Công cụ chạy trong Edit (Command Bar / MCP): require(ServerStorage.ServerModules.ChoDongXuan).Dung() · .Bo() trả lại khối thô.
-- Thay khối thô "CongTrinhLon" của nhà mã −1 (Workspace/Khu1/Nha/.../Nha_-1, 480 × 62,7 × 270 studs ≈ 134 × 76 m, gộp ở SuaNhaKhu1)
-- bằng Model "ChoDongXuan" đặt trong Nha_-1. Khối thô cất ở ServerStorage/_ChoDongXuanTho để Bo() trả lại.
--   • Mặt tiền phía tây (ra phố Đồng Xuân): 3 vòm cửa (giữa rộng 28, 2 bên rộng 20), 3 đầu hồi tròn nhô trên mái,
--     biển chữ "CHỢ ĐỒNG XUÂN" trên đầu hồi giữa + trên vòm giữa. Cửa phụ: 2 bắc (ra bãi chợ xe cũ), 2 nam, 1 đông.
--   • Tầng 1 vào hết: sảnh cao 2 tầng sau cửa chính, lối giữa rộng 18 studs, dãy sạp xếp ô bàn cờ (mỗi dãy 2 × 6 sạp
--     quay lưng vào nhau, lối đi 8 studs, lối ngang 10 studs), cột 2 × 2 ở các ngã tư lối đi.
--     Giếng trời giữa chợ (mái kính) có 2 cầu thang lên tầng 2 (dốc vô hình va chạm + bậc trang trí, như nhà trọ).
--   • Tầng 2: hành lang quanh giếng trời (lan can kính) có dãy sạp vải vóc; ngoài vùng đó là cửa cuốn đóng. Tầng 3+ khối đặc.
--   • Sạp nhân bản từ 5 mẫu (D5): TapHoa (tạp hoá), DoKho (đồ khô), DoChoi (đồ chơi), GiayDep (giày dép), Vai (vải vóc).
--     Hàng hoá là khối màu chung chung, không thương hiệu thật.
--   • Quầy lấy hàng (điểm 17) ở sạp đầu tiên bên phải cửa chính, mặt quầy cách cửa 14 studs ≈ 3,9 m (D3):
--     khối ẩn "ChoLayHang" (OrderService đặt vòng sáng, Client/GiaoTanCua đặt người đưa hàng sau quầy 3,2 studs).
--   • Người bán / khách xem: khối ẩn Tag "ChoNguoiCuaHang" (Client/PhoBanHang vẽ người gần camera nhất, tối đa 8 / 16 / 24).
--     Chợ đóng 22:00–06:00 (DemMo = false: người bán về), riêng quầy lấy hàng có người suốt (đơn có thể tới lúc khuya).
--   • Sàn tầng 1, tầng 2 Tag "SanQuan" (Client/DiTrongNha làm mờ tường / trần che camera). Sàn cao hơn đất Terrain 0,05 stud.
-- Vỏ (tường, sàn, khối tầng trên, cột) va chạm + cho tia dò + đổ bóng; quầy, vách sạp, lan can, cầu thang va chạm nhưng
-- không cho tia dò; hàng hoá, đèn, trang trí không va chạm, không đổ bóng. Đèn tuýp Neon, không dùng đèn thật (nhẹ máy).
-- Dựng lại bản đồ (DungKhu1 / ThayNhaKhu1 trên nhà −1) thì chạy lại Dung(). Đơn vị studs (1 stud = 0,28 m).
-- Toạ độ trong file: u = từ mặt tiền tây vào trong (0 … W), v = ngang (âm = phía bắc), y = độ cao thế giới.
-- 19/12 (#154, anh góp ý sau khi xem): 14 loại sạp xếp theo khu + biển tên khu treo trần; sạp ăn vặt / tạp hoá / đồ shipper gần
--   cửa chính bán được cho người chơi (khối ẩn Tag "DiemMuaCho"); ngoài chợ có 3 bãi gửi xe (cổng chính, bắc, đông) với chòi +
--   bác bảo vệ, nhà vệ sinh công cộng (chỉ bên ngoài), cọc + tấm chắn vô hình ở mọi cửa (chỉ chặn người đang lái xe).
--   Model Workspace/ChoDongXuanVung (Persistent): TrongCho (vùng trong chợ), BaiXe_* (Tag "BaiGuiXe"), ChanXe, BaoVe_1 … 4.

local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")

local Cho = {}

local MA_NHA = -1
local TEN_MO_HINH = "ChoDongXuan"
local TEN_KHO = "_ChoDongXuanTho"

-- ===================== KÍCH THƯỚC (studs) =====================
local DAY_T = 2 -- tường ngoài dày
local CAO_T1 = 14 -- tầng 1 cao ≈ 3,9 m (tới đáy sàn tầng 2)
local DAY_SAN = 1
local CAO_T2 = 13 -- tầng 2 cao ≈ 3,6 m
local U_SANH = 40 -- sảnh cao 2 tầng sau cửa chính (u 2 … 40)
local GIENG = { u0 = 156, u1 = 320, v = 26 } -- giếng trời (lỗ sàn tầng 2 tới mái kính)
local VUNG_T2 = { u0 = 40, u1 = 380, v = 72 } -- tầng 2 đi được
local LOI_GIUA = 9 -- nửa bề rộng lối giữa
local DAY_SAP = { L = 48, sau = 14, loiDoc = 8, loiNgang = 10 } -- 1 dãy: 6 sạp × 8 studs, 2 hàng quay lưng
local U_DAY = { 40, 98, 156, 214, 272, 330, 388, 446 } -- đầu các cột dãy sạp (lối ngang ở giữa)
local SO_HANG = 6 -- mỗi bên lối giữa 6 hàng dãy (|v| 9 … 133)

-- ===================== MÀU =====================
local MAU_TUONG = Color3.fromRGB(238, 226, 196) -- kem vàng mặt chợ
local MAU_VIEN = Color3.fromRGB(246, 243, 234) -- gờ, viền vòm trắng
local MAU_XAM = Color3.fromRGB(150, 150, 146)
local MAU_SAN1 = Color3.fromRGB(204, 196, 182) -- gạch lát (bê tông trong nhà bị ánh trời nhuộm xanh)
local MAU_SAN2 = Color3.fromRGB(210, 200, 186)
local MAU_TRAN = Color3.fromRGB(226, 224, 218)
local MAU_KINH = Color3.fromRGB(60, 86, 96)
local MAU_CUON = Color3.fromRGB(140, 146, 150)
local MAU_GO = Color3.fromRGB(150, 112, 74)
local MAU_SAT = Color3.fromRGB(60, 62, 66)
local MAU_CHU = Color3.fromRGB(170, 30, 30)
local MAU_BAT = { Color3.fromRGB(200, 50, 45), Color3.fromRGB(40, 100, 170), Color3.fromRGB(60, 140, 80), Color3.fromRGB(230, 180, 40) }

-- hinh: hình món bày trên quầy (nil = hộp, "Ball" = tròn, "Cylinder" = trụ đứng) · so: số món mỗi sạp trên quầy
-- treoSo: số món treo trên vách mỗi sạp · treoHinh: hình món treo · ten: chữ trên biển khu (treo trần)
type Mau = { tren: { Color3 }, treo: { Color3 }, cao: number, sau: number, vl: Enum.Material, treoCao: number,
	hinh: string?, so: number?, treoSo: number?, treoHinh: string?, ten: string }
local function c3(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local MAU_SAP: { [string]: Mau } = {
	TapHoa = {
		tren = { c3(198, 160, 110), c3(210, 70, 60), c3(240, 200, 70), c3(80, 140, 200), c3(90, 170, 90) },
		treo = { c3(240, 120, 40), c3(230, 60, 80), c3(250, 210, 60) },
		cao = 1.6, sau = 1.3, vl = Enum.Material.SmoothPlastic, treoCao = 3, so = 2, ten = "TẠP HOÁ",
	},
	DoKho = {
		tren = { c3(196, 160, 110), c3(150, 100, 60), c3(120, 70, 50), c3(220, 200, 150), c3(170, 60, 40) },
		treo = { c3(230, 220, 190), c3(160, 110, 60), c3(200, 60, 40) },
		cao = 1.2, sau = 1.4, vl = Enum.Material.Fabric, treoCao = 3.5, ten = "ĐỒ KHÔ",
	},
	DoChoi = {
		tren = { c3(240, 60, 60), c3(60, 150, 240), c3(250, 210, 40), c3(90, 200, 100), c3(230, 110, 200) },
		treo = { c3(250, 80, 120), c3(80, 200, 240), c3(250, 230, 70), c3(150, 100, 230) },
		cao = 2.2, sau = 1.2, vl = Enum.Material.SmoothPlastic, treoCao = 3, so = 2, hinh = "Ball", ten = "ĐỒ CHƠI",
	},
	GiayDep = {
		tren = { c3(50, 50, 54), c3(235, 235, 230), c3(120, 80, 50), c3(180, 40, 40), c3(40, 70, 130) },
		treo = { c3(70, 72, 76), c3(230, 230, 225), c3(200, 60, 60) },
		cao = 1.0, sau = 1.4, vl = Enum.Material.SmoothPlastic, treoCao = 4, so = 3, treoSo = 2, ten = "GIÀY DÉP",
	},
	Vai = {
		tren = { c3(200, 40, 70), c3(240, 200, 80), c3(60, 120, 200), c3(245, 245, 240), c3(120, 60, 150), c3(60, 160, 140) },
		treo = { c3(220, 60, 90), c3(250, 220, 120), c3(80, 150, 220), c3(150, 90, 180), c3(240, 150, 60) },
		cao = 1.4, sau = 1.4, vl = Enum.Material.Fabric, treoCao = 5, ten = "VẢI VÓC",
	},
	-- 19/12 (anh: "các cửa hàng trong chợ cho đa dạng như chợ ngoài đời"): thêm 9 loại sạp
	QuanAo = { -- áo treo kín vách, quần áo gấp trên quầy
		tren = { c3(240, 240, 236), c3(40, 60, 110), c3(200, 60, 70), c3(90, 150, 200), c3(60, 60, 64), c3(230, 190, 120) },
		treo = { c3(250, 250, 246), c3(210, 70, 90), c3(70, 120, 190), c3(240, 200, 90), c3(80, 160, 120), c3(30, 30, 34) },
		cao = 0.7, sau = 1.4, vl = Enum.Material.Fabric, treoCao = 4.2, so = 2, treoSo = 3, ten = "QUẦN ÁO",
	},
	DienThoai = { -- tủ kính, máy + phụ kiện chung chung, không thương hiệu
		tren = { c3(30, 30, 34), c3(200, 200, 205), c3(60, 90, 150), c3(220, 180, 120) },
		treo = { c3(240, 70, 80), c3(60, 160, 230), c3(250, 210, 60), c3(120, 220, 140), c3(230, 230, 230) },
		cao = 0.25, sau = 0.9, vl = Enum.Material.Glass, treoCao = 1.2, so = 3, treoSo = 3, ten = "ĐIỆN THOẠI – PHỤ KIỆN",
	},
	TraHat = { -- bao tải hạt, chè, gia vị khô (#40: không bán thuốc)
		tren = { c3(110, 140, 60), c3(150, 100, 50), c3(200, 170, 110), c3(120, 60, 40), c3(230, 210, 150) },
		treo = { c3(90, 130, 60), c3(200, 150, 80), c3(170, 60, 40) },
		cao = 1.5, sau = 1.2, vl = Enum.Material.Fabric, treoCao = 2.5, so = 2, hinh = "Cylinder", ten = "TRÀ – HẠT – GIA VỊ KHÔ",
	},
	BanhKeo = { -- hũ kẹo, ô mai, bánh
		tren = { c3(240, 120, 150), c3(250, 200, 80), c3(200, 120, 60), c3(140, 200, 120), c3(240, 240, 240) },
		treo = { c3(250, 90, 110), c3(250, 220, 90), c3(120, 190, 240) },
		cao = 1.3, sau = 1.0, vl = Enum.Material.SmoothPlastic, treoCao = 2.5, so = 3, hinh = "Cylinder", ten = "BÁNH KẸO – Ô MAI",
	},
	HoaQua = { -- quả xếp thành đống
		tren = { c3(250, 150, 30), c3(240, 210, 50), c3(200, 40, 40), c3(120, 190, 60), c3(160, 60, 120) },
		treo = { c3(240, 210, 60), c3(120, 170, 60) },
		cao = 1.5, sau = 1.4, vl = Enum.Material.SmoothPlastic, treoCao = 2, so = 3, hinh = "Ball", ten = "HOA QUẢ",
	},
	MuNon = { -- nón, mũ treo đầy vách
		tren = { c3(220, 200, 150), c3(40, 40, 44), c3(200, 60, 60), c3(70, 120, 190), c3(240, 240, 236) },
		treo = { c3(225, 205, 150), c3(60, 60, 66), c3(220, 80, 80), c3(90, 140, 210), c3(240, 230, 210) },
		cao = 0.5, sau = 1.2, vl = Enum.Material.Fabric, treoCao = 1.3, so = 2, hinh = "Cylinder", treoSo = 3, treoHinh = "Cylinder", ten = "MŨ NÓN",
	},
	GiaDung = { -- nồi, xoong, chậu
		tren = { c3(190, 192, 196), c3(160, 162, 168), c3(210, 80, 60), c3(60, 140, 200) },
		treo = { c3(220, 60, 60), c3(60, 150, 220), c3(250, 200, 60), c3(120, 200, 120) },
		cao = 1.3, sau = 1.3, vl = Enum.Material.Metal, treoCao = 2.2, so = 2, hinh = "Cylinder", treoSo = 2, ten = "ĐỒ GIA DỤNG",
	},
	AnVat = { -- nồi bánh rán, nước mía, ngô luộc (mua ăn được: Shared/NangLuongChung.AN_VAT_CHO)
		tren = { c3(170, 172, 178), c3(200, 150, 70), c3(240, 220, 120), c3(140, 190, 90) },
		treo = { c3(230, 120, 40), c3(240, 220, 160) },
		cao = 1.4, sau = 1.2, vl = Enum.Material.Metal, treoCao = 1.5, so = 2, hinh = "Cylinder", ten = "ĂN VẶT",
	},
	DoShipper = { -- mũ bảo hiểm, túi giữ nhiệt, áo mưa (mua được: Shared/DoShipperChung)
		tren = { c3(240, 240, 236), c3(210, 40, 40), c3(40, 110, 220), c3(245, 196, 30), c3(28, 28, 32) },
		treo = { c3(196, 200, 206), c3(60, 125, 215), c3(235, 125, 30) },
		cao = 1.2, sau = 1.2, vl = Enum.Material.SmoothPlastic, treoCao = 3, so = 2, hinh = "Ball", treoSo = 2, ten = "ĐỒ SHIPPER",
	},
}
-- loại sạp bán được cho người chơi (khối ẩn Tag "DiemMuaCho", Attribute Kieu): ServerModules/NangLuong (ăn vặt, đồ túi 🎒)
-- và ServerModules/DoShipperService (đồ shipper) đọc lúc mở server
local KIEU_BAN: { [string]: string } = { AnVat = "AnVat", TapHoa = "TapHoa", DoShipper = "DoShipper" }

-- ===================== DỰNG KHỐI (theo khung chợ) =====================
type Ctx = { goc: CFrame, W: number, D: number, dem: number, stt: number }
local ctx: Ctx = { goc = CFrame.identity, W = 480, D = 270, dem = 0, stt = 0 }

-- kieu: "vo" = va chạm + tia dò + bóng · "do" = va chạm, không tia dò · "trang" = trang trí (không va chạm)
local function khoiCF(cha: Instance, ten: string, cfL: CFrame, size: Vector3, mau: Color3, vl: Enum.Material, kieu: string, hinh: string?): BasePart
	local p: BasePart
	if hinh == "Wedge" then
		p = Instance.new("WedgePart")
	else
		local q = Instance.new("Part")
		if hinh == "Cylinder" then
			q.Shape = Enum.PartType.Cylinder
		elseif hinh == "Ball" then
			q.Shape = Enum.PartType.Ball
		end
		p = q
	end
	p.Name = ten
	p.Anchored = true
	p.CanCollide = kieu ~= "trang"
	p.CanQuery = kieu == "vo"
	p.CanTouch = false
	p.CastShadow = kieu == "vo"
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = vl
	p.Color = mau
	p.Size = size
	p.CFrame = ctx.goc * cfL
	p.Parent = cha
	ctx.dem += 1
	if ctx.dem % 250 == 0 then
		task.wait() -- nhường Studio (không đơ, không rớt kết nối)
	end
	return p
end

local function hop(cha: Instance, ten: string, u0: number, u1: number, y0: number, y1: number, v0: number, v1: number, mau: Color3, vl: Enum.Material, kieu: string): BasePart?
	if u1 - u0 < 0.05 or y1 - y0 < 0.05 or v1 - v0 < 0.05 then
		return nil
	end
	return khoiCF(cha, ten, CFrame.new((u0 + u1) / 2, (y0 + y1) / 2, (v0 + v1) / 2), Vector3.new(u1 - u0, y1 - y0, v1 - v0), mau, vl, kieu)
end

-- khối ẩn (chỗ người đứng / chỗ lấy hàng): đứng tại (u, y, v), nhìn theo (nu, nv)
local function diemAn(cha: Instance, ten: string, u: number, y: number, v: number, nu: number, nv: number): BasePart
	local o = Vector3.new(u, y, v)
	local p = khoiCF(cha, ten, CFrame.lookAt(o, o + Vector3.new(nu, 0, nv)), Vector3.new(0.2, 0.2, 0.2), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, "trang")
	p.Transparency = 1
	return p
end

local function nguoi(cha: Instance, vai: string, u: number, y: number, v: number, nu: number, nv: number, demMo: boolean): BasePart
	local p = diemAn(cha, "ChoNguoi", u, y, v, nu, nv)
	p:SetAttribute("Vai", vai)
	p:SetAttribute("DemMo", demMo)
	CollectionService:AddTag(p, "ChoNguoiCuaHang")
	return p
end

-- biển chữ trên mặt −u (mặt tiền tây)
local function bienChu(cha: Instance, u: number, y0: number, y1: number, v0: number, v1: number, chu: string, nen: Color3, mauChu: Color3)
	local p = hop(cha, "BienChu", u - 0.3, u, y0, y1, v0, v1, nen, Enum.Material.SmoothPlastic, "trang") :: BasePart
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Left -- mặt −X của khối = −u = nhìn ra phố
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = math.clamp(800 / (v1 - v0), 8, 24) -- khung chữ quá rộng thì chữ bị cắt
	sg.LightInfluence = 0.3
	sg.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = chu
	t.TextScaled = true
	t.Font = Enum.Font.GothamBlack
	t.TextColor3 = mauChu
	t.Parent = sg
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.12, 0)
	pad.PaddingBottom = UDim.new(0.12, 0)
	pad.PaddingLeft = UDim.new(0.04, 0)
	pad.PaddingRight = UDim.new(0.04, 0)
	pad.Parent = t
end

-- ===================== VÒM CỬA MẶT TIỀN =====================
-- lỗ cửa v ∈ [vc − r, vc + r], thẳng đứng từ sàn y0 tới yA = y0 + hThang, trên là nửa vòng tròn bán kính r.
-- Lấp 2 góc phía trên vòm bằng 6 lớp bậc (u 0 … DAY_T) rồi phủ viền vòm 9 đoạn trắng nhô ra ngoài cho mượt.
local function vom(cha: Instance, vc: number, r: number, y0: number, hThang: number)
	local yA = y0 + hThang
	local N = 6
	for i = 1, N do
		local ya = yA + (i - 1) * r / N
		local yb = yA + i * r / N
		local w = math.sqrt(math.max(0, r * r - (ya - yA) ^ 2))
		hop(cha, "TuongVom", 0, DAY_T, ya, yb, vc - r, vc - w, MAU_TUONG, Enum.Material.Plaster, "vo")
		hop(cha, "TuongVom", 0, DAY_T, ya, yb, vc + w, vc + r, MAU_TUONG, Enum.Material.Plaster, "vo")
	end
	local M = 9
	local R = r + 0.5
	local dai = 2 * R * math.sin(math.pi / (2 * M)) * 1.12
	for j = 1, M do
		local th = math.pi * (j - 0.5) / M
		local cf = CFrame.new(-0.2, yA + R * math.sin(th), vc + R * math.cos(th)) * CFrame.Angles(-(th + math.pi / 2), 0, 0)
		khoiCF(cha, "VienVom", cf, Vector3.new(1, 1.2, dai), MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
	end
	-- 2 trụ viền 2 bên vòm
	for _, b in { -1, 1 } do
		hop(cha, "TruVom", -0.6, 0.2, y0, yA, vc + b * (r + 0.5) - 0.8, vc + b * (r + 0.5) + 0.8, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
	end
end

-- ===================== 1 DÃY SẠP =====================
-- 1 món hàng: hộp / tròn / trụ đứng, đáy ở y, chiếm (uc ± rong/2, vc ± sau/2)
local function monHang(cha: Instance, ten: string, hinh: string?, uc: number, y: number, vc: number, rong: number, sau: number, cao: number, mau: Color3, vl: Enum.Material)
	if hinh == "Ball" then
		local d = math.min(rong, sau, cao) * 1.1
		khoiCF(cha, ten, CFrame.new(uc, y + d / 2, vc), Vector3.new(d, d, d), mau, vl, "trang", "Ball")
	elseif hinh == "Cylinder" then
		local d = math.min(rong, sau)
		khoiCF(cha, ten, CFrame.new(uc, y + cao / 2, vc) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(cao, d, d), mau, vl, "trang", "Cylinder")
	else
		hop(cha, ten, uc - rong / 2, uc + rong / 2, y, y + cao, vc - sau / 2, vc + sau / 2, mau, vl, "trang")
	end
end

-- Dãy ở u0 … u0 + L, |v| từ vA tới vA + 14 (s = +1 phía nam, −1 phía bắc), sàn yS. 2 hàng sạp quay lưng vào vách giữa:
-- hàng "trong" (mặt quầy ở |v| = vA, nhìn về lối giữa) và hàng "ngoài" (mặt quầy ở |v| = vA + 14).
-- 19/12: món bày theo mẫu (hình, số món), người bán có Attribute Loai; sạp bán được (KIEU_BAN) có thêm khối ẩn
-- "DiemMuaCho" ngay trước người bán (cách 3,2 studs như quầy quán vào được) để người chơi mua.
local function daySap(cha: Instance, diem: Instance, u0: number, L: number, vA: number, s: number, yS: number, loaiDay: string, ng: Random, demKhach: boolean)
	-- loaiDay "A/B": 2 mặt dãy bán 2 loại khác nhau (mặt quầy |v| = vA bán A, mặt kia bán B) — 25/12
	local loaiMat = string.split(loaiDay, "/")
	local sau = DAY_SAP.sau
	local function vv(a: number, b: number): (number, number) -- |v| → v (đúng thứ tự)
		local x, y = s * a, s * b
		return math.min(x, y), math.max(x, y)
	end
	-- vách giữa (kệ treo hàng)
	local a, b = vv(vA + sau / 2 - 0.4, vA + sau / 2 + 0.4)
	hop(cha, "VachSap", u0, u0 + L, yS, yS + 8, a, b, MAU_GO, Enum.Material.WoodPlanks, "do")
	local soSap = math.max(1, math.floor(L / 8 + 0.5))
	local w = L / soSap
	for iMat, mat in { { vA, 1 }, { vA + sau, -1 } } do -- mat[1] = |v| mặt quầy, mat[2] = hướng vào trong sạp (theo |v|)
		local vF, vao = mat[1], mat[2]
		local loai = loaiMat[iMat] or loaiMat[1]
		local m = MAU_SAP[loai] or MAU_SAP.TapHoa
		local soMon, soTreo = m.so or 1, m.treoSo or 1
		-- quầy dài suốt hàng (sạp điện thoại: tủ kính)
		a, b = vv(vF, vF + vao * 1.6)
		local quay = hop(cha, "QuaySap", u0 + 0.2, u0 + L - 0.2, yS, yS + 2.8, a, b,
			if loai == "DienThoai" then c3(170, 200, 210) else c3(205, 200, 190),
			if loai == "DienThoai" then Enum.Material.Glass else Enum.Material.SmoothPlastic, "do")
		if quay and loai == "DienThoai" then
			quay.Transparency = 0.35
		end
		-- bạt che / biển sạp nhô ra lối đi
		a, b = vv(vF - vao * 1.2, vF + vao * 2.2)
		hop(cha, "BatSap", u0, u0 + L, yS + 8.2, yS + 8.7, a, b, MAU_BAT[ng:NextInteger(1, #MAU_BAT)], Enum.Material.Fabric, "trang")
		local vMon = s * (vF + vao * 0.8) -- giữa mặt quầy
		local vVach = s * (vA + sau / 2 - vao * 0.58) -- sát mặt vách phía sạp này
		for i = 1, soSap do
			local uc = u0 + (i - 0.5) * w
			-- hàng bày trên quầy: soMon món chia đều bề ngang sạp
			local rongMon = (w - 0.9) / soMon
			for k = 1, soMon do
				local um = uc - (w - 0.9) / 2 + (k - 0.5) * rongMon
				local h = m.cao * ng:NextNumber(0.75, 1.25)
				monHang(cha, "Hang", m.hinh, um, yS + 2.8, vMon, rongMon * 0.85, m.sau, h, m.tren[ng:NextInteger(1, #m.tren)], m.vl)
			end
			-- hàng treo trên vách (sạp nào cũng có, cao thấp khác nhau)
			local rongTreo = (w - 1.2) / soTreo
			for k = 1, soTreo do
				local um = uc - (w - 1.2) / 2 + (k - 0.5) * rongTreo
				local ht = m.treoCao * ng:NextNumber(0.8, 1.1)
				local yt = yS + 7.6 - ht
				if m.treoHinh == "Cylinder" then
					-- nón / mũ treo: đĩa tròn áp vách
					local d = math.min(rongTreo * 0.9, ht)
					khoiCF(cha, "HangTreo", CFrame.new(um, yt + ht / 2, vVach) * CFrame.Angles(0, math.pi / 2, 0), Vector3.new(0.3, d, d),
						m.treo[ng:NextInteger(1, #m.treo)], m.vl, "trang", "Cylinder")
				else
					hop(cha, "HangTreo", um - rongTreo * 0.42, um + rongTreo * 0.42, yt, yS + 7.6, vVach - 0.17, vVach + 0.17,
						m.treo[ng:NextInteger(1, #m.treo)], m.vl, "trang")
				end
			end
		end
		-- người bán đứng trong sạp, nhìn ra lối đi
		local iBan = ng:NextInteger(1, soSap)
		local uBan = u0 + (iBan - 0.5) * w + ng:NextNumber(-1.5, 1.5)
		local moc = nguoi(diem, "Chu", uBan, yS, s * (vF + vao * 3.6), 0, -s * vao, false)
		moc:SetAttribute("Loai", loai)
		-- sạp bán được cho người chơi: khối ẩn trước người bán 3,2 studs, Attribute LX / LZ = hướng nhìn từ đó vào người bán
		local kieu = KIEU_BAN[loai]
		if kieu then
			ctx.stt += 1
			local p = diemAn(diem, "DiemMuaCho", uBan, yS, s * (vF + vao * 0.4), 0, s * vao)
			local nhin = ctx.goc:VectorToWorldSpace(Vector3.new(0, 0, s * vao))
			p:SetAttribute("Kieu", kieu)
			p:SetAttribute("STT", ctx.stt)
			p:SetAttribute("LX", nhin.X)
			p:SetAttribute("LZ", nhin.Z)
			CollectionService:AddTag(p, "DiemMuaCho")
		end
	end
	-- khách đứng xem trước quầy hàng trong (1 dãy 1 khách, nửa số dãy)
	if demKhach then
		local u = u0 + ng:NextNumber(4, L - 4)
		nguoi(diem, "Khach", u, yS, s * (vA - 1.8), 0, s, false)
	end
end

-- 25/12 (anh: "bánh bao và chè đỗ đen cho cùng 1 sạp"): thêm 1 sạp ăn vặt (mặt trước dãy hàng 3 phía nam cột 1, "AnVat/HoaQua"),
-- NangLuong cho sạp ăn vặt cuối cùng bán cả 2 món còn lại.
-- loại sạp theo khu (giống chợ thật: hàng cùng loại ở gần nhau). cot 1 … 8 = cột dãy từ cửa chính vào,
-- hang 1 … 6 = từ lối giữa ra tường, s = −1 bắc / +1 nam. Khu gần cửa chính có sạp bán được cho người chơi.
local KHU_T1: { [number]: { [number]: { string } } } = {
	[1] = { [-1] = { "TapHoa", "TapHoa", "DoShipper", "BanhKeo", "BanhKeo", "BanhKeo" }, [1] = { "AnVat", "AnVat", "AnVat/HoaQua", "HoaQua", "BanhKeo", "BanhKeo" } },
	[2] = { [-1] = { "TraHat" }, [1] = { "DoKho" } },
	[3] = { [-1] = { "QuanAo" }, [1] = { "QuanAo" } },
	[4] = { [-1] = { "GiayDep" }, [1] = { "MuNon" } },
	[5] = { [-1] = { "DienThoai" }, [1] = { "DienThoai" } },
	[6] = { [-1] = { "GiaDung" }, [1] = { "DoChoi" } },
	[7] = { [-1] = { "TapHoa" }, [1] = { "QuanAo" } },
	[8] = { [-1] = { "GiaDung" }, [1] = { "DoKho" } },
}
local function loaiSap(tang: number, cot: number, hang: number, s: number): string
	if tang == 2 then
		local ds = { "Vai", "Vai", "QuanAo", "MuNon" }
		return ds[(cot + hang) % #ds + 1]
	end
	local k = KHU_T1[cot]
	local ds = k and k[s]
	if not ds then
		return "TapHoa"
	end
	return ds[math.min(hang, #ds)]
end

-- biển tên khu treo dưới trần ở lối dọc, chữ 2 mặt (nhìn được khi đi dọc lối từ cả 2 phía)
local function bienKhu(cha: Instance, u: number, y: number, v: number, chu: string)
	local p = hop(cha, "BienKhu", u - 0.15, u + 0.15, y, y + 2.4, v - 6, v + 6, c3(250, 246, 236), Enum.Material.SmoothPlastic, "trang") :: BasePart
	hop(cha, "DayTreo", u - 0.05, u + 0.05, y + 2.4, y + 4.2, v - 4.5, v - 4.4, MAU_SAT, Enum.Material.Metal, "trang")
	hop(cha, "DayTreo", u - 0.05, u + 0.05, y + 2.4, y + 4.2, v + 4.4, v + 4.5, MAU_SAT, Enum.Material.Metal, "trang")
	for _, mat in { Enum.NormalId.Left, Enum.NormalId.Right } do
		local sg = Instance.new("SurfaceGui")
		sg.Face = mat
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 40
		sg.LightInfluence = 0.2
		sg.MaxDistance = 140
		sg.Parent = p
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = chu
		t.TextScaled = true
		t.Font = Enum.Font.GothamBlack
		t.TextColor3 = MAU_CHU
		t.Parent = sg
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0.14, 0)
		pad.PaddingBottom = UDim.new(0.14, 0)
		pad.PaddingLeft = UDim.new(0.05, 0)
		pad.PaddingRight = UDim.new(0.05, 0)
		pad.Parent = t
	end
end

-- ===================== NGOÀI CHỢ (19/12): BÃI GỬI XE, BẢO VỆ, NHÀ VỆ SINH, CHẮN XE =====================
local TEN_VUNG = "ChoDongXuanVung" -- Model trong Workspace (luôn tải, Persistent): vùng sáng, vùng bãi xe, chắn xe, bảo vệ
local NHOM_CHAN = "ChanXe" -- nhóm va chạm của tấm chắn: chỉ chặn người đang lái xe (nhóm "NguoiLaiXe", ServerModules/GuiXeCho)
local thamSoDat = RaycastParams.new()
thamSoDat.FilterType = Enum.RaycastFilterType.Exclude

-- mặt đất (Terrain / vỉa hè) tại (u, v) và tên thư mục khối chạm (BoVia / Duong / ViaHe / Terrain)
local function matDat(u: number, v: number): (number, string)
	local p = ctx.goc:PointToWorldSpace(Vector3.new(u, 0, v))
	local kq = workspace:Raycast(Vector3.new(p.X, 40, p.Z), Vector3.new(0, -60, 0), thamSoDat)
	if not kq then
		return 4, "?"
	end
	local cha = kq.Instance.Parent
	return kq.Position.Y, if kq.Instance:IsA("Terrain") then "Terrain" elseif cha then cha.Name else "?"
end
-- từ (u, v) đi theo hướng (du, dv) tới khi gặp bó vỉa / lòng đường: trả quãng đi được (tối đa toiDa)
local function toiBoVia(u: number, v: number, du: number, dv: number, toiDa: number): number
	local d = 0
	while d < toiDa do
		local _, loai = matDat(u + du * d, v + dv * d)
		if loai == "BoVia" or loai == "Duong" then
			return d
		end
		d += 0.5
	end
	return toiDa
end

-- chữ trên 1 mặt của khối
local function chuMat(p: BasePart, mat: Enum.NormalId, chu: string, mauChu: Color3, ppS: number?)
	local sg = Instance.new("SurfaceGui")
	sg.Face = mat
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppS or 30
	sg.LightInfluence = 0.3
	sg.MaxDistance = 220
	sg.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = chu
	t.TextScaled = true
	t.Font = Enum.Font.GothamBlack
	t.TextColor3 = mauChu
	t.Parent = sg
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.1, 0)
	pad.PaddingBottom = UDim.new(0.1, 0)
	pad.PaddingLeft = UDim.new(0.05, 0)
	pad.PaddingRight = UDim.new(0.05, 0)
	pad.Parent = t
end

-- xe máy khối thô đỗ trong bãi (giống xe dựng trong ngõ, TrangTriPhoKhu1): đứng tại (u, y, v), đầu xe theo (nu, nv)
local MAU_XE = { c3(200, 40, 40), c3(30, 30, 34), c3(230, 230, 228), c3(40, 80, 160), c3(150, 150, 156), c3(120, 30, 40) }
local function xeDo(cha: Instance, u: number, y: number, v: number, nu: number, nv: number, mau: Color3)
	local o = Vector3.new(u, y, v)
	local g = CFrame.lookAt(o, o + Vector3.new(nu, 0, nv))
	local function k(ten: string, co: Vector3, cf: CFrame, m: Color3, vl: Enum.Material, hinh: string?)
		khoiCF(cha, ten, cf, co, m, vl, "trang", hinh)
	end
	k("ThanXe", Vector3.new(1.0, 1.5, 3.0), g * CFrame.new(0, 1.55, 0), mau, Enum.Material.SmoothPlastic)
	k("Yen", Vector3.new(0.9, 0.3, 1.5), g * CFrame.new(0, 2.45, 0.55), c3(25, 25, 28), Enum.Material.Fabric)
	k("BanhTruoc", Vector3.new(0.4, 1.6, 1.6), g * CFrame.new(0, 0.8, -1.5), c3(30, 30, 32), Enum.Material.SmoothPlastic, "Cylinder")
	k("BanhSau", Vector3.new(0.4, 1.6, 1.6), g * CFrame.new(0, 0.8, 1.5), c3(30, 30, 32), Enum.Material.SmoothPlastic, "Cylinder")
	k("GhiDong", Vector3.new(1.9, 0.18, 0.18), g * CFrame.new(0, 3.0, -1.4), c3(40, 40, 44), Enum.Material.Metal)
end

-- bác bảo vệ (áo xanh dương in chữ "BẢO VỆ", mũ lưỡi trai; KHÔNG phải đồng phục công an / quân đội): Model tên "BaoVe_<so>",
-- Client/NguoiCho đặt bong bóng lời thoại trên khối "Mu"
local function baoVe(cha: Instance, so: number, u: number, y: number, v: number, nu: number, nv: number): Model
	local m = Instance.new("Model")
	m.Name = "BaoVe_" .. so
	local o = Vector3.new(u, y, v)
	local g = CFrame.lookAt(o, o + Vector3.new(nu, 0, nv))
	local ao, quan, da = c3(70, 120, 200), c3(40, 46, 60), c3(222, 178, 140)
	local function k(ten: string, co: Vector3, cf: CFrame, mau: Color3): BasePart
		return khoiCF(m, ten, cf, co, mau, Enum.Material.SmoothPlastic, "trang")
	end
	k("ChanTrai", Vector3.new(0.9, 2, 0.9), g * CFrame.new(-0.5, 1, 0), quan)
	k("ChanPhai", Vector3.new(0.9, 2, 0.9), g * CFrame.new(0.5, 1, 0), quan)
	local than = k("Than", Vector3.new(2, 2, 1), g * CFrame.new(0, 3, 0), ao)
	k("TayTrai", Vector3.new(0.9, 2, 0.9), g * CFrame.new(-1.45, 3, 0), ao)
	k("TayPhai", Vector3.new(0.9, 2, 0.9), g * CFrame.new(1.45, 3, 0), ao)
	k("Dau", Vector3.new(1.3, 1.3, 1.3), g * CFrame.new(0, 4.65, 0), da)
	k("Mu", Vector3.new(1.4, 0.45, 1.4), g * CFrame.new(0, 5.45, 0), c3(30, 50, 100))
	k("LuoiMu", Vector3.new(1.3, 0.12, 0.7), g * CFrame.new(0, 5.3, -0.95), c3(30, 50, 100))
	chuMat(than, Enum.NormalId.Front, "BẢO VỆ", c3(255, 255, 255), 40)
	m.Parent = cha
	return m
end

-- chòi bảo vệ 4 × 4 có cửa sổ, mái, biển "BÃI GỬI XE" + bảng giá; mặt có cửa sổ nhìn theo (nu, nv)
local function choi(cha: Instance, u: number, y: number, v: number, nu: number, nv: number, tien: string)
	local o = Vector3.new(u, y, v)
	local g = CFrame.lookAt(o, o + Vector3.new(nu, 0, nv))
	local tuong, khung = c3(236, 232, 220), c3(70, 110, 170)
	local function k(ten: string, co: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material, kieu: string): BasePart
		return khoiCF(cha, ten, cf, co, mau, vl, kieu)
	end
	k("ChoiDe", Vector3.new(4.4, 0.4, 4.4), g * CFrame.new(0, 0.2, 0), c3(150, 150, 146), Enum.Material.Concrete, "do")
	k("ChoiSau", Vector3.new(4, 7, 0.3), g * CFrame.new(0, 3.9, 1.85), tuong, Enum.Material.SmoothPlastic, "do")
	k("ChoiTrai", Vector3.new(0.3, 7, 4), g * CFrame.new(-1.85, 3.9, 0), tuong, Enum.Material.SmoothPlastic, "do")
	k("ChoiPhai", Vector3.new(0.3, 7, 4), g * CFrame.new(1.85, 3.9, 0), tuong, Enum.Material.SmoothPlastic, "do")
	k("ChoiTruoc", Vector3.new(4, 3, 0.3), g * CFrame.new(0, 1.9, -1.85), tuong, Enum.Material.SmoothPlastic, "do")
	local kinh = k("CuaSoChoi", Vector3.new(3.4, 2.6, 0.1), g * CFrame.new(0, 4.8, -1.85), c3(160, 200, 220), Enum.Material.Glass, "trang")
	kinh.Transparency = 0.5
	k("ChoiTren", Vector3.new(4, 1.4, 0.3), g * CFrame.new(0, 6.7, -1.85), tuong, Enum.Material.SmoothPlastic, "do")
	k("MaiChoi", Vector3.new(5.2, 0.4, 5.2), g * CFrame.new(0, 7.6, 0), khung, Enum.Material.Metal, "do")
	local bien = k("BienChoi", Vector3.new(4.6, 1.3, 0.2), g * CFrame.new(0, 8.5, -1.9), khung, Enum.Material.SmoothPlastic, "trang")
	chuMat(bien, Enum.NormalId.Front, "BÃI GỬI XE", c3(255, 255, 255), 50)
	local gia = k("BangGia", Vector3.new(2.6, 1.6, 0.1), g * CFrame.new(0, 2.2, -2.05), c3(250, 248, 240), Enum.Material.SmoothPlastic, "trang")
	chuMat(gia, Enum.NormalId.Front, "Xe máy\n" .. tien .. " / lượt", c3(30, 50, 100), 60)
end

-- cột biển "P · BÃI GỬI XE" ven đường, mặt chữ nhìn theo (nu, nv)
local function cotBienP(cha: Instance, u: number, y: number, v: number, nu: number, nv: number)
	local o = Vector3.new(u, y, v)
	local g = CFrame.lookAt(o, o + Vector3.new(nu, 0, nv))
	khoiCF(cha, "CotBienP", g * CFrame.new(0, 4, 0), Vector3.new(0.3, 8, 0.3), c3(120, 124, 130), Enum.Material.Metal, "do")
	local b = khoiCF(cha, "BienP", g * CFrame.new(0, 7.4, -0.2), Vector3.new(3.6, 2.6, 0.15), c3(30, 90, 190), Enum.Material.SmoothPlastic, "trang")
	chuMat(b, Enum.NormalId.Front, "P\nBÃI GỬI XE", c3(255, 255, 255), 50)
	chuMat(b, Enum.NormalId.Back, "P\nBÃI GỬI XE", c3(255, 255, 255), 50)
end

-- tấm chắn vô hình (chỉ chặn người đang lái xe) + cọc chắn trang trí thưa (người đi bộ lách qua) ở 1 cửa
local function chanCua(vung: Instance, trangTri: Instance, u0: number, u1: number, v0: number, v1: number, y0: number)
	local p = hop(vung, "ChanXe", u0, u1, y0 - 1, y0 + 12, v0, v1, c3(255, 0, 0), Enum.Material.SmoothPlastic, "do") :: BasePart
	p.Transparency = 1
	p.CanQuery = true -- xe dò va chạm phía trước bằng Blockcast (Client/LaiThuXe, nhóm NguoiLaiXe); nhóm khác bỏ qua tấm này
	p.CollisionGroup = NHOM_CHAN
	-- cọc: dọc theo cạnh dài của cửa, cách 2,6 studs
	local doc = (u1 - u0) > (v1 - v0)
	local dai = if doc then u1 - u0 else v1 - v0
	local so = math.max(2, math.floor(dai / 2.6))
	for i = 0, so do
		local t = i / so
		local uc = if doc then u0 + (u1 - u0) * t else (u0 + u1) / 2
		local vc = if doc then (v0 + v1) / 2 else v0 + (v1 - v0) * t
		khoiCF(trangTri, "CocChan", CFrame.new(uc, y0 + 1.2, vc) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(2.4, 0.5, 0.5),
			c3(90, 92, 98), Enum.Material.Metal, "trang", "Cylinder")
		khoiCF(trangTri, "VachPhanQuang", CFrame.new(uc, y0 + 2.0, vc) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(0.25, 0.52, 0.52),
			c3(240, 200, 40), Enum.Material.SmoothPlastic, "trang", "Cylinder")
	end
end

-- 1 dãy ô đỗ xe: ô rộng 3 studs xếp dọc theo trục (tu, tv) từ (u, v), xe quay đầu theo (nu, nv), dài tối đa dai
-- (tự ngắn lại khi gặp bó vỉa). Vạch sơn trắng mỏng, ~45% ô có xe khối thô đỗ sẵn.
local function dayO(cha: Instance, ng: Random, u: number, v: number, tu: number, tv: number, nu: number, nv: number, soO: number, dai: number): number
	local soXe = 0
	for i = 0, soO - 1 do
		local uo, vo = u + tu * (i * 3 + 1.5), v + tv * (i * 3 + 1.5)
		local d = math.min(dai, toiBoVia(uo, vo, nu, nv, dai + 1) - 0.6)
		if d < 6 then
			continue
		end
		local y = matDat(uo, vo)
		-- 2 vạch 2 bên ô (theo hướng xe)
		for _, b in { -1.5, 1.5 } do
			local ua, va = uo + tu * b, vo + tv * b
			local cf = CFrame.lookAt(Vector3.new(ua + nu * d / 2, y + 0.03, va + nv * d / 2), Vector3.new(ua + nu * d, y + 0.03, va + nv * d))
			khoiCF(cha, "VachO", cf, Vector3.new(0.2, 0.05, d), c3(245, 245, 240), Enum.Material.SmoothPlastic, "trang")
		end
		if ng:NextNumber() < 0.45 then
			xeDo(cha, uo + nu * d * 0.45, y, vo + nv * d * 0.45, -nu, -nv, MAU_XE[ng:NextInteger(1, #MAU_XE)])
			soXe += 1
		end
	end
	return soXe
end

-- nhà vệ sinh công cộng: chỉ dựng bên ngoài (biển, 2 cửa đóng), không vào được (luật Roblox: không có không gian riêng tư).
-- Mặt có cửa nhìn theo −v.
local function nhaVeSinh(cha: Instance, u0: number, u1: number, v0: number, v1: number, y: number)
	local tuong, gach = c3(214, 222, 226), c3(120, 140, 150)
	hop(cha, "WC_De", u0 - 0.5, u1 + 0.5, y, y + 0.5, v0 - 1.5, v1 + 0.5, c3(160, 160, 156), Enum.Material.Concrete, "vo")
	hop(cha, "WC_Than", u0, u1, y + 0.5, y + 9.5, v0, v1, tuong, Enum.Material.SmoothPlastic, "vo")
	hop(cha, "WC_ChanTuong", u0 - 0.05, u1 + 0.05, y + 0.5, y + 2, v0 - 0.05, v1 + 0.05, gach, Enum.Material.Slate, "trang")
	hop(cha, "WC_Mai", u0 - 1, u1 + 1, y + 9.5, y + 10.3, v0 - 1.5, v1 + 1, c3(80, 110, 130), Enum.Material.Metal, "vo")
	local bien = hop(cha, "WC_Bien", u0 + 1, u1 - 1, y + 7.2, y + 9.2, v0 - 0.3, v0, c3(40, 110, 180), Enum.Material.SmoothPlastic, "trang") :: BasePart
	chuMat(bien, Enum.NormalId.Front, "NHÀ VỆ SINH CÔNG CỘNG", c3(255, 255, 255), 30)
	local giua = (u0 + u1) / 2
	for _, o in { { u0 + 2, giua - 1, "WC NAM", c3(60, 120, 200) }, { giua + 1, u1 - 2, "WC NỮ", c3(210, 80, 120) } } do
		local a, b, chu, mau = o[1] :: number, o[2] :: number, o[3] :: string, o[4] :: Color3
		local m = (a + b) / 2
		hop(cha, "WC_Cua", m - 1.6, m + 1.6, y + 0.5, y + 6.5, v0 - 0.2, v0, c3(150, 120, 90), Enum.Material.Wood, "vo")
		hop(cha, "WC_TayNam", m + 1, m + 1.25, y + 3.2, y + 3.5, v0 - 0.35, v0 - 0.2, c3(200, 200, 200), Enum.Material.Metal, "trang")
		local nhan = hop(cha, "WC_Nhan", m - 1.4, m + 1.4, y + 6.6, y + 7.1, v0 - 0.25, v0, mau, Enum.Material.SmoothPlastic, "trang") :: BasePart
		chuMat(nhan, Enum.NormalId.Front, chu, c3(255, 255, 255), 40)
	end
	-- bồn rửa tay ngoài trời
	hop(cha, "WC_BonRua", u1 + 0.6, u1 + 1.8, y + 0.5, y + 3.2, v0 + 1, v0 + 3.4, c3(235, 235, 232), Enum.Material.SmoothPlastic, "do")
end

-- ===================== TÌM NHÀ −1 =====================
local function timNha(): Model?
	local khu = workspace:FindFirstChild("Khu1")
	local nha = khu and khu:FindFirstChild("Nha")
	if not nha then
		return nil
	end
	for _, o in nha:GetChildren() do -- Nha → O_x_z / CumN → Nha_<MaNha> (không quét sâu cả bản đồ)
		local m = o:FindFirstChild("Nha_" .. MA_NHA)
		if m and m:IsA("Model") then
			return m
		end
	end
	return nil
end

local function khoiTho(m: Model): BasePart?
	local p = m:FindFirstChild("CongTrinhLon")
	if p and p:IsA("BasePart") then
		return p
	end
	local kho = ServerStorage:FindFirstChild(TEN_KHO)
	local q = kho and kho:FindFirstChild("CongTrinhLon")
	return if q and q:IsA("BasePart") then q else nil
end

function Cho.Bo(): string
	local m = timNha()
	if not m then
		return "không thấy Nha_-1"
	end
	local cu = m:FindFirstChild(TEN_MO_HINH)
	if cu then
		cu:Destroy()
	end
	local vung = workspace:FindFirstChild(TEN_VUNG)
	if vung then
		vung:Destroy()
	end
	local kho = ServerStorage:FindFirstChild(TEN_KHO)
	local p = kho and kho:FindFirstChild("CongTrinhLon")
	if p then
		p.Parent = m
		kho:Destroy()
	end
	local khu = workspace:FindFirstChild("Khu1")
	local dcn = khu and khu:FindFirstChild("DiemChucNang")
	local d17 = dcn and dcn:FindFirstChild("Diem17")
	local bang = d17 and d17:FindFirstChild("BangHieu")
	local cf = bang and bang:GetAttribute("CFGoc")
	if bang and bang:IsA("BasePart") and typeof(cf) == "CFrame" then
		bang.CFrame = cf
		bang:SetAttribute("CFGoc", nil)
	end
	return "đã trả khối thô chợ Đồng Xuân"
end

-- ===================== DỰNG =====================
function Cho.Dung(): string
	local nha = timNha()
	if not nha then
		return "không thấy Nha_-1"
	end
	local tho = khoiTho(nha)
	if not tho then
		return "không thấy khối thô CongTrinhLon"
	end
	local cu = nha:FindFirstChild(TEN_MO_HINH)
	if cu then
		cu:Destroy()
	end
	-- cất khối thô
	if tho.Parent == nha then
		local kho = ServerStorage:FindFirstChild(TEN_KHO) or Instance.new("Folder")
		kho.Name = TEN_KHO
		kho.Parent = ServerStorage
		tho.Parent = kho
	end
	local W, H, D = tho.Size.X, tho.Size.Y, tho.Size.Z
	local yDay = tho.Position.Y - H / 2
	local yMai = tho.Position.Y + H / 2
	local Y0 = yDay + 2.05 -- sàn tầng 1 (đất Terrain y = 4, vỉa hè ≈ chân + 2)
	local Y1 = Y0 + CAO_T1 -- đáy sàn tầng 2
	local Y2 = Y1 + DAY_SAN -- mặt sàn tầng 2
	local YT = Y2 + CAO_T2 -- trần tầng 2 = đáy khối tầng trên
	local nv = D / 2
	ctx.W, ctx.D, ctx.dem, ctx.stt = W, D, 0, 0
	ctx.goc = CFrame.new(tho.Position.X, 0, tho.Position.Z) * tho.CFrame.Rotation * CFrame.new(-W / 2, 0, 0)

	local mh = Instance.new("Model")
	mh.Name = TEN_MO_HINH
	mh:SetAttribute("PhienBan", 1)
	mh.Parent = nha
	local function thuMuc(ten: string): Folder
		local f = Instance.new("Folder")
		f.Name = ten
		f.Parent = mh
		return f
	end
	local vo, matTien, sap1, sap2, den, trang, diem =
		thuMuc("Vo"), thuMuc("MatTien"), thuMuc("SapTang1"), thuMuc("SapTang2"), thuMuc("Den"), thuMuc("TrangTri"), thuMuc("DiemAn")

	-- ===== SÀN =====
	local san1 = hop(vo, "SanTang1", 0, W, yDay, Y0, -nv, nv, MAU_SAN1, Enum.Material.CeramicTiles, "vo") :: BasePart
	CollectionService:AddTag(san1, "SanQuan")
	local g = GIENG
	for _, o in {
		{ U_SANH, g.u0, -nv, nv }, { g.u1, W - DAY_T, -nv, nv }, { g.u0, g.u1, -nv, -g.v }, { g.u0, g.u1, g.v, nv },
	} do
		local p = hop(vo, "SanTang2", o[1], o[2], Y1, Y2, o[3], o[4], MAU_SAN2, Enum.Material.CeramicTiles, "vo")
		if p then
			CollectionService:AddTag(p, "SanQuan")
		end
	end
	-- trần tầng 1 (mặt dưới sàn tầng 2 sơn trắng, mỏng, không va chạm)
	for _, o in { { U_SANH, g.u0, -nv, nv }, { g.u1, W - DAY_T, -nv, nv }, { g.u0, g.u1, -nv, -g.v }, { g.u0, g.u1, g.v, nv } } do
		hop(trang, "TranTang1", o[1], o[2], Y1 - 0.06, Y1, o[3], o[4], MAU_TRAN, Enum.Material.SmoothPlastic, "trang")
	end

	-- ===== KHỐI TẦNG 3+ (đặc, không vào) =====
	for _, o in { { 0, g.u0, -nv, nv }, { g.u1, W, -nv, nv }, { g.u0, g.u1, -nv, -g.v }, { g.u0, g.u1, g.v, nv } } do
		hop(vo, "KhoiTangTren", o[1], o[2], YT, yMai, o[3], o[4], MAU_TUONG, Enum.Material.Plaster, "vo")
	end
	for _, o in { { 0, g.u0, -nv, nv }, { g.u1, W, -nv, nv }, { g.u0, g.u1, -nv, -g.v }, { g.u0, g.u1, g.v, nv } } do
		hop(trang, "TranTang2", o[1], o[2], YT - 0.06, YT, o[3], o[4], MAU_TRAN, Enum.Material.SmoothPlastic, "trang")
	end

	-- ===== MẶT TIỀN TÂY: tường + 3 vòm =====
	local VOM = { { 0, 14, 14 }, { -40, 10, 12 }, { 40, 10, 12 } } -- {vc, r, hThang}
	for _, o in { { -nv, -50 }, { -30, -14 }, { 14, 30 }, { 50, nv } } do
		hop(matTien, "TuongTien", 0, DAY_T, Y0, YT, o[1], o[2], MAU_TUONG, Enum.Material.Plaster, "vo")
	end
	for _, o in VOM do
		local vc, r, ht = o[1], o[2], o[3]
		vom(matTien, vc, r, Y0, ht)
		hop(matTien, "TuongTrenVom", 0, DAY_T, Y0 + ht + r, YT, vc - r, vc + r, MAU_TUONG, Enum.Material.Plaster, "vo")
	end
	-- biển chữ trên vòm giữa + trên đầu hồi giữa
	bienChu(matTien, -0.05, YT + 2.5, YT + 9.5, -24, 24, "CHỢ ĐỒNG XUÂN", Color3.fromRGB(246, 238, 214), MAU_CHU)
	-- 3 đầu hồi tròn nhô trên mái (thân chữ nhật + nửa trên hình trụ trục theo u; viền trắng nằm sau, chỉ lộ mép)
	for _, o in { { 0, 36, 6 }, { -40, 22, 4 }, { 40, 22, 4 } } do
		local vc, rong, cao = o[1], o[2], o[3]
		hop(matTien, "DauHoi", 0, DAY_T, yMai, yMai + cao, vc - rong / 2, vc + rong / 2, MAU_TUONG, Enum.Material.Plaster, "vo")
		khoiCF(matTien, "DauHoiTron", CFrame.new(DAY_T / 2, yMai + cao, vc), Vector3.new(DAY_T, rong, rong), MAU_TUONG, Enum.Material.Plaster, "vo", "Cylinder")
		khoiCF(matTien, "VienDauHoi", CFrame.new(DAY_T / 2 + 0.2, yMai + cao, vc), Vector3.new(DAY_T,
			rong + 1.2, rong + 1.2), MAU_VIEN, Enum.Material.SmoothPlastic, "trang", "Cylinder")
	end
	khoiCF(matTien, "CuaSoTron", CFrame.new(-0.15, yMai + 13, 0), Vector3.new(0.4, 7, 7), MAU_KINH, Enum.Material.Glass, "trang", "Cylinder")
	bienChu(matTien, -0.05, yMai + 0.8, yMai + 6.2, -14, 14, "CHỢ ĐỒNG XUÂN", Color3.fromRGB(246, 238, 214), MAU_CHU)
	-- trụ trang trí mặt tiền
	for _, v in { -nv + 1.2, -100, -62, 62, 100, nv - 1.2 } do
		hop(matTien, "TruTien", -0.6, 0.1, Y0, yMai, v - 1.2, v + 1.2, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
	end

	-- ===== TƯỜNG BẮC / NAM / ĐÔNG (có cửa phụ) =====
	local CUA_BN = { { 120, 136 }, { 340, 356 } }
	for _, s in { -1, 1 } do
		local va, vb = if s < 0 then -nv else nv - DAY_T, if s < 0 then -nv + DAY_T else nv
		local u = DAY_T
		for _, c in CUA_BN do
			hop(vo, "TuongBen", u, c[1], Y0, YT, va, vb, MAU_TUONG, Enum.Material.Plaster, "vo")
			hop(vo, "TuongTrenCua", c[1], c[2], Y0 + 12, YT, va, vb, MAU_TUONG, Enum.Material.Plaster, "vo")
			u = c[2]
		end
		hop(vo, "TuongBen", u, W - DAY_T, Y0, YT, va, vb, MAU_TUONG, Enum.Material.Plaster, "vo")
	end
	hop(vo, "TuongDong", W - DAY_T, W, Y0, YT, -nv, -8, MAU_TUONG, Enum.Material.Plaster, "vo")
	hop(vo, "TuongDong", W - DAY_T, W, Y0, YT, 8, nv, MAU_TUONG, Enum.Material.Plaster, "vo")
	hop(vo, "TuongTrenCua", W - DAY_T, W, Y0 + 12, YT, -8, 8, MAU_TUONG, Enum.Material.Plaster, "vo")

	-- ===== TRANG TRÍ NGOÀI: dải cửa sổ, trụ, gờ =====
	local cao3 = (yMai - YT) / 3
	local tangNgoai = { Y2 + 4 }
	for i = 0, 2 do
		table.insert(tangNgoai, YT + i * cao3 + 3)
	end
	for i, y in tangNgoai do
		local hc = if i == 1 then 5 else math.min(5.5, cao3 - 4)
		hop(trang, "CuaSoBac", 6, W - 6, y, y + hc, -nv - 0.25, -nv, MAU_KINH, Enum.Material.Glass, "trang")
		hop(trang, "CuaSoNam", 6, W - 6, y, y + hc, nv, nv + 0.25, MAU_KINH, Enum.Material.Glass, "trang")
		hop(trang, "CuaSoDong", W, W + 0.25, y, y + hc, -nv + 6, nv - 6, MAU_KINH, Enum.Material.Glass, "trang")
		if i > 1 then
			-- mặt tiền: chừa chỗ biển chữ ở tầng 3 giữa
			if i == 2 then
				hop(trang, "CuaSoTay", -0.25, 0, y, y + hc, -nv + 6, -28, MAU_KINH, Enum.Material.Glass, "trang")
				hop(trang, "CuaSoTay", -0.25, 0, y, y + hc, 28, nv - 6, MAU_KINH, Enum.Material.Glass, "trang")
			else
				hop(trang, "CuaSoTay", -0.25, 0, y, y + hc, -nv + 6, nv - 6, MAU_KINH, Enum.Material.Glass, "trang")
			end
		end
	end
	-- song cửa sổ dọc (dải kính thành từng ô cửa)
	for v = -nv + 10, nv - 10, 8 do
		if math.abs(v) > 28 then
			hop(trang, "SongCua", -0.35, -0.05, YT + 2, yMai - 2, v - 0.4, v + 0.4, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
		end
	end
	for u = 10, W - 10, 10 do
		hop(trang, "SongCua", u - 0.4, u + 0.4, Y2 + 3, yMai - 2, -nv - 0.35, -nv - 0.05, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
		hop(trang, "SongCua", u - 0.4, u + 0.4, Y2 + 3, yMai - 2, nv + 0.05, nv + 0.35, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
	end
	for v = -nv + 10, nv - 10, 10 do
		hop(trang, "SongCua", W + 0.05, W + 0.35, Y2 + 3, yMai - 2, v - 0.4, v + 0.4, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
	end
	for u = 20, W - 20, 40 do
		if (u > 116 and u < 140) or (u > 336 and u < 360) then
			continue -- không chắn cửa phụ
		end
		hop(trang, "TruBac", u - 1, u + 1, Y0, yMai, -nv - 0.5, -nv, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
		hop(trang, "TruNam", u - 1, u + 1, Y0, yMai, nv, nv + 0.5, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
	end
	for v = -90, 90, 45 do
		if math.abs(v) < 12 then
			continue -- cửa đông
		end
		hop(trang, "TruDong", W, W + 0.5, Y0, yMai, v - 1, v + 1, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
	end
	for _, y in { YT - 0.4, yMai - 1.2 } do
		local d = if y > YT then 0.9 else 0.5
		hop(trang, "Go", -d, W + d, y, y + 1.2, -nv - d, -nv, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
		hop(trang, "Go", -d, W + d, y, y + 1.2, nv, nv + d, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
		hop(trang, "Go", W, W + d, y, y + 1.2, -nv, nv, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
		if y > YT then
			hop(trang, "Go", -d, 0, y, y + 1.2, -nv, nv, MAU_VIEN, Enum.Material.SmoothPlastic, "trang")
		end
	end

	-- ===== GIẾNG TRỜI: mái kính, xà, cửa sổ trong, lan can tầng 2 =====
	local kinh = hop(trang, "MaiKinh", g.u0, g.u1, yMai - 0.6, yMai, -g.v, g.v, Color3.fromRGB(200, 225, 235), Enum.Material.Glass, "trang") :: BasePart
	kinh.Transparency = 0.6
	for u = g.u0 + 20.5, g.u1 - 10, 20.5 do
		hop(trang, "XaMai", u - 0.5, u + 0.5, yMai - 1.6, yMai - 0.6, -g.v, g.v, MAU_SAT, Enum.Material.Metal, "trang")
	end
	for i = 0, 2 do
		local y = YT + i * cao3 + 3
		local hc = math.min(5.5, cao3 - 4)
		hop(trang, "CuaSoGieng", g.u0 + 4, g.u1 - 4, y, y + hc, -g.v, -g.v + 0.2, MAU_KINH, Enum.Material.Glass, "trang")
		hop(trang, "CuaSoGieng", g.u0 + 4, g.u1 - 4, y, y + hc, g.v - 0.2, g.v, MAU_KINH, Enum.Material.Glass, "trang")
		hop(trang, "CuaSoGieng", g.u1 - 0.2, g.u1, y, y + hc, -g.v + 4, g.v - 4, MAU_KINH, Enum.Material.Glass, "trang")
		hop(trang, "CuaSoGieng", g.u0, g.u0 + 0.2, y, y + hc, -g.v + 4, g.v - 4, MAU_KINH, Enum.Material.Glass, "trang")
	end
	local CAU_THANG = { 12, 22 } -- |v| của 2 cầu thang (mỗi bên lối giữa 1 cái)
	local lanCan = {
		{ g.u0, g.u1, -g.v - 0.4, -g.v }, { g.u0, g.u1, g.v, g.v + 0.4 }, { g.u1, g.u1 + 0.4, -g.v, g.v },
		{ g.u0 - 0.4, g.u0, -g.v, -CAU_THANG[2] - 0.5 }, { g.u0 - 0.4, g.u0, -CAU_THANG[1] + 0.5, CAU_THANG[1] - 0.5 },
		{ g.u0 - 0.4, g.u0, CAU_THANG[2] + 0.5, g.v },
	}
	for _, o in lanCan do
		local p = hop(vo, "LanCanKinh", o[1], o[2], Y2, Y2 + 3.2, o[3], o[4], Color3.fromRGB(200, 225, 235), Enum.Material.Glass, "do")
		if p then
			p.Transparency = 0.55
		end
		hop(trang, "TayVin", o[1] - 0.1, o[2] + 0.1, Y2 + 3.2, Y2 + 3.5, o[3] - 0.1, o[4] + 0.1, MAU_SAT, Enum.Material.Metal, "trang")
	end

	-- ===== CẦU THANG (2 vế, từ sàn giếng trời lên mép tây giếng) =====
	local cao = Y2 - Y0
	local dai = 25
	local soBac = 15
	local nghieng = math.atan2(cao, dai)
	for _, s in { -1, 1 } do
		local va, vb = math.min(s * CAU_THANG[1], s * CAU_THANG[2]), math.max(s * CAU_THANG[1], s * CAU_THANG[2])
		local vc = (va + vb) / 2
		-- dốc vô hình (va chạm): đầu cao ở u = g.u0, thấp dần về +u (mặt trước WedgePart nhìn về +u)
		local doc = khoiCF(vo, "DocThang", CFrame.new(g.u0 + dai / 2, Y0 + cao / 2, vc) * CFrame.Angles(0, -math.pi / 2, 0),
			Vector3.new(vb - va, cao, dai), MAU_SAN2, Enum.Material.Concrete, "do", "Wedge")
		doc.Transparency = 1
		local buoc = dai / soBac
		for k = 1, soBac do
			local ua = g.u0 + (soBac - k) * buoc
			hop(trang, "BacThang", ua, ua + buoc, Y0, Y0 + k * cao / soBac, va, vb, Color3.fromRGB(200, 196, 188), Enum.Material.Concrete, "trang")
		end
		for _, vl in { va - 0.2, vb + 0.2 } do
			local tam = CFrame.new(g.u0 + dai / 2, Y0 + cao / 2 + 1.6, vl) * CFrame.Angles(0, 0, -nghieng)
			khoiCF(vo, "LanCanThang", tam, Vector3.new(math.sqrt(dai * dai + cao * cao), 3.2, 0.4), MAU_SAT, Enum.Material.Metal, "do")
		end
	end

	-- ===== TƯỜNG CHẮN VÙNG TẦNG 2 (ngoài vùng đi được = cửa cuốn đóng) =====
	local t2 = VUNG_T2
	hop(vo, "VachSanh", t2.u0 - 0.5, t2.u0 + 0.5, Y1, YT, -nv, nv, MAU_TUONG, Enum.Material.Plaster, "vo") -- tường trong sảnh (u = 40)
	hop(vo, "CuaCuonT2", t2.u1, t2.u1 + 1, Y2, YT, -t2.v, t2.v, MAU_CUON, Enum.Material.Metal, "vo")
	for _, s in { -1, 1 } do
		hop(vo, "CuaCuonT2", t2.u0, t2.u1 + 1, Y2, YT, math.min(s * t2.v, s * (t2.v + 1)), math.max(s * t2.v, s * (t2.v + 1)), MAU_CUON, Enum.Material.Metal, "vo")
	end

	-- ===== CỘT (ngã tư lối đi, cao 2 tầng) =====
	for i = 1, #U_DAY - 1 do
		local u = U_DAY[i] + DAY_SAP.L + DAY_SAP.loiNgang / 2
		for _, v in { 27, 71, 115 } do
			for _, s in { -1, 1 } do
				hop(vo, "Cot", u - 1, u + 1, Y0, YT, s * v - 1, s * v + 1, MAU_VIEN, Enum.Material.Plaster, "vo")
			end
		end
	end

	-- ===== ĐÈN TUÝP (Neon) =====
	local MAU_DEN = Color3.fromRGB(245, 250, 255)
	local function dayDen(u0: number, u1: number, y: number, v: number)
		hop(den, "DenTuyp", u0, u1, y - 0.15, y, v - 0.2, v + 0.2, MAU_DEN, Enum.Material.Neon, "trang")
	end
	for _, v in { 0, 27, 49, 71, 93, 115 } do
		for _, s in (if v == 0 then { 1 } else { -1, 1 }) :: { number } do
			if v == 0 then
				dayDen(U_SANH + 2, g.u0 - 2, Y1 - 0.06, 0)
				dayDen(g.u1 + 2, W - 4, Y1 - 0.06, 0)
			else
				dayDen(U_SANH + 2, W - 4, Y1 - 0.06, s * v)
			end
		end
	end
	for _, v in { 0, 27, 71, 115 } do
		for _, s in (if v == 0 then { 1 } else { -1, 1 }) :: { number } do
			dayDen(4, U_SANH - 2, YT - 0.06, s * v)
		end
	end
	for _, v in { 0, 27, 49 } do
		for _, s in (if v == 0 then { 1 } else { -1, 1 }) :: { number } do
			if v == 0 then
				dayDen(t2.u0 + 2, g.u0 - 2, YT - 0.06, 0)
				dayDen(g.u1 + 2, t2.u1 - 2, YT - 0.06, 0)
			else
				dayDen(t2.u0 + 2, t2.u1 - 2, YT - 0.06, s * v)
			end
		end
	end

	-- ===== QUẦY LẤY HÀNG (điểm 17): sạp đầu tiên bên phải cửa chính =====
	local uQ, vQ0, vQ1 = 14, 11, 27
	hop(vo, "QuayLayHang", uQ, uQ + 1.6, Y0, Y0 + 3.1, vQ0, vQ1, MAU_GO, Enum.Material.Wood, "do")
	hop(trang, "MatQuay", uQ - 0.15, uQ + 1.75, Y0 + 3.1, Y0 + 3.25, vQ0 - 0.1, vQ1 + 0.1, Color3.fromRGB(176, 132, 86), Enum.Material.Wood, "trang")
	hop(vo, "KeSauQuay", uQ + 6, uQ + 7, Y0, Y0 + 8, vQ0, vQ1, MAU_GO, Enum.Material.WoodPlanks, "do")
	hop(vo, "VachQuay", uQ, uQ + 7, Y0, Y0 + 8, vQ1, vQ1 + 0.4, MAU_GO, Enum.Material.WoodPlanks, "do")
	local ngQ = Random.new(17)
	for i = 0, 3 do
		local va = vQ0 + 0.4 + i * 3.9
		for tang = 0, 2 do
			hop(trang, "HangKe", uQ + 5.2, uQ + 6, Y0 + 0.6 + tang * 2.4, Y0 + 2.2 + tang * 2.4, va, va + 3.4,
				MAU_SAP.TapHoa.tren[ngQ:NextInteger(1, #MAU_SAP.TapHoa.tren)], Enum.Material.SmoothPlastic, "trang")
		end
		hop(trang, "HangQuay", uQ + 0.2, uQ + 1.4, Y0 + 3.25, Y0 + 4.3, va + 0.3, va + 3.1,
			MAU_SAP.TapHoa.tren[ngQ:NextInteger(1, #MAU_SAP.TapHoa.tren)], Enum.Material.SmoothPlastic, "trang")
	end
	hop(trang, "BatQuay", uQ - 1.5, uQ + 7, Y0 + 8.2, Y0 + 8.7, vQ0, vQ1 + 0.4, Color3.fromRGB(230, 120, 30), Enum.Material.Fabric, "trang")
	bienChu(trang, uQ - 1.55, Y0 + 8.7, Y0 + 10.5, vQ0 + 1, vQ1 - 1, "QUẦY LẤY HÀNG", Color3.fromRGB(230, 120, 30), Color3.new(1, 1, 1))
	local choLay = diemAn(mh, "ChoLayHang", uQ - 1.3, Y0, (vQ0 + vQ1) / 2, 1, 0)
	choLay:SetAttribute("SauQuay", 3.2)
	nguoi(diem, "Chu", uQ + 4.2, Y0, vQ0 + 3, -1, 0, true)

	-- ===== BẢNG HIỆU ĐIỂM 17 (DungKhu1 gắn giữa mặt tiền = lơ lửng giữa vòm cửa chính): dời lên trụ tường bên phải vòm =====
	local khu = workspace:FindFirstChild("Khu1")
	local dcn = khu and khu:FindFirstChild("DiemChucNang")
	local d17 = dcn and dcn:FindFirstChild("Diem17")
	local bang = d17 and d17:FindFirstChild("BangHieu")
	if bang and bang:IsA("BasePart") then
		if bang:GetAttribute("CFGoc") == nil then
			bang:SetAttribute("CFGoc", bang.CFrame) -- Bo() trả về chỗ cũ
		end
		local tam = ctx.goc * Vector3.new(-0.35, Y0 + 9, 22)
		local ra = ctx.goc:VectorToWorldSpace(Vector3.new(-1, 0, 0))
		bang.CFrame = CFrame.lookAt(tam, tam + ra)
	end

	-- ===== DÃY SẠP TẦNG 1 =====
	local ng = Random.new(1889)
	local soDay1, soDay2 = 0, 0
	for cot, u0 in U_DAY do
		local L = math.min(DAY_SAP.L, W - DAY_T - 2 - u0)
		if L < 16 then
			continue
		end
		for hang = 1, SO_HANG do
			local vA = LOI_GIUA + (hang - 1) * (DAY_SAP.sau + DAY_SAP.loiDoc)
			for _, s in { -1, 1 } do
				-- hàng 1 trong vùng giếng trời: để trống làm sân giữa chợ (cầu thang)
				if hang == 1 and u0 + L > g.u0 and u0 < g.u1 then
					continue
				end
				daySap(sap1, diem, u0, L, vA, s, Y0, loaiSap(1, cot, hang, s), ng, ng:NextNumber() < 0.5)
				soDay1 += 1
			end
		end
	end
	-- ===== BIỂN TÊN KHU (19/12): treo dưới trần ở lối dọc |v| = 27 / 71 / 115, chữ = 2 loại sạp 2 bên lối =====
	for cot, u0 in U_DAY do
		local L = math.min(DAY_SAP.L, W - DAY_T - 2 - u0)
		if L < 16 then
			continue
		end
		for _, c in { 27, 71, 115 } do
			local hTrai = math.floor((c - 4 - LOI_GIUA - DAY_SAP.sau) / (DAY_SAP.sau + DAY_SAP.loiDoc) + 0.5) + 1
			for _, s in { -1, 1 } do
				local ten: { string } = {}
				for _, h in { hTrai, hTrai + 1 } do
					local trongGieng = h == 1 and u0 + L > g.u0 and u0 < g.u1
					if h >= 1 and h <= SO_HANG and not trongGieng then
						for _, lo in string.split(loaiSap(1, cot, h, s), "/") do
							local t = (MAU_SAP[lo] or MAU_SAP.TapHoa).ten
							if not table.find(ten, t) then
								table.insert(ten, t)
							end
						end
					end
				end
				if #ten > 0 then
					bienKhu(trang, u0 + L / 2, Y1 - 4.6, s * c, table.concat(ten, " · "))
				end
			end
		end
	end
	-- ===== DÃY SẠP TẦNG 2 (hành lang quanh giếng trời) =====
	for cot, u0 in U_DAY do
		local L = DAY_SAP.L
		if u0 < t2.u0 or u0 + L > t2.u1 - 1 then
			continue
		end
		for hang = 1, SO_HANG do
			local vA = LOI_GIUA + (hang - 1) * (DAY_SAP.sau + DAY_SAP.loiDoc)
			if vA + DAY_SAP.sau > t2.v - 1 then
				break
			end
			for _, s in { -1, 1 } do
				if hang == 1 and u0 + L > g.u0 and u0 < g.u1 then
					continue
				end
				daySap(sap2, diem, u0, L, vA, s, Y2, loaiSap(2, cot, hang, s), ng, ng:NextNumber() < 0.5)
				soDay2 += 1
			end
		end
	end

	-- ===== NGOÀI CHỢ (19/12, anh: "bố trí bãi gửi xe và có bảo vệ như ngoài đời … muốn vào chợ thì phải gửi xe ở các cổng vào",
	-- "bố trí nhà vệ sinh công cộng như chợ thật") =====
	local cuVung = workspace:FindFirstChild(TEN_VUNG)
	if cuVung then
		cuVung:Destroy()
	end
	local vung = Instance.new("Model")
	vung.Name = TEN_VUNG
	vung.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- máy nào cũng có sẵn (vùng sáng, chắn xe, bảo vệ: ít khối)
	vung:SetAttribute("GiaGuiXe", 3000)
	vung.Parent = workspace
	local ngoai = thuMuc("NgoaiCho")
	thamSoDat.FilterDescendantsInstances = { mh, vung }
	pcall(function()
		game:GetService("PhysicsService"):RegisterCollisionGroup(NHOM_CHAN)
	end)
	-- vùng "trong chợ" (tầng 1 + tầng 2): NgayDem làm sáng khi camera ở trong, GuiXeCho cấm lái xe trong này
	local vTrong = hop(vung, "TrongCho", 0, W, Y0 - 1, YT + 1, -nv, nv, c3(255, 255, 255), Enum.Material.SmoothPlastic, "trang") :: BasePart
	vTrong.Transparency = 1
	vTrong.CanQuery = false
	-- vùng bãi gửi xe (server đọc: xuống xe trong vùng = gửi xe). Attribute BaoVe = tên bảo vệ trông bãi, Ten = tên hiện cho người chơi
	local function vungBai(ten: string, hien: string, bv: number, u0: number, u1: number, v0: number, v1: number)
		local b = hop(vung, ten, u0, u1, Y0 - 3, Y0 + 9, v0, v1, c3(0, 120, 255), Enum.Material.SmoothPlastic, "trang") :: BasePart
		b.Transparency = 1
		b.CanQuery = false
		b:SetAttribute("Ten", hien)
		b:SetAttribute("BaoVe", "BaoVe_" .. bv)
		CollectionService:AddTag(b, "BaiGuiXe")
	end
	local yD = matDat(-6, 58)
	local ngB = Random.new(2611)
	local soXe = 0
	-- 1) Cổng chính (mặt tây, ra phố Đồng Xuân): 2 bãi 2 bên 3 vòm cửa, ô đỗ vuông góc mặt chợ, đầu xe quay vào chợ
	for _, sv in { -1, 1 } do
		soXe += dayO(ngoai, ngB, -1.2, if sv < 0 then -127 else 57, 0, 1, -1, 0, 23, 11)
		local yc = matDat(-4, sv * 54)
		choi(ngoai, -4, yc, sv * 54, -1, 0, "3.000đ")
		baoVe(vung, if sv < 0 then 1 else 2, -8.5, matDat(-8.5, sv * 52), sv * 52.5, -1, 0)
		cotBienP(ngoai, -13, matDat(-13, sv * 92), sv * 92, -1, 0)
	end
	-- vùng bãi chỉ tới bó vỉa (không lấn ra lòng đường: đi xe ngang qua / dừng dưới đường không bị tính gửi xe).
	-- Vỉa hè rộng hẹp khác nhau → chia dải 8 studs, mỗi dải sâu tới bó vỉa gần nhất (cùng tên bãi, cùng bảo vệ).
	for _, sv in { -1, 1 } do
		for va = 3, 123, 8 do
			local sau = 30
			for _, dv in { 0.5, 4, 7.5 } do
				sau = math.min(sau, toiBoVia(-1.2, sv * (va + dv), -1, 0, 30))
			end
			local v0, v1 = if sv < 0 then -(va + 8) else va, if sv < 0 then -va else va + 8
			if sv < 0 then
				vungBai("BaiXe_CongChinh_Bac", "Bãi xe cổng chính", 1, -1.2 - math.max(sau, 4), 1, v0, v1)
			else
				vungBai("BaiXe_CongChinh_Nam", "Bãi xe cổng chính", 2, -1.2 - math.max(sau, 4), 1, v0, v1)
			end
		end
	end
	-- 2) Cổng bắc (cửa phụ u 120 … 136, ra phía bãi chợ xe cũ): 2 bãi 2 bên lối vào, 2 dãy ô đầu xe quay vào chợ
	for _, o in { { 86, 9 }, { 142, 9 } } do
		soXe += dayO(ngoai, ngB, o[1], -136.5, 1, 0, 0, -1, o[2], 9.5)
		soXe += dayO(ngoai, ngB, o[1], -152, 1, 0, 0, -1, o[2], 9.5)
	end
	choi(ngoai, 139.5, matDat(139.5, -139.5), -139.5, 0, -1, "3.000đ")
	baoVe(vung, 3, 135.5, matDat(135.5, -143), -143, 0, -1)
	cotBienP(ngoai, 128, matDat(128, -170), -170, 0, -1)
	vungBai("BaiXe_CongBac", "Bãi xe cổng bắc", 3, 82, 172, -176, -135)
	-- 3) Cổng đông (cửa v −8 … 8): 2 bãi 2 bên lối vào, ô đỗ vuông góc mặt chợ
	for _, sv in { -1, 1 } do
		local vb = if sv < 0 then -61 else 16
		soXe += dayO(ngoai, ngB, 481.5, vb, 0, 1, 1, 0, 15, 10)
		soXe += dayO(ngoai, ngB, 500, vb, 0, 1, 1, 0, 15, 10)
	end
	choi(ngoai, 484.5, matDat(484.5, 12.5), 12.5, 1, 0, "3.000đ")
	baoVe(vung, 4, 488, matDat(488, 10), 10, 1, 0)
	cotBienP(ngoai, 530, matDat(530, 0), 6, 1, 0)
	vungBai("BaiXe_CongDong", "Bãi xe cổng đông", 4, 480, 536, -64, 64)
	-- 4) Nhà vệ sinh công cộng: góc bãi cổng đông, cửa quay về lối vào chợ
	nhaVeSinh(ngoai, 484, 500, 68, 84, (matDat(492, 76)))
	-- 5) Chắn xe ở mọi cửa (người đi bộ vào được, xe không vào được → phải gửi ở bãi)
	for _, o in { { 0, 14 }, { -40, 10 }, { 40, 10 } } do
		chanCua(vung, ngoai, -1.4, -0.4, o[1] - o[2], o[1] + o[2], yD)
	end
	for _, c in CUA_BN do
		chanCua(vung, ngoai, c[1], c[2], -nv - 1.4, -nv - 0.4, Y0)
		chanCua(vung, ngoai, c[1], c[2], nv + 0.4, nv + 1.4, Y0)
	end
	chanCua(vung, ngoai, W + 0.4, W + 1.4, -8, 8, Y0)

	return string.format("Chợ Đồng Xuân: %d khối · %d dãy sạp tầng 1 · %d dãy tầng 2 · %d sạp bán được · %d xe đỗ trong bãi · sàn T1 y=%.2f, T2 y=%.2f, trần T2 y=%.2f",
		ctx.dem, soDay1, soDay2, ctx.stt, soXe, Y0, Y2, YT)
end

return Cho
