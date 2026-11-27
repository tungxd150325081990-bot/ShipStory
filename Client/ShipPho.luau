--!strict
-- ShipPho (ModuleScript, StarterPlayerScripts/Client) — bước 3.5 (#87): app "Ship Phố" trên điện thoại của shipper
-- Khung điện thoại dọc ở bên phải màn hình (vẫn thấy phố), 4 tab:
--   🛵 Đơn      — khung chờ; đơn nổ 15 giây + Chợ đơn làm ở bước 3.6–3.7.
--   🗺️ Bản đồ   — bản đồ Khu 1: kéo để di chuyển, chụm 2 ngón / lăn chuột để phóng to; mũi tên vị trí, 🛵 chỗ xe đỗ,
--                tuyến chỉ đường + ghim 📦 / 🏠; chạm biểu tượng để xem tên + địa chỉ (không đặt điểm đến, #64).
--                Nền: 4 ô ảnh vẽ sẵn nếu đã có trong Shared/MaTaiNguyen (#42), chưa có thì vẽ bằng nét.
--   💰 Thu nhập — số dư, tổng km, số đơn, thời gian chơi (biên nhận + lịch sử đơn ở bước 3.9).
--   ⚙️ Cài đặt  — Ga giới hạn, Góc nhìn, tiếng "tít", tự đổi góc trong ngõ, giọng đọc, Dựng lại xe.
-- Mở: nút 📱 góc phải trên, phím M (máy tính), nút Select (tay cầm), hoặc bấm vào bản đồ nhỏ (mở tab Bản đồ).
-- Chấm tròn ở góc nút 📱: xanh = đang nhận đơn, xám = đang nghỉ; chạm để đổi (#91).
-- Chỉ hiển thị; mọi thay đổi cài đặt gửi lên server qua Remote "DoiCaiDat" (server kiểm tra rồi mới lưu).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local DiemKhu1 = require(Shared:WaitForChild("DiemKhu1") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local MaTaiNguyen = require(Shared:WaitForChild("MaTaiNguyen") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer

type DiemTuyen = { p: Vector2, ten: string }
type NgCanh = {
	gui: ScreenGui,
	GD: any, -- GD.gaGioiHan, GD.doiGocNhin(), GD.cam, GD.tuyenDoi
	ho: { number }, -- đường bờ Hồ Gươm (x1, z1, x2, z2…)
	layViTri: () -> (Vector3, number), -- vị trí người / xe và hướng (radian, cùng quy ước xe: trước = (-sin, -cos))
	layTuyen: () -> ({ DiemTuyen }, Vector2?, string), -- tuyến chỉ đường, điểm đến, ký hiệu 📦 / 🏠
	batTatGa: () -> (),
	dungLaiXe: () -> (),
	giongDoc: any,
}

local ShipPho = {}
ShipPho.mo = false

local nc: NgCanh? = nil
local ui: { [string]: any } = {}
local tabHienTai = "BanDo"

-- ===================== MÀU =====================
local MAU = {
	nen = Color3.fromRGB(18, 20, 26),
	the = Color3.fromRGB(30, 33, 42),
	chu = Color3.fromRGB(235, 238, 245),
	phu = Color3.fromRGB(150, 156, 170),
	cam = Color3.fromRGB(232, 120, 20),
	xanh = Color3.fromRGB(47, 140, 255),
	dat = Color3.fromRGB(40, 46, 58),
	ho = Color3.fromRGB(56, 120, 190),
}
local MAU_DUONG = { -- giống bản đồ nhỏ (#77): đường lớn vàng cam, phố lớn trắng ngà, phố nhỏ xám, ngõ xám mảnh
	[1] = { Color3.fromRGB(245, 170, 60), 6 },
	[2] = { Color3.fromRGB(240, 232, 210), 5 },
	[3] = { Color3.fromRGB(170, 176, 188), 3.5 },
	[4] = { Color3.fromRGB(120, 126, 138), 2.5 },
	[5] = { Color3.fromRGB(120, 126, 138), 2.5 },
}

-- ===================== TIỆN ÍCH GIAO DIỆN =====================
local function bo(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end

local function chu(cha: Instance, ten: string, kt: UDim2, vt: UDim2, coChu: number, dam: boolean?): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = ten
	t.Size = kt
	t.Position = vt
	t.BackgroundTransparency = 1
	t.TextColor3 = MAU.chu
	t.Font = if dam then Enum.Font.GothamBold else Enum.Font.GothamMedium
	t.TextSize = coChu
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextWrapped = true
	t.Text = ""
	t.Parent = cha
	return t
end

local function nut(cha: Instance, ten: string, noiDung: string, kt: UDim2, vt: UDim2, mau: Color3?): TextButton
	local b = Instance.new("TextButton")
	b.Name = ten
	b.Size = kt
	b.Position = vt
	b.BackgroundColor3 = mau or MAU.the
	b.TextColor3 = MAU.chu
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.Text = noiDung
	b.AutoButtonColor = true
	b.Parent = cha
	bo(b, 10)
	return b
end

-- vẽ 1 nét thẳng (Frame xoay) trong khung `cha`, toạ độ px
local function net(cha: Instance, x1: number, y1: number, x2: number, y2: number, day: number, mau: Color3, z: number?): Frame
	local dx, dy = x2 - x1, y2 - y1
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
	f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + day * 0.6, day)
	f.Rotation = math.deg(math.atan2(dy, dx))
	f.BackgroundColor3 = mau
	f.BorderSizePixel = 0
	f.ZIndex = z or 2
	f.Parent = cha
	return f
end

-- ===================== BẢN ĐỒ =====================
-- toạ độ thế giới (x, z) → px trên "tờ bản đồ" (trước khi phóng to): px = (x − minX) · TI_LE
local TI_LE = 0.16 -- px / stud ở mức phóng 1 (Khu 1 rộng ≈ 6.250 studs → ≈ 1.000 px)
local minX, minZ, maxX, maxZ = math.huge, math.huge, -math.huge, -math.huge
for _, n in BanDo.nut do
	minX, minZ = math.min(minX, n[1]), math.min(minZ, n[2])
	maxX, maxZ = math.max(maxX, n[1]), math.max(maxZ, n[2])
end
minX, minZ, maxX, maxZ = minX - 150, minZ - 150, maxX + 150, maxZ + 150
local function px(x: number, z: number): (number, number)
	return (x - minX) * TI_LE, (z - minZ) * TI_LE
end

local BD = {
	zoom = 1.6,
	tam = Vector2.new(0, 0), -- điểm thế giới đang ở giữa khung
	theoDoi = true, -- tự bám theo vị trí mình
	daVe = false,
	tuyenDoi = -1,
	soDiemTuyen = 0,
}
local ZOOM_MIN, ZOOM_MAX = 0.6, 4

-- biểu tượng điểm chức năng theo tên / nhóm (DiemKhu1)
local function kyHieuDiem(d: { any }): string?
	local ten, nhom = tostring(d[3]), tostring(d[2])
	if string.find(ten, "^Cây xăng") then
		return "⛽"
	elseif string.find(ten, "^Trạm sạc") then
		return "🔌"
	elseif string.find(ten, "[Tt]rà đá") then
		return "🍵"
	elseif string.find(ten, "[Vv]á xe") or string.find(ten, "[Ss]ửa xe") then
		return "🔧"
	elseif string.find(ten, "[Nn]hà trọ") then
		return "🏠"
	elseif string.find(ten, "[Cc]ửa hàng xe") or string.find(ten, "[Cc]hợ xe") then
		return "🏍️"
	elseif string.find(ten, "[Ss]át hạch") then
		return "🪪"
	elseif string.find(ten, "^Trường") then
		return "🏫"
	elseif string.find(ten, "^Bệnh viện") then
		return "🏥"
	elseif string.find(ten, "[Ss]iêu thị") or string.find(ten, "[Tt]iện lợi") or string.find(nhom, "tạp hóa") then
		return "🛒"
	elseif string.find(nhom, "đồ ăn") or string.find(nhom, "[Đđ]ặc sản") then
		return "🍜"
	elseif string.find(nhom, "giá trị") then
		return "💎"
	end
	return nil
end

local function veNen(to: Frame)
	local o = MaTaiNguyen.BAN_DO_O
	local rong, cao = (maxX - minX) * TI_LE, (maxZ - minZ) * TI_LE
	if typeof(o) == "table" and #o == 4 and (o[1] or 0) > 0 then
		-- 4 ô ảnh vẽ sẵn (#42): nhẹ, đẹp; đường, hồ, tên phố đã có trong ảnh
		for i = 1, 4 do
			local img = Instance.new("ImageLabel")
			img.Name = "O" .. i
			img.BackgroundTransparency = 1
			img.Image = "rbxassetid://" .. o[i]
			img.Size = UDim2.fromOffset(rong / 2, cao / 2)
			img.Position = UDim2.fromOffset(((i - 1) % 2) * rong / 2, (if i > 2 then 1 else 0) * cao / 2)
			img.ZIndex = 1
			img.Parent = to
		end
		return
	end
	-- chưa có ảnh: vẽ bằng nét (Hồ Gươm tô bằng các hàng ngang 3 px, đường theo màu loại)
	local ho = (nc :: NgCanh).ho
	local dinh: { Vector2 } = {}
	for i = 1, #ho - 1, 2 do
		local x, y = px(ho[i], ho[i + 1])
		table.insert(dinh, Vector2.new(x, y))
	end
	local yMin, yMax = math.huge, -math.huge
	for _, v in dinh do
		yMin, yMax = math.min(yMin, v.Y), math.max(yMax, v.Y)
	end
	for y = yMin, yMax, 3 do
		local cat: { number } = {}
		for i = 1, #dinh do
			local a, b = dinh[i], dinh[i % #dinh + 1]
			if (a.Y <= y and b.Y > y) or (b.Y <= y and a.Y > y) then
				table.insert(cat, a.X + (y - a.Y) / (b.Y - a.Y) * (b.X - a.X))
			end
		end
		table.sort(cat)
		for k = 1, #cat - 1, 2 do
			local f = Instance.new("Frame")
			f.Position = UDim2.fromOffset(cat[k], y)
			f.Size = UDim2.fromOffset(cat[k + 1] - cat[k], 3.5)
			f.BackgroundColor3 = MAU.ho
			f.BorderSizePixel = 0
			f.ZIndex = 1
			f.Parent = to
		end
	end
	-- đường: lớn vẽ sau (nằm trên), có viền tối cho nổi khối
	local nutBD = BanDo.nut
	for loai = 5, 1, -1 do
		local m = MAU_DUONG[loai]
		for _, d in BanDo.doan do
			if (d[4] or 3) == loai then
				local ds = { nutBD[d[1]][1], nutBD[d[1]][2] }
				for _, v in d[9] or {} do
					table.insert(ds, v)
				end
				table.insert(ds, nutBD[d[2]][1])
				table.insert(ds, nutBD[d[2]][2])
				for k = 1, #ds - 3, 2 do
					local x1, y1 = px(ds[k], ds[k + 1])
					local x2, y2 = px(ds[k + 2], ds[k + 3])
					if loai <= 2 then
						net(to, x1, y1, x2, y2, m[2] + 2, Color3.fromRGB(20, 22, 28), 2)
					end
					net(to, x1, y1, x2, y2, m[2], m[1], 3)
				end
			end
		end
	end
	-- tên phố: mỗi phố 1 nhãn ở đoạn dài nhất (chỉ đường lớn, phố lớn, phố nhỏ)
	local daiNhat: { [string]: { dai: number, a: Vector2, b: Vector2 } } = {}
	for _, d in BanDo.doan do
		local ten = BanDo.ten[d[3]]
		if ten and ten ~= "" and (d[4] or 3) <= 3 then
			local a = Vector2.new(nutBD[d[1]][1], nutBD[d[1]][2])
			local b = Vector2.new(nutBD[d[2]][1], nutBD[d[2]][2])
			local L = (b - a).Magnitude
			if not daiNhat[ten] or L > daiNhat[ten].dai then
				daiNhat[ten] = { dai = L, a = a, b = b }
			end
		end
	end
	for ten, v in daiNhat do
		if v.dai > 220 then
			local x1, y1 = px(v.a.X, v.a.Y)
			local x2, y2 = px(v.b.X, v.b.Y)
			local goc = math.deg(math.atan2(y2 - y1, x2 - x1))
			if goc > 90 then
				goc -= 180
			elseif goc < -90 then
				goc += 180
			end
			local t = Instance.new("TextLabel")
			t.AnchorPoint = Vector2.new(0.5, 0.5)
			t.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
			t.Size = UDim2.fromOffset(160, 10)
			t.Rotation = goc
			t.BackgroundTransparency = 1
			t.Text = ten
			t.TextSize = 7
			t.Font = Enum.Font.GothamMedium
			t.TextColor3 = Color3.new(1, 1, 1)
			t.TextStrokeTransparency = 0.3
			t.ZIndex = 4
			t.Parent = to
		end
	end
end

local function veDiem(to: Frame)
	for _, d in DiemKhu1.diem do
		local ky = kyHieuDiem(d)
		if ky then
			local x, y = px(d[6], d[7])
			local b = Instance.new("TextButton")
			b.Name = "Diem" .. d[1]
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = UDim2.fromOffset(x, y)
			b.Size = UDim2.fromOffset(11, 11)
			b.BackgroundColor3 = Color3.new(1, 1, 1)
			b.BackgroundTransparency = 0.1
			b.Text = ky
			b.TextSize = 7
			b.ZIndex = 5
			b.AutoButtonColor = false
			b.Parent = to
			bo(b, 6)
			b.Activated:Connect(function()
				ui.thongTin.Text = string.format("%s %s · %s", ky, tostring(d[3]), tostring(d[12] or ""))
				ui.thongTin.Visible = true
			end)
		end
	end
end

local function veTuyen()
	local c = nc :: NgCanh
	local cu = ui.to:FindFirstChild("Tuyen")
	if cu then
		cu:Destroy()
	end
	local tuyen, diemDen, kyHieu = c.layTuyen()
	BD.soDiemTuyen = #tuyen
	ui.ghimDen.Visible = false
	if #tuyen < 2 then
		return
	end
	local noi = Instance.new("Folder")
	noi.Name = "Tuyen"
	noi.Parent = ui.to
	for k = 1, #tuyen - 1 do
		local x1, y1 = px(tuyen[k].p.X, tuyen[k].p.Y)
		local x2, y2 = px(tuyen[k + 1].p.X, tuyen[k + 1].p.Y)
		net(noi, x1, y1, x2, y2, 7, Color3.new(1, 1, 1), 6)
		net(noi, x1, y1, x2, y2, 4.5, MAU.xanh, 7)
	end
	if diemDen then
		ui.ghimDen.Text = kyHieu
		ui.ghimDen:SetAttribute("X", diemDen.X)
		ui.ghimDen:SetAttribute("Z", diemDen.Y)
		ui.ghimDen.Visible = true
	end
end

-- đặt tờ bản đồ sao cho điểm `BD.tam` nằm giữa khung
local daDat = { x = math.huge, y = math.huge, z = 0 }
local function datViTriTo()
	local tx, ty = px(BD.tam.X, BD.tam.Y)
	-- chỉ đổi khi thật sự xê dịch (tờ bản đồ có vài nghìn nét, đặt lại mỗi khung hình thì tốn máy điện thoại)
	if math.abs(tx - daDat.x) > 0.2 or math.abs(ty - daDat.y) > 0.2 or BD.zoom ~= daDat.z then
		daDat.x, daDat.y, daDat.z = tx, ty, BD.zoom
		ui.to.Position = UDim2.new(0.5, -tx * BD.zoom, 0.5, -ty * BD.zoom)
		ui.scale.Scale = BD.zoom
	end
end

-- toạ độ thế giới → px trong khung (cho các dấu không phóng theo zoom: mũi tên, 🛵, ghim)
local function lenKhung(x: number, z: number): UDim2
	local ax, ay = px(x, z)
	local tx, ty = px(BD.tam.X, BD.tam.Y)
	return UDim2.new(0.5, (ax - tx) * BD.zoom, 0.5, (ay - ty) * BD.zoom)
end

local function taoTabBanDo(trang: Frame)
	local khung = Instance.new("Frame")
	khung.Name = "BanDo"
	khung.Size = UDim2.fromScale(1, 1)
	khung.BackgroundColor3 = MAU.dat
	khung.ClipsDescendants = true
	khung.Parent = trang
	bo(khung, 12)
	local to = Instance.new("Frame") -- "tờ bản đồ" (phóng to bằng UIScale)
	to.Name = "To"
	to.BackgroundTransparency = 1
	to.Size = UDim2.fromOffset((maxX - minX) * TI_LE, (maxZ - minZ) * TI_LE)
	to.Parent = khung
	local sc = Instance.new("UIScale")
	sc.Parent = to
	ui.khungBD, ui.to, ui.scale = khung, to, sc

	local function dau(ten: string, noiDung: string, kt: number, z: number): TextLabel
		local t = Instance.new("TextLabel")
		t.Name = ten
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Size = UDim2.fromOffset(kt, kt)
		t.BackgroundColor3 = Color3.new(1, 1, 1)
		t.Text = noiDung
		t.TextSize = kt * 0.62
		t.ZIndex = z
		t.Visible = false
		t.Parent = khung
		bo(t, math.floor(kt / 2))
		return t
	end
	ui.ghimDen = dau("GhimDen", "📍", 24, 20)
	ui.xeDo = dau("XeDo", "🛵", 24, 19)
	-- mũi tên vị trí (giống chấm GPS bản đồ nhỏ)
	local toi = Instance.new("Frame")
	toi.Name = "ToiODay"
	toi.AnchorPoint = Vector2.new(0.5, 0.5)
	toi.Size = UDim2.fromOffset(20, 20)
	toi.BackgroundColor3 = Color3.new(1, 1, 1)
	toi.ZIndex = 21
	toi.Parent = khung
	bo(toi, 10)
	local mui = Instance.new("TextLabel")
	mui.Size = UDim2.fromScale(1, 1)
	mui.BackgroundTransparency = 1
	mui.Text = "▲"
	mui.TextColor3 = MAU.xanh
	mui.TextSize = 13
	mui.Font = Enum.Font.GothamBlack
	mui.ZIndex = 22
	mui.Parent = toi
	ui.toi = toi

	-- nút bám vị trí + phóng to / thu nhỏ (cho máy tính)
	local nutTam = nut(khung, "VeToi", "📍", UDim2.fromOffset(34, 34), UDim2.new(1, -42, 1, -42), MAU.nen)
	nutTam.ZIndex = 30
	nutTam.Activated:Connect(function()
		BD.theoDoi = true
	end)
	local nutCong = nut(khung, "To", "+", UDim2.fromOffset(34, 30), UDim2.new(1, -42, 0, 8), MAU.nen)
	nutCong.ZIndex = 30
	nutCong.TextSize = 20
	nutCong.Activated:Connect(function()
		BD.zoom = math.clamp(BD.zoom * 1.4, ZOOM_MIN, ZOOM_MAX)
	end)
	local nutTru = nut(khung, "Nho", "−", UDim2.fromOffset(34, 30), UDim2.new(1, -42, 0, 42), MAU.nen)
	nutTru.ZIndex = 30
	nutTru.TextSize = 20
	nutTru.Activated:Connect(function()
		BD.zoom = math.clamp(BD.zoom / 1.4, ZOOM_MIN, ZOOM_MAX)
	end)
	-- dòng thông tin khi chạm 1 điểm
	local tt = chu(khung, "ThongTin", UDim2.new(1, -16, 0, 34), UDim2.new(0, 8, 1, -84), 12, true)
	tt.BackgroundColor3 = MAU.nen
	tt.BackgroundTransparency = 0.1
	tt.TextXAlignment = Enum.TextXAlignment.Center
	tt.ZIndex = 30
	tt.Visible = false
	bo(tt, 8)
	ui.thongTin = tt

	-- kéo để di chuyển
	local dangKeo: InputObject? = nil
	local viTriCu = Vector3.zero
	khung.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dangKeo, viTriCu = input, input.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input: InputObject)
		if not ShipPho.mo or tabHienTai ~= "BanDo" then
			return
		end
		if dangKeo and (input == dangKeo or (input.UserInputType == Enum.UserInputType.MouseMovement and dangKeo.UserInputType == Enum.UserInputType.MouseButton1)) then
			local d = input.Position - viTriCu
			viTriCu = input.Position
			if d.Magnitude > 0 then
				BD.theoDoi = false
				BD.tam -= Vector2.new(d.X, d.Y) / (TI_LE * BD.zoom)
				ui.thongTin.Visible = false
			end
		elseif input.UserInputType == Enum.UserInputType.MouseWheel then
			local m = UserInputService:GetMouseLocation()
			local a, s = khung.AbsolutePosition, khung.AbsoluteSize
			if m.X >= a.X and m.X <= a.X + s.X and m.Y >= a.Y and m.Y <= a.Y + s.Y then
				BD.zoom = math.clamp(BD.zoom * (1 + input.Position.Z * 0.15), ZOOM_MIN, ZOOM_MAX)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input == dangKeo or (dangKeo and input.UserInputType == Enum.UserInputType.MouseButton1) then
			dangKeo = nil
		end
	end)
	local zoomChum = BD.zoom
	UserInputService.TouchPinch:Connect(function(_, tiLe: number, _, trangThai: Enum.UserInputState)
		if not ShipPho.mo or tabHienTai ~= "BanDo" then
			return
		end
		if trangThai == Enum.UserInputState.Begin then
			zoomChum = BD.zoom
		elseif tiLe > 0 then
			BD.zoom = math.clamp(zoomChum * tiLe, ZOOM_MIN, ZOOM_MAX)
		end
	end)
end

local function capNhatBanDo()
	local c = nc :: NgCanh
	if not BD.daVe then
		BD.daVe = true
		veNen(ui.to)
		veDiem(ui.to)
	end
	local viTri, huong = c.layViTri()
	if BD.theoDoi then
		BD.tam = Vector2.new(viTri.X, viTri.Z)
	end
	datViTriTo()
	ui.toi.Position = lenKhung(viTri.X, viTri.Z)
	ui.toi.Rotation = -math.deg(huong) -- Bắc ở trên: mũi tên xoay theo hướng đi
	-- tuyến: vẽ lại khi có tuyến mới / tuyến bị hủy
	local tuyenDoi = c.GD.tuyenDoi or 0
	local tuyen = c.layTuyen()
	if tuyenDoi ~= BD.tuyenDoi or (#tuyen < 2) ~= (BD.soDiemTuyen < 2) then
		BD.tuyenDoi = tuyenDoi
		veTuyen()
	end
	if ui.ghimDen.Visible then
		ui.ghimDen.Position = lenKhung(ui.ghimDen:GetAttribute("X") or 0, ui.ghimDen:GetAttribute("Z") or 0)
	end
	-- 🛵 chỗ xe đang đỗ (#86)
	local cf = nguoiChoi:GetAttribute("XeDoCF")
	ui.xeDo.Visible = typeof(cf) == "CFrame"
	if typeof(cf) == "CFrame" then
		ui.xeDo.Position = lenKhung(cf.X, cf.Z)
	end
end

-- ===================== CÁC TAB KHÁC =====================
-- ===================== NHẬN ĐƠN: ĐANG NHẬN / ĐANG NGHỈ (#91) =====================
-- Chấm tròn ở góc nút 📱: xanh = đang nhận đơn, xám = đang nghỉ. Chạm chấm (hoặc công tắc trong tab Đơn) để đổi.
-- Mỗi lần vào game mặc định ĐANG NHẬN (không lưu). Game còn tự tạm dừng nổ đơn khi đi bộ, đang chạy đơn, đổ xăng…
local function veTrangThaiNhanDon()
	local c = nc
	if not c then
		return
	end
	local nghi = c.GD.nghiDon == true
	if ui.cham then
		ui.cham.BackgroundColor3 = if nghi then Color3.fromRGB(140, 146, 158) else Color3.fromRGB(46, 200, 90)
	end
	if ui.ctNhanDon then
		ui.ctNhanDon.Text = if nghi then "Đang nghỉ" else "Đang nhận"
		ui.ctNhanDon.BackgroundColor3 = if nghi then MAU.dat else Color3.fromRGB(30, 140, 70)
	end
end

-- dòng nhắc ngắn dưới nút 📱 (2,5 giây)
local lanNhac = 0
function ShipPho.Nhac(noiDung: string)
	local l = ui.nhac :: TextLabel?
	if not l then
		return
	end
	lanNhac += 1
	local cuaToi = lanNhac
	l.Text = noiDung
	l.Visible = true
	task.delay(2.5, function()
		if lanNhac == cuaToi then
			l.Visible = false
		end
	end)
end

function ShipPho.DatNghi(nghi: boolean)
	local c = nc
	if not c then
		return
	end
	c.GD.nghiDon = nghi
	veTrangThaiNhanDon()
	-- báo server (OrderService chỉ nổ đơn cho người đang nhận, #91)
	local r = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
	local yc = r and r:FindFirstChild("DonYeuCau")
	if yc and yc:IsA("RemoteEvent") then
		yc:FireServer("Nghi", nghi)
	end
	ShipPho.Nhac(if nghi then "⚪ Đang nghỉ · không nổ đơn mới" else "🟢 Đang nhận đơn")
end

local function taoTabDon(trang: Frame)
	-- công tắc nhận đơn ở đầu tab
	local hang = Instance.new("Frame")
	hang.Size = UDim2.new(1, 0, 0, 42)
	hang.BackgroundColor3 = MAU.the
	hang.Parent = trang
	bo(hang, 10)
	local nhan = chu(hang, "Nhan", UDim2.new(1, -120, 1, 0), UDim2.fromOffset(12, 0), 13, false)
	nhan.Text = "🛵 Nhận đơn mới"
	local ct = nut(hang, "CongTac", "", UDim2.fromOffset(98, 30), UDim2.new(1, -106, 0.5, -15), MAU.dat)
	ct.TextSize = 13
	ct.Activated:Connect(function()
		ShipPho.DatNghi(not ((nc :: NgCanh).GD.nghiDon == true))
	end)
	ui.ctNhanDon = ct
	local t = chu(trang, "Trong", UDim2.new(1, -24, 0, 120), UDim2.fromOffset(12, 56), 15, true)
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.Text = "📭\nChưa có đơn mới"
	local g = chu(trang, "GhiChu", UDim2.new(1, -24, 0, 60), UDim2.fromOffset(12, 150), 12, false)
	g.TextXAlignment = Enum.TextXAlignment.Center
	g.TextColor3 = MAU.phu
	g.Position = UDim2.fromOffset(12, 176)
	g.Text = "Đơn tự nổ thành thẻ ở góc phải trên khi đang chạy xe (15 giây để nhận). Nhận liên tiếp 5 đơn: đơn thứ 5 +10%. Chợ đơn để tự chọn: bước 3.7."
end

local function taoTabThuNhap(trang: Frame)
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 8)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = trang
	local function dong(thu: number, nhan: string): TextLabel
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, 46)
		f.BackgroundColor3 = MAU.the
		f.LayoutOrder = thu
		f.Parent = trang
		bo(f, 10)
		local a = chu(f, "Nhan", UDim2.new(0.5, -10, 1, 0), UDim2.fromOffset(12, 0), 13, false)
		a.TextColor3 = MAU.phu
		a.Text = nhan
		local b = chu(f, "GiaTri", UDim2.new(0.5, -12, 1, 0), UDim2.new(0.5, 0, 0, 0), 15, true)
		b.TextXAlignment = Enum.TextXAlignment.Right
		return b
	end
	ui.tnTien = dong(1, "💰 Số dư")
	ui.tnKm = dong(2, "🛣️ Tổng quãng đường")
	ui.tnDon = dong(3, "📦 Đơn đã giao")
	ui.tnGio = dong(4, "⏱️ Thời gian chạy")
	local g = chu(trang, "GhiChu", UDim2.new(1, 0, 0, 40), UDim2.new(), 11, false)
	g.LayoutOrder = 9
	g.TextColor3 = MAU.phu
	g.Text = "Biên nhận từng đơn và lịch sử thu nhập sẽ có khi bắt đầu nhận đơn thật."
end

local function capNhatThuNhap()
	local function so(ten: string): number
		local v = nguoiChoi:GetAttribute(ten)
		return if typeof(v) == "number" then v else 0
	end
	ui.tnTien.Text = DonVi.DinhDangTien(so("Tien"))
	ui.tnKm.Text = DonVi.DinhDangKhoangCach(so("TongKm") * 1000 / 0.28)
	ui.tnDon.Text = tostring(so("SoDonDaGiao"))
	local g = math.floor(so("TgChoi"))
	ui.tnGio.Text = string.format("%d giờ %02d phút", g // 3600, (g % 3600) // 60)
end

local function guiCaiDat(ten: string, giaTri: any)
	local r = ReplicatedStorage:FindFirstChild("Remotes")
	local dc = r and r:FindFirstChild("DoiCaiDat")
	if dc and dc:IsA("RemoteEvent") then
		dc:FireServer(ten, giaTri)
	end
end

local function taoTabCaiDat(trang: Frame)
	local c = nc :: NgCanh
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 6)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = trang
	local function dong(thu: number, nhan: string, bam: () -> ()): TextButton
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, 42)
		f.BackgroundColor3 = MAU.the
		f.LayoutOrder = thu
		f.Parent = trang
		bo(f, 10)
		local a = chu(f, "Nhan", UDim2.new(1, -120, 1, 0), UDim2.fromOffset(12, 0), 13, false)
		a.Text = nhan
		local b = nut(f, "Nut", "", UDim2.fromOffset(98, 30), UDim2.new(1, -106, 0.5, -15), MAU.nen)
		b.TextSize = 13
		b.Activated:Connect(bam)
		return b
	end
	ui.cdGa = dong(1, "🔒 Ga giới hạn (giữ đúng tốc độ phố)", function()
		c.batTatGa()
	end)
	ui.cdGoc = dong(2, "🎥 Góc nhìn", function()
		c.GD.doiGocNhin()
	end)
	ui.cdTit = dong(3, "🔔 Tiếng \"tít\" khi vượt tốc độ", function()
		guiCaiDat("TiengVuot", nguoiChoi:GetAttribute("CaiDat_TiengVuot") == false)
	end)
	ui.cdNgo = dong(4, "🏘️ Tự hạ camera khi vào ngõ", function()
		local moi = nguoiChoi:GetAttribute("CaiDat_TuDoiGocNgo") == false
		guiCaiDat("TuDoiGocNgo", moi)
		if c.GD.cam then
			c.GD.cam.tuDoiNgo = moi
		end
	end)
	ui.cdGiong = dong(5, "🗣️ Giọng đọc chỉ đường", function()
		c.giongDoc.bat = not c.giongDoc.bat
		if not c.giongDoc.bat and c.giongDoc.Im then
			c.giongDoc.Im() -- tắt thì im ngay câu đang đọc
		end
	end)
	ui.cdDung = dong(6, "🔧 Xe bị kẹt?", function()
		c.dungLaiXe()
	end)
	ui.cdDung.Text = "Dựng lại xe"
end

local function capNhatCaiDat()
	local c = nc :: NgCanh
	local function batTat(b: TextButton, bat: boolean)
		b.Text = if bat then "Bật" else "Tắt"
		b.BackgroundColor3 = if bat then Color3.fromRGB(40, 150, 90) else MAU.nen
	end
	batTat(ui.cdGa, c.GD.gaGioiHan == true)
	ui.cdGoc.Text = if c.GD.cam and c.GD.cam.TenMuc then c.GD.cam.TenMuc() else "Tự động"
	batTat(ui.cdTit, nguoiChoi:GetAttribute("CaiDat_TiengVuot") ~= false)
	batTat(ui.cdNgo, nguoiChoi:GetAttribute("CaiDat_TuDoiGocNgo") ~= false)
	batTat(ui.cdGiong, c.giongDoc.bat == true)
end

-- ===================== KHUNG ĐIỆN THOẠI =====================
local TAB = {
	{ ma = "Don", ky = "🛵", ten = "Đơn" },
	{ ma = "BanDo", ky = "🗺️", ten = "Bản đồ" },
	{ ma = "ThuNhap", ky = "💰", ten = "Thu nhập" },
	{ ma = "CaiDat", ky = "⚙️", ten = "Cài đặt" },
}

local function chonTab(ma: string)
	tabHienTai = ma
	for _, t in TAB do
		ui["trang" .. t.ma].Visible = t.ma == ma
		local b = ui["tab" .. t.ma] :: TextButton
		b.TextColor3 = if t.ma == ma then MAU.cam else MAU.phu
	end
	ui.tieuDe.Text = "Ship Phố · " .. (({ Don = "Đơn hàng", BanDo = "Bản đồ", ThuNhap = "Thu nhập", CaiDat = "Cài đặt" } :: { [string]: string })[ma] or "")
	if ma ~= "BanDo" then
		ui.thongTin.Visible = false
	end
end

-- mở / đóng điện thoại; tab = tab muốn mở (nil = giữ tab cũ)
function ShipPho.Mo(tab: string?)
	ShipPho.mo = true
	ui.dienThoai.Visible = true
	chonTab(tab or tabHienTai)
	BD.theoDoi = true
end
function ShipPho.Dong()
	ShipPho.mo = false
	ui.dienThoai.Visible = false
end
function ShipPho.BatTat()
	if ShipPho.mo then
		ShipPho.Dong()
	else
		ShipPho.Mo()
	end
end

function ShipPho.KhoiTao(c: NgCanh)
	nc = c
	-- nút 📱 (thay chỗ nút Menu cũ, góc phải trên)
	local nutDT = Instance.new("TextButton")
	nutDT.Name = "NutDienThoai"
	nutDT.AnchorPoint = Vector2.new(1, 0)
	nutDT.Position = UDim2.new(1, -12, 0, 12)
	nutDT.Size = UDim2.fromOffset(52, 40)
	nutDT.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
	nutDT.BackgroundTransparency = 0.2
	nutDT.Text = "📱"
	nutDT.TextSize = 22
	nutDT.Parent = c.gui
	bo(nutDT, 12)
	nutDT.Activated:Connect(ShipPho.BatTat)
	ui.nutDT = nutDT
	-- chấm trạng thái nhận đơn ở góc trên trái nút 📱 (vùng chạm 26 px cho dễ bấm trên điện thoại)
	local vungCham = Instance.new("TextButton")
	vungCham.Name = "ChamNhanDon"
	vungCham.Text = ""
	vungCham.BackgroundTransparency = 1
	vungCham.AnchorPoint = Vector2.new(0.5, 0.5)
	vungCham.Position = UDim2.fromOffset(2, 2)
	vungCham.Size = UDim2.fromOffset(26, 26)
	vungCham.ZIndex = 5
	vungCham.Parent = nutDT
	local cham = Instance.new("Frame")
	cham.AnchorPoint = Vector2.new(0.5, 0.5)
	cham.Position = UDim2.fromScale(0.5, 0.5)
	cham.Size = UDim2.fromOffset(14, 14)
	cham.ZIndex = 5
	cham.Parent = vungCham
	bo(cham, 7)
	local vienCham = Instance.new("UIStroke")
	vienCham.Thickness = 2
	vienCham.Color = Color3.fromRGB(22, 24, 30)
	vienCham.Parent = cham
	ui.cham = cham
	vungCham.Activated:Connect(function()
		ShipPho.DatNghi(not (c.GD.nghiDon == true))
	end)
	-- dòng nhắc dưới nút 📱
	local nhac = Instance.new("TextLabel")
	nhac.Name = "NhacNhanDon"
	nhac.AnchorPoint = Vector2.new(1, 0)
	nhac.Position = UDim2.new(1, -12, 0, 58)
	nhac.Size = UDim2.fromOffset(0, 26)
	nhac.AutomaticSize = Enum.AutomaticSize.X
	nhac.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
	nhac.BackgroundTransparency = 0.15
	nhac.TextColor3 = Color3.new(1, 1, 1)
	nhac.Font = Enum.Font.GothamMedium
	nhac.TextSize = 13
	nhac.Visible = false
	nhac.ZIndex = 35
	nhac.Parent = c.gui
	bo(nhac, 8)
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	dem.Parent = nhac
	ui.nhac = nhac
	-- máy tính: phím M mở / đóng điện thoại; tay cầm: nút Select
	game:GetService("ContextActionService"):BindAction("ShipPho_MoDienThoai", function(_, tt: Enum.UserInputState): Enum.ContextActionResult
		if tt == Enum.UserInputState.Begin then
			ShipPho.BatTat()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.M, Enum.KeyCode.ButtonSelect)

	-- điện thoại dọc bên phải
	local dt = Instance.new("Frame")
	dt.Name = "DienThoai"
	dt.AnchorPoint = Vector2.new(1, 1)
	dt.Position = UDim2.new(1, -12, 1, -12) -- góc phải dưới, chừa hàng nút 📱 / Lên xe ở trên
	dt.Size = UDim2.fromScale(0.5, 0.78) -- khung tối đa; tỉ lệ dọc 0,62 tự co theo chiều cao màn hình
	dt.BackgroundColor3 = MAU.nen
	dt.Visible = false
	dt.ZIndex = 40
	dt.Parent = c.gui
	bo(dt, 22)
	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = 0.62
	ar.DominantAxis = Enum.DominantAxis.Height
	ar.Parent = dt
	local vien = Instance.new("UIStroke")
	vien.Thickness = 3
	vien.Color = Color3.fromRGB(60, 64, 76)
	vien.Parent = dt
	ui.dienThoai = dt
	-- đầu: tên app + nút đóng
	local tieuDe = chu(dt, "TieuDe", UDim2.new(1, -60, 0, 34), UDim2.fromOffset(14, 6), 14, true)
	ui.tieuDe = tieuDe
	local dong = nut(dt, "Dong", "×", UDim2.fromOffset(30, 26), UDim2.new(1, -40, 0, 10), MAU.the)
	dong.Activated:Connect(ShipPho.Dong)
	-- thân: các trang
	local than = Instance.new("Frame")
	than.Name = "Than"
	than.BackgroundTransparency = 1
	than.Position = UDim2.fromOffset(8, 42)
	than.Size = UDim2.new(1, -16, 1, -98)
	than.Parent = dt
	for _, t in TAB do
		local trang = Instance.new("Frame")
		trang.Name = t.ma
		trang.BackgroundTransparency = 1
		trang.Size = UDim2.fromScale(1, 1)
		trang.Visible = false
		trang.Parent = than
		ui["trang" .. t.ma] = trang
	end
	taoTabDon(ui.trangDon)
	taoTabBanDo(ui.trangBanDo)
	taoTabThuNhap(ui.trangThuNhap)
	taoTabCaiDat(ui.trangCaiDat)
	-- thanh tab dưới đáy
	local thanh = Instance.new("Frame")
	thanh.Name = "ThanhTab"
	thanh.AnchorPoint = Vector2.new(0, 1)
	thanh.Position = UDim2.new(0, 8, 1, -8)
	thanh.Size = UDim2.new(1, -16, 0, 46)
	thanh.BackgroundColor3 = MAU.the
	thanh.Parent = dt
	bo(thanh, 14)
	for i, t in TAB do
		local b = Instance.new("TextButton")
		b.Name = "Tab" .. t.ma
		b.BackgroundTransparency = 1
		b.Size = UDim2.new(0.25, 0, 1, 0)
		b.Position = UDim2.fromScale((i - 1) * 0.25, 0)
		b.Text = t.ky .. "\n" .. t.ten
		b.TextSize = 11
		b.Font = Enum.Font.GothamBold
		b.TextColor3 = MAU.phu
		b.Parent = thanh
		b.Activated:Connect(function()
			chonTab(t.ma)
		end)
		ui["tab" .. t.ma] = b
	end
	chonTab("BanDo")
	veTrangThaiNhanDon() -- vào game: mặc định đang nhận đơn (chấm xanh)

	-- cập nhật khi điện thoại đang mở
	RunService.RenderStepped:Connect(function()
		if not ShipPho.mo then
			return
		end
		if tabHienTai == "BanDo" then
			capNhatBanDo()
		elseif tabHienTai == "ThuNhap" then
			capNhatThuNhap()
		elseif tabHienTai == "CaiDat" then
			capNhatCaiDat()
		end
	end)
end

return ShipPho
