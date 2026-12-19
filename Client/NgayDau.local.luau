--!strict
-- NgayDau (LocalScript, StarterPlayer/StarterPlayerScripts/Client) — bước 5.2 "Ngày đầu đi ship", CHỈ HIỂN THỊ
-- Khung thoại Anh Mười + dòng "🎯 việc cần làm" + mô hình Anh Mười (khối thô, CHỈ MÁY MÌNH THẤY) đứng ở chỗ cần tới.
-- Server (ServerModules/NgayDauService) giữ bước và tự kiểm tra điều kiện; máy này chỉ gửi ý định:
--   ("San") lúc mở xong giao diện · ("TiepTuc", soBuoc) đọc xong lời thoại · ("BoQua") bỏ qua hướng dẫn
--   ("BoQuaBuoc", soBuoc) để lúc khác (chỉ bước ra quán trà đá).
-- Chạy độc lập (LocalScript riêng như DenGiaoThong), không cần sửa Client/LaiThuXe.
-- Người chơi đã xong / bỏ qua hướng dẫn: server trả "Xong" → script tự tắt, không vẽ gì.
-- Sửa 18/12 (#152, anh chọn "Bong bóng + giữ nút"): Anh Mười đứng gần (≤ 45 studs) thì lời thoại hiện bằng bong bóng
-- trên đầu Anh Mười (Client/BongThoai); khung trên màn hình chỉ còn tên · bước · 🎯 việc cần làm và các nút.
-- Anh Mười ở xa (đang chờ ở chỗ cần tới) thì lời vẫn hiện trong khung như cũ.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local DonVi = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DonVi") :: ModuleScript) :: any
local CauThoai = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CauThoai") :: ModuleScript) :: any
local BongThoai = require(script.Parent:WaitForChild("BongThoai") :: ModuleScript) :: any -- #152

local nguoiChoi = Players.LocalPlayer
local R = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("NgayDau", 60) :: RemoteEvent?
if not R then
	warn("[NgayDau] Không thấy Remotes/NgayDau (server chưa bật NgayDauService?)")
	return
end
local remote = R :: RemoteEvent

local MAU = {
	nen = Color3.fromRGB(22, 24, 30), vien = Color3.fromRGB(255, 196, 60), trang = Color3.new(1, 1, 1),
	mo = Color3.fromRGB(180, 186, 196), xanh = Color3.fromRGB(46, 160, 90), xam = Color3.fromRGB(70, 74, 84),
	vang = Color3.fromRGB(255, 205, 80),
}

-- ===================== GIAO DIỆN =====================
local gui = Instance.new("ScreenGui")
gui.Name = "NgayDau"
gui.ResetOnSpawn = false
gui.DisplayOrder = 6 -- trên giao diện lái (LaiThuXe), dưới các bảng toàn màn hình
gui.IgnoreGuiInset = false
gui.Enabled = false
gui.Parent = nguoiChoi:WaitForChild("PlayerGui")

local function bo(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end
local function chu(ten: string, cha: Instance, co: number, mau: Color3, dam: boolean): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = ten
	t.BackgroundTransparency = 1
	t.Font = if dam then Enum.Font.GothamBold else Enum.Font.GothamMedium
	t.TextSize = co
	t.TextColor3 = mau
	t.TextWrapped = true
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextYAlignment = Enum.TextYAlignment.Top
	t.AutomaticSize = Enum.AutomaticSize.Y
	t.Size = UDim2.new(1, 0, 0, 0)
	t.Text = ""
	t.Parent = cha
	return t
end
local function nut(ten: string, cha: Instance, chuNut: string, mau: Color3, rong: number): TextButton
	local b = Instance.new("TextButton")
	b.Name = ten
	b.AutoButtonColor = true
	b.BackgroundColor3 = mau
	b.Font = Enum.Font.GothamBold
	b.TextSize = 15
	b.TextColor3 = MAU.trang
	b.Text = chuNut
	b.Size = UDim2.fromOffset(rong, 34)
	bo(b, 8)
	b.Parent = cha
	return b
end

-- khung chính: giữa trên, dưới biển chỉ đường (biển chỉ đường của LaiThuXe ở y = 8)
local khung = Instance.new("Frame")
khung.Name = "Khung"
khung.AnchorPoint = Vector2.new(0.5, 0)
khung.Position = UDim2.new(0.5, 0, 0, 78)
khung.Size = UDim2.new(1, -24, 0, 0)
khung.AutomaticSize = Enum.AutomaticSize.Y
khung.BackgroundColor3 = MAU.nen
khung.BackgroundTransparency = 0.08
khung.Parent = gui
bo(khung, 12)
local gioiHan = Instance.new("UISizeConstraint")
gioiHan.MaxSize = Vector2.new(440, math.huge)
gioiHan.Parent = khung
local vien = Instance.new("UIStroke")
vien.Color = MAU.vien
vien.Thickness = 2
vien.Transparency = 0.2
vien.Parent = khung
local dem = Instance.new("UIPadding")
dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
dem.Parent = khung
local xep = Instance.new("UIListLayout")
xep.SortOrder = Enum.SortOrder.LayoutOrder
xep.Padding = UDim.new(0, 6)
xep.Parent = khung

-- dòng đầu: tên Anh Mười · bước · nút Bỏ qua
local dau = Instance.new("Frame")
dau.Name = "Dau"
dau.BackgroundTransparency = 1
dau.Size = UDim2.new(1, 0, 0, 26)
dau.LayoutOrder = 1
dau.Parent = khung
local ten = chu("Ten", dau, 16, MAU.vang, true)
ten.AutomaticSize = Enum.AutomaticSize.None
ten.Size = UDim2.new(1, -120, 1, 0)
ten.TextYAlignment = Enum.TextYAlignment.Center
ten.Text = CauThoai.Ten("ANH_MUOI")
local nutBoQua = nut("BoQua", dau, "⏭ Bỏ qua", MAU.xam, 110)
nutBoQua.AnchorPoint = Vector2.new(1, 0.5)
nutBoQua.Position = UDim2.new(1, 0, 0.5, 0)
nutBoQua.Size = UDim2.fromOffset(110, 26)
nutBoQua.TextSize = 13

local loiThoai = chu("LoiThoai", khung, 16, MAU.trang, false)
loiThoai.LayoutOrder = 2
local viecLam = chu("Viec", khung, 15, MAU.vang, true)
viecLam.LayoutOrder = 3
local nhacNho = chu("Nhac", khung, 14, MAU.mo, false)
nhacNho.LayoutOrder = 4
nhacNho.Visible = false

-- hàng nút cuối: Tiếp ▶ · Để lúc khác · 💬 đọc lại
local hangNut = Instance.new("Frame")
hangNut.Name = "HangNut"
hangNut.BackgroundTransparency = 1
hangNut.Size = UDim2.new(1, 0, 0, 34)
hangNut.LayoutOrder = 5
hangNut.Parent = khung
local xepNut = Instance.new("UIListLayout")
xepNut.FillDirection = Enum.FillDirection.Horizontal
xepNut.HorizontalAlignment = Enum.HorizontalAlignment.Right
xepNut.SortOrder = Enum.SortOrder.LayoutOrder
xepNut.Padding = UDim.new(0, 8)
xepNut.Parent = hangNut
local nutDocLai = nut("DocLai", hangNut, "💬 Đọc lại", MAU.xam, 110)
nutDocLai.LayoutOrder = 1
local nutDeSau = nut("DeSau", hangNut, "Để lúc khác ⏭", MAU.xam, 140)
nutDeSau.LayoutOrder = 2
local nutTiep = nut("Tiep", hangNut, "Tiếp ▶", MAU.xanh, 110)
nutTiep.LayoutOrder = 3

-- ===================== ANH MƯỜI (khối thô, chỉ máy mình) =====================
local DA = Color3.fromRGB(214, 170, 130)
local anhMuoi: Model? = nil
local goc = CFrame.new() -- chân Anh Mười (mặt đất), mặt quay về −Z
local daDoDat = false -- đã dò được mặt đất chưa (chỗ xa có thể chưa tải nhà / đường)
local viTriDich: Vector3? = nil -- chỗ cần đứng (Y = 0)
local tayPhai: BasePart? = nil
local nhanKc: TextLabel? = nil
local phanGoc: { [BasePart]: CFrame } = {}
local kcAnhMuoi = math.huge -- studs từ mình tới Anh Mười (vòng cập nhật ghi)
local bongAM: any = nil -- #152: bong bóng lời Anh Mười

local function khoi(m: Model, tenK: string, kt: Vector3, cf: CFrame, mau: Color3)
	local p = Instance.new("Part")
	p.Name = tenK
	p.Size = kt
	p.Color = mau
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.CFrame = cf
	p.Parent = m
	phanGoc[p] = cf
	return p
end

local function taoAnhMuoi(): Model
	local m = Instance.new("Model")
	m.Name = "NgayDau_AnhMuoi"
	local ao = Color3.fromRGB(60, 95, 150) -- áo khoác xanh dương, không theo màu hãng xe công nghệ nào
	local quan = Color3.fromRGB(45, 45, 52)
	for k, x in { -0.4, 0.4 } do
		khoi(m, "Chan" .. k, Vector3.new(0.7, 2.0, 0.7), CFrame.new(x, 1.0, 0), quan)
	end
	khoi(m, "Than", Vector3.new(1.6, 2.0, 0.9), CFrame.new(0, 3.0, 0), ao)
	local dauK = khoi(m, "Dau", Vector3.new(1.1, 1.1, 1.1), CFrame.new(0, 4.6, 0), DA)
	khoi(m, "Mu", Vector3.new(1.25, 0.55, 1.25), CFrame.new(0, 5.3, 0), Color3.fromRGB(245, 245, 245)) -- mũ bảo hiểm trắng
	khoi(m, "TayTrai", Vector3.new(0.5, 1.9, 0.5), CFrame.new(-1.05, 3.0, 0), ao)
	tayPhai = khoi(m, "TayPhai", Vector3.new(0.5, 1.9, 0.5), CFrame.new(1.05, 3.0, 0), ao)
	m.PrimaryPart = dauK
	local bb = Instance.new("BillboardGui")
	bb.Name = "Nhan"
	bb.AlwaysOnTop = true
	bb.Size = UDim2.fromOffset(170, 46)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 1.9, 0)
	bb.MaxDistance = 100000
	bb.LightInfluence = 0
	bb.Adornee = dauK
	local t = Instance.new("TextLabel")
	t.BackgroundColor3 = MAU.nen
	t.BackgroundTransparency = 0.25
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextSize = 14
	t.TextColor3 = MAU.vang
	t.Text = CauThoai.Ten("ANH_MUOI")
	t.Parent = bb
	bo(t, 8)
	bb.Parent = dauK
	nhanKc = t
	m.Parent = workspace
	return m
end

-- đặt toàn bộ khối theo CFrame chân (giữ hình dáng gốc)
local function datGoc(cf: CFrame, vay: number)
	goc = cf
	for p, cfGoc in phanGoc do
		if p == tayPhai and vay ~= 0 then
			-- vẫy tay: xoay quanh vai
			local vai = CFrame.new(1.05, 3.9, 0)
			p.CFrame = cf * vai * CFrame.Angles(0, 0, math.rad(150 + 20 * vay)) * CFrame.new(0, -0.95, 0)
		else
			p.CFrame = cf * cfGoc
		end
	end
end

local thamSoDat = RaycastParams.new()
thamSoDat.FilterType = Enum.RaycastFilterType.Exclude
thamSoDat.RespectCanCollide = true -- sửa 13/12: bỏ qua khối không va chạm (ô che quán trà đá ở cao ≈ 7 studs, vùng sáng đèn) → Anh Mười không đứng trên ô
local function doDat(x: number, z: number): number?
	local loai: { Instance } = {}
	if anhMuoi then
		table.insert(loai, anhMuoi)
	end
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(loai, p.Character)
		end
	end
	thamSoDat.FilterDescendantsInstances = loai
	-- dò từ thấp (y = 12) xuống: không đứng lên mái che cây xăng / ô quán trà đá
	local kq = workspace:Raycast(Vector3.new(x, 12, z), Vector3.new(0, -40, 0), thamSoDat)
	return if kq then kq.Position.Y else nil
end

local function hrp(): BasePart?
	local nv = nguoiChoi.Character
	return nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function anAnhMuoi()
	if anhMuoi then
		anhMuoi.Parent = nil
	end
	viTriDich = nil
	kcAnhMuoi = math.huge
end

-- vt = Vector3 (chỗ cần đứng) · nil = đứng trước mặt người chơi (bước đầu, ở sân nhà trọ) · "An" = ẩn
local function datAnhMuoi(vt: any)
	if vt == "An" then
		anAnhMuoi()
		return
	end
	if not anhMuoi then
		anhMuoi = taoAnhMuoi()
	end
	local m = anhMuoi :: Model
	m.Parent = workspace
	if typeof(vt) == "Vector3" then
		if viTriDich and (viTriDich - vt).Magnitude < 1 then
			return -- vẫn chỗ cũ
		end
		viTriDich = vt
		local y = doDat(vt.X, vt.Z)
		daDoDat = y ~= nil
		datGoc(CFrame.new(vt.X, y or 4.05, vt.Z), 0)
	elseif viTriDich == nil and not daDoDat then
		-- chưa đặt lần nào: đứng cách người chơi 7 studs (≈ 2 m) phía trước, quay mặt về người chơi
		local h = hrp()
		if h then
			local p = (h.CFrame * CFrame.new(0, 0, -7)).Position
			local y = doDat(p.X, p.Z)
			daDoDat = y ~= nil
			local chan = Vector3.new(p.X, y or (h.Position.Y - 3), p.Z)
			datGoc(CFrame.lookAt(chan, Vector3.new(h.Position.X, chan.Y, h.Position.Z)), 0)
			viTriDich = Vector3.new(p.X, 0, p.Z)
		end
	end
end

-- ===================== TRẠNG THÁI HƯỚNG DẪN =====================
type Goi = { so: number, tong: number, ma: string, loai: string, trang: { string }, viec: string, viTri: any, choBoQuaBuoc: boolean }
local goi: Goi? = nil
local trangSo = 1
local daDocXong = false -- đã đọc hết các trang của bước "Viec" → thu gọn chỉ còn dòng 🎯
local choServer = false -- đã gửi "TiepTuc", chờ server gửi bước mới
local xacNhanBoQuaDen = 0
local daXong = false

-- #152: Anh Mười đứng gần thì nói bằng bong bóng trên đầu, ở xa thì lời hiện trong khung
local GAN_NOI = 45
-- Sửa 19/12 (anh báo khung che bong bóng): lúc Anh Mười đang nói bằng bong bóng, khung thu gọn còn 1 hàng nút
-- (⏭ Bỏ qua · Để lúc khác · Tiếp ▶) và xuống đáy màn hình, dưới nút hành động chung (Client/HanhDong ở đáy −106);
-- đọc xong / Anh Mười ở xa thì khung về chỗ cũ (giữa trên) như trước.
local dangGon = false
local function datKhungGon(gon: boolean)
	if gon == dangGon then
		return
	end
	dangGon = gon
	if gon then
		khung.AnchorPoint = Vector2.new(0.5, 1)
		khung.Position = UDim2.new(0.5, 0, 1, -8)
		dau.Visible = false
		nutBoQua.LayoutOrder = 0
		nutBoQua.Size = UDim2.fromOffset(110, 34)
		nutBoQua.Parent = hangNut
	else
		khung.AnchorPoint = Vector2.new(0.5, 0)
		khung.Position = UDim2.new(0.5, 0, 0, 78)
		dau.Visible = true
		nutBoQua.Parent = dau
		nutBoQua.AnchorPoint = Vector2.new(1, 0.5)
		nutBoQua.Position = UDim2.new(1, 0, 0.5, 0)
		nutBoQua.Size = UDim2.fromOffset(110, 26)
	end
end

local function capNhatLoi()
	local g = goi
	local conTrang = g ~= nil and not daXong and #g.trang > 0 and not daDocXong
	local m = anhMuoi
	local dau = if m and m.Parent then BongThoai.TimDau(m) else nil
	local gan = conTrang and dau ~= nil and kcAnhMuoi < GAN_NOI
	if gan and g and dau then
		local cau = g.trang[math.clamp(trangSo, 1, #g.trang)]
		bongAM = bongAM or BongThoai.Tao("BongThoaiAnhMuoi", 280)
		if not BongThoai.DangHien(bongAM) or bongAM.chu.Text ~= cau then
			BongThoai.Noi(bongAM, dau, CauThoai.Ten("ANH_MUOI"), cau, 0) -- hiện tới khi bấm Tiếp
		end
	elseif bongAM and BongThoai.DangHien(bongAM) then
		BongThoai.Tat(bongAM)
	end
	loiThoai.Visible = conTrang and not gan
	datKhungGon(gan)
	if gan then
		viecLam.Visible = false -- 🎯 hiện lại khi đọc xong (khung về chỗ cũ)
	elseif g then
		viecLam.Visible = g.loai == "Viec" and g.viec ~= ""
	end
	local nk = nhanKc
	local bbTen = nk and nk.Parent
	if bbTen and bbTen:IsA("BillboardGui") then
		bbTen.Enabled = not gan -- đang nói bằng bong bóng thì ẩn nhãn tên (bong bóng đã ghi tên)
	end
end

local function veLai()
	local g = goi
	if not g or daXong then
		gui.Enabled = false
		capNhatLoi()
		return
	end
	gui.Enabled = true
	ten.Text = string.format("%s  ·  %d/%d", CauThoai.Ten("ANH_MUOI"), g.so, g.tong)
	local conTrang = #g.trang > 0 and not daDocXong
	loiThoai.Visible = conTrang
	if conTrang then
		loiThoai.Text = g.trang[math.clamp(trangSo, 1, #g.trang)]
	end
	viecLam.Visible = g.loai == "Viec" and g.viec ~= ""
	viecLam.Text = "🎯 " .. g.viec
	nutTiep.Visible = conTrang
	nutTiep.Text = if choServer then "…" else "Tiếp ▶"
	nutTiep.Active = not choServer
	nutDocLai.Visible = g.loai == "Viec" and daDocXong and #g.trang > 0
	nutDeSau.Visible = g.choBoQuaBuoc == true
	hangNut.Visible = nutTiep.Visible or nutDocLai.Visible or nutDeSau.Visible
	if os.clock() > xacNhanBoQuaDen then
		nutBoQua.Text = "⏭ Bỏ qua"
	end
	capNhatLoi()
end

local maNhac = 0
local function nhac(noiDung: string, giay: number)
	maNhac += 1
	local ma = maNhac
	nhacNho.Text = noiDung
	nhacNho.Visible = true
	if goi == nil then
		gui.Enabled = true -- vd câu chào cuối khi đã xong
	end
	task.delay(giay, function()
		if maNhac == ma then
			nhacNho.Visible = false
			if goi == nil then
				gui.Enabled = false
			end
		end
	end)
end

local function bamTiep()
	local g = goi
	if not g or choServer or daDocXong then
		return
	end
	if trangSo < #g.trang then
		trangSo += 1
	elseif g.loai == "Thoai" then
		choServer = true
		remote:FireServer("TiepTuc", g.so)
		task.delay(3, function() -- server không trả lời (mạng chậm): cho bấm lại
			if goi == g and choServer then
				choServer = false
				veLai()
			end
		end)
	else
		daDocXong = true -- bước "Viec": đọc xong thì thu gọn, chỉ còn dòng 🎯
	end
	veLai()
end

nutTiep.Activated:Connect(bamTiep)
nutDocLai.Activated:Connect(function()
	daDocXong = false
	trangSo = 1
	veLai()
end)
nutDeSau.Activated:Connect(function()
	local g = goi
	if g and g.choBoQuaBuoc then
		remote:FireServer("BoQuaBuoc", g.so)
	end
end)
nutBoQua.Activated:Connect(function()
	if os.clock() <= xacNhanBoQuaDen then
		remote:FireServer("BoQua")
		return
	end
	xacNhanBoQuaDen = os.clock() + 4
	nutBoQua.Text = "Bấm lần nữa"
	task.delay(4.1, veLai)
end)
-- máy tính: Enter = Tiếp
UserInputService.InputBegan:Connect(function(input: InputObject, daXuLy: boolean)
	if daXuLy or not gui.Enabled then
		return
	end
	if input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter then
		bamTiep()
	end
end)

remote.OnClientEvent:Connect(function(lenh: any, a: any)
	if lenh == "Buoc" and typeof(a) == "table" then
		local g = a :: Goi
		local cu = goi
		goi = g
		choServer = false
		if not cu or cu.so ~= g.so then
			trangSo = 1
			daDocXong = #g.trang == 0
		end
		datAnhMuoi(g.viTri)
		veLai()
	elseif lenh == "Nhac" and typeof(a) == "string" then
		nhac(a, 4)
	elseif lenh == "Xong" then
		local coHuongDan = goi ~= nil
		goi = nil
		daXong = true
		if bongAM then
			BongThoai.Tat(bongAM)
		end
		anAnhMuoi()
		if anhMuoi then
			anhMuoi:Destroy()
			anhMuoi = nil
		end
		gui.Enabled = false
		if coHuongDan then
			-- hiện 1 dòng chào cuối trong 5 giây rồi bỏ hẳn giao diện
			loiThoai.Visible, viecLam.Visible, hangNut.Visible = false, false, false
			ten.Text = CauThoai.Ten("ANH_MUOI")
			nhac(if a == true then "Đã bỏ qua phần hướng dẫn. Có gì cứ ra quán trà đá tìm anh nhé!"
				else "🎉 Xong ngày đầu đi ship! Chúc em chạy đơn thuận lợi.", 5)
			task.delay(5.2, function()
				gui:Destroy()
			end)
		else
			gui:Destroy()
		end
	end
end)

-- ===================== VÒNG CẬP NHẬT: khoảng cách, quay mặt, vẫy tay =====================
local tichLuy = 0
RunService.Heartbeat:Connect(function(dt: number)
	local m = anhMuoi
	if not m or not m.Parent then
		return
	end
	tichLuy += dt
	if tichLuy < 0.1 then
		return
	end
	tichLuy = 0
	local h = hrp()
	if not h then
		return
	end
	local chan = goc.Position
	-- chỗ xa có thể chưa tải mặt đất lúc đặt: dò lại khi đã tới gần
	if not daDoDat and viTriDich then
		local kcNgang = Vector2.new(h.Position.X - chan.X, h.Position.Z - chan.Z).Magnitude
		if kcNgang < 600 then
			local y = doDat(chan.X, chan.Z)
			if y then
				daDoDat = true
				chan = Vector3.new(chan.X, y, chan.Z)
			end
		end
	end
	local kc = (h.Position - chan).Magnitude
	kcAnhMuoi = kc
	capNhatLoi()
	local nhin = Vector3.new(h.Position.X, chan.Y, h.Position.Z)
	local cf = if (nhin - chan).Magnitude > 0.5 then CFrame.lookAt(chan, nhin) else CFrame.new(chan) * goc.Rotation
	local g = goi
	local vay = 0
	if kc < 40 and g and g.loai == "Thoai" then
		vay = math.sin(os.clock() * 6) -- đang nói chuyện: vẫy tay
	elseif kc > 40 and kc < 400 then
		vay = math.sin(os.clock() * 6) * 0.6 -- đang chờ mình tới: vẫy gọi
	end
	datGoc(cf, vay)
	local nk = nhanKc
	if nk then
		nk.Text = if kc > 25 then string.format("%s · %s", CauThoai.Ten("ANH_MUOI"), DonVi.DinhDangKhoangCach(kc))
			else CauThoai.Ten("ANH_MUOI")
	end
end)

-- ===================== XIN BƯỚC HIỆN TẠI =====================
-- server gửi bước khi hồ sơ mở xong; gửi "San" thêm để chắc chắn (vd script này chạy sau lúc server gửi)
task.spawn(function()
	for _ = 1, 3 do
		if goi or daXong then
			break
		end
		remote:FireServer("San")
		task.wait(5)
	end
end)
