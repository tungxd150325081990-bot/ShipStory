--!strict
-- SoTay (LocalScript, StarterPlayer/StarterPlayerScripts/Client) — bước 5.3, CHỈ HIỂN THỊ
-- Nút 📒 (góc dưới phải, cạnh ⛑️) mở bảng "Sổ tay shipper" có 4 thẻ:
--   🎯 Nhiệm vụ (3 ngày + 3 tuần + cột mốc) · 🎁 Hộp quà (Hộp Quà Chăm Chỉ, tỉ lệ công khai) · 🏅 Huy hiệu · 📒 Sổ tay (40 trang = 40 món)
-- Server (ServerModules/NhiemVuService) đếm, cộng điểm, mở hộp. Máy này chỉ gửi ý định qua Remotes/SoTay:
--   ("Xem") lúc mở bảng · ("Dong") lúc đóng · ("MoHop") · ("DungDo", "Tem" | "Coi", ma | "")
-- Thông báo ngắn ("Bao") hiện ở giữa dưới màn hình kể cả khi bảng đóng.
-- Chạy độc lập (LocalScript riêng như NgayDau), không cần sửa Client/LaiThuXe.
-- Hộp Quà Chăm Chỉ là hộp quà xanh 🎁 trả bằng điểm làm nhiệm vụ: KHÁC hẳn Túi mù (Robux) — không dùng dấu "?" ở đây.
-- 5.5: thẻ chi tiết trang có mô hình 3D của món (Shared/IconHang) quay chậm; trang chưa mở chỉ hiện bóng đen.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MonHang = require(Shared:WaitForChild("MonHang") :: ModuleScript) :: any
local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any
local NhiemVuChung = require(Shared:WaitForChild("NhiemVuChung") :: ModuleScript) :: any
local IconHang = require(Shared:WaitForChild("IconHang") :: ModuleScript) :: any -- 5.5: icon 3D món hàng

local nguoiChoi = Players.LocalPlayer
local R = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SoTay", 60) :: RemoteEvent?
if not R then
	warn("[SoTay] Không thấy Remotes/SoTay (server chưa bật NhiemVuService?)")
	return
end
local remote = R :: RemoteEvent

local MAU = {
	nen = Color3.fromRGB(22, 24, 30), the = Color3.fromRGB(34, 37, 46), vien = Color3.fromRGB(255, 196, 60),
	trang = Color3.new(1, 1, 1), mo = Color3.fromRGB(180, 186, 196), xanh = Color3.fromRGB(46, 160, 90),
	xam = Color3.fromRGB(70, 74, 84), vang = Color3.fromRGB(255, 205, 80), do_ = Color3.fromRGB(220, 60, 60),
	hop = Color3.fromRGB(38, 120, 70), -- màu Hộp Quà Chăm Chỉ (xanh lá, khác hẳn Túi mù)
}

-- ===================== HÀM VẼ =====================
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
local function nut(ten: string, cha: Instance, chuNut: string, mau: Color3, rong: number, cao: number?): TextButton
	local b = Instance.new("TextButton")
	b.Name = ten
	b.AutoButtonColor = true
	b.BackgroundColor3 = mau
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextColor3 = MAU.trang
	b.Text = chuNut
	b.Size = UDim2.fromOffset(rong, cao or 32)
	bo(b, 8)
	b.Parent = cha
	return b
end
local function xepDoc(cha: Instance, cach: number): UIListLayout
	local x = Instance.new("UIListLayout")
	x.SortOrder = Enum.SortOrder.LayoutOrder
	x.Padding = UDim.new(0, cach)
	x.Parent = cha
	return x
end
local function dem(o: Instance, n: number)
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight, p.PaddingTop, p.PaddingBottom = UDim.new(0, n), UDim.new(0, n), UDim.new(0, n), UDim.new(0, n)
	p.Parent = o
