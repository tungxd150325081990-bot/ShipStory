--!strict
-- SatHachService (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 4.9 (#136, chủ dự án chốt 08/12)
-- Trung tâm sát hạch bằng A1 ở bãi xe Trần Nhật Duật (điểm 28):
--   • Dựng khối thô: quầy + cán bộ sát hạch + 2 xe thi trưng bày + vòng vàng chỗ đứng; sân thi 4 bài
--     (vòng số 8, đường thẳng hẹp, đường quanh co, đường gồ ghề) có vạch trắng, cọc mốc cam, biển tên bài.
--   • Lệ phí 50.000đ cả 2 phần; trượt phần nào thi lại phần đó 20.000đ. Lượt thi bị trừ NGAY khi vào thi
--     (thoát game giữa chừng = mất lượt, không lách được bằng cách thoát ra khi sắp trượt).
--   • Lý thuyết: server chọn 10 câu (2 câu điểm liệt), xáo đáp án, giữ đáp án đúng ở server; client chỉ gửi số thứ tự đã chọn.
--   • Thực hành: đi xe số của trung tâm (dùng cơ chế lái thử của XeService, không tốn xăng, không nhận đơn),
--     phải đội mũ. SERVER tự chấm 10 lần / giây theo vị trí nhân vật nó thấy: đi đúng thứ tự các mốc (không đi tắt),
--     chạm vạch −5, chống chân −5, quá giờ −5, ra ngoài hình / tháo mũ / bỏ dở / dưới 80 điểm là trượt.
--   • Đạt cả 2 phần: hồ sơ ghi bằng A1, +50 EXP, huy hiệu "Có bằng rồi!", Attribute "BangA1" = true.
-- Remote: Remotes/SatHach (RemoteEvent 2 chiều). Client → server: "Xem", "DongPhi", "ThiLai" ("LT" | "TH"), "VaoLT",
--   "NopLT" ({ số thứ tự đáp án }), "VaoTH". Server → client: "TrangThai", "DeThi", "KetQuaLT", "TH_Tru", "TH_Bai",
--   "KetQuaTH", "CoBang", "Loi" (câu báo).
-- Attribute trên Remote: ViTriQuay (Vector3, chỗ đứng trước quầy). Trên Player (đang thi thực hành): ThiThucHanh,
--   ThiDiem, ThiBai, ThiBaiBD (giờ server bắt đầu bài), ThiBD (giờ server bắt đầu thi).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ServerModules = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local SH = require(Shared:WaitForChild("SatHachChung") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi")) :: any
local EconomyService = require(ServerModules:WaitForChild("EconomyService")) :: any
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard")) :: any
local XeService = require(ServerModules:WaitForChild("XeService")) :: any
local OrderService = require(ServerModules:WaitForChild("OrderService")) :: any
local KhungXe = require(ServerModules:WaitForChild("KhungXe")) :: any
local GiamSat = require(ServerModules:WaitForChild("GiamSat")) :: any
local CAU_HOI = require(ServerModules:WaitForChild("CauHoiA1")) :: any
local NhaChoSatHach = require(ServerModules:WaitForChild("NhaChoSatHach")) :: any -- #137: nhà chờ + quầy + ghế
local CollectionService = game:GetService("CollectionService")
local NangLuong = require(ServerModules:WaitForChild("NangLuong")) :: any -- #137: uống nước ở nhà chờ +⚡

local SatHachService = {}

local remote: RemoteEvent
local viTriDung: Vector3 = SH.TheGioi(SH.CHO_DUNG.u, SH.CHO_DUNG.n)

-- ===================== TIỆN ÍCH =====================
local function bao(player: Player, loai: string, d: any?)
	if player.Parent == Players then
		remote:FireClient(player, loai, d or {})
	end
end
local function loi(player: Player, chu: string)
	bao(player, "Loi", chu)
end
local function ganQuay(player: Player): boolean
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not (hrp and hrp:IsA("BasePart")) then
		return false
	end
	local p = hrp.Position
	return Vector3.new(p.X - viTriDung.X, 0, p.Z - viTriDung.Z).Magnitude <= SH.KC_QUAY + 8 -- trừ hao độ trễ mạng
end
local function tien(x: number): string
	return DonVi.DinhDangTien(x)
end

-- hồ sơ thi (hồ sơ cũ được Reconcile tự thêm; vẫn kiểm tra cho chắc)
local function hoSoThi(du: any): any
	if typeof(du.SatHach) ~= "table" then
		du.SatHach = { LuotLT = 0, LuotTH = 0, QuaLT = false, SoLanLT = 0, SoLanTH = 0 }
	end
	return du.SatHach
end
local function coBang(du: any): boolean
	return typeof(du.BangLai) == "table" and du.BangLai.A1 == true
end

-- ===================== DỰNG KHỐI THÔ =====================
local function khoi(cha: Instance, ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = kt
	p.CFrame = cf
	p.Color = mau
	p.Material = vl or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = cha
	return p
end

local function nhanNoi(p: BasePart, chu: string, cao: number, xa: number?, co: Vector2?)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Nhan"
	bb.Size = UDim2.fromOffset((co or Vector2.new(240, 40)).X, (co or Vector2.new(240, 40)).Y)
	bb.StudsOffset = Vector3.new(0, cao, 0)
	bb.MaxDistance = xa or 90
	bb.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
	t.BackgroundTransparency = 0.25
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Text = chu
	t.Parent = bb
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(0, 10)
	bo.Parent = t
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 4), UDim.new(0, 4)
	dem.Parent = t
	bb.Parent = p
end

-- người khối thô (giống người bán xe ở CuaHangXe), chân chạm đất tại goc, nhìn theo LookVector
local function nguoi(cha: Instance, goc: CFrame, mauAo: Color3): Model
	local m = Instance.new("Model")
	m.Name = "CanBoSatHach"
	local da = Color3.fromRGB(234, 192, 150)
	local quan = Color3.fromRGB(50, 56, 70)
	khoi(m, "ChanTrai", Vector3.new(0.9, 2.2, 0.9), goc * CFrame.new(-0.5, 1.1, 0), quan)
	khoi(m, "ChanPhai", Vector3.new(0.9, 2.2, 0.9), goc * CFrame.new(0.5, 1.1, 0), quan)
	khoi(m, "Than", Vector3.new(2, 2.2, 1), goc * CFrame.new(0, 3.3, 0), mauAo)
	khoi(m, "TayTrai", Vector3.new(0.8, 2.1, 0.8), goc * CFrame.new(-1.4, 3.3, 0), mauAo)
	khoi(m, "TayPhai", Vector3.new(0.8, 2.1, 0.8), goc * CFrame.new(1.4, 3.3, 0), mauAo)
	khoi(m, "Dau", Vector3.new(1.3, 1.3, 1.3), goc * CFrame.new(0, 5.05, 0), da)
	khoi(m, "Toc", Vector3.new(1.36, 0.4, 1.36), goc * CFrame.new(0, 5.6, 0.04), Color3.fromRGB(35, 30, 28))
	m.Parent = cha
	return m
end

-- vạch kẻ trên mặt đất từ a tới b (mặt phẳng ngang)
local CAO_VACH = SH.MAT_SAN + 0.1
local function vach(cha: Instance, a: Vector3, b: Vector3, rong: number, mau: Color3)
	local A = Vector3.new(a.X, CAO_VACH, a.Z)
	local B = Vector3.new(b.X, CAO_VACH, b.Z)
	local dai = (B - A).Magnitude
	if dai < 0.05 then
		return
	end
	khoi(cha, "Vach", Vector3.new(rong, 0.06, dai + rong * 0.5), CFrame.lookAt((A + B) / 2, B), mau)
end

-- vẽ 2 mép làn của một bài: gộp các đoạn gần thẳng hàng cho ít khối (nhẹ máy điện thoại)
local function veMep(cha: Instance, ds: { Vector3 }, mau: Color3)
	if #ds < 2 then
		return
	end
	local dau = ds[1]
	local huong = (ds[2] - ds[1]).Unit
	for k = 2, #ds do
		local ke = if k < #ds then (ds[k + 1] - ds[k]).Unit else nil
		if not ke or ke:Dot(huong) < math.cos(math.rad(2)) then
			vach(cha, dau, ds[k], 0.35, mau)
			dau = ds[k]
			if ke then
				huong = ke
			end
		end
	end
end

local function coc(cha: Instance, p: Vector3)
	local goc = CFrame.new(p.X, SH.MAT_SAN, p.Z)
	khoi(cha, "Coc", Vector3.new(0.7, 1.6, 0.7), goc * CFrame.new(0, 0.8, 0), Color3.fromRGB(240, 110, 20))
	khoi(cha, "VachCoc", Vector3.new(0.74, 0.3, 0.74), goc * CFrame.new(0, 1.0, 0), Color3.new(1, 1, 1))
end

local function dungSan(cha: Folder)
	local DUONG = SH.DUONG
	local TRANG = Color3.fromRGB(245, 245, 240)
	local VANG = Color3.fromRGB(250, 200, 40)
	-- nền sân xám bê tông dưới 2 dải bài thi (cho dễ nhìn hơn nền bãi)
	local function nen(u1: number, n1: number, u2: number, n2: number)
		local a, b = SH.TheGioi(u1, n1), SH.TheGioi(u2, n2)
		local tam = (a + b) / 2
		local cf = CFrame.fromMatrix(Vector3.new(tam.X, SH.MAT_SAN + 0.04, tam.Z), SH.HUONG_N, Vector3.yAxis)
		khoi(cha, "NenSan", Vector3.new(math.abs(n2 - n1), 0.06, math.abs(u2 - u1)), cf, Color3.fromRGB(120, 122, 126), Enum.Material.Concrete)
	end
	for _, r in SH.NEN_SAN do -- số 8 + đoạn rẽ + dải bài 2–4 (#137: sân vòng ra sau nhà chờ)
		nen(r[1], r[2], r[3], r[4])
	end
	-- mép làn từng bài
	for bai = 1, 4 do
		local trai, phai = {}, {}
		local dau: number?, cuoi: number? = nil, nil
		for k, e in DUONG do
			if e.bai == bai then
				dau = dau or k
				cuoi = k
			end
		end
		if dau and cuoi then
			for k = math.max(1, dau - 1), cuoi do
				local a = DUONG[math.max(1, k - 1)].p
				local b = DUONG[math.min(#DUONG, k + 1)].p
				local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z).Unit
				local ngang = Vector3.new(-d.Z, 0, d.X)
				local nr = SH.BAI[bai].nuaRong
				table.insert(trai, DUONG[k].p + ngang * nr)
				table.insert(phai, DUONG[k].p - ngang * nr)
			end
			veMep(cha, trai, TRANG)
			veMep(cha, phai, TRANG)
			-- cọc mốc ở đầu và cuối bài, 2 bên làn (cách mép 0,6 studs cho khỏi vướng xe)
			for _, k in { 1, #trai } do
				local giua = (trai[k] + phai[k]) / 2
				local ra = (trai[k] - giua).Unit
				coc(cha, trai[k] + ra * 0.6)
				coc(cha, phai[k] - ra * 0.6)
			end
			-- biển tên bài (ở đầu bài, ngoài làn)
			local moc = khoi(cha, "BienBai" .. bai, Vector3.new(0.3, 4, 0.3), CFrame.new(trai[1].X, SH.MAT_SAN + 2, trai[1].Z) + (trai[1] - phai[1]).Unit * 2.5,
				Color3.fromRGB(60, 60, 66))
			nhanNoi(moc, string.format("Bài %d · %s", bai, SH.BAI[bai].ten), 3.5, 70, Vector2.new(200, 34))
		end
	end
	-- đoạn nối: vạch vàng đứt ở tim đường (chỉ đường đi, không chấm)
	local dem = 0
	for k = 2, #DUONG do
		if DUONG[k].bai == 0 and DUONG[k - 1].bai == 0 then
			dem += 1
			if dem % 2 == 0 then
				vach(cha, DUONG[k - 1].p, DUONG[k].p, 0.3, VANG)
			end
		end
	end
	-- gờ ngang ở đường gồ ghề (chỉ để nhìn, không va chạm)
	local G = SH.GO_GHE
	local u = G.u1
	while u >= G.u2 do
		local tam = SH.TheGioi(u, G.n)
		local cf = CFrame.fromMatrix(Vector3.new(tam.X, SH.MAT_SAN + 0.15, tam.Z), SH.HUONG_N, Vector3.yAxis)
		khoi(cha, "Go", Vector3.new(SH.BAI[4].nuaRong * 2 - 0.4, 0.3, 0.7), cf, Color3.fromRGB(150, 130, 100), Enum.Material.Slate)
		u -= G.cach
	end
	-- vạch xuất phát (xanh) và vạch đích (caro đen trắng giản lược: trắng + đen)
	local function vachNgang(u0: number, n0: number, mau: Color3, ten: string, chu: string)
		local tam = SH.TheGioi(u0, n0)
		local cf = CFrame.fromMatrix(Vector3.new(tam.X, CAO_VACH, tam.Z), SH.HUONG_N, Vector3.yAxis)
		local p = khoi(cha, ten, Vector3.new(8, 0.07, 0.8), cf, mau)
		nhanNoi(p, chu, 3, 60, Vector2.new(150, 30))
	end
	vachNgang(SH.XUAT_PHAT.u + 1.5, SH.XUAT_PHAT.n, Color3.fromRGB(40, 170, 90), "VachXuatPhat", "🟢 Xuất phát")
	local cuoiDuong = DUONG[#DUONG].p
	local tamDich = Vector3.new(cuoiDuong.X, CAO_VACH, cuoiDuong.Z)
	local cfDich = CFrame.fromMatrix(tamDich, SH.HUONG_N, Vector3.yAxis)
	khoi(cha, "VachDich", Vector3.new(8, 0.07, 0.8), cfDich, Color3.new(1, 1, 1))
	local den = khoi(cha, "VachDich2", Vector3.new(8, 0.08, 0.3), cfDich, Color3.fromRGB(20, 20, 22))
	nhanNoi(den, "🏁 Về đích", 3, 60, Vector2.new(150, 30))
end

local manHinhGoiSo: { TextLabel } = {}
local viTriNuoc: Vector3? = nil -- chỗ đứng trước máy lọc nước
local NUOC_HOI = 5 -- ⚡ mỗi cốc (bằng cụng ly; trà đá 3.000đ hồi 25)
local NUOC_CHO = 300 -- giây giữa 2 lần uống (nước miễn phí nên không cho uống liên tục để hồi ⚡)
local KC_NUOC = 6 -- studs
local uongLuc: { [Player]: number } = {}

-- #137 (08/12): nhà chờ có mái ở góc sau sân thi (thay quầy nhỏ sát vỉa hè của #136) + lối đi bộ + đèn trụ + 2 xe trưng bày
local function dungQuay(cha: Folder)
	local NC = SH.NHA_CHO
	local tam = SH.TheGioi(NC.u, NC.n, SH.MAT_SAN)
	local goc = CFrame.lookAt(tam, tam - SH.HUONG_N) -- cửa nhìn ra sân thi / phố (hướng −n)
	local kq = NhaChoSatHach.Dung(cha, goc, NC.rong, NC.sau, NC.cao)
	manHinhGoiSo = kq.manHinh
	viTriNuoc = kq.mayNuoc
	if remote then
		remote:SetAttribute("ViTriNuoc", kq.mayNuoc)
	end
	if (Vector3.new(kq.choDung.X, 0, kq.choDung.Z) - Vector3.new(viTriDung.X, 0, viTriDung.Z)).Magnitude > 1 then
		warn("[SatHach] CHO_DUNG trong SatHachChung lệch với Ô 1 của nhà chờ · sửa lại cho khớp")
	end
	-- biển nổi nhìn từ xa (trên nóc nhà)
	local moc = khoi(cha, "MocBien", Vector3.new(1, 1, 1), CFrame.new(SH.TheGioi(NC.u, NC.n - NC.sau / 2, SH.MAT_SAN + NC.cao + 4)), Color3.new(1, 1, 1))
	moc.Transparency = 1
	nhanNoi(moc, "📝 Trung tâm sát hạch · thi bằng A1", 2.5, 160, Vector2.new(280, 44))
	-- vòng vàng chỗ đứng trước Ô 1 (sàn nhà cao 0,4)
	local d = SH.TheGioi(SH.CHO_DUNG.u, SH.CHO_DUNG.n, SH.MAT_SAN + 0.43)
	local vong = khoi(cha, "VongDung", Vector3.new(0.05, 5, 5), CFrame.new(d) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(250, 200, 40))
	vong.Shape = Enum.PartType.Cylinder
	vong.Transparency = 0.45
	-- lối đi bộ lát xi măng từ mép vỉa hè tới cửa (không cắt qua đường thi)
	local LD = SH.LOI_DI
	local a, b = SH.TheGioi(LD.u, LD.n1, SH.MAT_SAN + 0.05), SH.TheGioi(LD.u, LD.n2, SH.MAT_SAN + 0.05)
	khoi(cha, "LoiDi", Vector3.new(12, 0.1, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), Color3.fromRGB(196, 196, 190), Enum.Material.Concrete)
	-- đèn trụ trước cửa, sát vỉa hè (hai bên, ngoài 2 xe trưng bày)
	for _, du in { -19, 19 } do
		NhaChoSatHach.DenTru(cha, SH.TheGioi(NC.u + du, -1, SH.MAT_SAN))
	end
	-- 2 xe thi trưng bày hai bên cửa
	local ts = ThongSoXe.Lay(SH.XE_THI)
	if ts then
		for i, du in { -14, 14 } do
			local mo = KhungXe.Dung(ts.ma, ts.khung, ThongSoXe.MauSon(ts), SH.BIEN_XE_THI)
			mo.Name = "XeThi" .. i
			for _, p in mo:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored = true
					p.CanCollide, p.CanQuery, p.CanTouch = true, true, false -- #137: không đi xuyên xe trưng bày
				end
			end
			local p = SH.TheGioi(NC.u + du, NC.n - NC.sau / 2 - 4, SH.MAT_SAN)
			mo:PivotTo(CFrame.lookAt(p, p + SH.HUONG_U) * CFrame.Angles(0, math.rad(if du < 0 then 30 else -30), 0))
			mo.Parent = cha
		end
	end
end

local function dungCanh()
	local khu = workspace:FindFirstChild("Khu1") or workspace
	local cu = khu:FindFirstChild("SatHach")
	if cu then
		cu:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "SatHach"
	local san = Instance.new("Folder")
	san.Name = "San"
	dungSan(san)
	san.Parent = f
	local quay = Instance.new("Folder")
	quay.Name = "Quay"
	dungQuay(quay)
	quay.Parent = f
	f.Parent = khu
end

-- ===================== TRẠNG THÁI CHO BẢNG =====================
local thiLT: { [Player]: { cau: { { dung: number, liet: boolean, hoi: string, chon: { string } } }, han: number } } = {}
type ThiTH = {
	i: number, diem: number, bai: number, baiBD: number, quaGio: { [number]: boolean }, dangCham: boolean,
	dungTu: number?, daChongChan: boolean, viTriCu: Vector3?, tBD: number, daLen: boolean, demTrongBai: number,
}
local thiTH: { [Player]: ThiTH } = {}

local function guiTrangThai(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	local s = hoSoThi(du)
	bao(player, "TrangThai", {
		coBang = coBang(du),
		luotLT = s.LuotLT, luotTH = s.LuotTH, quaLT = s.QuaLT,
		soLanLT = s.SoLanLT, soLanTH = s.SoLanTH,
		phi = SH.LE_PHI, phiLai = SH.LE_PHI_LAI,
		oQuay = ganQuay(player),
		doiMu = typeof(du.DoShipper) == "table" and du.DoShipper.DoiMu == true,
	})
end

-- kiểm tra chung trước khi đóng phí / vào thi
local function duocLam(player: Player, du: any): boolean
	if coBang(du) then
		loi(player, "Bạn đã có bằng A1 rồi")
		return false
	end
	if not ganQuay(player) then
		loi(player, "Ra quầy trung tâm sát hạch (bãi xe Trần Nhật Duật) nhé")
		return false
	end
	if thiLT[player] or thiTH[player] then
		loi(player, "Bạn đang thi rồi")
		return false
	end
	return true
end

-- ===================== LỆ PHÍ =====================
local function dongPhi(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du or not duocLam(player, du) then
		return
	end
	local s = hoSoThi(du)
	if s.QuaLT or s.LuotLT > 0 or s.LuotTH > 0 then
		return loi(player, "Bạn đã đóng phí rồi, vào thi thôi")
	end
	if not EconomyService.TruTien(player, SH.LE_PHI, "LePhiThiA1") then
		return loi(player, "Chưa đủ tiền · cần " .. tien(SH.LE_PHI))
	end
	s.LuotLT, s.LuotTH = 1, 1
	DuLieuNguoiChoi.LuuNgay(player)
	print(string.format("[SatHach] %s đóng lệ phí %d", player.Name, SH.LE_PHI))
	bao(player, "Nhac", "📝 Đã đóng lệ phí " .. tien(SH.LE_PHI) .. " · vào thi lý thuyết trước nhé")
	guiTrangThai(player)
end

local function thiLai(player: Player, phan: any)
	if phan ~= "LT" and phan ~= "TH" then
		return
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du or not duocLam(player, du) then
		return
	end
	local s = hoSoThi(du)
	if phan == "LT" then
		-- thi lại lý thuyết: chưa đạt lý thuyết, hết lượt lý thuyết, lượt thực hành của lần đóng phí trước vẫn còn
		if s.QuaLT or s.LuotLT > 0 or s.LuotTH <= 0 then
			return guiTrangThai(player)
		end
	else
		if not s.QuaLT or s.LuotTH > 0 then
			return guiTrangThai(player)
		end
	end
	if not EconomyService.TruTien(player, SH.LE_PHI_LAI, "LePhiThiA1") then
		return loi(player, "Chưa đủ tiền · cần " .. tien(SH.LE_PHI_LAI))
	end
	if phan == "LT" then
		s.LuotLT = 1
	else
		s.LuotTH = 1
	end
	DuLieuNguoiChoi.LuuNgay(player)
	bao(player, "Nhac", "📝 Đã đóng " .. tien(SH.LE_PHI_LAI) .. " thi lại " .. (if phan == "LT" then "lý thuyết" else "thực hành"))
	guiTrangThai(player)
end

-- ===================== LÝ THUYẾT =====================
local function xao<T>(t: { T }): { T }
	local ds = table.clone(t)
	for i = #ds, 2, -1 do
		local j = math.random(1, i)
		ds[i], ds[j] = ds[j], ds[i]
	end
	return ds
end

local ketThucLT: (Player, { any }?, string?) -> ()

local function vaoLT(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du or not duocLam(player, du) then
		return
	end
	local s = hoSoThi(du)
	if s.QuaLT then
		return loi(player, "Bạn đã đạt lý thuyết, vào thi thực hành nhé")
	end
	if s.LuotLT <= 0 then
		return loi(player, "Đóng lệ phí trước nhé")
	end
	if XeService.DangLai(player) or XeService.DangLaiThu(player) then
		return loi(player, "Xuống xe rồi vào phòng thi nhé")
	end
	if OrderService.CoDon(player) then
		return loi(player, "Đang có đơn · giao xong rồi vào thi nhé")
	end
	-- trừ lượt ngay khi vào thi
	s.LuotLT -= 1
	s.SoLanLT += 1
	DuLieuNguoiChoi.LuuNgay(player)
	local liet, thuong = {}, {}
	for _, c in CAU_HOI do
		table.insert(if c.liet then liet else thuong, c)
	end
	liet, thuong = xao(liet), xao(thuong)
	local chon = {}
	for i = 1, SH.SO_CAU_LIET do
		table.insert(chon, liet[i])
	end
	for i = 1, SH.SO_CAU - SH.SO_CAU_LIET do
		table.insert(chon, thuong[i])
	end
	chon = xao(chon)
	local de = {}
	local guiDi = {}
	for _, c in chon do
		local dapAn = xao({ c.dung, table.unpack(c.sai) })
		table.insert(de, { dung = table.find(dapAn, c.dung) :: number, liet = c.liet == true, hoi = c.hoi, chon = dapAn })
		table.insert(guiDi, { hoi = c.hoi, chon = dapAn }) -- KHÔNG gửi đáp án đúng
	end
	local han = workspace:GetServerTimeNow() + SH.GIAY_LY_THUYET
	thiLT[player] = { cau = de, han = han }
	print(string.format("[SatHach] %s vào thi lý thuyết (lần %d)", player.Name, s.SoLanLT))
	bao(player, "DeThi", { cau = guiDi, han = han })
	-- hết giờ mà chưa nộp: tự thu bài (câu chưa làm tính sai)
	local bang = thiLT[player]
	task.delay(SH.GIAY_LY_THUYET + 15, function()
		if thiLT[player] == bang then
			ketThucLT(player, nil, "Hết giờ làm bài")
		end
	end)
end

ketThucLT = function(player: Player, traLoi: { any }?, lyDo: string?)
	local bai = thiLT[player]
	if not bai then
		return
	end
	thiLT[player] = nil
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	local s = hoSoThi(du)
	local dung, saiLiet = 0, false
	local sai = {}
	for i, c in bai.cau do
		local chon = if traLoi then traLoi[i] else nil
		if chon == c.dung then
			dung += 1
		else
			if c.liet then
				saiLiet = true
			end
			table.insert(sai, { hoi = c.hoi, dapAn = c.chon[c.dung], liet = c.liet })
		end
	end
	local dat = dung >= SH.CAU_DAT and not saiLiet and lyDo == nil
	if dat then
		s.QuaLT = true
	end
	DuLieuNguoiChoi.LuuNgay(player)
	print(string.format("[SatHach] %s lý thuyết %d/%d%s → %s", player.Name, dung, #bai.cau, if saiLiet then " (sai câu điểm liệt)" else "",
		if dat then "ĐẠT" else "trượt"))
	bao(player, "KetQuaLT", { dung = dung, tong = #bai.cau, dat = dat, saiLiet = saiLiet, sai = sai, lyDo = lyDo })
	guiTrangThai(player)
end

local function nopLT(player: Player, traLoi: any)
	local bai = thiLT[player]
	if not bai or typeof(traLoi) ~= "table" or #traLoi > SH.SO_CAU then
		return
	end
	local sach = {}
	for i = 1, SH.SO_CAU do
		local v = traLoi[i]
		sach[i] = if RemoteGuard.LaSoNguyen(v, 1, 4) then v else 0
	end
	if workspace:GetServerTimeNow() > bai.han + 10 then
		return ketThucLT(player, nil, "Nộp bài quá giờ")
	end
	ketThucLT(player, sach, nil)
end

-- ===================== CẤP BẰNG =====================
local function capBang(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	du.BangLai.A1 = true
	du.SatHach = { LuotLT = 0, LuotTH = 0, QuaLT = false, SoLanLT = du.SatHach.SoLanLT, SoLanTH = du.SatHach.SoLanTH }
	du.SoTay.HuyHieu[SH.HUY_HIEU] = os.time()
	player:SetAttribute("BangA1", true)
	local cap, lenCap = DuLieuNguoiChoi.CongEXP(player, SH.EXP_DAT)
	DuLieuNguoiChoi.LuuNgay(player)
	print(string.format("[SatHach] %s ĐỖ bằng A1 (lý thuyết %d lần, thực hành %d lần)", player.Name, du.SatHach.SoLanLT, du.SatHach.SoLanTH))
	bao(player, "CoBang", { exp = SH.EXP_DAT, cap = cap, lenCap = lenCap })
end

-- ===================== THỰC HÀNH =====================
local function xoaAttTH(player: Player)
	if player.Parent == Players then
		for _, ten in { "ThiThucHanh", "ThiDiem", "ThiBai", "ThiBaiBD", "ThiBD" } do
			player:SetAttribute(ten, nil)
		end
	end
end

local function ketThucTH(player: Player, xong: boolean, lyDo: string)
	local st = thiTH[player]
	if not st then
		return
	end
	thiTH[player] = nil
	xoaAttTH(player)
	local dat = xong and st.diem >= SH.DIEM_DAT
	local du = DuLieuNguoiChoi.LayHoSo(player)
	print(string.format("[SatHach] %s thực hành %d điểm → %s (%s)", player.Name, st.diem, if dat then "ĐẠT" else "trượt", lyDo))
	if XeService.DangLaiThu(player) then
		XeService.KetThucLaiThu(player, lyDo) -- cất xe thi, đưa người về trước quầy
	end
	bao(player, "KetQuaTH", { diem = st.diem, dat = dat, lyDo = lyDo })
	if dat and du and hoSoThi(du).QuaLT then
		capBang(player)
	else
		if du then
			DuLieuNguoiChoi.LuuNgay(player)
		end
	end
	guiTrangThai(player)
end

local function tru(player: Player, st: ThiTH, so: number, lyDo: string)
	st.diem -= so
	player:SetAttribute("ThiDiem", st.diem)
	bao(player, "TH_Tru", { so = so, lyDo = lyDo, diem = st.diem })
	if st.diem < SH.DIEM_DAT then
		ketThucTH(player, false, "Dưới " .. SH.DIEM_DAT .. " điểm")
	end
end

local function vaoTH(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du or not duocLam(player, du) then
		return
	end
	local s = hoSoThi(du)
	if not s.QuaLT then
		return loi(player, "Phải đạt lý thuyết trước nhé")
	end
	if s.LuotTH <= 0 then
		return loi(player, "Hết lượt thực hành · đóng " .. tien(SH.LE_PHI_LAI) .. " để thi lại")
	end
	if not (typeof(du.DoShipper) == "table" and du.DoShipper.DoiMu == true) then
		return loi(player, "Đội mũ bảo hiểm rồi mới được vào sân (bấm ⛑️)")
	end
	if XeService.DangLai(player) or XeService.DangLaiThu(player) then
		return loi(player, "Xuống xe của mình rồi vào sân nhé")
	end
	if OrderService.CoDon(player) then
		return loi(player, "Đang có đơn · giao xong rồi vào thi nhé")
	end
	local nv = player.Character
	if not nv then
		return
	end
	-- trừ lượt ngay khi vào sân
	s.LuotTH -= 1
	s.SoLanTH += 1
	DuLieuNguoiChoi.LuuNgay(player)
	-- đưa người tới vạch xuất phát, nhìn theo hướng chạy (+u)
	local X = SH.XUAT_PHAT
	local p = SH.TheGioi(X.u, X.n, SH.MAT_SAN + 3)
	GiamSat.ChoPhepDichChuyen(player, 8)
	nv:PivotTo(CFrame.lookAt(p, p + SH.HUONG_U))
	task.wait(0.4)
	if player.Parent ~= Players then
		return
	end
	local ve = SH.TheGioi(SH.CHO_DUNG.u, SH.CHO_DUNG.n, SH.MAT_SAN + 3)
	local cfVe = CFrame.lookAt(ve, ve + SH.HUONG_N) -- về đứng trước quầy, nhìn vào quầy
	if not XeService.BatDauLaiThu(player, SH.XE_THI, cfVe, { giay = SH.GIAY_TOI_DA + 5, bien = SH.BIEN_XE_THI, lyDoHet = "Hết giờ thi", loai = "SatHach" }) then
		s.LuotTH += 1 -- không vào được thì trả lại lượt
		s.SoLanTH -= 1
		GiamSat.ChoPhepDichChuyen(player, 5)
		nv:PivotTo(cfVe)
		return loi(player, "Chưa vào sân được · thử lại sau ít giây")
	end
	local bayGio = workspace:GetServerTimeNow()
	thiTH[player] = { i = 1, diem = SH.DIEM_GOC, bai = 0, baiBD = 0, quaGio = {}, dangCham = false, daChongChan = false,
		tBD = os.clock(), daLen = false, demTrongBai = 0 }
	player:SetAttribute("ThiThucHanh", true)
	player:SetAttribute("ThiDiem", SH.DIEM_GOC)
	player:SetAttribute("ThiBai", 0)
	player:SetAttribute("ThiBD", bayGio)
	print(string.format("[SatHach] %s vào thi thực hành (lần %d)", player.Name, s.SoLanTH))
end

-- chấm 1 người (gọi 10 lần / giây)
local function chamMot(player: Player, st: ThiTH, dt: number)
	local ten = function(b: number): string
		return SH.BAI[b].ten
	end
	if not XeService.DangLaiThu(player) then
		return ketThucTH(player, false, "Bỏ dở bài thi")
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	if os.clock() - st.tBD > SH.GIAY_TOI_DA then
		return ketThucTH(player, false, "Hết giờ thi")
	end
	if not (typeof(du.DoShipper) == "table" and du.DoShipper.DoiMu == true) then
		return ketThucTH(player, false, "Tháo mũ bảo hiểm khi đang thi")
	end
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not (hrp and hrp:IsA("BasePart")) then
		return
	end
	-- chờ xe thi gắn vào người rồi mới chấm
	if not st.daLen then
		if player:GetAttribute("DangLaiXe") == true then
			st.daLen = true
			st.viTriCu = hrp.Position
		end
		return
	end
	local p = hrp.Position
	local v = if st.viTriCu then Vector3.new(p.X - st.viTriCu.X, 0, p.Z - st.viTriCu.Z).Magnitude / math.max(dt, 1e-3) else 0
	st.viTriCu = p
	local i, lech = SH.TimTienDo(p, st.i, 2, 8)
	st.i = i
	local e = SH.DUONG[i]
	local bai = e.bai
	-- sang bài mới
	if bai > 0 and bai ~= st.bai then
		st.bai = bai
		st.baiBD = os.clock()
		st.demTrongBai = 0
		st.dangCham = false
		player:SetAttribute("ThiBai", bai)
		player:SetAttribute("ThiBaiBD", workspace:GetServerTimeNow())
		bao(player, "TH_Bai", { bai = bai, ten = ten(bai) })
	elseif bai == 0 and st.bai > 0 then
		st.bai = -st.bai -- đã ra khỏi bài (giữ số âm để biết bài vừa xong)
		player:SetAttribute("ThiBaiBD", nil)
	end
	if bai > 0 then
		st.demTrongBai += 1
	end
	-- ra ngoài hình (vài mốc đầu của mỗi bài chỉ chấm chạm vạch, để kịp vào làn từ đoạn nối rộng)
	if lech > e.nuaRong + SH.LECH_RA and (bai == 0 or st.demTrongBai > 3) then
		return ketThucTH(player, false, if bai > 0 then ("Đi ra ngoài hình · " .. ten(bai)) else "Đi ra ngoài đường thi")
	end
	if bai > 0 then
		-- chạm vạch
		if lech > e.nuaRong - SH.LECH_CHAM then
			if not st.dangCham then
				st.dangCham = true
				tru(player, st, SH.TRU_CHAM_VACH, "Chạm vạch · " .. ten(bai))
				if not thiTH[player] then
					return
				end
			end
		elseif lech < e.nuaRong - SH.LECH_CHAM - 0.4 then
			st.dangCham = false
		end
		-- chống chân (xe gần như đứng yên quá 1 giây trong bài)
		if v < SH.TOC_CHONG_CHAN then
			st.dungTu = st.dungTu or os.clock()
			if os.clock() - (st.dungTu :: number) > SH.GIAY_CHONG_CHAN and not st.daChongChan then
				st.daChongChan = true
				tru(player, st, SH.TRU_CHONG_CHAN, "Chống chân · " .. ten(bai))
				if not thiTH[player] then
					return
				end
			end
		elseif v > 3 then
			st.dungTu = nil
			st.daChongChan = false
		end
		-- quá giờ bài
		if not st.quaGio[bai] and os.clock() - st.baiBD > SH.BAI[bai].gioiHan then
			st.quaGio[bai] = true
			tru(player, st, SH.TRU_QUA_GIO, "Quá giờ · " .. ten(bai))
			if not thiTH[player] then
				return
			end
		end
	else
		st.dungTu = nil
		st.daChongChan = false
	end
	-- về đích
	if i >= #SH.DUONG - 1 then
		return ketThucTH(player, true, "Về đích")
	end
end

local tich = 0
local function moiKhung(dt: number)
	tich += dt
	if tich < 0.1 then
		return
	end
	local buoc = tich
	tich = 0
	for player, st in thiTH do
		local ok, e = pcall(chamMot, player, st, buoc)
		if not ok then
			warn("[SatHach] lỗi chấm: " .. tostring(e))
		end
	end
end

-- #137: bấm "🪑 Ngồi chờ" cạnh ghế trống (ghế CanTouch = false nên đi ngang không tự ngồi; nhảy để đứng dậy)
local function ngoi(player: Player, ghe: any)
	if typeof(ghe) ~= "Instance" or not ghe:IsA("Seat") or not CollectionService:HasTag(ghe, "GheChoSatHach") or ghe.Occupant then
		return
	end
	if thiTH[player] or XeService.DangLai(player) or XeService.DangLaiThu(player) then
		return
	end
	local nv = player.Character
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
	if not (hum and hrp and hrp:IsA("BasePart")) or hum.Health <= 0 or hum.Sit then
		return
	end
	if (hrp.Position - ghe.Position).Magnitude > SH.KC_GHE + 4 then -- trừ hao độ trễ mạng
		return
	end
	ghe:Sit(hum)
end

-- #137: uống nước ở máy lọc (miễn phí): +5 ⚡, 5 phút 1 lần, cầm cốc giấy trên tay 4 giây
local function camCocGiay(nv: Model)
	local tay = (nv:FindFirstChild("RightHand") or nv:FindFirstChild("Right Arm")) :: BasePart?
	if not tay or nv:FindFirstChild("CocGiay") then
		return
	end
	local coc = Instance.new("Part")
	coc.Name = "CocGiay"
	coc.Shape = Enum.PartType.Cylinder
	coc.Size = Vector3.new(0.5, 0.34, 0.34)
	coc.Color = Color3.fromRGB(245, 245, 245)
	coc.Material = Enum.Material.SmoothPlastic
	coc.Massless = true
	coc.CanCollide, coc.CanTouch, coc.CanQuery = false, false, false
	coc.CastShadow = false
	local day = if tay.Name == "RightHand" then tay.Size.Y / 2 + 0.05 else tay.Size.Y / 2 - 0.1
	coc.CFrame = tay.CFrame * CFrame.new(0, -day, -0.15) * CFrame.Angles(0, 0, math.pi / 2)
	local han = Instance.new("WeldConstraint")
	han.Part0, han.Part1 = tay, coc
	han.Parent = coc
	coc.Parent = nv
	task.delay(4, function()
		coc:Destroy()
	end)
end
local function uongNuoc(player: Player)
	local nv = player.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
	if not (viTriNuoc and nv and hrp and hrp:IsA("BasePart")) or thiTH[player] or XeService.DangLai(player) or XeService.DangLaiThu(player) then
		return
	end
	local p = hrp.Position
	if Vector3.new(p.X - viTriNuoc.X, 0, p.Z - viTriNuoc.Z).Magnitude > KC_NUOC + 4 then -- trừ hao độ trễ mạng
		return
	end
	local con = (uongLuc[player] or -math.huge) + NUOC_CHO - os.clock()
	if con > 0 then
		bao(player, "Nhac", string.format("💧 Vừa uống rồi · %d phút nữa uống tiếp nhé", math.ceil(con / 60)))
		return
	end
	uongLuc[player] = os.clock()
	NangLuong.Cong(player, NUOC_HOI)
	camCocGiay(nv)
	bao(player, "Nhac", string.format("💧 Uống cốc nước mát · +%d ⚡", NUOC_HOI))
end

-- màn hình gọi số trong nhà chờ: cứ ~25 giây gọi số kế tiếp, luân phiên Ô 1 / Ô 2 (chỉ trang trí)
local function vongGoiSo()
	local so = math.random(1, 40)
	while true do
		task.wait(25)
		so = so % 999 + 1
		if manHinhGoiSo[1] and manHinhGoiSo[1].Parent then
			manHinhGoiSo[1].Text = string.format("MỜI SỐ %03d", so)
			if manHinhGoiSo[2] then
				manHinhGoiSo[2].Text = "→ Ô " .. (so % 2 + 1)
			end
		end
	end
end

-- ===================== KHỞI ĐỘNG =====================
function SatHachService.BatDau()
	local Remotes = ReplicatedStorage:WaitForChild("Remotes")
	local r = Remotes:FindFirstChild("SatHach") :: RemoteEvent?
	if not r then
		local moi = Instance.new("RemoteEvent")
		moi.Name = "SatHach"
		moi.Parent = Remotes
		r = moi
	end
	remote = r :: RemoteEvent
	remote:SetAttribute("ViTriQuay", viTriDung)
	task.defer(dungCanh)
	task.spawn(vongGoiSo)

	RemoteGuard.KetNoi(remote, { ten = "SatHach", soLan = 10, trongGiay = 5 }, function(player: Player, lenh: any, a: any)
		if lenh == "Xem" then
			guiTrangThai(player)
		elseif lenh == "Ngoi" then
			ngoi(player, a)
		elseif lenh == "UongNuoc" then
			uongNuoc(player)
		elseif lenh == "DongPhi" then
			RemoteGuard.ChayCoKhoa(player, "SatHach", function()
				dongPhi(player)
			end)
		elseif lenh == "ThiLai" then
			RemoteGuard.ChayCoKhoa(player, "SatHach", function()
				thiLai(player, a)
			end)
		elseif lenh == "VaoLT" then
			RemoteGuard.ChayCoKhoa(player, "SatHach", function()
				vaoLT(player)
			end)
		elseif lenh == "NopLT" then
			RemoteGuard.ChayCoKhoa(player, "SatHach", function()
				nopLT(player, a)
			end)
		elseif lenh == "VaoTH" then
			RemoteGuard.ChayCoKhoa(player, "SatHach", function()
				vaoTH(player)
			end)
		end
	end)

	RunService.Heartbeat:Connect(moiKhung)

	local function khiVao(player: Player)
		task.spawn(function()
			if DuLieuNguoiChoi.ChoSanSang(player, 90) then
				local du = DuLieuNguoiChoi.LayHoSo(player)
				if du then
					hoSoThi(du)
					player:SetAttribute("BangA1", coBang(du))
				end
			end
		end)
	end
	Players.PlayerAdded:Connect(khiVao)
	for _, p in Players:GetPlayers() do
		khiVao(p)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		uongLuc[player] = nil
		thiLT[player] = nil -- thoát giữa chừng: lượt đã trừ lúc vào thi
		thiTH[player] = nil
	end)

	-- CHỈ TRONG STUDIO: _SatHach:Invoke("DenQuay", userId) — đưa tới trước quầy;
	-- ("Bang", userId, true/false) — đặt / gỡ bằng A1; ("Luot", userId, luotLT, luotTH, quaLT) — đặt lượt thi; ("Xem", userId)
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_SatHach"
		bf.OnInvoke = function(lenh: string, userId: number, a: any?, b: any?, c: any?): any
			local player = Players:GetPlayerByUserId(userId)
			local du = player and DuLieuNguoiChoi.LayHoSo(player)
			if not (player and du) then
				return "không có người chơi / hồ sơ"
			end
			local s = hoSoThi(du)
			if lenh == "DenQuay" and player.Character then
				local p = SH.TheGioi(SH.CHO_DUNG.u, SH.CHO_DUNG.n, SH.MAT_SAN + 3)
				GiamSat.ChoPhepDichChuyen(player, 5)
				player.Character:PivotTo(CFrame.lookAt(p, p + SH.HUONG_N))
				return "đã tới quầy sát hạch"
			elseif lenh == "Bang" then
				du.BangLai.A1 = a == true
				player:SetAttribute("BangA1", a == true)
			elseif lenh == "Luot" then
				s.LuotLT, s.LuotTH, s.QuaLT = tonumber(a) or 0, tonumber(b) or 0, c == true
			end
			return string.format("bằng A1 %s · lượt LT %d, TH %d · qua LT %s · đã thi LT %d lần, TH %d lần · đang thi TH %s",
				tostring(coBang(du)), s.LuotLT, s.LuotTH, tostring(s.QuaLT), s.SoLanLT, s.SoLanTH, tostring(thiTH[player] ~= nil))
		end
		bf.Parent = game:GetService("ServerStorage")
	end
end

return SatHachService
