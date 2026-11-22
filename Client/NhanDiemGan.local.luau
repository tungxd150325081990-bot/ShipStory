--!strict
-- NhanDiemGan (LocalScript, StarterPlayer/StarterPlayerScripts/Client)
-- Làm nhãn nổi của các điểm chức năng hiện dần ra khi người chơi đến gần, mờ dần khi đi xa.
-- Chỉ là công cụ xem bản nháp bước 1.6: khi duyệt xong sẽ tắt nhãn và bỏ script này.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local GAN, XA = 50, 140 -- studs: gần hơn ≈ 14 m thì rõ hẳn, xa hơn ≈ 39 m thì ẩn hẳn
local CHU_KY = 0.2 -- giây: không chạy mỗi khung hình cho nhẹ máy

local nguoiChoi = Players.LocalPlayer

local function capNhat()
	local nv = nguoiChoi.Character
	local goc = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	local viTri = if goc then goc.Position else workspace.CurrentCamera.CFrame.Position
	for _, bb in CollectionService:GetTagged("NhanDiem") do
		if bb:IsA("BillboardGui") and bb.Adornee == nil and bb.Parent and bb.Parent:IsA("BasePart") then
			local d = ((bb.Parent :: BasePart).Position - viTri).Magnitude
			local mo = math.clamp((d - GAN) / (XA - GAN), 0, 1) -- 0 = rõ, 1 = ẩn
			local nhan = bb:FindFirstChildOfClass("TextLabel")
			if nhan then
				nhan.TextTransparency = mo
				nhan.BackgroundTransparency = 0.1 + 0.9 * mo
			end
		end
	end
end

while true do
	capNhat()
	task.wait(CHU_KY)
end
