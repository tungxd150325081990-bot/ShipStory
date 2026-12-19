--!strict
-- ChoXeCu (ModuleScript, StarterPlayerScripts/Client) — bước 3.11 phần 2 (#120): bán xe cho Chú Tư (chỉ hiển thị + gửi Ý ĐỊNH)
--   • Đứng ở vạch vàng trước quầy Chú Tư (Chợ xe cũ, dải bãi dọc chợ Đồng Xuân) → nút "🤝 Bán xe cho Chú Tư" (máy tính: E).
--   • 📱 tab Cài đặt → "📞 Thu mua xe tận nơi": bán ở bất kỳ đâu, 80% giá chợ, không mặc cả.
--   • Bảng: mỗi xe 1 dòng (giá mua, độ bền, giá Chú Tư trả), nút "🗣️ Mặc cả" (ở chợ, mỗi xe 1 lần) và
--     "💰 Bán" (giữ 0,5 giây rồi xác nhận lần 2). Xe không bán được thì hiện lý do.
--   • Phím (#121): dòng đang chọn có viền vàng · W / S (↑ / ↓) chọn xe · giữ E bán · R mặc cả ·
--     hộp xác nhận: E / Enter = Bán, Q = Thôi. Tay cầm: D-pad chọn, giữ X bán, Y mặc cả, A / B xác nhận / thôi.
--     Điện thoại: chạm dòng để chọn, chạm giữ nút Bán.
--   • 4.7 (#132): tab "🛒 Mua xe cũ" (nút phụ [R] "Mua xe cũ của Chú Tư" ở chợ, hoặc bấm tab trong bảng): 3 xe cũ 70% giá,
--     độ bền 70%, giữ nút Mua 0,5 giây rồi xác nhận.
-- Server tự tính giá, kiểm tra vị trí, xóa xe + cộng tiền (Client chỉ gửi mã xe).
--   • Sửa 18/12 (#152): lời Chú Tư (mặc cả, mua / bán xong ở chợ) hiện bằng bong bóng trên đầu Chú Tư (Client/BongThoai);
--     dòng thông báo chỉ còn tiền / xe. Bán tận nơi (Chú Tư không đứng đó) hoặc Chú Tư chưa tải thì lời vẫn ghi trong thông báo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer
local ChoXeCu = {}
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any -- #129: nút / phím E dùng chung
local BongThoai = require(script.Parent:WaitForChild("BongThoai") :: ModuleScript) :: any -- #152: lời Chú Tư thành bong bóng

local GAN_MO = 12 -- studs: đứng gần vạch thế này mới hiện nút
local XA_DONG = 24 -- đi xa hơn thì tự đóng bảng (chế độ ở chợ)

local MAU = {
	nen = Color3.fromRGB(18, 20, 26),
	the = Color3.fromRGB(30, 33, 42),
	the2 = Color3.fromRGB(40, 44, 56),
	chu = Color3.fromRGB(235, 238, 245),
	phu = Color3.fromRGB(150, 156, 170),
	xanh = Color3.fromRGB(47, 140, 255),
	la = Color3.fromRGB(40, 160, 90),
	vang = Color3.fromRGB(255, 196, 40),
	do_ = Color3.fromRGB(230, 80, 70),
	nau = Color3.fromRGB(150, 60, 50),
	mo = Color3.fromRGB(108, 112, 124), -- Sửa 11/12 (soát lại): chữ mờ cho dòng xe không bán được
}
local ICON_KHUNG = { XeDap = "🚲", XeSo = "🏍️", XeGa = "🛵" }

type NgCanh = { gui: ScreenGui, dangLai: () -> boolean }
local nc: NgCanh? = nil
local remote: RemoteEvent? = nil
local ui: { [string]: any } = {}
local moBang = false
local tanNoi = false -- đang mở bằng 📱 thu mua tận nơi
local cheDo = "ban" -- "ban" (Chú Tư thu mua) | "mua" (mua xe cũ, 4.7)
local duLieu: { [string]: any }? = nil
local duLieuMua: { [string]: any }? = nil
-- các dòng bán được trên bảng (để chọn bằng phím) + dòng đang chọn
type DongBan = { x: any, khung: GuiObject, vien: UIStroke, nutBan: TextButton?, giu: { bat: () -> (), tha: () -> () }?, macCa: TextButton?, nhanNut: string? }
local dongBan: { DongBan } = {}
local chon = 1

-- ===================== TIỆN ÍCH =====================
local function tien(x: number): string
	return DonVi.DinhDangTien(math.floor(x + 0.5))
end

local function bo(g: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = g
end

local function nhan(cha: Instance, chu: string, co: number, dam: boolean?, mau: Color3?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = chu
	t.TextSize = co
	t.Font = if dam then Enum.Font.GothamBold else Enum.Font.GothamMedium
	t.TextColor3 = mau or MAU.chu
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextWrapped = true
	t.Size = UDim2.new(1, 0, 0, co + 4)
	t.Parent = cha
	return t
end

local function nut(cha: Instance, chu: string, mau: Color3, kt: UDim2): TextButton
	local b = Instance.new("TextButton")
	b.Text = chu
	b.TextSize = 14
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = Color3.new(1, 1, 1)
	b.BackgroundColor3 = mau
	b.AutoButtonColor = true
	b.Size = kt
	b.Parent = cha
	bo(b, 10)
	return b
end

local function kcToiCho(): number
	local r = remote
	local p = r and r:GetAttribute("ViTriChoXe")
	local nv = nguoiChoi.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	if typeof(p) ~= "Vector3" or not (h and h:IsA("BasePart")) then
		return math.huge
	end
	return (Vector3.new(h.Position.X, 0, h.Position.Z) - Vector3.new(p.X, 0, p.Z)).Magnitude
end

-- Sửa 13/12 (🟡): bảng 📱 thu mua tận nơi tự đóng khi đi xa chỗ mở bảng > 40 studs hoặc nhân vật chết
local viTriMoTanNoi: Vector3? = nil
local function nenDongTanNoi(): boolean
	local nv = nguoiChoi.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	if not (h and h:IsA("BasePart")) or not hum or hum.Health <= 0 then
		return true
	end
	local p0 = viTriMoTanNoi
	return p0 ~= nil and (h.Position - p0).Magnitude > 40
end

local baoDen = 0
local function bao(chu: string, giay: number?, mau: Color3?)
	ui.bao.Text = chu
	ui.bao.BackgroundColor3 = mau or MAU.xanh
	ui.bao.Visible = true
	baoDen = os.clock() + (giay or 3)
end

-- #152: Chú Tư nói bằng bong bóng trên đầu (Workspace/Khu1/ChoXeCu/ChuTu, mình đứng trong 40 studs).
-- Trả về "" nếu đã hiện bong bóng, hoặc "\n🧔 Chú Tư: câu" để ghi vào thông báo khi Chú Tư chưa tải / mình ở xa.
local bongChuTu: any = nil
local function chuTuNoi(cau: string): string
	local khu = workspace:FindFirstChild("Khu1")
	local cho = khu and khu:FindFirstChild("ChoXeCu")
	local dau = BongThoai.TimDau(cho and cho:FindFirstChild("ChuTu"))
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
	if dau and hrp and hrp:IsA("BasePart") and (dau.Position - hrp.Position).Magnitude < 40 then
		if not bongChuTu then
			bongChuTu = BongThoai.Tao("BongThoaiChuTu", 240)
			local quay = cho and cho:FindFirstChild("QuayChuTu")
			local nhan = quay and quay:FindFirstChild("Nhan")
			if nhan then
				BongThoai.AnKem(bongChuTu, { nhan }) -- nhãn "Chú Tư · mua bán xe cũ" trên quầy nằm đúng chỗ bong bóng
			end
		end
		BongThoai.Noi(bongChuTu, dau, "🧔 Chú Tư", cau)
		return ""
	end
	return "\n🧔 Chú Tư: " .. cau
end

-- nút giữ 0,5 giây
local function ganGiu(b: TextButton, lam: () -> ()): { bat: () -> (), tha: () -> () }
	local thanhGiu = Instance.new("Frame")
	thanhGiu.Size = UDim2.fromScale(0, 1)
	thanhGiu.BackgroundColor3 = Color3.new(1, 1, 1)
	thanhGiu.BackgroundTransparency = 0.6
	thanhGiu.BorderSizePixel = 0
	thanhGiu.Parent = b
	bo(thanhGiu, 10)
	local phien = 0
	local function bat()
		phien += 1
		local p, bd = phien, os.clock()
		task.spawn(function()
			while phien == p do
				-- Sửa 11/12 (soát lại): bảng vẽ lại (veBang) giữa lúc giữ → nút cũ đã bị hủy → dừng, không làm việc của dòng cũ
				if not b.Parent then
					phien += 1
					return
				end
				local t = (os.clock() - bd) / 0.5
				thanhGiu.Size = UDim2.fromScale(math.min(t, 1), 1)
				if t >= 1 then
					phien += 1
					thanhGiu.Size = UDim2.fromScale(0, 1)
					lam()
					return
				end
				task.wait()
			end
			thanhGiu.Size = UDim2.fromScale(0, 1)
		end)
	end
	local function tha()
		phien += 1
	end
	b.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			bat()
		end
	end)
	b.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			tha()
		end
	end)
	return { bat = bat, tha = tha }
end

-- chữ phím tắt ghi trên nút (máy tính / tay cầm; điện thoại không ghi)
local function phim(may: string, tay: string): string
	if UserInputService.GamepadEnabled then
		return "  [" .. tay .. "]"
	elseif UserInputService.KeyboardEnabled then
		return "  [" .. may .. "]"
	end
	return ""
end

local function xacNhan(cau: string, dongY: () -> (), chuNut: string?)
	ui.xnDongY.Text = (chuNut or "💰 Bán") .. phim("E", "A")
	ui.xnCau.Text = cau
	ui.xacNhan.Visible = true
	ui.lamXacNhan = dongY
end

-- ===================== BẢNG =====================
local function xoaDs()
	for _, c in ui.ds:GetChildren() do
		if not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end
end

-- tô viền dòng đang chọn + ghi phím tắt lên nút của dòng đó
local function veChon()
	for i, d in dongBan do
		local dangChon = i == chon
		d.vien.Enabled = dangChon
		if d.nutBan then
			d.nutBan.Text = (d.nhanNut or "💰 Bán") .. " · " .. tien(d.x.gia) .. (if dangChon then phim("E", "X") else "")
		end
		if d.macCa then
			d.macCa.Text = "🗣️ Mặc cả" .. (if dangChon then phim("R", "Y") else "")
		end
	end
	local d = dongBan[chon]
	if d then
		-- cuộn cho dòng đang chọn nằm trong khung
		local ds = ui.ds :: ScrollingFrame
		local tren = d.khung.AbsolutePosition.Y - ds.AbsolutePosition.Y + ds.CanvasPosition.Y
		if tren < ds.CanvasPosition.Y then
			ds.CanvasPosition = Vector2.new(0, tren)
		elseif tren + d.khung.AbsoluteSize.Y > ds.CanvasPosition.Y + ds.AbsoluteSize.Y then
			ds.CanvasPosition = Vector2.new(0, tren + d.khung.AbsoluteSize.Y - ds.AbsoluteSize.Y)
		end
	end
end

-- 4.7 (#132): bảng mua xe cũ
local function veBangMua()
	ui.tieuDe.Text = "🛒 Chợ xe cũ · Chú Tư bán xe cũ"
	local d = duLieuMua
	if not d then
		ui.phuDe.Text = "Chú Tư đang dắt xe ra…"
		return
	end
	ui.phuDe.Text = string.format("Xe cũ: 70%% giá mới · độ bền 70%% (sửa ở tiệm số 4 Trần Quang Khải) · gara %d/%d chỗ · Chú Tư đổi xe sau %d phút",
		d.cho or 0, d.toiDa or 3, math.max(1, math.ceil((d.con or 0) / 60)))
	for i, x in d.ds do
		local f = Instance.new("TextButton")
		f.Text = ""
		f.AutoButtonColor = false
		f.BackgroundColor3 = MAU.the2
		f.Size = UDim2.new(1, -6, 0, 64)
		f.LayoutOrder = i
		f.Parent = ui.ds
		bo(f, 10)
		local t1 = nhan(f, string.format("%s %s (cũ)", ICON_KHUNG[x.khung] or "", x.ten), 15, true)
		t1.Size = UDim2.new(0.6, 0, 0, 20)
		t1.Position = UDim2.fromOffset(10, 6)
		-- 4.9 (#136): xe cần bằng mà mình chưa có thì ghi rõ (server cũng chặn khi mua)
		local canBang = typeof(x.bang) == "string" and x.bang ~= "" and not (x.bang == "A1" and nguoiChoi:GetAttribute("BangA1") == true)
		local t2 = nhan(f, string.format("%sGiá mới %s · bền %d%% · %s", if canBang then ("⛔ Cần bằng " .. x.bang .. " · ") else "",
			tien(x.giaMoi), x.ben, tostring(x.gioiThieu or "")), 12, false, if canBang then Color3.fromRGB(255, 150, 130) else MAU.phu)
		t2.Size = UDim2.new(0.6, 0, 0, 34)
		t2.Position = UDim2.fromOffset(10, 28)
		local b = nut(f, "🛒 Mua · " .. tien(x.gia), MAU.la, UDim2.new(0.36, -8, 0, 42))
		b.AnchorPoint = Vector2.new(1, 0.5)
		b.Position = UDim2.new(1, -8, 0.5, 0)
		b.TextSize = 12
		local giu = ganGiu(b, function()
			xacNhan(string.format("Mua %s cũ (bền %d%%) giá %s?\nXe thành xe đang dùng, xe đang ngoài đường tự về gara.", x.ten, x.ben, tien(x.gia)), function()
				if remote then
					remote:FireServer("MuaCu", x.id)
				end
			end, "🛒 Mua")
		end)
		local vien = Instance.new("UIStroke")
		vien.Color = MAU.vang
		vien.Thickness = 2
		vien.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		vien.Enabled = false
		vien.Parent = f
		table.insert(dongBan, { x = x, khung = f, vien = vien, nutBan = b, giu = giu, nhanNut = "🛒 Mua" })
		local thu = #dongBan
		f.Activated:Connect(function()
			chon = thu
			veChon()
		end)
	end
	chon = math.clamp(chon, 1, math.max(1, #dongBan))
	veChon()
	if #d.ds == 0 then
		local g = nhan(ui.ds, "Chú Tư bán hết xe cũ rồi, lát nữa quay lại nhé.", 13, false, MAU.phu)
		g.Size = UDim2.new(1, -6, 0, 40)
	end
end

local function veBang()
	ui.tabBan.Visible = not tanNoi
	ui.tabMua.Visible = not tanNoi
	ui.tabBan.BackgroundColor3 = if cheDo == "ban" then MAU.nau else MAU.the
	ui.tabMua.BackgroundColor3 = if cheDo == "mua" then MAU.la else MAU.the
	ui.tieuDe.Text = if tanNoi then "📞 Thu mua xe tận nơi · 80% giá chợ" else "🤝 Chợ xe cũ · Chú Tư thu mua"
	xoaDs()
	table.clear(dongBan)
	if cheDo == "mua" then
		veBangMua()
		return
	end
	local d = duLieu
	if not d then
		ui.phuDe.Text = if tanNoi then "Đang gọi Chú Tư…" else "Chú Tư đang xem xe…"
		return
	end
	ui.phuDe.Text = if tanNoi
		then "Chú Tư cho người tới tận nơi · không phải chạy ra chợ nhưng chỉ được 80% · không mặc cả"
		-- Sửa 11/12 (soát lại): dưới cấp 5 mặc cả chưa được thêm % nào → không ghi "+0%" gây hiểu nhầm, ghi mở từ cấp 5
		elseif (d.cap or 1) < 5 then string.format("Giá = 60%% giá mua × độ bền · mặc cả được thêm %% từ cấp shipper 5 (bạn đang cấp %d) · giá sàn 20%%", d.cap or 1)
		else string.format("Giá = 60%% giá mua × độ bền · mặc cả 1 lần mỗi xe: +%d%% (cấp shipper %d) · giá sàn 20%%", math.floor((d.ds[1] and d.ds[1].thuongNeuMacCa or 0) * 100 + 0.5), d.cap or 1)
	local coXeBan = false
	for i, x in d.ds do
		-- cả dòng là 1 nút trong suốt chữ: bấm / chạm vào dòng để chọn xe (#121)
		local f = Instance.new("TextButton")
		f.Text = ""
		f.AutoButtonColor = false
		f.BackgroundColor3 = if x.khongBan then MAU.the else MAU.the2
		f.Size = UDim2.new(1, -6, 0, 64)
		f.LayoutOrder = i
		f.Parent = ui.ds
		bo(f, 10)
		local ts = ThongSoXe.Lay(x.mau)
		local t1 = nhan(f, string.format("%s %s%s", if ts then (ICON_KHUNG[ts.khung] or "") else "", x.ten, if x.bienSo ~= "" then ("   ·   " .. x.bienSo) else ""), 15, true)
		t1.Size = UDim2.new(0.6, 0, 0, 20)
		t1.Position = UDim2.fromOffset(10, 6)
		local dong2: string
		if x.khongBan then
			dong2 = "⛔ " .. tostring(x.khongBan)
		else
			coXeBan = true
			dong2 = string.format("Mua %s · bền %d%% · %s km%s", tien(x.giaMua), x.doBen, (string.gsub(tostring(x.km), "%.", ",")),
				if x.daMacCa and x.thuong > 0 then string.format(" · đã mặc cả +%d%%", math.floor(x.thuong * 100 + 0.5)) else "")
		end
		local t2 = nhan(f, dong2, 12, false, if x.khongBan then MAU.mo else MAU.phu) -- Sửa 11/12 (soát lại): 2 nhánh từng giống hệt nhau; xe không bán được giờ chữ mờ hơn
		t2.Size = UDim2.new(0.6, 0, 0, 34)
		t2.Position = UDim2.fromOffset(10, 28)
		if not x.khongBan then
			local cot = Instance.new("Frame")
			cot.BackgroundTransparency = 1
			cot.AnchorPoint = Vector2.new(1, 0.5)
			cot.Position = UDim2.new(1, -8, 0.5, 0)
			cot.Size = UDim2.new(0.4, -8, 0, 42)
			cot.Parent = f
			local lo = Instance.new("UIListLayout")
			lo.FillDirection = Enum.FillDirection.Horizontal
			lo.HorizontalAlignment = Enum.HorizontalAlignment.Right
			lo.Padding = UDim.new(0, 6)
			lo.Parent = cot
			local mc: TextButton? = nil
			if not tanNoi and not x.daMacCa then
				local m = nut(cot, "🗣️ Mặc cả", MAU.the, UDim2.new(0.42, -3, 1, 0))
				m.TextSize = 12
				m.LayoutOrder = 1
				m.Activated:Connect(function()
					if remote then
						remote:FireServer("MacCa", x.ma)
					end
				end)
				mc = m
			end
			local b = nut(cot, "💰 Bán · " .. tien(x.gia), MAU.la, UDim2.new(0.58, -3, 1, 0))
			b.TextSize = 12
			b.LayoutOrder = 2
			local giu = ganGiu(b, function()
				xacNhan(string.format("Bán %s%s cho Chú Tư giá %s?\nXe sẽ không còn trong gara nữa.", x.ten,
					if x.bienSo ~= "" then (" (" .. x.bienSo .. ")") else "", tien(x.gia)), function()
					if remote then
						remote:FireServer("Ban", { ma = x.ma, tanNoi = tanNoi })
					end
				end)
			end)
			table.insert(dongBan, { x = x, khung = f, vien = Instance.new("UIStroke"), nutBan = b, giu = giu, macCa = mc })
		else
			table.insert(dongBan, { x = x, khung = f, vien = Instance.new("UIStroke") })
		end
		-- viền vàng = dòng đang chọn (để bán / mặc cả bằng phím). Xe không bán được vẫn chọn được (để xem lý do)
		local vien = dongBan[#dongBan].vien
		vien.Color = MAU.vang
		vien.Thickness = 2
		vien.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		vien.Enabled = false
		vien.Parent = f
		local thu = #dongBan
		f.Activated:Connect(function()
			chon = thu
			veChon()
		end)
	end
	-- mặc định chọn xe bán được đầu tiên (danh sách server gửi đã xếp xe bán được lên trước)
	chon = math.clamp(chon, 1, math.max(1, #dongBan))
	veChon()
	if not coXeBan then
		local g = nhan(ui.ds, "Chưa có xe nào bán được. Xe đang dùng thì về nhà xe đổi sang xe khác trước; Chiến Mã Của Bố là xe bố cho, không bán.", 13, false, MAU.phu)
		g.Size = UDim2.new(1, -6, 0, 40)
		g.LayoutOrder = 999
	end
end

local function phimBang(_, tt: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
	local k = input.KeyCode
	local laBan = k == Enum.KeyCode.E or k == Enum.KeyCode.ButtonX
	-- hộp xác nhận đang mở: E / Enter / A = Bán, Q / B = Thôi
	if ui.xacNhan.Visible then
		if tt == Enum.UserInputState.Begin then
			if laBan or k == Enum.KeyCode.Return or k == Enum.KeyCode.ButtonA then
				ui.xacNhan.Visible = false
				local lam = ui.lamXacNhan
				ui.lamXacNhan = nil
				if lam then
					lam()
				end
			elseif k == Enum.KeyCode.Q or k == Enum.KeyCode.ButtonB then
				ui.xacNhan.Visible = false
				ui.lamXacNhan = nil
			end
		end
		return Enum.ContextActionResult.Sink
	end
	local d = dongBan[chon]
	if laBan then
		local giu = d and d.giu
		if giu then
			if tt == Enum.UserInputState.Begin then
				giu.bat()
			else
				giu.tha() -- thả phím trước 0,5 giây thì hủy
			end
		elseif d and tt == Enum.UserInputState.Begin then
			bao("⛔ " .. tostring(d.x.khongBan or "Xe này không bán được"), 3, MAU.do_)
		end
		return Enum.ContextActionResult.Sink
	end
	if tt ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Sink
	end
	if k == Enum.KeyCode.W or k == Enum.KeyCode.Up or k == Enum.KeyCode.DPadUp then
		chon = math.max(1, chon - 1)
		veChon()
	elseif k == Enum.KeyCode.S or k == Enum.KeyCode.Down or k == Enum.KeyCode.DPadDown then
		chon = math.min(math.max(1, #dongBan), chon + 1)
		veChon()
	elseif (k == Enum.KeyCode.R or k == Enum.KeyCode.ButtonY) and d and d.macCa and remote then
		remote:FireServer("MacCa", d.x.ma)
	elseif k == Enum.KeyCode.Q or k == Enum.KeyCode.ButtonB then
		ChoXeCu.Dong()
	end
	return Enum.ContextActionResult.Sink
end

function ChoXeCu.Dong()
	moBang = false
	ui.bang.Visible = false
	ui.xacNhan.Visible = false
	ContextActionService:UnbindAction("ChoXeCu_Bang")
end

local function mo(laTanNoi: boolean, cheDoMo: string?)
	moBang = true
	tanNoi = laTanNoi
	do -- sửa 13/12: nhớ chỗ mở bảng thu mua tận nơi
		local nv = nguoiChoi.Character
		local h = nv and nv:FindFirstChild("HumanoidRootPart")
		viTriMoTanNoi = if laTanNoi and h and h:IsA("BasePart") then h.Position else nil
	end
	cheDo = if laTanNoi then "ban" else (cheDoMo or "ban")
	duLieu, duLieuMua = nil, nil
	chon = 1
	-- phím khi bảng đang mở (ưu tiên cao hơn phím đi bộ W / S và phím E mở bảng)
	-- Sửa 13/12 (🟠10 mới): điều khiển đi bộ mặc định của Roblox gắn ở mức 2000 (Medium) và cho phím đi tiếp,
	-- 1700 thấp hơn nên W / S vừa chọn xe vừa làm nhân vật đi (quá 24 studs bảng tự đóng). Đặt trên 3000 để nuốt phím.
	ContextActionService:BindActionAtPriority("ChoXeCu_Bang", phimBang, false, Enum.ContextActionPriority.High.Value + 100,
		Enum.KeyCode.E, Enum.KeyCode.R, Enum.KeyCode.Q, Enum.KeyCode.W, Enum.KeyCode.S, Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Return,
		Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonB, Enum.KeyCode.DPadUp, Enum.KeyCode.DPadDown)
	ui.bang.Visible = true
	ui.xacNhan.Visible = false
	veBang()
	if remote then
		if cheDo == "mua" then
			remote:FireServer("XemMua")
		else
			remote:FireServer("Xem", laTanNoi)
		end
	end
end

-- 📱 → Thu mua tận nơi (gọi từ Client/ShipPho)
function ChoXeCu.MoThuMua()
	local c = nc
	if c and c.dangLai() then
		bao("Dừng xe, xuống xe rồi gọi Chú Tư nhé", 3, MAU.do_)
		return
	end
	mo(true)
end

-- ===================== GIAO DIỆN =====================
local function taoGiaoDien()
	local c = nc :: NgCanh
	local mb = Instance.new("TextButton")
	mb.Name = "NutBanXe"
	mb.AnchorPoint = Vector2.new(0.5, 1)
	mb.Position = UDim2.new(0.5, 0, 1, -160)
	mb.Size = UDim2.fromOffset(250, 48)
	mb.BackgroundColor3 = MAU.nau
	mb.TextColor3 = Color3.new(1, 1, 1)
	mb.Font = Enum.Font.GothamBold
	mb.TextSize = 18
	mb.Text = "🤝 Bán xe cho Chú Tư"
	mb.Visible = false
	mb.Parent = c.gui
	bo(mb, 12)
	ui.nutMo = mb

	local b = Instance.new("Frame")
	b.Name = "BangChoXeCu"
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromScale(0.5, 0.52)
	b.Size = UDim2.fromScale(0.92, 0.8)
	b.BackgroundColor3 = MAU.nen
	b.BackgroundTransparency = 0.04
	b.Visible = false
	b.ZIndex = 6
	b.Parent = c.gui
	bo(b, 14)
	local gh = Instance.new("UISizeConstraint")
	gh.MaxSize = Vector2.new(640, 420)
	gh.Parent = b
	ui.bang = b
	local td = nhan(b, "", 18, true)
	td.Position = UDim2.fromOffset(14, 8)
	td.Size = UDim2.new(1, -90, 0, 22)
	ui.tieuDe = td
	local pd = nhan(b, "", 12, false, MAU.phu)
	pd.Position = UDim2.fromOffset(14, 32)
	pd.Size = UDim2.new(1, -90, 0, 30)
	ui.phuDe = pd
	-- 4.7 (#132): 2 tab Bán / Mua xe cũ (chỉ khi ở chợ, không hiện khi thu mua tận nơi)
	local function tab(ten: string, chu: string, x: number, che: string): TextButton
		local t = nut(b, chu, MAU.the, UDim2.fromOffset(96, 30))
		t.Name = ten
		t.TextSize = 12
		t.AnchorPoint = Vector2.new(1, 0)
		t.Position = UDim2.new(1, x, 0, 11)
		t.Activated:Connect(function()
			if moBang and not tanNoi and cheDo ~= che then
				mo(false, che)
			end
		end)
		return t
	end
	ui.tabMua = tab("TabMua", "🛒 Mua xe cũ", -82, "mua")
	ui.tabBan = tab("TabBan", "🤝 Bán xe", -184, "ban")
	td.Size = UDim2.new(1, -300, 0, 22)
	local dong = nut(b, "Đóng", MAU.the2, UDim2.fromOffset(64, 36))
	dong.Name = "Dong"
	dong.AnchorPoint = Vector2.new(1, 0)
	dong.Position = UDim2.new(1, -10, 0, 8)
	dong.Activated:Connect(ChoXeCu.Dong)
	local ds = Instance.new("ScrollingFrame")
	ds.Name = "DanhSach"
	ds.BackgroundTransparency = 1
	ds.BorderSizePixel = 0
	ds.Position = UDim2.fromOffset(12, 66)
	ds.Size = UDim2.new(1, -24, 1, -76)
	ds.ScrollBarThickness = 4
	ds.CanvasSize = UDim2.new()
	ds.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ds.Parent = b
	local lo = Instance.new("UIListLayout")
	lo.Padding = UDim.new(0, 6)
	lo.SortOrder = Enum.SortOrder.LayoutOrder
	lo.Parent = ds
	ui.ds = ds

	-- hộp xác nhận lần 2
	local xn = Instance.new("Frame")
	xn.Name = "XacNhanBanXe"
	xn.AnchorPoint = Vector2.new(0.5, 0.5)
	xn.Position = UDim2.fromScale(0.5, 0.5)
	xn.Size = UDim2.fromOffset(340, 160)
	xn.BackgroundColor3 = MAU.the2
	xn.Visible = false
	xn.ZIndex = 20
	xn.Parent = c.gui
	bo(xn, 14)
	local cau = nhan(xn, "", 15, true)
	cau.TextXAlignment = Enum.TextXAlignment.Center
	cau.Position = UDim2.fromOffset(14, 12)
	cau.Size = UDim2.new(1, -28, 0, 80)
	cau.ZIndex = 21
	ui.xnCau = cau
	local dy = nut(xn, "💰 Bán" .. phim("E", "A"), MAU.la, UDim2.new(0.5, -21, 0, 44))
	ui.xnDongY = dy
	dy.Name = "DongY"
	dy.Position = UDim2.new(0, 14, 1, -56)
	dy.ZIndex = 21
	local thoi = nut(xn, "Thôi" .. phim("Q", "B"), MAU.the, UDim2.new(0.5, -21, 0, 44))
	thoi.Name = "Thoi"
	thoi.Position = UDim2.new(0.5, 7, 1, -56)
	thoi.ZIndex = 21
	dy.Activated:Connect(function()
		xn.Visible = false
		local lam = ui.lamXacNhan
		ui.lamXacNhan = nil
		if lam then
			lam()
		end
	end)
	thoi.Activated:Connect(function()
		xn.Visible = false
		ui.lamXacNhan = nil
	end)
	ui.xacNhan = xn

	local bt = Instance.new("TextLabel")
	bt.Name = "BaoChoXe"
	bt.AnchorPoint = Vector2.new(0.5, 0)
	bt.Position = UDim2.new(0.5, 0, 0, 64) -- Sửa 11/12 (soát lại): mỗi thông báo giữa trên có 1 hàng riêng, hiện cùng lúc không đè nhau: BaoChoXe 64 (cao ≤ 54) · TingVi 124 (40) · BaoThoiTiet 170 (30) · BaoSuaXe 206 (≤ 54)
	bt.Size = UDim2.fromOffset(460, 0)
	bt.AutomaticSize = Enum.AutomaticSize.Y
	bt.BackgroundColor3 = MAU.xanh
	bt.TextColor3 = Color3.new(1, 1, 1)
	bt.Font = Enum.Font.GothamBold
	bt.TextSize = 16
	bt.TextWrapped = true
	bt.Visible = false
	bt.ZIndex = 30
	bt.Parent = c.gui
	bo(bt, 12)
	local dm = Instance.new("UIPadding")
	dm.PaddingLeft, dm.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	dm.PaddingTop, dm.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	dm.Parent = bt
	ui.bao = bt
end

-- ===================== MỖI KHUNG HÌNH (thưa) =====================
local tg = 0
local ganCho = false
local function capNhat(dt: number)
	local c = nc
	if not c then
		return
	end
	if ui.bao.Visible and os.clock() > baoDen then
		ui.bao.Visible = false
	end
	tg += dt
	if tg < 0.2 then
		return
	end
	tg = 0
	local dangLai = c.dangLai()
	local kc = kcToiCho()
	-- Sửa 11/12 (soát lại): bảng 📱 thu mua tận nơi cũng tự đóng khi lên xe (bảng giữ W / S / E / R / Q ở ưu tiên 1700, che phím lái)
	if moBang and (dangLai or (not tanNoi and kc > XA_DONG) or (tanNoi and nenDongTanNoi())) then
		ChoXeCu.Dong()
	end
	-- Sửa 11/12 (soát lại): bỏ khối code chết `if false then` (gán phím E "ChoXeCu_Mo"); phím E do Client/HanhDong giữ (#129)
	ganCho = not dangLai and kc <= GAN_MO
	local gan = ganCho
	ui.nutMo.Visible = false
	if gan and not moBang then
		HanhDong.Dat("ChoXeCu", "🤝 Bán xe cho Chú Tư", MAU.nau, false, function()
			if ganCho and not moBang then
				mo(false)
			end
		end, 60, kc)
		-- 4.7 (#132): nút phụ [R] mua xe cũ
		HanhDong.Dat("ChoXeCuMua", "🛒 Mua xe cũ của Chú Tư", MAU.la, false, function()
			if ganCho and not moBang then
				mo(false, "mua")
			end
		end, 59, kc)
	else
		HanhDong.Dat("ChoXeCu", nil)
		HanhDong.Dat("ChoXeCuMua", nil)
	end
end

-- ===================== SERVER BÁO =====================
local function nhanBao(loai: string, d: { [string]: any })
	if loai == "DanhSach" then
		if moBang and (d.tanNoi == true) == tanNoi then
			duLieu = d
			veBang()
		end
	elseif loai == "DanhSachMua" then
		if moBang and cheDo == "mua" then
			duLieuMua = d
			veBang()
		end
	elseif loai == "DaMuaCu" then
		local cau = chuTuNoi("Xe cũ nhưng còn chạy ngon, nhớ ghé tiệm sửa cho bền nhé!")
		bao(string.format("🛒 Đã mua %s cũ%s · −%s%s\n🛵 Bấm \"Lấy xe\" để dắt xe ra",
			tostring(d.ten), if d.bienSo and d.bienSo ~= "" then (" (" .. d.bienSo .. ")") else "", tien(d.gia or 0), cau), 6, MAU.la)
	elseif loai == "Loi" then
		bao("⚠️ " .. tostring(d.chu or ""), 3.5, MAU.do_)
	elseif loai == "DaMacCa" then
		local cau = chuTuNoi(tostring(d.cau or ""))
		if (d.them or 0) > 0 then
			bao(string.format("🗣️ Mặc cả được +%d%%%s", math.floor(d.them * 100 + 0.5), cau), 4, MAU.la)
		else
			bao("🗣️ Chú Tư không thêm giá" .. cau, 4, MAU.xanh)
		end
	elseif loai == "DaBan" then
		bao(string.format("💰 Đã bán %s%s · +%s%s", tostring(d.ten), if d.bienSo and d.bienSo ~= "" then (" (" .. d.bienSo .. ")") else "",
			tien(d.gia or 0), if d.tanNoi then "\n🧔 Chú Tư: Người của chú tới lấy xe rồi nhé!" else chuTuNoi("Xe ngon, lần sau có xe cũ cứ mang ra chú!"))
			.. (if d.veKho then ("\n🔢 Biển " .. tostring(d.veKho) .. " đã về kho biển của bạn") else ""), 5, MAU.la)
	end
end

-- ===================== KHỞI TẠO =====================
function ChoXeCu.KhoiTao(c: NgCanh)
	nc = c
	taoGiaoDien()
	ui.nutMo.Activated:Connect(function()
		if ganCho and not moBang then
			mo(false)
		end
	end)
	RunService.Heartbeat:Connect(capNhat)
	task.spawn(function()
		local r = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ChoXeCu") :: RemoteEvent
		remote = r
		r.OnClientEvent:Connect(function(loai: any, duLieuSv: any)
			if typeof(loai) == "string" then
				nhanBao(loai, if typeof(duLieuSv) == "table" then duLieuSv else {})
			end
		end)
	end)
end

return ChoXeCu
