--!strict
-- CuaHangXe (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 3.11 phần 1 (#113)
-- Cửa hàng xe (số 30 Trần Quang Khải) + Gara ở nhà trọ (góc Hồng Hà – Trần Quang Khải, #114):
--   • Mua xe: client chỉ gửi MÃ MẪU XE. Server tự tra giá trong Shared/ThongSoXe, kiểm tra đứng ở cửa hàng, đang đi bộ,
--     đủ tiền, đủ cấp shipper, có bằng lái (từ 4.9), còn chỗ trong gara, khóa chống bấm 2 lần,
--     TRỪ TIỀN rồi TẠO XE ngay trong cùng một bước. Xe mới thành xe đang dùng, xe cũ tự cất vào gara.
--   • Lái thử 60 giây: miễn phí, không tốn xăng, không tính km, không nhận đơn (XeService lo phần xe).
--   • Gara: danh sách xe trên màn hình (#86). Đứng ở gara mới ĐỔI xe được; xe đang dùng thì "Lấy xe" ở đâu cũng được.
--     #118: "gara" = chỗ đưa vé trước chòi bác trông xe (Workspace/Khu1/NhaTro/NhaXe/ChoLayXe, DungNhaTro dựng).
--     Mẫu xe trưng bày cho hàng xe ở nhà xe: ReplicatedStorage/MauXeGara (client tự clone, chỉ máy mình thấy).
--     3 chỗ (Chiến Mã Của Bố không chiếm chỗ), mua thêm chỗ 4 (300.000đ), chỗ 5 (800.000đ).
--     Xe điện nằm trong gara sạc chậm được (3 phút chơi, nửa giá trạm sạc; lấy ra sớm thì hoàn tiền phần chưa sạc).
-- Remote: Remotes/CuaHangXe (RemoteEvent 2 chiều). Client → server: "XemGara", "Mua", "LaiThu", "DoiXe", "MuaCho", "SacGara",
--   3.12 (#122): "XemBien", "MuaBien" (5 chữ số, ở quầy biển số của cửa hàng xe), "GanBien" ({ ma, so }, ở nhà xe).
-- Server → client: "Gara" (danh sách), "DaMua", "DaDoiXe", "Loi" (câu báo), "DaMuaCho", "DaSac".
-- Attribute trên Remote cho client: ViTriCuaHang, ViTriGara (Vector3, chỗ đứng), HuongCuaHang (Vector3, hướng ra phố).
-- Attribute trên Player: "SoXeGara" (số xe đang chiếm chỗ gara), "SoChoGara" (DuLieuNguoiChoi ghi).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ServerModules = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi")) :: any
local EconomyService = require(ServerModules:WaitForChild("EconomyService")) :: any
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard")) :: any
local XeService = require(ServerModules:WaitForChild("XeService")) :: any
local OrderService = require(ServerModules:WaitForChild("OrderService")) :: any
-- Sửa 11/12 (soát lại): dùng SoThuNhap.CatLyDo để lý do tiền có tên xe luôn ≤ 64 byte (SoThuNhap không require module này → không vòng)
local SoThuNhap = require(ServerModules:WaitForChild("SoThuNhap")) :: any
local KhungXe = require(ServerModules:WaitForChild("KhungXe")) :: any
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local BienSo = require(Shared:WaitForChild("BienSo") :: ModuleScript) :: any
local GiamSat = require(ServerModules:WaitForChild("GiamSat")) :: any -- 3.13 (#123)
local NhiemVuChung = require(Shared:WaitForChild("NhiemVuChung") :: ModuleScript) :: any -- 5.3: luật đủ cấp xe nhiệm vụ

local CuaHangXe = {}

-- ===================== CẤU HÌNH =====================
local CAN_BANG_LAI = true -- 4.9 (#136): đã có trung tâm sát hạch → mua xe cần bằng A1 / A (trước đó tạm miễn từ 29/11)
local KC_CUA_HANG = 30 -- studs (≈ 8,4 m) quanh vòng đứng trước cửa hàng (có trừ hao độ trễ mạng)
local KC_GARA = 30
local GIA_CHO_THEM: { [number]: number } = { [4] = 300000, [5] = 800000 } -- chỗ thứ 4, thứ 5
local CHO_TOI_DA = 5
local CHO_LAI_THU = 5 -- giây giữa 2 lần lái thử

local DIEM_CUA_HANG, DIEM_GARA = "Diem27", "Diem35" -- điểm chức năng trong Workspace/Khu1/DiemChucNang

-- ===================== VỊ TRÍ =====================
type Diem = { dung: Vector3, mat: Vector3, ra: Vector3 } -- chỗ đứng (vòng), điểm mặt tiền, hướng ra phố
local cuaHang: Diem? = nil
local gara: Diem? = nil

local thamSoDat = RaycastParams.new()
thamSoDat.FilterType = Enum.RaycastFilterType.Exclude
thamSoDat.RespectCanCollide = true

local function docDiem(ten: string): Diem?
	local khu = workspace:FindFirstChild("Khu1")
	local dcn = khu and khu:FindFirstChild("DiemChucNang")
	local m = dcn and dcn:FindFirstChild(ten)
	local vong = m and m:FindFirstChild("VongDung")
	local bang = m and m:FindFirstChild("BangHieu")
	if not (vong and bang and vong:IsA("BasePart") and bang:IsA("BasePart")) then
		return nil
	end
	local ra = Vector3.new(bang.CFrame.LookVector.X, 0, bang.CFrame.LookVector.Z).Unit
	return { dung = vong.Position, mat = Vector3.new(bang.Position.X, vong.Position.Y, bang.Position.Z), ra = ra }
end

-- #118: vị trí gara = chỗ đưa vé ở chòi bác trông xe; chưa dựng nhà trọ mới thì dùng điểm 35 như cũ
local function docGara(): Diem?
	local khu = workspace:FindFirstChild("Khu1")
	local nt = khu and khu:FindFirstChild("NhaTro")
	local cho = nt and nt:FindFirstChild("ChoLayXe", true)
	if cho and cho:IsA("BasePart") then
		local ra = Vector3.new(cho.CFrame.LookVector.X, 0, cho.CFrame.LookVector.Z).Unit
		return { dung = cho.Position, mat = cho.Position, ra = ra }
	end
	return docDiem(DIEM_GARA)
end

-- #118: mẫu xe trưng bày (mỗi mẫu 1 cái, không biển số) để client bày xe của mình ở nhà xe
local function taoMauTrungBay()
	local cu = ReplicatedStorage:FindFirstChild("MauXeGara")
	if cu then
		cu:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "MauXeGara"
	for _, ts in ThongSoXe.DS do
		local mo = KhungXe.Dung(ts.ma, ts.khung, ThongSoXe.MauSon(ts), "")
		mo.Name = ts.ma
		for _, p in mo:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored = true
				p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
			end
		end
		mo.Parent = f
	end
	f.Parent = ReplicatedStorage
end

local function matDat(p: Vector3): number
	local kq = workspace:Raycast(Vector3.new(p.X, p.Y + 12, p.Z), Vector3.new(0, -30, 0), thamSoDat)
	return if kq then kq.Position.Y else p.Y
end

local function gan(player: Player, d: Diem?, kc: number): boolean
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not (d and hrp and hrp:IsA("BasePart")) then
		return false
	end
	local p = hrp.Position
	return (Vector3.new(p.X, 0, p.Z) - Vector3.new(d.dung.X, 0, d.dung.Z)).Magnitude <= kc
end

-- ===================== DỰNG KHỐI THÔ: QUẦY, NGƯỜI BÁN, XE TRƯNG BÀY =====================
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

-- người khối thô (giống chủ quán ở 3.8), chân chạm đất tại `goc`, nhìn theo LookVector của goc
local function nguoi(cha: Instance, goc: CFrame, mauAo: Color3): Model
	local m = Instance.new("Model")
	m.Name = "NguoiBanXe"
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

local function nhanNoi(p: BasePart, chu: string, cao: number)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Nhan"
	bb.Size = UDim2.fromOffset(220, 40)
	bb.StudsOffset = Vector3.new(0, cao, 0)
	bb.MaxDistance = 90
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

local function dungCanh()
	local khu = workspace:FindFirstChild("Khu1") or workspace
	local cu = khu:FindFirstChild("CuaHangXe")
	if cu then
		cu:Destroy()
	end
	local thuMuc = Instance.new("Folder")
	thuMuc.Name = "CuaHangXe"
	thamSoDat.FilterDescendantsInstances = { thuMuc }
	local d = cuaHang
	if d then
		-- quầy + người bán đứng sát mặt tiền, quay ra phố; 3 xe trưng bày (xe đạp, xe số, xe ga) 2 bên quầy
		local ngang = Vector3.yAxis:Cross(d.ra) -- dọc mặt tiền
		local function cfTai(lechRa: number, lechNgang: number, cao: number): CFrame
			local p = d.mat + d.ra * lechRa + ngang * lechNgang
			local y = matDat(p)
			return CFrame.lookAt(Vector3.new(p.X, y + cao, p.Z), Vector3.new(p.X, y + cao, p.Z) + d.ra)
		end
		nguoi(thuMuc, cfTai(1.2, 0, 0), Color3.fromRGB(25, 113, 194))
		local quay = khoi(thuMuc, "Quay", Vector3.new(4.5, 3, 1.4), cfTai(2.8, 0, 1.5), Color3.fromRGB(150, 110, 70), Enum.Material.Wood)
		khoi(thuMuc, "MatQuay", Vector3.new(4.8, 0.2, 1.7), cfTai(2.8, 0, 3.1), Color3.fromRGB(235, 230, 220))
		nhanNoi(quay, "🛵 Cửa hàng xe · mua xe, lái thử", 7.5) -- cao hơn đầu người bán
		for i, ma in { "LachKheMini", "LiDon", "CopVoCuc" } do
			local ts = ThongSoXe.Lay(ma)
			if ts then
				local mo = KhungXe.Dung(ts.ma, ts.khung, ThongSoXe.MauSon(ts), "MẪU TRƯNG")
				mo.Name = "XeTrungBay_" .. ma
				for _, p in mo:GetDescendants() do
					if p:IsA("BasePart") then
						p.Anchored = true
						p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
					end
				end
				local lech = ({ -8, 7, 14 })[i] -- xe đạp bên trái, xe số + xe ga bên phải (cách nhau đủ xa, không chồng lên nhau)
				-- xe quay ngang ra phố (nghiêng 45° cho đẹp)
				local c = cfTai(2.6, lech, 0) * CFrame.Angles(0, math.rad(if lech < 0 then 60 else -60), 0)
				mo:PivotTo(c)
				mo.Parent = thuMuc
			end
		end
	end
	local g = gara
	local khuNT = workspace:FindFirstChild("Khu1")
	local coChoi = khuNT and khuNT:FindFirstChild("NhaTro") and khuNT.NhaTro:FindFirstChild("ChoLayXe", true)
	if g and not coChoi then -- có chòi bác trông xe (#118) thì chòi đã có nhãn riêng
		local p = g.dung
		local bien = khoi(thuMuc, "MocGara", Vector3.new(0.2, 0.2, 0.2), CFrame.new(p.X, matDat(p) + 0.5, p.Z), Color3.new(1, 1, 1))
		bien.Transparency = 1
		nhanNoi(bien, "🏠 Gara xe của bạn", 6)
	end
	thuMuc.Parent = khu
end

-- ===================== GARA: DỮ LIỆU =====================
local function laXeKhoiDau(xe: any): boolean
	return xe.Mau == ThongSoXe.XE_KHOI_DAU
end

-- 5.3: xe nhiệm vụ (Hộp Quà Chăm Chỉ) cũng không chiếm chỗ gara, như Chiến Mã Của Bố (quà tặng không làm người chơi hết chỗ mua xe)
local function soXeChiemCho(du: any): number
	local n = 0
	for _, xe in du.Xe do
		if not laXeKhoiDau(xe) and xe.NguonGoc ~= "NhiemVu" then
			n += 1
		end
	end
	return n
end

local function capNhatSoXe(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if du and player.Parent == Players then
		player:SetAttribute("SoXeGara", soXeChiemCho(du))
		player:SetAttribute("SoChoGara", du.SoChoGara)
	end
end

local remote: RemoteEvent
local function bao(player: Player, loai: string, duLieu: any?)
	if player.Parent == Players then
		remote:FireClient(player, loai, duLieu or {})
	end
end
local function loi(player: Player, chu: string)
	bao(player, "Loi", { chu = chu })
end

local function guiGara(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	local ngoai = XeService.XeNgoai(player)
	local ds = {}
	for ma, xe in du.Xe do
		local ts = ThongSoXe.Lay(xe.Mau)
		if ts then
			-- cập nhật pin của xe đang sạc ở gara (chưa rút)
			if xe.SacGara then
				XeService.ChotSacGara(player, ma, false)
			end
			table.insert(ds, {
				ma = ma,
				mau = xe.Mau,
				ten = ts.ten,
				cap = ts.cap,
				bienSo = if ts.khung == "XeDap" then "" else xe.BienSo,
				bienGoc = if ts.khung == "XeDap" then "" else (xe.BienGoc or xe.BienSo), -- #122
				coBienMua = xe.BienGoc ~= nil,
				xeDap = ts.khung == "XeDap",
				xang = math.floor(xe.Xang + 0.5),
				km = math.floor(xe.Km * 10 + 0.5) / 10,
				dangDung = ma == du.XeDangDung,
				ngoai = ma == ngoai,
				khoiDau = laXeKhoiDau(xe),
				dien = ts.dien,
				sac = if xe.SacGara then math.floor(XeService.TienDoSacGara(du, xe) * 100) else nil,
				giaSac = XeService.GiaSacGara(xe),
				ngayCo = xe.NgayCo,
				-- 5.3: xe nhiệm vụ + lý do chưa lái được (client cũ bỏ qua 2 trường này; server vẫn chặn ở "DoiXe")
				nhiemVu = xe.NguonGoc == "NhiemVu",
				khoa = if xe.NguonGoc == "NhiemVu" then select(2, NhiemVuChung.DuCapXe(ts, du)) else nil,
			})
		end
	end
	table.sort(ds, function(a, b)
		if a.dangDung ~= b.dangDung then
			return a.dangDung
		end
		return (a.ngayCo or 0) > (b.ngayCo or 0)
	end)
	bao(player, "Gara", {
		ds = ds,
		soCho = du.SoChoGara,
		dungCho = soXeChiemCho(du),
		giaChoMoi = GIA_CHO_THEM[du.SoChoGara + 1],
		oGara = gan(player, gara, KC_GARA),
		kho = (function()
			local t = {}
			for _, b in du.KhoBien or {} do
				table.insert(t, b.so)
			end
			return t
		end)(),
	})
end

-- ===================== BIỂN SỐ (3.12, #122) =====================
-- xe (mã) đang đeo biển mua `so` (nil = biển đang nằm trong kho, chưa gắn xe nào)
local function xeDangDeo(du: any, so: string): string?
	for ma, xe in du.Xe do
		if xe.BienGoc and xe.BienSo == so then
			return ma
		end
	end
	return nil
end

-- in lại biển trên xe đang ở ngoài (đang đỗ / đang cưỡi) + Attribute BienSo của xe đang dùng
local function inLaiBien(player: Player, du: any, ma: string)
	local xe = du.Xe[ma]
	if not xe or ma ~= du.XeDangDung then
		return
	end
	player:SetAttribute("BienSo", xe.BienSo)
	-- xe đang đỗ (Workspace/XeDo/Xe_<UserId>) + xe đang cưỡi (Model có khối BienSo nằm trong nhân vật; xe lái thử thì bỏ qua)
	local ds: { Instance } = {}
	local thuMuc = workspace:FindFirstChild("XeDo")
	local xeDoMo = thuMuc and thuMuc:FindFirstChild("Xe_" .. player.UserId)
	if xeDoMo then
		table.insert(ds, xeDoMo)
	end
	if player.Character then
		for _, c in player.Character:GetChildren() do
			if c:IsA("Model") and c:FindFirstChild("BienSo") then
				table.insert(ds, c)
			end
		end
	end
	for _, mo in ds do
		local bien = mo:FindFirstChild("BienSo")
		local chu = bien and bien:FindFirstChild("So", true)
		if chu and chu:IsA("TextLabel") and chu.Text ~= "LÁI THỬ" then
			chu.Text = BienSo.HaiDong(xe.BienSo)
		end
	end
end

local function guiBien(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	local kho = {}
	for _, b in du.KhoBien or {} do
		local ma = xeDangDeo(du, b.so)
		local ts = ma and ThongSoXe.Lay(du.Xe[ma].Mau)
		table.insert(kho, { so = b.so, nhom = BienSo.TEN_NHOM[b.nhom] or b.nhom, xe = if ts then ts.ten else nil })
	end
	bao(player, "Bien", { kho = kho, toiDa = BienSo.KhoToiDa(du.SoChoGara), gia = BienSo.GIA_THUONG, oCuaHang = gan(player, cuaHang, KC_CUA_HANG) })
end

local function muaBien(player: Player, so5: any)
	if not BienSo.HopLe(so5) then
		return loi(player, "Nhập đủ 5 chữ số nhé")
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	if not gan(player, cuaHang, KC_CUA_HANG) then
		return loi(player, "Ra quầy biển số ở cửa hàng xe (số 30 Trần Quang Khải) mới mua được")
	end
	if BienSo.BiChan(so5) then
		return loi(player, "Số này không dùng được, chọn số khác nhé")
	end
	local nhom = BienSo.PhanLoai(so5)
	if nhom ~= "Thuong" then
		return loi(player, string.format("%s là số đẹp (%s) · mở bán sau", BienSo.DinhDang(so5), BienSo.TEN_NHOM[nhom]))
	end
	du.KhoBien = du.KhoBien or {}
	local so = BienSo.DinhDang(so5)
	for _, b in du.KhoBien do
		if b.so == so then
			return loi(player, "Biển này đã có trong kho của bạn rồi")
		end
	end
	if #du.KhoBien >= BienSo.KhoToiDa(du.SoChoGara) then
		return loi(player, string.format("Kho biển đã đủ %d biển", BienSo.KhoToiDa(du.SoChoGara)))
	end
	if not EconomyService.TruTien(player, BienSo.GIA_THUONG, "Mua biển số " .. so) then
		return loi(player, "Chưa đủ tiền · cần " .. DonVi.DinhDangTien(BienSo.GIA_THUONG))
	end
	table.insert(du.KhoBien, { so = so, nhom = nhom, ngay = os.time() })
	DuLieuNguoiChoi.LuuNgay(player)
	print(string.format("[BienSo] %s mua biển %s", player.Name, so))
	bao(player, "DaMuaBien", { so = so })
	guiBien(player)
end

-- gắn biển trong kho vào 1 xe (so = "" → trả xe về biển gốc). Làm ở nhà xe.
local function ganBien(player: Player, thamSo: any)
	if typeof(thamSo) ~= "table" or not RemoteGuard.LaMa(thamSo.ma) or typeof(thamSo.so) ~= "string" or #thamSo.so > 20 then
		return
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local xe = du and du.Xe[thamSo.ma]
	local ts = xe and ThongSoXe.Lay(xe.Mau)
	if not (du and xe and ts) then
		return
	end
	if ts.khung == "XeDap" then
		return loi(player, "Xe đạp không có biển số")
	end
	if not gan(player, gara, KC_GARA) then
		return loi(player, "Về nhà xe nhà trọ nhờ bác trông xe gắn biển nhé")
	end
	local so = thamSo.so
	if so ~= "" then
		local coTrongKho = false
		for _, b in du.KhoBien or {} do
			coTrongKho = coTrongKho or b.so == so
		end
		if not coTrongKho then
			return loi(player, "Biển này không có trong kho")
		end
		if xe.BienGoc and xe.BienSo == so then
			return -- đang đeo rồi
		end
		-- biển đang ở xe khác: xe đó quay về biển gốc
		local maCu = xeDangDeo(du, so)
		if maCu then
			local xeCu = du.Xe[maCu]
			xeCu.BienSo, xeCu.BienGoc = xeCu.BienGoc, nil
			inLaiBien(player, du, maCu)
		end
		if not xe.BienGoc then
			xe.BienGoc = xe.BienSo
		end
		xe.BienSo = so
	else
		if not xe.BienGoc then
			return
		end
		xe.BienSo, xe.BienGoc = xe.BienGoc, nil
	end
	inLaiBien(player, du, thamSo.ma)
	DuLieuNguoiChoi.LuuNgay(player)
	bao(player, "DaGanBien", { ten = ts.ten, so = xe.BienSo, goc = xe.BienGoc == nil })
	guiGara(player)
end

-- ===================== MUA XE =====================
local function muaXe(player: Player, maMau: any)
	if not RemoteGuard.LaMa(maMau) then
		return
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local ts = ThongSoXe.Lay(maMau)
	if not (du and ts) or not ts.banCap or ts.gia <= 0 then
		return loi(player, "Xe này chưa bán")
	end
	if not gan(player, cuaHang, KC_CUA_HANG) then
		return loi(player, "Lại gần quầy cửa hàng xe nhé")
	end
	if XeService.DangLai(player) or XeService.DangLaiThu(player) then
		return loi(player, "Xuống xe rồi mới mua được")
	end
	-- Sửa 11/12 (soát lại): mua xe tự chuyển sang xe mới (DatXeDangDung) → chặn khi đang có đơn, giống đổi xe
	if OrderService.CoDon(player) then
		return loi(player, "Đang có đơn · giao xong rồi mua xe nhé")
	end
	if du.CapShipper < (ts.capShipper or 1) then
		return loi(player, string.format("Cần cấp shipper %d (bạn đang cấp %d)", ts.capShipper, du.CapShipper))
	end
	if CAN_BANG_LAI and ts.bang ~= "" and not (du.BangLai :: any)[ts.bang] then
		return loi(player, "Cần bằng lái " .. ts.bang .. " · thi ở trung tâm sát hạch (bãi xe Trần Nhật Duật)")
	end
	if soXeChiemCho(du) >= du.SoChoGara then
		return loi(player, string.format("Gara đầy (%d/%d chỗ) · bán bớt xe cũ hoặc thêm chỗ gara", soXeChiemCho(du), du.SoChoGara))
	end
	-- trừ tiền + tạo xe trong cùng một bước (không có chỗ chờ giữa 2 việc)
	if not EconomyService.TruTien(player, ts.gia, SoThuNhap.CatLyDo("Mua xe: " .. ts.ten)) then
		return loi(player, "Chưa đủ tiền · cần " .. DonVi.DinhDangTien(ts.gia))
	end
	local ma = DuLieuNguoiChoi.ThemXe(player, ts.ma, ts.gia, "Mua")
	if not ma then
		EconomyService.CongTien(player, ts.gia, "Hoàn tiền mua xe") -- hồ sơ lỗi: trả lại tiền
		return loi(player, "Có lỗi, đã hoàn tiền · thử lại nhé")
	end
	XeService.CatVeGara(player) -- xe đang đỗ ngoài đường tự về gara
	DuLieuNguoiChoi.DatXeDangDung(player, ma)
	DuLieuNguoiChoi.LuuNgay(player)
	capNhatSoXe(player)
	local xe = du.Xe[ma]
	print(string.format("[CuaHangXe] %s mua %s giá %d (mã %s)", player.Name, ts.ma, ts.gia, ma))
	bao(player, "DaMua", { ten = ts.ten, mau = ts.ma, gia = ts.gia, bienSo = if ts.khung == "XeDap" then "" else xe.BienSo })
end

-- ===================== LÁI THỬ =====================
local lanLaiThu: { [Player]: number } = {}
local function laiThu(player: Player, maMau: any)
	if not RemoteGuard.LaMa(maMau) then
		return
	end
	local ts = ThongSoXe.Lay(maMau)
	local d = cuaHang
	if not (ts and d) or not ts.banCap or ts.gia <= 0 then
		return
	end
	if not gan(player, d, KC_CUA_HANG) then
		return loi(player, "Lại gần quầy cửa hàng xe nhé")
	end
	if XeService.DangLai(player) or XeService.DangLaiThu(player) then
		return loi(player, "Xuống xe rồi mới lái thử được")
	end
	if OrderService.CoDon(player) then
		return loi(player, "Đang có đơn · giao xong rồi lái thử nhé")
	end
	if os.clock() - (lanLaiThu[player] or -1e9) < CHO_LAI_THU then
		return
	end
	lanLaiThu[player] = os.clock()
	local y = matDat(d.dung)
	local ve = CFrame.lookAt(Vector3.new(d.dung.X, y + 3, d.dung.Z), Vector3.new(d.dung.X, y + 3, d.dung.Z) + d.ra)
	if not XeService.BatDauLaiThu(player, ts.ma, ve) then
		return loi(player, "Chưa lái thử được · thử lại sau ít giây")
	end
end

-- ===================== GARA: ĐỔI XE, THÊM CHỖ, SẠC =====================
local function doiXe(player: Player, maXe: any)
	if not RemoteGuard.LaMa(maXe) then
		return
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local xe = du and du.Xe[maXe]
	if not (du and xe and ThongSoXe.Lay(xe.Mau)) then
		return
	end
	if maXe == du.XeDangDung then
		return loi(player, "Đây là xe đang dùng rồi")
	end
	-- 5.3 (#35): xe nhiệm vụ chỉ lái được khi đã tự mua xe cùng cấp + có bằng phù hợp; chưa đủ thì nằm gara
	if xe.NguonGoc == "NhiemVu" then
		local duoc, lyDo = NhiemVuChung.DuCapXe(ThongSoXe.Lay(xe.Mau), du)
		if not duoc then
			return loi(player, lyDo or "Chưa lái được xe nhiệm vụ này")
		end
	end
	if not gan(player, gara, KC_GARA) then
		return loi(player, "Về nhà xe nhà trọ (góc Hồng Hà – Trần Quang Khải), đưa vé cho bác trông xe để đổi xe")
	end
	if XeService.DangLai(player) or XeService.DangLaiThu(player) then
		return loi(player, "Xuống xe rồi mới đổi xe được")
	end
	if OrderService.CoDon(player) then
		return loi(player, "Đang có đơn · giao xong rồi đổi xe nhé")
	end
	XeService.CatVeGara(player) -- xe đang dùng (đang đỗ) cất vào gara
	DuLieuNguoiChoi.DatXeDangDung(player, maXe)
	bao(player, "DaDoiXe", { ten = ThongSoXe.Lay(xe.Mau).ten })
	guiGara(player)
end

local function muaCho(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	local moi = du.SoChoGara + 1
	local gia = GIA_CHO_THEM[moi]
	if moi > CHO_TOI_DA or not gia then
		return loi(player, "Gara đã đủ " .. CHO_TOI_DA .. " chỗ")
	end
	if not gan(player, gara, KC_GARA) then
		return loi(player, "Về nhà xe nhà trọ mới thêm chỗ được")
	end
	if not EconomyService.TruTien(player, gia, "MuaChoGara") then
		return loi(player, "Chưa đủ tiền · cần " .. DonVi.DinhDangTien(gia))
	end
	du.SoChoGara = moi
	DuLieuNguoiChoi.LuuNgay(player)
	capNhatSoXe(player)
	bao(player, "DaMuaCho", { soCho = moi, gia = gia })
	guiGara(player)
end

local function sacGara(player: Player, maXe: any)
	if not RemoteGuard.LaMa(maXe) then
		return
	end
	if not gan(player, gara, KC_GARA) then
		return loi(player, "Về nhà xe nhà trọ mới cắm sạc được")
	end
	local ok, lyDo = XeService.BatDauSacGara(player, maXe)
	if not ok then
		return loi(player, lyDo or "Chưa sạc được")
	end
	bao(player, "DaSac", {})
	guiGara(player)
end

-- ===================== KHỞI ĐỘNG =====================
function CuaHangXe.BatDau()
	local Remotes = ReplicatedStorage:WaitForChild("Remotes")
	local r = Remotes:FindFirstChild("CuaHangXe") :: RemoteEvent?
	if not r then
		local moi = Instance.new("RemoteEvent")
		moi.Name = "CuaHangXe"
		moi.Parent = Remotes
		r = moi
	end
	remote = r :: RemoteEvent
	cuaHang = docDiem(DIEM_CUA_HANG)
	gara = docGara()
	task.defer(taoMauTrungBay)
	if cuaHang then
		remote:SetAttribute("ViTriCuaHang", cuaHang.dung)
		remote:SetAttribute("HuongCuaHang", cuaHang.ra)
	else
		warn("[CuaHangXe] Không thấy điểm cửa hàng xe " .. DIEM_CUA_HANG)
	end
	if gara then
		remote:SetAttribute("ViTriGara", gara.dung)
	else
		warn("[CuaHangXe] Không thấy điểm gara " .. DIEM_GARA)
	end
	remote:SetAttribute("CanBangLai", CAN_BANG_LAI)
	remote:SetAttribute("GiaChoThem4", GIA_CHO_THEM[4])
	task.defer(dungCanh)

	RemoteGuard.KetNoi(remote, { ten = "CuaHangXe", soLan = 10, trongGiay = 5 }, function(player: Player, lenh: any, thamSo: any)
		if lenh == "XemGara" then
			guiGara(player)
		elseif lenh == "Mua" then
			RemoteGuard.ChayCoKhoa(player, "CuaHangXe", function()
				muaXe(player, thamSo)
			end)
		elseif lenh == "LaiThu" then
			RemoteGuard.ChayCoKhoa(player, "CuaHangXe", function()
				laiThu(player, thamSo)
			end)
		elseif lenh == "DoiXe" then
			RemoteGuard.ChayCoKhoa(player, "CuaHangXe", function()
				doiXe(player, thamSo)
			end)
		elseif lenh == "MuaCho" then
			RemoteGuard.ChayCoKhoa(player, "CuaHangXe", function()
				muaCho(player)
			end)
		elseif lenh == "SacGara" then
			RemoteGuard.ChayCoKhoa(player, "CuaHangXe", function()
				sacGara(player, thamSo)
			end)
		elseif lenh == "XemBien" then
			guiBien(player)
		elseif lenh == "MuaBien" then
			RemoteGuard.ChayCoKhoa(player, "CuaHangXe", function()
				muaBien(player, thamSo)
			end)
		elseif lenh == "GanBien" then
			RemoteGuard.ChayCoKhoa(player, "CuaHangXe", function()
				ganBien(player, thamSo)
			end)
		end
	end)

	local function khiVao(player: Player)
		task.spawn(function()
			if DuLieuNguoiChoi.ChoSanSang(player, 90) then
				capNhatSoXe(player)
			end
		end)
	end
	Players.PlayerAdded:Connect(khiVao)
	for _, p in Players:GetPlayers() do
		khiVao(p)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		lanLaiThu[player] = nil
	end)

	-- CHỈ TRONG STUDIO: _CuaHangXe:Invoke("DenCuaHang" | "DenGara", userId) — đưa người chơi tới trước cửa hàng / gara;
	-- ("CongEXP", userId, so) — cộng EXP để thử điều kiện cấp shipper
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_CuaHangXe"
		bf.OnInvoke = function(lenh: string, userId: number, a2: any?): any
			local player = Players:GetPlayerByUserId(userId)
			if not player then
				return "không có người chơi"
			end
			local d = if lenh == "DenGara" then gara elseif lenh == "DenCuaHang" then cuaHang else nil
			if d and player.Character then
				local y = matDat(d.dung)
				GiamSat.ChoPhepDichChuyen(player, 5)
				player.Character:PivotTo(CFrame.lookAt(Vector3.new(d.dung.X, y + 3, d.dung.Z), Vector3.new(d.dung.X, y + 3, d.dung.Z) - d.ra))
				return "đã tới " .. lenh
			end
			if lenh == "CongEXP" and typeof(a2) == "number" then
				local cap = DuLieuNguoiChoi.CongEXP(player, a2)
				return "cấp " .. tostring(cap)
			end
			return "lệnh lạ"
		end
		bf.Parent = game:GetService("ServerStorage")
	end
end

return CuaHangXe
