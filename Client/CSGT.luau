--!strict
-- CSGT (ModuleScript, StarterPlayerScripts/Client) — bước 4.10 phần 1 (#138) — CHỈ HIỂN THỊ + gửi Ý ĐỊNH
-- Server (CSGTService) quyết định hết: đội tuần tra đi đâu, lập chốt ở đâu, ai bị tuýt, lỗi gì, phạt bao nhiêu.
--   • Xe tuần tra: server gửi "chặng" (dãy điểm + giờ bắt đầu + tốc độ) qua Attribute của Model; máy này tự đặt
--     2 xe chạy theo chặng mỗi khung hình (chỉ đội trong tầm ~900 studs).
--   • Đèn xoay xanh – đỏ nháy luân phiên; CSGT đứng chốt vẫy gậy (chỉ chốt trong tầm ~300 studs).
--   • Biên bản: tuýt → kiểm tra hiện dần (mũ, bằng, giấy tờ) → lỗi + mức phạt + nút "Nộp phạt" (máy tính: Enter),
--     hoặc "Giấy tờ đầy đủ · mời đi tiếp". Xe tự tấp lề + tự xuống xe do LaiThuXe đọc Attribute "CSGTDung",
--     "CSGTTapLe" của người chơi. CSGT đứng cạnh xe đi bộ tới / về theo Attribute DiTu, DiDen, DiT0, DiGiay (anh chốt 11/12).
--   • 4.10 phần 2: biên bản có thêm dòng lỗi lúc đang chạy (vượt đèn đỏ, ngược chiều, vỉa hè, quá tốc độ) + lời nhắc;
--     bị tổ tuần tra dừng thì tiêu đề "Tổ tuần tra"; xe đạp không có dòng mũ / bằng.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local Luat = require(Shared:WaitForChild("CSGTLuatChung") :: ModuleScript) :: any -- 4.10 phần 2: lời nhắc trên biên bản

local nguoiChoi = Players.LocalPlayer
local CSGT = {}

type NgCanh = { gui: ScreenGui, GD: any, dangLai: () -> boolean }
local nc: NgCanh? = nil
local remote: RemoteEvent? = nil

local TAM_CHAY = 900 -- studs: chỉ cho xe tuần tra trong tầm này chạy mượt (xa hơn thì để yên)
local TAM_DEN = 500 -- studs: nháy đèn xoay
local TAM_VAY = 300 -- studs: CSGT vẫy gậy
local CACH_XE = 8 -- xe sau cách xe trước

local MAU = {
	the = Color3.fromRGB(250, 250, 248),
	chu = Color3.fromRGB(30, 32, 38),
	phu = Color3.fromRGB(95, 100, 112),
	la = Color3.fromRGB(16, 120, 80),
	do_ = Color3.fromRGB(192, 57, 43),
	nut = Color3.fromRGB(40, 150, 70),
}

local function tien(x: number): string
	return DonVi.DinhDangTien(math.floor(x + 0.5))
end
local function nhac(chu: string)
	local c = nc
	if c and c.GD and c.GD.ship and c.GD.ship.Nhac then
		c.GD.ship.Nhac(chu)
	end
end

-- ===================== XE TUẦN TRA CHẠY THEO CHẶNG =====================
type Chang = { diem: { Vector3 }, tl: { number }, t0: number, v: number, chuoi: string }
local changCua: { [Model]: Chang } = {}

local function docChang(mo: Model): Chang?
	local chuoi = mo:GetAttribute("Chang")
	if typeof(chuoi) ~= "string" or chuoi == "" then
		return nil
	end
	local cu = changCua[mo]
	local t0 = mo:GetAttribute("T0")
	local v = mo:GetAttribute("V")
	if typeof(t0) ~= "number" or typeof(v) ~= "number" then
		return nil
	end
	if cu and cu.chuoi == chuoi and cu.t0 == t0 then
		return cu
	end
	local diem: { Vector3 } = {}
	for x, y, z in string.gmatch(chuoi, "(-?[%d%.]+),(-?[%d%.]+),(-?[%d%.]+)") do
		table.insert(diem, Vector3.new(tonumber(x) :: number, tonumber(y) :: number, tonumber(z) :: number))
	end
	if #diem < 2 then
		return nil
	end
	local tl = { 0 }
	for k = 2, #diem do
		tl[k] = tl[k - 1] + (diem[k] - diem[k - 1]).Magnitude
	end
	local c: Chang = { diem = diem, tl = tl, t0 = t0, v = v, chuoi = chuoi }
	changCua[mo] = c
	return c
end

local function diemTai(c: Chang, s: number): Vector3
	local d, tl = c.diem, c.tl
	s = math.clamp(s, 0, tl[#tl])
	for k = 1, #d - 1 do
		if s <= tl[k + 1] or k == #d - 1 then
			local t = (s - tl[k]) / math.max(0.01, tl[k + 1] - tl[k])
			return d[k]:Lerp(d[k + 1], math.clamp(t, 0, 1))
		end
	end
	return d[#d]
end

-- đặt 1 xe ở quãng s: mũi xe nhìn theo dây cung ±3 studs (vào cua mượt, không giật)
local function datXe(xe: Model?, c: Chang, s: number)
	local g = xe and xe.PrimaryPart
	if not g then
		return
	end
	local L = c.tl[#c.tl]
	local p = diemTai(c, s)
	local a = diemTai(c, math.max(0, s - 3))
	local b = diemTai(c, math.min(L, s + 3))
	local v = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	if v.Magnitude < 0.05 then
		return
	end
	g.CFrame = CFrame.lookAt(p, p + v)
end

local function viTriCamera(): Vector3
	local cam = workspace.CurrentCamera
	return if cam then cam.CFrame.Position else Vector3.zero
end

-- CSGT đi bộ (Model "CSGTDung" của chốt): đặt lại vị trí + 2 chân bước khi đang đi, đứng yên thì chỉ đặt 1 lần
local daDatXong: { [Model]: number } = {} -- DiT0 của lần đi đã đặt tới đích
local function capNhatDiBo(ng: Model, bayGio: number, t: number)
	local tu, den, t0, giay = ng:GetAttribute("DiTu"), ng:GetAttribute("DiDen"), ng:GetAttribute("DiT0"), ng:GetAttribute("DiGiay")
	if typeof(tu) ~= "CFrame" or typeof(den) ~= "CFrame" or typeof(t0) ~= "number" or typeof(giay) ~= "number" then
		return
	end
	local a = math.clamp((bayGio - t0) / math.max(0.1, giay), 0, 1)
	if a >= 1 and daDatXong[ng] == t0 then
		return
	end
	local cf: CFrame
	local dangDi = a < 1
	if dangDi then
		local p = tu.Position:Lerp(den.Position, a)
		local v = Vector3.new(den.Position.X - tu.Position.X, 0, den.Position.Z - tu.Position.Z)
		cf = if v.Magnitude > 0.1 then CFrame.lookAt(p, p + v) else den
	else
		cf = den
		daDatXong[ng] = t0
	end
	ng:PivotTo(cf)
	-- 2 chân bước qua lại quanh hông khi đang đi
	local goc = if dangDi then math.sin(t * 9) * 0.45 else 0
	local k = 0
	for _, chan in ng:GetChildren() do
		if chan.Name == "Chan" and chan:IsA("BasePart") then
			k += 1
			local x = if k == 1 then -0.35 else 0.35
			local lac = if k == 1 then goc else -goc
			chan.CFrame = cf * CFrame.new(x, 2.2, 0) * CFrame.Angles(lac, 0, 0) * CFrame.new(0, -1.1, 0)
		end
	end
end

local tgDen = 0
local phaDen = false
local function moiKhung(dt: number)
	local cam = viTriCamera()
	local bayGio = workspace:GetServerTimeNow()
	tgDen += dt
	local doiDen = tgDen >= 0.22
	if doiDen then
		tgDen = 0
		phaDen = not phaDen
	end
	for _, mo in CollectionService:GetTagged("DoiTuanTra") do
		if not mo:IsA("Model") then
			continue
		end
		local xeA = mo:FindFirstChild("XeA") :: Model?
		local xeB = mo:FindFirstChild("XeB") :: Model?
		local gA = xeA and xeA.PrimaryPart
		if not gA then
			continue
		end
		local kc = (gA.Position - cam).Magnitude
		if mo:GetAttribute("TrangThai") == "Chay" and kc < TAM_CHAY then
			local c = docChang(mo)
			if c then
				local s = (bayGio - c.t0) * c.v
				datXe(xeA, c, s)
				datXe(xeB, c, s - CACH_XE)
			end
		end
		-- đèn xoay: xanh / đỏ sáng luân phiên
		if doiDen and kc < TAM_DEN then
			for _, xe in { xeA, xeB } do
				if xe then
					local x = xe:FindFirstChild("DenXanh") :: BasePart?
					local d = xe:FindFirstChild("DenDo") :: BasePart?
					if x and d then
						x.Transparency = if phaDen then 0 else 0.75
						d.Transparency = if phaDen then 0.75 else 0
					end
				end
			end
		end
	end
	-- CSGT đứng chốt vẫy gậy (lắc tay quanh vai)
	local t = os.clock()
	for _, chot in CollectionService:GetTagged("ChotCSGT") do
		local dung = chot:FindFirstChild("CSGTDung")
		if dung and dung:IsA("Model") then
			capNhatDiBo(dung, bayGio, t)
		end
		local ng = chot:FindFirstChild("CSGTVay")
		if not ng then
			continue
		end
		local vai = ng:GetAttribute("VaiCF")
		if typeof(vai) ~= "CFrame" or (vai.Position - cam).Magnitude > TAM_VAY then
			continue
		end
		local tay = vai * CFrame.Angles(0, 0, math.rad(130 + math.sin(t * 5) * 22))
		local a = ng:FindFirstChild("TayVay") :: BasePart?
		local g = ng:FindFirstChild("Gay") :: BasePart?
		local d = ng:FindFirstChild("DauGay") :: BasePart?
		if a then a.CFrame = tay * CFrame.new(0, -0.85, 0) end
		if g then g.CFrame = tay * CFrame.new(0, -2.4, 0) end
		if d then d.CFrame = tay * CFrame.new(0, -3.0, 0) end
	end
end

-- ===================== BIÊN BẢN =====================
local ui: { [string]: any } = {}
local phien = 0 -- tăng mỗi lần có sự kiện mới (hủy các bước hiện dần cũ)
local choNop = false

local function bo(g: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = g
end

local function dungThe(gui: ScreenGui)
	local the = Instance.new("Frame")
	the.Name = "BienBanCSGT_That"
	-- (anh góp ý 11/12) không đặt giữa màn hình che mặt nhân vật: dựa mép phải, ngay dưới nút "Lên xe",
	-- hơi trong để vẫn thấy cảnh phía sau; màn hình nhỏ (điện thoại) thì thu nhỏ lại
	the.AnchorPoint = Vector2.new(1, 0)
	the.Position = UDim2.new(1, -12, 0, 68)
	the.Size = UDim2.fromOffset(290, 0)
	the.AutomaticSize = Enum.AutomaticSize.Y
	the.BackgroundColor3 = MAU.the
	the.BackgroundTransparency = 0.08
	-- Sửa 11/12 (soát lại): thẻ nằm trong LaiThuGui vốn đã có UIScale chung (coGian 0,65–1,15). UIScale riêng cũ
	-- (cao/620, 0,72–1) NHÂN THÊM vào đó → điện thoại ngang còn ~0,55: chữ 7–8 px, nút "Nộp phạt" ~24 px.
	-- Giờ UIScale của thẻ chỉ BÙ lại khi giao diện chung bị thu quá nhỏ: tỉ lệ thực = max(coGian, 0,92)
	-- → nút cao 44 luôn ≥ ~40 px, chữ nội dung ≥ ~13 px; màn lớn giữ nguyên như coGian.
	local TI_LE_THAP_NHAT = 0.92
	local tiLe = Instance.new("UIScale")
	tiLe.Parent = the
	local tiLeCha = gui:FindFirstChildOfClass("UIScale")
	local function canTiLe()
		local sCha = if tiLeCha then tiLeCha.Scale else 1
		tiLe.Scale = if sCha > 0 then math.max(1, TI_LE_THAP_NHAT / sCha) else 1
	end
	canTiLe()
	if tiLeCha then
		tiLeCha:GetPropertyChangedSignal("Scale"):Connect(canTiLe)
	end
	the.Visible = false
	the.ZIndex = 30
	the.Parent = gui
	bo(the, 14)
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 6)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = the
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 10), UDim.new(0, 12)
	pad.Parent = the
	-- dải xanh – đỏ trên đầu thẻ (như đèn xoay), không dùng phù hiệu thật
	local dai = Instance.new("Frame")
	dai.LayoutOrder = 0
	dai.Size = UDim2.new(1, 0, 0, 4)
	dai.BorderSizePixel = 0
	dai.BackgroundColor3 = Color3.new(1, 1, 1)
	dai.ZIndex = 31
	dai.Parent = the
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 90, 220)),
		ColorSequenceKeypoint.new(0.49, Color3.fromRGB(30, 90, 220)),
		ColorSequenceKeypoint.new(0.51, Color3.fromRGB(220, 40, 40)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 40, 40)),
	})
	grad.Parent = dai
	local function dong(thuTu: number, co: number, dam: boolean, mau: Color3): TextLabel
		local t = Instance.new("TextLabel")
		t.LayoutOrder = thuTu
		t.BackgroundTransparency = 1
		t.Size = UDim2.new(1, 0, 0, 0)
		t.AutomaticSize = Enum.AutomaticSize.Y
		t.TextWrapped = true
		t.RichText = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.Font = if dam then Enum.Font.GothamBold else Enum.Font.GothamMedium
		t.TextSize = co
		t.TextColor3 = mau
		t.ZIndex = 31
		t.Text = ""
		t.Parent = the
		return t
	end
	ui.the = the
	ui.tieuDe = dong(1, 16, true, MAU.chu)
	ui.noiDung = dong(2, 14, false, MAU.phu)
	local nut = Instance.new("TextButton")
	nut.Name = "NopPhat"
	nut.LayoutOrder = 3
	nut.Size = UDim2.new(1, 0, 0, 44)
	nut.BackgroundColor3 = MAU.nut
	nut.TextColor3 = Color3.new(1, 1, 1)
	nut.Font = Enum.Font.GothamBold
	nut.TextSize = 16
	nut.Text = "Nộp phạt"
	nut.Visible = false
	nut.ZIndex = 31
	nut.Parent = the
	bo(nut, 10)
	ui.nut = nut
