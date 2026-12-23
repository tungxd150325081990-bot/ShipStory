--!strict
-- GiongDoc (ModuleScript, StarterPlayerScripts/Client) — bước 3.5 (#87), giọng chỉ đường kiểu GPS (#88, #89, #90)
-- Câu chỉ đường ghép từ vài câu ngắn, chỉ nối ở CHỖ NGẮT DẤU PHẨY cho mượt (#90):
--   "Còn hai trăm mét nữa," + "Rẽ phải vào Hàng Bạc."  ·  "Rẽ trái vào Mã Mây." + "Sau đó," + "Rẽ phải vào Hàng Đào."
-- Roblox chưa có giọng đọc tự động tiếng Việt nên giọng là GIỌNG MÁY tạo sẵn (Piper vi_VN-vais1000, CC BY 4.0),
-- nằm trong 5 file âm thanh (mã ở Shared/MaTaiNguyen.GIONG_DOC): "cau" = các mẩu câu; "re_trai", "re_phai",
-- "cheo_trai", "cheo_phai" = câu liền "<hướng> vào <tên phố>.". Vị trí từng câu ở Shared/GiongDocDoan (tự sinh).
-- Câu nào chưa có thì bỏ qua (thiếu file theo hướng vẫn đọc "Rẽ trái."); không đọc được gì thì phát tiếng "ting".
-- Chỉ phát trên máy người chơi (không ai khác nghe). Tắt được trong app Ship Phố → Cài đặt.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MaTaiNguyen = require(Shared:WaitForChild("MaTaiNguyen") :: ModuleScript) :: any
local Doan = require(Shared:WaitForChild("GiongDocDoan") :: ModuleScript) :: any
local AmThanhNhom = require(script.Parent:WaitForChild("AmThanhNhom") :: ModuleScript) :: any -- 5.7 (#155): âm lượng "Giọng đọc"

local GiongDoc = {}
GiongDoc.bat = true

local CACH_MAU = 0.03 -- nghỉ giữa 2 mẩu ghép (giây)
local LAP_LAI = 6 -- cùng 1 câu (cùng khóa) không đọc lại trong 6 giây

local ting = Instance.new("Sound")
ting.Name = "GiongDoc_Ting"
ting.SoundId = "rbxasset://sounds/electronicpingshort.wav" -- âm có sẵn của Roblox
ting.PlaybackSpeed = 1.35
ting.Volume = 0.45
AmThanhNhom.Gan(ting, "Giong")
ting.Parent = SoundService

local function taoLoa(ten: string, id: any): Sound?
	if typeof(id) ~= "number" or id <= 0 then
		return nil
	end
	local s = Instance.new("Sound")
	s.Name = "GiongDoc_" .. ten
	s.SoundId = "rbxassetid://" .. id
	s.Volume = 1
	s.PlaybackRegionsEnabled = true -- chỉ phát đúng đoạn của mẩu đang đọc
	AmThanhNhom.Gan(s, "Giong")
	s.Parent = SoundService
	return s
end

-- 1 loa cho mỗi file: "cau" + các file theo hướng
local loa: { [string]: Sound } = {}
for ten, id in MaTaiNguyen.GIONG_DOC do
	local s = taoLoa(ten, id)
	if s then
		loa[ten] = s
	end
end

local luot = 0 -- mỗi câu mới tăng 1: câu mới cắt ngang câu cũ (chỉ đường mới nhất mới đúng)
local khoaCuoi, tgCuoi = "", -math.huge

local function dungHet()
	for _, s in loa do
		s:Stop()
	end
end

-- 1 mẩu → (loa, bắt đầu, dài) hoặc nil. Mẩu "hướng + tên phố" viết "<hướng>#<số thứ tự>" (lấy từ GiongDoc.Re).
local function timMau(mau: string): (Sound?, number, number)
	local s: Sound?, d: { number }?
	local hd, so = string.match(mau, "^([%w_]+)#(%d+)$")
	if hd and so then
		local ds = Doan.RE[hd]
		s, d = loa[hd], if ds then ds[tonumber(so) :: number] else nil
	else
		s, d = loa.cau, Doan.CAU[mau]
	end
	if not s or not d or d[2] <= 0 or not s.IsLoaded then
		return nil, 0, 0
	end
	return s, d[1], d[2]
end

-- Câu "hướng + tên phố" cho 1 chỗ rẽ, vd Re("re_trai", "Hàng Bạc") → "re_trai#125" ("Rẽ trái vào Hàng Bạc.").
-- Đường không tên / chưa có file hướng đó → chỉ đọc hướng ("Rẽ trái.").
function GiongDoc.Re(huong: string, tenBanDo: string?): string
	local so = if tenBanDo then Doan.TEN_PHO[tenBanDo] else nil
	local ds = Doan.RE[huong]
	if so and ds and ds[so] and ds[so][2] > 0 and loa[huong] then
		return huong .. "#" .. so
	end
	return huong
end

-- Đọc 1 câu ghép từ nhiều mẩu, vd { "sau_200", "re_phai", "#87" }. Truyền 1 chuỗi cũng được ("tim_lai").
-- khoa: câu cùng khóa không đọc lại trong 6 giây (mặc định = nội dung câu).
function GiongDoc.Noi(cau: { string } | string, khoa: string?)
	if not GiongDoc.bat then
		return
	end
	local ds: { string } = if typeof(cau) == "string" then { cau } else cau :: { string }
	local k = khoa or table.concat(ds, " ")
	local bayGio = os.clock()
	if k == khoaCuoi and bayGio - tgCuoi < LAP_LAI then
		return
	end
	khoaCuoi, tgCuoi = k, bayGio
	-- 6 câu gần nhất, để kiểm tra khi thử (SoundService.GiongDoc_Ting → Attribute "CauGanDay")
	-- Sửa 11/12 (soát lại): attribute gỡ lỗi chỉ ghi khi chạy thử trong Studio, ngoài game thật bỏ qua
	if RunService:IsStudio() then
		local lichSu = string.split(tostring(ting:GetAttribute("CauGanDay") or ""), " / ")
		table.insert(lichSu, 1, table.concat(ds, " "))
		ting:SetAttribute("CauGanDay", table.concat(lichSu, " / ", 1, math.min(#lichSu, 6)))
	end
	luot += 1
	local cuaToi = luot
	dungHet()
	-- gom các mẩu đọc được; không có mẩu nào thì "ting" để người chơi vẫn biết sắp có chỉ dẫn
	local mau: { { any } } = {}
	for _, m in ds do
		local loa, bd, dai = timMau(m)
		if loa then
			table.insert(mau, { loa, bd, dai })
		end
	end
	if #mau == 0 then
		ting:Play()
		return
	end
	task.spawn(function()
		for _, x in mau do
			if luot ~= cuaToi or not GiongDoc.bat then
				return
			end
			local loa = x[1] :: Sound
			local bd, dai = x[2] :: number, x[3] :: number
			loa:Stop()
			loa.PlaybackRegion = NumberRange.new(bd, bd + dai)
			loa.TimePosition = bd
			loa:Play()
			task.wait(dai + CACH_MAU)
			if luot == cuaToi then
				loa:Stop()
			end
		end
	end)
end

-- Tắt giọng (từ Cài đặt) thì dừng câu đang đọc
function GiongDoc.Im()
	luot += 1
	dungHet()
end

-- Nạp sẵn 2 file giọng (gọi khi bắt đầu chỉ đường, cho khỏi trễ lần đầu)
local daNap = false
function GiongDoc.NapSan()
	if daNap then
		return
	end
	daNap = true
	local ds: { Instance } = {}
	for _, s in loa do
		table.insert(ds, s)
	end
	if #ds > 0 then
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync(ds)
			end)
		end)
	end
end

-- Có đủ giọng chưa (để app Cài đặt ghi "chưa có giọng thu")
function GiongDoc.CoGiong(): boolean
	return loa.cau ~= nil
end

return GiongDoc
