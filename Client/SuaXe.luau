--!strict
-- SuaXe (ModuleScript, StarterPlayerScripts/Client) — bước 4.7 (#132): độ bền xe, thủng xăm, vá / sửa xe — CHỈ HIỂN THỊ
-- Server (XeService + SuaXeService) quyết định hết; máy này chỉ vẽ và gửi ý định:
--   • Nhãn nhỏ sát mép trái đồng hồ tốc độ (#134): "🔧 78%" (xanh ≥ 70 · vàng ≥ 50 · đỏ < 50), thủng xăm thì "💥 Thủng xăm".
--   • Thủng xăm: báo to + dòng nhỏ dưới thanh ⚡ "💥 Thủng xăm · hàng vá gần nhất …"; dừng xe (hoặc đi bộ) thì có nút
--     "📞 Gọi vá xe lưu động · 40.000đ" (nút hành động chung, ưu tiên 40).
--   • Đưa xe tới hàng vá vỉa hè / tiệm sửa xe: nút "🔧 Vá xăm · giá" (ưu tiên 70); ở tiệm còn "🛠 Sửa xe lên 100% · giá"
--     (nút phụ [R] nếu cùng lúc cần vá). Thợ làm 8–10 giây, xe đứng yên (Client/LaiThuXe khóa ga theo Attribute SuaXeDen).
--   • Vá lưu động (#133): vẽ thợ của MỌI người chơi (khối thô: xe máy + hộp đồ nghề đỏ + người đội mũ bảo hiểm, không đồng
--     phục / logo) chạy theo tuyến server phát (Attribute Player "ThoLuuDong") theo giờ server → máy nào cũng thấy giống nhau.
--     Thợ của mình: dòng "🧰 Thợ đang tới · 650 m · ~0:45", nút "✖ Huỷ gọi thợ", chấm 🧰 trên bản đồ nhỏ (GD.thoBD).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SX = require(Shared:WaitForChild("SuaXeChung") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer
local SuaXe = {}

type NgCanh = { gui: ScreenGui, dongHo: GuiObject, dangLai: () -> boolean, GD: any? }
local nc: NgCanh? = nil
local R: RemoteEvent? = nil
local ui: { [string]: any } = {}
type Cho = { diem: number, loai: string, viTri: Vector3 }
local dsCho: { Cho } = {}
local viecDangLam = "va"

local function tien(x: number): string
	return DonVi.DinhDangTien(math.floor(x + 0.5))
end
local function kcNgang(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end
local function bo(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end
local function gui(lenh: string, a: any?)
	local r = R
	if r then
		r:FireServer(lenh, a)
	end
end
local function hrp(): BasePart?
	local nv = nguoiChoi.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	return if h and h:IsA("BasePart") then h else nil
end
-- vị trí xe của mình đang ở ngoài (đang lái: chỗ người · đang đỗ: XeDoCF)
local function viTriXe(): Vector3?
	local c = nc :: NgCanh
	if c.dangLai() then
		local h = hrp()
		return h and h.Position
	end
	local cf = nguoiChoi:GetAttribute("XeDoCF")
	return if typeof(cf) == "CFrame" then cf.Position else nil
end

-- ===================== GIAO DIỆN =====================
local amBao: Sound? = nil
local baoDen = 0
local function bao(chu: string, giay: number?, mau: Color3?, keu: boolean?)
	ui.bao.Text = chu
	ui.bao.BackgroundColor3 = mau or Color3.fromRGB(32, 36, 46)
	ui.bao.Visible = true
	baoDen = os.clock() + (giay or 4)
	if keu and amBao then
		SoundService:PlayLocalSound(amBao)
	end
end

local function taoGiaoDien(c: NgCanh)
	-- nhãn độ bền góc trên phải đồng hồ tốc độ
	-- #134: dời ra ngoài, sát mép TRÁI đồng hồ (trước nằm góc trên phải, đè lên "🔒 50" và biển giới hạn tốc độ)
	local n = Instance.new("TextLabel")
	n.Name = "NhanDoBen"
	n.AnchorPoint = Vector2.new(1, 0.5)
	n.Position = UDim2.new(0, -6, 0.5, 0)
	n.Size = UDim2.fromOffset(0, 24)
	n.AutomaticSize = Enum.AutomaticSize.X
	n.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
	n.BackgroundTransparency = 0.35
	n.Font = Enum.Font.GothamBold
	n.TextSize = 13
	n.TextColor3 = Color3.fromRGB(120, 220, 140)
	n.Visible = false
	n.ZIndex = 12
	n.Parent = c.dongHo
	bo(n, 12)
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	dem.Parent = n
	ui.nhan = n
	-- dòng báo giữa trên (thủng xăm, vá xong…)
	local b = Instance.new("TextLabel")
	b.Name = "BaoSuaXe"
	b.AnchorPoint = Vector2.new(0.5, 0)
	b.Position = UDim2.new(0.5, 0, 0, 206) -- Sửa 11/12 (soát lại): mỗi thông báo giữa trên có 1 hàng riêng, hiện cùng lúc không đè nhau: BaoChoXe 64 (cao ≤ 54) · TingVi 124 (40) · BaoThoiTiet 170 (30) · BaoSuaXe 206 (≤ 54)
	b.Size = UDim2.fromOffset(440, 0)
	b.AutomaticSize = Enum.AutomaticSize.Y
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.TextWrapped = true
	b.Visible = false
	b.ZIndex = 30
	b.Parent = c.gui
	bo(b, 12)
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	dem.Parent = b
	ui.bao = b
	local a = Instance.new("Sound")
	a.Name = "BaoSuaXe"
	a.SoundId = "rbxasset://sounds/electronicpingshort.wav" -- âm có sẵn trong bộ cài Roblox
	a.Volume = 0.45
	a.Parent = script
	amBao = a
end

-- ===================== THỢ VÁ LƯU ĐỘNG (#133): vẽ thợ của mọi người chơi =====================
type ThoVe = {
	m: Model, phan: { BasePart }, lech: { CFrame }, laNguoi: { boolean }, tay: number, -- thứ tự phần "tay" (cử động lúc vá)
	pha: string, t0: number, v: number, p: { Vector3 }, tl: { number }, xe: Vector3, hien: boolean,
}
local dsTho: { [Player]: ThoVe } = {}
local thuMucTho: Folder? = nil
local MAU_AO = Color3.fromRGB(96, 120, 140)
local KHOI_THO: { { any } } = {
	-- { kích thước, vị trí, màu, là người?, hình } — xe: gốc ở mặt đất dưới tâm xe, mũi xe hướng −Z; người: gốc ở bàn chân
	{ Vector3.new(0.9, 1.0, 3.4), CFrame.new(0, 1.5, 0), Color3.fromRGB(40, 110, 80), false }, -- thân xe
	{ Vector3.new(0.35, 1.6, 1.6), CFrame.new(0, 0.8, -1.5), Color3.fromRGB(30, 30, 32), false, Enum.PartType.Cylinder }, -- bánh trước
	{ Vector3.new(0.35, 1.6, 1.6), CFrame.new(0, 0.8, 1.5), Color3.fromRGB(30, 30, 32), false, Enum.PartType.Cylinder }, -- bánh sau
	{ Vector3.new(0.8, 0.3, 1.4), CFrame.new(0, 2.1, 0.4), Color3.fromRGB(35, 35, 38), false }, -- yên
	{ Vector3.new(0.25, 1.3, 0.25), CFrame.new(0, 2.3, -1.5), Color3.fromRGB(120, 120, 125), false }, -- cổ lái
	{ Vector3.new(2.0, 0.2, 0.2), CFrame.new(0, 2.95, -1.5), Color3.fromRGB(120, 120, 125), false }, -- ghi đông
	{ Vector3.new(1.4, 1.0, 1.3), CFrame.new(0, 2.75, 1.8), Color3.fromRGB(200, 50, 40), false }, -- hộp đồ nghề đỏ
	{ Vector3.new(1.3, 1.6, 0.7), CFrame.new(0, 0.8, 0), Color3.fromRGB(45, 55, 80), true }, -- chân
	{ Vector3.new(1.6, 2.0, 0.9), CFrame.new(0, 2.6, 0), MAU_AO, true }, -- thân người
	{ Vector3.new(1.0, 1.0, 1.0), CFrame.new(0, 4.1, 0), Color3.fromRGB(234, 196, 160), true }, -- đầu
	{ Vector3.new(1.15, 0.5, 1.15), CFrame.new(0, 4.75, 0), Color3.fromRGB(240, 200, 40), true }, -- mũ bảo hiểm
	{ Vector3.new(0.45, 1.5, 0.45), CFrame.new(0.95, 2.6, -0.3), MAU_AO, true }, -- tay (cử động lúc vá)
}
local TAY_THO = #KHOI_THO

local function taoTho(): ThoVe
	local m = Instance.new("Model")
	m.Name = "ThoVaLuuDong"
	local phan, lech, laNguoi = {}, {}, {}
	for _, k in KHOI_THO do
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Material = Enum.Material.SmoothPlastic
		p.Size = k[1]
		p.Color = k[3]
		if k[5] then
			p.Shape = k[5]
		end
		p.Parent = m
		table.insert(phan, p)
		table.insert(lech, k[2])
		table.insert(laNguoi, k[4])
	end
	-- tên nổi trên đầu cho người khác biết đây là thợ vá xe
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(120, 22)
	bb.StudsOffset = Vector3.new(0, 1.4, 0)
	bb.MaxDistance = 120
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = 14
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.4
	t.Text = "🧰 Thợ vá xe"
	t.Parent = bb
	bb.Adornee = phan[#phan - 1] -- mũ
	bb.Parent = m
	return {
		m = m, phan = phan, lech = lech, laNguoi = laNguoi, tay = TAY_THO,
		pha = "di", t0 = 0, v = 1, p = {}, tl = { 0 }, xe = Vector3.zero, hien = false,
	}
end

-- (vị trí, hướng) trên tuyến ở quãng s
local function diemTren(t: ThoVe, s: number): (Vector3, Vector3)
	local p, tl = t.p, t.tl
	for k = 2, #p do
		if s <= tl[k] or k == #p then
			local L = tl[k] - tl[k - 1]
			local h = Vector3.new(p[k].X - p[k - 1].X, 0, p[k].Z - p[k - 1].Z)
			h = if h.Magnitude > 0.01 then h.Unit else Vector3.new(0, 0, -1)
			local a = if L > 0 then math.clamp((s - tl[k - 1]) / L, 0, 1) else 1
			return p[k - 1]:Lerp(p[k], a), h
		end
	end
	return p[1] or Vector3.zero, Vector3.new(0, 0, -1)
end

-- vị trí thợ lúc này (để hiện chữ + chấm bản đồ) và quãng còn lại
local function thoLucNay(t: ThoVe): (Vector3, number)
	local L = t.tl[#t.tl]
	local s = math.clamp((workspace:GetServerTimeNow() - t.t0) * t.v, 0, L)
	local vt = diemTren(t, s)
	return vt, L - s
end

local function napTho(pl: Player)
	local j = pl:GetAttribute("ThoLuuDong")
	local t = dsTho[pl]
	if typeof(j) ~= "string" then
		if t then
			t.m:Destroy()
			dsTho[pl] = nil
		end
		return
	end
	local ok, d = pcall(HttpService.JSONDecode, HttpService, j)
	if not ok or typeof(d) ~= "table" or typeof(d.p) ~= "table" then
		return
	end
	if not t then
		t = taoTho()
		dsTho[pl] = t
	end
	local th = t :: ThoVe
	local p: { Vector3 } = {}
	for k = 1, #d.p - 2, 3 do
		table.insert(p, Vector3.new(tonumber(d.p[k]) or 0, tonumber(d.p[k + 1]) or 0, tonumber(d.p[k + 2]) or 0))
	end
	if #p == 0 then
		return
	end
	local tl = { 0 }
	for k = 2, #p do
		tl[k] = tl[k - 1] + Vector3.new(p[k].X - p[k - 1].X, 0, p[k].Z - p[k - 1].Z).Magnitude
	end
	th.p, th.tl = p, tl
	th.pha = tostring(d.pha or "di")
	th.t0 = tonumber(d.t0) or 0
	th.v = math.max(1, tonumber(d.v) or 1)
	local xe = d.xe
	th.xe = if typeof(xe) == "table" then Vector3.new(tonumber(xe[1]) or 0, tonumber(xe[2]) or 0, tonumber(xe[3]) or 0) else p[#p]
end

local dsPhanTho: { BasePart } = {}
local dsCFTho: { CFrame } = {}
local function veTho()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local camP = cam.CFrame.Position
	local bayGio = workspace:GetServerTimeNow()
	table.clear(dsPhanTho)
	table.clear(dsCFTho)
	for _, t in dsTho do
		local L = t.tl[#t.tl]
		local s = math.clamp((bayGio - t.t0) * t.v, 0, L)
		local vt, h = diemTren(t, s)
		-- xa camera thì cất mô hình cho nhẹ máy
		local gan = Vector3.new(vt.X - camP.X, 0, vt.Z - camP.Z).Magnitude < 450
		if gan ~= t.hien then
			t.hien = gan
			t.m.Parent = if gan then thuMucTho else nil
		end
		if not gan or (t.pha == "ve" and s >= L) then
			continue
		end
		local cfXe: CFrame
		local cfNguoi: CFrame
		local laVa = t.pha == "sua"
		if t.pha == "sua" or s >= L then
			-- đỗ ở cuối tuyến (cạnh xe khách), mũi xe theo hướng vừa chạy tới
			cfXe = CFrame.lookAt(vt, vt + h)
			if laVa then
				-- ngồi xổm cạnh xe khách, cúi người vào bánh xe
				local ra = Vector3.new(vt.X - t.xe.X, 0, vt.Z - t.xe.Z)
				ra = if ra.Magnitude > 0.1 then ra.Unit else Vector3.xAxis
				local cho = Vector3.new(t.xe.X, vt.Y, t.xe.Z) + ra * 1.9
				cfNguoi = CFrame.lookAt(cho, Vector3.new(t.xe.X, vt.Y, t.xe.Z)) * CFrame.new(0, -0.9, 0) * CFrame.Angles(-0.4, 0, 0)
			else
				cfNguoi = cfXe * CFrame.new(1.8, 0, 0) -- đứng cạnh xe chờ khách dừng hẳn
			end
		else
			-- đang chạy: đi lệch về bên phải tim đường (thu hẹp ở 2 đầu tuyến)
			local phai = Vector3.new(-h.Z, 0, h.X)
			local lech = 2.4 * math.clamp(math.min(s, L - s) / 10, 0, 1)
			local p = vt + phai * lech
			cfXe = CFrame.lookAt(p, p + h)
			cfNguoi = cfXe * CFrame.new(0, 1.1, 0.35) -- ngồi trên yên
		end
		for k, ph in t.phan do
			table.insert(dsPhanTho, ph)
			if k == t.tay and laVa then
				-- tay vá: đưa lên đưa xuống
				local goc = -0.9 + math.sin(bayGio * 7) * 0.45
				table.insert(dsCFTho, cfNguoi * CFrame.new(0.95, 3.3, -0.3) * CFrame.Angles(goc, 0, 0) * CFrame.new(0, -0.75, 0))
			elseif t.laNguoi[k] then
				table.insert(dsCFTho, cfNguoi * t.lech[k])
			else
				table.insert(dsCFTho, cfXe * t.lech[k])
			end
		end
	end
	if #dsPhanTho > 0 then
		workspace:BulkMoveTo(dsPhanTho, dsCFTho, Enum.BulkMoveMode.FireCFrameChanged)
	end
	-- chấm 🧰 trên bản đồ nhỏ: thợ của mình đang tới
	local c = nc
	local GD = c and c.GD
	if GD then
		local cua = dsTho[nguoiChoi]
		if cua and cua.pha == "di" then
			local vt = thoLucNay(cua)
			GD.thoBD = Vector2.new(vt.X, vt.Z)
		else
			GD.thoBD = nil
		end
	end
end

local function theoDoiNguoiChoi(pl: Player)
	pl:GetAttributeChangedSignal("ThoLuuDong"):Connect(function()
		napTho(pl)
	end)
	napTho(pl)
end

-- ===================== MỖI 0,2 GIÂY =====================
local tich = 0
local viTruoc: Vector3? = nil
local tocDo = 0 -- studs/giây ước tính (đang lái)
local function capNhat(dt: number)
	if ui.bao.Visible and os.clock() > baoDen then
		ui.bao.Visible = false
	end
	tich += dt
	if tich < 0.2 then
		return
	end
	local buoc = tich
	tich = 0
	local c = nc :: NgCanh
	local dangLai = c.dangLai()
	local thung = nguoiChoi:GetAttribute("ThungXam") == true
	local ben = nguoiChoi:GetAttribute("DoBen")
	local coHao = (tonumber(nguoiChoi:GetAttribute("GiaSuaXe")) or 0) > 0 -- xe có hao mòn và đang dưới 100% (server tính)
	-- nhãn trên đồng hồ
	if dangLai and thung then
		ui.nhan.Text, ui.nhan.TextColor3, ui.nhan.Visible = "💥 Thủng xăm", Color3.fromRGB(255, 110, 100), true
	elseif dangLai and coHao and typeof(ben) == "number" and ben < 99.5 then
		ui.nhan.Text = string.format("🔧 %d%%", math.floor(ben))
		ui.nhan.TextColor3 = if ben >= 70 then Color3.fromRGB(120, 220, 140) elseif ben >= SX.BEN_THAP then Color3.fromRGB(255, 214, 100) else Color3.fromRGB(255, 110, 100)
		ui.nhan.Visible = true
	else
		ui.nhan.Visible = false
	end

	local vx = viTriXe()
	local h = hrp()
	if vx and dangLai then
		tocDo = if viTruoc then (vx - viTruoc).Magnitude / buoc else 0
		viTruoc = vx
	else
		tocDo, viTruoc = 0, nil
	end
	local bayGio = workspace:GetServerTimeNow()
	local suaDen = nguoiChoi:GetAttribute("SuaXeDen")
	if typeof(suaDen) == "number" and suaDen > bayGio then
		HanhDong.TrangThai("SuaXe", string.format("%s · còn %d giây", if viecDangLam == "sua" then "🛠 Thợ đang sửa xe" else "🔧 Thợ đang vá xăm", math.ceil(suaDen - bayGio)))
		return
	end
	local thoCua = dsTho[nguoiChoi]
	if thoCua and thoCua.pha == "di" then
		local _, con = thoLucNay(thoCua)
		if con > 1 then
			HanhDong.TrangThai("SuaXe", string.format("🧰 Thợ đang tới · %s · ~%s", DonVi.DinhDangKhoangCach(con), DonVi.DinhDangThoiGian(math.ceil(con / thoCua.v))))
		else
			HanhDong.TrangThai("SuaXe", "🧰 Thợ tới rồi · dừng hẳn xe để thợ vá")
		end
		HanhDong.Dat("SuaXeHuyTho", "✖ Huỷ gọi thợ", Color3.fromRGB(90, 90, 100), true, function()
			gui("HuyLuuDong")
		end, 39, 0)
		return
	end
	if not (vx and h) then
		return
	end
	-- chỗ vá / tiệm gần xe (đang đi bộ thì người cũng phải ở gần)
	local gan: Cho? = nil
	local xaNhat, kcVa = math.huge, math.huge
	for _, cho in dsCho do
		local kx = kcNgang(vx, cho.viTri)
		if kx < kcVa then
			kcVa = kx
		end
		if kx <= SX.KC_DICH_VU and (dangLai or kcNgang(h.Position, cho.viTri) <= SX.KC_DICH_VU + 2) and kx < xaNhat then
			gan, xaNhat = cho, kx
		end
	end
	local dungYen = not dangLai or tocDo < 1.5
	if gan then
		if thung then
			local gia = if gan.loai == "tiem" then SX.GIA_VA_TIEM else SX.GIA_VA_VIA_HE
			if dungYen then
				local diem = gan.diem
				HanhDong.Dat("SuaXeVa", string.format("🔧 Vá xăm · %s", tien(gia)), Color3.fromRGB(200, 110, 40), true, function()
					gui("Va", diem)
				end, 70, xaNhat)
			else
				HanhDong.TrangThai("SuaXe", "🔧 Dừng xe trước hàng để thợ vá")
			end
		end
		if gan.loai == "tiem" and coHao and typeof(ben) == "number" and ben < 99.5 then
			local gia = tonumber(nguoiChoi:GetAttribute("GiaSuaXe")) or 0 -- server tính theo giá mua thật của xe
			if dungYen then
				HanhDong.Dat("SuaXeBen", string.format("🛠 Sửa xe %d%% → 100%% · %s", math.floor(ben), tien(gia)), Color3.fromRGB(60, 110, 170), true, function()
					gui("SuaBen")
				end, 69, xaNhat)
			end
		elseif gan.loai == "tiem" and not thung then
			HanhDong.TrangThai("SuaXe", "🛠 Xe còn ngon, chưa cần sửa")
		end
		return
	end
	if thung then
		HanhDong.TrangThai("SuaXe", string.format("💥 Thủng xăm · hàng vá gần nhất %s", DonVi.DinhDangKhoangCach(kcVa)))
		if dungYen then
			local du = (nguoiChoi:GetAttribute("Tien") or 0) >= SX.GIA_VA_LUU_DONG
			HanhDong.Dat("SuaXeLuuDong", "📞 Gọi vá xe lưu động · " .. (if du then tien(SX.GIA_VA_LUU_DONG) else "thiếu tiền thì miễn phí"),
				Color3.fromRGB(150, 70, 60), true, function()
					gui("GoiLuuDong")
				end, 40, 0)
		end
	end
end

-- ===================== KHỞI TẠO =====================
function SuaXe.KhoiTao(c: NgCanh)
	nc = c
	taoGiaoDien(c)
	RunService.Heartbeat:Connect(capNhat)
	-- thợ vá lưu động của mọi người chơi
	local f = Instance.new("Folder")
	f.Name = "ThoVaLuuDong"
	f.Parent = workspace
	thuMucTho = f
	for _, pl in Players:GetPlayers() do
		theoDoiNguoiChoi(pl)
	end
	Players.PlayerAdded:Connect(theoDoiNguoiChoi)
	Players.PlayerRemoving:Connect(function(pl: Player)
		local t = dsTho[pl]
		if t then
			t.m:Destroy()
			dsTho[pl] = nil
		end
	end)
	RunService.Heartbeat:Connect(function()
		if next(dsTho) then
			veTho()
		elseif nc and nc.GD and nc.GD.thoBD then
			nc.GD.thoBD = nil
		end
	end)
	-- thông báo từ XeService (thủng xăm lúc đang chạy, độ bền tụt dưới 50%)
	task.spawn(function()
		local rx = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("XeThongBao", 60) :: RemoteEvent?
		if rx then
			rx.OnClientEvent:Connect(function(loai: any, d: any)
				if loai == "ThungXam" then
					bao("💥 Thủng xăm rồi! Xe chỉ lết được 10 km/h\n🔧 Lết tới hàng vá gần nhất, hoặc dừng xe gọi vá lưu động", 6, Color3.fromRGB(140, 50, 40), true)
				elseif loai == "BenThap" and typeof(d) == "table" then
					bao(string.format("🔧 Xe xuống cấp rồi (bền %d%%) · dễ thủng xăm hơn, bán cũng mất giá\n🛠 Ghé tiệm sửa xe số 4 Trần Quang Khải nhé", tonumber(d.ben) or 0), 6, Color3.fromRGB(120, 90, 30), true)
				end
			end)
		end
	end)
	task.spawn(function()
		local r = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SuaXe", 120) :: RemoteEvent?
		if not r then
			return
		end
		R = r
		local function napDiem()
			local j = r:GetAttribute("DiemSuaXe")
			if typeof(j) ~= "string" then
				return
			end
			local ok, ds = pcall(HttpService.JSONDecode, HttpService, j)
			if ok and typeof(ds) == "table" then
				table.clear(dsCho)
				for _, x in ds do
					table.insert(dsCho, { diem = x.diem, loai = x.loai, viTri = Vector3.new(x.x, x.y, x.z) })
				end
			end
		end
		napDiem()
		r:GetAttributeChangedSignal("DiemSuaXe"):Connect(napDiem)
		r.OnClientEvent:Connect(function(loai: any, d: any)
			if typeof(d) ~= "table" then
				d = {}
			end
			if loai == "BatDau" then
				viecDangLam = tostring(d.viec or "va")
				bao(if d.viec == "sua" then "🛠 Thợ đang sửa xe… xe đứng yên một lát nhé" else "🔧 Thợ đang vá xăm… xe đứng yên một lát nhé", 3)
			elseif loai == "Xong" then
				if d.viec == "sua" then
					bao(string.format("✅ Sửa xong · bền %d%% → 100%% · −%s", tonumber(d.tu) or 0, tien(d.tien or 0)), 5, Color3.fromRGB(28, 90, 60), true)
				else
					bao("✅ Vá xong, lốp căng rồi" .. (if (d.tien or 0) > 0 then " · −" .. tien(d.tien) else " · thợ vá giúp miễn phí") ..
						(if d.luuDong then "\n🛵 Thợ vá lưu động: Đi cẩn thận nhé!" else ""), 5, Color3.fromRGB(28, 90, 60), true)
				end
			elseif loai == "LuuDong" then
				bao(string.format("📞 Đã gọi thợ vá lưu động · thợ %s cách %s · tới sau ~%s\n🧰 Cứ đứng đây chờ, thợ sẽ chạy tới tận nơi",
					if d.tiem then "ở tiệm sửa xe" else "ở hàng vá gần nhất", DonVi.DinhDangKhoangCach(tonumber(d.dai) or 0),
					DonVi.DinhDangThoiGian(tonumber(d.giay) or 0)), 5)
			elseif loai == "LuuDongHuy" then
				local ly = d.ly
				bao(if ly == "huy" then "✖ Đã huỷ gọi thợ · không mất tiền"
					elseif ly == "daVa" then "🧰 Xe vá rồi nên thợ quay về · không mất tiền"
					elseif ly == "catXe" then "🧰 Xe đã cất nên thợ quay về · không mất tiền"
					else "🧰 Thợ không tìm thấy xe, quay về rồi · không mất tiền", 4)
			elseif loai == "Loi" then
				bao("⚠️ " .. tostring(d.chu or ""), 3.5, Color3.fromRGB(110, 46, 40))
			end
		end)
	end)
end

return SuaXe