end

-- ===================== HỘI THOẠI TRÊN ĐẦU + CSGT GIƠ TAY CHÀO (anh góp ý 11/12) =====================
-- Lúc kiểm tra: CSGT giơ tay chào → bong bóng thoại trên đầu CSGT chào hỏi → người chơi đáp (bong bóng trên đầu mình)
-- → CSGT đọc kết quả kiểm tra trong bong bóng. Màn hình chỉ còn nút "Nộp phạt" ở mép phải.
-- Chỉ hiển thị trên máy này (BillboardGui trong PlayerGui), người khác không thấy biên bản của mình.
local TRUOC_KIEM = 3.1 -- giây chào hỏi trước khi kiểm tra (server KIEM_TRA_GIAY đã cộng thêm cho đủ)

type Bong = { bb: BillboardGui, tieuDe: TextLabel, chu: TextLabel, tiLe: UIScale }
local bongCS: Bong? = nil
local bongNg: Bong? = nil

local function tiLeManHinh(): number
	local cam = workspace.CurrentCamera
	local cao = if cam then cam.ViewportSize.Y else 720
	return math.clamp(cao / 620, 0.72, 1)
end

local function taoBong(ten: string, rong: number, nen: Color3): Bong
	local bb = Instance.new("BillboardGui")
	bb.Name = ten
	bb.Size = UDim2.fromOffset(rong + 20, 400)
	bb.SizeOffset = Vector2.new(0, 0.5) -- đáy khung nằm ngay trên đầu người nói, bong bóng lớn dần lên trên
	bb.StudsOffsetWorldSpace = Vector3.new(0, 1.3, 0)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.MaxDistance = 160
	bb.ResetOnSpawn = false
	bb.Enabled = false
	local khung = Instance.new("Frame")
	khung.AnchorPoint = Vector2.new(0.5, 1)
	khung.Position = UDim2.new(0.5, 0, 1, -10)
	khung.Size = UDim2.fromOffset(rong, 0)
	khung.AutomaticSize = Enum.AutomaticSize.Y
	khung.BackgroundColor3 = nen
	khung.ZIndex = 2
	khung.Parent = bb
	bo(khung, 12)
	local vien = Instance.new("UIStroke")
	vien.Color = Color3.fromRGB(190, 196, 206)
	vien.Thickness = 1
	vien.Parent = khung
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 7), UDim.new(0, 9)
	pad.Parent = khung
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 3)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = khung
	local tiLe = Instance.new("UIScale")
	tiLe.Scale = tiLeManHinh()
	tiLe.Parent = khung
	-- đuôi bong bóng chỉ xuống người đang nói
	local duoi = Instance.new("Frame")
	duoi.AnchorPoint = Vector2.new(0.5, 0.5)
	duoi.Position = UDim2.new(0.5, 0, 1, -10)
	duoi.Size = UDim2.fromOffset(14, 14)
	duoi.Rotation = 45
	duoi.BackgroundColor3 = nen
	duoi.BorderSizePixel = 0
	duoi.ZIndex = 1
	duoi.Parent = bb
	local function nhan(thuTu: number, co: number, mau: Color3): TextLabel
		local t = Instance.new("TextLabel")
		t.LayoutOrder = thuTu
		t.BackgroundTransparency = 1
		t.Size = UDim2.new(1, 0, 0, 0)
		t.AutomaticSize = Enum.AutomaticSize.Y
		t.TextWrapped = true
		t.RichText = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Font = Enum.Font.GothamMedium
		t.TextSize = co
		t.TextColor3 = mau
		t.ZIndex = 3
		t.Text = ""
		t.Parent = khung
		return t
	end
	local b: Bong = { bb = bb, tieuDe = nhan(1, 12, MAU.phu), chu = nhan(2, 15, MAU.chu), tiLe = tiLe }
	bb.Parent = nguoiChoi:WaitForChild("PlayerGui")
	return b
