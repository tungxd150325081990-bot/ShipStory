--!strict
-- DoShipper (ModuleScript, StarterPlayerScripts/Client) — bước 4.8 (#134): đồ shipper — CHỈ HIỂN THỊ + gửi Ý ĐỊNH
-- Server (DoShipperService) quyết định hết: giá, tiền, số lượt, mũ trên đầu / treo tay lái, áo mưa.
--   • Nút ⛑️ góc phải dưới (cạnh 🎒, nút còi) — máy tính phím J: đội / tháo mũ (0,8 giây). Xanh = đang đội.
--   • Đang lái xe máy mà chưa đội mũ: dòng nhỏ dưới ⚡ "⛑️ Chưa đội mũ bảo hiểm" + nút ⛑️ chuyển màu cam.
--   • Cửa hàng đồ shipper (số 27 Hàng Bông): đứng ở vòng vàng trước cửa → nút "⛑️ Cửa hàng đồ shipper" [E] → bảng:
--     3 đồ dùng (túi giữ nhiệt, dây chằng, bộ đồ đi mưa: còn bao nhiêu lượt, giữ nút Mua 0,5 giây rồi xác nhận)
--     + mũ bảo hiểm (7 màu: đang dùng / dùng mũ này / mua).
--   • Nút 🎒 góc phải dưới (Client/NangLuong) mở bảng "🎒 Túi đồ" (phương án A, chủ dự án chốt 07/12), 3 tab:
--     ⚡ Dùng nhanh (khăn lạnh, Sấm Sét) · 🧰 Đồ shipper (còn bao nhiêu lượt) · ⛑️ Mũ (đội / tháo, đổi màu).
--     Cửa hàng (nút "⛑️ Cửa hàng đồ shipper" [E]) chỉ hiện đúng đồ cửa hàng bán: 2 tab Đồ shipper · Mũ, mua được. Nút 🎒 luôn là túi đồ
--     của mình (kể cả khi đứng ở cửa hàng): đủ 3 tab, chỉ hiện đồ đang có. Sau này có đồ mới thì thêm tab.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DS = require(Shared:WaitForChild("DoShipperChung") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer
local DoShipper = {}

type NgCanh = { gui: ScreenGui, GD: any, dangLai: () -> boolean }
local nc: NgCanh? = nil
local remote: RemoteEvent? = nil
local ui: { [string]: any } = {}
local moBang = false
local oCuaHang = false -- bảng mở ở cửa hàng (mua được) hay từ nút 🎒 ở chỗ khác (chỉ xem / dùng)
local tab = "do" -- "nhanh" (khăn lạnh, Sấm Sét) | "do" (đồ shipper) | "mu" (mũ bảo hiểm)
local N = require(Shared:WaitForChild("NangLuongChung") :: ModuleScript) :: any

local MAU = {
	nen = Color3.fromRGB(18, 20, 26),
	the = Color3.fromRGB(30, 33, 42),
	the2 = Color3.fromRGB(40, 44, 56),
	chu = Color3.fromRGB(235, 238, 245),
	phu = Color3.fromRGB(150, 156, 170),
	la = Color3.fromRGB(40, 160, 90),
	cam = Color3.fromRGB(232, 120, 20),
	xam = Color3.fromRGB(70, 74, 86),
	do_ = Color3.fromRGB(110, 46, 40),
}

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
	t.TextYAlignment = Enum.TextYAlignment.Top
	t.TextWrapped = true
	t.Size = UDim2.new(1, 0, 0, co + 4)
	t.Parent = cha
	return t
end
local function nut(cha: Instance, chu: string, mau: Color3, kt: UDim2): TextButton
	local b = Instance.new("TextButton")
	b.Text = chu
	b.TextSize = 13
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextWrapped = true
	b.BackgroundColor3 = mau
	b.AutoButtonColor = true
	b.Size = kt
	b.Parent = cha
	bo(b, 10)
	return b
end
local function hrp(): BasePart?
	local nv = nguoiChoi.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	return if h and h:IsA("BasePart") then h else nil
end
-- 5.6 Phần 5b (#154): sạp đồ shipper trong chợ Đồng Xuân (server ghi Remote Attribute "ViTriSapCho" = JSON { {x, y, z} … })
local sapCho: { Vector3 } = {}
local daDocSap = false
local function docSapCho()
	local r = remote
	local j = r and r:GetAttribute("ViTriSapCho")
	if typeof(j) ~= "string" then
		return
	end
	daDocSap = true
	local ok, ds = pcall(HttpService.JSONDecode, HttpService, j)
	if ok and typeof(ds) == "table" then
		table.clear(sapCho)
		for _, v in ds do
			if typeof(v) == "table" and typeof(v[1]) == "number" then
				table.insert(sapCho, Vector3.new(v[1], v[2], v[3]))
			end
		end
	end
end
local function kcCuaHang(): number
	local r = remote
	local p = r and r:GetAttribute("ViTriCuaHang")
	local h = hrp()
	if not h then
		return math.huge
	end
	if not daDocSap then
		docSapCho()
	end
	local kc = math.huge
	if typeof(p) == "Vector3" then
		kc = Vector3.new(h.Position.X - p.X, 0, h.Position.Z - p.Z).Magnitude
	end
	-- sạp trong chợ: đứng trước quầy (≤ 7 studs, cùng tầng) thì tính như đứng ở vòng cửa hàng
	for _, q in sapCho do
		if math.abs(h.Position.Y - q.Y) < 8 then
			local d = Vector3.new(h.Position.X - q.X, 0, h.Position.Z - q.Z).Magnitude
			if d <= 7 then
				kc = math.min(kc, d * DS.KC_CUA_HANG / 7)
			end
		end
	end
	return kc
end
local function gui(lenh: string, a: any?)
	local r = remote
	if r then
		r:FireServer(lenh, a)
	end
end
local function nhac(chu: string)
	local c = nc
	if c and c.GD and c.GD.ship and c.GD.ship.Nhac then
		c.GD.ship.Nhac(chu)
	end
end
-- dữ liệu đồ đang có (server ghi Attribute "DoShipper")
local function doCua(): { [string]: any }
	local j = nguoiChoi:GetAttribute("DoShipper")
	if typeof(j) == "string" then
		local ok, d = pcall(HttpService.JSONDecode, HttpService, j)
		if ok and typeof(d) == "table" then
			return d
		end
	end
	return { Mu = { DS.MU_TANG }, TuiNhiet = 0, DayChang = 0, AoMua = 0 }
end

-- nút giữ 0,5 giây (thanh trắng chạy hết là xong; thả sớm thì thôi)
local function ganGiu(b: TextButton, lam: () -> ())
	local thanh = Instance.new("Frame")
	thanh.Size = UDim2.fromScale(0, 1)
	thanh.BackgroundColor3 = Color3.new(1, 1, 1)
	thanh.BackgroundTransparency = 0.6
	thanh.BorderSizePixel = 0
	thanh.Parent = b
	bo(thanh, 10)
	local phien = 0
	b.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		phien += 1
		local p, bd = phien, os.clock()
		task.spawn(function()
			while phien == p do
				local t = (os.clock() - bd) / 0.5
				thanh.Size = UDim2.fromScale(math.min(t, 1), 1)
				if t >= 1 then
					phien += 1
					thanh.Size = UDim2.fromScale(0, 1)
					lam()
					return
				end
				task.wait()
			end
			thanh.Size = UDim2.fromScale(0, 1)
		end)
	end)
	b.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			phien += 1
		end
	end)
end

local function xacNhan(cau: string, dongY: () -> ())
	ui.xnCau.Text = cau
	ui.xacNhan.Visible = true
	ui.lamXacNhan = dongY
end

-- ===================== BẢNG =====================
local veBang: () -> ()

local function xoaDs()
	for _, c in ui.ds:GetChildren() do
		if not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end
end

local function tieuMuc(chu: string, thu: number)
	local t = nhan(ui.ds, chu, 14, true, MAU.phu)
	t.Size = UDim2.new(1, -6, 0, 22)
	t.LayoutOrder = thu
end

-- ===== tab ⚡ Dùng nhanh: khăn lạnh, Sấm Sét (dùng qua Remote NangLuong như phím K / T) =====
local function veNhanh()
	tieuMuc("Đồ dùng ngay (mỗi loại mang tối đa " .. N.TUI_TOI_DA .. ")", 1)
	local bayGio = workspace:GetServerTimeNow()
	for i, ma in { "KhanLanh", "SamSet" } do
		local mon = N.DO[ma]
		local so = tonumber(nguoiChoi:GetAttribute("Tui" .. ma)) or 0
		local f = Instance.new("Frame")
		f.BackgroundColor3 = MAU.the2
		f.Size = UDim2.new(1, -6, 0, 70)
		f.LayoutOrder = 1 + i
		f.Parent = ui.ds
		bo(f, 10)
		local t1 = nhan(f, string.format("%s ×%d", mon.ten, so), 15, true)
		t1.Size = UDim2.new(0.62, 0, 0, 20)
		t1.Position = UDim2.fromOffset(10, 6)
		local moTa = if ma == "KhanLanh" then string.format("+%d năng lượng, dùng cả trên xe, %d giây / lần", mon.hoi, mon.cho)
			else string.format("%d giây tăng tốc nhanh gấp rưỡi, hết thì mệt hơn (−%d)", mon.giay, mon.mat)
		local t2 = nhan(f, moTa .. (if so <= 0 then " · mua ở quán trà đá, tạp hóa, siêu thị" else ""), 11, false, MAU.phu)
		t2.Size = UDim2.new(0.62, 0, 0, 40)
		t2.Position = UDim2.fromOffset(10, 28)
		local cho = nguoiChoi:GetAttribute(if ma == "KhanLanh" then "KhanChoDen" else "SamSetDen")
		local conCho = if typeof(cho) == "number" then math.ceil(cho - bayGio) else 0
		local chu = if so <= 0 then "Hết"
			elseif conCho > 0 then (if ma == "KhanLanh" then "Chờ " .. conCho .. " giây" else "Đang uống")
			else "Dùng" .. (if UserInputService.KeyboardEnabled then " [" .. mon.phim .. "]" else "")
		local duoc = so > 0 and conCho <= 0
		local b = nut(f, chu, if duoc then Color3.fromRGB(40, 120, 170) else MAU.xam, UDim2.new(0.34, -8, 0, 44))
		b.AnchorPoint = Vector2.new(1, 0.5)
		b.Position = UDim2.new(1, -8, 0.5, 0)
		if duoc then
			b.Activated:Connect(function()
				local r = ReplicatedStorage:FindFirstChild("Remotes")
				local nl = r and r:FindFirstChild("NangLuong")
				if nl and nl:IsA("RemoteEvent") then
					nl:FireServer("Dung", ma)
				end
			end)
		end
	end
end

-- ===== tab 🧰 Đồ shipper: túi giữ nhiệt, dây chằng, bộ đồ đi mưa =====
local function veDo(d: { [string]: any })
	tieuMuc(if oCuaHang then "Đồ shipper (còn lượt vẫn mua thêm được, tối đa 2 bộ)" else "Đồ shipper của tôi (hết lượt thì mua lại ở số 27 Hàng Bông)", 1)
	for i, dd in DS.DO do
		local con = tonumber(d[dd.ma]) or 0
		local f = Instance.new("Frame")
		f.BackgroundColor3 = MAU.the2
		f.Size = UDim2.new(1, -6, 0, 84)
		f.LayoutOrder = 1 + i
		f.Parent = ui.ds
		bo(f, 10)
		local t1 = nhan(f, dd.ten, 15, true)
		t1.Size = UDim2.new(0.62, 0, 0, 20)
		t1.Position = UDim2.fromOffset(10, 6)
		local t2 = nhan(f, dd.moTa, 11, false, MAU.phu)
		t2.Size = UDim2.new(0.62, 0, 0, 40)
		t2.Position = UDim2.fromOffset(10, 26)
		local t3 = nhan(f, if con > 0 then string.format("✅ Còn %d %s", con, dd.donVi) else "⛔ Chưa có", 12, true,
			if con > 0 then Color3.fromRGB(120, 220, 140) else Color3.fromRGB(255, 150, 130))
		t3.Size = UDim2.new(0.62, 0, 0, 16)
		t3.Position = UDim2.fromOffset(10, 64)
		if not oCuaHang then
			continue -- túi đồ của mình: chỉ xem còn bao nhiêu lượt, không có nút mua
		end
		local day = con + dd.luot > dd.luot * DS.BO_TOI_DA
		local chuNut = if day then "Còn nhiều\nlượt" else string.format("Mua %d %s\n%s", dd.luot, dd.donVi, tien(dd.gia))
		local b = nut(f, chuNut, if not day then MAU.la else MAU.xam, UDim2.new(0.34, -8, 0, 52))
		b.AnchorPoint = Vector2.new(1, 0.5)
		b.Position = UDim2.new(1, -8, 0.5, 0)
		b.TextSize = 12
		if not day then
			ganGiu(b, function()
				xacNhan(string.format("Mua %s (%d %s) giá %s?", dd.ten, dd.luot, dd.donVi, tien(dd.gia)), function()
					gui("Mua", dd.ma)
				end)
			end)
		end
	end
end

-- ===== tab ⛑️ Mũ: đội / tháo + đổi màu (mua màu mới ở cửa hàng) =====
local function veMu(d: { [string]: any })
	local doi = nguoiChoi:GetAttribute("DoiMu") == true
	local bDoi = nut(ui.ds, (if doi then "⛑️ Tháo mũ" else "⛑️ Đội mũ") .. (if UserInputService.KeyboardEnabled then "  [J]" else ""),
		if doi then MAU.xam else MAU.la, UDim2.new(1, -6, 0, 40))
	bDoi.LayoutOrder = 1
	bDoi.TextSize = 14
	bDoi.Activated:Connect(function()
		gui("DoiMu")
	end)
	tieuMuc(if oCuaHang then "Mũ bảo hiểm · không hao mòn, chỉ khác màu" else "Mũ của tôi · mua thêm màu ở số 27 Hàng Bông", 2)
	local luoi = Instance.new("Frame")
	luoi.BackgroundTransparency = 1
	luoi.Size = UDim2.new(1, -6, 0, 0)
	luoi.AutomaticSize = Enum.AutomaticSize.Y
	luoi.LayoutOrder = 3
	luoi.Parent = ui.ds
	local g = Instance.new("UIGridLayout")
	g.CellSize = UDim2.new(0.5, -4, 0, 58)
	g.CellPadding = UDim2.fromOffset(6, 6)
	g.SortOrder = Enum.SortOrder.LayoutOrder
	g.Parent = luoi
	local coMu = d.Mu or {}
	local dung = nguoiChoi:GetAttribute("MuDung")
	for i, m in DS.MU do
		local co = table.find(coMu, m.ma) ~= nil
		if not oCuaHang and not co then
			continue -- túi đồ: chỉ hiện mũ mình có
		end
		local f = Instance.new("Frame")
		f.BackgroundColor3 = MAU.the2
		f.LayoutOrder = i
		f.Parent = luoi
		bo(f, 10)
		local cham = Instance.new("Frame")
		cham.Size = UDim2.fromOffset(26, 26)
		cham.Position = UDim2.fromOffset(8, 16)
		cham.BackgroundColor3 = m.mau
		cham.Parent = f
		bo(cham, 13)
		local t = nhan(f, m.ten, 12, true)
		t.Size = UDim2.new(1, -44, 0, 16)
		t.Position = UDim2.fromOffset(40, 4)
		local chu: string
		local mau: Color3
		if dung == m.ma then
			chu, mau = "✅ Đang dùng", MAU.xam
		elseif co then
			chu, mau = "Dùng mũ này", Color3.fromRGB(47, 120, 220)
		elseif oCuaHang then
			chu, mau = "Mua · " .. tien(m.gia), MAU.la
		else
			chu, mau = tien(m.gia) .. " · ở cửa hàng", MAU.xam
		end
		local b = nut(f, chu, mau, UDim2.new(1, -46, 0, 28))
		b.Position = UDim2.fromOffset(40, 24)
		b.TextSize = 11
		if co and dung ~= m.ma then
			b.Activated:Connect(function()
				gui("ChonMu", m.ma)
			end)
		elseif not co and oCuaHang then
			ganGiu(b, function()
				xacNhan(string.format("Mua %s giá %s?\nMũ chỉ khác màu, không hao mòn.", m.ten, tien(m.gia)), function()
					gui("Mua", m.ma)
				end)
			end)
		end
	end
end

veBang = function()
	if not moBang then
		return
	end
	xoaDs()
	ui.tieuDe.Text = if oCuaHang then "⛑️ Cửa hàng đồ shipper · số 27 Hàng Bông" else "🎒 Túi đồ"
	ui.phuDe.Text = if oCuaHang then "Chỉ bán bằng tiền game · giữ nút Mua 0,5 giây rồi xác nhận"
		else "Đồ đang có trong túi · dùng, xem lượt, đổi mũ"
	-- cửa hàng chỉ bán đồ shipper + mũ → 2 tab; túi đồ của mình → đủ 3 tab
	local dsTab = if oCuaHang then { "do", "mu" } else { "nhanh", "do", "mu" }
	if not table.find(dsTab, tab) then
		tab = dsTab[1]
	end
	for ma, b in ui.tabs do
		local i = table.find(dsTab, ma)
		b.Visible = i ~= nil
		if i then
			local n = #dsTab
			b.Size = UDim2.new(1 / n, -8, 0, 32)
			b.Position = UDim2.new((i - 1) / n, if i == 1 then 10 else 4, 0, 56)
		end
		b.BackgroundColor3 = if ma == tab then Color3.fromRGB(47, 120, 220) else MAU.the2
	end
	if tab == "nhanh" then
		veNhanh()
	elseif tab == "mu" then
		veMu(doCua())
	else
		veDo(doCua())
	end
end

local function dong()
	moBang = false
	ui.bang.Visible = false
	ui.xacNhan.Visible = false
end

local function mo(tuCuaHang: boolean, tabMo: string?)
	oCuaHang = tuCuaHang
	if tabMo then
		tab = tabMo
	end
	moBang = true
	ui.bang.Visible = true
	ui.xacNhan.Visible = false
	veBang()
end

local function taoGiaoDien(c: NgCanh)
	-- bảng cửa hàng
	local bang = Instance.new("Frame")
	bang.Name = "BangDoShipper"
	bang.AnchorPoint = Vector2.new(0.5, 0.5)
	bang.Position = UDim2.fromScale(0.5, 0.52)
	bang.Size = UDim2.new(0, 420, 0.78, 0)
	bang.BackgroundColor3 = MAU.nen
	bang.BackgroundTransparency = 0.04
	bang.Visible = false
	bang.ZIndex = 20
	bang.Parent = c.gui
	bo(bang, 14)
	local gh = Instance.new("UISizeConstraint")
	gh.MaxSize = Vector2.new(420, 560)
	gh.Parent = bang
	local td = nhan(bang, "🎒 Túi đồ", 16, true)
	td.Position = UDim2.fromOffset(14, 10)
	td.Size = UDim2.new(1, -60, 0, 22)
	ui.tieuDe = td
	-- 3 tab
	ui.tabs = {}
	for i, t in { { "nhanh", "⚡ Dùng nhanh" }, { "do", "🧰 Đồ shipper" }, { "mu", "⛑️ Mũ" } } do
		local b = nut(bang, t[2], MAU.the2, UDim2.new(1 / 3, -8, 0, 32))
		b.Name = "Tab_" .. t[1]
		b.Position = UDim2.new((i - 1) / 3, if i == 1 then 10 else 4, 0, 56)
		b.TextSize = 13
		b.Activated:Connect(function()
			tab = t[1]
			ui.xacNhan.Visible = false
			veBang()
		end)
		ui.tabs[t[1]] = b
	end
	local pd = nhan(bang, "", 11, false, MAU.phu)
	pd.Position = UDim2.fromOffset(14, 34)
	pd.Size = UDim2.new(1, -28, 0, 16)
	ui.phuDe = pd
	local x = nut(bang, "✖", MAU.xam, UDim2.fromOffset(34, 34))
	x.AnchorPoint = Vector2.new(1, 0)
	x.Position = UDim2.new(1, -10, 0, 8)
	x.Activated:Connect(dong)
	local ds = Instance.new("ScrollingFrame")
	ds.Position = UDim2.fromOffset(10, 96)
	ds.Size = UDim2.new(1, -16, 1, -104)
	ds.BackgroundTransparency = 1
	ds.BorderSizePixel = 0
	ds.ScrollBarThickness = 4
	ds.CanvasSize = UDim2.new()
	ds.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ds.Parent = bang
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 6)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = ds
	ui.bang, ui.ds = bang, ds
	-- hộp xác nhận
	local xn = Instance.new("Frame")
	xn.AnchorPoint = Vector2.new(0.5, 0.5)
	xn.Position = UDim2.fromScale(0.5, 0.5)
	xn.Size = UDim2.fromOffset(320, 140)
	xn.BackgroundColor3 = MAU.the
	xn.Visible = false
	xn.ZIndex = 30
	xn.Parent = c.gui
	bo(xn, 14)
	local cau = nhan(xn, "", 14, true)
	cau.Position = UDim2.fromOffset(14, 14)
	cau.Size = UDim2.new(1, -28, 0, 60)
	ui.xnCau = cau
	local dy = nut(xn, "🛒 Mua", MAU.la, UDim2.new(0.5, -18, 0, 40))
	dy.Position = UDim2.new(0, 12, 1, -52)
	local th = nut(xn, "Thôi", MAU.xam, UDim2.new(0.5, -18, 0, 40))
	th.Position = UDim2.new(0.5, 6, 1, -52)
	dy.Activated:Connect(function()
		xn.Visible = false
		local f = ui.lamXacNhan
		ui.lamXacNhan = nil
		if f then
			f()
		end
	end)
	th.Activated:Connect(function()
		xn.Visible = false
		ui.lamXacNhan = nil
	end)
	ui.xacNhan = xn
	-- nút ⛑️ đội / tháo mũ (cạnh 🎒 và nút còi)
	local b = Instance.new("TextButton")
	b.Name = "NutMu"
	b.AnchorPoint = Vector2.new(1, 1)
	b.Position = UDim2.new(1, -168, 1, -12)
	b.Size = UDim2.fromOffset(44, 44)
	b.Text = "⛑️"
	b.TextSize = 20
	b.Font = Enum.Font.GothamBold
	b.BackgroundColor3 = MAU.nen
	b.BackgroundTransparency = 0.35
	b.AutoButtonColor = true
	b.Parent = c.gui
	bo(b, 22)
	local vien = Instance.new("UIStroke")
	vien.Thickness = 2
	vien.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	vien.Parent = b
	ui.nutMu, ui.vienMu = b, vien
	b.Activated:Connect(function()
		gui("DoiMu")
	end)
