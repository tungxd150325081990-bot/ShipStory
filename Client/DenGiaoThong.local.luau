--!strict
-- DenGiaoThong (LocalScript) — StarterPlayer/StarterPlayerScripts/Client/DenGiaoThong
-- Cho đèn giao thông Khu 1 chạy: đổi màu bóng đèn (Neon sáng / tối) và số đếm ngược trên từng mặt đèn.
-- Chỉ HIỂN THỊ ở máy người chơi; màu tính bằng Shared/DenTinHieu theo đồng hồ chung của server (#67),
-- nên mọi người cùng thấy một màu. Lỗi vượt đèn đỏ do server xét ở Giai đoạn 4.
-- Nhẹ cho điện thoại: cập nhật 4 lần/giây, chỉ đổi thuộc tính khi màu / số thay đổi, bỏ qua đèn ở xa camera.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DenTinHieu = require(Shared:WaitForChild("DenTinHieu") :: ModuleScript) :: any

local XA_TOI_DA = 600 -- studs (≈ 170 m): đèn xa hơn thì không cập nhật

-- màu khi sáng (Neon) và khi tắt (nhựa tối) của từng bóng
local SANG: { [string]: Color3 } = {
	Do = Color3.fromRGB(255, 45, 35),
	Vang = Color3.fromRGB(255, 185, 0),
	Xanh = Color3.fromRGB(40, 235, 100),
}
local TAT: { [string]: Color3 } = {
	Do = Color3.fromRGB(70, 18, 18),
	Vang = Color3.fromRGB(70, 55, 12),
	Xanh = Color3.fromRGB(12, 55, 28),
}
local MAU_SO: { [string]: Color3 } = {
	Do = Color3.fromRGB(255, 60, 50),
	Vang = Color3.fromRGB(255, 190, 0),
	Xanh = Color3.fromRGB(60, 240, 110),
}

-- nhớ trạng thái đã vẽ của từng mặt đèn (bảng khóa yếu: mặt đèn bị StreamingEnabled gỡ thì tự xóa)
type DaVe = { mau: string, so: number }
local daVe: { [Instance]: DaVe } = setmetatable({}, { __mode = "k" }) :: any

local function batBong(mat: Instance, mau: string)
	for ten, sang in SANG do
		local bong = mat:FindFirstChild(ten)
		if bong and bong:IsA("BasePart") then
			if ten == mau then
				bong.Material = Enum.Material.Neon
				bong.Color = sang
			else
				bong.Material = Enum.Material.SmoothPlastic
				bong.Color = TAT[ten]
			end
		end
	end
end

local function capNhat(thuMuc: Instance)
	local cam = workspace.CurrentCamera
	local viTriCam = if cam then cam.CFrame.Position else Vector3.zero
	local t = workspace:GetServerTimeNow()
	for _, cot in thuMuc:GetChildren() do
		local goc = if cot:IsA("Model") then cot.PrimaryPart else nil
		if not goc or (goc.Position - viTriCam).Magnitude > XA_TOI_DA then
			continue
		end
		local xanh1 = cot:GetAttribute("XanhPha1") :: number? or 20
		local xanh2 = cot:GetAttribute("XanhPha2") :: number? or 14
		local lech = cot:GetAttribute("LechNhip") :: number? or 0
		for _, mat in cot:GetChildren() do
			if mat.Name ~= "MatDen" then
				continue
			end
			local pha = mat:GetAttribute("Pha") :: number? or 1
			local mau, conLai = DenTinHieu.TrangThai(pha, xanh1, xanh2, lech, t)
			local so = math.ceil(conLai)
			local cu = daVe[mat]
			if not cu or cu.mau ~= mau then
				batBong(mat, mau)
			end
			if not cu or cu.so ~= so or cu.mau ~= mau then
				local o = mat:FindFirstChild("DemNguoc")
				local sg = o and o:FindFirstChild("So")
				local chu = sg and sg:FindFirstChild("Chu")
				if chu and chu:IsA("TextLabel") then
					-- đèn vàng không hiện số (như đèn Hà Nội); xanh / đỏ hiện số giây, tối đa 2 chữ số
					chu.Text = if mau == "Vang" then "" else tostring(math.min(so, 99))
					chu.TextColor3 = MAU_SO[mau]
				end
			end
			daVe[mat] = { mau = mau, so = so }
		end
	end
end

task.spawn(function()
	local khu = workspace:WaitForChild("Khu1")
	local thuMuc = khu:WaitForChild("DenTinHieu")
	while true do
		local ok, loi = pcall(capNhat, thuMuc)
		if not ok then
			warn("[DenGiaoThong] " .. tostring(loi))
			task.wait(2)
		end
		task.wait(0.25)
	end
end)
