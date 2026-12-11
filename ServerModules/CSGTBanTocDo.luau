--!strict
-- ============================================================================
-- Explorer: ServerStorage/ServerModules/CSGTBanTocDo      (ModuleScript) — CHỈ SERVER
-- Bước 4.10 Phần 2 – dựng/dọn máy bắn tốc độ (chân 3 càng) ở "chỗ bắn"
-- ≈ 50 m trước chốt (#57).
--
-- • Khối xám đơn giản (grey-box), màu trung tính, không logo, không chữ ngành.
-- • Đặt đúng chỗ bắn của CSGTKhu1.chot (cột 7, 8: đã nằm trên vỉa hè). Nếu chỗ đó không phải
--   vỉa hè (thư mục workspace.Khu1.ViaHe) thì dò sang 2 bên tìm vỉa hè gần nhất, không chắn lòng đường.
-- • Không thêm người đứng máy: tổ vẫn là 2 người ở chốt như Phần 1.
-- • Có 1 khối va chạm tàng hình (chốt có va chạm, #138).
-- • Model đặt ModelStreamingMode = Atomic để điện thoại tải trọn 1 lần.
-- ============================================================================

local ServerStorage = game:GetService("ServerStorage")
local CauNoi = require(ServerStorage:WaitForChild("ServerModules"):WaitForChild("CSGTCauNoi") :: ModuleScript)

local M = {}

local cacMay: { [string]: Model } = {}

local function thuMuc(): Folder
	local f = workspace:FindFirstChild("CSGT_BanTocDo")
	if f and f:IsA("Folder") then
		return f
	end
	local moi = Instance.new("Folder")
	moi.Name = "CSGT_BanTocDo"
	moi.Parent = workspace
	return moi
end

local function taoKhoi(ten: string, size: Vector3, cf: CFrame, mau: Color3, cha: Instance): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = size
	p.CFrame = cf
	p.Color = mau
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = cha
	return p
end

-- Dò mặt đất tại 1 điểm (cùng cách CSGTService.matDat: chỉ chạm Khu1/Duong, ViaHe, BoVia, NenLot)
local function doMatDat(p: Vector3): (Vector3?, BasePart?)
	return CauNoi.DoMatDat(p, 80)
end

-- Tìm chỗ đứng trên vỉa hè, ưu tiên bên phải theo chiều xe tới
local function timChoDat(diem: Vector3, huongXeToi: Vector3): Vector3
	local h = Vector3.new(huongXeToi.X, 0, huongXeToi.Z)
	if h.Magnitude < 1e-3 then
		h = Vector3.new(0, 0, -1)
	end
	h = h.Unit
	local cham0, part0 = doMatDat(diem)
	if cham0 and part0 and CauNoi.LaViaHe(part0) then
		return cham0 -- chỗ bắn trong dữ liệu đã nằm trên vỉa hè
	end
	local ngang = Vector3.new(-h.Z, 0, h.X) -- vuông góc với đường
	for buoc = 1, 12 do
		for _, dau in { 1, -1 } do
			local thu = diem + ngang * (dau * buoc * 3)
			local cham, part = doMatDat(thu)
			if cham and part and CauNoi.LaViaHe(part) then
				return cham
			end
		end
	end
	-- không thấy vỉa hè: đặt lệch sang phải 16 studs (≈ 4,5 m)
	local thu = diem + ngang * 16
	local cham = doMatDat(thu)
	return cham or Vector3.new(thu.X, 0, thu.Z)
end

-- Dựng máy. huongXeToi = hướng từ chốt nhìn ra phía xe đang chạy tới (ống kính quay về đó)
function M.Dat(maChot: string, diemBan: Vector3, huongXeToi: Vector3): Model
	M.Go(maChot)

	local chan = timChoDat(diemBan, huongXeToi)
	local h = Vector3.new(huongXeToi.X, 0, huongXeToi.Z)
	if h.Magnitude < 1e-3 then
		h = Vector3.new(0, 0, -1)
	end
	h = h.Unit

	local mo = Instance.new("Model")
	mo.Name = "MayBanTocDo_" .. maChot
	mo.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	mo:SetAttribute("CSGTBanTocDo", maChot)

	local xam = Color3.fromRGB(70, 72, 76)
	local den = Color3.fromRGB(25, 25, 28)
	local dinh = chan + Vector3.new(0, 3.6, 0) -- đỉnh chân máy ≈ 1 m

	-- 3 chân
	for i = 0, 2 do
		local goc = math.rad(i * 120)
		local banChan = chan + Vector3.new(math.cos(goc) * 1.1, 0.05, math.sin(goc) * 1.1)
		local giua = (banChan + dinh) / 2
		local dai = (dinh - banChan).Magnitude
		taoKhoi("Chan" .. i, Vector3.new(0.2, 0.2, dai), CFrame.lookAt(giua, dinh), xam, mo)
	end

	-- thân máy + ống kính quay về phía xe tới
	local cfThan = CFrame.lookAt(dinh + Vector3.new(0, 0.45, 0), dinh + Vector3.new(0, 0.45, 0) + h)
	taoKhoi("Than", Vector3.new(1.1, 0.8, 1.3), cfThan, den, mo)
	taoKhoi("OngKinh", Vector3.new(0.6, 0.6, 0.25), cfThan * CFrame.new(0, 0, -0.75), Color3.fromRGB(10, 10, 10), mo)

	-- màn hình nhỏ phía sau
	local manHinh = taoKhoi("ManHinh", Vector3.new(0.9, 0.5, 0.1), cfThan * CFrame.new(0, 0.05, 0.7), Color3.fromRGB(20, 40, 30), mo)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Back
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 60
	sg.LightInfluence = 0
	sg.Parent = manHinh
	local chu = Instance.new("TextLabel")
	chu.BackgroundTransparency = 1
	chu.Size = UDim2.fromScale(1, 1)
	chu.Font = Enum.Font.GothamBold
	chu.TextScaled = true
	chu.TextColor3 = Color3.fromRGB(120, 255, 160)
	chu.Text = "km/h"
	chu.Parent = sg

	-- khối va chạm tàng hình (CanQuery bật như các VaCham khác của chốt, để xe lái thử dò thấy và dừng lại)
	local vaCham = Instance.new("Part")
	vaCham.Name = "VaCham"
	vaCham.Size = Vector3.new(3, 5, 3)
	vaCham.CFrame = CFrame.new(chan + Vector3.new(0, 2.5, 0))
	vaCham.Transparency = 1
	vaCham.Anchored = true
	vaCham.CanCollide = true
	vaCham.CanQuery = true
	vaCham.CanTouch = false
	vaCham.CastShadow = false
	vaCham.Parent = mo
	mo.PrimaryPart = vaCham

	mo.Parent = thuMuc()
	cacMay[maChot] = mo
	return mo
end

function M.Go(maChot: string)
	local mo = cacMay[maChot]
	if mo then
		cacMay[maChot] = nil
		mo:Destroy()
	end
end

function M.GoHet()
	for ma in cacMay do
		M.Go(ma)
	end
end

function M.DangCo(maChot: string): boolean
	return cacMay[maChot] ~= nil
end

return M
