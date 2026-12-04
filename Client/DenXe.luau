--!strict
-- DenXe (ModuleScript, StarterPlayerScripts/Client) — chỉ chạy trên máy người chơi — bước 4.1 (#124)
-- Đèn xe tự bật theo trời (không cần nút, không có lỗi CSGT "đi không đèn"):
--   • ban ngày: đèn pha sáng dịu, đèn hậu bình thường;
--   • 18:30–05:30 hoặc khi mưa: đèn pha sáng rõ + vệt sáng trên mặt đường phía trước, đèn hậu đỏ sáng;
--   • phanh (xe giảm tốc nhanh): đèn hậu sáng bừng; xe đạp lúc tối: đèn đỏ sau nhấp nháy.
-- Xe của mình: thêm 1 đèn chiếu thật (SpotLight) rọi đường. Xe người khác: chỉ Neon + vệt sáng giả, trong ~60 m.
-- Mỗi máy tự đoán xe nào đang phanh từ tốc độ (không gửi gì qua mạng). Xe đỗ (Workspace/XeDo) tắt đèn.
-- Mô hình xe đẹp (5.4) chỉ cần giữ tên khối DenPha / DenHau là tự có phần này.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DongHo = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DongHoTheGioi") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer
local DenXe = {}

local BAN_KINH = 214 -- studs ≈ 60 m: xe xa hơn thì không vẽ vệt sáng
local PHA_NGAY, PHA_DEM = Color3.fromRGB(228, 226, 214), Color3.fromRGB(255, 244, 205)
local HAU_NGAY, HAU_DEM, HAU_PHANH = Color3.fromRGB(150, 28, 28), Color3.fromRGB(190, 22, 22), Color3.fromRGB(255, 45, 45)
local GIAM_TOC_PHANH = 9 -- studs/s²: giảm tốc nhanh hơn chừng này = đang phanh
local GIU_PHANH = 0.3 -- giây giữ đèn phanh sáng

type TheoDoi = { pos: Vector3?, v: number, phanhDen: number, vet: Part?, den: SpotLight?, xeDap: boolean }
local ds: { [Model]: TheoDoi } = {}

local function taoVet(): Part
	local p = Instance.new("Part")
	p.Name = "VetDenXe"
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(255, 236, 190)
	p.Transparency = 0.86
	p.Size = Vector3.new(4.5, 0.05, 11)
	p.Parent = workspace.CurrentCamera -- chỉ máy mình thấy
	return p
end

local function boTheoDoi(m: Model)
	local t = ds[m]
	if t then
		if t.vet then
			t.vet:Destroy()
		end
		if t.den then
			t.den:Destroy()
		end
		ds[m] = nil
	end
end

local function datKhoi(p: Instance?, neon: boolean, mau: Color3)
	if p and p:IsA("BasePart") then
		local vl = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		if p.Material ~= vl then
			p.Material = vl
		end
		if p.Color ~= mau then
			p.Color = mau
		end
	end
end

-- xe trong nhân vật (đang cưỡi) = Model có khối DenPha
local function xeCuaNhanVat(nv: Model): Model?
	for _, c in nv:GetChildren() do
		if c:IsA("Model") and c:FindFirstChild("DenPha") then
			return c
		end
	end
	return nil
end

local function capNhat(dt: number)
	local cam = workspace.CurrentCamera
	if not cam or dt <= 0 then
		return
	end
	local camPos = cam.CFrame.Position
	local bat = DongHo.TroiToi() or DongHo.ThoiTiet() == "Mua"
	local bay = os.clock()
	local con: { [Model]: boolean } = {}

	for _, pl in Players:GetPlayers() do
		local nv = pl.Character
		local xe = nv and xeCuaNhanVat(nv)
		if xe then
			con[xe] = true
			local t = ds[xe]
			if not t then
				t = { pos = nil, v = 0, phanhDen = 0, vet = nil, den = nil, xeDap = xe:FindFirstChild("OngYen") ~= nil } -- khung xe đạp có ống yên
				ds[xe] = t
			end
			local goc = xe:GetPivot()
			-- tốc độ + phanh
			local p = goc.Position
			if t.pos then
				local v = Vector3.new(p.X - t.pos.X, 0, p.Z - t.pos.Z).Magnitude / dt
				v = t.v + (v - t.v) * math.min(1, dt * 10) -- làm mượt
				if v > 2 and (t.v - v) / dt > GIAM_TOC_PHANH then
					t.phanhDen = bay + GIU_PHANH
				end
				t.v = v
			end
			t.pos = p
			local phanh = bay < t.phanhDen
			local gan = (p - camPos).Magnitude < BAN_KINH
			-- đèn pha
			datKhoi(xe:FindFirstChild("DenPha"), bat, if bat then PHA_DEM else PHA_NGAY)
			-- đèn hậu: phanh > tối (xe đạp nhấp nháy) > ngày
			local hau = xe:FindFirstChild("DenHau")
			if phanh then
				datKhoi(hau, true, HAU_PHANH)
			elseif bat then
				local nhay = t.xeDap and (bay * 2) % 1 > 0.5
				datKhoi(hau, not nhay, HAU_DEM)
			else
				datKhoi(hau, false, HAU_NGAY)
			end
			-- xe của mình: đèn chiếu thật; xe người khác: vệt sáng giả
			if pl == nguoiChoi then
				if bat and not t.den then
					local denPha = xe:FindFirstChild("DenPha")
					if denPha then
						local s = Instance.new("SpotLight")
						s.Name = "DenChieu"
						s.Face = Enum.NormalId.Front
						s.Angle = 75
						s.Range = 50
						s.Brightness = 5 -- đo thử 04/12: 2,2 gần như không thấy vệt sáng, 5–6 rọi rõ mặt đường
						s.Color = Color3.fromRGB(255, 240, 210)
						s.Shadows = false
						s.Parent = denPha
						t.den = s
					end
				elseif not bat and t.den then
					t.den:Destroy()
					t.den = nil
				end
			else
				if bat and gan then
					local v = t.vet or taoVet()
					t.vet = v
					v.CFrame = goc * CFrame.new(0, 0.12, -9.5)
				elseif t.vet then
					t.vet:Destroy()
					t.vet = nil
				end
			end
		end
	end

	-- xe không còn (xuống xe, rời game): dọn
	for m in ds do
		if not con[m] then
			boTheoDoi(m)
		end
	end
end

local daKhoiTao = false
function DenXe.KhoiTao()
	if daKhoiTao then
		return
	end
	daKhoiTao = true
	RunService.Heartbeat:Connect(capNhat)
	-- xe đỗ: luôn để đèn tắt (kiểu ban ngày)
	task.spawn(function()
		while true do
			local xeDo = workspace:FindFirstChild("XeDo")
			if xeDo then
				for _, m in xeDo:GetChildren() do
					if m:IsA("Model") then
						datKhoi(m:FindFirstChild("DenPha"), false, PHA_NGAY)
						datKhoi(m:FindFirstChild("DenHau"), false, HAU_NGAY)
					end
				end
			end
			task.wait(1)
		end
	end)
end

return DenXe
