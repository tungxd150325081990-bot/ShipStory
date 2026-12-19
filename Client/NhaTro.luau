--!strict
-- NhaTro (ModuleScript, StarterPlayerScripts/Client) — bước 4.6 (#131): phòng trọ, tiền trọ, về phòng ngủ — CHỈ HIỂN THỊ
-- Server (ServerModules/NhaTroService) quyết định hết; máy này chỉ vẽ và gửi ý định:
--   • Viền sáng vàng ở cửa phòng mình (chỉ mình thấy). Biển tên trên cửa do server gắn (mọi người cùng thấy).
--   • Đứng ở quầy cô chủ trọ → nút "🏠 Đóng tiền trọ · giá" (giữ E). Đứng trước cửa phòng mình → "🛏 Về phòng ngủ" (giữ E).
--     Dùng nút hành động chung (Client/HanhDong, ưu tiên 55); không làm được thì hiện lý do ở dòng nhỏ dưới thanh ⚡.
--   • Tin nhắn của cô chủ trọ: thẻ nhỏ góc phải trên (dưới nút 📱), 7 giây.
--   • Sửa 18/12 (#152): đóng tiền mặt ở quầy → cô chủ trọ nói "Cháu ngoan, cảm ơn nhé!" bằng bong bóng trên đầu cô
--     (Client/BongThoai); tin nhắn điện thoại của cô vẫn là thẻ như cũ (cô không đứng trước mặt).
--   • Tab 💰 Thu nhập trong 📱: thẻ "🏠 Nhà trọ" trên cùng (phòng, kỳ trọ đếm ngược, nợ, ngủ) + nút 💳 Chuyển khoản (chạm 2 lần).
--   • Cảnh ngủ: màn hình tối dần, "Zzz…", nhân vật đứng yên ~3,5 giây rồi sáng lại trước cửa.
-- Thời gian kỳ trọ tính theo Attribute TgChoi (server cộng 10 giây / lần), máy này nội suy giữa 2 lần cho đồng hồ chạy mượt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local C = require(Shared:WaitForChild("NhaTroChung") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any
local ThuNhap = require(script.Parent:WaitForChild("ThuNhap") :: ModuleScript) :: any
local BongThoai = require(script.Parent:WaitForChild("BongThoai") :: ModuleScript) :: any -- #152

local nguoiChoi = Players.LocalPlayer

local NhaTro = {}

type NgCanh = { gui: ScreenGui, dangLai: () -> boolean }
local nc: NgCanh? = nil
local R: RemoteEvent? = nil
local ui: { [string]: any } = {}

-- ===================== TIỆN ÍCH =====================
local function tien(x: number): string
	return DonVi.DinhDangTien(math.floor(x + 0.5))
end
local function gio(giay: number): string
	return DonVi.DinhDangThoiGian(math.max(0, math.floor(giay)))
end
local function bo(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end
local function hrp(): BasePart?
	local nv = nguoiChoi.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	return if h and h:IsA("BasePart") then h else nil
end
local function kcNgang(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end
local function gui(lenh: string, a: any?)
	local r = R
	if r then
		r:FireServer(lenh, a)
	end
end

-- đồng hồ cá nhân nội suy (server cộng TgChoi mỗi 10 giây)
local tgMoc, tgLuc = 0, os.clock()
local function tgChoi(): number
	return tgMoc + math.min(10, os.clock() - tgLuc)
end

-- trạng thái kỳ trọ hiện tại (nil khi hồ sơ chưa tải)
local function trangThai(): any
	local moc, daDong, daNgu = nguoiChoi:GetAttribute("TroMocBD"), nguoiChoi:GetAttribute("TroDaDong"), nguoiChoi:GetAttribute("TroDaNguKy")
	if typeof(moc) ~= "number" or typeof(daDong) ~= "number" or typeof(daNgu) ~= "number" then
		return nil
	end
	return C.TinhTrangThai(tgChoi(), moc, daDong, daNgu)
end

-- ===================== CỬA PHÒNG + QUẦY (nhà trọ tải về cả khối, ModelStreamingMode Atomic) =====================
local nhaTro: Instance? = nil
local bongCoChu: any = nil -- #152: bong bóng lời cô chủ trọ
local cuaToi: BasePart? = nil
local quay: BasePart? = nil
local vien: Highlight? = nil
local function timNhaTro()
	if nhaTro and nhaTro.Parent then
		return
	end
	nhaTro, cuaToi, quay = nil, nil, nil
	local khu = workspace:FindFirstChild("Khu1")
	local m = khu and khu:FindFirstChild("NhaTro")
	if not m then
		return
	end
	nhaTro = m
	local q = m:FindFirstChild("QuayChuTro", true)
	quay = if q and q:IsA("BasePart") then q else nil
end
-- Sửa 11/12 (soát lại): quét không thấy cửa thì đợi 1,5 giây mới quét lại (trước: GetDescendants cả nhà trọ 5 lần/giây)
local QUET_LAI_SAU = 1.5
local quetLaiLuc = 0
local function timCuaToi()
	timNhaTro()
	local so = nguoiChoi:GetAttribute("Phong")
	if cuaToi and cuaToi.Parent and cuaToi:GetAttribute("SoPhong") == so then
		return
	end
	cuaToi = nil
	local m = nhaTro
	if not (m and typeof(so) == "number") then
		return
	end
	if os.clock() < quetLaiLuc then
		return
	end
	quetLaiLuc = os.clock() + QUET_LAI_SAU -- tìm thấy thì lần sau đã return sớm ở trên, nên mốc này chỉ có tác dụng khi chưa thấy
	for _, d in m:GetDescendants() do
		if d.Name == "CuaPhong" and d:IsA("BasePart") and d:GetAttribute("SoPhong") == so then
			cuaToi = d
			break
		end
	end
	-- viền sáng vàng chỉ mình thấy
	if vien then
		vien:Destroy()
		vien = nil
	end
	if cuaToi then
		local h = Instance.new("Highlight")
		h.Name = "VienPhongToi"
		h.FillColor = Color3.fromRGB(255, 214, 80)
		h.FillTransparency = 0.82
		h.OutlineColor = Color3.fromRGB(255, 214, 80)
		h.OutlineTransparency = 0
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Adornee = cuaToi
		h.Parent = cuaToi
		vien = h
	end
end

-- ===================== TIN NHẮN (góc phải trên) =====================
local amTin: Sound? = nil
local hangTin: { { tieuDe: string, chu: string, mau: Color3, giay: number } } = {}
local dangHienTin = false
local function hienTiep()
	if dangHienTin or #hangTin == 0 then
		return
	end
	dangHienTin = true
	local t = table.remove(hangTin, 1) :: any
	ui.tinTieuDe.Text = t.tieuDe
	ui.tinChu.Text = t.chu
	ui.tin.BackgroundColor3 = t.mau
	ui.tin.Visible = true
	task.delay(t.giay, function()
		ui.tin.Visible = false
		dangHienTin = false
		task.wait(0.3)
		hienTiep()
	end)
end
local function baoTin(tieuDe: string, chu: string, mau: Color3?, giay: number?, keu: boolean?)
	table.insert(hangTin, { tieuDe = tieuDe, chu = chu, mau = mau or Color3.fromRGB(32, 36, 46), giay = giay or 7 })
	if keu and amTin then
		SoundService:PlayLocalSound(amTin)
	end
	hienTiep()
end

local function taoTin(g: ScreenGui)
	local f = Instance.new("Frame")
	f.Name = "TinNhaTro"
	f.AnchorPoint = Vector2.new(1, 0)
	f.Position = UDim2.new(1, -12, 0, 140) -- dưới nút 📱 / Tìm xe / Dắt xe lại gần. Sửa 11/12 (soát lại): 112 → 140 vì nút "Dắt xe lại gần" giờ nằm ở y 92–132
	f.Size = UDim2.fromOffset(300, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.BackgroundTransparency = 0.08
	f.Visible = false
	f.ZIndex = 20
	f.Parent = g
	bo(f, 12)
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 8), UDim.new(0, 9)
	dem.Parent = f
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 2)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = f
	local function nhan(ten: string, co: number, dam: boolean, mau: Color3, thu: number): TextLabel
		local t = Instance.new("TextLabel")
		t.Name = ten
		t.BackgroundTransparency = 1
		t.Size = UDim2.new(1, 0, 0, 0)
		t.AutomaticSize = Enum.AutomaticSize.Y
		t.Font = if dam then Enum.Font.GothamBold else Enum.Font.GothamMedium
		t.TextSize = co
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextColor3 = mau
		t.LayoutOrder = thu
		t.ZIndex = 21
		t.Parent = f
		return t
	end
	ui.tin = f
	ui.tinTieuDe = nhan("TieuDe", 13, true, Color3.fromRGB(255, 214, 120), 1)
	ui.tinChu = nhan("Chu", 15, false, Color3.new(1, 1, 1), 2)
	local a = Instance.new("Sound")
	a.Name = "TinNhanTro"
	a.SoundId = "rbxasset://sounds/electronicpingshort.wav" -- âm có sẵn trong bộ cài Roblox
	a.Volume = 0.4
	a.PlaybackSpeed = 1.25
	a.Parent = script
	amTin = a
end

-- ===================== CẢNH NGỦ =====================
local dangNgu = false
local function taoManNgu(g: ScreenGui)
	local f = Instance.new("Frame")
	f.Name = "ManNgu"
	f.Position = UDim2.fromOffset(0, -80) -- phủ cả thanh trên cùng của Roblox
	f.Size = UDim2.new(1, 0, 1, 80)
	f.BackgroundColor3 = Color3.fromRGB(8, 10, 22)
	f.BackgroundTransparency = 1
	f.Visible = false
	f.ZIndex = 60
	f.Parent = g
	local t = Instance.new("TextLabel")
	t.Name = "Zzz"
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.fromScale(0.5, 0.45)
	t.Size = UDim2.fromOffset(520, 130)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBlack
	t.TextSize = 30
	t.TextWrapped = true
	t.TextColor3 = Color3.fromRGB(230, 232, 255)
	t.TextTransparency = 1
	t.ZIndex = 61
	t.Parent = f
	ui.ngu, ui.nguChu = f, t
end
local function canhNgu(sac: boolean)
	if dangNgu then
		return
	end
	dangNgu = true
	local nv = nguoiChoi.Character
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	local tocCu, nhayCu = 16, 7.2
	if hum then
		tocCu, nhayCu = hum.WalkSpeed, hum.JumpHeight
		hum.WalkSpeed, hum.JumpHeight = 0, 0 -- đứng yên lúc ngủ
	end
	local f, t = ui.ngu :: Frame, ui.nguChu :: TextLabel
	t.Text = "😴 Zzz…\n" .. "Ngủ một giấc ngon lành · ⚡ 100" .. (if sac then "\n🔌 Xe điện đã sạc đầy" else "")
	f.BackgroundTransparency, t.TextTransparency = 1, 1
	f.Visible = true
	local vao = TweenInfo.new(0.7, Enum.EasingStyle.Sine)
	TweenService:Create(f, vao, { BackgroundTransparency = 0 }):Play()
	TweenService:Create(t, vao, { TextTransparency = 0 }):Play()
	task.delay(C.GIAY_NGU, function()
		local ra = TweenInfo.new(0.8, Enum.EasingStyle.Sine)
		TweenService:Create(f, ra, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(t, ra, { TextTransparency = 1 }):Play()
		task.wait(0.85)
		f.Visible = false
		if hum and hum.Parent and hum.WalkSpeed == 0 then
			hum.WalkSpeed, hum.JumpHeight = tocCu, nhayCu
		end
		dangNgu = false
	end)
end

-- ===================== THẺ "🏠 NHÀ TRỌ" TRONG TAB THU NHẬP =====================
local choXacNhan = 0 -- os.clock() hết hạn lần chạm thứ nhất của nút chuyển khoản
local function taoThe(cuon: ScrollingFrame)
	local f = Instance.new("Frame")
	f.Name = "TheTro"
	f.LayoutOrder = 0
	f.Size = UDim2.new(1, 0, 0, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.BackgroundColor3 = Color3.fromRGB(44, 40, 52)
	f.Parent = cuon
	bo(f, 10)
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	dem.Parent = f
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 3)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = f
	local function dong(ten: string, co: number, dam: boolean, thu: number): TextLabel
		local t = Instance.new("TextLabel")
		t.Name = ten
		t.BackgroundTransparency = 1
		t.Size = UDim2.new(1, 0, 0, 0)
		t.AutomaticSize = Enum.AutomaticSize.Y
		t.Font = if dam then Enum.Font.GothamBold else Enum.Font.GothamMedium
		t.TextSize = co
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextColor3 = Color3.fromRGB(235, 235, 240)
		t.LayoutOrder = thu
		t.Parent = f
		return t
	end
	ui.theTieuDe = dong("TieuDe", 13, true, 1)
	ui.theKy = dong("Ky", 13, true, 2)
	ui.theNgu = dong("Ngu", 12, false, 3)
	local b = Instance.new("TextButton")
	b.Name = "ChuyenKhoan"
	b.LayoutOrder = 4
	b.Size = UDim2.new(1, 0, 0, 34)
	b.BackgroundColor3 = Color3.fromRGB(40, 140, 90)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.AutoButtonColor = true
	b.Visible = false
	b.Parent = f
	bo(b, 8)
	b.Activated:Connect(function()
		local tt = trangThai()
		if not (tt and tt.dongDuoc) then
			return
		end
		if os.clock() < choXacNhan then
			choXacNhan = 0
			gui("Dong", "CK")
		else
			choXacNhan = os.clock() + 4 -- chạm lần 2 trong 4 giây mới chuyển (tránh chạm nhầm)
		end
	end)
	ui.theNut = b
	local ghi = dong("GhiChu", 11, false, 5)
	ghi.TextColor3 = Color3.fromRGB(170, 170, 185)
	-- Sửa 11/12 (soát lại): độ dài kỳ trọ lấy từ NhaTroChung.KY (giây) thay vì ghi cứng "60 phút"
	ghi.Text = string.format("Kỳ trọ = %d phút chơi · %s (đã gồm gửi xe) · đóng ở quầy cô chủ trọ hoặc chuyển khoản tại đây", math.floor(C.KY / 60 + 0.5), tien(C.GIA))
	ui.the = f
end
local function capNhatThe(tt: any)
	local cuon = ThuNhap.cuon
	if not cuon then
		return
	end
	if not (ui.the and ui.the.Parent == cuon) then
		taoThe(cuon)
	end
	local so = nguoiChoi:GetAttribute("Phong")
	ui.theTieuDe.Text = "🏠 Nhà trọ" .. (if typeof(so) == "number" then string.format(" · Phòng %d", so) else "")
	if not tt then
		ui.theKy.Text, ui.theNgu.Text, ui.theNut.Visible = "Đang tải…", "", false
		return
	end
	local chu, mau
	if tt.quaAnHan then
		chu, mau = string.format("⛔ Quá hạn · nợ %s · chưa được về phòng ngủ", tien(tt.tienDong)), Color3.fromRGB(255, 110, 100)
	elseif tt.no > 0 then
		chu, mau = string.format("⚠️ Tới hạn · nợ %s · ân hạn còn %s", tien(tt.tienDong), gio(tt.anHanCon or 0)), Color3.fromRGB(255, 180, 80)
	elseif tt.daDong > tt.n then
		chu, mau = string.format("✅ Đã đóng cả kỳ sau · kỳ này còn %s", gio(tt.con)), Color3.fromRGB(120, 220, 140)
	elseif tt.dongTruoc then
		chu, mau = string.format("⏰ Sắp sang kỳ mới · còn %s · đóng trước được", gio(tt.con)), Color3.fromRGB(255, 214, 100)
	elseif tt.n == 0 then
		chu, mau = string.format("🎁 Kỳ đầu miễn phí · còn %s", gio(tt.con)), Color3.fromRGB(120, 220, 140)
	else
		chu, mau = string.format("✅ Đã đóng kỳ này · còn %s", gio(tt.con)), Color3.fromRGB(120, 220, 140)
	end
	ui.theKy.Text, ui.theKy.TextColor3 = chu, mau
	ui.theNgu.Text = if tt.nguDuoc then "🛏 Ngủ: kỳ này còn 1 lần (về trước cửa phòng, ⚡ về 100)"
		elseif tt.quaAnHan then "🛏 Ngủ: đóng tiền trọ rồi mới về phòng ngủ được"
		else "🛏 Ngủ: kỳ này ngủ rồi · ra quán trà đá nghỉ chân"
	ui.theNut.Visible = tt.dongDuoc
	if tt.dongDuoc then
		ui.theNut.Text = if os.clock() < choXacNhan then string.format("Chạm lần nữa để chuyển %s", tien(tt.tienDong))
			else string.format("💳 Chuyển khoản · %s", tien(tt.tienDong))
	end
end

-- ===================== MỖI 0,2 GIÂY: NÚT Ở QUẦY / CỬA PHÒNG =====================
local tich = 0
local function capNhat(dt: number)
	tich += dt
	if tich < 0.2 then
		return
	end
	tich = 0
	local c = nc :: NgCanh
	local tt = trangThai()
	capNhatThe(tt)
	timCuaToi()
	local h = hrp()
	if not (tt and h) or c.dangLai() or dangNgu then
		return
	end
	-- quầy cô chủ trọ
	local q = quay
	if q then
		local kc = kcNgang(h.Position, q.Position)
		if kc <= C.KC_QUAY and math.abs(h.Position.Y - q.Position.Y) < 8 then
			if tt.dongDuoc then
				HanhDong.Dat("NhaTroQuay", string.format("🏠 Đóng tiền trọ · %s", tien(tt.tienDong)), Color3.fromRGB(196, 92, 82), true, function()
					gui("Dong", "Quay")
				end, 55, kc)
			else
				HanhDong.TrangThai("NhaTro", string.format("🏠 Đã đóng tiền trọ · kỳ mới sau %s", gio(tt.con)))
			end
		end
	end
	-- cửa phòng mình
	local cu = cuaToi
	if cu then
		local kc = kcNgang(h.Position, cu.Position)
		if kc <= C.KC_CUA - 1.5 and math.abs(h.Position.Y - cu.Position.Y) < 4.5 then
			if tt.nguDuoc then
				HanhDong.Dat("NhaTroNgu", "🛏 Về phòng ngủ", Color3.fromRGB(70, 90, 170), true, function()
					gui("Ngu")
				end, 55, kc)
			else
				HanhDong.TrangThai("NhaTro", "🛏 " .. tostring(tt.lyDoKhongNgu))
			end
		end
	end
end

-- ===================== KHỞI TẠO =====================
function NhaTro.KhoiTao(c: NgCanh)
	nc = c
	taoTin(c.gui)
	taoManNgu(c.gui)
	local function docTg()
		local v = nguoiChoi:GetAttribute("TgChoi")
		if typeof(v) == "number" then
			tgMoc, tgLuc = v, os.clock()
		end
	end
	docTg()
	nguoiChoi:GetAttributeChangedSignal("TgChoi"):Connect(docTg)
	nguoiChoi:GetAttributeChangedSignal("Phong"):Connect(function()
		cuaToi = nil
		quetLaiLuc = 0 -- Sửa 11/12 (soát lại): đổi phòng thì tìm cửa mới ngay
		timCuaToi()
	end)
	RunService.Heartbeat:Connect(capNhat)
	task.spawn(function()
		local r = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("NhaTro", 120) :: RemoteEvent?
		if not r then
			return
		end
		R = r
		r.OnClientEvent:Connect(function(loai: any, d: any)
			if typeof(d) ~= "table" then
				d = {}
			end
			if loai == "TinNhan" then
				baoTin("💬 Cô chủ trọ", tostring(d.chu or ""), nil, 8, true)
			elseif loai == "DaDong" then
				local chi = if d.truoc then "đóng trước kỳ sau" elseif (d.soKy or 1) > 1 then string.format("%d kỳ", d.soKy) else "kỳ này"
				local them = " · chuyển khoản"
				if d.cach ~= "CK" then
					-- #152: tiền mặt ở quầy → cô chủ trọ nói bằng bong bóng trên đầu (chưa tải thì ghi vào thẻ như cũ)
					local cau = "Cháu ngoan, cảm ơn nhé!"
					local dau = BongThoai.TimDau(nhaTro and nhaTro:FindFirstChild("CoChuTro", true))
					if dau then
						if not bongCoChu then
							bongCoChu = BongThoai.Tao("BongThoaiCoChuTro", 220)
							local quay = nhaTro and nhaTro:FindFirstChild("QuayChuTro")
							local nhan = quay and quay:FindFirstChild("Nhan")
							if nhan then
								BongThoai.AnKem(bongCoChu, { nhan }) -- nhãn "Cô chủ trọ" trên quầy: ẩn lúc cô đang nói
							end
						end
						BongThoai.Noi(bongCoChu, dau, "🏠 Cô chủ trọ", cau)
						them = ""
					else
						them = " · cô chủ: \"" .. cau .. "\""
					end
				end
				baoTin("✅ Đã đóng tiền trọ", string.format("%s · %s%s", tien(d.tien or 0), chi, them), Color3.fromRGB(28, 90, 60), 5, true)
			elseif loai == "Loi" then
				baoTin("🏠 Nhà trọ", tostring(d.chu or ""), Color3.fromRGB(110, 46, 40), 4)
			elseif loai == "Ngu" then
				canhNgu(d.sac == true)
			end
		end)
	end)
end

return NhaTro