end

-- CSGT đứng cạnh xe gần mình nhất (chốt phố, đầu ngõ hoặc chỗ dừng của tổ tuần tra)
local function timCSGTDung(): Model?
	local nv = nguoiChoi.Character
	local goc = nv and nv:FindFirstChild("HumanoidRootPart")
	if not (goc and goc:IsA("BasePart")) then
		return nil
	end
	local tot: Model? = nil
	local kcTot = 60
	for _, chot in CollectionService:GetTagged("ChotCSGT") do
		local d = chot:FindFirstChild("CSGTDung")
		if d and d:IsA("Model") and (d:FindFirstChild("Dau") or d:FindFirstChild("Mu")) then
			local kc = (d:GetPivot().Position - goc.Position).Magnitude
			if kc < kcTot then
				tot, kcTot = d, kc
			end
		end
	end
	return tot
end

local function noiCSGT(ng: Model, tieuDe: string?, chu: string)
	local b = bongCS or taoBong("BongThoaiCSGT", 280, Color3.fromRGB(252, 252, 250))
	bongCS = b
	b.bb.Adornee = ng:FindFirstChild("Mu") or ng:FindFirstChild("Dau")
	b.tieuDe.Text = tieuDe or ""
	b.tieuDe.Visible = tieuDe ~= nil and tieuDe ~= ""
	b.chu.Text = chu
	b.tiLe.Scale = tiLeManHinh()
	b.bb.Enabled = true
