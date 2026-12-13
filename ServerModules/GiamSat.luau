--!strict
-- GiamSat (ModuleScript, ServerStorage/ServerModules) — chỉ server dùng — bước 3.13 Chống hack (#123)
--
-- 1) THEO DÕI DI CHUYỂN: mỗi 0,5 giây server đo vị trí nhân vật của mọi người chơi.
--    • Tốc độ ngang: đi bộ ≤ WalkSpeed × 1,3; trên xe ≤ tốc độ tối đa mẫu xe × 1,25.
--      Dùng "ngân sách quãng đường" (tích tối đa ~3 giây) để người mạng lag không bị bắt nhầm khi vị trí về dồn.
--    • Dịch chuyển: nhảy quá xa trong 1 lần đo (ngang hoặc vọt lên cao).
--    • Bay: lơ lửng cao hơn mặt đất / sàn > 12 studs mà không rơi xuống quá 3 giây.
--    Game tự đưa người đi (xuất hiện, hết lái thử…) thì gọi GiamSat.ChoPhepDichChuyen(player) để được miễn.
--
-- 2) XỬ LÝ THEO BẬC (điểm vi phạm tính trong 2 phút gần nhất):
--    • Mỗi lần vi phạm lúc đi bộ: kéo nhân vật về chỗ hợp lệ gần nhất (đang lái xe thì chỉ ghi điểm).
--    • ≥ 3 điểm: "đang bị nghi" 5 phút → đơn giao không được thưởng "giao nhanh".
--    • ≥ 8 điểm: mời ra khỏi server (không cấm vĩnh viễn: có thể là mạng yếu). Chủ game tự quyết sau khi xem log.
--    • Hồ sơ ghi lại: ViPham = { Tong, BiMoiRa, LanCuoi, LyDoCuoi }.
--
-- 3) GIỚI HẠN ĐƠN / TIỀN (OrderService gọi): tối đa 3 đơn giao xong mỗi phút, trần tiền công 60 phút gần nhất.
--
-- 4) CHỐNG PHÁ: người chơi không va chạm nhau (CollisionGroup "NguoiChoi") → không ai đứng chặn cửa phòng,
--    cầu thang, quầy hàng.
--
-- Studio được miễn theo dõi, để công cụ thử dịch chuyển dùng được (Sửa 11/12: chủ game trên server thật không còn được miễn).
-- Muốn thử chống hack trong Studio: đặt Attribute ServerStorage.GiamSatThu = true (bật lúc đang Play).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerModules = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi")) :: any
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local TacDuong = require(Shared:WaitForChild("TacDuong") :: ModuleScript) :: any -- 4.2 (#125)

local GiamSat = {}

-- ===================== CẤU HÌNH (cân lại ở 6.7) =====================
local CHU_KY = 0.5 -- giây giữa 2 lần đo
local HS_DI_BO = 1.3 -- đi bộ: cho nhanh hơn WalkSpeed 30%
local HS_XE = 1.25 -- xe: cho nhanh hơn tốc độ tối đa 25% (giống XeService)
local DI_BO_TOI_THIEU = 16 -- studs/s
local NGAN_SACH_GIAY = 3 -- tích tối đa quãng đường của 3 giây (lag gửi vị trí dồn)
local NGAN_SACH_THEM = 10 -- studs cộng thêm vào trần ngân sách
local DUNG_SAI = 4 -- studs vượt ngân sách mới tính
local DICH_CHUYEN_THEM = 30 -- vượt trần ngân sách + chừng này trong 1 lần đo = dịch chuyển
local VOT_LEN = 25 -- studs đi lên trong 1 lần đo = dịch chuyển lên cao
local BAY_CAO = 12 -- studs trên mặt đất / sàn
local BAY_GIAY = 3 -- lơ lửng quá chừng này giây = bay
local MIEN_MAC_DINH = 5 -- giây miễn sau khi game tự đưa người đi / xuất hiện

local CUA_SO_DIEM = 120 -- giây: chỉ tính điểm vi phạm trong 2 phút gần nhất
local DIEM_NGHI = 3
local DIEM_MOI_RA = 8
local NGHI_GIAY = 300 -- bị nghi thì 5 phút không có thưởng giao nhanh
local DIEM_LOAI = { TocDo = 1, DichChuyen = 2, Bay = 2, DonQuaNhanh = 2 }
local TEN_LOAI = { TocDo = "chạy quá nhanh", DichChuyen = "dịch chuyển", Bay = "bay", DonQuaNhanh = "giao đơn quá nhanh" }

local DON_MOI_PHUT = 3 -- tối đa đơn giao xong trong 60 giây
local TRAN_TIEN_GIO = 4000000 -- đ tiền công trong 60 phút gần nhất (≈ 2 × xe ga tốt nhất Bản 1.0, có hệ số cao điểm / mưa)

local NHOM_VA_CHAM = "NguoiChoi"
local CAU_MOI_RA = "ShipStory: kết nối của bạn có dấu hiệu di chuyển bất thường nên đã bị tách khỏi phòng. Vào lại game để chơi tiếp nhé!"

-- ===================== TRẠNG THÁI (chỉ trong bộ nhớ) =====================
type TheoDoi = {
	viTriCu: Vector3?,
	tCu: number,
	hopLe: CFrame?, -- vị trí hợp lệ gần nhất (để kéo về)
	nganSach: number,
	mienDen: number,
	lolung: number, -- số giây đang lơ lửng
	yCu: number,
	diem: { { t: number, d: number } },
	nghiDen: number,
	don: { number }, -- thời điểm giao xong các đơn gần đây
	donPhatLuc: number, -- sửa 13/12: lần cuối bị +điểm vì giao quá nhanh (mỗi 60 giây chỉ phạt 1 lần)
	daMoiRa: boolean,
	vuotTacDem: number, -- số lần đo liền nhau chạy nhanh hơn 1,5 × giới hạn tắc
	vuotTacLuc: number, -- lần cuối bị ghi "chạy quá nhanh trong đoạn tắc" (os.clock)
	vuotTacBao: number,
}
local ds: { [Player]: TheoDoi } = {}
-- Sửa 11/12 (soát lại): tiền công 60 phút lưu theo UserId (không theo đối tượng Player) → thoát vào lại cùng server
-- không reset trần; không xoá khi rời, chỉ dọn mốc quá 60 phút (lúc đọc + mỗi phút trong vòng đo)
local tienTheoId: { [number]: { { t: number, so: number } } } = {}
-- Sửa 11/12 (soát lại): giữ kết nối CharacterAdded theo người để ngắt khi rời
local ketNoiNhanVat: { [Player]: RBXScriptConnection } = {}

-- có theo dõi người này không (chủ game / Studio được miễn, trừ khi bật GiamSatThu để thử)
local function canTheoDoi(player: Player): boolean
	if ServerStorage:GetAttribute("GiamSatThu") == true then
		return true
	end
	-- Sửa 11/12 (soát lại): công cụ thử giờ chỉ có trong Studio → chủ game trên server thật cũng bị theo dõi như mọi người
	return not RunService:IsStudio()
end

local function layTheoDoi(player: Player): TheoDoi
	local t = ds[player]
	if not t then
		t = {
			viTriCu = nil, tCu = 0, hopLe = nil, nganSach = 0, mienDen = 0, lolung = 0, yCu = 0,
			diem = {}, nghiDen = 0, don = {}, donPhatLuc = -math.huge, daMoiRa = false, vuotTacDem = 0, vuotTacLuc = -1, vuotTacBao = 0,
		}
		ds[player] = t
	end
	return t
end

local function tongDiem(t: TheoDoi, bay: number): number
	local tong = 0
	local con = {}
	for _, d in t.diem do
		if bay - d.t <= CUA_SO_DIEM then
			tong += d.d
			table.insert(con, d)
		end
	end
	t.diem = con
	return tong
end

local function ghiHoSo(player: Player, loai: string, moiRa: boolean)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	local vp = du.ViPham
	if typeof(vp) ~= "table" then
		vp = { Tong = 0, BiMoiRa = 0, LanCuoi = 0, LyDoCuoi = "" }
		du.ViPham = vp
	end
	vp.Tong = (vp.Tong or 0) + 1
	vp.LanCuoi = os.time()
	vp.LyDoCuoi = loai
	if moiRa then
		vp.BiMoiRa = (vp.BiMoiRa or 0) + 1
		DuLieuNguoiChoi.LuuNgay(player)
	end
end

-- ghi 1 lần vi phạm; trả về true nếu người chơi vừa bị mời ra
local function viPham(player: Player, loai: string, chiTiet: string): boolean
	local t = layTheoDoi(player)
	local bay = os.clock()
	table.insert(t.diem, { t = bay, d = DIEM_LOAI[loai] or 1 })
	local tong = tongDiem(t, bay)
	warn(string.format("[GiamSat] %s (%d) %s: %s · điểm 2 phút: %d", player.Name, player.UserId, TEN_LOAI[loai] or loai, chiTiet, tong))
	if tong >= DIEM_NGHI then
		t.nghiDen = bay + NGHI_GIAY
		player:SetAttribute("BiNghi", true) -- client có thể hiện nhắc nhẹ; server mới là bên quyết định
	end
	local moiRa = tong >= DIEM_MOI_RA and not t.daMoiRa
	ghiHoSo(player, loai, moiRa)
	if moiRa then
		t.daMoiRa = true
		warn(string.format("[GiamSat] Mời %s (%d) ra khỏi phòng (%d điểm trong 2 phút)", player.Name, player.UserId, tong))
		task.defer(function()
			if player.Parent == Players then
				player:Kick(CAU_MOI_RA)
			end
		end)
	end
	return moiRa
end

-- tốc độ ngang tối đa cho phép (studs/s) lúc này
local function tocDoChoPhep(player: Player, hum: Humanoid?): number
	if player:GetAttribute("DangLaiXe") == true then
		local ts = ThongSoXe.Lay(player:GetAttribute("XeMau"))
		local kmh = if ts then ts.maxKmh else 80
		return kmh / 1.008 * HS_XE
	end
	local ws = if hum then hum.WalkSpeed else DI_BO_TOI_THIEU
	return math.max(ws, DI_BO_TOI_THIEU) * HS_DI_BO
end

-- ===================== DÒ MẶT ĐẤT (cho phần "bay") =====================
local thamSoTia = RaycastParams.new()
thamSoTia.FilterType = Enum.RaycastFilterType.Exclude
thamSoTia.IgnoreWater = false

local function doCaoTrenDat(viTri: Vector3): number
	local loai: { Instance } = {}
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(loai, p.Character)
		end
	end
	local xeDo = workspace:FindFirstChild("XeDo")
	if xeDo then
		table.insert(loai, xeDo)
	end
	thamSoTia.FilterDescendantsInstances = loai
	local kq = workspace:Raycast(viTri, Vector3.new(0, -(BAY_CAO + 8), 0), thamSoTia)
	return if kq then viTri.Y - kq.Position.Y else math.huge
end

-- ===================== ĐO 1 NGƯỜI =====================
local function doMotNguoi(player: Player, bay: number)
	local t = layTheoDoi(player)
	local nv = player.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	if not (hrp and hrp:IsA("BasePart") and hum) or hum.Health <= 0 or t.daMoiRa then
		t.viTriCu = nil
		return
	end
	local p = hrp.Position
	local cu = t.viTriCu
	local dt = bay - t.tCu
	t.viTriCu, t.tCu = p, bay
	-- vừa xuất hiện / game vừa đưa đi / không theo dõi người này: chỉ lấy mốc mới
	if not cu or bay < t.mienDen or dt <= 0 or dt > 3 or not canTheoDoi(player) then
		t.hopLe = hrp.CFrame
		t.nganSach = 0
		t.lolung = 0
		t.yCu = p.Y
		return
	end

	local tocDo = tocDoChoPhep(player, hum)
	local tran = tocDo * NGAN_SACH_GIAY + NGAN_SACH_THEM
	local ngang = Vector3.new(p.X - cu.X, 0, p.Z - cu.Z).Magnitude
	local loai: string? = nil
	local chiTiet = ""

	-- 1) dịch chuyển (ngang hoặc vọt lên cao)
	if ngang > tran + DICH_CHUYEN_THEM then
		loai, chiTiet = "DichChuyen", string.format("%.0f studs / %.1f s (tối đa %.0f)", ngang, dt, tran)
	elseif p.Y - cu.Y > VOT_LEN then
		loai, chiTiet = "DichChuyen", string.format("vọt lên %.0f studs / %.1f s", p.Y - cu.Y, dt)
	else
		-- 2) tốc độ: ngân sách quãng đường
		t.nganSach = math.min(t.nganSach + tocDo * dt, tran) - ngang
		if t.nganSach < -DUNG_SAI then
			loai, chiTiet = "TocDo", string.format("%.0f studs/s (tối đa %.0f)", ngang / dt, tocDo)
			t.nganSach = 0
		elseif t.nganSach < 0 then
			t.nganSach = 0
		end
	end

	-- 3) bay: cao hơn mặt đất mà không rơi xuống
	if not loai then
		local cao = doCaoTrenDat(p)
		if cao > BAY_CAO and p.Y >= t.yCu - 1 then
			t.lolung += dt
			if t.lolung > BAY_GIAY then
				loai, chiTiet = "Bay", string.format("lơ lửng %.1f s, cao ≥ %.0f studs", t.lolung, math.min(cao, BAY_CAO + 8))
				t.lolung = 0
			end
		else
			t.lolung = 0
		end
	end
	t.yCu = p.Y

	-- 4.2 (#125): đang lái trong đoạn tắc mà nhanh hơn 1,5 × giới hạn tắc (2 lần đo liền) → mất thưởng giao nhanh của đơn,
	-- ghi log; KHÔNG tính điểm vi phạm (tránh bắt nhầm người mạng lag)
	if player:GetAttribute("DangLaiXe") == true then
		local muc = TacDuong.MucTai(p, hrp.CFrame.LookVector)
		local ts = ThongSoXe.Lay(player:GetAttribute("XeMau"))
		local tran = TacDuong.TranKmh(muc, if ts then ts.lach else 1)
		if tran and ngang / dt > tran / 1.008 * 1.5 + 2 then
			t.vuotTacDem += 1
			if t.vuotTacDem >= 2 then
				t.vuotTacLuc = bay
				if bay - t.vuotTacBao > 30 then
					t.vuotTacBao = bay
					warn(string.format("[GiamSat] %s (%d) chạy %.0f studs/s trong đoạn %s (giới hạn %.0f km/h) · không tính giao nhanh",
						player.Name, player.UserId, ngang / dt, TacDuong.TEN[muc], tran))
				end
			end
		else
			t.vuotTacDem = 0
		end
	end

	if not loai then
		t.hopLe = hrp.CFrame
		return
	end
	local biMoiRa = viPham(player, loai, chiTiet)
	-- kéo về chỗ hợp lệ (chỉ lúc đi bộ: lúc lái, xe do máy người chơi đặt nên chỉ ghi điểm)
	if not biMoiRa and t.hopLe and player:GetAttribute("DangLaiXe") ~= true then
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = t.hopLe
		t.viTriCu = t.hopLe.Position
		t.mienDen = bay + 1 -- chờ máy người chơi nhận vị trí mới
	end
end

-- ===================== VA CHẠM GIỮA NGƯỜI CHƠI =====================
local function datNhom(phan: Instance)
	if phan:IsA("BasePart") then
		phan.CollisionGroup = NHOM_VA_CHAM
	end
end

local function khiCoNhanVat(player: Player, nv: Model)
	GiamSat.ChoPhepDichChuyen(player, MIEN_MAC_DINH)
	for _, d in nv:GetDescendants() do
		datNhom(d)
	end
	nv.DescendantAdded:Connect(datNhom) -- tự ngắt khi nhân vật bị xóa
end

-- ===================== API =====================
-- Game tự đưa người chơi đi (hết lái thử, công cụ thử…): miễn kiểm tra trong `giay` giây
function GiamSat.ChoPhepDichChuyen(player: Player, giay: number?)
	local t = layTheoDoi(player)
	t.mienDen = math.max(t.mienDen, os.clock() + (giay or MIEN_MAC_DINH))
	t.viTriCu = nil
end

-- Đang bị nghi (≥ 3 điểm trong 2 phút) → không thưởng "giao nhanh"
function GiamSat.DangNghi(player: Player): boolean
	local t = ds[player]
	return t ~= nil and os.clock() < t.nghiDen
end

-- 4.2 (#125): từ lúc `tu` (os.clock) tới giờ có chạy quá nhanh trong đoạn tắc không → không tính "giao nhanh"
function GiamSat.VuotTacTu(player: Player, tu: number): boolean
	local t = ds[player]
	return t ~= nil and t.vuotTacLuc >= tu
end

-- OrderService gọi trước khi chốt giao đơn: tối đa DON_MOI_PHUT đơn / 60 giây
function GiamSat.DuocGiaoDon(player: Player): boolean
	local t = layTheoDoi(player)
	local bay = os.clock()
	local con = {}
	for _, tg in t.don do
		if bay - tg < 60 then
			table.insert(con, tg)
		end
	end
	t.don = con
	if #con >= DON_MOI_PHUT then
		-- Sửa 13/12 (🟡): client gửi lại nhiều lần trong cùng cửa sổ 60 giây thì chỉ +điểm vi phạm 1 lần (tránh kick oan);
		-- đơn vẫn bị từ chối như cũ
		if bay - t.donPhatLuc >= 60 then
			t.donPhatLuc = bay
			viPham(player, "DonQuaNhanh", string.format("%d đơn trong 60 giây", #con + 1))
		end
		return false
	end
	table.insert(con, bay)
	return true
end

-- Sửa 11/12 (soát lại): tách làm 2 bước — DuocTraTien chỉ KIỂM TRA, GhiTraTien chỉ GHI sau khi CongTien thành công
-- (trước đây ghi vào bộ đếm ngay cả khi cộng tiền thất bại)
local function tienTrongGio(userId: number, bay: number): ({ { t: number, so: number } }, number)
	local tong = 0
	local con = {}
	local cu = tienTheoId[userId]
	if not cu then
		return {}, 0
	end
	for _, m in cu do
		if bay - m.t < 3600 then
			tong += m.so
			table.insert(con, m)
		end
	end
	tienTheoId[userId] = if #con > 0 then con else nil
	return con, tong
end

-- OrderService gọi trước khi trả tiền công: còn dưới trần 60 phút thì cho trả (chưa ghi)
function GiamSat.DuocTraTien(player: Player, so: number): boolean
	local _, tong = tienTrongGio(player.UserId, os.clock())
	if tong + so > TRAN_TIEN_GIO then
		warn(string.format("[GiamSat] %s (%d) vượt trần tiền công 60 phút: %d + %d > %d · đơn này không trả tiền",
			player.Name, player.UserId, tong, so, TRAN_TIEN_GIO))
		return false
	end
	return true
end

-- OrderService gọi SAU KHI EconomyService.CongTien trả true: ghi số tiền vào trần 60 phút
function GiamSat.GhiTraTien(player: Player, so: number)
	if so <= 0 then
		return
	end
	local bay = os.clock()
	local con = tienTrongGio(player.UserId, bay)
	table.insert(con, { t = bay, so = so })
	tienTheoId[player.UserId] = con
end

-- Công cụ thử trong Studio: xem trạng thái
function GiamSat._TrangThai(player: Player): string
	local t = layTheoDoi(player)
	return string.format("điểm 2 phút %d · nghi %s · đơn/60s %d · lơ lửng %.1fs · ngân sách %.0f · theo dõi %s",
		tongDiem(t, os.clock()), tostring(GiamSat.DangNghi(player)), #t.don, t.lolung, t.nganSach, tostring(canTheoDoi(player)))
end

local daBatDau = false
function GiamSat.BatDau()
	if daBatDau then
		return
	end
	daBatDau = true
	-- nhóm va chạm: người chơi đi xuyên qua nhau
	pcall(function()
		PhysicsService:RegisterCollisionGroup(NHOM_VA_CHAM)
	end)
	PhysicsService:CollisionGroupSetCollidable(NHOM_VA_CHAM, NHOM_VA_CHAM, false)

	local function vao(player: Player)
		layTheoDoi(player)
		if player.Character then
			khiCoNhanVat(player, player.Character)
		end
		-- Sửa 11/12 (soát lại): lưu kết nối để Disconnect khi rời (không dựa vào việc engine tự huỷ Player)
		local cu = ketNoiNhanVat[player]
		if cu then
			cu:Disconnect()
		end
		ketNoiNhanVat[player] = player.CharacterAdded:Connect(function(nv)
			khiCoNhanVat(player, nv)
		end)
	end
	for _, p in Players:GetPlayers() do
		task.spawn(vao, p)
	end
	Players.PlayerAdded:Connect(vao)
	Players.PlayerRemoving:Connect(function(player)
		ds[player] = nil
		local kn = ketNoiNhanVat[player]
		if kn then
			kn:Disconnect()
			ketNoiNhanVat[player] = nil
		end
	end)

	-- Remote 1 chiều (server → máy người chơi): người hack gửi ngược lên thì bỏ qua, tránh Output đầy lỗi "queue exhausted"
	task.spawn(function()
		local Remotes = ReplicatedStorage:WaitForChild("Remotes")
		for _, ten in { "DonThongBao", "XeThongBao" } do
			local r = Remotes:WaitForChild(ten, 30)
			if r and r:IsA("RemoteEvent") then
				r.OnServerEvent:Connect(function() end)
			end
		end
	end)

	-- CHỈ TRONG STUDIO: _GiamSat:Invoke("TrangThai" | "ThuDon" | "ThuTien", userId, so?) để thử bằng công cụ
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_GiamSat"
		bf.OnInvoke = function(lenh: string, userId: number, so: number?): any
			local player = Players:GetPlayerByUserId(userId)
			if not player then
				return "không thấy người chơi"
			end
			if lenh == "ThuDon" then
				return GiamSat.DuocGiaoDon(player)
			elseif lenh == "ThuTien" then
				-- Sửa 11/12 (soát lại): thử như OrderService — kiểm tra rồi ghi
				local duoc = GiamSat.DuocTraTien(player, so or 0)
				if duoc then
					GiamSat.GhiTraTien(player, so or 0)
				end
				return duoc
			end
			return GiamSat._TrangThai(player)
		end
		bf.Parent = ServerStorage
	end

	-- vòng đo: mỗi CHU_KY giây đo tất cả (vài chục phép tính + 1 tia / người: nhẹ cho server 20 người)
	task.spawn(function()
		local lanDonTien = 0
		while true do
			task.wait(CHU_KY)
			local bay = os.clock()
			-- Sửa 11/12 (soát lại): mỗi ~60 giây dọn mốc tiền công quá 60 phút của người đã rời
			lanDonTien += 1
			if lanDonTien >= 120 then
				lanDonTien = 0
				for id in tienTheoId do
					tienTrongGio(id, bay)
				end
			end
			for _, p in Players:GetPlayers() do
				local ok, loi = pcall(doMotNguoi, p, bay)
				if not ok then
					warn("[GiamSat] lỗi khi đo " .. p.Name .. ": " .. tostring(loi))
				end
			end
			-- bỏ cờ "bị nghi" khi hết hạn
			for p, t in ds do
				if t.nghiDen > 0 and bay >= t.nghiDen and p:GetAttribute("BiNghi") then
					p:SetAttribute("BiNghi", nil)
				end
			end
		end
	end)
end

return GiamSat
