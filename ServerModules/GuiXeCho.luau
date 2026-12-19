--!strict
-- GuiXeCho (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 5.6 Phần 5b (#154, anh chốt 19/12)
-- Bãi gửi xe chợ Đồng Xuân + chắn xe ở cửa chợ ("muốn vào chợ thì phải gửi xe ở các cổng vào").
--   • Va chạm: người đang lái xe chuyển sang nhóm "NguoiLaiXe" → đụng tấm chắn vô hình (nhóm "ChanXe") ở mọi cửa chợ;
--     đi bộ (nhóm "NguoiChoi", GiamSat) thì đi xuyên qua. Xe gắn vào nhân vật (#82) nên đổi nhóm của nhân vật là đủ.
--   • Lỡ lên xe khi đang ở trong chợ (vd xe đang ở gara, bấm lên xe ngay trong chợ): cất xe về gara + bác bảo vệ nhắc.
--   • Gửi xe: xuống xe (xe đứng chân chống) trong vùng bãi (khối ẩn Tag "BaiGuiXe" trong Workspace/ChoDongXuanVung)
--     → trừ 3.000đ (anh chọn 19/12), đưa vé. MIỄN PHÍ khi đơn đang chạy chưa lấy hàng mà quán nằm trong chợ
--     (vào chợ lấy đơn). Không đủ tiền thì bác trông hộ, không trừ (không bao giờ làm kẹt người chơi).
--     Lên xe lại: trả vé, bác chào. Xuống xe lại trong cùng bãi trong vòng 60 giây thì không thu thêm.
--   • Đi xe vào bãi: bác chào mời gửi xe (mỗi bãi 2 phút / lần).
-- Remote ChoDongXuan (server → client, chỉ hiển thị): ("BaoVe", tenBaoVe, cau) bong bóng trên đầu bác ·
--   ("Ve", { ten, tien }) thông báo vé gửi xe. Client không gửi gì lên (không có OnServerEvent).
-- Attribute Player "VeGuiXe" = tên bãi đang gửi (nil = không gửi). Mọi số tiền server quyết định (Attribute GiaGuiXe
-- trên Model Workspace/ChoDongXuanVung, mặc định 3.000đ).

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerModules = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyService = require(ServerModules:WaitForChild("EconomyService")) :: any
local XeService = require(ServerModules:WaitForChild("XeService")) :: any
local OrderService = require(ServerModules:WaitForChild("OrderService")) :: any
local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any

local GuiXeCho = {}

local NHOM_DI_BO = "NguoiChoi" -- GiamSat đặt cho mọi khối nhân vật
local NHOM_LAI = "NguoiLaiXe"
local NHOM_CHAN = "ChanXe"
local GIA_MAC_DINH = 3000
local CHAO_LAI = 120 -- giây: bác chào mời lại cùng 1 người ở cùng 1 bãi
local GUI_LAI_MIEN = 60 -- giây: xuống xe lại trong cùng bãi trong khoảng này thì không thu thêm

local remote: RemoteEvent
type TT = { veLuc: number, veBai: string?, chao: { [string]: number }, keo: RBXScriptConnection? }
local tt: { [Player]: TT } = {}

local function vung(): Model?
	local v = workspace:FindFirstChild("ChoDongXuanVung")
	return if v and v:IsA("Model") then v else nil
end
local function giaGui(): number
	local v = vung()
	local g = v and v:GetAttribute("GiaGuiXe")
	return if typeof(g) == "number" then math.max(0, math.floor(g)) else GIA_MAC_DINH
end
local function trongKhoi(p: BasePart, vt: Vector3, them: number?): boolean
	local l = p.CFrame:PointToObjectSpace(vt)
	local n = p.Size / 2 + Vector3.one * (them or 0)
	return math.abs(l.X) <= n.X and math.abs(l.Y) <= n.Y and math.abs(l.Z) <= n.Z
end
local function baiTai(vt: Vector3): BasePart?
	for _, b in CollectionService:GetTagged("BaiGuiXe") do
		if b:IsA("BasePart") and trongKhoi(b, vt) then
			return b
		end
	end
	return nil
end
local function trongCho(vt: Vector3): boolean
	local v = vung()
	local k = v and v:FindFirstChild("TrongCho")
	return k ~= nil and k:IsA("BasePart") and trongKhoi(k, vt, -2)
end
local function hrp(player: Player): BasePart?
	local nv = player.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	return if h and h:IsA("BasePart") then h else nil
end
local function baoVeNoi(player: Player, tenBaoVe: any, nhom: string)
	local cau = CauThoai.Dien(CauThoai.Chon(CauThoai.BAO_VE[nhom]), { tien = DonVi.DinhDangTien(giaGui()) })
	remote:FireClient(player, "BaoVe", tostring(tenBaoVe), cau)
end

-- ===================== NHÓM VA CHẠM KHI LÁI / ĐI BỘ =====================
local function datNhom(player: Player, laiXe: boolean)
	local nv = player.Character
	if not nv then
		return
	end
	local nhom = if laiXe then NHOM_LAI else NHOM_DI_BO
	for _, d in nv:GetDescendants() do
		if d:IsA("BasePart") then
			d.CollisionGroup = nhom
		end
	end
end

-- ===================== GỬI XE / LẤY XE =====================
local function khiXuongXe(player: Player)
	local s = tt[player]
	if not s then
		return
	end
	task.wait(0.3) -- chờ XeService dựng xe đứng chân chống (Attribute XeDoCF)
	if player.Parent ~= Players then
		return
	end
	local cf = player:GetAttribute("XeDoCF")
	local h = hrp(player)
	local vt = if typeof(cf) == "CFrame" then cf.Position elseif h then h.Position else nil
	if not vt then
		return
	end
	local bai = baiTai(vt)
	if not bai then
		return
	end
	local tenBai = tostring(bai:GetAttribute("Ten") or "Bãi gửi xe")
	local bv = bai:GetAttribute("BaoVe")
	-- vừa lấy xe ra rồi gửi lại ngay trong cùng bãi: không thu thêm
	if s.veBai == bai.Name and os.clock() - s.veLuc < GUI_LAI_MIEN then
		player:SetAttribute("VeGuiXe", tenBai)
		return
	end
	s.veBai, s.veLuc = bai.Name, os.clock()
	player:SetAttribute("VeGuiXe", tenBai)
	-- vào chợ lấy đơn: miễn phí (anh chọn 19/12 "3.000đ, lấy đơn miễn phí")
	local quan = OrderService.QuanDangLay(player)
	if quan and trongCho(Vector3.new(quan.X, 6, quan.Y)) then
		baoVeNoi(player, bv, "GuiXeMienPhi")
		remote:FireClient(player, "Ve", { ten = tenBai, tien = 0 })
		return
	end
	local gia = giaGui()
	if gia > 0 and EconomyService.TruTien(player, gia, "Gửi xe chợ Đồng Xuân") then
		baoVeNoi(player, bv, "GuiXe")
		remote:FireClient(player, "Ve", { ten = tenBai, tien = gia })
	else
		baoVeNoi(player, bv, "KhongDuTien")
		remote:FireClient(player, "Ve", { ten = tenBai, tien = 0 })
	end
end

local function khiLenXe(player: Player)
	local s = tt[player]
	if not s then
		return
	end
	task.wait(0.2)
	local h = hrp(player)
	if not h or player.Parent ~= Players then
		return
	end
	-- lên xe ngay trong chợ (xe ở gara được dựng dưới chân): không cho, cất xe về gara
	if trongCho(h.Position) and XeService.DangLai(player) then
		XeService.CatXe(player)
		remote:FireClient(player, "BaoVe", "", CauThoai.Chon(CauThoai.BAO_VE.CamDiXe))
		return
	end
	local ve = player:GetAttribute("VeGuiXe")
	if ve ~= nil then
		player:SetAttribute("VeGuiXe", nil)
		local bai = baiTai(h.Position)
		if bai then
			baoVeNoi(player, bai:GetAttribute("BaoVe"), "TraXe")
		end
		s.veLuc = os.clock() -- tính mốc "gửi lại trong 60 giây" từ lúc lấy xe
	end
end

-- ===================== VÒNG 1 GIÂY: bác chào khi đi xe vào bãi =====================
local function vong()
	local bay = os.clock()
	for player, s in tt do
		if player:GetAttribute("DangLaiXe") ~= true then
			continue
		end
		local h = hrp(player)
		if not h then
			continue
		end
		local bai = baiTai(h.Position)
		if bai and bay >= (s.chao[bai.Name] or 0) and player:GetAttribute("VeGuiXe") == nil then
			s.chao[bai.Name] = bay + CHAO_LAI
			baoVeNoi(player, bai:GetAttribute("BaoVe"), "ChaoKhach")
		end
	end
end

local function vao(player: Player)
	local s: TT = { veLuc = 0, veBai = nil, chao = {}, keo = nil }
	tt[player] = s
	s.keo = player:GetAttributeChangedSignal("DangLaiXe"):Connect(function()
		local lai = player:GetAttribute("DangLaiXe") == true
		datNhom(player, lai)
		if lai then
			task.spawn(khiLenXe, player)
		else
			task.spawn(khiXuongXe, player)
		end
	end)
	player.CharacterAdded:Connect(function(nv: Model)
		-- nhân vật mới luôn đi bộ (GiamSat đặt nhóm NguoiChoi); đặt lại sau GiamSat cho chắc
		task.defer(function()
			if nv.Parent then
				datNhom(player, player:GetAttribute("DangLaiXe") == true)
			end
		end)
	end)
end

local daBatDau = false
function GuiXeCho.BatDau()
	if daBatDau then
		return
	end
	daBatDau = true
	for _, ten in { NHOM_DI_BO, NHOM_LAI, NHOM_CHAN } do
		pcall(function()
			PhysicsService:RegisterCollisionGroup(ten)
		end)
	end
	-- người lái xe đi xuyên người chơi khác như người đi bộ (GiamSat: người chơi không va chạm nhau)
	PhysicsService:CollisionGroupSetCollidable(NHOM_LAI, NHOM_LAI, false)
	PhysicsService:CollisionGroupSetCollidable(NHOM_LAI, NHOM_DI_BO, false)
	-- tấm chắn: chỉ chặn người đang lái xe
	PhysicsService:CollisionGroupSetCollidable(NHOM_CHAN, "Default", false)
	PhysicsService:CollisionGroupSetCollidable(NHOM_CHAN, NHOM_DI_BO, false)
	PhysicsService:CollisionGroupSetCollidable(NHOM_CHAN, NHOM_CHAN, false)
	PhysicsService:CollisionGroupSetCollidable(NHOM_CHAN, NHOM_LAI, true)

	local Remotes = ReplicatedStorage:WaitForChild("Remotes")
	local r = Remotes:FindFirstChild("ChoDongXuan")
	if not (r and r:IsA("RemoteEvent")) then
		local moi = Instance.new("RemoteEvent")
		moi.Name = "ChoDongXuan"
		moi.Parent = Remotes
		r = moi
	end
	remote = r :: RemoteEvent

	for _, p in Players:GetPlayers() do
		vao(p)
	end
	Players.PlayerAdded:Connect(vao)
	Players.PlayerRemoving:Connect(function(player: Player)
		local s = tt[player]
		if s and s.keo then
			s.keo:Disconnect()
		end
		tt[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			local ok, loi = pcall(vong)
			if not ok then
				warn("[GuiXeCho] " .. tostring(loi))
			end
		end
	end)
	if not vung() then
		warn("[GuiXeCho] chưa có Workspace/ChoDongXuanVung (chạy ChoDongXuan.Dung() trong Edit)")
	end
end

return GuiXeCho
