--!strict
-- LaiThuXe (LocalScript) — StarterPlayer/StarterPlayerScripts/Client/LaiThuXe
-- Bước 1.8 (Kế hoạch): LÁI THỬ một khối xe đơn giản trên điện thoại để đo
--   • tốc độ trung bình thực tế (km/h) trên bản đồ Khu 1 thật,
--   • thời gian chạy hết tuyến dài nhất (Đồng Xuân → Tràng Tiền),
--   • FPS và bộ nhớ trên máy thật.
-- ĐÂY LÀ CÔNG CỤ THỬ TẠM (khối thô): xe chạy theo cách "trượt có kiểm soát" ở máy người chơi,
-- chưa có vật lý thật, chưa có server kiểm tra. Xe thật làm ở bước 3.1 (VehicleController + server chống hack).
-- Xe thử chỉ người lái nhìn thấy; người khác chỉ thấy nhân vật ngồi trượt trên đường.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")
local GuiService = game:GetService("GuiService")

local nguoiChoi = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local DiemKhu1 = require(Shared:WaitForChild("DiemKhu1") :: ModuleScript) :: any

-- ===================== THÔNG SỐ 5 XE GỐC (LỘ TRÌNH mục D5.8) =====================
type CapXe = { ten: string, maxKmh: number, tgTangToc: number, phanh: number, mau: Color3 }
local CAP_XE: { CapXe } = {
	{ ten = "Xe đạp – Chiến Mã Của Bố", maxKmh = 29, tgTangToc = 6, phanh = 12, mau = Color3.fromRGB(60, 140, 90) },
	{ ten = "Xe số – Lì Đòn", maxKmh = 50, tgTangToc = 7, phanh = 18, mau = Color3.fromRGB(200, 60, 50) },
	{ ten = "Xe ga tầm trung – Cốp Vô Cực", maxKmh = 59, tgTangToc = 7.5, phanh = 20, mau = Color3.fromRGB(240, 240, 235) },
	{ ten = "Xe ga cao cấp – Sếp Ơi", maxKmh = 68, tgTangToc = 8, phanh = 22, mau = Color3.fromRGB(40, 40, 45) },
	{ ten = "Phân khối lớn – Ngầu Lòi", maxKmh = 79, tgTangToc = 7, phanh = 18, mau = Color3.fromRGB(255, 140, 0) },
}
local TROI_CHAM = 4 -- thả ga: xe tự chậm dần (studs/s²)
local LUI_TOI_DA = DonVi.KmhSangStudsGiay(5) -- lùi chậm tối đa 5 km/h (#43)
local BUOC_LEN_TOI_DA = 1.2 -- bậc cao hơn mức này (studs) coi như tường
local KHOI_VA = Vector3.new(1.6, 2.6, 1.6) -- khối dò va chạm phía trước

-- ===================== TRẠNG THÁI =====================
local dangLai = false
local capChon = 2 -- mặc định xe số
local vanToc = 0 -- studs/s (âm = lùi)
local huong = 0 -- góc quay quanh trục Y (radian)
local viTri = Vector3.zero -- điểm chạm đất của xe
local nhanGa, nhanPhanh = false, false
local laiMucTieu, laiHienTai = 0, 0
local laiTrai, laiPhai, laiCan = false, false, 0
local tgGiuPhanhKhiDung = 0
local tgGiuPhanh = 0
local caoHRP = 3
local moHinhXe: Model? = nil
-- camera bám đuôi xe (#44): tự quay theo hướng xe, chạy nhanh thì lùi xa + góc rộng, vuốt / giữ chuột phải để nhìn quanh
local camYaw = 0 -- góc camera đang dùng (đuổi theo hướng xe)
local camLechNhin = 0 -- góc lệch do người chơi vuốt nhìn quanh
local tgTuLucVuot = 99 -- giây kể từ lần vuốt cuối (sau 1 giây thì camera tự quay về sau xe)
local giuChuotPhai = false
local FOV_GOC = 70
local ketNoiLai: { RBXScriptConnection } = {}

-- đo đạc
local dangDo = false
local doQuangDuong, doThoiGian, doThoiGianChay, doQuangDuongChay, doMax = 0, 0, 0, 0, 0
local lichSu: { string } = {}

-- ===================== TRA PHỐ & GIỚI HẠN TỐC ĐỘ (lưới ô 80 studs) =====================
type Doan = { x1: number, z1: number, x2: number, z2: number, ten: string, gioiHan: number }
local O_LUOI = 80
local luoi: { [string]: { Doan } } = {}
do
	local nut = BanDo.nut
	for _, d in BanDo.doan do
		local diem = { nut[d[1]][1], nut[d[1]][2] }
		for _, v in d[9] or {} do
			table.insert(diem, v)
		end
		table.insert(diem, nut[d[2]][1])
		table.insert(diem, nut[d[2]][2])
		local tenPho = BanDo.ten[d[3]] or ""
		for i = 1, #diem - 3, 2 do
			local doan: Doan = { x1 = diem[i], z1 = diem[i + 1], x2 = diem[i + 2], z2 = diem[i + 3], ten = tenPho, gioiHan = d[6] }
			for ox = math.floor(math.min(doan.x1, doan.x2) / O_LUOI), math.floor(math.max(doan.x1, doan.x2) / O_LUOI) do
				for oz = math.floor(math.min(doan.z1, doan.z2) / O_LUOI), math.floor(math.max(doan.z1, doan.z2) / O_LUOI) do
					local k = ox .. "," .. oz
					luoi[k] = luoi[k] or {}
					table.insert(luoi[k], doan)
				end
			end
		end
	end
end

local function phoGanNhat(p: Vector3): (string, number?)
	local ox, oz = math.floor(p.X / O_LUOI), math.floor(p.Z / O_LUOI)
	local tot, kc = nil :: Doan?, math.huge
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, d in luoi[(ox + dx) .. "," .. (oz + dz)] or {} do
				local ax, az = d.x2 - d.x1, d.z2 - d.z1
				local L2 = ax * ax + az * az
				local t = if L2 > 0 then math.clamp(((p.X - d.x1) * ax + (p.Z - d.z1) * az) / L2, 0, 1) else 0
				local qx, qz = d.x1 + ax * t - p.X, d.z1 + az * t - p.Z
				local k = qx * qx + qz * qz
				if k < kc then
					kc, tot = k, d
				end
			end
		end
	end
	if tot and kc < 40 * 40 then
		return (if tot.ten ~= "" then tot.ten else "Đường không tên"), tot.gioiHan
	end
	return "Ngoài đường", nil
end

-- ===================== GIAO DIỆN (tối giản, bố cục như app chỉ đường / đồng hồ xe máy) =====================
-- Màn hình lái chỉ còn: tên phố (giữa trên) · đồng hồ km/h + biển giới hạn (giữa dưới) ·
-- 2 nút lái (góc trái dưới) · GA + PHANH (góc phải dưới) · nút Menu (góc phải trên).
-- Mọi thứ khác (đổi xe, đo, dịch chuyển, FPS…) nằm trong menu "Menu", chỉ mở khi cần.
local gui = Instance.new("ScreenGui")
gui.Name = "LaiThuGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- ZIndex chỉ so giữa các khung cùng cha (con luôn nằm trên cha)
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets -- tránh tai thỏ / góc bo của điện thoại
gui.Parent = nguoiChoi:WaitForChild("PlayerGui")

-- tự co giãn theo cỡ màn hình (điện thoại nhỏ thì thu nhỏ cả giao diện)
local coGian = Instance.new("UIScale")
coGian.Parent = gui
local function capNhatCoGian()
	local kt = gui.AbsoluteSize
	if kt.X > 0 and kt.Y > 0 then
		coGian.Scale = math.clamp(math.min(kt.X / 900, kt.Y / 430), 0.65, 1.15)
	end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(capNhatCoGian)
capNhatCoGian()

local TOI = Color3.fromRGB(22, 24, 30)
local function bo(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end
local function taoNut(ten: string, chu: string, vt: UDim2, kt: UDim2, mau: Color3, cha: Instance?, neo: Vector2?): TextButton
	local b = Instance.new("TextButton")
	b.Name = ten
	b.Text = chu
	b.AnchorPoint = neo or Vector2.zero
	b.Position = vt
	b.Size = kt
	b.BackgroundColor3 = mau
	b.BackgroundTransparency = 0.2
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextScaled = true
	b.Font = Enum.Font.GothamBold
	b.AutoButtonColor = true
	bo(b, 12)
	local le = Instance.new("UIPadding")
	le.PaddingLeft, le.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	le.PaddingTop, le.PaddingBottom = UDim.new(0, 7), UDim.new(0, 7)
	le.Parent = b
	b.Parent = cha or gui
	return b
end
local function taoChu(ten: string, cha: Instance, kt: UDim2, coChu: number, dam: boolean?): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = ten
	t.Size = kt
	t.BackgroundTransparency = 1
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = if dam then Enum.Font.GothamBlack else Enum.Font.GothamMedium
	t.TextSize = coChu
	t.Text = ""
	t.Parent = cha
	return t
end

-- nút lên xe (chỉ hiện khi đang đi bộ)
local nutLai = taoNut("NutLaiThu", "🛵 Lái thử", UDim2.new(1, -12, 0, 12), UDim2.fromOffset(150, 46), Color3.fromRGB(25, 113, 194), gui, Vector2.new(1, 0))

-- tên phố đang đi: viên thuốc nhỏ giữa trên (như app chỉ đường)
local oTenPho = Instance.new("Frame")
oTenPho.Name = "TenPho"
oTenPho.AnchorPoint = Vector2.new(0.5, 0)
oTenPho.Position = UDim2.new(0.5, 0, 0, 10)
oTenPho.Size = UDim2.fromOffset(220, 34)
oTenPho.AutomaticSize = Enum.AutomaticSize.X
oTenPho.BackgroundColor3 = TOI
oTenPho.BackgroundTransparency = 0.25
oTenPho.Parent = gui
bo(oTenPho, 17)
local chuTenPho = taoChu("Chu", oTenPho, UDim2.fromScale(1, 1), 17, false)
chuTenPho.AutomaticSize = Enum.AutomaticSize.X
do
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0, 16), UDim.new(0, 16)
	p.Parent = oTenPho
end

-- viên đo (chỉ hiện khi đang đo): ngay dưới tên phố
local oDo = Instance.new("Frame")
oDo.Name = "DangDo"
oDo.AnchorPoint = Vector2.new(0.5, 0)
oDo.Position = UDim2.new(0.5, 0, 0, 50)
oDo.Size = UDim2.fromOffset(300, 28)
oDo.BackgroundColor3 = Color3.fromRGB(200, 60, 50)
oDo.BackgroundTransparency = 0.15
oDo.Parent = gui
bo(oDo, 14)
local chuDo = taoChu("Chu", oDo, UDim2.fromScale(1, 1), 15, false)

-- đồng hồ tốc độ giữa dưới: số to + "km/h", bên cạnh là biển giới hạn tốc độ tròn viền đỏ (như biển thật)
local dongHoKhung = Instance.new("Frame")
dongHoKhung.Name = "DongHo"
dongHoKhung.AnchorPoint = Vector2.new(0.5, 1)
dongHoKhung.Position = UDim2.new(0.5, 0, 1, -10)
dongHoKhung.Size = UDim2.fromOffset(214, 72)
dongHoKhung.BackgroundColor3 = TOI
dongHoKhung.BackgroundTransparency = 0.3
dongHoKhung.Parent = gui
bo(dongHoKhung, 18)
local soTocDo = taoChu("So", dongHoKhung, UDim2.new(0, 96, 1, -8), 46, true)
soTocDo.Position = UDim2.fromOffset(6, 0)
soTocDo.TextXAlignment = Enum.TextXAlignment.Right
local chuKmh = taoChu("DonVi", dongHoKhung, UDim2.fromOffset(40, 20), 14, false)
chuKmh.Position = UDim2.new(0, 106, 1, -30)
chuKmh.Text = "km/h"
chuKmh.TextXAlignment = Enum.TextXAlignment.Left
chuKmh.TextTransparency = 0.25
local bienGioiHan = Instance.new("TextLabel")
bienGioiHan.Name = "BienGioiHan"
bienGioiHan.AnchorPoint = Vector2.new(1, 0.5)
bienGioiHan.Position = UDim2.new(1, -8, 0.5, 0)
bienGioiHan.Size = UDim2.fromOffset(48, 48)
bienGioiHan.BackgroundColor3 = Color3.new(1, 1, 1)
bienGioiHan.TextColor3 = Color3.fromRGB(20, 20, 20)
bienGioiHan.Font = Enum.Font.GothamBlack
bienGioiHan.TextSize = 20
bienGioiHan.Parent = dongHoKhung
bo(bienGioiHan, 24)
do
	local vien = Instance.new("UIStroke")
	vien.Color = Color3.fromRGB(215, 30, 30)
	vien.Thickness = 5
	vien.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	vien.Parent = bienGioiHan
end

-- CẦN LÁI ẢO (điện thoại): đặt ngón cái ở NỬA TRÁI màn hình, cần hiện ra đúng chỗ chạm.
--   đẩy lên = ga (đẩy càng xa càng mạnh) · kéo xuống = phanh (đứng yên kéo xuống giữ một chút = lùi)
--   kéo trái / phải = lái. Thả tay thì cần biến mất. Nửa phải màn hình vuốt để nhìn quanh.
-- Máy tính không hiện gì: dùng W A S D / phím mũi tên.
local laCamUng = UserInputService.TouchEnabled
local BAN_KINH_CAN = 55 -- px (đơn vị GUI): kéo hết cỡ = 100%
local mucGa, mucPhanh, laiCanAo = 0, 0, 0
local chamCan: InputObject? = nil
local gocCan = Vector2.zero
local vongCan = Instance.new("Frame")
vongCan.Name = "CanLai"
vongCan.AnchorPoint = Vector2.new(0.5, 0.5)
vongCan.Size = UDim2.fromOffset(BAN_KINH_CAN * 2, BAN_KINH_CAN * 2)
vongCan.BackgroundColor3 = Color3.new(1, 1, 1)
vongCan.BackgroundTransparency = 0.85
vongCan.Visible = false
vongCan.Parent = gui
bo(vongCan, BAN_KINH_CAN)
do
	local v = Instance.new("UIStroke")
	v.Color = Color3.new(1, 1, 1)
	v.Transparency = 0.5
	v.Thickness = 2
	v.Parent = vongCan
end
local numCan = Instance.new("Frame")
numCan.Name = "Num"
numCan.AnchorPoint = Vector2.new(0.5, 0.5)
numCan.Position = UDim2.fromScale(0.5, 0.5)
numCan.Size = UDim2.fromOffset(44, 44)
numCan.BackgroundColor3 = Color3.new(1, 1, 1)
numCan.BackgroundTransparency = 0.35
numCan.Parent = vongCan
bo(numCan, 22)
-- gợi ý mờ lúc mới lên xe (tự ẩn sau vài giây)
local goiYCan = Instance.new("TextLabel")
goiYCan.Name = "GoiYCanLai"
goiYCan.AnchorPoint = Vector2.new(0, 1)
goiYCan.Position = UDim2.new(0, 24, 1, -24)
goiYCan.Size = UDim2.fromOffset(230, 44)
goiYCan.BackgroundColor3 = TOI
goiYCan.BackgroundTransparency = 0.4
goiYCan.TextColor3 = Color3.new(1, 1, 1)
goiYCan.Font = Enum.Font.GothamMedium
goiYCan.TextSize = 13
goiYCan.TextWrapped = true
goiYCan.Text = "Chạm giữ nửa trái màn hình:\nđẩy lên ga · kéo xuống phanh · trái/phải lái"
goiYCan.Visible = false
goiYCan.Parent = gui
bo(goiYCan, 10)

local function datCan(viTriCham: Vector2)
	local lech = (viTriCham - gocCan) / coGian.Scale -- đổi về đơn vị GUI
	if lech.Magnitude > BAN_KINH_CAN then
		lech = lech.Unit * BAN_KINH_CAN
	end
	numCan.Position = UDim2.new(0.5, lech.X, 0.5, lech.Y)
	local x, y = lech.X / BAN_KINH_CAN, lech.Y / BAN_KINH_CAN
	laiCanAo = if math.abs(x) > 0.15 then x else 0
	mucGa = if y < -0.2 then math.clamp((-y - 0.2) / 0.7, 0, 1) else 0
	mucPhanh = if y > 0.25 then math.clamp((y - 0.25) / 0.6, 0, 1) else 0
end

local function thaCan()
	chamCan = nil
	mucGa, mucPhanh, laiCanAo = 0, 0, 0
	vongCan.Visible = false
end

UserInputService.TouchStarted:Connect(function(input: InputObject, daXuLy: boolean)
	if daXuLy or chamCan or not laCamUng then
		return
	end
	local p = Vector2.new(input.Position.X, input.Position.Y)
	if p.X - gui.AbsolutePosition.X > gui.AbsoluteSize.X * 0.5 then
		return -- nửa phải: để vuốt nhìn quanh
	end
	chamCan = input
	gocCan = p
	local trongGui = (p - gui.AbsolutePosition) / coGian.Scale -- đổi toạ độ chạm sang toạ độ trong khung giao diện
	vongCan.Position = UDim2.fromOffset(trongGui.X, trongGui.Y)
	vongCan.Visible = true
	goiYCan.Visible = false
	datCan(p)
end)
UserInputService.TouchMoved:Connect(function(input: InputObject)
	if input == chamCan then
		datCan(Vector2.new(input.Position.X, input.Position.Y))
	end
end)
UserInputService.TouchEnded:Connect(function(input: InputObject)
	if input == chamCan then
		thaCan()
	end
end)

-- nút Menu (góc phải trên) mở menu lái thử
local nutMenu = taoNut("NutMenu", "Menu", UDim2.new(1, -12, 0, 12), UDim2.fromOffset(84, 40), TOI, gui, Vector2.new(1, 0))
bo(nutMenu, 20)
local menu = Instance.new("Frame")
menu.Name = "Menu"
menu.AnchorPoint = Vector2.new(1, 0)
menu.Position = UDim2.new(1, -12, 0, 64)
menu.Size = UDim2.fromOffset(250, 0)
menu.AutomaticSize = Enum.AutomaticSize.Y
menu.BackgroundColor3 = TOI
menu.BackgroundTransparency = 0.1
menu.Visible = false
menu.Parent = gui
bo(menu, 14)
do
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 6)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = menu
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	p.PaddingTop, p.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	p.Parent = menu
end
local XAM = Color3.fromRGB(70, 72, 82)
local function nutMenuCon(ten: string, chu: string, thuTu: number, mau: Color3?): TextButton
	local b = taoNut(ten, chu, UDim2.new(), UDim2.new(1, 0, 0, 36), mau or XAM, menu)
	b.LayoutOrder = thuTu
	return b
end
local nutDoiXe = nutMenuCon("NutDoiXe", "🔁 Đổi xe", 1)
local nutDo = nutMenuCon("NutDo", "⏱ Bắt đầu đo", 2, Color3.fromRGB(40, 150, 70))
local nutDongXuan = nutMenuCon("NutDongXuan", "📍 Tới chợ Đồng Xuân", 3)
local nutTrangTien = nutMenuCon("NutTrangTien", "📍 Tới Tràng Tiền", 4)
local nutDung = nutMenuCon("NutDungXe", "🛠 Dựng lại xe", 5)
local nutXuong = nutMenuCon("NutXuongXe", "✖ Xuống xe", 6, Color3.fromRGB(190, 55, 45))
local chuMenu = taoChu("ThongTin", menu, UDim2.new(1, 0, 0, 0), 13, false)
chuMenu.LayoutOrder = 7
chuMenu.AutomaticSize = Enum.AutomaticSize.Y
chuMenu.TextWrapped = true
chuMenu.TextXAlignment = Enum.TextXAlignment.Left
chuMenu.TextTransparency = 0.15

local function capNhatNutDoiXe()
	nutDoiXe.Text = "🔁 Đổi xe: " .. ((CAP_XE[capChon].ten:match("^(.-)%s+–") or CAP_XE[capChon].ten))
end
capNhatNutDoiXe()

nutMenu.Activated:Connect(function()
	menu.Visible = not menu.Visible
end)

-- ===================== BẢN ĐỒ (#42: chỉ hiện trên bản đồ, không có mũi tên 3D giữa phố) =====================
-- • Bản đồ nhỏ góc trái trên: luôn hiện khi lái, MỜ để không che đường, xoay theo hướng xe (hướng đi luôn ở trên),
--   chỉ vẽ các đoạn đường quanh xe (bán kính ~700 studs) để nhẹ máy; vẽ lại khi xe đi xa khỏi tâm lần vẽ trước.
-- • Bấm vào bản đồ nhỏ (hoặc nút "Bản đồ") để mở bản đồ lớn cả Khu 1 (Bắc ở trên), bấm lần nữa / ✕ để đóng.
-- Bản khối thô này vẽ đường bằng các khung GUI; bản chính thức dùng ảnh 2D vẽ sẵn (#42).
type Net = { x1: number, z1: number, x2: number, z2: number, loai: number }
local tatCaNet: { Net } = {}
local bienMinX, bienMaxX, bienMinZ, bienMaxZ = math.huge, -math.huge, math.huge, -math.huge
do
	local nut = BanDo.nut
	for _, d in BanDo.doan do
		local diem = { nut[d[1]][1], nut[d[1]][2] }
		for _, v in d[9] or {} do
			table.insert(diem, v)
		end
		table.insert(diem, nut[d[2]][1])
		table.insert(diem, nut[d[2]][2])
		for i = 1, #diem - 3, 2 do
			table.insert(tatCaNet, { x1 = diem[i], z1 = diem[i + 1], x2 = diem[i + 2], z2 = diem[i + 3], loai = d[4] })
			bienMinX, bienMaxX = math.min(bienMinX, diem[i]), math.max(bienMaxX, diem[i])
			bienMinZ, bienMaxZ = math.min(bienMinZ, diem[i + 1]), math.max(bienMaxZ, diem[i + 1])
		end
	end
end
local DAY_NET = { 5, 4, 3, 2, 2 } -- bề dày nét (px) theo loại: đường lớn → ngõ cụt
local MAU_NET = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(240, 240, 240), Color3.fromRGB(215, 218, 225), Color3.fromRGB(170, 175, 185), Color3.fromRGB(150, 155, 165) }

-- vẽ 1 nét thẳng (khung xoay) từ (ax, ay) tới (bx, by) theo px, trong khung cha
local function veNet(cha: Instance, ax: number, ay: number, bx: number, by: number, day: number, mau: Color3)
	local dx, dy = bx - ax, by - ay
	local dai = math.sqrt(dx * dx + dy * dy)
	if dai < 0.5 then
		return
	end
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.new(0.5, (ax + bx) / 2, 0.5, (ay + by) / 2)
	f.Size = UDim2.fromOffset(dai + day * 0.6, day)
	f.Rotation = math.deg(math.atan2(dy, dx))
	f.BackgroundColor3 = mau
	f.BorderSizePixel = 0
	f.Parent = cha
end

-- ----- bản đồ nhỏ -----
-- Tự cắt nét đường theo khung (không dựa vào ClipsDescendants / CanvasGroup vì nét xoay có thể tràn ra ngoài
-- trên một số máy). Dùng lại một "bể" khung có sẵn, mỗi lần chỉ đổi vị trí / độ dài / góc → nhẹ cho điện thoại.
local CO_NHO = 150 -- px
local TI_LE_NHO = 0.3 -- px / stud (150 px ≈ 500 studs ≈ 140 m)
local banDoNho = Instance.new("Frame")
banDoNho.Name = "BanDoNho"
banDoNho.Position = UDim2.fromOffset(12, 62)
banDoNho.Size = UDim2.fromOffset(CO_NHO, CO_NHO)
banDoNho.BackgroundColor3 = Color3.fromRGB(30, 36, 46)
banDoNho.BackgroundTransparency = 0.45 -- mờ để vẫn nhìn thấy đường phía sau
banDoNho.Parent = gui
bo(banDoNho, 18)
local lopNet = Instance.new("Frame") -- chứa các nét đường
lopNet.Name = "Net"
lopNet.BackgroundTransparency = 1
lopNet.Size = UDim2.fromScale(1, 1)
lopNet.Parent = banDoNho
local muiTenNho = Instance.new("TextLabel") -- mũi tên xe ở giữa, luôn chỉ lên (hướng đi)
muiTenNho.AnchorPoint = Vector2.new(0.5, 0.5)
muiTenNho.Position = UDim2.fromScale(0.5, 0.5)
muiTenNho.Size = UDim2.fromOffset(22, 22)
muiTenNho.BackgroundTransparency = 1
muiTenNho.Text = "▲"
muiTenNho.TextScaled = true
muiTenNho.TextColor3 = Color3.fromRGB(40, 150, 255)
muiTenNho.TextStrokeTransparency = 0.3
muiTenNho.ZIndex = 5
muiTenNho.Parent = banDoNho
local chuBac = Instance.new("TextLabel") -- chữ "B" (hướng Bắc) chạy trên viền theo góc xoay
chuBac.AnchorPoint = Vector2.new(0.5, 0.5)
chuBac.Size = UDim2.fromOffset(18, 18)
chuBac.BackgroundColor3 = Color3.fromRGB(215, 30, 30)
chuBac.Text = "B"
chuBac.TextColor3 = Color3.new(1, 1, 1)
chuBac.Font = Enum.Font.GothamBold
chuBac.TextSize = 12
chuBac.ZIndex = 5
chuBac.Parent = banDoNho
bo(chuBac, 9)
local nutMoBanDo = Instance.new("TextButton") -- bấm vào bản đồ nhỏ để mở bản đồ lớn
nutMoBanDo.Name = "MoBanDoLon"
nutMoBanDo.Size = UDim2.fromScale(1, 1)
nutMoBanDo.BackgroundTransparency = 1
nutMoBanDo.Text = ""
nutMoBanDo.ZIndex = 6
nutMoBanDo.Parent = banDoNho
local nhanBanDo = taoNut("NutBanDo", "🗺️ Bản đồ", UDim2.fromOffset(12 + CO_NHO / 2, 62 + CO_NHO + 6), UDim2.fromOffset(110, 30), TOI, gui, Vector2.new(0.5, 0))

local tamVeNho = Vector2.new(math.huge, math.huge)
local ganNho: { Net } = {} -- các đoạn đường trong bán kính ~700 studs quanh tâm lần lọc gần nhất
local beNet: { Frame } = {}
local tgVeNho = 0

-- cắt đoạn thẳng (ax, ay)–(bx, by) theo hình vuông [-h, h] (Liang–Barsky); trả về đoạn còn lại hoặc nil
local function catDoan(ax: number, ay: number, bx: number, by: number, h: number): (number?, number?, number?, number?)
	local t0, t1 = 0, 1
	local dx, dy = bx - ax, by - ay
	for _, pq in { { -dx, ax + h }, { dx, h - ax }, { -dy, ay + h }, { dy, h - ay } } do
		local p, q = pq[1], pq[2]
		if p == 0 then
			if q < 0 then
				return nil, nil, nil, nil
			end
		else
			local r = q / p
			if p < 0 then
				if r > t1 then return nil, nil, nil, nil end
				if r > t0 then t0 = r end
			else
				if r < t0 then return nil, nil, nil, nil end
				if r < t1 then t1 = r end
			end
		end
	end
	return ax + dx * t0, ay + dy * t0, ax + dx * t1, ay + dy * t1
end

local function capNhatBanDoNho(dt: number, x: number, z: number, gocXoay: number)
	tgVeNho += dt
	if tgVeNho < 1 / 30 then
		return -- vẽ tối đa 30 lần / giây là đủ mượt
	end
	tgVeNho = 0
	if (Vector2.new(x, z) - tamVeNho).Magnitude > 250 then
		tamVeNho = Vector2.new(x, z)
		table.clear(ganNho)
		for _, n in tatCaNet do
			local mx, mz = (n.x1 + n.x2) / 2 - x, (n.z1 + n.z2) / 2 - z
			if mx * mx + mz * mz < 700 * 700 then
				table.insert(ganNho, n)
			end
		end
	end
	-- xoay theo chiều kim đồng hồ một góc = hướng xe, để hướng đi luôn ở phía trên
	local c, sn = math.cos(gocXoay), math.sin(gocXoay)
	local h = CO_NHO / 2 - 3
	local k = 0
	for _, n in ganNho do
		local ax, ay = (n.x1 - x) * TI_LE_NHO, (n.z1 - z) * TI_LE_NHO
		local bx, by = (n.x2 - x) * TI_LE_NHO, (n.z2 - z) * TI_LE_NHO
		ax, ay = ax * c - ay * sn, ax * sn + ay * c
		bx, by = bx * c - by * sn, bx * sn + by * c
		local cax, cay, cbx, cby = catDoan(ax, ay, bx, by, h)
		if cax and cay and cbx and cby then
			local dx, dy = cbx - cax, cby - cay
			local dai = math.sqrt(dx * dx + dy * dy)
			if dai > 0.5 then
				k += 1
				local f = beNet[k]
				if not f then
					f = Instance.new("Frame")
					f.AnchorPoint = Vector2.new(0.5, 0.5)
					f.BorderSizePixel = 0
					f.Parent = lopNet
					beNet[k] = f
				end
				local day = DAY_NET[n.loai] or 2
				f.Visible = true
				f.Position = UDim2.new(0.5, (cax + cbx) / 2, 0.5, (cay + cby) / 2)
				f.Size = UDim2.fromOffset(dai + day * 0.6, day)
				f.Rotation = math.deg(math.atan2(dy, dx))
				f.BackgroundColor3 = MAU_NET[n.loai] or MAU_NET[3]
			end
		end
	end
	for i = k + 1, #beNet do
		beNet[i].Visible = false
	end
	local r = CO_NHO / 2 - 12
	chuBac.Position = UDim2.new(0.5, r * sn, 0.5, -r * c)
end

-- ----- bản đồ lớn (cả Khu 1, Bắc ở trên) -----
local MAU_DIEM: { [string]: Color3 } = {
	["Quán lấy hàng – đồ ăn"] = Color3.fromRGB(232, 89, 12),
	["Quán lấy hàng – tạp hóa"] = Color3.fromRGB(47, 158, 68),
	["Quán lấy hàng – hàng giá trị"] = Color3.fromRGB(112, 72, 232),
	["Xe & dịch vụ cho xe"] = Color3.fromRGB(25, 113, 194),
	["Đời sống shipper"] = Color3.fromRGB(194, 37, 92),
	["Nơi giao – trường học"] = Color3.fromRGB(240, 170, 0),
	["Nơi giao – bệnh viện"] = Color3.fromRGB(21, 150, 170),
}
local manLon = Instance.new("Frame")
manLon.Name = "BanDoLon"
manLon.AnchorPoint = Vector2.new(0.5, 0.5)
manLon.Position = UDim2.fromScale(0.5, 0.5)
manLon.Size = UDim2.fromScale(0.62, 0.9)
manLon.BackgroundColor3 = Color3.fromRGB(28, 34, 44)
manLon.BackgroundTransparency = 0
manLon.Visible = false
manLon.ZIndex = 20
manLon.Parent = gui
bo(manLon, 18)
local khungLon = Instance.new("Frame") -- vùng vẽ giữ đúng tỉ lệ bản đồ
khungLon.Name = "Khung"
khungLon.AnchorPoint = Vector2.new(0.5, 0.5)
khungLon.Position = UDim2.fromScale(0.5, 0.5)
khungLon.Size = UDim2.fromScale(0.96, 0.94)
khungLon.BackgroundTransparency = 1
khungLon.Parent = manLon
do
	local tl = Instance.new("UIAspectRatioConstraint")
	tl.AspectRatio = (bienMaxX - bienMinX) / (bienMaxZ - bienMinZ)
	tl.Parent = khungLon
end
local muiTenLon = Instance.new("TextLabel")
muiTenLon.AnchorPoint = Vector2.new(0.5, 0.5)
muiTenLon.Size = UDim2.fromOffset(20, 20)
muiTenLon.BackgroundTransparency = 1
muiTenLon.Text = "▲"
muiTenLon.TextScaled = true
muiTenLon.TextColor3 = Color3.fromRGB(40, 150, 255)
muiTenLon.TextStrokeTransparency = 0
muiTenLon.ZIndex = 30
muiTenLon.Parent = khungLon
local goiY = taoChu("GoiY", manLon, UDim2.new(1, -20, 0, 18), 13, false)
goiY.AnchorPoint = Vector2.new(0.5, 1)
goiY.Position = UDim2.new(0.5, 0, 1, -6)
goiY.Text = "Chạm vào bản đồ để chọn điểm đến"
goiY.TextTransparency = 0.3
goiY.ZIndex = 30
local nutDongBanDo = taoNut("Dong", "×", UDim2.new(1, -8, 0, 8), UDim2.fromOffset(36, 36), Color3.fromRGB(70, 72, 82), manLon, Vector2.new(1, 0))
nutDongBanDo.ZIndex = 30
bo(nutDongBanDo, 18)

local daVeLon = false
local veTuyenLonSau: (() -> ())? = nil -- gán sau (phần chỉ đường) để vẽ lại tuyến khi vẽ lại bản đồ lớn
local tiLeLon = 0
local function veBanDoLon()
	local kt = khungLon.AbsoluteSize
	if kt.X < 10 then
		return
	end
	local cu = khungLon:FindFirstChild("NoiDung")
	if cu then
		cu:Destroy()
	end
	local noi = Instance.new("Frame") -- gốc toạ độ: tâm khung
	noi.Name = "NoiDung"
	noi.BackgroundTransparency = 1
	noi.Position = UDim2.fromScale(0.5, 0.5)
	noi.Size = UDim2.fromOffset(0, 0)
	noi.Parent = khungLon
	tiLeLon = (kt.X / coGian.Scale) / (bienMaxX - bienMinX) -- đơn vị GUI (trước UIScale)
	local cx, cz = (bienMinX + bienMaxX) / 2, (bienMinZ + bienMaxZ) / 2
	for _, n in tatCaNet do
		veNet(noi, (n.x1 - cx) * tiLeLon, (n.z1 - cz) * tiLeLon, (n.x2 - cx) * tiLeLon, (n.z2 - cz) * tiLeLon,
			({ 4, 3, 2, 1.5, 1.5 })[n.loai] or 2, MAU_NET[n.loai] or MAU_NET[3])
	end
	-- viền hồ Hoàn Kiếm
	local ho = BanDo.hoVien
	for i = 1, #ho - 1 do
		veNet(noi, (ho[i][1] - cx) * tiLeLon, (ho[i][2] - cz) * tiLeLon, (ho[i + 1][1] - cx) * tiLeLon, (ho[i + 1][2] - cz) * tiLeLon, 2, Color3.fromRGB(80, 160, 230))
	end
	-- chấm các điểm chức năng (quán lấy hàng, trường, bệnh viện…)
	for _, d in DiemKhu1.diem do
		local mau = MAU_DIEM[d[2]]
		if mau then
			local c = Instance.new("Frame")
			c.AnchorPoint = Vector2.new(0.5, 0.5)
			c.Position = UDim2.new(0.5, (d[6] - cx) * tiLeLon, 0.5, (d[7] - cz) * tiLeLon)
			c.Size = UDim2.fromOffset(7, 7)
			c.BackgroundColor3 = mau
			c.BorderSizePixel = 0
			c.Parent = noi
			bo(c, 3)
		end
	end
	daVeLon = true
	if veTuyenLonSau then
		veTuyenLonSau()
	end
end

local function batTatBanDoLon(mo: boolean?)
	local moRa = if mo == nil then not manLon.Visible else mo
	manLon.Visible = moRa
	if moRa and not daVeLon then
		task.defer(veBanDoLon) -- chờ 1 khung để biết kích thước thật rồi mới vẽ
	end
end
nutMoBanDo.Activated:Connect(function() batTatBanDoLon() end)
nhanBanDo.Activated:Connect(function() batTatBanDoLon() end)
nutDongBanDo.Activated:Connect(function() batTatBanDoLon(false) end)
khungLon:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if manLon.Visible then
		daVeLon = false
		task.defer(veBanDoLon)
	else
		daVeLon = false
	end
end)

local function capNhatBanDoLon(x: number, z: number, goc: number)
	if not (manLon.Visible and daVeLon) then
		return
	end
	local cx, cz = (bienMinX + bienMaxX) / 2, (bienMinZ + bienMaxZ) / 2
	muiTenLon.Position = UDim2.new(0.5, (x - cx) * tiLeLon, 0.5, (z - cz) * tiLeLon)
	muiTenLon.Rotation = -math.deg(goc) -- bản đồ lớn Bắc ở trên: mũi tên xoay theo hướng xe
end

-- ===================== CHỈ ĐƯỜNG (dùng lại cho app Ship Phố ở bước 3.5) =====================
-- Bấm 1 chỗ trên bản đồ lớn để đặt điểm đến → tìm đường ngắn nhất theo đường thật (Dijkstra trên BanDoKhu1,
-- tôn trọng phố một chiều) → tô xanh trên 2 bản đồ + biển hướng dẫn "Còn 120 m · Rẽ trái vào Hàng Gai".
-- Đi lệch khỏi tuyến > 35 studs thì tự tìm lại đường. Tới gần điểm đến (< 25 studs) thì báo "Đã đến nơi".
type Canh = { toi: number, dai: number, doan: number }
local keNut: { [number]: { Canh } } = {}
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
		local L = tl[#tl]
		keNut[d[1]] = keNut[d[1]] or {}
		keNut[d[2]] = keNut[d[2]] or {}
		if d[5] ~= -1 then -- được đi a → b
			table.insert(keNut[d[1]], { toi = d[2], dai = L, doan = i })
		end
		if d[5] ~= 1 then -- được đi b → a
			table.insert(keNut[d[2]], { toi = d[1], dai = L, doan = i })
		end
	end
end

-- chiếu một điểm lên mạng đường: trả về (chỉ số đoạn, quãng đường từ đầu a, điểm chiếu)
local function chieuLenDuong(p: Vector2): (number, number, Vector2)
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

-- lấy phần polyline của đoạn i từ quãng s1 tới s2 (s1 > s2 nghĩa là đi ngược b → a)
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

type DiemTuyen = { p: Vector2, ten: string }
local tuyen: { DiemTuyen } = {} -- tuyến hiện tại (rỗng = không chỉ đường)
local tichLuyTuyen: { number } = {}
local diemDen: Vector2? = nil
local daiTuyen = 0
local daDen = false

local function timDuong(tu: Vector2, den: Vector2): boolean
	local dA, sA, pA = chieuLenDuong(tu)
	local dB, sB, pB = chieuLenDuong(den)
	local doanA, doanB = BanDo.doan[dA], BanDo.doan[dB]
	local LA, LB = tichLuyDoan[dA][#tichLuyDoan[dA]], tichLuyDoan[dB][#tichLuyDoan[dB]]
	-- Dijkstra (khoảng 500 nút: quét mảng đơn giản là đủ nhanh)
	local kc: { [number]: number } = {}
	local truoc: { [number]: { nut: number?, doan: number } } = {}
	local xong: { [number]: boolean } = {}
	if doanA[5] ~= 1 then kc[doanA[1]] = sA; truoc[doanA[1]] = { nut = nil, doan = dA } end -- đi về phía a
	if doanA[5] ~= -1 then
		local c = LA - sA
		if not kc[doanA[2]] or c < kc[doanA[2]] then kc[doanA[2]] = c; truoc[doanA[2]] = { nut = nil, doan = dA } end
	end
	while true do
		local u, best = nil :: number?, math.huge
		for n, v in kc do
			if not xong[n] and v < best then u, best = n, v end
		end
		if not u then break end
		xong[u] = true
		for _, c in keNut[u] or {} do
			local moi = best + c.dai
			if not kc[c.toi] or moi < kc[c.toi] then
				kc[c.toi] = moi
				truoc[c.toi] = { nut = u, doan = c.doan }
			end
		end
	end
	-- chọn cách vào đoạn đích: từ a (đi a → b) hoặc từ b (đi b → a)
	local tot, quaNut = math.huge, nil :: number?
	if doanB[5] ~= -1 and kc[doanB[1]] and kc[doanB[1]] + sB < tot then tot, quaNut = kc[doanB[1]] + sB, doanB[1] end
	if doanB[5] ~= 1 and kc[doanB[2]] and kc[doanB[2]] + (LB - sB) < tot then tot, quaNut = kc[doanB[2]] + (LB - sB), doanB[2] end
	local thang = dA == dB and ((sB >= sA and doanA[5] ~= -1) or (sB < sA and doanA[5] ~= 1))
	local moi: { DiemTuyen } = {}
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
	if thang and math.abs(sB - sA) <= tot then
		them(phanDoan(dA, sA, sB), tenDoan(dA))
	elseif quaNut then
		-- lần ngược chuỗi nút từ nút vào đoạn đích về điểm xuất phát
		local chuoi: { { nut: number, doan: number, tuNut: number? } } = {}
		local n: number? = quaNut
		while n do
			local tr = truoc[n]
			table.insert(chuoi, 1, { nut = n, doan = tr.doan, tuNut = tr.nut })
			n = tr.nut
		end
		for idx, buoc in chuoi do
			local d = BanDo.doan[buoc.doan]
			local L = tichLuyDoan[buoc.doan][#tichLuyDoan[buoc.doan]]
			local sDen = if buoc.nut == d[1] then 0 else L
			if idx == 1 then
				them(phanDoan(buoc.doan, sA, sDen), tenDoan(buoc.doan))
			else
				them(phanDoan(buoc.doan, L - sDen, sDen), tenDoan(buoc.doan))
			end
		end
		them(phanDoan(dB, if quaNut == doanB[1] then 0 else LB, sB), tenDoan(dB))
	else
		return false
	end
	table.insert(moi, 1, { p = tu, ten = moi[1] and moi[1].ten or "" })
	tuyen = moi
	tichLuyTuyen = { 0 }
	for k = 2, #tuyen do
		tichLuyTuyen[k] = tichLuyTuyen[k - 1] + (tuyen[k].p - tuyen[k - 1].p).Magnitude
	end
	daiTuyen = tichLuyTuyen[#tichLuyTuyen]
	diemDen = pB
	daDen = false
	return true
end

-- vị trí trên tuyến: (quãng đã đi theo tuyến, khoảng cách lệch khỏi tuyến)
local function viTriTrenTuyen(p: Vector2): (number, number)
	local totS, totK = 0, math.huge
	for k = 1, #tuyen - 1 do
		local a, b = tuyen[k].p, tuyen[k + 1].p
		local ab = b - a
		local L2 = ab:Dot(ab)
		local t = if L2 > 0 then math.clamp((p - a):Dot(ab) / L2, 0, 1) else 0
		local kc = (p - (a + ab * t)).Magnitude
		if kc < totK then
			totK, totS = kc, tichLuyTuyen[k] + math.sqrt(L2) * t
		end
	end
	return totS, totK
end

-- tìm chỗ rẽ tiếp theo sau quãng s: (quãng tới chỗ rẽ, kiểu rẽ, tên phố mới)
local function choReTiepTheo(s: number): (number?, string, string)
	for k = 3, #tuyen - 1 do -- bỏ đoạn nối đầu tiên (từ chỗ xe đứng ra mép đường)
		if tichLuyTuyen[k] > s + 3 then
			local vao = tuyen[k].p - tuyen[k - 1].p
			local ra = tuyen[k + 1].p - tuyen[k].p
			if vao.Magnitude > 0.1 and ra.Magnitude > 0.1 then
				local u, v = vao.Unit, ra.Unit
				local goc = math.deg(math.atan2(u.X * v.Y - u.Y * v.X, u:Dot(v))) -- dương = rẽ phải (Z hướng Nam)
				local doiPho = tuyen[k + 1].ten ~= tuyen[k].ten
				-- cùng một phố mà chỉ là khúc cong (ví dụ quanh hồ) thì không báo rẽ, trừ khi bẻ gắt
				if not doiPho and math.abs(goc) < 100 then
					continue
				end
				if math.abs(goc) > 150 then
					return tichLuyTuyen[k], "quay", tuyen[k + 1].ten
				elseif goc > 35 then
					return tichLuyTuyen[k], "phai", tuyen[k + 1].ten
				elseif goc < -35 then
					return tichLuyTuyen[k], "trai", tuyen[k + 1].ten
				elseif doiPho then
					return tichLuyTuyen[k], "thang", tuyen[k + 1].ten
				end
			end
		end
	end
	return nil, "den", ""
end

-- ----- giao diện chỉ đường: biển xanh giữa trên (như app chỉ đường khi đi xe) -----
local bienChiDuong = Instance.new("Frame")
bienChiDuong.Name = "ChiDuong"
bienChiDuong.AnchorPoint = Vector2.new(0.5, 0)
bienChiDuong.Position = UDim2.new(0.5, 0, 0, 8)
bienChiDuong.Size = UDim2.fromOffset(330, 54)
bienChiDuong.BackgroundColor3 = Color3.fromRGB(16, 120, 80)
bienChiDuong.BackgroundTransparency = 0.08
bienChiDuong.Visible = false
bienChiDuong.ZIndex = 30 -- luôn nằm trên bản đồ lớn
bienChiDuong.Parent = gui
bo(bienChiDuong, 14)
local muiTenRe = taoChu("MuiTen", bienChiDuong, UDim2.fromOffset(48, 54), 30, true)
muiTenRe.Position = UDim2.fromOffset(6, 0)
local chuKhoangCach = taoChu("KhoangCach", bienChiDuong, UDim2.new(1, -100, 0, 26), 20, true)
chuKhoangCach.Position = UDim2.fromOffset(58, 4)
chuKhoangCach.TextXAlignment = Enum.TextXAlignment.Left
local chuHuongDan = taoChu("HuongDan", bienChiDuong, UDim2.new(1, -100, 0, 20), 14, false)
chuHuongDan.Position = UDim2.fromOffset(58, 29)
chuHuongDan.TextXAlignment = Enum.TextXAlignment.Left
chuHuongDan.TextTruncate = Enum.TextTruncate.AtEnd
local nutHuyDuong = taoNut("Huy", "×", UDim2.new(1, -8, 0.5, 0), UDim2.fromOffset(34, 34), Color3.fromRGB(10, 80, 55), bienChiDuong, Vector2.new(1, 0.5))
bo(nutHuyDuong, 17)

local beTuyenNho: { Frame } = {}
local ghimNho = Instance.new("TextLabel") -- ghim điểm đến trên bản đồ nhỏ (sát viền nếu còn xa)
ghimNho.AnchorPoint = Vector2.new(0.5, 1)
ghimNho.Size = UDim2.fromOffset(20, 20)
ghimNho.BackgroundTransparency = 1
ghimNho.Text = "📍"
ghimNho.TextScaled = true
ghimNho.ZIndex = 4
ghimNho.Visible = false
ghimNho.Parent = banDoNho

local function veTuyenLon()
	local cu = khungLon:FindFirstChild("Tuyen")
	if cu then
		cu:Destroy()
	end
	if #tuyen < 2 or not daVeLon then
		return
	end
	local noi = Instance.new("Frame")
	noi.Name = "Tuyen"
	noi.BackgroundTransparency = 1
	noi.Position = UDim2.fromScale(0.5, 0.5)
	noi.Size = UDim2.fromOffset(0, 0)
	noi.ZIndex = 10
	noi.Parent = khungLon
	local cx, cz = (bienMinX + bienMaxX) / 2, (bienMinZ + bienMaxZ) / 2
	for k = 1, #tuyen - 1 do
		local a, b = tuyen[k].p, tuyen[k + 1].p
		veNet(noi, (a.X - cx) * tiLeLon, (a.Y - cz) * tiLeLon, (b.X - cx) * tiLeLon, (b.Y - cz) * tiLeLon, 5, Color3.fromRGB(40, 150, 255))
	end
	if diemDen then
		local g = Instance.new("TextLabel")
		g.AnchorPoint = Vector2.new(0.5, 1)
		g.Position = UDim2.new(0.5, (diemDen.X - cx) * tiLeLon, 0.5, (diemDen.Y - cz) * tiLeLon)
		g.Size = UDim2.fromOffset(24, 24)
		g.BackgroundTransparency = 1
		g.Text = "📍"
		g.TextScaled = true
		g.Parent = noi
	end
end

local function huyChiDuong()
	tuyen, tichLuyTuyen, diemDen, daiTuyen, daDen = {}, {}, nil, 0, false
	bienChiDuong.Visible = false
	ghimNho.Visible = false
	for _, f in beTuyenNho do
		f.Visible = false
	end
	veTuyenLon()
end
nutHuyDuong.Activated:Connect(huyChiDuong)

local function datDiemDen(den: Vector2)
	if timDuong(Vector2.new(viTri.X, viTri.Z), den) then
		bienChiDuong.Visible = true
		veTuyenLon()
	end
end

-- bấm lên bản đồ lớn để đặt điểm đến
local lopCham = Instance.new("TextButton")
lopCham.Name = "ChamDatDiemDen"
lopCham.Size = UDim2.fromScale(1, 1)
lopCham.BackgroundTransparency = 1
lopCham.Text = ""
lopCham.ZIndex = 25
lopCham.Parent = khungLon
lopCham.InputBegan:Connect(function(input: InputObject)
	if not (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		return
	end
	if not daVeLon then
		return
	end
	local goc, kt = khungLon.AbsolutePosition, khungLon.AbsoluteSize
	local p = Vector2.new(input.Position.X, input.Position.Y)
	-- bù phần thanh trên cùng của Roblox nếu toạ độ chạm lệch khỏi khung
	if p.Y < goc.Y or p.Y > goc.Y + kt.Y then
		local inset = GuiService:GetGuiInset()
		p = if p.Y - inset.Y >= goc.Y and p.Y - inset.Y <= goc.Y + kt.Y then p - inset else p + inset
	end
	local tiLeThat = tiLeLon * coGian.Scale -- px thật trên màn hình / stud
	local cx, cz = (bienMinX + bienMaxX) / 2, (bienMinZ + bienMaxZ) / 2
	local x = cx + (p.X - (goc.X + kt.X / 2)) / tiLeThat
	local z = cz + (p.Y - (goc.Y + kt.Y / 2)) / tiLeThat
	datDiemDen(Vector2.new(x, z))
end)

local tgTimLai = 0
local function capNhatChiDuong(dt: number, gocXoay: number, vMax: number)
	if #tuyen < 2 or daDen then
		return
	end
	local p = Vector2.new(viTri.X, viTri.Z)
	local s, lech = viTriTrenTuyen(p)
	tgTimLai += dt
	if lech > 35 and tgTimLai > 1.5 and diemDen then
		tgTimLai = 0
		local den = diemDen
		if timDuong(p, den) then
			veTuyenLon()
			s, lech = viTriTrenTuyen(p)
		end
	end
	local conLai = math.max(0, daiTuyen - s)
	if diemDen and ((diemDen - p).Magnitude < 25 or conLai < 15) then
		muiTenRe.Text = "🏁"
		chuKhoangCach.Text = "Đã đến nơi"
		chuHuongDan.Text = "Tuyến dài " .. DonVi.DinhDangKhoangCach(daiTuyen)
		daDen = true
		task.delay(3, function()
			if daDen then
				huyChiDuong()
			end
		end)
		return
	end
	local sRe, kieu, phoMoi = choReTiepTheo(s)
	local phut = math.max(1, math.floor(conLai / (vMax * 0.6) / 60 + 0.5))
	if sRe then
		muiTenRe.Text = ({ trai = "⬅", phai = "➡", thang = "⬆", quay = "↩" } :: { [string]: string })[kieu] or "⬆"
		chuKhoangCach.Text = DonVi.DinhDangKhoangCach(sRe - s)
		local loi = ({ trai = "Rẽ trái vào ", phai = "Rẽ phải vào ", thang = "Đi thẳng vào ", quay = "Quay đầu, đi " } :: { [string]: string })[kieu] or ""
		chuHuongDan.Text = loi .. phoMoi .. " · còn " .. DonVi.DinhDangKhoangCach(conLai) .. " · ~" .. phut .. " phút"
	else
		muiTenRe.Text = "⬆"
		chuKhoangCach.Text = DonVi.DinhDangKhoangCach(conLai)
		chuHuongDan.Text = "Đi thẳng tới nơi · ~" .. phut .. " phút"
	end
	-- vẽ tuyến lên bản đồ nhỏ (cùng phép xoay + cắt khung như nét đường)
	local c, sn = math.cos(gocXoay), math.sin(gocXoay)
	local h = CO_NHO / 2 - 3
	local k = 0
	for i = 1, #tuyen - 1 do
		local a, b = tuyen[i].p, tuyen[i + 1].p
		local ax, ay = (a.X - p.X) * TI_LE_NHO, (a.Y - p.Y) * TI_LE_NHO
		local bx, by = (b.X - p.X) * TI_LE_NHO, (b.Y - p.Y) * TI_LE_NHO
		ax, ay = ax * c - ay * sn, ax * sn + ay * c
		bx, by = bx * c - by * sn, bx * sn + by * c
		local cax, cay, cbx, cby = catDoan(ax, ay, bx, by, h)
		if cax and cay and cbx and cby then
			local dx, dy = cbx - cax, cby - cay
			local dai = math.sqrt(dx * dx + dy * dy)
			if dai > 0.5 then
				k += 1
				local f = beTuyenNho[k]
				if not f then
					f = Instance.new("Frame")
					f.AnchorPoint = Vector2.new(0.5, 0.5)
					f.BorderSizePixel = 0
					f.BackgroundColor3 = Color3.fromRGB(40, 150, 255)
					f.ZIndex = 3
					f.Parent = lopNet
					beTuyenNho[k] = f
				end
				f.Visible = true
				f.Position = UDim2.new(0.5, (cax + cbx) / 2, 0.5, (cay + cby) / 2)
				f.Size = UDim2.fromOffset(dai + 3, 5)
				f.Rotation = math.deg(math.atan2(dy, dx))
			end
		end
	end
	for i = k + 1, #beTuyenNho do
		beTuyenNho[i].Visible = false
	end
	if diemDen then
		local gx, gy = (diemDen.X - p.X) * TI_LE_NHO, (diemDen.Y - p.Y) * TI_LE_NHO
		gx, gy = gx * c - gy * sn, gx * sn + gy * c
		ghimNho.Position = UDim2.new(0.5, math.clamp(gx, -h + 6, h - 6), 0.5, math.clamp(gy, -h + 16, h))
		ghimNho.Visible = true
	end
end

veTuyenLonSau = veTuyenLon

local function hienDieuKhien(hien: boolean)
	nutLai.Visible = not hien
	nutMenu.Visible, oTenPho.Visible, dongHoKhung.Visible = hien, hien, hien
	banDoNho.Visible, nhanBanDo.Visible = hien, hien
	if not hien then
		huyChiDuong()
	end
	manLon.Visible = false
	if hien then
		tamVeNho = Vector2.new(math.huge, math.huge) -- vẽ lại bản đồ nhỏ ở chỗ mới
	end
	menu.Visible = false
	oDo.Visible = false
	thaCan()
	goiYCan.Visible = hien and laCamUng
	if hien and laCamUng then
		task.delay(6, function()
			goiYCan.Visible = false
		end)
	end
end
hienDieuKhien(false)


-- ===================== BÀN PHÍM / TAY CẦM =====================
local function xuLyPhim(ten: string, trangThai: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
	local bat = trangThai == Enum.UserInputState.Begin or (trangThai == Enum.UserInputState.Change and input.Position.Z > 0.2)
	if trangThai == Enum.UserInputState.End or trangThai == Enum.UserInputState.Cancel then
		bat = false
	end
	if ten == "LaiThu_Ga" then
		nhanGa = bat
	elseif ten == "LaiThu_Phanh" then
		nhanPhanh = bat
	elseif ten == "LaiThu_Trai" then
		laiTrai = bat
	elseif ten == "LaiThu_Phai" then
		laiPhai = bat
	elseif ten == "LaiThu_CanLai" then
		laiCan = if math.abs(input.Position.X) > 0.15 then input.Position.X else 0
	end
	return Enum.ContextActionResult.Sink
end

local function ganPhim(bat: boolean)
	if bat then
		ContextActionService:BindAction("LaiThu_Ga", xuLyPhim, false, Enum.KeyCode.W, Enum.KeyCode.Up, Enum.KeyCode.ButtonR2)
		ContextActionService:BindAction("LaiThu_Phanh", xuLyPhim, false, Enum.KeyCode.S, Enum.KeyCode.Down, Enum.KeyCode.ButtonL2)
		ContextActionService:BindAction("LaiThu_Trai", xuLyPhim, false, Enum.KeyCode.A, Enum.KeyCode.Left, Enum.KeyCode.DPadLeft)
		ContextActionService:BindAction("LaiThu_Phai", xuLyPhim, false, Enum.KeyCode.D, Enum.KeyCode.Right, Enum.KeyCode.DPadRight)
		ContextActionService:BindAction("LaiThu_CanLai", xuLyPhim, false, Enum.KeyCode.Thumbstick1)
	else
		for _, t in { "LaiThu_Ga", "LaiThu_Phanh", "LaiThu_Trai", "LaiThu_Phai", "LaiThu_CanLai" } do
			ContextActionService:UnbindAction(t)
		end
	end
	nhanGa, nhanPhanh, laiTrai, laiPhai, laiCan = false, false, false, false, 0
end

-- bật / tắt bộ điều khiển đi bộ mặc định của Roblox
local function dieuKhienMacDinh(bat: boolean)
	-- không chờ (WaitForChild): game có thể không có PlayerModule mặc định; khi đó nhân vật ngồi (Sit) cũng không tự đi
	local ps = nguoiChoi:FindFirstChild("PlayerScripts")
	local mod = ps and ps:FindFirstChild("PlayerModule")
	if not mod then
		return
	end
	local ok, pm = pcall(function()
		return require(mod :: any) :: any
	end)
	if ok and pm then
		local controls = pm:GetControls()
		if bat then controls:Enable() else controls:Disable() end
	end
end

-- ===================== MÔ HÌNH XE THỬ (chỉ ở máy người lái) =====================
local function taoXe(hrp: BasePart)
	if moHinhXe then
		moHinhXe:Destroy()
	end
	local cap = CAP_XE[capChon]
	local m = Instance.new("Model")
	m.Name = "XeThu"
	local function khoi(ten: string, kt: Vector3, lech: CFrame, mau: Color3, vl: Enum.Material?, hinh: Enum.PartType?)
		local p = Instance.new("Part")
		p.Name = ten
		p.Size = kt
		p.Shape = hinh or Enum.PartType.Block
		p.Color = mau
		p.Material = vl or Enum.Material.SmoothPlastic
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.Massless = true
		p.CastShadow = false
		p.CFrame = hrp.CFrame * lech
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = hrp, p
		w.Parent = p
		p.Parent = m
	end
	local day = -caoHRP -- mặt đất so với tâm HRP
	local quay = CFrame.Angles(0, 0, math.rad(90))
	khoi("BanhTruoc", Vector3.new(0.5, 2, 2), CFrame.new(0, day + 1, -2.1) * quay, Color3.fromRGB(30, 30, 30), nil, Enum.PartType.Cylinder)
	khoi("BanhSau", Vector3.new(0.5, 2, 2), CFrame.new(0, day + 1, 2.1) * quay, Color3.fromRGB(30, 30, 30), nil, Enum.PartType.Cylinder)
	khoi("Than", Vector3.new(1.1, 1.2, 4), CFrame.new(0, day + 1.6, 0), cap.mau)
	khoi("DenPha", Vector3.new(0.6, 0.4, 0.2), CFrame.new(0, day + 2.4, -2.3), Color3.fromRGB(255, 245, 200), Enum.Material.Neon)
	m.Parent = workspace
	moHinhXe = m
end

-- ===================== ĐO ĐẠC =====================
local function dinhDangKmh(studsMoiGiay: number): string
	return string.format("%d km/h", math.floor(DonVi.StudsGiaySangKmh(studsMoiGiay) + 0.5))
end

local function ketThucDo()
	if not dangDo then
		return
	end
	dangDo = false
	oDo.Visible = false
	nutDo.Text = "⏱ Bắt đầu đo"
	nutDo.BackgroundColor3 = Color3.fromRGB(40, 150, 70)
	local tb = if doThoiGian > 0 then doQuangDuong / doThoiGian else 0
	local tbChay = if doThoiGianChay > 0 then doQuangDuongChay / doThoiGianChay else 0
	local dong = string.format("%s: %s / %s · TB %s (khi chạy %s) · max %s",
		CAP_XE[capChon].ten:match("^[^–]+") or "", DonVi.DinhDangKhoangCach(doQuangDuong), DonVi.DinhDangThoiGian(doThoiGian),
		dinhDangKmh(tb), dinhDangKmh(tbChay), dinhDangKmh(doMax))
	table.insert(lichSu, 1, dong)
	if #lichSu > 3 then
		table.remove(lichSu)
	end
	print("[LaiThu] " .. dong)
end

nutDo.Activated:Connect(function()
	if dangDo then
		ketThucDo()
	else
		dangDo = true
		doQuangDuong, doThoiGian, doThoiGianChay, doQuangDuongChay, doMax = 0, 0, 0, 0, 0
		nutDo.Text = "■ Dừng đo"
		nutDo.BackgroundColor3 = Color3.fromRGB(190, 55, 45)
		oDo.Visible = true
		menu.Visible = false
	end
end)

-- ===================== VÒNG LẶP LÁI =====================
local thamSoVa = RaycastParams.new()
thamSoVa.FilterType = Enum.RaycastFilterType.Exclude
thamSoVa.RespectCanCollide = true -- bàn ghế, biển… không va chạm thì xe đi xuyên

local function timMatDat(x: number, yCu: number, z: number): number?
	local kq = workspace:Raycast(Vector3.new(x, yCu + 4, z), Vector3.new(0, -14, 0), thamSoVa)
	return if kq then kq.Position.Y else nil
end

local thamSoCam = RaycastParams.new()
thamSoCam.FilterType = Enum.RaycastFilterType.Exclude
thamSoCam.RespectCanCollide = true

local function capNhatCamera(dt: number, hrp: BasePart, vMax: number)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	cam.CameraType = Enum.CameraType.Scriptable
	-- 1) góc camera đuổi theo hướng xe (mượt, không giật khi vào cua)
	local lech = (huong - camYaw + math.pi) % (2 * math.pi) - math.pi
	camYaw += lech * (1 - math.exp(-4 * dt))
	-- 2) thả tay vuốt 1 giây thì góc nhìn quanh tự trở về 0
	tgTuLucVuot += dt
	if tgTuLucVuot > 1 then
		camLechNhin *= math.exp(-5 * dt)
	end
	-- 3) chạy càng nhanh camera càng lùi xa, cao hơn, góc nhìn rộng hơn
	local tiLe = math.clamp(math.abs(vanToc) / vMax, 0, 1)
	local xa, cao = 11 + 7 * tiLe, 4.5 + 2 * tiLe
	cam.FieldOfView = FOV_GOC + 10 * tiLe
	local quay = CFrame.Angles(0, camYaw + camLechNhin, 0)
	local tamNhin = viTri + Vector3.new(0, 3.2, 0)
	local viTriCam = tamNhin - quay.LookVector * xa + Vector3.new(0, cao, 0)
	-- 4) nhà / tường che giữa xe và camera thì kéo camera lại gần (không nhìn xuyên tường)
	local huongRa = viTriCam - tamNhin
	local va = workspace:Raycast(tamNhin, huongRa, thamSoCam)
	if va then
		viTriCam = tamNhin + huongRa.Unit * math.max(2, va.Distance - 0.6)
	end
	cam.CFrame = CFrame.lookAt(viTriCam, tamNhin + quay.LookVector * 6 + Vector3.new(0, 0.5, 0))
end

-- vuốt màn hình (chỗ không có nút) hoặc giữ chuột phải kéo để nhìn quanh
UserInputService.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		giuChuotPhai = true
	end
end)
UserInputService.InputEnded:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		giuChuotPhai = false
	end
end)
UserInputService.InputChanged:Connect(function(input: InputObject, daXuLy: boolean)
	if not dangLai then
		return
	end
	local keo = (input.UserInputType == Enum.UserInputType.MouseMovement and giuChuotPhai)
		or (input.UserInputType == Enum.UserInputType.Touch and not daXuLy and input ~= chamCan)
	if keo then
		camLechNhin = math.clamp(camLechNhin - input.Delta.X * 0.008, -math.pi, math.pi)
		tgTuLucVuot = 0
	end
end)

local demKhung, tgFps, fps = 0, 0, 60
local tgTraPho, tenPho, gioiHan = 0, "", nil :: number?

local function capNhat(dt: number)
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (dangLai and hrp) then
		return
	end
	dt = math.min(dt, 0.05)
	local cap = CAP_XE[capChon]
	local vMax = DonVi.KmhSangStudsGiay(cap.maxKmh)

	-- 1) ga / phanh / lùi (bàn phím = 100%; cần lái ảo: đẩy càng xa càng mạnh)
	local ga = if nhanGa then 1 else mucGa
	local phanh = if nhanPhanh then 1 else mucPhanh
	if ga > 0 then
		tgGiuPhanh, tgGiuPhanhKhiDung = 0, 0
		if vanToc < 0 then
			vanToc = math.min(0, vanToc + cap.phanh * dt)
		else
			vanToc = math.min(vMax, vanToc + (vMax / cap.tgTangToc) * (1 - 0.5 * vanToc / vMax) * ga * dt)
		end
	elseif phanh > 0 then
		tgGiuPhanh += dt
		if vanToc > 0.3 then
			-- chạm phanh là phanh nhẹ, giữ lâu thì mạnh dần (#43)
			local manh = math.clamp(0.35 + tgGiuPhanh / 0.8 * 0.65, 0.35, 1) * math.max(phanh, 0.4)
			vanToc = math.max(0, vanToc - cap.phanh * manh * dt)
		else
			tgGiuPhanhKhiDung += dt
			if tgGiuPhanhKhiDung > 0.4 then
				vanToc = math.max(-LUI_TOI_DA, vanToc - 6 * dt) -- đứng yên kéo cần xuống / giữ S một chút (0,4 giây) thì lùi chậm
			else
				vanToc = 0
			end
		end
	else
		tgGiuPhanh, tgGiuPhanhKhiDung = 0, 0
		if vanToc > 0 then
			vanToc = math.max(0, vanToc - TROI_CHAM * dt)
		elseif vanToc < 0 then
			vanToc = math.min(0, vanToc + TROI_CHAM * 2 * dt)
		end
	end

	-- 2) lái: đánh lái mượt, chạy càng nhanh càng khó bẻ lái gắt
	laiMucTieu = if laiCanAo ~= 0 then laiCanAo elseif laiCan ~= 0 then laiCan else ((if laiPhai then 1 else 0) - (if laiTrai then 1 else 0))
	local buoc = 5 * dt
	laiHienTai += math.clamp(laiMucTieu - laiHienTai, -buoc, buoc)
	local tocDoGoc: number
	if math.abs(vanToc) < 1 then
		tocDoGoc = laiHienTai * math.rad(70) -- đứng yên: vẫn xoay đầu xe tại chỗ (như dắt xe quay đầu)
	else
		tocDoGoc = laiHienTai * math.rad(115) / (1 + math.abs(vanToc) / 20) * math.clamp(math.abs(vanToc) / 4, 0.3, 1)
	end
	huong -= tocDoGoc * dt * (if vanToc < -0.5 then -1 else 1)

	-- 3) di chuyển + va chạm phía trước
	local quayXe = CFrame.Angles(0, huong, 0)
	local truoc = quayXe.LookVector
	local buocDi = vanToc * dt
	local viTriMoi = viTri
	if math.abs(buocDi) > 1e-4 then
		local chieu = truoc * (if buocDi > 0 then 1 else -1)
		local tam = CFrame.new(viTri + Vector3.new(0, 2.4, 0)) * quayXe
		local va = workspace:Blockcast(tam, KHOI_VA, chieu * (math.abs(buocDi) + 1.6), thamSoVa)
		if va then
			viTriMoi = viTri + chieu * math.max(0, va.Distance - 1.6)
			vanToc = 0 -- đâm vào nhà / vật cản thì dừng
		else
			viTriMoi = viTri + chieu * math.abs(buocDi)
		end
	end
	-- 4) bám mặt đất (lên bó vỉa / dốc đầu ngõ được, bậc cao quá thì như tường)
	local dat = timMatDat(viTriMoi.X, viTri.Y, viTriMoi.Z)
	if dat then
		if dat - viTri.Y > BUOC_LEN_TOI_DA then
			viTriMoi, vanToc = viTri, 0
		elseif dat >= viTriMoi.Y - 0.05 or viTri.Y - dat < 2 then
			viTriMoi = Vector3.new(viTriMoi.X, dat, viTriMoi.Z)
		else
			viTriMoi = Vector3.new(viTriMoi.X, math.max(dat, viTri.Y - 40 * dt), viTriMoi.Z)
		end
	end

	-- 5) đo quãng đường thật đã đi (theo phương ngang)
	if dangDo then
		local ds = Vector2.new(viTriMoi.X - viTri.X, viTriMoi.Z - viTri.Z).Magnitude
		doQuangDuong += ds
		doThoiGian += dt
		if math.abs(vanToc) > 2 then
			doQuangDuongChay += ds
			doThoiGianChay += dt
		end
		doMax = math.max(doMax, math.abs(vanToc))
	end
	viTri = viTriMoi

	-- 6) đặt nhân vật (máy người chơi điều khiển nhân vật của mình nên vị trí tự đồng bộ lên server)
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.new(viTri + Vector3.new(0, caoHRP, 0)) * quayXe
	capNhatCamera(dt, hrp, vMax)

	-- 7) hiển thị
	demKhung += 1
	tgFps += dt
	if tgFps >= 1 then
		fps, demKhung, tgFps = demKhung / tgFps, 0, 0
	end
	tgTraPho += dt
	if tgTraPho > 0.25 then
		tgTraPho = 0
		tenPho, gioiHan = phoGanNhat(viTri)
	end
	local kmh = DonVi.StudsGiaySangKmh(math.abs(vanToc))
	soTocDo.Text = tostring(math.floor(kmh + 0.5))
	-- số km/h đổi màu: vượt giới hạn là cam, vượt quá 10 km/h là đỏ (#43)
	soTocDo.TextColor3 = if gioiHan and kmh > gioiHan + 10 then Color3.fromRGB(255, 70, 60)
		elseif gioiHan and kmh > gioiHan then Color3.fromRGB(255, 165, 0)
		else Color3.new(1, 1, 1)
	bienGioiHan.Visible = gioiHan ~= nil
	bienGioiHan.Text = if gioiHan then tostring(gioiHan) else ""
	chuTenPho.Text = tenPho
	if vanToc < -0.1 then
		chuKmh.Text = "LÙI"
		soTocDo.TextColor3 = Color3.fromRGB(140, 200, 255)
	else
		chuKmh.Text = "km/h"
	end
	capNhatBanDoNho(dt, viTri.X, viTri.Z, camYaw)
	capNhatBanDoLon(viTri.X, viTri.Z, huong)
	capNhatChiDuong(dt, camYaw, vMax)
	-- xếp các dải chữ giữa trên: có chỉ đường thì tên phố + dải đo lùi xuống dưới biển xanh
	local yPho = if bienChiDuong.Visible then 68 else 10
	oTenPho.Position = UDim2.new(0.5, 0, 0, yPho)
	oDo.Position = UDim2.new(0.5, 0, 0, yPho + 40)
	if dangDo then
		chuDo.Text = string.format("⏱ %s · %s · TB %s", DonVi.DinhDangThoiGian(doThoiGian), DonVi.DinhDangKhoangCach(doQuangDuong),
			dinhDangKmh(if doThoiGian > 0 then doQuangDuong / doThoiGian else 0))
	end
	if menu.Visible then
		local okRam, ram = pcall(function()
			return Stats:GetTotalMemoryUsageMb()
		end)
		chuMenu.Text = string.format("%s\nFPS %d · RAM %s%s", CAP_XE[capChon].ten, math.floor(fps + 0.5),
			if okRam then (math.floor(ram) .. " MB") else "?", if #lichSu > 0 then ("\n\nKết quả đo:\n" .. table.concat(lichSu, "\n")) else "")
	end
end

-- ===================== BẬT / TẮT LÁI THỬ =====================
local function dungLai()
	if not dangLai then
		return
	end
	dangLai = false
	ketThucDo()
	RunService:UnbindFromRenderStep("LaiThuXe")
	for _, c in ketNoiLai do
		c:Disconnect()
	end
	table.clear(ketNoiLai)
	ganPhim(false)
	if moHinhXe then
		moHinhXe:Destroy()
		moHinhXe = nil
	end
	local nv = nguoiChoi.Character
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Sit = false
		hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
	end
	local cam = workspace.CurrentCamera
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		cam.FieldOfView = FOV_GOC
	end
	dieuKhienMacDinh(true)
	hienDieuKhien(false)
end

local function batDauLai()
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	if not (nv and hrp and hum) or hum.Health <= 0 then
		return
	end
	dangLai = true
	thamSoVa.FilterDescendantsInstances = { nv }
	caoHRP = hum.HipHeight + hrp.Size.Y / 2
	local _, y, _ = hrp.CFrame:ToOrientation()
	huong = y
	viTri = hrp.Position - Vector3.new(0, caoHRP, 0)
	local dat = timMatDat(viTri.X, viTri.Y, viTri.Z)
	if dat then
		viTri = Vector3.new(viTri.X, dat, viTri.Z)
	end
	vanToc, laiHienTai = 0, 0
	camYaw, camLechNhin = huong, 0
	dieuKhienMacDinh(false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	hum.Sit = true
	taoXe(hrp)
	thamSoVa.FilterDescendantsInstances = { nv, moHinhXe :: Model }
	thamSoCam.FilterDescendantsInstances = { nv, moHinhXe :: Model }
	ganPhim(true)
	hienDieuKhien(true)
	RunService:BindToRenderStep("LaiThuXe", Enum.RenderPriority.Camera.Value - 1, capNhat)
	table.insert(ketNoiLai, hum.Died:Connect(dungLai))
	table.insert(ketNoiLai, hum:GetPropertyChangedSignal("Sit"):Connect(function()
		if dangLai and not hum.Sit then
			hum.Sit = true -- giữ tư thế ngồi trên xe
		end
	end))
end

nutLai.Activated:Connect(function()
	if dangLai then dungLai() else batDauLai() end
end)
nutXuong.Activated:Connect(dungLai)
-- máy tính: phím L bật / tắt lái thử
ContextActionService:BindAction("LaiThu_BatTat", function(_, trangThai: Enum.UserInputState): Enum.ContextActionResult
	if trangThai == Enum.UserInputState.Begin then
		if dangLai then dungLai() else batDauLai() end
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.L)

nutDoiXe.Activated:Connect(function()
	ketThucDo()
	capChon = capChon % #CAP_XE + 1
	capNhatNutDoiXe()
	vanToc = math.min(vanToc, DonVi.KmhSangStudsGiay(CAP_XE[capChon].maxKmh))
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	if dangLai and hrp then
		taoXe(hrp)
		thamSoVa.FilterDescendantsInstances = { nv :: Model, moHinhXe :: Model }
		thamSoCam.FilterDescendantsInstances = { nv :: Model, moHinhXe :: Model }
	end
end)

-- "Dựng lại xe": nhấc xe lên 4 studs, quay ngược 180° để thoát chỗ kẹt
nutDung.Activated:Connect(function()
	if dangLai then
		vanToc = 0
		huong += math.pi
		viTri += Vector3.new(0, 4, 0)
	end
end)

-- dịch chuyển tới trước một điểm chức năng (số điểm trong Shared/DiemKhu1), đứng cách mặt tiền 12 studs
local function dichChuyenToiDiem(soDiem: number)
	if not dangLai then
		return
	end
	for _, d in DiemKhu1.diem do
		if d[1] == soDiem then
			ketThucDo()
			local x, z = d[6] + d[8] * 12, d[7] + d[9] * 12
			local kq = workspace:Raycast(Vector3.new(x, 80, z), Vector3.new(0, -120, 0), thamSoVa)
			viTri = Vector3.new(x, if kq then kq.Position.Y else 4.05, z)
			vanToc = 0
			camYaw = huong
			return
		end
	end
end
nutDongXuan.Activated:Connect(function() menu.Visible = false dichChuyenToiDiem(17) end)
nutTrangTien.Activated:Connect(function() menu.Visible = false dichChuyenToiDiem(11) end)

nguoiChoi.CharacterAdded:Connect(function()
	dungLai()
end)
