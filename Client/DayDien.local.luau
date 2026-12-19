--!strict
-- DayDien (LocalScript, StarterPlayerScripts/Client) — chỉ chạy trên máy người chơi — bước 5.6 Phần 3 (#146 D6)
-- Nối dây điện võng giữa 2 cột điện liền nhau (Tag "CotDien", dựng bởi ServerModules/TrangTriPhoKhu1):
--   • Cột cùng Attribute Doan, Thu liền số (Thu và Thu + 1) thì nối 3 sợi: Day1–Day1, Day2–Day2 (2 đầu xà), Day3–Day3 (cáp thấp).
--   • Dây là Beam (không phải khối, không va chạm), nằm trong thư mục riêng workspace.DayDien do máy mình tạo:
--     cột điện không bị sửa lúc chạy (giữ SLIM).
--   • Chỉ hiện ở Hiệu ứng Vừa / Cao; Thấp (và "Tự động" trên điện thoại) thì không có dây (D6).
--   • Mỗi 1 giây soát lại các cột đã tải quanh camera (StreamingEnabled): cột ra khỏi ~125 m hoặc bị gỡ thì bỏ dây.
-- Chỉ để nhìn: không gửi gì lên server.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local nguoiChoi = Players.LocalPlayer

-- ===================== CẤU HÌNH =====================
local BAN_KINH = 450 -- studs ≈ 125 m quanh camera
local CHU_KY = 1 -- giây giữa 2 lần soát
local DO_VONG = 0.045 -- độ võng ≈ 4,5% chiều dài nhịp
local SOI = {
	{ ten = "Day1", rong = 0.09, vong = 1 },
	{ ten = "Day2", rong = 0.09, vong = 1 },
	{ ten = "Day3", rong = 0.14, vong = 1.4 }, -- cáp to, võng hơn
}
local MAU_DAY = ColorSequence.new(Color3.fromRGB(22, 22, 24))

local function hieuUng(): string
	local v = nguoiChoi:GetAttribute("CaiDat_HieuUng")
	if v == "Thap" or v == "Vua" or v == "Cao" then
		return v :: string
	end
	-- "TuDong": điện thoại → Thấp, máy khác → Vừa (giống NgayDem, GiaoThong, PhoBanHang)
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then "Thap" else "Vua"
end

local thuMuc = Instance.new("Folder")
thuMuc.Name = "DayDien"
thuMuc.Parent = workspace

-- khóa "Doan:Thu" của cột đầu nhịp → các Beam của nhịp đó
local dsNhip: { [string]: { Beam } } = {}

local function boNhip(khoa: string)
	local ds = dsNhip[khoa]
	if ds then
		for _, b in ds do
			b:Destroy()
		end
		dsNhip[khoa] = nil
	end
end

local function boHet()
	for khoa in dsNhip do
		boNhip(khoa)
	end
end

local function noiNhip(a: Instance, b: Instance): { Beam }?
	local cotA = a:FindFirstChild("Cot")
	local cotB = b:FindFirstChild("Cot")
	if not (cotA and cotB and cotA:IsA("BasePart") and cotB:IsA("BasePart")) then
		return nil -- cột chưa tải đủ
	end
	local dai = (cotA.Position - cotB.Position).Magnitude
	local ds: { Beam } = {}
	for _, s in SOI do
		local a0 = cotA:FindFirstChild(s.ten)
		local a1 = cotB:FindFirstChild(s.ten)
		if a0 and a1 and a0:IsA("Attachment") and a1:IsA("Attachment") then
			local beam = Instance.new("Beam")
			beam.Attachment0 = a0
			beam.Attachment1 = a1
			beam.Color = MAU_DAY
			beam.Width0 = s.rong
			beam.Width1 = s.rong
			beam.Segments = 10
			beam.FaceCamera = true
			beam.LightInfluence = 1
			beam.Transparency = NumberSequence.new(0)
			-- trục X của 2 Attachment chĩa xuống: CurveSize0 dương + CurveSize1 âm = dây võng xuống giữa nhịp
			local vong = dai * DO_VONG * s.vong
			beam.CurveSize0 = vong
			beam.CurveSize1 = -vong
			beam.Parent = thuMuc
			table.insert(ds, beam)
		end
	end
	return ds
end

local function soat()
	if hieuUng() == "Thap" then
		boHet()
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local tam = cam.CFrame.Position
	-- cột đã tải trong bán kính, theo khóa Doan:Thu
	local gan: { [string]: Instance } = {}
	for _, m in CollectionService:GetTagged("CotDien") do
		local doan, thu = m:GetAttribute("Doan"), m:GetAttribute("Thu")
		if typeof(doan) ~= "number" or typeof(thu) ~= "number" or not m:IsDescendantOf(workspace) then
			continue
		end
		local cot = m:FindFirstChild("Cot")
		if cot and cot:IsA("BasePart") and (cot.Position - tam).Magnitude <= BAN_KINH then
			gan[doan .. ":" .. thu] = m
		end
	end
	-- bỏ nhịp có cột đã ra xa / bị gỡ / Attachment mất (streaming)
	for khoa, ds in dsNhip do
		local con = gan[khoa] ~= nil
		if con then
			for _, b in ds do
				if not (b.Attachment0 and b.Attachment1 and b.Attachment0:IsDescendantOf(workspace) and b.Attachment1:IsDescendantOf(workspace)) then
					con = false
					break
				end
			end
		end
		if con then
			local doan, thu = string.match(khoa, "^(%-?%d+):(%-?%d+)$")
			con = doan ~= nil and gan[doan .. ":" .. (tonumber(thu) :: number + 1)] ~= nil
		end
		if not con then
			boNhip(khoa)
		end
	end
	-- nối nhịp mới
	for khoa, m in gan do
		if dsNhip[khoa] then
			continue
		end
		local doan, thu = m:GetAttribute("Doan") :: number, m:GetAttribute("Thu") :: number
		local sau = gan[doan .. ":" .. (thu + 1)]
		if sau then
			local ds = noiNhip(m, sau)
			if ds and #ds > 0 then
				dsNhip[khoa] = ds
			end
		end
	end
end

nguoiChoi:GetAttributeChangedSignal("CaiDat_HieuUng"):Connect(soat)

while true do
	local ok, loi = pcall(soat)
	if not ok then
		warn("[DayDien] " .. tostring(loi))
	end
	task.wait(CHU_KY)
end
