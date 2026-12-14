--!strict
-- ChoXeCu (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 3.11 phần 2 (#120)
-- Chợ xe cũ (dải bãi dọc chợ Đồng Xuân, điểm 29): Chú Tư buôn xe cũ THU MUA xe của người chơi.
--   • Bán ở chợ: đứng ở vạch trước quầy Chú Tư → "🤝 Bán xe cho Chú Tư" → bảng định giá, Mặc cả (mỗi xe 1 lần), Bán.
--   • Thu mua tận nơi: gọi qua 📱 (tab Cài đặt) ở bất kỳ đâu, chỉ được 80% giá chợ, không mặc cả.
--   • 4.7 (#132): Chú Tư BÁN xe cũ — mỗi người thấy 3 xe (đổi danh sách 20 phút / lần), giá 70% xe mới, độ bền 70%,
--     chỉ mẫu đủ cấp shipper. Mua xong thành xe đang dùng (xe cũ đang đỗ ngoài đường tự về gara), như mua ở cửa hàng.
--     Không có vòng lặp kiếm lời: mua 70% + sửa ≈ 15% lên 100% → bán lại tối đa 60%.
-- Công thức (LỘ TRÌNH D2):
--   Giá chợ = Giá mua × 60% × (Độ bền ÷ 100) + Đồ trang trí × 30% (chưa có đồ trang trí → 0)
--   Giá chợ = Giá chợ × (1 + thưởng mặc cả)   — thưởng mặc cả = +1% mỗi 5 cấp shipper, tối đa +10%, cố định theo cấp (không ngẫu nhiên)
--   Giá sàn = Giá mua × 20%   ·   Thu mua tận nơi = Giá chợ × 80%
-- Luật: không bán Chiến Mã Của Bố, xe đang dùng (đổi xe ở nhà xe trước), xe không phải mua bằng tiền game,
--   xe đang cầm giấy tờ / bị giữ, khi đang chạy đơn hoặc đang lái thử. Xe đang sạc ở gara thì rút sạc (hoàn tiền phần chưa sạc) rồi bán.
-- An toàn: client CHỈ gửi mã xe; server tự tính giá, kiểm tra vị trí (cách Chú Tư ≤ 16 studs ≈ 4,5 m), khóa chống bấm 2 lần,
--   XÓA XE rồi CỘNG TIỀN ngay trong cùng một bước (cộng lỗi thì trả xe lại), ghi log.
-- Remote: Remotes/ChoXeCu (RemoteEvent 2 chiều). Client → server: "Xem" (tanNoi: boolean), "MacCa" (maXe), "Ban" ({ ma, tanNoi }),
--   "XemMua", "MuaCu" (id xe cũ). Server → client: "DanhSach", "DaMacCa", "DaBan", "DanhSachMua", "DaMuaCu", "Loi". Attribute trên Remote: ViTriChoXe (Vector3, chỗ đứng trước quầy).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
local SX = require(Shared:WaitForChild("SuaXeChung") :: ModuleScript) :: any -- 4.7: mua xe cũ
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any -- 5.1: câu thoại Chú Tư

local ChoXeCu = {}

-- ===================== CẤU HÌNH =====================
local TI_LE_CHO = 0.6
local TI_LE_TRANG_TRI = 0.3
local TI_LE_SAN = 0.2
local TI_LE_TAN_NOI = 0.8
local MAC_CA_MOI_5_CAP = 0.01
local MAC_CA_TOI_DA = 0.10
local KC_CHO = 16 -- studs (≈ 4,5 m) quanh chỗ đứng trước quầy, có trừ hao độ trễ mạng
local DIEM_CHO = "Diem29"
local NGUON_BAN_DUOC: { [string]: boolean } = { Mua = true, ChoXeCu = true } -- xe Robux / nhiệm vụ / sự kiện: không bán

local CAU_MAC_CA: { string } = CauThoai.CHU_TU.MacCa -- 5.1: sửa câu ở Shared/CauThoai

-- ===================== VỊ TRÍ & CẢNH =====================
local choDung: Vector3? = nil -- chỗ đứng trước quầy Chú Tư

local thamSoDat = RaycastParams.new()
thamSoDat.FilterType = Enum.RaycastFilterType.Exclude
thamSoDat.RespectCanCollide = true

local function matDat(p: Vector3): number
	local kq = workspace:Raycast(Vector3.new(p.X, p.Y + 40, p.Z), Vector3.new(0, -80, 0), thamSoDat)
	return if kq then kq.Position.Y else 4
end

local function khoi(cha: Instance, ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material?, vaCham: boolean?): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = kt
	p.CFrame = cf
	p.Color = mau
	p.Material = vl or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = vaCham == true
	p.CanQuery, p.CanTouch = vaCham == true, false
	p.CastShadow = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = cha
	return p
end

local function nhanNoi(p: BasePart, chu: string, cao: number)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Nhan"
	bb.Size = UDim2.fromOffset(230, 40)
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

-- người khối thô, chân chạm đất tại `goc`, nhìn theo LookVector của goc
local function nguoi(cha: Instance, goc: CFrame, mauAo: Color3)
	local m = Instance.new("Model")
	m.Name = "ChuTu"
	local da = Color3.fromRGB(226, 182, 140)
	local quan = Color3.fromRGB(70, 62, 52)
	khoi(m, "ChanTrai", Vector3.new(0.9, 2.2, 0.9), goc * CFrame.new(-0.5, 1.1, 0), quan)
	khoi(m, "ChanPhai", Vector3.new(0.9, 2.2, 0.9), goc * CFrame.new(0.5, 1.1, 0), quan)
	khoi(m, "Than", Vector3.new(2, 2.2, 1), goc * CFrame.new(0, 3.3, 0), mauAo)
	khoi(m, "TayTrai", Vector3.new(0.8, 2.1, 0.8), goc * CFrame.new(-1.4, 3.3, 0), mauAo)
	khoi(m, "TayPhai", Vector3.new(0.8, 2.1, 0.8), goc * CFrame.new(1.4, 3.3, 0), mauAo)
	khoi(m, "Dau", Vector3.new(1.3, 1.3, 1.3), goc * CFrame.new(0, 5.05, 0), da)
	khoi(m, "Toc", Vector3.new(1.36, 0.35, 1.36), goc * CFrame.new(0, 5.6, 0.04), Color3.fromRGB(120, 120, 118)) -- tóc muối tiêu
	m.Parent = cha
end

-- Quầy Chú Tư + 6 xe cũ bày bán (chỉ để làm cảnh, mọi người cùng thấy) ở giữa dải bãi, sát biển "Chợ xe cũ"
local function dungCanh()
	local khu = workspace:FindFirstChild("Khu1")
	local dcn = khu and khu:FindFirstChild("DiemChucNang")
	local diem = dcn and dcn:FindFirstChild(DIEM_CHO)
	local cot = diem and diem:FindFirstChild("CotBien")
	if not (khu and cot and cot:IsA("BasePart")) then
		warn("[ChoXeCu] Không thấy điểm Chợ xe cũ " .. DIEM_CHO)
		return
	end
	local cu = khu:FindFirstChild("ChoXeCu")
	if cu then
		cu:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "ChoXeCu"
	thamSoDat.FilterDescendantsInstances = { f, diem }
	-- dải bãi chạy theo hướng `doc`; `vao` = từ phố vào phía chợ (dò ở bước dựng: phố ở phía -vao)
	local doc = Vector3.new(0.927, 0, -0.375).Unit
	local vao = Vector3.new(0.375, 0, 0.927).Unit
	local o = Vector3.new(cot.Position.X, 0, cot.Position.Z)
	local function tai(lechVao: number, lechDoc: number, cao: number): Vector3
		local p = o + vao * lechVao + doc * lechDoc
		return Vector3.new(p.X, matDat(p) + cao, p.Z)
	end
	-- quầy + người bán quay ra phố
	local pQuay = tai(11, 0, 1.6)
	local quay = khoi(f, "QuayChuTu", Vector3.new(7, 3.2, 1.6), CFrame.lookAt(pQuay, pQuay - vao), Color3.fromRGB(120, 90, 60), Enum.Material.Wood, true)
	khoi(f, "MatQuay", Vector3.new(7.3, 0.2, 1.9), quay.CFrame * CFrame.new(0, 1.7, 0), Color3.fromRGB(235, 230, 220))
	local pNguoi = tai(13.2, 0, 0)
	nguoi(f, CFrame.lookAt(pNguoi, pNguoi - vao), Color3.fromRGB(150, 60, 50))
	-- ô che nắng sau quầy
	local pCot = tai(14.5, 3.5, 4.5)
	khoi(f, "CotO", Vector3.new(0.3, 9, 0.3), CFrame.new(pCot), Color3.fromRGB(80, 80, 80), Enum.Material.Metal)
	local oChe = khoi(f, "OChe", Vector3.new(0.3, 11, 11), CFrame.new(pCot + Vector3.new(0, 4.6, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(40, 120, 200), Enum.Material.Fabric)
	oChe.Shape = Enum.PartType.Cylinder
	nhanNoi(quay, "🤝 Chú Tư · mua bán xe cũ", 7)
	-- vạch đứng trước quầy (cả quầy lẫn vạch đều nằm trên nền bãi, không chắn vỉa hè)
	local pDung = tai(7, 0, 0)
	local vach = khoi(f, "VachBanXe", Vector3.new(5, 0.04, 4), CFrame.lookAt(pDung + Vector3.new(0, 0.03, 0), pDung + Vector3.new(0, 0.03, 0) - vao), Color3.fromRGB(245, 200, 40))
	vach.Transparency = 0.35
	choDung = pDung
	-- 6 xe cũ bày dọc bãi (khối thô, không va chạm)
	local mau = { "LiDon", "Retro81", "XeDapOngNgoai", "CopVoCuc", "AnItXang", "LachKheMini" }
	local lech = { -10, -18, -26, 10, 18, 26 }
	for i, ma in mau do
		local ts = ThongSoXe.Lay(ma)
		if ts then
			local mo = KhungXe.Dung(ts.ma, ts.khung, ThongSoXe.MauSon(ts), "XE CŨ")
			mo.Name = "XeCu_" .. ma
			for _, p in mo:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored = true
					p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
				end
			end
			local p = tai(6, lech[i], 0)
			mo:PivotTo(CFrame.lookAt(p, p - vao) * CFrame.Angles(0, math.rad(if lech[i] < 0 then 40 else -40), 0))
			mo.Parent = f
		end
	end
	f.Parent = khu
end

local function gan(player: Player): boolean
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local d = choDung
	if not (d and hrp and hrp:IsA("BasePart")) then
		return false
	end
	return (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(d.X, 0, d.Z)).Magnitude <= KC_CHO
end

-- ===================== ĐỊNH GIÁ =====================
local function lamTronXuong100(x: number): number
	return math.floor(x / 100 + 1e-6) * 100
end

local function thuongMacCa(cap: number): number
	return math.min(MAC_CA_TOI_DA, math.floor(cap / 5) * MAC_CA_MOI_5_CAP)
end

type BangGia = { goc: number, doBen: number, trangTri: number, thuong: number, san: number, cho: number, tanNoi: number }
local function dinhGia(du: any, xe: any): BangGia
	local goc = xe.GiaMua * TI_LE_CHO * (xe.DoBen / 100)
	local trangTri = 0 -- đồ trang trí (bản sau) × 30%
	local thuong = if xe.DaMacCa then thuongMacCa(du.CapShipper) else 0
	local san = xe.GiaMua * TI_LE_SAN
	local cho = math.max((goc + trangTri * TI_LE_TRANG_TRI) * (1 + thuong), san)
	return {
		goc = lamTronXuong100(goc),
		doBen = xe.DoBen,
		trangTri = trangTri,
		thuong = thuong,
		san = lamTronXuong100(san),
		cho = lamTronXuong100(cho),
		tanNoi = lamTronXuong100(cho * TI_LE_TAN_NOI),
	}
end

-- lý do không bán được (nil = bán được)
local function lyDoKhongBan(du: any, ma: string, xe: any): string?
	if xe.Mau == ThongSoXe.XE_KHOI_DAU then
		return "Xe bố cho, giữ làm kỷ niệm"
	end
	if not NGUON_BAN_DUOC[xe.NguonGoc] then
		return "Xe đặc biệt, không bán được"
	end
	if ma == du.XeDangDung then
		return "Đang dùng · về nhà xe đổi sang xe khác trước"
	end
	if xe.GiayTo ~= "BinhThuong" then
		return "Giấy tờ đang không có ở nhà"
	end
	return nil
end

-- 5.3: xe nhiệm vụ (Hộp Quà Chăm Chỉ) không chiếm chỗ gara (giống CuaHangXe.soXeChiemCho)
local function soXeChiemCho(du: any): number
	local n = 0
	for _, xe in du.Xe do
		if xe.Mau ~= ThongSoXe.XE_KHOI_DAU and xe.NguonGoc ~= "NhiemVu" then
			n += 1
		end
	end
	return n
end

-- ===================== REMOTE =====================
local remote: RemoteEvent
local function bao(player: Player, loai: string, duLieu: any?)
	if player.Parent == Players then
		remote:FireClient(player, loai, duLieu or {})
	end
end
local function loi(player: Player, chu: string)
	bao(player, "Loi", { chu = chu })
end

local function guiDanhSach(player: Player, tanNoi: boolean)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	local ds = {}
	for ma, xe in du.Xe do
		local ts = ThongSoXe.Lay(xe.Mau)
		if ts then
			local g = dinhGia(du, xe)
			table.insert(ds, {
				ma = ma,
				mau = xe.Mau,
				ten = ts.ten,
				bienSo = if ts.khung == "XeDap" then "" else xe.BienSo,
				giaMua = xe.GiaMua,
				doBen = math.floor(xe.DoBen + 0.5),
				km = math.floor(xe.Km * 10 + 0.5) / 10,
				daMacCa = xe.DaMacCa == true,
				thuong = g.thuong,
				thuongNeuMacCa = thuongMacCa(du.CapShipper),
				goc = g.goc,
				san = g.san,
				gia = if tanNoi then g.tanNoi else g.cho,
				giaCho = g.cho,
				khongBan = lyDoKhongBan(du, ma, xe),
				ngayCo = xe.NgayCo,
			})
		end
	end
	table.sort(ds, function(a, b)
		if (a.khongBan == nil) ~= (b.khongBan == nil) then
			return a.khongBan == nil
		end
		return (a.ngayCo or 0) > (b.ngayCo or 0)
	end)
	bao(player, "DanhSach", { ds = ds, tanNoi = tanNoi, oCho = gan(player), cap = du.CapShipper })
end

local function macCa(player: Player, ma: any)
	if not RemoteGuard.LaMa(ma) then
		return
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local xe = du and du.Xe[ma]
	if not (du and xe) then
		return
	end
	if not gan(player) then
		return loi(player, "Ra chợ gặp Chú Tư mới mặc cả được")
	end
	local ly = lyDoKhongBan(du, ma, xe)
	if ly then
		return loi(player, ly)
	end
	if xe.DaMacCa then
		return loi(player, "Xe này mặc cả rồi, chú trả giá cao nhất rồi đấy")
	end
	local them = thuongMacCa(du.CapShipper)
	if them <= 0 then
		-- chưa tới cấp 5: không đánh dấu, lên cấp rồi quay lại mặc cả tiếp
		bao(player, "DaMacCa", { ma = ma, them = 0, cau = "Cháu mới vào nghề, chú trả thế là đúng giá rồi! (lên cấp shipper 5 mới mặc cả được)" })
		return guiDanhSach(player, false)
	end
	xe.DaMacCa = true
	bao(player, "DaMacCa", { ma = ma, them = them, cau = CAU_MAC_CA[math.random(1, #CAU_MAC_CA)] })
	guiDanhSach(player, false)
end

local function banXe(player: Player, thamSo: any)
	if typeof(thamSo) ~= "table" then
		return
	end
	local ma, tanNoi = thamSo.ma, thamSo.tanNoi == true
	if not RemoteGuard.LaMa(ma) then
		return
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local xe = du and du.Xe[ma]
	local ts = xe and ThongSoXe.Lay(xe.Mau)
	if not (du and xe and ts) then
		return loi(player, "Không thấy xe này trong gara")
	end
	if not tanNoi and not gan(player) then
		return loi(player, "Lại gần quầy Chú Tư nhé")
	end
	local ly = lyDoKhongBan(du, ma, xe)
	if ly then
		return loi(player, ly)
	end
	if OrderService.CoDon(player) then
		return loi(player, "Đang có đơn · giao xong rồi bán xe nhé")
	end
	if XeService.DangLaiThu(player) then
		return loi(player, "Đang lái thử · xong rồi bán xe nhé")
	end
	-- xe đang sạc chậm ở gara: rút sạc, hoàn tiền phần chưa sạc
	if xe.SacGara then
		XeService.ChotSacGara(player, ma, true)
	end
	local g = dinhGia(du, xe)
	local gia = if tanNoi then g.tanNoi else g.cho
	-- XÓA XE rồi CỘNG TIỀN trong cùng một bước (không có chỗ chờ giữa 2 việc)
	du.Xe[ma] = nil
	if not EconomyService.CongTien(player, gia, SoThuNhap.CatLyDo("Bán xe: " .. ts.ten .. (if tanNoi then " (thu mua tận nơi)" else ""))) then
		du.Xe[ma] = xe -- cộng tiền lỗi: trả xe lại
		return loi(player, "Có lỗi, xe vẫn còn trong gara · thử lại nhé")
	end
	player:SetAttribute("SoXeGara", soXeChiemCho(du))
	DuLieuNguoiChoi.LuuNgay(player)
	print(string.format("[ChoXeCu] %s bán %s (mã %s) giá %d%s", player.Name, xe.Mau, ma, gia, if tanNoi then " · tận nơi" else ""))
	-- #122: xe đang đeo biển mua thì biển đó vẫn ở kho của người chơi (Chú Tư chỉ nhận xe kèm biển gốc)
	bao(player, "DaBan", { ten = ts.ten, gia = gia, tanNoi = tanNoi, bienSo = if ts.khung == "XeDap" then "" else (xe.BienGoc or xe.BienSo),
		veKho = xe.BienGoc and xe.BienSo or nil })
	guiDanhSach(player, tanNoi)
end

-- ===================== MUA XE CŨ (4.7, #132) =====================
type XeCu = { id: string, mau: string, gia: number }
local hangCu: { [Player]: { ds: { XeCu }, het: number } } = {}
local demCu = 0
local function napHangCu(player: Player, du: any): { ds: { XeCu }, het: number }
	local h = hangCu[player]
	if h and os.clock() < h.het then
		return h
	end
	local ung = {}
	for _, ts in ThongSoXe.DS do
		if ts.banCap and ts.gia > 0 and ts.ma ~= ThongSoXe.XE_KHOI_DAU and (ts.capShipper or 1) <= du.CapShipper then
			table.insert(ung, ts)
		end
	end
	local ds: { XeCu } = {}
	for _ = 1, math.min(SX.SO_XE_CU, #ung) do
		local ts = table.remove(ung, math.random(1, #ung))
		demCu += 1
		table.insert(ds, { id = "C" .. demCu, mau = ts.ma, gia = lamTronXuong100(ts.gia * SX.TI_LE_GIA_CU) })
	end
	table.sort(ds, function(a, b)
		return a.gia < b.gia
	end)
	local moi = { ds = ds, het = os.clock() + SX.DOI_XE_CU }
	hangCu[player] = moi
	return moi
end

local function guiHangCu(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	local h = napHangCu(player, du)
	local ds = {}
	for _, x in h.ds do
		local ts = ThongSoXe.Lay(x.mau)
		if ts then
			table.insert(ds, { id = x.id, mau = x.mau, ten = ts.ten, gia = x.gia, giaMoi = ts.gia, ben = SX.BEN_XE_CU, khung = ts.khung, gioiThieu = ts.gioiThieu,
				bang = ts.bang }) -- 4.9 (#136): client ghi "cần bằng A1" nếu chưa có
		end
	end
	bao(player, "DanhSachMua", { ds = ds, con = math.max(0, math.floor(h.het - os.clock())), oCho = gan(player),
		cho = soXeChiemCho(du), toiDa = du.SoChoGara })
end

local function muaCu(player: Player, id: any)
	if not RemoteGuard.LaMa(id) then
		return
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local h = hangCu[player]
	if not (du and h) then
		return
	end
	local idx: number? = nil
	for k, x in h.ds do
		if x.id == id then
			idx = k
		end
	end
	if not idx then
		return loi(player, "Xe này Chú Tư bán mất rồi")
	end
	local x = h.ds[idx]
	local ts = ThongSoXe.Lay(x.mau)
	if not ts then
		return
	end
	if not gan(player) then
		return loi(player, "Lại gần quầy Chú Tư nhé")
	end
	if XeService.DangLai(player) or XeService.DangLaiThu(player) then
		return loi(player, "Xuống xe rồi mới mua được")
	end
	-- Sửa 11/12 (soát lại): đồng bộ với bán xe / đổi xe — đang có đơn thì chưa mua (mua xong tự chuyển sang xe vừa mua = đổi xe)
	if OrderService.CoDon(player) then
		return loi(player, "Đang có đơn · giao xong rồi mua xe nhé")
	end
	if du.CapShipper < (ts.capShipper or 1) then
		return loi(player, string.format("Cần cấp shipper %d", ts.capShipper or 1))
	end
	-- 4.9 (#136): xe cần bằng thì phải có bằng (giống cửa hàng xe)
	if ts.bang ~= "" and not (du.BangLai :: any)[ts.bang] then
		return loi(player, "Cần bằng lái " .. ts.bang .. " · thi ở trung tâm sát hạch (bãi xe Trần Nhật Duật)")
	end
	if soXeChiemCho(du) >= du.SoChoGara then
		return loi(player, string.format("Gara đầy (%d/%d chỗ) · bán bớt xe hoặc thêm chỗ gara", soXeChiemCho(du), du.SoChoGara))
	end
	-- trừ tiền + tạo xe trong cùng một bước
	if not EconomyService.TruTien(player, x.gia, SoThuNhap.CatLyDo("Mua xe cũ: " .. ts.ten)) then
		return loi(player, "Chưa đủ tiền · cần " .. DonVi.DinhDangTien(x.gia))
	end
	local ma = DuLieuNguoiChoi.ThemXe(player, ts.ma, x.gia, "ChoXeCu")
	if not ma then
		EconomyService.CongTien(player, x.gia, "Hoàn tiền mua xe cũ")
		return loi(player, "Có lỗi, đã hoàn tiền · thử lại nhé")
	end
	local xe = du.Xe[ma]
	xe.DoBen = SX.BEN_XE_CU
	xe.Km = math.random(800, 3000) / 10 -- xe cũ đã chạy 80–300 km
	table.remove(h.ds, idx)
	XeService.CatVeGara(player) -- xe đang đỗ ngoài đường tự về gara
	DuLieuNguoiChoi.DatXeDangDung(player, ma)
	DuLieuNguoiChoi.LuuNgay(player)
	player:SetAttribute("SoXeGara", soXeChiemCho(du))
	print(string.format("[ChoXeCu] %s mua xe cũ %s giá %d (mã %s)", player.Name, ts.ma, x.gia, ma))
	bao(player, "DaMuaCu", { ten = ts.ten, gia = x.gia, bienSo = if ts.khung == "XeDap" then "" else xe.BienSo })
	guiHangCu(player)
end

-- ===================== KHỞI ĐỘNG =====================
function ChoXeCu.BatDau()
	local Remotes = ReplicatedStorage:WaitForChild("Remotes")
	local r = Remotes:FindFirstChild("ChoXeCu") :: RemoteEvent?
	if not r then
		local moi = Instance.new("RemoteEvent")
		moi.Name = "ChoXeCu"
		moi.Parent = Remotes
		r = moi
	end
	remote = r :: RemoteEvent
	dungCanh()
	if choDung then
		remote:SetAttribute("ViTriChoXe", choDung)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		hangCu[player] = nil
	end)
	RemoteGuard.KetNoi(remote, { ten = "ChoXeCu", soLan = 10, trongGiay = 5 }, function(player: Player, lenh: any, thamSo: any)
		if lenh == "Xem" then
			guiDanhSach(player, thamSo == true)
		elseif lenh == "MacCa" then
			RemoteGuard.ChayCoKhoa(player, "ChoXeCu", function()
				macCa(player, thamSo)
			end)
		elseif lenh == "Ban" then
			RemoteGuard.ChayCoKhoa(player, "ChoXeCu", function()
				banXe(player, thamSo)
			end)
		elseif lenh == "XemMua" then
			guiHangCu(player)
		elseif lenh == "MuaCu" then
			RemoteGuard.ChayCoKhoa(player, "ChoXeCu", function()
				muaCu(player, thamSo)
			end)
		end
	end)
end

return ChoXeCu