end

-- ===================== MỖI 0,2 GIÂY =====================
local tich = 0
local function capNhat(dt: number)
	tich += dt
	if tich < 0.2 then
		return
	end
	tich = 0
	local c = nc :: NgCanh
	local dangLai = c.dangLai()
	local doi = nguoiChoi:GetAttribute("DoiMu") == true
	local bayGio = workspace:GetServerTimeNow()
	local dangDoi = nguoiChoi:GetAttribute("DangDoiMu")
	-- xe máy (không phải xe đạp) mà chưa đội mũ → nhắc
	local khongMu = false
	if dangLai and not doi then
		local ts = ThongSoXe.Lay(nguoiChoi:GetAttribute("XeMau"))
		khongMu = ts ~= nil and ts.khung ~= "XeDap"
	end
	if typeof(dangDoi) == "number" and dangDoi > bayGio then
		HanhDong.TrangThai("DoShipper", if doi then "⛑️ Đang tháo mũ…" else "⛑️ Đang đội mũ…")
	elseif khongMu then
		HanhDong.TrangThai("DoShipper", "⛑️ Chưa đội mũ bảo hiểm · bấm ⛑️" .. (if UserInputService.KeyboardEnabled then " (phím J)" else ""))
	else
		HanhDong.TrangThai("DoShipper", nil) -- Sửa 11/12 (soát lại): hết lý do nhắc → xóa dòng trạng thái ngay
	end
	ui.nutMu.BackgroundColor3 = if doi then MAU.la elseif khongMu then MAU.cam else MAU.nen
	ui.nutMu.BackgroundTransparency = if doi or khongMu then 0.1 else 0.35
	ui.vienMu.Color = if doi then Color3.fromRGB(160, 240, 180) elseif khongMu then Color3.fromRGB(255, 210, 120) else Color3.fromRGB(90, 94, 106)
	-- cửa hàng: đứng ở vòng vàng trước cửa
	local kc = kcCuaHang()
	if kc <= DS.KC_CUA_HANG and not moBang then
		HanhDong.Dat("DoShipper", "⛑️ Cửa hàng đồ shipper", Color3.fromRGB(200, 60, 50), false, function()
			mo(true, "do")
		end, 60, kc)
	else
		HanhDong.Dat("DoShipper", nil) -- Sửa 11/12 (soát lại): ra khỏi vòng / đã mở bảng → xóa nút ngay (trước: treo tới 1 giây)
	end
	-- tab Dùng nhanh: cập nhật đếm ngược khăn lạnh / Sấm Sét mỗi giây
	if moBang and tab == "nhanh" then
		ui.demNhanh = (ui.demNhanh or 0) + 1
		if ui.demNhanh >= 5 then
			ui.demNhanh = 0
			veBang()
		end
	end
	-- mở ở cửa hàng mà đi xa thì tự đóng
	if moBang and oCuaHang and kc > DS.KC_CUA_HANG + 10 then
		dong()
	end
