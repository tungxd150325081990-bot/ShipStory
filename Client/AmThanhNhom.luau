--!strict
-- AmThanhNhom (ModuleScript, StarterPlayerScripts/Client) — chỉ chạy trên máy người chơi — bước 5.7 (#155)
-- 3 nhóm âm lượng (SoundGroup trong SoundService, chỉ máy mình): "Xe" (máy xe, còi) · "Pho" (phố, mưa, rao, xe NPC)
-- · "Giong" (giọng chỉ đường, Đài Giao thông Phố, chuông app). Âm lượng theo Cài đặt (Attribute Player "CaiDat_AmXe"…,
-- server lưu qua Remote DoiCaiDat). Các file tạo Sound gọi AmThanhNhom.Gan(sound, "Pho") để vào đúng nhóm.
-- Đài Giao thông Phố đọc bằng AmThanhNhom.DocDai({ "NhacHieu", "MoDau1", … }) (mẩu ở Shared/AmThanhChung.DAI).

local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AT = require(Shared:WaitForChild("AmThanhChung") :: ModuleScript) :: any
local MaTaiNguyen = require(Shared:WaitForChild("MaTaiNguyen") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer
local AmThanhNhom = {}

local nhom: { [string]: SoundGroup } = {}
for ten, info in AT.NHOM do
	local g = SoundService:FindFirstChild("AT_" .. ten)
	if not (g and g:IsA("SoundGroup")) then
		local moi = Instance.new("SoundGroup")
		moi.Name = "AT_" .. ten
		moi.Parent = SoundService
		g = moi
	end
	nhom[ten] = g :: SoundGroup
	local function capNhat()
		local v = nguoiChoi:GetAttribute("CaiDat_" .. info.caiDat)
		local muc = if typeof(v) == "number" then math.clamp(v, 0, 100) else 100
		(g :: SoundGroup).Volume = muc / 100
	end
	capNhat()
	nguoiChoi:GetAttributeChangedSignal("CaiDat_" .. info.caiDat):Connect(capNhat)
end

-- cho 1 Sound vào nhóm (ten = "Xe" / "Pho" / "Giong")
function AmThanhNhom.Gan(s: Sound?, ten: string)
	local g = nhom[ten]
	if s and g then
		s.SoundGroup = g
	end
end

function AmThanhNhom.Nhom(ten: string): SoundGroup?
	return nhom[ten]
end

-- ===================== 📻 GIỌNG ĐÀI GIAO THÔNG PHỐ =====================
local loaDai: Sound? = nil
local idDai = (MaTaiNguyen.AM_THANH or {}).dai
if typeof(idDai) == "number" and idDai > 0 then
	local s = Instance.new("Sound")
	s.Name = "GiongDai"
	s.SoundId = "rbxassetid://" .. idDai
	s.Volume = AT.DAI_CAU_HINH.to
	s.PlaybackRegionsEnabled = true -- chỉ phát đúng đoạn của mẩu đang đọc
	s.SoundGroup = nhom.Giong
	s.Parent = SoundService
	loaDai = s
end

local luotDai = 0
-- mẩu: tên trong AT.DAI, hoặc số = tên phố thứ i (AT.DAI_PHO). Trả về tổng thời gian đọc (giây), 0 = không đọc được.
function AmThanhNhom.ThoiGianDai(mau: { any }): number
	local tong = 0
	for _, m in mau do
		local d = if typeof(m) == "number" then AT.DAI_PHO[m] else AT.DAI[m]
		if d then
			tong += d[2] + 0.04
		end
	end
	return tong
end

-- đọc lần lượt các mẩu; gọi lần mới thì cắt câu đang đọc. Không chờ (chạy nền).
function AmThanhNhom.DocDai(mau: { any })
	local s = loaDai
	if not s then
		return
	end
	luotDai += 1
	local luot = luotDai
	task.spawn(function()
		for _, m in mau do
			if luot ~= luotDai then
				return
			end
			local d = if typeof(m) == "number" then AT.DAI_PHO[m] else AT.DAI[m]
			if d then
				s.PlaybackRegion = NumberRange.new(d[1], d[1] + d[2])
				s.TimePosition = d[1]
				s:Play()
				task.wait(d[2] + 0.04)
			end
		end
		if luot == luotDai then
			s:Stop()
		end
	end)
end

function AmThanhNhom.ImDai()
	luotDai += 1
	if loaDai then
		loaDai:Stop()
	end
end

return AmThanhNhom
