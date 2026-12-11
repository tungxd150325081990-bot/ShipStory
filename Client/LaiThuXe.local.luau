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
local CSGTKhu1 = require(Shared:WaitForChild("CSGTKhu1") :: ModuleScript) :: any

-- ===================== THÔNG SỐ XE (Shared/ThongSoXe, bước 3.1) =====================
-- Xe đang chạy = xe trong hồ sơ (server ghi mã mẫu xe vào Attribute "XeMau"/"XeDangDung").
type CapXe = { ten: string, maxKmh: number, tgBoc: number, phanh: number, mau: Color3, gia: number }
local TSX = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local XeHT: CapXe = { ten = "", maxKmh = 29, tgBoc = 4.5, phanh = 12, mau = Color3.new(1, 1, 1), gia = 0 }
-- thả ga: xe tự giảm tốc khá mạnh (như phanh động cơ) để dừng đèn đỏ dễ, không bị trôi tới (#76)
local THA_GA = {
	heSo = 1.3, -- giảm tốc khi thả ga = 1,3 × sức phanh của xe (Lì Đòn: 40 km/h dừng trong ~1,7 giây, ~10 m)
	nguong = 10, -- dưới ~10 km/h (studs/s) thì dừng gần như ngay, giống thả nút khi đi bộ
	giamNhanh = 40, -- studs/s²: từ 10 km/h dừng hẳn trong ~0,25 giây
}
local LUI_TOI_DA = DonVi.KmhSangStudsGiay(5) -- lùi chậm tối đa 5 km/h (#43)
local BUOC_LEN_TOI_DA = 1.2 -- bậc cao hơn mức này (studs) coi như tường
local KHOI_VA = Vector3.new(1.6, 2.6, 1.6) -- khối dò va chạm phía trước

-- ===================== TRẠNG THÁI =====================
local dangLai = false
local capChon = 1 -- cấp của xe đang chạy (1 xe đạp, 2 xe số, 3 xe ga...), lấy theo XeHT
local vanToc = 0 -- studs/s (âm = lùi)
local huong = 0 -- góc quay quanh trục Y (radian)
local viTri = Vector3.zero -- điểm chạm đất của xe
local nhanGa, nhanPhanh = false, false
local laiMucTieu, laiHienTai = 0, 0
local laiTrai, laiPhai, laiCan = false, false, 0
local tgGiuPhanhKhiDung = 0
local tgGiuPhanh = 0
-- NHẬT KÝ CHẨN ĐOÁN "kẹt lái" (tạm thời, bước 1.8): nhớ 40 sự kiện điều khiển gần nhất vào Attribute "NhatKyLai" của LaiThuGui
local NK = { ds = {} :: { string }, gui = nil :: Instance?, tgChup = 0 }
function NK.ghi(s: string)
	table.insert(NK.ds, string.format("%.1f %s", os.clock(), s))
	-- sự kiện hiếm (chạm bị bỏ qua, mất focus cửa sổ) in luôn ra Output để vẫn đọc được sau khi dừng Play
	if s:find("BỎ QUA", 1, true) or s:find("focus", 1, true) then
		print("[LaiXe] " .. s)
	end
	if #NK.ds > 40 then
		table.remove(NK.ds, 1)
	end
	if NK.gui then
		(NK.gui :: Instance):SetAttribute("NhatKyLai", table.concat(NK.ds, "\n"))
	end
end
local caoHRP = 3
local moHinhXe: Model? = nil
-- camera bám đuôi xe (#44): tự quay theo hướng xe, chạy nhanh thì lùi xa + góc rộng, vuốt / giữ chuột phải để nhìn quanh
local camYaw = 0 -- góc camera đang dùng (đuổi theo hướng xe)
local giuChuotPhai = false
local ketNoiLai: { RBXScriptConnection } = {}

-- đo đạc
local dangDo = false
local doQuangDuong, doThoiGian, doThoiGianChay, doQuangDuongChay, doMax = 0, 0, 0, 0, 0
local lichSu: { string } = {}

-- ===================== TRA PHỐ & GIỚI HẠN TỐC ĐỘ (lưới ô 80 studs) =====================
type Doan = { x1: number, z1: number, x2: number, z2: number, ten: string, gioiHan: number, mc: number, loai: number } -- loai: 1 đường lớn … 4 ngõ, 5 ngõ cụt -- mc: 0 hai chiều, 1 chỉ đi x1→x2, -1 chỉ đi x2→x1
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
			local doan: Doan = { x1 = diem[i], z1 = diem[i + 1], x2 = diem[i + 2], z2 = diem[i + 3], ten = tenPho, gioiHan = d[6], mc = d[5] or 0, loai = d[4] or 3 }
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

-- đoạn đường gần nhất (trong lưới ô) và bình phương khoảng cách tới nó
local function doanGanNhat(p: Vector3): (Doan?, number)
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
	return tot, kc
end

-- trả về: tên phố, giới hạn tốc độ, loại đường (1 đường lớn … 4 ngõ, 5 ngõ cụt; 0 = ngoài đường)
local function phoGanNhat(p: Vector3): (string, number?, number)
	local tot, kc = doanGanNhat(p)
	if tot and kc < 40 * 40 then
		return (if tot.ten ~= "" then tot.ten else "Đường không tên"), tot.gioiHan, tot.loai
	end
	return "Ngoài đường", nil, 0
end


-- ===================== GIAO DIỆN (tối giản, bố cục như app chỉ đường / đồng hồ xe máy) =====================
-- Màn hình lái chỉ còn: tên phố (giữa trên) · đồng hồ km/h + biển giới hạn (giữa dưới) ·
-- 2 nút lái (góc trái dưới) · GA + PHANH (góc phải dưới) · nút Menu (góc phải trên).
-- Mọi thứ khác (đổi xe, đo, dịch chuyển, FPS…) nằm trong menu "Menu", chỉ mở khi cần.
local gui = Instance.new("ScreenGui")
gui.Name = "LaiThuGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- ZIndex chỉ so giữa các khung cùng cha (con luôn nằm trên cha)
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- nằm dưới thanh nút Roblox + tránh tai thỏ (chạm vào vùng thanh Roblox bị chặn)
gui.Parent = nguoiChoi:WaitForChild("PlayerGui")
NK.gui = gui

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
local nutLai = taoNut("NutLaiThu", "🛵 Lên xe", UDim2.new(1, -72, 0, 12), UDim2.fromOffset(150, 46), Color3.fromRGB(25, 113, 194), gui, Vector2.new(1, 0))

-- Giao diện lái gọn (#74): mỗi góc 1 thứ, mỗi thứ 1 dòng, chi tiết chỉ hiện khi cần.
-- GD gom các biến giao diện mới vào 1 bảng (file gần chạm giới hạn 200 biến local cấp ngoài cùng).
local GD = (function()
	-- thẻ đơn thu gọn (góc phải, dưới nút Menu): 2 dòng, chạm để mở thẻ đầy đủ
	local the = Instance.new("TextButton")
	the.Name = "TheDonGon"
	the.AnchorPoint = Vector2.new(1, 0)
	the.Position = UDim2.new(1, -12, 0, 54)
	the.Size = UDim2.fromOffset(60, 48)
	the.AutomaticSize = Enum.AutomaticSize.X
	the.BackgroundColor3 = Color3.fromRGB(250, 250, 248)
	the.BackgroundTransparency = 0.12
	the.AutoButtonColor = true
	the.Text = ""
	the.Visible = false
	the.ZIndex = 15
	the.Parent = gui
	bo(the, 12)
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	p.Parent = the
	local chu = taoChu("Chu", the, UDim2.fromScale(0, 1), 14, false)
	chu.AutomaticSize = Enum.AutomaticSize.X
	chu.TextColor3 = Color3.fromRGB(30, 32, 38)
	chu.TextXAlignment = Enum.TextXAlignment.Left
	chu.RichText = true
	chu.ZIndex = 16
	local gioiHanTen = Instance.new("UISizeConstraint") -- không cho thẻ dài quá, tên dài thì cắt "…"
	gioiHanTen.MaxSize = Vector2.new(324, 48)
	gioiHanTen.Parent = chu
	chu.TextTruncate = Enum.TextTruncate.AtEnd
	return {
		theDonGon = the,
		chuGon = chu,
		gioiHanCu = nil :: number?, -- giới hạn tốc độ của phố trước, để biết lúc vừa đổi
		tgDoiGioiHan = -100, -- os.clock() lúc giới hạn tốc độ vừa đổi
		moRong = false, -- người chơi bấm mở thẻ đơn đầy đủ
		moDen = 0, -- thẻ đơn tự mở tới mốc os.clock() này (lúc nhận đơn, lấy hàng, trễ giờ)
		daBaoTre = false,
		-- Ga giới hạn (#78): bật thì giữ ga xe chỉ chạy tới đúng giới hạn tốc độ của phố. Mặc định BẬT.
		-- Bản chính: lưu lựa chọn của từng người trong phần cài đặt (Giai đoạn 2).
		gaGioiHan = true,
		daVuot = false, -- đã kêu "tít" cho lần vượt tốc độ này chưa
		thongBao = "", -- dòng báo ngắn thay tạm tên phố (vd "Ga giới hạn: BẬT")
		thongBaoDen = 0,
	}
end)()
-- Công cụ thử (đơn thử, đổi xe, dịch chuyển, đo, thử ngược chiều, cây xăng) chỉ hiện trong Studio
-- hoặc với tài khoản chủ game (#82). Người chơi thật không thấy.
GD.dev = RunService:IsStudio() or (game.CreatorType == Enum.CreatorType.User and nguoiChoi.UserId == game.CreatorId)
GD.remoteXe = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("XeYeuCau") :: RemoteEvent
-- cập nhật thông số xe đang chạy theo mã mẫu xe
function GD.capNhatXe()
	local ma = nguoiChoi:GetAttribute("XeMau") or nguoiChoi:GetAttribute("XeDangDung")
	local ts = (typeof(ma) == "string" and TSX.Lay(ma)) or TSX.Lay(TSX.XE_KHOI_DAU)
	XeHT.ten, XeHT.maxKmh, XeHT.tgBoc, XeHT.phanh = ts.ten, ts.maxKmh, ts.tgBoc, ts.phanh
	XeHT.mau, XeHT.gia = TSX.MauSon(ts), ts.gia
	capChon = ts.cap
end
GD.capNhatXe()
-- Camera lái xe tách ra module riêng (bước 3.2, #83)
GD.cam = require(script.Parent:WaitForChild("CameraXe") :: ModuleScript) :: any
-- Xăng / pin tách ra module riêng (bước 3.3, #85)
GD.xang = require(script.Parent:WaitForChild("XangXe") :: ModuleScript) :: any
-- Xe đỗ trên chân chống, lên đúng xe, tìm xe, dắt xe lại gần, cắm sạc (bước 3.4, #86)
GD.xeDo = require(script.Parent:WaitForChild("XeDoCuaToi") :: ModuleScript) :: any
-- App Ship Phố trên điện thoại + giọng đọc chỉ đường (bước 3.5, #87)
GD.ship = require(script.Parent:WaitForChild("ShipPho") :: ModuleScript) :: any
GD.giong = require(script.Parent:WaitForChild("GiongDoc") :: ModuleScript) :: any
GD.giaoCua = require(script.Parent:WaitForChild("GiaoTanCua") :: ModuleScript) :: any -- 3.8 (#98)
GD.cuocGoi = require(script.Parent:WaitForChild("CuocGoi") :: ModuleScript) :: any -- 3.10 bom hàng (#103)
GD.loaiDuong = 0
GD.theDonGon.Activated:Connect(function()
	if GD.ship.mo then
		GD.ship.Mo("Don") -- đang mở app: chạm dải đơn → sang tab Đơn xem đầy đủ (#96)
	else
		GD.moRong = true
	end
end)

-- tên phố đang đi: chữ nhỏ ngay trên đồng hồ tốc độ (giữa dưới, chỗ mắt hay nhìn)
local oTenPho = Instance.new("Frame")
oTenPho.Name = "TenPho"
oTenPho.AnchorPoint = Vector2.new(0.5, 1)
oTenPho.Position = UDim2.new(0.5, 0, 1, -72)
oTenPho.Size = UDim2.fromOffset(60, 26)
oTenPho.AutomaticSize = Enum.AutomaticSize.X
oTenPho.BackgroundColor3 = TOI
oTenPho.BackgroundTransparency = 0.5
oTenPho.Parent = gui
bo(oTenPho, 13)
local chuTenPho = taoChu("Chu", oTenPho, UDim2.fromScale(0, 1), 16, false)
chuTenPho.AutomaticSize = Enum.AutomaticSize.X
chuTenPho.RichText = true
do
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	p.Parent = oTenPho
end

-- đang đo: chỉ 1 chấm đỏ nhỏ cạnh nút Menu (số liệu chi tiết xem trong Menu)
local oDo = Instance.new("Frame")
oDo.Name = "DangDo"
oDo.AnchorPoint = Vector2.new(1, 0)
oDo.Position = UDim2.new(1, -122, 0, 14)
oDo.Size = UDim2.fromOffset(24, 30)
oDo.AutomaticSize = Enum.AutomaticSize.X
oDo.BackgroundColor3 = Color3.fromRGB(200, 60, 50)
oDo.BackgroundTransparency = 0.15
oDo.Visible = false
oDo.Parent = gui
bo(oDo, 15)
local chuDo = taoChu("Chu", oDo, UDim2.fromScale(0, 1), 14, false)
chuDo.AutomaticSize = Enum.AutomaticSize.X
do
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	p.Parent = oDo
end

-- đồng hồ tốc độ giữa dưới (nhỏ): số + "km/h"; biển giới hạn tròn viền đỏ chỉ hiện khi vừa đổi giới hạn hoặc chạy quá tốc độ
local dongHoKhung = Instance.new("Frame")
dongHoKhung.Name = "DongHo"
dongHoKhung.AnchorPoint = Vector2.new(0.5, 1)
dongHoKhung.Position = UDim2.new(0.5, 0, 1, -8)
dongHoKhung.Size = UDim2.fromOffset(170, 60)
dongHoKhung.BackgroundColor3 = TOI
dongHoKhung.BackgroundTransparency = 0.35
dongHoKhung.Parent = gui
bo(dongHoKhung, 14)
local soTocDo = taoChu("So", dongHoKhung, UDim2.new(0, 66, 1, -4), 38, true)
soTocDo.Position = UDim2.fromOffset(4, 0)
soTocDo.TextXAlignment = Enum.TextXAlignment.Right
local chuKmh = taoChu("DonVi", dongHoKhung, UDim2.fromOffset(42, 18), 14, false)
chuKmh.Position = UDim2.new(0, 76, 1, -27)
chuKmh.Text = "km/h"
chuKmh.TextXAlignment = Enum.TextXAlignment.Left
chuKmh.TextTransparency = 0.25
local bienGioiHan = Instance.new("TextLabel")
bienGioiHan.Name = "BienGioiHan"
bienGioiHan.AnchorPoint = Vector2.new(1, 0.5)
bienGioiHan.Position = UDim2.new(1, -8, 0.5, 0)
bienGioiHan.Size = UDim2.fromOffset(40, 40)
bienGioiHan.BackgroundColor3 = Color3.new(1, 1, 1)
bienGioiHan.TextColor3 = Color3.fromRGB(20, 20, 20)
bienGioiHan.Font = Enum.Font.GothamBlack
bienGioiHan.TextSize = 17
bienGioiHan.Parent = dongHoKhung
bo(bienGioiHan, 20)
do
	local vien = Instance.new("UIStroke")
	vien.Color = Color3.fromRGB(215, 30, 30)
	vien.Thickness = 4
	vien.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	vien.Parent = bienGioiHan
end
-- biểu tượng Ga giới hạn đang bật: "🔒 40" phía trên chữ km/h; chạm vào đồng hồ để bật / tắt (#78)
local chuKhoa = taoChu("GaGioiHan", dongHoKhung, UDim2.fromOffset(60, 22), 16, true)
chuKhoa.Position = UDim2.fromOffset(73, 4)
chuKhoa.TextXAlignment = Enum.TextXAlignment.Left
chuKhoa.TextColor3 = Color3.fromRGB(120, 200, 255)
local nutGaGioiHan = Instance.new("TextButton")
nutGaGioiHan.Name = "BatTatGaGioiHan"
nutGaGioiHan.Size = UDim2.fromScale(1, 1)
nutGaGioiHan.BackgroundTransparency = 1
nutGaGioiHan.Text = ""
nutGaGioiHan.ZIndex = 3
nutGaGioiHan.Parent = dongHoKhung
local tiengVuot = Instance.new("Sound") -- tiếng "tít" nhẹ khi vừa vượt giới hạn (chỉ khi tắt Ga giới hạn)
tiengVuot.Name = "TiengVuotTocDo"
tiengVuot.SoundId = "rbxasset://sounds/electronicpingshort.wav" -- âm có sẵn trong Roblox, không cần tải lên
tiengVuot.Volume = 0.35
tiengVuot.Parent = gui
local function batTatGaGioiHan()
	GD.gaGioiHan = not GD.gaGioiHan
	GD.thongBao = if GD.gaGioiHan then "🔒 Ga giới hạn: BẬT" else "Ga giới hạn: TẮT · tự canh tốc độ"
	GD.thongBaoDen = os.clock() + 2
	-- lưu lựa chọn vào hồ sơ người chơi (server kiểm tra rồi mới lưu, #81)
	local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
	local doiCaiDat = remotes and remotes:FindFirstChild("DoiCaiDat")
	if doiCaiDat and doiCaiDat:IsA("RemoteEvent") then
		doiCaiDat:FireServer("GaGioiHan", GD.gaGioiHan)
	end
end
nutGaGioiHan.Activated:Connect(batTatGaGioiHan)

-- NÚT 🎥 GÓC NHÌN (#83): Tự động → Gần → Xa, lưu vào hồ sơ. Đặt ở bước sau cùng bản đồ nhỏ (xem GD.taoNutGocNhin).
function GD.doiGocNhin()
	local ten = GD.cam.DoiMuc()
	GD.thongBao = "🎥 Góc nhìn: " .. ten
	GD.thongBaoDen = os.clock() + 2
	local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
	local doiCaiDat = remotes and remotes:FindFirstChild("DoiCaiDat")
	if doiCaiDat and doiCaiDat:IsA("RemoteEvent") then
		doiCaiDat:FireServer("GocNhin", GD.cam.muc)
	end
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
	-- vùng chết 25%: đẩy lên lệch tay một chút không bị bẻ lái; ra khỏi vùng chết thì tăng dần từ 0
	laiCanAo = if math.abs(x) > 0.25 then math.sign(x) * (math.abs(x) - 0.25) / 0.75 else 0
	-- ga cong (#79): đẩy cần nửa đường đã ra ~70% ga, đẩy hết là 100% — ngón tay không phải đẩy hết cỡ
	mucGa = if y < -0.2 then math.sqrt(math.clamp((-y - 0.2) / 0.7, 0, 1)) else 0
	mucPhanh = if y > 0.25 then math.clamp((y - 0.25) / 0.6, 0, 1) else 0
end

local function thaCan()
	if chamCan then NK.ghi("nhả cần lái ảo") end
	chamCan = nil
	mucGa, mucPhanh, laiCanAo = 0, 0, 0
	vongCan.Visible = false
end

UserInputService.TouchStarted:Connect(function(input: InputObject, daXuLy: boolean)
	local p = Vector2.new(input.Position.X, input.Position.Y)
	if daXuLy or chamCan or not laCamUng then
		NK.ghi(string.format("chạm @%.0f,%.0f BỎ QUA (%s)", p.X, p.Y, if daXuLy then "trúng nút/giao diện" elseif chamCan then "cần lái đang bận: " .. chamCan.UserInputState.Name else "không cảm ứng"))
		return
	end
	if p.X - gui.AbsolutePosition.X > gui.AbsoluteSize.X * 0.5 then
		NK.ghi(string.format("chạm nửa phải @%.0f,%.0f (nhìn quanh)", p.X, p.Y))
		return -- nửa phải: để vuốt nhìn quanh
	end
	NK.ghi(string.format("chạm cần lái @%.0f,%.0f", p.X, p.Y))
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
	NK.ghi(if input == chamCan then "thả tay cần lái" else "thả tay (không phải cần lái)")
	if input == chamCan then
		thaCan()
	end
end)
-- chống "kẹt lái": có lúc không nhận được sự kiện nhả tay (nhả chuột ngoài khung giả lập điện thoại,
-- chuyển cửa sổ khi đang giữ phím…) làm xe cứ lái mãi một bên → tự nhả hết
UserInputService.WindowFocusReleased:Connect(function()
	NK.ghi("cửa sổ game mất focus → nhả hết")
	thaCan()
	nhanGa, nhanPhanh, laiTrai, laiPhai, laiCan = false, false, false, false, 0
end)
UserInputService.WindowFocused:Connect(function()
	NK.ghi("cửa sổ game có focus lại")
end)
UserInputService.InputEnded:Connect(function(input: InputObject)
	if chamCan and input.UserInputType == Enum.UserInputType.MouseButton1 then
		NK.ghi("nhả chuột trái")
		thaCan() -- Studio giả lập điện thoại bằng chuột: nhả chuột = nhả tay
	end
end)

-- nút Menu (góc phải trên) mở menu lái thử
-- Menu chỉ còn công cụ thử (Studio / chủ game), nút nhỏ 🛠 bên trái nút 📱 của app Ship Phố (#87)
local nutMenu = taoNut("NutMenu", "🛠", UDim2.new(1, -70, 0, 12), UDim2.fromOffset(44, 40), TOI, gui, Vector2.new(1, 0))
bo(nutMenu, 12)
-- khung cuộn: nhiều nút công cụ thử, màn hình thấp / điện thoại thì kéo lên xuống để thấy hết
local menu = Instance.new("ScrollingFrame")
menu.Name = "Menu"
menu.AnchorPoint = Vector2.new(1, 0)
menu.Position = UDim2.new(1, -12, 0, 58)
menu.Size = UDim2.new(0, 250, 1, -150) -- chừa chỗ hàng nút còi / xuống xe ở đáy
menu.CanvasSize = UDim2.new()
menu.AutomaticCanvasSize = Enum.AutomaticSize.Y
menu.ScrollingDirection = Enum.ScrollingDirection.Y
menu.ScrollBarThickness = 5
menu.BorderSizePixel = 0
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
local nutCayXang = nutMenuCon("NutCayXang", "⛽ Tới cây xăng", 5) -- thử biểu tượng cây xăng trên bản đồ nhỏ (#77)
-- công cụ thử xăng / pin (#85), chỉ Studio / chủ game
GD.nutTramSac = nutMenuCon("NutTramSac", "🔌 Tới trạm sạc", 5)
GD.nutXang5 = nutMenuCon("NutXang5", "⛽ Thử: xăng còn 5%", 5)
GD.nutHetXang = nutMenuCon("NutHetXang", "⛽ Thử: hết xăng ngay", 5)
GD.nutDayXang = nutMenuCon("NutDayXang", "⛽ Thử: đầy bình", 5)
GD.nutThung = nutMenuCon("NutThung", "🔧 Thử: thủng xăm", 5) -- 4.7 (#132)
GD.nutBen40 = nutMenuCon("NutBen40", "🔧 Thử: độ bền 40%", 5)
local nutDung = nutMenuCon("NutDungXe", "🛠 Dựng lại xe", 6)
local nutThuNguoc = nutMenuCon("NutThuNguoc", "🚓 Thử lỗi ngược chiều", 7)
local nutXuong = nutMenuCon("NutXuongXe", "✖ Xuống xe", 8, Color3.fromRGB(190, 55, 45))
local chuMenu = taoChu("ThongTin", menu, UDim2.new(1, 0, 0, 0), 13, false)
chuMenu.LayoutOrder = 9
chuMenu.AutomaticSize = Enum.AutomaticSize.Y
chuMenu.TextWrapped = true
chuMenu.TextXAlignment = Enum.TextXAlignment.Left
chuMenu.TextTransparency = 0.15

local function capNhatNutDoiXe()
	nutDoiXe.Text = "🔁 Đổi xe: " .. ((XeHT.ten:match("^(.-)%s+–") or XeHT.ten))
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
local DAY_NET = { 5, 4, 2.5, 1.5, 1.5 } -- bề dày nét (px) theo loại: đường lớn → ngõ cụt
-- màu đường kiểu app dẫn đường (#77): đường lớn vàng cam, phố lớn trắng ngà, phố nhỏ xám nhạt, ngõ xám
local MAU_NET = { Color3.fromRGB(243, 178, 60), Color3.fromRGB(247, 244, 234), Color3.fromRGB(200, 206, 214), Color3.fromRGB(150, 158, 170), Color3.fromRGB(140, 148, 160) }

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

-- ----- bản đồ nhỏ: HÌNH TRÒN kiểu GPS (#77) -----
-- Tự cắt nét đường theo vòng tròn (không dựa vào ClipsDescendants / CanvasGroup vì nét xoay có thể tràn ra ngoài
-- trên một số máy). Dùng lại một "bể" khung có sẵn, mỗi lần chỉ đổi vị trí / độ dài / góc → nhẹ cho điện thoại.
-- Thứ tự lớp: nền tròn → hồ (tô từng hàng ngang) → viền đường lớn → đường → tuyến chỉ đường → biểu tượng → chấm xe.
local CO_NHO = 128 -- px: đường kính vòng tròn
local TI_LE_NHO = 0.24 -- px / stud (128 px ≈ 533 studs ≈ 150 m bề ngang)
local banDoNho = Instance.new("Frame")
banDoNho.Name = "BanDoNho"
banDoNho.Position = UDim2.fromOffset(12, 10)
banDoNho.Size = UDim2.fromOffset(CO_NHO, CO_NHO)
banDoNho.BackgroundColor3 = Color3.fromRGB(36, 49, 64)
banDoNho.BackgroundTransparency = 0.12 -- nền gần đặc để cảnh phía sau (biển tên phố, cột đèn) không lọt qua làm rối
banDoNho.Parent = gui
do
	local tron = Instance.new("UICorner")
	tron.CornerRadius = UDim.new(0.5, 0)
	tron.Parent = banDoNho
	local vien = Instance.new("UIStroke") -- viền trắng mảnh
	vien.Color = Color3.new(1, 1, 1)
	vien.Transparency = 0.55
	vien.Thickness = 1.5
	vien.Parent = banDoNho
end
-- BDN gom các phần mới của bản đồ nhỏ vào 1 bảng (file gần chạm giới hạn 200 biến local cấp ngoài cùng)
local BDN = {
	lopHo = Instance.new("Frame"),
	beHo = {} :: { Frame },
	beVien = {} :: { Frame }, -- viền tối dưới đường lớn / phố lớn
	beVienTuyen = {} :: { Frame }, -- viền trắng dưới tuyến chỉ đường
	beXang = {} :: { TextLabel },
	xang = {} :: { Vector2 }, -- vị trí các cây xăng (lấy từ DiemKhu1)
	canXang = false, -- sắp hết xăng: ghim cây xăng gần nhất ở mép vòng tròn (nối khi có hệ thống xăng, Giai đoạn 3)
	-- Hồ Gươm (đường bờ từ OpenStreetMap, rút gọn còn 44 đỉnh, đơn vị studs: x1, z1, x2, z2…)
	ho = { 381, 265, 368, 282, 371, 334, 439, 351, 496, 434, 498, 474, 472, 577, 471, 619, 492, 714, 493, 848, 550, 954, 582, 1077, 432, 2110, 423, 2141, 404, 2160, 323, 2190, 268, 2190, 185, 2170, 158, 2146, 125, 2097, 69, 2071, 21, 2024, -12, 1975, -51, 1880, -121, 1747, -198, 1357, -199, 1262, -173, 991, -174, 897, -238, 472, -304, 200, -302, 137, -253, 40, -195, -29, -159, -50, -65, -55, 237, -23, 297, -10, 337, 11, 391, 61, 418, 109, 443, 190, 444, 219, 424, 245 } :: { number },
	hoTam = Vector2.new(139, 1068),
	hoBanKinh = 1160,
	hoPx = {} :: { number }, -- đỉnh hồ đã đổi sang px trên bản đồ nhỏ (tính lại mỗi lần vẽ)
	cat = {} :: { number }, -- chỗ cắt mép hồ của 1 hàng ngang
	-- 4.2 (#125): tô màu đoạn đông / tắc
	beTac = {} :: { Frame },
	tacGan = {} :: { { number } },
	tacLuc = -99,
	tacTam = Vector2.new(1e9, 1e9),
	nhanTho = nil :: TextLabel?, -- 4.7 (#133): chấm 🧰 thợ vá lưu động
}
for _, d in DiemKhu1.diem do
	if string.find(d[3], "^Cây xăng") then
		table.insert(BDN.xang, Vector2.new(d[6], d[7]))
	end
end
BDN.lopHo.Name = "Ho"
BDN.lopHo.BackgroundTransparency = 1
BDN.lopHo.Size = UDim2.fromScale(1, 1)
BDN.lopHo.ZIndex = 1
BDN.lopHo.Parent = banDoNho
local lopNet = Instance.new("Frame") -- chứa các nét đường + tuyến chỉ đường
lopNet.Name = "Net"
lopNet.BackgroundTransparency = 1
lopNet.Size = UDim2.fromScale(1, 1)
lopNet.ZIndex = 2
lopNet.Parent = banDoNho
-- chấm xe kiểu GPS: tròn trắng + mũi tên xanh (luôn hướng lên), quanh có quầng sáng xanh mờ
local muiTenNho = Instance.new("Frame")
muiTenNho.Name = "ChamXe"
muiTenNho.AnchorPoint = Vector2.new(0.5, 0.5)
muiTenNho.Position = UDim2.fromScale(0.5, 0.5)
muiTenNho.Size = UDim2.fromOffset(20, 20)
muiTenNho.BackgroundColor3 = Color3.new(1, 1, 1)
muiTenNho.ZIndex = 6
muiTenNho.Parent = banDoNho
do
	local tron = Instance.new("UICorner")
	tron.CornerRadius = UDim.new(0.5, 0)
	tron.Parent = muiTenNho
	local mt = Instance.new("TextLabel")
	mt.Size = UDim2.fromScale(1, 1)
	mt.BackgroundTransparency = 1
	mt.Text = "▲"
	mt.TextScaled = true
	mt.TextColor3 = Color3.fromRGB(47, 140, 255)
	mt.ZIndex = 7
	mt.Parent = muiTenNho
	local dem = Instance.new("UIPadding")
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 3), UDim.new(0, 3)
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 3), UDim.new(0, 3)
	dem.Parent = mt
	local quang = Instance.new("Frame") -- quầng sáng xanh mờ quanh chấm xe (kiểu GPS)
	quang.Name = "Quang"
	quang.AnchorPoint = Vector2.new(0.5, 0.5)
	quang.Position = UDim2.fromScale(0.5, 0.5)
	quang.Size = UDim2.fromOffset(34, 34)
	quang.BackgroundColor3 = Color3.fromRGB(47, 140, 255)
	quang.BackgroundTransparency = 0.72
	quang.ZIndex = 5
	quang.Parent = banDoNho
	local tronQ = Instance.new("UICorner")
	tronQ.CornerRadius = UDim.new(0.5, 0)
	tronQ.Parent = quang
end
-- kim la bàn đỏ chạy trên mép vòng tròn, luôn chỉ về hướng Bắc
local chuBac = Instance.new("TextLabel")
chuBac.Name = "KimBac"
chuBac.AnchorPoint = Vector2.new(0.5, 0.5)
chuBac.Size = UDim2.fromOffset(14, 14)
chuBac.BackgroundTransparency = 1
chuBac.Text = "▲"
chuBac.TextScaled = true
chuBac.TextColor3 = Color3.fromRGB(255, 90, 78)
chuBac.TextStrokeColor3 = Color3.new(1, 1, 1)
chuBac.TextStrokeTransparency = 0.2
chuBac.ZIndex = 6
chuBac.Parent = banDoNho
local nutMoBanDo = Instance.new("TextButton") -- bấm vào bản đồ nhỏ để mở bản đồ lớn
nutMoBanDo.Name = "MoBanDoLon"
nutMoBanDo.Size = UDim2.fromScale(1, 1)
nutMoBanDo.BackgroundTransparency = 1
nutMoBanDo.Text = ""
nutMoBanDo.ZIndex = 8
nutMoBanDo.Parent = banDoNho
-- nút mở bản đồ lớn: biểu tượng nhỏ nằm trên mép dưới phải vòng tròn (bấm cả bản đồ nhỏ cũng mở được)
do
	-- nút 🎥 Góc nhìn: mép dưới TRÁI vòng bản đồ nhỏ (đối xứng nút 🗺️ ở mép dưới phải)
	local b = taoNut("NutGocNhin", "🎥", UDim2.new(0.5, -CO_NHO / 2 * 0.707, 0.5, CO_NHO / 2 * 0.707), UDim2.fromOffset(26, 26), TOI, banDoNho, Vector2.new(0.5, 0.5))
	b.ZIndex = 9
	b.TextSize = 14
	local dem = b:FindFirstChildOfClass("UIPadding")
	if dem then
		dem:Destroy()
	end
	b.Activated:Connect(GD.doiGocNhin)
end
local nhanBanDo = taoNut("NutBanDo", "🗺️", UDim2.new(0.5, CO_NHO / 2 * 0.707, 0.5, CO_NHO / 2 * 0.707), UDim2.fromOffset(26, 26), TOI, banDoNho, Vector2.new(0.5, 0.5))
nhanBanDo.ZIndex = 9
do
	local dem = nhanBanDo:FindFirstChildOfClass("UIPadding")
	if dem then
		dem.PaddingLeft, dem.PaddingRight, dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 3), UDim.new(0, 3), UDim.new(0, 3), UDim.new(0, 3)
	end
end

local tamVeNho = Vector2.new(math.huge, math.huge)
local ganNho: { Net } = {} -- các đoạn đường trong bán kính ~700 studs quanh tâm lần lọc gần nhất
local beNet: { Frame } = {}
local tgVeNho = 0

-- cắt đoạn thẳng (ax, ay)–(bx, by) theo vòng tròn bán kính h quanh tâm (0, 0); trả về đoạn còn lại hoặc nil
local function catDoan(ax: number, ay: number, bx: number, by: number, h: number): (number?, number?, number?, number?)
	local dx, dy = bx - ax, by - ay
	local A = dx * dx + dy * dy
	if A < 1e-6 then
		return nil, nil, nil, nil
	end
	local B = 2 * (ax * dx + ay * dy)
	local C = ax * ax + ay * ay - h * h
	local D = B * B - 4 * A * C
	if D <= 0 then
		return nil, nil, nil, nil
	end
	local can = math.sqrt(D)
	local t0 = math.max(0, (-B - can) / (2 * A))
	local t1 = math.min(1, (-B + can) / (2 * A))
	if t0 >= t1 then
		return nil, nil, nil, nil
	end
	return ax + dx * t0, ay + dy * t0, ax + dx * t1, ay + dy * t1
end

-- lấy 1 khung từ bể (tạo mới nếu thiếu)
local function khungTuBe(be: { Frame }, k: number, cha: Instance, zIndex: number): Frame
	local f = be[k]
	if not f then
		f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.BorderSizePixel = 0
		f.ZIndex = zIndex
		f.Parent = cha
		be[k] = f
	end
	f.Visible = true
	return f
end

-- tô Hồ Gươm: quét từng hàng ngang 2 px, mỗi hàng là 1–2 khung KHÔNG xoay nên cắt theo vòng tròn chính xác
local function veHo(x: number, z: number, c: number, sn: number, h: number): number
	local tx, tz = BDN.hoTam.X - x, BDN.hoTam.Y - z
	local xa = BDN.hoBanKinh + h / TI_LE_NHO
	if tx * tx + tz * tz > xa * xa then
		return 0 -- hồ ở ngoài tầm bản đồ
	end
	local ho, px, cat = BDN.ho, BDN.hoPx, BDN.cat
	local n = #ho // 2
	for i = 1, n do
		local ux, uy = (ho[2 * i - 1] - x) * TI_LE_NHO, (ho[2 * i] - z) * TI_LE_NHO
		px[2 * i - 1], px[2 * i] = ux * c - uy * sn, ux * sn + uy * c
	end
	local k = 0
	local y = -h
	while y < h do
		local ym = y + 1
		table.clear(cat)
		local j = n
		for i = 1, n do
			local yi, yj = px[2 * i], px[2 * j]
			if (yi > ym) ~= (yj > ym) then
				local xi, xj = px[2 * i - 1], px[2 * j - 1]
				table.insert(cat, xi + (ym - yi) / (yj - yi) * (xj - xi))
			end
			j = i
		end
		if #cat >= 2 then
			table.sort(cat)
			local w = math.sqrt(math.max(0, h * h - ym * ym))
			for q = 1, #cat - 1, 2 do
				local l, r = math.max(cat[q], -w), math.min(cat[q + 1], w)
				if r - l > 0.5 then
					k += 1
					local f = khungTuBe(BDN.beHo, k, BDN.lopHo, 1)
					f.BackgroundColor3 = Color3.fromRGB(61, 143, 199)
					f.BackgroundTransparency = 0.12
					f.Position = UDim2.new(0.5, (l + r) / 2, 0.5, ym)
					f.Size = UDim2.fromOffset(r - l, 2.4)
				end
			end
		end
		y += 2
	end
	return k
end

-- biểu tượng cây xăng ⛽ (nền tròn trắng): hiện khi trong tầm bản đồ; sắp hết xăng thì ghim cây gần nhất ở mép
local function veXang(x: number, z: number, c: number, sn: number, h: number)
	local k = 0
	local ganNhat, kcNhat = nil :: Vector2?, math.huge
	local rMax = h - 10
	for _, v in BDN.xang do
		local ux, uy = (v.X - x) * TI_LE_NHO, (v.Y - z) * TI_LE_NHO
		local gx, gy = ux * c - uy * sn, ux * sn + uy * c
		local kc = gx * gx + gy * gy
		if kc < kcNhat then
			kcNhat, ganNhat = kc, Vector2.new(gx, gy)
		end
		if kc <= rMax * rMax then
			k += 1
			local t = BDN.nhanXang(k)
			t.Visible = true
			t.Position = UDim2.new(0.5, gx, 0.5, gy)
		end
	end
	if BDN.canXang and k == 0 and ganNhat then
		-- sắp hết xăng mà không có cây xăng trong tầm: ghim cây gần nhất ở mép, chỉ đúng hướng cần đi
		k = 1
		local t = BDN.nhanXang(1)
		local huongX = ganNhat.Unit * rMax
		t.Visible = true
		t.Position = UDim2.new(0.5, huongX.X, 0.5, huongX.Y)
	end
	for i = k + 1, #BDN.beXang do
		BDN.beXang[i].Visible = false
	end
end
-- nhãn ⛽ / 🔌 thứ k trên bản đồ nhỏ (tạo khi cần); xe điện hiện trạm sạc 🔌 (BDN.kyHieu do Client/XangXe đặt)
function BDN.nhanXang(k: number): TextLabel
	local t = BDN.beXang[k]
	if not t then
		t = Instance.new("TextLabel")
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Size = UDim2.fromOffset(20, 20)
		t.BackgroundColor3 = Color3.new(1, 1, 1)
		t.TextSize = 13
		t.ZIndex = 4
		t.Parent = banDoNho
		local tron = Instance.new("UICorner")
		tron.CornerRadius = UDim.new(0.5, 0)
		tron.Parent = t
		BDN.beXang[k] = t
	end
	t.Text = BDN.kyHieu or "⛽"
	return t
end

-- 4.10 phần 2: chấm 🚨 đội CSGT người chơi đang nhìn thấy (Client/CSGTBanDo)
BDN.csgt = require(script.Parent:WaitForChild("CSGTBanDo") :: ModuleScript) :: any
-- 4.7 (#133): chấm 🧰 thợ vá lưu động đang tới mình (Client/SuaXe đặt GD.thoBD); ra ngoài tầm thì ghim ở mép
function BDN.veTho(x: number, z: number, c: number, sn: number, h: number)
	local p = GD.thoBD :: Vector2?
	local t = BDN.nhanTho :: TextLabel?
	if not p then
		if t then
			t.Visible = false
		end
		return
	end
	if not t then
		local moi = Instance.new("TextLabel")
		moi.AnchorPoint = Vector2.new(0.5, 0.5)
		moi.Size = UDim2.fromOffset(20, 20)
		moi.BackgroundColor3 = Color3.fromRGB(255, 196, 90)
		moi.TextSize = 13
		moi.Text = "🧰"
		moi.ZIndex = 5
		moi.Parent = banDoNho
		local tron = Instance.new("UICorner")
		tron.CornerRadius = UDim.new(0.5, 0)
		tron.Parent = moi
		BDN.nhanTho = moi
		t = moi
	end
	local ux, uy = (p.X - x) * TI_LE_NHO, (p.Y - z) * TI_LE_NHO
	local gx, gy = ux * c - uy * sn, ux * sn + uy * c
	local r, rMax = math.sqrt(gx * gx + gy * gy), h - 10
	if r > rMax then
		gx, gy = gx / r * rMax, gy / r * rMax
	end
	local nhan = t :: TextLabel
	nhan.Position = UDim2.new(0.5, gx, 0.5, gy)
	nhan.Visible = true
end

local function capNhatBanDoNho(dt: number, x: number, z: number, gocXoay: number)
	GD.gocBanDoNho = gocXoay -- bản đồ to trong app Ship Phố xoay cùng góc này (#95)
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
	-- hồ
	local kh = veHo(x, z, c, sn, h)
	local hNet = CO_NHO / 2 - 7 -- nét dày + viền không thò ra ngoài vòng tròn
	for i = kh + 1, #BDN.beHo do
		BDN.beHo[i].Visible = false
	end
	-- đường: lõi màu theo loại; đường lớn / phố lớn có thêm viền tối bên dưới cho nổi khối
	local k, kv = 0, 0
	for _, n in ganNho do
		local ax, ay = (n.x1 - x) * TI_LE_NHO, (n.z1 - z) * TI_LE_NHO
		local bx, by = (n.x2 - x) * TI_LE_NHO, (n.z2 - z) * TI_LE_NHO
		ax, ay = ax * c - ay * sn, ax * sn + ay * c
		bx, by = bx * c - by * sn, bx * sn + by * c
		local cax, cay, cbx, cby = catDoan(ax, ay, bx, by, hNet)
		if cax and cay and cbx and cby then
			local dx, dy = cbx - cax, cby - cay
			local dai = math.sqrt(dx * dx + dy * dy)
			if dai > 0.5 then
				local day = DAY_NET[n.loai] or 2
				local viTriNet = UDim2.new(0.5, (cax + cbx) / 2, 0.5, (cay + cby) / 2)
				local goc = math.deg(math.atan2(dy, dx))
				if n.loai <= 2 then
					kv += 1
					local v = khungTuBe(BDN.beVien, kv, lopNet, 1)
					v.BackgroundColor3 = Color3.fromRGB(26, 31, 38)
					v.BackgroundTransparency = 0.15
					v.Position = viTriNet
					v.Size = UDim2.fromOffset(dai + day * 0.6 + 3, day + 3)
					v.Rotation = goc
				end
				k += 1
				local f = khungTuBe(beNet, k, lopNet, 2)
				f.Position = viTriNet
				f.Size = UDim2.fromOffset(dai + day * 0.6, day)
				f.Rotation = goc
				f.BackgroundColor3 = MAU_NET[n.loai] or MAU_NET[3]
			end
		end
	end
	for i = k + 1, #beNet do
		beNet[i].Visible = false
	end
	for i = kv + 1, #BDN.beVien do
		BDN.beVien[i].Visible = false
	end
	-- 4.2 (#125): đoạn Đông vàng / Tắc đỏ / Tắc cứng nâu đỏ, đè lên lõi đường, nằm dưới tuyến chỉ đường
	local kt = 0
	if GD.tac then
		local bay = os.clock()
		if bay - BDN.tacLuc > 1 or (Vector2.new(x, z) - BDN.tacTam).Magnitude > 120 then
			BDN.tacLuc, BDN.tacTam = bay, Vector2.new(x, z)
			table.clear(BDN.tacGan)
			for _, n in GD.tac.DoanVe() do
				local mx, mz = (n[1] + n[3]) / 2 - x, (n[2] + n[4]) / 2 - z
				if mx * mx + mz * mz < 600 * 600 then
					table.insert(BDN.tacGan, n)
				end
			end
		end
		for _, n in BDN.tacGan do
			local ax, ay = (n[1] - x) * TI_LE_NHO, (n[2] - z) * TI_LE_NHO
			local bx, by = (n[3] - x) * TI_LE_NHO, (n[4] - z) * TI_LE_NHO
			ax, ay = ax * c - ay * sn, ax * sn + ay * c
			bx, by = bx * c - by * sn, bx * sn + by * c
			local cax, cay, cbx, cby = catDoan(ax, ay, bx, by, hNet)
			if cax and cay and cbx and cby then
				local dx, dy = cbx - cax, cby - cay
				local dai = math.sqrt(dx * dx + dy * dy)
				if dai > 0.5 then
					kt += 1
					local f = khungTuBe(BDN.beTac, kt, lopNet, 3)
					f.Position = UDim2.new(0.5, (cax + cbx) / 2, 0.5, (cay + cby) / 2)
					f.Size = UDim2.fromOffset(dai + 1.5, 3)
					f.Rotation = math.deg(math.atan2(dy, dx))
					f.BackgroundColor3 = GD.tac.MAU[n[5]] or GD.tac.MAU[1]
				end
			end
		end
	end
	for i = kt + 1, #BDN.beTac do
		BDN.beTac[i].Visible = false
	end
	veXang(x, z, c, sn, h)
	BDN.veTho(x, z, c, sn, h)
	BDN.csgt.Ve(banDoNho, x, z, c, sn, h, TI_LE_NHO) -- 4.10 phần 2
	-- kim la bàn: chạy trên mép, mũi kim chỉ ra ngoài về hướng Bắc
	local r = CO_NHO / 2 - 1 -- nằm trên viền, không đè lên ghim điểm đến
	chuBac.Position = UDim2.new(0.5, r * sn, 0.5, -r * c)
	chuBac.Rotation = math.deg(gocXoay)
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
goiY.Text = "Nhận đơn để có chỉ đường"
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
-- bấm vào bản đồ nhỏ / nút 🗺️ → mở app Ship Phố, tab Bản đồ (#87). Bản đồ lớn cũ của công cụ thử không dùng nữa.
nutMoBanDo.Activated:Connect(function() GD.ship.Mo("BanDo") end)
nhanBanDo.Activated:Connect(function() GD.ship.Mo("BanDo") end)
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
-- Thuật toán tìm đường nằm ở Shared/TimDuong (dùng chung với server, bước 3.5 #87)
local TD = require(Shared:WaitForChild("TimDuong") :: ModuleScript) :: any
local chieuLenDuong = TD.ChieuLenDuong
-- 4.4 (#127): ngõ cụt. Đơn bị "dính" (server quyết định, gửi kèm mã ngõ) thì lúc đi giao, app tìm đường có thêm
-- "lối tắt giả" xuyên cuối ngõ → tuyến dẫn vào ngõ; tới ~2/3 ngõ thì báo ⛔ Ngõ cụt, tìm đường khác, server cộng bù giờ.
-- (để trong bảng GD cho khỏi vượt giới hạn 200 biến local của file)
GD.NgoCut = require(Shared:WaitForChild("NgoCut") :: ModuleScript) :: any
GD.ngoBay = nil :: string? -- mã ngõ cụt app đang "tưởng là thông" cho đơn đang giao (nil = tìm đường bình thường)

type DiemTuyen = { p: Vector2, ten: string }
local tuyen: { DiemTuyen } = {} -- tuyến hiện tại (rỗng = không chỉ đường)
local tichLuyTuyen: { number } = {}
local diemDen: Vector2? = nil
local daiTuyen = 0
local daDen = false
local conLaiTuyen = math.huge -- quãng đường còn lại theo tuyến (studs), cập nhật mỗi khung
local kyHieuDich = "📍" -- 📍 điểm đến tự chọn · 📦 quán lấy hàng · 🏠 nhà khách
local tuXuLyDen = false -- true: đơn thử tự xử lý lúc tới nơi (không tự hủy chỉ đường)
local tgTuyen = 0 -- thời gian dự kiến của tuyến (giây, chưa tính tắc)

local function timDuong(tu: Vector2, den: Vector2, huongXe: Vector2?): boolean
	local kq = TD.Tim(tu, den, huongXe, if GD.ngoBay then GD.NgoCut.CanhGia({ GD.ngoBay }) else nil)
	if not kq then
		return false
	end
	tuyen = kq.diem
	tichLuyTuyen = { 0 }
	for k = 2, #tuyen do
		tichLuyTuyen[k] = tichLuyTuyen[k - 1] + (tuyen[k].p - tuyen[k - 1].p).Magnitude
	end
	daiTuyen = tichLuyTuyen[#tichLuyTuyen]
	tgTuyen = kq.giay
	diemDen = kq.diemDen
	daDen = false
	conLaiTuyen = daiTuyen
	GD.daBaoToi = false
	GD.daBaoRe = {} -- tuyến mới: các chỗ rẽ chưa đọc
	GD.tuyenDoi = (GD.tuyenDoi or 0) + 1 -- báo cho app Ship Phố vẽ lại tuyến
	GD.quangDaDi = 0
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
				elseif goc > 60 then
					return tichLuyTuyen[k], "phai", tuyen[k + 1].ten
				elseif goc < -60 then
					return tichLuyTuyen[k], "trai", tuyen[k + 1].ten
				elseif goc > 35 then
					return tichLuyTuyen[k], "cheo_phai", tuyen[k + 1].ten -- rẽ nhẹ: "chếch sang phải"
				elseif goc < -35 then
					return tichLuyTuyen[k], "cheo_trai", tuyen[k + 1].ten
				elseif doiPho then
					return tichLuyTuyen[k], "thang", tuyen[k + 1].ten
				end
			end
		end
	end
	return nil, "den", ""
end

-- ----- giao diện chỉ đường: biển xanh 1 dòng giữa trên (#74) -----
-- [mũi tên] [số mét] [tên phố cần rẽ]. Còn xa chỗ rẽ (> 300 m) thì thu nhỏ chỉ còn [⬆] [số mét].
-- Quãng còn lại / thời gian của đơn nằm ở thẻ đơn thu gọn (góc phải).
local bienChiDuong = Instance.new("Frame")
bienChiDuong.Name = "ChiDuong"
bienChiDuong.AnchorPoint = Vector2.new(0.5, 0)
bienChiDuong.Position = UDim2.new(0.5, 0, 0, 8)
bienChiDuong.Size = UDim2.fromOffset(60, 48)
bienChiDuong.AutomaticSize = Enum.AutomaticSize.X
bienChiDuong.BackgroundColor3 = Color3.fromRGB(16, 120, 80)
bienChiDuong.BackgroundTransparency = 0.08
bienChiDuong.Visible = false
bienChiDuong.ZIndex = 30 -- luôn nằm trên bản đồ lớn
bienChiDuong.Parent = gui
bo(bienChiDuong, 12)
do
	local ds = Instance.new("UIListLayout")
	ds.FillDirection = Enum.FillDirection.Horizontal
	ds.VerticalAlignment = Enum.VerticalAlignment.Center
	ds.Padding = UDim.new(0, 8)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = bienChiDuong
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0, 10), UDim.new(0, 14)
	p.Parent = bienChiDuong
end
local muiTenRe = taoChu("MuiTen", bienChiDuong, UDim2.fromOffset(34, 48), 29, true)
muiTenRe.LayoutOrder = 1
local chuKhoangCach = taoChu("KhoangCach", bienChiDuong, UDim2.fromOffset(0, 48), 22, true)
chuKhoangCach.LayoutOrder = 2
chuKhoangCach.AutomaticSize = Enum.AutomaticSize.X
local chuHuongDan = taoChu("HuongDan", bienChiDuong, UDim2.fromOffset(0, 48), 17, false)
chuHuongDan.LayoutOrder = 3
chuHuongDan.AutomaticSize = Enum.AutomaticSize.X
chuHuongDan.TextTruncate = Enum.TextTruncate.AtEnd
do
	local gh = Instance.new("UISizeConstraint") -- tên phố dài thì cắt "…", biển không che rộng quá
	gh.MaxSize = Vector2.new(276, 48)
	gh.Parent = chuHuongDan
end
local nutHuyDuong = taoNut("Huy", "×", UDim2.new(1, -8, 0.5, 0), UDim2.fromOffset(34, 34), Color3.fromRGB(10, 80, 55), bienChiDuong, Vector2.new(1, 0.5))
nutHuyDuong.LayoutOrder = 9
bo(nutHuyDuong, 17)

local beTuyenNho: { Frame } = {}
local ghimNho = Instance.new("TextLabel") -- ghim điểm đến trên bản đồ nhỏ (nền tròn trắng, sát mép nếu còn xa)
ghimNho.AnchorPoint = Vector2.new(0.5, 0.5)
ghimNho.Size = UDim2.fromOffset(22, 22)
ghimNho.BackgroundColor3 = Color3.new(1, 1, 1)
ghimNho.Text = "📍" -- đổi theo kyHieuDich lúc vẽ
ghimNho.TextSize = 14
ghimNho.ZIndex = 5
ghimNho.Visible = false
ghimNho.Parent = banDoNho
do
	local tron = Instance.new("UICorner")
	tron.CornerRadius = UDim.new(0.5, 0)
	tron.Parent = ghimNho
end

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
		g.Text = kyHieuDich
		g.TextScaled = true
		g.Parent = noi
	end
end

local function huyChiDuong()
	tuyen, tichLuyTuyen, diemDen, daiTuyen, daDen = {}, {}, nil, 0, false
	conLaiTuyen = math.huge
	bienChiDuong.Visible = false
	ghimNho.Visible = false
	for _, f in beTuyenNho do
		f.Visible = false
	end
	for _, f in BDN.beVienTuyen do
		f.Visible = false
	end
	veTuyenLon()
end
nutHuyDuong.Visible = false -- chỉ đường gắn với đơn hàng: nhận đơn thì hiện, giao xong tự tắt (#64)

local function datDiemDen(den: Vector2)
	if timDuong(Vector2.new(viTri.X, viTri.Z), den, Vector2.new(-math.sin(huong), -math.cos(huong))) then
		bienChiDuong.Visible = true
		veTuyenLon()
	end
end

-- (bỏ chạm bản đồ lớn để tự đặt điểm đến: chỉ đường chỉ có khi nhận đơn, #64)

-- ----- giọng đọc chỉ đường kiểu GPS (#88, giọng máy #89, bớt nói #90) -----
-- Chỉ đọc KHI SẮP SANG PHỐ MỚI: mỗi chỗ rẽ đọc đúng 1 lần, khoảng 8 giây trước khi tới (hoặc còn ≤ 60 m),
-- vd "Còn một trăm mét nữa, rẽ phải vào Hàng Bạc." Đang chạy trên cùng 1 phố thì im; đi thẳng sang phố khác tên
-- (phố cổ đổi tên liên tục) cũng không đọc. 2 chỗ rẽ sát nhau (≤ 60 m) thì đọc gộp "…, sau đó rẽ trái vào …".
-- Gần tới quán / nhà khách mà không còn chỗ rẽ: "Còn một trăm mét nữa, quán ở bên phải." Mã câu: CongCu/GiongDoc/danh_sach.py.
local GIONG_HUONG: { [string]: string } = {
	trai = "re_trai", phai = "re_phai", cheo_trai = "cheo_trai", cheo_phai = "cheo_phai", quay = "quay_dau",
}
local function giongRe(s: number, sRe: number, kieu: string, pho: string)
	local huongDoc = GIONG_HUONG[kieu]
	if not huongDoc then
		return -- đi thẳng sang phố khác: không đọc
	end
	local maRe = math.floor(sRe)
	GD.daBaoRe = GD.daBaoRe or {}
	if GD.daBaoRe[maRe] then
		return
	end
	local m = (sRe - s) * DonVi.MET_MOI_STUD -- mét tới chỗ rẽ
	local giay = (sRe - s) / math.max(math.abs(vanToc), 1)
	if m > 220 or (giay > 8 and m > 60) then
		return -- còn xa: chưa đọc
	end
	GD.daBaoRe[maRe] = true
	local cau: { string } = {}
	if m >= 40 then
		table.insert(cau, if m >= 150 then "sau_200" elseif m >= 75 then "sau_100" else "sau_50")
	end
	table.insert(cau, GD.giong.Re(huongDoc, pho))
	local sRe2, kieu2, pho2 = choReTiepTheo(sRe + 1)
	local huong2 = if sRe2 then GIONG_HUONG[kieu2] else nil
	if sRe2 and huong2 and (sRe2 - sRe) * DonVi.MET_MOI_STUD <= 60 then
		table.insert(cau, "sau_do")
		table.insert(cau, GD.giong.Re(huong2, pho2))
		GD.daBaoRe[math.floor(sRe2)] = true -- chỗ rẽ sau đã đọc rồi
	end
	GD.giong.Noi(cau, "re" .. maRe)
end
-- quán / nhà khách ở bên nào so với hướng xe đang chạy
local function benCua(p: Vector2): string?
	local cua = GD.cuaDich :: Vector2?
	if not cua then
		return nil
	end
	local truoc = Vector2.new(-math.sin(huong), -math.cos(huong))
	local toi = cua - p
	local cheo = truoc.X * toi.Y - truoc.Y * toi.X -- dương = bên phải (trục Z hướng Nam, như choReTiepTheo)
	if math.abs(cheo) < 0.5 then
		return nil
	end
	return if cheo > 0 then "phai" else "trai"
end

-- 4.4 (#127): 2,5 lần / giây xem mình có đang ở phần cuối ngõ cụt không (lái xe hay đi bộ đều tính)
--   • đơn đang bị dẫn nhầm vào đúng ngõ này: biển ⛔ 3 giây, giọng "Đang tìm đường khác", tìm đường thật (bỏ lối tắt giả);
--   • ngõ chưa biết: báo server ghi nhớ vĩnh viễn (server kiểm tra lại vị trí, cộng bù giờ nếu đơn bị dẫn nhầm).
do
	local daBaoNgo: { [string]: number } = {}
	local yeuCau = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("DonYeuCau") :: RemoteEvent
	local function kiemNgoCut()
		local nv = nguoiChoi.Character
		local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not hrp then
			return
		end
		local p = Vector2.new(hrp.Position.X, hrp.Position.Z)
		local ma = GD.NgoCut.OCuoiNgo(p, 2 / 3)
		if not ma then
			return
		end
		if GD.ngoBay == ma then
			GD.ngoBay = nil
			GD.ngoCutDen = os.clock() + 3
			GD.giong.Noi("tim_lai")
			GD.ship.Nhac("⛔ Ngõ cụt! Bản đồ app chưa cập nhật · đang tìm đường khác")
			local den = diemDen
			if den then
				timDuong(p, den, Vector2.new(-math.sin(huong), -math.cos(huong)))
				veTuyenLon()
			end
		end
		local biet = GD.NgoCut.DocDaBiet(nguoiChoi:GetAttribute("NgoCutDaBiet"))
		if not biet[ma] and os.clock() > (daBaoNgo[ma] or 0) then
			daBaoNgo[ma] = os.clock() + 5 -- gửi lại sau 5 giây nếu server chưa ghi (vd đứng hơi xa)
			yeuCau:FireServer("NgoCut", ma)
		end
	end
	task.spawn(function()
		while true do
			task.wait(0.4)
			local ok, loi = pcall(kiemNgoCut)
			if not ok then
				warn("[NgoCut] " .. tostring(loi))
			end
		end
	end)
end

local ganCuaDiBo: number? = nil -- đang đỗ gần cửa quán / nhà khách, đi bộ vào được (số studs tới cửa), nil = chưa
local tgTimLai = 0
local function capNhatChiDuong(dt: number, gocXoay: number, vMax: number)
	if #tuyen < 2 or daDen then
		return
	end
	local p = Vector2.new(viTri.X, viTri.Z)
	if os.clock() < (GD.ngoCutDen or 0) then -- vừa gặp ngõ cụt: biển báo đứng 3 giây
		muiTenRe.Text = "⛔"
		chuKhoangCach.Text = "Ngõ cụt"
		chuHuongDan.Text = "Quay đầu xe · đang tìm đường khác"
		return
	end
	local s, lech = viTriTrenTuyen(p)
	tgTimLai += dt
	if lech > 35 and tgTimLai > 1.5 and diemDen then
		tgTimLai = 0
		local den = diemDen
		if timDuong(p, den, Vector2.new(-math.sin(huong), -math.cos(huong))) then
			veTuyenLon()
			s, lech = viTriTrenTuyen(p)
			GD.giong.Noi("tim_lai")
		end
	end
	GD.quangDaDi = s -- cho bản đồ to trong app Ship Phố ẩn đoạn đã đi
	local conLai = math.max(0, daiTuyen - s)
	conLaiTuyen = conLai
	-- tuyến đi ngược phía sau xe (ví dụ phải quay đầu ngay từ đầu): báo "Quay đầu xe"
	local quayDau = false
	do
		local truocMat = Vector2.new(-math.sin(huong), -math.cos(huong))
		local sXem = math.min(s + 20, daiTuyen)
		for k = 1, #tuyen - 1 do
			if tichLuyTuyen[k + 1] >= sXem then
				local huongTuyen = tuyen[k + 1].p - tuyen[k].p
				if huongTuyen.Magnitude > 0.1 and huongTuyen.Unit:Dot(truocMat) < -0.5 and lech < 25 then
					quayDau = true
				end
				break
			end
		end
	end
	if diemDen and not tuXuLyDen and ((diemDen - p).Magnitude < 25 or conLai < 15) then
		GD.giong.Noi("toi_noi")
		muiTenRe.Text = "🏁"
		chuKhoangCach.Text = "Đã đến nơi"
		chuHuongDan.Text = ""
		daDen = true
		task.delay(3, function()
			if daDen then
				huyChiDuong()
			end
		end)
		return
	end
	local sRe, kieu, phoMoi = choReTiepTheo(s)
	local thuNho = false -- còn xa chỗ rẽ: biển thu nhỏ chỉ còn mũi tên + số mét
	if tuXuLyDen and (conLai < 30 or ganCuaDiBo) then
		if not GD.daBaoToi then
			GD.daBaoToi = true
			GD.giong.Noi(if kyHieuDich == "📦" then "toi_quan" else "toi_nha")
		end
		muiTenRe.Text = kyHieuDich
		chuKhoangCach.Text = if kyHieuDich == "📦" then "Đã tới quán" else "Đã tới nơi giao"
		chuHuongDan.Text = if ganCuaDiBo and conLai >= 30 then "Cửa cách " .. DonVi.DinhDangKhoangCach(ganCuaDiBo) .. " · đi bộ vào"
			else "Xuống xe, đi bộ tới cửa"
	elseif quayDau then
		GD.giong.Noi("quay_dau_ngay")
		muiTenRe.Text = "↩"
		chuKhoangCach.Text = "Quay đầu xe"
		chuHuongDan.Text = ""
	elseif sRe and sRe - s <= 1070 then -- 1.070 studs ≈ 300 m
		giongRe(s, sRe, kieu, phoMoi)
		muiTenRe.Text = ({ trai = "⬅", phai = "➡", cheo_trai = "↖", cheo_phai = "↗", thang = "⬆", quay = "↩" } :: { [string]: string })[kieu] or "⬆"
		chuKhoangCach.Text = DonVi.DinhDangKhoangCach(sRe - s)
		chuHuongDan.Text = (if kieu == "quay" then "Quay đầu · " else "") .. phoMoi
	else
		-- đi thẳng còn xa: chỉ hiện quãng tới chỗ rẽ tiếp theo (hoặc tới nơi)
		if sRe then
			giongRe(s, sRe, kieu, phoMoi)
		elseif tuXuLyDen then
			local m = conLai * DonVi.MET_MOI_STUD
			if m <= 110 and m >= 40 and GD.benDaBao ~= GD.tuyenDoi then
				local ben = benCua(p)
				if ben then
					GD.benDaBao = GD.tuyenDoi
					GD.giong.Noi((if m >= 75 then "sau_100." else "sau_50.") .. (if kyHieuDich == "📦" then "quan_" else "nha_") .. ben)
				end
			end
		end
		thuNho = true
		muiTenRe.Text = "⬆"
		chuKhoangCach.Text = DonVi.DinhDangKhoangCach(if sRe then sRe - s else conLai)
		chuHuongDan.Text = ""
	end
	chuHuongDan.Visible = chuHuongDan.Text ~= ""
	bienChiDuong.BackgroundTransparency = if thuNho then 0.3 else 0.08
	chuKhoangCach.TextSize = if thuNho then 18 else 22
	muiTenRe.TextSize = if thuNho then 22 else 29
	-- vẽ tuyến lên bản đồ nhỏ (cùng phép xoay + cắt vòng tròn như nét đường): xanh có viền trắng,
	-- chỉ vẽ phần phía trước xe — đoạn đã đi tự ẩn (#77)
	local c, sn = math.cos(gocXoay), math.sin(gocXoay)
	local h = CO_NHO / 2 - 8 -- tuyến có viền trắng: cắt lùi vào trong để không thò ra ngoài vòng tròn
	local k = 0
	for i = 1, #tuyen - 1 do
		if tichLuyTuyen[i + 1] <= s then
			continue -- đoạn đã đi qua
		end
		local a, b = tuyen[i].p, tuyen[i + 1].p
		if tichLuyTuyen[i] < s then
			local dai0 = tichLuyTuyen[i + 1] - tichLuyTuyen[i]
			if dai0 > 0 then
				a = a + (b - a) * ((s - tichLuyTuyen[i]) / dai0) -- đoạn đang đi: bắt đầu từ chỗ xe
			end
		end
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
				local viTri = UDim2.new(0.5, (cax + cbx) / 2, 0.5, (cay + cby) / 2)
				local goc = math.deg(math.atan2(dy, dx))
				local v = khungTuBe(BDN.beVienTuyen, k, lopNet, 4) -- 4.2: lớp 3 dành cho màu tắc
				v.BackgroundColor3 = Color3.new(1, 1, 1)
				v.Position = viTri
				v.Size = UDim2.fromOffset(dai + 6, 8)
				v.Rotation = goc
				local f = khungTuBe(beTuyenNho, k, lopNet, 5)
				f.BackgroundColor3 = Color3.fromRGB(47, 140, 255)
				f.Position = viTri
				f.Size = UDim2.fromOffset(dai + 3, 5)
				f.Rotation = goc
			end
		end
	end
	for i = k + 1, #beTuyenNho do
		beTuyenNho[i].Visible = false
	end
	for i = k + 1, #BDN.beVienTuyen do
		BDN.beVienTuyen[i].Visible = false
	end
	if diemDen then
		-- ghim điểm đến (📦 / 🏠, nền tròn trắng); còn xa thì ghim ở mép vòng tròn, đúng hướng
		local gx, gy = (diemDen.X - p.X) * TI_LE_NHO, (diemDen.Y - p.Y) * TI_LE_NHO
		gx, gy = gx * c - gy * sn, gx * sn + gy * c
		local rMax = h - 6
		local kc = math.sqrt(gx * gx + gy * gy)
		if kc > rMax then
			gx, gy = gx / kc * rMax, gy / kc * rMax
		end
		ghimNho.Position = UDim2.new(0.5, gx, 0.5, gy)
		ghimNho.Text = kyHieuDich
		ghimNho.Visible = true
	end
end

veTuyenLonSau = veTuyenLon

-- ===================== ĐƠN HÀNG THẬT (bước 3.6, #93) =====================
-- SERVER (ServerModules/OrderService) tạo đơn, nổ đơn, kiểm tra lấy / giao và trả tiền. Máy người chơi chỉ HIỂN THỊ:
-- thẻ đơn nổ (15 giây) → bấm Nhận → chỉ đường tới quán (📦) → dừng xe gần quán ~0,6 giây (hoặc bấm nút) → xin server
-- "lấy hàng" → chỉ đường tới nơi giao (🏠) → dừng xe → xin server "giao hàng" → server cộng tiền, gửi biên nhận.
-- Đơn nổ khi đang lái + chấm xanh ở 📱 (#91); Studio / chủ game bấm O (hoặc 🛠 → 📦 Đơn thử) để nổ ngay.
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local donYeuCau = Remotes:WaitForChild("DonYeuCau") :: RemoteEvent
local donThongBao = Remotes:WaitForChild("DonThongBao") :: RemoteEvent

type Don = {
	id: string, tenMon: string, tenQuan: string, quan: Vector2, quanRa: Vector2, nhaKhach: Vector2, nhaRa: Vector2,
	diaChi: string, khach: string, coVach: boolean, vach: number, soVach: number,
	quangToiQuan: number, quangGiao: number, tgChoPhep: number, tienCong: number,
	trangThai: string, tgBatDau: number, tgDung: number, choServer: number, xacNhanHuy: number,
	cuaQuan: Vector2, trongQuan: Vector2, cuaNha: Vector2, trongNha: Vector2, -- 3.8: vòng sáng + chỗ chủ quán / khách đứng
	maLoai: string, -- A / B / C (hộp hàng chủ quán ôm sẵn)
	soMon: number?, iconMon: string?, -- #105: hình + biểu tượng món trên hộp chủ quán ôm
	tangNha: number?, phongNha: string?, yNha: number?, chanNha: Vector2?, -- #100: giao lên phòng trên tầng nhà tập thể
	bayNgo: string?, buNgo: number?, -- 4.4 (#127): mã ngõ cụt app dẫn nhầm vào · giây server đã cộng bù
}
local don: Don? = nil

local function lamTron100(x: number): number
	return math.floor(x / 100 + 0.5) * 100
end

-- giao diện: thẻ đơn (góc phải, dưới nút Menu)
local theDon = Instance.new("Frame")
theDon.Name = "TheDon"
theDon.AnchorPoint = Vector2.new(1, 0)
theDon.Position = UDim2.new(1, -12, 0, 54)
theDon.Size = UDim2.fromOffset(290, 0)
theDon.AutomaticSize = Enum.AutomaticSize.Y
theDon.BackgroundColor3 = Color3.fromRGB(250, 250, 248)
theDon.BackgroundTransparency = 0.05
theDon.Visible = false
theDon.ZIndex = 15
theDon.Parent = gui
bo(theDon, 14)
do
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 4)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = theDon
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	p.PaddingTop, p.PaddingBottom = UDim.new(0, 8), UDim.new(0, 10)
	p.Parent = theDon
end
local function dongChu(ten: string, thuTu: number, co: number, dam: boolean?, mau: Color3?): TextLabel
	local t = taoChu(ten, theDon, UDim2.new(1, 0, 0, 0), co, dam)
	t.LayoutOrder = thuTu
	t.AutomaticSize = Enum.AutomaticSize.Y
	t.TextWrapped = true
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = mau or Color3.fromRGB(30, 32, 38)
	t.RichText = true
	return t
end
local chuTieuDe = dongChu("TieuDe", 1, 18, true)
local chuNoiDung = dongChu("NoiDung", 2, 16, false, Color3.fromRGB(60, 64, 72))
local chuTrangThai = dongChu("TrangThai", 3, 17, true, Color3.fromRGB(16, 120, 80))
local hangNut = Instance.new("Frame")
hangNut.Name = "HangNut"
hangNut.LayoutOrder = 4
hangNut.Size = UDim2.new(1, 0, 0, 44)
hangNut.BackgroundTransparency = 1
hangNut.Parent = theDon
local nutNhan = taoNut("Nhan", "Nhận đơn", UDim2.fromScale(0, 0), UDim2.new(0.6, -4, 1, 0), Color3.fromRGB(40, 150, 70), hangNut)
local nutBoQua = taoNut("BoQua", "Bỏ qua", UDim2.fromScale(1, 0), UDim2.new(0.4, -4, 1, 0), Color3.fromRGB(120, 124, 134), hangNut, Vector2.new(1, 0))
nutNhan.BackgroundTransparency, nutBoQua.BackgroundTransparency = 0, 0
-- nút "Thu gọn" ở cuối thẻ đầy đủ (đang chạy đơn) / "Đóng" (biên nhận); lúc đơn đang nổ thì ẩn (đã có Nhận / Bỏ qua)
local nutThuGon = taoNut("ThuGon", "Thu gọn", UDim2.new(), UDim2.new(1, 0, 0, 32), Color3.fromRGB(120, 124, 134), theDon)
nutThuGon.LayoutOrder = 5
nutThuGon.BackgroundTransparency = 0
hangNut:GetPropertyChangedSignal("Visible"):Connect(function()
	nutThuGon.Visible = not hangNut.Visible
end)

-- nút lớn khi đã tới nơi: "📦 Lấy hàng" / "🏠 Giao hàng" (dừng xe hẳn cũng tự làm)
local nutHanhDong = taoNut("NutHanhDong", "📦 Lấy hàng", UDim2.new(0.5, 0, 1, -106), UDim2.fromOffset(200, 50), Color3.fromRGB(40, 150, 70), gui, Vector2.new(0.5, 1))
nutHanhDong.BackgroundTransparency = 0
nutHanhDong.Visible = false
nutHanhDong.ZIndex = 16
local bamHanhDong = false
nutHanhDong.Activated:Connect(function()
	bamHanhDong = true
end)

-- nút "Hủy đơn" trong thẻ đầy đủ khi đang chạy đơn: bấm 2 lần để chắc chắn (hủy = mất chuỗi + 60 giây không có đơn, #92)
local nutHuy = taoNut("HuyDon", "Hủy đơn", UDim2.new(), UDim2.new(1, 0, 0, 30), Color3.fromRGB(170, 60, 50), theDon)
nutHuy.LayoutOrder = 6
nutHuy.BackgroundTransparency = 0
nutHuy.Visible = false

local function anDon()
	don = nil
	GD.hienDay, GD.hienGon = false, false
	GD.moRong, GD.moDen, GD.daBaoTre = false, 0, false
	nutHanhDong.Visible = false
	nutHuy.Visible = false
	bamHanhDong = false
	kyHieuDich = "📍"
	tuXuLyDen = false
	huyChiDuong()
end

local function sao(n: number): string
	return string.rep("⭐", n)
end
local function vachChu(d: Don): string
	if not d.coVach then
		return ""
	end
	return "  🛡 " .. string.rep("▮", math.max(d.vach, 0)) .. string.rep("▯", math.max(d.soVach - d.vach, 0))
end

-- đơn nổ (server gửi): hiện thẻ đầy đủ với nút Nhận / Bỏ qua
local function hienDonNo(t: { [string]: any })
	if don and don.trangThai ~= "cho" then
		return -- đang chạy đơn (không xảy ra vì server không nổ khi đang chạy đơn)
	end
	local d: Don = {
		id = t.id, tenMon = t.icon .. " " .. t.ten, tenQuan = t.tenQuan,
		quan = Vector2.new(t.qx, t.qz), quanRa = Vector2.new(t.qrx, t.qrz),
		nhaKhach = Vector2.new(t.nx, t.nz), nhaRa = Vector2.new(t.nrx, t.nrz),
		diaChi = if t.tenNoiNhan ~= "" then t.tenNoiNhan .. ", " .. t.diaChi else t.diaChi,
		khach = t.nguoiNhan, coVach = t.coVach, vach = t.soVach, soVach = t.soVach,
		quangToiQuan = t.quangToiQuan, quangGiao = t.quangGiao, tgChoPhep = t.tgChoPhep, tienCong = t.tienCong,
		trangThai = "cho", tgBatDau = os.clock(), tgDung = 0, choServer = 0, xacNhanHuy = 0,
		cuaQuan = Vector2.new(t.cqx or t.qx, t.cqz or t.qz), trongQuan = Vector2.new(t.tqx or t.qx, t.tqz or t.qz),
		cuaNha = Vector2.new(t.cnx or t.nx, t.cnz or t.nz), trongNha = Vector2.new(t.tnx or t.nx, t.tnz or t.nz),
		maLoai = t.maLoai or "A", soMon = t.soMon, iconMon = t.icon,
		tangNha = t.tang, phongNha = t.phong, yNha = t.yNha,
		chanNha = if t.chx and t.chz then Vector2.new(t.chx, t.chz) else nil,
		bayNgo = if typeof(t.bayNgo) == "string" then t.bayNgo else nil,
	}
	don = d
	menu.Visible = false
	GD.hienDay, GD.hienGon = true, false
	hangNut.Visible = true
	nutThuGon.Visible = false
	nutHuy.Visible = false
	nutThuGon.Text = "Thu gọn"
	local phu = {}
	if t.tenTD ~= "" then table.insert(phu, "🕔 " .. t.tenTD .. " ×" .. string.format("%.2f", t.heSoTD):gsub("0$", ""):gsub("%.", ",")) end
	if t.tenDacBiet then table.insert(phu, t.tenDacBiet) end
	if t.thuongChuoi then table.insert(phu, "🔥 Đơn thứ 5: +10%") elseif t.chuoi > 1 then table.insert(phu, "🔥 Chuỗi " .. t.chuoi) end
	-- 4.2 (#125): tuyến đi qua đoạn tắc → server đã cộng thêm thời gian
	if typeof(t.themTac) == "number" and t.themTac >= 5 then
		table.insert(phu, "⚠️ Qua đoạn tắc · đã cộng " .. DonVi.DinhDangThoiGian(t.themTac))
	end
	chuTieuDe.Text = string.format("%s · %s", d.tenMon, DonVi.DinhDangTien(t.tienCong))
	chuNoiDung.Text = string.format(
		"%s %s%s%s\n📤 <b>Lấy:</b> %s\n📥 <b>Giao:</b> %s %s · %s\n%s · 🛣 %s · ⏱ %s\n<i>\"%s\"</i>%s",
		t.loaiIcon, t.loai, if t.dacTinh ~= "" then " · " .. t.dacTinh else "", if t.dacSan then " · 📍 Đặc sản " .. t.dacSan else "",
		t.tenQuan .. (if t.diaChiQuan ~= "" then " (" .. t.diaChiQuan .. ")" else ""),
		t.nguoiNhan, sao(t.sao), d.diaChi,
		if t.cod then "💵 Thu hộ " .. DonVi.DinhDangTien(t.giaTri) else "💳 Đã thanh toán",
		DonVi.DinhDangKhoangCach(t.quangGiao), DonVi.DinhDangThoiGian(t.tgChoPhep), t.ghiChu,
		if #phu > 0 then "\n" .. table.concat(phu, " · ") else "")
	chuTrangThai.Text = "Còn 15 giây để nhận"
end

local function boQuaDon()
	local d = don
	if d and d.trangThai == "cho" then
		donYeuCau:FireServer("BoQua", d.id)
		anDon()
	end
end
nutBoQua.Activated:Connect(boQuaDon)

-- bấm Nhận: xin server; server trả "DaNhan" mới bắt đầu chỉ đường
local function nhanDon()
	local d = don
	if not d or d.trangThai ~= "cho" or os.clock() < d.choServer then
		return
	end
	d.choServer = os.clock() + 2
	donYeuCau:FireServer("Nhan", d.id)
end
nutNhan.Activated:Connect(nhanDon)

local function batDauChayDon(d: Don, chuoi: number)
	d.trangThai = "toiQuan"
	d.tgBatDau = os.clock()
	d.choServer = 0
	GD.boQuaLien = 0
	hangNut.Visible = false
	nutHuy.Visible = true
	nutHuy.Text = "Hủy đơn"
	kyHieuDich = "📦"
	tuXuLyDen = true
	GD.moRong, GD.moDen, GD.daBaoTre = false, os.clock() + 4, false -- mở đầy đủ 4 giây rồi tự thu gọn
	GD.cuaDich = d.quan -- cửa quán: để giọng đọc báo "quán ở bên trái / phải"
	GD.giong.NapSan()
	GD.giong.Noi("bat_dau")
	datDiemDen(d.quanRa)
	if chuoi >= 2 then
		GD.ship.Nhac(if chuoi >= 5 then "🔥 Chuỗi 5 đơn: đơn này +10% tiền công!" else "🔥 Chuỗi " .. chuoi .. " đơn")
	end
end

nutHuy.Activated:Connect(function()
	local d = don
	if not d or (d.trangThai ~= "toiQuan" and d.trangThai ~= "diGiao") then
		return
	end
	if d.traHang then -- bị bom, đang mang trả hàng (#103): bỏ, không trả nữa
		donYeuCau:FireServer("BoTraHang", d.id)
		return
	end
	if os.clock() > d.xacNhanHuy then
		d.xacNhanHuy = os.clock() + 3
		nutHuy.Text = "Chắc chắn hủy? Mất chuỗi + 60 giây không có đơn"
		task.delay(3, function()
			if don == d and os.clock() >= d.xacNhanHuy then
				nutHuy.Text = "Hủy đơn"
			end
		end)
		return
	end
	donYeuCau:FireServer("Huy", d.id)
end)

nutThuGon.Activated:Connect(function()
	if don and don.trangThai == "xong" then
		anDon() -- biên nhận: "Đóng"
	elseif GD.ship.mo then
		GD.ship.Mo("BanDo") -- trong app: "Thu gọn" = quay về bản đồ
	else
		GD.moRong, GD.moDen = false, 0
	end
end)

-- Thẻ đơn ở đâu (#96): đóng app → thẻ nổi góc phải trên như cũ (#74);
-- mở app → mọi thông tin đơn nằm trong điện thoại, thẻ ngoài tự ẩn:
--   tab Đơn: thẻ đầy đủ · đơn nổ / biên nhận: đè nửa dưới màn hình app · đang chạy đơn ở tab Bản đồ: dải gọn ở trên
GD.hienDay, GD.hienGon = false, false -- thẻ ngoài app: đầy đủ / gọn (do logic đơn đặt)
GD.tiLeThe = Instance.new("UIScale")
GD.tiLeThe.Parent = theDon
function GD.datTheDon()
	local ship = GD.ship
	local k = ship.KhungDon and ship.KhungDon()
	local tt = don and don.trangThai
	local noHoacXong = tt == "cho" or tt == "xong"
	GD.coDonChay = tt == "toiQuan" or tt == "diGiao" -- Chợ đơn (#97) đọc để khóa nút Nhận
	local cha: Instance, day, gon, dai = gui, GD.hienDay, GD.hienGon, false
	if ship.mo and k then
		local tab = ship.Tab()
		gon = false
		if tab == "Don" then
			cha, day = k.don, don ~= nil
		elseif noHoacXong then
			cha, day = k.no, true
		else
			day = false
			dai = don ~= nil and tab == "BanDo"
		end
	end
	if theDon.Parent ~= cha then
		theDon.Parent = cha
		if cha == gui then
			GD.tiLeThe.Scale = 1
			theDon.AnchorPoint = Vector2.new(1, 0)
			theDon.Position = UDim2.new(1, -12, 0, 54)
			theDon.Size = UDim2.fromOffset(290, 0)
		else
			GD.tiLeThe.Scale = 0.82 -- chữ nhỏ lại cho vừa màn hình điện thoại
			local duoi = k ~= nil and cha == k.no
			theDon.AnchorPoint = Vector2.new(0, if duoi then 1 else 0)
			theDon.Position = UDim2.fromScale(0, if duoi then 1 else 0)
		end
	end
	-- đi bộ: góc phải trên có nút "Tìm xe" + "Dắt xe lại gần" (#86) → thẻ đơn lùi xuống dưới 2 nút đó
	local yThe = if dangLai then 54 else 110
	if cha == gui then
		theDon.Position = UDim2.new(1, -12, 0, yThe)
	end
	if cha ~= gui then
		-- bề ngang app (px màn hình) → đơn vị GUI: chia cho cỡ giãn chung của giao diện (coGian) và cỡ thẻ
		local rong = (cha :: GuiObject).AbsoluteSize.X / coGian.Scale - (if k ~= nil and cha == k.don then 6 else 0)
		theDon.Size = UDim2.fromOffset(math.max(rong, 100) / GD.tiLeThe.Scale, 0) -- vừa đúng bề ngang app
	end
	theDon.Visible = day
	-- dải đơn gọn: chính thẻ gọn ngoài màn hình, chuyển vào đầu tab Bản đồ
	local the, chu = GD.theDonGon, GD.chuGon
	local chaGon: Instance = if dai and k then k.dai else gui
	if the.Parent ~= chaGon then
		the.Parent = chaGon
		if chaGon == gui then
			the.AnchorPoint = Vector2.new(1, 0)
			the.Position = UDim2.new(1, -12, 0, 54)
			the.Size = UDim2.fromOffset(60, 48)
			the.AutomaticSize = Enum.AutomaticSize.X
			chu.AutomaticSize = Enum.AutomaticSize.X
			chu.Size = UDim2.fromScale(0, 1)
			chu.TextSize = 14
			chu.TextTruncate = Enum.TextTruncate.AtEnd
			the.ClipsDescendants = false
		else
			the.AnchorPoint = Vector2.new(0, 0)
			the.Position = UDim2.new()
			the.AutomaticSize = Enum.AutomaticSize.None
			the.Size = UDim2.fromScale(1, 1)
			chu.AutomaticSize = Enum.AutomaticSize.None
			chu.Size = UDim2.fromScale(1, 1)
			chu.TextSize = 12
			-- cắt "…" làm mất cả dòng 2 khi dòng 1 dài → trong app để chữ tràn và cắt gọn theo mép dải
			chu.TextTruncate = Enum.TextTruncate.None
			the.ClipsDescendants = true
		end
	end
	if chaGon == gui then
		the.Position = UDim2.new(1, -12, 0, yThe)
	end
	the.Visible = gon or dai
	if ship.DatDai then
		ship.DatDai(dai)
		ship.CoDon(day and k ~= nil and cha == k.don)
	end
end
RunService.RenderStepped:Connect(GD.datTheDon)

-- tin từ server
donThongBao.OnClientEvent:Connect(function(loai: string, a: any, b: any)
	local d = don
	if loai == "No" then
		hienDonNo(a)
	elseif loai == "HetGio" or loai == "Rut" then
		if d and d.id == a and d.trangThai == "cho" then
			anDon()
			if loai == "HetGio" then
				-- bỏ qua 3 đơn liền: nhắc nhẹ cách nghỉ nhận đơn (không phạt gì, #91)
				GD.boQuaLien = (GD.boQuaLien or 0) + 1
				if GD.boQuaLien >= 3 then
					GD.boQuaLien = 0
					GD.ship.Nhac("Đang bận? Chạm chấm xanh ở 📱 để nghỉ nhận đơn")
				end
			end
		end
	elseif loai == "DaNhan" then
		if d and d.id == a and d.trangThai == "cho" then
			batDauChayDon(d, b)
		end
	elseif loai == "DaNhanCho" then -- nhận từ Chợ đơn (#97): dựng đơn từ gói server gửi rồi chạy luôn
		if not d or d.trangThai == "cho" or d.trangThai == "xong" then
			if d then
				anDon()
			end
			hienDonNo(a)
			local moi = don
			if moi then
				batDauChayDon(moi, 0)
				if GD.ship.mo then
					GD.ship.Mo("BanDo") -- xem đường tới quán ngay
				end
			end
		end
	elseif loai == "DaHuy" then
		if d and d.id == a then
			anDon()
			GD.cuocGoi.An()
			GD.ship.Nhac("Đã hủy đơn · 60 giây nữa mới có đơn mới")
		end
	elseif loai == "DaLay" then
		if d and d.id == a and d.trangThai == "toiQuan" then
			GD.giaoCua.Canh(d, "quan") -- chủ quán ra đưa hàng
			d.trangThai = "diGiao"
			d.choServer = 0
			d.vach = if b >= 0 then b else d.soVach
			if b > d.soVach then
				d.soVach = b -- 4.8 (#134): hàng 💥 có dây chằng → 4 vạch
				GD.ship.Nhac("🔗 Đã chằng dây cẩn thận · hàng có " .. b .. " vạch an toàn")
			end
			ganCuaDiBo = nil
			kyHieuDich = "🏠"
			GD.moRong, GD.moDen = false, os.clock() + 4 -- đã lấy hàng: mở thẻ 4 giây cho thấy nơi giao
			GD.cuaDich = d.nhaKhach
			-- 4.4 (#127): đơn bị dính ngõ cụt (và ngõ đó mình chưa biết) → app tìm đường có "lối tắt giả"
			local biet = GD.NgoCut.DocDaBiet(nguoiChoi:GetAttribute("NgoCutDaBiet"))
			GD.ngoBay = if d.bayNgo and not biet[d.bayNgo] then d.bayNgo else nil
			datDiemDen(d.nhaRa)
		end
	elseif loai == "Vach" then
		if d and d.id == a then
			d.vach = b
			GD.ship.Nhac(if b <= 0 then "💔 Hàng bị hư rồi (−15%)" else "⚠️ Mạnh tay quá! Còn " .. b .. " vạch an toàn")
		end
	elseif loai == "DaGiao" then
		if d and d.id == a then
			GD.giaoCua.Canh(d, "nha") -- khách ra cửa nhận hàng
			d.trangThai = "xong"
			nutHanhDong.Visible = false
			nutHuy.Visible = false
			GD.hienDay, GD.hienGon = true, false -- biên nhận luôn hiện đầy đủ
			hangNut.Visible = false
			nutThuGon.Visible = true
			nutThuGon.Text = "Đóng"
			huyChiDuong()
			tuXuLyDen = true
			chuTieuDe.Text = "✅ Giao thành công · +" .. DonVi.DinhDangTien(b.tong)
			-- 3.9 (#102): sao khách chấm + câu nhận xét; xem lại biên nhận ở tab 💰 Thu nhập
			local saoKhach = if typeof(b.sao) == "number" then string.rep("⭐", b.sao) .. "  “" .. tostring(b.nhanXet) .. "”\n" else ""
			chuNoiDung.Text = b.ten .. "\n" .. saoKhach .. table.concat(b.dong, "\n")
			chuTrangThai.Text = "Đã cộng vào ví · số dư " .. DonVi.DinhDangTien(nguoiChoi:GetAttribute("Tien") or 0)
				.. (if typeof(b.exp) == "number" then (" · +" .. b.exp .. " EXP") else "") .. " · xem lại ở 💰 Thu nhập"
			task.delay(8, function()
				if don == d then
					anDon()
				end
			end)
		end
	elseif loai == "NgoMoi" then -- 4.4 (#127): ngõ cụt mới được đánh dấu vĩnh viễn
		if typeof(b) == "table" then
			GD.ship.Nhac(string.format("⛔ Đã ghi nhớ: %s là ngõ cụt (%d/%d) · xem trên 🗺 bản đồ", tostring(b.ten), b.so or 0, b.tong or 0))
		end
	elseif loai == "BuNgo" then
		if d and d.id == a and typeof(b) == "table" then
			d.buNgo = b.giay
			d.tgChoPhep = b.tgChoPhep
			GD.moDen = os.clock() + 4 -- mở thẻ đầy đủ 4 giây cho thấy đã cộng giờ
			GD.ship.Nhac("↩️ App dẫn nhầm vào ngõ cụt · đã cộng " .. DonVi.DinhDangThoiGian(b.giay))
		end
	elseif loai == "BuThung" then -- 4.7 (#132): thủng xăm giữa đường → đơn được cộng giờ
		if d and d.id == a and typeof(b) == "table" then
			d.tgChoPhep = b.tgChoPhep
			GD.moDen = os.clock() + 4
			if b.lyDo == "CSGT" then -- 4.10 (#138): bị kiểm tra mà đúng luật → được bù giờ (Client/CSGT đã báo trên biên bản)
				GD.moDen = 0
			else
				(d :: any).buThung = b.giay
				GD.ship.Nhac("💥 Thủng xăm · đơn được cộng " .. DonVi.DinhDangThoiGian(b.giay))
			end
		end
	elseif loai == "HuyHieu" then
		GD.ship.Nhac("🏅 Huy hiệu mới: " .. tostring(b) .. " · thuộc hết ngõ cụt phố cổ!")
	elseif loai == "Loi" then
		if d and (a == "" or d.id == a) then
			d.choServer = 0
			d.tgDung = 0
			GD.giaoCua.Loi()
		end
		GD.ship.Nhac("⚠️ " .. tostring(b))
	-- ===== 3.10 bom hàng (#103): còn ~33 m app tự gọi báo khách, server quyết định =====
	elseif loai == "KhachCho" then -- không bom: khách ra cửa đứng chờ
		if d and d.id == a then
			d.khachRa = true
		end
	elseif loai == "CuocGoi" then -- khách có dấu hiệu bom: hiện cuộc gọi
		if d and d.id == a then
			d.khachRa = false
			GD.cuocGoi.Hien(a, b)
		end
	elseif loai == "DangGoiLai" then
		GD.cuocGoi.DangGoiLai(a, b)
	elseif loai == "CuuDon" then -- gọi lại được: khách ra nhận, giao như thường
		if d and d.id == a then
			d.khachRa = true
		end
		GD.cuocGoi.CuuDuoc(a, b)
	elseif loai == "BiBom" then
		GD.cuocGoi.BiBom(a, b, DonVi.DinhDangTien)
		if d and d.id == a then
			if b.traVe then -- tạp hóa / hàng giá trị: chỉ đường về quán, 3 phút để trả
				d.trangThai, d.traHang, d.khachRa = "toiQuan", true, false
				d.tgBatDau, d.tgChoPhep, d.choServer = os.clock(), b.giay or 180, 0
				nutHuy.Visible = true
				nutHuy.Text = "Thôi, không trả hàng"
				kyHieuDich = "📦"
				GD.daBaoTre = true -- quá 3 phút server tự thu hồi, không cần tự mở thẻ báo trễ
				GD.moRong, GD.moDen = false, os.clock() + 4
				GD.cuaDich = d.quan
				datDiemDen(d.quanRa)
			else
				anDon()
			end
		end
	elseif loai == "DaTraHang" then
		if d and d.id == a then
			GD.giaoCua.Canh(d, "quan", "Ừ, để đấy chị nhận lại. Cảm ơn em nhé!")
			anDon()
		end
		GD.cuocGoi.An()
		GD.ship.Nhac("↩️ Đã trả hàng về quán · +" .. DonVi.DinhDangTien(tonumber(b) or 0))
	elseif loai == "BoTraHang" or loai == "HetTraHang" then
		if d and d.id == a then
			anDon()
		end
		GD.cuocGoi.An()
		GD.ship.Nhac(if loai == "HetTraHang" then "⌛ Hết 3 phút, app đã thu hồi hàng" else "Đã bỏ trả hàng · nhận đơn mới bình thường")
	end
end)

-- máy tính: phím G = bật / tắt Ga giới hạn
ContextActionService:BindAction("LaiThu_GaGioiHan", function(_, trangThai: Enum.UserInputState): Enum.ContextActionResult
	if trangThai == Enum.UserInputState.Begin and dangLai then
		batTatGaGioiHan()
	end
	return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.G)
-- công cụ thử: nhắc ngắn khi bấm phím thử sai lúc (vd đang đi bộ)
local function nhacThu(chu: string)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = "🛠 Đơn thử", Text = chu, Duration = 3 })
	end)
end
-- xin server nổ đơn ngay (chỉ Studio / chủ game; server kiểm tra lại)
local function goiDonThu()
	if not dangLai then
		nhacThu("Lên xe trước (phím L) rồi bấm O")
		return
	end
	if don and don.trangThai ~= "cho" and don.trangThai ~= "xong" then
		nhacThu("Đang chạy đơn: giao xong hoặc Hủy đơn trước")
		return
	end
	if don and don.trangThai == "xong" then
		anDon()
	end
	donYeuCau:FireServer("GoiThu")
end
-- Phím O (Studio / chủ game): nghe thẳng bàn phím vì camera có sẵn của Roblox cũng giành phím O (thu nhỏ).
GD.cam.boQuaPhimO = GD.dev
UserInputService.InputBegan:Connect(function(input: InputObject)
	if input.KeyCode ~= Enum.KeyCode.O or not GD.dev or UserInputService:GetFocusedTextBox() then
		return
	end
	goiDonThu()
end)
-- Phím N: nhận đơn đang nổ (cho máy tính; điện thoại bấm nút "Nhận đơn")
ContextActionService:BindAction("LaiThu_NhanDon", function(_, trangThai: Enum.UserInputState): Enum.ContextActionResult
	if trangThai == Enum.UserInputState.Begin then
		if don and don.trangThai == "cho" then
			nhanDon()
		elseif GD.dev then
			nhacThu("Chưa có đơn đang nổ")
		end
	end
	return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.N)

local nutDonThu = nutMenuCon("NutDonThu", "📦 Đơn thử", 0, Color3.fromRGB(232, 89, 12))
nutDonThu.Activated:Connect(function()
	menu.Visible = false
	goiDonThu()
end)

-- đỗ xe gần cửa, đi bộ vào được: cách cửa dưới ~21 m đường thẳng và không có nhà chắn giữa xe với cửa.
-- Như ngoài đời: nhà ở phố một chiều thì dựng xe đầu phố rồi đi bộ vào, không phải vòng cả khu để đi đúng chiều.
local khoangDiBo: (Vector2, Vector2, Vector2) -> number?
do
	local DI_BO_TOI_DA = 75 -- studs ≈ 21 m
	local thamSoDiBo = RaycastParams.new()
	thamSoDiBo.FilterType = Enum.RaycastFilterType.Exclude
	thamSoDiBo.RespectCanCollide = true
	thamSoDiBo.CollisionGroup = "NguoiChoi" -- #123: bỏ qua người chơi khác (đi xuyên qua nhau)
	khoangDiBo = function(p: Vector2, cua: Vector2, truocCua: Vector2): number?
		local kc = (p - cua).Magnitude
		if kc > DI_BO_TOI_DA then
			return nil
		end
		local loaiTru: { Instance } = {}
		local nv = nguoiChoi.Character
		if nv then table.insert(loaiTru, nv) end
		if moHinhXe then table.insert(loaiTru, moHinhXe) end
		thamSoDiBo.FilterDescendantsInstances = loaiTru
		-- nhìn từ xe tới điểm đứng trước cửa (cách tường 6–8 studs) ở độ cao ngang người
		local tu = Vector3.new(p.X, viTri.Y + 3, p.Y)
		local toi = Vector3.new(truocCua.X, viTri.Y + 3, truocCua.Y)
		if workspace:Raycast(tu, toi - tu, thamSoDiBo) then
			return nil -- nhà / tường chắn: phải đi vòng
		end
		return kc
	end
end

-- mỗi khung: đếm giờ, kiểm tra tới quán / tới nơi giao (dừng xe gần điểm ~0,6 giây) rồi xin server xác nhận
local function capNhatDonThu(dt: number)
	ganCuaDiBo = nil
	local d = don
	if not d then
		return
	end
	local p = Vector2.new(viTri.X, viTri.Z)
	if d.trangThai == "cho" then
		local con = 15 - (os.clock() - d.tgBatDau)
		chuTrangThai.Text = string.format("Còn %d giây để nhận", math.max(0, math.ceil(con)))
		if con <= -2 then
			anDon() -- server đã báo hết giờ (phòng khi mất tin)
		end
		return
	end
	if d.trangThai == "toiQuan" or d.trangThai == "diGiao" then
		local dich = if d.trangThai == "toiQuan" then d.quanRa else d.nhaRa
		local dichDuong = diemDen or dich
		-- tới nơi: còn dưới 30 studs theo tuyến, hoặc đứng gần cửa / cuối tuyến dưới 25 studs,
		-- hoặc đỗ cách cửa dưới ~21 m mà đi bộ thẳng vào được
		local cua = if d.trangThai == "toiQuan" then d.quan else d.nhaKhach
		ganCuaDiBo = khoangDiBo(p, cua, dich)
		local gan = conLaiTuyen < 30 or math.min((p - dich).Magnitude, (p - dichDuong).Magnitude) < 25 or ganCuaDiBo ~= nil
		-- 3.8 (#98): tới nơi không tự lấy / giao nữa — phải xuống xe, đi bộ tới vòng sáng trước cửa (GiaoTanCua)
		nutHanhDong.Visible = gan
		nutHanhDong.Text = "⏏ Xuống xe"
		if gan and bamHanhDong and GD.xuongXe then
			GD.xuongXe()
		end
		bamHanhDong = false
		GD.vietChuDon(d, false, gan, if conLaiTuyen < math.huge then conLaiTuyen else nil)
	end
end

-- chữ trên thẻ đơn (đầy đủ + gọn) khi đang chạy đơn; diBo = đã xuống xe; quang = quãng còn lại (studs) nếu biết
-- Thanh bước (#98): ① Tới quán › ② Lấy hàng › ③ Tới nơi giao › ④ Gọi cửa
GD.vietChuDon = function(d: Don, diBo: boolean, gan: boolean, quang: number?)
	local daChay = os.clock() - d.tgBatDau
	if d.traHang then -- bị bom, mang hàng trả về quán (#103)
		local con = math.max(0, d.tgChoPhep - daChay)
		local ganCuaTra = diBo and quang ~= nil and quang <= 80
		local goiYTra = if not diBo and gan then "\n⏏ Xuống xe, đi bộ tới vòng sáng ở cửa quán"
			elseif ganCuaTra then "\n🚶 Tới vòng sáng trước quán, giữ nút trả hàng"
			elseif diBo then "\n🛵 Lên xe chạy về quán"
			else ""
		chuTrangThai.Text = string.format('↩️ Mang hàng trả về quán\n<font color="%s">⏱ còn %s</font>%s',
			if con < 30 then "#C0392B" else "#107850", DonVi.DinhDangThoiGian(con), goiYTra)
		GD.hienDay, GD.hienGon = GD.moRong or os.clock() < GD.moDen, not (GD.moRong or os.clock() < GD.moDen)
		local chuQuangTra = if quang then DonVi.DinhDangKhoangCach(quang) .. " · " else ""
		GD.chuGon.Text = "↩️ <b>Trả hàng:</b> " .. d.tenQuan .. "\n" .. chuQuangTra .. "còn " .. DonVi.DinhDangThoiGian(con) .. "  ›"
		return
	end
	-- đi bộ mà còn xa cửa (> ~22 m) thì vẫn là bước "tới quán / tới nơi giao": phải quay lại xe
	local ganCua = diBo and quang ~= nil and quang <= 80
	local buoc = if d.trangThai == "toiQuan" then (if ganCua then 2 else 1) else (if ganCua then 4 else 3)
	local phan = {}
	local buoc4 = if d.tangNha then string.format("④ Lên tầng %d gọi cửa", d.tangNha) else "④ Gọi cửa"
	for i, ten in { "① Tới quán", "② Lấy hàng", "③ Tới nơi giao", buoc4 } do
		phan[i] = if i == buoc then '<font color="#E8780A">' .. ten .. "</font>"
			elseif i < buoc then '<font color="#A0A6B0">' .. ten .. "</font>"
			else '<font color="#5A606C">' .. ten .. "</font>"
	end
	local mau = if daChay > d.tgChoPhep then "#C0392B" else "#107850"
	local goiY = if not diBo and gan then "\n⏏ Xuống xe, đi bộ tới vòng sáng ở cửa"
		elseif ganCua and d.trangThai == "diGiao" and d.tangNha then string.format("\n⬆️ Lên cầu thang tới tầng %d, cửa P.%s, giữ nút", d.tangNha, d.phongNha or "")
		elseif ganCua then "\n🚶 Tới vòng sáng trước " .. (if d.trangThai == "toiQuan" then "quán" else "cửa") .. ", giữ nút"
		elseif diBo then "\n🛵 Lên xe chạy tới " .. (if d.trangThai == "toiQuan" then "quán" else "nơi giao")
		else ""
	local chuNgo = (if d.buNgo then "\n↩️ Ngõ cụt · đã cộng " .. DonVi.DinhDangThoiGian(d.buNgo) else "") -- 4.4 (#127)
		.. (if (d :: any).buThung then "\n💥 Thủng xăm · đã cộng " .. DonVi.DinhDangThoiGian((d :: any).buThung) else "") -- 4.7 (#132)
	chuTrangThai.Text = table.concat(phan, " › ") .. string.format('\n<font color="%s">⏱ %s / %s</font>%s%s%s', mau,
		DonVi.DinhDangThoiGian(daChay), DonVi.DinhDangThoiGian(d.tgChoPhep), vachChu(d), chuNgo, goiY)
	-- thẻ thu gọn: 2 dòng (tới đâu · còn bao xa · còn bao lâu); trễ giờ lần đầu thì tự mở thẻ đầy đủ 4 giây
	local conGio = d.tgChoPhep - daChay
	if conGio < 0 and not GD.daBaoTre then
		GD.daBaoTre, GD.moDen = true, os.clock() + 4
	end
	local moDayDu = GD.moRong or os.clock() < GD.moDen
	GD.hienDay, GD.hienGon = moDayDu, not moDayDu
	-- chữ thẻ gọn luôn cập nhật (dải đơn trong app dùng chung, #96)
	local dong1 = if d.trangThai == "toiQuan" then "📦 <b>Lấy:</b> " .. d.tenQuan else "🏠 <b>" .. d.khach .. "</b> · " .. d.diaChi
	local chuQuang = if quang and diBo and quang < 360 then string.format("🚶 %d m · ", math.max(1, math.floor(quang * DonVi.MET_MOI_STUD + 0.5)))
		elseif quang then (if diBo then "🚶 " else "") .. DonVi.DinhDangKhoangCach(quang) .. " · "
		else ""
	local gio = if conGio >= 0 then '<font color="#107850">còn ' .. DonVi.DinhDangThoiGian(conGio) .. "</font>"
		else '<font color="#C0392B">trễ ' .. DonVi.DinhDangThoiGian(-conGio) .. "</font>"
	GD.chuGon.Text = dong1 .. "\n" .. chuQuang .. gio .. vachChu(d) .. "  ›"
end

-- lúc đi bộ (đã xuống xe): vẫn đếm giờ, cập nhật thẻ đơn; nút lấy / giao do GiaoTanCua lo
GD.capNhatDonDiBo = function()
	local d = don
	if not d then
		return
	end
	if d.trangThai == "cho" then
		local con = 15 - (os.clock() - d.tgBatDau)
		chuTrangThai.Text = string.format("Còn %d giây để nhận", math.max(0, math.ceil(con)))
		if con <= -2 then
			anDon()
		end
		return
	end
	nutHanhDong.Visible = false
	if d.trangThai == "toiQuan" or d.trangThai == "diGiao" then
		local kc = GD.giaoCua.kcCua
		GD.vietChuDon(d, true, true, if kc < math.huge then kc else nil)
	end
end

-- ===================== CSGT THỬ: LỖI ĐI NGƯỢC CHIỀU (quyết định #63) =====================
-- Chỉ để thử cảm giác ở bước 1.8, chạy ở máy người chơi. Bản thật (Giai đoạn 4): đội tuần tra do server điều khiển,
-- SERVER phát hiện lỗi và tính tiền phạt (client không tự báo).
-- Ở bản thử: coi như cả 20 điểm chốt (15 trên phố + 5 đầu ngõ) đều đang có CSGT đứng.
type BatXe = { trangThai: string, t: number, pho: string, chot: string, tien: number }
local CS = {
	bat = nil :: BatXe?, -- đang bị CSGT dừng xe (nil = không)
	tgNguoc = 0, -- số giây liên tục đang đi ngược chiều
	phoNguoc = nil :: string?,
	mienDen = 0, -- os.clock() trước mốc này thì không bị kiểm tra
	tgLai = 0, -- (chẩn đoán kẹt lái) số giây đang lái liên tục về 1 bên
	tgIn = 0,
}
local capNhatCSGT: (number, Vector3) -> ()
local huyCSGT: () -> ()
do
	local TAM_NHIN = 110 -- ≈ 30 m: CSGT nhìn thấy trong bán kính này, bị nhà che thì không thấy (D4.4)
	local MIEN_KIEM_TRA = 180 -- miễn kiểm tra 3 phút sau mỗi lần bị kiểm tra (D4.5)
	local TI_LE_PHAT_NGUOC = 0.03 -- đi ngược chiều: 3% giá mua xe (#63)
	local dsChot: { { p: Vector2, ten: string } } = {}
	for _, c in CSGTKhu1.chot do
		table.insert(dsChot, { p = Vector2.new(c[3], c[4]), ten = c[9] })
	end
	for _, c in CSGTKhu1.chotNgo do
		table.insert(dsChot, { p = Vector2.new(c[3], c[4]), ten = c[8] })
	end
	local tgHetNguoc = 0 -- số giây đã thôi đi ngược (quá 0,5 giây thì xóa)
	local tgKiem = 0

	-- xe đang đi NGƯỢC CHIỀU trên phố một chiều? Trả về tên phố (nil = không ngược)
	local function phoDangNguoc(p: Vector3, huongDi: Vector3): string?
		local tot, kc = doanGanNhat(p)
		if not tot or tot.mc == 0 or kc > 22 * 22 then
			return nil -- hai chiều, hoặc đang ở xa lòng đường (vỉa hè, sân)
		end
		local ax, az = tot.x2 - tot.x1, tot.z2 - tot.z1
		local L = math.sqrt(ax * ax + az * az)
		if L < 0.5 then
			return nil
		end
		local tich = (huongDi.X * ax + huongDi.Z * az) / L * tot.mc
		if tich < -0.6 then -- đi gần như ngược hẳn chiều cho phép (ngã tư cắt ngang thì không tính)
			return if tot.ten ~= "" then tot.ten else "đường không tên"
		end
		return nil
	end

	-- biên bản: thẻ giữa màn hình
	local theCSGT = Instance.new("Frame")
	theCSGT.Name = "BienBanCSGT"
	theCSGT.AnchorPoint = Vector2.new(0.5, 0.5)
	theCSGT.Position = UDim2.fromScale(0.5, 0.45)
	theCSGT.Size = UDim2.fromOffset(310, 0)
	theCSGT.AutomaticSize = Enum.AutomaticSize.Y
	theCSGT.BackgroundColor3 = Color3.fromRGB(250, 250, 248)
	theCSGT.Visible = false
	theCSGT.ZIndex = 20
	theCSGT.Parent = gui
	bo(theCSGT, 14)
	do
		local ds = Instance.new("UIListLayout")
		ds.Padding = UDim.new(0, 6)
		ds.SortOrder = Enum.SortOrder.LayoutOrder
		ds.Parent = theCSGT
		local p = Instance.new("UIPadding")
		p.PaddingLeft, p.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
		p.PaddingTop, p.PaddingBottom = UDim.new(0, 10), UDim.new(0, 12)
		p.Parent = theCSGT
		-- dải màu xanh – đỏ trên đầu thẻ (như đèn xoay), không dùng phù hiệu thật
		local dai = Instance.new("Frame")
		dai.Name = "DaiMau"
		dai.LayoutOrder = 0
		dai.Size = UDim2.new(1, 0, 0, 4)
		dai.BorderSizePixel = 0
		dai.BackgroundColor3 = Color3.new(1, 1, 1)
		dai.Parent = theCSGT
		local mau = Instance.new("UIGradient")
		mau.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 90, 220)),
			ColorSequenceKeypoint.new(0.49, Color3.fromRGB(30, 90, 220)),
			ColorSequenceKeypoint.new(0.51, Color3.fromRGB(220, 40, 40)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 40, 40)),
		})
		mau.Parent = dai
	end
	local function dongCSGT(ten: string, thuTu: number, co: number, dam: boolean?, mau: Color3?): TextLabel
		local t = taoChu(ten, theCSGT, UDim2.new(1, 0, 0, 0), co, dam)
		t.LayoutOrder = thuTu
		t.AutomaticSize = Enum.AutomaticSize.Y
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextColor3 = mau or Color3.fromRGB(30, 32, 38)
		t.RichText = true
		return t
	end
	local csTieuDe = dongCSGT("TieuDe", 1, 16, true)
	local csNoiDung = dongCSGT("NoiDung", 2, 14, false, Color3.fromRGB(55, 60, 70))
	local csNut = taoNut("NopPhat", "Nộp phạt", UDim2.new(), UDim2.new(1, 0, 0, 42), Color3.fromRGB(40, 150, 70), theCSGT)
	csNut.LayoutOrder = 3
	csNut.BackgroundTransparency = 0
	csNut.Visible = false

	-- tia nhìn từ chỗ CSGT đứng tới xe: bị nhà / vật chắn thì không thấy
	local thamSoNhin = RaycastParams.new()
	thamSoNhin.FilterType = Enum.RaycastFilterType.Exclude
	thamSoNhin.RespectCanCollide = true
	local function nhinThay(c: Vector2): boolean
		local loaiTru: { Instance } = {}
		local nv = nguoiChoi.Character
		if nv then
			table.insert(loaiTru, nv)
		end
		if moHinhXe then
			table.insert(loaiTru, moHinhXe)
		end
		local khu = workspace:FindFirstChild("Khu1")
		local nhap = khu and khu:FindFirstChild("CSGT_Nhap")
		if nhap then
			table.insert(loaiTru, nhap) -- cọc tiêu, biển của chính chốt
		end
		thamSoNhin.FilterDescendantsInstances = loaiTru
		local goc = Vector3.new(c.X, viTri.Y + 5, c.Y)
		local toi = viTri + Vector3.new(0, 4, 0)
		return workspace:Raycast(goc, toi - goc, thamSoNhin) == nil
	end

	huyCSGT = function()
		CS.bat = nil
		theCSGT.Visible = false
		csNut.Visible = false
		CS.tgNguoc, tgHetNguoc, CS.phoNguoc = 0, 0, nil
	end

	local function batXe(pho: string, tenChot: string)
		local tien = lamTron100(XeHT.gia * TI_LE_PHAT_NGUOC)
		CS.bat = { trangThai = "tuyt", t = os.clock(), pho = pho, chot = tenChot, tien = tien }
		CS.tgNguoc, tgHetNguoc, CS.phoNguoc = 0, 0, nil
		menu.Visible = false
		batTatBanDoLon(false)
		theCSGT.Visible = true
		csNut.Visible = false
		csTieuDe.Text = "🚨 Tuýt! CSGT ra hiệu dừng xe"
		csNoiDung.Text = "Xe đang giảm tốc, tấp vào lề…"
		print(string.format("[CSGT] Bị dừng xe: đi ngược chiều phố %s · chốt %s · %d km/h", pho, tenChot,
			math.floor(DonVi.StudsGiaySangKmh(math.abs(vanToc)) + 0.5)))
	end

	local function nopPhat()
		local b = CS.bat
		if not b or b.trangThai ~= "kiemTra" or not csNut.Visible then
			return
		end
		print(string.format("[CSGT] Nộp phạt %s (đi ngược chiều phố %s). Miễn kiểm tra 3 phút.", DonVi.DinhDangTien(b.tien), b.pho))
		huyCSGT()
		CS.mienDen = os.clock() + MIEN_KIEM_TRA
	end
	csNut.Activated:Connect(nopPhat)
	-- máy tính: phím Enter = nộp phạt
	ContextActionService:BindAction("LaiThu_NopPhat", function(_, trangThai: Enum.UserInputState): Enum.ContextActionResult
		if trangThai == Enum.UserInputState.Begin and CS.bat then
			nopPhat()
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.Return)

	-- mỗi khung: phát hiện đi ngược chiều, CSGT có nhìn thấy không, chạy màn kiểm tra ~5 giây
	capNhatCSGT = function(dt: number, truoc: Vector3)
		local b = CS.bat
		if b then
			local t = os.clock() - b.t
			if b.trangThai == "tuyt" then
				if math.abs(vanToc) < 0.3 and t > 0.8 then
					b.trangThai, b.t = "kiemTra", os.clock()
					csTieuDe.Text = "🚓 Trạm kiểm soát · " .. b.chot
				end
			elseif b.trangThai == "kiemTra" then
				local dong = { "CSGT kiểm tra:" }
				if t > 0.8 then table.insert(dong, '<font color="#107850">✓ Mũ bảo hiểm</font>') end
				if t > 1.6 then table.insert(dong, '<font color="#107850">✓ Bằng lái</font>') end
				if t > 2.4 then table.insert(dong, '<font color="#107850">✓ Giấy tờ xe</font>') end
				if t > 3.4 then
					table.insert(dong, string.format('\n<font color="#C0392B"><b>× Lỗi: Đi ngược chiều</b></font>\nPhố %s là đường một chiều.', b.pho))
				end
				if t > 4.4 then
					local cap = XeHT
					table.insert(dong, string.format("Mức phạt: 3%% giá xe (%s %s) = <b>%s</b>",
						cap.ten:match("–%s*(.+)$") or cap.ten, DonVi.DinhDangTien(cap.gia), DonVi.DinhDangTien(b.tien)))
					table.insert(dong, '<font size="12" color="#8A8F99">(Bản thử: chỉ để xem, không trừ tiền)</font>')
					if not csNut.Visible then
						csNut.Text = "Nộp phạt " .. DonVi.DinhDangTien(b.tien)
						csNut.Visible = true
					end
				end
				csNoiDung.Text = table.concat(dong, "\n")
			end
			return
		end
		-- kiểm tra 10 lần mỗi giây cho nhẹ
		tgKiem += dt
		if tgKiem < 0.1 then
			return
		end
		local buoc = tgKiem
		tgKiem = 0
		local pho = if vanToc > 2 then phoDangNguoc(viTri, truoc) else nil -- lùi chậm / đứng yên thì không tính
		if pho then
			CS.tgNguoc += buoc
			tgHetNguoc = 0
			CS.phoNguoc = pho
		else
			tgHetNguoc += buoc
			if tgHetNguoc > 0.5 then
				CS.tgNguoc, CS.phoNguoc = 0, nil
			end
		end
		-- CSGT nhìn thấy xe đi ngược chiều ≥ 1 giây (xe đạp không bị kiểm tra lỗi này, D4.4)
		-- 4.10 (#138): TẮT bản thử này (coi 20 điểm chốt luôn có CSGT). Bản thật do server (CSGTService) quyết định;
		-- lỗi ngược chiều làm ở 4.10 phần 2. Vẫn giữ phần đo "⛔ Ngược chiều" ở trên cho dòng tên phố.
		if false and CS.phoNguoc and CS.tgNguoc >= 1 and capChon ~= 1 and os.clock() >= CS.mienDen then
			local p = Vector2.new(viTri.X, viTri.Z)
			for _, c in dsChot do
				if (c.p - p).Magnitude < TAM_NHIN and nhinThay(c.p) then
					batXe(CS.phoNguoc :: string, c.ten)
					break
				end
			end
		end
	end
end

-- NÚT CÒI + XUỐNG XE (#82): góc phải dưới, nhỏ 44 px, mờ 50% để không che đường.
-- Xuống xe phải GIỮ 0,5 giây (tránh chạm nhầm khi đang vuốt nhìn quanh). Máy tính: H còi, F xuống xe; tay cầm: Y / B.
do
	local function nutTron(ten: string, chu: string, lechX: number, mau: Color3): TextButton
		local b = taoNut(ten, chu, UDim2.new(1, lechX, 1, -12), UDim2.fromOffset(44, 44), mau, gui, Vector2.new(1, 1))
		b.BackgroundTransparency = 0.5
		b.TextSize = 20
		b.AutoButtonColor = false
		b.Visible = false
		bo(b, 22)
		return b
	end
	GD.nutCoi = nutTron("NutCoi", "📢", -12, TOI)
	GD.nutXuongNhanh = nutTron("NutXuongNhanh", "⏏", -64, Color3.fromRGB(190, 55, 45))
	-- vòng tiến trình khi giữ nút xuống xe
	local day = Instance.new("Frame")
	day.Name = "DangGiu"
	day.AnchorPoint = Vector2.new(0, 1)
	day.Position = UDim2.fromScale(0, 1)
	day.Size = UDim2.fromScale(1, 0)
	day.BackgroundColor3 = Color3.new(1, 1, 1)
	day.BackgroundTransparency = 0.55
	day.ZIndex = 0
	day.Parent = GD.nutXuongNhanh
	bo(day, 22)
	GD.lanCoiCuoi = 0
	function GD.coi()
		if os.clock() - GD.lanCoiCuoi < 0.35 then -- bấm 2 lần liền = "bíp bíp"; vẫn chặn bấm dồn
			return
		end
		GD.lanCoiCuoi = os.clock()
		GD.remoteXe:FireServer("Coi")
	end
	GD.nutCoi.Activated:Connect(function()
		GD.coi()
	end)
	local giuTu: number? = nil
	GD.nutXuongNhanh.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local batDau = os.clock()
		giuTu = batDau
		task.spawn(function()
			while giuTu == batDau do
				local t = (os.clock() - batDau) / 0.5
				day.Size = UDim2.fromScale(1, math.min(t, 1))
				if t >= 1 then
					giuTu = nil
					day.Size = UDim2.fromScale(1, 0)
					if GD.xuongXe then GD.xuongXe() end
					return
				end
				task.wait()
			end
			day.Size = UDim2.fromScale(1, 0)
		end)
	end)
	GD.nutXuongNhanh.InputEnded:Connect(function()
		giuTu = nil
	end)
end

local function hienDieuKhien(hien: boolean)
	nutLai.Visible = not hien
	GD.nutCoi.Visible, GD.nutXuongNhanh.Visible = hien, hien
	nutMenu.Visible, oTenPho.Visible, dongHoKhung.Visible = hien and GD.dev, hien, hien
	-- bản đồ nhỏ hiện cả khi đi bộ (đi bộ vào cửa giao hàng, đi tìm xe) (#87)
	banDoNho.Visible, nhanBanDo.Visible = true, true
	banDoNho.BackgroundTransparency = if hien then 0.12 else 0.3
	-- xuống xe: chỉ bỏ đơn đang nổ chưa nhận (server cũng rút); đơn đang chạy giữ nguyên để đi bộ vào cửa (#98)
	if not hien and don and don.trangThai == "cho" then
		anDon()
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
	NK.ghi(string.format("phím %s %s (%s)", ten:sub(8), trangThai.Name, input.KeyCode.Name))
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
		ContextActionService:BindAction("LaiThu_Coi", function(_, tt: Enum.UserInputState): Enum.ContextActionResult
			if tt == Enum.UserInputState.Begin then GD.coi() end
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.H, Enum.KeyCode.ButtonY)
		ContextActionService:BindAction("LaiThu_XuongXe", function(_, tt: Enum.UserInputState): Enum.ContextActionResult
			if tt == Enum.UserInputState.Begin and GD.xuongXe then GD.xuongXe() end
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.F, Enum.KeyCode.ButtonB)
		ContextActionService:BindAction("LaiThu_GocNhin", function(_, tt: Enum.UserInputState): Enum.ContextActionResult
			if tt == Enum.UserInputState.Begin then GD.doiGocNhin() end
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.V)
	else
		for _, t in { "LaiThu_Ga", "LaiThu_Phanh", "LaiThu_Trai", "LaiThu_Phai", "LaiThu_CanLai", "LaiThu_Coi", "LaiThu_XuongXe", "LaiThu_GocNhin" } do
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

-- ===================== MÔ HÌNH XE (server dựng, gắn vào nhân vật – #82) =====================
-- Client gửi "LenXe"; server lấy xe trong hồ sơ, dựng khung xe có biển số, hàn vào HumanoidRootPart.
-- Xe nằm trong Model nhân vật nên các tia dò (đã loại trừ nhân vật) tự bỏ qua xe.
local function taoXe(hrp: BasePart)
	local nv = hrp.Parent
	moHinhXe = nv and nv:FindFirstChild("XeCuaToi") :: Model?
	GD.remoteXe:FireServer("LenXe")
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
		XeHT.ten:match("^[^–]+") or "", DonVi.DinhDangKhoangCach(doQuangDuong), DonVi.DinhDangThoiGian(doThoiGian),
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
thamSoVa.CollisionGroup = "NguoiChoi" -- #123: xe không bị người chơi khác / xe của họ chặn (xuyên qua nhau; va chạm mềm làm ở 4.2)

local function timMatDat(x: number, yCu: number, z: number): number?
	local kq = workspace:Raycast(Vector3.new(x, yCu + 4, z), Vector3.new(0, -14, 0), thamSoVa)
	return if kq then kq.Position.Y else nil
end

local thamSoCam = RaycastParams.new()
thamSoCam.FilterType = Enum.RaycastFilterType.Exclude
thamSoCam.RespectCanCollide = true

local function capNhatCamera(dt: number, hrp: BasePart, vMax: number)
	-- góc phố / ngõ / Gần / Xa, làm mờ vật che, phóng to thu nhỏ: xem Client/CameraXe (#83)
	GD.cam.CapNhat(dt, viTri, huong, math.abs(vanToc) / vMax, GD.loaiDuong >= 4)
	camYaw = GD.cam.yaw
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
		GD.cam.Vuot(input.Delta.X)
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
	local cap = XeHT
	local vMax = DonVi.KmhSangStudsGiay(cap.maxKmh)

	-- chạm đã kết thúc mà không nhận được TouchEnded thì nhả cần lái
	if chamCan and (chamCan.UserInputState == Enum.UserInputState.End or chamCan.UserInputState == Enum.UserInputState.Cancel) then
		thaCan()
	end
	-- 1) ga / phanh / lùi (bàn phím = 100%; cần lái ảo: đẩy càng xa càng mạnh)
	local ga = if nhanGa then 1 else mucGa
	local phanh = if nhanPhanh then 1 else mucPhanh
	local csgtDung = nguoiChoi:GetAttribute("CSGTDung") == true -- 4.10 (#138): server ra hiệu dừng xe
	-- 4.10 (anh chốt 11/12): bị tuýt thì xe tự tấp sát lề tới chỗ server chỉ ("CSGTTapLe"), dừng hẳn rồi tự xuống xe
	local tapLeToi: Vector3? = nil -- vector ngang từ xe tới chỗ tấp lề
	local tapLeTruoc = false -- chỗ tấp lề còn ở phía trước (chưa tới)
	local tapLe = if csgtDung then nguoiChoi:GetAttribute("CSGTTapLe") else nil
	if typeof(tapLe) == "Vector3" then
		local toi = Vector3.new(tapLe.X - viTri.X, 0, tapLe.Z - viTri.Z)
		tapLeToi = toi
		tapLeTruoc = toi.Magnitude > 1.5 and CFrame.Angles(0, huong, 0).LookVector:Dot(toi.Unit) > 0.2
		CS.tgTapLe = (CS.tgTapLe or 0) + dt
	else
		CS.tgTapLe = 0
		CS.daXuongCSGT = false
	end
	if tapLeToi then
		tgGiuPhanh, tgGiuPhanhKhiDung = 0, 0
		-- chạy chậm dần về chỗ tấp lề (tối đa ~12 km/h), tới nơi hoặc đã quá thì dừng
		local vMuon = if tapLeTruoc then math.clamp(tapLeToi.Magnitude * 0.8, 3, 12) else 0
		if vanToc > vMuon then
			vanToc = math.max(vMuon, vanToc - cap.phanh * 1.1 * dt)
		else
			vanToc = math.min(vMuon, vanToc + 10 * dt)
		end
		-- tới nơi (hoặc đã quá) và đứng yên, hoặc kẹt vật cản quá 8 giây thì xuống xe luôn
		if not CS.daXuongCSGT and ((math.abs(vanToc) < 0.3 and not tapLeTruoc) or CS.tgTapLe > 8) then
			CS.daXuongCSGT = true
			vanToc = 0
			GD.xuongBenPhai = true -- bước xuống bên phải (phía vỉa hè), không bước ra lòng đường
			task.defer(function()
				if GD.xuongXe then
					GD.xuongXe()
				end
			end)
		end
	elseif CS.bat or csgtDung or GD.xang.khoa or (nguoiChoi:GetAttribute("SuaXeDen") or 0) > workspace:GetServerTimeNow() then -- 4.7: thợ đang vá / sửa
		-- CSGT ra hiệu dừng / đang đổ xăng, đang sạc (#85): xe tự giảm tốc rồi đứng yên, không bỏ chạy được (D4.4)
		-- CSGT tuýt: phanh dứt khoát hơn để xe dừng gần chốt
		tgGiuPhanh, tgGiuPhanhKhiDung = 0, 0
		vanToc = if vanToc > 0 then math.max(0, vanToc - cap.phanh * (if csgtDung then 1.1 else 0.6) * dt) else 0
	elseif ga > 0 then
		tgGiuPhanh, tgGiuPhanhKhiDung = 0, 0
		if vanToc < 0 then
			vanToc = math.min(0, vanToc + cap.phanh * dt)
		else
			-- Ga giới hạn (#78): trần tốc độ = giới hạn của phố; đang nhanh hơn (vừa vào phố chậm hơn) thì giảm mượt như thả ga
			local tran = math.min(vMax, DonVi.KmhSangStudsGiay(math.min(GD.xang.TranKmh(), 999))) -- hết xăng: dắt / được đẩy (#85)
			if GD.gaGioiHan and gioiHan then
				tran = math.min(tran, DonVi.KmhSangStudsGiay(gioiHan))
			end
			-- 4.2 (#125): đoạn đông / tắc (Client/GiaoThong tính theo mức tắc × hệ số lách của xe)
			if GD.tranTac then
				tran = math.min(tran, GD.tranTac)
			end
			-- 4.5 (#128): mệt (năng lượng < 15: 85% · còn 0: 70% tốc độ tối đa của xe)
			if GD.heSoMet and GD.heSoMet < 1 then
				tran = math.min(tran, vMax * GD.heSoMet)
			end
			-- va chạm mềm: sát xe / người phía trước thì tự phanh hẳn (không chỉ thả ga)
			local heSoGiam = THA_GA.heSo
			if GD.tranVaCham and GD.tranVaCham < tran then
				tran = GD.tranVaCham
				heSoGiam = 1
			end
			if vanToc > tran then
				vanToc = math.max(tran, vanToc - cap.phanh * heSoGiam * dt)
			else
				-- tăng tốc "bốc đầu, êm dần" (#79): mạnh lúc mới nhấn ga, giảm dần khi gần tốc độ tối đa
				-- (Lì Đòn 0 → 30 km/h ~2,2 giây; trước ~5 giây). tgBoc giữ thứ bậc giữa các xe.
				-- 4.5 (#128): nước tăng lực Sấm Sét 30 giây tăng tốc ×1,5 (không vượt trần: Ga giới hạn / tối đa của xe)
				vanToc = math.min(tran, vanToc + (vMax / cap.tgBoc) * (1.8 - 1.3 * vanToc / vMax) * ga * dt * (GD.heSoBoc or 1))
			end
		end
	elseif phanh > 0 then
		tgGiuPhanh += dt
		if vanToc > 0.3 then
			-- chạm phanh là phanh nhẹ, giữ lâu thì mạnh dần (#43)
			-- phanh luôn mạnh hơn thả ga: giảm tốc thả ga + phần phanh thêm (#76)
			local manh = math.clamp(0.35 + tgGiuPhanh / 0.8 * 0.65, 0.35, 1) * math.max(phanh, 0.4)
			vanToc = math.max(0, vanToc - (cap.phanh * THA_GA.heSo + cap.phanh * manh) * dt)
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
		-- thả ga: giảm tốc mạnh; chậm dưới ~10 km/h thì dừng gần như ngay (như đi bộ thả nút)
		local giam = if math.abs(vanToc) < THA_GA.nguong then THA_GA.giamNhanh else cap.phanh * THA_GA.heSo
		if vanToc > 0 then
			vanToc = math.max(0, vanToc - giam * dt)
		elseif vanToc < 0 then
			vanToc = math.min(0, vanToc + THA_GA.giamNhanh * dt)
		end
	end

	-- 2) lái: đánh lái mượt, chạy càng nhanh càng khó bẻ lái gắt
	laiMucTieu = if laiCanAo ~= 0 then laiCanAo elseif laiCan ~= 0 then laiCan else ((if laiPhai then 1 else 0) - (if laiTrai then 1 else 0))
	if tapLeToi then
		-- tự đánh lái về chỗ tấp lề (dương = rẽ phải)
		if tapLeTruoc then
			local f = CFrame.Angles(0, huong, 0).LookVector
			local d = tapLeToi.Unit
			laiMucTieu = math.clamp(-math.atan2(f:Cross(d).Y, f:Dot(d)) * 3, -1, 1)
		else
			laiMucTieu = 0
		end
	elseif CS.bat or csgtDung or GD.xang.khoa or (nguoiChoi:GetAttribute("SuaXeDen") or 0) > workspace:GetServerTimeNow() then -- 4.7: thợ đang vá / sửa
		laiMucTieu = 0
	end
	-- chẩn đoán "kẹt lái": lái về 1 bên liên tục quá 2 giây thì ghi ra Output nguồn đang lái (để tìm lỗi)
	if math.abs(laiMucTieu) > 0.05 then
		CS.tgLai += dt
		if CS.tgLai > 2 and os.clock() - CS.tgIn > 3 then
			CS.tgIn = os.clock()
			print(string.format("[LaiXe] Lái về %s liên tục %.1f giây | cần lái ảo %.2f (chạm: %s) | tay cầm %.2f | phím trái %s, phải %s | ga %.2f",
				if laiMucTieu > 0 then "PHẢI" else "TRÁI", CS.tgLai, laiCanAo,
				if chamCan then chamCan.UserInputState.Name .. string.format(" @%.0f,%.0f", chamCan.Position.X, chamCan.Position.Y) else "không",
				laiCan, tostring(laiTrai), tostring(laiPhai), if nhanGa then 1 else mucGa))
		end
	else
		CS.tgLai = 0
	end
	-- nhật ký: mỗi 0,5 giây chụp trạng thái tay lái khi có bấm gì
	NK.tgChup += dt
	if NK.tgChup > 0.5 then
		NK.tgChup = 0
		if laiMucTieu ~= 0 or laiTrai or laiPhai or nhanGa or nhanPhanh or chamCan then
			NK.ghi(string.format("TT: lái muốn %.2f đang %.2f | cần %.2f ga %.2f | phím T%s P%s G%s | %.0f km/h", laiMucTieu, laiHienTai, laiCanAo, mucGa,
				laiTrai and 1 or 0, laiPhai and 1 or 0, nhanGa and 1 or 0, DonVi.StudsGiaySangKmh(math.abs(vanToc))))
		end
	end
	local buoc = 7 * dt -- đánh lái tới hết cỡ trong ~0,15 giây
	laiHienTai += math.clamp(laiMucTieu - laiHienTai, -buoc, buoc)
	local tocDoGoc: number
	if math.abs(vanToc) < 1 then
		tocDoGoc = laiHienTai * math.rad(70) -- đứng yên: vẫn xoay đầu xe tại chỗ (như dắt xe quay đầu)
	else
		tocDoGoc = laiHienTai * math.rad(150) / (1 + math.abs(vanToc) / 35) * math.clamp(math.abs(vanToc) / 4, 0.3, 1) -- 30 km/h ≈ 80°/giây: vào cua ngã tư gọn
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
		local kcVa: number? = if va then va.Distance else nil
		-- 4.7 (#133): khối ô tô / buýt NPC cũng chắn như vật cố định (xe máy NPC + người chơi khác vẫn đi xuyên)
		local kcOto, otoVa = nil, nil
		if GD.otoChan then
			kcOto, otoVa = GD.otoChan(tam.Position, chieu, math.abs(buocDi) + 1.6, 0.8)
			if kcOto and (not kcVa or kcOto < kcVa) then
				kcVa = kcOto
			else
				otoVa = nil
			end
		end
		if kcVa then
			viTriMoi = viTri + chieu * math.max(0, kcVa - 1.6)
			-- 4.7 (#132, #133): đâm mạnh (> 25 km/h) thì báo server trừ 0,5% độ bền (server tự kiểm tra lại, tối đa 1 lần / 3 giây)
			if math.abs(vanToc) >= DonVi.KmhSangStudsGiay(25) and os.clock() - (GD.lanDamBao or 0) > 3 then
				GD.lanDamBao = os.clock()
				GD.remoteXe:FireServer("DamManh")
				if otoVa and GD.coiOto then
					GD.coiOto(otoVa) -- ô tô NPC bấm còi
				end
			end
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
		tenPho, gioiHan, GD.loaiDuong = phoGanNhat(viTri)
	end
	local kmh = DonVi.StudsGiaySangKmh(math.abs(vanToc))
	soTocDo.Text = tostring(math.floor(kmh + 0.5))
	-- số km/h đổi màu: vượt giới hạn là cam, vượt quá 10 km/h là đỏ (#43)
	soTocDo.TextColor3 = if gioiHan and kmh > gioiHan + 10 then Color3.fromRGB(255, 70, 60)
		elseif gioiHan and kmh > gioiHan + 0.5 then Color3.fromRGB(255, 165, 0)
		else Color3.new(1, 1, 1)
	-- biển giới hạn chỉ hiện khi vừa vào phố có giới hạn khác (5 giây) hoặc đang chạy quá tốc độ (#74)
	if gioiHan ~= GD.gioiHanCu then
		GD.gioiHanCu, GD.tgDoiGioiHan = gioiHan, os.clock()
	end
	local hienBien = gioiHan ~= nil and (os.clock() - GD.tgDoiGioiHan < 5 or kmh > gioiHan + 0.5)
	bienGioiHan.Visible = hienBien
	bienGioiHan.Text = if gioiHan then tostring(gioiHan) else ""
	dongHoKhung.Size = UDim2.fromOffset(if hienBien then 170 else 124, 60)
	chuKhoa.Visible = GD.gaGioiHan and gioiHan ~= nil
	chuKhoa.Text = if gioiHan then "🔒" .. gioiHan else ""
	-- tiếng "tít" 1 lần mỗi khi vừa vượt giới hạn (chỉ khi tắt Ga giới hạn); chậm lại dưới giới hạn thì sẵn sàng kêu lần sau
	if gioiHan and not GD.gaGioiHan and kmh > gioiHan + 0.5 then
		if not GD.daVuot then
			GD.daVuot = true
			if nguoiChoi:GetAttribute("CaiDat_TiengVuot") ~= false then
				tiengVuot:Play()
			end
		end
	elseif not gioiHan or kmh <= gioiHan - 2 then
		GD.daVuot = false
	end
	chuTenPho.Text = if os.clock() < GD.thongBaoDen then GD.thongBao
		elseif CS.phoNguoc and CS.tgNguoc > 0.3 then tenPho .. '  <font color="#FF6B5E"><b>⛔ Ngược chiều</b></font>'
		else tenPho
	if vanToc < -0.1 then
		chuKmh.Text = "LÙI"
		soTocDo.TextColor3 = Color3.fromRGB(140, 200, 255)
	else
		chuKmh.Text = "km/h"
	end
	capNhatBanDoNho(dt, viTri.X, viTri.Z, camYaw)
	capNhatBanDoLon(viTri.X, viTri.Z, huong)
	capNhatChiDuong(dt, camYaw, vMax)
	capNhatDonThu(dt)
	GD.xang.CapNhat(dt)
	capNhatCSGT(dt, truoc)
	-- đang đo: chấm đỏ nhỏ cạnh Menu chỉ hiện thời gian; số liệu đầy đủ trong Menu
	if dangDo then
		chuDo.Text = "● " .. DonVi.DinhDangThoiGian(doThoiGian)
	end
	if menu.Visible then
		local okRam, ram = pcall(function()
			return Stats:GetTotalMemoryUsageMb()
		end)
		local dongDo = if dangDo then string.format("\n\n⏱ Đang đo: %s · %s · TB %s", DonVi.DinhDangThoiGian(doThoiGian),
			DonVi.DinhDangKhoangCach(doQuangDuong), dinhDangKmh(if doThoiGian > 0 then doQuangDuong / doThoiGian else 0)) else ""
		chuMenu.Text = string.format("%s\nFPS %d · RAM %s%s%s", XeHT.ten, math.floor(fps + 0.5),
			if okRam then (math.floor(ram) .. " MB") else "?", dongDo, if #lichSu > 0 then ("\n\nKết quả đo:\n" .. table.concat(lichSu, "\n")) else "")
	end
end

-- ===================== BẬT / TẮT LÁI THỬ =====================
GD.cam.boQuaChum = function(): boolean
	return chamCan ~= nil -- 1 ngón đang giữ cần lái + 1 ngón vuốt nhìn quanh thì không phải chụm để phóng to
end
local function dungLai()
	if not dangLai then
		return
	end
	dangLai = false
	-- 4.10: bị CSGT cho tấp lề thì bước xuống bên phải (phía vỉa hè)
	local benPhai = GD.xuongBenPhai == true
	GD.xuongBenPhai = nil
	ketThucDo()
	huyCSGT()
	RunService:UnbindFromRenderStep("LaiThuXe")
	for _, c in ketNoiLai do
		c:Disconnect()
	end
	table.clear(ketNoiLai)
	ganPhim(false)
	-- server dựng xe đứng lại trên chân chống đúng chỗ này (gửi kèm chỗ đỗ; server kiểm tra gần người mới dùng) (#86)
	GD.remoteXe:FireServer("XuongXe", CFrame.new(viTri) * CFrame.Angles(0, huong, 0))
	moHinhXe = nil
	local nv = nguoiChoi.Character
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	local hrpXuong = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hum then
		hum.Sit = false
		hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		if hrpXuong and hum.Health > 0 then
			-- bước xuống bên trái xe như ngoài đời (không đứng chồng lên xe). Phải CHỜ server tháo xe khỏi người
			-- (xe rời khỏi nhân vật) rồi mới bước: bước sớm thì máy mình kéo cả xe theo, xe và chân chống lệch nhau.
			task.spawn(function()
				local batDau = os.clock()
				while nv and nv:FindFirstChild("XeCuaToi") and os.clock() - batDau < 1.5 do
					task.wait()
				end
				if not dangLai and hrpXuong.Parent and hum.Health > 0 then
					hrpXuong.CFrame = hrpXuong.CFrame * CFrame.new(if benPhai then 3.5 else -3.5, 0, 0)
				end
			end)
		end
	end
	GD.xang.KetThuc()
	GD.cam.KetThuc(nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?)
	dieuKhienMacDinh(true)
	hienDieuKhien(false)
end

local function batDauLai(laThu: boolean?)
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	if not (nv and hrp and hum) or hum.Health <= 0 then
		return
	end
	-- xe đang đỗ ngoài đường: chỉ lên được khi đứng cạnh đúng xe của mình; ngồi đúng chỗ, đúng hướng xe đỗ (#86)
	-- (lái thử ở cửa hàng xe, #113: lên xe lái thử ngay chỗ đang đứng, xe mình vẫn đỗ nguyên)
	if not laThu and not GD.xeDo.LenDuoc() then
		return
	end
	local xeDoCF = if laThu then nil else GD.xeDo.ViTri()
	if xeDoCF then
		local caoNgoi = hum.HipHeight + hrp.Size.Y / 2
		local nhin = xeDoCF.LookVector
		hrp.CFrame = CFrame.new(xeDoCF.Position + Vector3.new(0, caoNgoi, 0)) * CFrame.Angles(0, math.atan2(-nhin.X, -nhin.Z), 0)
	end
	dangLai = true
	GD.capNhatXe()
	-- Ga giới hạn theo lựa chọn đã lưu trong hồ sơ (server ghi vào Attribute "CaiDat_GaGioiHan")
	local gaDaLuu = nguoiChoi:GetAttribute("CaiDat_GaGioiHan")
	if typeof(gaDaLuu) == "boolean" then
		GD.gaGioiHan = gaDaLuu
	end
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
	camYaw = huong
	local gocDaLuu = nguoiChoi:GetAttribute("CaiDat_GocNhin")
	if typeof(gocDaLuu) == "string" then
		GD.cam.muc = gocDaLuu
	end
	GD.cam.tuDoiNgo = nguoiChoi:GetAttribute("CaiDat_TuDoiGocNgo") ~= false
	GD.cam.BatDau(huong, { nv })
	GD.xang.BatDau()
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
	table.insert(ketNoiLai, nv.ChildAdded:Connect(function(con: Instance)
		if con.Name == "XeCuaToi" and con:IsA("Model") then
			moHinhXe = con
		end
	end))
	table.insert(ketNoiLai, hum:GetPropertyChangedSignal("Sit"):Connect(function()
		if dangLai and not hum.Sit then
			hum.Sit = true -- giữ tư thế ngồi trên xe
		end
	end))
end

nutLai.Activated:Connect(function()
	if dangLai then dungLai() else batDauLai() end
end)
-- 3.11 (#113): lái thử 60 giây — server ghi "LaiThuMau" thì lên xe lái thử; server xóa thì xuống xe, về trước cửa hàng
local function veTruocCuaHang()
	local cf = nguoiChoi:GetAttribute("LaiThuVe")
	if typeof(cf) ~= "CFrame" then
		return
	end
	task.spawn(function()
		local nv = nguoiChoi.Character
		local batDau = os.clock()
		while nv and nv:FindFirstChild("XeCuaToi") and os.clock() - batDau < 1.5 do
			task.wait()
		end
		task.wait(0.15) -- sau bước "xuống xe bên trái" của dungLai
		local h = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
		if h and not dangLai then
			h.CFrame = cf
		end
	end)
end
nguoiChoi:GetAttributeChangedSignal("LaiThuMau"):Connect(function()
	local ma = nguoiChoi:GetAttribute("LaiThuMau")
	if typeof(ma) == "string" then
		if not dangLai then
			batDauLai(true)
		end
	else
		if dangLai then
			dungLai()
		end
		veTruocCuaHang()
	end
end)
nutXuong.Activated:Connect(dungLai)
GD.xuongXe = function()
	if dangLai then dungLai() end
end
-- máy tính: phím L bật / tắt lái thử
ContextActionService:BindAction("LaiThu_BatTat", function(_, trangThai: Enum.UserInputState): Enum.ContextActionResult
	if trangThai == Enum.UserInputState.Begin then
		if dangLai then dungLai() else batDauLai() end
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.L)

nutDoiXe.Activated:Connect(function()
	ketThucDo()
	GD.remoteXe:FireServer("DoiXeThu") -- chỉ Studio / chủ game: thử mẫu xe kế tiếp, không lưu vào hồ sơ
end)
nguoiChoi:GetAttributeChangedSignal("XeMau"):Connect(function()
	GD.capNhatXe()
	capNhatNutDoiXe()
	vanToc = math.min(vanToc, DonVi.KmhSangStudsGiay(XeHT.maxKmh))
end)

-- "Dựng lại xe": nhấc xe lên 4 studs, quay ngược 180° để thoát chỗ kẹt
function GD.dungLaiXe()
	if dangLai then
		vanToc = 0
		huong += math.pi
		viTri += Vector3.new(0, 4, 0)
	end
end
nutDung.Activated:Connect(GD.dungLaiXe)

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
			GD.cam.DatHuong(huong)
			return
		end
	end
end
-- công cụ thử chỉ trong Studio: đặt Attribute "DichChuyenThu" (CFrame) cho người chơi → xe đang lái nhảy tới đó
-- (Claude dùng để đưa người thử tới chỗ cần xem; game thật không có)
if RunService:IsStudio() then
	nguoiChoi:GetAttributeChangedSignal("DichChuyenThu"):Connect(function()
		local cf = nguoiChoi:GetAttribute("DichChuyenThu")
		if typeof(cf) == "CFrame" and dangLai then
			ketThucDo()
			viTri = cf.Position
			vanToc = 0
			local lv = cf.LookVector
			huong = math.atan2(-lv.X, -lv.Z)
			camYaw = huong
			GD.cam.DatHuong(huong)
		end
	end)
end
nutDongXuan.Activated:Connect(function() menu.Visible = false dichChuyenToiDiem(17) end)
nutTrangTien.Activated:Connect(function() menu.Visible = false dichChuyenToiDiem(11) end)
nutCayXang.Activated:Connect(function() menu.Visible = false dichChuyenToiDiem(24) end) -- Cây xăng Phố 2 (đầu Hàng Cót)
GD.nutTramSac.Activated:Connect(function()
	menu.Visible = false
	for _, d in DiemKhu1.diem do
		if string.find(d[3], "^Trạm sạc") then
			dichChuyenToiDiem(d[1])
			return
		end
	end
end)
GD.nutXang5.Activated:Connect(function() menu.Visible = false GD.remoteXe:FireServer("DatXangThu", 5) end)
GD.nutHetXang.Activated:Connect(function() menu.Visible = false GD.remoteXe:FireServer("DatXangThu", 0) end)
GD.nutDayXang.Activated:Connect(function() menu.Visible = false GD.remoteXe:FireServer("DatXangThu", 100) end)
GD.nutThung.Activated:Connect(function() menu.Visible = false GD.remoteXe:FireServer("ThuThungXam") end)
GD.nutBen40.Activated:Connect(function() menu.Visible = false GD.remoteXe:FireServer("DatBenThu", 40) end)
-- thử nhanh lỗi ngược chiều: đưa xe tới phố Lê Thái Tổ (bờ tây Hồ Gươm, một chiều), cách chốt ≈ 39 m,
-- đầu xe quay NGƯỢC chiều cho phép. Cứ thế chạy thẳng là gặp chốt và bị tuýt.
nutThuNguoc.Activated:Connect(function()
	menu.Visible = false
	if not dangLai then
		return
	end
	local c = CSGTKhu1.chot[4]
	local h = Vector2.new(c[5], c[6]) -- chiều xe được phép đi tới chốt
	local _, _, q = chieuLenDuong(Vector2.new(c[3], c[4]) + h * 140)
	ketThucDo()
	huyCSGT()
	local kq = workspace:Raycast(Vector3.new(q.X, 80, q.Y), Vector3.new(0, -120, 0), thamSoVa)
	viTri = Vector3.new(q.X, if kq then kq.Position.Y else 4.05, q.Y)
	huong = math.atan2(h.X, h.Y) -- hướng trước của xe = (-sin, -cos) = -h: ngược chiều
	vanToc = 0
	camYaw = huong
	GD.cam.DatHuong(huong)
	CS.mienDen = 0 -- bỏ thời gian miễn kiểm tra để thử lại được ngay
	if capChon == 1 then
		print("[CSGT] Đang đi xe đạp: xe đạp không bị kiểm tra lỗi này (D4.4). Đổi sang xe máy để thử.")
	end
end)

nguoiChoi.CharacterAdded:Connect(function()
	dungLai()
end)

-- Công cụ thử chỉ hiện trong Studio / tài khoản chủ game (#82)
for _, b in { nutDonThu, nutDoiXe, nutDo, nutDongXuan, nutTrangTien, nutCayXang, nutThuNguoc, GD.nutTramSac, GD.nutXang5, GD.nutHetXang, GD.nutDayXang, GD.nutThung, GD.nutBen40 } do
	b.Visible = GD.dev
end

-- Xăng / pin (#85): giao diện + nút đổ xăng / sạc / cứu hộ / đẩy giúp
GD.xang.KhoiTao({
	gui = gui,
	dongHo = dongHoKhung,
	nutHanhDong = nutHanhDong,
	GD = GD,
	BDN = BDN,
	remote = GD.remoteXe,
	layTrangThai = function(): (Vector3, number, number)
		return viTri, huong, vanToc
	end,
})

-- Xe đỗ / tìm xe / dắt xe / cắm sạc khi đang đi bộ (#86)
GD.xeDo.KhoiTao({
	gui = gui,
	nutLai = nutLai,
	remote = GD.remoteXe,
	dangLai = function(): boolean
		return dangLai
	end,
})

-- App Ship Phố (#87): điện thoại, bản đồ lớn, thu nhập, cài đặt nhanh
GD.ship.KhoiTao({
	gui = gui,
	GD = GD,
	ho = BDN.ho,
	layViTri = function(): (Vector3, number)
		if dangLai then
			return viTri, huong
		end
		local nv = nguoiChoi.Character
		local h = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not h then
			return viTri, huong
		end
		local lv = h.CFrame.LookVector
		return h.Position, math.atan2(-lv.X, -lv.Z)
	end,
	layTuyen = function(): ({ any }, Vector2?, string)
		return tuyen, diemDen, kyHieuDich
	end,
	batTatGa = batTatGaGioiHan,
	dungLaiXe = GD.dungLaiXe,
	giongDoc = GD.giong,
})

-- Lấy / giao hàng tận cửa (bước 3.8, #98): vòng sáng, nút giữ, cảnh chủ quán / khách
GD.giaoCua.KhoiTao({
	gui = gui,
	layDon = function(): any
		return don
	end,
	dangLai = function(): boolean
		return dangLai
	end,
	guiYeuCau = function(lenh: string, id: string)
		donYeuCau:FireServer(lenh, id)
	end,
})
-- Cuộc gọi khi khách có dấu hiệu bom hàng (3.10, #103)
GD.cuocGoi.KhoiTao(gui, function(lenh: string, id: string)
	donYeuCau:FireServer(lenh, id)
end)
-- Cửa hàng xe + gara (bước 3.11, #113): mua xe, lái thử, đổi xe, thêm chỗ, sạc ở gara, báo lên cấp shipper
GD.cuaHang = require(script.Parent:WaitForChild("CuaHangXe") :: ModuleScript) :: any
GD.cuaHang.KhoiTao({
	gui = gui,
	dangLai = function(): boolean
		return dangLai
	end,
})
-- Chợ xe cũ (bước 3.11 phần 2, #120): bán xe cho Chú Tư ở chợ, hoặc thu mua tận nơi qua 📱 (tab Cài đặt)
GD.choXeCu = require(script.Parent:WaitForChild("ChoXeCu") :: ModuleScript) :: any
GD.choXeCu.KhoiTao({
	gui = gui,
	dangLai = function(): boolean
		return dangLai
	end,
})
GD.ship.KhiThuMua = GD.choXeCu.MoThuMua
;(require(script.Parent:WaitForChild("DoShipper") :: ModuleScript) :: any).KhoiTao({ -- 4.8 (#134): mũ, đồ shipper
	gui = gui,
	GD = GD,
	dangLai = function(): boolean
		return dangLai
	end,
})
;(require(script.Parent:WaitForChild("SatHach") :: ModuleScript) :: any).KhoiTao({ -- 4.9 (#136): thi bằng A1
	gui = gui,
	GD = GD,
	dangLai = function(): boolean
		return dangLai
	end,
})
-- 4.10 phần 1 (#138): đội CSGT tuần tra chạy mượt, đèn xoay, vẫy gậy, biên bản kiểm tra + nộp phạt
;(require(script.Parent:WaitForChild("CSGT") :: ModuleScript) :: any).KhoiTao({
	gui = gui,
	GD = GD,
	dangLai = function(): boolean
		return dangLai
	end,
})
-- Ngày / đêm, đèn đường, mưa, dòng giờ dưới bản đồ nhỏ (4.1, #124) + đèn xe tự bật
;(require(script.Parent:WaitForChild("NgayDem") :: ModuleScript) :: any).KhoiTao({ gui = gui, phoGanNhat = phoGanNhat })
-- #129: nút hành động chung (giữ E / nút phụ R) + dòng trạng thái dưới dòng giờ — sau NgayDem để có khung dòng giờ
;(require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any).KhoiTao(gui)
;(require(script.Parent:WaitForChild("DenXe") :: ModuleScript) :: any).KhoiTao()
-- 4.5 (#128): thanh năng lượng, quán trà đá, ăn tại quán, túi 🎒 (khăn lạnh, Sấm Sét), cụng ly
;(require(script.Parent:WaitForChild("NangLuong") :: ModuleScript) :: any).KhoiTao({
	gui = gui,
	GD = GD,
	dangLai = function(): boolean
		return dangLai
	end,
})
-- 4.6 (#131): phòng trọ (viền cửa phòng mình), tiền trọ (quầy / chuyển khoản trong 📱), về phòng ngủ
;(require(script.Parent:WaitForChild("NhaTro") :: ModuleScript) :: any).KhoiTao({
	gui = gui,
	dangLai = function(): boolean
		return dangLai
	end,
})
-- 4.7 (#132): độ bền xe (nhãn 🔧 trên đồng hồ), thủng xăm, vá xe vỉa hè / tiệm sửa xe / vá lưu động
;(require(script.Parent:WaitForChild("SuaXe") :: ModuleScript) :: any).KhoiTao({
	gui = gui,
	GD = GD,
	dongHo = dongHoKhung,
	dangLai = function(): boolean
		return dangLai
	end,
})
-- 4.2 (#125): tắc đường (giới hạn tốc độ theo tắc, xe máy NPC, va chạm mềm giữa người chơi)
;(require(script.Parent:WaitForChild("GiaoThong") :: ModuleScript) :: any).KhoiTao({ gui = gui, GD = GD })
-- Đi bộ trong nhà tập thể (#106): đi thẳng theo hành lang / vế thang, camera tự ra sau lưng
;(require(script.Parent:WaitForChild("DiTrongNha") :: ModuleScript) :: any).KhoiTao(function(): boolean
	return dangLai
end)
RunService.Heartbeat:Connect(function()
	if not dangLai then
		GD.capNhatDonDiBo()
	end
end)

-- Bản đồ nhỏ lúc đi bộ: vẽ theo vị trí nhân vật, xoay theo hướng camera (#87)
RunService.Heartbeat:Connect(function(dt: number)
	if dangLai or not banDoNho.Visible then
		return
	end
	local nv = nguoiChoi.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	local cam = workspace.CurrentCamera
	if h and cam then
		local lv = cam.CFrame.LookVector
		capNhatBanDoNho(dt, h.Position.X, h.Position.Z, math.atan2(-lv.X, -lv.Z))
	end
end)

-- ===== Nhận đơn / nghỉ (#91) =====
-- Server (OrderService) tự nổ đơn khi đủ điều kiện; máy người chơi chỉ báo "đang nghỉ" khi chạm chấm xám ở 📱.
GD.nghiDon = false -- mỗi lần vào game mặc định đang nhận đơn (không lưu)
