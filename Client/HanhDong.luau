--!strict
-- HanhDong (ModuleScript, StarterPlayerScripts/Client) — NÚT HÀNH ĐỘNG CHUNG cả game (05/12, #129)
-- Mọi tính năng "đứng gần thì bấm / giữ" (lấy · giao hàng, đổ xăng · cứu hộ · đẩy giúp, cắm · rút sạc, cửa hàng xe, nhà xe,
-- Chợ xe cũ, ngồi trà, ăn tại quán, mua đồ…) KHÔNG tự vẽ nút / tự bắt phím nữa mà gửi "đề xuất" vào đây.
--   • Mỗi lúc chỉ 1 NÚT CHÍNH (giữ 0,5 giây · máy tính giữ E · tay cầm giữ X): đề xuất có ưu tiên cao nhất, cùng ưu tiên thì gần nhất.
--   • Còn việc thứ 2 ở gần (khác tính năng) → 1 NÚT PHỤ nhỏ bên phải (phím R · tay cầm D-pad phải).
--   • Thông báo trạng thái (không bấm được, vd "🔌 Đang sạc · còn 9 giây") → dòng nhỏ dưới dòng giờ + thanh ⚡ (góc trái),
--     không chiếm giữa màn hình.
-- Ưu tiên gợi ý: giao / lấy hàng 100 · xăng 90 · sạc 80 · cửa hàng xe / nhà xe / Chợ xe cũ 60 · trà / ăn 50 · mua đồ 45.
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local HanhDong = {}

type DeXuat = { nguon: string, chu: string, mau: Color3, giu: boolean, lam: () -> (), uuTien: number, kc: number, luc: number }
local deXuat: { [string]: DeXuat } = {}
local trangThai: { [string]: { chu: string, luc: number } } = {}
local ui: { [string]: any } = {}
local chinh: DeXuat? = nil
local phu: DeXuat? = nil
local CU = 1.0 -- đề xuất không được gửi lại quá 1 giây thì bỏ (tính năng quên xóa)

-- ===================== API cho các tính năng =====================
-- chu = nil để xóa. giu = phải giữ 0,5 giây (việc tốn tiền / không hoàn tác); false = chạm là làm.
function HanhDong.Dat(nguon: string, chu: string?, mau: Color3?, giu: boolean?, lam: (() -> ())?, uuTien: number?, kc: number?)
	if not chu or not lam then
		deXuat[nguon] = nil
		return
	end
	deXuat[nguon] = { nguon = nguon, chu = chu, mau = mau or Color3.fromRGB(232, 120, 20), giu = giu == true, lam = lam,
		uuTien = uuTien or 50, kc = kc or 0, luc = os.clock() }
end
function HanhDong.TrangThai(nguon: string, chu: string?)
	if chu then
		trangThai[nguon] = { chu = chu, luc = os.clock() }
	else
		trangThai[nguon] = nil
	end
end

-- ===================== GIAO DIỆN =====================
local function bo(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end
local function taoNut(gui: ScreenGui, ten: string, kt: UDim2, viTri: UDim2, neo: Vector2, co: number): (TextButton, Frame)
	local b = Instance.new("TextButton")
	b.Name = ten
	b.AnchorPoint = neo
	b.Position = viTri
	b.Size = kt
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = co
	b.TextWrapped = true
	b.AutoButtonColor = false
	b.Visible = false
	b.ZIndex = 18
	b.Parent = gui
	bo(b, 12)
	local day = Instance.new("Frame") -- vạch trắng chạy khi đang giữ
	day.Name = "DangGiu"
	day.Size = UDim2.fromScale(0, 1)
	day.BackgroundColor3 = Color3.new(1, 1, 1)
	day.BackgroundTransparency = 0.6
	day.BorderSizePixel = 0
	day.ZIndex = 19
	day.Parent = b
	bo(day, 12)
	return b, day
end

-- ===================== GIỮ NÚT =====================
local phien = { chinh = 0, phu = 0 }
local function batDau(loai: string)
	local d = if loai == "chinh" then chinh else phu
	if not d then
		return
	end
	if not d.giu then
		d.lam()
		return
	end
	phien[loai] += 1
	local p, bd, nguon, chu = phien[loai], os.clock(), d.nguon, d.chu
	local day = if loai == "chinh" then ui.dayChinh else ui.dayPhu
	task.spawn(function()
		while phien[loai] == p do
			local t = (os.clock() - bd) / 0.5
			day.Size = UDim2.fromScale(math.min(t, 1), 1)
			if t >= 1 then
				phien[loai] += 1
				day.Size = UDim2.fromScale(0, 1)
				-- vẫn là đúng việc đó (cùng tính năng, cùng chữ) thì mới làm
				local hienTai = deXuat[nguon]
				if hienTai and hienTai.chu == chu then
					hienTai.lam()
				end
				return
			end
			task.wait()
		end
		day.Size = UDim2.fromScale(0, 1)
	end)
end
local function tha(loai: string)
	phien[loai] += 1
end

-- ===================== MỖI KHUNG HÌNH: chọn nút chính / phụ =====================
local function hon(a: DeXuat, b: DeXuat): boolean
	if a.uuTien ~= b.uuTien then
		return a.uuTien > b.uuTien
	end
	return a.kc < b.kc
end
local function capNhat()
	local bayGio = os.clock()
	local ds: { DeXuat } = {}
	for k, d in deXuat do
		if bayGio - d.luc > CU then
			deXuat[k] = nil
		else
			table.insert(ds, d)
		end
	end
	table.sort(ds, hon)
	local moiChinh, moiPhu = ds[1], ds[2]
	if not chinh or not moiChinh or chinh.nguon ~= moiChinh.nguon or chinh.chu ~= moiChinh.chu then
		tha("chinh")
		ui.dayChinh.Size = UDim2.fromScale(0, 1)
	end
	if not phu or not moiPhu or phu.nguon ~= moiPhu.nguon or phu.chu ~= moiPhu.chu then
		tha("phu")
		ui.dayPhu.Size = UDim2.fromScale(0, 1)
	end
	chinh, phu = moiChinh, moiPhu
	local banPhim = UserInputService.KeyboardEnabled
	ui.chinh.Visible = chinh ~= nil
	if chinh then
		ui.chinh.Text = chinh.chu .. (if banPhim then "  [E]" else "")
		ui.chinh.BackgroundColor3 = chinh.mau
	end
	ui.phu.Visible = phu ~= nil
	if phu then
		ui.phu.Text = phu.chu .. (if banPhim then "  [R]" else "")
		ui.phu.BackgroundColor3 = phu.mau:Lerp(Color3.fromRGB(30, 32, 40), 0.25)
	end
	-- dòng trạng thái (góc trái, dưới dòng giờ)
	local dong: { string } = {}
	for k, t in trangThai do
		if bayGio - t.luc > 2 then
			trangThai[k] = nil
		else
			table.insert(dong, t.chu)
		end
	end
	ui.trangThai.Visible = #dong > 0
	if #dong > 0 then
		ui.trangThai.Text = table.concat(dong, "\n")
	end
end

function HanhDong.KhoiTao(gui: ScreenGui)
	ui.chinh, ui.dayChinh = taoNut(gui, "NutHanhDong", UDim2.fromOffset(270, 52), UDim2.new(0.5, 0, 1, -106), Vector2.new(0.5, 1), 17)
	ui.phu, ui.dayPhu = taoNut(gui, "NutHanhDongPhu", UDim2.fromOffset(180, 42), UDim2.new(0.5, 145, 1, -111), Vector2.new(0, 1), 13)
	ui.phu.BackgroundTransparency = 0.1
	-- dòng trạng thái: nằm trong khung dòng giờ (Client/NgayDem) nếu có
	local t = Instance.new("TextLabel")
	t.Name = "TrangThai"
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, -10, 0, 0)
	t.AutomaticSize = Enum.AutomaticSize.Y
	t.TextWrapped = true
	t.Font = Enum.Font.GothamMedium
	t.TextSize = 11
	t.TextColor3 = Color3.fromRGB(150, 230, 255)
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.LayoutOrder = 10
	t.Visible = false
	local dong = gui:FindFirstChild("DongHoGame")
	if dong then
		t.Parent = dong
	else
		t.Position = UDim2.fromOffset(14, 200)
		t.Size = UDim2.fromOffset(150, 0)
		t.Parent = gui
	end
	ui.trangThai = t
	for loai, b in { chinh = ui.chinh, phu = ui.phu } do
		b.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				batDau(loai)
			end
		end)
		b.InputEnded:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				tha(loai)
			end
		end)
	end
	-- phím: ưu tiên THẤP (1000) để bảng đang mở (cửa hàng xe, Chợ xe cũ… ưu tiên 1500–1700) vẫn dùng được E / R của chúng
	local function phim(loai: string): (string, Enum.UserInputState, InputObject) -> Enum.ContextActionResult
		return function(_, tt: Enum.UserInputState): Enum.ContextActionResult
			local d = if loai == "chinh" then chinh else phu
			if tt == Enum.UserInputState.Begin then
				if not d then
					return Enum.ContextActionResult.Pass
				end
				batDau(loai)
				return Enum.ContextActionResult.Sink
			elseif tt == Enum.UserInputState.End or tt == Enum.UserInputState.Cancel then
				tha(loai)
			end
			return Enum.ContextActionResult.Pass
		end
	end
	ContextActionService:BindActionAtPriority("HanhDong_Chinh", phim("chinh"), false, 1000, Enum.KeyCode.E, Enum.KeyCode.ButtonX)
	ContextActionService:BindActionAtPriority("HanhDong_Phu", phim("phu"), false, 1000, Enum.KeyCode.R, Enum.KeyCode.DPadRight)
	RunService.Heartbeat:Connect(capNhat)
end

return HanhDong