end
-- một thẻ (khung nền tối hơn, tự cao theo nội dung)
local function the(cha: Instance, thuTu: number): Frame
	local f = Instance.new("Frame")
	f.BackgroundColor3 = MAU.the
	f.Size = UDim2.new(1, 0, 0, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.LayoutOrder = thuTu
	f.Parent = cha
	bo(f, 10)
	dem(f, 10)
	xepDoc(f, 4)
	return f
end
-- thanh tiến độ
local function thanh(cha: Instance, tiLe: number, mau: Color3, thuTu: number)
	local nen = Instance.new("Frame")
	nen.BackgroundColor3 = MAU.xam
	nen.Size = UDim2.new(1, 0, 0, 8)
	nen.LayoutOrder = thuTu
	nen.Parent = cha
	bo(nen, 4)
	local day = Instance.new("Frame")
	day.BackgroundColor3 = mau
	day.BorderSizePixel = 0
	day.Size = UDim2.new(math.clamp(tiLe, 0, 1), 0, 1, 0)
	day.Parent = nen
	bo(day, 4)
end
local function soDep(n: number): string
	if n ~= math.floor(n) then
		return string.format("%.1f", n)
	end
	return tostring(n)
end

-- ===================== KHUNG =====================
local gui = Instance.new("ScreenGui")
gui.Name = "SoTay"
gui.ResetOnSpawn = false
gui.DisplayOrder = 7 -- trên NgayDau (6) để bảng không bị khung thoại che
gui.Parent = nguoiChoi:WaitForChild("PlayerGui")

-- nút 📒: hàng nút 44px góc dưới phải (còi −12, ⏏ −64, 🎒 −116, ⛑️ −168) → 📒 ở −220
local nutMo = Instance.new("TextButton")
nutMo.Name = "NutSoTay"
nutMo.AnchorPoint = Vector2.new(1, 1)
nutMo.Position = UDim2.new(1, -220, 1, -12)
nutMo.Size = UDim2.fromOffset(44, 44)
nutMo.BackgroundColor3 = MAU.nen
nutMo.BackgroundTransparency = 0.15
nutMo.Text = "📒"
nutMo.TextSize = 22
nutMo.Font = Enum.Font.GothamBold
nutMo.TextColor3 = MAU.trang
nutMo.Parent = gui
bo(nutMo, 10)
local cham = Instance.new("Frame") -- chấm đỏ: đủ điểm mở hộp
cham.Name = "Cham"
cham.AnchorPoint = Vector2.new(0.5, 0.5)
cham.Position = UDim2.new(1, -4, 0, 4)
cham.Size = UDim2.fromOffset(12, 12)
cham.BackgroundColor3 = MAU.do_
cham.Visible = false
cham.Parent = nutMo
bo(cham, 6)
-- Sửa 14/12 (anh thử trên điện thoại: nút 📒 đè lên bảng nhà xe): khi các bảng dưới màn hình đang mở
--   (nhà xe, cửa hàng xe, chợ xe cũ, đồ shipper, trà đá) thì ẩn nút 📒, đóng bảng là hiện lại
local BANG_CHE: { [string]: boolean } = {
	BangNhaXe = true, BangCuaHangXe = true, BangChoXeCu = true, BangDoShipper = true, BangTraDa = true,
}
local bangDangMo: { [GuiObject]: boolean } = {}
local function theoDoiBang(o: Instance)
	if not (o:IsA("GuiObject") and BANG_CHE[o.Name]) then
		return
	end
	local g = o :: GuiObject
	local function xet()
		bangDangMo[g] = if g.Visible and g.Parent ~= nil then true else nil
		nutMo.Visible = next(bangDangMo) == nil
	end
	g:GetPropertyChangedSignal("Visible"):Connect(xet)
	g.AncestryChanged:Connect(xet)
	xet()
end
do
	local playerGui = nguoiChoi:WaitForChild("PlayerGui")
	for _, o in playerGui:GetDescendants() do
		theoDoiBang(o)
	end
	playerGui.DescendantAdded:Connect(theoDoiBang)
end

local bang = Instance.new("Frame")
bang.Name = "Bang"
bang.AnchorPoint = Vector2.new(0.5, 0.5)
bang.Position = UDim2.fromScale(0.5, 0.5)
bang.Size = UDim2.fromScale(0.92, 0.8)
bang.BackgroundColor3 = MAU.nen
bang.BackgroundTransparency = 0.04
bang.Visible = false
bang.Active = true
bang.Parent = gui
bo(bang, 14)
local gh = Instance.new("UISizeConstraint")
gh.MaxSize = Vector2.new(460, 540)
gh.Parent = bang
local vienBang = Instance.new("UIStroke")
vienBang.Color = MAU.vien
vienBang.Thickness = 2
vienBang.Transparency = 0.2
vienBang.Parent = bang

-- đầu bảng
local tieuDe = chu("TieuDe", bang, 18, MAU.vang, true)
tieuDe.AutomaticSize = Enum.AutomaticSize.None
tieuDe.Position = UDim2.fromOffset(14, 12)
tieuDe.Size = UDim2.new(1, -70, 0, 22)
tieuDe.Text = "📒 Sổ tay shipper"
local dongDiem = chu("Diem", bang, 14, MAU.trang, false)
dongDiem.AutomaticSize = Enum.AutomaticSize.None
dongDiem.Position = UDim2.fromOffset(14, 36)
dongDiem.Size = UDim2.new(1, -70, 0, 18)
local nutDong = nut("Dong", bang, "×", MAU.xam, 36, 36)
nutDong.AnchorPoint = Vector2.new(1, 0)
nutDong.Position = UDim2.new(1, -10, 0, 10)
nutDong.TextSize = 18

-- hàng thẻ
local hangThe = Instance.new("Frame")
hangThe.Name = "HangThe"
hangThe.BackgroundTransparency = 1
hangThe.Position = UDim2.fromOffset(10, 62)
hangThe.Size = UDim2.new(1, -20, 0, 34)
hangThe.Parent = bang
local xepThe = Instance.new("UIListLayout")
xepThe.FillDirection = Enum.FillDirection.Horizontal
xepThe.SortOrder = Enum.SortOrder.LayoutOrder
xepThe.Padding = UDim.new(0, 6)
xepThe.Parent = hangThe
local THE = {
	{ ma = "NhiemVu", chu = "🎯 Nhiệm vụ" }, { ma = "Hop", chu = "🎁 Hộp quà" },
	{ ma = "HuyHieu", chu = "🏅 Huy hiệu" }, { ma = "SoTay", chu = "📒 Sổ tay" },
}
local nutThe: { [string]: TextButton } = {}
for i, t in THE do
	local b = nut("The" .. t.ma, hangThe, t.chu, MAU.xam, 0, 34)
	b.Size = UDim2.new(0.25, -5, 1, 0)
	b.TextSize = 13
	b.TextScaled = false
	b.LayoutOrder = i
	nutThe[t.ma] = b
end

-- thân bảng cuộn
local than = Instance.new("ScrollingFrame")
than.Name = "Than"
than.BackgroundTransparency = 1
than.BorderSizePixel = 0
than.Position = UDim2.fromOffset(10, 104)
than.Size = UDim2.new(1, -20, 1, -114)
than.CanvasSize = UDim2.new()
than.AutomaticCanvasSize = Enum.AutomaticSize.Y
than.ScrollBarThickness = 6
than.ScrollingDirection = Enum.ScrollingDirection.Y
than.Parent = bang

-- thông báo ngắn (trên nút hành động của LaiThuXe ở y = −106)
local khungBao = Instance.new("TextLabel")
khungBao.Name = "Bao"
khungBao.AnchorPoint = Vector2.new(0.5, 1)
khungBao.Position = UDim2.new(0.5, 0, 1, -170)
khungBao.Size = UDim2.new(0.9, 0, 0, 0)
khungBao.AutomaticSize = Enum.AutomaticSize.Y
khungBao.BackgroundColor3 = MAU.nen
khungBao.BackgroundTransparency = 0.1
khungBao.TextColor3 = MAU.trang
khungBao.Font = Enum.Font.GothamBold
khungBao.TextSize = 15
khungBao.TextWrapped = true
khungBao.Visible = false
khungBao.Parent = gui
bo(khungBao, 10)
dem(khungBao, 8)
local ghBao = Instance.new("UISizeConstraint")
ghBao.MaxSize = Vector2.new(420, math.huge)
ghBao.Parent = khungBao
local vienBao = Instance.new("UIStroke")
vienBao.Color = MAU.vien
vienBao.Transparency = 0.3
vienBao.Parent = khungBao

local hangBao: { string } = {}
local dangBao = false
local function hienBao(chuBao: string)
	table.insert(hangBao, chuBao)
	if #hangBao > 6 then
		table.remove(hangBao, 1)
	end
	if dangBao then
		return
	end
	dangBao = true
	task.spawn(function()
		while #hangBao > 0 do
			khungBao.Text = table.remove(hangBao, 1) :: string
			khungBao.Visible = true
			task.wait(3.2)
		end
		khungBao.Visible = false
		dangBao = false
	end)
end

-- ô kết quả mở hộp (giữa bảng)
local ketQua = Instance.new("Frame")
ketQua.Name = "KetQua"
ketQua.AnchorPoint = Vector2.new(0.5, 0.5)
ketQua.Position = UDim2.fromScale(0.5, 0.5)
ketQua.Size = UDim2.new(0.86, 0, 0, 0)
ketQua.AutomaticSize = Enum.AutomaticSize.Y
ketQua.BackgroundColor3 = MAU.hop
ketQua.Visible = false
ketQua.ZIndex = 5
ketQua.Parent = bang
bo(ketQua, 14)
dem(ketQua, 14)
local xepKq = xepDoc(ketQua, 6)
xepKq.HorizontalAlignment = Enum.HorizontalAlignment.Center -- căn giữa nút "Hay quá!"
local kqIcon = chu("Icon", ketQua, 48, MAU.trang, true)
kqIcon.TextXAlignment = Enum.TextXAlignment.Center
kqIcon.ZIndex = 5
local kqTen = chu("Ten", ketQua, 18, MAU.trang, true)
kqTen.TextXAlignment = Enum.TextXAlignment.Center
kqTen.ZIndex = 5
local kqGhiChu = chu("GhiChu", ketQua, 14, MAU.trang, false)
kqGhiChu.TextXAlignment = Enum.TextXAlignment.Center
kqGhiChu.ZIndex = 5
local kqNut = nut("Ok", ketQua, "Hay quá!", MAU.nen, 140, 34)
kqNut.ZIndex = 5
kqNut.MouseButton1Click:Connect(function()
	ketQua.Visible = false
end)

-- ===================== TRẠNG THÁI =====================
local goi: { [string]: any }? = nil
local nhanLuc = os.clock() -- lúc nhận gói (đếm ngược ngày / tuần)
local theDangMo = "NhiemVu"
local trangChon: number? = nil -- số món đang xem ở thẻ Sổ tay
local dongDemNgay: TextLabel? = nil
local dongDemTuan: TextLabel? = nil
local dangMoHop = false

local function capNhatCham()
	local diem = nguoiChoi:GetAttribute("DiemChamChi")
	local con = nguoiChoi:GetAttribute("HopConLai")
	cham.Visible = typeof(diem) == "number" and diem >= NhiemVuChung.GIA_HOP and typeof(con) == "number" and con > 0
end
nguoiChoi:GetAttributeChangedSignal("DiemChamChi"):Connect(capNhatCham)
nguoiChoi:GetAttributeChangedSignal("HopConLai"):Connect(capNhatCham)
capNhatCham()

local function xoaThan()
	for _, c in than:GetChildren() do
		if not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end
	dongDemNgay, dongDemTuan = nil, nil
end
xepDoc(than, 8)

-- ---------- thẻ 🎯 Nhiệm vụ ----------
local function veNhom(tieuDeNhom: string, ds: { any }, thuTu: number): TextLabel
	local f = the(than, thuTu)
	local d = chu("TieuDe", f, 15, MAU.vang, true)
	d.Text = tieuDeNhom
	d.LayoutOrder = 0
	local dongDem = chu("Dem", f, 12, MAU.mo, false)
	dongDem.LayoutOrder = 1
	for i, nv in ds do
		local dong = chu("Nv" .. i, f, 14, if nv.xong then MAU.xanh else MAU.trang, nv.xong)
		dong.LayoutOrder = i * 2
		dong.Text = string.format("%s %s  ·  %s/%s  ·  +%d điểm%s", nv.icon, nv.ten, soDep(math.floor(nv.co * 10) / 10),
			soDep(nv.can), nv.diem, if nv.xong then "  ✅" else "")
		thanh(f, nv.co / math.max(1, nv.can), if nv.xong then MAU.xanh else MAU.vang, i * 2 + 1)
	end
	return dongDem
end

local function veNhiemVu(g: { [string]: any })
	dongDemNgay = veNhom("🎯 Nhiệm vụ hôm nay", g.ngay, 1)
	dongDemTuan = veNhom("📅 Nhiệm vụ tuần này", g.tuan, 2)
	local f = the(than, 3)
	local d = chu("TieuDe", f, 15, MAU.vang, true)
	d.Text = "🏁 Cột mốc (mỗi mốc +" .. NhiemVuChung.DIEM_COT_MOC .. " điểm, chỉ 1 lần)"
	d.LayoutOrder = 0
	for i, m in g.cotMoc do
		local dong = chu("Moc" .. i, f, 14, if m.xong then MAU.xanh else MAU.trang, m.xong)
		dong.LayoutOrder = i
		dong.Text = string.format("%s %s  ·  %s/%s%s", m.icon, m.ten, soDep(m.co), soDep(m.can), if m.xong then "  ✅" else "")
	end
	local chuY = chu("ChuY", than, 12, MAU.mo, false)
	chuY.LayoutOrder = 4
	chuY.Text = "Điểm Chăm Chỉ chỉ có được khi làm nhiệm vụ và đạt cột mốc · không mua bằng tiền hay Robux. "
		.. "Nhiệm vụ đổi lúc 0 giờ (giờ Việt Nam), nhiệm vụ tuần đổi sáng thứ Hai."
end

-- ---------- thẻ 🎁 Hộp quà ----------
local function veHop(g: { [string]: any })
	local f = the(than, 1)
	f.BackgroundColor3 = MAU.hop
	local d = chu("TieuDe", f, 17, MAU.trang, true)
	d.Text = "🎁 Hộp Quà Chăm Chỉ"
	d.LayoutOrder = 0
	local m = chu("MoTa", f, 14, MAU.trang, false)
	m.LayoutOrder = 1
	m.Text = string.format("%d điểm Chăm Chỉ / hộp · không bao giờ ra trùng · còn %d/%d món · đã mở %d hộp",
		g.giaHop, g.conLai, #g.hop, g.soHop)
	local hang = Instance.new("Frame")
	hang.BackgroundTransparency = 1
	hang.Size = UDim2.new(1, 0, 0, 36)
	hang.LayoutOrder = 2
	hang.Parent = f
	local duDiem = g.diem >= g.giaHop and g.conLai > 0
	local nutHop = nut("MoHop", hang, if g.conLai == 0 then "Đã có đủ cả bộ 🎉"
		else string.format("Mở hộp (%d điểm)", g.giaHop), if duDiem then MAU.vien else MAU.xam, 200, 36)
	nutHop.TextColor3 = if duDiem then MAU.nen else MAU.mo
	nutHop.MouseButton1Click:Connect(function()
		if dangMoHop then
			return
		end
		if not duDiem then
			hienBao(if g.conLai == 0 then "🎁 Đã có đủ cả bộ rồi"
				else string.format("🎁 Cần %d điểm Chăm Chỉ (đang có %d) · làm thêm nhiệm vụ nhé", g.giaHop, g.diem))
			return
		end
		dangMoHop = true
		nutHop.Text = "Đang mở…"
		remote:FireServer("MoHop")
		task.delay(3, function()
			dangMoHop = false
		end)
	end)

	-- danh sách quà + tỉ lệ công khai
	local f2 = the(than, 2)
	local d2 = chu("TieuDe", f2, 15, MAU.vang, true)
	d2.Text = "Trong hộp có (tỉ lệ chia đều cho các món chưa có)"
	d2.LayoutOrder = 0
	for i, q in g.hop do
		local dong = Instance.new("Frame")
		dong.BackgroundTransparency = 1
		dong.Size = UDim2.new(1, 0, 0, 30)
		dong.LayoutOrder = i * 2
		dong.Parent = f2
		local t = chu("Ten", dong, 14, if q.co then MAU.trang else MAU.mo, q.co)
		t.AutomaticSize = Enum.AutomaticSize.None
		t.Size = UDim2.new(1, -110, 1, 0)
		t.TextYAlignment = Enum.TextYAlignment.Center
		t.TextWrapped = false
		t.TextTruncate = Enum.TextTruncate.AtEnd
		local loaiTen = NhiemVuChung.TEN_LOAI_QUA[q.loai] or q.loai
		t.Text = string.format("%s %s · %s", q.icon, q.ten, loaiTen)
		local ben = chu("Ben", dong, 13, MAU.mo, false)
		ben.AutomaticSize = Enum.AutomaticSize.None
		ben.AnchorPoint = Vector2.new(1, 0)
		ben.Position = UDim2.new(1, 0, 0, 0)
		ben.Size = UDim2.new(0, 104, 1, 0)
		ben.TextXAlignment = Enum.TextXAlignment.Right
		ben.TextYAlignment = Enum.TextYAlignment.Center
		if not q.co then
			ben.Text = string.format("%s%%", soDep(math.floor(q.tiLe * 10 + 0.5) / 10))
		elseif q.loai == "Xe" then
			ben.Text = if q.khoa then "🔒 chưa lái được" else "✅ trong gara"
			ben.TextColor3 = if q.khoa then MAU.mo else MAU.xanh
			if q.khoa then
				local ly = chu("Khoa", f2, 12, MAU.mo, false)
				ly.LayoutOrder = i * 2 + 1
				ly.Text = "   " .. q.khoa
			end
		else
			local dangDung = (q.loai == "Tem" and g.temDung == q.ma) or (q.loai == "Coi" and g.coiDung == q.ma)
			ben:Destroy()
			local b = nut("Dung", dong, if dangDung then "Đang dùng" else "Dùng", if dangDung then MAU.xanh else MAU.xam, 96, 28)
			b.AnchorPoint = Vector2.new(1, 0.5)
			b.Position = UDim2.new(1, 0, 0.5, 0)
			b.TextSize = 13
			b.MouseButton1Click:Connect(function()
				remote:FireServer("DungDo", q.loai, if dangDung then "" else q.ma) -- bấm "Đang dùng" = tháo ra
			end)
		end
	end
	local chuY = chu("ChuY", than, 12, MAU.mo, false)
	chuY.LayoutOrder = 3
	chuY.Text = "Xe nhiệm vụ vào nhà xe nhà trọ (không chiếm chỗ gara, không bán được). Xe cấp 2–3 cần tự mua 1 xe cùng cấp "
		.. "và có bằng A1 mới lái được. Tem dán 2 bên thân xe, còi vui đổi tiếng còi; bấm lại \"Đang dùng\" để tháo."
end

-- ---------- thẻ 🏅 Huy hiệu ----------
local function veHuyHieu(g: { [string]: any })
	local soCo = 0
	for _, h in g.huyHieu do
		if h.luc > 0 then
			soCo += 1
		end
	end
	local dau = chu("Dem", than, 14, MAU.vang, true)
	dau.LayoutOrder = 0
	dau.Text = string.format("Đã có %d/%d huy hiệu", soCo, #g.huyHieu)
	for i, h in g.huyHieu do
		local f = the(than, i)
		local co = h.luc > 0
		local t = chu("Ten", f, 15, if co then MAU.vang else MAU.mo, true)
		t.LayoutOrder = 0
		t.Text = (if co then h.icon else "🔒") .. " " .. h.ten
		local m = chu("MoTa", f, 13, if co then MAU.trang else MAU.mo, false)
		m.LayoutOrder = 1
		if co then
			m.Text = h.moTa .. " · đạt ngày " .. tostring(os.date("%d/%m/%Y", h.luc))
		elseif h.can > 0 and h.co > 0 then
			m.Text = string.format("%s · %s/%s", h.moTa, soDep(math.floor(h.co * 10) / 10), soDep(h.can))
			thanh(f, h.co / h.can, MAU.vang, 2)
		else
			m.Text = h.moTa
		end
	end
end

-- ---------- thẻ 📒 Sổ tay ----------
local function moTaMon(mon: any, soLan: number): string
	local dacTinh = {}
	for _, dt in mon.dacTinh do
		table.insert(dacTinh, MonHang.ICON_DAC_TINH[dt] or dt)
	end
	local phan = {
		string.format("%s %s · món số %d · %s %s", mon.icon, mon.ten, mon.so, MonHang.ICON_LOAI[mon.loai] or "",
			MonHang.TEN_LOAI[mon.loai] or mon.loai),
	}
	if #dacTinh > 0 then
		table.insert(phan, "Lưu ý khi chở: " .. table.concat(dacTinh, " "))
	end
	if mon.dacSan then
		table.insert(phan, "📍 Đặc sản phố " .. mon.dacSan)
	end
	table.insert(phan, "Khách hay dặn: \"" .. mon.ghiChu .. "\"")
	table.insert(phan, string.format("Đã giao %d lần", soLan))
	return table.concat(phan, "\n")
end

local function veSoTay(g: { [string]: any })
	local dau = chu("Dem", than, 14, MAU.vang, true)
	dau.LayoutOrder = 0
	dau.Text = string.format("Đã mở %d/%d trang · mỗi món giao được lần đầu mở 1 trang", g.soTrang, g.tongTrang)

	local loiKhuyen = CauThoai.Lay("ANH_MUOI", "LoiKhuyen")
	if loiKhuyen and #loiKhuyen > 0 then
		local f = the(than, 1)
		local t = chu("LoiKhuyen", f, 13, MAU.trang, false)
		t.Text = string.format("💬 %s: \"%s\"", CauThoai.Ten("ANH_MUOI"), loiKhuyen[math.random(1, #loiKhuyen)])
	end

	local chiTiet = the(than, 2)
	-- 5.5: bên trái là mô hình 3D của món (tự quay chậm); trang chưa mở thì chỉ thấy bóng đen
	local hangCT = Instance.new("Frame")
	hangCT.Name = "HangChiTiet"
	hangCT.BackgroundTransparency = 1
	hangCT.Size = UDim2.new(1, 0, 0, 0)
	hangCT.AutomaticSize = Enum.AutomaticSize.Y
	hangCT.Parent = chiTiet
	local icon3D = IconHang.Tao(hangCT, 84, true)
	local ct = chu("ChiTiet", hangCT, 14, MAU.trang, false)
	ct.Position = UDim2.fromOffset(92, 0)
	ct.Size = UDim2.new(1, -92, 0, 0)
	local function hienTrang(so: number)
		trangChon = so
		local mon: any = nil
		for _, m in NhiemVuChung.TRANG do
			if m.so == so then
				mon = m
			end
		end
		local soLan = (g.mon[tostring(so)] or 0) :: number
		IconHang.Dat(icon3D, so, if mon then mon.loai else nil, not (mon and soLan > 0))
		if mon and soLan > 0 then
			ct.Text = moTaMon(mon, soLan)
			ct.TextColor3 = MAU.trang
		else
			ct.Text = string.format("🔒 Trang %d chưa mở · giao món số %d một lần là mở", so, so)
			ct.TextColor3 = MAU.mo
		end
	end

	local luoi = Instance.new("Frame")
	luoi.Name = "Luoi"
	luoi.BackgroundTransparency = 1
	luoi.Size = UDim2.new(1, 0, 0, 0)
	luoi.AutomaticSize = Enum.AutomaticSize.Y
	luoi.LayoutOrder = 3
	luoi.Parent = than
	local xepLuoi = Instance.new("UIGridLayout")
	xepLuoi.CellSize = UDim2.fromOffset(52, 52)
	xepLuoi.CellPadding = UDim2.fromOffset(6, 6)
	xepLuoi.SortOrder = Enum.SortOrder.LayoutOrder
	xepLuoi.HorizontalAlignment = Enum.HorizontalAlignment.Center
	xepLuoi.Parent = luoi
	for _, mon in NhiemVuChung.TRANG do
		local daMo = (g.mon[tostring(mon.so)] or 0) > 0
		local o = Instance.new("TextButton")
		o.Name = "Trang" .. mon.so
		o.LayoutOrder = mon.so
		o.BackgroundColor3 = if daMo then MAU.the else MAU.xam
		o.BackgroundTransparency = if daMo then 0 else 0.4
		o.Text = if daMo then mon.icon else "🔒"
		o.TextSize = if daMo then 24 else 16
		o.Font = Enum.Font.GothamBold
		o.TextColor3 = MAU.trang
		o.Parent = luoi
		bo(o, 8)
		if daMo and mon.dacSan then
			local v = Instance.new("UIStroke")
			v.Color = MAU.vien
			v.Thickness = 2
			v.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			v.Parent = o
		end
		local so = chu("So", o, 10, MAU.mo, false)
		so.AutomaticSize = Enum.AutomaticSize.None
		so.Size = UDim2.new(1, -4, 0, 12)
		so.Position = UDim2.fromOffset(3, 1)
		so.Text = tostring(mon.so)
		o.MouseButton1Click:Connect(function()
			hienTrang(mon.so)
		end)
	end
	hienTrang(trangChon or 1)
	local chuY = chu("ChuY", than, 12, MAU.mo, false)
	chuY.LayoutOrder = 4
	chuY.Text = "Viền vàng = món đặc sản phố cổ."
end

-- ---------- vẽ lại ----------
local function veLai()
	local g = goi
	for ma, b in nutThe do
		b.BackgroundColor3 = if ma == theDangMo then MAU.vien else MAU.xam
		b.TextColor3 = if ma == theDangMo then MAU.nen else MAU.trang
	end
	xoaThan()
	if not g then
		local t = chu("Cho", than, 14, MAU.mo, false)
		t.Text = "Đang mở sổ…"
		return
	end
	dongDiem.Text = string.format("Điểm Chăm Chỉ: %d · đã kiếm tổng %d", g.diem, g.tongDiem)
	if theDangMo == "NhiemVu" then
		veNhiemVu(g)
	elseif theDangMo == "Hop" then
		veHop(g)
	elseif theDangMo == "HuyHieu" then
		veHuyHieu(g)
	else
		veSoTay(g)
	end
end

for ma, b in nutThe do
	b.MouseButton1Click:Connect(function()
		theDangMo = ma
		than.CanvasPosition = Vector2.zero
		veLai()
	end)
end

local function mo()
	bang.Visible = true
	ketQua.Visible = false
	veLai()
	remote:FireServer("Xem")
end
local function dong()
	bang.Visible = false
	remote:FireServer("Dong")
end
nutMo.MouseButton1Click:Connect(function()
	if bang.Visible then
		dong()
	else
		mo()
	end
end)
nutDong.MouseButton1Click:Connect(dong)
GuiService.MenuOpened:Connect(function()
	if bang.Visible then
		dong()
	end
end)

-- đếm ngược tới lúc đổi nhiệm vụ (chỉ khi thẻ Nhiệm vụ đang mở)
task.spawn(function()
	while true do
		task.wait(1)
		local g = goi
		if g and bang.Visible then
			local troi = os.clock() - nhanLuc
			if dongDemNgay then
				dongDemNgay.Text = "Đổi nhiệm vụ mới sau " .. NhiemVuChung.DinhDangConLai(g.conNgay - troi)
			end
			if dongDemTuan then
				dongDemTuan.Text = "Đổi nhiệm vụ tuần sau " .. NhiemVuChung.DinhDangConLai(g.conTuan - troi)
			end
			if g.conNgay - troi <= 0 then
				remote:FireServer("Xem") -- qua 0 giờ: xin gói mới
				nhanLuc = os.clock()
				g.conNgay = 86400
			end
		end
	end
end)

-- ===================== NHẬN TỪ SERVER =====================
remote.OnClientEvent:Connect(function(lenh: string, du: any)
	if lenh == "TrangThai" and typeof(du) == "table" then
		goi = du
		nhanLuc = os.clock()
		dangMoHop = false
		if bang.Visible and not ketQua.Visible then
			veLai()
		elseif bang.Visible then
			dongDiem.Text = string.format("Điểm Chăm Chỉ: %d · đã kiếm tổng %d", du.diem, du.tongDiem)
		end
	elseif lenh == "Bao" and typeof(du) == "table" then
		hienBao(tostring(du.icon or "📒") .. " " .. tostring(du.chu or ""))
	elseif lenh == "MoHop" and typeof(du) == "table" then
		dangMoHop = false
		kqIcon.Text = tostring(du.icon)
		kqTen.Text = string.format("%s · %s", tostring(du.ten), NhiemVuChung.TEN_LOAI_QUA[du.loai] or "")
		if du.loai == "Xe" then
			kqGhiChu.Text = if du.khoa then "Xe đã vào nhà xe nhà trọ. " .. tostring(du.khoa)
				else "Xe đã vào nhà xe nhà trọ · ra nhà xe đổi xe để chạy thử nhé"
		elseif du.dungLuon then
			kqGhiChu.Text = if du.loai == "Tem" then "Đã dán luôn lên xe · lần sau lên xe là thấy"
				else "Đã lắp luôn · bấm còi nghe thử nhé"
		else
			kqGhiChu.Text = "Vào thẻ 🎁 Hộp quà bấm \"Dùng\" để đổi sang món này"
		end
		if bang.Visible then
			ketQua.Visible = true
		else
			hienBao("🎁 Mở hộp được " .. tostring(du.icon) .. " " .. tostring(du.ten))
		end
	elseif lenh == "Loi" then
		dangMoHop = false
		hienBao("⚠️ " .. tostring(du))
		if bang.Visible then
			veLai()
		end
	end
end)
