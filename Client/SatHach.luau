--!strict
-- SatHach (ModuleScript, StarterPlayerScripts/Client) — bước 4.9 (#136): thi bằng A1 — CHỈ HIỂN THỊ + gửi Ý ĐỊNH
-- Server (SatHachService) quyết định hết: lệ phí, lượt thi, đề thi, chấm điểm, cấp bằng.
--   • Đứng ở vòng vàng trước quầy (bãi xe Trần Nhật Duật) → nút "📝 Trung tâm sát hạch A1" [E] → bảng: 2 phần thi,
--     đóng lệ phí / thi lại (giữ nút 0,5 giây rồi xác nhận), vào thi.
--   • Lý thuyết: 1 câu / màn, 3 đáp án nút to (hợp điện thoại), ô số 1–10 để nhảy câu, đồng hồ đếm ngược, nộp bài.
--     Xong thì hiện kết quả + câu sai kèm đáp án đúng (để học luật).
--   • Thực hành: dải trên cùng (bài đang thi, giờ bài, điểm), chữ đỏ "−5 Chạm vạch", quả cầu vàng chỉ đường
--     phía trước (chỉ máy mình thấy), người chơi khác mờ đi cho đỡ rối mắt (như sân riêng).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SH = require(Shared:WaitForChild("SatHachChung") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer
local SatHach = {}

type NgCanh = { gui: ScreenGui, GD: any, dangLai: () -> boolean }
local nc: NgCanh? = nil
local remote: RemoteEvent? = nil
local ui: { [string]: any } = {}
local che = "" -- "" | "Bang" (bảng quầy) | "LyThuyet" | "KetQua"
local trangThai: { [string]: any }? = nil
-- bài lý thuyết đang làm
local de: { { hoi: string, chon: { string } } } = {}
local han = 0
local traLoi: { number } = {}
local cauDang = 1
local daNop = false

local MAU = {
	nen = Color3.fromRGB(18, 20, 26),
	the = Color3.fromRGB(30, 33, 42),
	the2 = Color3.fromRGB(40, 44, 56),
	chu = Color3.fromRGB(235, 238, 245),
	phu = Color3.fromRGB(150, 156, 170),
	la = Color3.fromRGB(40, 160, 90),
	xanh = Color3.fromRGB(47, 120, 220),
	cam = Color3.fromRGB(232, 120, 20),
	xam = Color3.fromRGB(70, 74, 86),
	do_ = Color3.fromRGB(200, 60, 50),
	vang = Color3.fromRGB(250, 200, 40),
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
	b.TextSize = 14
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
local function kcQuay(): number
	local r = remote
	local p = r and r:GetAttribute("ViTriQuay")
	local h = hrp()
	if typeof(p) ~= "Vector3" or not h then
		return math.huge
	end
	return Vector3.new(h.Position.X - p.X, 0, h.Position.Z - p.Z).Magnitude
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
local function dongHo(giay: number): string
	giay = math.max(0, math.floor(giay))
	return string.format("%d:%02d", giay // 60, giay % 60)
end

-- nút giữ 0,5 giây (việc tốn tiền)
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

local function xacNhan(cau: string, chuDongY: string, dongY: () -> ())
	ui.xnCau.Text = cau
	ui.xnDongY.Text = chuDongY
	ui.xacNhan.Visible = true
	ui.lamXacNhan = dongY
end

local function xoaDs()
	for _, c in ui.ds:GetChildren() do
		if not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end
end

local function the(thu: number, cao: number): Frame
	local f = Instance.new("Frame")
	f.BackgroundColor3 = MAU.the2
	f.Size = UDim2.new(1, -6, 0, cao)
	f.LayoutOrder = thu
	f.Parent = ui.ds
	bo(f, 10)
	return f
end

-- ===================== BẢNG QUẦY =====================
local veBang: () -> ()
local veLyThuyet: () -> ()

local function dong()
	che = ""
	ui.bang.Visible = false
	ui.xacNhan.Visible = false
end

local function moBang()
	che = "Bang"
	ui.bang.Visible = true
	ui.xacNhan.Visible = false
	trangThai = nil
	veBang()
	gui("Xem")
end

local function nutHanhDong(thu: number, chu: string, mau: Color3, lam: () -> (), giu: boolean?)
	local b = nut(ui.ds, chu, mau, UDim2.new(1, -6, 0, 48))
	b.LayoutOrder = thu
	b.TextSize = 15
	if giu then
		ganGiu(b, lam)
	else
		b.Activated:Connect(lam)
	end
	return b
end

veBang = function()
	if che ~= "Bang" then
		return
	end
	ui.tieuDe.Text = "📝 Trung tâm sát hạch · bằng A1"
	ui.phuDe.Text = string.format("💰 %s   ·   xe số cấp 2–4 cần bằng A1", tien(tonumber(nguoiChoi:GetAttribute("Tien")) or 0))
	xoaDs()
	local s = trangThai
	if not s then
		nhan(ui.ds, "Đang xem hồ sơ…", 13, false, MAU.phu).LayoutOrder = 1
		return
	end
	if s.coBang then
		local f = the(1, 110)
		f.BackgroundColor3 = Color3.fromRGB(30, 70, 50)
		local t1 = nhan(f, "✅ BẠN ĐÃ CÓ BẰNG A1", 18, true)
		t1.Position = UDim2.fromOffset(12, 12)
		t1.Size = UDim2.new(1, -24, 0, 24)
		local t2 = nhan(f, "Được mua và chạy mọi xe số, xe ga cấp 2–4 ở cửa hàng xe và Chợ xe cũ. Xem thẻ bằng trong 📱 → Cài đặt.", 13, false, MAU.chu)
		t2.Position = UDim2.fromOffset(12, 44)
		t2.Size = UDim2.new(1, -24, 0, 60)
		return
	end
	-- 2 phần thi + trạng thái
	local function phan(thu: number, tieuDe: string, moTa: string, xong: boolean, luot: number)
		local f = the(thu, 86)
		local t1 = nhan(f, tieuDe, 15, true)
		t1.Position = UDim2.fromOffset(10, 8)
		t1.Size = UDim2.new(1, -20, 0, 20)
		local t2 = nhan(f, moTa, 11, false, MAU.phu)
		t2.Position = UDim2.fromOffset(10, 30)
		t2.Size = UDim2.new(1, -20, 0, 32)
		local chu = if xong then "✅ Đã đạt" elseif luot > 0 then "🎫 Còn 1 lượt thi" else "⚪ Chưa có lượt thi"
		local t3 = nhan(f, chu, 12, true, if xong then Color3.fromRGB(120, 220, 140) elseif luot > 0 then MAU.vang else MAU.phu)
		t3.Position = UDim2.fromOffset(10, 64)
		t3.Size = UDim2.new(1, -20, 0, 16)
	end
	phan(1, "1. Lý thuyết", string.format("%d câu luật giao thông, đúng từ %d câu là đạt · có %d câu điểm liệt, sai là trượt · %s",
		SH.SO_CAU, SH.CAU_DAT, SH.SO_CAU_LIET, dongHo(SH.GIAY_LY_THUYET)), s.quaLT, s.luotLT)
	phan(2, "2. Thực hành trên sân", string.format("Xe số của trung tâm, phải đội mũ · 4 bài: vòng số 8, đường thẳng hẹp, quanh co, gồ ghề · còn từ %d/100 điểm là đạt",
		SH.DIEM_DAT), false, if s.quaLT then s.luotTH else 0)
	-- nút việc cần làm tiếp
	if not s.quaLT and s.luotLT <= 0 and s.luotTH <= 0 then
		nutHanhDong(3, string.format("💳 Đóng lệ phí %s (thi cả 2 phần)", tien(s.phi)), MAU.la, function()
			xacNhan(string.format("Đóng lệ phí thi bằng A1 %s?\nTrượt phần nào thi lại phần đó %s.", tien(s.phi), tien(s.phiLai)), "💳 Đóng phí", function()
				gui("DongPhi")
			end)
		end, true)
	elseif not s.quaLT and s.luotLT > 0 then
		nutHanhDong(3, "📝 Vào thi lý thuyết", MAU.xanh, function()
			gui("VaoLT")
		end)
	elseif not s.quaLT then
		nutHanhDong(3, string.format("🔁 Thi lại lý thuyết · %s", tien(s.phiLai)), MAU.cam, function()
			xacNhan(string.format("Đóng %s để thi lại lý thuyết?", tien(s.phiLai)), "💳 Đóng phí", function()
				gui("ThiLai", "LT")
			end)
		end, true)
	elseif s.luotTH > 0 then
		if not s.doiMu then
			local g = nhan(ui.ds, "⛑️ Phải đội mũ bảo hiểm mới được vào sân: bấm ⛑️" .. (if UserInputService.KeyboardEnabled then " (phím J)" else "") .. " rồi vào thi.", 13, true, MAU.vang)
			g.LayoutOrder = 3
			g.Size = UDim2.new(1, -6, 0, 36)
		end
		nutHanhDong(4, "🏍️ Vào thi thực hành", if s.doiMu then MAU.xanh else MAU.xam, function()
			dong()
			gui("VaoTH")
		end)
	else
		nutHanhDong(3, string.format("🔁 Thi lại thực hành · %s", tien(s.phiLai)), MAU.cam, function()
			xacNhan(string.format("Đóng %s để thi lại thực hành?", tien(s.phiLai)), "💳 Đóng phí", function()
				gui("ThiLai", "TH")
			end)
		end, true)
	end
	local g = nhan(ui.ds, "💡 Lượt thi bị trừ ngay khi vào thi. Thoát game giữa chừng là mất lượt.", 11, false, MAU.phu)
	g.LayoutOrder = 9
	g.Size = UDim2.new(1, -6, 0, 30)
end

-- ===================== LÝ THUYẾT =====================
local function nop()
	if daNop then
		return
	end
	daNop = true
	gui("NopLT", traLoi)
	ui.ltCau.Text = "Đang chấm bài…"
	for _, b in ui.ltChon do
		b.Visible = false
	end
end

veLyThuyet = function()
	if che ~= "LyThuyet" then
		return
	end
	local c = de[cauDang]
	if not c or daNop then
		return
	end
	ui.ltSo.Text = string.format("Câu %d/%d", cauDang, #de)
	ui.ltCau.Text = c.hoi
	for i, b in ui.ltChon do
		local chu = c.chon[i]
		b.Visible = chu ~= nil
		if chu then
			b.Text = string.format("%s. %s", string.char(64 + i), chu)
			b.BackgroundColor3 = if traLoi[cauDang] == i then MAU.xanh else MAU.the2
		end
	end
	local daLam = 0
	for i, o in ui.ltO do
		local co = (traLoi[i] or 0) > 0
		if co then
			daLam += 1
		end
		o.Visible = i <= #de
		o.BackgroundColor3 = if i == cauDang then MAU.vang elseif co then MAU.la else MAU.the2
		o.TextColor3 = if i == cauDang then Color3.new(0, 0, 0) else Color3.new(1, 1, 1)
	end
	ui.ltNop.Text = string.format("📨 Nộp bài (%d/%d)", daLam, #de)
end

local function moLyThuyet(d: any)
	de = {}
	for _, c in d.cau or {} do
		if typeof(c) == "table" and typeof(c.hoi) == "string" and typeof(c.chon) == "table" then
			table.insert(de, { hoi = c.hoi, chon = c.chon })
		end
	end
	han = tonumber(d.han) or (workspace:GetServerTimeNow() + SH.GIAY_LY_THUYET)
	traLoi = table.create(#de, 0)
	cauDang = 1
	daNop = false
	ui.bang.Visible = false
	ui.xacNhan.Visible = false
	ui.ketQua.Visible = false
	ui.lyThuyet.Visible = true
	che = "LyThuyet"
	veLyThuyet()
end

-- ===================== KẾT QUẢ =====================
local function moKetQua(tieuDe: string, mauTD: Color3, dong: { string }, nutTiep: string?, lamTiep: (() -> ())?)
	che = "KetQua"
	ui.lyThuyet.Visible = false
	ui.bang.Visible = false
	ui.ketQua.Visible = true
	ui.kqTieuDe.Text = tieuDe
	ui.kqTieuDe.TextColor3 = mauTD
	for _, c in ui.kqDs:GetChildren() do
		if not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end
	for i, chu in dong do
		local t = nhan(ui.kqDs, chu, 13, false, MAU.chu)
		t.AutomaticSize = Enum.AutomaticSize.Y
		t.Size = UDim2.new(1, -6, 0, 0)
		t.LayoutOrder = i
	end
	ui.kqTiep.Visible = nutTiep ~= nil
	ui.kqTiep.Text = nutTiep or ""
	ui.lamTiep = lamTiep
end

local function dongKetQua()
	che = ""
	ui.ketQua.Visible = false
end

-- ===================== THỰC HÀNH: DẢI TRÊN CÙNG, CHỮ TRỪ ĐIỂM, QUẢ CẦU CHỈ ĐƯỜNG =====================
local cauChi: Part? = nil
local tienDoMay = 1 -- tiến độ máy mình tự tính (chỉ để đặt quả cầu, không gửi lên server)
local daMo: { [BasePart]: boolean } = {} -- khối của người khác đang làm mờ

local function boMo()
	for p in daMo do
		if p.Parent then
			p.LocalTransparencyModifier = 0
		end
	end
	table.clear(daMo)
end

local function lamMoNguoiKhac()
	for _, pl in Players:GetPlayers() do
		if pl ~= nguoiChoi and pl.Character then
			for _, p in pl.Character:GetDescendants() do
				if p:IsA("BasePart") and not daMo[p] then
					p.LocalTransparencyModifier = 0.75
					daMo[p] = true
				end
			end
		end
	end
end

local function hienTru(chu: string)
	local t = ui.thTru
	t.Text = chu
	t.Visible = true
	local ma = os.clock()
	ui.thTruLuc = ma
	task.delay(2.2, function()
		if ui.thTruLuc == ma then
			t.Visible = false
		end
	end)
end

local tich = 0
local tichMo = 0
local function capNhat(dt: number)
	local c = nc :: NgCanh
	local dangThi = nguoiChoi:GetAttribute("ThiThucHanh") == true
	-- dải thực hành
	ui.thDai.Visible = dangThi
	if dangThi then
		local bai = tonumber(nguoiChoi:GetAttribute("ThiBai")) or 0
		local bd = nguoiChoi:GetAttribute("ThiBaiBD")
		local diem = tonumber(nguoiChoi:GetAttribute("ThiDiem")) or SH.DIEM_GOC
		local bayGio = workspace:GetServerTimeNow()
		-- Sửa 11/12 (soát lại): ThiBai ngoài 1–4 (dữ liệu lạ) thì SH.BAI[bai] = nil → không lỗi, hiện như đang chạy tới bài tiếp
		local baiTT = if bai > 0 then SH.BAI[bai] else nil
		local tenBai = if baiTT then string.format("Bài %d/4 · %s", bai, baiTT.ten) else "Chạy theo vạch vàng tới bài tiếp"
		local gio = ""
		if baiTT and typeof(bd) == "number" then
			gio = string.format("   ⏱ %s/%s", dongHo(bayGio - bd), dongHo(baiTT.gioiHan))
		end
		local thiBD = nguoiChoi:GetAttribute("ThiBD")
		local con = if typeof(thiBD) == "number" then SH.GIAY_TOI_DA - (bayGio - thiBD) else SH.GIAY_TOI_DA
		ui.thChu.Text = string.format("🏁 %s%s   ·   %d điểm   ·   còn %s", tenBai, gio, diem, dongHo(con))
		ui.thDai.BackgroundColor3 = if diem >= SH.DIEM_DAT + 10 then Color3.fromRGB(30, 110, 70) else Color3.fromRGB(170, 100, 20)
	end
	tich += dt
	if tich < 0.1 then
		return
	end
	tich = 0
	-- quả cầu chỉ đường (chỉ máy mình thấy) + làm mờ người khác
	if dangThi then
		local h = hrp()
		if h then
			local i = SH.TimTienDo(h.Position, tienDoMay, 2, 8)
			tienDoMay = i
			local dich = SH.DUONG[math.min(#SH.DUONG, i + 5)].p
			if not cauChi then
				local p = Instance.new("Part")
				p.Name = "CauChiDuong"
				p.Shape = Enum.PartType.Ball
				p.Size = Vector3.new(1.2, 1.2, 1.2)
				p.Material = Enum.Material.Neon
				p.Color = MAU.vang
				p.Transparency = 0.25
				p.Anchored = true
				p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
				p.CastShadow = false
				p.Parent = workspace
				cauChi = p
			end
			(cauChi :: Part).Position = Vector3.new(dich.X, SH.MAT_SAN + 1.2 + 0.25 * math.sin(os.clock() * 4), dich.Z)
		end
		tichMo += 0.1
		if tichMo >= 0.5 then
			tichMo = 0
			lamMoNguoiKhac()
		end
	else
		if cauChi then
			cauChi:Destroy()
			cauChi = nil
		end
		tienDoMay = 1
		if next(daMo) then
			boMo()
		end
	end
	-- lý thuyết: đồng hồ + tự nộp khi hết giờ
	if che == "LyThuyet" and not daNop then
		local con = han - workspace:GetServerTimeNow()
		ui.ltGio.Text = "⏱ " .. dongHo(con)
		ui.ltGio.TextColor3 = if con < 30 then Color3.fromRGB(255, 120, 110) else MAU.chu
		if con <= 0 then
			nop()
		end
	end
	-- nút [E] ở quầy
	local kc = kcQuay()
	if kc <= SH.KC_QUAY and che == "" and not dangThi and not c.dangLai() then
		HanhDong.Dat("SatHach", "📝 Trung tâm sát hạch A1", Color3.fromRGB(40, 110, 190), false, moBang, 60, kc)
	else
		HanhDong.Dat("SatHach", nil) -- Sửa 11/12 (soát lại): ra khỏi tầm quầy → xóa nút ngay (trước: treo tới 1 giây)
	end
	local coNuoc, coGhe = false, false -- Sửa 11/12 (soát lại): ghi nhận đã đề xuất chưa, không thì xóa ngay bên dưới
	-- #137: ghế chờ trống gần nhất → nút "💺 Ngồi chờ" (server kiểm tra lại rồi mới cho ngồi)
	if che == "" and not dangThi and not c.dangLai() then
		local nv = nguoiChoi.Character
		local hum = nv and nv:FindFirstChildOfClass("Humanoid")
		local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
		if hum and not hum.Sit and hrp and hrp:IsA("BasePart") then
			local tot: Seat?, kcG = nil, SH.KC_GHE
			for _, g in CollectionService:GetTagged("GheChoSatHach") do
				if g:IsA("Seat") and not g.Occupant then
					local k = (g.Position - hrp.Position).Magnitude
					if k < kcG then
						tot, kcG = g, k
					end
				end
			end
			-- #137: máy lọc nước → nút "💧 Uống nước" (miễn phí, server tính +⚡ và thời gian chờ)
			local nuoc = remote and remote:GetAttribute("ViTriNuoc")
			if typeof(nuoc) == "Vector3" then
				local kcN = Vector3.new(hrp.Position.X - nuoc.X, 0, hrp.Position.Z - nuoc.Z).Magnitude
				if kcN <= 6 then
					coNuoc = true
					HanhDong.Dat("SatHachNuoc", "💧 Uống nước", Color3.fromRGB(40, 140, 210), false, function()
						if remote then
							remote:FireServer("UongNuoc")
						end
					end, 56, kcN)
				end
			end
			if tot then
				local ghe = tot
				coGhe = true
				HanhDong.Dat("SatHachGhe", "💺 Ngồi chờ", Color3.fromRGB(120, 126, 134), false, function()
					if remote then
						remote:FireServer("Ngoi", ghe)
					end
				end, 55, kcG)
			end
		end
	end
	if not coNuoc then
		HanhDong.Dat("SatHachNuoc", nil) -- Sửa 11/12 (soát lại): rời máy nước / đang thi / đang ngồi → xóa nút ngay
	end
	if not coGhe then
		HanhDong.Dat("SatHachGhe", nil) -- Sửa 11/12 (soát lại): hết ghế trống gần / đã ngồi → xóa nút ngay
	end
	if che == "Bang" and kc > SH.KC_QUAY + 12 then
		dong()
	end
end

-- ===================== GIAO DIỆN =====================
local function khung(c: NgCanh, ten: string): Frame
	local f = Instance.new("Frame")
	f.Name = ten
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.52)
	f.Size = UDim2.new(0, 440, 0.8, 0)
	f.BackgroundColor3 = MAU.nen
	f.BackgroundTransparency = 0.04
	f.Visible = false
	f.ZIndex = 20
	f.Parent = c.gui
	bo(f, 14)
	local gh = Instance.new("UISizeConstraint")
	gh.MaxSize = Vector2.new(440, 580)
	gh.Parent = f
	return f
end

local function cuon(cha: Instance, viTri: UDim2, kt: UDim2): ScrollingFrame
	local ds = Instance.new("ScrollingFrame")
	ds.Position = viTri
	ds.Size = kt
	ds.BackgroundTransparency = 1
	ds.BorderSizePixel = 0
	ds.ScrollBarThickness = 4
	ds.CanvasSize = UDim2.new()
	ds.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ds.Parent = cha
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 6)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = ds
	return ds
end

local function taoGiaoDien(c: NgCanh)
	-- ===== bảng quầy =====
	local bang = khung(c, "BangSatHach")
	local td = nhan(bang, "", 16, true)
	td.Position = UDim2.fromOffset(14, 10)
	td.Size = UDim2.new(1, -60, 0, 22)
	ui.tieuDe = td
	local pd = nhan(bang, "", 11, false, MAU.phu)
	pd.Position = UDim2.fromOffset(14, 34)
	pd.Size = UDim2.new(1, -28, 0, 16)
	ui.phuDe = pd
	local x = nut(bang, "✖", MAU.xam, UDim2.fromOffset(34, 34))
	x.AnchorPoint = Vector2.new(1, 0)
	x.Position = UDim2.new(1, -10, 0, 8)
	x.Activated:Connect(dong)
	ui.ds = cuon(bang, UDim2.fromOffset(10, 58), UDim2.new(1, -16, 1, -66))
	ui.bang = bang

	-- ===== hộp xác nhận =====
	local xn = Instance.new("Frame")
	xn.AnchorPoint = Vector2.new(0.5, 0.5)
	xn.Position = UDim2.fromScale(0.5, 0.5)
	xn.Size = UDim2.fromOffset(320, 150)
	xn.BackgroundColor3 = MAU.the
	xn.Visible = false
	xn.ZIndex = 30
	xn.Parent = c.gui
	bo(xn, 14)
	local cau = nhan(xn, "", 14, true)
	cau.Position = UDim2.fromOffset(14, 14)
	cau.Size = UDim2.new(1, -28, 0, 70)
	ui.xnCau = cau
	local dy = nut(xn, "", MAU.la, UDim2.new(0.5, -18, 0, 40))
	dy.Position = UDim2.new(0, 12, 1, -52)
	ui.xnDongY = dy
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

	-- ===== bài lý thuyết =====
	local lt = khung(c, "BaiLyThuyet")
	local ltTd = nhan(lt, "📝 Thi lý thuyết bằng A1", 15, true)
	ltTd.Position = UDim2.fromOffset(14, 10)
	ltTd.Size = UDim2.new(0.6, 0, 0, 20)
	local gio = nhan(lt, "⏱ 2:30", 16, true)
	gio.AnchorPoint = Vector2.new(1, 0)
	gio.Position = UDim2.new(1, -14, 0, 10)
	gio.Size = UDim2.fromOffset(90, 20)
	gio.TextXAlignment = Enum.TextXAlignment.Right
	ui.ltGio = gio
	-- ô số 1–10
	local hang = Instance.new("Frame")
	hang.BackgroundTransparency = 1
	hang.Position = UDim2.fromOffset(12, 38)
	hang.Size = UDim2.new(1, -24, 0, 30)
	hang.Parent = lt
	local g = Instance.new("UIGridLayout")
	g.CellSize = UDim2.new(0.1, -4, 0, 28)
	g.CellPadding = UDim2.fromOffset(4, 4)
	g.SortOrder = Enum.SortOrder.LayoutOrder
	g.Parent = hang
	ui.ltO = {}
	for i = 1, SH.SO_CAU do
		local o = nut(hang, tostring(i), MAU.the2, UDim2.fromOffset(28, 28))
		o.LayoutOrder = i
		o.TextSize = 12
		o.Activated:Connect(function()
			if i <= #de then
				cauDang = i
				veLyThuyet()
			end
		end)
		ui.ltO[i] = o
	end
	-- câu hỏi + đáp án nằm trong khung cuộn (màn hình điện thoại nằm ngang thấp vẫn đủ chỗ)
	local than = cuon(lt, UDim2.fromOffset(12, 74), UDim2.new(1, -24, 1, -134))
	local so = nhan(than, "", 13, true, MAU.vang)
	so.Size = UDim2.new(1, -6, 0, 18)
	so.LayoutOrder = 1
	ui.ltSo = so
	local cauHoi = nhan(than, "", 16, true)
	cauHoi.Size = UDim2.new(1, -6, 0, 0)
	cauHoi.AutomaticSize = Enum.AutomaticSize.Y
	cauHoi.LayoutOrder = 2
	ui.ltCau = cauHoi
	ui.ltChon = {}
	for i = 1, 4 do
		local b = nut(than, "", MAU.the2, UDim2.new(1, -6, 0, 50))
		b.LayoutOrder = 2 + i
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextSize = 14
		local dem = Instance.new("UIPadding")
		dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 12), UDim.new(0, 10)
		dem.Parent = b
		b.Activated:Connect(function()
			if daNop or not de[cauDang] then
				return
			end
			traLoi[cauDang] = i
			veLyThuyet()
			-- tự sang câu chưa làm tiếp theo
			local dang = cauDang
			task.delay(0.35, function()
				if che ~= "LyThuyet" or daNop or cauDang ~= dang then
					return
				end
				for k = 1, #de do
					local j = (dang + k - 1) % #de + 1
					if (traLoi[j] or 0) == 0 then
						cauDang = j
						veLyThuyet()
						return
					end
				end
			end)
		end)
		ui.ltChon[i] = b
	end
	local truoc = nut(lt, "◀ Câu trước", MAU.xam, UDim2.new(0.3, -10, 0, 44))
	truoc.AnchorPoint = Vector2.new(0, 1)
	truoc.Position = UDim2.new(0, 14, 1, -12)
	truoc.Activated:Connect(function()
		cauDang = math.max(1, cauDang - 1)
		veLyThuyet()
	end)
	local sau = nut(lt, "Câu sau ▶", MAU.xam, UDim2.new(0.3, -10, 0, 44))
	sau.AnchorPoint = Vector2.new(0, 1)
	sau.Position = UDim2.new(0.3, 10, 1, -12)
	sau.Activated:Connect(function()
		cauDang = math.min(#de, cauDang + 1)
		veLyThuyet()
	end)
	local nopB = nut(lt, "📨 Nộp bài", MAU.la, UDim2.new(0.4, -24, 0, 44)) -- chừa khe 10 px với nút Câu sau
	nopB.AnchorPoint = Vector2.new(1, 1)
	nopB.Position = UDim2.new(1, -14, 1, -12)
	nopB.Activated:Connect(function()
		if daNop then
			return
		end
		local conTrong = 0
		for i = 1, #de do
			if (traLoi[i] or 0) == 0 then
				conTrong += 1
			end
		end
		if conTrong > 0 then
			xacNhan(string.format("Còn %d câu chưa làm (tính là sai). Nộp bài luôn?", conTrong), "📨 Nộp", nop)
		else
			nop()
		end
	end)
	ui.ltNop = nopB
	ui.lyThuyet = lt

	-- ===== kết quả =====
	local kq = khung(c, "KetQuaSatHach")
	local kqTd = nhan(kq, "", 20, true)
	kqTd.Position = UDim2.fromOffset(14, 14)
	kqTd.Size = UDim2.new(1, -28, 0, 26)
	ui.kqTieuDe = kqTd
	ui.kqDs = cuon(kq, UDim2.fromOffset(12, 50), UDim2.new(1, -24, 1, -116))
	local dongB = nut(kq, "Đóng", MAU.xam, UDim2.new(0.4, -14, 0, 44))
	dongB.AnchorPoint = Vector2.new(0, 1)
	dongB.Position = UDim2.new(0, 14, 1, -12)
	dongB.Activated:Connect(dongKetQua)
	local tiep = nut(kq, "", MAU.xanh, UDim2.new(0.6, -14, 0, 44))
	tiep.AnchorPoint = Vector2.new(1, 1)
	tiep.Position = UDim2.new(1, -14, 1, -12)
	tiep.Activated:Connect(function()
		local f = ui.lamTiep
		dongKetQua()
		if f then
			f()
		end
	end)
	ui.kqTiep = tiep
	ui.ketQua = kq

	-- ===== dải thực hành (trên cùng giữa màn hình) + chữ trừ điểm =====
	local dai = Instance.new("Frame")
	dai.Name = "DaiThiThucHanh"
	dai.AnchorPoint = Vector2.new(0.5, 0)
	dai.Position = UDim2.new(0.5, 0, 0, 10)
	dai.Size = UDim2.new(0.9, 0, 0, 40)
	dai.BackgroundColor3 = Color3.fromRGB(30, 110, 70)
	dai.Visible = false
	dai.ZIndex = 15
	dai.Parent = c.gui
	bo(dai, 12)
	local ghDai = Instance.new("UISizeConstraint")
	ghDai.MaxSize = Vector2.new(560, 40)
	ghDai.Parent = dai
	local daiChu = nhan(dai, "", 14, true)
	daiChu.Size = UDim2.new(1, -20, 1, 0)
	daiChu.Position = UDim2.fromOffset(10, 0)
	daiChu.TextYAlignment = Enum.TextYAlignment.Center
	daiChu.TextXAlignment = Enum.TextXAlignment.Center
	daiChu.TextScaled = true
	local ghChu = Instance.new("UITextSizeConstraint")
	ghChu.MaxTextSize = 15
	ghChu.Parent = daiChu
	ui.thDai, ui.thChu = dai, daiChu
	local truChu = Instance.new("TextLabel")
	truChu.AnchorPoint = Vector2.new(0.5, 0)
	truChu.Position = UDim2.new(0.5, 0, 0, 58)
	truChu.Size = UDim2.fromOffset(360, 34)
	truChu.BackgroundTransparency = 1
	truChu.Font = Enum.Font.GothamBlack
	truChu.TextSize = 24
	truChu.TextColor3 = Color3.fromRGB(255, 90, 80)
	truChu.TextStrokeTransparency = 0.3
	truChu.Visible = false
	truChu.ZIndex = 16
	truChu.Parent = c.gui
	ui.thTru = truChu
end

-- ===================== NHẬN TIN TỪ SERVER =====================
local function nhanTin(loai: string, d: any)
	if loai == "TrangThai" and typeof(d) == "table" then
		trangThai = d
		veBang()
	elseif loai == "DeThi" and typeof(d) == "table" then
		moLyThuyet(d)
	elseif loai == "KetQuaLT" and typeof(d) == "table" then
		local dong: { string } = {}
		if d.lyDo then
			table.insert(dong, "⚠️ " .. tostring(d.lyDo))
		end
		table.insert(dong, string.format("Đúng %d/%d câu (cần %d)%s", tonumber(d.dung) or 0, tonumber(d.tong) or SH.SO_CAU, SH.CAU_DAT,
			if d.saiLiet then " · sai câu điểm liệt" else ""))
		if typeof(d.sai) == "table" and #d.sai > 0 then
			table.insert(dong, "")
			table.insert(dong, "Câu làm sai (đáp án đúng):")
			for _, s in d.sai do
				if typeof(s) == "table" then
					table.insert(dong, string.format("%s• %s\n   → %s", if s.liet then "❗" else "", tostring(s.hoi), tostring(s.dapAn)))
				end
			end
		end
		if d.dat then
			table.insert(dong, "")
			table.insert(dong, "Tiếp theo: thi thực hành trên sân. Nhớ đội mũ bảo hiểm ⛑️.")
			moKetQua("✅ ĐẠT LÝ THUYẾT", Color3.fromRGB(120, 220, 140), dong, "🏍️ Vào thi thực hành", function()
				gui("VaoTH")
			end)
		else
			table.insert(dong, "")
			table.insert(dong, "Thi lại lý thuyết: " .. tien(SH.LE_PHI_LAI) .. " ở quầy.")
			moKetQua("❌ CHƯA ĐẠT LÝ THUYẾT", Color3.fromRGB(255, 130, 120), dong, "📝 Về bảng thi", moBang)
		end
	elseif loai == "TH_Tru" and typeof(d) == "table" then
		hienTru(string.format("−%d  %s", tonumber(d.so) or 0, tostring(d.lyDo or "")))
	elseif loai == "TH_Bai" and typeof(d) == "table" then
		nhac(string.format("🏁 Bài %d: %s", tonumber(d.bai) or 0, tostring(d.ten or "")))
	elseif loai == "KetQuaTH" and typeof(d) == "table" then
		local diem = tonumber(d.diem) or 0
		if d.dat then
			moKetQua(string.format("✅ ĐẠT THỰC HÀNH · %d điểm", diem), Color3.fromRGB(120, 220, 140), { "Đang cấp bằng…" })
		else
			moKetQua(string.format("❌ TRƯỢT THỰC HÀNH · %d điểm", diem), Color3.fromRGB(255, 130, 120), {
				"Lý do: " .. tostring(d.lyDo or ""),
				"",
				string.format("Cần còn từ %d/100 điểm và đi hết 4 bài, không ra ngoài hình.", SH.DIEM_DAT),
				"Mẹo: chạy chậm, nhìn quả cầu vàng phía trước; đừng dừng hẳn trong bài (bị tính chống chân).",
				"Thi lại thực hành: " .. tien(SH.LE_PHI_LAI) .. " ở quầy.",
			}, "📝 Về bảng thi", moBang)
		end
	elseif loai == "CoBang" and typeof(d) == "table" then
		moKetQua("🎉 CHÚC MỪNG! BẠN ĐÃ CÓ BẰNG A1", MAU.vang, {
			string.format("+%d EXP%s", tonumber(d.exp) or 0, if d.lenCap then string.format(" · lên cấp shipper %d!", tonumber(d.cap) or 0) else ""),
			"🏅 Huy hiệu mới: \"Có bằng rồi!\"",
			"Giờ đã mua được xe số, xe ga cấp 2–4 ở cửa hàng xe (số 30 Trần Quang Khải) và Chợ xe cũ.",
			"Thẻ bằng nằm trong 📱 → Cài đặt.",
		})
	elseif loai == "Loi" and typeof(d) == "string" then
		nhac("⚠️ " .. d)
		if che == "Bang" then
			gui("Xem")
		end
	elseif loai == "Nhac" and typeof(d) == "string" then
		nhac(d)
	end
end

-- ===================== KHỞI TẠO =====================
function SatHach.KhoiTao(c: NgCanh)
	nc = c
	taoGiaoDien(c)
	RunService.Heartbeat:Connect(capNhat)
	-- máy tính: Q đóng bảng quầy / bảng kết quả (bài lý thuyết không đóng bằng Q để khỏi lỡ tay)
	UserInputService.InputBegan:Connect(function(input: InputObject, daXuLy: boolean)
		if daXuLy then
			return
		end
		if input.KeyCode == Enum.KeyCode.Q then
			if che == "Bang" then
				dong()
			elseif che == "KetQua" then
				dongKetQua()
			end
		end
	end)
	for _, ten in { "Tien", "DoiMu", "BangA1" } do
		nguoiChoi:GetAttributeChangedSignal(ten):Connect(function()
			if che == "Bang" then
				if ten == "DoiMu" then
					gui("Xem")
				else
					veBang()
				end
			end
		end)
	end
	task.spawn(function()
		local r = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SatHach", 120) :: RemoteEvent?
		if not r then
			return
		end
		remote = r
		r.OnClientEvent:Connect(function(loai: any, d: any)
			if typeof(loai) == "string" then
				nhanTin(loai, d)
			end
		end)
	end)
end

return SatHach
