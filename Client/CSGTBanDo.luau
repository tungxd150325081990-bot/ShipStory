--!strict
-- ============================================================================
-- Explorer: StarterPlayer/StarterPlayerScripts/Client/CSGTBanDo   (ModuleScript)
-- Bước 4.10 Phần 2 – chấm 🚨 đội CSGT trên BẢN ĐỒ NHỎ (Frame "BanDoNho" của Client/LaiThuXe)
--
-- ĐÃ ĐỐI CHIẾU code thật: đội tuần tra = Model Tag "DoiTuanTra" trong workspace.CSGT (CSGTService), 2 xe "XeA",
--   "XeB" do Client/CSGT cho chạy theo chặng → vị trí lấy từ XeA:GetPivot(). Bản đồ nhỏ xoay theo hướng nhìn:
--   LaiThuXe tính c, sn = cos/sin(gocXoay), h = CO_NHO/2 - 3 rồi gọi BDN.veTho(x, z, c, sn, h);
--   file này vẽ y hệt cách BDN.veTho vẽ 🧰 (ra ngoài tầm thì ghim ở mép).
--
-- Đúng luật #30 / D4.6 (không "báo chốt"):
--   • Chỉ hiện đội mà CHÍNH người chơi đang nhìn thấy: không bị nhà che, trong ≈ 80 m ban ngày, ≈ 150 m lúc trời
--     tối (đèn xoay), hoặc ở rất gần ≈ 30 m. Khuất 3 giây là tắt. Không hiện trên bản đồ lớn 🗺️.
--   • Chỉ hiển thị, không gửi gì lên server.
-- Nhẹ cho điện thoại: dò tầm nhìn mỗi 0,3 giây (tối đa 4 đội); mỗi khung hình chỉ dời vị trí chấm đang hiện.
--
-- Nối vào Client/LaiThuXe: xem BanGiao_4.10P2.md mục 4.4 (2 dòng, không thêm biến local mới).
-- ============================================================================

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Luat = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CSGTLuatChung") :: ModuleScript)
local DongHo = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DongHoTheGioi") :: ModuleScript) :: any

type Doi = {
	mo: Model,
	nhan: TextLabel?,
	thayLuc: number, -- os.clock() lần cuối nhìn thấy
}

local M = {}

local nguoiChoi = Players.LocalPlayer
local dsDoi: { [Model]: Doi } = {}
local lanDo = 0
local thamSo: RaycastParams? = nil

-- trời tối theo đồng hồ thế giới của game (cùng giờ bật đèn đường / đèn xe, #124)
local function troiToi(): boolean
	return DongHo.TroiToi() == true
end

-- tia nhìn chỉ chạm nhà cửa / tường của bản đồ Khu1 (không chạm người, xe)
local function thamSoNhin(): RaycastParams
	if thamSo == nil then
		local ts = RaycastParams.new()
		ts.IgnoreWater = true
		ts.RespectCanCollide = true
		local khu = workspace:FindFirstChild("Khu1")
		if khu then
			ts.FilterType = Enum.RaycastFilterType.Include
			ts.FilterDescendantsInstances = { khu }
		else
			ts.FilterType = Enum.RaycastFilterType.Exclude
			ts.FilterDescendantsInstances = {}
		end
		thamSo = ts
	end
	return thamSo :: RaycastParams
end

local function viTriDoi(mo: Model): Vector3?
	local xe = mo:FindFirstChild("XeA")
	if xe and xe:IsA("Model") then
		return xe:GetPivot().Position
	end
	return nil
end

local function taoNhan(khung: GuiObject): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = "CSGT"
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Size = UDim2.fromOffset(20, 20)
	t.BackgroundColor3 = Color3.fromRGB(230, 60, 60)
	t.TextSize = 13
	t.Text = "🚨"
	t.ZIndex = 6 -- trên chấm 🧰 (ZIndex 5)
	t.Visible = false
	local tron = Instance.new("UICorner")
	tron.CornerRadius = UDim.new(0.5, 0)
	tron.Parent = t
	local vien = Instance.new("UIStroke")
	vien.Color = Color3.new(1, 1, 1)
	vien.Thickness = 1.5
	vien.Parent = t
	t.Parent = khung
	return t
end

-- dò tầm nhìn (gọi ≤ 1 lần / 0,3 giây)
local function doTamNhin(bayGio: number)
	local nv = nguoiChoi.Character
	local goc = nv and nv:FindFirstChild("HumanoidRootPart")
	local mat: Vector3? = if goc and goc:IsA("BasePart") then goc.Position + Vector3.new(0, 2, 0) else nil
	local tamXa = if troiToi() then Luat.BD_TAM_DEM else Luat.BD_TAM_NGAY
	local con: { [Model]: boolean } = {}
	local dem = 0
	for _, inst in CollectionService:GetTagged("DoiTuanTra") do
		if not inst:IsA("Model") or dem >= 4 then
			continue
		end
		dem += 1
		local mo = inst :: Model
		con[mo] = true
		local d = dsDoi[mo]
		if d == nil then
			local moi: Doi = { mo = mo, nhan = nil, thayLuc = -math.huge }
			dsDoi[mo] = moi
			d = moi
		end
		local doi = d :: Doi
		local p = viTriDoi(mo)
		if mat == nil or p == nil then
			continue
		end
		local tu = mat :: Vector3
		local toi = (p :: Vector3) + Vector3.new(0, 2.5, 0)
		local kc = Vector2.new(toi.X - tu.X, toi.Z - tu.Z).Magnitude
		if kc <= Luat.BD_TAM_GAN then
			doi.thayLuc = bayGio
		elseif kc <= tamXa and workspace:Raycast(tu, toi - tu, thamSoNhin()) == nil then
			doi.thayLuc = bayGio
		end
	end
	-- đội đã giải tán / ra khỏi máy này
	for mo, d in dsDoi do
		if not con[mo] then
			if d.nhan then
				(d.nhan :: TextLabel):Destroy()
			end
			dsDoi[mo] = nil
		end
	end
end

-- Gọi từ Client/LaiThuXe ngay sau BDN.veTho(x, z, c, sn, h), cùng tham số + khung bản đồ nhỏ + tỉ lệ px/stud
function M.Ve(khung: GuiObject, x: number, z: number, c: number, sn: number, h: number, tiLe: number)
	local bayGio = os.clock()
	if bayGio - lanDo >= Luat.BD_KIEM_TRA then
		lanDo = bayGio
		doTamNhin(bayGio)
	end
	for mo, d in dsDoi do
		local p = if bayGio - d.thayLuc <= Luat.BD_GIU then viTriDoi(mo) else nil
		if p == nil then
			if d.nhan then
				(d.nhan :: TextLabel).Visible = false
			end
			continue
		end
		local nhan = d.nhan or taoNhan(khung)
		d.nhan = nhan
		local q = p :: Vector3
		-- y hệt BDN.veTho của LaiThuXe
		local ux, uy = (q.X - x) * tiLe, (q.Z - z) * tiLe
		local gx, gy = ux * c - uy * sn, ux * sn + uy * c
		local r, rMax = math.sqrt(gx * gx + gy * gy), h - 10
		if r > rMax then
			gx, gy = gx / r * rMax, gy / r * rMax
		end
		nhan.Position = UDim2.new(0.5, gx, 0.5, gy)
		nhan.Visible = true
	end
end

return M
