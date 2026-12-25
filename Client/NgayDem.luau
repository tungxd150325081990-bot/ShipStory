--!strict
-- NgayDem (ModuleScript, StarterPlayerScripts/Client) — chỉ chạy trên máy người chơi — bước 4.1 (#124)
-- • Trời đổi theo giờ game (24 phút = 1 ngày, Shared/DongHoTheGioi): sáng hửng 05:00, trưa nắng, hoàng hôn cam
--   17:00–18:30, đêm xanh thẫm. Đêm "tối vừa": vẫn đọc rõ đường + biển số nhà; TRONG NGÕ tối hơn (chủ dự án chốt 04/12).
-- • Đèn đường (Tag "DenDuong", dựng bằng ServerModules/DungDenDuong): sáng 18:30–05:30, chỉ đèn trong ~150 m quanh camera.
-- • Mưa (server quyết định, Attribute workspace.ThoiTiet): trời xám dần 30 giây trước, hạt mưa quanh camera
--   (tắt khi ở dưới mái / trong nhà), tiếng mưa, mây. Số hạt theo cài đặt Hiệu ứng Thấp / Vừa / Cao.
-- • Dòng giờ dưới bản đồ nhỏ: "🌙 22:40" + hệ số tiền công nếu có (cao điểm / đêm khuya / mưa).
-- • 5.6 Phần 5b (#154, anh: "trong nhà hơi tối"): camera ở trong chợ Đồng Xuân (khối ẩn Workspace/ChoDongXuanVung/TrongCho)
--   thì sáng trong nhà lên (Ambient + phơi sáng), chuyển dần trong ~0,7 giây.
-- Mọi thứ chỉ để hiển thị: tiền công ×1,25 khi mưa do server tính.

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any
local AmThanhNhom = require(script.Parent:WaitForChild("AmThanhNhom") :: ModuleScript) :: any -- 5.7 (#155): tiếng mưa thuộc nhóm "Phố"

local nguoiChoi = Players.LocalPlayer
local NgayDem = {}

-- ===================== CẤU HÌNH =====================
local BAN_KINH_DEN = 535 -- studs ≈ 150 m: chỉ bật đèn đường trong khoảng này
local MAU_BONG_SANG = Color3.fromRGB(255, 214, 150)
local MAU_BONG_NGAY = Color3.fromRGB(210, 210, 200)
local VUNG_PHO, VUNG_NGO = 0.84, 0.9 -- độ trong suốt vũng sáng (ngõ mờ hơn → tối hơn)
local HAT_MUA = { Thap = 120, Vua = 220, Cao = 350 } -- hạt mờ làm "màn mưa" phía xa (giọt rõ là khối, xem capNhatGiot)
local TIENG_MUA = { "rbxassetid://95205472346857", "rbxassetid://5911952995", "rbxassetid://6657181480" } -- thử lần lượt
local AM_LUONG_MUA = 0.45
-- giọt mưa dạng khối mảnh rơi trước camera (không bị đồ họa thấp tự cắt như hạt), số giọt theo Hiệu ứng
-- Sửa 11/12 (soát lại): mức Thấp ít giọt hơn (70 → 50) cho máy yếu; khối giọt chỉ tạo dần tới đúng số cần (xem themGiot)
local GIOT_MUA = { Thap = 50, Vua = 130, Cao = 220 }
local NHIP_ANH_SANG = 0.125 -- Sửa 11/12 (soát lại): ghi Lighting / Atmosphere / mây 8 lần mỗi giây thay vì mỗi khung hình

-- Mốc ánh sáng theo giờ (nội suy giữa 2 mốc). dem = 1 là đêm hẳn (dùng cho "ngõ tối hơn").
type Moc = { h: number, sang: number, ngoai: Color3, trong: Color3, mauTren: Color3, phoiSang: number, khi: Color3, phai: Color3, mu: number, dem: number }
local function c(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local MOC: { Moc } = {
	{ h = 0, sang = 1.1, ngoai = c(104, 114, 150), trong = c(58, 64, 92), mauTren = c(0, 0, 0), phoiSang = -0.1, khi = c(80, 92, 130), phai = c(50, 58, 96), mu = 1.2, dem = 1 },
	{ h = 4.6, sang = 1.1, ngoai = c(104, 114, 150), trong = c(58, 64, 92), mauTren = c(0, 0, 0), phoiSang = -0.1, khi = c(80, 92, 130), phai = c(50, 58, 96), mu = 1.2, dem = 1 },
	{ h = 5.6, sang = 2.0, ngoai = c(150, 132, 140), trong = c(88, 78, 84), mauTren = c(255, 170, 120), phoiSang = 0, khi = c(230, 172, 150), phai = c(160, 122, 140), mu = 1.6, dem = 0.4 },
	{ h = 7.0, sang = 3.0, ngoai = c(128, 128, 128), trong = c(70, 70, 70), mauTren = c(0, 0, 0), phoiSang = 0, khi = c(199, 199, 199), phai = c(106, 112, 125), mu = 0, dem = 0 },
	{ h = 16.3, sang = 3.0, ngoai = c(128, 128, 128), trong = c(70, 70, 70), mauTren = c(0, 0, 0), phoiSang = 0, khi = c(199, 199, 199), phai = c(106, 112, 125), mu = 0, dem = 0 },
	{ h = 17.8, sang = 2.3, ngoai = c(165, 125, 105), trong = c(92, 72, 62), mauTren = c(255, 150, 80), phoiSang = 0, khi = c(235, 155, 105), phai = c(150, 100, 110), mu = 2.0, dem = 0.3 },
	{ h = 19.2, sang = 1.1, ngoai = c(104, 114, 150), trong = c(58, 64, 92), mauTren = c(0, 0, 0), phoiSang = -0.1, khi = c(80, 92, 130), phai = c(50, 58, 96), mu = 1.2, dem = 1 },
	{ h = 24, sang = 1.1, ngoai = c(104, 114, 150), trong = c(58, 64, 92), mauTren = c(0, 0, 0), phoiSang = -0.1, khi = c(80, 92, 130), phai = c(50, 58, 96), mu = 1.2, dem = 1 },
}
local MAU_MUA_NGOAI = c(112, 118, 126) -- trời mưa ban ngày: xám

type NgCanh = { gui: ScreenGui, phoGanNhat: (Vector3) -> (string, number?, number) }
local nc: NgCanh? = nil

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function mocLuc(gio: number): Moc
	for i = 1, #MOC - 1 do
		local a, b = MOC[i], MOC[i + 1]
		if gio >= a.h and gio <= b.h then
			local t = if b.h > a.h then (gio - a.h) / (b.h - a.h) else 0
			return {
				h = gio, sang = lerp(a.sang, b.sang, t), ngoai = a.ngoai:Lerp(b.ngoai, t), trong = a.trong:Lerp(b.trong, t),
				mauTren = a.mauTren:Lerp(b.mauTren, t), phoiSang = lerp(a.phoiSang, b.phoiSang, t), khi = a.khi:Lerp(b.khi, t),
				phai = a.phai:Lerp(b.phai, t), mu = lerp(a.mu, b.mu, t), dem = lerp(a.dem, b.dem, t),
			}
		end
	end
	return MOC[1]
end

-- ===================== TRẠNG THÁI =====================
local muaHienTai = 0 -- 0..1 (trời mưa đậm dần / nhạt dần)
local ngoHienTai = 0 -- 0..1 (đang trong ngõ)
local trongNgo = false
-- 5.6 Phần 5b: trong nhà lớn sáng đèn (chợ Đồng Xuân)
local TRONG_NHA_AMBIENT = Color3.fromRGB(138, 134, 126)
local TRONG_NHA_PHOI_SANG = 0.18
local trongNhaHienTai = 0 -- 0..1
local trongNhaSang = false
local duoiMai = false
local atm: Atmosphere? = nil
local may: Clouds? = nil
local khoiMua: Part? = nil
local hatMua: ParticleEmitter? = nil
local tiengMua: Sound? = nil
local ui: { [string]: any } = {}
type Giot = { p: Part, pos: Vector3, v: Vector3, day: number }
local giot: { Giot } = {}
local thuMucGiot: Folder? = nil
local giotAn = true -- đang giấu hết giọt (tạnh / dưới mái)

-- ===================== ĐÈN ĐƯỜNG =====================
local denDuong: { [Model]: boolean } = {} -- model → đang sáng?
local function datDen(m: Model, sang: boolean)
	if denDuong[m] == sang then
		return
	end
	denDuong[m] = sang
	local bong = m:FindFirstChild("Bong")
	local vung = m:FindFirstChild("VungSang")
	if bong and bong:IsA("BasePart") then
		bong.Material = if sang then Enum.Material.Neon else Enum.Material.SmoothPlastic
		bong.Color = if sang then MAU_BONG_SANG else MAU_BONG_NGAY
	end
	if vung and vung:IsA("BasePart") then
		vung.Transparency = if sang then (if m:GetAttribute("Ngo") then VUNG_NGO else VUNG_PHO) else 1
	end
end

local function capNhatDenDuong()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local p = cam.CFrame.Position
	local toi = DongHo.TroiToi()
	for m in denDuong do
		if m.Parent == nil then
			denDuong[m] = nil
		else
			local goc = m.PrimaryPart
			local gan = goc ~= nil and (goc.Position - p).Magnitude < ((m:GetAttribute("Xa") :: number?) or BAN_KINH_DEN) -- "Xa": đèn quanh hồ, di tích thấy từ xa hơn
			datDen(m, toi and gan)
		end
	end
end

local function themDen(m: Instance)
	if m:IsA("Model") then
		denDuong[m] = false
		-- model vừa được tải về (StreamingEnabled): đặt về trạng thái tắt rồi để vòng cập nhật bật nếu cần
		local bong = m:FindFirstChild("Bong")
		if bong and bong:IsA("BasePart") then
			bong.Material = Enum.Material.SmoothPlastic
			bong.Color = MAU_BONG_NGAY
		end
	end
end

-- ===================== MƯA =====================
local function hieuUng(): string
	local v = nguoiChoi:GetAttribute("CaiDat_HieuUng")
	if typeof(v) == "string" and HAT_MUA[v] then
		return v
	end
	-- Sửa 13/12 (🟠8 mới): "TuDong" → điện thoại "Thap", máy khác "Vua" (giống Client/GiaoThong)
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then "Thap" else "Vua"
end

local function taoMua()
	local p = Instance.new("Part")
	p.Name = "MuaQuanhCamera"
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.Transparency = 1
	p.Size = Vector3.new(34, 1, 26) -- hộp sinh mưa: 34 studs ngang × 26 studs sâu, đặt trước mặt camera
	p.CastShadow = false
	local e = Instance.new("ParticleEmitter")
	e.Name = "HatMua"
	e.Texture = "rbxasset://textures/particles/smoke_main.dds" -- ảnh có sẵn của Roblox, kéo dài thành vệt mưa
	e.Color = ColorSequence.new(Color3.fromRGB(205, 215, 235))
	e.LightEmission = 0.5
	e.LightInfluence = 0
	e.Transparency = NumberSequence.new(0.7)
	e.Size = NumberSequence.new(0.7)
	e.Squash = NumberSequence.new(3) -- cao + mảnh = vệt mưa
	e.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.Speed = NumberRange.new(70, 80)
	e.Lifetime = NumberRange.new(0.55, 0.65)
	e.SpreadAngle = Vector2.new(4, 4)
	e.Rate = 0
	e.Enabled = true
	e.Parent = p
	p.Parent = workspace
	khoiMua, hatMua = p, e
	-- tiếng mưa (2D, phát cho riêng mình)
	local s = Instance.new("Sound")
	s.Name = "TiengMua"
	s.Looped = true
	s.Volume = 0
	s.SoundId = TIENG_MUA[1]
	AmThanhNhom.Gan(s, "Pho")
	s.Parent = SoundService
	local loc = Instance.new("EqualizerSoundEffect") -- đứng dưới mái: tiếng mưa bị chắn, nghe trầm hơn
	loc.Name = "ChanMai"
	loc.HighGain, loc.MidGain, loc.LowGain = 0, 0, 0
	loc.Parent = s
	tiengMua = s
	task.spawn(function()
		for _, id in TIENG_MUA do
			s.SoundId = id
			local t0 = os.clock()
			while not s.IsLoaded and os.clock() - t0 < 6 do
				task.wait(0.2)
			end
			if s.IsLoaded and s.TimeLength > 1 then
				return
			end
		end
		warn("[NgayDem] Không tải được tiếng mưa")
	end)
end

-- Giọt mưa "giống thật" mà không thêm tài nguyên nào (chỉ dùng khối có sẵn):
--   • mỗi giọt dài / mờ / rơi nhanh khác nhau một chút, cả trận mưa có gió xiên nhẹ cùng 1 hướng;
--   • vệt giọt nghiêng theo chuyển động của camera (chạy xe nhanh thì mưa tạt xiên về phía mình, như ngoài đời);
--   • giọt rơi tới đâu dừng ở đó: chạm đường, mái che, mái hiên… thì bắn tóe 1 vòng nước nhỏ (1 tia dò / giọt lúc sinh ra);
--   • đứng dưới mái: tắt giọt, tiếng mưa nghe bị chắn (lọc bớt âm cao).
local thamSoGiot = RaycastParams.new()
thamSoGiot.FilterType = Enum.RaycastFilterType.Exclude
thamSoGiot.RespectCanCollide = false
thamSoGiot.IgnoreWater = false
local SO_TOE = 40 -- vòng nước bắn tóe dùng lại xoay vòng
type Toe = { p: Part, het: number }
local toe: { Toe } = {}
local thuTuToe = 0
local gioMua = Vector3.zero -- gió của trận mưa hiện tại (studs / giây, ngang)
local camCu: Vector3? = nil
local vCam = Vector3.zero

-- Sửa 11/12 (soát lại): không tạo sẵn 220 khối giọt nữa — chỉ tạo thêm khi trận mưa cần (Hiệu ứng Thấp chỉ có 50 khối)
local function themGiot()
	local f = thuMucGiot
	if not f then
		return
	end
	local p = Instance.new("Part")
	p.Name = "Giot"
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromRGB(212, 222, 236)
	p.Transparency = 0.4 + math.random() * 0.3 -- giọt đậm nhạt khác nhau
	p.Size = Vector3.new(0.045, 1.3 + math.random() * 1.4, 0.045) -- vệt dài 1,3–2,7 studs
	p.CFrame = CFrame.new(0, -500, 0)
	p.Parent = f
	table.insert(giot, { p = p, pos = Vector3.new(0, -1e9, 0), v = Vector3.zero, day = -1e9 })
end

local function taoGiot()
	local f = Instance.new("Folder")
	f.Name = "GiotMua"
	f.Parent = workspace
	thuMucGiot = f
	for _ = 1, SO_TOE do
		local p = Instance.new("Part")
		p.Name = "Toe"
		p.Shape = Enum.PartType.Cylinder
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(220, 228, 240)
		p.Transparency = 0.68
		p.Size = Vector3.new(0.03, 0.5, 0.5) -- vòng nước dẹt
		p.CFrame = CFrame.new(0, -500, 0)
		p.Parent = f
		table.insert(toe, { p = p, het = 0 })
	end
end

-- sinh 1 giọt trong khung nhìn trước camera (6–34 studs phía trước, lệch ngang ±18, cao hơn camera 6–24),
-- dò sẵn chỗ giọt sẽ rơi trúng (đường, mái, hiên…)
local function datGiotMoi(g: Giot, cam: CFrame, ngang: Vector3, ben: Vector3, cao: boolean)
	local x = cam.Position + ngang * (6 + math.random() * 28) + ben * (math.random() * 36 - 18)
	local y = cam.Position.Y + (if cao then 6 + math.random() * 18 else -8 + math.random() * 32)
	g.pos = Vector3.new(x.X, y, x.Z)
	g.v = gioMua + Vector3.new(0, -(58 + math.random() * 16), 0) -- 58–74 studs/giây (≈ 16–21 m/s, có vệt)
	local kq = workspace:Raycast(g.pos, Vector3.new(g.v.X, g.v.Y, g.v.Z).Unit * 70, thamSoGiot)
	g.day = if kq then kq.Position.Y else cam.Position.Y - 14
end

local function batToe(viTri: Vector3, bay: number)
	thuTuToe = thuTuToe % SO_TOE + 1
	local t = toe[thuTuToe]
	t.het = bay + 0.12
	t.p.CFrame = CFrame.new(viTri + Vector3.new(0, 0.04, 0)) * CFrame.Angles(0, 0, math.rad(90))
end

local boGiot: { Instance } = {} -- Sửa 11/12 (soát lại): bảng bỏ qua dùng lại cho tia dò giọt
local danhSachPhan: { BasePart } = {}
local danhSachCF: { CFrame } = {}
local function capNhatGiot(dt: number, cam: CFrame, soGiot: number)
	local bay = os.clock()
	-- vận tốc camera (làm mượt): để vệt mưa nghiêng theo chuyển động như ngoài đời
	local pc = cam.Position
	if camCu and dt > 0 then
		local vMoi = (pc - (camCu :: Vector3)) / dt
		if vMoi.Magnitude > 120 then
			vMoi = Vector3.zero -- dịch chuyển / camera nhảy: bỏ qua
		end
		vCam = vCam:Lerp(Vector3.new(vMoi.X, 0, vMoi.Z), math.min(1, dt * 6))
	end
	camCu = pc
	-- vòng tóe nước hết hạn → giấu đi
	for _, t in toe do
		if t.het > 0 and bay > t.het then
			t.het = 0
			t.p.CFrame = CFrame.new(0, -500, 0)
		end
	end
	if soGiot <= 0 then
		if not giotAn then
			for _, g in giot do
				g.pos = Vector3.new(0, -1e9, 0)
				g.p.CFrame = CFrame.new(0, -500, 0)
			end
			giotAn = true
		end
		return
	end
	local nhin = cam.LookVector
	local ngang = Vector3.new(nhin.X, 0, nhin.Z)
	ngang = if ngang.Magnitude > 0.05 then ngang.Unit else Vector3.new(0, 0, -1)
	local ben = Vector3.new(-ngang.Z, 0, ngang.X)
	-- Sửa 11/12 (soát lại): danh sách bỏ qua của tia dò giọt (thamSoGiot) giờ dựng lại 2 lần/giây trong vòng việc chậm, không dựng mỗi khung hình
	while #giot < soGiot and thuMucGiot do
		themGiot()
	end
	table.clear(danhSachPhan)
	table.clear(danhSachCF)
	local soToe = 0
	for i, g in giot do
		if i > soGiot then
			if g.pos.Y > -1e8 then
				g.pos = Vector3.new(0, -1e9, 0)
				table.insert(danhSachPhan, g.p)
				table.insert(danhSachCF, CFrame.new(0, -500, 0))
			end
		else
			local tuongDoi = Vector3.new(g.pos.X - pc.X, 0, g.pos.Z - pc.Z)
			if g.pos.Y < -1e8 or tuongDoi:Dot(ngang) < -2 or tuongDoi.Magnitude > 45 then
				datGiotMoi(g, cam, ngang, ben, not giotAn and g.pos.Y > -1e8)
			end
			g.pos += g.v * dt
			local nua = g.p.Size.Y / 2
			if g.pos.Y - nua <= g.day then
				-- chạm đất / mái: bắn tóe (giới hạn số vòng mỗi khung hình) rồi sinh giọt mới
				if soToe < 6 and (Vector3.new(g.pos.X, g.day, g.pos.Z) - pc).Magnitude < 30 then
					batToe(Vector3.new(g.pos.X, g.day, g.pos.Z), bay)
					soToe += 1
				end
				datGiotMoi(g, cam, ngang, ben, true)
			end
			-- vệt giọt nghiêng theo vận tốc giọt so với camera
			local tuong = g.v - vCam
			local doc = if tuong.Magnitude > 0.1 then tuong.Unit else Vector3.yAxis
			local ngangGiot = doc:Cross(ngang)
			if ngangGiot.Magnitude < 0.01 then
				ngangGiot = Vector3.xAxis
			end
			table.insert(danhSachPhan, g.p)
			table.insert(danhSachCF, CFrame.fromMatrix(g.pos, ngangGiot.Unit, doc))
		end
	end
	giotAn = false
	workspace:BulkMoveTo(danhSachPhan, danhSachCF, Enum.BulkMoveMode.FireCFrameChanged)
end

-- đang ở dưới mái / trong nhà? (tia thẳng lên từ camera, bỏ qua nhân vật và xe)
local thamSoMai = RaycastParams.new()
thamSoMai.FilterType = Enum.RaycastFilterType.Exclude
thamSoMai.RespectCanCollide = false
local function kiemTraMai(cam: Camera): boolean
	local bo: { Instance } = {}
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(bo, p.Character)
		end
	end
	if khoiMua then
		table.insert(bo, khoiMua)
	end
	if thuMucGiot then
		table.insert(bo, thuMucGiot)
	end
	local xeDo = workspace:FindFirstChild("XeDo")
	if xeDo then
		table.insert(bo, xeDo)
	end
	local khu = workspace:FindFirstChild("Khu1")
	local denDuongTM = khu and khu:FindFirstChild("DenDuong")
	if denDuongTM then
		table.insert(bo, denDuongTM)
	end
	thamSoMai.FilterDescendantsInstances = bo
	return workspace:Raycast(cam.CFrame.Position, Vector3.new(0, 60, 0), thamSoMai) ~= nil
end

-- ===================== DÒNG GIỜ + THÔNG BÁO =====================
local function soVN(x: number): string
	local s = string.format("%.2f", x):gsub("0+$", ""):gsub("%.$", "")
	return (s:gsub("%.", ","))
end

local function taoGiaoDien(gui: ScreenGui)
	local f = Instance.new("Frame")
	f.Name = "DongHoGame"
	f.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
	f.BackgroundTransparency = 0.35
	f.Position = UDim2.fromOffset(12, 10 + 128 + 14) -- dưới bản đồ nhỏ (128 px) + 2 nút ở góc bản đồ
	f.Size = UDim2.fromOffset(128, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.Parent = gui
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(0, 8)
	bo.Parent = f
	local lo = Instance.new("UIListLayout")
	lo.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lo.Parent = f
	local dem = Instance.new("UIPadding")
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 2), UDim.new(0, 3)
	dem.Parent = f
	local gio = Instance.new("TextLabel")
	gio.Name = "Gio"
	gio.BackgroundTransparency = 1
	gio.Size = UDim2.new(1, 0, 0, 18)
	gio.Font = Enum.Font.GothamBold
	gio.TextSize = 14
	gio.TextColor3 = Color3.new(1, 1, 1)
	gio.LayoutOrder = 1
	gio.Parent = f
	local hs = Instance.new("TextLabel")
	hs.Name = "HeSo"
	hs.BackgroundTransparency = 1
	hs.Size = UDim2.new(1, -8, 0, 0)
	hs.AutomaticSize = Enum.AutomaticSize.Y
	hs.TextWrapped = true
	hs.Font = Enum.Font.GothamMedium
	hs.TextSize = 11
	hs.TextColor3 = Color3.fromRGB(255, 205, 90)
	hs.LayoutOrder = 2
	hs.Parent = f
	ui.gio, ui.heSo = gio, hs
	-- thông báo thời tiết (giữa trên)
	local b = Instance.new("TextLabel")
	b.Name = "BaoThoiTiet"
	b.AnchorPoint = Vector2.new(0.5, 0)
	b.Position = UDim2.new(0.5, 0, 0, 170) -- Sửa 11/12 (soát lại): mỗi thông báo giữa trên có 1 hàng riêng, hiện cùng lúc không đè nhau: BaoChoXe 64 (cao ≤ 54) · TingVi 124 (40) · BaoThoiTiet 170 (30) · BaoSuaXe 206 (≤ 54)
	b.Size = UDim2.fromOffset(0, 30)
	b.AutomaticSize = Enum.AutomaticSize.X
	b.BackgroundColor3 = Color3.fromRGB(40, 70, 110)
	b.BackgroundTransparency = 0.1
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 15
	b.Visible = false
	b.ZIndex = 20
	b.Parent = gui
	local bo2 = Instance.new("UICorner")
	bo2.CornerRadius = UDim.new(0, 10)
	bo2.Parent = b
	local dem2 = Instance.new("UIPadding")
	dem2.PaddingLeft, dem2.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)
	dem2.Parent = b
	ui.bao = b
end

local baoDen = 0
local function bao(chu: string, giay: number)
	ui.bao.Text = chu
	ui.bao.Visible = true
	baoDen = os.clock() + giay
end

local function capNhatDongHo()
	local g = DongHo.Gio()
	local tt = DongHo.ThoiTiet()
	local icon = if tt == "Mua" then "🌧️" elseif DongHo.TroiToi(g) then "🌙" elseif g < 7 then "🌅" elseif g >= 16.5 then "🌇" else "☀️"
	ui.gio.Text = icon .. " " .. DongHo.DinhDang(g)
	local hs, ten = DongHo.HeSoThoiDiem(g, tt == "Mua")
	hs = math.min(hs, 1.4) -- trần cộng dồn giống server
	ui.heSo.Text = if hs > 1.001 then string.format("%s ×%s", ten, soVN(hs)) else ""
	ui.heSo.Visible = hs > 1.001
end

local ttCu = ""
local function khiDoiThoiTiet()
	local tt = DongHo.ThoiTiet()
	if tt == ttCu then
		return
	end
	if tt == "SapMua" or (tt == "Mua" and ttCu == "") then
		-- mỗi trận 1 hướng gió nhẹ (0–7 studs/giây), lấy theo mốc giờ trận mưa để mọi máy giống nhau
		local tu = workspace:GetAttribute("MuaTu")
		local hat = if typeof(tu) == "number" then math.floor(tu) else 0
		local goc = (hat % 360) * math.pi / 180
		local manh = (hat % 7)
		gioMua = Vector3.new(math.cos(goc) * manh, 0, math.sin(goc) * manh)
	end
	if tt == "SapMua" then
		bao("🌧️ Trời sắp mưa · đơn nhận lúc mưa tiền công ×1,25", 5)
	elseif tt == "Mua" then
		bao("🌧️ Trời mưa · tiền công ×1,25 · đường trơn, đi cẩn thận!", 5)
	elseif ttCu == "Mua" then
		bao("🌤️ Trời tạnh mưa", 3)
	end
	ttCu = tt
end

-- ===================== VÒNG CẬP NHẬT =====================
local demAnhSang = NHIP_ANH_SANG -- Sửa 11/12 (soát lại): đếm thời gian tới lần ghi ánh sáng kế tiếp (ghi ngay khung đầu)
local function moiKhung(dt: number)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local gio = DongHo.Gio()
	-- mưa: đậm dần trong 30 giây báo trước, nhạt dần khi tạnh
	local tt = DongHo.ThoiTiet()
	local dich = if tt == "Mua" then 1 elseif tt == "SapMua" then 0.55 else 0
	muaHienTai += math.clamp(dich - muaHienTai, -dt / 12, dt / 12)
	ngoHienTai += math.clamp((if trongNgo then 1 else 0) - ngoHienTai, -dt, dt)
	trongNhaHienTai += math.clamp((if trongNhaSang then 1 else 0) - trongNhaHienTai, -dt * 1.5, dt * 1.5)
	local r = muaHienTai

	-- Sửa 11/12 (soát lại): ánh sáng / khí quyển / mây đổi rất chậm → chỉ ghi 8 lần mỗi giây (mắt không thấy khác, đỡ tốn máy)
	demAnhSang += dt
	local ghiAnhSang = demAnhSang >= NHIP_ANH_SANG
	if ghiAnhSang then
		demAnhSang = 0
		local m = mocLuc(gio)
		local toiNgo = ngoHienTai * m.dem -- ngõ chỉ tối hơn khi trời tối
		Lighting.ClockTime = gio
		Lighting.Brightness = m.sang * (1 - 0.45 * r)
		local ngoai = m.ngoai:Lerp(MAU_MUA_NGOAI:Lerp(m.ngoai, m.dem), r * 0.7)
		Lighting.OutdoorAmbient = ngoai:Lerp(Color3.new(ngoai.R * 0.6, ngoai.G * 0.6, ngoai.B * 0.6), toiNgo)
		local tn = trongNhaHienTai
		Lighting.Ambient = m.trong:Lerp(Color3.new(m.trong.R * 0.65, m.trong.G * 0.65, m.trong.B * 0.65), toiNgo):Lerp(TRONG_NHA_AMBIENT, tn)
		Lighting.ColorShift_Top = m.mauTren:Lerp(Color3.new(0, 0, 0), r)
		local phoi = m.phoiSang - 0.15 * r - 0.35 * toiNgo
		Lighting.ExposureCompensation = phoi + (TRONG_NHA_PHOI_SANG - phoi) * tn
		local a = atm
		if a then
			a.Color = m.khi:Lerp(Color3.fromRGB(150, 155, 165), r * 0.6)
			a.Decay = m.phai:Lerp(Color3.fromRGB(100, 105, 115), r * 0.6)
			a.Haze = m.mu + 2.2 * r
			a.Density = 0.3 + 0.18 * r
		end
		if may then
			may.Cover = 0.45 + 0.45 * r
			may.Density = 0.35 + 0.5 * r
		end
	end -- hết khối ghi ánh sáng (Sửa 11/12)
	-- hạt mưa đi theo camera
	local kM, h = khoiMua, hatMua
	if kM and h then
		-- hộp sinh mưa nằm trước mặt camera (theo hướng nhìn ngang), cao hơn camera 18 studs
		local p = cam.CFrame.Position
		local nhin = cam.CFrame.LookVector
		local ngang = Vector3.new(nhin.X, 0, nhin.Z)
		ngang = if ngang.Magnitude > 0.05 then ngang.Unit else Vector3.new(0, 0, -1)
		local tam = p + ngang * 12 + Vector3.new(0, 18, 0)
		kM.CFrame = CFrame.lookAt(tam, tam + ngang)
		h.Rate = if duoiMai then 0 else HAT_MUA[hieuUng()] * math.max(0, (r - 0.5) * 2)
	end
	capNhatGiot(dt, cam.CFrame, if duoiMai then 0 else math.floor(GIOT_MUA[hieuUng()] * math.max(0, (r - 0.5) * 2)))
	local s = tiengMua
	if s then
		local am = AM_LUONG_MUA * math.max(0, (r - 0.4) / 0.6) * (if duoiMai then 0.6 else 1)
		s.Volume = am
		local loc = s:FindFirstChild("ChanMai") :: EqualizerSoundEffect?
		if loc then
			loc.HighGain = if duoiMai then -22 else 0
			loc.MidGain = if duoiMai then -6 else 0
		end
		if am > 0.01 and not s.IsPlaying then
			s:Play()
		elseif am <= 0.01 and s.IsPlaying then
			s:Stop()
		end
	end
	if ui.bao and ui.bao.Visible and os.clock() > baoDen then
		ui.bao.Visible = false
	end
end

local daKhoiTao = false
function NgayDem.KhoiTao(c: NgCanh)
	if daKhoiTao then
		return
	end
	daKhoiTao = true
	nc = c
	atm = Lighting:FindFirstChildOfClass("Atmosphere")
	local mayCo = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if not mayCo then
		mayCo = Instance.new("Clouds") -- chỉ trên máy mình
		mayCo.Cover = 0.45
		mayCo.Density = 0.35
		mayCo.Parent = workspace.Terrain
	end
	may = mayCo
	taoGiaoDien(c.gui)
	taoMua()
	taoGiot()
	-- đèn đường: theo Tag (StreamingEnabled tải / bỏ đèn theo vị trí)
	for _, m in CollectionService:GetTagged("DenDuong") do
		themDen(m)
	end
	CollectionService:GetInstanceAddedSignal("DenDuong"):Connect(themDen)
	CollectionService:GetInstanceRemovedSignal("DenDuong"):Connect(function(m)
		denDuong[m :: Model] = nil
	end)
	RunService.RenderStepped:Connect(moiKhung)
	workspace:GetAttributeChangedSignal("ThoiTiet"):Connect(khiDoiThoiTiet)
	-- việc chậm: 2 lần / giây (giờ trên màn hình, ngõ, mái che, đèn đường)
	task.spawn(function()
		while true do
			local cam = workspace.CurrentCamera
			if cam then
				duoiMai = kiemTraMai(cam)
			end
			-- Sửa 11/12 (soát lại): dựng lại danh sách bỏ qua cho tia dò giọt mưa ở đây (2 lần/giây), dùng lại 1 bảng
			table.clear(boGiot)
			if thuMucGiot then
				table.insert(boGiot, thuMucGiot)
			end
			if cam then
				table.insert(boGiot, cam)
			end
			for _, pl in Players:GetPlayers() do
				if pl.Character then
					table.insert(boGiot, pl.Character)
				end
			end
			thamSoGiot.FilterDescendantsInstances = boGiot
			local nv = nguoiChoi.Character
			local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
			if hrp and hrp:IsA("BasePart") and nc then
				local _, _, loai = nc.phoGanNhat(hrp.Position)
				trongNgo = loai == 4 or loai == 5
			end
			-- 5.6 Phần 5b: camera trong chợ Đồng Xuân (khối ẩn luôn tải, Persistent)
			local vung = workspace:FindFirstChild("ChoDongXuanVung")
			local khoi = vung and vung:FindFirstChild("TrongCho")
			if khoi and khoi:IsA("BasePart") and cam then
				local l = khoi.CFrame:PointToObjectSpace(cam.CFrame.Position)
				local nua = khoi.Size / 2
				trongNhaSang = math.abs(l.X) < nua.X and math.abs(l.Y) < nua.Y and math.abs(l.Z) < nua.Z
			else
				trongNhaSang = false
			end
			capNhatDongHo()
			capNhatDenDuong()
			task.wait(0.5)
		end
	end)
	khiDoiThoiTiet()
end

return NgayDem
