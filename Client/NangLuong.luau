--!strict
-- NangLuong (ModuleScript, StarterPlayerScripts/Client) — bước 4.5 (#128), chỉ hiển thị + gửi ý định; server tính hết.
--   • Thanh ⚡ năng lượng dưới dòng giờ (dưới bản đồ nhỏ): xanh / vàng (< 30) / đỏ (< 15); nhắc nghỉ chân.
--   • GD.heSoMet (xe tối đa 85% khi < 15, 70% khi 0) và GD.heSoBoc (Sấm Sét: tăng tốc ×1,5) cho Client/LaiThuXe.
--   • Nút hành động khi đi bộ gần: ghế trà đá "🍵 Ngồi uống trà" · quầy "🛒 Mua đồ" · quán "🍜 Ăn tại quán" (giữ 0,5 giây / giữ E).
--   • Ngồi quán: camera nhìn ra phố, bảng 🍵 Trà đá · 🌻 + hướng dương (tin đồn) · 🛒 Mua đồ · 🥤 Cụng ly · Đứng dậy.
--   • Túi 🎒 (khăn lạnh phím K, Sấm Sét phím T), cụng ly "1, 2, 3, Dô!" (cả nhóm giơ cốc, tiếng cốc chạm).
--   • 5.6 Phần 4b (#151): quán vào được — bước tới trước quầy thì chủ quán chào (Shared/CauThoai CHU_QUAN.MoiVao);
--     ghế quán ăn / cà phê (Tag "GheQuanAn") "🍜 Ngồi gọi món" → bảng thực đơn 2–3 món (phím 1 / 2 / 3), chủ quán
--     mang bát / cốc ra đặt lên bàn (khối tạm chỉ trên máy mình, thư mục workspace.MonTrenBan), camera giữ như đi bộ.
--   • Sửa 18/12 (anh góp ý): lời chủ quán / cô chủ trà đá / mình gọi món hiện bằng BONG BÓNG trên đầu người nói (như CSGT);
--     quán vào được có chủ quán đứng sau quầy (người khối thô chỉ máy mình, thư mục workspace.ChuQuanQuay).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local N = require(Shared:WaitForChild("NangLuongChung") :: ModuleScript) :: any
local TAC = (require(Shared:WaitForChild("HangRongChung") :: ModuleScript) :: any).TAC -- 5.8: số đo lúc uống nước mía trên xe
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any -- #129: nút / phím E dùng chung
local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any -- 5.6 Phần 4b: chủ quán chào
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any -- 5.8: hàng rong chỉ bán trong giờ
local nguoiChoi = Players.LocalPlayer

local NangLuong = {}

type NgCanh = { gui: ScreenGui, GD: any, dangLai: () -> boolean }
local nc: NgCanh
local R: RemoteEvent

local ui: { [string]: any } = {}
local MAU = {
	nen = Color3.fromRGB(22, 24, 30), xanh = Color3.fromRGB(70, 190, 110), vang = Color3.fromRGB(240, 185, 50),
	do_ = Color3.fromRGB(215, 65, 55), trang = Color3.new(1, 1, 1), cam = Color3.fromRGB(232, 120, 10),
}

local function bo(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end
local function nut(ten: string, chu: string, cha: Instance, kt: UDim2, mau: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Name = ten
	b.Size = kt
	b.BackgroundColor3 = mau
	b.TextColor3 = MAU.trang
	b.Font = Enum.Font.GothamBold
	b.TextSize = 15
	b.TextWrapped = true
	b.RichText = true
	b.Text = chu
	b.AutoButtonColor = true
	b.Parent = cha
	bo(b, 10)
	return b
end
local function nhac(chu: string)
	if nc and nc.GD.ship and nc.GD.ship.Nhac then
		nc.GD.ship.Nhac(chu)
	end
end
local function gioServer(): number
	return workspace:GetServerTimeNow()
end

-- ===================== THANH NĂNG LƯỢNG =====================
local daNhacMuc = 100
local function taoThanh()
	local dong = nc.gui:FindFirstChild("DongHoGame")
	local f = Instance.new("Frame")
	f.Name = "NangLuong"
	f.BackgroundTransparency = 1
	f.Size = UDim2.new(1, -10, 0, 16)
	f.LayoutOrder = 3
	f.Visible = false
	if dong then
		f.Parent = dong
	else
		f.Position = UDim2.fromOffset(12, 172)
		f.Size = UDim2.fromOffset(118, 16)
		f.Parent = nc.gui
	end
	local icon = Instance.new("TextLabel")
	icon.BackgroundTransparency = 1
	icon.Size = UDim2.fromOffset(16, 16)
	icon.Text = "⚡"
	icon.TextSize = 12
	icon.Parent = f
	local ray = Instance.new("Frame")
	ray.Name = "Ray"
	ray.Position = UDim2.fromOffset(18, 4)
	ray.Size = UDim2.new(1, -46, 0, 8)
	ray.BackgroundColor3 = Color3.fromRGB(60, 64, 72)
	ray.Parent = f
	bo(ray, 4)
	local day = Instance.new("Frame")
	day.Name = "Day"
	day.Size = UDim2.fromScale(1, 1)
	day.BackgroundColor3 = MAU.xanh
	day.Parent = ray
	bo(day, 4)
	local so = Instance.new("TextLabel")
	so.BackgroundTransparency = 1
	so.AnchorPoint = Vector2.new(1, 0)
	so.Position = UDim2.new(1, 0, 0, 0)
	so.Size = UDim2.fromOffset(26, 16)
	so.Font = Enum.Font.GothamBold
	so.TextSize = 11
	so.TextColor3 = MAU.trang
	so.TextXAlignment = Enum.TextXAlignment.Right
	so.Parent = f
	ui.thanh, ui.day, ui.so = f, day, so
end
local function capNhatThanh()
	local v = nguoiChoi:GetAttribute("NangLuong")
	if typeof(v) ~= "number" then
		ui.thanh.Visible = false
		nc.GD.heSoMet = 1
		return
	end
	ui.thanh.Visible = true
	local mau = if v < N.MUC_DO then MAU.do_ elseif v < N.MUC_VANG then MAU.vang else MAU.xanh
	ui.day.BackgroundColor3 = mau
	TweenService:Create(ui.day, TweenInfo.new(0.4), { Size = UDim2.fromScale(math.clamp(v / N.TOI_DA, 0.02, 1), 1) }):Play()
	ui.so.Text = tostring(v)
	ui.so.TextColor3 = if v < N.MUC_DO then MAU.do_ elseif v < N.MUC_VANG then MAU.vang else MAU.trang
	nc.GD.heSoMet = if v <= 0 then N.HE_SO_CAN elseif v < N.MUC_DO then N.HE_SO_DO else 1
	-- nhắc 1 lần mỗi khi tụt qua mốc
	-- Sửa 11/12 (soát lại): xét mốc thấp nhất trước — tụt thẳng từ ≥ 15 xuống 0 thì báo "Hết sạch" chứ không phải "Kiệt sức"
	if v <= 0 and daNhacMuc > 0 then
		nhac("😵 Hết sạch năng lượng · xe chỉ còn 70% tốc độ")
	elseif v < N.MUC_DO and daNhacMuc >= N.MUC_DO then
		nhac("🥵 Kiệt sức rồi! Xe chạy chậm lại · ghé quán trà đá, ăn tại quán hoặc dùng khăn lạnh")
	elseif v < N.MUC_VANG and daNhacMuc >= N.MUC_VANG then
		nhac("😓 Mệt rồi đấy · ghé quán trà đá nghỉ chân một lát")
	end
	daNhacMuc = v
end

-- ===================== ĐIỂM ĂN / MUA (server gửi 1 lần) =====================
local diemAnMua: { { [string]: any } } = {}
local function napDiem()
	local s = R:GetAttribute("DiemAnMua")
	if typeof(s) == "string" then
		local ok, kq = pcall(HttpService.JSONDecode, HttpService, s)
		if ok and typeof(kq) == "table" then
			diemAnMua = kq
		end
	end
end

-- ===================== NÚT HÀNH ĐỘNG (giữ 0,5 giây / giữ E / giữ X tay cầm) =====================
type ViecGan = { kieu: string, ghe: Seat?, diem: number?, chu: string, kc: number }
local hanhDong: ViecGan? = nil
local function taoNutHanhDong()
	local b = nut("NutNangLuong", "", nc.gui, UDim2.fromOffset(250, 52), MAU.cam)
	b.AnchorPoint = Vector2.new(0.5, 1)
	b.Position = UDim2.new(0.5, 0, 1, -120)
	b.TextSize = 17
	b.Visible = false
	b.AutoButtonColor = false
	local day = Instance.new("Frame")
	day.Name = "DangGiu"
	day.Size = UDim2.fromScale(0, 1)
	day.BackgroundColor3 = MAU.trang
	day.BackgroundTransparency = 0.6
	day.ZIndex = 0
	day.Parent = b
	bo(day, 10)
	ui.nutHD, ui.giuHD = b, day
end

local function moCuaHang(diem: number)
	ui.cuaHang:SetAttribute("Diem", diem)
	ui.cuaHang.Visible = true
end
local function thucHien(hd: ViecGan)
	if hd.kieu == "ghe" and hd.ghe then
		R:FireServer("Ngoi", hd.ghe)
	elseif hd.kieu == "an" and hd.diem then
		R:FireServer("An", hd.diem)
	elseif hd.kieu == "mua" and hd.diem then
		moCuaHang(hd.diem)
	end
end

local giuTu: number? = nil
local function batDauGiu()
	local hd = hanhDong
	if not hd or giuTu then
		return
	end
	local batDau = os.clock()
	giuTu = batDau
	task.spawn(function()
		while giuTu == batDau do
			local t = (os.clock() - batDau) / 0.5
			ui.giuHD.Size = UDim2.fromScale(math.min(t, 1), 1)
			if t >= 1 then
				giuTu = nil
				ui.giuHD.Size = UDim2.fromScale(0, 1)
				if hanhDong then
					thucHien(hanhDong)
				end
				return
			end
			task.wait()
		end
		ui.giuHD.Size = UDim2.fromScale(0, 1)
	end)
end
local function thaGiu()
	giuTu = nil
end

local function timHanhDong(): ViecGan?
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp or nc.dangLai() or nguoiChoi:GetAttribute("NgoiQuan") or nguoiChoi:GetAttribute("NgoiQuanAn")
		or nc.GD.coDonChay or ui.cuaHang.Visible then
		return nil
	end
	local p = hrp.Position
	-- ghế trà đá / ghế quán ăn (5.6 Phần 4b) trống gần nhất
	local totG, kcG, laQuanAn = nil, 5.5, false
	for _, tag in { "GheTraDa", "GheQuanAn" } do
		for _, g in CollectionService:GetTagged(tag) do
			if g:IsA("Seat") and not g.Occupant then
				local kc = (g.Position - p).Magnitude
				if kc < kcG then
					totG, kcG, laQuanAn = g, kc, tag == "GheQuanAn"
				end
			end
		end
	end
	if totG then
		return { kieu = "ghe", ghe = totG, chu = if laQuanAn then "🍜 Ngồi gọi món" else "🍵 Ngồi uống trà", kc = kcG }
	end
	local tot, kcT = nil, 7
	local gio = DongHo.Gio()
	for _, d in diemAnMua do
		if d.loai == "chao" then
			continue -- chỗ chủ quán chào, không phải nút
		end
		if d.tu and (gio < d.tu or gio >= d.den) then
			continue -- 5.8: hàng rong ngoài giờ bán
		end
		local kc = (Vector3.new(d.x, d.y, d.z) - p).Magnitude
		if kc < kcT then
			tot, kcT = d, kc
		end
	end
	if tot then
		if tot.loai == "an" then
			return { kieu = "an", diem = tot.diem, chu = string.format("%s Ăn %s · %s (+%d⚡)", tot.icon, tot.mon, DonVi.DinhDangTien(tot.gia), tot.hoi), kc = kcT }
		else
			return { kieu = "mua", diem = tot.diem, chu = "🛒 Mua khăn lạnh / Sấm Sét", kc = kcT }
		end
	end
	return nil
end

-- ===================== CỬA HÀNG NHỎ (khăn lạnh, Sấm Sét) =====================
local function taoCuaHang()
	local f = Instance.new("Frame")
	f.Name = "MuaDoNangLuong"
	f.AnchorPoint = Vector2.new(0.5, 1)
	f.Position = UDim2.new(0.5, 0, 1, -110)
	f.Size = UDim2.fromOffset(330, 150)
	f.BackgroundColor3 = MAU.nen
	f.BackgroundTransparency = 0.08
	f.Visible = false
	f.ZIndex = 20
	f.Parent = nc.gui
	bo(f, 14)
	local tieuDe = Instance.new("TextLabel")
	tieuDe.BackgroundTransparency = 1
	tieuDe.Position = UDim2.fromOffset(14, 8)
	tieuDe.Size = UDim2.new(1, -60, 0, 24)
	tieuDe.Font = Enum.Font.GothamBold
	tieuDe.TextSize = 16
	tieuDe.TextColor3 = MAU.trang
	tieuDe.TextXAlignment = Enum.TextXAlignment.Left
	tieuDe.Text = "🛒 Mua đồ mang theo (tối đa 3 mỗi loại)"
	tieuDe.ZIndex = 21
	tieuDe.Parent = f
	local dong = nut("Dong", "✕", f, UDim2.fromOffset(32, 28), Color3.fromRGB(70, 74, 82))
	dong.AnchorPoint = Vector2.new(1, 0)
	dong.Position = UDim2.new(1, -8, 0, 6)
	dong.ZIndex = 21
	dong.Activated:Connect(function()
		f.Visible = false
	end)
	local dongMon: { [string]: TextLabel } = {}
	for k, ma in { "KhanLanh", "SamSet" } do
		local mon = N.DO[ma]
		local chu = Instance.new("TextLabel")
		chu.BackgroundTransparency = 1
		chu.Position = UDim2.fromOffset(14, 40 + (k - 1) * 52)
		chu.Size = UDim2.new(1, -120, 0, 46)
		chu.Font = Enum.Font.GothamMedium
		chu.TextSize = 13
		chu.TextColor3 = MAU.trang
		chu.TextXAlignment = Enum.TextXAlignment.Left
		chu.TextWrapped = true
		chu.RichText = true
		chu.ZIndex = 21
		chu.Parent = f
		dongMon[ma] = chu
		local b = nut("Mua" .. ma, "Mua · " .. DonVi.DinhDangTien(mon.gia), f, UDim2.fromOffset(96, 38), MAU.cam)
		b.AnchorPoint = Vector2.new(1, 0)
		b.Position = UDim2.new(1, -10, 0, 44 + (k - 1) * 52)
		b.TextSize = 13
		b.ZIndex = 21
		b.Activated:Connect(function()
			local d = f:GetAttribute("Diem")
			if typeof(d) == "number" then
				R:FireServer("Mua", ma, d)
			end
		end)
	end
	local function veLai()
		local khan = nguoiChoi:GetAttribute("TuiKhanLanh") or 0
		local sam = nguoiChoi:GetAttribute("TuiSamSet") or 0
		dongMon.KhanLanh.Text = string.format("<b>%s</b>  · trong túi %d/%d\n+%d⚡, dùng cả trên xe (phím K)", N.DO.KhanLanh.ten, khan, N.TUI_TOI_DA, N.DO.KhanLanh.hoi)
		dongMon.SamSet.Text = string.format("<b>%s</b>  · %d/%d\n%d giây tăng tốc ×1,5, hết thì −%d⚡ (phím T)", N.DO.SamSet.ten, sam, N.TUI_TOI_DA, N.DO.SamSet.giay, N.DO.SamSet.mat)
	end
	veLai()
	nguoiChoi:GetAttributeChangedSignal("TuiKhanLanh"):Connect(veLai)
	nguoiChoi:GetAttributeChangedSignal("TuiSamSet"):Connect(veLai)
	ui.cuaHang = f
end

-- ===================== TÚI 🎒 =====================
local function dung(ma: string)
	R:FireServer("Dung", ma)
end
local function taoTui()
	local b = nut("NutTui", "🎒", nc.gui, UDim2.fromOffset(44, 44), MAU.nen)
	b.AnchorPoint = Vector2.new(1, 1)
	b.Position = UDim2.new(1, -116, 1, -12)
	b.BackgroundTransparency = 0.35
	b.TextSize = 20
	b.Visible = false
	bo(b, 22)
	local khung = Instance.new("Frame")
	khung.Name = "TuiDo"
	khung.AnchorPoint = Vector2.new(1, 1)
	khung.Position = UDim2.new(1, -116, 1, -62)
	khung.Size = UDim2.fromOffset(200, 96)
	khung.BackgroundTransparency = 1
	khung.Visible = false
	khung.Parent = nc.gui
	local bk = nut("DungKhan", "", khung, UDim2.new(1, 0, 0, 44), Color3.fromRGB(40, 120, 170))
	local bs = nut("DungSamSet", "", khung, UDim2.new(1, 0, 0, 44), Color3.fromRGB(200, 120, 20))
	bs.Position = UDim2.fromOffset(0, 50)
	bk.TextSize, bs.TextSize = 14, 14
	bk.Activated:Connect(function()
		dung("KhanLanh")
		khung.Visible = false
	end)
	bs.Activated:Connect(function()
		dung("SamSet")
		khung.Visible = false
	end)
	b.Activated:Connect(function()
		-- #134 (phương án A): mở bảng "🎒 Túi đồ" (Dùng nhanh · Đồ shipper · Mũ) của Client/DoShipper
		local moTui = nc.GD and nc.GD.moTuiDo
		if moTui then
			khung.Visible = false
			moTui()
		else
			khung.Visible = not khung.Visible
		end
	end)
	local function veLai()
		local khan = nguoiChoi:GetAttribute("TuiKhanLanh") or 0
		local sam = nguoiChoi:GetAttribute("TuiSamSet") or 0
		b.Visible = true -- #134: luôn hiện (túi đồ có cả đồ shipper, mũ)
		if khan + sam <= 0 then
			khung.Visible = false
		end
		bk.Text = string.format("🧊 Khăn lạnh ×%d%s", khan, if UserInputService.KeyboardEnabled then "  [K]" else "")
		bs.Text = string.format("⚡ Sấm Sét ×%d%s", sam, if UserInputService.KeyboardEnabled then "  [T]" else "")
		bk.Visible, bs.Visible = khan > 0, sam > 0
		bs.Position = if khan > 0 then UDim2.fromOffset(0, 50) else UDim2.fromOffset(0, 0)
	end
	veLai()
	nguoiChoi:GetAttributeChangedSignal("TuiKhanLanh"):Connect(veLai)
	nguoiChoi:GetAttributeChangedSignal("TuiSamSet"):Connect(veLai)
	ui.nutTui = b
end

-- ===================== NGỒI QUÁN: bảng + camera nhìn ra phố =====================
local camDangNgoi = false
local function taoBangNgoi()
	local f = Instance.new("Frame")
	f.Name = "BangTraDa"
	f.AnchorPoint = Vector2.new(0.5, 1)
	f.Position = UDim2.new(0.5, 0, 1, -16)
	f.Size = UDim2.fromOffset(560, 64)
	f.BackgroundTransparency = 1
	f.Visible = false
	f.Parent = nc.gui
	local lo = Instance.new("UIListLayout")
	lo.FillDirection = Enum.FillDirection.Horizontal
	lo.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lo.Padding = UDim.new(0, 8)
	lo.Parent = f
	local function them(ten: string, chu: string, mau: Color3, rong: number, fn: () -> ()): TextButton
		local b = nut(ten, chu, f, UDim2.fromOffset(rong, 58), mau)
		b.TextSize = 13
		b.Activated:Connect(fn)
		return b
	end
	them("TraDa", string.format("🍵 Trà đá\n%s · +%d⚡", DonVi.DinhDangTien(N.TRA_DA.gia), N.TRA_DA.hoi), Color3.fromRGB(150, 95, 45), 118, function()
		R:FireServer("Uong", "TraDa")
	end)
	them("HuongDuong", string.format("🌻 + hướng dương\n%s · +%d⚡ · tin đồn", DonVi.DinhDangTien(N.HUONG_DUONG.gia), N.HUONG_DUONG.hoi), Color3.fromRGB(170, 120, 30), 140, function()
		R:FireServer("Uong", "HuongDuong")
	end)
	them("MuaDo", "🛒 Mua đồ\nkhăn · Sấm Sét", Color3.fromRGB(60, 90, 140), 92, function()
		local q = nguoiChoi:GetAttribute("NgoiQuan")
		if typeof(q) == "number" then
			moCuaHang(q)
		end
	end)
	ui.nutCung = them("CungLy", "🥤 Cụng ly\n\"1, 2, 3, Dô!\"", Color3.fromRGB(200, 70, 60), 96, function()
		R:FireServer("CungLy")
	end)
	them("DungDay", "⬆ Đứng dậy" .. (if UserInputService.KeyboardEnabled then "\n[Space]" else ""), Color3.fromRGB(70, 74, 82), 82, function()
		R:FireServer("DungDay")
		local hum = nguoiChoi.Character and nguoiChoi.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.Sit = false
			hum.Jump = true
		end
	end)
	ui.bangNgoi = f
	-- Sửa 11/12 (soát lại): bảng rộng cố định 560 px → màn hẹp (< 600 px) thì thu nhỏ cả bảng cho vừa (UIScale theo bề ngang màn hình)
	local coBang = Instance.new("UIScale")
	coBang.Parent = f
	local function vuaManHinh()
		local cam = workspace.CurrentCamera
		local rong = if cam then cam.ViewportSize.X else 1000
		coBang.Scale = math.clamp((rong - 16) / 560, 0.5, 1)
	end
	vuaManHinh()
	local camHT = workspace.CurrentCamera
	if camHT then
		camHT:GetPropertyChangedSignal("ViewportSize"):Connect(vuaManHinh)
	end
	-- dòng tin đồn (bà chủ quán nói)
	local t = Instance.new("TextLabel")
	t.Name = "TinDon"
	t.AnchorPoint = Vector2.new(0.5, 1)
	t.Position = UDim2.new(0.5, 0, 1, -92)
	-- Sửa 11/12 (soát lại): rộng theo màn hình (tối đa 560 px) thay vì cố định 560 px
	t.Size = UDim2.new(1, -24, 0, 0)
	t.AutomaticSize = Enum.AutomaticSize.Y
	local gioiHan = Instance.new("UISizeConstraint")
	gioiHan.MaxSize = Vector2.new(560, math.huge)
	gioiHan.Parent = t
	t.BackgroundColor3 = Color3.fromRGB(250, 245, 230)
	t.TextColor3 = Color3.fromRGB(40, 35, 30)
	t.Font = Enum.Font.GothamMedium
	t.TextSize = 15
	t.TextWrapped = true
	t.Visible = false
	t.Parent = nc.gui
	bo(t, 12)
	local dem = Instance.new("UIPadding")
	dem.PaddingTop, dem.PaddingBottom, dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 12), UDim.new(0, 12)
	dem.Parent = t
	ui.tinDon = t
	-- "1… 2… 3… Dô!" giữa màn hình
	local d = Instance.new("TextLabel")
	d.Name = "CungLyDem"
	d.AnchorPoint = Vector2.new(0.5, 0.5)
	d.Position = UDim2.fromScale(0.5, 0.35)
	d.Size = UDim2.fromOffset(300, 80)
	d.BackgroundTransparency = 1
	d.Font = Enum.Font.GothamBlack
	d.TextSize = 54
	d.TextColor3 = Color3.fromRGB(255, 220, 90)
	d.TextStrokeTransparency = 0.3
	d.Visible = false
	d.Parent = nc.gui
	ui.dem = d
end

local function camNgoi(ghe: Seat?)
	local cam = workspace.CurrentCamera
	if ghe and not camDangNgoi then
		camDangNgoi = true
		cam.CameraType = Enum.CameraType.Scriptable
		-- sau lưng, hơi cao, nhìn ra phố (#44)
		local dich = CFrame.lookAt((ghe.CFrame * CFrame.new(1.2, 4.2, 6.5)).Position, (ghe.CFrame * CFrame.new(0, 2.2, -18)).Position)
		local tw = TweenService:Create(cam, TweenInfo.new(0.7, Enum.EasingStyle.Sine), { CFrame = dich })
		tw:Play()
		-- Sửa 13/12 (anh yêu cầu): chỉ lướt tới góc đẹp lúc mới ngồi, xong trả camera thường (Custom) để vẫn giữ
		-- chuột phải / vuốt màn hình xoay, cuộn chuột zoom như lúc đi bộ. Custom tính tiếp từ góc hiện tại.
		tw.Completed:Once(function()
			if camDangNgoi and cam.CameraType == Enum.CameraType.Scriptable then
				cam.CameraType = Enum.CameraType.Custom
			end
		end)
	elseif not ghe and camDangNgoi then
		camDangNgoi = false
		cam.CameraType = Enum.CameraType.Custom
	end
end

local tinDonDen = 0
local tinDonCanNgoi = true -- câu của cô chủ quán trà đá: đứng dậy thì tắt; câu chủ quán chào (5.6): tự tắt sau 6 giây
local function hienTinDon(chu: string, ai: string?)
	ui.tinDon.Text = "💬 " .. (ai or "Cô chủ quán") .. ": \"" .. chu .. "\""
	ui.tinDon.Visible = true
	tinDonDen = os.clock() + (if ai then 6 else 8)
	tinDonCanNgoi = ai == nil
end

-- ===================== 5.6 PHẦN 4b: QUÁN VÀO ĐƯỢC (chào, ngồi gọi món, bát / cốc trên bàn) =====================
local TEN_CHU_QUAN = CauThoai.Ten("CHU_QUAN") -- "🏪 Chủ quán"

-- ===================== 5.6 (anh góp ý 18/12): LỜI THOẠI = BONG BÓNG TRÊN ĐẦU NGƯỜI NÓI =====================
-- Chủ quán (quán vào được) và cô chủ quán trà đá nói bằng bong bóng trên đầu (Client/BongThoai, như CSGT #139);
-- mình gọi món thì bong bóng trên đầu mình. Chỉ máy mình thấy. Chưa tìm được người nói (chưa tải vì StreamingEnabled)
-- thì mới dùng dải chữ cũ ở dưới màn hình.
-- Quán vào được: 1 "chủ quán đứng quầy" người khối thô (chỉ máy mình) đứng sau quầy của quán gần nhất (≤ 30 studs),
-- nhìn ra phía khách. Quán đã có người bày sẵn đứng ngay chỗ đó (Client/PhoBanHang, vd quán cà phê) thì nói trên đầu người đó,
-- không dựng thêm; đang có chủ quán đưa hàng của đơn lấy hàng (Client/GiaoTanCua) đứng đó thì ẩn người của mình.
-- Sửa 19/12 (anh báo bong bóng bị bảng chữ đè): vẽ bằng bong bóng chung Client/BongThoai (trên các bảng thường, tự né
-- thông báo / nút đang hiện). Ở đây chỉ nhớ thêm "canNgoi" (câu trà đá tắt khi đứng dậy).
local BongThoai = require(script.Parent:WaitForChild("BongThoai") :: ModuleScript) :: any
type Bong = { b: any, canNgoi: boolean }
local bongChu: Bong? = nil -- chủ quán / cô chủ trà đá
local bongMinh: Bong? = nil -- người chơi
local minhNoiLuc = 0 -- lúc mình vừa nói (câu chủ quán đáp lại chờ một nhịp cho đúng lượt)

local function taoBong(ten: string, rong: number, nen: Color3): Bong
	return { b = BongThoai.Tao(ten, rong, nen), canNgoi = false }
end

-- thời gian hiện câu: câu dài đọc lâu hơn (5–9 giây)
local function giayDoc(chu: string): number
	return BongThoai.GiayDoc(chu)
end

local function noi(b: Bong, dau: Instance, ten: string?, chu: string, giay: number, canNgoi: boolean)
	b.canNgoi = canNgoi
	BongThoai.Noi(b.b, dau, ten, chu, giay)
end

-- ---------- chủ quán đứng quầy (quán vào được) ----------
local MAU_AO_QUAY = { Color3.fromRGB(230, 230, 225), Color3.fromRGB(70, 120, 190), Color3.fromRGB(200, 70, 70),
	Color3.fromRGB(90, 160, 110), Color3.fromRGB(240, 200, 80), Color3.fromRGB(60, 60, 66) }
local thuMucQuay = Instance.new("Folder")
thuMucQuay.Name = "ChuQuanQuay"
local quay: { diem: number, cho: Vector3?, moc: Part?, nguoi: Model? } = { diem = 0, cho = nil, moc = nil, nguoi = nil }
local boBung: () -> () = function() end -- 25/12 (#160): bỏ chủ quán đang bưng đồ (gán ở dưới)
local bungAn: (Model?) -> boolean = function() return false end -- đang bưng đồ thì ẩn người đứng quầy (gán ở dưới)
local canhGiaoHang: { [Model]: boolean } = {} -- người của Client/GiaoTanCua (đơn lấy hàng) đang đứng ngoài workspace

local function khoiQuay(cha: Instance, ten: string, co: Vector3, cf: CFrame, mau: Color3): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = co
	p.CFrame = cf
	p.Color = mau
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.Parent = cha
	return p
end

-- người khối thô cùng kiểu PhoBanHang / GiaoTanCua (goc ở mặt sàn, nhìn theo −Z)
local function taoNguoiQuay(goc: CFrame, diem: number): Model
	local m = Instance.new("Model")
	m.Name = "ChuQuan"
	local ng = Random.new(diem * 7919)
	local ao = MAU_AO_QUAY[ng:NextInteger(1, #MAU_AO_QUAY)]
	local quan = Color3.fromRGB(50, 56, 70)
	khoiQuay(m, "ChanTrai", Vector3.new(0.9, 2, 0.9), goc * CFrame.new(-0.5, 1, 0), quan)
	khoiQuay(m, "ChanPhai", Vector3.new(0.9, 2, 0.9), goc * CFrame.new(0.5, 1, 0), quan)
	khoiQuay(m, "Than", Vector3.new(2, 2, 1), goc * CFrame.new(0, 3, 0), ao)
	khoiQuay(m, "TayTrai", Vector3.new(0.9, 2, 0.9), goc * CFrame.new(-1.45, 3, 0), ao)
	-- tay phải đặt lên mặt quầy (mặt quầy cao 3,25 studs)
	khoiQuay(m, "TayPhai", Vector3.new(0.9, 0.9, 2), goc * CFrame.new(1.45, 3.4, -0.6), ao)
	khoiQuay(m, "Dau", Vector3.new(1.3, 1.3, 1.3), goc * CFrame.new(0, 4.65, 0), Color3.fromRGB(234, 190, 150))
	khoiQuay(m, "Toc", Vector3.new(1.4, 0.5, 1.4), goc * CFrame.new(0, 5.4, 0.05), Color3.fromRGB(40, 32, 28))
	return m
end

local function boQuay()
	boBung()
	if quay.moc then
		quay.moc:Destroy()
	end
	if quay.nguoi then
		quay.nguoi:Destroy()
	end
	quay.diem, quay.cho, quay.moc, quay.nguoi = 0, nil, nil, nil
end

-- có người đưa hàng (GiaoTanCua) đứng ngay chỗ chủ quán đứng quầy không?
local function coCanhGiaoHang(cho: Vector3): boolean
	for m in canhGiaoHang do
		if m.Parent then
			local p = m:GetPivot().Position
			if Vector2.new(p.X - cho.X, p.Z - cho.Z).Magnitude < 3 then
				return true
			end
		end
	end
	return false
end

local function datQuay(d: { [string]: any })
	boQuay()
	local P = Vector3.new(d.x, d.y, d.z)
	local nhin = Vector3.new(tonumber(d.lx) or 0, 0, tonumber(d.lz) or 0)
	nhin = if nhin.Magnitude > 0.1 then nhin.Unit else Vector3.zero
	local cho = P + nhin * 3.2 -- sau quầy (MauNoiThat NT.SAU_QUAY)
	local moc = Instance.new("Part") -- mốc ẩn ngay trên đỉnh đầu, bong bóng gắn vào đây
	moc.Name = "MocNoi"
	moc.Size = Vector3.new(0.2, 0.2, 0.2)
	moc.Transparency = 1
	moc.Anchored = true
	moc.CanCollide, moc.CanQuery, moc.CanTouch = false, false, false
	moc.CFrame = CFrame.new(cho + Vector3.new(0, 5.4, 0))
	moc.Parent = thuMucQuay
	quay.diem, quay.cho, quay.moc = d.diem, cho, moc
	if nhin ~= Vector3.zero then
		quay.nguoi = taoNguoiQuay(CFrame.lookAt(cho, cho - nhin), d.diem)
	end
	if thuMucQuay.Parent == nil then
		thuMucQuay.Parent = workspace
	end
end

-- 5 lần / giây: chọn quán vào được gần nhất (đang ngồi ăn thì đúng quán đó), dựng / bỏ chủ quán đứng quầy
local function capNhatQuay(p: Vector3)
	local ngoi = nguoiChoi:GetAttribute("NgoiQuanAn")
	local tot: { [string]: any }? = nil
	local kcTot = 30
	for _, d in diemAnMua do
		if d.loai == "chao" then
			if ngoi == d.diem then
				tot = d
				break
			end
			local kc = (Vector3.new(d.x, d.y, d.z) - p).Magnitude
			if kc < kcTot and math.abs(d.y - p.Y) < 10 then
				tot, kcTot = d, kc
			end
		end
	end
	if not tot then
		if quay.diem ~= 0 then
			boQuay()
		end
		return
	end
	if quay.diem ~= tot.diem then
		datQuay(tot)
	end
	-- quán đã có người bày sẵn đứng ngay chỗ đó (Client/PhoBanHang, vd quán cà phê; dò lại liên tục vì người đó
	-- có thể tải / dựng sau) → bong bóng trên đầu người đó, ẩn người của mình (tối đa 24 người, nhẹ)
	local cho, moc = quay.cho, quay.moc
	if not (cho and moc) then
		return
	end
	local dauSan: BasePart? = nil
	local tm = workspace:FindFirstChild("NguoiCuaHang")
	if tm then
		for _, n in tm:GetChildren() do
			local dau = n:FindFirstChild("Dau")
			if dau and dau:IsA("BasePart") and math.abs(dau.Position.Y - cho.Y - 4.65) < 1.5
				and Vector2.new(dau.Position.X - cho.X, dau.Position.Z - cho.Z).Magnitude < 3.5 then
				dauSan = dau
				break
			end
		end
	end
	if bungAn(if dauSan then dauSan.Parent :: Model else nil) then
		if quay.nguoi then
			quay.nguoi.Parent = nil
		end
		return -- bong bóng đang đi theo người bưng đồ
	end
	local viTriMoc = if dauSan then Vector3.new(dauSan.Position.X, cho.Y + 5.4, dauSan.Position.Z) else cho + Vector3.new(0, 5.4, 0)
	if (moc.Position - viTriMoc).Magnitude > 0.05 then
		moc.CFrame = CFrame.new(viTriMoc)
	end
	local ng = quay.nguoi
	if ng then
		ng.Parent = if dauSan or coCanhGiaoHang(cho) then nil else thuMucQuay
	end
end

-- chủ quán nói (chào, mời ngồi, nhận món, mang ra…)
local function noiChuQuan(chu: string)
	local tre = minhNoiLuc + 1.2 - os.clock() -- mình vừa gọi món → chủ quán đáp sau một nhịp
	if tre > 0 then
		task.delay(tre, function()
			minhNoiLuc = 0
			noiChuQuan(chu)
		end)
		return
	end
	local moc = quay.moc
	if moc and moc.Parent then
		local b = bongChu or taoBong("BongThoaiChuQuan", 240, Color3.fromRGB(252, 252, 250))
		bongChu = b
		noi(b, moc, TEN_CHU_QUAN, chu, giayDoc(chu), false)
	else
		hienTinDon(chu, TEN_CHU_QUAN)
	end
end

-- cô chủ quán trà đá nói: bong bóng trên đầu cô (quán gần mình nhất ≤ 30 studs)
local function noiCoChuTra(chu: string)
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
	local tm = workspace:FindFirstChild("QuanTraDa")
	local tot: BasePart? = nil
	if hrp and hrp:IsA("BasePart") and tm then
		local kcTot = 30
		for _, q in tm:GetChildren() do
			local ba = q:FindFirstChild("BaChuQuan")
			local dau = ba and (ba:FindFirstChild("Mu") or ba:FindFirstChild("Dau"))
			if dau and dau:IsA("BasePart") then
				local kc = (dau.Position - hrp.Position).Magnitude
				if kc < kcTot then
					tot, kcTot = dau, kc
				end
			end
		end
	end
	if tot then
		local b = bongChu or taoBong("BongThoaiChuQuan", 240, Color3.fromRGB(252, 252, 250))
		bongChu = b
		noi(b, tot, "🍵 Cô chủ quán", chu, giayDoc(chu) + 1, true)
	else
		hienTinDon(chu)
	end
end

-- mình gọi món: "Cho em một phở bò tái chín nhé!" trên đầu mình, rồi gửi ý định lên server
local function goiMon(k: number)
	R:FireServer("Goi", k)
	local i = nguoiChoi:GetAttribute("NgoiQuanAn")
	local td = if typeof(i) == "number" then N.THUC_DON[i] else nil
	local mon = td and td[k]
	local dau = nguoiChoi.Character and nguoiChoi.Character:FindFirstChild("Head")
	if mon and dau then
		local ten = string.gsub(tostring(mon.ten), "^%u", string.lower)
		local b = bongMinh or taoBong("BongThoaiMinh", 200, Color3.fromRGB(222, 238, 255))
		bongMinh = b
		noi(b, dau, nil, "Cho em một " .. ten .. " nhé!", 3.5, false)
		minhNoiLuc = os.clock()
	end
end

-- tắt bong bóng câu trà đá khi mình đã đứng dậy (hết giờ / người nói biến mất: Client/BongThoai tự tắt)
local function tatBong(dangNgoi: boolean)
	for _, b in { bongChu, bongMinh } do
		if b and b.canNgoi and not dangNgoi and BongThoai.DangHien(b.b) then
			BongThoai.Tat(b.b)
		end
	end
end

local chaoLai: { [number]: number } = {} -- số điểm → lúc được chào lại (2 phút / quán)
local function chaoKhiVao(p: Vector3)
	if nguoiChoi:GetAttribute("NgoiQuanAn") or nguoiChoi:GetAttribute("NgoiQuan") then
		return
	end
	for _, d in diemAnMua do
		if d.loai == "chao" and (Vector3.new(d.x, d.y, d.z) - p).Magnitude < 7 and os.clock() >= (chaoLai[d.diem] or 0) then
			chaoLai[d.diem] = os.clock() + 120
			local ds = CauThoai.CHU_QUAN.MoiVao[d.kieu] or CauThoai.CHU_QUAN.MoiVao.TapHoa
			noiChuQuan(CauThoai.Chon(ds)) -- sửa 18/12: bong bóng trên đầu chủ quán
			return
		end
	end
end

-- bảng thực đơn khi ngồi quán ăn (dựng lại theo quán)
local function dungBangQuanAn(i: number?)
	local cu = ui.bangQuanAn
	if cu then
		cu:Destroy()
		ui.bangQuanAn = nil
	end
	local td = if i then N.THUC_DON[i] else nil
	if not td then
		return
	end
	local f = Instance.new("Frame")
	f.Name = "BangQuanAn"
	f.AnchorPoint = Vector2.new(0.5, 1)
	f.Position = UDim2.new(0.5, 0, 1, -16)
	f.Size = UDim2.fromOffset(560, 64)
	f.BackgroundTransparency = 1
	f.Visible = false
	f.Parent = nc.gui
	local lo = Instance.new("UIListLayout")
	lo.FillDirection = Enum.FillDirection.Horizontal
	lo.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lo.Padding = UDim.new(0, 8)
	lo.SortOrder = Enum.SortOrder.LayoutOrder
	lo.Parent = f
	local phim = UserInputService.KeyboardEnabled
	for k, mon in td do
		local b = nut("Mon" .. k, string.format("%s %s%s\n%s · +%d⚡", mon.icon, mon.ten, if phim then " [" .. k .. "]" else "",
			DonVi.DinhDangTien(mon.gia), mon.hoi), f, UDim2.fromOffset(140, 58), if mon.coc then Color3.fromRGB(170, 120, 30) else MAU.cam)
		b.TextSize = 13
		b.TextWrapped = true
		b.LayoutOrder = k -- món theo thứ tự thực đơn, nút Đứng dậy cuối
		b.Activated:Connect(function()
			goiMon(k)
		end)
	end
	local d = nut("DungDay", "⬆ Đứng dậy" .. (if phim then "\n[Space]" else ""), f, UDim2.fromOffset(82, 58), Color3.fromRGB(70, 74, 82))
	d.TextSize = 13
	d.LayoutOrder = 99
	d.Activated:Connect(function()
		R:FireServer("DungDay")
		local hum = nguoiChoi.Character and nguoiChoi.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.Sit = false
			hum.Jump = true
		end
	end)
	-- màn hẹp: thu nhỏ cả bảng cho vừa (như bảng trà đá)
	local co = Instance.new("UIScale")
	co.Parent = f
	local rong = #td * 148 + 90
	local cam = workspace.CurrentCamera
	co.Scale = math.clamp(((if cam then cam.ViewportSize.X else 1000) - 16) / rong, 0.5, 1)
	ui.bangQuanAn = f
end

-- bát / cốc chủ quán mang ra: khối tạm trên bàn trước ghế đang ngồi (chỉ máy mình)
local monTrenBan: Instance? = nil
local function boMonTrenBan()
	if monTrenBan then
		monTrenBan:Destroy()
		monTrenBan = nil
	end
end
-- hình 1 phần ăn trên mặt phẳng goc (bàn hoặc khay)
local function veMon(goc: CFrame, coc: boolean, hinh: string?, m: Model)
	local function khoi(ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material, tron: boolean): BasePart
		local p = Instance.new("Part")
		p.Name = ten
		if tron then
			p.Shape = Enum.PartType.Cylinder
		end
		p.Size = kt
		p.CFrame = cf
		p.Color = mau
		p.Material = vl
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Parent = m
		return p
	end
	local dung = CFrame.Angles(0, 0, math.pi / 2) -- trụ Cylinder trục X → dựng đứng
	if hinh == "HuongDuong" then
		khoi("Dia", Vector3.new(0.12, 1.0, 1.0), goc * CFrame.new(0, 0.06, 0) * dung, Color3.fromRGB(245, 245, 240), Enum.Material.SmoothPlastic, true)
		khoi("Hat", Vector3.new(0.22, 0.76, 0.76), goc * CFrame.new(0, 0.17, 0) * dung, Color3.fromRGB(58, 52, 50), Enum.Material.Pebble, true)
	elseif hinh == "XoiCom" then
		khoi("LaSen", Vector3.new(0.08, 1.15, 1.15), goc * CFrame.new(0, 0.04, 0) * dung, Color3.fromRGB(62, 116, 58), Enum.Material.SmoothPlastic, true)
		khoi("Xoi", Vector3.new(0.34, 0.8, 0.8), goc * CFrame.new(0, 0.25, 0) * dung, Color3.fromRGB(150, 182, 84), Enum.Material.Sand, true)
		khoi("DauXanh", Vector3.new(0.1, 0.5, 0.5), goc * CFrame.new(0, 0.46, 0) * dung, Color3.fromRGB(240, 208, 104), Enum.Material.Sand, true)
	elseif hinh == "TraChanh" then
		khoi("Coc", Vector3.new(0.85, 0.5, 0.5), goc * CFrame.new(0, 0.43, 0) * dung, Color3.fromRGB(235, 235, 230), Enum.Material.Glass, true).Transparency = 0.45
		khoi("Nuoc", Vector3.new(0.66, 0.44, 0.44), goc * CFrame.new(0, 0.36, 0) * dung, Color3.fromRGB(214, 200, 96), Enum.Material.SmoothPlastic, true)
	elseif coc then
		khoi("Coc", Vector3.new(0.75, 0.5, 0.5), goc * CFrame.new(0, 0.375, 0) * dung, Color3.fromRGB(235, 235, 230), Enum.Material.Glass, true).Transparency = 0.3
		khoi("Nuoc", Vector3.new(0.55, 0.44, 0.44), goc * CFrame.new(0, 0.3, 0) * dung, Color3.fromRGB(170, 110, 60), Enum.Material.SmoothPlastic, true)
	else
		khoi("Bat", Vector3.new(0.4, 1.0, 1.0), goc * CFrame.new(0, 0.2, 0) * dung, Color3.fromRGB(245, 245, 240), Enum.Material.SmoothPlastic, true)
		khoi("DoAn", Vector3.new(0.06, 0.86, 0.86), goc * CFrame.new(0, 0.38, 0) * dung, Color3.fromRGB(215, 160, 90), Enum.Material.SmoothPlastic, true)
		khoi("Dua", Vector3.new(0.05, 0.05, 1.3), goc * CFrame.new(0.55, 0.42, 0) * CFrame.Angles(0, math.rad(20), 0), Color3.fromRGB(150, 100, 50), Enum.Material.Wood, false)
	end
end
local function datMonLenBan(coc: boolean, hinh: string?)
	boMonTrenBan()
	if hinh == "TraChanh" then
		return -- 25/12 (#160): cốc nằm trên tay nhân vật (server gắn), không đặt lên bàn
	end
	local hum = nguoiChoi.Character and nguoiChoi.Character:FindFirstChildOfClass("Humanoid")
	local ghe = hum and hum.SeatPart
	if not (ghe and ghe:IsA("Seat") and CollectionService:HasTag(ghe, "GheQuanAn")) then
		return
	end
	local banCao = (ghe:GetAttribute("BanCao") :: number?) or 0.8
	local banCach = (ghe:GetAttribute("BanCach") :: number?) or 2
	-- mặt bàn: cao hơn mặt ghế banCao, phía trước ghế (LookVector của ghế nhìn vào bàn)
	local goc = ghe.CFrame * CFrame.new(0, ghe.Size.Y / 2 + banCao, -(banCach - 0.6))
	local m = Instance.new("Model")
	m.Name = "MonTrenBan"
	veMon(goc, coc, hinh, m)
	m.Parent = workspace
	monTrenBan = m
	-- ăn xong (GIAY_AN + 20 giây) thì dọn
	task.delay(N.GIAY_AN + 20, function()
		if monTrenBan == m then
			boMonTrenBan()
		end
	end)
end

-- ===================== CHỦ QUÁN BƯNG ĐỒ RA TẬN BÀN (25/12, #160) =====================
-- Quán ngoài sân (4 quán trước Nhà thờ Lớn): server gửi "BungMon" kèm đường đi; máy mình chép chủ quán đang đứng quầy thành
-- người bưng khay đi theo đường đó, tới bàn thì cúi đặt món (lúc nhận "MangMon"), đứng một nhịp rồi đi về sau quầy.
-- Người đứng quầy ẩn tạm trong lúc này. Đứng dậy trước khi món tới thì chủ quán quay về. Chỉ máy mình thấy, chỉ chạy mỗi khung hình khi đang bưng.
type Bung = { m: Model, than: { BasePart }, khay: { BasePart }, lech: { CFrame }, dg: { Vector3 }, moc: { number }, dai: number, ban: Vector3,
	luc: number, toc: number, daDat: number?, veTu: number?, veD: number, huong: number, an: Model?, kn: RBXScriptConnection? }
local bung: Bung? = nil
local THAN_NGUOI = { "ChanTrai", "ChanPhai", "Than", "TayTrai", "TayPhai", "Dau", "Toc" }

local function anNguoi(m: Model?, an: boolean)
	if m then
		for _, p in m:GetChildren() do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = if an then 1 else 0
			end
		end
	end
end

boBung = function()
	local b = bung
	if not b then
		return
	end
	bung = nil
	if b.kn then
		b.kn:Disconnect()
	end
	b.m:Destroy()
	anNguoi(b.an, false)
end

-- gọi 5 lần / giây từ capNhatQuay: người của PhoBanHang có thể vừa đổi, ẩn đúng người đang đứng quầy
bungAn = function(nguoi: Model?): boolean
	local b = bung
	if not b then
		return false
	end
	if b.an ~= nguoi then
		anNguoi(b.an, false)
		b.an = nguoi
	end
	anNguoi(nguoi, true)
	return true
end

-- điểm cách đầu đường d studs + hướng đi ở đó
local function diemTrenDuong(b: Bung, d: number): (Vector3, Vector3)
	for i = 2, #b.dg do
		if d <= b.moc[i] or i == #b.dg then
			local dai = b.moc[i] - b.moc[i - 1]
			local huong = b.dg[i] - b.dg[i - 1]
			return b.dg[i - 1]:Lerp(b.dg[i], if dai > 0.01 then math.clamp((d - b.moc[i - 1]) / dai, 0, 1) else 1), huong
		end
	end
	return b.dg[1], Vector3.zAxis
end

local function buocBung(dt: number)
	local b = bung
	if not b then
		return
	end
	local bay = gioServer()
	local d = math.clamp((bay - b.luc) * b.toc, 0, b.dai)
	-- quay về: đặt món xong 1,3 giây · khách đứng dậy trước khi món tới · chờ quá lâu
	if not b.veTu and ((b.daDat and bay - b.daDat > 1.3) or (not b.daDat and nguoiChoi:GetAttribute("NgoiQuanAn") == nil)
		or bay - b.luc > b.dai / b.toc + 4) then
		b.veTu, b.veD = bay, d
	end
	if b.veTu then
		d = b.veD - (bay - b.veTu) * b.toc
		if d <= 0 then
			boBung()
			return
		end
	end
	local p, h = diemTrenDuong(b, d)
	local di = d > 0 and (d < b.dai or b.veTu ~= nil)
	if b.veTu then
		h = -h
	elseif d >= b.dai then
		h = b.ban - p -- tới nơi: quay mặt vào bàn
	elseif d <= 0 then
		h = b.dg[4] - b.dg[1] -- đang pha: nhìn ra sân
	end
	-- xoay người dần cho mềm
	local muon = math.atan2(-h.X, -h.Z)
	local lech = (muon - b.huong + math.pi) % (2 * math.pi) - math.pi
	b.huong += lech * math.min(dt * 9, 1)
	local goc = CFrame.new(p) * CFrame.Angles(0, b.huong, 0)
	local buoc = if di then math.sin(d * 1.15) * 0.55 else 0 -- vung chân theo quãng đường
	if di then
		goc *= CFrame.new(0, math.abs(math.cos(d * 1.15)) * 0.1, 0)
	end
	-- cúi người đặt món
	local cui = 0
	if d >= b.dai and not b.veTu then
		cui = math.clamp((bay - b.luc - b.dai / b.toc) / 0.4, 0, 1)
		if b.daDat then
			cui = math.clamp(1 - (bay - b.daDat - 0.2) / 0.5, 0, 1)
		end
	end
	local tren = goc * CFrame.new(0, 2, 0) * CFrame.Angles(-0.5 * cui, 0, 0) * CFrame.new(0, -2, 0)
	local ds = {
		goc * CFrame.new(-0.5, 2, 0) * CFrame.Angles(buoc, 0, 0) * CFrame.new(0, -1, 0),
		goc * CFrame.new(0.5, 2, 0) * CFrame.Angles(-buoc, 0, 0) * CFrame.new(0, -1, 0),
		tren * CFrame.new(0, 3, 0),
		CFrame.identity, CFrame.identity,
		tren * CFrame.new(0, 4.65, 0),
		tren * CFrame.new(0, 5.4, 0.05),
	}
	-- 2 tay đỡ khay trước ngực, cúi thì hạ khay xuống gần mặt bàn
	local r = -0.4 * cui
	local vai = tren * CFrame.new(0, 3.5, 0.15)
	ds[4] = vai * CFrame.new(-1.2, 0, 0) * CFrame.Angles(0, -0.12, 0) * CFrame.Angles(math.pi / 2 + r, 0, 0) * CFrame.new(0, -0.9, 0)
	ds[5] = vai * CFrame.new(1.2, 0, 0) * CFrame.Angles(0, 0.12, 0) * CFrame.Angles(math.pi / 2 + r, 0, 0) * CFrame.new(0, -0.9, 0)
	local khay = CFrame.new((vai * CFrame.Angles(r, 0, 0) * CFrame.new(0, 0.4, -1.75)).Position) * goc.Rotation -- khay luôn nằm ngang
	if b.daDat then -- đặt xong: đứng thẳng rồi hạ tay, tay trái kẹp khay không, tay phải vung khi đi
		local k = math.clamp((bay - b.daDat - 0.7) / 0.4, 0, 1)
		ds[4] = ds[4]:Lerp(tren * CFrame.new(-1.45, 3, 0), k)
		ds[5] = ds[5]:Lerp(tren * CFrame.new(1.45, 3.8, 0) * CFrame.Angles(buoc, 0, 0) * CFrame.new(0, -0.8, 0), k)
		khay = khay:Lerp(tren * CFrame.new(-2.02, 2.7, 0) * CFrame.Angles(0, 0, math.pi / 2), k)
	end
	local than = table.clone(b.than)
	for i, k in b.khay do
		table.insert(than, k)
		table.insert(ds, khay * b.lech[i])
	end
	workspace:BulkMoveTo(than, ds, Enum.BulkMoveMode.FireCFrameChanged)
	if quay.moc then
		quay.moc.CFrame = CFrame.new((tren * CFrame.new(0, 5.4, 0)).Position)
	end
end

local function batDauBung(a: { [string]: any })
	boBung()
	local mau: Model? = quay.nguoi
	local moc = quay.moc
	local tm = workspace:FindFirstChild("NguoiCuaHang")
	if not moc or typeof(a.dg) ~= "table" or #a.dg < 4 then
		return -- quán chưa tải xong: món vẫn ra bàn lúc "MangMon"
	end
	local dau1 = a.dg[1] :: Vector3
	local dangDung: Model? = nil
	if tm then
		for _, n in tm:GetChildren() do
			local dau = n:FindFirstChild("Dau")
			if n:IsA("Model") and dau and dau:IsA("BasePart") and Vector2.new(dau.Position.X - dau1.X, dau.Position.Z - dau1.Z).Magnitude < 3 then
				dangDung, mau = n, n
				break
			end
		end
	end
	if not mau then
		return
	end
	local m = mau:Clone()
	m.Name = "ChuQuanBung"
	local than: { BasePart } = {}
	for _, ten in THAN_NGUOI do
		local p = m:FindFirstChild(ten)
		if not (p and p:IsA("BasePart")) then
			m:Destroy()
			return
		end
		p.LocalTransparencyModifier = 0
		table.insert(than, p)
	end
	than[5].Size = Vector3.new(0.9, 2, 0.9) -- người đứng quầy của mình có tay phải nằm ngang
	-- khay inox tròn + món trên khay
	local k = Instance.new("Model")
	k.Name = "Khay"
	local mat = khoiQuay(k, "MatKhay", Vector3.new(0.12, 1.9, 1.9), CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(196, 200, 204))
	mat.Shape = Enum.PartType.Cylinder
	mat.Material = Enum.Material.Metal
	veMon(CFrame.new(0, 0.06, 0), a.coc == true, if typeof(a.hinh) == "string" then a.hinh else nil, k)
	local khay: { BasePart }, lech: { CFrame } = {}, {}
	for _, p in k:GetChildren() do
		if p:IsA("BasePart") then
			table.insert(khay, p)
			table.insert(lech, p.CFrame)
		end
	end
	k.Parent = m
	local mocD, dai = { 0 }, 0
	for i = 2, #a.dg do
		dai += (a.dg[i] - a.dg[i - 1]).Magnitude
		mocD[i] = dai
	end
	local h = a.dg[4] - a.dg[1]
	local b: Bung = { m = m, than = than, khay = khay, lech = lech, dg = a.dg, moc = mocD, dai = dai, ban = a.ban, luc = a.luc, toc = a.toc,
		daDat = nil, veTu = nil, veD = 0, huong = math.atan2(-h.X, -h.Z), an = nil, kn = nil }
	bung = b
	bungAn(dangDung)
	if quay.nguoi then
		quay.nguoi.Parent = nil
	end
	buocBung(0)
	m.Parent = workspace
	b.kn = RunService.Heartbeat:Connect(buocBung)
end

-- món đã sang bàn / sang tay khách: bỏ khỏi khay, giữ lại khay không
local function xongBung()
	local b = bung
	if b and not b.veTu then
		b.daDat = gioServer()
		for i = #b.khay, 2, -1 do
			b.khay[i]:Destroy()
			b.khay[i], b.lech[i] = nil, nil
		end
	end
end

-- ===================== DÁNG CẦM CỐC / CỤNG LY (mọi máy cùng thấy, giống dáng bê hàng #98) =====================
-- Sửa 11/12 (soát lại): nhớ sẵn khớp tay của từng nhân vật (bảng yếu — nhân vật bị hủy thì tự mất), không tìm đệ quy mỗi khung hình
local khopNho: { [Model]: { [string]: Instance | false } } = setmetatable({}, { __mode = "k" }) :: any
local function datKhop(nv: Model, ten: string, cf: CFrame, pha: number?) -- pha < 1: trộn với hoạt ảnh đang chạy
	local bang = khopNho[nv]
	if not bang then
		bang = {}
		khopNho[nv] = bang
	end
	local khop = bang[ten]
	if khop == nil or (khop and not khop:IsDescendantOf(nv)) then
		local tim = nv:FindFirstChild(ten, true)
		khop = if tim and (tim:IsA("AnimationConstraint") or tim:IsA("Motor6D")) then tim else false
		bang[ten] = khop
	end
	if khop then
		(khop :: any).Transform = if pha and pha < 1 then (khop :: any).Transform:Lerp(cf, pha) else cf
	end
end
-- Sửa 25/12 (#158): cốc nước mía mua trên xe. CamCoc = giờ server lúc cốc sang tay, NhanCocPhia = 1 người bán đứng bên phải / −1 bên trái.
-- Với tay nhận → kéo về trước ngực → uống từng ngụm (HangRongChung.TAC) → hạ tay về ghi đông.
local VOI, KEO = 0.6, 0.5 -- giây với tay trước khi nhận, giây kéo cốc về
-- 4 dáng tay phải (vai, khuỷu, cổ tay), giải trong Studio 25/12 để cốc đứng thẳng đúng chỗ: ngay tay người bán · trước ngực · ống hút tới miệng
type DangTay = { vai: CFrame, khuyu: CFrame, co: CFrame }
local function dangTay(vx: number, vy: number, vz: number, k: number, cx: number, cy: number, cz: number): DangTay
	local r = math.rad
	return { vai = CFrame.fromOrientation(r(vx), r(vy), r(vz)), khuyu = CFrame.Angles(r(k), 0, 0), co = CFrame.fromOrientation(r(cx), r(cy), r(cz)) }
end
local TAY_VOI_PHAI, TAY_VOI_TRAI = dangTay(39, 35, 8, 55, 3, -1, -28), dangTay(76, 67, 0, 5, 7, 7, 9)
local TAY_NGUC, TAY_UONG = dangTay(8, 37, -1, 60, 25, 11, -2), dangTay(-9, 78, 18, 80, 27, -1, -1)
local function giuCocNuocMia(nv: Model, t: number)
	local tu = t - KEO
	local a, b, k = if nv:GetAttribute("NhanCocPhia") == -1 then TAY_VOI_TRAI else TAY_VOI_PHAI, TAY_NGUC, math.clamp(t / KEO, 0, 1)
	if tu > 0 then -- từng ngụm: đưa lên miệng, giữ một lúc, hạ xuống ngực
		a, b, k = TAY_NGUC, TAY_UONG, 0
		if tu < TAC.NGUM * TAC.GIAY_NGUM then
			k = math.clamp(math.sin((tu % TAC.GIAY_NGUM) / TAC.GIAY_NGUM * math.pi) * 1.8, 0, 1)
		end
	end
	k = k * k * (3 - 2 * k)
	-- w: từ ghi đông với ra lúc đầu, trả tay về ghi đông lúc cuối
	local w = math.clamp((t + VOI) / 0.4, 0, 1) * math.clamp((KEO + TAC.NGUM * TAC.GIAY_NGUM + 0.4 - t) / 0.4, 0, 1)
	datKhop(nv, "RightShoulder", a.vai:Lerp(b.vai, k), w)
	datKhop(nv, "RightElbow", a.khuyu:Lerp(b.khuyu, k), w)
	datKhop(nv, "RightWrist", a.co:Lerp(b.co, k), w)
	datKhop(nv, "Right Shoulder", CFrame.Angles(0, 0, math.rad(if b == TAY_UONG then 40 + 50 * k else 40)), w)
end
-- Sửa 11/12 (soát lại): chỉ lặp những người đang cầm cốc (danh sách dựng lại khi CamCoc / CungLyDen / nhân vật đổi)
local nguoiCamCoc: { Player } = {}
local function giuDangCoc()
	local bayGio = gioServer()
	local t = os.clock()
	for _, pl in nguoiCamCoc do
		local nv = pl.Character
		local cam = nv and nv:GetAttribute("CamCoc")
		if nv and nv.Parent and typeof(cam) == "number" then
			giuCocNuocMia(nv, bayGio - cam)
		elseif nv and nv.Parent and cam then
			local cung = nv:GetAttribute("CungLyDen")
			local vai, khuyu, xoay = 0, 0, 0
			if typeof(cung) == "number" and bayGio < cung then
				vai, khuyu = 150, 15 -- giơ cao cụng ly
			else
				-- cầm cốc trước ngực: khuỷu sát người, cẳng tay nằm ngang, cốc đứng thẳng (xoay vào trong 30°).
				-- Cứ ~6 giây nhấp 1 ngụm: đưa cốc lên miệng 1,6 giây rồi hạ xuống.
				local pha = (t + pl.UserId % 7) % 6
				local nhap = if pha < 1.6 then math.sin(pha / 1.6 * math.pi) else 0
				vai, khuyu, xoay = 20 + 15 * nhap, 75 + 45 * nhap, 30 + 30 * nhap
			end
			datKhop(nv, "RightShoulder", CFrame.Angles(math.rad(vai), math.rad(xoay), 0))
			datKhop(nv, "RightElbow", CFrame.Angles(math.rad(khuyu), 0, 0))
			datKhop(nv, "Right Shoulder", CFrame.Angles(0, 0, math.rad(math.min(vai + 20, 170))))
		end
	end
end
local ketNoiCoc: RBXScriptConnection? = nil
local function noiLaiCoc()
	if ketNoiCoc then
		ketNoiCoc:Disconnect()
		ketNoiCoc = nil
	end
	-- Sửa 11/12 (soát lại): không ai cầm cốc thì không chạy bước Stepped nào (trước đây chạy mỗi khung hình suốt game)
	table.clear(nguoiCamCoc)
	table.clear(khopNho) -- dò lại khớp (nhân vật có thể vừa tải xong / đổi rig)
	for _, pl in Players:GetPlayers() do
		local nv = pl.Character
		if nv and nv:GetAttribute("CamCoc") then
			table.insert(nguoiCamCoc, pl)
		end
	end
	if #nguoiCamCoc > 0 then
		ketNoiCoc = RunService.Stepped:Connect(giuDangCoc)
	end
end
local amCoc: Sound
local function cungLy(ids: { number })
	-- đếm "1… 2… 3… Dô!" rồi tiếng cốc chạm
	task.spawn(function()
		ui.dem.Visible = true
		for _, chu in { "1…", "2…", "3…", "Dô! 🥤" } do
			ui.dem.Text = chu
			ui.dem.TextSize = 40
			TweenService:Create(ui.dem, TweenInfo.new(0.25, Enum.EasingStyle.Back), { TextSize = 58 }):Play()
			if chu == "Dô! 🥤" then
				amCoc.TimePosition = 0
				amCoc:Play()
			end
			task.wait(0.55)
		end
		task.wait(0.4)
		ui.dem.Visible = false
	end)
	noiLaiCoc()
end

-- ===================== KHỞI TẠO =====================
function NangLuong.KhoiTao(c: NgCanh)
	nc = c
	R = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("NangLuong") :: RemoteEvent
	c.GD.heSoMet, c.GD.heSoBoc = 1, 1
	taoThanh()
	taoNutHanhDong()
	taoCuaHang()
	taoTui()
	taoBangNgoi()
	amCoc = Instance.new("Sound")
	amCoc.Name = "CungLy"
	amCoc.SoundId = "rbxassetid://9114619050" -- Glass Tinks (Pro Sound Effects, dùng tự do trên Roblox)
	amCoc.Volume = 0.8
	local okNhom, Nhom = pcall(require, script.Parent:WaitForChild("AmThanhNhom")) -- 5.7 (#155): tiếng cụng ly thuộc nhóm "Phố"
	if okNhom then
		(Nhom :: any).Gan(amCoc, "Pho")
	end
	amCoc.Parent = c.gui
	napDiem()
	R:GetAttributeChangedSignal("DiemAnMua"):Connect(napDiem)
	-- 5.6 Phần 4b: ngồi / đứng dậy ở quán ăn → dựng bảng thực đơn, dọn bát
	nguoiChoi:GetAttributeChangedSignal("NgoiQuanAn"):Connect(function()
		local i = nguoiChoi:GetAttribute("NgoiQuanAn")
		dungBangQuanAn(if typeof(i) == "number" then i else nil)
		if i == nil then
			boMonTrenBan()
		end
	end)
	capNhatThanh()
	nguoiChoi:GetAttributeChangedSignal("NangLuong"):Connect(capNhatThanh)
	-- dáng cầm cốc: nối lại bước Stepped khi có ai bắt đầu / thôi cầm cốc (chạy sau bộ hoạt ảnh của nhân vật)
	local function theoDoiNhanVat(nv: Model)
		nv:GetAttributeChangedSignal("CamCoc"):Connect(noiLaiCoc)
		nv:GetAttributeChangedSignal("CungLyDen"):Connect(noiLaiCoc)
		noiLaiCoc() -- Sửa 11/12 (soát lại): nhân vật mới (hồi sinh / vừa tải) → dựng lại danh sách người cầm cốc
	end
	local function theoDoiNguoi(pl: Player)
		if pl.Character then
			theoDoiNhanVat(pl.Character)
		end
		pl.CharacterAdded:Connect(theoDoiNhanVat)
	end
	for _, pl in Players:GetPlayers() do
		theoDoiNguoi(pl)
	end
	Players.PlayerAdded:Connect(theoDoiNguoi)
	Players.PlayerRemoving:Connect(function()
		task.defer(noiLaiCoc) -- Sửa 11/12 (soát lại): người rời → bỏ khỏi danh sách cầm cốc
	end)
	noiLaiCoc()

	-- người đưa hàng của Client/GiaoTanCua (Model "CanhGiaoHang" ngay dưới workspace): đứng sau quầy thì ẩn chủ quán của mình
	for _, m in workspace:GetChildren() do
		if m.Name == "CanhGiaoHang" and m:IsA("Model") then
			canhGiaoHang[m] = true
		end
	end
	workspace.ChildAdded:Connect(function(m: Instance)
		if m.Name == "CanhGiaoHang" and m:IsA("Model") then
			canhGiaoHang[m] = true
		end
	end)
	workspace.ChildRemoved:Connect(function(m: Instance)
		if m:IsA("Model") then
			canhGiaoHang[m] = nil
		end
	end)

	R.OnClientEvent:Connect(function(loai: string, a: any, b: any)
		if loai == "Nhac" then
			nhac(tostring(a))
		elseif loai == "TinDon" then
			noiCoChuTra(tostring(a)) -- sửa 18/12: bong bóng trên đầu cô chủ quán trà đá
		elseif loai == "CungLy" and typeof(a) == "table" then
			cungLy(a)
		elseif loai == "MoiCungLy" then
			nhac("🥤 " .. tostring(a) .. " rủ cụng ly! Bấm 🥤 Cụng ly trong 5 giây")
			if ui.nutCung then
				TweenService:Create(ui.nutCung, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 5, true), { BackgroundColor3 = Color3.fromRGB(255, 150, 60) }):Play()
			end
		elseif loai == "ChuQuan" then
			noiChuQuan(tostring(a))
		elseif loai == "BungMon" and typeof(a) == "table" then
			batDauBung(a)
		elseif loai == "MangMon" and typeof(a) == "table" then
			xongBung()
			datMonLenBan(a.coc == true, if typeof(a.hinh) == "string" then a.hinh else nil)
		elseif loai == "DaAn" and typeof(a) == "table" then
			nhac(string.format("%s Ăn %s ngon quá · −%s · +%d⚡", a.icon, a.ten, DonVi.DinhDangTien(a.gia), a.hoi))
		end
	end)

	-- phím: E giữ (hành động gần) · K khăn lạnh · T Sấm Sét · 1 / 2 gọi trà khi đang ngồi · C cụng ly
	UserInputService.InputBegan:Connect(function(input: InputObject, daXuLy: boolean)
		if daXuLy then
			return
		end
		local k = input.KeyCode
		if k == Enum.KeyCode.K then
			dung("KhanLanh")
		elseif k == Enum.KeyCode.T then
			dung("SamSet")
		elseif nguoiChoi:GetAttribute("NgoiQuanAn") then
			-- 5.6 Phần 4b: phím 1 / 2 / 3 gọi món
			local so = if k == Enum.KeyCode.One then 1 elseif k == Enum.KeyCode.Two then 2 elseif k == Enum.KeyCode.Three then 3 else nil
			if so then
				goiMon(so)
			end
		elseif nguoiChoi:GetAttribute("NgoiQuan") then
			if k == Enum.KeyCode.One then
				R:FireServer("Uong", "TraDa")
			elseif k == Enum.KeyCode.Two then
				R:FireServer("Uong", "HuongDuong")
			elseif k == Enum.KeyCode.C then
				R:FireServer("CungLy")
			end
		end
	end)
	ui.nutHD.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			batDauGiu()
		end
	end)
	ui.nutHD.InputEnded:Connect(thaGiu)

	local tichHD = 0
	RunService.Heartbeat:Connect(function(dt: number)
		-- Sấm Sét: tăng tốc ×1,5 (Client/LaiThuXe nhân vào gia tốc)
		local den = nguoiChoi:GetAttribute("SamSetDen")
		c.GD.heSoBoc = if typeof(den) == "number" and gioServer() < den then N.SAM_SET_BOC else 1
		-- đang ngồi quán?
		local q = nguoiChoi:GetAttribute("NgoiQuan")
		local hum = nguoiChoi.Character and nguoiChoi.Character:FindFirstChildOfClass("Humanoid")
		local ghe = if q and hum and hum.SeatPart and hum.SeatPart:IsA("Seat") then hum.SeatPart :: Seat else nil
		ui.bangNgoi.Visible = ghe ~= nil
		camNgoi(ghe)
		-- 5.6 Phần 4b: bảng thực đơn khi đang ngồi ghế quán ăn (camera giữ như đi bộ)
		local ngoiAn = nguoiChoi:GetAttribute("NgoiQuanAn") ~= nil and hum ~= nil and hum.SeatPart ~= nil
		if ui.bangQuanAn then
			ui.bangQuanAn.Visible = ngoiAn
		end
		if ui.tinDon.Visible and (os.clock() > tinDonDen or (tinDonCanNgoi and not ghe)) then
			ui.tinDon.Visible = false
		end
		tatBong(ghe ~= nil)
		-- nút hành động gần (5 lần / giây)
		tichHD += dt
		if tichHD > 0.2 then
			tichHD = 0
			-- #129: gửi đề xuất vào nút hành động chung (ngồi trà / ăn 50, mua 45; HanhDong tự ghi [E] / [R])
			local hd = timHanhDong()
			hanhDong = hd
			-- 5.6 Phần 4b: bước tới trước quầy quán vào được thì chủ quán chào
			local nvC = nguoiChoi.Character
			local hrpC = nvC and nvC:FindFirstChild("HumanoidRootPart") :: BasePart?
			if hrpC then
				capNhatQuay(hrpC.Position) -- chủ quán đứng quầy của quán gần nhất (sửa 18/12)
				if not c.dangLai() then
					chaoKhiVao(hrpC.Position)
				end
			end
			ui.nutHD.Visible = false
			if hd then
				HanhDong.Dat("NangLuong", hd.chu, if hd.kieu == "ghe" then Color3.fromRGB(150, 95, 45)
					elseif hd.kieu == "an" then MAU.cam else Color3.fromRGB(60, 90, 140),
					hd.kieu ~= "mua", function()
						thucHien(hd)
					end, if hd.kieu == "mua" then 45 else 50, hd.kc)
			else
				HanhDong.Dat("NangLuong", nil)
				giuTu = nil
			end
			-- đi xa quầy thì đóng bảng mua
			if ui.cuaHang.Visible and not ghe then
				local d = ui.cuaHang:GetAttribute("Diem")
				local nv = nguoiChoi.Character
				local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
				local gan = false
				for _, dm in diemAnMua do
					if dm.diem == d and dm.loai == "mua" and hrp and (Vector3.new(dm.x, dm.y, dm.z) - hrp.Position).Magnitude < 16 then
						gan = true
					end
				end
				if not gan or c.dangLai() then
					ui.cuaHang.Visible = false
				end
			end
		end
	end)
end

return NangLuong
