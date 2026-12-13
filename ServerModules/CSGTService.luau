--!strict
-- CSGTService (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER — bước 4.10 phần 1 (#138) + phần 2
-- CSGT tuần tra lưu động (LỘ TRÌNH mục D4), phần 1: đội tuần tra + chốt tạm + kiểm tra mũ / bằng lái + phạt tiền.
--   • Số đội: 1 đội / 5 người chơi, ít nhất 1, tối đa 4. Mỗi đội 2 CSGT trên 2 xe máy trắng, đèn xoay xanh đỏ,
--     đồng phục cách điệu (áo kaki + áo phản quang, mũ trắng), KHÔNG phù hiệu, KHÔNG chữ viết tắt thật (#30).
--   • Đội chạy ~35 km/h theo tuyến tìm đường (đúng chiều phố một chiều), điểm đến chọn theo trọng số tuyến tuần tra
--     (Shared/CSGTKhu1.tuyen). Server chỉ gửi "chặng" (dãy điểm + giờ bắt đầu + tốc độ) qua Attribute; máy người chơi
--     tự cho xe chạy mượt theo chặng (đỡ tốn mạng, không gửi vị trí mỗi khung hình).
--   • Thỉnh thoảng đội lập CHỐT TẠM 2–3 phút ở 1 trong 15 điểm trên phố hoặc 5 đầu ngõ (đầu ngõ ~1/3 số lần):
--     biển "TRẠM KIỂM SOÁT", cọc tiêu, 1 CSGT đứng giữa làn vẫy gậy, 1 CSGT đứng cạnh 2 xe đỗ.
--   • MỌI xe máy đi tới vùng chốt đều bị tuýt (xe đạp không). Attribute "CSGTDung" khóa ga + lái; "CSGTTapLe" = chỗ
--     xe tự tấp sát lề. Xe dừng hẳn thì tự xuống xe (bước về phía vỉa hè), CSGT đứng cạnh xe đi bộ tới
--     (Attribute DiTu / DiDen / DiT0 / DiGiay trên Model "CSGTDung", client tự cho bước đi), rồi mới kiểm tra.
--     Kiểm tra xong CSGT đi về chỗ cũ, người chơi tự lên xe đi tiếp (anh chốt 11/12).
--     Màn kiểm tra ~5 giây: mũ bảo hiểm (Attribute "DoiMu"), bằng lái ("BangA1"; xe 50 cc không cần), giấy tờ xe.
--   • Phạt theo giá xe đang lái (LỘ TRÌNH mục D1): không mũ 2%, không bằng 5% (chưa tạm giữ xe tới bản 1.3).
--     Không đủ tiền: trừ hết số đang có, không để âm, không hiện gói Robux.
--   • Luật công bằng (D4.5): miễn kiểm tra 3 phút sau mỗi lần bị kiểm tra; không kiểm tra người vào game chưa đủ 2 phút;
--     không lập chốt trong vùng an toàn; đi đúng luật thì thời gian bị dừng được cộng bù vào đơn đang chạy.
--   • KHÔNG đưa chốt vào dữ liệu tắc đường / bản đồ / chỉ đường (tránh "báo chốt", #30).
-- Remote: Remotes/CSGT (RemoteEvent). Client → server: "NopPhat". Server → client: "Tuyt", "KiemTra", "Xong", "DaNop", "Huy".
-- 4.10 PHẦN 2 (bắt lỗi khi đang chạy, CSGTViPham): đội tuần tra thấy vượt đèn đỏ / ngược chiều / vỉa hè / quá tốc độ /
--   không mũ thì tuýt dừng (TuytTuanTra), chốt ghi lỗi chờ + máy bắn tốc độ; lỗi thêm vào đúng biên bản "KiemTra".
--   Xe đạp chỉ bị dừng khi vượt đèn đỏ. Đêm khuya ít đội, trời mưa ít lập chốt + chạy 30 km/h. Không thêm Remote mới.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local ServerModules = ServerStorage:WaitForChild("ServerModules")
local Shared = ReplicatedStorage:WaitForChild("Shared")

-- Sửa 11/12 (soát lại): CSGTKhu1 (vị trí chốt, điểm bắn tốc độ) chuyển sang ServerStorage/ServerModules — client
-- không đọc được nữa (chống "báo chốt", #30)
local CSGT = require(ServerModules:WaitForChild("CSGTKhu1") :: ModuleScript) :: any
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local TimDuong = require(Shared:WaitForChild("TimDuong") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local EconomyService = require(ServerModules:WaitForChild("EconomyService")) :: any
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard")) :: any
local XeService = require(ServerModules:WaitForChild("XeService")) :: any
local OrderService = require(ServerModules:WaitForChild("OrderService")) :: any
local GiamSat = require(ServerModules:WaitForChild("GiamSat")) :: any
-- 4.10 phần 2: CSGT bắt lỗi khi đang chạy (vượt đèn đỏ, ngược chiều, vỉa hè, quá tốc độ, máy bắn tốc độ)
local ViPham = require(ServerModules:WaitForChild("CSGTViPham") :: ModuleScript) :: any
local Luat = require(Shared:WaitForChild("CSGTLuatChung") :: ModuleScript) :: any -- sửa 13/12: % phạt mũ / bằng lấy chung 1 chỗ

local CSGTService = {}

-- ===================== CẤU HÌNH (cân lại khi playtest, 6.7) =====================
local V_TUAN_TRA = DonVi.KmhSangStudsGiay(35) -- ~35 km/h
local NGUOI_MOI_DOI = 5
local TOI_DA_DOI = 4
local CHOT_GIAY = { 120, 180 } -- đứng chốt 2–3 phút
local NGHI_GIUA_CHOT = { 45, 100 } -- giây tuần tra giữa 2 lần lập chốt
local KHONG_CHOT_DAU = 120 -- 2 phút đầu: server mới mở không lập chốt, người mới vào không bị kiểm tra
local MIEN_KIEM_TRA = 180 -- miễn kiểm tra 3 phút sau mỗi lần bị kiểm tra
local VUNG_CHOT = 14 -- studs quanh CSGT đứng giữa làn: chắc chắn bị tuýt
local TAM_TUYT = 48 -- studs: xe đang chạy TỚI chốt trong tầm này thì bị tuýt từ xa (dừng đúng trước chốt)
local XA_BO_DI = 35 -- studs: đang kiểm tra mà đi xa hơn thì coi như bỏ đi (vẫn bị trừ tiền phạt nếu có lỗi)
local KIEM_TRA_GIAY = 7.7 -- client hiện dần từng dòng, sau mốc này mới nộp được (11/12: 4,6 + 3,1 giây CSGT giơ tay chào, chào hỏi)
local TU_NOP_SAU = 25 -- không bấm "Nộp phạt" thì tự nộp sau 25 giây
local LECH_LAN = 4 -- xe tuần tra chạy lệch phải khỏi tim đường
-- Sửa 13/12 (🟡): % phạt mũ / bằng lấy từ CSGTLuatChung.PHAN_TRAM_PHAT (trước đây giữ số riêng, cân bằng 1 chỗ không ăn)
local PHAT = { KhongMu = Luat.PHAN_TRAM_PHAT.KhongMu / 100, KhongBang = Luat.PHAN_TRAM_PHAT.KhongBang / 100 }
-- dừng xe như ngoài đời (anh chốt 11/12): tuýt → xe tự tấp sát lề → tự xuống xe → CSGT đi bộ tới → kiểm tra
local CHO_XUONG_XE = 12 -- giây tối đa chờ xe tấp lề + xuống xe (quá thì CSGT vẫn đi tới kiểm tra)
local V_DI_BO = 7 -- studs/giây (~7 km/h) CSGT đi bộ tới chỗ người chơi
local CACH_NGUOI = 3 -- CSGT đứng cách người chơi khi kiểm tra

-- màu đồng phục cách điệu (không phải màu / phù hiệu thật)
local MAU_AO = Color3.fromRGB(205, 190, 125)
local MAU_QUAN = Color3.fromRGB(62, 74, 64)
local MAU_PHAN_QUANG = Color3.fromRGB(190, 230, 60)
local MAU_DA = Color3.fromRGB(214, 170, 130)
local MAU_MU = Color3.fromRGB(245, 245, 242)
local MAU_XE = Color3.fromRGB(240, 240, 238)
local DEN = Color3.fromRGB(28, 28, 30)

-- ===================== DỮ LIỆU CHỐT =====================
type Chot = {
	ma: string,
	ten: string, -- tên phố / ngõ (hiện trên biên bản)
	ngo: boolean,
	p: Vector2, -- chỗ đứng chốt (phố: lề phải; ngõ: trong ngõ ~7 m)
	h: Vector2, -- hướng xe tới chốt (phố) / hướng từ phố vào ngõ (ngõ)
	rong: number, -- bề rộng lòng đường / ngõ (studs)
	tam: Vector2, -- tâm vùng bắt xe (chỗ CSGT đứng giữa làn)
	dich: Vector2, -- chỗ đội tuần tra chạy tới trước khi dựng chốt
	dangCo: any, -- đội đang đứng chốt này (nil = trống)
	maDoan: string?, -- Sửa 11/12 (soát lại): mã đoạn BanDoKhu1 của chốt phố (CSGTKhu1.chot cột 2) → giới hạn máy bắn
}
local dsChot: { Chot } = {}
local vungAnToan: { { p: Vector2, r: number } } = {}

local function trongVungAnToan(p: Vector2): boolean
	for _, v in vungAnToan do
		if (p - v.p).Magnitude < v.r then
			return true
		end
	end
	return false
end

local diemBan: { [string]: Vector2 } = {} -- 4.10 phần 2: chỗ máy bắn tốc độ của chốt phố (CSGTKhu1.chot cột 7, 8)

local function napChot()
	for _, v in CSGT.vungAnToan do
		table.insert(vungAnToan, { p = Vector2.new(v[1], v[2]), r = v[3] })
	end
	for _, c in CSGT.chot do
		local p, h = Vector2.new(c[3], c[4]), Vector2.new(c[5], c[6]).Unit
		local trai = Vector2.new(h.Y, -h.X) -- bên trái hướng xe chạy (phía lòng đường so với lề phải)
		local d = BanDo.doan[c[2]]
		local rong = if d then (d[7] or 20) else 20
		local ch: Chot = {
			ma = "P" .. c[1], ten = c[9], ngo = false, p = p, h = h, rong = rong,
			tam = p + trai * math.min(4, rong / 4 + 1), dich = p + h * 12, dangCo = nil,
			maDoan = tostring(c[2]),
		}
		if typeof(c[7]) == "number" and typeof(c[8]) == "number" then
			diemBan[ch.ma] = Vector2.new(c[7], c[8])
		end
		if not trongVungAnToan(p) then
			table.insert(dsChot, ch)
		end
	end
	for _, c in CSGT.chotNgo do
		local p, h = Vector2.new(c[3], c[4]), Vector2.new(c[5], c[6]).Unit
		local ch: Chot = {
			ma = "N" .. c[1], ten = c[8], ngo = true, p = p, h = h, rong = c[7] or 11,
			tam = p, dich = p - h * 24, dangCo = nil,
		}
		if not trongVungAnToan(p) then
			table.insert(dsChot, ch)
		end
	end
end

-- tuyến tuần tra: { đoạn, trọng số } (đường lớn đi nhiều hơn, ngõ không đi)
local dsTuyen: { { doan: number, w: number } } = {}
local tongTuyen = 0
local function napTuyen()
	for doan, w in CSGT.tuyen do
		if TimDuong.DiemDoan[doan] then
			table.insert(dsTuyen, { doan = doan, w = w })
			tongTuyen += w
		end
	end
end

local function giuaDoan(doan: number): Vector2
	local ds, tl = TimDuong.DiemDoan[doan], TimDuong.TichLuyDoan[doan]
	local nua = tl[#tl] / 2
	for k = 1, #ds - 1 do
		if tl[k + 1] >= nua then
			local t = (nua - tl[k]) / math.max(0.01, tl[k + 1] - tl[k])
			return ds[k]:Lerp(ds[k + 1], t)
		end
	end
	return ds[1]
end

local rng = Random.new()
local function diemTuanTraNgauNhien(tu: Vector2?, kcMin: number, kcMax: number): Vector2?
	for _ = 1, 20 do
		local r = rng:NextNumber() * tongTuyen
		local chon = dsTuyen[1]
		for _, t in dsTuyen do
			r -= t.w
			if r <= 0 then
				chon = t
				break
			end
		end
		if chon then
			local p = giuaDoan(chon.doan)
			local kc = if tu then (p - tu).Magnitude else kcMin
			if kc >= kcMin and kc <= kcMax and not trongVungAnToan(p) then
				return p
			end
		end
	end
	return nil
end

-- ===================== DỰNG HÌNH (khối thô, không logo / phù hiệu) =====================
local thamSoDat = RaycastParams.new()
thamSoDat.FilterType = Enum.RaycastFilterType.Include
local function matDat(x: number, z: number): number
	local khu = workspace:FindFirstChild("Khu1")
	if khu then
		local ds: { Instance } = {}
		for _, ten in { "Duong", "ViaHe", "BoVia", "NenLot" } do
			local f = khu:FindFirstChild(ten)
			if f then
				table.insert(ds, f)
			end
		end
		thamSoDat.FilterDescendantsInstances = ds
	end
	local kq = workspace:Raycast(Vector3.new(x, 80, z), Vector3.new(0, -120, 0), thamSoDat)
	return if kq then kq.Position.Y else 3.5
end

-- đi ngang từ q theo `huong` (mỗi 0,5 stud, tối đa `toiDa`) tới bó vỉa / vỉa hè đầu tiên → điểm cách mép lề `cach` studs
-- (cach âm = vượt qua mép, lên vỉa hè). Không thấy lề (ngõ sát tường nhà) thì trả nil.
-- Dùng dò lề thật vì điểm chốt trong dữ liệu có khi nằm giữa làn phải, cách bó vỉa vài mét.
local thamSoLe = RaycastParams.new()
thamSoLe.FilterType = Enum.RaycastFilterType.Include
local function satLe(q: Vector2, huong: Vector2, toiDa: number, cach: number): Vector2?
	local khu = workspace:FindFirstChild("Khu1")
	if not khu then
		return nil
	end
	local ds: { Instance } = {}
	for _, ten in { "Duong", "ViaHe", "BoVia" } do
		local f = khu:FindFirstChild(ten)
		if f then
			table.insert(ds, f)
		end
	end
	thamSoLe.FilterDescendantsInstances = ds
	local duong = khu:FindFirstChild("Duong")
	local d = 0
	while d <= toiDa do
		local x = q + huong * d
		local kq = workspace:Raycast(Vector3.new(x.X, 80, x.Y), Vector3.new(0, -120, 0), thamSoLe)
		if kq and duong and not kq.Instance:IsDescendantOf(duong) then
			return q + huong * math.max(0, d - cach)
		end
		d += 0.5
	end
	return nil
end

local function cf2(p: Vector2, huong: Vector2, yThem: number?): CFrame
	local y = matDat(p.X, p.Y) + (yThem or 0)
	local v = Vector3.new(p.X, y, p.Y)
	return CFrame.lookAt(v, v + Vector3.new(huong.X, 0, huong.Y))
end

-- khối: neo = true (đứng yên) hoặc hàn vào `goc` (đi theo xe)
local function khoi(cha: Instance, ten: string, kt: Vector3, cf: CFrame, mau: Color3, goc: BasePart?, vl: Enum.Material?, hinh: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = kt
	p.CFrame = cf
	p.Color = mau
	p.Material = vl or Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	if hinh then
		p.Shape = hinh
	end
	if goc then
		p.Anchored = false
		p.Massless = true
		local w = Instance.new("WeldConstraint")
		w.Part0 = goc
		w.Part1 = p
		w.Parent = p
	else
		p.Anchored = true
	end
	p.Parent = cha
	return p
end

-- khối va chạm vô hình (neo) cho đồ của chốt: xe người chơi (dò Blockcast, RespectCanCollide) và nhân vật đi bộ
-- không đi xuyên qua CSGT, cọc tiêu, biển, xe đỗ. Hình trang trí vẫn tắt va chạm cho nhẹ.
local function chan(cha: Instance, kt: Vector3, cf: CFrame)
	local p = Instance.new("Part")
	p.Name = "VaCham"
	p.Size = kt
	p.CFrame = cf
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = true
	p.CanQuery = true
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = cha
end

-- xe máy tuần tra (khung -Z là đầu xe), gốc ở mặt đất dưới tâm xe
local function dungXe(ten: string): Model
	local m = Instance.new("Model")
	m.Name = ten
	local g = Instance.new("Part")
	g.Name = "Goc"
	g.Size = Vector3.new(1, 0.2, 1)
	g.Transparency = 1
	g.Anchored = true
	g.CanCollide, g.CanTouch, g.CanQuery = false, false, false
	g.CFrame = CFrame.new()
	g.Parent = m
	m.PrimaryPart = g
	local G = g.CFrame
	khoi(m, "XeThan", Vector3.new(1.0, 1.0, 3.2), G * CFrame.new(0, 1.35, 0.1), MAU_XE, g)
	khoi(m, "Yen", Vector3.new(0.9, 0.3, 1.9), G * CFrame.new(0, 2.0, 0.5), DEN, g)
	khoi(m, "Yem", Vector3.new(0.9, 1.3, 0.6), G * CFrame.new(0, 1.65, -1.55), MAU_XE, g)
	khoi(m, "CoLai", Vector3.new(0.3, 1.4, 0.3), G * CFrame.new(0, 2.0, -1.6) * CFrame.Angles(math.rad(-20), 0, 0), Color3.fromRGB(70, 70, 75), g)
	khoi(m, "TayLai", Vector3.new(1.9, 0.18, 0.18), G * CFrame.new(0, 2.7, -1.4), Color3.fromRGB(70, 70, 75), g)
	khoi(m, "DenPha", Vector3.new(0.5, 0.4, 0.2), G * CFrame.new(0, 2.45, -1.95), Color3.fromRGB(240, 240, 225), g, Enum.Material.Neon)
	khoi(m, "Banh", Vector3.new(0.4, 1.5, 1.5), G * CFrame.new(0, 0.75, -1.75), DEN, g, nil, Enum.PartType.Cylinder)
	khoi(m, "Banh", Vector3.new(0.4, 1.5, 1.5), G * CFrame.new(0, 0.75, 1.75), DEN, g, nil, Enum.PartType.Cylinder)
	-- thùng sau xe trắng, 1 vạch xanh (không chữ, không logo)
	khoi(m, "Thung", Vector3.new(1.4, 1.1, 1.1), G * CFrame.new(0, 2.55, 1.75), MAU_XE, g)
	khoi(m, "VachThung", Vector3.new(1.44, 0.22, 1.14), G * CFrame.new(0, 2.6, 1.75), Color3.fromRGB(40, 90, 200), g)
	-- đèn xoay xanh – đỏ (client nháy luân phiên)
	khoi(m, "CotDen", Vector3.new(0.15, 1.0, 0.15), G * CFrame.new(0, 3.55, 1.95), Color3.fromRGB(70, 70, 75), g)
	khoi(m, "DenXanh", Vector3.new(0.45, 0.35, 0.35), G * CFrame.new(-0.28, 4.15, 1.95), Color3.fromRGB(40, 110, 255), g, Enum.Material.Neon)
	khoi(m, "DenDo", Vector3.new(0.45, 0.35, 0.35), G * CFrame.new(0.28, 4.15, 1.95), Color3.fromRGB(255, 40, 40), g, Enum.Material.Neon)
	-- người lái (ngồi), Attribute LaNguoi để ẩn khi xuống xe đứng chốt
	local function nguoiPhan(ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material?, hinh: Enum.PartType?)
		local p = khoi(m, ten, kt, cf, mau, g, vl, hinh)
		p:SetAttribute("LaNguoi", true)
	end
	for _, x in { -0.35, 0.35 } do
		nguoiPhan("Dui", Vector3.new(0.6, 0.55, 1.3), G * CFrame.new(x, 2.4, -0.05), MAU_QUAN)
		nguoiPhan("Cang", Vector3.new(0.55, 1.4, 0.55), G * CFrame.new(x * 1.3, 1.75, -0.7), MAU_QUAN)
	end
	local ng = G * CFrame.new(0, 3.3, 0.4) * CFrame.Angles(math.rad(-10), 0, 0)
	nguoiPhan("Than", Vector3.new(1.5, 1.8, 0.8), ng, MAU_AO)
	nguoiPhan("AoPhanQuang", Vector3.new(1.56, 1.2, 0.86), ng * CFrame.new(0, 0.15, 0), MAU_PHAN_QUANG)
	nguoiPhan("VachPhanQuang", Vector3.new(1.58, 0.16, 0.88), ng * CFrame.new(0, -0.15, 0), Color3.fromRGB(205, 208, 212))
	nguoiPhan("Dau", Vector3.new(1.0, 1.0, 1.0), G * CFrame.new(0, 4.7, 0.25), MAU_DA)
	nguoiPhan("Mu", Vector3.new(1.3, 1.3, 1.3), G * CFrame.new(0, 5.0, 0.25), MAU_MU, nil, Enum.PartType.Ball)
	nguoiPhan("KinhMu", Vector3.new(0.9, 0.3, 0.1), G * CFrame.new(0, 4.85, -0.33), Color3.fromRGB(40, 45, 55))
	for _, x in { -0.85, 0.85 } do
		local vai = (G * CFrame.new(x, 3.9, 0.3)).Position
		local tay = (G * CFrame.new(x, 2.8, -1.3)).Position
		nguoiPhan("Tay", Vector3.new(0.45, 0.45, (tay - vai).Magnitude), CFrame.lookAt((vai + tay) / 2, tay), MAU_AO)
	end
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	return m
end

local function anNguoi(xe: Model, an: boolean)
	for _, p in xe:GetChildren() do
		if p:IsA("BasePart") and p:GetAttribute("LaNguoi") then
			p.Transparency = if an then 1 else 0
		end
	end
end

-- CSGT đứng (khung -Z là hướng nhìn), coGay = tay phải giơ gậy (client vẫy)
local function nguoiDung(cha: Instance, ten: string, cf: CFrame, coGay: boolean): Model
	local m = Instance.new("Model")
	m.Name = ten
	for _, x in { -0.35, 0.35 } do
		khoi(m, "Chan", Vector3.new(0.6, 2.2, 0.6), cf * CFrame.new(x, 1.1, 0), MAU_QUAN)
	end
	khoi(m, "Than", Vector3.new(1.5, 1.9, 0.8), cf * CFrame.new(0, 3.15, 0), MAU_AO)
	khoi(m, "AoPhanQuang", Vector3.new(1.56, 1.3, 0.86), cf * CFrame.new(0, 3.3, 0), MAU_PHAN_QUANG)
	khoi(m, "VachPhanQuang", Vector3.new(1.58, 0.16, 0.88), cf * CFrame.new(0, 3.0, 0), Color3.fromRGB(205, 208, 212))
	khoi(m, "Dau", Vector3.new(1.0, 1.0, 1.0), cf * CFrame.new(0, 4.6, 0), MAU_DA)
	khoi(m, "Mu", Vector3.new(1.3, 1.3, 1.3), cf * CFrame.new(0, 4.9, 0), MAU_MU, nil, nil, Enum.PartType.Ball)
	khoi(m, "KinhMu", Vector3.new(0.9, 0.3, 0.1), cf * CFrame.new(0, 4.75, -0.58), Color3.fromRGB(40, 45, 55))
	chan(m, Vector3.new(2, 5.4, 1.2), cf * CFrame.new(0, 2.7, 0))
	khoi(m, "TayTrai", Vector3.new(0.45, 1.7, 0.45), cf * CFrame.new(-0.98, 3.15, 0), MAU_AO)
	if coGay then
		-- vai phải; tay giơ chéo lên ~130° so với buông thõng (client lắc quanh vai)
		local vai = cf * CFrame.new(0.98, 3.95, 0)
		local tay = vai * CFrame.Angles(0, 0, math.rad(130))
		khoi(m, "TayVay", Vector3.new(0.45, 1.7, 0.45), tay * CFrame.new(0, -0.85, 0), MAU_AO)
		khoi(m, "Gay", Vector3.new(0.25, 1.5, 0.25), tay * CFrame.new(0, -2.4, 0), Color3.fromRGB(245, 245, 245))
		khoi(m, "DauGay", Vector3.new(0.27, 0.5, 0.27), tay * CFrame.new(0, -3.0, 0), Color3.fromRGB(220, 40, 40))
		m:SetAttribute("VaiCF", vai)
	else
		khoi(m, "TayPhai", Vector3.new(0.45, 1.7, 0.45), cf * CFrame.new(0.98, 3.15, 0), MAU_AO)
	end
	-- gốc Model = chân CSGT (client đặt lại khi CSGT đi bộ tới người chơi); "Goc" = chỗ đứng ban đầu
	m.WorldPivot = cf
	m:SetAttribute("Goc", cf)
	m.Parent = cha
	return m
end

local function coc(cha: Instance, p: Vector2)
	local y = matDat(p.X, p.Y)
	local cf = CFrame.new(p.X, y, p.Y)
	khoi(cha, "DeCoc", Vector3.new(1.3, 0.15, 1.3), cf * CFrame.new(0, 0.08, 0), Color3.fromRGB(30, 30, 30))
	khoi(cha, "Coc", Vector3.new(0.6, 1.6, 0.6), cf * CFrame.new(0, 0.95, 0), Color3.fromRGB(245, 110, 20))
	khoi(cha, "VachCoc", Vector3.new(0.64, 0.28, 0.64), cf * CFrame.new(0, 1.15, 0), Color3.fromRGB(245, 245, 245))
	chan(cha, Vector3.new(1.3, 2.6, 1.3), cf * CFrame.new(0, 1.3, 0))
end

-- biển "TRẠM KIỂM SOÁT" quay mặt về phía xe đang tới
local function bien(cha: Instance, p: Vector2, matHuong: Vector2)
	local y = matDat(p.X, p.Y)
	local v = Vector3.new(p.X, y, p.Y)
	local cf = CFrame.lookAt(v, v + Vector3.new(matHuong.X, 0, matHuong.Y))
	for _, x in { -1.6, 1.6 } do
		khoi(cha, "ChanBien", Vector3.new(0.2, 3.0, 0.2), cf * CFrame.new(x, 1.5, 0), Color3.fromRGB(80, 80, 85))
	end
	local bang = khoi(cha, "BienKiemSoat", Vector3.new(4.2, 2.2, 0.2), cf * CFrame.new(0, 3.6, 0), Color3.fromRGB(250, 250, 250))
	khoi(cha, "VienBien", Vector3.new(4.4, 2.4, 0.16), cf * CFrame.new(0, 3.6, 0.05), Color3.fromRGB(210, 40, 40))
	chan(cha, Vector3.new(4.4, 4.8, 0.5), cf * CFrame.new(0, 2.4, 0))
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.CanvasSize = Vector2.new(420, 220)
	sg.LightInfluence = 0.3
	sg.MaxDistance = 220
	sg.Parent = bang
	local function dong(chu: string, y0: number, cao: number, co: number, mau: Color3)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.new(1, -20, 0, cao)
		t.Position = UDim2.fromOffset(10, y0)
		t.Text = chu
		t.TextSize = co
		t.Font = Enum.Font.GothamBlack
		t.TextColor3 = mau
		t.TextWrapped = true
		t.Parent = sg
	end
	dong("TRẠM KIỂM SOÁT", 30, 80, 50, Color3.fromRGB(200, 30, 30))
	dong("Giảm tốc độ · Dừng xe khi có hiệu lệnh", 120, 70, 26, Color3.fromRGB(30, 35, 45))
end

-- ===================== ĐỘI TUẦN TRA =====================
type Doi = {
	so: number,
	mo: Model,
	xeA: Model,
	xeB: Model,
	viTri: Vector2,
	huong: Vector2,
	trangThai: string, -- "Chay" | "Chot"
	chot: Chot?,
	chotMo: Model?,
	chotKe: number, -- os.clock() sớm nhất được lập chốt tiếp
	phien: number, -- tăng khi bị ngắt (lệnh thử Studio)
	lenh: { chot: Chot, giay: number, chay: boolean? }?, -- chay: 4.10 phần 2, chạy tới chỗ dừng rồi mới dựng
	thoi: boolean, -- thừa đội: chạy xong chặng thì giải tán
	huy: boolean,
	-- chặng đang chạy (để tính vị trí khi bị ngắt giữa chừng)
	diem: { Vector3 },
	tl: { number },
	t0: number,
}
local thuMuc: Folder? = nil
local dsDoi: { Doi } = {}
local soDoiDaTao = 0
local batDauLuc = 0

-- Sửa 11/12 (soát lại): chế độ tải (StreamingEnabled) của Model đội tuần tra.
--   • ĐANG CHẠY: giữ Persistent. Server chỉ đặt xe ở đầu/cuối chặng, máy người chơi tự cho xe chạy theo chặng
--     (Client/CSGT.datXe) → vị trí THẬT trên server của xe có thể cách chỗ xe đang hiện cả km. Nếu để Atomic, engine
--     tải/bỏ Model theo vị trí trên server nên xe tuần tra chạy ngang mặt người chơi sẽ không hiện (mà vẫn tuýt được).
--   • ĐANG ĐỨNG CHỐT: xe đã đặt đúng chỗ chốt trên server → Atomic: máy ở xa không cần giữ đội này (giảm lộ chốt).
local function datCheDoTai(doi: Doi, cheDo: Enum.ModelStreamingMode)
	if doi.mo.ModelStreamingMode ~= cheDo then
		local ok, loi = pcall(function()
			doi.mo.ModelStreamingMode = cheDo
		end)
		if not ok then
			warn("[CSGT] không đổi được ModelStreamingMode: " .. tostring(loi))
		end
	end
end

local function cho(doi: Doi, giay: number): boolean
	local het = os.clock() + giay
	local ph = doi.phien
	while os.clock() < het do
		task.wait(math.min(0.5, math.max(0.03, het - os.clock())))
		if doi.phien ~= ph or doi.huy then
			return false
		end
	end
	return true
end

-- vị trí trên chặng ở quãng s
local function viTriChang(doi: Doi, s: number): (Vector3, Vector3)
	local d, tl = doi.diem, doi.tl
	if #d < 2 then
		local p = d[1] or Vector3.new(doi.viTri.X, 3.5, doi.viTri.Y)
		return p, Vector3.new(doi.huong.X, 0, doi.huong.Y)
	end
	s = math.clamp(s, 0, tl[#tl])
	for k = 1, #d - 1 do
		if s <= tl[k + 1] or k == #d - 1 then
			local t = (s - tl[k]) / math.max(0.01, tl[k + 1] - tl[k])
			local v = d[k + 1] - d[k]
			return d[k]:Lerp(d[k + 1], math.clamp(t, 0, 1)), if v.Magnitude > 0.01 then v.Unit else Vector3.new(0, 0, -1)
		end
	end
	return d[#d], Vector3.new(0, 0, -1)
end

-- chạy tới điểm `den` theo tuyến tìm đường (đúng chiều phố một chiều). false nếu bị ngắt / không tìm được đường
local function diToi(doi: Doi, den: Vector2): boolean
	local kq = TimDuong.Tim(doi.viTri, den, doi.huong)
	if not kq or #kq.diem < 2 then
		task.wait(1)
		return false
	end
	-- lệch sang làn phải + độ cao mặt đường
	local goc = kq.diem
	local diem: { Vector3 } = {}
	for i, dt in goc do
		local truoc = goc[math.max(1, i - 1)].p
		local sau = goc[math.min(#goc, i + 1)].p
		local v = sau - truoc
		local phai = if v.Magnitude > 0.01 then Vector2.new(-v.Unit.Y, v.Unit.X) else Vector2.zero
		local q = dt.p + phai * LECH_LAN
		local moi = Vector3.new(q.X, matDat(q.X, q.Y), q.Y)
		if #diem == 0 or (moi - diem[#diem]).Magnitude > 0.5 then
			table.insert(diem, moi)
		end
	end
	if #diem < 2 then
		task.wait(1)
		return false
	end
	local tl = { 0 }
	local chuoi = table.create(#diem)
	for k, p in diem do
		if k > 1 then
			tl[k] = tl[k - 1] + (p - diem[k - 1]).Magnitude
		end
		chuoi[k] = string.format("%.1f,%.2f,%.1f", p.X, p.Y, p.Z)
	end
	doi.diem, doi.tl = diem, tl
	-- 4.10 phần 2: tốc độ tuần tra theo thời tiết (35 km/h, mưa 30 km/h); máy người chơi đọc Attribute "V"
	local V = DonVi.KmhSangStudsGiay(ViPham.TocDoTuanTra())
	doi.t0 = workspace:GetServerTimeNow()
	doi.trangThai = "Chay"
	doi.mo:SetAttribute("V", V)
	doi.mo:SetAttribute("T0", doi.t0)
	doi.mo:SetAttribute("Chang", table.concat(chuoi, ";"))
	datCheDoTai(doi, Enum.ModelStreamingMode.Persistent) -- Sửa 11/12 (soát lại): chạy tuần tra cần Persistent (xem datCheDoTai)
	doi.mo:SetAttribute("TrangThai", "Chay")
	-- đặt xe ở đầu chặng (máy người chơi tự cho chạy tiếp)
	local p0, h0 = viTriChang(doi, 0)
	doi.xeA:PivotTo(CFrame.lookAt(p0, p0 + h0))
	doi.xeB:PivotTo(CFrame.lookAt(p0 - h0 * 8, p0))
	local L = tl[#tl]
	local ok = cho(doi, L / V)
	local s = math.min(L, (workspace:GetServerTimeNow() - doi.t0) * V)
	local p, h = viTriChang(doi, s)
	doi.viTri = Vector2.new(p.X, p.Z)
	doi.huong = Vector2.new(h.X, h.Z)
	if ok then
		-- dừng hẳn ở cuối chặng (để người vào sau vẫn thấy đúng chỗ)
		doi.xeA:PivotTo(CFrame.lookAt(p, p + h))
		doi.xeB:PivotTo(CFrame.lookAt(p - h * 8, p))
	end
	return ok
end

-- ===================== CHỐT TẠM =====================
local dangKiem: { [Player]: any } = {}

local function dungChot(doi: Doi, c: Chot): Model
	local m = Instance.new("Model")
	m.Name = "ChotTam_" .. c.ma
	local trai = Vector2.new(c.h.Y, -c.h.X)
	local phai = -trai
	local xeCF1: CFrame, xeCF2: CFrame
	if not c.ngo then
		-- trên phố: 2 xe đỗ sát lề phải sau chỗ đứng; CSGT 1 giữa làn vẫy gậy nhìn về xe đang tới; CSGT 2 cạnh xe
		local sat = c.p + trai * 1.6
		xeCF1 = cf2(sat + c.h * 9, c.h)
		xeCF2 = cf2(sat + c.h * 14, c.h)
		nguoiDung(m, "CSGTVay", cf2(c.tam, -c.h), true)
		nguoiDung(m, "CSGTDung", cf2(c.p + c.h * 4 + trai * 0.6, trai), false)
		-- biển đặt trên vỉa hè sát bó vỉa (không chắn làn xe tấp vào lề)
		local gocBien = c.p - c.h * 30
		bien(m, satLe(gocBien + trai * 3, -trai, 24, -1.2) or (gocBien + trai * 1.2), -c.h)
		local xa = math.min(8, c.rong / 2 - 1)
		for k = -4, 1 do
			coc(m, c.p + trai * (xa - math.max(0, -k) * 0.4) + c.h * (k * 5))
		end
	else
		-- đầu ngõ: CSGT 1 giữa ngõ nhìn ra phố; xe đỗ 1 bên mép ngõ; biển ở miệng ngõ
		local mep = math.max(1.5, c.rong / 2 - 1.6)
		xeCF1 = cf2(c.p + c.h * 4 + phai * mep, -c.h)
		xeCF2 = cf2(c.p + c.h * 9 + phai * mep, -c.h)
		nguoiDung(m, "CSGTVay", cf2(c.tam, -c.h), true)
		nguoiDung(m, "CSGTDung", cf2(c.p + c.h * 2 + phai * (mep - 0.4), trai), false)
		bien(m, c.p - c.h * 18 + trai * mep, -c.h)
		coc(m, c.p - c.h * 6 + trai * mep)
		coc(m, c.p - c.h * 6 + phai * mep)
	end
	-- 2 xe đỗ cũng chắn (xe tuần tra khi chạy thì không va chạm, chỉ khối này lúc đứng chốt)
	chan(m, Vector3.new(1.6, 3.2, 4.6), xeCF1 * CFrame.new(0, 1.6, 0.1))
	chan(m, Vector3.new(1.6, 3.2, 4.6), xeCF2 * CFrame.new(0, 1.6, 0.1))
	doi.xeA:PivotTo(xeCF1)
	doi.xeB:PivotTo(xeCF2)
	anNguoi(doi.xeA, true)
	anNguoi(doi.xeB, true)
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	CollectionService:AddTag(m, "ChotCSGT")
	m.Parent = thuMuc
	return m
end

local function lapChot(doi: Doi, c: Chot, giay: number): boolean
	c.dangCo = doi
	doi.chot = c
	doi.trangThai = "Chot"
	datCheDoTai(doi, Enum.ModelStreamingMode.Atomic) -- Sửa 11/12 (soát lại): đứng chốt thì Atomic (xem datCheDoTai)
	doi.mo:SetAttribute("TrangThai", "Chot")
	doi.mo:SetAttribute("Chang", "")
	doi.chotMo = dungChot(doi, c)
	local ok = cho(doi, giay)
	-- còn người đang bị kiểm tra ở chốt này thì đợi xong (tối đa 40 giây)
	local han = os.clock() + 40
	while os.clock() < han and not doi.huy do
		local con = false
		for _, k in dangKiem do
			if k.chot == c then
				con = true
			end
		end
		if not con then
			break
		end
		task.wait(0.5)
	end
	-- dỡ chốt, lên xe đi tiếp
	if doi.chotMo then
		doi.chotMo:Destroy()
		doi.chotMo = nil
	end
	anNguoi(doi.xeA, false)
	anNguoi(doi.xeB, false)
	c.dangCo = nil
	doi.chot = nil
	doi.trangThai = "Chay"
	local p = doi.xeA:GetPivot()
	doi.viTri = Vector2.new(p.X, p.Z)
	doi.huong = Vector2.new(p.LookVector.X, p.LookVector.Z)
	return ok
end

-- chọn điểm lập chốt: còn trống, gần đội (đỡ chạy xa), đầu ngõ ~1/3 số lần (CSGT.tiLeChotNgo)
local function chonChot(doi: Doi): Chot?
	local tong = 0
	local ung: { { c: Chot, w: number } } = {}
	for _, c in dsChot do
		if c.dangCo == nil then
			local w = (if c.ngo then (CSGT.tiLeChotNgo or 1 / 3) else 1) / (1 + (c.p - doi.viTri).Magnitude / 900)
			table.insert(ung, { c = c, w = w })
			tong += w
		end
	end
	local r = rng:NextNumber() * tong
	for _, u in ung do
		r -= u.w
		if r <= 0 then
			return u.c
		end
	end
	return nil
end

local function xoaDoi(doi: Doi)
	if doi.chot then
		doi.chot.dangCo = nil
	end
	if doi.chotMo then
		doi.chotMo:Destroy()
	end
	doi.mo:Destroy()
	local i = table.find(dsDoi, doi)
	if i then
		table.remove(dsDoi, i)
	end
end

-- 4.10 phần 2: còn người chơi đang bị kiểm tra ở chỗ dừng `c` không
local function conNguoiCho(c: Chot): boolean
	for _, k in dangKiem do
		if k.chot == c then
			return true
		end
	end
	return false
end

local function chayDoi(doi: Doi)
	while not doi.huy do
		local lenh = doi.lenh
		if lenh then
			-- (Studio) lập chốt ngay tại điểm được chọn
			doi.lenh = nil
			local conCan = true
			if lenh.chay then
				-- 4.10 phần 2: tổ tuần tra vừa tuýt 1 người → chạy tới chỗ dừng phía trước người đó rồi mới dựng
				diToi(doi, lenh.chot.dich)
				conCan = conNguoiCho(lenh.chot)
			end
			if conCan and lenh.chot.dangCo == nil and not doi.huy then
				lapChot(doi, lenh.chot, lenh.giay)
			end
			doi.chotKe = os.clock() + rng:NextNumber(NGHI_GIUA_CHOT[1], NGHI_GIUA_CHOT[2])
			continue
		end
		if doi.thoi then
			break
		end
		local bayGio = os.clock()
		if bayGio >= doi.chotKe and bayGio - batDauLuc >= KHONG_CHOT_DAU then
			-- 4.10 phần 2: trời mưa phần lớn lượt lập chốt bị bỏ (tổ "trú mưa"), tuần tra tiếp
			local c = if ViPham.NenLapChot() then chonChot(doi) else nil
			if c then
				c.dangCo = doi -- giữ chỗ, đội khác không chọn trùng
				local toi = diToi(doi, c.dich)
				if toi and not doi.huy then
					lapChot(doi, c, rng:NextNumber(CHOT_GIAY[1], CHOT_GIAY[2]))
				else
					c.dangCo = nil
				end
				doi.chotKe = os.clock() + rng:NextNumber(NGHI_GIUA_CHOT[1], NGHI_GIUA_CHOT[2])
				continue
			end
		end
		local den = diemTuanTraNgauNhien(doi.viTri, 500, 2200)
		if den then
			diToi(doi, den)
		else
			task.wait(1)
		end
	end
	xoaDoi(doi)
end

local function taoDoi(): Doi?
	local f = thuMuc
	if not f then
		return nil
	end
	-- xuất hiện ở đoạn tuyến xa mọi người chơi (không "mọc" trước mặt ai)
	local cho_: Vector2? = nil
	for _ = 1, 30 do
		local p = diemTuanTraNgauNhien(nil, 0, math.huge)
		if p then
			local xa = true
			for _, pl in Players:GetPlayers() do
				local nv = pl.Character
				local h = nv and nv:FindFirstChild("HumanoidRootPart")
				if h and h:IsA("BasePart") and (Vector2.new(h.Position.X, h.Position.Z) - p).Magnitude < 350 then
					xa = false
				end
			end
			cho_ = p
			if xa then
				break
			end
		end
	end
	if not cho_ then
		return nil
	end
	soDoiDaTao += 1
	local m = Instance.new("Model")
	m.Name = "DoiTuanTra_" .. soDoiDaTao
	-- luôn có ở mọi máy (chỉ 1–4 đội, ~50 khối mỗi đội) để máy người chơi tự cho chạy theo chặng
	-- (Sửa 11/12 (soát lại): chỉ khi đang chạy; đứng chốt đổi sang Atomic — datCheDoTai)
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local xeA = dungXe("XeA")
	local xeB = dungXe("XeB")
	xeA.Parent = m
	xeB.Parent = m
	local p0 = Vector3.new(cho_.X, matDat(cho_.X, cho_.Y), cho_.Y)
	xeA:PivotTo(CFrame.new(p0))
	xeB:PivotTo(CFrame.new(p0 + Vector3.new(0, 0, 8)))
	m:SetAttribute("TrangThai", "Chay")
	m:SetAttribute("Chang", "")
	CollectionService:AddTag(m, "DoiTuanTra")
	m.Parent = f
	local doi: Doi = {
		so = soDoiDaTao, mo = m, xeA = xeA, xeB = xeB, viTri = cho_ :: Vector2, huong = Vector2.new(0, -1),
		trangThai = "Chay", chot = nil, chotMo = nil,
		chotKe = os.clock() + rng:NextNumber(20, 60), phien = 0, lenh = nil, thoi = false, huy = false,
		diem = {}, tl = { 0 }, t0 = 0,
	}
	table.insert(dsDoi, doi)
	task.spawn(chayDoi, doi)
	return doi
end

-- số đội theo số người trong server: 1 đội / 5 người, ít nhất 1, tối đa 4
local function canBangSoDoi()
	local n = #Players:GetPlayers()
	-- 4.10 phần 2: cùng công thức 1 đội / 5 người, 1–4 đội; đêm khuya (23:00–05:00 giờ game) × 0,5, ít nhất 1
	local can = ViPham.SoDoi(n)
	local dangCo = 0
	for _, d in dsDoi do
		if not d.thoi and not d.huy then
			dangCo += 1
		end
	end
	while dangCo < can do
		if not taoDoi() then
			break
		end
		dangCo += 1
	end
	if dangCo > can then
		-- thừa: đội đang chạy tuần tra giải tán sau chặng hiện tại (đội đang đứng chốt để sau)
		for i = #dsDoi, 1, -1 do
			local d = dsDoi[i]
			if dangCo <= can then
				break
			end
			if not d.thoi and d.trangThai == "Chay" then
				d.thoi = true
				dangCo -= 1
			end
		end
	end
end

-- ===================== KIỂM TRA NGƯỜI CHƠI =====================
local remote: RemoteEvent? = nil
local mienDen: { [Player]: number } = {}
local vaoLuc: { [Player]: number } = {}

local function guiToi(player: Player, loai: string, du: any?)
	local r = remote
	if r and player.Parent == Players then
		r:FireClient(player, loai, du)
	end
end

local function hrp(player: Player): BasePart?
	local nv = player.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	return if h and h:IsA("BasePart") then h else nil
end

local function lamTron100(x: number): number
	return math.floor(x / 100 + 0.5) * 100
end

-- xe máy đang lái (không phải xe đạp, không phải xe lái thử / xe thi của trung tâm) → thông số, nil nếu không bị kiểm tra
local function xeBiKiemTra(player: Player): any?
	if not XeService.DangLai(player) or XeService.DangLaiThu(player) then
		return nil
	end
	local _, _, ts = XeService.XeNgoaiDuong(player)
	if not ts or ts.khung == "XeDap" then
		return nil
	end
	return ts
end

-- 4.10 phần 2: xe ĐẠP chỉ bị dừng ở chốt khi đã bị ghi lỗi vượt đèn đỏ chờ ở chốt này
local function xeDapCoLoi(player: Player, c: Chot): any?
	if not XeService.DangLai(player) or XeService.DangLaiThu(player) or not ViPham.XeDapCoLoi(player, c.ma) then
		return nil
	end
	local _, _, ts = XeService.XeNgoaiDuong(player)
	return if ts and ts.khung == "XeDap" then ts else nil
end

-- CSGT đứng cạnh xe (Model "CSGTDung" của chốt) đi bộ tới `den`: server chỉ ghi Attribute (từ đâu, tới đâu,
-- giờ bắt đầu, số giây); máy người chơi tự cho CSGT bước đi. Trả về số giây đi.
local function csgtDiBo(doi: Doi, den: CFrame?): number
	local mo = doi.chotMo
	local ng = mo and mo:FindFirstChild("CSGTDung")
	if not ng then
		return 0
	end
	local goc = ng:GetAttribute("Goc")
	if typeof(goc) ~= "CFrame" then
		return 0
	end
	local dich: CFrame = den or goc
	-- đang ở đâu: điểm cuối của lần đi trước (nếu đã đi xong), không thì chỗ đứng ban đầu
	local tu: CFrame = goc
	local denCu, t0Cu, giayCu = ng:GetAttribute("DiDen"), ng:GetAttribute("DiT0"), ng:GetAttribute("DiGiay")
	if typeof(denCu) == "CFrame" and typeof(t0Cu) == "number" and typeof(giayCu) == "number" then
		local tuCu = ng:GetAttribute("DiTu")
		local a = math.clamp((workspace:GetServerTimeNow() - t0Cu) / math.max(0.1, giayCu), 0, 1)
		tu = if typeof(tuCu) == "CFrame" then tuCu:Lerp(denCu, a) else denCu
	end
	local giay = math.clamp((dich.Position - tu.Position).Magnitude / V_DI_BO, 0.3, 6)
	ng:SetAttribute("DiTu", tu)
	ng:SetAttribute("DiDen", dich)
	ng:SetAttribute("DiGiay", giay)
	ng:SetAttribute("DiT0", workspace:GetServerTimeNow())
	return giay
end

local function ketThuc(player: Player)
	local k = dangKiem[player]
	dangKiem[player] = nil
	ViPham.DaXuLy(player) -- 4.10 phần 2: đã lập biên bản → xoá lỗi đang ghi của người này
	if k and (k.buoc == "DiToi" or k.buoc == "KiemTra" or k.buoc == "ChoNop" or k.buoc == "DaNop") then
		csgtDiBo(k.doi, nil) -- kiểm tra xong: CSGT đi về chỗ cũ
	end
	if player.Parent == Players then
		player:SetAttribute("CSGTDung", nil)
		player:SetAttribute("CSGTTapLe", nil)
	end
	mienDen[player] = os.clock() + MIEN_KIEM_TRA
end

local function nopPhat(player: Player, tuDong: boolean)
	local k = dangKiem[player]
	if not k or k.buoc ~= "ChoNop" then
		return
	end
	k.buoc = "DaNop"
	local so = math.min(k.tong, EconomyService.LaySoDu(player))
	if so > 0 then
		EconomyService.TruTien(player, so, "PhatCSGT")
	end
	print(string.format("[CSGT] %s nộp phạt %s (%s) ở %s%s", player.Name, DonVi.DinhDangTien(so), k.tomTat, k.chot.ten,
		if tuDong then " · tự nộp" else ""))
	guiToi(player, "DaNop", { tien = so, thieu = k.tong - so, tuDong = tuDong })
	ketThuc(player)
end

-- Sửa 11/12 (soát lại): người chơi THOÁT GAME khi đang bị kiểm tra. Trước đây biên bản bị bỏ (thoát = né phạt 100%)
-- và CSGT không đi về chỗ cũ. Giờ: nếu đã tới bước có biên bản (KiemTra / ChoNop, có lỗi) thì trừ
-- min(tổng phạt, số dư) qua EconomyService — giống bỏ đi giữa chừng — rồi kết thúc như sau khi nộp phạt.
-- Chưa tới bước chấm lỗi (Tuyt / DiToi) thì không trừ gì. Gọi được nhiều lần (lần sau không làm gì).
-- LƯU Ý thứ tự: ví bị xoá trong DuLieuNguoiChoi.khiRaGame (PlayerRemoving). Roblox không hứa thứ tự các hàm nối
-- PlayerRemoving, nên nếu ví đã bị xoá trước thì không trừ được (có warn). Muốn chắc chắn: đầu khiRaGame gọi
-- CSGTService.KhiRoiGame(player) (xem nhật ký sửa).
local function roiKhiDangKiem(player: Player)
	local k = dangKiem[player]
	if not k then
		return
	end
	if (k.buoc == "KiemTra" or k.buoc == "ChoNop") and #k.loi > 0 then
		k.buoc = "DaNop"
		local so = math.min(k.tong, EconomyService.LaySoDu(player))
		local daTru = so > 0 and EconomyService.TruTien(player, so, "PhatCSGT")
		if daTru then
			print(string.format("[CSGT] %s thoát game khi đang kiểm tra: trừ phạt %s (%s) ở %s", player.Name,
				DonVi.DinhDangTien(so), k.tomTat, k.chot.ten))
		else
			warn(string.format("[CSGT] %s thoát game khi đang kiểm tra: không trừ được phạt %s (ví đã đóng hoặc hết tiền)",
				player.Name, DonVi.DinhDangTien(k.tong)))
		end
	end
	ketThuc(player) -- cùng đường với nộp phạt xong: xoá lỗi đang ghi, CSGT đi về chỗ cũ, đội được trả về
	mienDen[player] = nil -- người đã rời: không giữ bảng theo người chơi
end

-- chỗ xe tự tấp vào lề khi bị tuýt: sát lề PHẢI theo chiều xe đang đi, trước CSGT, đủ xa để phanh êm.
-- s = toạ độ dọc theo hướng chốt (âm = trước chỗ đứng chốt).
local function diemTapLe(c: Chot, viTri: Vector3): Vector3
	local p2 = Vector2.new(viTri.X, viTri.Z)
	local trai = Vector2.new(c.h.Y, -c.h.X)
	local s = (p2 - c.p):Dot(c.h)
	local q: Vector2
	if not c.ngo then
		if s <= 0 then
			-- đi đúng chiều tới chốt: trước biển / cọc tiêu, sát lề phải thật (dò bó vỉa; c.p chưa chắc sát lề)
			local goc = c.p + c.h * math.clamp(s + 22, -24, -6)
			q = satLe(goc + trai * 3, -trai, 24, 1.8) or (goc - trai * 1.8)
		else
			-- phố 2 chiều, xe đi ngược lại: sát lề bên kia
			local goc = c.p + c.h * math.clamp(s - 22, 6, 24)
			q = satLe(goc + trai * 6, trai, c.rong + 12, 1.8) or (goc + trai * math.max(2, c.rong - 1.8))
		end
	else
		local mep = math.max(1.5, c.rong / 2 - 1.6)
		if s <= 0 then
			-- từ phố đi vào ngõ: dừng trước hàng cọc, sát mép phải
			local goc = c.p + c.h * math.clamp(s + 22, -16, -10)
			q = satLe(goc, -trai, mep + 4, 1.6) or (goc - trai * (mep - 1.2))
		else
			-- từ trong ngõ đi ra: sát mép phải theo chiều đi ra (bên không có xe CSGT đỗ)
			local goc = c.p + c.h * math.clamp(s - 22, 10, 16)
			q = satLe(goc, trai, mep + 4, 1.6) or (goc + trai * (mep - 1.2))
		end
	end
	return Vector3.new(q.X, matDat(q.X, q.Y), q.Y)
end

local function batDauKiemTra(player: Player, doi: Doi, c: Chot, ts: any)
	local h = hrp(player)
	if not h then
		return
	end
	-- Sửa 13/12 (🔴A): lấy lỗi đang ghi chờ ở chốt này NGAY LÚC TUÝT, trước khi đặt CSGTDung. Vòng đo 0,25 giây của
	-- CSGTViPham xoá ChoChot khi thấy CSGTDung = true, còn biên bản (vaoKiemTra) lập sau đó 3–12 giây → trước đây
	-- mọi lỗi tổ đứng chốt / máy bắn thấy đều mất, xe đạp vượt đèn bị dừng xong lại "giấy tờ đầy đủ".
	local loiCho = ViPham.LayLoiChoChot(player, c.ma)
	dangKiem[player] = {
		doi = doi, chot = c, ts = ts, t0 = os.clock(), buoc = "Tuyt", tKiem = 0, tDen = 0, p0 = h.Position,
		loi = {}, tong = 0, tomTat = "",
		loiCho = loiCho, -- Sửa 13/12 (🔴A)
		coMu = player:GetAttribute("DoiMu") == true, -- Sửa 13/12 (🟠2 mới): mũ tính lúc bị tuýt, đội mũ sau đó không xoá lỗi
	}
	player:SetAttribute("CSGTDung", true)
	-- máy người chơi đọc Attribute này: tự lái tới đây thật chậm, dừng hẳn rồi tự xuống xe
	player:SetAttribute("CSGTTapLe", diemTapLe(c, h.Position))
	guiToi(player, "Tuyt", { chot = c.ten, ngo = c.ngo })
end

-- đã xuống xe (hoặc quá giờ chờ) → CSGT đi bộ tới đứng trước mặt người chơi
local function choCSGTDiToi(player: Player, k: any)
	local h = hrp(player)
	k.buoc = "DiToi"
	player:SetAttribute("CSGTTapLe", nil)
	local giay = 0
	local mo = k.doi.chotMo
	local ng = mo and mo:FindFirstChild("CSGTDung")
	local goc = ng and ng:GetAttribute("Goc")
	if h and typeof(goc) == "CFrame" then
		local pn = h.Position
		local ve = Vector3.new(goc.Position.X - pn.X, 0, goc.Position.Z - pn.Z)
		local huong = if ve.Magnitude > 0.1 then ve.Unit else Vector3.new(k.chot.h.X, 0, k.chot.h.Y)
		local d = Vector3.new(pn.X, 0, pn.Z) + huong * CACH_NGUOI
		local y = matDat(d.X, d.Z)
		local den = CFrame.lookAt(Vector3.new(d.X, y, d.Z), Vector3.new(pn.X, y, pn.Z))
		giay = csgtDiBo(k.doi, den)
	end
	k.tDen = os.clock() + giay + 0.3
	k.p0 = if h then h.Position else k.p0
	guiToi(player, "DiToi", { giay = giay })
end

-- xe đã dừng (hoặc quá 6 giây) → chấm lỗi, gửi kết quả để client hiện dần
local function vaoKiemTra(player: Player, k: any)
	local ts = k.ts
	local h = hrp(player)
	k.buoc = "KiemTra"
	k.tKiem = os.clock()
	k.p0 = if h then h.Position else k.p0
	-- Sửa 13/12 (🟠2 mới): phải có mũ cả lúc bị tuýt lẫn lúc kiểm tra (trước đây bấm J sau khi bị tuýt là thoát lỗi)
	local coMu = k.coMu == true and player:GetAttribute("DoiMu") == true
	local canBang = ts.bang ~= nil and ts.bang ~= ""
	local coBang = not canBang or (ts.bang == "A1" and player:GetAttribute("BangA1") == true)
	local gia = ts.gia or 0
	local laXeDap = ts.khung == "XeDap" -- 4.10 phần 2: xe đạp chỉ bị dừng vì vượt đèn đỏ, không xét mũ
	local loi = {}
	if not coMu and not laXeDap then
		-- Sửa 13/12 (🟡): áp mức tối thiểu chung PHAT_TOI_THIEU như mọi lỗi khác; toiThieu = true để biên bản ghi đúng
		local t = lamTron100(gia * PHAT.KhongMu)
		table.insert(loi, { ten = "Không đội mũ bảo hiểm", phanTram = PHAT.KhongMu * 100, tien = math.max(Luat.PHAT_TOI_THIEU, t),
			toiThieu = t < Luat.PHAT_TOI_THIEU })
	end
	if not coBang then
		table.insert(loi, { ten = if ts.bang == "A1" then "Không có bằng lái A1" else ("Không có bằng lái " .. tostring(ts.bang)),
			phanTram = PHAT.KhongBang * 100, tien = math.max(Luat.PHAT_TOI_THIEU, lamTron100(gia * PHAT.KhongBang)),
			toiThieu = lamTron100(gia * PHAT.KhongBang) < Luat.PHAT_TOI_THIEU })
	end
	-- 4.10 phần 2: lỗi CSGT thấy lúc đang chạy (lỗi chờ ở chốt này + lỗi tổ tuần tra vừa thấy), trần 12% giá xe
	-- Sửa 13/12 (🔴A): gộp lỗi chờ đã chụp lúc tuýt (k.loiCho) với lỗi tổ tuần tra thấy (k.loiThem)
	local loiThem = {}
	for _, l in k.loiCho or {} do
		table.insert(loiThem, l)
	end
	for _, l in k.loiThem or {} do
		table.insert(loiThem, l)
	end
	ViPham.ThemVaoBienBan(player, k.chot.ma, loiThem, gia, laXeDap, coMu, loi)
	local tong = 0
	local ten = {}
	for _, l in loi do
		tong += l.tien
		table.insert(ten, l.ten)
	end
	k.loi, k.tong, k.tomTat = loi, tong, if #ten > 0 then table.concat(ten, ", ") else "không lỗi"
	guiToi(player, "KiemTra", {
		chot = k.chot.ten, xe = ts.ten, gia = gia, mu = coMu or laXeDap, canBang = canBang, bang = coBang, loaiBang = ts.bang,
		xeDap = laXeDap, tuanTra = k.tuanTra == true, -- 4.10 phần 2
		loi = loi, tong = tong, giay = KIEM_TRA_GIAY,
	})
end

local function capNhatKiemTra()
	local bayGio = os.clock()
	for player, k in dangKiem do
		if player.Parent ~= Players then
			roiKhiDangKiem(player) -- Sửa 11/12 (soát lại): không bỏ biên bản / bỏ kẹt đội CSGT
			continue
		end
		local h = hrp(player)
		if k.buoc == "Tuyt" then
			-- chờ xe tấp lề + xuống xe (máy người chơi tự làm); quá giờ thì CSGT vẫn đi tới
			-- (đợi 0,8 giây sau khi xuống xe: người chơi còn bước lên vỉa hè, CSGT đi tới đúng chỗ đứng mới)
			if not XeService.DangLai(player) and not k.tXuong then
				k.tXuong = bayGio
			end
			-- 4.10 phần 2: tổ tuần tra còn đang chạy tới chỗ dừng thì đợi dựng xong (quá CHO_XUONG_XE vẫn kiểm tra)
			local daDung = not k.tuanTra or k.doi.chotMo ~= nil
			if (k.tXuong and bayGio - k.tXuong > 0.8 and daDung) or bayGio - k.t0 > CHO_XUONG_XE then
				choCSGTDiToi(player, k)
			end
		elseif k.buoc == "DiToi" then
			if h and (h.Position - k.p0).Magnitude > XA_BO_DI then
				-- bỏ đi khi CSGT đang tới: vẫn chấm lỗi, có lỗi thì trừ tiền phạt
				vaoKiemTra(player, k)
				if #k.loi > 0 then
					k.buoc = "ChoNop"
					nopPhat(player, true)
				else
					guiToi(player, "Huy")
					ketThuc(player)
				end
			elseif bayGio >= k.tDen then
				vaoKiemTra(player, k)
			end
		elseif k.buoc == "KiemTra" or k.buoc == "ChoNop" then
			if h and (h.Position - k.p0).Magnitude > XA_BO_DI then
				-- bỏ đi giữa chừng: có lỗi thì vẫn trừ tiền phạt
				if #k.loi > 0 then
					k.buoc = "ChoNop"
					nopPhat(player, true)
				else
					guiToi(player, "Huy")
					ketThuc(player)
				end
			elseif k.buoc == "KiemTra" and bayGio - k.tKiem >= KIEM_TRA_GIAY then
				if #k.loi == 0 then
					-- đúng luật: không mất gì ngoài vài giây, đơn đang chạy được cộng bù thời gian
					local bu = math.ceil(bayGio - k.t0)
					OrderService.CongBuCSGT(player, bu)
					guiToi(player, "Xong", { bu = bu, coDon = OrderService.CoDon(player) })
					print(string.format("[CSGT] %s qua chốt %s: giấy tờ đầy đủ (+%d giây cho đơn)", player.Name, k.chot.ten, bu))
					ketThuc(player)
				else
					k.buoc = "ChoNop"
				end
			elseif k.buoc == "ChoNop" and bayGio - k.tKiem >= KIEM_TRA_GIAY + TU_NOP_SAU then
				nopPhat(player, true)
			end
		end
	end
end

-- Sửa 11/12 (soát lại): hướng ĐI của người chơi đo từ 2 vị trí liên tiếp (5 lần / giây), không dùng LookVector của
-- HumanoidRootPart (máy người chơi xoay được). Gần như đứng yên (≤ 0,5 stud / nhịp 0,2 giây) thì dùng LookVector.
local viTriQuet: { [Player]: Vector2 } = {}
local huongQuet: { [Player]: Vector2 } = {}
local function capNhatHuongDi()
	for _, player in Players:GetPlayers() do
		local h = hrp(player)
		if not h then
			viTriQuet[player] = nil
			huongQuet[player] = nil
			continue
		end
		local p = Vector2.new(h.Position.X, h.Position.Z)
		local truoc = viTriQuet[player]
		viTriQuet[player] = p
		if truoc then
			local d = p - truoc
			if d.Magnitude > 0.5 and d.Magnitude < 60 then
				huongQuet[player] = d.Unit
			else
				huongQuet[player] = nil -- gần như đứng yên (→ dùng LookVector) hoặc dịch chuyển tức thời (đo lại)
			end
		end
	end
end

-- tìm người chơi đi tới vùng chốt (5 lần / giây)
local function quetChot()
	local bayGio = os.clock()
	capNhatHuongDi() -- Sửa 11/12 (soát lại)
	for _, doi in dsDoi do
		local c = doi.chot
		if doi.trangThai ~= "Chot" or not c or not doi.chotMo or string.sub(c.ma, 1, 1) == "T" then
			continue -- (4.10 phần 2: chỗ dừng "T…" của tổ tuần tra chỉ xử lý đúng 1 người)
		end
		for _, player in Players:GetPlayers() do
			if dangKiem[player] or bayGio < (mienDen[player] or 0) or bayGio - (vaoLuc[player] or bayGio) < KHONG_CHOT_DAU then
				continue
			end
			if player:GetAttribute("DuLieuSanSang") ~= true then
				continue
			end
			local h = hrp(player)
			if not h then
				continue
			end
			local p = Vector2.new(h.Position.X, h.Position.Z)
			local toi = c.tam - p
			local kc = toi.Magnitude
			if kc > TAM_TUYT then
				continue
			end
			-- trong vùng chốt, hoặc đang chạy thẳng tới chốt (bị tuýt từ xa để kịp dừng trước chốt)
			-- Sửa 11/12 (soát lại): hướng đi thật (đo từ vị trí); chỉ khi gần như đứng yên mới dùng LookVector
			local nhin = huongQuet[player] or Vector2.new(h.CFrame.LookVector.X, h.CFrame.LookVector.Z)
			local dangToi = kc > 0.1 and nhin.Magnitude > 0.1 and nhin.Unit:Dot(toi.Unit) > 0.6
			if kc <= VUNG_CHOT or dangToi then
				local ts = xeBiKiemTra(player) or xeDapCoLoi(player, c) -- 4.10 phần 2: xe đạp vượt đèn đỏ
				if ts then
					batDauKiemTra(player, doi, c, ts)
				end
			end
		end
	end
end

-- ===================== KHỞI ĐỘNG =====================
local daBatDau = false
function CSGTService.BatDau()
	if daBatDau then
		return
	end
	daBatDau = true
	batDauLuc = os.clock()
	napChot()
	napTuyen()
	local f = Instance.new("Folder")
	f.Name = "CSGT"
	f.Parent = workspace
	thuMuc = f

	local Remotes = ReplicatedStorage:WaitForChild("Remotes")
	local r = Remotes:FindFirstChild("CSGT") :: RemoteEvent?
	if not r then
		local moi = Instance.new("RemoteEvent")
		moi.Name = "CSGT"
		moi.Parent = Remotes
		r = moi
	end
	remote = r :: RemoteEvent
	RemoteGuard.KetNoi(remote, { ten = "CSGT", soLan = 6, trongGiay = 3 }, function(player: Player, lenh: any)
		if lenh == "NopPhat" then
			RemoteGuard.ChayCoKhoa(player, "CSGT", function()
				nopPhat(player, false)
			end)
		end
	end)

	local function khiVao(player: Player)
		vaoLuc[player] = os.clock()
	end
	Players.PlayerAdded:Connect(khiVao)
	for _, p in Players:GetPlayers() do
		khiVao(p)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		roiKhiDangKiem(player) -- Sửa 11/12 (soát lại): trừ phạt (nếu đã có biên bản) + trả đội CSGT, trước khi dọn bảng
		dangKiem[player] = nil
		mienDen[player] = nil
		vaoLuc[player] = nil
		viTriQuet[player] = nil
		huongQuet[player] = nil
	end)

	-- quét chốt 5 lần / giây, cân số đội mỗi 15 giây
	task.spawn(function()
		local dem = 0
		while true do
			local ok, loi = pcall(function()
				quetChot()
				capNhatKiemTra()
			end)
			if not ok then
				warn("[CSGT] " .. tostring(loi))
			end
			dem += 1
			if dem % 75 == 1 then
				local ok2, loi2 = pcall(canBangSoDoi)
				if not ok2 then
					warn("[CSGT] " .. tostring(loi2))
				end
			end
			task.wait(0.2)
		end
	end)

	-- CHỈ TRONG STUDIO: _CSGT:Invoke(lenh, userId, ...)
	--   ("LapChot", userId, ma?)  — đội 1 dựng chốt ngay tại điểm `ma` (vd "P7", "N2"; bỏ trống = chốt gần nhất), đứng 5 phút
	--   ("DenChot", userId, ma)   — trả về CFrame đặt xe cách chốt ~45 m, đầu xe hướng tới chốt (client tự PivotTo)
	--   ("BoMien", userId)        — bỏ miễn kiểm tra 3 phút + 2 phút đầu (để thử lại ngay)
	--   ("ThoiChot")              — mọi đội dỡ chốt, chạy tuần tra tiếp (để xem xe chạy)
	--   ("DenDoi", userId)        — trả về CFrame cách đội 1 khoảng 25 m phía sau (client tự PivotTo)
	--   ("Xem")                   — tình trạng các đội
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_CSGT"
		bf.OnInvoke = function(lenh: string, userId: number?, a: any?): any
			local player = if userId then Players:GetPlayerByUserId(userId) else nil
			local function timChot(): Chot?
				if typeof(a) == "string" then
					for _, c in dsChot do
						if c.ma == a then
							return c
						end
					end
				end
				local h = player and hrp(player)
				local tot, kc = nil :: Chot?, math.huge
				for _, c in dsChot do
					local d = if h then (c.p - Vector2.new(h.Position.X, h.Position.Z)).Magnitude else 0
					if d < kc then
						tot, kc = c, d
					end
				end
				return tot
			end
			if lenh == "LapChot" then
				local c = timChot()
				if not c then
					return "không có chốt"
				end
				local doi = dsDoi[1] or taoDoi()
				if not doi then
					return "không tạo được đội"
				end
				if c.dangCo and c.dangCo ~= doi then
					return "chốt đang có đội khác"
				end
				c.dangCo = nil
				doi.lenh = { chot = c, giay = 300 }
				doi.phien += 1
				return string.format("đội %d dựng chốt %s (%s) tại (%.0f, %.0f)", doi.so, c.ma, c.ten, c.p.X, c.p.Y)
			elseif lenh == "DenChot" then
				local c = timChot()
				if not c then
					return nil
				end
				local tu = if c.ngo then c.p - c.h * 34 else c.tam - c.h * 160
				local _, _, q = TimDuong.ChieuLenDuong(tu)
				if not c.ngo then
					q = q + Vector2.new(-c.h.Y, c.h.X) * LECH_LAN
				end
				local huong = if c.ngo then c.h else c.h
				if player then
					GiamSat.ChoPhepDichChuyen(player, 8)
				end
				return cf2(q, huong, 3)
			elseif lenh == "ThoiChot" then
				for _, d in dsDoi do
					d.lenh = nil
					d.phien += 1
					d.chotKe = os.clock() + 90
				end
				return "các đội dỡ chốt, chạy tuần tra tiếp"
			elseif lenh == "DenDoi" then
				local d = dsDoi[1]
				if not d then
					return nil
				end
				local s = math.max(0, (workspace:GetServerTimeNow() - d.t0) * V_TUAN_TRA - 90)
				local p, h = viTriChang(d, s)
				if player then
					GiamSat.ChoPhepDichChuyen(player, 8)
				end
				return CFrame.lookAt(p + Vector3.new(0, 3, 0), p + Vector3.new(0, 3, 0) + h)
			elseif lenh == "BoMien" and player then
				mienDen[player] = 0
				vaoLuc[player] = -1e9
				return "đã bỏ miễn kiểm tra"
			end
			local ds = {}
			for _, d in dsDoi do
				table.insert(ds, string.format("đội %d %s%s ở (%.0f, %.0f)", d.so, d.trangThai,
					if d.chot then (" chốt " .. d.chot.ma .. " " .. d.chot.ten) else "", d.viTri.X, d.viTri.Y))
			end
			local dk = {}
			for pl, k in dangKiem do
				table.insert(dk, pl.Name .. ":" .. k.buoc)
			end
			return string.format("%d chốt · %d đội: %s · đang kiểm tra: %s", #dsChot, #dsDoi, table.concat(ds, " | "),
				if #dk > 0 then table.concat(dk, ", ") else "không")
		end
		bf.Parent = ServerStorage
	end
	print(string.format("[CSGT] %d điểm lập chốt (%d đầu ngõ), %d đoạn tuyến tuần tra", #dsChot, #CSGT.chotNgo, #dsTuyen))
	-- 4.10 phần 2: bắt lỗi khi đang chạy (CSGTViPham tự chạy vòng đo 0,25 giây và vòng nhìn 0,5 giây)
	ViPham.KhoiDong(CSGTService)
end

-- ===================== 4.10 PHẦN 2: API cho CSGTViPham =====================
-- Các đội lúc này: vị trí thật (đang chạy: tính trên chặng y như máy người chơi), hướng nhìn, trạng thái
-- "Chay" | "Chot" | "XuLy" (đang dừng 1 người chơi), chốt đang đứng (Ma "P…"/"N…", chỗ máy bắn nếu là chốt phố).
function CSGTService.DanhSachDoi(): { any }
	local bayGio = workspace:GetServerTimeNow()
	local ra = {}
	for _, d in dsDoi do
		if d.huy then
			continue
		end
		local trangThai = d.trangThai
		for _, k in dangKiem do
			if k.doi == d then
				trangThai = "XuLy"
			end
		end
		local c = d.chot
		local viTri: Vector3
		local huong: Vector3
		local chot: any = nil
		if d.trangThai == "Chot" and c then
			viTri = Vector3.new(c.tam.X, 0, c.tam.Y)
			huong = Vector3.new(-c.h.X, 0, -c.h.Y) -- CSGT đứng giữa làn nhìn về phía xe đang tới
			if string.sub(c.ma, 1, 1) == "T" then
				trangThai = "XuLy"
			else
				local b = diemBan[c.ma]
				chot = {
					Ma = c.ma, ViTri = viTri, HuongNhin = huong, LaNgo = c.ngo, TenPho = c.ten,
					DiemBanTocDo = if b then Vector3.new(b.X, 0, b.Y) else nil,
					MaDoan = c.maDoan, -- Sửa 11/12 (soát lại): máy bắn lấy giới hạn đúng phố của chốt
				}
			end
		else
			local v = d.mo:GetAttribute("V")
			local p, h = viTriChang(d, (bayGio - d.t0) * (if typeof(v) == "number" then v else V_TUAN_TRA))
			viTri = Vector3.new(p.X, 0, p.Z)
			local hp = Vector3.new(h.X, 0, h.Z)
			huong = if hp.Magnitude > 0.01 then hp.Unit else Vector3.new(0, 0, -1)
		end
		table.insert(ra, { Id = tostring(d.so), ViTri = viTri, Huong = huong, TrangThai = trangThai, Chot = chot })
	end
	return ra
end

-- Người này đang được miễn (đang bị kiểm tra, 3 phút sau lần kiểm tra trước, 2 phút đầu vào game, chưa tải xong
-- dữ liệu, đang ở vùng an toàn) → Phần 2 không ghi lỗi
function CSGTService.DaMien(player: Player): boolean
	local bayGio = os.clock()
	if dangKiem[player] or bayGio < (mienDen[player] or 0) or bayGio - (vaoLuc[player] or bayGio) < KHONG_CHOT_DAU then
		return true
	end
	if player:GetAttribute("DuLieuSanSang") ~= true then
		return true
	end
	local h = hrp(player)
	return h ~= nil and trongVungAnToan(Vector2.new(h.Position.X, h.Position.Z))
end

-- Tổ đang tuần tra nhìn thấy `player` vi phạm (CSGTViPham đã xét tầm nhìn) → tuýt dừng xe ngay. Chỗ dừng ở phía trước
-- người chơi ~11 m sát lề phải; xe tự tấp lề (CSGTTapLe) như Phần 1, tổ chạy tới dựng chỗ kiểm tra nhỏ rồi đi bộ ra.
-- loi: danh sách lỗi đội thấy ({ Ma, DoKmh?, GioiHanKmh?, TenPho? }) → thêm vào biên bản lúc kiểm tra.
function CSGTService.TuytTuanTra(doiId: string, player: Player, loi: { any }): boolean
	local doi: Doi? = nil
	for _, d in dsDoi do
		if tostring(d.so) == doiId then
			doi = d
		end
	end
	if not doi or doi.huy or doi.thoi or doi.trangThai ~= "Chay" or doi.lenh ~= nil then
		return false
	end
	local dd = doi :: Doi
	for _, k in dangKiem do
		if k.doi == dd then
			return false
		end
	end
	if CSGTService.DaMien(player) or not XeService.DangLai(player) or XeService.DangLaiThu(player) then
		return false
	end
	local _, _, ts = XeService.XeNgoaiDuong(player)
	local h = hrp(player)
	if not ts or not h then
		return false
	end
	local nhin = Vector2.new(h.CFrame.LookVector.X, h.CFrame.LookVector.Z)
	if nhin.Magnitude < 0.1 then
		return false
	end
	nhin = nhin.Unit
	local trai = Vector2.new(nhin.Y, -nhin.X)
	local p0 = Vector2.new(h.Position.X, h.Position.Z) + nhin * 40
	local p = satLe(p0 + trai * 3, -trai, 24, 1.6) or (p0 - trai * 4)
	local tenPho = ""
	for _, l in loi do
		if typeof(l.TenPho) == "string" and l.TenPho ~= "" then
			tenPho = l.TenPho
			break
		end
	end
	local c: Chot = {
		ma = "T" .. dd.so, ten = if tenPho ~= "" then tenPho else "tuần tra", ngo = false, p = p, h = nhin,
		rong = 20, tam = p + trai * 2, dich = p + nhin * 12, dangCo = nil,
	}
	batDauKiemTra(player, dd, c, ts)
	local k = dangKiem[player]
	if not k then
		return false
	end
	k.tuanTra = true
	k.loiThem = loi
	dd.lenh = { chot = c, giay = 3, chay = true }
	dd.phien += 1 -- ngắt chặng đang chạy, chạy tới chỗ dừng
	print(string.format("[CSGT] đội %d tuýt %s (%d lỗi thấy khi đang chạy) ở %s", dd.so, player.Name, #loi, c.ten))
	return true
end

-- Sửa 11/12 (soát lại): móc cho module lưu dữ liệu gọi ĐẦU PlayerRemoving (trước khi xoá ví) để chắc chắn
-- người thoát game giữa lúc bị kiểm tra vẫn bị trừ phạt. Gọi nhiều lần không sao.
function CSGTService.KhiRoiGame(player: Player)
	roiKhiDangKiem(player)
end

-- đang bị CSGT dừng xe / kiểm tra (OrderService tạm dừng nổ đơn)
function CSGTService.DangKiemTra(player: Player): boolean
	return dangKiem[player] ~= nil
end

return CSGTService
