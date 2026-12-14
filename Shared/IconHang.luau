--!strict
-- IconHang (ModuleScript, ReplicatedStorage/Shared) — CHỈ CLIENT DÙNG (đặt ở Shared cho cùng chỗ với HinhHang) — bước 5.5
-- "Icon 40 món" (KẾ HOẠCH 5.5): ô ViewportFrame vẽ đúng mô hình 3D của món (HinhHang.TaoHop), không cần tải ảnh lên Roblox,
-- nên không phải qua kiểm duyệt ảnh và đổi mô hình là icon đổi theo.
--   IconHang.Tao(cha, coPx, xoay?) → ViewportFrame vuông coPx × coPx (xoay = true: tự quay chậm, chỉ dùng cho 1 ô to)
--   IconHang.Dat(o, soMon, maLoai, khoa?) → vẽ món vào ô; khoa = true: chỉ hiện bóng đen (trang Sổ tay chưa mở)
-- Nhẹ máy: mỗi ô 1 món ≤ 10 Part; ô quay chỉ chạy khi đang hiện, tự ngắt khi ô bị xoá.
-- (ViewportFrame không vẽ SurfaceGui nên icon 3D không có tem emoji — tên + emoji nằm ở dòng chữ cạnh ô.)

local RunService = game:GetService("RunService")

local HinhHang = require(script.Parent:WaitForChild("HinhHang") :: ModuleScript) :: any

local IconHang = {}

local HUONG_NHIN = Vector3.new(0.75, 0.62, -1).Unit -- nhìn từ phía trước, chếch phải, hơi cao (mặt trước món = −Z)
local GOC_NHIN = 30 -- độ

type O = { cam: Camera, khoangCach: number, goc: number, xoay: boolean, noi: RBXScriptConnection? }
local ds: { [ViewportFrame]: O } = {}

local function datCamera(o: O)
	local viTri = CFrame.Angles(0, o.goc, 0) * (HUONG_NHIN * o.khoangCach)
	o.cam.CFrame = CFrame.lookAt(viTri, Vector3.zero)
end

function IconHang.Tao(cha: Instance, coPx: number, xoay: boolean?): ViewportFrame
	local vp = Instance.new("ViewportFrame")
	vp.Name = "Icon3D"
	vp.BackgroundTransparency = 1
	vp.Size = UDim2.fromOffset(coPx, coPx)
	vp.Ambient = Color3.fromRGB(170, 170, 175)
	vp.LightColor = Color3.fromRGB(255, 250, 240)
	vp.LightDirection = Vector3.new(-0.6, -1, 0.5)
	local cam = Instance.new("Camera")
	cam.FieldOfView = GOC_NHIN
	cam.Parent = vp
	vp.CurrentCamera = cam
	local o: O = { cam = cam, khoangCach = 4, goc = 0, xoay = xoay == true, noi = nil }
	ds[vp] = o
	datCamera(o)
	if o.xoay then
		o.noi = RunService.RenderStepped:Connect(function(dt: number)
			if vp.Visible and vp.Parent then
				o.goc = (o.goc + dt * 0.7) % (math.pi * 2)
				datCamera(o)
			end
		end)
	end
	vp.Destroying:Connect(function()
		local cu = ds[vp]
		if cu and cu.noi then
			cu.noi:Disconnect()
		end
		ds[vp] = nil
	end)
	vp.Parent = cha
	return vp
end

function IconHang.Dat(vp: ViewportFrame, soMon: number?, maLoai: string?, khoa: boolean?)
	local o = ds[vp]
	if not o then
		return
	end
	local cu = vp:FindFirstChild("Hang")
	if cu then
		cu:Destroy()
	end
	local ok, hop = pcall(HinhHang.TaoHop, soMon, maLoai, nil)
	if not ok or not hop then
		return
	end
	local h = hop :: BasePart
	h.CFrame = CFrame.identity
	h.Parent = vp
	-- lùi camera cho cả món lọt khung (bán kính hộp bao / tan nửa góc nhìn)
	local banKinh = h.Size.Magnitude / 2
	o.khoangCach = banKinh / math.tan(math.rad(GOC_NHIN / 2)) * 1.05
	o.goc = 0
	datCamera(o)
	if khoa then
		vp.ImageColor3 = Color3.fromRGB(20, 22, 28) -- chỉ thấy bóng: đoán món là gì cho vui
		vp.ImageTransparency = 0.15
	else
		vp.ImageColor3 = Color3.new(1, 1, 1)
		vp.ImageTransparency = 0
	end
end

return IconHang
