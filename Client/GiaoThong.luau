--!strict
-- GiaoThong (ModuleScript, StarterPlayerScripts/Client) — chỉ chạy trên máy người chơi — bước 4.2 (#125)
-- 1) Giới hạn tốc độ xe theo mức tắc tại chỗ đang chạy (Shared/TacDuong) × hệ số lách của mẫu xe → GD.tranTac (studs/s).
--    Server cũng kiểm tra (GiamSat): chạy nhanh hơn 1,5 lần giới hạn tắc thì mất thưởng "giao nhanh".
-- 2) Dòng xe NPC (khối thô, chỉ máy mình thấy, không va chạm; mô hình đẹp thay ở 5.8) — xem mục "DÒNG XE NPC":
--    • đường nào cũng có xe chạy theo giờ; xe tự chạy kiểu bám xe trước, sinh / cất ở chỗ khuất tầm nhìn;
--      tắc càng nặng càng nhiều xe (Tắc cứng 4–6 xe một hàng ngang); xe máy 30 / 50 / 80 chiếc theo Hiệu ứng;
--    • 3 dáng xe máy (xe số, xe ga, xe đạp), có xe chở 2 người / chở hàng; thêm ô tô con + xe buýt nhỏ trên đường rộng;
--    • dòng xe nhích từng đợt (đợt "đi" chạy từ đầu hàng ra sau), dừng đèn đỏ trước vạch dừng, đi tiếp sang phố sau;
--      lúc dừng người lái chống chân, xe hơi nghiêng; lúc chạy lắc lư nhẹ;
--    • đèn pha / đèn hậu Neon (bật từ chạng vạng hoặc khi mưa), đèn hậu sáng bừng khi phanh;
--    • còi dày dần theo mức tắc (có "bíp bíp"), khói ống pô mờ, tiếng ồn dòng xe to dần khi vào đoạn tắc;
--    • xe máy NPC lách sang bên khi xe mình đi sát.
-- 3) Va chạm mềm giữa xe người chơi (#123): sắp chạm xe / người khác phía trước thì xe tự phanh, dừng sát; không đẩy được ai.
--    Bị chặn đứng yên quá 2 giây thì đi xuyên người đó; chỗ hẹp (ngõ, trước điểm chức năng, nhà trọ) luôn đi xuyên → GD.tranVaCham.
-- 4) Nhãn nhỏ trên đồng hồ tốc độ khi đang trong đoạn tắc: "🔴 Tắc · tối đa 16 km/h · 🚚 Xe tải đỗ bốc hàng".
-- 5) 4.3 (#126): sự cố giao thông — xe NPC không vào phố bị chặn, lách qua xe chết máy / sạp chợ (ô tô đứng chờ),
--    xe đạp lội chỗ ngập chậm thêm 20%; "📻 Đài Giao thông Phố" báo sự cố mới bằng 1 dòng chữ.
-- 6) 5.7 (#155): Đài có GIỌNG ĐỌC (giọng máy, Client/AmThanhNhom.DocDai): bản tin mới mở bằng nhạc hiệu + lời chào, đọc tin
--    sự cố có tên phố, kết bằng 1 câu chúc; thêm tin "trời đang mưa" / "vào giờ cao điểm" lúc vừa bắt đầu. Âm còi NPC, tiếng
--    dòng xe, lội nước vào nhóm âm lượng (Cài đặt).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TacDuong = require(Shared:WaitForChild("TacDuong") :: ModuleScript) :: any
local TimDuong = require(Shared:WaitForChild("TimDuong") :: ModuleScript) :: any
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local VachDung = require(Shared:WaitForChild("VachDungKhu1") :: ModuleScript) :: any -- sửa 13/12: chỗ dừng đèn đỏ theo đúng vạch sơn từng nhánh
local DuongNPC = require(Shared:WaitForChild("DuongNPCKhu1") :: ModuleScript) :: any -- sửa 13/12: đường tâm đã bo cong (khỏi lấn bó vỉa ở khúc cua)
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local DenTinHieu = require(Shared:WaitForChild("DenTinHieu") :: ModuleScript) :: any
local DiemKhu1 = require(Shared:WaitForChild("DiemKhu1") :: ModuleScript) :: any
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any
local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any -- 5.1: câu Đài Giao thông Phố
local AmThanhChung = require(Shared:WaitForChild("AmThanhChung") :: ModuleScript) :: any -- 5.7 (#155): mẩu giọng Đài
local GiongDocDoan = require(Shared:WaitForChild("GiongDocDoan") :: ModuleScript) :: any -- 5.7: số thứ tự tên phố có giọng
local AmThanhNhom = require(script.Parent:WaitForChild("AmThanhNhom") :: ModuleScript) :: any -- 5.7: nhóm âm lượng + giọng Đài

local nguoiChoi = Players.LocalPlayer
local GiaoThong = {}

-- ===================== CẤU HÌNH (cân lại khi đo FPS ở 6.5) =====================
local SO_NPC = { Thap = 25, Vua = 50, Cao = 80 } -- xe máy NPC -- Sửa 11/12 (soát lại): Thấp 30 → 25 cho vừa ngân sách điện thoại (~25 xe)
local SO_OTO = { Thap = 2, Vua = 5, Cao = 8 } -- ô tô con
local SO_BUYT = { Thap = 0, Vua = 1, Cao = 2 } -- xe buýt nhỏ
local BAN_KINH_NPC = 260 -- studs ≈ 73 m quanh camera (phía sau camera tính xa gấp 2,5)
local HANG = 7.2 -- studs giữa 2 hàng xe máy (~2 m)
local COT = 2.9 -- studs giữa 2 xe máy đứng cạnh nhau (~0,8 m)
local MAU_XE = { Color3.fromRGB(200, 60, 50), Color3.fromRGB(40, 80, 160), Color3.fromRGB(235, 235, 230), Color3.fromRGB(35, 35, 40),
	Color3.fromRGB(150, 150, 155), Color3.fromRGB(60, 140, 90), Color3.fromRGB(210, 170, 60) }
local MAU_AO = { Color3.fromRGB(70, 90, 140), Color3.fromRGB(150, 60, 60), Color3.fromRGB(60, 110, 70), Color3.fromRGB(210, 190, 150),
	Color3.fromRGB(110, 110, 120), Color3.fromRGB(200, 120, 60) }
local AM_COI = "rbxassetid://9120383440" -- còi xe máy (Pro Sound Effects, đối tác của Roblox; dùng chung với còi xe người chơi #84)
-- tiếng ồn dòng xe: "Traffic, Moderately Busy, Honks" và dự phòng (Pro Sound Effects, dùng miễn phí trên Roblox)
local AM_DONG_XE = { "rbxassetid://9112887850", "rbxassetid://9112888010", "rbxassetid://9112794617" }
local CHAN_SAU = 2 -- giây bị chặn đứng yên thì được đi xuyên (#123)

type NgCanh = { gui: ScreenGui, GD: any }
local nc: NgCanh? = nil

-- ===================== GIỚI HẠN TỐC ĐỘ THEO TẮC + NHÃN =====================
local nhan: TextLabel? = nil
local function taoNhan(gui: ScreenGui)
	local t = Instance.new("TextLabel")
	t.Name = "NhanTac"
	t.AnchorPoint = Vector2.new(0.5, 1)
	t.Position = UDim2.new(0.5, 0, 1, -150)
	t.Size = UDim2.fromOffset(0, 24)
	t.AutomaticSize = Enum.AutomaticSize.X
	t.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
	t.BackgroundTransparency = 0.25
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextSize = 13
	t.Visible = false
	t.Parent = gui
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(0, 12)
	bo.Parent = t
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	dem.Parent = t
	nhan = t
end

local ICON_MUC = { [1] = "🟡", [2] = "🔴", [3] = "🟤" }
local function lyDoGan(p: Vector3): string
	local tot, kc = nil :: any, 420
	for _, n in TacDuong.DiemNghen() do
		local d = (Vector2.new(n.x, n.z) - Vector2.new(p.X, p.Z)).Magnitude
		if d < kc then
			tot, kc = n, d
		end
	end
	if not tot then
		return ""
	end
	return " · " .. (TacDuong.ICON_NGHEN[tot.loai] or "") .. " " .. (TacDuong.TEN_NGHEN[tot.loai] or "") .. " (" .. tot.ten .. ")"
end

local function capNhatTran()
	local c = nc
	if not c then
		return
	end
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
	if nguoiChoi:GetAttribute("DangLaiXe") ~= true or not (hrp and hrp:IsA("BasePart")) then
		c.GD.tranTac = nil
		if nhan then
			nhan.Visible = false
		end
		return
	end
	local muc = TacDuong.MucTai(hrp.Position, hrp.CFrame.LookVector)
	local ts = ThongSoXe.Lay(nguoiChoi:GetAttribute("XeMau"))
	local kmh = TacDuong.TranKmh(muc, if ts then ts.lach else 1)
	-- 4.3 (#126): đường ngập — xe đạp lội nước chậm thêm 20%
	if kmh and ts and ts.khung == "XeDap" then
		for _, n in TacDuong.DiemNghen() do
			if n.loai == "Ngap" and (Vector2.new(n.x, n.z) - Vector2.new(hrp.Position.X, hrp.Position.Z)).Magnitude < 50 then
				kmh *= 0.8
				break
			end
		end
	end
	c.GD.tranTac = if kmh then DonVi.KmhSangStudsGiay(kmh) else nil
	if nhan then
		nhan.Visible = kmh ~= nil
		if kmh then
			nhan.Text = string.format("%s %s · tối đa %d km/h%s", ICON_MUC[muc] or "", TacDuong.TEN[muc], math.floor(kmh + 0.5), lyDoGan(hrp.Position))
		end
	end
end

-- ===================== ĐÈN TÍN HIỆU (cho xe NPC dừng đèn đỏ) =====================
type MatDen = { pha: number, nhin: Vector2, cot: Instance }
local matTheoNut: { [number]: { MatDen } } = {}
local function napDen()
	table.clear(matTheoNut)
	local khu = workspace:FindFirstChild("Khu1")
	local f = khu and khu:FindFirstChild("DenTinHieu")
	if not f then
		return
	end
	for _, cot in f:GetChildren() do
		local n = cot:GetAttribute("Nut")
		if typeof(n) == "number" then
			for _, mat in cot:GetChildren() do
				if mat.Name == "MatDen" and mat:IsA("Model") then
					-- Sửa 11/12 (soát lại): hướng mặt đèn đọc từ part "HopDen" (hợp đồng #3). Model MatDen không có
					-- PrimaryPart nên GetPivot() có thể trả trục thế giới cho MỌI mặt → NPC dừng / chạy sai đèn.
					local hop = mat:FindFirstChild("HopDen")
					local lv = if hop and hop:IsA("BasePart") then hop.CFrame.LookVector else mat:GetPivot().LookVector
					matTheoNut[n] = matTheoNut[n] or {}
					table.insert(matTheoNut[n], { pha = (mat:GetAttribute("Pha") :: number?) or 1, nhin = Vector2.new(lv.X, lv.Z), cot = cot })
				end
			end
		end
	end
end

-- đèn của hướng đi `huong` (đang tiến vào nút n) có đỏ / vàng không
local function denDo(n: number, huong: Vector2): boolean
	local ds = matTheoNut[n]
	if not ds then
		return false
	end
	local tot, diem = nil :: MatDen?, -2
	for _, m in ds do
		local d = m.nhin:Dot(-huong) -- mặt đèn nhìn về phía xe đang tới
		if d > diem then
			tot, diem = m, d
		end
	end
	if not tot or diem < 0.5 then
		return false
	end
	local cot = tot.cot
	local mau = DenTinHieu.TrangThai(tot.pha, (cot:GetAttribute("XanhPha1") :: number?) or 20, (cot:GetAttribute("XanhPha2") :: number?) or 14,
		(cot:GetAttribute("LechNhip") :: number?) or 0, workspace:GetServerTimeNow())
	return mau ~= "Xanh"
end

-- ===================== DỮ LIỆU ĐƯỜNG =====================
local doanCuaNut: { [number]: { number } } = {}
local rongNut: { [number]: number } = {} -- bề rộng đường lớn nhất ở nút (để biết vạch dừng)
for i, d in BanDo.doan do
	for _, n in { d[1], d[2] } do
		doanCuaNut[n] = doanCuaNut[n] or {}
		table.insert(doanCuaNut[n], i)
		rongNut[n] = math.max(rongNut[n] or 0, d[7] or 20)
	end
end

-- sửa 13/12: chỗ mũi xe dừng chờ đèn đỏ khi đi trên đoạn `doan` vào nút `nut` (studs tính từ tâm nút):
-- đúng vạch dừng sơn (Shared/VachDungKhu1); nhánh không có vạch sơn thì giữ cách cũ rongNut/2 + 3
local function vachCua(nut: number, doan: number): number
	local vn = VachDung.dung[nut]
	return (vn and vn[doan]) or (rongNut[nut] or 20) / 2 + 3
end

local function doDai(doan: number): number
	local tl = TimDuong.TichLuyDoan[doan]
	return tl[#tl]
end

-- sửa 13/12 (soát vỉa hè): đoạn có polyline thô lệch khỏi mặt đường vẽ (khúc cua đã bo) → xe đi theo đường tâm thật (Shared/DuongNPCKhu1)
local congDiem: { [number]: { Vector2 } } = {}
local congTL: { [number]: { number } } = {}
for i, dv in DuongNPC :: { [number]: { number } } do
	local ds: { Vector2 } = {}
	for k = 1, #dv - 1, 2 do
		table.insert(ds, Vector2.new(dv[k], dv[k + 1]))
	end
	local tl = { 0 }
	for k = 2, #ds do
		tl[k] = tl[k - 1] + (ds[k] - ds[k - 1]).Magnitude
	end
	if #ds >= 2 and tl[#tl] > 0 then
		congDiem[i], congTL[i] = ds, tl
	end
end

local function diemTai(doan: number, s: number): (Vector2, Vector2)
	local ds, tl = congDiem[doan], congTL[doan]
	if ds then
		-- s đo theo BanDo (thô) → đổi sang độ dài trên đường cong; hàm mượt giữ đúng khoảng cách ở 2 đầu đoạn (vạch dừng, nút)
		local tlTho = TimDuong.TichLuyDoan[doan]
		local Lr, Lc = tlTho[#tlTho], tl[#tl]
		local t = math.clamp(s / Lr, 0, 1)
		s = math.clamp(s + (Lc - Lr) * t * t * (3 - 2 * t), 0, Lc)
	else
		ds, tl = TimDuong.DiemDoan[doan], TimDuong.TichLuyDoan[doan]
	end
	for k = 1, #ds - 1 do
		if s <= tl[k + 1] or k == #ds - 1 then
			local L = tl[k + 1] - tl[k]
			local h = if L > 0 then (ds[k + 1] - ds[k]) / L else Vector2.new(1, 0)
			return ds[k] + h * math.clamp(s - tl[k], 0, L), h
		end
	end
	return ds[1], Vector2.new(1, 0)
end

-- sửa 13/12: đoạn có dải vỉa hè lấn vào lề PHẢI lòng đường (HinhDuongKhu1): xe NPC không đi quá mức này (studs tính từ tim đường).
-- Đoạn 11 = đường lớn chạy dọc ngõ Hàng Muối (Mặt Sau): dải vỉa hè giữa ngõ và đường cách tim đường ≥ 12,85.
-- Bổ sung 13/12 (soát cả bản đồ): 296 (góc bo Hàng Mắm), 331 + 383 (đảo giao thông nhỏ), 367 (ngõ Hàng Muối ra lối hạ bó vỉa).
local LAN_PHAI_TOI_DA: { [number]: number } = { [11] = 11.8, [296] = 19.1, [331] = 19.4, [383] = 9.8, [367] = 2.4 }
-- đường 1 chiều: mép TRÁI làn không vượt quá mức này (lệch so với tim, âm = bên trái). 353 = đầu góc vát gần ngã Hàng Mắm.
local LAN_TRAI_TOI_THIEU: { [number]: number } = { [353] = -20.55 }

-- bề ngang làn theo chiều đi (lệch sang PHẢI so với tim đường là dương). Đường 2 chiều: nửa bên phải; 1 chiều: cả lòng đường
local function bienLan(doan: number): (number, number)
	local d = BanDo.doan[doan]
	local rong = d[7] or 20
	local phai = math.min(rong / 2 - 1.3, LAN_PHAI_TOI_DA[doan] or math.huge)
	if d[5] == 0 or d[5] == nil then
		return 1.6, phai
	end
	return math.max(-rong / 2 + 1.3, LAN_TRAI_TOI_THIEU[doan] or -math.huge), phai
end

-- số giả ngẫu nhiên ổn định 0..1 (mọi lần tính cùng 1 chỗ ra cùng kết quả → xe không nhảy lung tung)
local function bam(a: number, b: number, c: number, d: number): number
	local x = math.abs(a * 73856093 + b * 19349663 + c * 83492791 + d * 2654435) % 1000003
	x = (x * 48271) % 1000003
	return x / 1000003
end

local thamSoDat = RaycastParams.new()
thamSoDat.FilterType = Enum.RaycastFilterType.Include
local function matDuong(x: number, z: number, yGoiY: number): number
	local khu = workspace:FindFirstChild("Khu1")
	local duong = khu and khu:FindFirstChild("Duong")
	if not duong then
		return yGoiY
	end
	thamSoDat.FilterDescendantsInstances = { duong }
	local kq = workspace:Raycast(Vector3.new(x, yGoiY + 30, z), Vector3.new(0, -80, 0), thamSoDat)
	return if kq then kq.Position.Y else yGoiY
end

-- ===================== MẪU XE NPC (khối thô; mô hình đẹp thay ở 5.8) =====================
-- mỗi khối: kt (cỡ), vt (vị trí so với gốc xe = mặt đường dưới yên, đầu xe hướng −Z), vaiTro: "pha" / "hau" / "chan" / "nguoi"…
type MauKhoi = { kt: Vector3, vt: CFrame, mau: string | Color3, hinh: Enum.PartType?, vaiTro: string? }
local DEN = Color3.fromRGB(28, 28, 30)
local KINH = Color3.fromRGB(55, 65, 80)
local QUAN = Color3.fromRGB(45, 50, 60)
local DA = { Color3.fromRGB(234, 196, 160), Color3.fromRGB(214, 170, 130), Color3.fromRGB(190, 145, 110) }
local MAU_MU = { Color3.fromRGB(240, 240, 235), Color3.fromRGB(200, 40, 40), Color3.fromRGB(30, 30, 35), Color3.fromRGB(240, 200, 40),
	Color3.fromRGB(40, 110, 200), Color3.fromRGB(230, 120, 170), Color3.fromRGB(90, 160, 90) }
local MAU_OTO = { Color3.fromRGB(240, 240, 238), Color3.fromRGB(175, 178, 182), Color3.fromRGB(30, 30, 34), Color3.fromRGB(170, 30, 35),
	Color3.fromRGB(40, 70, 130), Color3.fromRGB(110, 115, 120) }

-- người lái ngồi trên xe (chung cho xe máy / xe đạp); z = vị trí ngồi dọc xe
local function nguoiNgoi(ds: { MauKhoi }, z: number, cao: number, chinh: boolean)
	table.insert(ds, { kt = Vector3.new(1.5, 0.8, 1.8), vt = CFrame.new(0, cao + 0.35, z - 0.7), mau = "quan" }) -- đùi
	table.insert(ds, { kt = Vector3.new(1.8, 2.0, 0.95), vt = CFrame.new(0, cao + 1.45, z), mau = "ao" .. (if chinh then "" else "2") })
	table.insert(ds, { kt = Vector3.new(1.0, 1.0, 1.0), vt = CFrame.new(0, cao + 2.95, z), mau = "da" })
	table.insert(ds, { kt = Vector3.new(1.2, 0.7, 1.25), vt = CFrame.new(0, cao + 3.35, z + 0.05), mau = "mu" .. (if chinh then "" else "2") })
end

local function mauXeMay(kieu: string, choNguoi: boolean, choHang: boolean): { MauKhoi }
	local ds: { MauKhoi } = {}
	if kieu == "Dap" then
		table.insert(ds, { kt = Vector3.new(0.2, 2.3, 2.3), vt = CFrame.new(0, 1.15, -1.95), mau = DEN, hinh = Enum.PartType.Cylinder })
		table.insert(ds, { kt = Vector3.new(0.2, 2.3, 2.3), vt = CFrame.new(0, 1.15, 1.9), mau = DEN, hinh = Enum.PartType.Cylinder })
		table.insert(ds, { kt = Vector3.new(0.25, 0.25, 3.6), vt = CFrame.new(0, 2.2, 0), mau = "son" })
		table.insert(ds, { kt = Vector3.new(0.3, 0.3, 0.15), vt = CFrame.new(0, 2.5, -2.05), mau = "pha", vaiTro = "pha" })
		table.insert(ds, { kt = Vector3.new(0.3, 0.2, 0.1), vt = CFrame.new(0, 2.2, 2.3), mau = "hau", vaiTro = "hau" })
		nguoiNgoi(ds, 0.5, 2.35, true)
	else
		local ga = kieu == "Ga"
		local r = if ga then 1.85 else 2.05
		table.insert(ds, { kt = Vector3.new(0.5, r, r), vt = CFrame.new(0, r / 2, -2.25), mau = DEN, hinh = Enum.PartType.Cylinder })
		table.insert(ds, { kt = Vector3.new(0.55, r, r), vt = CFrame.new(0, r / 2, 2.15), mau = DEN, hinh = Enum.PartType.Cylinder })
		if ga then
			table.insert(ds, { kt = Vector3.new(1.2, 1.35, 2.7), vt = CFrame.new(0, 1.65, 1.0), mau = "son" }) -- thân bầu sau
			table.insert(ds, { kt = Vector3.new(1.1, 1.9, 0.55), vt = CFrame.new(0, 1.95, -1.6) * CFrame.Angles(math.rad(-15), 0, 0), mau = "son" }) -- yếm
			table.insert(ds, { kt = Vector3.new(1.05, 0.25, 1.5), vt = CFrame.new(0, 1.05, -0.5), mau = DEN }) -- sàn để chân
		else
			table.insert(ds, { kt = Vector3.new(0.9, 0.9, 3.6), vt = CFrame.new(0, 1.8, -0.1), mau = "son" }) -- thân mảnh
		end
		table.insert(ds, { kt = Vector3.new(0.6, 0.45, 0.2), vt = CFrame.new(0, 2.6, -2.35), mau = "pha", vaiTro = "pha" })
		table.insert(ds, { kt = Vector3.new(0.65, 0.28, 0.15), vt = CFrame.new(0, 2.15, 2.3), mau = "hau", vaiTro = "hau" })
		nguoiNgoi(ds, 0.35, 2.4, true)
		if choNguoi then
			nguoiNgoi(ds, 1.55, 2.45, false) -- chở 2
		elseif choHang then
			table.insert(ds, { kt = Vector3.new(1.7, 1.4, 1.5), vt = CFrame.new(0, 3.2, 2.15), mau = "hang" }) -- thùng / bao hàng
		end
	end
	-- chân chống xuống đất khi dừng (vị trí lúc chạy / lúc dừng đặt ở `vtDung`)
	table.insert(ds, { kt = Vector3.new(0.5, 1.9, 0.5), vt = CFrame.new(-0.7, 2.2, -0.6), mau = "quan", vaiTro = "chan" })
	return ds
end

local function mauOto(buyt: boolean): { MauKhoi }
	if buyt then
		return {
			{ kt = Vector3.new(7.0, 6.2, 28), vt = CFrame.new(0, 4.4, 0), mau = "son" },
			{ kt = Vector3.new(7.05, 1.7, 25.5), vt = CFrame.new(0, 6.0, 0.6), mau = KINH },
			{ kt = Vector3.new(6.6, 2.4, 0.1), vt = CFrame.new(0, 5.6, -14.02), mau = KINH },
			{ kt = Vector3.new(7.05, 0.7, 28.05), vt = CFrame.new(0, 2.2, 0), mau = Color3.fromRGB(60, 120, 200) }, -- sọc thân (màu chung, không logo)
			{ kt = Vector3.new(7.3, 2.6, 2.6), vt = CFrame.new(0, 1.3, -9.5), mau = DEN, hinh = Enum.PartType.Cylinder },
			{ kt = Vector3.new(7.3, 2.6, 2.6), vt = CFrame.new(0, 1.3, 9.5), mau = DEN, hinh = Enum.PartType.Cylinder },
			{ kt = Vector3.new(5.8, 0.5, 0.15), vt = CFrame.new(0, 2.9, -14.05), mau = "pha", vaiTro = "pha" },
			{ kt = Vector3.new(5.8, 0.5, 0.15), vt = CFrame.new(0, 2.9, 14.05), mau = "hau", vaiTro = "hau" },
		}
	end
	return {
		{ kt = Vector3.new(5.8, 2.2, 13), vt = CFrame.new(0, 2.2, 0), mau = "son" },
		{ kt = Vector3.new(5.3, 1.9, 6.6), vt = CFrame.new(0, 4.25, 0.6), mau = KINH },
		{ kt = Vector3.new(6.1, 2.2, 2.2), vt = CFrame.new(0, 1.1, -4.3), mau = DEN, hinh = Enum.PartType.Cylinder },
		{ kt = Vector3.new(6.1, 2.2, 2.2), vt = CFrame.new(0, 1.1, 4.3), mau = DEN, hinh = Enum.PartType.Cylinder },
		{ kt = Vector3.new(5.0, 0.4, 0.15), vt = CFrame.new(0, 2.6, -6.55), mau = "pha", vaiTro = "pha" },
		{ kt = Vector3.new(5.0, 0.4, 0.15), vt = CFrame.new(0, 2.7, 6.55), mau = "hau", vaiTro = "hau" },
	}
end

-- ===================== XE NPC =====================
type Xe = {
	so: number, kieu: string, -- "So" / "Ga" / "Dap" / "Oto" / "Buyt"
	phan: { BasePart }, lech: { CFrame },
	pha: { BasePart }, hau: { BasePart }, chan: BasePart?, iChan: number, vtChay: CFrame, vtDung: CFrame,
	dai: number, rong: number, toc: number, laOto: boolean,
	doan: number, h: number, s: number, y: number, ngang: number, lechNgang: number, nhip: number,
	dang: boolean, muc: number, v: number, phanh: boolean, coi: Sound,
	dtDon: number, xa: boolean,
	vMong: number, mucTruoc: number, latMuc: number, tgLach: number, -- dòng xe (#126): tốc độ muốn đi, mức tắc phía trước, chỗ lách tới
}
local xeMay: { Xe } = {}
local oto: { Xe } = {}
local thuMucNpc: Folder? = nil
local denBat = false -- đèn NPC đang bật kiểu ban đêm
local MAU_HAU_TOI = Color3.fromRGB(150, 22, 22)
local MAU_HAU_PHANH = Color3.fromRGB(255, 45, 40)

local function khoiXe(m: MauKhoi, mau: Color3): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Size = m.kt
	p.Color = mau
	if m.hinh then
		p.Shape = m.hinh
	end
	p.CFrame = CFrame.new(0, -500, 0)
	p.Parent = thuMucNpc
	return p
end

local function taoXe(so: number, kieu: string): Xe
	local laOto = kieu == "Oto" or kieu == "Buyt"
	local choNguoi = not laOto and kieu ~= "Dap" and so % 5 == 2
	local choHang = not laOto and kieu ~= "Dap" and not choNguoi and so % 7 == 4
	local mau = if laOto then mauOto(kieu == "Buyt") else mauXeMay(kieu, choNguoi, choHang)
	local bangMau: { [string]: Color3 } = {
		son = if kieu == "Buyt" then Color3.fromRGB(235, 235, 230) elseif laOto then MAU_OTO[(so % #MAU_OTO) + 1] else MAU_XE[(so % #MAU_XE) + 1],
		ao = MAU_AO[(so * 3 % #MAU_AO) + 1], ao2 = MAU_AO[(so * 5 + 2) % #MAU_AO + 1],
		mu = MAU_MU[(so % #MAU_MU) + 1], mu2 = MAU_MU[(so * 3 + 1) % #MAU_MU + 1],
		da = DA[(so % #DA) + 1], quan = QUAN,
		hang = if so % 2 == 0 then Color3.fromRGB(190, 150, 95) else Color3.fromRGB(215, 210, 195),
		pha = Color3.fromRGB(210, 210, 200), hau = Color3.fromRGB(150, 25, 25),
	}
	local x: Xe = {
		so = so, kieu = kieu, phan = {}, lech = {}, pha = {}, hau = {}, chan = nil, iChan = 0,
		vtChay = CFrame.new(), vtDung = CFrame.new(),
		dai = if kieu == "Buyt" then 28 elseif laOto then 13 else 6.3,
		rong = if kieu == "Buyt" then 7 elseif laOto then 5.8 else 1.9,
		toc = if laOto then 0.85 else 0.8 + bam(so, 1, 2, 3) * 0.35, laOto = laOto,
		doan = 0, h = 1, s = 0, y = 0, ngang = 0, lechNgang = 0, nhip = bam(so, 7, 7, 7) * 10,
		dang = false, muc = 0, v = 0, phanh = false, coi = Instance.new("Sound"), dtDon = 0, xa = false,
		-- tính cách từng xe: xe máy muốn đi 28–45 km/h, ô tô 25–38 km/h (vẫn bị giới hạn theo phố và theo tắc)
		vMong = DonVi.KmhSangStudsGiay(if laOto then 25 + bam(so, 2, 3, 4) * 13 elseif kieu == "Dap" then 14 + bam(so, 2, 3, 4) * 6 else 28 + bam(so, 2, 3, 4) * 17),
		mucTruoc = 0, latMuc = 0, tgLach = 0,
	}
	for _, m in mau do
		local c = if typeof(m.mau) == "Color3" then m.mau :: Color3 else bangMau[m.mau :: string]
		local p = khoiXe(m, c)
		table.insert(x.phan, p)
		table.insert(x.lech, m.vt)
		if m.vaiTro == "pha" then
			table.insert(x.pha, p)
		elseif m.vaiTro == "hau" then
			table.insert(x.hau, p)
		elseif m.vaiTro == "chan" then
			x.chan, x.iChan = p, #x.phan
			x.vtChay = m.vt
			x.vtDung = CFrame.new(-1.25, 0.95, -0.4) -- chống chân xuống mặt đường bên trái
		end
	end
	x.coi.SoundId = AM_COI
	x.coi.Volume = if laOto then 0.7 else 0.55
	x.coi.RollOffMinDistance = 8
	x.coi.RollOffMaxDistance = 120
	AmThanhNhom.Gan(x.coi, "Pho") -- 5.7: còi xe NPC thuộc tiếng phố
	x.coi.Parent = x.phan[1]
	return x
end

-- Sửa 13/12 (🟠8 mới): "TuDong" (mặc định hồ sơ mới) → điện thoại / máy bảng (cảm ứng, không bàn phím) dùng "Thap", máy khác "Vua"
local function hieuUng(): string
	local v = nguoiChoi:GetAttribute("CaiDat_HieuUng")
	if typeof(v) == "string" and SO_NPC[v] then
		return v
	end
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then "Thap" else "Vua"
end

local function datDen(x: Xe)
	for _, p in x.pha do
		p.Material = if denBat then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Color = if denBat then Color3.fromRGB(255, 248, 225) else Color3.fromRGB(210, 210, 200)
	end
	for _, p in x.hau do
		local sang = denBat or x.phanh
		p.Material = if sang then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Color = if x.phanh then MAU_HAU_PHANH elseif denBat then MAU_HAU_TOI else Color3.fromRGB(150, 25, 25)
	end
end

local function giauXe(x: Xe)
	x.dang = false
	for _, p in x.phan do
		p.CFrame = CFrame.new(0, -500, 0)
	end
end

-- ===================== DÒNG XE NPC (4.3 #126, làm lại theo góp ý chủ dự án 04/12) =====================
-- • Đường nào cũng có xe chạy, mật độ theo giờ (đêm khuya rất thưa, ban ngày thưa, cao điểm đông); ngõ thỉnh thoảng 1 xe.
-- • Xe chỉ xuất hiện / biến mất ở chỗ người chơi KHÔNG nhìn thấy: xa ≥ ~24 m trước mặt, sau lưng camera, hoặc khuất sau nhà.
-- • Mỗi xe tự chạy kiểu xe thật (mô hình "bám xe trước"): có tốc độ muốn đi riêng, tăng tốc / phanh mượt, giữ khoảng cách
--   với xe trước cùng hàng, dừng đèn đỏ trước vạch, tới ngã tư thì đi thẳng hoặc rẽ (đúng chiều phố một chiều).
-- • Tốc độ bị giới hạn theo mức tắc tại chỗ và ~4 m phía trước → tới gần đoạn tắc xe chậm dần, hàng xe dày dần
--   (thoáng → Đông → Tắc → Tắc cứng), không nhảy đột ngột; qua điểm nghẽn thì thưa ra và tăng tốc lại.
-- • Trong đoạn tắc xe máy tự lách sang khe bên cạnh khi bị chắn; gặp vật cản (xe tải, ô tô chết máy, sạp chợ) thì lách qua.
type VatCan = { p: Vector2, r: number }
local vatCan: { VatCan } = {}
local TEN_CAN = { Thung = true, Cabin = true, XeThan = true, Sap = true, OtoThan = true, BaGac = true, HangDo = true }
local function napVatCan()
	table.clear(vatCan)
	local f = workspace:FindFirstChild("SuCoGiaoThong")
	if not f then
		return
	end
	for _, b in f:GetDescendants() do
		if b:IsA("BasePart") and TEN_CAN[b.Name] then
			table.insert(vatCan, { p = Vector2.new(b.Position.X, b.Position.Z), r = math.max(b.Size.X, b.Size.Z) / 2 + 0.6 })
		end
	end
end
local function deVatCan(p: Vector2, r: number): boolean
	for _, v in vatCan do
		if (v.p - p).Magnitude < v.r + r then
			return true
		end
	end
	return false
end

-- mật độ nền: số xe / 100 studs / 1 chiều theo loại đường và giờ
local MAT_DO = { [1] = 2.6, [2] = 2.0, [3] = 1.3, [4] = 0.25, [5] = 0.1 }
local function matDoNen(loai: number, gio: number): number
	local d = MAT_DO[loai] or 1
	if gio >= 23 or gio < 5 then
		d *= 0.3 -- đêm khuya
	elseif gio < 6 or gio >= 21 then
		d *= 0.6
	elseif (gio >= 6.5 and gio < 9) or (gio >= 10 and gio < 13) or (gio >= 16.5 and gio < 20) then
		d *= 1.5 -- cao điểm
	end
	return d
end

local thamSoNhin = RaycastParams.new()
thamSoNhin.FilterType = Enum.RaycastFilterType.Include
-- camera có nhìn thấy điểm p không (trong góc nhìn, gần, không bị nhà che)
local function thayDuoc(p: Vector3, camCF: CFrame): boolean
	local rel = p - camCF.Position
	local kc = rel.Magnitude
	if kc < 6 then
		return true
	end
	if rel.Unit:Dot(camCF.LookVector) < 0.25 then
		return false -- ngoài góc nhìn
	end
	if kc > 85 then
		return false -- đủ xa, xe nhỏ lẫn vào dòng xe
	end
	local khu = workspace:FindFirstChild("Khu1")
	local nha = khu and khu:FindFirstChild("Nha")
	if nha then
		thamSoNhin.FilterDescendantsInstances = { nha }
		local kq = workspace:Raycast(camCF.Position, rel - rel.Unit * 2, thamSoNhin)
		if kq then
			return false -- khuất sau nhà
		end
	end
	return true
end

local function viTriXe(x: Xe): Vector2
	local p2, huong = diemTai(x.doan, x.s)
	local di = huong * x.h
	return p2 + Vector2.new(-di.Y, di.X) * (x.ngang + x.lechNgang)
end

local function sau3(x: Xe): number
	return x.s * x.h
end

-- có chồng lên xe nào cùng làn không
local function chongXe(doan: number, h: number, s: number, lat: number, dai: number, rong: number, bo: Xe?): boolean
	for _, ds in { xeMay, oto } do
		for _, o in ds do
			if o.dang and o ~= bo and o.doan == doan and o.h == h then
				if math.abs(o.s - s) < (o.dai + dai) / 2 + 1.5 and math.abs((o.ngang + o.lechNgang) - lat) < (o.rong + rong) / 2 + 0.3 then
					return true
				end
			end
		end
	end
	return false
end

local function ganXe(x: Xe, doan: number, h: number, s: number, lat: number)
	x.doan, x.h, x.s, x.ngang, x.lechNgang, x.latMuc = doan, h, s, lat, 0, lat
	local v = diemTai(doan, s)
	x.y = matDuong(v.X, v.Y, 3.5)
	x.dang, x.dtDon = true, 0
	x.muc = TacDuong.Muc(doan, s, h == 1)
	x.mucTruoc = x.muc
	local cap = DonVi.KmhSangStudsGiay(TacDuong.TOC[if x.muc == 0 then 1 else x.muc] or 35)
	x.v = math.min(x.vMong, cap) * 0.8
	x.tgLach = 0
	datDen(x)
end

-- mỗi giây: cất xe ở chỗ không nhìn thấy khi đã xa / thừa; sinh xe mới ở chỗ còn thiếu (ngoài tầm nhìn)
local function phanCong(camCF: CFrame)
	napVatCan()
	local camP = camCF.Position
	local q = Vector2.new(camP.X, camP.Z)
	local muc = hieuUng()
	local gio = DongHo.Gio()

	-- 1) cất xe: quá xa, hoặc đã khuất khỏi tầm nhìn mà ở xa / sau lưng; xe trong phố bị chặn thì cất luôn
	for _, ds in { xeMay, oto } do
		for _, x in ds do
			if x.dang then
				local p = viTriXe(x)
				local p3 = Vector3.new(p.X, x.y + 2, p.Y)
				local kc = (p - q).Magnitude
				local thay = thayDuoc(p3, camCF)
				-- (không cất xe khuất ở gần: tránh vòng lặp sinh – cất liên tục; xe thừa được "mượn" lại ở bước 4)
				if TacDuong.BiChan(x.doan) or (kc > BAN_KINH_NPC + 40 and not thay) then
					giauXe(x)
				end
			end
		end
	end

	-- 2) đếm xe đang có theo từng khúc 14 studs của mỗi làn
	local KHUC = 14
	local dangCo: { [string]: number } = {}
	local tongMay, tongOto, tongBuyt = 0, 0, 0
	for _, ds in { xeMay, oto } do
		for _, x in ds do
			if x.dang then
				local k = x.doan .. ":" .. x.h .. ":" .. math.floor(x.s / KHUC)
				dangCo[k] = (dangCo[k] or 0) + 1
				if x.kieu == "Buyt" then
					tongBuyt += 1
				elseif x.laOto then
					tongOto += 1
				else
					tongMay += 1
				end
			end
		end
	end

	-- 3) các khúc còn thiếu xe (mật độ nền × mức tắc), sắp theo thiếu nhiều + gần camera
	type Ung = { doan: number, h: number, s: number, thieu: number, kc: number, rong: boolean, loai: number }
	local ung: { Ung } = {}
	for i, diem in TimDuong.DiemDoan do
		local d = BanDo.doan[i]
		local loai = d[4] or 3
		if TacDuong.BiChan(i) then
			continue
		end
		local L = doDai(i)
		if math.min((diem[1] - q).Magnitude, (diem[#diem] - q).Magnitude) > BAN_KINH_NPC + L then
			continue
		end
		local a, b = bienLan(i)
		local sDau, sCuoi = (rongNut[d[1]] or 20) / 2 + 2, L - (rongNut[d[2]] or 20) / 2 - 2
		local nen = matDoNen(loai, gio)
		for _, h in { 1, -1 } do
			if (h == 1 and d[5] == -1) or (h == -1 and d[5] == 1) then
				continue
			end
			local k = 0
			while (k + 0.5) * KHUC < L do
				local s = (k + 0.5) * KHUC
				-- sửa 13/12: không sinh xe giữa vạch dừng và lòng ngã tư (xe sinh ra ở đó sẽ không chờ đèn → vượt đỏ)
				if s > sDau and s < sCuoi and (if h == 1 then s < L - vachCua(d[2], i) else s > vachCua(d[1], i)) then
					local v = diemTai(i, s)
					local kc = (v - q).Magnitude
					if kc < BAN_KINH_NPC then
						local m = TacDuong.Muc(i, s, h == 1)
						-- tắc càng nặng càng nhiều xe; giới hạn theo bề ngang làn (bao nhiêu xe đứng vừa 1 hàng)
						local hangNgang = math.max(1, math.floor((b - a) / COT) + 1)
						local muon = nen / 100 * KHUC * (1 + 2.2 * m)
						muon = math.min(muon, hangNgang * KHUC / HANG * (if m >= 3 then 0.95 elseif m == 2 then 0.7 else 0.4))
						local thieu = muon - (dangCo[i .. ":" .. h .. ":" .. k] or 0)
						if thieu > 0.15 then
							table.insert(ung, { doan = i, h = h, s = s, thieu = thieu, kc = kc, rong = b - a >= 6.5, loai = loai })
						end
					end
				end
				k += 1
			end
		end
	end
	table.sort(ung, function(x, y)
		local px = x.thieu * 60 - x.kc
		local py = y.thieu * 60 - y.kc
		return px > py
	end)

	-- 4) sinh xe ở các khúc thiếu, chỉ ở chỗ không nhìn thấy; tối đa 14 xe / lần cho khỏi dồn
	local soMay, soOto, soBuyt = SO_NPC[muc], SO_OTO[muc], SO_BUYT[muc]
	local daSinh = 0
	local function layXeRanh(ds: { Xe }, kieu: string?, kcCho: number, conCho: boolean): Xe?
		if conCho then
			for _, x in ds do
				if not x.dang and (kieu == nil or x.kieu == kieu) then
					return x
				end
			end
		end
		-- hết xe rảnh: mượn xe xa nhất đang khuất tầm nhìn (xa hơn chỗ cần ít nhất 80 studs)
		local tot, kcTot = nil :: Xe?, kcCho + 80
		for _, x in ds do
			if x.dang and (kieu == nil or x.kieu == kieu) then
				local p = viTriXe(x)
				local kc = (p - q).Magnitude
				if kc > kcTot and not thayDuoc(Vector3.new(p.X, x.y + 2, p.Y), camCF) then
					tot, kcTot = x, kc
				end
			end
		end
		if tot then
			giauXe(tot)
		end
		return tot
	end
	for _, u in ung do
		if daSinh >= 14 then
			break
		end
		local s = u.s + (math.random() - 0.5) * 10
		local p2 = diemTai(u.doan, s)
		local p3 = Vector3.new(p2.X, 5, p2.Y)
		if thayDuoc(p3, camCF) then
			continue
		end
		-- chọn loại xe: ô tô / xe buýt trên đường đủ rộng (thỉnh thoảng), còn lại xe máy
		local x: Xe? = nil
		local r = math.random()
		if u.rong and u.loai <= 2 and r < 0.06 then
			x = layXeRanh(oto, "Buyt", u.kc, tongBuyt < soBuyt)
		elseif u.rong and u.loai <= 3 and r < 0.16 then
			x = layXeRanh(oto, "Oto", u.kc, tongOto < soOto)
		elseif u.loai <= 4 then
			x = layXeRanh(xeMay, nil, u.kc, tongMay < soMay)
		end
		if x then
			local a, b = bienLan(u.doan)
			local lat: number
			if x.laOto then
				lat = if BanDo.doan[u.doan][5] == 0 or BanDo.doan[u.doan][5] == nil then a + x.rong / 2 + 0.4 else a + x.rong / 2 + (b - a - x.rong) * math.random()
				lat = math.clamp(lat, a + x.rong / 2 - 0.6, math.max(a + x.rong / 2 - 0.6, b - x.rong / 2 + 0.6))
			else
				lat = a + (b - a) * math.random()
			end
			local vt = p2 + (function()
				local _, hv = diemTai(u.doan, s)
				local dv = hv * u.h
				return Vector2.new(-dv.Y, dv.X) * lat
			end)()
			if not chongXe(u.doan, u.h, s, lat, x.dai, x.rong, nil) and not deVatCan(vt, if x.laOto then 4 else 1.6) then
				local laMuon = (x.kieu == "Buyt" and tongBuyt >= soBuyt) or (x.kieu == "Oto" and tongOto >= soOto) or (not x.laOto and tongMay >= soMay)
				ganXe(x, u.doan, u.h, s, lat)
				daSinh += 1
				if not laMuon then
					if x.kieu == "Buyt" then
						tongBuyt += 1
					elseif x.laOto then
						tongOto += 1
					else
						tongMay += 1
					end
				end
			end
		end
	end
end

-- ===================== CHẠY XE NPC MỖI KHUNG HÌNH =====================
local danhSachPhan: { BasePart } = {}
local danhSachCF: { CFrame } = {}
local theoLan: { [string]: { Xe } } = {}
local dsLan: { { Xe } } = {}
local khung = 0

-- sang đoạn tiếp theo ở nút giao: đi thẳng cùng tên phố hay rẽ ngẫu nhiên (đúng chiều, không vào phố bị chặn)
local function sangDoan(x: Xe, nut: number, du: number): boolean
	local cu = BanDo.doan[x.doan]
	local thang: number? = nil
	local khac: { number } = {}
	for _, j in doanCuaNut[nut] or {} do
		local dj = BanDo.doan[j]
		local loai = dj[4] or 3
		if j ~= x.doan and not TacDuong.BiChan(j) and (loai <= 3 or (loai == 4 and not x.laOto)) then
			local hj = if dj[1] == nut then 1 else -1
			if not ((hj == 1 and dj[5] == -1) or (hj == -1 and dj[5] == 1)) then
				local a, b = bienLan(j)
				if not x.laOto or b - a >= 6.5 then
					if dj[3] == cu[3] and loai <= 3 then
						thang = j
					elseif loai <= 3 or math.random() < 0.15 then
						table.insert(khac, j)
					end
				end
			end
		end
	end
	local tot: number? = nil
	if thang and (#khac == 0 or math.random() < 0.6) then
		tot = thang
	elseif #khac > 0 then
		tot = khac[math.random(1, #khac)]
	end
	if not tot then
		return false
	end
	local dj = BanDo.doan[tot]
	local Lj = doDai(tot)
	local hMoi = if dj[1] == nut then 1 else -1
	local sMoi = if hMoi == 1 then du else Lj - du
	local a, b = bienLan(tot)
	local lat = math.clamp(x.ngang, a + x.rong / 2 - 0.6, math.max(a + x.rong / 2 - 0.6, b - x.rong / 2 + 0.6))
	if chongXe(tot, hMoi, sMoi, lat, x.dai, x.rong, x) then
		return false -- đầu phố mới đang kín xe: chờ ở vạch
	end
	x.doan, x.h, x.s, x.ngang, x.latMuc = tot, hMoi, sMoi, lat, lat
	local v = diemTai(tot, x.s)
	x.y = matDuong(v.X, v.Y, x.y)
	x.muc = TacDuong.Muc(tot, sMoi, hMoi == 1)
	return true
end

-- tốc độ giới hạn của xe tại mức tắc m (dòng xe nhích từng đợt khi Tắc / Tắc cứng)
local function tranTac(x: Xe, m: number, bay: number): number
	if m <= 0 then
		return math.huge
	end
	local tran = DonVi.KmhSangStudsGiay(TacDuong.TOC[m] or 35) * x.toc
	if m >= 2 then
		-- đợt "đi" chạy từ đầu hàng ra sau (sóng lùi ~5 m/giây)
		local song = math.sin(bay * 1.3 + x.s * x.h * 0.065 + x.nhip * 0.15)
		tran *= 0.25 + 1.5 * math.max(0, song)
	end
	return tran
end

local function chayXe(dt: number)
	khung += 1
	local bay = os.clock()
	local cam = workspace.CurrentCamera
	local camP = if cam then cam.CFrame.Position else Vector3.zero
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	local toi = if hrp then Vector2.new(hrp.Position.X, hrp.Position.Z) else nil
	table.clear(danhSachPhan)
	table.clear(danhSachCF)
	for _, ds in dsLan do
		table.clear(ds)
	end
	table.clear(dsLan)
	table.clear(theoLan)
	local function vao(x: Xe)
		if x.dang then
			local k = x.doan .. ":" .. x.h
			local ds = theoLan[k]
			if not ds then
				ds = {}
				theoLan[k] = ds
				table.insert(dsLan, ds)
			end
			table.insert(ds, x)
		end
	end
	for _, x in xeMay do
		vao(x)
	end
	for _, x in oto do
		vao(x)
	end
	for _, ds in dsLan do
		-- xe đi trước (theo chiều đi) xếp trước
		table.sort(ds, function(a, b)
			return sau3(a) > sau3(b)
		end)
		for idx, x in ds do
			-- xe ở xa (> ~40 m) chỉ cập nhật 1/3 số khung hình cho nhẹ máy
			x.dtDon += dt
			if x.xa and (khung + x.so) % 3 ~= 0 then
				continue
			end
			local dtx = math.min(x.dtDon, 0.2)
			x.dtDon = 0
			if not x.dang then
				continue
			end
			local L = doDai(x.doan)
			local d = BanDo.doan[x.doan]
			-- tốc độ muốn đi: giới hạn phố × tính cách từng xe, bị chặn bởi mức tắc ở chỗ đang đứng và ~4 m phía trước
			local v0 = math.min(x.vMong, TimDuong.TocDoDoan(x.doan) * (if x.laOto then 1.0 else 1.12))
			v0 = math.min(v0, tranTac(x, x.muc, bay), tranTac(x, x.mucTruoc, bay) * 1.15)
			-- khoảng trống phía trước: xe cùng hàng (trùng bề ngang), vạch dừng khi đèn đỏ
			local lat = x.ngang + x.lechNgang
			local khe, vTruoc = math.huge, 0
			for j = idx - 1, 1, -1 do
				local a = ds[j]
				if math.abs((a.ngang + a.lechNgang) - lat) < (a.rong + x.rong) / 2 + 0.2 then
					khe = (sau3(a) - sau3(x)) - (a.dai + x.dai) / 2
					vTruoc = a.v
					break
				end
			end
			local conLai = if x.h == 1 then L - x.s else x.s
			local nut = if x.h == 1 then d[2] else d[1]
			-- sửa 13/12 (anh báo xe dừng đèn đỏ vượt quá vạch): mũi xe dừng ngay trước vạch dừng sơn của đúng nhánh này
			local vachDung = vachCua(nut, x.doan)
			-- sửa 13/12 (soát cả bản đồ): nhánh vào ngã tư quá ngắn, vạch dừng sơn nằm trên đoạn TRƯỚC → xe dừng ở đó theo đèn của ngã tư phía trước
			local nutDen = nut
			local vt = VachDung.truoc[nut]
			local truoc = vt and vt[x.doan]
			if truoc then
				nutDen, vachDung = truoc[1], truoc[2]
			end
			local mui = conLai - x.dai / 2
			if mui > vachDung - 0.5 and mui < vachDung + 45 then
				local _, huong = diemTai(x.doan, x.s)
				if denDo(nutDen, huong * x.h) then
					local kheDen = mui - vachDung
					if kheDen < khe then
						khe, vTruoc = kheDen, 0
					end
				end
			end
			if khe < -1.5 then
				giauXe(x) -- chồng lên xe khác (hiếm): cất đi
				continue
			end
			-- gia tốc kiểu "bám xe trước": muốn đi v0, giữ khoảng cách an toàn s* = 1,2 + v·0,8 giây (xe máy Hà Nội bám sát)
			local aMax = if x.laOto then 3.5 else 6
			local bTot = if x.laOto then 6 else 9
			local sSao = 1.2 + x.v * (if x.laOto then 1.1 else 0.8) + x.v * (x.v - vTruoc) / (2 * math.sqrt(aMax * bTot))
			local a = aMax * (1 - (x.v / math.max(v0, 0.1)) ^ 4)
			if khe < math.huge then
				a -= aMax * (math.max(sSao, 0) / math.max(khe, 0.3)) ^ 2
			end
			a = math.clamp(a, -22, aMax)
			local vCu = x.v
			x.v = math.max(0, x.v + a * dtx)
			if khe < 0.4 then
				x.v = 0
			end
			-- đèn phanh: giảm tốc rõ hoặc đứng yên
			local phanh = x.v < 0.6 or (vCu - x.v) > 3 * dtx
			if phanh ~= x.phanh then
				x.phanh = phanh
				datDen(x)
			end
			-- xe máy bị chắn trong dòng tắc: thử lách sang khe bên cạnh (0,4 giây xét 1 lần)
			local aL, bL = bienLan(x.doan)
			if not x.laOto then
				x.tgLach -= dtx
				if x.tgLach <= 0 then
					x.tgLach = 0.4 + math.random() * 0.3
					if khe < 4 and x.v < v0 * 0.6 then
						local tot, kheTot = x.latMuc, khe
						for _, dich in { -COT, COT } do
							-- sửa 13/12: đường 1 chiều thì mép trái là bó vỉa → không lách quá mép làn (trước đây thân xe lấn lên bó vỉa ~0,9 stud)
							local thu = math.clamp(x.ngang + dich, if BanDo.doan[x.doan][5] == 0 or BanDo.doan[x.doan][5] == nil then aL - 1.2 else aL + x.rong / 2 - 0.6, bL)
							local kheThu = math.huge
							for j = idx - 1, 1, -1 do
								local o = ds[j]
								if math.abs((o.ngang + o.lechNgang) - thu) < (o.rong + x.rong) / 2 + 0.2 then
									kheThu = (sau3(o) - sau3(x)) - (o.dai + x.dai) / 2
									break
								end
							end
							-- không lách vào chỗ đang có xe ngay bên cạnh
							local bi = false
							for _, o in ds do
								if o ~= x and math.abs(sau3(o) - sau3(x)) < (o.dai + x.dai) / 2 + 0.3 and math.abs((o.ngang + o.lechNgang) - thu) < (o.rong + x.rong) / 2 then
									bi = true
									break
								end
							end
							if not bi and kheThu > kheTot + 3 then
								tot, kheTot = thu, kheThu
							end
						end
						x.latMuc = tot
					end
				end
			end
			if math.abs(x.latMuc - x.ngang) > 0.02 then
				x.ngang += math.clamp(x.latMuc - x.ngang, -2.2 * dtx, 2.2 * dtx)
			end
			-- di chuyển; hết đoạn thì sang phố sau (đầu phố kín xe thì đứng chờ ở cuối đoạn)
			x.s += x.h * x.v * dtx
			if x.s < 0 or x.s > L then
				local du = if x.s > L then x.s - L else -x.s
				if not sangDoan(x, nut, du) then
					local p = viTriXe(x)
					if cam and not thayDuoc(Vector3.new(p.X, x.y + 2, p.Y), cam.CFrame) then
						giauXe(x)
						continue
					end
					x.s = math.clamp(x.s, 0, L)
					x.v = 0
				end
			end
			local p2, huong = diemTai(x.doan, x.s)
			local di = huong * x.h
			local phai = Vector2.new(-di.Y, di.X)
			-- vật cản trên đường (xe tải, ô tô chết máy, ba gác, sạp chợ): lách qua phía còn rộng (về tim đường)
			local daLach = false
			if #vatCan > 0 then
				local vt0 = p2 + phai * (x.ngang + x.lechNgang)
				for _, vc in vatCan do
					local rel = vc.p - vt0
					local truoc = rel:Dot(di)
					local ngang = rel:Dot(phai)
					if truoc > -x.dai / 2 and truoc < x.dai / 2 + 10 and math.abs(ngang) < vc.r + x.rong / 2 + 0.4 then
						local can = vc.r + x.rong / 2 + 0.6 - math.abs(ngang)
						local huongLach = if ngang > 0 then -1 else 1
						x.lechNgang += huongLach * math.min(can, dtx * (if x.laOto then 3 else 6))
						daLach = true
					end
				end
			end
			-- xe mình đi sát thì xe máy NPC nhích sang bên
			if toi and not x.laOto and not daLach then
				local vt = p2 + phai * (x.ngang + x.lechNgang)
				local kc = (toi - vt).Magnitude
				local dich = if kc < 3 then (if (toi - vt):Dot(phai) > 0 then -2.2 else 2.2) else 0
				x.lechNgang += (dich - x.lechNgang) * math.min(1, dtx * 4)
			elseif not daLach then
				x.lechNgang += (0 - x.lechNgang) * math.min(1, dtx * 1.5)
			end
			local viTri = p2 + phai * (x.ngang + x.lechNgang)
			x.xa = (Vector3.new(viTri.X, x.y, viTri.Y) - camP).Magnitude > 140
			local dung = x.v < 0.3
			-- nghiêng nhẹ: lúc chạy lắc lư, lúc dừng nghiêng về chân chống
			local nghieng = if x.laOto then 0 elseif dung then 0.06 else math.sin(bay * 2.1 + x.nhip) * 0.02
			local goc = CFrame.lookAt(Vector3.new(viTri.X, x.y, viTri.Y), Vector3.new(viTri.X + di.X, x.y, viTri.Y + di.Y))
				* CFrame.Angles(0, 0, nghieng)
			for j, ph in x.phan do
				table.insert(danhSachPhan, ph)
				if j == x.iChan then
					table.insert(danhSachCF, goc * (if dung then x.vtDung else x.vtChay))
				else
					table.insert(danhSachCF, goc * x.lech[j])
				end
			end
		end
	end
	if #danhSachPhan > 0 then
		workspace:BulkMoveTo(danhSachPhan, danhSachCF, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- ===================== CÒI, KHÓI XE, TIẾNG ỒN DÒNG XE =====================
local tgCoi = 0
local function bamCoi(dt: number, camP: Vector3)
	tgCoi -= dt
	if tgCoi > 0 then
		return
	end
	-- chọn 1 xe đang tắc gần camera (≤ 25 m)
	local ung: { Xe } = {}
	local nangNhat = 0
	for _, ds in { xeMay, oto } do
		for _, x in ds do
			if x.dang and not x.xa then
				local p = x.phan[1].Position
				if (p - camP).Magnitude < 90 then
					table.insert(ung, x)
					nangNhat = math.max(nangNhat, x.muc)
				end
			end
		end
	end
	if #ung == 0 then
		tgCoi = 1.5
		return
	end
	local x = ung[math.random(1, #ung)]
	x.coi.PlaybackSpeed = if x.laOto then 0.72 + math.random() * 0.1 else 0.9 + math.random() * 0.35
	x.coi:Play()
	if math.random() < 0.4 then
		task.delay(0.22, function() -- "bíp bíp"
			x.coi:Play()
		end)
	end
	tgCoi = if nangNhat >= 3 then 0.5 + math.random() * 1.1 elseif nangNhat == 2 then 1.1 + math.random() * 1.8 elseif nangNhat == 1 then 2.5 + math.random() * 3 else 6 + math.random() * 7
end

type Khoi = { p: Part, tuoi: number, vt: Vector3, troi: Vector3 }
local khoi: { Khoi } = {}
local tgKhoi = 0
local function taoKhoi()
	for _ = 1, 16 do
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Ball
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(200, 200, 196)
		p.Transparency = 1
		p.Size = Vector3.new(0.6, 0.6, 0.6)
		p.CFrame = CFrame.new(0, -500, 0)
		p.Parent = thuMucNpc
		table.insert(khoi, { p = p, tuoi = 99, vt = Vector3.zero, troi = Vector3.zero })
	end
end
local function chayKhoi(dt: number, camP: Vector3)
	local toiDa = if hieuUng() == "Thap" then 6 elseif hieuUng() == "Vua" then 11 else 16
	tgKhoi -= dt
	if tgKhoi <= 0 then
		tgKhoi = 0.13
		-- ống pô của 1 xe máy đang đứng / nhích chậm gần camera (≤ 25 m)
		local x = xeMay[math.random(1, math.max(1, #xeMay))]
		if x and x.dang and x.kieu ~= "Dap" and x.v < 2 and x.muc >= 2 then
			local goc = x.phan[1].CFrame
			local po = x.phan[1].Position
			if (po - camP).Magnitude < 90 then
				for i = 1, toiDa do
					local k = khoi[i]
					if k.tuoi > 1.8 then
						-- bánh sau là khối thứ 2 → ống pô bên phải, sau bánh
						local sau = x.phan[2].CFrame
						k.vt = (sau * CFrame.new(0.45, -0.3, 1.2)).Position
						k.troi = goc.LookVector * -1.2 + Vector3.new(0, 1.3, 0)
						k.tuoi = 0
						break
					end
				end
			end
		end
	end
	local ps: { BasePart } = {}
	local cfs: { CFrame } = {}
	for i, k in khoi do
		if k.tuoi <= 1.8 then
			k.tuoi += dt
			k.vt += k.troi * dt
			local t = k.tuoi / 1.8
			k.p.Size = Vector3.one * (0.5 + 1.8 * t)
			k.p.Transparency = 0.72 + 0.28 * t
			table.insert(ps, k.p)
			table.insert(cfs, CFrame.new(k.vt))
			if k.tuoi > 1.8 then
				k.p.Transparency = 1
			end
		elseif i > toiDa and k.p.Transparency < 1 then
			k.p.Transparency = 1
		end
	end
	if #ps > 0 then
		workspace:BulkMoveTo(ps, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- ===================== 🌊 HIỆU ỨNG NƯỚC NGẬP (4.3 #126) =====================
-- Chỉ máy mình vẽ, chỉ trong ~60 m quanh camera, dùng lại khối có sẵn (không tạo mới mỗi lần):
--   • mặt nước sóng sánh: độ trong / độ bóng dao động nhẹ + gợn tròn lan ra ngẫu nhiên;
--   • xe chạy qua (xe mình, xe người khác, xe NPC): nước bắn tóe 2 bên bánh trước (chạy càng nhanh bắn càng cao, càng nhiều),
--     gợn sóng ở bánh trước, vệt sóng loang sau đuôi xe; giọt rơi xuống lại tạo gợn nhỏ;
--   • tiếng lội nước khi xe mình đi trong chỗ ngập (to dần theo tốc độ).
local AM_LOI_NUOC = "rbxassetid://9120570701" -- "Water Lap, Small Waves, Slosh" (Pro Sound Effects, dùng miễn phí trên Roblox)
local GIOT_TOI_DA = { Thap = 30, Vua = 60, Cao = 90 }
local VONG_TOI_DA = { Thap = 24, Vua = 44, Cao = 64 }
local MAU_GIOT = Color3.fromRGB(200, 198, 180) -- nước đục nên giọt bắn hơi ngả vàng xám

local khoiNuoc: { BasePart } = {}
-- lớp ô sóng (ô vuông nghiêng) đã bỏ: nhìn thành mảng vuông (chủ dự án góp ý 04/12) → sóng chỉ dùng gợn tròn mềm
local SONG_TOI_DA = { Thap = 0, Vua = 0, Cao = 0 }
local O_SONG = 2.6 -- studs mỗi ô sóng
type OSong = { cf: CFrame, ph: number }
local oSong: { OSong } = {}
local manhSong: { Part } = {}
-- xếp lại lưới ô sóng quanh camera (gọi 1 lần / giây)
local function xepSong(camP: Vector3)
	table.clear(oSong)
	for _, n in khoiNuoc do
		if (n.Position - camP).Magnitude < 140 then
			local nx, nz = math.floor(n.Size.X / O_SONG), math.floor(n.Size.Z / O_SONG)
			for i = 0, nx - 1 do
				for j = 0, nz - 1 do
					local lx = -n.Size.X / 2 + (i + 0.5) * (n.Size.X / nx)
					local lz = -n.Size.Z / 2 + (j + 0.5) * (n.Size.Z / nz)
					local cf = n.CFrame * CFrame.new(lx, n.Size.Y / 2 + 0.06, lz)
					if (cf.Position - camP).Magnitude < 70 then
						table.insert(oSong, { cf = cf, ph = (i * 7 + j * 13) % 10 * 0.3 })
					end
				end
			end
		end
	end
	table.sort(oSong, function(a, b)
		return (a.cf.Position - camP).Magnitude < (b.cf.Position - camP).Magnitude
	end)
	local toiDa = math.min(SONG_TOI_DA[hieuUng()], #manhSong)
	for k = #oSong, toiDa + 1, -1 do
		oSong[k] = nil
	end
	-- ô thừa cất xuống dưới đất
	local ps: { BasePart } = {}
	local cfs: { CFrame } = {}
	for k = #oSong + 1, #manhSong do
		table.insert(ps, manhSong[k])
		table.insert(cfs, CFrame.new(0, -500, 0))
	end
	if #ps > 0 then
		workspace:BulkMoveTo(ps, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end
end
local function napNuoc()
	table.clear(khoiNuoc)
	local f = workspace:FindFirstChild("SuCoGiaoThong")
	if not f then
		return
	end
	for _, b in f:GetDescendants() do
		if b.Name == "Nuoc" and b:IsA("BasePart") then
			table.insert(khoiNuoc, b)
		end
	end
end
-- khối nước dưới điểm p (nil nếu không ở chỗ ngập)
local function nuocTai(p: Vector3): BasePart?
	for _, n in khoiNuoc do
		local o = n.CFrame:PointToObjectSpace(p)
		if math.abs(o.X) < n.Size.X / 2 and math.abs(o.Z) < n.Size.Z / 2 and o.Y > -4 and o.Y < 9 then
			return n
		end
	end
	return nil
end

type Giot = { p: Part, vt: Vector3, vt0: Vector3, v: Vector3, mat: number, dang: boolean }
type Vong = { p: Part, vt: Vector3, tuoi: number, song: number, tu: number, den: number, mo: number, dang: boolean }
local giot: { Giot } = {}
local vong: { Vong } = {}
local function taoNuoc()
	for _ = 1, SONG_TOI_DA.Cao do
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Material = Enum.Material.Glass
		p.Color = Color3.fromRGB(150, 148, 124) -- sáng hơn nền một chút: chỗ ô nghiêng bắt ánh trời thành vệt sáng lăn tăn
		p.Transparency = 0.55
		p.Reflectance = 0.45
		p.Size = Vector3.new(O_SONG + 0.05, 0.05, O_SONG + 0.05)
		p.CFrame = CFrame.new(0, -500, 0)
		p.Parent = thuMucNpc
		table.insert(manhSong, p)
	end
	for _ = 1, GIOT_TOI_DA.Cao do
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Ball
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Material = Enum.Material.Glass
		p.Color = MAU_GIOT
		p.Transparency = 0.25
		p.Size = Vector3.one * 0.28
		p.CFrame = CFrame.new(0, -500, 0)
		p.Parent = thuMucNpc
		table.insert(giot, { p = p, vt = Vector3.zero, vt0 = Vector3.zero, v = Vector3.zero, mat = 0, dang = false })
	end
	for _ = 1, VONG_TOI_DA.Cao do
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(196, 194, 172)
		p.Transparency = 1
		p.Size = Vector3.new(0.04, 1, 1)
		p.CFrame = CFrame.new(0, -500, 0)
		p.Parent = thuMucNpc
		table.insert(vong, { p = p, vt = Vector3.zero, tuoi = 0, song = 1, tu = 1, den = 3, mo = 0.5, dang = false })
	end
end

local function phatGiot(vt: Vector3, v: Vector3, mat: number)
	local toiDa = GIOT_TOI_DA[hieuUng()]
	for i = 1, toiDa do
		local g = giot[i]
		if not g.dang then
			g.dang, g.vt, g.v, g.mat = true, vt, v, mat
			g.p.Size = Vector3.one * (0.18 + math.random() * 0.2)
			return
		end
	end
end
local function phatVong(vt: Vector3, tu: number, den: number, song: number, mo: number)
	local toiDa = VONG_TOI_DA[hieuUng()]
	for i = 1, toiDa do
		local o = vong[i]
		if not o.dang then
			o.dang, o.vt, o.tuoi, o.song, o.tu, o.den, o.mo = true, vt, 0, song, tu, den, mo
			return
		end
	end
end

type NguonNuoc = { banh: Vector3, sau: Vector3, truoc: Vector3, phai: Vector3, v: number, oto: boolean }
-- Sửa 11/12 (soát lại): bảng khóa yếu — HumanoidRootPart cũ (hồi sinh / rời game) tự được dọn, không rò bộ nhớ
local viTriCu: { [Instance]: Vector3 } = setmetatable({}, { __mode = "k" }) :: any
local tichGiot: { [any]: number } = {}
local tgVongBanh: { [any]: number } = {}
local tgGonSong = 0
local loiNuoc: Sound? = nil
local nhipNuoc = 0

local function chayNuoc(dt: number, camP: Vector3)
	nhipNuoc += dt
	-- mặt nước: mọi khúc cùng 1 nhịp (lệch nhịp giữa các khúc sẽ thành vạch ngang đường)
	local doBong = 0.2 + 0.05 * math.sin(nhipNuoc * 0.9)
	for _, n in khoiNuoc do
		if (n.Position - camP).Magnitude < 260 then
			n.Reflectance = doBong
		end
	end
	-- lớp "mặt sóng": lưới ô nhỏ 3 × 3 studs phủ trên mặt nước gần camera, mỗi ô nghiêng / nhấp nhô theo sóng
	-- → ánh trời phản chiếu lăn tăn chạy trên mặt nước (sóng sánh)
	if #oSong > 0 then
		local ps0: { BasePart } = {}
		local cfs0: { CFrame } = {}
		for k, o in oSong do
			local m = manhSong[k]
			if not m then
				break
			end
			local p = o.cf.Position
			local x, z = p.X, p.Z
			-- 2 lớp sóng chồng nhau: sóng dài chậm (mềm, dập dềnh) + gợn ngắn nhanh hơn (lăn tăn); không theo ô nên không thấy lưới
			local nghiengX = math.sin(nhipNuoc * 1.1 + x * 0.21 + z * 0.12) * 0.1 + math.sin(nhipNuoc * 2.3 - x * 0.47 + z * 0.39) * 0.05
			local nghiengZ = math.cos(nhipNuoc * 0.95 + z * 0.23 - x * 0.1) * 0.1 + math.cos(nhipNuoc * 2.0 + z * 0.51 + x * 0.33) * 0.05
			local nho = math.sin(nhipNuoc * 1.3 + x * 0.19 + z * 0.15) * 0.06
			table.insert(ps0, m)
			table.insert(cfs0, o.cf * CFrame.new(0, nho, 0) * CFrame.Angles(nghiengX, 0, nghiengZ))
		end
		if #ps0 > 0 then
			workspace:BulkMoveTo(ps0, cfs0, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
	local coNuoc = #khoiNuoc > 0
	-- gợn sóng tự nhiên rải rác trên mặt nước gần camera
	if coNuoc then
		-- nhiều gợn tròn rất mờ, lan chậm, chồng lên nhau → mặt nước lăn tăn mềm (không có cạnh vuông)
		tgGonSong -= dt
		while tgGonSong <= 0 do
			tgGonSong += 0.07
			local n = khoiNuoc[math.random(1, #khoiNuoc)]
			if (n.Position - camP).Magnitude < 160 then
				local o = n.CFrame * CFrame.new((math.random() - 0.5) * n.Size.X * 0.92, n.Size.Y / 2 + 0.02, (math.random() - 0.5) * n.Size.Z * 0.95)
				phatVong(o.Position, 0.4, 2.5 + math.random() * 4.5, 2.4 + math.random() * 1.6, 0.8)
			end
		end
	end
	-- các xe đang lội nước
	local nguon: { NguonNuoc } = {}
	local cuaToiV = 0
	local cuaToiTrong = false
	if coNuoc then
		for _, pl in Players:GetPlayers() do
			local nv = pl.Character
			local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
			if hrp and hrp:IsA("BasePart") and pl:GetAttribute("DangLaiXe") == true then
				local cu = viTriCu[hrp] or hrp.Position
				viTriCu[hrp] = hrp.Position
				local dv = (hrp.Position - cu) * Vector3.new(1, 0, 1)
				local v = if dt > 0 then dv.Magnitude / dt else 0
				if v > 120 then
					v = 0 -- vừa dịch chuyển
				end
				local lv = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
				lv = if lv.Magnitude > 0.01 then lv.Unit else Vector3.new(0, 0, -1)
				local banh = hrp.Position + lv * 2.2
				if (banh - camP).Magnitude < 220 and nuocTai(banh) then
					table.insert(nguon, { banh = banh, sau = hrp.Position - lv * 2.4, truoc = lv, phai = lv:Cross(Vector3.yAxis), v = v, oto = false })
					if pl == nguoiChoi then
						cuaToiV, cuaToiTrong = v, true
					end
				end
			end
		end
		for _, ds in { xeMay, oto } do
			for _, x in ds do
				if x.dang and not x.xa and x.v > 1 then
					local banhP = if x.laOto then x.phan[3] else x.phan[1]
					local than = x.phan[if x.laOto then 1 else 3]
					local cf = than.CFrame
					local banh = banhP.Position
					if (banh - camP).Magnitude < 220 and nuocTai(banh) then
						table.insert(nguon, { banh = banh, sau = cf.Position - cf.LookVector * (x.dai / 2), truoc = cf.LookVector, phai = cf.RightVector, v = x.v, oto = x.laOto })
					end
				end
			end
		end
	end
	for _, ng in nguon do
		local n = nuocTai(ng.banh)
		if n then
			local mat = (n.CFrame * CFrame.new(0, n.Size.Y / 2, 0)).Position.Y
			local k = ng.banh
			local khoa = math.floor(k.X / 3) .. ":" .. math.floor(k.Z / 3)
			-- nước bắn tóe 2 bên bánh trước
			local soGiot = (tichGiot[khoa] or 0) + dt * math.clamp(ng.v * (if ng.oto then 2.6 else 1.4), 0, 60)
			while soGiot >= 1 do
				soGiot -= 1
				local ben = if math.random() < 0.5 then 1 else -1
				local manh = 0.45 + math.min(ng.v, 30) / 22
				local v = ng.phai * ben * (2 + math.random() * 3.5) * manh + Vector3.new(0, (4 + math.random() * 6) * manh, 0) + ng.truoc * ng.v * (0.15 + math.random() * 0.35)
				phatGiot(Vector3.new(k.X, mat + 0.15, k.Z) + ng.phai * ben * (if ng.oto then 2.6 else 0.45), v, mat)
			end
			tichGiot[khoa] = soGiot
			-- gợn ở bánh trước + vệt sóng loang sau đuôi xe
			local tg = (tgVongBanh[khoa] or 0) - dt
			if tg <= 0 then
				tg = 0.18
				phatVong(Vector3.new(k.X, mat + 0.03, k.Z), 0.8, 2 + math.min(ng.v, 30) * 0.12 + (if ng.oto then 3 else 0), 0.8, 0.5)
				phatVong(Vector3.new(ng.sau.X, mat + 0.03, ng.sau.Z), 1.5, 4 + math.min(ng.v, 30) * 0.18 + (if ng.oto then 4 else 0), 1.6, 0.6)
			end
			tgVongBanh[khoa] = tg
		end
	end
	if #nguon == 0 then
		table.clear(tichGiot)
		table.clear(tgVongBanh)
	end
	-- giọt bay theo đường cong rồi rơi xuống mặt nước (tạo gợn nhỏ)
	local ps: { BasePart } = {}
	local cfs: { CFrame } = {}
	for _, g in giot do
		if g.dang then
			g.v -= Vector3.new(0, 70 * dt, 0)
			g.vt += g.v * dt
			if g.vt.Y < g.mat and g.v.Y < 0 then
				g.dang = false
				if math.random() < 0.35 then
					phatVong(Vector3.new(g.vt.X, g.mat + 0.03, g.vt.Z), 0.2, 0.9, 0.45, 0.55)
				end
				table.insert(ps, g.p)
				table.insert(cfs, CFrame.new(0, -500, 0))
			else
				table.insert(ps, g.p)
				table.insert(cfs, CFrame.new(g.vt))
			end
		end
	end
	for _, o in vong do
		if o.dang then
			o.tuoi += dt
			local t = o.tuoi / o.song
			if t >= 1 then
				o.dang = false
				o.p.Transparency = 1
				table.insert(ps, o.p)
				table.insert(cfs, CFrame.new(0, -500, 0))
			else
				local d = o.tu + (o.den - o.tu) * (1 - (1 - t) * (1 - t))
				o.p.Size = Vector3.new(0.05, d, d)
				o.p.Transparency = o.mo + (1 - o.mo) * t
				table.insert(ps, o.p)
				table.insert(cfs, CFrame.new(o.vt) * CFrame.Angles(0, 0, math.rad(90)))
			end
		end
	end
	if #ps > 0 then
		workspace:BulkMoveTo(ps, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end
	-- tiếng lội nước của xe mình
	local am = loiNuoc
	if am then
		local muon = if cuaToiTrong then 0.18 + math.min(cuaToiV, 25) / 25 * 0.5 else 0
		if muon > 0 and not am.IsPlaying then
			am:Play()
		end
		am.Volume += (muon - am.Volume) * math.min(1, dt * 4)
		am.PlaybackSpeed = 0.9 + math.min(cuaToiV, 25) / 25 * 0.35
		if muon == 0 and am.Volume < 0.01 and am.IsPlaying then
			am:Stop()
		end
	end
end

-- tiếng ồn dòng xe (máy nổ, còi xa) to dần theo mức tắc ở chỗ camera
local tiengDong: Sound? = nil
local function taoTiengDong()
	local s = Instance.new("Sound")
	s.Name = "TiengDongXe"
	s.Looped = true
	s.Volume = 0
	s.SoundId = AM_DONG_XE[1]
	AmThanhNhom.Gan(s, "Pho") -- 5.7
	s.Parent = game:GetService("SoundService")
	tiengDong = s
	task.spawn(function()
		for i = 1, #AM_DONG_XE do
			s.SoundId = AM_DONG_XE[i]
			s:Play() -- âm chỉ tải khi được phát (âm lượng 0 nên chưa nghe thấy)
			local den = os.clock() + 6
			while not s.IsLoaded and os.clock() < den do
				task.wait(0.2)
			end
			if s.IsLoaded then
				return
			end
		end
	end)
end
local function capNhatTiengDong()
	local s = tiengDong
	local cam = workspace.CurrentCamera
	if not s or not cam then
		return
	end
	local doan, sQ, _, kc = TacDuong.ViTri(cam.CFrame.Position)
	local m = 0
	if doan and kc < 45 then
		m = math.max(TacDuong.Muc(doan, sQ, true), TacDuong.Muc(doan, sQ, false))
	end
	local muon = ({ [0] = 0, [1] = 0.3, [2] = 0.55, [3] = 0.8 })[m] or 0
	if muon > 0 and not s.IsPlaying then
		s:Play()
	end
	s.Volume += (muon - s.Volume) * 0.35
	if muon == 0 and s.Volume < 0.01 and s.IsPlaying then
		s:Stop()
	end
end

-- đèn NPC: bật Neon từ chạng vạng (17:45) tới 06:00, hoặc khi mưa
local function capNhatDenNpc()
	local g = DongHo.Gio()
	local bat = g >= 17.75 or g < 6 or DongHo.DangMua()
	if bat ~= denBat then
		denBat = bat
		for _, ds in { xeMay, oto } do
			for _, x in ds do
				datDen(x)
			end
		end
	end
	-- mức tắc của từng xe (4 lần / giây là đủ)
	for _, ds in { xeMay, oto } do
		for _, x in ds do
			if x.dang then
				local L = doDai(x.doan)
				x.muc = TacDuong.Muc(x.doan, math.clamp(x.s, 0, L), x.h == 1)
				x.mucTruoc = TacDuong.Muc(x.doan, math.clamp(x.s + x.h * 14, 0, L), x.h == 1)
			end
		end
	end
end

-- ===================== VA CHẠM MỀM GIỮA XE NGƯỜI CHƠI =====================
local chanTu: { [Player]: number } = {} -- bắt đầu bị người này chặn lúc nào
local xuyenDen: { [Player]: number } = {} -- được đi xuyên người này tới lúc nào
local diemHep: { Vector2 } = {}
for _, d in DiemKhu1.diem do
	table.insert(diemHep, Vector2.new(d[6], d[7]))
end

local function choHep(p: Vector3): boolean
	local q = Vector2.new(p.X, p.Z)
	for _, v in diemHep do
		if (v - q).Magnitude < 16 then
			return true -- trước điểm chức năng (quán, cửa hàng xe, nhà trọ, chợ, trường…)
		end
	end
	local doan, _, _, kc = TacDuong.ViTri(p)
	return doan ~= nil and kc < 30 and (BanDo.doan[doan][4] or 3) >= 4 -- trong ngõ
end

local tgHep, hep = 0, false
local function capNhatVaCham(dt: number)
	local c = nc
	if not c then
		return
	end
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
	if nguoiChoi:GetAttribute("DangLaiXe") ~= true or not (hrp and hrp:IsA("BasePart")) then
		c.GD.tranVaCham = nil
		return
	end
	tgHep -= dt
	if tgHep <= 0 then
		tgHep = 0.5
		hep = choHep(hrp.Position)
	end
	if hep then
		c.GD.tranVaCham = nil
		return
	end
	local p = hrp.Position
	local lv = hrp.CFrame.LookVector
	local f = Vector3.new(lv.X, 0, lv.Z)
	f = if f.Magnitude > 0.01 then f.Unit else Vector3.new(0, 0, -1)
	local bay = os.clock()
	local tran = math.huge
	for _, pl in Players:GetPlayers() do
		if pl == nguoiChoi then
			continue
		end
		local h2 = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		if not (h2 and h2:IsA("BasePart")) then
			chanTu[pl] = nil
			continue
		end
		local rel = h2.Position - p
		local truoc = rel:Dot(f)
		local ngang = (Vector3.new(rel.X, 0, rel.Z) - f * truoc).Magnitude
		local chan = truoc > 0 and truoc < 10 and ngang < 2.2 and math.abs(rel.Y) < 5
		if chan and bay < (xuyenDen[pl] or 0) then
			xuyenDen[pl] = bay + 1 -- đang đi xuyên: giữ thêm tới khi tách nhau ra
			continue
		end
		if chan then
			local khe = truoc - 3.4 -- chừa ~1 thân xe
			tran = math.min(tran, math.max(0, khe) * 4)
			if khe < 1 then
				chanTu[pl] = chanTu[pl] or bay
				if bay - (chanTu[pl] :: number) > CHAN_SAU then
					xuyenDen[pl] = bay + 3 -- bị chặn quá 2 giây: đi xuyên người này
					chanTu[pl] = nil
				end
			else
				chanTu[pl] = nil
			end
		else
			chanTu[pl] = nil
		end
	end
	c.GD.tranVaCham = if tran < math.huge then tran else nil
end

-- ===================== 📻 ĐÀI GIAO THÔNG PHỐ (4.3 #126) =====================
-- Có sự cố mới thì hiện 1 dòng thông báo (giọng đọc làm ở 5.7). Chặn đường / chợ họp: báo cho mọi người;
-- ô tô chết máy / ba gác / thủng lốp: chỉ báo khi ở gần (~200 m); ngập: gộp tên các phố ngập vào 1 câu.
local CAU_DAI: { [string]: string } = CauThoai.DAI.SuCo -- 5.1: sửa câu ở Shared/CauThoai (thêm/bớt khóa = đổi loại Đài báo)
local daBao: { [string]: boolean } = {}
-- 5.7 (#155): mỗi tin = chữ hiện + các mẩu giọng (tên trong AmThanhChung.DAI hoặc số = tên phố); giong nil = chỉ hiện chữ
type TinDai = { chu: string, giong: { any }? }
local hangDoi: { TinDai } = {}
local banTinCuoi = -math.huge -- os.clock() lúc bản tin trước kết thúc
local daMua, daCaoDiem = false, false
local khungDai: Frame? = nil
local chuDai: TextLabel? = nil
local daiDangChay = false
local lanDauDai = true

local function taoDai(gui: ScreenGui)
	local f = Instance.new("Frame")
	f.Name = "DaiGiaoThong"
	f.AnchorPoint = Vector2.new(0.5, 1)
	f.Position = UDim2.new(0.5, 0, 1, -184)
	f.Size = UDim2.fromOffset(0, 0)
	f.AutomaticSize = Enum.AutomaticSize.XY
	f.BackgroundColor3 = Color3.fromRGB(20, 40, 70)
	f.BackgroundTransparency = 0.12
	f.Visible = false
	f.Parent = gui
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(0, 10)
	bo.Parent = f
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 6), UDim.new(0, 6)
	dem.Parent = f
	local gh = Instance.new("UISizeConstraint")
	gh.MaxSize = Vector2.new(560, 200)
	gh.Parent = f
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromOffset(0, 0)
	t.AutomaticSize = Enum.AutomaticSize.XY
	t.TextWrapped = true
	t.RichText = true
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Font = Enum.Font.GothamMedium
	t.TextSize = 14
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Parent = f
	local gh2 = Instance.new("UISizeConstraint")
	gh2.MaxSize = Vector2.new(536, 200)
	gh2.Parent = t
	khungDai, chuDai = f, t
end

-- giọng tin sự cố: "<phần trước>" + tên phố + "<phần sau>"; có tên phố chưa có giọng thì chỉ hiện chữ
local function giongSuCo(loai: string, cacTen: { string }): { any }?
	if not AmThanhChung.DAI[loai .. "_Truoc"] then
		return nil
	end
	local mau: { any } = { loai .. "_Truoc" }
	for _, ten in cacTen do
		local i = GiongDocDoan.TEN_PHO[ten]
		if not i then
			return nil
		end
		table.insert(mau, i)
	end
	table.insert(mau, loai .. "_Sau")
	return mau
end

local function hienDai(chu: string, giay: number)
	if khungDai and chuDai then
		chuDai.Text = "📻 <b>Đài Giao thông Phố:</b> " .. chu
		khungDai.Visible = true
		task.wait(giay)
		khungDai.Visible = false
		task.wait(0.4)
	else
		task.wait(giay)
	end
end

-- đọc 1 câu chọn ngẫu nhiên trong nhóm CauThoai.DAI[nhom] (mẩu giọng tên nhom..số, vd "MoDau2"), có thể kèm mẩu đứng trước
local function docCau(nhom: string, truoc: string?)
	local ds = CauThoai.DAI[nhom]
	if not ds or #ds == 0 then
		return
	end
	local k = math.random(1, #ds)
	local mau: { any } = if truoc then { truoc, nhom .. k } else { nhom .. k }
	AmThanhNhom.DocDai(mau)
	hienDai(ds[k], math.max(4, AmThanhNhom.ThoiGianDai(mau) + 0.3))
end

local function chayDai()
	if daiDangChay then
		return
	end
	daiDangChay = true
	task.spawn(function()
		-- bản tin mới (cách bản trước ≥ 2 phút): nhạc hiệu + lời chào ở đầu, câu chúc ở cuối
		local moDau = os.clock() - banTinCuoi >= AmThanhChung.DAI_CAU_HINH.cachBanTin
		if moDau then
			docCau("MoDau", "NhacHieu")
		end
		while #hangDoi > 0 do
			local tin = table.remove(hangDoi, 1) :: TinDai
			local giay = 6.5
			if tin.giong then
				AmThanhNhom.DocDai(tin.giong)
				giay = math.max(giay, AmThanhNhom.ThoiGianDai(tin.giong) + 0.5)
			end
			hienDai(tin.chu, giay)
		end
		if moDau then
			docCau("KetThuc")
		end
		banTinCuoi = os.clock()
		daiDangChay = false
		if #hangDoi > 0 then
			chayDai() -- có tin mới đến trong lúc đang đọc câu kết
		end
	end)
end

local function kiemTraDai()
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
	local toi = if hrp and hrp:IsA("BasePart") then Vector2.new(hrp.Position.X, hrp.Position.Z) else nil
	local conCo: { [string]: boolean } = {}
	local ngapMoi: { string } = {}
	-- 5.7 (#155): tin trời mưa / giờ cao điểm, báo 1 lần lúc vừa bắt đầu (vào game giữa lúc đang mưa thì không báo)
	local mua = DongHo.DangMua()
	local _, tenGio = DongHo.HeSoThoiDiem(nil, mua)
	local caoDiem = string.find(tenGio, "Cao điểm", 1, true) ~= nil
	if not lanDauDai then
		if mua and not daMua and CauThoai.DAI.TroiMua then
			table.insert(hangDoi, { chu = CauThoai.DAI.TroiMua[1], giong = { "TroiMua1" } })
		end
		if caoDiem and not daCaoDiem and CauThoai.DAI.GioCaoDiem then
			table.insert(hangDoi, { chu = CauThoai.DAI.GioCaoDiem[1], giong = { "GioCaoDiem1" } })
		end
	end
	daMua, daCaoDiem = mua, caoDiem
	for _, n in TacDuong.DiemNghen() do
		local mau = CAU_DAI[n.loai]
		if mau then
			local khoa = n.loai .. ":" .. math.floor(n.x / 10) .. ":" .. math.floor(n.z / 10)
			conCo[khoa] = true
			if not daBao[khoa] then
				daBao[khoa] = true
				local lon = n.loai == "DaoDuong" or n.loai == "CayDo" or n.loai == "ChoHop"
				if n.loai == "Ngap" then
					if not table.find(ngapMoi, n.ten) then
						table.insert(ngapMoi, n.ten)
					end
				elseif lon or (not lanDauDai and toi and (Vector2.new(n.x, n.z) - toi).Magnitude < 700) then
					table.insert(hangDoi, { chu = string.format(mau, n.ten), giong = giongSuCo(n.loai, { n.ten }) })
				end
			end
		end
	end
	if #ngapMoi > 0 then
		local ds = {}
		for k = 1, math.min(3, #ngapMoi) do
			ds[k] = ngapMoi[k]
		end
		table.insert(hangDoi, { chu = string.format(CAU_DAI.Ngap, table.concat(ds, ", ") .. (if #ngapMoi > 3 then "…" else "")), giong = giongSuCo("Ngap", ds) })
	end
	-- sự cố đã hết thì quên đi (xảy ra lại chỗ cũ vẫn báo)
	for khoa in daBao do
		if not conCo[khoa] then
			daBao[khoa] = nil
		end
	end
	lanDauDai = false
	if #hangDoi > 0 then
		chayDai()
	end
end

-- ===================== 🧺 CHỢ HỌP: ĐÈN SẠP + NGƯỜI BÁN CỬ ĐỘNG (#126, 05/12) =====================
-- Đèn treo ở sạp (Tag "DenSap") và vũng sáng dưới sạp ("VungDenSap") bật từ chạng vạng tới 06:10 sáng hoặc khi mưa.
-- Người bán (Tag "NguoiBanCho", Attribute "GocNgoi"): chỉ máy mình cho cử động, chỉ trong ~22 m quanh camera:
--   ngồi đung đưa, ngó nghiêng; thỉnh thoảng (10–25 giây) đứng dậy đi vòng ra trước sạp, cúi xếp hàng / chào khách rồi quay về ngồi.
local function capNhatDenSap()
	local g = DongHo.Gio()
	local toi = g >= 17.75 or g < 6.2 or DongHo.DangMua()
	for _, b in CollectionService:GetTagged("DenSap") do
		if b:IsA("BasePart") then
			local muon = if toi then Enum.Material.Neon else Enum.Material.SmoothPlastic
			if b.Material ~= muon then
				b.Material = muon
				b.Color = if toi then Color3.fromRGB(255, 214, 140) else Color3.fromRGB(200, 195, 170)
			end
		end
	end
	for _, v in CollectionService:GetTagged("VungDenSap") do
		if v:IsA("BasePart") then
			local muon = if toi then 0.84 else 1
			if v.Transparency ~= muon then
				v.Transparency = muon
			end
		end
	end
end

type NguoiBanTT = { m: Model, goc: CFrame, cho: number, pha: number, di: boolean, t: number }
local nguoiBanDs: { [Model]: NguoiBanTT } = {}
local function themNguoiBan(inst: Instance)
	if inst:IsA("Model") then
		local g = inst:GetAttribute("GocNgoi")
		if typeof(g) == "CFrame" then
			nguoiBanDs[inst] = { m = inst, goc = g, cho = 4 + math.random() * 16, pha = math.random() * 6, di = false, t = 0 }
		end
	end
end
-- đường đi vòng ra trước sạp (toạ độ trong khung của người bán: −Z là phía sạp / đường, +X dọc phố)
-- mỗi mốc: thời điểm (giây), vị trí, hướng nhìn, độ cúi (rad)
local MOC_DI = {
	{ 0.0, Vector3.new(0, 0, 0), Vector3.new(0, 0, -1), 0 },
	{ 0.5, Vector3.new(0, 0.6, 0), Vector3.new(0, 0, -1), 0 },
	{ 1.7, Vector3.new(2.2, 0.6, 0), Vector3.new(1, 0, 0), 0 },
	{ 3.6, Vector3.new(2.2, 0.6, -4.6), Vector3.new(0, 0, -1), 0 },
	{ 4.2, Vector3.new(2.2, 0.6, -4.6), Vector3.new(-2.2, 0, 2), 0 },
	{ 4.8, Vector3.new(2.2, 0.6, -4.6), Vector3.new(-2.2, 0, 2), 0.45 },
	{ 6.4, Vector3.new(2.2, 0.6, -4.6), Vector3.new(-2.2, 0, 2), 0.45 },
	{ 6.9, Vector3.new(2.2, 0.6, -4.6), Vector3.new(0, 0, 1), 0 },
	{ 8.8, Vector3.new(2.2, 0.6, 0), Vector3.new(0, 0, 1), 0 },
	{ 10.0, Vector3.new(0, 0.6, 0), Vector3.new(-1, 0, 0), 0 },
	{ 10.5, Vector3.new(0, 0, 0), Vector3.new(0, 0, -1), 0 },
}
local function viTriDi(t: number): (CFrame, boolean)
	for k = 1, #MOC_DI - 1 do
		local a, b = MOC_DI[k], MOC_DI[k + 1]
		if t <= b[1] then
			local u = math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1)
			local vt = (a[2] :: Vector3):Lerp(b[2], u)
			local huong = (a[3] :: Vector3):Lerp(b[3], u)
			huong = if huong.Magnitude > 0.01 then huong.Unit else Vector3.new(0, 0, -1)
			local cui = (a[4] :: number) + ((b[4] :: number) - (a[4] :: number)) * u
			local dangDi = ((b[2] :: Vector3) - (a[2] :: Vector3)).Magnitude > 1
			return CFrame.lookAt(vt, vt + huong) * CFrame.Angles(-cui, 0, 0), dangDi
		end
	end
	return CFrame.new(), false
end
local function chayNguoiBan(dt: number, camP: Vector3)
	for m, nb in nguoiBanDs do
		if not m.Parent then
			nguoiBanDs[m] = nil
			continue
		end
		if (nb.goc.Position - camP).Magnitude > 80 then
			continue
		end
		local cf: CFrame
		if nb.di then
			nb.t += dt
			if nb.t >= MOC_DI[#MOC_DI][1] then
				nb.di, nb.cho = false, 10 + math.random() * 15
				cf = nb.goc
			else
				local c, dangDi = viTriDi(nb.t)
				if dangDi then
					c = CFrame.new(0, math.abs(math.sin(nb.t * 9)) * 0.12, 0) * c -- nhún bước
				end
				cf = nb.goc * c
			end
		else
			nb.cho -= dt
			nb.pha += dt
			-- ngồi: ngó nghiêng chậm + nhún nhẹ
			cf = nb.goc * CFrame.Angles(0, math.sin(nb.pha * 0.5) * 0.3, 0) * CFrame.new(0, math.sin(nb.pha * 1.3) * 0.03, 0)
			if nb.cho <= 0 then
				nb.di, nb.t = true, 0
			end
		end
		m:PivotTo(cf)
	end
end

-- ===================== 🛺 BA GÁC ĐỔ HÀNG: NGƯỜI NHẶT HÀNG BỐC LÊN XE (#126, 05/12) =====================
-- Server dựng xe ba gác (Tag "BaGacDo", Attribute "GocXe"), 4 món hàng rơi (Attribute "Roi") và người phụ xe "NguoiNhat".
-- Chỉ máy mình cho cử động, khi camera trong ~30 m: đi tới món gần nhất → cúi nhặt → bê lên → đi về thành xe →
-- nhấc qua thành, đặt lên thùng → món tiếp theo. Xếp xong thì đứng chằng dây. Đi xa rồi quay lại thì làm lại từ đầu.
-- Toạ độ trong khung xe (goc): +X sang phải xe, −Z về đầu kéo; thùng xe rộng x −2,2…2,2, mặt thùng cao 1,8.
type Buoc = { d: number, p0: Vector3, p1: Vector3, y0: number, y1: number, c0: number, c1: number, a0: number, a1: number, cam: number?, dat: number?, di: boolean, tu: CFrame?, toi: CFrame? }
type BaGacTT = { m: Model, goc: CFrame, n: { [string]: BasePart }, hang: { [number]: BasePart }, goc0: { [number]: CFrame }, buoc: { Buoc }, tong: number, t: number, dang: boolean, xong: { [number]: boolean } }
local baGacDs: { [Model]: BaGacTT } = {}
local CHO_XEP = { Vector3.new(1, 0, 3.4), Vector3.new(-1, 0, -0.6), Vector3.new(1, 0, -1.6), Vector3.new(-1, 0, 4.35) }
local X_DUNG_XEP = -2.95 -- chỗ đứng sát thành trái khi xếp hàng
local XOAY_PHAI = math.pi / 2 -- yaw nhìn về +X (quay mặt vào thùng xe); yaw = atan2(x, z), xem huongYaw

local function huongYaw(y: number): Vector3
	return Vector3.new(math.sin(y), 0, math.cos(y))
end
local function yawCua(v: Vector3): number
	return math.atan2(v.X, v.Z)
end
local function lerpGoc(a: number, b: number, u: number): number
	local d = (b - a + math.pi) % (2 * math.pi) - math.pi
	return a + d * u
end
local function muot(u: number): number
	return u * u * (3 - 2 * u)
end

-- đặt dáng người: p (chân, khung xe), yaw, cui (gập người), a (góc tay giơ ra trước), pha bước chân → trả về CFrame chỗ 2 bàn tay
local function datDang(tt: BaGacTT, p: Vector3, yaw: number, cui: number, a: number, pha: number, di: boolean): CFrame
	local B = tt.goc * CFrame.lookAt(p, p + huongYaw(yaw))
	local nhun = if di then math.abs(math.sin(pha)) * 0.1 else 0
	local lac = if di then math.sin(pha) * 0.5 else 0
	local hong = B * CFrame.new(0, 1.4 + nhun, 0) * CFrame.Angles(-cui, 0, 0)
	local n = tt.n
	n.Chan1.CFrame = B * CFrame.new(-0.35, 1.4 + nhun, 0) * CFrame.Angles(lac, 0, 0) * CFrame.new(0, -0.7, 0)
	n.Chan2.CFrame = B * CFrame.new(0.35, 1.4 + nhun, 0) * CFrame.Angles(-lac, 0, 0) * CFrame.new(0, -0.7, 0)
	n.Than.CFrame = hong * CFrame.new(0, 0.9, 0)
	n.Dau.CFrame = hong * CFrame.new(0, 2.3, 0) * CFrame.Angles(math.min(cui, 0.7), 0, 0) -- ngẩng nhẹ khi cúi
	local vai = hong * CFrame.new(0, 1.6, 0)
	local aTay = if a < 0.05 and di then lac * 0.6 else a
	n.Tay1.CFrame = vai * CFrame.new(-0.95, 0, 0) * CFrame.Angles(aTay, 0, 0) * CFrame.new(0, -0.75, 0)
	n.Tay2.CFrame = vai * CFrame.new(0.95, 0, 0) * CFrame.Angles(if a < 0.05 and di then -aTay else aTay, 0, 0) * CFrame.new(0, -0.75, 0)
	local tay = vai * CFrame.Angles(a, 0, 0) * CFrame.new(0, -1.5, 0)
	return CFrame.new(tay.Position) * B.Rotation
end

local function taoBuocBaGac(tt: BaGacTT)
	local ds: { Buoc } = {}
	local p, yaw, cui, a = Vector3.new(-4.2, 0, 3.0), XOAY_PHAI, 1.1, 1.1
	local function them(d: number, p1: Vector3, y1: number, c1: number, a1: number, cam: number?, di: boolean, dat: number?)
		table.insert(ds, { d = d, p0 = p, p1 = p1, y0 = yaw, y1 = y1, c0 = cui, c1 = c1, a0 = a, a1 = a1, cam = cam, di = di, dat = dat })
		p, yaw, cui, a = p1, y1, c1, a1
	end
	local function diToi(dich: Vector3, cam: number?, tocDo: number)
		local v = dich - p
		if v.Magnitude < 0.3 then
			return
		end
		local yDi = yawCua(v)
		them(0.35, p, yDi, if cam then 0.1 else 0, a, cam, false)
		them(math.max(0.5, v.Magnitude / tocDo), dich, yDi, if cam then 0.1 else 0, a, cam, true)
	end
	-- thứ tự nhặt: món gần thành xe trước
	local thuTu: { number } = {}
	for k in tt.hang do
		table.insert(thuTu, k)
	end
	local loCho = tt.goc:Inverse()
	table.sort(thuTu, function(x, y)
		-- món nằm gần thành trái xe (x lớn hơn) nhặt trước
		return (loCho * tt.goc0[x]).Position.X > (loCho * tt.goc0[y]).Position.X
	end)
	for i, k in thuTu do
		local q = (loCho * tt.goc0[k]).Position
		local choDung = Vector3.new(q.X - 1.45, 0, q.Z)
		if i > 1 then
			diToi(choDung, nil, 4.5)
		else
			p = choDung
		end
		them(0.3, p, XOAY_PHAI, cui, a, nil, false)
		them(0.8, p, XOAY_PHAI, 1.1, 1.1, nil, false) -- cúi xuống
		them(0.6, p, XOAY_PHAI, 1.15, 1.15, nil, false) -- lựa tay ôm hàng
		them(0.75, p, XOAY_PHAI, 0.12, 1.35, k, false) -- bê lên
		local slot = CHO_XEP[((i - 1) % #CHO_XEP) + 1]
		diToi(Vector3.new(X_DUNG_XEP, 0, slot.Z), k, 3.4)
		them(0.35, p, XOAY_PHAI, 0.12, 1.35, k, false)
		them(0.6, p, XOAY_PHAI, 0.2, 2.3, k, false) -- nhấc qua thành xe
		them(0.6, p, XOAY_PHAI, 0.35, 1.7, nil, false, k) -- đặt lên thùng
		them(0.45, p, XOAY_PHAI, 0.05, 0, nil, false)
		them(0.7, p, XOAY_PHAI, 0, 0, nil, false) -- phủi tay, thở
	end
	-- xếp xong: ra giữa thành xe chằng dây (vòng lặp riêng ở cuối)
	diToi(Vector3.new(X_DUNG_XEP, 0, 1.2), nil, 4.5)
	them(0.4, p, XOAY_PHAI, 0.1, 1.6, nil, false)
	tt.buoc = ds
	local tong = 0
	for _, b in ds do
		tong += b.d
	end
	tt.tong = tong
	-- vị trí cuối của từng món trên thùng
	for i, k in thuTu do
		local slot = CHO_XEP[((i - 1) % #CHO_XEP) + 1]
		local h = tt.hang[k]
		for _, b in ds do
			if b.dat == k then
				b.toi = tt.goc * CFrame.new(slot.X, 1.8 + h.Size.Y / 2, slot.Z)
			end
		end
	end
end

-- Sửa 11/12 (soát lại): ba gác đang chờ "NguoiNhat" tải về (StreamingEnabled), tránh mở 2 lượt chờ cho cùng 1 model
local baGacDangCho: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local CHI_NGUOI_NHAT = { "Chan1", "Chan2", "Than", "Dau", "Tay1", "Tay2" }

local function themBaGac(inst: Instance, daCho: boolean?)
	if not inst:IsA("Model") then
		return
	end
	local g = inst:GetAttribute("GocXe")
	if typeof(g) ~= "CFrame" then
		return
	end
	local nn = inst:FindFirstChild("NguoiNhat")
	local du = nn ~= nil
	if nn then
		for _, ten in CHI_NGUOI_NHAT do
			local bp = nn:FindFirstChild(ten)
			if not (bp and bp:IsA("BasePart")) then
				du = false
				break
			end
		end
	end
	if not du then
		-- Sửa 11/12 (soát lại): model ba gác có thể tới trước con "NguoiNhat" / các khúc người (StreamingEnabled).
		-- Trước đây bỏ qua vĩnh viễn (người nhặt đứng im) → giờ chờ trong 1 luồng riêng (tối đa ~15 s) rồi thử lại 1 lần.
		if daCho or baGacDangCho[inst] then
			return
		end
		baGacDangCho[inst] = true
		task.spawn(function()
			local nnCho = inst:WaitForChild("NguoiNhat", 15)
			if nnCho then
				for _, ten in CHI_NGUOI_NHAT do
					if not nnCho:WaitForChild(ten, 5) then
						break
					end
				end
			end
			baGacDangCho[inst] = nil
			if nnCho and inst.Parent and not baGacDs[inst :: Model] then
				themBaGac(inst, true)
			end
		end)
		return
	end
	local nnDu = nn :: Instance
	local n: { [string]: BasePart } = {}
	for _, ten in CHI_NGUOI_NHAT do
		n[ten] = nnDu:FindFirstChild(ten) :: BasePart
	end
	local hang: { [number]: BasePart } = {}
	local goc0: { [number]: CFrame } = {}
	for _, c in inst:GetChildren() do
		local k = c:GetAttribute("Roi")
		if c:IsA("BasePart") and typeof(k) == "number" then
			hang[k] = c
			goc0[k] = c.CFrame
		end
	end
	local tt: BaGacTT = { m = inst, goc = g, n = n, hang = hang, goc0 = goc0, buoc = {}, tong = 0, t = 0, dang = false, xong = {} }
	taoBuocBaGac(tt)
	baGacDs[inst] = tt
end

local function chayBaGac(dt: number, camP: Vector3)
	for m, tt in baGacDs do
		if not m.Parent then
			baGacDs[m] = nil
			continue
		end
		local gan = (tt.goc.Position - camP).Magnitude < 110
		if not gan then
			if tt.dang then
				-- đi xa: trả hàng về chỗ rơi để lần sau tới gần lại thấy nhặt từ đầu
				tt.dang, tt.t = false, 0
				for k, h in tt.hang do
					h.CFrame = tt.goc0[k]
				end
				for _, bc in tt.buoc do
					bc.tu = nil
				end
			end
			continue
		end
		tt.dang = true
		tt.t += dt
		local t = tt.t
		if t >= tt.tong then
			-- chằng dây: 2 tay kéo lên kéo xuống, người hơi ngả
			local u = t - tt.tong
			local cuoi = tt.buoc[#tt.buoc]
			datDang(tt, cuoi.p1, cuoi.y1, 0.1 + math.sin(u * 4) * 0.08, 1.9 + math.sin(u * 5.2) * 0.45, 0, false)
			continue
		end
		for _, b in tt.buoc do
			if t <= b.d then
				local u = math.clamp(t / b.d, 0, 1)
				local um = if b.di then u else muot(u)
				local pos = b.p0:Lerp(b.p1, um)
				local tay = datDang(tt, pos, lerpGoc(b.y0, b.y1, um), b.c0 + (b.c1 - b.c0) * um, b.a0 + (b.a1 - b.a0) * um, (tt.t * 9), b.di)
				if b.cam then
					local h = tt.hang[b.cam]
					if h then
						h.CFrame = tay
					end
				elseif b.dat then
					local h = tt.hang[b.dat]
					if h and b.toi then
						-- lần đầu vào bước đặt: nhớ chỗ đang cầm để trượt mượt xuống thùng
						if not b.tu then
							b.tu = h.CFrame
						end
						h.CFrame = (b.tu :: CFrame):Lerp(b.toi, um)
					end
				end
				break
			end
			t -= b.d
		end
	end
end

-- 🔧 HÀNG VÁ XE VỈA HÈ: thợ + khách chờ cử động (Tag "NguoiDong"; Attribute "Kieu" = "Tho" | "Khach", "GocNgoi")
-- Người có 2 đùi, 2 cẳng, thân, đầu, 2 tay. Dáng tính theo: H (độ cao hông: 1,1 ghế đẩu · 1,5 ghế nhựa · 2,6 đứng),
-- cui (gập người), góc 2 tay, lắc chân khi đi, quay đầu. Chỉ máy mình vẽ, trong ~22 m quanh camera.
type BuocNg = { d: number, p0: Vector3, p1: Vector3, y0: number, y1: number, H0: number, H1: number, c0: number, c1: number, l0: number, l1: number, r0: number, r1: number, di: boolean, rung: number, ngo: number, sam: string? }
type NguoiTT = { m: Model, G: CFrame, kieu: string, p: { [string]: BasePart }, sam: { BasePart }, chau: CFrame?, dt: BasePart?, buoc: { BuocNg }, tong: number, t: number }
local nguoiDongDs: { [Model]: NguoiTT } = {}

local function yawTuLook(v: Vector3): number
	return math.atan2(-v.X, -v.Z) -- yaw 0 = nhìn về −Z của khung ngồi
end

-- đặt dáng; trả về CFrame giữa 2 bàn tay và CFrame bàn tay phải
local function dangNguoi(tt: NguoiTT, B: CFrame, H: number, cui: number, aL: number, aR: number, lac: number, dauYaw: number, ds: { BasePart }, cfs: { CFrame }): (CFrame, CFrame)
	local p = tt.p
	local R = B.RightVector
	local function doan(ten: string, a: Vector3, b: Vector3)
		local bp = p[ten]
		if bp then
			table.insert(ds, bp)
			table.insert(cfs, CFrame.fromMatrix((a + b) / 2, R, (b - a).Unit))
		end
	end
	local dy = 1.3 - H
	local f = math.sqrt(math.max(0, 1.69 - dy * dy))
	for k, x in { -0.38, 0.38 } do
		local xoay = if k == 1 then lac else -lac
		local hong = B * Vector3.new(x, H, 0)
		local dui = B:VectorToWorldSpace(CFrame.Angles(xoay, 0, 0) * Vector3.new(0, dy, -f))
		local goi = hong + dui
		local cang = B:VectorToWorldSpace(CFrame.Angles(xoay * 0.4, 0, 0) * Vector3.new(0, -1.3, 0))
		doan("Dui" .. k, hong, goi)
		doan("Cang" .. k, goi, goi + cang)
	end
	local hongCF = B * CFrame.new(0, H, 0) * CFrame.Angles(-cui, 0, 0)
	local function dat(ten: string, cf: CFrame)
		local bp = p[ten]
		if bp then
			table.insert(ds, bp)
			table.insert(cfs, cf)
		end
	end
	dat("Than", hongCF * CFrame.new(0, 0.9, 0))
	local dau = hongCF * CFrame.new(0, 2.3, 0) * CFrame.Angles(math.min(cui, 0.6) * 0.6, dauYaw, 0)
	dat("Dau", dau)
	local mu = tt.m:FindFirstChild("Mu")
	if mu then
		-- mũ lưỡi trai: 2 khối "Mu" theo đầu
		local k = 0
		for _, c in tt.m:GetChildren() do
			if c.Name == "Mu" and c:IsA("BasePart") then
				k += 1
				table.insert(ds, c)
				table.insert(cfs, if k == 1 then dau * CFrame.new(0, 0.6, 0) else dau * CFrame.new(0, 0.45, -0.7))
			end
		end
	end
	local vai = hongCF * CFrame.new(0, 1.6, 0)
	local tayL = vai * CFrame.new(-0.95, 0, 0) * CFrame.Angles(aL, 0, 0)
	local tayR = vai * CFrame.new(0.95, 0, 0) * CFrame.Angles(aR, 0, 0)
	dat("Tay1", tayL * CFrame.new(0, -0.7, 0))
	dat("Tay2", tayR * CFrame.new(0, -0.7, 0))
	local banL = (tayL * CFrame.new(0, -1.4, 0)).Position
	local banR = tayR * CFrame.new(0, -1.4, 0)
	return CFrame.new((banL + banR.Position) / 2) * B.Rotation, banR
end

local function taoBuocNguoi(tt: NguoiTT, diemPhu: CFrame?)
	local ds: { BuocNg } = {}
	local p, yaw, H, c, l, r = Vector3.zero, 0, (tt.m:GetAttribute("CaoHong") :: number?) or 1.2, 0.3, 0.9, 1.2
	local sam: string? = "chau"
	local function them(d: number, p1: Vector3, y1: number, H1: number, c1: number, l1: number, r1: number, di: boolean?, rung: number?, ngo: number?)
		table.insert(ds, { d = d, p0 = p, p1 = p1, y0 = yaw, y1 = y1, H0 = H, H1 = H1, c0 = c, c1 = c1, l0 = l, l1 = l1, r0 = r, r1 = r1, di = di == true, rung = rung or 0, ngo = ngo or 0, sam = sam })
		p, yaw, H, c, l, r = p1, y1, H1, c1, l1, r1
	end
	local Hngoi = H
	local function diToi(dich: Vector3, yawCuoi: number)
		local v = dich - p
		if v.Magnitude > 0.3 then
			local yd = yawTuLook(v)
			them(0.4, p, yd, 2.6, 0.05, 0, 0)
			them(math.max(0.6, v.Magnitude / 3.2), dich, yd, 2.6, 0.05, 0, 0, true)
		end
		them(0.4, p, yawCuoi, 2.6, 0.05, 0, 0)
	end
	local pPhu, yPhu = Vector3.new(0, 0, -1.5), 0
	if diemPhu then
		local lc = tt.G:ToObjectSpace(diemPhu)
		pPhu, yPhu = Vector3.new(lc.X, 0, lc.Z), yawTuLook(lc.LookVector)
	end
	if tt.kieu == "ChuQuanTra" then -- 4.5 (#128): bà chủ quán trà đá ngồi ghế đẩu sau tủ
		them(4.0, p, 0, Hngoi, 0.15, 0.3, 0.5, false, 0, 0.5) -- ngồi ngó ra đường
		them(0.6, p, 0, Hngoi, 0.45, 0.4, 1.45)
		them(2.6, p, 0, Hngoi, 0.45, 0.4, 1.45, false, 0.05) -- cầm ấm rót trà
		them(0.5, p, 0, Hngoi, 0.15, 0.3, 0.5)
		for _ = 1, 3 do -- cắn hạt hướng dương
			them(0.35, p, 0, Hngoi, 0.1, 0.3, 2.5)
			them(0.6, p, 0, Hngoi, 0.1, 0.3, 2.5)
			them(0.4, p, 0, Hngoi, 0.1, 0.3, 0.6)
		end
		them(3.0, p, 0.35, Hngoi, 0.05, 0.6, 0.6, false, 0.3, 0.4) -- quay sang chém gió, khua tay
		them(0.6, p, 0, Hngoi, 0.15, 0.3, 0.5)
	elseif tt.kieu == "KhachTra" then -- khách NPC ngồi ghế nhựa uống trà, cắn hạt, nói chuyện
		them(3.5 + math.random() * 2, p, 0, Hngoi, 0.2, 0.5, 1.0, false, 0.28, 0.35) -- nói chuyện, khua tay
		them(0.5, p, 0, Hngoi, 0.1, 0.4, 2.55)
		them(1.4, p, 0, Hngoi, -0.05, 0.4, 2.55) -- ngửa cổ uống trà
		them(0.5, p, 0, Hngoi, 0.2, 0.4, 1.0)
		them(2.5, p, 0.5, Hngoi, 0.1, 0.4, 1.0, false, 0, 0.6) -- quay ra ngó phố
		for _ = 1, 2 do
			them(0.35, p, 0, Hngoi, 0.1, 0.3, 2.4)
			them(0.5, p, 0, Hngoi, 0.1, 0.3, 2.4)
			them(0.35, p, 0, Hngoi, 0.1, 0.3, 1.0)
		end
		them(1.2, p, 0, Hngoi, -0.2, 0.9, 1.1, false, 0.12) -- cười ngả người
		them(0.5, p, 0, Hngoi, 0.2, 0.5, 1.0)
	elseif tt.kieu == "Tho" then
		sam = "tay"
		them(0.6, p, 0, Hngoi, 0.6, 1.75, 1.75)
		them(6.0, p, 0, Hngoi, 0.6, 1.75, 1.75, false, 0.18) -- nhúng săm vào chậu, xoay tìm lỗ thủng
		them(0.6, p, 0, Hngoi, 0.3, 1.3, 1.3)
		them(1.4, p, 0.25, Hngoi, 0.3, 1.3, 1.3, false, 0.05) -- giơ săm lên soi
		them(0.5, p, 0, Hngoi, 0.6, 1.7, 1.7)
		sam = "chau"
		them(0.4, p, 0, Hngoi, 0.4, 0.2, 0.2)
		them(0.7, p, 0, 2.6, 0.05, 0, 0) -- đứng dậy
		local goc0 = p
		diToi(pPhu, yPhu)
		them(0.5, p, yPhu, 2.6, 0.25, 0.4, 1.35)
		them(3.0, p, yPhu, 2.6, 0.25, 0.4, 1.35, false, 0.06) -- cầm dây hơi bơm
		diToi(goc0, 0)
		them(0.7, p, 0, Hngoi, 0.2, 0.3, 0.3) -- ngồi xuống
		them(0.5, p, 0, Hngoi, 0.85, 1.5, 1.5)
		them(5.0, p, 0, Hngoi, 0.85, 1.5, 1.5, false, 0.3) -- với ra bánh sau ráp săm
		them(0.6, p, 0, Hngoi, 0.3, 0.6, 0.6)
		them(1.2, p, 0.3, Hngoi, 0.3, 0.6, 0.6) -- nghỉ tay, ngó ra đường
		them(0.6, p, 0, Hngoi, 0.6, 1.75, 1.75)
	else
		them(0.5, p, 0, Hngoi, 0.3, 0.9, 1.25)
		them(10 + math.random() * 6, p, 0, Hngoi, 0.3, 0.9, 1.25) -- xem điện thoại
		them(0.6, p, 0, Hngoi, 0.05, 0.3, 0.6)
		them(3.0, p, 0, Hngoi, 0.05, 0.3, 0.6, false, 0, 0.7) -- ngẩng lên ngó quanh
		them(0.6, p, 0, Hngoi, 0.3, 0.9, 1.25)
		them(7 + math.random() * 5, p, 0, Hngoi, 0.3, 0.9, 1.25)
		them(0.7, p, 0, 2.6, 0.05, 0.1, 0.5) -- đứng dậy
		local goc0 = p
		diToi(pPhu, yPhu)
		them(0.5, p, yPhu, 2.6, 0.05, 1.1, 1.1)
		them(4.0, p, yPhu, 2.6, 0.05, 1.1, 1.1, false, 0, 0.35) -- khoanh tay đứng xem thợ làm / xem xe mình
		diToi(goc0, 0)
		them(0.7, p, 0, Hngoi, 0.2, 0.6, 0.9) -- ngồi lại
		them(0.5, p, 0, Hngoi, 0.3, 0.9, 1.25)
	end
	tt.buoc = ds
	local tong = 0
	for _, b in ds do
		tong += b.d
	end
	tt.tong = tong
	tt.t = math.random() * tong
end

local function themNguoiDong(inst: Instance)
	if not inst:IsA("Model") then
		return
	end
	local G = inst:GetAttribute("GocNgoi")
	local kieu = inst:GetAttribute("Kieu")
	if typeof(G) ~= "CFrame" or typeof(kieu) ~= "string" then
		return
	end
	local p: { [string]: BasePart } = {}
	local sam: { BasePart } = {}
	for _, c in inst:GetChildren() do
		if c:IsA("BasePart") then
			if c.Name == "Sam" then
				table.insert(sam, c)
			elseif c.Name ~= "Mu" then
				p[c.Name] = c
			end
		end
	end
	local chau = inst:GetAttribute("ChauNuoc")
	local tt: NguoiTT = { m = inst, G = G, kieu = kieu, p = p, sam = sam, chau = if typeof(chau) == "CFrame" then chau else nil, dt = p.DienThoai or p.CamTay, buoc = {}, tong = 0, t = 0 }
	local phu = inst:GetAttribute(if kieu == "Tho" then "DiemBom" else "XemXe")
	taoBuocNguoi(tt, if typeof(phu) == "CFrame" then phu else nil)
	nguoiDongDs[inst] = tt
end

local function chayNguoiDong(dt: number, camP: Vector3)
	local ds: { BasePart } = {}
	local cfs: { CFrame } = {}
	for m, tt in nguoiDongDs do
		if not m.Parent then
			nguoiDongDs[m] = nil
			continue
		end
		if (tt.G.Position - camP).Magnitude > 80 then
			continue
		end
		tt.t = (tt.t + dt) % tt.tong
		local t = tt.t
		for _, b in tt.buoc do
			if t <= b.d then
				local u = math.clamp(t / b.d, 0, 1)
				local um = if b.di then u else u * u * (3 - 2 * u)
				local pos = b.p0:Lerp(b.p1, um)
				local yaw = lerpGoc(b.y0, b.y1, um)
				local B = tt.G * CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
				local lac = if b.di then math.sin(tt.t * 8) * 0.45 else 0
				local song = math.sin(tt.t * 7)
				local aL = b.l0 + (b.l1 - b.l0) * um + song * b.rung
				local aR = b.r0 + (b.r1 - b.r0) * um - song * b.rung
				if b.di then
					aL, aR = -lac * 0.7, lac * 0.7
				end
				local H = b.H0 + (b.H1 - b.H0) * um + (if b.di then math.abs(lac) * 0.12 else 0)
				local giua, banR = dangNguoi(tt, B, H, b.c0 + (b.c1 - b.c0) * um, aL, aR, lac, math.sin(tt.t * 1.1) * b.ngo, ds, cfs)
				if tt.dt then
					table.insert(ds, tt.dt)
					if tt.dt.Name == "CamTay" then -- cốc trà / ấm trà: luôn đứng thẳng trong tay
						table.insert(cfs, CFrame.new((banR * CFrame.new(0, -0.1, -0.15)).Position) * tt.G.Rotation * CFrame.Angles(0, 0, math.pi / 2))
					else
						table.insert(cfs, banR * CFrame.new(0, -0.15, -0.25) * CFrame.Angles(math.rad(-70), 0, 0))
					end
				end
				-- săm: theo tay khi đang nhúng / soi, nằm trong chậu khi làm việc khác
				if #tt.sam > 0 then
					local tam = if b.sam == "tay" then giua * CFrame.new(0, -0.15, -0.3) else nil
					for k, sp in tt.sam do
						local g = math.rad(k * 45)
						table.insert(ds, sp)
						if tam then
							table.insert(cfs, tam * CFrame.Angles(0, 0, g) * CFrame.new(0.55, 0, 0) * CFrame.Angles(math.pi / 2, 0, 0))
						elseif tt.chau then
							table.insert(cfs, tt.chau * CFrame.Angles(0, g, 0) * CFrame.new(0.55, 0, 0))
						end
					end
				end
				break
			end
			t -= b.d
		end
	end
	if #ds > 0 then
		workspace:BulkMoveTo(ds, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- ===================== KHỞI TẠO =====================
local daKhoiTao = false
-- 4.7 (#133): khối ô tô / buýt NPC có chắn đường xe mình không? Dò như Blockcast phía trước xe (hộp bản thân nới ra `nua`
-- studs mỗi bên). Đã chồng sẵn lên nhau thì bỏ qua để xe không bao giờ kẹt trong ô tô (ô tô NPC đi xuyên qua mình được).
-- Trả về (quãng đi được tới lúc chạm, xe NPC) hoặc nil.
local function quaKhe(p: number, d: number, h: number, vao: number, ra: number): (number, number)
	if math.abs(d) < 1e-6 then
		if math.abs(p) >= h then
			return 1, 0 -- song song và nằm ngoài: không chạm
		end
		return vao, ra
	end
	local t1, t2 = (-h - p) / d, (h - p) / d
	if t1 > t2 then
		t1, t2 = t2, t1
	end
	return math.max(vao, t1), math.min(ra, t2)
end
function GiaoThong.OtoChan(goc: Vector3, chieu: Vector3, dai: number, nua: number): (number?, any)
	local tot: number? = nil
	local xeTot: Xe? = nil
	for _, x in oto do
		local than = x.phan[1]
		if not (x.dang and than) then
			continue
		end
		local cf = than.CFrame
		local rel = cf.Position - goc
		local tam = dai + x.dai
		if math.abs(rel.Y) > 5 or rel.X * rel.X + rel.Z * rel.Z > tam * tam then
			continue
		end
		local p = cf:PointToObjectSpace(goc)
		local d = cf:VectorToObjectSpace(chieu)
		local hx, hz = x.rong / 2 + nua, x.dai / 2 + nua
		if math.abs(p.X) < hx and math.abs(p.Z) < hz then
			continue
		end
		local vao, ra = quaKhe(p.X, d.X, hx, 0, dai)
		vao, ra = quaKhe(p.Z, d.Z, hz, vao, ra)
		if vao <= ra and (not tot or vao < tot) then
			tot, xeTot = vao, x
		end
	end
	return tot, xeTot
end
-- ô tô NPC bấm còi (bị mình đâm vào)
function GiaoThong.CoiOto(x: any)
	local coi = x and x.coi
	if coi and coi:IsA("Sound") and not coi.IsPlaying then
		coi:Play()
	end
end

function GiaoThong.KhoiTao(c: NgCanh)
	-- 4.7 (#133): cho Client/LaiThuXe dò va khối ô tô NPC
	c.GD.otoChan = GiaoThong.OtoChan
	c.GD.coiOto = GiaoThong.CoiOto
	if daKhoiTao then
		return
	end
	daKhoiTao = true
	nc = c
	c.GD.tac = TacDuong
	taoNhan(c.gui)
	taoDai(c.gui)
	local f = Instance.new("Folder")
	f.Name = "XeNPC"
	f.Parent = workspace
	thuMucNpc = f
	-- tạo sẵn kho xe (ở dưới đất, chưa hiện), chia nhỏ cho khỏi khựng lúc vào game
	-- Sửa 13/12 (🟠8 mới): chỉ dựng đủ cho mức đang chọn (trước đây luôn dựng mức Cao: 80 xe máy + 8 ô tô + 2 buýt,
	-- ~1.000 Part và ~90 Sound trên cả điện thoại). Người chơi nâng mức trong Cài đặt thì dựng thêm phần thiếu.
	-- Hạ mức thì giữ kho cũ (xe thừa nằm im dưới đất, phanCong chỉ dùng tới số của mức mới).
	local dangDungKho = false
	local function damBaoKho()
		if dangDungKho then
			return
		end
		dangDungKho = true
		while true do
			local muc = hieuUng()
			local soOto, soBuyt = 0, 0
			for _, x in oto do
				if x.kieu == "Buyt" then
					soBuyt += 1
				else
					soOto += 1
				end
			end
			if #xeMay >= SO_NPC[muc] and soOto >= SO_OTO[muc] and soBuyt >= SO_BUYT[muc] then
				break
			end
			for i = #xeMay + 1, SO_NPC[muc] do
				local r = i % 10
				table.insert(xeMay, taoXe(i, if r <= 4 then "Ga" elseif r <= 8 then "So" else "Dap"))
				if i % 10 == 0 then
					task.wait()
				end
			end
			for i = soOto + 1, SO_OTO[muc] do
				table.insert(oto, taoXe(100 + i, "Oto"))
			end
			for i = soBuyt + 1, SO_BUYT[muc] do
				table.insert(oto, taoXe(200 + i, "Buyt"))
			end
			-- vòng lại: lỡ người chơi đổi mức lần nữa trong lúc đang dựng
		end
		dangDungKho = false
	end
	task.spawn(function()
		damBaoKho()
		taoKhoi()
		taoNuoc()
	end)
	nguoiChoi:GetAttributeChangedSignal("CaiDat_HieuUng"):Connect(function()
		task.spawn(damBaoKho)
	end)
	do
		local am = Instance.new("Sound")
		am.Name = "LoiNuoc"
		am.SoundId = AM_LOI_NUOC
		am.Looped = true
		am.Volume = 0
		AmThanhNhom.Gan(am, "Xe") -- 5.7: tiếng xe mình lội nước
		am.Parent = game:GetService("SoundService")
		loiNuoc = am
	end
	taoTiengDong()
	task.defer(napDen)
	-- người bán chợ họp (mô hình do server dựng, tải về theo StreamingEnabled)
	for _, m in CollectionService:GetTagged("NguoiBanCho") do
		themNguoiBan(m)
	end
	CollectionService:GetInstanceAddedSignal("NguoiBanCho"):Connect(themNguoiBan)
	CollectionService:GetInstanceRemovedSignal("NguoiBanCho"):Connect(function(m)
		nguoiBanDs[m :: Model] = nil
	end)
	-- ba gác đổ hàng + người sửa xe thủng lốp
	for _, m in CollectionService:GetTagged("BaGacDo") do
		themBaGac(m)
	end
	CollectionService:GetInstanceAddedSignal("BaGacDo"):Connect(themBaGac)
	for _, m in CollectionService:GetTagged("NguoiDong") do
		themNguoiDong(m)
	end
	CollectionService:GetInstanceAddedSignal("NguoiDong"):Connect(themNguoiDong)
	Players.PlayerRemoving:Connect(function(pl)
		chanTu[pl], xuyenDen[pl] = nil, nil
	end)
	RunService.Heartbeat:Connect(function(dt)
		capNhatVaCham(dt)
		chayXe(dt)
		local cam = workspace.CurrentCamera
		if cam and #khoi > 0 then
			bamCoi(dt, cam.CFrame.Position)
			chayKhoi(dt, cam.CFrame.Position)
		end
		if cam and #giot > 0 then
			chayNuoc(dt, cam.CFrame.Position)
		end
		if cam then
			chayNguoiBan(dt, cam.CFrame.Position)
			chayBaGac(dt, cam.CFrame.Position)
			chayNguoiDong(dt, cam.CFrame.Position)
		end
	end)
	-- việc chậm: giới hạn tắc + đèn + tiếng ồn 4 lần / giây, phân công xe NPC 1 lần / giây, nạp lại đèn tín hiệu 10 giây / lần
	task.spawn(function()
		local dem = 0
		local daBaoLoi = false
		-- Sửa 13/12 (🟠9 mới): thân vòng bọc pcall. Trước đây 1 lỗi (vd vật bị streaming gỡ giữa chừng) làm vòng chết hẳn:
		-- GD.tranTac giữ giá trị cuối (kẹt tốc độ tắc cả phiên), đèn / xe NPC đứng im.
		local function motNhip()
			capNhatTran()
			capNhatDenNpc()
			capNhatTiengDong()
			capNhatDenSap()
			-- đèn vàng nhấp nháy trên rào chắn (4.3): sáng 0,5 giây / tắt 0,5 giây
			local sang = (dem // 2) % 2 == 0
			for _, den in CollectionService:GetTagged("DenCanhBao") do
				if den:IsA("BasePart") then
					den.Material = if sang then Enum.Material.Neon else Enum.Material.SmoothPlastic
					den.Color = if sang then Color3.fromRGB(255, 185, 30) else Color3.fromRGB(110, 80, 20)
				end
			end
			-- đèn khẩn cấp ô tô chết máy (cam, nháy cùng nhịp)
			for _, den in CollectionService:GetTagged("DenKhanCap") do
				if den:IsA("BasePart") then
					den.Material = if sang then Enum.Material.Neon else Enum.Material.SmoothPlastic
					den.Color = if sang then Color3.fromRGB(255, 140, 20) else Color3.fromRGB(120, 70, 20)
				end
			end
			dem += 1
			if dem % 4 == 0 and dem >= 24 then
				kiemTraDai() -- chờ ~6 giây sau khi vào game mới báo (đợi dữ liệu tắc về)
			end
			if dem % 4 == 0 then
				napNuoc()
				local camS = workspace.CurrentCamera
				if camS and #manhSong > 0 then
					xepSong(camS.CFrame.Position)
				end
				local cam = workspace.CurrentCamera
				if cam then
					local ok, loi = pcall(phanCong, cam.CFrame)
					if not ok then
						warn("[GiaoThong] " .. tostring(loi))
					end
				end
			end
			if dem % 40 == 0 then
				napDen()
			end
		end
		while true do
			local ok, loi = pcall(motNhip)
			if not ok then
				if not daBaoLoi then
					daBaoLoi = true
					warn("[GiaoThong] vòng 0,25 giây lỗi: " .. tostring(loi))
				end
				local c = nc
				if c then
					c.GD.tranTac = nil -- lỗi thì trả tốc độ về bình thường, không kẹt
				end
			end
			task.wait(0.25)
		end
	end)
end

return GiaoThong