end

local function noiNguoi(chu: string)
	local nv = nguoiChoi.Character
	local dau = nv and nv:FindFirstChild("Head")
	if not dau then
		return
	end
	local b = bongNg or taoBong("BongThoaiNguoiChoi", 200, Color3.fromRGB(222, 238, 255))
	bongNg = b
	b.bb.Adornee = dau :: Instance
	b.tieuDe.Visible = false
	b.chu.Text = chu
	b.tiLe.Scale = tiLeManHinh()
	b.bb.Enabled = true
end

local function anNguoi()
	if bongNg then
		bongNg.bb.Enabled = false
	end
end

local function anBong()
	if bongCS then
		bongCS.bb.Enabled = false
	end
	anNguoi()
end

-- CSGT giơ tay phải lên vành mũ chào (~1,6 giây) rồi hạ tay. Chỉ xoay khối "TayPhai" trên máy này.
local dangChao: { [Model]: boolean } = {}
local function chao(ng: Model)
	local tay = ng:FindFirstChild("TayPhai")
	if not (tay and tay:IsA("BasePart")) or dangChao[ng] then
		return
	end
	dangChao[ng] = true
	local vai = Vector3.new(0.98, 3.95, 0) -- vai phải (so với chân CSGT, mặt nhìn -Z)
	local dich = Vector3.new(0.42, 4.85, -0.6) -- mép mũ bên phải, trước trán
	local huong = (dich - vai).Unit
	local nghi = CFrame.new(0.98, 3.15, 0) -- tay buông thõng
	local gio = CFrame.lookAt(vai, vai + huong) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.new(0, 0.85, 0)
	task.spawn(function()
		local t0 = os.clock()
		while tay.Parent do
			local t = os.clock() - t0
			if t > 1.6 then
				break
			end
			local a = if t < 0.25 then t / 0.25 elseif t < 1.35 then 1 else 1 - (t - 1.35) / 0.25
			tay.CFrame = ng:GetPivot() * nghi:Lerp(gio, math.clamp(a, 0, 1))
			task.wait()
		end
		if tay.Parent then
			tay.CFrame = ng:GetPivot() * nghi
		end
		dangChao[ng] = nil
	end)
