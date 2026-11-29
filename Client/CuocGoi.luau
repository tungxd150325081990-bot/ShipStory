--!strict
-- CuocGoi (ModuleScript, StarterPlayerScripts/Client) — bước 3.10 (#103): màn hình cuộc gọi khi khách có dấu hiệu bom hàng
-- CHỈ HIỂN THỊ: server (OrderService) quyết định bom / gọi lại / cứu đơn; client chỉ gửi "GoiLai", "BaoBom", "BoTraHang".
--   • Còn ~33 m tới nơi giao, app tự gọi báo khách. Khách có dấu hiệu bom → hiện cuộc gọi:
--     không nghe máy / "em đang xuống" (cứu được: 📞 Gọi lại tối đa 2 lần, hoặc 💣 Báo bom để đi tiếp);
--     đổi ý / vắng nhà / "em không đặt" (không cứu được: nghe xong là chốt bom).
--   • Cứu được → "khách đang ra nhận hàng" (khách ra đứng chờ ở cửa như đơn thường).
--   • Bị bom → app bù 30%; đồ ăn thì ăn luôn; tạp hóa / hàng giá trị: mang trả quán trong 3 phút (+20%) hoặc "Thôi, không trả".

local TweenService = game:GetService("TweenService")

local CuocGoi = {}

local MAU = {
	nen = Color3.fromRGB(18, 20, 26),
	the = Color3.fromRGB(38, 42, 54),
	chu = Color3.fromRGB(235, 238, 245),
	phu = Color3.fromRGB(150, 156, 170),
	xanh = Color3.fromRGB(40, 160, 80),
	do_ = Color3.fromRGB(200, 60, 50),
	vang = Color3.fromRGB(255, 196, 40),
}

local ui: { [string]: any } = {}
local guiYeuCau: (string, string) -> () = function() end
local donId: string? = nil
local phien = 0 -- tăng mỗi lần đổi trạng thái để dừng hiệu ứng chuông cũ

local function bo(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end

local function nhan(cha: Instance, thu: number, coChu: number, dam: boolean, mau: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 0, 0)
	t.AutomaticSize = Enum.AutomaticSize.Y
	t.Font = if dam then Enum.Font.GothamBold else Enum.Font.GothamMedium
	t.TextSize = coChu
	t.TextColor3 = mau
	t.TextWrapped = true
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.LayoutOrder = thu
	t.ZIndex = 61
	t.Text = ""
	t.Parent = cha
	return t
end

local function nutBam(cha: Instance, mau: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.5, -5, 0, 40)
	b.BackgroundColor3 = mau
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextWrapped = true
	b.ZIndex = 61
	b.Parent = cha
	bo(b, 10)
	return b
end

local function an()
	phien += 1
	donId = nil
	ui.khung.Visible = false
end

local function hien()
	local k = ui.khung :: Frame
	if not k.Visible then
		k.Visible = true
		-- trượt nhẹ từ dưới lên (giữa màn hình, phía trên đồng hồ tốc độ; không che cần lái bên trái)
		k.Position = UDim2.new(0.5, 0, 0.5, 30)
		TweenService:Create(k, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
	end
end

-- đặt 2 nút (nil = ẩn nút)
local function datNut(trai: string?, phai: string?)
	ui.nutTrai.Visible, ui.nutPhai.Visible = trai ~= nil, phai ~= nil
	ui.nutTrai.Text, ui.nutPhai.Text = trai or "", phai or ""
	ui.hangNut.Visible = trai ~= nil or phai ~= nil
	-- 1 nút thì nút đó chiếm cả hàng
	ui.nutTrai.Size = if phai then UDim2.new(0.5, -5, 0, 40) else UDim2.new(1, 0, 0, 40)
	ui.nutPhai.Size = if trai then UDim2.new(0.5, -5, 0, 40) else UDim2.new(1, 0, 0, 40)
end

-- chuông đổ: "📞 Đang gọi lại . . ." chạy dấu chấm tới khi đổi trạng thái
local function chuong(chu: string, giay: number?)
	phien += 1
	local p = phien
	task.spawn(function()
		local t0 = os.clock()
		local i = 0
		while p == phien and ui.khung.Visible do
			i = i % 3 + 1
			local con = if giay then string.format(" · %d", math.max(0, math.ceil(giay - (os.clock() - t0)))) else ""
			ui.trangThai.Text = chu .. string.rep(" .", i) .. con
			task.wait(0.4)
		end
	end)
end

local hanhDongTrai: (() -> ())? = nil
local hanhDongPhai: (() -> ())? = nil

-- ===================== API (LaiThuXe gọi khi server báo) =====================
-- info = { th, cau, luot, cuu, khach }
function CuocGoi.Hien(id: string, info: { [string]: any })
	donId = id
	hien()
	ui.tieuDe.Text = "📞 Gọi cho khách" .. (if info.khach then " · " .. tostring(info.khach) else "")
	ui.cau.Text = tostring(info.cau)
	ui.cau.TextColor3 = MAU.chu
	ui.phu.Text = ""
	if info.th == "DangXuong" then
		datNut(nil, "💣 Báo bom")
		hanhDongTrai, hanhDongPhai = nil, function()
			guiYeuCau("BaoBom", id)
		end
		chuong("⏳ Chờ khách xuống", 15)
	elseif info.cuu then
		local luot = tonumber(info.luot) or 0
		datNut(if luot > 0 then string.format("📞 Gọi lại (%d)", luot) else nil, "💣 Báo bom")
		hanhDongTrai = function()
			guiYeuCau("GoiLai", id)
		end
		hanhDongPhai = function()
			guiYeuCau("BaoBom", id)
		end
		phien += 1
		ui.trangThai.Text = if luot > 0 then "Gọi lại thử xem, hoặc báo bom để đi tiếp" else "Hết lượt gọi lại"
	else
		datNut(nil, nil)
		hanhDongTrai, hanhDongPhai = nil, nil
		phien += 1
		ui.trangThai.Text = "😕 Khách không nhận hàng…"
	end
end

function CuocGoi.DangGoiLai(id: string, luot: number)
	if donId ~= id then
		return
	end
	ui.cau.Text = "Tút… tút…"
	datNut(nil, nil)
	chuong("📞 Đang gọi lại", 8)
	ui.phu.Text = string.format("Còn %d lượt gọi lại", luot)
end

function CuocGoi.CuuDuoc(id: string, cau: string)
	if donId ~= id then
		return
	end
	phien += 1
	ui.cau.Text = tostring(cau)
	ui.cau.TextColor3 = MAU.vang
	ui.trangThai.Text = "✅ Khách nghe máy, đang ra nhận hàng!"
	ui.phu.Text = "Cứu đơn thành công: nhận đủ tiền công"
	datNut(nil, nil)
	local p = phien
	task.delay(3, function()
		if p == phien then
			an()
		end
	end)
end

-- info = { tien, an, traVe, thuong, giay, cau }
function CuocGoi.BiBom(id: string, info: { [string]: any }, dinhDangTien: (number) -> string)
	donId = id
	hien()
	phien += 1
	ui.tieuDe.Text = "💣 Bị bom hàng"
	ui.cau.Text = tostring(info.cau)
	ui.cau.TextColor3 = MAU.chu
	ui.trangThai.Text = "App bù 30% tiền công: +" .. dinhDangTien(tonumber(info.tien) or 0)
	if info.an then
		ui.phu.Text = "Đồ ăn bị bom: shipper ăn luôn cho đỡ phí 🍜"
		datNut("OK, đi tiếp", nil)
		hanhDongTrai, hanhDongPhai = an, nil
		local p = phien
		task.delay(8, function()
			if p == phien then
				an()
			end
		end)
	else
		ui.phu.Text = string.format("Mang trả về quán trong %d phút để nhận thêm +%s", math.floor((tonumber(info.giay) or 180) / 60),
			dinhDangTien(tonumber(info.thuong) or 0))
		datNut("↩️ Mang trả quán", "Thôi, không trả")
		hanhDongTrai = an
		hanhDongPhai = function()
			guiYeuCau("BoTraHang", id)
			an()
		end
		local p = phien
		task.delay(10, function() -- không bấm gì: mặc định mang trả (thẻ đơn đã chỉ đường về quán)
			if p == phien then
				an()
			end
		end)
	end
end

function CuocGoi.An()
	an()
end

function CuocGoi.KhoiTao(gui: ScreenGui, gui_: (string, string) -> ())
	guiYeuCau = gui_
	local k = Instance.new("Frame")
	k.Name = "CuocGoi"
	k.AnchorPoint = Vector2.new(0.5, 0.5)
	k.Position = UDim2.new(0.5, 0, 0.5, 0)
	k.Size = UDim2.fromOffset(330, 0)
	k.AutomaticSize = Enum.AutomaticSize.Y
	k.BackgroundColor3 = MAU.nen
	k.BackgroundTransparency = 0.05
	k.Visible = false
	k.ZIndex = 60
	k.Parent = gui
	bo(k, 18)
	local vien = Instance.new("UIStroke")
	vien.Thickness = 2
	vien.Color = Color3.fromRGB(70, 76, 90)
	vien.Parent = k
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 12), UDim.new(0, 12)
	dem.Parent = k
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 6)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.HorizontalAlignment = Enum.HorizontalAlignment.Center
	ds.Parent = k
	ui.khung = k
	ui.tieuDe = nhan(k, 1, 15, true, MAU.chu)
	ui.cau = nhan(k, 2, 16, true, MAU.chu)
	ui.trangThai = nhan(k, 3, 13, false, MAU.phu)
	ui.phu = nhan(k, 4, 12, false, MAU.vang)
	local hang = Instance.new("Frame")
	hang.BackgroundTransparency = 1
	hang.Size = UDim2.new(1, 0, 0, 40)
	hang.LayoutOrder = 5
	hang.ZIndex = 60
	hang.Parent = k
	local dsNut = Instance.new("UIListLayout")
	dsNut.FillDirection = Enum.FillDirection.Horizontal
	dsNut.Padding = UDim.new(0, 10)
	dsNut.SortOrder = Enum.SortOrder.LayoutOrder
	dsNut.Parent = hang
	ui.hangNut = hang
	ui.nutTrai = nutBam(hang, MAU.xanh)
	ui.nutTrai.LayoutOrder = 1
	ui.nutPhai = nutBam(hang, MAU.do_)
	ui.nutPhai.LayoutOrder = 2
	ui.nutTrai.Activated:Connect(function()
		local f = hanhDongTrai
		if f then
			f()
		end
	end)
	ui.nutPhai.Activated:Connect(function()
		local f = hanhDongPhai
		if f then
			f()
		end
	end)
	-- giữ ui.phu ẩn khi trống cho gọn
	ui.phu:GetPropertyChangedSignal("Text"):Connect(function()
		ui.phu.Visible = ui.phu.Text ~= ""
	end)
end

return CuocGoi
