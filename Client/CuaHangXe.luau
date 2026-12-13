--!strict
-- CuaHangXe (ModuleScript, StarterPlayerScripts/Client) — bước 3.11 phần 1 (#113)
-- Phần giao diện trên máy người chơi (chỉ hiển thị + gửi Ý ĐỊNH; server tự tra giá, kiểm tra, trừ tiền):
--   • Đứng ở vòng trước cửa hàng xe (số 30 Trần Quang Khải) → nút "🛵 Cửa hàng xe" (máy tính: phím E):
--     19 xe chia 3 tab Xe đạp / Xe số / Xe ga; thẻ xe: câu giới thiệu, giá, tốc độ, thanh Lách / Xăng / Bền / Êm,
--     loại hàng chở được, điều kiện (cấp shipper, chỗ gara, bằng lái — tạm miễn); nút "Lái thử 60 giây" và
--     "Mua" (giữ 0,5 giây rồi xác nhận lần 2).
--   • NHÀ XE (#118) ở sân nhà trọ (góc Hồng Hà – Trần Quang Khải): đứng ở vạch vàng trước chòi bác trông xe →
--     nút "🎫 Đưa vé lấy xe" (máy tính: phím E). Các xe của MÌNH hiện ra thành hàng ở 6 ô bày xe trong sân
--     (CHỈ MÁY MÌNH THẤY, đóng là biến mất → không làm nặng máy người khác), camera quay ra xem; ◀ ▶ (A / D) chọn xe,
--     "Lấy xe này" đổi xe đang dùng, sạc chậm xe điện (nửa giá), thêm chỗ gara.
--   • Đang lái thử: dải trên cùng "Lái thử · còn 0:45" + nút Dừng.
--   • Lên cấp shipper: thông báo + các xe vừa mở khóa.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local KinhNghiem = require(Shared:WaitForChild("KinhNghiem") :: ModuleScript) :: any
local BienSo = require(Shared:WaitForChild("BienSo") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer
local CuaHangXe = {}
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any -- #129: nút / phím E dùng chung

local GAN_MO = 12 -- studs (≈ 3,4 m): đứng gần vòng thế này mới hiện nút mở
local XA_DONG = 22 -- đi xa hơn thì tự đóng bảng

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
	cam = Color3.fromRGB(232, 120, 20),
}
local ICON_KHUNG = { XeDap = "🚲", XeSo = "🏍️", XeGa = "🛵" }
local TEN_HANG = { [1] = "🍜 Đồ ăn", [2] = "🍜 Đồ ăn · 🛒 Tạp hóa", [3] = "🍜 Đồ ăn · 🛒 Tạp hóa · 💎 Hàng giá trị" }

type NgCanh = { gui: ScreenGui, dangLai: () -> boolean }
local nc: NgCanh? = nil
local remote: RemoteEvent? = nil
local ui: { [string]: any } = {}
local che = "" -- "" / "CuaHang" / "Gara"
local tabCap = 1
local chonMa: string? = nil
local duLieuGara: { [string]: any }? = nil
local duLieuBien: { [string]: any }? = nil -- kho biển (server gửi "Bien"), #122
local TAB_BIEN = 4 -- tab thứ 4 của bảng cửa hàng = quầy biển số

-- ===================== TIỆN ÍCH =====================
local function tien(x: number): string
	return DonVi.DinhDangTien(math.floor(x + 0.5))
end

local function attSo(ten: string, macDinh: number): number
	local v = nguoiChoi:GetAttribute(ten)
	return if typeof(v) == "number" then v else macDinh
end

local function hrp(): BasePart?
	local nv = nguoiChoi.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	return if h and h:IsA("BasePart") then h else nil
end

local function viTri(ten: string): Vector3?
	local r = remote
	local v = r and r:GetAttribute(ten)
	return if typeof(v) == "Vector3" then v else nil
end

local function kcToi(ten: string): number
	local p, h = viTri(ten), hrp()
	if not (p and h) then
		return math.huge
	end
	return (Vector3.new(h.Position.X, 0, h.Position.Z) - Vector3.new(p.X, 0, p.Z)).Magnitude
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
	t.AutomaticSize = Enum.AutomaticSize.Y
	t.Size = UDim2.new(1, 0, 0, co + 4)
	t.Parent = cha
	return t
end

local function nut(cha: Instance, chu: string, mau: Color3, kt: UDim2): TextButton
	local b = Instance.new("TextButton")
	b.Text = chu
	b.TextSize = 15
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = Color3.new(1, 1, 1)
	b.BackgroundColor3 = mau
	b.AutoButtonColor = true
	b.Size = kt
	b.Parent = cha
	bo(b, 10)
	return b
end

local function xoaCon(f: Instance)
	for _, c in f:GetChildren() do
		if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then
			c:Destroy()
		end
	end
end

local function thanh(diem: number): string
	local n = math.clamp(math.floor(diem + 0.5), 1, 5)
	return string.rep("■", n) .. string.rep("□", 5 - n)
end

-- thanh Lách / Xăng / Bền / Êm (1–5 ô) từ bảng thông số
local function diemXe(ts: any): (number, number, number, number)
	local lach = (ts.lach - 0.85) / 0.1
	local nl = ThongSoXe.NhienLieu(ts)
	local xang = if not nl.coTon or nl.dien then 5 else 3 - ts.xang / 0.12
	local ben = 3 + (ts.ben or 0) / 12
	local em = 3 + (ts.em or 0) / 12
	return lach, xang, ben, em
end

-- ===================== THÔNG BÁO NGẮN =====================
local baoDen = 0
local function bao(chu: string, giay: number?, mau: Color3?)
	ui.bao.Text = chu
	ui.bao.BackgroundColor3 = mau or MAU.xanh
	ui.bao.Visible = true
	baoDen = os.clock() + (giay or 3)
end

-- ===================== NÚT GIỮ 0,5 GIÂY =====================
local function ganGiu(b: TextButton, lam: () -> ())
	local thanhGiu = Instance.new("Frame")
	thanhGiu.Size = UDim2.fromScale(0, 1)
	thanhGiu.BackgroundColor3 = Color3.new(1, 1, 1)
	thanhGiu.BackgroundTransparency = 0.6
	thanhGiu.BorderSizePixel = 0
	thanhGiu.Parent = b
	bo(thanhGiu, 10)
	local phien = 0
	b.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		phien += 1
		local p, bd = phien, os.clock()
		task.spawn(function()
			-- Sửa 11/12 (soát lại): nút bị dựng lại (Tien / SoXeGara đổi) thì InputEnded không bao giờ tới → dừng luôn khi
			-- nút đã bị gỡ khỏi giao diện, không tự mở hộp xác nhận lúc đã thả tay
			while phien == p and b.Parent ~= nil do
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
	end)
	b.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			phien += 1
		end
	end)
end

-- ===================== HỘP XÁC NHẬN (bước 2 khi mua) =====================
local function xacNhan(cau: string, chuDongY: string, dongY: () -> ())
	local o = ui.xacNhan
	o.Cau.Text = cau
	o.DongY.Text = chuDongY
	o.Visible = true
	ui.lamXacNhan = dongY
end

-- ===================== BẢNG CỬA HÀNG =====================
local veCuaHang: () -> ()

local function dieuKien(ts: any): { { chu: string, dat: boolean } }
	local ds = {}
	local cap = attSo("CapShipper", 1)
	if (ts.capShipper or 1) > 1 then
		table.insert(ds, { chu = string.format("🏅 Cấp shipper %d (bạn: cấp %d)", ts.capShipper, cap), dat = cap >= ts.capShipper })
	end
	if ts.bang ~= "" then
		local canBang = remote and remote:GetAttribute("CanBangLai") == true
		-- 4.9 (#136): đã mở trung tâm sát hạch → xem mình có bằng chưa (Attribute BangA1 do server ghi)
		local coBang = ts.bang == "A1" and nguoiChoi:GetAttribute("BangA1") == true
		local chu = if not canBang then "📄 Bằng " .. ts.bang .. " · tạm miễn"
			elseif coBang then "📄 Bằng " .. ts.bang .. " (đã có)"
			else "📄 Bằng " .. ts.bang .. " · thi ở trung tâm sát hạch (bãi xe Trần Nhật Duật)"
		table.insert(ds, { chu = chu, dat = (not canBang) or coBang })
	else
		table.insert(ds, { chu = "📄 Không cần bằng lái", dat = true })
	end
	local soXe, soCho = attSo("SoXeGara", 0), attSo("SoChoGara", 3)
	table.insert(ds, { chu = string.format("🏠 Chỗ trong gara: %d/%d", soXe, soCho), dat = soXe < soCho })
	table.insert(ds, { chu = "💰 Giá " .. tien(ts.gia) .. " (bạn có " .. tien(attSo("Tien", 0)) .. ")", dat = attSo("Tien", 0) >= ts.gia })
	return ds
end

local function veChiTiet(ts: any)
	local f = ui.chiTiet
	xoaCon(f)
	nhan(f, (ICON_KHUNG[ts.khung] or "🛵") .. " " .. ts.ten, 20, true).LayoutOrder = 1
	nhan(f, "“" .. (ts.gioiThieu or "") .. "”", 13, false, MAU.phu).LayoutOrder = 2
	nhan(f, string.format("💰 %s   ·   🏁 Tối đa %d km/h", tien(ts.gia), ts.maxKmh), 15, true, MAU.vang).LayoutOrder = 3
	local lach, xang, ben, em = diemXe(ts)
	local nl = ThongSoXe.NhienLieu(ts)
	local chuXang = if not nl.coTon then "Không tốn" elseif nl.dien then string.format("Pin %d km", math.floor(nl.binhKm + 0.5))
		else string.format("1 bình %d km", math.floor(nl.binhKm + 0.5))
	local bang = Instance.new("Frame")
	bang.BackgroundTransparency = 1
	bang.Size = UDim2.new(1, 0, 0, 84)
	bang.LayoutOrder = 4
	bang.Parent = f
	for i, h in { { "Lách", lach, "" }, { "Xăng", xang, chuXang }, { "Bền", ben, "" }, { "Êm", em, "" } } do
		local ten = nhan(bang, h[1], 14, false)
		ten.AutomaticSize = Enum.AutomaticSize.None
		ten.Size = UDim2.fromOffset(48, 20)
		ten.Position = UDim2.fromOffset(0, (i - 1) * 21)
		local t = nhan(bang, thanh(h[2]) .. "  " .. h[3], 14, false, MAU.vang)
		t.Font = Enum.Font.Code
		t.AutomaticSize = Enum.AutomaticSize.None
		t.Size = UDim2.new(1, -52, 0, 20)
		t.Position = UDim2.fromOffset(52, (i - 1) * 21)
	end
	nhan(f, "📦 Chở được: " .. (TEN_HANG[ts.cap] or ""), 13, false).LayoutOrder = 5
	local dat = true
	for i, d in dieuKien(ts) do
		nhan(f, (if d.dat then "✅ " else "⛔ ") .. d.chu, 13, false, if d.dat then MAU.chu else MAU.do_).LayoutOrder = 5 + i
		dat = dat and d.dat
	end
	-- 2 nút: lái thử + mua
	local hang = Instance.new("Frame")
	hang.BackgroundTransparency = 1
	hang.Size = UDim2.new(1, 0, 0, 44)
	hang.LayoutOrder = 20
	hang.Parent = f
	local lt = nut(hang, "🛵 Lái thử 60 giây", MAU.the2, UDim2.new(0.48, 0, 1, 0))
	lt.Activated:Connect(function()
		if remote then
			remote:FireServer("LaiThu", ts.ma)
			CuaHangXe.Dong()
		end
	end)
	local mua = nut(hang, if dat then ("Giữ để mua · " .. tien(ts.gia)) else "Chưa mua được", if dat then MAU.la else MAU.the2, UDim2.new(0.48, 0, 1, 0))
	mua.Position = UDim2.fromScale(0.52, 0)
	if dat then
		ganGiu(mua, function()
			xacNhan(string.format("Mua %s giá %s?\nXe đang dùng sẽ tự cất vào gara.", ts.ten, tien(ts.gia)), "✔ Mua", function()
				if remote then
					remote:FireServer("Mua", ts.ma)
				end
			end)
		end)
	end
end

-- ===================== QUẦY BIỂN SỐ (3.12, #122) =====================
-- 5 số người chơi đang gõ → kiểm tra trước ở máy mình (server kiểm tra lại hết)
local function bienDangNhap(): (string, string?, boolean)
	local so5 = ui.oBien.Text
	if #so5 < 5 then
		return so5, "Nhập đủ 5 chữ số", false
	end
	if BienSo.BiChan(so5) then
		return so5, "⛔ Số này không dùng được, chọn số khác nhé", false
	end
	local nhom = BienSo.PhanLoai(so5)
	if nhom ~= "Thuong" then
		return so5, "✨ Số đẹp · " .. BienSo.TEN_NHOM[nhom] .. " · mở bán sau", false
	end
	local d = duLieuBien
	if d then
		local bien = BienSo.DinhDang(so5)
		for _, b in d.kho do
			if b.so == bien then
				return so5, "Biển này đã có trong kho của bạn", false
			end
		end
		if #d.kho >= d.toiDa then
			return so5, string.format("Kho biển đã đủ %d biển", d.toiDa), false
		end
	end
	if attSo("Tien", 0) < BienSo.GIA_THUONG then
		return so5, "Chưa đủ tiền · cần " .. tien(BienSo.GIA_THUONG), false
	end
	return so5, "✅ Số thường · mua được", true
end

local function veXemTruocBien()
	local so5, ghiChu, duoc = bienDangNhap()
	local du5 = so5 .. string.rep("_", 5 - #so5)
	ui.xemBien.Text = BienSo.HaiDong(BienSo.DinhDang(du5))
	ui.ghiChuBien.Text = ghiChu or ""
	ui.ghiChuBien.TextColor3 = if duoc then MAU.la elseif string.find(ghiChu or "", "Số đẹp", 1, true) then MAU.vang else MAU.phu
	ui.muaBien.Text = if duoc then ("Giữ để mua · " .. tien(BienSo.GIA_THUONG)) else "Chưa mua được"
	ui.muaBien.BackgroundColor3 = if duoc then MAU.la else MAU.the2
	ui.bienDuoc = duoc
end

local function veBien()
	ui.tieuDe.Text = "🔢 Quầy biển số · cửa hàng xe số 30 Trần Quang Khải"
	ui.phuDe.Text = string.format("🏅 Cấp %d   ·   💰 %s", attSo("CapShipper", 1), tien(attSo("Tien", 0)))
	ui.chiTiet.Visible = false
	ui.quayBien.Visible = true
	xoaCon(ui.ds)
	local d = duLieuBien
	if not d then
		nhan(ui.ds, "Đang mở sổ biển…", 13, false, MAU.phu)
		veXemTruocBien()
		return
	end
	nhan(ui.ds, string.format("🗂️ Kho biển của tôi · %d/%d", #d.kho, d.toiDa), 14, true).LayoutOrder = 0
	if #d.kho == 0 then
		nhan(ui.ds, "Chưa có biển nào. Mua xong, về nhà xe nhà trọ nhờ bác trông xe gắn vào xe (miễn phí).", 12, false, MAU.phu).LayoutOrder = 1
	end
	for i, b in d.kho do
		local o = Instance.new("Frame")
		o.BackgroundColor3 = MAU.the
		o.Size = UDim2.new(1, -6, 0, 42)
		o.LayoutOrder = i
		o.Parent = ui.ds
		bo(o, 10)
		local t1 = nhan(o, "🔢 " .. tostring(b.so), 14, true)
		t1.AutomaticSize = Enum.AutomaticSize.None
		t1.Size = UDim2.new(1, -16, 0, 18)
		t1.Position = UDim2.fromOffset(8, 4)
		local t2 = nhan(o, if b.xe then ("🛵 Đang gắn: " .. tostring(b.xe)) else "📦 Trong kho · chưa gắn xe", 12, false, if b.xe then MAU.vang else MAU.phu)
		t2.AutomaticSize = Enum.AutomaticSize.None
		t2.Size = UDim2.new(1, -16, 0, 16)
		t2.Position = UDim2.fromOffset(8, 22)
	end
	veXemTruocBien()
end

veCuaHang = function()
	if tabCap == TAB_BIEN then
		ui.tabs.Visible = true
		for cap, b in ui.nutTab do
			b.BackgroundColor3 = if cap == tabCap then MAU.xanh else MAU.the2
		end
		ui.ds.Size = UDim2.new(0.42, -6, 1, -84)
		ui.ds.Position = UDim2.fromOffset(12, 84)
		veBien()
		return
	end
	ui.quayBien.Visible = false
	ui.tieuDe.Text = "🛵 Cửa hàng xe · số 30 Trần Quang Khải"
	ui.phuDe.Text = string.format("🏅 Cấp %d   ·   💰 %s", attSo("CapShipper", 1), tien(attSo("Tien", 0)))
	ui.tabs.Visible = true
	ui.ds.Size = UDim2.new(0.42, -6, 1, -84)
	ui.ds.Position = UDim2.fromOffset(12, 84)
	ui.chiTiet.Visible = true
	for cap, b in ui.nutTab do
		b.BackgroundColor3 = if cap == tabCap then MAU.xanh else MAU.the2
	end
	xoaCon(ui.ds)
	local cap = attSo("CapShipper", 1)
	local chon: any = nil
	local thu = 0
	for _, ts in ThongSoXe.DS do
		if ts.banCap and ts.cap == tabCap and ts.gia > 0 then
			thu += 1
			chon = chon or ts
			if ts.ma == chonMa then
				chon = ts
			end
			local khoa = cap < (ts.capShipper or 1)
			local b = nut(ui.ds, "", if ts.ma == chonMa then MAU.the2 else MAU.the, UDim2.new(1, -6, 0, 46))
			b.LayoutOrder = thu
			b.AutoButtonColor = true
			local t1 = nhan(b, (ICON_KHUNG[ts.khung] or "") .. " " .. ts.ten, 14, true)
			t1.AutomaticSize = Enum.AutomaticSize.None
			t1.Size = UDim2.new(1, -16, 0, 20)
			t1.Position = UDim2.fromOffset(8, 4)
			local t2 = nhan(b, tien(ts.gia) .. (if khoa then ("   🔒 Cấp " .. ts.capShipper) else ""), 12, false,
				if khoa then MAU.phu elseif attSo("Tien", 0) >= ts.gia then MAU.vang else MAU.phu)
			t2.AutomaticSize = Enum.AutomaticSize.None
			t2.Size = UDim2.new(1, -16, 0, 16)
			t2.Position = UDim2.fromOffset(8, 25)
			b.Activated:Connect(function()
				chonMa = ts.ma
				veCuaHang()
			end)
		end
	end
	if chon then
		chonMa = chon.ma
		veChiTiet(chon)
	end
end

-- ===================== NHÀ XE (#118) =====================
-- Đưa vé ở chòi bác trông xe → xe của mình hiện ra ở 6 ô bày xe (chỉ máy mình thấy), camera quay ra xem, ◀ ▶ chọn xe.
local nx = {
	xe = {} :: { Model },
	chon = 1,
	thuMuc = nil :: Folder?,
	vien = nil :: Highlight?,
	camCF = nil :: CFrame?,
}

local function nhaXe(): Instance?
	local khu = workspace:FindFirstChild("Khu1")
	local nt = khu and khu:FindFirstChild("NhaTro")
	return nt and nt:FindFirstChild("NhaXe")
end

local function boXeBay()
	if nx.thuMuc then
		nx.thuMuc:Destroy()
		nx.thuMuc = nil
	end
	table.clear(nx.xe)
	nx.vien = nil
end

-- nhãn nổi trên đầu xe: tên + biển số + trạng thái (chỉ máy mình)
local function nhanXe(m: Model, x: any)
	local bb = Instance.new("BillboardGui")
	bb.Name = "NhanXe"
	bb.Size = UDim2.fromOffset(170, 46)
	bb.StudsOffset = Vector3.new(0, 5.2, 0)
	bb.Adornee = m.PrimaryPart
	bb.LightInfluence = 0
	bb.MaxDistance = 80
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = if x.dangDung then Color3.fromRGB(30, 110, 60) else Color3.fromRGB(22, 24, 30)
	t.BackgroundTransparency = 0.2
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextSize = 13
	t.TextWrapped = true
	t.Text = string.format("%s%s\n%s", x.ten, if x.dangDung then " · đang dùng" else "", if x.bienSo ~= "" then x.bienSo else "xe đạp · không biển")
	t.Parent = bb
	bo(t, 8)
	bb.Parent = m
end

-- bày các xe trong gara ra 6 ô (dựng lại mỗi lần server gửi danh sách)
local function bayXe(ds: { any })
	boXeBay()
	local thuVien = ReplicatedStorage:FindFirstChild("MauXeGara")
	local nxe = nhaXe()
	if not (thuVien and nxe) then
		return
	end
	local f = Instance.new("Folder")
	f.Name = "XeBayCuaToi" -- tạo trên máy mình nên người khác không thấy
	for i, x in ds do
		local cho = nxe:FindFirstChild("ChoBayXe" .. i)
		local mau = thuVien:FindFirstChild(x.mau)
		if cho and cho:IsA("BasePart") and mau and mau:IsA("Model") then
			local m = mau:Clone()
			m:PivotTo(cho.CFrame)
			local bien = m:FindFirstChild("BienSo")
			local chu = bien and bien:FindFirstChild("So", true)
			if chu and chu:IsA("TextLabel") then
				local d1, d2 = string.match(x.bienSo or "", "^(%S+)%s+(%S+)$")
				chu.Text = if d1 and d2 then d1 .. "\n" .. d2 else (x.bienSo or "")
			end
			nhanXe(m, x)
			m.Parent = f
			nx.xe[i] = m
		end
	end
	f.Parent = workspace
	nx.thuMuc = f
end

-- camera nhìn vào xe đang chọn (chạy mỗi khung hình khi đang mở nhà xe)
local function camNhaXe(dt: number)
	local nxe = nhaXe()
	local camMoc = nxe and nxe:FindFirstChild("CamNhaXe")
	local cam = workspace.CurrentCamera
	if not (camMoc and camMoc:IsA("BasePart")) then
		return
	end
	local m = nx.xe[nx.chon]
	local dich: CFrame
	if m then
		local p = m:GetPivot().Position + Vector3.new(0, 1.6, 0)
		-- đứng ở phía camera chung, lùi lại chừng 11 studs (≈ 3 m) nhìn vào xe đang chọn
		local huong = (camMoc.Position - p)
		huong = Vector3.new(huong.X, 0, huong.Z).Unit
		dich = CFrame.lookAt(p + huong * 10 + Vector3.new(0, 3.5, 0), p)
	else
		dich = camMoc.CFrame
	end
	if cam.CameraType ~= Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Scriptable
	end
	local cu = nx.camCF or cam.CFrame
	local moi = cu:Lerp(dich, 1 - math.exp(-6 * dt))
	nx.camCF = moi
	cam.CFrame = moi
end

local function traCamera()
	RunService:UnbindFromRenderStep("CuaHangXe_NhaXe")
	nx.camCF = nil
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	local nv = nguoiChoi.Character
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	if hum then
		cam.CameraSubject = hum
	end
end

local veNhaXe: () -> ()
local function doiChon(buoc: number)
	local d = duLieuGara
	if not d or #d.ds == 0 then
		return
	end
	nx.chon = ((nx.chon - 1 + buoc) % #d.ds) + 1
	ui.chonBien.Visible = false
	veNhaXe()
end

-- ===================== GẮN BIỂN Ở NHÀ XE (#122) =====================
local function veChonBien()
	local f = ui.chonBien
	local d = duLieuGara
	local x = d and d.ds[nx.chon]
	xoaCon(f)
	if not (d and x) or x.xeDap then
		f.Visible = false
		return
	end
	local td = nhan(f, "🔢 Gắn biển cho " .. tostring(x.ten), 14, true)
	td.LayoutOrder = 0
	-- biển nào đang ở xe nào (tính từ danh sách xe)
	local oXe: { [string]: string } = {}
	for _, y in d.ds do
		if y.coBienMua then
			oXe[y.bienSo] = y.ten
		end
	end
	local function dongChon(thu: number, chu: string, dangGan: boolean, so: string)
		local b = nut(f, chu, if dangGan then MAU.la else MAU.the2, UDim2.new(1, 0, 0, 34))
		b.TextSize = 13
		b.LayoutOrder = thu
		b.Activated:Connect(function()
			if dangGan then
				f.Visible = false
			elseif remote then
				remote:FireServer("GanBien", { ma = x.ma, so = so })
			end
		end)
	end
	dongChon(1, string.format("%s Biển gốc · %s", if x.coBienMua then "↩" else "✅", tostring(x.bienGoc)), not x.coBienMua, "")
	local kho = if typeof(d.kho) == "table" then d.kho else {}
	for i, so in kho do
		local dangGan = x.coBienMua and x.bienSo == so
		local ghiChu = if dangGan then "✅ đang gắn" elseif oXe[so] then ("đang ở " .. oXe[so] .. " · chuyển sang xe này") else "trong kho"
		dongChon(1 + i, string.format("%s · %s", tostring(so), ghiChu), dangGan, so)
	end
	if #kho == 0 then
		nhan(f, "Kho biển trống · mua biển ở quầy biển số cửa hàng xe (số 30 Trần Quang Khải) · " .. tien(BienSo.GIA_THUONG), 12, false, MAU.phu).LayoutOrder = 50
	end
	local thoi = nut(f, "Thôi", MAU.the, UDim2.new(1, 0, 0, 30))
	thoi.TextSize = 13
	thoi.LayoutOrder = 99
	thoi.Activated:Connect(function()
		f.Visible = false
	end)
	f.Visible = true
end

veNhaXe = function()
	local p = ui.nhaXe
	p.Visible = true
	local d = duLieuGara
	if nx.vien then
		nx.vien:Destroy()
		nx.vien = nil
	end
	if not d then
		p.Ten.Text = "Bác trông xe đang tìm vé…"
		p.ThongTin.Text = ""
		p.Lay.Visible, p.Sac.Visible, p.Truoc.Visible, p.Sau.Visible, p.Bien.Visible = false, false, false, false, false
		p.Them.Visible = false
		p.Cho.Text = ""
		return
	end
	nx.chon = math.clamp(nx.chon, 1, math.max(1, #d.ds))
	local x = d.ds[nx.chon]
	local nhieu = #d.ds > 1
	p.Truoc.Visible, p.Sau.Visible = nhieu, nhieu
	if not x then
		p.Ten.Text = "Gara trống"
		p.ThongTin.Text = ""
		p.Lay.Visible, p.Sac.Visible, p.Bien.Visible = false, false, false
		return
	end
	local ts = ThongSoXe.Lay(x.mau)
	p.Ten.Text = string.format("%s %s   (%d/%d)", if ts then (ICON_KHUNG[ts.khung] or "") else "", x.ten, nx.chon, #d.ds)
	local trangThai = if x.dangDung then (if x.ngoai then "✅ Đang dùng · đang ở ngoài đường" else "✅ Đang dùng") else "Trong nhà xe"
	local xang = if ts and ThongSoXe.NhienLieu(ts).coTon then string.format("%s %d%%", if x.dien then "🔋" else "⛽", x.xang) else "🚲 không tốn xăng"
	if x.sac then
		xang ..= string.format(" · 🔌 đang sạc %d%%", x.sac)
	end
	p.ThongTin.Text = string.format("%s%s\n%s   ·   %s km", if x.bienSo ~= "" then (x.bienSo .. "   ·   ") else "", trangThai, xang,
		(string.gsub(tostring(x.km), "%.", ",")))
	-- nút Lấy xe này
	p.Lay.Visible = true
	if x.dangDung then
		p.Lay.Text = "Đang dùng xe này"
		p.Lay.BackgroundColor3 = MAU.the2
	else
		p.Lay.Text = "🎫 Lấy xe này"
		p.Lay.BackgroundColor3 = MAU.la
	end
	-- nút sạc chậm (xe điện nằm trong nhà xe)
	local sacDuoc = x.dien and not x.ngoai and not x.sac and x.xang < 99.5 and x.giaSac -- sửa 13/12: ngưỡng khớp server (XeService 99,5)
	p.Sac.Visible = sacDuoc == true
	p.Bien.Visible = not x.xeDap
	if ui.chonBien.Visible then
		veChonBien()
	end
	if sacDuoc then
		p.Sac.Text = "🔌 Sạc · " .. tien(math.max(100, x.giaSac))
	end
	p.Cho.Text = string.format("Chỗ trong gara %d/%d (🚲 Chiến Mã Của Bố không chiếm chỗ)%s", d.dungCho, d.soCho,
		if d.giaChoMoi then string.format("   ·   giữ nút + để thêm chỗ %d: %s", d.soCho + 1, tien(d.giaChoMoi)) else "")
	p.Them.Visible = d.giaChoMoi ~= nil
	-- viền sáng xe đang chọn
	local m = nx.xe[nx.chon]
	if m then
		local h = Instance.new("Highlight")
		h.FillTransparency = 0.85
		h.FillColor = MAU.vang
		h.OutlineColor = MAU.vang
		h.Parent = m
		nx.vien = h
	end
end

local function moNhaXe()
	nx.chon = 1
	boXeBay()
	veNhaXe()
	RunService:BindToRenderStep("CuaHangXe_NhaXe", Enum.RenderPriority.Camera.Value + 5, camNhaXe)
	-- ◀ ▶ bằng phím A / D / mũi tên (máy tính), LB / RB (tay cầm)
	ContextActionService:BindActionAtPriority("CuaHangXe_ChonXe", function(_, tt: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
		if tt == Enum.UserInputState.Begin then
			local k = input.KeyCode
			if k == Enum.KeyCode.B or k == Enum.KeyCode.ButtonY then
				if ui.chonBien.Visible then
					ui.chonBien.Visible = false
				elseif ui.nhaXe.Bien.Visible then
					veChonBien()
				end
			else
				doiChon(if k == Enum.KeyCode.A or k == Enum.KeyCode.Left or k == Enum.KeyCode.ButtonL1 then -1 else 1)
			end
		end
		return Enum.ContextActionResult.Sink
	-- Sửa 13/12 (🟠11 mới): trước 1600 < 2000 của điều khiển đi bộ → A / D làm nhân vật đi ngang
	end, false, Enum.ContextActionPriority.High.Value + 50, Enum.KeyCode.A, Enum.KeyCode.D, Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1,
		Enum.KeyCode.B, Enum.KeyCode.ButtonY)
	bao("🧓 Bác trông xe: Vé đây à cháu? Chọn xe nào bác dắt ra cho!", 3, MAU.xanh)
end

local function dongNhaXe()
	ContextActionService:UnbindAction("CuaHangXe_ChonXe")
	ui.chonBien.Visible = false
	boXeBay()
	traCamera()
	ui.nhaXe.Visible = false
end

-- ===================== MỞ / ĐÓNG =====================
function CuaHangXe.Dong()
	if che == "Gara" then
		dongNhaXe()
	end
	che = ""
	ui.bang.Visible = false
	ui.xacNhan.Visible = false
end

local function mo(loai: string)
	che = loai
	ui.xacNhan.Visible = false
	if loai == "CuaHang" then
		ui.bang.Visible = true
		if tabCap == TAB_BIEN and remote then
			remote:FireServer("XemBien")
		end
		veCuaHang()
	else
		ui.bang.Visible = false
		duLieuGara = nil
		moNhaXe()
		if remote then
			remote:FireServer("XemGara")
		end
	end
end

local function veLai()
	if che == "CuaHang" then
		veCuaHang()
	elseif che == "Gara" then
		veNhaXe()
	end
end

-- ===================== DỰNG GIAO DIỆN =====================
local function taoGiaoDien()
	local c = nc :: NgCanh
	-- nút mở (giữa dưới, trên nút hành động của xe đỗ)
	local mb = Instance.new("TextButton")
	mb.Name = "NutMoCuaHang"
	mb.AnchorPoint = Vector2.new(0.5, 1)
	mb.Position = UDim2.new(0.5, 0, 1, -160)
	mb.Size = UDim2.fromOffset(240, 48)
	mb.BackgroundColor3 = MAU.xanh
	mb.TextColor3 = Color3.new(1, 1, 1)
	mb.Font = Enum.Font.GothamBold
	mb.TextSize = 18
	mb.Visible = false
	mb.Parent = c.gui
	bo(mb, 12)
	ui.nutMo = mb

	-- bảng chính
	local b = Instance.new("Frame")
	b.Name = "BangCuaHangXe"
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromScale(0.5, 0.52)
	b.Size = UDim2.fromScale(0.94, 0.86)
	b.BackgroundColor3 = MAU.nen
	b.BackgroundTransparency = 0.04
	b.Visible = false
	b.ZIndex = 5
	b.Parent = c.gui
	bo(b, 14)
	local gioiHan = Instance.new("UISizeConstraint")
	gioiHan.MaxSize = Vector2.new(780, 440)
	gioiHan.Parent = b
	ui.bang = b
	local td = nhan(b, "", 18, true)
	td.AutomaticSize = Enum.AutomaticSize.None
	td.Position = UDim2.fromOffset(14, 8)
	td.Size = UDim2.new(1, -90, 0, 22)
	ui.tieuDe = td
	local pd = nhan(b, "", 12, false, MAU.phu)
	pd.AutomaticSize = Enum.AutomaticSize.None
	pd.Position = UDim2.fromOffset(14, 32)
	pd.Size = UDim2.new(1, -70, 0, 18)
	ui.phuDe = pd
	local dong = nut(b, "Đóng", MAU.the2, UDim2.fromOffset(64, 36))
	dong.AnchorPoint = Vector2.new(1, 0)
	dong.Position = UDim2.new(1, -10, 0, 8)
	dong.Activated:Connect(CuaHangXe.Dong)
	-- tab cấp xe
	local tabs = Instance.new("Frame")
	tabs.BackgroundTransparency = 1
	tabs.Position = UDim2.fromOffset(12, 54)
	tabs.Size = UDim2.new(0.42, -6, 0, 26)
	tabs.Parent = b
	local lo = Instance.new("UIListLayout")
	lo.FillDirection = Enum.FillDirection.Horizontal
	lo.Padding = UDim.new(0, 6)
	lo.SortOrder = Enum.SortOrder.LayoutOrder
	lo.Parent = tabs
	ui.tabs = tabs
	ui.nutTab = {}
	for cap = 1, TAB_BIEN do
		local t = nut(tabs, if cap == TAB_BIEN then "🔢 Biển" else (ThongSoXe.TEN_CAP[cap] or ""), MAU.the2, UDim2.new(1 / TAB_BIEN, -5, 1, 0))
		t.TextSize = 12
		t.LayoutOrder = cap
		t.Activated:Connect(function()
			tabCap = cap
			chonMa = nil
			if cap == TAB_BIEN and remote then
				remote:FireServer("XemBien")
			end
			veCuaHang()
		end)
		ui.nutTab[cap] = t
	end
	-- danh sách (cuộn)
	local ds = Instance.new("ScrollingFrame")
	ds.BackgroundTransparency = 1
	ds.BorderSizePixel = 0
	ds.ScrollBarThickness = 4
	ds.CanvasSize = UDim2.new()
	ds.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ds.Parent = b
	local lo2 = Instance.new("UIListLayout")
	lo2.Padding = UDim.new(0, 6)
	lo2.SortOrder = Enum.SortOrder.LayoutOrder
	lo2.Parent = ds
	ui.ds = ds
	-- thẻ xe chi tiết (cuộn)
	local ct = Instance.new("ScrollingFrame")
	ct.BackgroundColor3 = MAU.the
	ct.BorderSizePixel = 0
	ct.Position = UDim2.new(0.42, 12, 0, 54)
	ct.Size = UDim2.new(0.58, -24, 1, -64)
	ct.ScrollBarThickness = 4
	ct.CanvasSize = UDim2.new()
	ct.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ct.Parent = b
	bo(ct, 12)
	local lo3 = Instance.new("UIListLayout")
	lo3.Padding = UDim.new(0, 6)
	lo3.SortOrder = Enum.SortOrder.LayoutOrder
	lo3.Parent = ct
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
	dem.Parent = ct
	ui.chiTiet = ct

	-- quầy biển số (#122): cùng chỗ với thẻ xe chi tiết
	local qb = Instance.new("Frame")
	qb.Name = "QuayBien"
	qb.BackgroundColor3 = MAU.the
	qb.Position = ct.Position
	qb.Size = ct.Size
	qb.Visible = false
	qb.Parent = b
	bo(qb, 12)
	local lo4 = Instance.new("UIListLayout")
	lo4.Padding = UDim.new(0, 6)
	lo4.SortOrder = Enum.SortOrder.LayoutOrder
	lo4.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lo4.Parent = qb
	local dem2 = Instance.new("UIPadding")
	dem2.PaddingLeft, dem2.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	dem2.PaddingTop, dem2.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
	dem2.Parent = qb
	nhan(qb, "Tự chọn số thường · " .. tien(BienSo.GIA_THUONG), 16, true, MAU.vang).LayoutOrder = 1
	nhan(qb, "Gõ 5 chữ số. Biển mua là của bạn, vào kho biển · gắn vào xe nào tùy bạn ở nhà xe nhà trọ (bác trông xe, miễn phí). Bán xe thì biển vẫn về kho.", 12, false, MAU.phu).LayoutOrder = 2
	local hangNhap = Instance.new("Frame")
	hangNhap.BackgroundTransparency = 1
	hangNhap.Size = UDim2.new(1, 0, 0, 64)
	hangNhap.LayoutOrder = 3
	hangNhap.Parent = qb
	-- ô nhập 5 số
	local o = Instance.new("TextBox")
	o.Name = "ONhapBien"
	o.Size = UDim2.new(0.5, -6, 0, 40)
	o.Position = UDim2.fromOffset(0, 12)
	o.BackgroundColor3 = MAU.the2
	o.TextColor3 = MAU.chu
	o.PlaceholderText = "VD 12345"
	o.PlaceholderColor3 = MAU.phu
	o.Text = ""
	o.Font = Enum.Font.GothamBold
	o.TextSize = 22
	o.ClearTextOnFocus = false
	o.Parent = hangNhap
	bo(o, 10)
	ui.oBien = o
	-- xem trước tấm biển 2 dòng (nền trắng chữ đen như biển xe máy)
	local xt = Instance.new("TextLabel")
	xt.Name = "XemTruoc"
	xt.AnchorPoint = Vector2.new(1, 0)
	xt.Position = UDim2.new(1, 0, 0, 0)
	xt.Size = UDim2.fromOffset(112, 64)
	xt.BackgroundColor3 = Color3.fromRGB(245, 245, 240)
	xt.TextColor3 = Color3.fromRGB(15, 15, 15)
	xt.Font = Enum.Font.GothamBold
	xt.TextSize = 20
	xt.Text = ""
	xt.Parent = hangNhap
	bo(xt, 6)
	local vien = Instance.new("UIStroke")
	vien.Color = Color3.fromRGB(15, 15, 15)
	vien.Thickness = 2
	vien.ApplyStrokeMode = Enum.ApplyStrokeMode.Border -- viền quanh tấm biển, không viền chữ
	vien.Parent = xt
	ui.xemBien = xt
	local gc = nhan(qb, "", 13, true, MAU.phu)
	gc.LayoutOrder = 4
	ui.ghiChuBien = gc
	nhan(qb, "Số đẹp (lặp, gánh, sảnh, tứ quý, ngũ quý) sẽ mở bán sau ở quầy này.", 11, false, MAU.phu).LayoutOrder = 5
	local mb = nut(qb, "Chưa mua được", MAU.the2, UDim2.new(1, 0, 0, 44))
	mb.Name = "MuaBien"
	mb.LayoutOrder = 6
	ui.muaBien = mb
	ui.quayBien = qb
	o:GetPropertyChangedSignal("Text"):Connect(function()
		-- chỉ giữ chữ số, tối đa 5 số
		local sach = string.sub((string.gsub(o.Text, "%D", "")), 1, 5)
		if sach ~= o.Text then
			o.Text = sach
			return
		end
		veXemTruocBien()
	end)
	ganGiu(mb, function()
		if not ui.bienDuoc then
			return
		end
		local so5 = o.Text
		xacNhan(string.format("Mua biển %s giá %s?\nBiển vào kho · gắn xe ở nhà xe nhà trọ.", BienSo.DinhDang(so5), tien(BienSo.GIA_THUONG)), "✔ Mua", function()
			if remote then
				remote:FireServer("MuaBien", so5)
			end
		end)
	end)

	-- hộp xác nhận
	local xn = Instance.new("Frame")
	xn.Name = "XacNhan"
	xn.AnchorPoint = Vector2.new(0.5, 0.5)
	xn.Position = UDim2.fromScale(0.5, 0.5)
	xn.Size = UDim2.fromOffset(340, 150)
	xn.BackgroundColor3 = MAU.the2
	xn.Visible = false
	xn.ZIndex = 20
	xn.Parent = c.gui
	bo(xn, 14)
	local cau = nhan(xn, "", 16, true)
	cau.Name = "Cau"
	cau.AutomaticSize = Enum.AutomaticSize.None
	cau.TextXAlignment = Enum.TextXAlignment.Center
	cau.Position = UDim2.fromOffset(14, 12)
	cau.Size = UDim2.new(1, -28, 0, 70)
	cau.ZIndex = 21
	local dy = nut(xn, "✔", MAU.la, UDim2.new(0.5, -21, 0, 44))
	dy.Name = "DongY"
	dy.Position = UDim2.new(0, 14, 1, -56)
	dy.ZIndex = 21
	local thoi = nut(xn, "Thôi", MAU.the, UDim2.new(0.5, -21, 0, 44))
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

	-- bảng nhà xe (#118): gọn ở dưới màn hình để vẫn nhìn thấy hàng xe
	local px = Instance.new("Frame")
	px.Name = "BangNhaXe"
	px.AnchorPoint = Vector2.new(0.5, 1)
	px.Position = UDim2.new(0.5, 0, 1, -14)
	px.Size = UDim2.fromOffset(440, 176)
	px.BackgroundColor3 = MAU.nen
	px.BackgroundTransparency = 0.08
	px.Visible = false
	px.ZIndex = 5
	px.Parent = c.gui
	bo(px, 14)
	local tdx = nhan(px, "🎫 Nhà xe · bác trông xe", 13, true, MAU.phu)
	tdx.AutomaticSize = Enum.AutomaticSize.None
	tdx.Position = UDim2.fromOffset(14, 8)
	tdx.Size = UDim2.new(1, -90, 0, 18)
	local dongX = nut(px, "Đóng", MAU.the2, UDim2.fromOffset(64, 30))
	dongX.Name = "Dong"
	dongX.AnchorPoint = Vector2.new(1, 0)
	dongX.Position = UDim2.new(1, -8, 0, 6)
	dongX.TextSize = 13
	dongX.Activated:Connect(CuaHangXe.Dong)
	local truoc = nut(px, "◀", MAU.the2, UDim2.fromOffset(40, 40))
	truoc.Name = "Truoc"
	truoc.Position = UDim2.fromOffset(10, 40)
	truoc.TextSize = 20
	truoc.Activated:Connect(function()
		doiChon(-1)
	end)
	local sau = nut(px, "▶", MAU.the2, UDim2.fromOffset(40, 40))
	sau.Name = "Sau"
	sau.AnchorPoint = Vector2.new(1, 0)
	sau.Position = UDim2.new(1, -10, 0, 40)
	sau.TextSize = 20
	sau.Activated:Connect(function()
		doiChon(1)
	end)
	local ten = nhan(px, "", 17, true)
	ten.Name = "Ten"
	ten.AutomaticSize = Enum.AutomaticSize.None
	ten.TextXAlignment = Enum.TextXAlignment.Center
	ten.Position = UDim2.fromOffset(56, 38)
	ten.Size = UDim2.new(1, -112, 0, 22)
	local tt = nhan(px, "", 12, false, MAU.phu)
	tt.Name = "ThongTin"
	tt.AutomaticSize = Enum.AutomaticSize.None
	tt.TextXAlignment = Enum.TextXAlignment.Center
	tt.Position = UDim2.fromOffset(56, 60)
	tt.Size = UDim2.new(1, -112, 0, 32)
	local lay = nut(px, "🎫 Lấy xe này", MAU.la, UDim2.new(0.42, -16, 0, 38))
	lay.TextSize = 14
	lay.Name = "Lay"
	lay.Position = UDim2.new(0, 12, 0, 98)
	lay.Activated:Connect(function()
		local d = duLieuGara
		local x = d and d.ds[nx.chon]
		if remote and x and not x.dangDung then
			remote:FireServer("DoiXe", x.ma)
		end
	end)
	local bien = nut(px, "🔢 Gắn biển [B]", MAU.xanh, UDim2.new(0.29, -8, 0, 38))
	bien.Name = "Bien"
	bien.TextSize = 13
	bien.Position = UDim2.new(0.42, 2, 0, 98)
	bien.Activated:Connect(function()
		if ui.chonBien.Visible then
			ui.chonBien.Visible = false
		else
			veChonBien()
		end
	end)
	local sac = nut(px, "🔌 Sạc", MAU.the2, UDim2.new(0.29, -10, 0, 38))
	sac.TextSize = 13
	sac.Name = "Sac"
	sac.AnchorPoint = Vector2.new(1, 0)
	sac.Position = UDim2.new(1, -12, 0, 98)
	sac.Activated:Connect(function()
		local d = duLieuGara
		local x = d and d.ds[nx.chon]
		if remote and x then
			remote:FireServer("SacGara", x.ma)
		end
	end)
	local cho = nhan(px, "", 11, false, MAU.phu)
	cho.Name = "Cho"
	cho.AutomaticSize = Enum.AutomaticSize.None
	cho.Position = UDim2.fromOffset(14, 144)
	cho.Size = UDim2.new(1, -64, 0, 26)
	local them = nut(px, "+", MAU.the2, UDim2.fromOffset(40, 26))
	them.Name = "Them"
	them.TextSize = 22
	them.AnchorPoint = Vector2.new(1, 0)
	them.Position = UDim2.new(1, -12, 0, 144)
	ganGiu(them, function()
		local d = duLieuGara
		if d and d.giaChoMoi then
			xacNhan(string.format("Thêm chỗ gara thứ %d giá %s?", d.soCho + 1, tien(d.giaChoMoi)), "✔ Thêm chỗ", function()
				if remote then
					remote:FireServer("MuaCho")
				end
			end)
		end
	end)
	ui.nhaXe = px
	-- bảng chọn biển (nằm ngay trên bảng nhà xe)
	local cb = Instance.new("Frame")
	cb.Name = "ChonBien"
	cb.AnchorPoint = Vector2.new(0.5, 1)
	cb.Position = UDim2.new(0.5, 0, 1, -198)
	cb.Size = UDim2.fromOffset(440, 0)
	cb.AutomaticSize = Enum.AutomaticSize.Y
	cb.BackgroundColor3 = MAU.nen
	cb.BackgroundTransparency = 0.04
	cb.Visible = false
	cb.ZIndex = 6
	cb.Parent = c.gui
	bo(cb, 14)
	local lo5 = Instance.new("UIListLayout")
	lo5.Padding = UDim.new(0, 6)
	lo5.SortOrder = Enum.SortOrder.LayoutOrder
	lo5.Parent = cb
	local dem3 = Instance.new("UIPadding")
	dem3.PaddingLeft, dem3.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	dem3.PaddingTop, dem3.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
	dem3.Parent = cb
	ui.chonBien = cb

	-- dòng báo + dải lái thử
	local bt = Instance.new("TextLabel")
	bt.Name = "BaoCuaHang"
	bt.AnchorPoint = Vector2.new(0.5, 0)
	bt.Position = UDim2.new(0.5, 0, 0, 64)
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

	local lt = Instance.new("Frame")
	lt.Name = "DaiLaiThu"
	lt.AnchorPoint = Vector2.new(0.5, 0)
	lt.Position = UDim2.new(0.5, 0, 0, 10)
	lt.Size = UDim2.fromOffset(330, 40)
	lt.BackgroundColor3 = MAU.cam
	lt.Visible = false
	lt.Parent = c.gui
	bo(lt, 12)
	local ltChu = nhan(lt, "", 15, true)
	ltChu.AutomaticSize = Enum.AutomaticSize.None
	ltChu.Position = UDim2.fromOffset(12, 0)
	ltChu.Size = UDim2.new(1, -100, 1, 0)
	ltChu.TextXAlignment = Enum.TextXAlignment.Left
	local ltDung = nut(lt, "Dừng", Color3.fromRGB(90, 50, 20), UDim2.fromOffset(80, 30))
	ltDung.AnchorPoint = Vector2.new(1, 0.5)
	ltDung.Position = UDim2.new(1, -6, 0.5, 0)
	ltDung.TextSize = 13
	ltDung.Activated:Connect(function()
		local r = ReplicatedStorage:FindFirstChild("Remotes")
		local xe = r and r:FindFirstChild("XeYeuCau")
		if xe and xe:IsA("RemoteEvent") then
			xe:FireServer("ThoiLaiThu")
		end
	end)
	ui.daiLaiThu, ui.daiLaiThuChu = lt, ltChu
end

-- ===================== MỖI KHUNG HÌNH (thưa) =====================
local tg = 0
local nutLoai = ""
local function moPhimE(bat: boolean)
	bat = false -- #129: phím E mở cửa hàng / nhà xe do Client/HanhDong giữ (nút hành động chung)
	if bat then
		ContextActionService:BindActionAtPriority("CuaHangXe_Mo", function(_, trangThai: Enum.UserInputState): Enum.ContextActionResult
			if trangThai == Enum.UserInputState.Begin and nutLoai ~= "" and che == "" then
				mo(nutLoai)
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end, false, 1500, Enum.KeyCode.E)
	else
		ContextActionService:UnbindAction("CuaHangXe_Mo")
	end
end

local function capNhat(dt: number)
	local c = nc
	if not c then
		return
	end
	if ui.bao.Visible and os.clock() > baoDen then
		ui.bao.Visible = false
	end
	-- dải lái thử
	local ltMa = nguoiChoi:GetAttribute("LaiThuMau")
	local ltDen = nguoiChoi:GetAttribute("LaiThuDen")
	if typeof(ltMa) == "string" and typeof(ltDen) == "number" and nguoiChoi:GetAttribute("ThiThucHanh") ~= true then -- 4.9: đang thi thì Client/SatHach có dải riêng
		local ts = ThongSoXe.Lay(ltMa)
		local con = math.max(0, ltDen - workspace:GetServerTimeNow())
		ui.daiLaiThuChu.Text = string.format("🛵 Lái thử %s · còn %s", if ts then ts.ten else "", DonVi.DinhDangThoiGian(math.ceil(con)))
		ui.daiLaiThu.Visible = true
	else
		ui.daiLaiThu.Visible = false
	end
	tg += dt
	if tg < 0.2 then
		return
	end
	tg = 0
	local dangLai = c.dangLai() or typeof(ltMa) == "string"
	local kcCH, kcGara = kcToi("ViTriCuaHang"), kcToi("ViTriGara")
	-- tự đóng bảng khi đi xa / lên xe
	if che ~= "" and (dangLai or (che == "CuaHang" and kcCH > XA_DONG) or (che == "Gara" and kcGara > XA_DONG)) then
		CuaHangXe.Dong()
	end
	local loai = if dangLai then "" elseif kcCH <= GAN_MO then "CuaHang" elseif kcGara <= GAN_MO then "Gara" else ""
	if loai ~= nutLoai then
		nutLoai = loai
		moPhimE(loai ~= "")
	end
	-- #129: nút hành động chung (ưu tiên 60, chạm là mở)
	ui.nutMo.Visible = false
	if loai ~= "" and che == "" then
		HanhDong.Dat("CuaHangXe", if loai == "CuaHang" then "🛵 Cửa hàng xe" else "🎫 Đưa vé lấy xe", MAU.xanh, false, function()
			if nutLoai ~= "" and che == "" then
				mo(nutLoai)
			end
		end, 60, if loai == "CuaHang" then kcCH else kcGara)
	else
		HanhDong.Dat("CuaHangXe", nil)
	end
end

-- ===================== SERVER BÁO =====================
local function nhanBao(loai: string, d: { [string]: any })
	if loai == "Gara" then
		duLieuGara = d
		if che == "Gara" then
			if typeof(d.ds) == "table" then
				bayXe(d.ds)
			end
			veNhaXe()
		end
	elseif loai == "Loi" then
		bao("⚠️ " .. tostring(d.chu or ""), 3.5, MAU.do_)
	elseif loai == "DaMua" then
		CuaHangXe.Dong()
		bao(string.format("🎉 Hôm nay tôi đã lên đời %s!%s\nXe cũ đã cất vào gara · bấm 🛵 Lấy xe để dắt xe mới ra", tostring(d.ten),
			if d.bienSo and d.bienSo ~= "" then ("\nBiển số " .. tostring(d.bienSo)) else ""), 7, MAU.la)
	elseif loai == "DaDoiXe" then
		nx.chon = 1 -- xe vừa lấy thành xe đang dùng, đứng đầu danh sách
		bao("🧓 Bác trông xe: " .. tostring(d.ten) .. " của cháu đây, đi cẩn thận nhé! · bấm 🛵 Lấy xe để dắt ra", 5, MAU.la)
	elseif loai == "DaMuaCho" then
		bao(string.format("🏠 Gara giờ có %d chỗ", d.soCho or 0), 3, MAU.la)
	elseif loai == "Bien" then
		duLieuBien = d
		if che == "CuaHang" and tabCap == TAB_BIEN then
			veBien()
		end
	elseif loai == "DaMuaBien" then
		ui.oBien.Text = ""
		bao("🔢 Đã mua biển " .. tostring(d.so) .. " · vào kho biển\n🧓 Về nhà xe nhà trọ nhờ bác trông xe gắn vào xe nhé", 6, MAU.la)
	elseif loai == "DaGanBien" then
		ui.chonBien.Visible = false
		bao(string.format("🧓 Bác trông xe: Bác %s cho %s rồi · %s", if d.goc then "trả biển gốc" else "gắn biển", tostring(d.ten), tostring(d.so)), 4, MAU.la)
	elseif loai == "DaSac" then
		bao("🔌 Bác đã cắm sạc cho xe trong nhà xe · đầy sau khoảng 3 phút chơi", 3, MAU.la)
	end
end

-- lên cấp shipper: thông báo + xe vừa mở khóa
local capCu = 0
local function khiDoiCap()
	local cap = attSo("CapShipper", 1)
	if capCu > 0 and cap > capCu then
		local moKhoa: { string } = {}
		for _, ts in ThongSoXe.DS do
			if ts.banCap and (ts.capShipper or 1) > capCu and (ts.capShipper or 1) <= cap then
				table.insert(moKhoa, ts.ten)
			end
		end
		bao(string.format("🏅 Lên cấp shipper %d!%s", cap, if #moKhoa > 0 then ("\nMở khóa ở cửa hàng xe: " .. table.concat(moKhoa, ", ")) else ""), 5, MAU.vang)
		ui.bao.TextColor3 = Color3.fromRGB(30, 30, 30)
		task.delay(5, function()
			ui.bao.TextColor3 = Color3.new(1, 1, 1)
		end)
	end
	capCu = cap
	veLai()
end

-- ===================== KHỞI TẠO =====================
function CuaHangXe.KhoiTao(c: NgCanh)
	nc = c
	taoGiaoDien()
	ui.nutMo.Activated:Connect(function()
		if nutLoai ~= "" then
			mo(nutLoai)
		end
	end)
	RunService.Heartbeat:Connect(capNhat)
	capCu = attSo("CapShipper", 0)
	nguoiChoi:GetAttributeChangedSignal("CapShipper"):Connect(khiDoiCap)
	for _, ten in { "Tien", "SoXeGara", "SoChoGara" } do
		nguoiChoi:GetAttributeChangedSignal(ten):Connect(function()
			if che == "CuaHang" then
				veCuaHang()
			elseif che == "Gara" then
				veNhaXe()
			end
		end)
	end
	task.spawn(function()
		local Remotes = ReplicatedStorage:WaitForChild("Remotes")
		local r = Remotes:WaitForChild("CuaHangXe") :: RemoteEvent
		remote = r
		r.OnClientEvent:Connect(function(loai: any, duLieu: any)
			if typeof(loai) == "string" then
				nhanBao(loai, if typeof(duLieu) == "table" then duLieu else {})
			end
		end)
		local tb = Remotes:WaitForChild("XeThongBao") :: RemoteEvent
		tb.OnClientEvent:Connect(function(loai: any, d: any)
			if loai == "LaiThuXong" and typeof(d) == "table" and not d.satHach then -- 4.9: thi xong thì Client/SatHach báo kết quả
				bao("🛵 " .. tostring(d.lyDo or "Hết lái thử") .. " · đã đưa bạn về cửa hàng", 4)
			elseif loai == "RutSacGara" and typeof(d) == "table" then
				bao(string.format("🔌 Rút sạc gara · pin %d%%%s", d.pin or 0, if (d.hoan or 0) > 0 then (" · hoàn " .. tien(d.hoan)) else ""), 4)
			end
		end)
	end)
end

return CuaHangXe
