--!strict
-- XeDoCuaToi (ModuleScript, StarterPlayerScripts/Client) — bước 3.4 (#86)
-- Phần "xe đang đỗ" trên máy người chơi khi ĐANG ĐI BỘ (chỉ hiển thị + gửi ý định, server quyết định):
--   • Đứng cạnh xe của mình (≤ ~3,4 m) → nút "🛵 Lên xe". Xe người khác không bao giờ hiện nút.
--   • Xa xe → nút "🔍 Tìm xe · 85 m": xe bíp bíp + nháy đèn (server), viền sáng chỉ mình thấy + nhãn khoảng cách (12 giây).
--   • Xa hơn 60 m → thêm nút "🛵 Dắt xe lại gần" (miễn phí, 60 giây / lần).
--   • Xe điện đỗ trong làn trạm sạc → "🔌 Cắm sạc (15 giây) · giá" (giữ 0,5 giây); đang sạc thì đi lại tự do.
--     #116: điện thoại chạm giữ nút; máy tính giữ phím E; tay cầm giữ X (giống đổ xăng / gọi cửa).
--   • Chưa có xe ngoài đường (xe ở gara) → nút "🛵 Lấy xe" (tạm thời đặt xe cạnh người, tới bước 3.11 có Gara thật).
-- Vị trí xe lấy từ Attribute "XeDoCF" do server ghi (không phụ thuộc StreamingEnabled).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local TramXang = require(Shared:WaitForChild("TramXang") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer

local XeDoCuaToi = {}
-- #129: nút / phím E dùng chung (Client/HanhDong); trạng thái sạc → dòng nhỏ dưới dòng giờ
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any
XeDoCuaToi.GAN_LEN = 12 -- studs (≈ 3,4 m): đứng gần thế này mới hiện nút Lên xe (server cho phép tới 18)
XeDoCuaToi.XA_DAT = 214 -- studs (≈ 60 m): xa hơn mới hiện "Dắt xe lại gần"

type NgCanh = {
	gui: ScreenGui,
	nutLai: TextButton, -- nút "🛵 Lên xe / Lấy xe" có sẵn của script lái xe (góc phải trên)
	remote: RemoteEvent,
	dangLai: () -> boolean,
	lenXe: (() -> ())?, -- Sửa 13/12 (🟠6 mới): gọi cùng việc với nút 🛵 (tay cầm bấm X để lên xe)
}
local nc: NgCanh? = nil
local ui: { [string]: any } = {}
local tgTimXe = 0 -- os.clock() hết hạn viền sáng
local thongBaoDen = 0

-- ===================== TIỆN ÍCH =====================
local function hrp(): BasePart?
	local nv = nguoiChoi.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	return if h and h:IsA("BasePart") then h else nil
end

-- CFrame xe đang đỗ (nil = xe ở gara)
function XeDoCuaToi.ViTri(): CFrame?
	local cf = nguoiChoi:GetAttribute("XeDoCF")
	return if typeof(cf) == "CFrame" then cf else nil
end

-- có được lên xe ngay không (đứng đủ gần xe đỗ, hoặc xe ở gara thì "Lấy xe")
function XeDoCuaToi.LenDuoc(): boolean
	local cf, h = XeDoCuaToi.ViTri(), hrp()
	if not cf then
		return true
	end
	return h ~= nil and (Vector3.new(h.Position.X, 0, h.Position.Z) - Vector3.new(cf.X, 0, cf.Z)).Magnitude <= XeDoCuaToi.GAN_LEN
end

local function moHinhXe(): Model?
	local thuMuc = workspace:FindFirstChild("XeDo")
	local m = thuMuc and thuMuc:FindFirstChild("Xe_" .. nguoiChoi.UserId)
	return if m and m:IsA("Model") then m else nil
end

local function tien(x: number): string
	return DonVi.DinhDangTien(math.floor(x + 0.5))
end

local function bao(chu: string, giay: number?)
	-- #130: đang ngồi quán (bảng nút ở dưới) thì đưa dòng báo lên cao cho khỏi bị che
	ui.bao.Position = UDim2.new(0.5, 0, 1, if nguoiChoi:GetAttribute("NgoiQuan") then -300 else -200)
	ui.bao.Text = chu
	ui.bao.Visible = true
	thongBaoDen = os.clock() + (giay or 3)
end

-- #130: tiếng "ting" khi pin vừa đầy (âm có sẵn trong bộ cài Roblox, chỉ mình nghe)
local amTing: Sound? = nil
local function keuTing()
	if not amTing then
		local a = Instance.new("Sound")
		a.Name = "TingSacDay"
		a.SoundId = "rbxasset://sounds/electronicpingshort.wav"
		a.Volume = 0.7
		a.Parent = script
		amTing = a
	end
	game:GetService("SoundService"):PlayLocalSound(amTing :: Sound)
end

-- #130: nhãn nhỏ trên xe đang cắm sạc ("🔌 68%" / "🔋 100%"), chỉ chủ xe thấy, chỉ hiện khi ở gần (≈ 30 m)
local function datNhanPin(chu: string?, mau: Color3?)
	local m = moHinhXe() -- xe ngoài tầm tải (StreamingEnabled) thì m = nil → bỏ qua
	if not m then
		return
	end
	local nhan = m:FindFirstChild("NhanPin") :: BillboardGui?
	if not chu then
		if nhan then
			nhan:Destroy()
		end
		return
	end
	if not nhan then
		local b = Instance.new("BillboardGui")
		b.Name = "NhanPin"
		b.Size = UDim2.fromOffset(84, 28)
		b.StudsOffset = Vector3.new(0, 4.2, 0)
		b.MaxDistance = 107 -- studs ≈ 30 m
		b.AlwaysOnTop = true
		b.Adornee = m.PrimaryPart
		local t = Instance.new("TextLabel")
		t.Name = "Chu"
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
		t.BackgroundTransparency = 0.2
		t.Font = Enum.Font.GothamBlack
		t.TextSize = 16
		t.Parent = b
		local bo = Instance.new("UICorner")
		bo.CornerRadius = UDim.new(0, 8)
		bo.Parent = t
		b.Parent = m
		nhan = b
	end
	local t = (nhan :: BillboardGui):FindFirstChild("Chu") :: TextLabel?
	if t then
		t.Text = chu
		t.TextColor3 = mau or Color3.new(1, 1, 1)
	end
end

-- ===================== GIAO DIỆN =====================
local function nutNho(ten: string, chu: string, viTri: UDim2, kt: UDim2, mau: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Name = ten
	b.Text = chu
	b.AnchorPoint = Vector2.new(1, 0)
	b.Position = viTri
	b.Size = kt
	b.BackgroundColor3 = mau
	b.BackgroundTransparency = 0.2
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.Visible = false
	b.Parent = (nc :: NgCanh).gui
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(0, 12)
	bo.Parent = b
	return b
end

local function taoGiaoDien()
	local c = nc :: NgCanh
	-- bên trái nút 📱 (góc phải trên), đúng chỗ nút "Lên xe"
	ui.timXe = nutNho("NutTimXe", "🔍 Tìm xe", UDim2.new(1, -72, 0, 12), UDim2.fromOffset(170, 44), Color3.fromRGB(25, 113, 194))
	-- Sửa 11/12 (soát lại): hạ nút từ y 62 xuống 92 — trước đây trùng dòng nhắc dưới nút 📱 (ShipPho "NhacNhanDon",
	-- y 58–84, tự giãn sang trái). Thẻ đơn lúc đi bộ (LaiThuXe) cũng lùi xuống y 140 cho khỏi đè nút này.
	ui.datXe = nutNho("NutDatXe", "🛵 Dắt xe lại gần", UDim2.new(1, -72, 0, 92), UDim2.fromOffset(170, 40), Color3.fromRGB(70, 72, 82))
	-- nút to giữa dưới (cắm / rút sạc), giữ 0,5 giây khi phải trả tiền
	local nut = Instance.new("TextButton")
	nut.Name = "NutXeDo"
	nut.AnchorPoint = Vector2.new(0.5, 1)
	nut.Position = UDim2.new(0.5, 0, 1, -106)
	nut.Size = UDim2.fromOffset(260, 50)
	nut.BackgroundColor3 = Color3.fromRGB(40, 160, 100)
	nut.BackgroundTransparency = 0.1
	nut.TextColor3 = Color3.new(1, 1, 1)
	nut.Font = Enum.Font.GothamBold
	nut.TextSize = 18
	nut.AutoButtonColor = false
	nut.Visible = false
	nut.Parent = c.gui
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(0, 12)
	bo.Parent = nut
	local giu = Instance.new("Frame")
	giu.Size = UDim2.fromScale(0, 1)
	giu.BackgroundColor3 = Color3.new(1, 1, 1)
	giu.BackgroundTransparency = 0.6
	giu.BorderSizePixel = 0
	giu.Parent = nut
	local bo2 = bo:Clone()
	bo2.Parent = giu
	ui.nut, ui.giu = nut, giu
	-- thẻ trạng thái (đang sạc…) và dòng báo ngắn
	local function nhan(ten: string, y: number): TextLabel
		local t = Instance.new("TextLabel")
		t.Name = ten
		t.AnchorPoint = Vector2.new(0.5, 1)
		t.Position = UDim2.new(0.5, 0, 1, y)
		t.Size = UDim2.fromOffset(340, 30)
		t.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
		t.BackgroundTransparency = 0.25
		t.TextColor3 = Color3.new(1, 1, 1)
		t.Font = Enum.Font.GothamBold
		t.TextSize = 15
		t.TextWrapped = true
		t.Visible = false
		t.Parent = c.gui
		local b = Instance.new("UICorner")
		b.CornerRadius = UDim.new(0, 10)
		b.Parent = t
		return t
	end
	ui.the = nhan("TheXeDo", -162)
	ui.bao = nhan("BaoXeDo", -200)
	ui.bao.BackgroundColor3 = Color3.fromRGB(25, 113, 194)
end

-- ===================== NÚT GIỮ =====================
local hanhDong: { chu: string, giu: boolean, lam: () -> () }? = nil
local phienGiu = 0
local function batDauGiu()
	local n = hanhDong
	if not n then
		return
	end
	if not n.giu then
		n.lam()
		return
	end
	phienGiu += 1
	local phien, batDau = phienGiu, os.clock()
	task.spawn(function()
		while phienGiu == phien do
			local t = (os.clock() - batDau) / 0.5
			ui.giu.Size = UDim2.fromScale(math.min(t, 1), 1)
			if t >= 1 then
				phienGiu += 1
				ui.giu.Size = UDim2.fromScale(0, 1)
				local h = hanhDong
				if h and h.chu == n.chu then
					h.lam()
				end
				return
			end
			task.wait()
		end
		ui.giu.Size = UDim2.fromScale(0, 1)
	end)
end
local function datNut(chu: string?, mau: Color3?, giu: boolean?, lam: (() -> ())?)
	-- #129: không tự vẽ nút nữa — gửi đề xuất vào nút hành động chung (ưu tiên 80; HanhDong tự ghi [E] / [R])
	hanhDong = if chu and lam then { chu = chu, giu = giu == true, lam = lam } else nil
	ui.nut.Visible = false
	HanhDong.Dat("XeDo", chu, mau or Color3.fromRGB(40, 160, 100), giu == true, lam, 80)
end

-- Sửa 13/12 (🟠6 mới): tay cầm không có nút nào để lên xe (L chỉ có trên bàn phím, B là xuống xe). Khi có tay cầm,
-- đưa "Lên xe / Lấy xe" vào nút hành động chung (ButtonX / E), ưu tiên thấp (10) để việc khác ở gần (quán, chợ xe…)
-- vẫn được chọn trước. Màn cảm ứng / bàn phím giữ nút 🛵 như cũ, không thêm nút E thừa.
local function datNutLenXe(c: NgCanh, chu: string)
	if c.lenXe and UserInputService.GamepadEnabled and nguoiChoi:GetAttribute("DuLieuSanSang") == true then
		hanhDong = nil
		ui.nut.Visible = false
		HanhDong.Dat("XeDo", chu, Color3.fromRGB(25, 113, 194), false, c.lenXe, 10)
	else
		datNut(nil)
	end
end

-- ===================== TÌM XE: VIỀN SÁNG + NHÃN KHOẢNG CÁCH (chỉ mình thấy) =====================
local function batVienSang()
	local m = moHinhXe()
	if not m then
		return
	end
	local vien = m:FindFirstChild("VienTimXe") :: Highlight?
	if not vien then
		local h = Instance.new("Highlight")
		h.Name = "VienTimXe"
		h.FillTransparency = 0.7
		h.FillColor = Color3.fromRGB(255, 220, 60)
		h.OutlineColor = Color3.fromRGB(255, 220, 60)
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- nhìn xuyên nhà
		h.Parent = m
		vien = h
	end
	local nhan = m:FindFirstChild("NhanTimXe") :: BillboardGui?
	if not nhan then
		local b = Instance.new("BillboardGui")
		b.Name = "NhanTimXe"
		b.Size = UDim2.fromOffset(110, 34)
		b.StudsOffset = Vector3.new(0, 6, 0)
		b.AlwaysOnTop = true
		b.Adornee = m.PrimaryPart
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
		t.BackgroundTransparency = 0.2
		t.TextColor3 = Color3.fromRGB(255, 220, 60)
		t.Font = Enum.Font.GothamBlack
		t.TextSize = 16
		t.Text = "🛵 Xe của bạn"
		t.Parent = b
		local bo = Instance.new("UICorner")
		bo.CornerRadius = UDim.new(0, 8)
		bo.Parent = t
		b.Parent = m
		nhan = b
	end
	tgTimXe = os.clock() + 12
end

local function tatVienSang()
	local m = moHinhXe()
	if m then
		for _, ten in { "VienTimXe", "NhanTimXe" } do
			local x = m:FindFirstChild(ten)
			if x then
				x:Destroy()
			end
		end
	end
end

-- ===================== CẬP NHẬT (5 lần / giây khi đang đi bộ) =====================
local tg = 0
local function capNhat(dt: number)
	local c = nc
	if not c then
		return
	end
	if os.clock() > thongBaoDen then
		ui.bao.Visible = false
	end
	if tgTimXe > 0 and os.clock() > tgTimXe then
		tgTimXe = 0
		tatVienSang()
	end
	tg += dt
	if tg < 0.2 then
		return
	end
	tg = 0
	if c.dangLai() then
		ui.timXe.Visible, ui.datXe.Visible, ui.the.Visible = false, false, false
		HanhDong.TrangThai("XeDo", nil)
		datNut(nil)
		return
	end
	local h = hrp()
	local cf = XeDoCuaToi.ViTri()
	local sacDen = nguoiChoi:GetAttribute("XeSacDen")
	local dangSac = typeof(sacDen) == "number"
	local sacDay = nguoiChoi:GetAttribute("XeSacDay") -- #130: % pin khi đã sạc xong mà xe còn cắm
	local daySacXong = typeof(sacDay) == "number"
	if not h then
		return
	end
	-- 1) chưa có xe ngoài đường → Lấy xe
	if not cf then
		c.nutLai.Text = "🛵 Lấy xe"
		-- Sửa 13/12 (🔴C): chưa tải xong hồ sơ thì chưa hiện nút (server sẽ bỏ qua "LenXe")
		c.nutLai.Visible = nguoiChoi:GetAttribute("DuLieuSanSang") == true
		ui.timXe.Visible, ui.datXe.Visible, ui.the.Visible = false, false, false
		HanhDong.TrangThai("XeDo", nil)
		datNutLenXe(c, "🛵 Lấy xe") -- Sửa 13/12 (🟠6 mới): tay cầm có nút lên xe
		return
	end
	local kc = (Vector3.new(h.Position.X, 0, h.Position.Z) - Vector3.new(cf.X, 0, cf.Z)).Magnitude
	local gan = kc <= XeDoCuaToi.GAN_LEN
	c.nutLai.Text = "🛵 Lên xe"
	c.nutLai.Visible = gan and nguoiChoi:GetAttribute("DuLieuSanSang") == true -- Sửa 13/12 (🔴C)
	ui.timXe.Visible = not gan
	ui.timXe.Text = "🔍 Tìm xe · " .. DonVi.DinhDangKhoangCach(kc)
	ui.datXe.Visible = kc > XeDoCuaToi.XA_DAT
	if tgTimXe > 0 then
		local m = moHinhXe()
		local nhan = m and m:FindFirstChild("NhanTimXe")
		local t = nhan and nhan:FindFirstChildOfClass("TextLabel")
		if t then
			t.Text = "🛵 " .. DonVi.DinhDangKhoangCach(kc)
		end
	end
	-- 2) sạc pin: xe điện đỗ trong làn trạm sạc
	local ma = nguoiChoi:GetAttribute("XeMau")
	local ts = typeof(ma) == "string" and ThongSoXe.Lay(ma)
	local nl = ts and ThongSoXe.NhienLieu(ts)
	local trongLanSac = nl and nl.dien and TramXang.TrongLan(cf.Position, "Sac")
	local oGara = trongLanSac and trongLanSac.gara == true -- #115: ô sạc dưới mái che sân nhà trọ
	if dangSac then
		local bayGio = workspace:GetServerTimeNow()
		local con = math.max(0, math.ceil((sacDen :: number) - bayGio))
		-- #130: % pin đang sạc = pin lúc cắm + phần đã sạc theo thời gian (server mới là người cộng pin thật)
		local bd, pinDau = nguoiChoi:GetAttribute("XeSacBD"), nguoiChoi:GetAttribute("XeSacPin")
		local pt = 0
		if typeof(bd) == "number" and typeof(pinDau) == "number" and (sacDen :: number) > bd then
			pt = pinDau + (100 - pinDau) * math.clamp((bayGio - bd) / ((sacDen :: number) - bd), 0, 1)
		end
		pt = math.min(99, math.floor(pt))
		-- #129: trạng thái sạc → dòng nhỏ dưới dòng giờ (không chiếm giữa màn hình)
		HanhDong.TrangThai("XeDo", if oGara
			then string.format("🔌 Sạc nhà trọ · %d%% · còn %s", pt, DonVi.DinhDangThoiGian(con))
			else string.format("🔌 Đang sạc · %d%% · còn %d giây", pt, con))
		datNhanPin(string.format("🔌 %d%%", pt), Color3.fromRGB(255, 220, 60))
		ui.the.Visible = false
		if gan then
			datNut(string.format("🔌 Rút sạc · pin %d%%", pt), Color3.fromRGB(120, 124, 134), true, function()
				c.remote:FireServer("HuySac")
			end)
		else
			datNut(nil)
		end
		return
	end
	if daySacXong then
		-- #130: sạc xong nhưng xe còn cắm → nhắc quay lại rút (dòng nhỏ giữ nguyên tới khi rút)
		local pin = math.floor(sacDay :: number)
		HanhDong.TrangThai("XeDo", if pin >= 99
			then "🔋 Xe đã sạc đầy · quay lại rút sạc"
			else string.format("🔋 Sạc xong · pin %d%% · quay lại rút sạc", pin))
		datNhanPin(string.format("🔋 %d%%", pin), Color3.fromRGB(90, 230, 130))
		ui.the.Visible = false
		if gan then
			datNut(string.format("🔌 Rút sạc · pin %d%%", pin), Color3.fromRGB(40, 160, 100), true, function()
				c.remote:FireServer("HuySac")
			end)
		else
			datNut(nil)
		end
		return
	end
	datNhanPin(nil)
	ui.the.Visible = false
	HanhDong.TrangThai("XeDo", nil)
	if trongLanSac and gan then
		local xang = nguoiChoi:GetAttribute("Xang")
		xang = if typeof(xang) == "number" then xang else 100
		if xang < 99.5 then
			local heSo = if oGara then TramXang.SAC_GARA.heSoGia else 1
			local gia = math.ceil(nl.giaDay * heSo * (100 - xang) / 100 / 100 - 1e-6) * 100
			local tienCo = nguoiChoi:GetAttribute("Tien")
			tienCo = if typeof(tienCo) == "number" then tienCo else 0
			local tra = if tienCo >= gia then gia else math.floor(tienCo / 100) * 100
			local tg = if oGara then DonVi.DinhDangThoiGian(TramXang.TgSacGara(100 - xang)) else "15 giây"
			datNut(string.format("🔌 Cắm sạc%s (%s) · %s%s", if oGara then " nhà trọ" else "", tg, tien(tra), if tienCo >= gia then "" else " (hết tiền)"),
				Color3.fromRGB(40, 160, 100), true, function()
					c.remote:FireServer("Sac")
				end)
			return
		end
	end
	if gan then
		datNutLenXe(c, "🛵 Lên xe") -- Sửa 13/12 (🟠6 mới)
	else
		datNut(nil)
	end
end

-- ===================== THÔNG BÁO TỪ SERVER (khi đang đi bộ) =====================
local function nhanThongBao(loai: string, d: { [string]: any })
	local c = nc
	if not c or c.dangLai() then
		return -- lúc đang lái thì Client/XangXe hiện thông báo
	end
	if loai == "BatDauSac" then
		if d.gara then
			bao("🔌 Đã cắm sạc nhà trọ · đầy sau " .. DonVi.DinhDangThoiGian(d.giay or 0) .. " · cứ đi lại thoải mái", 4)
		else
			bao("🔌 Đã cắm sạc · 15 giây là đầy", 3)
		end
	elseif loai == "XongSac" and d.conCam then
		-- #130: pin vừa đầy (xe vẫn cắm) → "ting" + báo, kể cả khi đang ngồi quán
		keuTing()
		bao(string.format("🔋 Xe sạc %s rồi · %s · quay lại rút sạc",
			if (d.xang or 0) >= 99 then "đầy" else "xong (" .. math.floor((d.xang or 0) + 0.5) .. "%)", tien(d.tien or 0)), 5)
	elseif loai == "RutSac" then
		local pin = if typeof(d.pin) == "number" then string.format(" · pin %d%%", d.pin) else ""
		bao("🔌 " .. tostring(d.lyDo or "Đã rút sạc") .. pin, if d.tu then 6 else 3)
	elseif loai == "XongSac" then
		if d.motPhan then
			bao(string.format("🔌 Đã rút sạc · pin %d%% · %s", math.floor((d.xang or 0) + 0.5), tien(d.tien or 0)), 4)
		else
			bao("🔌 Đã sạc đầy · " .. tien(d.tien or 0), 4)
		end
	elseif loai == "HuySac" then
		bao("🔌 " .. tostring(d.lyDo or "Đã rút sạc") .. " · không mất tiền", 3)
	elseif loai == "KhongDuTien" then
		bao("💸 Không đủ tiền · cần " .. tien(d.can or 0), 3)
	elseif loai == "DayRoi" then
		bao("🔋 Pin đã đầy", 2)
	elseif loai == "XaXe" then
		bao("Lại gần xe hơn nữa nhé", 2)
	elseif loai == "VeGara" then
		bao("🏠 Xe đã về gara (" .. tostring(d.lyDo or "") .. ") · bấm 🛵 Lấy xe để dắt ra", 5)
	elseif loai == "DaDatXe" then
		bao("🛵 Đã dắt xe ra đường gần bạn", 3)
		batVienSang()
	elseif loai == "XeDaGan" then
		bao("Xe ở gần đây thôi · bấm 🔍 Tìm xe", 3)
	elseif loai == "ChoDatXe" then
		bao(string.format("Vừa dắt xe xong · thử lại sau %d giây", d.giay or 0), 3)
	end
end

-- ===================== KHỞI TẠO =====================
function XeDoCuaToi.KhoiTao(c: NgCanh)
	nc = c
	taoGiaoDien()
	ui.timXe.Activated:Connect(function()
		c.remote:FireServer("TimXe")
		batVienSang()
	end)
	ui.datXe.Activated:Connect(function()
		c.remote:FireServer("DatXeLaiGan")
	end)
	ui.nut.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			batDauGiu()
		end
	end)
	ui.nut.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			phienGiu += 1
		end
	end)
	-- #129: phím E / X do Client/HanhDong giữ (nút hành động chung)
	RunService.Heartbeat:Connect(capNhat)
	task.spawn(function()
		local tb = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("XeThongBao") :: RemoteEvent
		tb.OnClientEvent:Connect(function(loai: any, duLieu: any)
			if typeof(loai) == "string" then
				nhanThongBao(loai, if typeof(duLieu) == "table" then duLieu else {})
			end
		end)
	end)
end

-- Sửa 13/12 (🔴C): cho LaiThuXe hiện thông báo lúc đi bộ (vd "chưa lên xe được")
XeDoCuaToi.Bao = bao

return XeDoCuaToi
