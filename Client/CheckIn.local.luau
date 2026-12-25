--!strict
-- CheckIn (LocalScript, StarterPlayerScripts/Client) — CHỈ HIỂN THỊ + gửi Ý ĐỊNH — bước 5.9 (khung chụp ảnh check-in)
-- Đi bộ tới biển 📸 (3 chỗ, bảng số ở Shared/CheckInChung) → nút "📸 Chụp ảnh" (Client/HanhDong) → chế độ chụp ảnh:
--   • Máy quay đặt sẵn, ẩn hết giao diện + tên trên đầu, nhân vật quay mặt vào máy; chọn 1 trong 4 dáng; bật "Chụp cùng xe" thì xe
--     đang đỗ của mình hiện cạnh người; người đi đường đứng chắn ống kính thì tạm ẩn. Dáng, xe, vòng sáng chỉ đổi trên máy người chụp, người khác không thấy.
--   • Chụp bằng CaptureService của Roblox (ảnh có khung + tên chỗ + tên xe + cấp + giờ trong game, không có tên người chơi).
--     Chụp ở chế độ không giao diện (không dính nút Roblox / con trỏ), nên lúc bấm máy khung được dựng thành tấm SurfaceGui
--     vừa khít trước ống kính.
--     "Lưu" = hộp hỏi lưu ảnh của Roblox; "Chia sẻ" = bảng chia sẻ của Roblox, chỉ hiện khi tài khoản được phép (PolicyService).
--   • Xong / Q / lên xe / bị CSGT gọi / chết → trả lại đúng giao diện, máy quay, điều khiển, xe như trước.
-- Không chụp thì chỉ có 1 lượt đo khoảng cách mỗi 0,3 giây, không chạy gì theo khung hình.
-- Remote: Remotes/CheckIn. Client → server: ("Chup", mã chỗ). Server → client: ("Xong", {...}) · ("Loi", chữ)

