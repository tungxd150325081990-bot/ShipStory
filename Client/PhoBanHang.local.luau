--!strict
-- PhoBanHang (LocalScript, StarterPlayerScripts/Client) — chỉ chạy trên máy người chơi — bước 5.6 (#147)
-- Cửa hàng tầng 1 nhà ống sống theo giờ game (Shared/DongHoTheGioi, 24 phút thực = 1 ngày):
--   • 06:00–22:00 mở hàng: cửa cuốn cuộn trong hộp. 22:00–06:00 kéo cửa cuốn xuống, trừ quán mở đêm (Attribute DemMo).
--     Tấm cửa kéo xuống do máy mình tự tạo (thư mục workspace.CuaCuonDem); khối nhà không bị sửa lúc chạy (giữ SLIM).
--   • Chủ quán + khách xem hàng: người khối thô, không va chạm, chỉ ở cửa hàng đang mở trong ~60 m quanh camera.
--     Số người tối đa theo cài đặt Hiệu ứng: Thấp 8 (chỉ chủ quán) · Vừa 16 · Cao 24.
--     Chỗ đứng lọt vào tường nhà khác (khối nhà chồng nhau) thì bỏ qua.
-- Chỉ đọc những khối đã tải quanh người chơi (StreamingEnabled) qua Tag "CuaCuonDem" / "ChoNguoiCuaHang" (MauCuaHang dựng).
-- Chỉ để nhìn: không gửi gì lên server.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DongHo = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DongHoTheGioi") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer

-- ===================== CẤU HÌNH =====================
local GIO_MO, GIO_DONG = 6, 22
local BAN_KINH_NGUOI = 215 -- studs ≈ 60 m
local BAN_KINH_CUON = 330 -- studs ≈ 92 m: cửa cuốn trong khoảng này thì kéo từ từ, xa hơn thì đổi ngay
local TOI_DA = { Thap = 8, Vua = 16, Cao = 24 }
local GIAY_KEO = 2.5 -- kéo cửa cuốn mất 2,5 giây

local MAU_DA = { Color3.fromRGB(234, 190, 150), Color3.fromRGB(220, 172, 130), Color3.fromRGB(200, 150, 110) }
local MAU_TOC = { Color3.fromRGB(30, 26, 24), Color3.fromRGB(50, 40, 34), Color3.fromRGB(120, 120, 120) }
local MAU_AO = { Color3.fromRGB(230, 230, 225), Color3.fromRGB(70, 120, 190), Color3.fromRGB(200, 70, 70), Color3.fromRGB(240, 200, 80),
	Color3.fromRGB(90, 160, 110), Color3.fromRGB(160, 110, 180), Color3.fromRGB(240, 150, 170), Color3.fromRGB(60, 60, 66) }
local MAU_QUAN = { Color3.fromRGB(50, 56, 70), Color3.fromRGB(40, 40, 44), Color3.fromRGB(110, 90, 70), Color3.fromRGB(80, 100, 140) }

local function hieuUng(): string
	local v = nguoiChoi:GetAttribute("CaiDat_HieuUng")
	if typeof(v) == "string" and TOI_DA[v] then
		return v
	end
	-- "TuDong": điện thoại → Thấp, máy khác → Vừa (giống NgayDem, GiaoThong)
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then "Thap" else "Vua"
end

local function dangMo(gio: number): boolean
	return gio >= GIO_MO and gio < GIO_DONG
end

-- ===================== CỬA CUỐN =====================
-- Dải cửa cuốn gắn Tag "CuaCuonDem" trong nhà là khối tĩnh (cuộn gọn dưới hộp), KHÔNG bao giờ bị sửa lúc chạy:
-- nhà giữ nguyên để Roblox dựng được bản giản lược SLIM. Ban đêm máy mình tự tạo 1 tấm cửa cuốn riêng (thư mục
-- workspace.CuaCuonDem) rồi kéo xuống; sáng cuộn lên thì xóa tấm đó.
type Cuon = { tren: CFrame, rong: number, day: number, cao: number, mau: Color3, xuong: boolean, la: BasePart?, tw: Tween? }
local dsCuon: { [BasePart]: Cuon } = {}
local thuMucCuon = Instance.new("Folder")
thuMucCuon.Name = "CuaCuonDem"
thuMucCuon.Parent = workspace

local function boLa(c: Cuon)
	if c.tw then
		c.tw:Cancel()
		c.tw = nil
	end
	if c.la then
		c.la:Destroy()
		c.la = nil
	end
end

local function datCuon(p: BasePart, xuong: boolean, tuTu: boolean)
	local c = dsCuon[p]
	if not c or c.xuong == xuong then
		return
	end
	c.xuong = xuong
	if c.tw then
		c.tw:Cancel()
		c.tw = nil
	end
	if not xuong and (not tuTu or not c.la) then
		boLa(c)
		return
	end
	local la = c.la
	if not la then
		local moi = Instance.new("Part")
		moi.Name = "CuaCuon"
		moi.Anchored = true
		moi.CanCollide, moi.CanQuery, moi.CanTouch = false, false, false
		moi.CastShadow = false
		moi.Material = Enum.Material.Metal
		moi.Color = c.mau
		moi.Size = Vector3.new(c.rong, 0.4, c.day)
		moi.CFrame = c.tren * CFrame.new(0, -0.2, 0)
		moi.Parent = thuMucCuon
		c.la = moi
		la = moi
	end
	local cao = if xuong then c.cao else 0.4
	local dich = { Size = Vector3.new(c.rong, cao, c.day + 0.02), CFrame = c.tren * CFrame.new(0, -cao / 2, -0.01) }
	if tuTu then
		local tw = TweenService:Create(la :: BasePart, TweenInfo.new(GIAY_KEO, Enum.EasingStyle.Linear), dich)
		c.tw = tw
		if not xuong then
			tw.Completed:Connect(function(trangThai)
				if trangThai == Enum.PlaybackState.Completed and not c.xuong then
					boLa(c)
				end
			end)
		end
		tw:Play()
	else
		(la :: BasePart).Size = dich.Size;
		(la :: BasePart).CFrame = dich.CFrame
	end
end

local function themCuon(p: Instance)
	if not p:IsA("BasePart") or dsCuon[p] then
		return
	end
	local cao = p:GetAttribute("CaoDay")
	if typeof(cao) ~= "number" then
		return
	end
	-- dải cuộn cao 0,4: đỉnh = tâm + nửa cao
	dsCuon[p] = { tren = p.CFrame * CFrame.new(0, p.Size.Y / 2, 0), rong = p.Size.X, day = p.Size.Z, cao = cao, mau = p.Color, xuong = false, la = nil, tw = nil }
	if not dangMo(DongHo.Gio()) then
		datCuon(p, true, false)
	end
end

local function boCuon(p: Instance)
	local c = dsCuon[p :: BasePart]
	if c then
		boLa(c)
	end
	dsCuon[p :: BasePart] = nil
end

-- ===================== NGƯỜI (chủ quán / khách) =====================
type Nguoi = { m: Model, goc: CFrame, than: { BasePart }, luc: number, cho: BasePart? }
local dangHien: { [BasePart]: Nguoi } = {} -- chỗ đứng → người đang dựng
local kho: { Nguoi } = {} -- người cất đi để dùng lại (đỡ tạo mới)
local thuMuc = Instance.new("Folder")
thuMuc.Name = "NguoiCuaHang"
thuMuc.Parent = workspace

local function khoi(m: Model, ten: string, co: Vector3, mau: Color3): BasePart
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = co
	p.Color = mau
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.Parent = m
	return p
end

-- người khối thô (cùng kiểu người trong GiaoTanCua): 2 chân, thân, 2 tay, đầu, tóc
local function taoNguoi(): Nguoi
	local m = Instance.new("Model")
	m.Name = "Nguoi"
	local than = {
		khoi(m, "ChanTrai", Vector3.new(0.9, 2, 0.9), MAU_QUAN[1]),
		khoi(m, "ChanPhai", Vector3.new(0.9, 2, 0.9), MAU_QUAN[1]),
		khoi(m, "Than", Vector3.new(2, 2, 1), MAU_AO[1]),
		khoi(m, "TayTrai", Vector3.new(0.9, 2, 0.9), MAU_AO[1]),
		khoi(m, "TayPhai", Vector3.new(0.9, 2, 0.9), MAU_AO[1]),
		khoi(m, "Dau", Vector3.new(1.3, 1.3, 1.3), MAU_DA[1]),
		khoi(m, "Toc", Vector3.new(1.4, 0.5, 1.4), MAU_TOC[1]),
	}
	return { m = m, goc = CFrame.new(), than = than, luc = 0, cho = nil }
end

-- vị trí các khối so với chân người (goc ở mặt sàn, nhìn theo −Z)
local VI_TRI = {
	CFrame.new(-0.5, 1, 0), CFrame.new(0.5, 1, 0), CFrame.new(0, 3, 0),
	CFrame.new(-1.45, 3, 0), CFrame.new(1.45, 3, 0), CFrame.new(0, 4.65, 0), CFrame.new(0, 5.4, 0.05),
}

local function datTuThe(n: Nguoi, goc: CFrame, tayDuaRa: boolean, cuiXem: boolean)
	local cf = table.clone(VI_TRI)
	if tayDuaRa then
		cf[5] = CFrame.new(1.45, 3.4, -0.6) * CFrame.Angles(math.rad(80), 0, 0) -- tay phải đưa ra (đưa hàng / chỉ hàng)
	end
	if cuiXem then
		cf[6] = CFrame.new(0, 4.55, -0.15) * CFrame.Angles(math.rad(-18), 0, 0)
		cf[7] = CFrame.new(0, 5.25, -0.05) * CFrame.Angles(math.rad(-18), 0, 0)
	end
	local ds: { CFrame } = {}
	for i, c in cf do
		ds[i] = goc * c
	end
	workspace:BulkMoveTo(n.than, ds, Enum.BulkMoveMode.FireCFrameChanged)
end

local function layNguoi(cho: BasePart, vai: string): Nguoi
	local n = table.remove(kho) or taoNguoi()
	local ng = Random.new(math.floor(cho.Position.X * 7 + cho.Position.Z * 13))
	local ao = MAU_AO[ng:NextInteger(1, #MAU_AO)]
	n.than[1].Color = MAU_QUAN[ng:NextInteger(1, #MAU_QUAN)]
	n.than[2].Color = n.than[1].Color
	n.than[3].Color, n.than[4].Color, n.than[5].Color = ao, ao, ao
	n.than[6].Color = MAU_DA[ng:NextInteger(1, #MAU_DA)]
	n.than[7].Color = MAU_TOC[ng:NextInteger(1, #MAU_TOC)]
	-- khách nữ tóc dài hơn (khối tóc thả ra sau gáy)
	local tocDai = vai == "Khach" and ng:NextNumber() < 0.5
	n.than[7].Size = if tocDai then Vector3.new(1.4, 1.4, 0.6) else Vector3.new(1.4, 0.5, 1.4)
	n.goc = cho.CFrame
	n.cho = cho
	n.luc = os.clock() + ng:NextNumber(2, 6)
	datTuThe(n, n.goc, false, vai == "Khach")
	if tocDai then
		n.than[7].CFrame = n.goc * CFrame.new(0, 4.6, 0.55)
	end
	n.m.Parent = thuMuc
	return n
end

local function catNguoi(n: Nguoi)
	n.m.Parent = nil
	n.cho = nil
	table.insert(kho, n)
end

-- cử động nhẹ: thỉnh thoảng xoay người, chủ quán đưa tay ra, khách cúi xem hàng
local function cuDong(n: Nguoi, bay: number)
	if bay < n.luc or not n.cho then
		return
	end
	local cho = n.cho
	local vai = cho:GetAttribute("Vai")
	local ng = Random.new()
	n.luc = bay + ng:NextNumber(3, 7)
	local xoay = CFrame.Angles(0, math.rad(ng:NextNumber(-30, 30)), 0)
	local goc = cho.CFrame * xoay
	local tayRa = vai == "Chu" and ng:NextNumber() < 0.35
	local cui = vai == "Khach" and ng:NextNumber() < 0.6
	datTuThe(n, goc, tayRa, cui)
	if n.than[7].Size.Y > 1 then
		n.than[7].CFrame = goc * CFrame.new(0, 4.6, 0.55)
	end
end

-- Chỗ đứng có lọt vào tường nhà bên cạnh không (bản đồ có khối nhà chồng nhau). Dò 1 lần cho mỗi chỗ rồi nhớ.
local hopLe: { [BasePart]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function laKhoiNha(q: BasePart): boolean
	local a: Instance? = q.Parent
	while a and a ~= workspace do
		if a:IsA("Model") and a:GetAttribute("MaNha") ~= nil then
			return true
		end
		a = a.Parent
	end
	return false
end

local function choHopLe(cho: BasePart): boolean
	local v = hopLe[cho]
	if v == nil then
		v = true
		for _, q in workspace:GetPartBoundsInBox(cho.CFrame * CFrame.new(0, 3, 0), Vector3.new(1.6, 5, 0.8)) do
			-- bỏ qua khối chắn vô hình "VaCham" lấp lòng gian hàng (MauCuaHang, 25/12): chỗ đứng chủ quán / khách nằm trong nó
			if q ~= cho and q.CanCollide and q.Name ~= "VaCham" and laKhoiNha(q) then
				v = false
				break
			end
		end
		hopLe[cho] = v
	end
	return v :: boolean
end

-- ===================== VÒNG CẬP NHẬT (2 lần / giây) =====================
local function viTriNhin(): Vector3?
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		return hrp.Position
	end
	local cam = workspace.CurrentCamera
	return if cam then cam.Focus.Position else nil
end

local function capNhat()
	local gio = DongHo.Gio()
	local mo = dangMo(gio)
	local tam = viTriNhin()
	-- cửa cuốn
	for p, _ in dsCuon do
		if not p.Parent then
			boCuon(p)
			continue
		end
		local gan = tam ~= nil and (p.Position - tam).Magnitude < BAN_KINH_CUON
		datCuon(p, not mo, gan)
	end
	if not tam then
		return
	end
	-- người: chọn các chỗ gần nhất của cửa hàng đang mở
	local muc = hieuUng()
	local toiDa = TOI_DA[muc] or 16
	local chiChu = muc == "Thap"
	local ung: { { any } } = {}
	for _, cho in CollectionService:GetTagged("ChoNguoiCuaHang") do
		if not cho:IsA("BasePart") or not cho:IsDescendantOf(workspace) then
			continue
		end
		local vai = cho:GetAttribute("Vai")
		if chiChu and vai ~= "Chu" then
			continue
		end
		if not mo and cho:GetAttribute("DemMo") ~= true then
			continue
		end
		local kc = (cho.Position - tam).Magnitude
		if kc < BAN_KINH_NGUOI and choHopLe(cho) then
			table.insert(ung, { cho, kc + (if vai == "Chu" then 0 else 25) }) -- ưu tiên chủ quán trước khách
		end
	end
	table.sort(ung, function(a, b)
		return a[2] < b[2]
	end)
	local can: { [BasePart]: boolean } = {}
	for i = 1, math.min(toiDa, #ung) do
		can[ung[i][1]] = true
	end
	for cho, n in dangHien do
		if not can[cho] then
			catNguoi(n)
			dangHien[cho] = nil
		end
	end
	local bay = os.clock()
	for cho in can do
		local n = dangHien[cho]
		if not n then
			dangHien[cho] = layNguoi(cho, tostring(cho:GetAttribute("Vai")))
		else
			cuDong(n, bay)
		end
	end
end

for _, p in CollectionService:GetTagged("CuaCuonDem") do
	themCuon(p)
end
CollectionService:GetInstanceAddedSignal("CuaCuonDem"):Connect(themCuon)
CollectionService:GetInstanceRemovedSignal("CuaCuonDem"):Connect(boCuon)

task.spawn(function()
	while true do
		local ok, loi = pcall(capNhat)
		if not ok then
			warn("[PhoBanHang] " .. tostring(loi))
		end
		task.wait(0.5)
	end
end)
