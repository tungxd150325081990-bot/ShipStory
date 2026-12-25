--!strict
-- AmThanhPho (LocalScript, StarterPlayerScripts/Client) — chỉ chạy trên máy người chơi — bước 5.7 (#155)
-- Âm thanh phố phường (chỉ để nghe, không ảnh hưởng luật chơi):
--   • Tiếng máy xe: xe số "bành bạch" có lên số, xe ga rít đều, xe điện rì nhẹ, xe đạp tạch tạch líp khi chạy.
--     Cao độ + âm lượng theo tốc độ. Chỉ 6 xe người chơi gần camera nhất (kể cả xe mình), nghe trong ~40 m.
--   • Không khí phố: tiếng phố làm nền theo giờ (cao điểm to hơn, đêm nhỏ, mưa nhỏ đi), chim hót 05–08h, dế đêm 19–05h,
--     trong chợ Đồng Xuân ồn tiếng người (06–22h).
--   • Tiếng rao (giọng máy): 11 chỗ trên vỉa hè (Shared/AmThanhChung.DIEM_RAO), rao lại sau 18–40 giây, 06–21h.
--   • Chuông app Ship Phố: "ting ting" khi nổ đơn, tiếng tiền về khi giao xong, chuông điện thoại khi khách gọi, "tút tút" khi bị bom.
--   • Còi xe người chơi (server tạo, #84) được cho vào nhóm âm lượng "Xe".
-- Số liệu ở Shared/AmThanhChung, mã file ở Shared/MaTaiNguyen.AM_THANH, nhóm âm lượng ở Client/AmThanhNhom.

local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AT = require(Shared:WaitForChild("AmThanhChung") :: ModuleScript) :: any
local MaTaiNguyen = require(Shared:WaitForChild("MaTaiNguyen") :: ModuleScript) :: any
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local Nhom = require(script.Parent:WaitForChild("AmThanhNhom") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer
local MA = MaTaiNguyen.AM_THANH or {}
local function id(so: any): string
	return if typeof(so) == "number" and so > 0 then "rbxassetid://" .. so else ""
end

-- mẫu xe → loại tiếng máy + tốc độ tối đa
local LOAI_XE: { [string]: { loai: string, max: number } } = {}
for _, ts in ThongSoXe.DS do
	local loai = if ts.dien then "XeDien" elseif ts.khung == "XeDap" then "XeDap" elseif ts.khung == "XeGa" then "XeGa" else "XeSo"
	LOAI_XE[ts.ma] = { loai = loai, max = math.max(10, ts.maxKmh or 40) }
end

local function viTriCamera(): Vector3
	local cam = workspace.CurrentCamera
	return if cam then cam.CFrame.Position else Vector3.zero
end

-- ===================== 🛵 TIẾNG MÁY XE =====================
type MayXe = { s: Sound, loai: string, max: number, cao: number, to: number }
local mayXe: { [Player]: MayXe } = {}
local MX = AT.MAY_XE

local function boMay(p: Player)
	local x = mayXe[p]
	if x then
		x.s:Destroy()
		mayXe[p] = nil
	end
end

local function taoMay(p: Player, hrp: BasePart): MayXe?
	local mau = p:GetAttribute("XeMau")
	local info = LOAI_XE[if typeof(mau) == "string" then mau else ""] or { loai = "XeSo", max = 40 }
	local vt = AT.XE_APP[info.loai]
	if not vt or id(MA.xeApp) == "" then
		return nil
	end
	local s = Instance.new("Sound")
	s.Name = "MayXe"
	s.SoundId = id(MA.xeApp)
	s.PlaybackRegionsEnabled = true
	s.PlaybackRegion = NumberRange.new(vt[1], vt[1] + vt[2])
	s.LoopRegion = NumberRange.new(vt[1], vt[1] + vt[2]) -- đoạn lặp có độ dài đúng số chu kỳ → lặp liền
	s.Looped = true
	s.Volume = 0
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 8
	s.RollOffMaxDistance = MX.NGHE_XA
	Nhom.Gan(s, "Xe")
	s.Parent = hrp
	s.TimePosition = vt[1] + math.random() * vt[2] * 0.9
	s:Play()
	local coi = hrp.Parent and hrp.Parent:FindFirstChild("Coi", true) -- còi do server gắn vào mô hình xe
	if coi and coi:IsA("Sound") then
		Nhom.Gan(coi, "Xe")
	end
	local x = { s = s, loai = info.loai, max = info.max, cao = 1, to = 0 }
	mayXe[p] = x
	return x
end

local chon: { [Player]: BasePart } = {}
local function chonXe()
	local goc = viTriCamera()
	local ds: { { p: Player, h: BasePart, d: number } } = {}
	for _, p in Players:GetPlayers() do
		local nv = p.Character
		local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
		if p:GetAttribute("DangLaiXe") == true and hrp and hrp:IsA("BasePart") then
			local d = (hrp.Position - goc).Magnitude
			if d <= MX.BAN_KINH then
				table.insert(ds, { p = p, h = hrp, d = if p == nguoiChoi then -1 else d })
			end
		end
	end
	table.sort(ds, function(a, b)
		return a.d < b.d
	end)
	table.clear(chon)
	for i = 1, math.min(#ds, MX.SO_XE_TOI_DA) do
		chon[ds[i].p] = ds[i].h
	end
	for p, x in mayXe do
		if chon[p] == nil or x.s.Parent ~= chon[p] then
			boMay(p)
		end
	end
end

local function capNhatMay()
	for p, hrp in chon do
		local x = mayXe[p] or taoMay(p, hrp)
		if x then
			local v = hrp.AssemblyLinearVelocity
			local kmh = Vector2.new(v.X, v.Z).Magnitude * 0.28 * 3.6
			local r = math.clamp(kmh / x.max, 0, 1)
			local c = MX[x.loai]
			local cao, to
			if x.loai == "XeSo" then
				local so = math.min(c.soSo - 1, math.floor(r * c.soSo))
				local trongSo = r * c.soSo - so
				cao = c.caoMin + (c.caoMax - c.caoMin) * trongSo + so * 0.05
				to = c.toMin + (c.toMax - c.toMin) * r
			elseif x.loai == "XeDap" then
				cao = c.caoMin + (c.caoMax - c.caoMin) * r
				to = if kmh < 2 then 0 else c.toMax * math.min(1, r * 3)
			else
				cao = c.caoMin + (c.caoMax - c.caoMin) * r
				to = c.toMin + (c.toMax - c.toMin) * r
			end
			x.cao += (cao - x.cao) * 0.35
			x.to += (to - x.to) * 0.35
			x.s.PlaybackSpeed = x.cao
			x.s.Volume = x.to
		end
	end
end

Players.PlayerRemoving:Connect(function(p)
	boMay(p)
	chon[p] = nil
end)

-- ===================== 🏙️ KHÔNG KHÍ PHỐ =====================
local KK = AT.KHONG_KHI
local function taoNen(ten: string, so: number): Sound
	local s = Instance.new("Sound")
	s.Name = "Nen_" .. ten
	s.SoundId = "rbxassetid://" .. so
	s.Looped = true
	s.Volume = 0
	Nhom.Gan(s, "Pho")
	s.Parent = SoundService
	return s
end
local nen = {
	pho = taoNen("Pho", AT.PSE.pho),
	cho = taoNen("Cho", AT.PSE.cho),
	chim = taoNen("Chim", AT.PSE.chim),
	de = taoNen("De", AT.PSE.de),
}
local TWEEN = TweenInfo.new(0.6, Enum.EasingStyle.Linear)

local function trongCho(pos: Vector3): boolean
	local vung = workspace:FindFirstChild("ChoDongXuanVung")
	local k = vung and vung:FindFirstChild("TrongCho")
	if not (k and k:IsA("BasePart")) then
		return false
	end
	local p = k.CFrame:PointToObjectSpace(pos)
	local h = k.Size / 2
	return math.abs(p.X) <= h.X and math.abs(p.Y) <= h.Y and math.abs(p.Z) <= h.Z
end

local function datNen(s: Sound, dich: number)
	if dich > 0 and not s.IsPlaying then
		s:Play()
	end
	TweenService:Create(s, TWEEN, { Volume = dich }):Play()
	if dich <= 0 and s.Volume < 0.01 and s.IsPlaying then
		s:Pause() -- im hẳn thì dừng, đỡ tốn máy
	end
end

local function capNhatNen()
	local g = DongHo.Gio()
	local mua = DongHo.DangMua()
	local _, tenGio = DongHo.HeSoThoiDiem(g, mua)
	local cho = trongCho(viTriCamera())
	local pho = if (g >= 23 or g < 5) then KK.phoDem elseif string.find(tenGio, "Cao điểm", 1, true) then KK.phoCaoDiem else KK.phoNgay
	if mua then
		pho *= KK.khiMua
	end
	if cho then
		pho *= KK.trongNha
	end
	datNen(nen.pho, pho)
	datNen(nen.cho, if cho and g >= 6 and g < 22 then KK.cho else 0)
	datNen(nen.chim, if not mua and g >= KK.chimTu and g < KK.chimDen then KK.chim * (if cho then KK.trongNha else 1) else 0)
	local dem = g >= KK.deTu or g < KK.deDen
	datNen(nen.de, if not mua and dem then KK.de * (if cho then KK.trongNha else 1) else 0)
end

-- ===================== 📢 TIẾNG RAO =====================
local RC = AT.RAO_CAU_HINH
local HangRong = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("HangRongChung") :: ModuleScript) :: any
type Loa = { a: Attachment, s: Sound, cau: { number }, lanSau: number }
local loaRao: { [number]: Loa } = {}

local function capNhatRao()
	if id(MA.rao) == "" then
		return
	end
	local goc = viTriCamera()
	local bay = os.clock()
	local g = DongHo.Gio()
	for i, d in AT.DIEM_RAO do -- hình người bán: Client/HangRong (cùng số thứ tự i)
		local vt = HangRong.ViTri(i, workspace:GetServerTimeNow()) + Vector3.new(0, 4, 0) -- 5.8 (#157): tiếng phát ra từ người bán
		local xa = (vt - goc).Magnitude
		local loa = loaRao[i]
		if xa <= RC.banKinh and not loa then
			local a = Instance.new("Attachment")
			a.Name = "Rao_" .. i
			a.WorldPosition = vt
			a.Parent = workspace.Terrain
			local s = Instance.new("Sound")
			s.SoundId = id(MA.rao)
			s.PlaybackRegionsEnabled = true
			s.Volume = RC.to
			s.PlaybackSpeed = RC.cao
			s.RollOffMode = Enum.RollOffMode.InverseTapered
			s.RollOffMinDistance = 12
			s.RollOffMaxDistance = RC.ngheXa
			Nhom.Gan(s, "Pho")
			s.Parent = a
			loa = { a = a, s = s, cau = AT.RAO[d[5]] or AT.RAO[1], lanSau = bay + 2 + math.random() * 10 }
			loaRao[i] = loa
		elseif loa and xa > RC.banKinh + 60 then
			loa.a:Destroy()
			loaRao[i] = nil
			loa = nil
		end
		if loa then
			loa.a.WorldPosition = vt -- đồng nát, chổi: vừa đi vừa rao
		end
		if loa and bay >= loa.lanSau then
			if g >= RC.tu and g < RC.den then
				loa.s.PlaybackRegion = NumberRange.new(loa.cau[1], loa.cau[1] + loa.cau[2])
				loa.s.TimePosition = loa.cau[1]
				loa.s:Play()
			end
			loa.lanSau = bay + loa.cau[2] + RC.cachMin + math.random() * (RC.cachMax - RC.cachMin)
		end
	end
end

-- ===================== 📱 CHUÔNG APP SHIP PHỐ =====================
local chuong = Instance.new("Sound")
chuong.Name = "ChuongApp"
chuong.SoundId = id(MA.xeApp)
chuong.PlaybackRegionsEnabled = true
chuong.Volume = 0.7
Nhom.Gan(chuong, "Giong")
chuong.Parent = SoundService
local function phatChuong(ten: string, lan: number)
	local vt = AT.XE_APP[ten]
	if not vt or chuong.SoundId == "" then
		return
	end
	task.spawn(function()
		for _ = 1, lan do
			chuong.PlaybackRegion = NumberRange.new(vt[1], vt[1] + vt[2])
			chuong.TimePosition = vt[1]
			chuong:Play()
			task.wait(vt[2] + 0.15)
		end
	end)
end
task.spawn(function()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local tb = remotes:WaitForChild("DonThongBao") :: RemoteEvent
	tb.OnClientEvent:Connect(function(loai: any)
		if loai == "No" then
			phatChuong("DonMoi", 1)
		elseif loai == "DaGiao" then
			phatChuong("TienVe", 1)
		elseif loai == "CuocGoi" then
			phatChuong("ChuongGoi", 2)
		elseif loai == "BiBom" then
			phatChuong("Tut", 1)
		end
	end)
end)

-- ===================== VÒNG CẬP NHẬT (10 lần / giây cho xe, thưa hơn cho phần khác) =====================
local dem = 0
while true do
	task.wait(0.1)
	dem += 1
	if dem % 5 == 1 then
		chonXe()
	end
	capNhatMay()
	if dem % 5 == 3 then
		capNhatNen()
	end
	if dem % 10 == 7 then
		capNhatRao()
	end
end