end

-- ===================== KHỞI TẠO =====================
function DoShipper.KhoiTao(c: NgCanh)
	nc = c
	taoGiaoDien(c)
	RunService.Heartbeat:Connect(capNhat)
	-- máy tính: phím J đội / tháo mũ; Q đóng bảng
	UserInputService.InputBegan:Connect(function(input: InputObject, daXuLy: boolean)
		if daXuLy then
			return
		end
		if input.KeyCode == Enum.KeyCode.J then
			gui("DoiMu")
		elseif input.KeyCode == Enum.KeyCode.Q and moBang then
			dong()
		end
	end)
	for _, ten in { "DoShipper", "MuDung", "DoiMu", "TuiKhanLanh", "TuiSamSet", "KhanChoDen", "SamSetDen" } do
		nguoiChoi:GetAttributeChangedSignal(ten):Connect(function()
			if moBang then
				veBang()
			end
		end)
	end
	-- nút 🎒 (Client/NangLuong) mở / đóng bảng "Túi đồ"; đứng ở cửa hàng thì mua được luôn
	if c.GD then
		c.GD.moTuiDo = function()
			if moBang then
				dong()
			else
				mo(false, "nhanh") -- túi đồ của mình (cửa hàng chỉ mở bằng nút "⛑️ Cửa hàng đồ shipper" [E])
			end
		end
	end
	task.spawn(function()
		local r = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("DoShipper", 120) :: RemoteEvent?
		if not r then
			return
		end
		remote = r
		r.OnClientEvent:Connect(function(loai: any, d: any)
			if loai == "DaMua" and typeof(d) == "table" then
				if d.mu then
					nhac(string.format("🛒 Đã mua %s%s", tostring(d.ten), if d.doi then "" else " · mũ đang treo ở tay lái, bấm ⛑️ để đội"))
				else
					nhac(string.format("🛒 Đã mua %s · còn %d %s", tostring(d.ten), tonumber(d.con) or 0, tostring(d.donVi or "")))
				end
			elseif (loai == "Loi" or loai == "Nhac") and typeof(d) == "string" then
				nhac((if loai == "Loi" then "⚠️ " else "") .. d)
			end
		end)
	end)
end

return DoShipper
