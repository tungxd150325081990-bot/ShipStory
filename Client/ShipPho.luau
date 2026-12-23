--!strict
-- ShipPho (ModuleScript, StarterPlayerScripts/Client) — bước 3.5 (#87): app "Ship Phố" trên điện thoại của shipper
-- Khung điện thoại dọc ở bên phải màn hình (vẫn thấy phố), 5 tab:
--   🛵 Đơn      — thẻ đơn đầy đủ khi đang có đơn (#96), công tắc nhận đơn.
--   🏪 Chợ đơn  — danh sách ~5 đơn riêng của mình để tự chọn (#97); server giữ danh sách, client chỉ gửi mã đơn.
--                5.5: mỗi dòng có ô mô hình 3D nhỏ của món (Shared/IconHang).
--   🗺️ Bản đồ   — bản đồ Khu 1: kéo để di chuyển, chụm 2 ngón / lăn chuột để phóng to; mũi tên vị trí, 🛵 chỗ xe đỗ,
--                tuyến chỉ đường + ghim 📦 / 🏠; chạm biểu tượng để xem tên + địa chỉ (không đặt điểm đến, #64).
--                Nền: 4 ô ảnh vẽ sẵn nếu đã có trong Shared/MaTaiNguyen (#42), chưa có thì vẽ bằng nét.
--   💰 Thu nhập — lần chơi này (thực nhận, đơn, xăng, tỉ lệ nhận đơn), ví + lịch sử ví, 20 biên nhận gần nhất,
--                từ trước tới nay (bước 3.9, #102: module Client/ThuNhap, số liệu do server gửi).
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
local NgoCut = require(Shared:WaitForChild("NgoCut") :: ModuleScript) :: any -- 4.4 (#127): ngõ cụt đã biết
local TimDuongSP = require(Shared:WaitForChild("TimDuong") :: ModuleScript) :: any
local ThuNhap = require(script.Parent:WaitForChild("ThuNhap") :: ModuleScript) :: any -- 3.9: tab 💰 Thu nhập
local IconHang = require(Shared:WaitForChild("IconHang") :: ModuleScript) :: any -- 5.5: icon 3D món ở chợ đơn

local nguoiChoi = Players.LocalPlayer

type DiemTuyen = { p: Vector2, ten: string }
type NgCanh = {
	gui: ScreenGui,
	GD: any, -- GD.gaGioiHan, GD.doiGocNhin(), GD.cam, GD.tuyenDoi, GD.quangDaDi
	ho: { number }, -- đường bờ Hồ Gươm (x1, z1, x2, z2…)
	layViTri: () -> (Vector3, number), -- vị trí người / xe và hướng (radian, cùng quy ước xe: trước = (-sin, -cos))
	layTuyen: () -> ({ DiemTuyen }, Vector2?, string), -- tuyến chỉ đường, điểm đến, ký hiệu 📦 / 🏠
	batTatGa: () -> (),
	dungLaiXe: () -> (),
	giongDoc: any,
}

local ShipPho = {}
ShipPho.KhiThuMua = nil :: (() -> ())? -- #120: Client/ChoXeCu gắn vào (mở bảng thu mua xe tận nơi)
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

-- đặt lại vị trí / độ dài 1 nét đã có (dùng khi cắt bớt đoạn tuyến đã đi)
local function datNet(f: Frame, x1: number, y1: number, x2: number, y2: number, day: number)
	local dx, dy = x2 - x1, y2 - y1
	f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
	f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + day * 0.6, day)
	f.Rotation = math.deg(math.atan2(dy, dx))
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
	doanTuyen = {} :: { { vien: Frame, loi: Frame, a: Vector2, b: Vector2, s0: number, s1: number } },
	sDaVe = -1, -- quãng đã đi lúc cắt tuyến lần trước
	-- bản đồ xoay theo hướng nhìn, giống hệt bản đồ nhỏ (#95): phía trước luôn ở trên
	goc = 0, -- radian, cùng quy ước bản đồ nhỏ (xoay theo chiều kim đồng hồ)
	gocChu = 999, -- góc (độ) lúc lật tên phố lần trước
	nhanPho = {} :: { { t: TextLabel, g0: number } },
	diem = {} :: { { b: TextButton, x: number, z: number } },
}

-- xoay 1 véc-tơ trên màn hình theo góc bản đồ
local function xoay(dx: number, dy: number): (number, number)
	local c, sn = math.cos(BD.goc), math.sin(BD.goc)
	return dx * c - dy * sn, dx * sn + dy * c
end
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
		return "📝"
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
			t.Size = UDim2.fromOffset(200, 12) -- Sửa 11/12 (soát lại): chữ 7 → 9 (điện thoại chỉ còn ~6–8 px), khung rộng theo
			t.Rotation = goc
			t.BackgroundTransparency = 1
			t.Text = ten
			t.TextSize = 9
			t.Font = Enum.Font.GothamMedium
			t.TextColor3 = Color3.new(1, 1, 1)
			t.TextStrokeTransparency = 0.3
			t.ZIndex = 4
			t.Parent = to
			table.insert(BD.nhanPho, { t = t, g0 = goc })
		end
	end
end

-- biểu tượng điểm nằm ở lớp riêng KHÔNG xoay (luôn đứng thẳng, chạm đúng chỗ); vị trí đặt lại khi bản đồ dịch / xoay
local function veDiem(lop: Frame)
	for _, d in DiemKhu1.diem do
		local ky = kyHieuDiem(d)
		if ky then
			local b = Instance.new("TextButton")
			b.Name = "Diem" .. d[1]
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Size = UDim2.fromOffset(11, 11)
			b.BackgroundColor3 = Color3.new(1, 1, 1)
			b.BackgroundTransparency = 0.1
			b.Text = ky
			b.TextSize = 9 -- Sửa 11/12 (soát lại): 7 → 9 (datDiem đặt lại theo mức phóng, tối thiểu 9)
			b.ZIndex = 5
			b.AutoButtonColor = false
			b.Parent = lop
			bo(b, 6)
			table.insert(BD.diem, { b = b, x = d[6], z = d[7] })
			b.Activated:Connect(function()
				ui.thongTin.Text = string.format("%s %s · %s", ky, tostring(d[3]), tostring(d[12] or ""))
				local phong = nguoiChoi:GetAttribute("Phong") -- #131: chạm 🏠 nhà trọ thì ghi luôn phòng của mình
				if ky == "🏠" and typeof(phong) == "number" then
					ui.thongTin.Text ..= string.format(" · 🚪 Phòng của bạn: %d (tầng %d)", phong, phong // 100)
				end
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
	-- nhớ từng đoạn + quãng tích lũy để ẩn phần đã đi (giống bản đồ nhỏ, #77)
	table.clear(BD.doanTuyen)
	BD.sDaVe = -1
	local sTich = 0
	for k = 1, #tuyen - 1 do
		local a, b = tuyen[k].p, tuyen[k + 1].p
		local x1, y1 = px(a.X, a.Y)
		local x2, y2 = px(b.X, b.Y)
		local dai = (b - a).Magnitude
		table.insert(BD.doanTuyen, {
			vien = net(noi, x1, y1, x2, y2, 7, Color3.new(1, 1, 1), 6),
			loi = net(noi, x1, y1, x2, y2, 4.5, MAU.xanh, 7),
			a = a,
			b = b,
			s0 = sTich,
			s1 = sTich + dai,
		})
		sTich += dai
	end
	if diemDen then
		ui.ghimDen.Text = kyHieu
		ui.ghimDen:SetAttribute("X", diemDen.X)
		ui.ghimDen:SetAttribute("Z", diemDen.Y)
		ui.ghimDen.Visible = true
	end
end

-- ẩn phần tuyến đã đi qua: chỉ còn đoạn từ chỗ xe tới điểm đến
local function catTuyenDaDi(sDaDi: number)
	if math.abs(sDaDi - BD.sDaVe) < 1 then
		return -- xê dịch chưa tới 1 stud thì thôi, đỡ tốn máy
	end
	BD.sDaVe = sDaDi
	for _, d in BD.doanTuyen do
		if d.s1 <= sDaDi then
			d.vien.Visible, d.loi.Visible = false, false
		else
			d.vien.Visible, d.loi.Visible = true, true
			local a = d.a
			if d.s0 < sDaDi and d.s1 > d.s0 then -- đoạn đang đi: bắt đầu từ chỗ xe
				a = d.a + (d.b - d.a) * ((sDaDi - d.s0) / (d.s1 - d.s0))
			end
			local x1, y1 = px(a.X, a.Y)
			local x2, y2 = px(d.b.X, d.b.Y)
			datNet(d.vien, x1, y1, x2, y2, 7)
			datNet(d.loi, x1, y1, x2, y2, 4.5)
		end
	end
end

-- đặt tờ bản đồ sao cho điểm `BD.tam` nằm giữa khung
-- toạ độ thế giới → độ lệch (px) so với giữa khung, đã xoay theo bản đồ
local function lechKhung(x: number, z: number): (number, number)
	local ax, ay = px(x, z)
	local tx, ty = px(BD.tam.X, BD.tam.Y)
	return xoay((ax - tx) * BD.zoom, (ay - ty) * BD.zoom)
end

-- toạ độ thế giới → vị trí trong khung (cho các dấu không xoay: mũi tên, 🛵, ghim, điểm)
local function lenKhung(x: number, z: number): UDim2
	local dx, dy = lechKhung(x, z)
	return UDim2.new(0.5, dx, 0.5, dy)
end

-- tên phố: lật 180° khi bản đồ xoay làm chữ bị ngược
local function latTenPho()
	local gd = math.deg(BD.goc)
	local lech = (gd - BD.gocChu + 180) % 360 - 180
	if math.abs(lech) < 4 then
		return
	end
	BD.gocChu = gd
	for _, n in BD.nhanPho do
		local r = (n.g0 + gd + 180) % 360 - 180
		n.t.Rotation = if r > 90 or r < -90 then n.g0 + 180 else n.g0
	end
end

-- đặt lại biểu tượng điểm (chỉ hiện điểm nằm trong khung)
local function datDiem()
	local kt = ui.khungBD.AbsoluteSize
	local nuaX, nuaY = kt.X / 2 + 10, kt.Y / 2 + 10
	local co = math.clamp(11 * BD.zoom, 13, 22)
	for _, d in BD.diem do
		local dx, dy = lechKhung(d.x, d.z)
		local trong = math.abs(dx) < nuaX and math.abs(dy) < nuaY
		d.b.Visible = trong
		if trong then
			d.b.Position = UDim2.new(0.5, dx, 0.5, dy)
			d.b.Size = UDim2.fromOffset(co, co)
			d.b.TextSize = math.max(co * 0.64, 9) -- Sửa 11/12 (soát lại): biểu tượng không nhỏ dưới 9
		end
	end
end

local daDat = { x = math.huge, y = math.huge, z = 0, g = 999 }
local function datViTriTo()
	local tx, ty = px(BD.tam.X, BD.tam.Y)
	-- chỉ đổi khi thật sự xê dịch / xoay (tờ bản đồ có vài nghìn nét, đặt lại mỗi khung hình thì tốn máy điện thoại)
	if math.abs(tx - daDat.x) > 0.2 or math.abs(ty - daDat.y) > 0.2 or BD.zoom ~= daDat.z or math.abs(BD.goc - daDat.g) > 0.003 then
		daDat.x, daDat.y, daDat.z, daDat.g = tx, ty, BD.zoom, BD.goc
		-- "tờ bản đồ" nằm trong khung xoay (cỡ 0, đặt giữa khung): điểm tam trùng giữa khung, xoay quanh giữa khung
		ui.to.Position = UDim2.fromOffset(-tx * BD.zoom, -ty * BD.zoom)
		ui.scale.Scale = BD.zoom
		ui.xoay.Rotation = math.deg(BD.goc)
		ui.kimBac.Rotation = math.deg(BD.goc)
		latTenPho()
		datDiem()
	end
end

local CAO_DAI = 52 -- chiều cao dải đơn gọn trên đầu tab Bản đồ (#96)
local function taoTabBanDo(trang: Frame)
	local dai = Instance.new("Frame") -- LaiThuXe đặt thẻ đơn gọn vào đây khi đang chạy đơn
	dai.Name = "DaiDon"
	dai.Size = UDim2.new(1, 0, 0, CAO_DAI - 6)
	dai.BackgroundTransparency = 1
	dai.Visible = false
	dai.Parent = trang
	ui.daiDon = dai
	local khung = Instance.new("Frame")
	khung.Name = "BanDo"
	khung.Size = UDim2.fromScale(1, 1)
	khung.BackgroundColor3 = MAU.dat
	khung.ClipsDescendants = true
	-- Sửa 13/12 (🟠7 mới): Active = true → kéo / cuộn / chụm trên bản đồ được đánh dấu "đã xử lý" (gameProcessed),
	-- camera xe (LaiThuXe kéo nhìn quanh, CameraXe chụm / cuộn zoom) bỏ qua. Bản đồ vẫn tự nghe input như cũ.
	khung.Active = true
	khung.Parent = trang
	bo(khung, 12)
	-- khung xoay: cỡ 0, đặt đúng giữa khung → xoay quanh giữa khung (#95)
	local khungXoay = Instance.new("Frame")
	khungXoay.Name = "Xoay"
	khungXoay.AnchorPoint = Vector2.new(0.5, 0.5)
	khungXoay.Position = UDim2.fromScale(0.5, 0.5)
	khungXoay.Size = UDim2.fromOffset(0, 0)
	khungXoay.BackgroundTransparency = 1
	khungXoay.ZIndex = 1
	khungXoay.Parent = khung
	local to = Instance.new("Frame") -- "tờ bản đồ" (phóng to bằng UIScale)
	to.Name = "To"
	to.BackgroundTransparency = 1
	to.Size = UDim2.fromOffset((maxX - minX) * TI_LE, (maxZ - minZ) * TI_LE)
	to.Parent = khungXoay
	local sc = Instance.new("UIScale")
	sc.Parent = to
	-- lớp biểu tượng điểm: không xoay
	local lopDiem = Instance.new("Frame")
	lopDiem.Name = "LopDiem"
	lopDiem.Size = UDim2.fromScale(1, 1)
	lopDiem.BackgroundTransparency = 1
	lopDiem.ZIndex = 5
	lopDiem.Parent = khung
	ui.khungBD, ui.to, ui.scale, ui.xoay, ui.lopDiem = khung, to, sc, khungXoay, lopDiem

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
	-- 4.2 (#125): điểm nghẽn gây tắc (🚦 cao điểm / 🚚 xe tải / 🏫 tan trường)
	ui.dauTac = {}
	for i = 1, 16 do
		ui.dauTac[i] = dau("Nghen" .. i, "🚦", 20, 18)
	end
	-- 4.4 (#127): ⛔ ở cuối các ngõ cụt đã biết
	ui.dauNgo = {}
	for i = 1, NgoCut.TONG do
		ui.dauNgo[i] = dau("NgoCut" .. i, "⛔", 18, 17)
	end
	-- mũi tên vị trí (giống chấm GPS bản đồ nhỏ)
	local toi = Instance.new("Frame")
	toi.Name = "ToiODay"
	toi.AnchorPoint = Vector2.new(0.5, 0.5)
	toi.Size = UDim2.fromOffset(28, 28)
	toi.BackgroundColor3 = Color3.new(1, 1, 1)
	toi.ZIndex = 21
	toi.Parent = khung
	bo(toi, 14)
	-- quầng sáng xanh mờ quanh mũi tên (giống bản đồ nhỏ); để ngang hàng với mũi tên
	-- vì ZIndexBehavior = Sibling: để làm con thì quầng sẽ đè lên nền trắng
	local quang = Instance.new("Frame")
	quang.Name = "QuangToiODay"
	quang.AnchorPoint = Vector2.new(0.5, 0.5)
	quang.Size = UDim2.fromOffset(48, 48)
	quang.BackgroundColor3 = MAU.xanh
	quang.BackgroundTransparency = 0.72
	quang.ZIndex = 20
	quang.Parent = khung
	bo(quang, 24)
	ui.quang = quang
	local mui = Instance.new("TextLabel")
	mui.Size = UDim2.fromScale(1, 1)
	mui.Position = UDim2.fromOffset(0, -1)
	mui.BackgroundTransparency = 1
	mui.Text = "▲"
	mui.TextColor3 = MAU.xanh
	mui.TextSize = 19
	mui.Font = Enum.Font.GothamBlack
	mui.ZIndex = 22
	mui.Parent = toi
	ui.toi = toi

	-- kim chỉ Bắc: bản đồ xoay theo hướng nhìn nên kim xoay theo (giống kim đỏ của bản đồ nhỏ)
	local bac = Instance.new("Frame")
	bac.Name = "KimBac"
	bac.Size = UDim2.fromOffset(36, 36)
	bac.Position = UDim2.fromOffset(8, 8)
	bac.BackgroundColor3 = MAU.nen
	bac.BackgroundTransparency = 0.15
	bac.ZIndex = 30
	bac.Parent = khung
	bo(bac, 18)
	local kim = Instance.new("Frame") -- phần xoay: ▲ B luôn chỉ về hướng Bắc
	kim.Name = "Kim"
	kim.Size = UDim2.fromScale(1, 1)
	kim.BackgroundTransparency = 1
	kim.ZIndex = 31
	kim.Parent = bac
	ui.kimBac = kim
	local bacMui = chu(kim, "Mui", UDim2.new(1, 0, 0, 16), UDim2.fromOffset(0, 1), 14, true)
	bacMui.Text = "▲"
	bacMui.TextColor3 = Color3.fromRGB(235, 64, 52)
	bacMui.TextXAlignment = Enum.TextXAlignment.Center
	bacMui.ZIndex = 31
	local bacChu = chu(kim, "Chu", UDim2.new(1, 0, 0, 16), UDim2.fromOffset(0, 16), 13, true)
	bacChu.Text = "B"
	bacChu.TextColor3 = Color3.fromRGB(235, 64, 52)
	bacChu.TextXAlignment = Enum.TextXAlignment.Center
	bacChu.ZIndex = 31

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
				-- màn hình đang xoay theo BD.goc: xoay ngược độ dời về hướng thế giới
				local c, sn = math.cos(BD.goc), math.sin(BD.goc)
				BD.tam -= Vector2.new(d.X * c + d.Y * sn, -d.X * sn + d.Y * c) / (TI_LE * BD.zoom)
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

-- 4.2 (#125): tô đoạn Đông / Tắc / Tắc cứng lên tờ bản đồ (dưới tuyến chỉ đường) + ghim điểm nghẽn
local khoaTac = ""
local function veTac()
	local c = nc :: NgCanh
	local tac = c.GD.tac
	if not tac then
		return
	end
	local ve = tac.DoanVe()
	local khoa = tac.PhienBan() .. "|" .. #ve .. "|" .. (if #ve > 0 then ve[1][1] .. "," .. ve[#ve][5] else "")
	if khoa ~= khoaTac then
		khoaTac = khoa
		local cu = ui.to:FindFirstChild("Tac")
		if cu then
			cu:Destroy()
		end
		local noi = Instance.new("Folder")
		noi.Name = "Tac"
		noi.Parent = ui.to
		for _, n in ve do
			local x1, y1 = px(n[1], n[2])
			local x2, y2 = px(n[3], n[4])
			net(noi, x1, y1, x2, y2, 3, tac.MAU[n[5]] or tac.MAU[1], 5)
		end
	end
	local ds = tac.DiemNghen()
	for i, d in ui.dauTac do
		local n = ds[i]
		d.Visible = n ~= nil
		if n then
			d.Text = tac.ICON_NGHEN[n.loai] or "⚠️"
			d.Position = lenKhung(n.x, n.z)
		end
	end
end

-- 4.4 (#127): ngõ cụt đã biết — nét gạch đỏ dọc lòng ngõ + ⛔ ở cuối ngõ (đánh dấu vĩnh viễn, server gửi qua Attribute)
local khoaNgo: string? = nil
local function veNgoCut()
	local chuoi = nguoiChoi:GetAttribute("NgoCutDaBiet")
	local biet = NgoCut.DocDaBiet(chuoi)
	local khoa = if typeof(chuoi) == "string" then chuoi else ""
	if khoa ~= khoaNgo then
		khoaNgo = khoa
		local cu = ui.to:FindFirstChild("NgoCut")
		if cu then
			cu:Destroy()
		end
		local noi = Instance.new("Folder")
		noi.Name = "NgoCut"
		noi.Parent = ui.to
		for _, n in NgoCut.DS do
			if biet[n.ma] then
				local ds = TimDuongSP.DiemDoan[n.doan]
				for k = 1, #ds - 1 do
					local a, b = ds[k], ds[k + 1]
					local L = (b - a).Magnitude
					local so = math.max(1, math.floor(L / 9))
					for j = 0, so - 1, 2 do -- nét gạch: vẽ 1 khúc, chừa 1 khúc
						local p1, p2 = a:Lerp(b, j / so), a:Lerp(b, math.min(1, (j + 1) / so))
						local x1, y1 = px(p1.X, p1.Y)
						local x2, y2 = px(p2.X, p2.Y)
						net(noi, x1, y1, x2, y2, 3, Color3.fromRGB(200, 50, 45), 6)
					end
				end
			end
		end
	end
	for i, n in NgoCut.DS do
		local d = ui.dauNgo[i]
		if d then
			d.Visible = biet[n.ma] == true
			if d.Visible then
				d.Position = lenKhung(n.cuoi.X, n.cuoi.Y)
			end
		end
	end
end

local function capNhatBanDo()
	local c = nc :: NgCanh
	if not BD.daVe then
		BD.daVe = true
		veNen(ui.to)
		veDiem(ui.lopDiem)
	end
	local viTri, huong = c.layViTri()
	if BD.theoDoi then
		BD.tam = Vector2.new(viTri.X, viTri.Z)
	end
	-- cùng góc xoay với bản đồ nhỏ (theo hướng camera) → 2 bản đồ luôn cùng chiều
	BD.goc = c.GD.gocBanDoNho or huong
	datViTriTo()
	ui.toi.Position = lenKhung(viTri.X, viTri.Z)
	ui.quang.Position = ui.toi.Position
	ui.toi.Rotation = math.deg(BD.goc - huong) -- thường ≈ 0: mũi tên chỉ lên trên như bản đồ nhỏ
	-- tuyến: vẽ lại khi có tuyến mới / tuyến bị hủy
	local tuyenDoi = c.GD.tuyenDoi or 0
	local tuyen = c.layTuyen()
	if tuyenDoi ~= BD.tuyenDoi or (#tuyen < 2) ~= (BD.soDiemTuyen < 2) then
		BD.tuyenDoi = tuyenDoi
		veTuyen()
	end
	catTuyenDaDi(c.GD.quangDaDi or 0)
	veNgoCut()
	if ui.ghimDen.Visible then
		ui.ghimDen.Position = lenKhung(ui.ghimDen:GetAttribute("X") or 0, ui.ghimDen:GetAttribute("Z") or 0)
	end
	veTac()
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
	g.Text = "Đang chạy xe thì đơn tự nổ (15 giây để nhận): hiện ngay trong app nếu đang mở, hoặc thẻ ở góc phải trên. Nhận liên tiếp 5 đơn: đơn thứ 5 +10%."
	ui.donTrong, ui.donGhiChu = t, g
	-- chỗ đặt thẻ đơn đầy đủ khi đang mở app (LaiThuXe chuyển thẻ vào đây, #96)
	local o = Instance.new("ScrollingFrame")
	o.Name = "ODon"
	o.Position = UDim2.fromOffset(0, 50)
	o.Size = UDim2.new(1, 0, 1, -50)
	o.BackgroundTransparency = 1
	o.BorderSizePixel = 0
	o.ScrollBarThickness = 3
	o.ScrollingDirection = Enum.ScrollingDirection.Y
	o.CanvasSize = UDim2.new()
	o.AutomaticCanvasSize = Enum.AutomaticSize.Y
	o.Parent = trang
	ui.oDon = o
end

local function guiCaiDat(ten: string, giaTri: any)
	local r = ReplicatedStorage:FindFirstChild("Remotes")
	local dc = r and r:FindFirstChild("DoiCaiDat")
	if dc and dc:IsA("RemoteEvent") then
		dc:FireServer(ten, giaTri)
	end
end

local function taoTabCaiDat(trangGoc: Frame)
	local c = nc :: NgCanh
	-- #120: trang cài đặt cuộn được (thêm dòng "Thu mua xe tận nơi" thì không còn vừa màn hình điện thoại)
	local trang = Instance.new("ScrollingFrame")
	trang.Name = "Cuon"
	trang.Size = UDim2.fromScale(1, 1)
	trang.BackgroundTransparency = 1
	trang.BorderSizePixel = 0
	trang.ScrollBarThickness = 3
	trang.ScrollingDirection = Enum.ScrollingDirection.Y
	trang.CanvasSize = UDim2.new()
	trang.AutomaticCanvasSize = Enum.AutomaticSize.Y
	trang.Parent = trangGoc
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 6)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = trang
	local function dong(thu: number, nhan: string, bam: () -> ()): TextButton
		-- Sửa 11/12 (soát lại): dòng tự cao theo chữ (tối thiểu 42). Trước đây nhãn dài xuống 3–4 dòng trên điện thoại
		-- ngang mà khung cố định 42 → chữ tràn đè sang dòng dưới.
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, 42)
		f.AutomaticSize = Enum.AutomaticSize.Y
		f.BackgroundColor3 = MAU.the
		f.LayoutOrder = thu
		f.Parent = trang
		bo(f, 10)
		local a = chu(f, "Nhan", UDim2.new(1, -120, 0, 42), UDim2.fromOffset(12, 0), 13, false)
		a.AutomaticSize = Enum.AutomaticSize.Y
		local dem = Instance.new("UIPadding")
		dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 6), UDim.new(0, 6)
		dem.Parent = a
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
	-- #120: gọi Chú Tư thu mua xe tận nơi (80% giá chợ, không mặc cả)
	local thuMua = dong(7, "📞 Thu mua xe tận nơi (80% giá chợ)", function()
		local f = ShipPho.KhiThuMua
		if f then
			ShipPho.Dong()
			f()
		end
	end)
	thuMua.Text = "Gọi Chú Tư"
	thuMua.BackgroundColor3 = Color3.fromRGB(150, 60, 50)
	-- 4.9 (#136): thẻ bằng lái (đầu trang cài đặt)
	ui.cdBang = dong(0, "📄 Bằng lái A1", function()
		if nguoiChoi:GetAttribute("BangA1") ~= true then
			ShipPho.Nhac("📝 Thi bằng A1 ở trung tâm sát hạch, bãi xe Trần Nhật Duật (lệ phí 50.000đ)")
		end
	end)

	-- Sửa 11/12 (soát lại): màn "Giới thiệu / Ghi công" (credits) — bắt buộc ghi công dữ liệu bản đồ OpenStreetMap (ODbL)
	-- và giọng đọc Piper vi_VN-vais1000-medium (CC BY 4.0, xem Shared/MaTaiNguyen). Chỉ chữ, không có đường link.
	local gt = Instance.new("Frame")
	gt.Name = "GioiThieu"
	gt.Size = UDim2.fromScale(1, 1)
	gt.BackgroundColor3 = MAU.nen
	gt.BorderSizePixel = 0
	gt.Active = true -- chặn chạm xuyên xuống các nút cài đặt bên dưới
	gt.ZIndex = 2
	gt.Visible = false
	gt.Parent = trangGoc
	local quayLai = nut(gt, "QuayLai", "‹ Quay lại", UDim2.fromOffset(98, 30), UDim2.fromOffset(0, 4), MAU.the)
	quayLai.TextSize = 13
	quayLai.ZIndex = 3
	local tdGt = chu(gt, "TieuDe", UDim2.new(1, -110, 0, 30), UDim2.fromOffset(108, 4), 14, true)
	tdGt.Text = "Giới thiệu / Ghi công"
	tdGt.ZIndex = 3
	local cuonGt = Instance.new("ScrollingFrame")
	cuonGt.Name = "Cuon"
	cuonGt.Position = UDim2.fromOffset(0, 42)
	cuonGt.Size = UDim2.new(1, 0, 1, -42)
	cuonGt.BackgroundTransparency = 1
	cuonGt.BorderSizePixel = 0
	cuonGt.ScrollBarThickness = 3
	cuonGt.ScrollingDirection = Enum.ScrollingDirection.Y
	cuonGt.CanvasSize = UDim2.new()
	cuonGt.AutomaticCanvasSize = Enum.AutomaticSize.Y
	cuonGt.ZIndex = 3
	cuonGt.Parent = gt
	local dsGt = Instance.new("UIListLayout")
	dsGt.Padding = UDim.new(0, 6)
	dsGt.SortOrder = Enum.SortOrder.LayoutOrder
	dsGt.Parent = cuonGt
	for i, noiDung in {
		"🛵 <b>ShipStory</b> — trò chơi hư cấu, tên quán và nhân vật là tưởng tượng.",
		"🗺️ Dữ liệu bản đồ © OpenStreetMap contributors (giấy phép ODbL).",
		"🗣️ Giọng đọc chỉ đường, Đài Giao thông Phố và tiếng rao: Piper TTS, mô hình vi_VN-vais1000-medium (dữ liệu VAIS-1000, giấy phép CC BY 4.0).",
		"🔊 Âm thanh hiệu ứng: Pro Sound Effects (thư viện âm thanh của Roblox).", -- 5.7 (#155)
	} do
		local the = Instance.new("Frame")
		the.Name = "Muc" .. i
		the.Size = UDim2.new(1, -4, 0, 0)
		the.AutomaticSize = Enum.AutomaticSize.Y
		the.BackgroundColor3 = MAU.the
		the.LayoutOrder = i
		the.ZIndex = 3
		the.Parent = cuonGt
		bo(the, 10)
		local dongGt = chu(the, "Chu", UDim2.new(1, 0, 0, 0), UDim2.new(), 13, false)
		dongGt.AutomaticSize = Enum.AutomaticSize.Y
		dongGt.RichText = true
		dongGt.ZIndex = 3
		dongGt.Text = noiDung
		local demGt = Instance.new("UIPadding")
		demGt.PaddingLeft, demGt.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
		demGt.PaddingTop, demGt.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
		demGt.Parent = dongGt
	end
	quayLai.Activated:Connect(function()
		gt.Visible = false
		trang.Visible = true
	end)
	-- Sửa 13/12 (🟠8 mới): chỉnh mật độ xe NPC + hiệu ứng mưa (trước đây hồ sơ có "HieuUng" nhưng không có chỗ chỉnh)
	ui.cdHieuUng = dong(8, "🚦 Mật độ xe & hiệu ứng (Thấp nhẹ máy hơn)", function()
		local thuTu = { "TuDong", "Thap", "Vua", "Cao" }
		local v = nguoiChoi:GetAttribute("CaiDat_HieuUng")
		local k = table.find(thuTu, if typeof(v) == "string" then v else "TuDong") or 1
		guiCaiDat("HieuUng", thuTu[k % #thuTu + 1])
	end)
	-- 5.7 (#155): 3 mức âm lượng, bấm để đổi 100% → 75% → 50% → 25% → Tắt (server kiểm tra rồi lưu vào hồ sơ)
	local AmThanhChung = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AmThanhChung") :: ModuleScript) :: any
	ui.cdAm = {}
	for i, tenNhom in { "Xe", "Pho", "Giong" } do
		local info = AmThanhChung.NHOM[tenNhom]
		ui.cdAm[info.caiDat] = dong(9 + i, info.nhan, function()
			local muc = AmThanhChung.MUC_AM_LUONG
			local v = nguoiChoi:GetAttribute("CaiDat_" .. info.caiDat)
			local k = table.find(muc, if typeof(v) == "number" then v else 100) or 1
			guiCaiDat(info.caiDat, muc[k % #muc + 1])
		end)
	end
	local xemGt = dong(13, "ℹ️ Giới thiệu / Ghi công", function()
		trang.Visible = false
		gt.Visible = true
		cuonGt.CanvasPosition = Vector2.zero
	end)
	xemGt.Text = "Xem"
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
	local hu = nguoiChoi:GetAttribute("CaiDat_HieuUng")
	ui.cdHieuUng.Text = (({ Thap = "Thấp", Vua = "Vừa", Cao = "Cao" } :: { [string]: string })[if typeof(hu) == "string" then hu else ""])
		or (if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then "Tự động · Thấp" else "Tự động · Vừa")
	if ui.cdAm then -- 5.7 (#155): mức âm lượng
		for ten, b in ui.cdAm :: { [string]: TextButton } do
			local v = nguoiChoi:GetAttribute("CaiDat_" .. ten)
			local muc = if typeof(v) == "number" then v else 100
			b.Text = if muc <= 0 then "Tắt" else (muc .. "%")
			b.BackgroundColor3 = if muc <= 0 then MAU.nen else Color3.fromRGB(40, 150, 90)
		end
	end
	local coBang = nguoiChoi:GetAttribute("BangA1") == true
	ui.cdBang.Text = if coBang then "✅ Đã có" else "Chưa có"
	ui.cdBang.BackgroundColor3 = if coBang then Color3.fromRGB(40, 150, 90) else MAU.nen
end

-- ===================== CHỢ ĐƠN (#97) =====================
-- Server giữ ~5 đơn riêng cho mỗi người (sống ~3 phút). Mở tab thì xin danh sách; hết hạn thì xin lại.
-- Bấm "Nhận" chỉ gửi mã đơn; server kiểm tra (còn hạn, đúng của mình, chưa chạy đơn khác) rồi mới giao đơn.
local CHO = {
	ds = {} :: { { [string]: any } }, -- gói đơn server gửi
	luc = 0, -- os.clock() lúc nhận danh sách
	hang = {} :: { [string]: { khung: Frame, d1: TextLabel, d2: TextLabel, d3: TextLabel, gio: TextLabel, nut: TextButton } },
	xinDen = 0, -- chặn xin dồn
	choNhan = 0, -- vừa bấm Nhận: chờ server trả lời
	tgVe = 0,
}

local function yeuCauDon(...: any)
	local r = ReplicatedStorage:FindFirstChild("Remotes")
	local yc = r and r:FindFirstChild("DonYeuCau")
	if yc and yc:IsA("RemoteEvent") then
		yc:FireServer(...)
	end
end

local function xinCho(lamMoi: boolean)
	if not lamMoi and os.clock() < CHO.xinDen then
		return
	end
	-- chỗ vắng quán (server trả danh sách rỗng) thì 15 giây mới xin lại, đỡ tải server
	CHO.xinDen = os.clock() + (if #CHO.ds == 0 and CHO.luc > 0 then 15 else 3)
	yeuCauDon(if lamMoi then "ChoMoi" else "ChoXem")
	if #CHO.ds == 0 then
		ui.choGhi.Text = "⏳ Đang tìm đơn quanh đây…"
		ui.choGhi.Visible = true
	end
end

-- dựng lại các dòng khi có danh sách mới
local function veCho()
	for _, h in CHO.hang do
		h.khung:Destroy()
	end
	table.clear(CHO.hang)
	for i, t in CHO.ds do
		local f = Instance.new("Frame")
		f.Name = "Don_" .. tostring(t.id)
		f.Size = UDim2.new(1, -4, 0, 66)
		f.BackgroundColor3 = MAU.the
		f.Parent = ui.choDs
		bo(f, 10)
		-- 5.5: ô 3D nhỏ của món bên trái (tối đa 8 dòng đầu cho nhẹ máy; dòng sau giữ emoji như cũ)
		local co3D = i <= 8 and typeof(t.soMon) == "number"
		local x = 10
		if co3D then
			local vp = IconHang.Tao(f, 44, false)
			vp.Position = UDim2.fromOffset(6, 4)
			IconHang.Dat(vp, t.soMon, t.maLoai, false)
			x = 54
		end
		local d1 = chu(f, "Ten", UDim2.new(1, -66 - x, 0, 16), UDim2.fromOffset(x, 5), 13, true)
		d1.TextTruncate = Enum.TextTruncate.AtEnd
		d1.TextWrapped = false
		d1.Text = string.format("%s %s%s", t.icon, t.ten, if t.dacSan then " 📍" else "")
		local tien = chu(f, "Tien", UDim2.new(1, -66 - x, 0, 15), UDim2.fromOffset(x, 21), 13, true)
		tien.TextColor3 = Color3.fromRGB(110, 220, 140)
		tien.Text = DonVi.DinhDangTien(t.tienCong)
		tien.TextWrapped = false
		local d2 = chu(f, "Quan", UDim2.new(1, -66 - x, 0, 13), UDim2.fromOffset(x, 36), 11, false)
		d2.TextTruncate = Enum.TextTruncate.AtEnd
		d2.TextWrapped = false
		local d3 = chu(f, "PhuThem", UDim2.new(1, -16, 0, 13), UDim2.fromOffset(10, 50), 11, false)
		d3.TextColor3 = MAU.phu
		d3.TextTruncate = Enum.TextTruncate.AtEnd
		d3.TextWrapped = false
		d3.Text = string.format("🛣 Giao %s · ⏱ %s · %s · %s⭐", DonVi.DinhDangKhoangCach(t.quangGiao),
			DonVi.DinhDangThoiGian(t.tgChoPhep), if t.cod then "💵 Thu hộ" else "💳", tostring(t.sao))
		local b = nut(f, "Nhan", "Nhận", UDim2.fromOffset(60, 30), UDim2.new(1, -66, 0, 5), Color3.fromRGB(40, 150, 70))
		b.TextSize = 13
		local gio = chu(f, "ConLai", UDim2.fromOffset(60, 13), UDim2.new(1, -66, 0, 36), 11, false)
		gio.TextXAlignment = Enum.TextXAlignment.Center
		gio.TextColor3 = MAU.phu
		local id = t.id
		b.Activated:Connect(function()
			local c = nc :: NgCanh
			if c.GD.coDonChay or nguoiChoi:GetAttribute("DangLaiXe") ~= true or os.clock() < CHO.choNhan then
				return
			end
			CHO.choNhan = os.clock() + 2
			yeuCauDon("NhanCho", id)
		end)
		CHO.hang[id] = { khung = f, d1 = d1, d2 = d2, d3 = d3, gio = gio, nut = b }
	end
	ui.choGhi.Visible = #CHO.ds == 0
	ui.choGhi.Text = "📭 Chưa có đơn quanh đây · bấm 🔄 Làm mới hoặc chạy ra phố đông quán hơn"
	CHO.tgVe = 0
end

-- mỗi 0,5 giây khi đang mở tab: khoảng cách tới quán (đường chim bay), giờ còn lại, xếp quán gần nhất lên đầu
local function capNhatCho(dt: number)
	CHO.tgVe -= dt
	if CHO.tgVe > 0 then
		return
	end
	CHO.tgVe = 0.5
	local c = nc :: NgCanh
	local viTri = c.layViTri()
	local p = Vector2.new(viTri.X, viTri.Z)
	local daQua = os.clock() - CHO.luc
	local dangChay = c.GD.coDonChay == true
	local diBo = nguoiChoi:GetAttribute("DangLaiXe") ~= true
	local ban = dangChay or diBo
	ui.choBan.Visible = ban
	ui.choBan.Text = if dangChay then "🛵 Đang chạy 1 đơn · giao xong mới nhận thêm" else "🛵 Lên xe để nhận đơn · vẫn xem được"
	local xep = {}
	local hetHan = false
	for _, t in CHO.ds do
		local h = CHO.hang[t.id]
		if h then
			local kc = (Vector2.new(t.qx, t.qz) - p).Magnitude
			h.d2.Text = string.format("📦 cách %s · %s", DonVi.DinhDangKhoangCach(kc), tostring(t.tenQuan))
			local con = (t.conLai or 0) - daQua
			if con <= 0 then
				hetHan = true
				h.khung.Visible = false
			else
				h.gio.Text = "⌛ " .. DonVi.DinhDangThoiGian(con)
				h.gio.TextColor3 = if con < 30 then Color3.fromRGB(240, 120, 90) else MAU.phu
			end
			h.nut.BackgroundColor3 = if ban then MAU.dat else Color3.fromRGB(40, 150, 70)
			h.nut.AutoButtonColor = not ban
			table.insert(xep, { h = h, kc = kc })
		end
	end
	table.sort(xep, function(a, b)
		return a.kc < b.kc
	end)
	for i, x in xep do
		x.h.khung.LayoutOrder = i
	end
	if hetHan or #CHO.ds == 0 then
		xinCho(false)
	end
end

local function taoTabCho(trang: Frame)
	local dau = Instance.new("Frame")
	dau.Size = UDim2.new(1, 0, 0, 40)
	dau.BackgroundColor3 = MAU.the
	dau.Parent = trang
	bo(dau, 10)
	local ten = chu(dau, "Ten", UDim2.new(1, -100, 1, 0), UDim2.fromOffset(10, 0), 13, true)
	ten.Text = "🏪 Quanh đây"
	ten.TextWrapped = false
	local lamMoi = nut(dau, "LamMoi", "🔄 Làm mới", UDim2.fromOffset(84, 28), UDim2.new(1, -90, 0.5, -14), MAU.nen)
	lamMoi.TextSize = 12
	lamMoi.Activated:Connect(function()
		xinCho(true)
	end)
	local o = Instance.new("ScrollingFrame")
	o.Name = "DanhSach"
	o.Position = UDim2.fromOffset(0, 46)
	o.Size = UDim2.new(1, 0, 1, -46)
	o.BackgroundTransparency = 1
	o.BorderSizePixel = 0
	o.ScrollBarThickness = 3
	o.ScrollingDirection = Enum.ScrollingDirection.Y
	o.CanvasSize = UDim2.new()
	o.AutomaticCanvasSize = Enum.AutomaticSize.Y
	o.Parent = trang
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 6)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = o
	ui.choDs = o
	-- đang chạy đơn / đang đi bộ: chỉ xem được (dòng đầu danh sách)
	local ban = chu(o, "DangBan", UDim2.new(1, -4, 0, 28), UDim2.new(), 12, true)
	ban.LayoutOrder = -1
	ban.BackgroundColor3 = Color3.fromRGB(120, 70, 20)
	ban.BackgroundTransparency = 0.2
	ban.TextXAlignment = Enum.TextXAlignment.Center
	ban.Text = "🛵 Đang chạy 1 đơn · giao xong mới nhận thêm"
	ban.Visible = false
	bo(ban, 8)
	ui.choBan = ban
	local ghi = chu(trang, "GhiChu", UDim2.new(1, -24, 0, 60), UDim2.fromOffset(12, 96), 12, false)
	ghi.TextXAlignment = Enum.TextXAlignment.Center
	ghi.TextColor3 = MAU.phu
	ghi.Visible = false
	ui.choGhi = ghi
	-- dòng luật ở cuối danh sách
	-- Sửa 11/12 (soát lại): chữ 10 → 11, dòng tự cao theo chữ (tối thiểu 42) để không tràn trên điện thoại
	local luat = chu(o, "Luat", UDim2.new(1, -8, 0, 42), UDim2.new(), 11, false)
	luat.AutomaticSize = Enum.AutomaticSize.Y
	luat.LayoutOrder = 999
	luat.TextXAlignment = Enum.TextXAlignment.Center
	luat.TextColor3 = MAU.phu
	luat.Text = "Đơn chợ giữ khoảng 3 phút · tiền công như đơn nổ · không cộng / không mất chuỗi 🔥 · đang nghỉ vẫn nhận được"
end

-- ===================== KHUNG ĐIỆN THOẠI =====================
local TAB = {
	{ ma = "Don", ky = "🛵", ten = "Đơn" },
	{ ma = "Cho", ky = "🏪", ten = "Chợ đơn" },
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
	ui.tieuDe.Text = "Ship Phố · " .. (({ Don = "Đơn hàng", Cho = "Chợ đơn", BanDo = "Bản đồ", ThuNhap = "Thu nhập", CaiDat = "Cài đặt" } :: { [string]: string })[ma] or "")
	if ma ~= "BanDo" then
		ui.thongTin.Visible = false
	end
	if ma == "Cho" and ShipPho.mo then
		xinCho(false) -- mở tab: xin danh sách mới nhất (server bỏ đơn sắp hết hạn, tạo thêm cho đủ)
	elseif ma == "ThuNhap" then
		ThuNhap.Mo() -- xin số liệu mới nhất từ server
	end
end

-- mở / đóng điện thoại; tab = tab muốn mở (nil = giữ tab cũ)
function ShipPho.Mo(tab: string?)
	ShipPho.mo = true
	ui.dienThoai.Visible = true
	chonTab(tab or tabHienTai)
	if tabHienTai == "Cho" then
		xinCho(false)
	end
	BD.theoDoi = true
end
-- chỗ đặt thẻ đơn trong app (#96): don = tab Đơn, no = đè nửa dưới màn hình (đơn nổ / biên nhận), dai = dải gọn tab Bản đồ
function ShipPho.KhungDon(): { don: ScrollingFrame, no: Frame, dai: Frame }?
	if not ui.oNo then
		return nil
	end
	return { don = ui.oDon, no = ui.oNo, dai = ui.daiDon }
end
function ShipPho.Tab(): string
	return tabHienTai
end
-- có dải đơn gọn thì bản đồ lùi xuống nhường chỗ
local daDai = false
function ShipPho.DatDai(co: boolean)
	if co == daDai or not ui.khungBD then
		return
	end
	daDai = co
	ui.daiDon.Visible = co
	ui.khungBD.Position = UDim2.fromOffset(0, if co then CAO_DAI else 0)
	ui.khungBD.Size = UDim2.new(1, 0, 1, if co then -CAO_DAI else 0)
end
-- tab Đơn đang hiện thẻ đơn thì ẩn chữ "Chưa có đơn"
function ShipPho.CoDon(co: boolean)
	if ui.donTrong then
		ui.donTrong.Visible = not co
		ui.donGhiChu.Visible = not co
	end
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
	-- Sửa 11/12 (soát lại): màn thấp (điện thoại ngang, khung GUI ~900×430) thì tỉ lệ 0,62 chỉ còn ~208 đơn vị ngang →
	-- tab Cài đặt / Chợ đơn vỡ chữ. Nới tỉ lệ cho điện thoại rộng tối thiểu ~300 đơn vị GUI (tối đa 0,9, vẫn nằm trong
	-- khung 50% bề ngang); màn cao (máy tính) giữ nguyên 0,62.
	local tiLeGui = c.gui:FindFirstChildOfClass("UIScale")
	local function canKhungDT()
		local kt = c.gui.AbsoluteSize
		local s = if tiLeGui and tiLeGui.Scale > 0 then tiLeGui.Scale else 1
		local caoDT = kt.Y / s * 0.78 -- chiều cao điện thoại (đơn vị GUI)
		if caoDT > 0 then
			ar.AspectRatio = math.clamp(300 / caoDT, 0.62, 0.9)
		end
	end
	canKhungDT()
	c.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(canKhungDT)
	if tiLeGui then
		tiLeGui:GetPropertyChangedSignal("Scale"):Connect(canKhungDT)
	end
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
	-- lớp đè lên thân app: đơn nổ / biên nhận hiện ở nửa dưới màn hình dù đang ở tab nào (#96)
	local oNo = Instance.new("Frame")
	oNo.Name = "ONo"
	oNo.BackgroundTransparency = 1
	oNo.Position = than.Position
	oNo.Size = than.Size
	oNo.ZIndex = 5
	oNo.Parent = dt
	ui.oNo = oNo
	taoTabDon(ui.trangDon)
	taoTabCho(ui.trangCho)
	taoTabBanDo(ui.trangBanDo)
	ThuNhap.KhoiTao(ui.trangThuNhap, c.gui)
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
		b.Size = UDim2.new(1 / #TAB, 0, 1, 0)
		b.Position = UDim2.fromScale((i - 1) / #TAB, 0)
		b.Text = t.ky .. "\n" .. t.ten
		b.TextSize = 12 -- Sửa 11/12 (soát lại): 10 → 12 cho dễ đọc trên điện thoại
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

	-- Chợ đơn (#97): nhận danh sách từ server; nhận đơn thành công thì LaiThuXe dựng đơn và chuyển tab Bản đồ
	task.spawn(function()
		local tb = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("DonThongBao") :: RemoteEvent
		tb.OnClientEvent:Connect(function(loai: string, a: any)
			if loai == "Cho" and typeof(a) == "table" then
				CHO.ds, CHO.luc = a, os.clock()
				veCho()
			elseif loai == "DaNhanCho" or loai == "Loi" then
				CHO.choNhan = 0
				if loai == "DaNhanCho" and typeof(a) == "table" then
					for i, t in CHO.ds do -- bỏ đơn vừa nhận khỏi danh sách đang hiện
						if t.id == a.id then
							table.remove(CHO.ds, i)
							break
						end
					end
					veCho()
				end
			end
		end)
	end)

	-- cập nhật khi điện thoại đang mở
	RunService.RenderStepped:Connect(function(dt: number)
		if not ShipPho.mo then
			return
		end
		if tabHienTai == "Cho" then
			capNhatCho(dt)
		elseif tabHienTai == "BanDo" then
			capNhatBanDo()
		elseif tabHienTai == "ThuNhap" then
			ThuNhap.CapNhat()
		elseif tabHienTai == "CaiDat" then
			capNhatCaiDat()
		end
	end)
end

return ShipPho
