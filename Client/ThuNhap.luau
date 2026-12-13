--!strict
-- ThuNhap (ModuleScript, StarterPlayerScripts/Client) — bước 3.9 (#102): tab 💰 Thu nhập trong app Ship Phố + "ting ting" ví
-- CHỈ HIỂN THỊ: mọi số liệu do server (ServerModules/SoThuNhap) tính và gửi qua Remote "ThuNhap"; client chỉ xin xem.
--   • Hôm nay (lần chơi này): thực nhận = tiền công + tiền vào khác − xăng / sạc − tiền ra khác; số đơn; trung bình / phút;
--     tỉ lệ nhận đơn + chuỗi 🔥 (#92, chỉ để xem); sao khách chấm.
--   • Ví: số dư + lịch sử ví (50 dòng gần nhất).
--   • Đơn gần đây: 20 biên nhận, chạm để xem lại đủ dòng (tiền thu hộ ghi riêng, không vào ví).
--   • Từ trước tới nay: tổng đơn, km, tiền công, xăng, điểm khách chấm, tỉ lệ nhận đơn, thời gian chơi.
--   • Tiền vào ví: số dư hiện giữa phía trên màn hình, chạy lên từ số cũ tới số mới (~1,2 giây) rồi mờ đi.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DonVi = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DonVi") :: ModuleScript) :: any
local KinhNghiem = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("KinhNghiem") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer
local ThuNhap = {}
ThuNhap.cuon = nil :: ScrollingFrame? -- #131: khung cuộn của tab (Client/NhaTro gắn thẻ tiền trọ)

local MAU = {
	the = Color3.fromRGB(30, 33, 42),
	the2 = Color3.fromRGB(38, 42, 54),
	chu = Color3.fromRGB(235, 238, 245),
	phu = Color3.fromRGB(150, 156, 170),
	xanh = Color3.fromRGB(60, 200, 110),
	do_ = Color3.fromRGB(240, 90, 80),
	cam = Color3.fromRGB(232, 120, 20),
	vang = Color3.fromRGB(255, 196, 40),
}

local ui: { [string]: any } = {}
local soLieu: { [string]: any }? = nil
local luc = 0 -- os.clock() lúc nhận số liệu
local moRong: { [string]: boolean } = {} -- biên nhận đang mở rộng (theo khóa t..ten)
local moVi = false -- đang mở lịch sử ví
local xinLuc = -math.huge
local remote: RemoteEvent? = nil

-- ===================== TIỆN ÍCH =====================
local function bo(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end

local function chu(cha: Instance, noiDung: string, coChu: number, dam: boolean?, mau: Color3?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 0, 0)
	t.AutomaticSize = Enum.AutomaticSize.Y
	t.TextColor3 = mau or MAU.chu
	t.Font = if dam then Enum.Font.GothamBold else Enum.Font.GothamMedium
	t.TextSize = coChu
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextWrapped = true
	t.RichText = false
	t.Text = noiDung
	t.Parent = cha
	return t
end

local function tienDau(so: number): string
	if so > 0 then
		return "+" .. DonVi.DinhDangTien(so)
	elseif so < 0 then
		return "−" .. DonVi.DinhDangTien(-so)
	end
	return DonVi.DinhDangTien(0)
end

local function soThapPhan(x: number): string
	return (string.gsub(string.format("%.1f", x), "%.", ","))
end

local function thoiLuong(giay: number): string
	local g = math.max(0, math.floor(giay))
	if g < 3600 then
		return string.format("%d phút", g // 60)
	end
	return string.format("%d giờ %02d phút", g // 3600, (g % 3600) // 60)
end

local function luc_truoc(t: number): string
	local sd = soLieu :: any
	local bayGio = sd.bayGio + (os.clock() - luc)
	local g = math.max(0, bayGio - t)
	if g < 60 then
		return "vừa xong"
	elseif g < 3600 then
		return string.format("%d phút trước", g // 60)
	elseif g < 86400 then
		return string.format("%d giờ trước", g // 3600)
	end
	return string.format("%d ngày trước", g // 86400)
end

local function saoChu(sao: number): string
	return string.rep("⭐", math.clamp(sao, 0, 5))
end

-- khung thẻ có lề trong + xếp dọc
local function the(cha: Instance, thu: number, mau: Color3?): Frame
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.BackgroundColor3 = mau or MAU.the
	f.LayoutOrder = thu
	f.Parent = cha
	bo(f, 10)
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	dem.Parent = f
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 3)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = f
	return f
end

-- 1 dòng "nhãn ............ giá trị"
local function hang(cha: Instance, thu: number, nhan: string, giaTri: string, mauGT: Color3?)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.new(1, 0, 0, 18)
	f.LayoutOrder = thu
	f.Parent = cha
	local a = Instance.new("TextLabel")
	a.BackgroundTransparency = 1
	a.Size = UDim2.new(0.62, 0, 1, 0)
	a.Font = Enum.Font.GothamMedium
	a.TextSize = 12
	a.TextColor3 = MAU.phu
	a.TextXAlignment = Enum.TextXAlignment.Left
	a.TextTruncate = Enum.TextTruncate.AtEnd
	a.Text = nhan
	a.Parent = f
	local b = Instance.new("TextLabel")
	b.BackgroundTransparency = 1
	b.AnchorPoint = Vector2.new(1, 0)
	b.Position = UDim2.fromScale(1, 0)
	b.Size = UDim2.new(0.4, 0, 1, 0)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextColor3 = mauGT or MAU.chu
	b.TextXAlignment = Enum.TextXAlignment.Right
	b.Text = giaTri
	b.Parent = f
end

-- ===================== VẼ TAB =====================
local function ve()
	local cuon = ui.cuon :: ScrollingFrame
	for _, c in cuon:GetChildren() do
		if not c:IsA("UIListLayout") and not c:IsA("UIPadding") and c.Name ~= "TheTro" then -- #131: thẻ tiền trọ do Client/NhaTro giữ
			c:Destroy()
		end
	end
	local sd = soLieu
	if not sd then
		chu(cuon, "Đang tải số liệu…", 13, false, MAU.phu)
		return
	end
	local p = sd.phien
	local giayChoi = p.giay + (os.clock() - luc)

	-- ① HÔM NAY (lần chơi này)
	local t1 = the(cuon, 1, MAU.the2)
	chu(t1, "📅 Lần chơi này · " .. thoiLuong(giayChoi), 12, true, MAU.phu).LayoutOrder = 1
	local thucNhan = p.thuDon + p.thuKhac - p.chiXe - p.chiKhac
	local lon = chu(t1, tienDau(thucNhan), 26, true, if thucNhan >= 0 then MAU.xanh else MAU.do_)
	lon.LayoutOrder = 2
	-- Sửa 11/12 (soát lại): nhãn ghi đủ các khoản đúng như phép tính thucNhan ở trên (trước bỏ sót tiền bù / thưởng và chi khác)
	chu(t1, "Thực nhận = tiền công + tiền bù / thưởng − xăng / sạc − chi khác", 11, false, MAU.phu).LayoutOrder = 3
	hang(t1, 4, "📦 Đơn đã giao", tostring(p.soDon))
	hang(t1, 5, "💵 Tiền công", tienDau(p.thuDon), MAU.xanh)
	if p.thuKhac > 0 then
		hang(t1, 6, "🎁 Tiền bù / thưởng", tienDau(p.thuKhac), MAU.xanh)
	end
	hang(t1, 7, "⛽ Xăng / sạc", tienDau(-p.chiXe), if p.chiXe > 0 then MAU.do_ else nil)
	if p.chiKhac > 0 then
		hang(t1, 8, "🧾 Chi khác", tienDau(-p.chiKhac), MAU.do_)
	end
	local phut = math.max(1, giayChoi / 60)
	hang(t1, 9, "⏱️ TB mỗi phút", DonVi.DinhDangTien(math.floor(thucNhan / phut / 100 + 0.5) * 100))
	local tongNo = p.noNhan + p.noBoQua
	hang(t1, 10, "✅ Tỉ lệ nhận đơn",
		if tongNo > 0 then string.format("%d%% (%d/%d)", math.floor(p.noNhan / tongNo * 100 + 0.5), p.noNhan, tongNo) else "—")
	hang(t1, 11, "🔥 Chuỗi nhận đơn", string.format("%d / 5", sd.chuoi))
	hang(t1, 12, "⭐ Khách chấm", if p.soDon > 0 then soThapPhan(p.saoTong / p.soDon) .. " / 5" else "—", MAU.vang)
	if (p.biBom or 0) > 0 or (p.cuuDon or 0) > 0 then
		hang(t1, 13, "💣 Bom / cứu đơn", string.format("%d · %d", p.biBom or 0, p.cuuDon or 0))
	end

	-- ② VÍ
	local t2 = the(cuon, 2)
	hang(t2, 1, "💰 Số dư ví", DonVi.DinhDangTien(nguoiChoi:GetAttribute("Tien") or sd.soDu))
	local nutVi = Instance.new("TextButton")
	nutVi.Size = UDim2.new(1, 0, 0, 26)
	nutVi.LayoutOrder = 2
	nutVi.BackgroundColor3 = MAU.the2
	nutVi.TextColor3 = MAU.chu
	nutVi.Font = Enum.Font.GothamBold
	nutVi.TextSize = 12
	nutVi.Text = if moVi then "Lịch sử ví ▴" else "Lịch sử ví ▾"
	nutVi.Parent = t2
	bo(nutVi, 8)
	nutVi.Activated:Connect(function()
		moVi = not moVi
		ve()
	end)
	if moVi then
		if #sd.vi == 0 then
			chu(t2, "Chưa có giao dịch nào.", 11, false, MAU.phu).LayoutOrder = 3
		end
		for i, g in sd.vi do
			local f = Instance.new("Frame")
			f.BackgroundTransparency = 1
			f.Size = UDim2.new(1, 0, 0, 30)
			f.LayoutOrder = 2 + i
			f.Parent = t2
			local a = Instance.new("TextLabel")
			a.BackgroundTransparency = 1
			a.Size = UDim2.new(0.66, 0, 0, 16)
			a.Font = Enum.Font.GothamMedium
			a.TextSize = 11
			a.TextColor3 = MAU.chu
			a.TextXAlignment = Enum.TextXAlignment.Left
			a.TextTruncate = Enum.TextTruncate.AtEnd
			a.Text = tostring(g.lyDo)
			a.Parent = f
			local b2 = Instance.new("TextLabel")
			b2.BackgroundTransparency = 1
			b2.Position = UDim2.fromOffset(0, 15)
			b2.Size = UDim2.new(1, 0, 0, 14)
			b2.Font = Enum.Font.Gotham
			b2.TextSize = 10
			b2.TextColor3 = MAU.phu
			b2.TextXAlignment = Enum.TextXAlignment.Left
			b2.Text = luc_truoc(g.t) .. " · số dư " .. DonVi.DinhDangTien(g.du)
			b2.Parent = f
			local c = Instance.new("TextLabel")
			c.BackgroundTransparency = 1
			c.AnchorPoint = Vector2.new(1, 0)
			c.Position = UDim2.fromScale(1, 0)
			c.Size = UDim2.new(0.34, 0, 0, 16)
			c.Font = Enum.Font.GothamBold
			c.TextSize = 12
			c.TextColor3 = if g.so >= 0 then MAU.xanh else MAU.do_
			c.TextXAlignment = Enum.TextXAlignment.Right
			c.Text = tienDau(g.so)
			c.Parent = f
		end
	end

	-- ③ ĐƠN GẦN ĐÂY
	chu(cuon, "🧾 Đơn gần đây" .. (if #sd.don > 0 then " · chạm để xem biên nhận" else ""), 12, true, MAU.phu).LayoutOrder = 3
	if #sd.don == 0 then
		chu(cuon, "Chưa giao đơn nào. Lên xe chờ đơn nổ, hoặc chọn đơn ở 🏪 Chợ đơn.", 12, false, MAU.phu).LayoutOrder = 4
	end
	for i, d in sd.don do
		local khoa = tostring(d.t) .. tostring(d.ten)
		local nutDon = Instance.new("TextButton")
		nutDon.Text = ""
		nutDon.AutoButtonColor = true
		nutDon.Size = UDim2.new(1, 0, 0, 0)
		nutDon.AutomaticSize = Enum.AutomaticSize.Y
		nutDon.BackgroundColor3 = MAU.the
		nutDon.LayoutOrder = 4 + i
		nutDon.Parent = cuon
		bo(nutDon, 10)
		local dem = Instance.new("UIPadding")
		dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
		dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 6), UDim.new(0, 6)
		dem.Parent = nutDon
		local ds = Instance.new("UIListLayout")
		ds.Padding = UDim.new(0, 2)
		ds.SortOrder = Enum.SortOrder.LayoutOrder
		ds.Parent = nutDon
		hang(nutDon, 1, tostring(d.ten), tienDau(d.tong), MAU.xanh)
		local phu = chu(nutDon, "→ " .. tostring(d.den), 11, false, MAU.phu)
		phu.LayoutOrder = 2
		phu.TextTruncate = Enum.TextTruncate.AtEnd
		phu.TextWrapped = false
		phu.AutomaticSize = Enum.AutomaticSize.None
		phu.Size = UDim2.new(1, 0, 0, 14)
		chu(nutDon, (if d.bom then "💣 Bị bom" else saoChu(d.sao)) .. "  ·  " .. luc_truoc(d.t), 11, false, MAU.phu).LayoutOrder = 3
		if moRong[khoa] then
			chu(nutDon, "📤 Lấy: " .. tostring(d.tu), 11, false).LayoutOrder = 4
			chu(nutDon, "📥 Giao: " .. tostring(d.den), 11, false).LayoutOrder = 5
			for j, dong in d.dong or {} do
				chu(nutDon, "• " .. tostring(dong), 11, false).LayoutOrder = 5 + j
			end
			if (d.thuHo or 0) > 0 then
				chu(nutDon, "💵 Thu hộ " .. DonVi.DinhDangTien(d.thuHo) .. " đã chuyển cho quán (không vào ví)", 11, false, MAU.phu).LayoutOrder = 40
			end
			if not d.bom then
				chu(nutDon, "💬 Khách: “" .. tostring(d.nhanXet) .. "”", 11, false, MAU.vang).LayoutOrder = 41
			end
		end
		nutDon.Activated:Connect(function()
			moRong[khoa] = not moRong[khoa]
			ve()
		end)
	end

	-- ④ TỪ TRƯỚC TỚI NAY
	local tg = sd.tong
	local t4 = the(cuon, 100)
	-- Sửa 11/12 (soát lại): mỗi dòng 1 LayoutOrder riêng (trước có 2 cặp trùng số 1 và 2 → thứ tự hiện không chắc chắn)
	chu(t4, "📊 Từ trước tới nay", 12, true, MAU.phu).LayoutOrder = 1
	chu(t4, "Tiền công, xăng, sao, tỉ lệ nhận đơn tính từ 29/11/2026", 10, false, MAU.phu).LayoutOrder = 2
	-- 3.11 (#113): cấp shipper + EXP
	local tongExp = nguoiChoi:GetAttribute("EXP")
	local cap, coExp, canExp = KinhNghiem.TuTong(if typeof(tongExp) == "number" then tongExp else 0)
	hang(t4, 3, "🏅 Cấp shipper", string.format("Cấp %d · %d/%d EXP", cap, coExp, canExp), MAU.vang)
	hang(t4, 4, "📦 Đơn đã giao", tostring(nguoiChoi:GetAttribute("SoDonDaGiao") or tg.soDon))
	local km = nguoiChoi:GetAttribute("TongKm")
	hang(t4, 5, "🛣️ Quãng đường", DonVi.DinhDangKhoangCach(DonVi.KmSangStuds(if typeof(km) == "number" then km else tg.km)))
	hang(t4, 6, "💵 Tiền công", tienDau(tg.thuDon), MAU.xanh)
	hang(t4, 7, "⛽ Xăng / sạc", tienDau(-tg.chiXe), if tg.chiXe > 0 then MAU.do_ else nil)
	hang(t4, 8, "⭐ Khách chấm", if tg.soLanSao > 0 then soThapPhan(tg.tongSao / tg.soLanSao) .. " / 5" else "—", MAU.vang)
	local no = tg.noNhan + tg.noBoQua
	hang(t4, 9, "✅ Tỉ lệ nhận đơn", if no > 0 then string.format("%d%%", math.floor(tg.noNhan / no * 100 + 0.5)) else "—")
	hang(t4, 10, "💣 Bom / cứu / trả", string.format("%d · %d · %d", tg.biBom or 0, tg.cuuDon or 0, tg.traHang or 0))
	local tgc = nguoiChoi:GetAttribute("TgChoi")
	hang(t4, 11, "⏱️ Thời gian chơi", thoiLuong(if typeof(tgc) == "number" then tgc else tg.giayChoi))
	local g = chu(cuon, "Tiền thu hộ (💵) không phải thu nhập: shipper chuyển hết cho quán. Tỉ lệ nhận đơn chỉ để xem, không ảnh hưởng gì.", 10, false, MAU.phu)
	g.LayoutOrder = 101
end

-- ===================== TING TING: SỐ DƯ CHẠY LÊN =====================
local function taoTing(gui: ScreenGui)
	local f = Instance.new("Frame")
	f.Name = "TingVi"
	f.AnchorPoint = Vector2.new(0.5, 0)
	f.Position = UDim2.new(0.5, 0, 0, 124) -- Sửa 11/12 (soát lại): mỗi thông báo giữa trên có 1 hàng riêng, hiện cùng lúc không đè nhau: BaoChoXe 64 (cao ≤ 54) · TingVi 124 (40) · BaoThoiTiet 170 (30) · BaoSuaXe 206 (≤ 54)
	f.Size = UDim2.fromOffset(0, 40)
	f.AutomaticSize = Enum.AutomaticSize.X
	f.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
	f.BackgroundTransparency = 0.15
	f.Visible = false
	f.ZIndex = 50
	f.Parent = gui
	bo(f, 20)
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 16), UDim.new(0, 16)
	dem.Parent = f
	local ds = Instance.new("UIListLayout")
	ds.FillDirection = Enum.FillDirection.Horizontal
	ds.VerticalAlignment = Enum.VerticalAlignment.Center
	ds.Padding = UDim.new(0, 10)
	ds.Parent = f
	local cong = Instance.new("TextLabel")
	cong.BackgroundTransparency = 1
	cong.Size = UDim2.fromOffset(0, 40)
	cong.AutomaticSize = Enum.AutomaticSize.X
	cong.Font = Enum.Font.GothamBold
	cong.TextSize = 20
	cong.TextColor3 = MAU.xanh
	cong.ZIndex = 51
	cong.Parent = f
	local vi = Instance.new("TextLabel")
	vi.BackgroundTransparency = 1
	vi.Size = UDim2.fromOffset(0, 40)
	vi.AutomaticSize = Enum.AutomaticSize.X
	vi.Font = Enum.Font.GothamMedium
	vi.TextSize = 16
	vi.TextColor3 = MAU.chu
	vi.ZIndex = 51
	vi.LayoutOrder = 2
	vi.Parent = f
	ui.ting, ui.tingCong, ui.tingVi = f, cong, vi
end

local tingKetNoi: RBXScriptConnection? = nil
local tingLan = 0
local function ting(cu: number, moi: number)
	local f, cong, vi = ui.ting :: Frame, ui.tingCong :: TextLabel, ui.tingVi :: TextLabel
	tingLan += 1
	local lan = tingLan
	if tingKetNoi then
		tingKetNoi:Disconnect()
		tingKetNoi = nil
	end
	cong.Text = "+" .. DonVi.DinhDangTien(moi - cu)
	vi.Text = "💰 " .. DonVi.DinhDangTien(cu)
	f.BackgroundTransparency = 0.15
	cong.TextTransparency, vi.TextTransparency = 0, 0
	f.Visible = true
	local t0 = os.clock()
	local CHAY, GIU, MO = 1.2, 1.6, 0.5 -- giây: số chạy lên · đứng yên · mờ đi
	tingKetNoi = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		local k = math.clamp(t / CHAY, 0, 1)
		k = 1 - (1 - k) ^ 3 -- chậm dần cuối
		vi.Text = "💰 " .. DonVi.DinhDangTien(math.floor(cu + (moi - cu) * k + 0.5))
		if t > CHAY + GIU then
			local m = math.clamp((t - CHAY - GIU) / MO, 0, 1)
			f.BackgroundTransparency = 0.15 + 0.85 * m
			cong.TextTransparency, vi.TextTransparency = m, m
			if m >= 1 and lan == tingLan then
				f.Visible = false
				if tingKetNoi then
					tingKetNoi:Disconnect()
					tingKetNoi = nil
				end
			end
		end
	end)
end

-- ===================== API =====================
-- Xin số liệu mới (mở tab, hoặc định kỳ khi đang mở); tối đa 1 lần / 3 giây
function ThuNhap.Xin()
	if os.clock() - xinLuc < 3 then
		return
	end
	xinLuc = os.clock()
	local r = remote
	if r then
		r:FireServer("Xem")
	end
end

-- Gọi khi chuyển sang tab Thu nhập
function ThuNhap.Mo()
	ThuNhap.Xin()
	ve()
end

-- Gọi mỗi khung hình khi tab đang hiện: 15 giây xin số liệu 1 lần (thời gian chơi, "x phút trước")
function ThuNhap.CapNhat()
	if os.clock() - xinLuc > 15 then
		ThuNhap.Xin()
	end
end

-- trang = khung trang "ThuNhap" của app; gui = ScreenGui chính (để đặt "ting ting" ví)
function ThuNhap.KhoiTao(trang: Frame, gui: ScreenGui)
	local cuon = Instance.new("ScrollingFrame")
	cuon.Name = "CuonThuNhap"
	cuon.BackgroundTransparency = 1
	cuon.BorderSizePixel = 0
	cuon.Size = UDim2.fromScale(1, 1)
	cuon.ScrollBarThickness = 3
	cuon.ScrollingDirection = Enum.ScrollingDirection.Y
	cuon.CanvasSize = UDim2.new()
	cuon.AutomaticCanvasSize = Enum.AutomaticSize.Y
	cuon.Parent = trang
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 8)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = cuon
	local dem = Instance.new("UIPadding")
	dem.PaddingRight = UDim.new(0, 6)
	dem.PaddingBottom = UDim.new(0, 8)
	dem.Parent = cuon
	ui.cuon = cuon
	ThuNhap.cuon = cuon -- #131: Client/NhaTro gắn thẻ tiền trọ lên đầu tab
	taoTing(gui)
	ve()

	-- số dư tăng → "ting ting" (bỏ qua lần gán đầu tiên lúc vào game)
	local truoc = nguoiChoi:GetAttribute("Tien")
	nguoiChoi:GetAttributeChangedSignal("Tien"):Connect(function()
		local moi = nguoiChoi:GetAttribute("Tien")
		if typeof(truoc) == "number" and typeof(moi) == "number" and moi > truoc then
			ting(truoc, moi)
		end
		truoc = moi
	end)

	task.spawn(function()
		local r = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ThuNhap", 60) :: RemoteEvent?
		if not r then
			return
		end
		remote = r
		r.OnClientEvent:Connect(function(loai: string, bang: any)
			if loai == "SoLieu" and typeof(bang) == "table" then
				soLieu, luc = bang, os.clock()
				if trang.Visible then
					ve()
				end
			end
		end)
		ThuNhap.Xin()
	end)
end

return ThuNhap