end

local function an()
	phien += 1
	choNop = false
	anBong()
	if ui.the then
		ui.the.Visible = false
		ui.nut.Visible = false
		ui.tieuDe.Visible = true
		ui.noiDung.Visible = true
	end
end

local function nopPhat()
	if not choNop then
		return
	end
	local r = remote
	if r then
		r:FireServer("NopPhat")
	end
end

local DUNG = '<font color="#107850">✓ %s</font>'
local SAI = '<font color="#C0392B">× %s</font>'

local function khiTuyt(du: any)
	phien += 1
	choNop = false
	ui.the.Visible = true
	ui.nut.Visible = false
	ui.tieuDe.Text = "🚨 Tuýt! CSGT ra hiệu dừng xe"
	ui.noiDung.Text = "Xe tấp vào lề và dừng lại, xuống xe chờ kiểm tra giấy tờ…"
	local c = nc
	if c and c.GD and c.GD.ship and c.GD.ship.DongMenu then
		pcall(c.GD.ship.DongMenu)
	end
end

local function khiDiToi(du: any)
	phien += 1
	choNop = false
	ui.the.Visible = true
	ui.nut.Visible = false
	ui.tieuDe.Text = "🚨 Dừng xe kiểm tra"
	ui.noiDung.Text = "CSGT đang đi tới, đứng cạnh xe chờ một chút…"
