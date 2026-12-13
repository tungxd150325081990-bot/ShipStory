--!strict
-- SuaXeService (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 4.7 (#132, chủ dự án chốt 07/12)
-- Hàng vá xe vỉa hè (3 chỗ: điểm 31 Phủ Doãn, 33 Hàng Cót, 34 Phùng Hưng), tiệm sửa xe (điểm 32, số 4 Trần Quang Khải),
-- vá xe lưu động. Độ bền / thủng xăm do XeService tính khi xe chạy (XeService._haoMon); ở đây chỉ dịch vụ vá / sửa.
--   • Vá xăm: hàng vỉa hè 20.000đ · tiệm 30.000đ · lưu động 40.000đ (không đủ tiền thì miễn phí, tối đa 1 lần / 5 phút).
--     Thợ vá 10 giây (xe đứng yên). Đang chạy đơn mà bị thủng → đơn được cộng 2 phút.
--   • Vá lưu động (#133, chủ dự án chốt 07/12): thợ xuất phát từ hàng vá / tiệm có đường đi ngắn nhất, chạy xe máy theo
--     đường phố thật (Shared/TimDuong) ~35 km/h → thời gian chờ theo quãng đường. Xe bị dắt / lết đi chỗ khác thì thợ đổi
--     đường. Tới nơi (xe đứng yên) mới lấy tiền rồi ngồi vá 10 giây, xong chạy về. Huỷ lúc thợ chưa tới: không mất tiền.
--     Mọi người đều thấy thợ: server chỉ phát tuyến + giờ xuất phát (Attribute Player "ThoLuuDong", JSON), mỗi máy tự vẽ
--     thợ chạy theo tuyến (Client/SuaXe) → server không phải dời mô hình từng khung hình.
--   • Sửa độ bền ở tiệm: mỗi 1% = 0,5% giá mua xe, sửa thẳng lên 100%, chờ 8 giây.
--   • Xe phải ở gần chỗ vá / tiệm (đang lái tới đỗ trước hàng, hoặc dựng xe gần đó rồi đi bộ lại).
-- Dựng cảnh lúc mở server (không sửa place): hàng vá dùng chung bộ dựng với sự cố 🔧 (GiaoThong.DungHangVa) — thợ ngồi vá,
-- máy bơm, chậu nước, 2 khách ngồi ghế nhựa chờ, đều cử động (Client/GiaoThong, Tag "NguoiDong"). Tiệm sửa xe = bộ đó
-- + mái tôn xanh + biển "SỬA XE · BẢO DƯỠNG" + kệ phụ tùng. Khối thô cũ của 4 điểm bị ẩn.
-- Remote: Remotes/SuaXe. Client → server: ("Va", diem) · ("SuaBen") · ("GoiLuuDong") · ("HuyLuuDong").
--   Server → client: BatDau / Xong / Loi / LuuDong / LuuDongHuy.
-- Attribute: Remote "DiemSuaXe" (JSON [{diem, loai, x, y, z}]) · Player "SuaXeDen" (giờ server xong vá / sửa, xe đứng yên),
--   "ThoLuuDong" (JSON {pha "di"|"sua"|"ve", t0 giờ server xuất phát, v studs/giây, p [x,y,z,…] tuyến, xe [x,y,z]}).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerModules = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi")) :: any
local EconomyService = require(ServerModules:WaitForChild("EconomyService")) :: any
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard")) :: any
local XeService = require(ServerModules:WaitForChild("XeService")) :: any
local OrderService = require(ServerModules:WaitForChild("OrderService")) :: any
local GiaoThong = require(ServerModules:WaitForChild("GiaoThong")) :: any
local SX = require(Shared:WaitForChild("SuaXeChung") :: ModuleScript) :: any
local DiemKhu1 = require(Shared:WaitForChild("DiemKhu1") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local TimDuong = require(Shared:WaitForChild("TimDuong") :: ModuleScript) :: any

local SuaXeService = {}

type Cho = { diem: number, loai: string, viTri: Vector3 } -- loai "va" (hàng vỉa hè) | "tiem"
local dsCho: { Cho } = {}
local remote: RemoteEvent
local dangSua: { [Player]: boolean } = {}
-- thợ vá lưu động đang chạy tới / đang vá / đang về của mỗi người chơi (#133)
type Tho = {
	pha: string, -- "di" | "sua" | "ve"
	diem: { Vector3 }, -- tuyến (polyline có độ cao mặt đường)
	tl: { number }, -- quãng đường cộng dồn tới từng điểm (studs)
	t0: number, -- giờ server bắt đầu chạy tuyến này
	v: number, -- studs / giây
	xe: Vector3, -- chỗ xe người chơi lúc tính tuyến
	nha: Vector3, -- chỗ hàng vá / tiệm thợ xuất phát (để chạy về)
	batDau: number,
	lanDoi: number,
}
local tho: { [Player]: Tho } = {}
local V_THO = DonVi.KmhSangStudsGiay(SX.KMH_THO)
local lanMienPhi: { [Player]: number } = {}

local function gui(player: Player, loai: string, d: { [string]: any }?)
	if player.Parent == Players then
		remote:FireClient(player, loai, d or {})
	end
end
local function loi(player: Player, chu: string)
	gui(player, "Loi", { chu = chu })
end
local function tien(x: number): string
	return DonVi.DinhDangTien(x)
end
local function kcNgang(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- ===================== DỰNG CẢNH =====================
local thamSo = RaycastParams.new()
thamSo.FilterType = Enum.RaycastFilterType.Include
local function matDat(x: number, z: number): (number, string)
	local kq = workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -100, 0), thamSo)
	if kq then
		return kq.Position.Y, kq.Instance.Name
	end
	return 4, ""
end
local function khoi(m: Instance, ten: string, kt: Vector3, cf: CFrame, mau: Color3, vaCham: boolean?): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = kt
	p.CFrame = cf
	p.Color = mau
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = vaCham == true
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = m
	return p
end
local function chuMat(p: BasePart, mat: Enum.NormalId, chu: string, mauChu: Color3)
	local sg = Instance.new("SurfaceGui")
	sg.Face = mat
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 40
	sg.LightInfluence = 1
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = chu
	t.TextScaled = true
	t.Font = Enum.Font.GothamBlack
	t.TextColor3 = mauChu
	t.Parent = sg
	sg.Parent = p
end

-- khung ở mép bó vỉa trước điểm: +X hướng vào nhà, Z dọc phố (như sự cố 🔧 của GiaoThong) + bề rộng vỉa hè
local function khungDiem(i: number): (CFrame?, number)
	local d = DiemKhu1.diem[i]
	if not d then
		return nil, 0
	end
	local p = Vector2.new(d[6], d[7])
	local h = Vector2.new(d[8], d[9])
	if h.Magnitude < 0.01 then
		return nil, 0
	end
	h = h.Unit
	local c = 6 -- từ mặt nhà ra tới mép bó vỉa (= bề rộng vỉa hè)
	for k = 0.5, 16, 0.5 do
		local q = p + h * k
		local _, ten = matDat(q.X, q.Y)
		if ten ~= "" and not string.find(ten, "ViaHe", 1, true) and not string.find(ten, "NenLot", 1, true) then
			c = k
			break
		end
	end
	local q = p + h * c
	local y = matDat(q.X, q.Y)
	local doc = Vector3.new(-h.Y, 0, h.X) -- LookVector sao cho RightVector = −h (hướng vào nhà)
	local goc = Vector3.new(q.X, y, q.Y)
	return CFrame.lookAt(goc, goc + doc), c
end

local function dungTiem(m: Model, F0: CFrame, via: number)
	local sau = math.min(via, 9)
	-- mái tôn xanh vươn từ mặt nhà ra gần bó vỉa
	local mai = khoi(m, "MaiTon", Vector3.new(sau + 0.6, 0.15, 17), F0 * CFrame.new(sau / 2, 7.2, 0.4) * CFrame.Angles(0, 0, math.rad(-6)), Color3.fromRGB(45, 110, 170))
	mai.Material = Enum.Material.Metal
	for _, z in { -8, 8.8 } do
		khoi(m, "CotMai", Vector3.new(0.3, 7, 0.3), F0 * CFrame.new(0.6, 3.5, z), Color3.fromRGB(80, 85, 90))
	end
	-- biển hiệu trên mặt nhà, quay ra phố
	local bien = khoi(m, "BienTiem", Vector3.new(0.2, 2.2, 11), F0 * CFrame.new(sau - 0.15, 9.3, 0.4), Color3.fromRGB(250, 205, 40))
	chuMat(bien, Enum.NormalId.Left, "SỬA XE · BẢO DƯỠNG", Color3.fromRGB(150, 25, 25))
	-- kệ phụ tùng sát tường: 3 tầng, hộp + lốp mới
	local ke = F0 * CFrame.new(sau - 0.7, 0, -5.6)
	for k = 0, 2 do
		khoi(m, "KeTang", Vector3.new(1.0, 0.12, 3.2), ke * CFrame.new(0, 0.6 + k * 1.1, 0), Color3.fromRGB(120, 120, 125))
		for j = -1, 1 do
			khoi(m, "HopPhuTung", Vector3.new(0.7, 0.55, 0.8), ke * CFrame.new(0, 0.95 + k * 1.1, j * 1.0),
				({ Color3.fromRGB(200, 60, 40), Color3.fromRGB(40, 90, 170), Color3.fromRGB(230, 180, 40) })[j + 2])
		end
	end
	for _, z in { -1.4, 1.4 } do
		khoi(m, "CotKe", Vector3.new(0.12, 3.4, 0.12), ke * CFrame.new(0.4, 1.7, z), Color3.fromRGB(90, 90, 95))
	end
end

local function anKhoiCu(i: number)
	local khu = workspace:FindFirstChild("Khu1")
	local cn = khu and khu:FindFirstChild("DiemChucNang")
	local f = cn and cn:FindFirstChild("Diem" .. i, true)
	if not f then
		return
	end
	for _, c in f:GetDescendants() do
		if c:IsA("BasePart") then
			c.Transparency = 1
			c.CanCollide = false
			c.CanQuery = false
		elseif c:IsA("SurfaceGui") or c:IsA("BillboardGui") then
			c.Enabled = false
		end
	end
end

local function dungCanh()
	local khu = workspace:FindFirstChild("Khu1")
	local ds = {}
	if khu then
		for _, ten in { "Duong", "ViaHe", "BoVia", "NenLot" } do
			local f = khu:FindFirstChild(ten)
			if f then
				table.insert(ds, f)
			end
		end
	end
	thamSo.FilterDescendantsInstances = ds
	local cha = Instance.new("Folder")
	cha.Name = "SuaXe"
	local function mot(i: number, loai: string)
		local F0, via = khungDiem(i)
		if not F0 then
			warn("[SuaXe] không dựng được điểm " .. i)
			return
		end
		anKhoiCu(i)
		local m = GiaoThong.DungHangVa(F0, via) :: Model
		m.Name = (if loai == "tiem" then "TiemSuaXe" else "HangVaXe") .. i
		if loai == "tiem" then
			dungTiem(m, F0, via)
		end
		m:SetAttribute("Diem", i)
		m.Parent = cha
		-- chỗ dịch vụ: lòng đường ngay trước hàng, chỗ xe đang vá đỗ
		table.insert(dsCho, { diem = i, loai = loai, viTri = (F0 * CFrame.new(-1, 0, 0)).Position })
	end
	for _, i in SX.HANG_VA do
		mot(i, "va")
	end
	mot(SX.TIEM_SUA, "tiem")
	cha.Parent = khu or workspace
end

-- ===================== DỊCH VỤ =====================
-- chỗ dịch vụ gần xe + người nhất (xe phải ở gần; đang đi bộ thì người cũng phải ở gần)
local function choGan(player: Player): Cho?
	local vx = XeService.ViTriXe(player)
	local nv = player.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	if not (vx and h and h:IsA("BasePart")) then
		return nil
	end
	for _, c in dsCho do
		if kcNgang(vx, c.viTri) <= SX.KC_DICH_VU + 2 and kcNgang(h.Position, c.viTri) <= SX.KC_DICH_VU + 4 then
			return c
		end
	end
	return nil
end

-- xe đứng yên trong lúc thợ làm (client khóa ga theo Attribute SuaXeDen)
local function lamViec(player: Player, giay: number, xong: () -> ())
	dangSua[player] = true
	player:SetAttribute("SuaXeDen", workspace:GetServerTimeNow() + giay)
	task.delay(giay, function()
		dangSua[player] = nil
		if player.Parent ~= Players then
			return
		end
		player:SetAttribute("SuaXeDen", nil)
		xong()
	end)
end

local function vaTai(player: Player, diem: any)
	if dangSua[player] then
		return
	end
	local du, banGhi, ts = XeService.XeNgoaiDuong(player)
	if not (du and banGhi and ts) then
		return loi(player, "Lấy xe ra rồi chạy tới chỗ vá nhé")
	end
	if not banGhi.ThungXam then
		return loi(player, "Lốp xe vẫn ổn, chưa cần vá")
	end
	local c = choGan(player)
	if not c or (typeof(diem) == "number" and c.diem ~= diem) then
		return loi(player, "Đưa xe lại gần chỗ vá xe đã")
	end
	if XeService.TocDo(player) > 6 then
		return loi(player, "Dừng hẳn xe rồi thợ mới vá được")
	end
	local gia = if c.loai == "tiem" then SX.GIA_VA_TIEM else SX.GIA_VA_VIA_HE
	if not EconomyService.TruTien(player, gia, "VaXam") then
		return loi(player, string.format("Chưa đủ %s · gọi vá lưu động (không đủ tiền thì thợ vá miễn phí)", tien(gia)))
	end
	-- Sửa 11/12 (soát lại): ghi kết quả vá vào hồ sơ NGAY khi đã trừ tiền — trước đây thoát game trong 8–10 giây chờ
	-- là mất tiền mà lốp vẫn thủng. Thời gian chờ giờ chỉ là phần trình diễn (xe vẫn bị giữ đứng yên qua SuaXeDen).
	banGhi.ThungXam = false
	gui(player, "BatDau", { viec = "va", giay = SX.GIAY_VA, tien = gia })
	lamViec(player, SX.GIAY_VA, function()
		XeService._capNhatXang(player)
		gui(player, "Xong", { viec = "va", tien = gia })
	end)
end

local function suaBen(player: Player)
	if dangSua[player] then
		return
	end
	local du, banGhi, ts = XeService.XeNgoaiDuong(player)
	if not (du and banGhi and ts) then
		return loi(player, "Lấy xe ra rồi chạy tới tiệm nhé")
	end
	local c = choGan(player)
	if not c or c.loai ~= "tiem" then
		return loi(player, "Đưa xe tới tiệm sửa xe (số 4 Trần Quang Khải) nhé")
	end
	if not SX.CoHaoMon(ts.gia) then
		return loi(player, "Xe bố cho bền lắm, không cần sửa đâu!")
	end
	if (banGhi.DoBen or 100) >= 99.5 then
		return loi(player, "Xe còn ngon, chưa cần sửa")
	end
	if XeService.TocDo(player) > 6 then
		return loi(player, "Dừng hẳn xe rồi thợ mới sửa được")
	end
	local gia = SX.GiaSua(banGhi.GiaMua, banGhi.DoBen)
	if not EconomyService.TruTien(player, gia, "SuaXe") then
		return loi(player, string.format("Chưa đủ tiền · sửa lên 100%% cần %s", tien(gia)))
	end
	local tu = math.floor(banGhi.DoBen)
	-- Sửa 11/12 (soát lại): áp độ bền 100% và lưu hồ sơ NGAY khi đã trừ tiền (thoát giữa lúc chờ không mất tiền oan)
	banGhi.DoBen = 100
	DuLieuNguoiChoi.LuuNgay(player)
	gui(player, "BatDau", { viec = "sua", giay = SX.GIAY_SUA, tien = gia })
	lamViec(player, SX.GIAY_SUA, function()
		XeService._capNhatXang(player)
		gui(player, "Xong", { viec = "sua", tien = gia, tu = tu })
	end)
end

-- ===================== THỢ VÁ LƯU ĐỘNG (#133) =====================
-- tuyến thợ chạy từ `tu` tới xe: đường phố thật + chặng cuối vào đỗ cạnh xe (doCanhXe) — trả về điểm + quãng cộng dồn
-- tìm đường thợ đi; không ra (chỗ xe nằm trên đoạn một chiều cụt…) thì lấy tuyến chiều ngược lại rồi đảo
local function timTuyen(tu: Vector3, den: Vector3): any
	local a, b = Vector2.new(tu.X, tu.Z), Vector2.new(den.X, den.Z)
	local kq = TimDuong.Tim(a, b)
	if kq then
		return kq
	end
	local nguoc = TimDuong.Tim(b, a)
	if not nguoc then
		return nil
	end
	local ds = {}
	for k = #nguoc.diem, 1, -1 do
		table.insert(ds, nguoc.diem[k])
	end
	table.insert(ds, 1, { p = a, ten = "" })
	return { diem = ds, dai = nguoc.dai }
end

local function dungTuyen(tu: Vector3, den: Vector3, doCanhXe: boolean): ({ Vector3 }?, { number }?)
	local kq = timTuyen(tu, den)
	if not kq then
		return nil, nil
	end
	local ds: { Vector3 } = {}
	local function them(q: Vector2)
		local cuoi = ds[#ds]
		if cuoi and Vector2.new(cuoi.X - q.X, cuoi.Z - q.Y).Magnitude < 2 then
			return -- bỏ điểm quá sát cho tuyến gọn (Attribute nhẹ)
		end
		table.insert(ds, Vector3.new(q.X, (matDat(q.X, q.Y)), q.Y))
	end
	for _, d in kq.diem do
		them(d.p)
	end
	if doCanhXe and #ds >= 1 then
		-- đỗ cách xe ~4 studs về phía lòng đường; xe nằm ngay trên đường thì đỗ sau xe 5 studs theo hướng tới
		local cuoi = ds[#ds]
		local ra = Vector2.new(cuoi.X - den.X, cuoi.Z - den.Z)
		local xe2 = Vector2.new(den.X, den.Z)
		if ra.Magnitude > 5 then
			them(xe2 + ra.Unit * 4)
		else
			local truoc = if #ds >= 2 then Vector2.new(cuoi.X - ds[#ds - 1].X, cuoi.Z - ds[#ds - 1].Z) else Vector2.new(0, 1)
			truoc = if truoc.Magnitude > 0.1 then truoc.Unit else Vector2.new(0, 1)
			local cho = xe2 - truoc * 5
			table.remove(ds)
			them(cho)
		end
	end
	if #ds < 2 then
		table.insert(ds, ds[1] or tu)
	end
	local tl = { 0 }
	for k = 2, #ds do
		tl[k] = tl[k - 1] + kcNgang(ds[k], ds[k - 1])
	end
	return ds, tl
end

-- vị trí thợ trên tuyến lúc `tg` (giờ server)
local function viTriTho(t: Tho, tg: number): Vector3
	local s = math.max(0, (tg - t.t0) * t.v)
	local ds, tl = t.diem, t.tl
	for k = 2, #ds do
		if s <= tl[k] then
			local L = tl[k] - tl[k - 1]
			return if L > 0 then ds[k - 1]:Lerp(ds[k], (s - tl[k - 1]) / L) else ds[k]
		end
	end
	return ds[#ds]
end

-- phát tuyến cho mọi máy (mỗi máy tự vẽ thợ chạy theo giờ server)
local function phatTho(player: Player, t: Tho)
	if player.Parent ~= Players then
		return
	end
	local p = table.create(#t.diem * 3)
	for _, v in t.diem do
		table.insert(p, math.floor(v.X * 10 + 0.5) / 10)
		table.insert(p, math.floor(v.Y * 10 + 0.5) / 10)
		table.insert(p, math.floor(v.Z * 10 + 0.5) / 10)
	end
	player:SetAttribute("ThoLuuDong", HttpService:JSONEncode({
		pha = t.pha, t0 = t.t0, v = t.v, p = p,
		xe = { math.floor(t.xe.X * 10) / 10, math.floor(t.xe.Y * 10) / 10, math.floor(t.xe.Z * 10) / 10 },
	}))
end

local function xoaTho(player: Player, t: Tho)
	if tho[player] == t then
		tho[player] = nil
		if player.Parent == Players then
			player:SetAttribute("ThoLuuDong", nil)
		end
	end
end

-- thợ chạy về hàng vá / tiệm rồi biến mất (không lấy tiền nếu chưa vá)
local function thoVe(player: Player, t: Tho)
	local bayGio = workspace:GetServerTimeNow()
	local tu = if t.pha == "sua" then t.diem[#t.diem] else viTriTho(t, bayGio)
	if kcNgang(tu, t.nha) < 20 then
		xoaTho(player, t)
		return
	end
	local ds, tl = dungTuyen(tu, t.nha, false)
	if not (ds and tl) then
		xoaTho(player, t)
		return
	end
	t.pha, t.diem, t.tl, t.t0 = "ve", ds, tl, bayGio
	phatTho(player, t)
	task.delay(math.min(tl[#tl] / t.v, 180) + 0.5, function()
		if tho[player] == t and t.pha == "ve" then
			xoaTho(player, t)
		end
	end)
end

-- thợ tới chỗ xe (xe đứng yên): lấy tiền rồi ngồi vá
local function thoToiNoi(player: Player, t: Tho, xe: Vector3)
	local _, bg = XeService.XeNgoaiDuong(player)
	if not (bg and bg.ThungXam) then
		return thoVe(player, t)
	end
	-- không đủ tiền thì vá miễn phí (tối đa 1 lần / 5 phút) — không bao giờ kẹt vì thủng + hết tiền
	local gia = SX.GIA_VA_LUU_DONG
	if not EconomyService.TruTien(player, gia, "VaLuuDong") then
		if os.clock() - (lanMienPhi[player] or -1e9) < SX.CHO_MIEN_PHI then
			loi(player, string.format("Thợ tới rồi nhưng chưa đủ %s · lết tới hàng vá gần nhất nhé", tien(gia)))
			return thoVe(player, t)
		end
		lanMienPhi[player] = os.clock()
		gia = 0
	end
	t.pha, t.xe = "sua", xe
	phatTho(player, t)
	-- Sửa 11/12 (soát lại): cùng lỗi với vá tại hàng — ghi kết quả ngay khi đã thu tiền
	bg.ThungXam = false
	gui(player, "BatDau", { viec = "va", giay = SX.GIAY_VA, tien = gia, luuDong = true })
	lamViec(player, SX.GIAY_VA, function()
		XeService._capNhatXang(player)
		gui(player, "Xong", { viec = "va", tien = gia, luuDong = true })
		if tho[player] == t then
			thoVe(player, t)
		end
	end)
end

-- theo dõi thợ đang tới: xe đi chỗ khác thì đổi đường; tới nơi mà xe đứng yên thì vá
local function theoDoiTho(player: Player, t: Tho)
	while tho[player] == t and t.pha == "di" and player.Parent == Players do
		task.wait(0.5)
		if tho[player] ~= t or t.pha ~= "di" or player.Parent ~= Players then
			return
		end
		local bayGio = workspace:GetServerTimeNow()
		local _, bg = XeService.XeNgoaiDuong(player)
		local xe = XeService.ViTriXe(player)
		if not (bg and bg.ThungXam and xe) then
			gui(player, "LuuDongHuy", { ly = if bg and not bg.ThungXam then "daVa" else "catXe" })
			return thoVe(player, t)
		end
		if bayGio - t.batDau > SX.THO_TOI_DA then
			gui(player, "LuuDongHuy", { ly = "lau" })
			return thoVe(player, t)
		end
		local L = t.tl[#t.tl]
		local s = (bayGio - t.t0) * t.v
		if kcNgang(xe, t.xe) > SX.THO_DOI_DUONG then
			if bayGio - t.lanDoi > 2 then
				local tu = viTriTho(t, bayGio)
				local ds, tl = dungTuyen(tu, xe, true)
				if ds and tl then
					t.diem, t.tl, t.t0, t.xe, t.lanDoi = ds, tl, bayGio, xe, bayGio
					phatTho(player, t)
				end
			end
		elseif s >= L and XeService.TocDo(player) <= 6 and not dangSua[player] then
			return thoToiNoi(player, t, xe)
		end
	end
end

local function goiLuuDong(player: Player)
	local cu = tho[player]
	if (cu and cu.pha ~= "ve") or dangSua[player] then
		return
	end
	local du, banGhi = XeService.XeNgoaiDuong(player)
	local xe = XeService.ViTriXe(player)
	if not (du and banGhi and xe) or not banGhi.ThungXam then
		return
	end
	-- thợ ở hàng vá / tiệm có đường đi ngắn nhất tới xe
	local totCho: Cho? = nil
	local totDai = math.huge
	for _, c in dsCho do
		local kq = timTuyen(c.viTri, xe)
		if kq and kq.dai < totDai then
			totCho, totDai = c, kq.dai
		end
	end
	if not totCho then
		return loi(player, "Chưa gọi được thợ, thử lại sau nhé")
	end
	local ds, tl = dungTuyen(totCho.viTri, xe, true)
	if not (ds and tl) then
		return loi(player, "Chưa gọi được thợ, thử lại sau nhé")
	end
	local bayGio = workspace:GetServerTimeNow()
	local t: Tho = { pha = "di", diem = ds, tl = tl, t0 = bayGio, v = V_THO, xe = xe, nha = totCho.viTri, batDau = bayGio, lanDoi = bayGio }
	tho[player] = t
	phatTho(player, t)
	gui(player, "LuuDong", { giay = math.ceil(tl[#tl] / V_THO), dai = tl[#tl], tiem = totCho.loai == "tiem" })
	task.spawn(theoDoiTho, player, t)
end

local function huyLuuDong(player: Player)
	local t = tho[player]
	if t and t.pha == "di" then
		gui(player, "LuuDongHuy", { ly = "huy" })
		thoVe(player, t)
	end
end

-- ===================== KHỞI ĐỘNG =====================
function SuaXeService.BatDau()
	local Remotes = ReplicatedStorage:WaitForChild("Remotes")
	local r = Remotes:FindFirstChild("SuaXe") :: RemoteEvent?
	if not r then
		local moi = Instance.new("RemoteEvent")
		moi.Name = "SuaXe"
		moi.Parent = Remotes
		r = moi
	end
	remote = r :: RemoteEvent
	dungCanh()
	local ds = {}
	for _, c in dsCho do
		table.insert(ds, { diem = c.diem, loai = c.loai, x = c.viTri.X, y = c.viTri.Y, z = c.viTri.Z })
	end
	remote:SetAttribute("DiemSuaXe", HttpService:JSONEncode(ds))
	RemoteGuard.KetNoi(remote, { ten = "SuaXe", soLan = 6, trongGiay = 4 }, function(player: Player, lenh: any, a: any)
		if lenh == "Va" then
			RemoteGuard.ChayCoKhoa(player, "SuaXe", function()
				vaTai(player, a)
			end)
		elseif lenh == "SuaBen" then
			RemoteGuard.ChayCoKhoa(player, "SuaXe", function()
				suaBen(player)
			end)
		elseif lenh == "GoiLuuDong" then
			RemoteGuard.ChayCoKhoa(player, "SuaXe", function()
				goiLuuDong(player)
			end)
		elseif lenh == "HuyLuuDong" then
			huyLuuDong(player)
		end
	end)
	-- bị thủng xăm lúc đang chạy đơn → đơn được cộng 2 phút
	XeService.KhiThungXam = function(player: Player)
		OrderService.CongBuThungXam(player, SX.BU_DON)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		dangSua[player] = nil
		tho[player] = nil
		lanMienPhi[player] = nil
	end)
	print(string.format("[SuaXe] %d chỗ vá / sửa xe", #dsCho))
end

return SuaXeService