local CaptureService = game:GetService("CaptureService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CK = require(Shared:WaitForChild("CheckInChung") :: ModuleScript) :: any
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any
local R = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CheckIn", 60) :: RemoteEvent?

local nguoiChoi = Players.LocalPlayer
local playerGui = nguoiChoi:WaitForChild("PlayerGui") :: PlayerGui

local rad = math.rad
local MAU = {
	nen = Color3.fromRGB(22, 24, 30), the = Color3.fromRGB(34, 37, 46), vang = Color3.fromRGB(255, 205, 80),
	xanh = Color3.fromRGB(46, 160, 90), xam = Color3.fromRGB(70, 74, 84), do_ = Color3.fromRGB(220, 60, 60),
}
local NGHIENG_XE = 7 -- độ, giống xe đỗ trên chân chống (XeService)
local TEN_CAMERA, TEN_PHIM = "CheckInCamera", "CheckInPhim"
local CHO_CHUP = 6 -- giây chờ kết quả chụp

-- không cho chụp khi đang ở các trạng thái này (Attribute của người chơi do server ghi)
local CHAN = { "DangLaiXe", "NgoiQuan", "NgoiQuanAn", "CSGTDung", "CSGTTapLe", "ThiThucHanh" }

-- ===================== TRẠNG THÁI =====================
type Phien = {
	cho: any, nv: Model, hum: Humanoid,
	dang: string, coXe: boolean,
	ketNoi: { RBXScriptConnection },
	guiAn: { LayerCollector }, tenAn: { [Humanoid]: Enum.HumanoidDisplayDistanceType }, vongAn: { BasePart },
	fov: number, xe: Model?, xeCu: CFrame?, xeDoCF: any,
	tamKhung: Part?,
	khop: { [string]: any }, nguoiAn: { [Instance]: boolean }, lucAn: number, dangChup: boolean,
}
local phien: Phien? = nil
local anh: any = nil -- ScreenshotCapture vừa chụp
local duocChiaSe = false
local ui: { [string]: any } = {}

task.spawn(function()
	for _ = 1, 3 do
		local ok, kq = pcall(function()
			return PolicyService:GetPolicyInfoForPlayerAsync(nguoiChoi)
		end)
		if ok and type(kq) == "table" then
			duocChiaSe = (kq :: any).IsContentSharingAllowed == true
			return
		end
		task.wait(5)
	end
end)

local function biChan(): boolean
	for _, ten in CHAN do
		local v = nguoiChoi:GetAttribute(ten)
		if v ~= nil and v ~= false and v ~= "" and v ~= 0 then
			return true
		end
	end
	return false
end

local function nhanVat(): (Model?, Humanoid?, BasePart?)
	local nv = nguoiChoi.Character
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	local goc = nv and nv:FindFirstChild("HumanoidRootPart")
	if nv and hum and hum.Health > 0 and goc and goc:IsA("BasePart") then
		return nv, hum, goc
	end
	return nil, nil, nil
end

local function xeDangDo(): Model?
	local f = workspace:FindFirstChild("XeDo")
	local m = f and f:FindFirstChild("Xe_" .. nguoiChoi.UserId)
	return if m and m:IsA("Model") and nguoiChoi:GetAttribute("XeDoCF") ~= nil then m else nil
end

local function dieuKhien(bat: boolean)
	pcall(function()
		local pm = (nguoiChoi:WaitForChild("PlayerScripts") :: any):FindFirstChild("PlayerModule")
		if pm then
			local c = (require(pm) :: any):GetControls()
			if bat then
				c:Enable()
			else
				c:Disable()
			end
		end
	end)
end

-- ===================== DÁNG =====================
-- góc khớp R15 (vai: X+ = đưa ra trước, tay phải Z+ = dang ngang; khuỷu X+ = gập). R6 chỉ có khớp vai.
local TEN_KHOP = { "RightShoulder", "LeftShoulder", "RightElbow", "LeftElbow", "RightWrist", "LeftWrist", "Right Shoulder", "Left Shoulder" }
local CO = CFrame.identity
local function gocDang(dang: string, t: number): { [string]: CFrame }
	if dang == "Vay" then
		local lac = math.sin(t * 7) * 16
		return {
			RightShoulder = CFrame.Angles(0, 0, rad(118)), RightElbow = CFrame.Angles(0, 0, rad(28 + lac)), RightWrist = CO,
			LeftShoulder = CFrame.Angles(0, 0, rad(-6)), LeftElbow = CO, LeftWrist = CO,
			["Right Shoulder"] = CFrame.Angles(0, 0, rad(150 + lac)),
		}
	elseif dang == "Khoanh" then
		return {
			RightShoulder = CFrame.Angles(rad(21), 0, rad(6)) * CFrame.Angles(0, rad(88), 0), RightElbow = CFrame.Angles(rad(65), 0, 0), RightWrist = CO,
			LeftShoulder = CFrame.Angles(rad(25), 0, rad(-1)) * CFrame.Angles(0, rad(-80), 0), LeftElbow = CFrame.Angles(rad(50), 0, 0), LeftWrist = CO,
			["Right Shoulder"] = CFrame.Angles(0, 0, rad(60)), ["Left Shoulder"] = CFrame.Angles(0, 0, rad(-60)),
		}
	elseif dang == "ChiCanh" then -- tay trái chỉ sang phía cảnh / xe (bên phải ảnh)
		return {
			RightShoulder = CFrame.Angles(0, 0, rad(4)), RightElbow = CO, RightWrist = CO,
			LeftShoulder = CFrame.Angles(0, 0, rad(-104)), LeftElbow = CFrame.Angles(rad(-14), 0, 0), LeftWrist = CO,
			["Left Shoulder"] = CFrame.Angles(0, 0, rad(-100)),
		}
	end
	return { -- HaiTay
		RightShoulder = CFrame.Angles(0, 0, rad(134)), RightElbow = CFrame.Angles(0, 0, rad(4)), RightWrist = CO,
		LeftShoulder = CFrame.Angles(0, 0, rad(-134)), LeftElbow = CFrame.Angles(0, 0, rad(-4)), LeftWrist = CO,
		["Right Shoulder"] = CFrame.Angles(0, 0, rad(165)), ["Left Shoulder"] = CFrame.Angles(0, 0, rad(-165)),
	}
end

local function dangBeHang(p: Phien): boolean
	return p.nv:GetAttribute("DangBeHang") ~= nil and p.nv:GetAttribute("DangBeHang") ~= false
end

local function giuDang()
	local p = phien
	if not p or dangBeHang(p) then -- đang ôm hàng: giữ dáng bê hàng của GiaoTanCua
		return
	end
	for ten, goc in gocDang(p.dang, os.clock()) do
		local k = p.khop[ten]
		if k then
			k.Transform = goc
		end
	end
end

-- ===================== GIAO DIỆN =====================
local function bo(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end
local function nhan(cha: Instance, chu: string, co: number, mau: Color3, dam: boolean): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = if dam then Enum.Font.GothamBold else Enum.Font.GothamMedium
	t.TextSize = co
	t.TextColor3 = mau
	t.Text = chu
	t.TextWrapped = true
	t.Parent = cha
	return t
end
local function nut(cha: Instance, chu: string, kt: UDim2, mau: Color3, lam: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Size = kt
	b.BackgroundColor3 = mau
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextWrapped = true
	b.Text = chu
	b.Parent = cha
	bo(b, 10)
	b.Activated:Connect(lam)
	return b
end

local thoat: () -> ()
local chup: () -> ()
local datXe: (boolean) -> ()

local function capNhatNut()
	local p = phien
	if not p or not ui.gui then
		return
	end
	local be = dangBeHang(p)
	for ma, b in ui.nutDang :: { [string]: TextButton } do
		b.BackgroundColor3 = if be then MAU.xam elseif p.dang == ma then p.cho.mau else MAU.the
		b.TextTransparency = if be then 0.5 else 0
	end
	local coXe = xeDangDo() ~= nil
	ui.nutXe.BackgroundColor3 = if p.coXe then MAU.xanh else MAU.the
	ui.nutXe.TextTransparency = if coXe then 0 else 0.5
	ui.nutXe.Text = if p.coXe then "🛵 Đang cùng xe" else "🛵 Cùng xe"
end

local function baoChu(chu: string)
	if ui.nhac then
		ui.nhac.Text = chu
		ui.nhac.Visible = chu ~= ""
	end
end

local function dungGui()
	local gui = Instance.new("ScreenGui")
	gui.Name = "CheckInGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.DisplayOrder = 60
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false
	ui.gui = gui

	-- khung ảnh: viền 4 cạnh + dải chữ dưới (có trong ảnh)
	local khung = Instance.new("Frame")
	khung.Name = "Khung"
	khung.Size = UDim2.fromScale(1, 1)
	khung.BackgroundTransparency = 1
	khung.Parent = gui
	ui.khung = khung
	ui.vien = {}
	for _, v in {
		{ UDim2.new(1, 0, 0.028, 0), UDim2.fromScale(0, 0) }, { UDim2.new(1, 0, 0.15, 0), UDim2.fromScale(0, 0.85) },
		{ UDim2.new(0.028, 0, 1, 0), UDim2.fromScale(0, 0) }, { UDim2.new(0.028, 0, 1, 0), UDim2.fromScale(0.972, 0) },
	} do
		local f = Instance.new("Frame")
		f.Size, f.Position = v[1], v[2]
		f.BorderSizePixel = 0
		if v[1].Y.Scale == 1 then -- viền dọc dày bằng viền ngang
			f.SizeConstraint = Enum.SizeConstraint.RelativeYY
			if v[2].X.Scale > 0 then
				f.AnchorPoint = Vector2.new(1, 0)
				f.Position = UDim2.fromScale(1, 0)
			end
		end
		f.Parent = khung
		table.insert(ui.vien, f)
	end
	local ten = nhan(khung, "", 20, Color3.new(1, 1, 1), true)
	ten.TextScaled = true
	ten.Size = UDim2.fromScale(0.62, 0.066)
	ten.Position = UDim2.fromScale(0.04, 0.863)
	ten.TextXAlignment = Enum.TextXAlignment.Left
	ui.ten = ten
	local dong2 = nhan(khung, "", 14, Color3.fromRGB(240, 240, 240), false)
	dong2.TextScaled = true
	dong2.Size = UDim2.fromScale(0.62, 0.046)
	dong2.Position = UDim2.fromScale(0.04, 0.936)
	dong2.TextXAlignment = Enum.TextXAlignment.Left
	ui.dong2 = dong2
	local logo = nhan(khung, "🛵 ShipStory", 20, Color3.new(1, 1, 1), true)
	logo.TextScaled = true
	logo.AnchorPoint = Vector2.new(1, 0)
	logo.Size = UDim2.fromScale(0.26, 0.07)
	logo.Position = UDim2.fromScale(0.96, 0.89)
	logo.TextXAlignment = Enum.TextXAlignment.Right

	-- hàng nút lúc ngắm (ẩn lúc bấm máy)
	local ngam = Instance.new("Frame")
	ngam.Name = "Ngam"
	ngam.AnchorPoint = Vector2.new(0.5, 1)
	ngam.Position = UDim2.fromScale(0.5, 0.835)
	ngam.Size = UDim2.fromOffset(724, 50)
	ngam.BackgroundTransparency = 1
	ngam.Parent = gui
	ui.ngam = ngam
	local hang = Instance.new("UIListLayout")
	hang.FillDirection = Enum.FillDirection.Horizontal
	hang.HorizontalAlignment = Enum.HorizontalAlignment.Center
	hang.SortOrder = Enum.SortOrder.LayoutOrder
	hang.Padding = UDim.new(0, 6)
	hang.Parent = ngam
	ui.nutDang = {}
	for i, d in CK.DANG do
		local b = nut(ngam, d.icon .. "\n" .. d.ten, UDim2.fromOffset(86, 50), MAU.the, function()
			local p = phien
			if p and not p.dangChup and not dangBeHang(p) then
				p.dang = d.ma
				capNhatNut()
			end
		end)
		b.TextSize = 12
		b.LayoutOrder = i
		b.Name = "Dang" .. d.ma
		ui.nutDang[d.ma] = b
	end
	ui.nutXe = nut(ngam, "🛵 Cùng xe", UDim2.fromOffset(96, 50), MAU.the, function()
		local p = phien
		if p and not p.dangChup then
			if not xeDangDo() then
				baoChu("Xe đang ở gara. Chạy xe tới đây rồi chụp cùng xe nhé")
				return
			end
			datXe(not p.coXe)
			capNhatNut()
		end
	end)
	ui.nutXe.Name = "CungXe"
	ui.nutXe.LayoutOrder = 10
	local phim = UserInputService.KeyboardEnabled
	local b1 = nut(ngam, if phim then "📸 Chụp [E]" else "📸 Chụp", UDim2.fromOffset(120, 50), Color3.fromRGB(232, 120, 20), function()
		chup()
	end)
	b1.Name = "Chup"
	b1.TextSize = 17
	b1.LayoutOrder = 11
	local b2 = nut(ngam, if phim then "Thoát [Q]" else "Thoát", UDim2.fromOffset(96, 50), MAU.xam, function()
		thoat()
	end)
	b2.Name = "Thoat"
	b2.LayoutOrder = 12

	local nhac = nhan(gui, "", 15, Color3.new(1, 1, 1), true)
	nhac.AnchorPoint = Vector2.new(0.5, 0)
	nhac.Position = UDim2.fromScale(0.5, 0.06)
	nhac.Size = UDim2.fromOffset(440, 34)
	nhac.BackgroundTransparency = 0.25
	nhac.BackgroundColor3 = MAU.nen
	nhac.Visible = false
	bo(nhac, 10)
	ui.nhac = nhac

	-- bảng xem lại ảnh
	local xem = Instance.new("Frame")
	xem.Name = "XemLai"
	xem.AnchorPoint = Vector2.new(0.5, 0.5)
	xem.Position = UDim2.fromScale(0.5, 0.5)
	xem.Size = UDim2.fromOffset(420, 318)
	xem.BackgroundColor3 = MAU.nen
	xem.Visible = false
	xem.ZIndex = 5
	xem.Parent = gui
	bo(xem, 14)
	ui.xem = xem
	local hinh = Instance.new("ImageLabel")
	hinh.Size = UDim2.fromOffset(396, 180)
	hinh.Position = UDim2.fromOffset(12, 12)
	hinh.BackgroundColor3 = MAU.the
	hinh.ScaleType = Enum.ScaleType.Fit
	hinh.Parent = xem
	bo(hinh, 8)
	ui.hinh = hinh
	local kq = nhan(xem, "", 14, MAU.vang, true)
	kq.Position = UDim2.fromOffset(12, 196)
	kq.Size = UDim2.fromOffset(396, 38)
	ui.kq = kq
	local khay = Instance.new("Frame")
	khay.BackgroundTransparency = 1
	khay.Position = UDim2.fromOffset(12, 238)
	khay.Size = UDim2.fromOffset(396, 72)
	khay.Parent = xem
	local luoi = Instance.new("UIGridLayout")
	luoi.CellSize = UDim2.fromOffset(195, 33)
	luoi.CellPadding = UDim2.fromOffset(6, 6)
	luoi.SortOrder = Enum.SortOrder.LayoutOrder
	luoi.Parent = khay
	ui.nutLuu = nut(khay, "💾 Lưu ảnh", UDim2.new(), MAU.xanh, function()
		if not anh then
			return
		end
		-- callback là bắt buộc (thiếu thì Studio có thể văng)
		local ok = pcall(function()
			CaptureService:PromptSaveCapturesToGallery({ anh }, function(kqLuu: any)
				local duoc = false
				if type(kqLuu) == "table" then
					for _, v in kqLuu do
						duoc = duoc or v == true
					end
				end
				if duoc and ui.nutLuu then
					ui.nutLuu.Text = "💾 Đã lưu"
				end
			end)
		end)
		if not ok then
			ui.kq.Text = "Máy này chưa lưu được ảnh"
		end
	end)
	ui.nutChiaSe = nut(khay, "📤 Chia sẻ", UDim2.new(), Color3.fromRGB(40, 110, 190), function()
		if not anh or not duocChiaSe then
			return
		end
		local ok = pcall(function()
			(CaptureService :: any):PromptShareCapture((Content :: any).fromObject(anh), "", function() end, function() end)
		end)
		if not ok then
			ui.kq.Text = "Máy này chưa chia sẻ được ảnh"
		end
	end)
	local chupLai = nut(khay, "🔁 Chụp lại", UDim2.new(), MAU.xam, function()
		if phien then
			xem.Visible = false
			ui.khung.Visible = true
			ui.ngam.Visible = true
			baoChu("")
		end
	end)
	local xong = nut(khay, "Xong", UDim2.new(), MAU.the, function()
		thoat()
	end)
	ui.nutLuu.Name, ui.nutChiaSe.Name, chupLai.Name, xong.Name = "Luu", "ChiaSe", "ChupLai", "Xong"
	ui.nutLuu.LayoutOrder, ui.nutChiaSe.LayoutOrder, chupLai.LayoutOrder, xong.LayoutOrder = 1, 2, 3, 4

	-- co giãn theo màn hình
	local tyLe: { UIScale } = {}
	for _, f in { ngam, nhac, xem } do
		local s = Instance.new("UIScale")
		s.Parent = f
		table.insert(tyLe, s)
	end
	ui.coGian = function()
		local cam = workspace.CurrentCamera
		if cam then
			local v = cam.ViewportSize
			local s = math.clamp(math.min(v.X / 780, v.Y / 350), 0.55, 1.4)
			for _, x in tyLe do
				x.Scale = s
			end
		end
	end
	gui.Parent = playerGui
end

local function chuKhung(p: Phien)
	local cho = p.cho
	for _, f in ui.vien do
		f.BackgroundColor3 = cho.mau
	end
	ui.ten.Text = "📍 " .. cho.ten
	local maXe = nguoiChoi:GetAttribute("XeMau") or nguoiChoi:GetAttribute("XeDangDung")
	local x = if typeof(maXe) == "string" then ThongSoXe.Lay(maXe) else nil
	local phan: { string } = {}
	if x then
		table.insert(phan, x.ten)
	end
	table.insert(phan, "Shipper cấp " .. tostring(nguoiChoi:GetAttribute("CapShipper") or 1))
	table.insert(phan, DongHo.DinhDang())
	ui.dong2.Text = table.concat(phan, " · ")
end

-- ===================== XE TRONG ẢNH (chỉ máy mình thấy) =====================
datXe = function(bat: boolean)
	local p = phien
	if not p or p.coXe == bat then
		return
	end
	if bat then
		local m = xeDangDo()
		if not m then
			return
		end
		p.xe, p.xeCu, p.xeDoCF = m, m:GetPivot(), nguoiChoi:GetAttribute("XeDoCF")
		local v: Vector3 = p.cho.xe
		m:PivotTo(CFrame.lookAt(v, v + p.cho.xeHuong) * CFrame.Angles(0, 0, rad(NGHIENG_XE)))
		p.coXe = true
	else
		-- trả xe về đúng chỗ đỗ; nếu server đã dời / cất xe trong lúc chụp thì để theo server
		local m, cu = p.xe, p.xeCu
		if m and m.Parent and cu then
			local nay = nguoiChoi:GetAttribute("XeDoCF")
			if nay == p.xeDoCF then
				m:PivotTo(cu)
			elseif typeof(nay) == "CFrame" then
				m:PivotTo(nay * CFrame.Angles(0, 0, rad(NGHIENG_XE)))
			end
		end
		p.xe, p.xeCu = nil, nil
		p.coXe = false
	end
end

-- ===================== NGƯỜI ĐI ĐƯỜNG CHE ỐNG KÍNH (chỉ ẩn trên máy mình, đi qua khỏi thì hiện lại) =====================
local function datAn(m: Instance, an: boolean)
	for _, k in m:GetDescendants() do
		if k:IsA("BasePart") then
			k.LocalTransparencyModifier = if an then 1 else 0
		end
	end
end
-- điểm q có nằm trong dải rộng RONG_CHE dọc đoạn a → b không (nhìn từ trên xuống)
local RONG_CHE = 3.2 -- studs
local function trongDai(q: Vector3, a: Vector3, b: Vector3): boolean
	local ab = Vector2.new(b.X - a.X, b.Z - a.Z)
	local aq = Vector2.new(q.X - a.X, q.Z - a.Z)
	local t = math.clamp(aq:Dot(ab) / ab:Dot(ab), 0, 1)
	return (aq - ab * t).Magnitude < RONG_CHE
end
local function anNguoiChe(p: Phien)
	for _, ten in { "NguoiDiDuong", "HangRong" } do
		local f = workspace:FindFirstChild(ten)
		if f then
			for _, m in f:GetChildren() do
				local than = m:FindFirstChild("Than") or m:FindFirstChildWhichIsA("BasePart", true)
				if than and than:IsA("BasePart") then
					local v = than.Position
					local che = trongDai(v, p.cho.cam, p.cho.dung) or (p.coXe and trongDai(v, p.cho.cam, p.cho.xe))
					if che ~= (p.nguoiAn[m] == true) then
						p.nguoiAn[m] = if che then true else nil
						datAn(m, che)
					end
				end
			end
		end
	end
end

-- ===================== KHUNG ẢNH TRƯỚC ỐNG KÍNH (chỉ có trong lúc bấm máy) =====================
local CACH = 1 -- studs từ máy quay tới tấm khung
local function dungTamKhung(p: Phien): Part?
	local cam = workspace.CurrentCamera
	if not cam then
		return nil
	end
	local v = cam.ViewportSize
	local cao = 2 * CACH * math.tan(rad(p.cho.fov) / 2)
	local tam = Instance.new("Part")
	tam.Name = "KhungAnh"
	tam.Size = Vector3.new(cao * v.X / v.Y, cao, 0.01) * 1.002
	tam.Transparency = 1
	tam.Anchored = true
	tam.CanCollide, tam.CanQuery, tam.CanTouch, tam.CastShadow = false, false, false, false
	tam.CFrame = CFrame.lookAt(p.cho.cam, p.cho.nhin) * CFrame.new(0, 0, -CACH - 0.005)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Back -- mặt quay về máy quay
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	sg.CanvasSize = v
	sg.LightInfluence = 0
	local khung = (ui.khung :: Frame):Clone()
	khung.Visible = true
	khung.Parent = sg
	sg.Parent = tam
	tam.Parent = workspace
	return tam
end

-- ===================== BẤM MÁY =====================
chup = function()
	local p = phien
	if not p or p.dangChup or ui.xem.Visible then
		return
	end
	p.dangChup = true
	baoChu("")
	ui.ngam.Visible = false
	chuKhung(p)
	p.tamKhung = dungTamKhung(p)
	RunService.RenderStepped:Wait()
	RunService.RenderStepped:Wait()
	task.wait(0.15) -- chờ tấm khung vẽ xong chữ
	if phien ~= p then
		return -- đã thoát trong lúc chờ (thoat đã trả lại giao diện)
	end
	local xong, ketQua, hinh = false, nil :: any, nil :: any
	local ok, loi = pcall(function()
		CaptureService:TakeScreenshotCaptureAsync(function(kq: any, c: any)
			xong, ketQua, hinh = true, kq, c
		end, { UICaptureMode = Enum.UICaptureMode.None } :: any)
	end)
	if not ok then
		warn("[CheckIn] Không chụp được: " .. tostring(loi))
		xong = true
	end
	local han = os.clock() + CHO_CHUP
	while not xong and os.clock() < han do
		task.wait(0.05)
	end
	if p.tamKhung then
		p.tamKhung:Destroy()
		p.tamKhung = nil
	end
	if phien ~= p then
		return
	end
	p.dangChup = false
	anh = if ketQua == Enum.ScreenshotCaptureResult.Success then hinh else nil
	-- check-in tính theo việc đứng đúng chỗ và bấm máy, máy không hỗ trợ chụp vẫn được tính (server kiểm tra khoảng cách)
	if R then
		R:FireServer("Chup", p.cho.ma)
	end
	(ui.nutLuu :: TextButton).Text = "💾 Lưu ảnh"
	ui.nutLuu.Visible = anh ~= nil
	ui.nutChiaSe.Visible = anh ~= nil and duocChiaSe
	ui.hinh.Visible = anh ~= nil
	if anh then
		ui.kq.Text = "Ảnh đẹp đó! Lưu lại làm kỷ niệm nhé"
		pcall(function()
			ui.hinh.ImageContent = (Content :: any).fromObject(anh)
		end)
	elseif ketQua == Enum.ScreenshotCaptureResult.NoSpaceOnDevice then
		ui.kq.Text = "Máy hết chỗ trống nên chưa chụp được ảnh"
	else
		ui.kq.Text = "Máy này chưa chụp được ảnh trong game"
	end
	ui.khung.Visible = false
	ui.xem.Visible = true
end

-- ===================== VÀO / RA CHẾ ĐỘ CHỤP =====================
thoat = function()
	local p = phien
	if not p then
		return
	end
	phien = nil
	RunService:UnbindFromRenderStep(TEN_CAMERA)
	ContextActionService:UnbindAction(TEN_PHIM)
	for _, k in p.ketNoi do
		k:Disconnect()
	end
	phien = p -- datXe đọc phien
	pcall(datXe, false)
	phien = nil
	if p.tamKhung then
		p.tamKhung:Destroy()
		p.tamKhung = nil
	end
	for m in p.nguoiAn do
		datAn(m, false)
	end
	for hum, loai in p.tenAn do
		if hum.Parent then
			hum.DisplayDistanceType = loai
		end
	end
	for _, v in p.vongAn do
		v.LocalTransparencyModifier = 0
	end
	local cam = workspace.CurrentCamera
	if cam then
		cam.FieldOfView = p.fov
		cam.CameraType = Enum.CameraType.Custom
	end
	dieuKhien(true)
	for _, g in p.guiAn do
		if g.Parent then
			g.Enabled = true
		end
	end
	if ui.gui then
		ui.gui.Enabled = false
		ui.xem.Visible = false
		pcall(function()
			ui.hinh.ImageContent = (Content :: any).none
		end)
	end
	anh = nil
end

local function vao(cho: any)
	local nv, hum, goc = nhanVat()
	local cam = workspace.CurrentCamera
	if phien or not nv or not hum or not goc or not cam or biChan() or hum.Sit then
		return
	end
	if not ui.gui then
		dungGui()
	end
	local p: Phien = {
		cho = cho, nv = nv, hum = hum, dang = "Vay", coXe = false, ketNoi = {}, guiAn = {}, tenAn = {}, vongAn = {},
		fov = cam.FieldOfView, xe = nil, xeCu = nil, xeDoCF = nil, tamKhung = nil, khop = {}, nguoiAn = {}, lucAn = 0, dangChup = false,
	}
	phien = p
	-- ẩn giao diện game (chỉ nhớ những cái mình tắt; TouchGui do PlayerModule tự ẩn / hiện theo điều khiển)
	for _, g in playerGui:GetDescendants() do
		if g:IsA("LayerCollector") and g ~= ui.gui and g.Name ~= "TouchGui" and g.Enabled then
			g.Enabled = false
			table.insert(p.guiAn, g)
		end
	end
	dieuKhien(false)
	-- tên trên đầu người chơi + nhãn gắn trên người
	for _, nguoi in Players:GetPlayers() do
		local m = nguoi.Character
		local h = m and m:FindFirstChildOfClass("Humanoid")
		if m and h then
			p.tenAn[h] = h.DisplayDistanceType
			h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			for _, b in m:GetDescendants() do
				if b:IsA("BillboardGui") and b.Enabled then
					b.Enabled = false
					table.insert(p.guiAn, b)
				end
			end
		end
	end
	local khu = workspace:FindFirstChild("Khu1")
	local thuMuc = khu and khu:FindFirstChild("CheckIn")
	local moHinh = thuMuc and thuMuc:FindFirstChild(cho.ma)
	local vong = moHinh and moHinh:FindFirstChild("Vong")
	if vong and vong:IsA("BasePart") then
		vong.LocalTransparencyModifier = 1
		table.insert(p.vongAn, vong)
	end
	-- nhân vật vào chỗ đứng, quay mặt về máy quay
	local dung: Vector3 = cho.dung
	local cao = hum.HipHeight + goc.Size.Y / 2
	if hum.RigType == Enum.HumanoidRigType.R6 then
		cao = 3
	end
	local viTri = Vector3.new(dung.X, dung.Y + cao, dung.Z)
	hum:Move(Vector3.zero)
	goc.AssemblyLinearVelocity = Vector3.zero
	nv:PivotTo(CFrame.lookAt(viTri, Vector3.new(cho.cam.X, viTri.Y, cho.cam.Z)) * goc.CFrame:ToObjectSpace(nv:GetPivot()))
	-- khớp tay
	for _, ten in TEN_KHOP do
		local k = nv:FindFirstChild(ten, true)
		if k and (k:IsA("AnimationConstraint") or k:IsA("Motor6D")) then
			p.khop[ten] = k
		end
	end
	table.insert(p.ketNoi, RunService.Stepped:Connect(giuDang))
	-- máy quay: chạy sau mọi bước máy quay khác của game
	local cf = CFrame.lookAt(cho.cam, cho.nhin)
	RunService:BindToRenderStep(TEN_CAMERA, Enum.RenderPriority.Camera.Value + 50, function()
		local c = workspace.CurrentCamera
		if c then
			c.CameraType = Enum.CameraType.Scriptable
			c.FieldOfView = cho.fov
			c.CFrame = cf
			c.Focus = CFrame.new(cho.dung)
		end
		if os.clock() - p.lucAn > 0.1 then
			p.lucAn = os.clock()
			anNguoiChe(p)
		end
	end)
	-- phím: E chụp, Q thoát, nuốt các phím hành động khác của game
	ContextActionService:BindActionAtPriority(TEN_PHIM, function(_, tt: Enum.UserInputState, vao_: InputObject)
		if tt == Enum.UserInputState.Begin then
			if vao_.KeyCode == Enum.KeyCode.E or vao_.KeyCode == Enum.KeyCode.ButtonX then
				task.spawn(chup)
			elseif vao_.KeyCode == Enum.KeyCode.Q or vao_.KeyCode == Enum.KeyCode.ButtonB then
				thoat()
			end
		end
		return Enum.ContextActionResult.Sink
	end, false, 3000, Enum.KeyCode.E, Enum.KeyCode.Q, Enum.KeyCode.R, Enum.KeyCode.L, Enum.KeyCode.J, Enum.KeyCode.K, Enum.KeyCode.T,
		Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonB, Enum.KeyCode.ButtonR1)
	-- tự thoát khi có việc khác
	for _, ten in CHAN do
		table.insert(p.ketNoi, nguoiChoi:GetAttributeChangedSignal(ten):Connect(function()
			if biChan() then
				thoat()
			end
		end))
	end
	table.insert(p.ketNoi, nv:GetAttributeChangedSignal("DangBeHang"):Connect(capNhatNut))
	table.insert(p.ketNoi, hum.Died:Connect(thoat))
	table.insert(p.ketNoi, nguoiChoi.CharacterRemoving:Connect(function()
		thoat()
	end))
	table.insert(p.ketNoi, cam:GetPropertyChangedSignal("ViewportSize"):Connect(ui.coGian))

	ui.coGian()
	chuKhung(p)
	ui.khung.Visible, ui.ngam.Visible, ui.xem.Visible = true, true, false
	baoChu(if dangBeHang(p) then "Đang bê hàng nên giữ nguyên dáng ôm hàng" else "")
	capNhatNut()
	ui.gui.Enabled = true
end

-- ===================== KẾT QUẢ TỪ SERVER =====================
if R then
	R.OnClientEvent:Connect(function(lenh: any, d: any)
		if not phien or not ui.xem.Visible then
			return
		end
		if lenh == "Xong" and type(d) == "table" then
			local cho = CK.Lay(d.ma)
			if d.huyHieu then
				ui.kq.Text = string.format("🎉 Đủ %d chỗ! Nhận huy hiệu 📸 %s (xem trong 📒 Sổ tay)", d.tong, CK.TEN_HUY_HIEU)
			elseif cho and d.lanDau then
				ui.kq.Text = string.format("📍 Đã check-in %s (%d/%d)", cho.ten, d.dem, d.tong)
			end
		elseif lenh == "Loi" and type(d) == "string" then
			ui.kq.Text = d
		end
	end)
end

-- ===================== NÚT "📸 Chụp ảnh" KHI ĐỨNG GẦN =====================
while true do
	task.wait(0.3)
	local dat = false
	if not phien and R and nguoiChoi:GetAttribute("DuLieuSanSang") == true and not biChan() then
		local _, hum, goc = nhanVat()
		if hum and goc and not hum.Sit then
			for _, cho in CK.DS do
				local v = goc.Position
				local d1 = (Vector3.new(cho.dung.X, v.Y, cho.dung.Z) - v).Magnitude
				local d2 = (Vector3.new(cho.bien.X, v.Y, cho.bien.Z) - v).Magnitude
				local d = math.min(d1, d2)
				if d <= CK.BAN_KINH_NUT and math.abs(v.Y - cho.dung.Y) < 8 then
					HanhDong.Dat("CheckIn", "📸 Chụp ảnh", cho.mau, false, function()
						vao(cho)
					end, 40, d)
					dat = true
					break
				end
			end
		end
	end
	if not dat then
		HanhDong.Dat("CheckIn", nil)
	end
end