end

local function khiKiemTra(du: any)
	phien += 1
	local ph = phien
	choNop = false
	-- (anh góp ý 11/12) hiện thành đoạn hội thoại trên đầu CSGT; không thấy CSGT (ở xa / chưa tải) thì dùng thẻ cũ
	local ng = timCSGTDung()
	local dungBong = ng ~= nil
	ui.the.Visible = not dungBong
	ui.tieuDe.Visible = true
	ui.noiDung.Visible = true
	ui.nut.Visible = false
	local tenChot = tostring(du.chot or "")
	if du.tuanTra then
		-- tổ tuần tra: thêm tên phố nếu server biết ("tuần tra" = không rõ phố thì bỏ, tránh lặp chữ)
		ui.tieuDe.Text = "🚓 Tổ tuần tra" .. (if tenChot ~= "" and tenChot ~= "tuần tra" then " · " .. tenChot else "")
	else
		ui.tieuDe.Text = "🚓 Trạm kiểm soát · " .. tenChot
	end
	local loi = if typeof(du.loi) == "table" then du.loi else {}
	local tong = tonumber(du.tong) or 0
	local giay = tonumber(du.giay) or 4.6
	task.spawn(function()
		local dong = { "CSGT kiểm tra:" }
		if dungBong then
			-- giống ngoài đời: CSGT giơ tay chào → chào hỏi → người chơi đáp → mới kiểm tra
			chao(ng :: Model)
			task.wait(0.6)
			if ph ~= phien then
				return
			end
			noiCSGT(ng :: Model, ui.tieuDe.Text, "<b>Chào bạn!</b> Đề nghị bạn cho kiểm tra mũ bảo hiểm và giấy tờ xe.")
			task.wait(1.5)
			if ph ~= phien then
				return
			end
			noiNguoi("Vâng, giấy tờ của tôi đây ạ.")
			task.wait(1.0)
			if ph ~= phien then
				return
			end
			anNguoi()
			giay = math.max(2.5, giay - TRUOC_KIEM)
			dong = { "Để tôi kiểm tra…" }
		end
		local function hien()
			if ph ~= phien then
				return
			end
			if dungBong then
				noiCSGT(ng :: Model, ui.tieuDe.Text, table.concat(dong, "\n"))
			else
				ui.noiDung.Text = table.concat(dong, "\n")
			end
		end
		hien()
		local moc = giay / 5.5
		task.wait(moc)
		if du.xeDap then
			table.insert(dong, string.format(DUNG, "Xe đạp: không cần mũ, bằng lái")) -- 4.10 phần 2
		else
			table.insert(dong, string.format(if du.mu then DUNG else SAI, "Mũ bảo hiểm"))
		end
		hien()
		task.wait(moc)
		if du.canBang then
			table.insert(dong, string.format(if du.bang then DUNG else SAI, "Bằng lái " .. tostring(du.loaiBang or "A1")))
		elseif not du.xeDap then
			table.insert(dong, string.format(DUNG, "Bằng lái: xe 50 cc không cần"))
		end
		hien()
		task.wait(moc)
		table.insert(dong, string.format(DUNG, "Giấy tờ xe"))
		hien()
		task.wait(moc * 1.2)
		if #loi == 0 then
			table.insert(dong, '\n<font color="#107850"><b>Giấy tờ đầy đủ. Cảm ơn, mời lên xe đi tiếp!</b></font>')
			hien()
			return
		end
		for i, l in loi do
			table.insert(dong, string.format('%s<font color="#C0392B"><b>× Lỗi: %s</b></font>', if i == 1 then "\n" else "", tostring(l.ten)))
		end
		hien()
		task.wait(math.max(0.1, giay - moc * 4.2) + 0.1)
		if ph ~= phien then
			return
		end
		local ten = tostring(du.xe or "xe")
		for _, l in loi do
			if l.ma ~= nil and (tonumber(l.tien) or 0) <= 0 then
				-- 4.10 phần 2: cả biên bản đã chạm mức trần (12% giá xe)
				table.insert(dong, string.format("%s: không tính thêm (đã đủ mức trần biên bản)", tostring(l.ten)))
			elseif l.toiThieu == true then
				-- Sửa 13/12 (🟡): xe rẻ / miễn phí bị nâng lên mức tối thiểu, không in "x% giá xe" sai
				table.insert(dong, string.format("%s: mức phạt tối thiểu <b>%s</b>", tostring(l.ten), tien(tonumber(l.tien) or 0)))
			else
				table.insert(dong, string.format("%s: %d%% giá xe = <b>%s</b>", tostring(l.ten), math.floor((tonumber(l.phanTram) or 0) + 0.5), tien(tonumber(l.tien) or 0)))
			end
		end
		table.insert(dong, string.format('<font size="12">Giá xe %s: %s</font>', ten, tien(tonumber(du.gia) or 0)))
		if not du.bang and du.canBang then
			table.insert(dong, '<font size="12" color="#2F6FD8">📝 Thi bằng A1 ở Trung tâm sát hạch (bãi xe Trần Nhật Duật)</font>')
		end
		if not du.mu then
			table.insert(dong, '<font size="12" color="#2F6FD8">⛑️ Bấm nút ⛑️ (phím J) để đội mũ</font>')
		end
		-- 4.10 phần 2: lời nhắc lịch sự cho lỗi lúc đang chạy (không trích luật thật, #30)
		for _, l in loi do
			local nhacLoi = if typeof(l.ma) == "string" then Luat.LOI_NHAC[l.ma] else nil
			if typeof(nhacLoi) == "string" and l.ma ~= "KhongMu" then
				table.insert(dong, '<font size="12" color="#2F6FD8">💡 ' .. nhacLoi .. '</font>')
			end
		end
		hien()
		if ph ~= phien then
			return
		end
		if dungBong then
			-- biên bản đã ở bong bóng trên đầu CSGT: màn hình chỉ hiện nút nộp phạt ở mép phải
			ui.tieuDe.Visible = false
			ui.noiDung.Visible = false
			ui.the.Visible = true
		end
		ui.nut.Text = "Nộp phạt " .. tien(tong)
		ui.nut.Visible = true
		choNop = true
	end)
end

local function khiXong(du: any)
	phien += 1
	local ph = phien
	choNop = false
	ui.nut.Visible = false
	ui.the.Visible = true
	local them = ""
	if du and du.coDon and (tonumber(du.bu) or 0) > 0 then
		them = "\nĐơn đang chạy được cộng bù " .. DonVi.DinhDangThoiGian(tonumber(du.bu) or 0) .. "."
	end
	local chu = '<font color="#107850"><b>✅ Giấy tờ đầy đủ. Cảm ơn bạn, mời lên xe đi tiếp!</b></font>' .. them
	local ng = timCSGTDung()
	if ng then
		ui.the.Visible = false
		noiCSGT(ng, ui.tieuDe.Text, chu)
	else
		ui.noiDung.Text = chu
	end
	task.delay(2.5, function()
		if ph == phien then
			an()
		end
	end)
end

local function khiDaNop(du: any)
	an()
	-- CSGT chào tạm biệt trong bong bóng 2,5 giây
	local ng = timCSGTDung()
	if ng then
		local ph = phien
		noiCSGT(ng, nil, "Cảm ơn bạn đã hợp tác. Đi đường cẩn thận nhé!")
		task.delay(2.5, function()
			if ph == phien then
				anBong()
			end
		end)
	end
	local so = tonumber(du and du.tien) or 0
	local thieu = tonumber(du and du.thieu) or 0
	local chu = "🚓 Đã nộp phạt " .. tien(so)
	if thieu > 0 then
		chu ..= " (không đủ tiền, đã nộp hết số đang có)"
	elseif du and du.tuDong then
		chu ..= " (tự nộp)"
	end
	nhac(chu .. " · lên xe đi tiếp, đi đường cẩn thận nhé!")
end

-- ===================== KHỞI TẠO =====================
function CSGT.KhoiTao(ngCanh: NgCanh)
	nc = ngCanh
	dungThe(ngCanh.gui)
	ui.nut.Activated:Connect(nopPhat)
	-- máy tính: Enter = nộp phạt
	ContextActionService:BindAction("CSGT_NopPhat", function(_, trangThai: Enum.UserInputState): Enum.ContextActionResult
		if trangThai == Enum.UserInputState.Begin and choNop then
			nopPhat()
			return Enum.ContextActionResult.Sink
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.Return)

	task.spawn(function()
		local Remotes = ReplicatedStorage:WaitForChild("Remotes")
		local r = Remotes:WaitForChild("CSGT", 60) :: RemoteEvent?
		if not r then
			warn("[CSGT] không thấy Remotes/CSGT")
			return
		end
		remote = r
		r.OnClientEvent:Connect(function(loai: string, du: any)
			if loai == "Tuyt" then
				khiTuyt(du)
			elseif loai == "DiToi" then
				khiDiToi(du)
			elseif loai == "KiemTra" then
				khiKiemTra(du)
			elseif loai == "Xong" then
				khiXong(du)
			elseif loai == "DaNop" then
				khiDaNop(du)
			elseif loai == "Huy" then
				an()
			end
		end)
	end)

	CollectionService:GetInstanceRemovedSignal("DoiTuanTra"):Connect(function(mo: Instance)
		changCua[mo :: Model] = nil
	end)
	CollectionService:GetInstanceRemovedSignal("ChotCSGT"):Connect(function(chot: Instance)
		local dung = chot:FindFirstChild("CSGTDung")
		if dung then
			daDatXong[dung :: Model] = nil
		end
	end)
	RunService.RenderStepped:Connect(moiKhung)
end

return CSGT
