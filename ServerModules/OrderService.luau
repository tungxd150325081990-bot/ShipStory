--!strict
-- OrderService (ModuleScript, ServerStorage/ServerModules) — bước 3.6 (#93)
-- SERVER tạo đơn, phát đơn, kiểm tra lấy / giao hàng và TRẢ TIỀN THẬT. Client chỉ gửi ý định + mã đơn.
--   • Phát đơn (#91): chỉ cho người đang ngồi trên xe, đang NHẬN đơn (chấm xanh), không có đơn nào, không hết xăng,
--     không trong 60 giây sau khi hủy; đủ điều kiện liên tục 6–12 giây thì nổ 1 đơn (15 giây để nhận).
--   • Món hàng: 40 món Bản 1.0 (Shared/MonHang), hợp cấp xe, đang trong giờ bán (Shared/DongHoTheGioi), có quán gần.
--   • Quãng đường theo đường đi thật (Shared/TimDuong). Tiền công theo LỘ TRÌNH D5, hệ số chốt lúc nổ đơn.
--   • Thời gian cho phép (#78): Σ đoạn ÷ min(tốc độ xe, giới hạn phố) × 1,4 + 30 giây.
--   • Chuỗi nhận đơn (#92): nhận liên tiếp 5 đơn → đơn thứ 5 +10%; bỏ qua mất chuỗi; hủy đơn đã nhận mất chuỗi + 60 giây.
--   • Vạch an toàn 💥💧🐔: server đọc vận tốc xe, phanh gấp / đâm / nảy mạnh thì mất vạch.
-- Mọi con số ở ServerModules/CauHinhDon.
-- 5.5: món hàng là mô hình dựng bằng Part (Shared/HinhHang + MoHinhHang); đang lái thì món hiện trên xe (capNhatHangXe).
--
-- Remote (server tự tạo trong ReplicatedStorage/Remotes):
--   DonYeuCau (client → server): ("Nghi", bool) · ("Nhan", id) · ("BoQua", id) · ("Huy", id) · ("LayHang", id)
--                                ("GiaoHang", id) · ("GoiThu") chỉ Studio
--   DonThongBao (server → client, chỉ hiển thị): ("No", don) · ("HetGio", id) · ("Rut", id) · ("DaNhan", id, chuoi)
--                                ("DaHuy", id) · ("DaLay", id, vach) · ("Vach", id, vach) · ("DaGiao", id, bienNhan) · ("Loi", id, chu)
--                                ("Cho", {don…}) · ("DaNhanCho", don)
--   Chợ đơn (#97), client gửi thêm: ("ChoXem") · ("ChoMoi") · ("NhanCho", id)
--   Ngõ cụt (4.4, #127): client gửi ("NgoCut", ma) khi tới cuối ngõ cụt; server trả ("NgoMoi", ma, {ten, so, tong}),
--                        ("BuNgo", id, {giay, tgChoPhep, ten}), ("HuyHieu", ma, ten)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ServerModules = ServerStorage:WaitForChild("ServerModules")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local MonHang = require(Shared:WaitForChild("MonHang") :: ModuleScript) :: any
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any
local TimDuong = require(Shared:WaitForChild("TimDuong") :: ModuleScript) :: any
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local DiemKhu1 = require(Shared:WaitForChild("DiemKhu1") :: ModuleScript) :: any
-- Sửa 11/12 (soát lại): NhaKhu1 chuyển sang ServerStorage/ServerModules (dữ liệu nhà chỉ server cần)
local Nha = require(ServerModules:WaitForChild("NhaKhu1") :: ModuleScript) :: any
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local C = require(ServerModules:WaitForChild("CauHinhDon") :: ModuleScript) :: any
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard") :: ModuleScript) :: any
local EconomyService = require(ServerModules:WaitForChild("EconomyService") :: ModuleScript) :: any
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi") :: ModuleScript) :: any
local XeService = require(ServerModules:WaitForChild("XeService") :: ModuleScript) :: any
local SoThuNhap = require(ServerModules:WaitForChild("SoThuNhap") :: ModuleScript) :: any -- 3.9: sổ thu nhập
local HinhHang = require(Shared:WaitForChild("HinhHang") :: ModuleScript) :: any -- #105 + 5.5: mô hình món hàng (trên tay, trên xe)
local KinhNghiem = require(Shared:WaitForChild("KinhNghiem") :: ModuleScript) :: any -- 3.11 (#113): EXP / cấp shipper
local GiamSat = require(ServerModules:WaitForChild("GiamSat") :: ModuleScript) :: any -- 3.13 (#123): chống hack
local TacDuong = require(Shared:WaitForChild("TacDuong") :: ModuleScript) :: any -- 4.2 (#125): tắc đường
local NgoCut = require(Shared:WaitForChild("NgoCut") :: ModuleScript) :: any -- 4.4 (#127): ngõ cụt

local OrderService = {}

-- ===================== REMOTE =====================
local function layRemote(ten: string): RemoteEvent
	local r = Remotes:FindFirstChild(ten) :: RemoteEvent?
	if not r then
		local moi = Instance.new("RemoteEvent")
		moi.Name = ten
		moi.Parent = Remotes
		r = moi
	end
	return r :: RemoteEvent
end
local remoteYeuCau = layRemote("DonYeuCau")
local remoteThongBao = layRemote("DonThongBao")

-- ===================== DỮ LIỆU BẢN ĐỒ (tính sẵn 1 lần) =====================
-- mat: điểm mặt tiền / điểm quán · ra: điểm trên đường trước cửa
-- cua: chỗ người chơi đứng gọi cửa (vòng sáng, 3.8) · trong: chỗ chủ quán / khách đứng ra nhận
-- 3.8 phần 2 (#100): phòng trên tầng nhà tập thể có thêm tang / phong / y (mặt sàn hành lang) / chan (chân cầu thang)
type ViTri = { mat: Vector2, ra: Vector2, cua: Vector2, trong: Vector2, diaChi: string, ten: string,
	tang: number?, phong: string?, y: number?, chan: Vector2? }

local function tenGon(s: string): string
	return s:match("^(.-)%s*%(") or s
end
-- Điểm quán trong DiemKhu1 nằm đúng trên MẶT TƯỜNG nhà. Tính 1 lần lúc mở server (bản đồ dựng sẵn trong Workspace):
--   chủ quán đứng ngoài tường ~0,4 m (né quầy / ô / biển của hàng vỉa hè), vòng sáng ngoài tường ~1,2 m.
local khuNha = workspace:FindFirstChild("Khu1") and workspace.Khu1:FindFirstChild("Nha")
local thamSoTuong = RaycastParams.new()
thamSoTuong.FilterType = Enum.RaycastFilterType.Include
thamSoTuong.FilterDescendantsInstances = if khuNha then { khuNha } else {}
local thamSoTrong = OverlapParams.new()
thamSoTrong.RespectCanCollide = true
local function choTrong(p: Vector2, y: number): boolean
	return #workspace:GetPartBoundsInBox(CFrame.new(p.X, y + 3, p.Y), Vector3.new(1.8, 4, 0.8), thamSoTrong) == 0
end
-- 5.6 Phần 4 (#146 D3): quán vào được có quầy bên trong (MauNha/MauNoiThat dựng khối ẩn "ChoLayHang" trước quầy, nhìn vào quầy)
-- → vòng sáng lấy hàng đặt trước quầy, chủ quán đứng sau quầy (cách SauQuay studs). Tìm 1 lần lúc mở server.
local choLayTheoMa: { [number]: BasePart } = {}
do
	local can: { [number]: boolean } = {}
	for _, d in DiemKhu1.diem do
		if d[4] == "vao" and typeof(d[5]) == "number" then
			can[d[5]] = true
		end
	end
	if khuNha then
		for _, o in khuNha:GetChildren() do -- Khu1/Nha/(O_x_z | CumN)/Nha_<MaNha>
			for _, m in o:GetChildren() do
				local ma = m:GetAttribute("MaNha")
				if typeof(ma) == "number" and can[ma] then
					local p = m:FindFirstChild("ChoLayHang", true)
					if p and p:IsA("BasePart") then
						choLayTheoMa[ma] = p
					end
				end
			end
		end
	end
end
local function diem(i: number): ViTri
	local d = DiemKhu1.diem[i]
	local mat = Vector2.new(d[6], d[7])
	local huong = Vector2.new(d[8], d[9]) -- hướng từ quán ra đường
	if huong.Magnitude < 0.01 then
		return { mat = mat, ra = mat, cua = mat, trong = mat, diaChi = d[12] or "", ten = tenGon(d[3]) }
	end
	huong = huong.Unit
	local q = if typeof(d[5]) == "number" then choLayTheoMa[d[5]] else nil
	if q then
		local cua = Vector2.new(q.Position.X, q.Position.Z)
		local nhin = Vector2.new(q.CFrame.LookVector.X, q.CFrame.LookVector.Z)
		nhin = if nhin.Magnitude > 0.01 then nhin.Unit else -huong
		local sauQuay = (q:GetAttribute("SauQuay") :: number?) or 3.2
		return { mat = mat, ra = mat + huong * 8, cua = cua, trong = cua + nhin * sauQuay, diaChi = d[12] or "", ten = tenGon(d[3]) }
	end
	local mat0 = mat -- mặt tường (dò lại cho chắc; không có tường thì giữ điểm gốc)
	local kq = workspace:Raycast(Vector3.new(mat.X + huong.X * 12, 7, mat.Y + huong.Y * 12), Vector3.new(-huong.X, 0, -huong.Y) * 24, thamSoTuong)
	if kq then
		mat0 = mat + huong * (12 - kq.Distance)
	end
	local ngang = Vector2.new(-huong.Y, huong.X)
	local trong = mat0 + huong * 1.3
	for _, thu in { mat0 + huong * 1.3, mat0 + huong * 1.3 + ngang * 2.6, mat0 + huong * 1.3 - ngang * 2.6, mat0 + huong * 2.6 } do
		if choTrong(thu, 4) then
			trong = thu
			break
		end
	end
	return { mat = mat, ra = mat + huong * 8, cua = mat0 + huong * 4.3, trong = trong, diaChi = d[12] or "", ten = tenGon(d[3]) }
end
local DIEM: { [number]: ViTri } = {}
for i in DiemKhu1.diem do
	DIEM[i] = diem(i)
end
local TRUONG = { 65, 66, 67, 68, 69, 70, 71, 72 }
local BENH_VIEN = { 73, 74 }

-- nhà khách: nhà có số nhà, mặt tiền ra phố, nhà thấp (giống bản đơn thử). Điểm đứng trước cửa cách tường 6 studs.
-- File sửa tay nhà (#55): nhà bị bỏ thì không giao tới, nhà bị dời thì cửa dời theo, số nhà đổi thì ghi số mới (#101)
local Sua: any = { bo = {}, doi = {}, soNha = {} }
local nguonSua = ServerModules:FindFirstChild("SuaNhaKhu1")
if nguonSua and nguonSua:IsA("ModuleScript") then
	local ok, kq = pcall(require, nguonSua)
	if ok then
		Sua = kq
	end
end
local nhaBiBo: { [number]: boolean } = {}
for _, ma in Sua.bo or {} do
	nhaBiBo[ma] = true
end
local NHA: { ViTri } = {}
for _, h in Nha.nha do
	local ma = h[11] or 0
	if h[8] ~= "" and h[9] ~= 0 and h[10] ~= 0 and h[7] <= 2 and not nhaBiBo[ma] then
		local x, z, g = h[1], h[2], h[5]
		local doi = Sua.doi and Sua.doi[ma]
		if doi then
			x += doi[1] or 0
			z += doi[2] or 0
			g += math.rad(doi[3] or 0)
		end
		local soNha = (Sua.soNha and Sua.soNha[ma]) or h[8]
		local s, c = math.sin(g), math.cos(g)
		local u: Vector2, dd: number
		if h[10] == 3 then
			u, dd = Vector2.new(s, c), h[4] / 2
		elseif h[10] == 4 then
			u, dd = Vector2.new(-s, -c), h[4] / 2
		elseif h[10] == 1 then
			u, dd = Vector2.new(c, -s), h[3] / 2
		else
			u, dd = Vector2.new(-c, s), h[3] / 2
		end
		local mat = Vector2.new(x, z) + u * dd
		-- đứng gọi cửa cách tường ~1,1 m; khách ra đứng sát cửa
		table.insert(NHA, { mat = mat, ra = mat + u * 6, cua = mat + u * 4, trong = mat + u * 1.2,
			diaChi = string.format("Số %s %s", soNha, BanDo.ten[h[9]] or ""), ten = "" })
	end
end

-- phòng trên tầng nhà tập thể (#100): đọc cửa phòng "CuaPhong" đã dựng trong map (DungKhu1.DatCuaPhong)
--   mat = chân cầu thang (chỉ đường + bản đồ) · ra = điểm trên phố trước lối lên cầu thang
--   cua = giữa hành lang trước cửa phòng (vòng sáng) · trong = khách đứng ngay cửa · y = mặt sàn hành lang
local PHONG: { ViTri } = {}
if khuNha then
	for _, cua in khuNha:GetDescendants() do
		local nhom = cua.Parent
		local chan = nhom and nhom:FindFirstChild("ChanCauThang") :: BasePart?
		local tang, phong = cua:GetAttribute("Tang"), cua:GetAttribute("Phong")
		if cua.Name == "CuaPhong" and cua:IsA("BasePart") and chan and typeof(tang) == "number" and typeof(phong) == "string" then
			local z = cua.CFrame.LookVector -- hướng từ cửa ra hành lang (mặt Front của cửa)
			local ra = Vector2.new(z.X, z.Z).Unit
			local p = Vector2.new(cua.Position.X, cua.Position.Z)
			local c = Vector2.new(chan.Position.X, chan.Position.Z)
			local soNha, pho = nhom:GetAttribute("SoNha"), nhom:GetAttribute("Pho")
			local diaChi = string.format("P.%s (tầng %d), tập thể số %s %s", phong, tang, tostring(soNha or ""), tostring(pho or ""))
			table.insert(PHONG, { mat = c, ra = c + ra * 8.5, cua = p + ra * 2.4, trong = p + ra * 1.0, diaChi = diaChi, ten = "",
				tang = tang, phong = phong, y = cua.Position.Y - cua.Size.Y / 2, chan = c })
		end
	end
end

-- ===================== TIỆN ÍCH =====================
local function lamTron100(x: number): number
	return math.floor(x / 100 + 0.5) * 100
end
local function hrp(player: Player): BasePart?
	local nv = player.Character
	return if nv then nv:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end
local function viTri2(player: Player): Vector2?
	local h = hrp(player)
	return if h then Vector2.new(h.Position.X, h.Position.Z) else nil
end
local function mauXe(player: Player): any
	local ma = player:GetAttribute("XeMau")
	return ThongSoXe.Lay(if typeof(ma) == "string" then ma else ThongSoXe.XE_KHOI_DAU) or ThongSoXe.Lay(ThongSoXe.XE_KHOI_DAU)
end
-- Sửa 11/12 (soát lại): công cụ thử chỉ bật trong Studio, bỏ nhánh chủ game ngoài server live
local function laDev(_player: Player): boolean
	return RunService:IsStudio()
end
local function chonTheoTiLe(bang: { [any]: number }): any
	local tong = 0
	for _, w in bang do
		tong += w
	end
	local r = math.random() * tong
	for k, w in bang do
		r -= w
		if r <= 0 then
			return k
		end
	end
	return next(bang)
end
local function soVN(x: number): string
	return (string.format("%.2f", x):gsub("0+$", ""):gsub("%.$", ""):gsub("%.", ","))
end

-- thời gian chạy hợp lệ của 1 tuyến (#78): mỗi chặng ÷ min(tốc độ xe, giới hạn của phố chặng đó)
-- hướng của đoạn `doan` tại quãng s (chiều a → b)
local function huongDoan(doan: number, s: number): Vector2
	local ds, tl = TimDuong.DiemDoan[doan], TimDuong.TichLuyDoan[doan]
	for k = 1, #ds - 1 do
		if s <= tl[k + 1] or k == #ds - 1 then
			local v = ds[k + 1] - ds[k]
			return if v.Magnitude > 0.01 then v.Unit else Vector2.new(1, 0)
		end
	end
	return Vector2.new(1, 0)
end

-- thời gian chạy hợp lệ theo tuyến: tốc độ = min(tốc độ xe, giới hạn phố, giới hạn tắc × hệ số lách) (#78, 4.2 #125)
-- trả về (giây có tính tắc, giây nếu đường thông thoáng)
local function thoiGianHopLe(diemTuyen: { any }, vXe: number, lach: number?): (number, number)
	local t, tThong = 0, 0
	for k = 1, #diemTuyen - 1 do
		local a, b = diemTuyen[k].p, diemTuyen[k + 1].p
		local L = (b - a).Magnitude
		if L > 0.01 then
			local doan, s = TimDuong.ChieuLenDuong((a + b) / 2)
			local gioiHan = (BanDo.doan[doan] and BanDo.doan[doan][6]) or 30
			local v = math.max(math.min(vXe, DonVi.KmhSangStudsGiay(gioiHan)), 3)
			tThong += L / v
			local xuoi = (b - a):Dot(huongDoan(doan, s)) >= 0
			local tran = TacDuong.TranKmh(TacDuong.Muc(doan, s, xuoi), lach or 1)
			if tran then
				v = math.max(math.min(v, DonVi.KmhSangStudsGiay(tran)), 1.5)
			end
			t += L / v
		end
	end
	return t, tThong
end

-- ===================== TRẠNG THÁI TỪNG NGƯỜI =====================
type Don = { [string]: any }
type TrangThai = {
	nghi: boolean, choDu: number, canCho: number, chuoi: number, khoaDen: number,
	moi: Don?, dangChay: Don?, pPrev: Vector3?, tPrev: number?, vMau: { { v: Vector3, dt: number } }?, vachNghiDen: number, dangTao: boolean, -- Sửa 13/12 (🔴B): vận tốc tự tính từ vị trí
	cho: { Don }, choTao: boolean, choMoiDen: number, choXemDen: number, -- Chợ đơn (#97)
	-- 3.10 bom hàng (#103): luật công bằng + hàng đang mang trả về quán
	bomTruoc: boolean, codKeTuBom: number, traHang: { d: Don, hetHan: number, thuong: number, tgChoPhep: number? }?, -- tgChoPhep: Sửa 13/12 (🟠3 mới)
	donTuNgo: number, -- 4.4 (#127): số đơn đã giao kể từ lần bị dẫn nhầm vào ngõ cụt gần nhất
}
local ds: { [Player]: TrangThai } = {}
local soDon = 0
SoThuNhap.GanLayChuoi(function(player: Player): number
	local s = ds[player]
	return if s then s.chuoi else 0
end)

local function tt(player: Player): TrangThai
	local s = ds[player]
	if not s then
		s = { nghi = false, choDu = 0, canCho = C.CHO_NO_TU + math.random() * (C.CHO_NO_DEN - C.CHO_NO_TU), chuoi = 0,
			khoaDen = 0, moi = nil, dangChay = nil, pPrev = nil, tPrev = nil, vMau = nil, vachNghiDen = 0, dangTao = false,
			cho = {}, choTao = false, choMoiDen = 0, choXemDen = 0, bomTruoc = false, codKeTuBom = 99, traHang = nil,
			donTuNgo = C.NGO_CUT_CACH_DON }
		ds[player] = s
	end
	return s :: TrangThai
end

-- ===================== TẠO ĐƠN =====================
local function chonQuan(lay: { number }, p: Vector2): number?
	local gan, totI, totKc = {}, nil, math.huge
	for _, i in lay do
		local kc = (DIEM[i].mat - p).Magnitude
		if kc >= C.QUAN_GAN_TU and kc <= C.QUAN_GAN_DEN then
			table.insert(gan, i)
		end
		if kc >= C.QUAN_GAN_NHAT and kc < totKc then
			totI, totKc = i, kc
		end
	end
	if #gan > 0 then
		return gan[math.random(1, #gan)]
	end
	return totI
end
local function kcQuanGanNhat(m: any, p: Vector2): number
	if typeof(m.lay) == "string" then
		return 400 -- "nhà khách gửi": luôn tìm được nhà gần
	end
	local tot = math.huge
	for _, i in m.lay do
		local kc = (DIEM[i].mat - p).Magnitude
		if kc >= C.QUAN_GAN_NHAT then
			tot = math.min(tot, kc)
		end
	end
	return tot
end
local function nhaNgauNhien(goc: Vector2, tu: number, den: number, soLanThu: number, ds: { ViTri }?): ViTri?
	local dsChon = ds or NHA
	if #dsChon == 0 then
		return nil
	end
	for _ = 1, soLanThu do
		local h = dsChon[math.random(1, #dsChon)]
		local kc = (h.mat - goc).Magnitude
		if kc >= tu and kc <= den then
			return h
		end
	end
	return nil
end

local epLenTang = false -- chỉ Studio (_KiemTraDon "EpLenTang"): đơn kế tiếp giao lên tầng
local epNgoCut: string? = nil -- chỉ Studio (_KiemTraDon "EpNgoCut"): đơn kế tiếp lấy hàng tại chỗ, giao bên kia ngõ cụt

-- ===================== 4.4 NGÕ CỤT (#41, #52, #127) =====================
-- mã các ngõ cụt người chơi đã biết (đánh dấu vĩnh viễn trong hồ sơ: SoTay.NgoCut)
local function ngoDaBiet(player: Player): { [string]: boolean }
	local hs = DuLieuNguoiChoi.LayHoSo(player)
	return if hs and hs.SoTay and hs.SoTay.NgoCut then hs.SoTay.NgoCut else {}
end
local function capNhatAttrNgo(player: Player)
	local ds2 = {}
	for ma in ngoDaBiet(player) do
		table.insert(ds2, ma)
	end
	table.sort(ds2)
	player:SetAttribute("NgoCutDaBiet", table.concat(ds2, ","))
end
-- khoảng cách từ điểm p tới đoạn thẳng a–b
local function kcDoanThang(p: Vector2, a: Vector2, b: Vector2): number
	local ab = b - a
	local L2 = ab:Dot(ab)
	local t = if L2 > 0 then math.clamp((p - a):Dot(ab) / L2, 0, 1) else 0
	return (p - (a + ab * t)).Magnitude
end
-- có dẫn nhầm đơn này vào ngõ cụt không? Chỉ khi: không phải người mới, không phải hàng sống, ≥ 10 đơn từ lần trước,
-- còn ngõ chưa biết ở gần tuyến, và tuyến qua "lối tắt giả" nhanh hơn tuyến thật (app tin là đường tắt).
local function xetNgoCut(player: Player, s: TrangThai, tu: Vector2, den: Vector2, giayThat: number, laSong: boolean): string?
	local daGiao = player:GetAttribute("SoDonDaGiao")
	if laSong or (typeof(daGiao) == "number" and daGiao or 0) < C.NGO_CUT_TU_DON or s.donTuNgo < C.NGO_CUT_CACH_DON then
		return nil
	end
	local biet = ngoDaBiet(player)
	local ungVien = {}
	for _, n in NgoCut.DS do
		if n.nutGia and not biet[n.ma] and kcDoanThang(n.cuoi, tu, den) < 450 then
			table.insert(ungVien, n.ma)
		end
	end
	if #ungVien == 0 then
		return nil
	end
	local kq = TimDuong.Tim(tu, den, nil, NgoCut.CanhGia(ungVien))
	if kq and kq.loiGia and kq.giay < giayThat - C.NGO_CUT_LOI_TOI_THIEU then
		return kq.loiGia
	end
	return nil
end
-- choCho = true: đơn cho Chợ đơn (#97) — sống ~3 phút, không tính thưởng chuỗi
local function taoDon(player: Player, choCho: boolean?): Don?
	local h = hrp(player)
	if not h then
		return nil
	end
	local p = Vector2.new(h.Position.X, h.Position.Z)
	local lv = h.CFrame.LookVector
	local huongXe = Vector2.new(lv.X, lv.Z)
	local xe = mauXe(player)
	local cap = math.clamp(xe.cap or 1, 1, 3)
	local gio = DongHo.Gio()
	local thang = DongHo.ThangVN()

	-- 1. món: hợp cấp xe, đang bán, có quán trong tầm (đứng chỗ vắng quán thì nới tầm dần: 250 m → 500 m → cả khu)
	local theoLoai: { [string]: { any } } = {}
	for _, tam in { C.QUAN_XA_NHAT, C.QUAN_XA_NHAT * 2, math.huge } do
		for _, m in MonHang.DS do
			if C.XE_TOI_THIEU[m.loai] <= cap and MonHang.DangBan(m, gio) and kcQuanGanNhat(m, p) <= tam then
				theoLoai[m.loai] = theoLoai[m.loai] or {}
				table.insert(theoLoai[m.loai], m)
			end
		end
		if next(theoLoai) then
			break
		end
	end
	local tiLeLoai = {}
	for loai, w in C.LOAI_THEO_CAP[cap] do
		if theoLoai[loai] then
			tiLeLoai[loai] = w
		end
	end
	if next(tiLeLoai) == nil then
		return nil -- không có món nào hợp lúc này (vd giữa nơi không có quán)
	end
	local loai = chonTheoTiLe(tiLeLoai)
	local dsMon = theoLoai[loai]
	-- độ hiếm: H khoảng 1/50, I khoảng 1/15, còn lại món thường / theo giờ
	local r = math.random()
	local muon = if r < C.TI_LE_HIEM then "H" elseif r < C.TI_LE_HIEM + C.TI_LE_IT_GAP then "I" else "T"
	local loc = {}
	for _, m in dsMon do
		local nhom = if m.hiem == "H" then "H" elseif m.hiem == "I" then "I" else "T"
		if nhom == muon then
			table.insert(loc, m)
		end
	end
	if #loc == 0 then
		for _, m in dsMon do
			if m.hiem == "T" or m.hiem == "D" then
				table.insert(loc, m)
			end
		end
	end
	if #loc == 0 then
		loc = dsMon
	end
	local mon = loc[math.random(1, #loc)]

	-- 2. nơi lấy hàng
	local quan: ViTri
	local ngoThu = if epNgoCut and not choCho then NgoCut.TheoMa[epNgoCut] else nil
	if ngoThu then -- chỉ Studio: lấy hàng ngay chỗ đang đứng
		quan = { mat = p, ra = p, cua = p, trong = p + Vector2.new(0, 4), diaChi = "", ten = "Quán thử ngõ cụt" }
	elseif typeof(mon.lay) == "string" then
		local nha = nhaNgauNhien(p, C.QUAN_GAN_TU, C.QUAN_GAN_DEN + 200, 60)
		if not nha then
			return nil
		end
		quan = { mat = nha.mat, ra = nha.ra, cua = nha.cua, trong = nha.trong, diaChi = nha.diaChi, ten = "Nhà khách" }
	else
		local i = chonQuan(mon.lay, p)
		if not i then
			return nil
		end
		quan = DIEM[i]
	end

	-- 3. nơi giao + quãng đường giao theo đường đi thật
	local tuyenToiQuan = TimDuong.Tim(p, quan.ra, huongXe)
	if not tuyenToiQuan then
		return nil
	end
	task.wait() -- nhường khung hình: tìm đường tốn ~5–10 ms/lần, không dồn hết vào 1 khung
	local nhan: ViTri?, tuyenGiao: any = nil, nil
	local nguoiNhan: string? = nil
	if ngoThu and ngoThu.giaP then -- chỉ Studio: giao nhà phố bên kia ngõ cụt mà tuyến có "lối tắt giả" đi qua ngõ
		local gan: { { h: ViTri, kc: number } } = {}
		for _, h2 in NHA do
			local kc = (h2.mat - ngoThu.giaP).Magnitude
			if kc > 20 and kc < 300 then
				table.insert(gan, { h = h2, kc = kc })
			end
		end
		table.sort(gan, function(x, y)
			return x.kc < y.kc
		end)
		local canh = NgoCut.CanhGia({ ngoThu.ma })
		for k = 1, math.min(40, #gan) do
			local kq = TimDuong.Tim(quan.ra, gan[k].h.ra, nil, canh)
			task.wait()
			if kq and kq.loiGia == ngoThu.ma then
				nhan = gan[k].h
				tuyenGiao = TimDuong.Tim(quan.ra, gan[k].h.ra)
				break
			end
		end
		if not nhan then
			warn("[NgoCut] không tìm được nhà để thử " .. ngoThu.ten .. " từ chỗ đang đứng — đứng gần đầu ngõ hơn")
		end
	elseif mon.giao == "truong" or mon.giao == "benhvien" then
		local dsDiem = if mon.giao == "truong" then TRUONG else BENH_VIEN
		local i = dsDiem[math.random(1, #dsDiem)]
		nhan = DIEM[i]
		tuyenGiao = TimDuong.Tim(quan.ra, (nhan :: ViTri).ra)
		nguoiNhan = if mon.giao == "truong" then "Bác bảo vệ" else "Người nhà bệnh nhân"
	else
		local tiLeDai = {}
		for k, w in C.DAI_THEO_CAP[cap] do
			if w > 0 then
				tiLeDai[k] = w
			end
		end
		local dai = C.DAI[chonTheoTiLe(tiLeDai)]
		local tu, den = DonVi.KmSangStuds(dai.tu), DonVi.KmSangStuds(dai.den)
		local totLech = math.huge
		-- ~10% đơn giao lên tầng nhà tập thể (#100); không có phòng nào hợp quãng thì giao nhà mặt phố như thường
		local ep = epLenTang and not choCho -- lệnh thử chỉ áp cho đơn nổ (Chợ đơn tự nạp liên tục)
		if ep then
			epLenTang = false
		end
		local dsNhan: { ViTri }? = if #PHONG > 0 and (ep or math.random() < C.TI_LE_LEN_TANG) then PHONG else nil
		local tuGoc, denGoc = tu, den
		if dsNhan then -- nhà tập thể ít, nằm rải rác: lấy cả tầm xe chạy được (tiền vẫn tính theo quãng thật)
			local denMax = dai.den
			for k, w in C.DAI_THEO_CAP[cap] do
				if w > 0 then
					denMax = math.max(denMax, C.DAI[k].den)
				end
			end
			tu, den = 0, DonVi.KmSangStuds(denMax)
		end
		for lan = 1, 6 do
			if dsNhan and lan == 4 and not nhan then
				dsNhan = nil -- 3 lần chưa ra phòng nào → giao nhà thường
				tu, den = tuGoc, denGoc
			end
			local h2 = nhaNgauNhien(quan.ra, math.max(tu * 0.6, 60), den * 0.95, 80, dsNhan)
			if h2 then
				local kq = TimDuong.Tim(quan.ra, h2.ra)
				task.wait() -- nhường khung hình giữa các lần thử
				if kq then
					local lech = if kq.dai < tu then tu - kq.dai elseif kq.dai > den then kq.dai - den else 0
					if lech < totLech then
						totLech, nhan, tuyenGiao = lech, h2, kq
					end
					if lech == 0 then
						break
					end
				end
			end
		end
	end
	if not nhan or not tuyenGiao then
		return nil
	end
	local nhanV = nhan :: ViTri

	-- 4. tiền công (D5.1), hệ số chốt lúc nổ đơn
	local km = DonVi.StudsSangKm(tuyenGiao.dai)
	local xa = 1.0
	for _, d in C.DAI do
		if km >= d.tu then
			xa = d.xa
		end
	end
	local heSoLoai = C.HE_SO_LOAI[mon.loai]
	local goc = (C.PHI_CO_BAN + C.DON_GIA_KM * km) * heSoLoai * xa
	local heSoTD, tenTD = DongHo.HeSoThoiDiem(gio)
	heSoTD = math.min(heSoTD, C.TRAN_THOI_DIEM)
	local dacTinh = MonHang.DacTinh(mon, thang)
	local coVach, coNongLanh, laSong = false, false, false
	for _, dt in dacTinh do
		if dt == "vo" or dt == "do" or dt == "song" then
			coVach = true
		end
		if dt == "nong" or dt == "lanh" then
			coNongLanh = true
		end
		if dt == "song" then
			laSong = true
		end
	end
	local dacBiet, tenDacBiet = 1.0, nil
	if mon.hiem == "H" then
		dacBiet, tenDacBiet = C.THUONG_DAC_BIET.H, "✨ Đơn lạ +20%"
	elseif laSong then
		dacBiet, tenDacBiet = C.THUONG_DAC_BIET.song, "🐔 Hàng sống +10%"
	end
	local sao = chonTheoTiLe(C.TI_LE_SAO)
	if mon.loai == "C" then
		sao = math.max(sao, C.SAO_TOI_THIEU_HANG_GIA_TRI)
	end
	local cod = mon.tt == "ca" and mon.giaTri > 0 and math.random() < C.TI_LE_COD
	local s = tt(player)
	local thuongChuoi = not choCho and s.chuoi + 1 >= C.CHUOI_DU -- chuỗi chỉ tính với đơn nổ (#92, #97)
	-- giao tận tầng (#100): từ tầng 2, mỗi tầng +5% tiền và thêm giờ leo cầu thang
	local soTangLen = if nhanV.tang then nhanV.tang - 1 else 0
	local heSoTang = 1 + C.THEM_TIEN_MOI_TANG * soTangLen
	local uocTinh = goc * heSoTD * (if cod then C.PHU_PHI_COD else 1) * dacBiet * (if thuongChuoi then C.THUONG_CHUOI else 1) * heSoTang

	-- 5. thời gian cho phép (#78)
	local vXe = DonVi.KmhSangStudsGiay(xe.maxKmh or 29)
	local lach = xe.lach or 1
	-- 4.2 (#125): thời gian cho phép tính theo tắc lúc tạo đơn (đã cộng bù phần tắc)
	local tgGiaoChay, tgGiaoThong = thoiGianHopLe(tuyenGiao.diem, vXe, lach)
	local tgToiQuan, tgToiQuanThong = thoiGianHopLe(tuyenToiQuan.diem, vXe, lach)
	local tgGiao = tgGiaoChay + C.THEM_GIAY_MOI_TANG * soTangLen -- giữ lại: nhận từ Chợ đơn thì tính lại phần tới quán
	local tgChoPhep = (tgToiQuan + tgGiao) * C.HE_SO_THOI_GIAN + C.CONG_THEM_GIAY + C.THEM_GIAY_DI_BO
	local themTac = ((tgToiQuan - tgToiQuanThong) + (tgGiaoChay - tgGiaoThong)) * C.HE_SO_THOI_GIAN
	-- 4.4 (#127): đoạn quán → nơi giao có bị app chỉ đường dẫn nhầm vào ngõ cụt không (tiền + giờ vẫn theo tuyến thật)
	local bayNgo: string? = nil
	if ngoThu then
		bayNgo = ngoThu.ma
		epNgoCut = nil
	elseif not choCho then
		bayNgo = xetNgoCut(player, s, quan.ra, nhanV.ra, tuyenGiao.giay, laSong)
		if bayNgo then
			s.donTuNgo = 0 -- Sửa 13/12 (🟠4 mới): đếm lại ngay lúc gán bẫy, né được bẫy cũng không bị gán liên tục
		end
	end

	soDon += 1
	local khach = C.TEN_KHACH[math.random(1, #C.TEN_KHACH)]
	return {
		id = "D" .. soDon, mon = mon, loai = mon.loai, dacTinh = dacTinh, coVach = coVach, coNongLanh = coNongLanh,
		quan = quan, nha = nhanV, khach = khach, nguoiNhan = nguoiNhan or khach, sao = sao, cod = cod,
		quangToiQuan = tuyenToiQuan.dai, quangGiao = tuyenGiao.dai, km = km, xa = xa, goc = goc,
		heSoTD = heSoTD, tenTD = tenTD, dacBiet = dacBiet, tenDacBiet = tenDacBiet, thuongChuoi = thuongChuoi, heSoTang = heSoTang,
		uocTinh = lamTron100(uocTinh), tgChoPhep = tgChoPhep, tgGiao = tgGiao, vXe = vXe, gioNo = gio,
		lach = lach, themTac = themTac, bayNgo = bayNgo, buNgo = nil,
		hetHan = os.clock() + (if choCho then C.HET_HAN_CHO_TU + math.random() * (C.HET_HAN_CHO_DEN - C.HET_HAN_CHO_TU) else C.HET_HAN_NO),
		tuCho = choCho == true, trangThai = "moi", tNhan = 0, tLay = 0, vach = C.SO_VACH,
	}
end

-- gói gửi cho client (chỉ hiển thị)
local function goiChoClient(d: Don, chuoiHienTai: number): { [string]: any }
	local m = d.mon
	local icons = ""
	for _, dt in d.dacTinh do
		icons ..= MonHang.ICON_DAC_TINH[dt] or ""
	end
	return {
		id = d.id, icon = m.icon, ten = m.ten, loai = MonHang.TEN_LOAI[d.loai], loaiIcon = MonHang.ICON_LOAI[d.loai],
		maLoai = d.loai, soMon = m.so, -- cỡ, màu, biểu tượng hộp hàng chủ quán ôm sẵn (3.8, #105)
		dacTinh = icons, coVach = d.coVach, ghiChu = m.ghiChu, dacSan = m.dacSan,
		tenQuan = d.quan.ten, diaChiQuan = d.quan.diaChi, qx = d.quan.mat.X, qz = d.quan.mat.Y, qrx = d.quan.ra.X, qrz = d.quan.ra.Y,
		khach = d.khach, nguoiNhan = d.nguoiNhan, tenNoiNhan = d.nha.ten, diaChi = d.nha.diaChi,
		nx = d.nha.mat.X, nz = d.nha.mat.Y, nrx = d.nha.ra.X, nrz = d.nha.ra.Y,
		cqx = d.quan.cua.X, cqz = d.quan.cua.Y, tqx = d.quan.trong.X, tqz = d.quan.trong.Y, -- 3.8: vòng sáng + chủ quán
		cnx = d.nha.cua.X, cnz = d.nha.cua.Y, tnx = d.nha.trong.X, tnz = d.nha.trong.Y, -- 3.8: vòng sáng + khách
		tang = d.nha.tang, phong = d.nha.phong, yNha = d.nha.y, -- #100: giao tận tầng
		chx = d.nha.chan and d.nha.chan.X, chz = d.nha.chan and d.nha.chan.Y,
		sao = d.sao, cod = d.cod, giaTri = m.giaTri, quangToiQuan = d.quangToiQuan, quangGiao = d.quangGiao,
		tienCong = d.uocTinh, tenTD = d.tenTD, heSoTD = d.heSoTD, tenDacBiet = d.tenDacBiet,
		chuoi = chuoiHienTai + 1, thuongChuoi = d.thuongChuoi, tgChoPhep = d.tgChoPhep, hetHan = C.HET_HAN_NO,
		gio = DongHo.DinhDang(d.gioNo), soVach = C.SO_VACH,
		themTac = (d :: any).themTac, -- 4.2 (#125): giây đã cộng bù vì tắc
		bayNgo = d.bayNgo, -- 4.4 (#127): client dùng "lối tắt giả" này khi tìm đường đi giao
	}
end

local function gui(player: Player, ...: any)
	remoteThongBao:FireClient(player, ...)
end

-- nổ 1 đơn cho người chơi (thay đơn đang nổ nếu có)
local function noDon(player: Player): boolean
	local s = tt(player)
	if s.dangTao then -- đang tạo dở 1 đơn (taoDon có nhường khung hình) → không tạo chồng
		return true
	end
	s.dangTao = true
	local ok, d = pcall(taoDon, player)
	s.dangTao = false
	if not ok then
		warn("[OrderService] taoDon lỗi: " .. tostring(d))
		return false
	end
	if not d then
		return false
	end
	-- trong lúc tạo, người chơi có thể đã rời game / xuống xe / bật nghỉ / nhận đơn khác
	if player.Parent ~= Players or ds[player] ~= s or s.nghi or s.dangChay or not XeService.DangLai(player) then
		return true
	end
	-- Sửa 11/12 (soát lại): taoDon có nhường khung hình → kiểm lại cả các điều kiện khác của duDieuKien có thể đổi
	-- trong lúc chờ: bị CSGT dừng, đang mang hàng bom trả quán, hết xăng. (Không kiểm khoaDen: khoá đó chỉ đặt khi
	-- hủy đơn đang chạy — đã chặn bởi s.dangChay — và để công cụ thử "GoiThu" trong Studio vẫn bỏ qua được.)
	if s.traHang or player:GetAttribute("CSGTDung") == true or player:GetAttribute("HetXang") == true
		or player:GetAttribute("NgayDauChanDon") == true then -- 5.2: hướng dẫn "Ngày đầu đi ship" đang tạm chặn đơn
		return true
	end
	s.moi = d
	gui(player, "No", goiChoClient(d, s.chuoi))
	return true
end

-- ===================== CHỢ ĐƠN (#97) =====================
-- Mỗi người 1 danh sách riêng ~5 đơn; client chỉ xem và gửi mã đơn muốn nhận, server kiểm tra lại.
local function guiCho(player: Player, s: TrangThai)
	local bayGio = os.clock()
	local goi = {}
	for _, d in s.cho do
		local g = goiChoClient(d, -1)
		g.conLai = math.max(0, d.hetHan - bayGio)
		table.insert(goi, g)
	end
	gui(player, "Cho", goi)
end

-- bỏ đơn sắp hết hạn, tạo thêm cho đủ (taoDon nhường khung hình nên chạy riêng từng người)
local function napCho(player: Player, s: TrangThai, lamMoi: boolean)
	if s.choTao then
		return
	end
	s.choTao = true
	if lamMoi then
		table.clear(s.cho)
	end
	local bayGio = os.clock()
	for i = #s.cho, 1, -1 do
		if s.cho[i].hetHan - bayGio < 5 then
			table.remove(s.cho, i)
		end
	end
	local thu = 0
	while #s.cho < C.SO_DON_CHO and thu < C.SO_DON_CHO * 3 and player.Parent == Players do
		thu += 1
		local ok, d = pcall(taoDon, player, true)
		if not ok then
			warn("[OrderService] taoDon (chợ) lỗi: " .. tostring(d))
		elseif d then
			local trung = false -- không để 2 đơn cùng món cùng quán
			for _, c in s.cho do
				if c.mon == d.mon and c.quan.ten == d.quan.ten then
					trung = true
					break
				end
			end
			if not trung then
				table.insert(s.cho, d)
			end
		end
	end
	s.choTao = false
	if player.Parent == Players then
		guiCho(player, s)
	end
end

-- đủ điều kiện nhận đơn mới? (#91)
local function duDieuKien(player: Player, s: TrangThai): boolean
	return player:GetAttribute("DuLieuSanSang") == true and XeService.DangLai(player) and not s.nghi
		and s.dangChay == nil and s.traHang == nil and os.clock() >= s.khoaDen and player:GetAttribute("HetXang") ~= true
		and player:GetAttribute("CSGTDung") ~= true -- 4.10 (#138): đang bị CSGT kiểm tra thì chưa nổ đơn
		and player:GetAttribute("NgayDauChanDon") ~= true -- 5.2: đang học lên xe / ra cây xăng / ra quán trà đá (NgayDauService)
end

-- 3.8 (#98): lấy / giao phải xuống xe và đứng ở vòng sáng trước cửa (server tự kiểm tra, không tin client)
local function dungTruocCua(player: Player, vt: ViTri): (boolean, string?)
	if XeService.DangLai(player) then
		return false, "Xuống xe rồi đi bộ tới cửa"
	end
	local p = viTri2(player)
	if vt.y and vt.tang then -- phòng trên tầng (#100): đúng tầng + đúng cửa phòng (các phòng cách nhau ~3 m)
		local h = hrp(player)
		local cao = if h then h.Position.Y - vt.y else -math.huge
		if cao < C.TANG_HRP_TU or cao > C.TANG_HRP_DEN then
			return false, string.format("Lên tầng %d, tới cửa P.%s", vt.tang, vt.phong or "")
		end
		if not p or (p - vt.cua).Magnitude > C.KC_GOI_CUA_PHONG then
			return false, string.format("Tới đúng cửa P.%s", vt.phong or "")
		end
		return true, nil
	end
	if not p or (p - vt.cua).Magnitude > C.KC_GOI_CUA then
		return false, "Đi bộ tới vòng sáng trước cửa"
	end
	return true, nil
end

-- 3.8 (#98): hàng trên tay khi đi bộ (mọi người cùng thấy); ôm hàng ⚖️ / 📦 thì đi chậm hơn
-- Dáng bê hàng (28/11): server chỉ gắn thuộc tính "DangBeHang" cho nhân vật; MỖI MÁY tự xoay khớp vai / khuỷu
-- của mọi nhân vật đang bê hàng (Client/GiaoTanCua) → ai nhìn cũng thấy 2 tay đưa ra đỡ hộp.
-- (Không đổi C0 ở server: nhân vật R15 tự dựng lại khớp theo điểm gắn nên C0 bị đặt lại.)
local function datDangTay(nv: Model): { [Motor6D]: CFrame }
	nv:SetAttribute("DangBeHang", true)
	return {}
end

local hangTay: { [Player]: { hop: BasePart, hum: Humanoid?, tocDoGoc: number?, goc: { [Motor6D]: CFrame }, nv: Model } } = {}
local function boHangTay(player: Player)
	local h = hangTay[player]
	if not h then
		return
	end
	hangTay[player] = nil
	if h.hum and h.tocDoGoc and h.hum.Parent then
		h.hum.WalkSpeed = h.tocDoGoc
	end
	for khop, c0 in h.goc do
		if khop.Parent then
			khop.C0 = c0
		end
	end
	h.nv:SetAttribute("DangBeHang", nil)
	h.nv:SetAttribute("BeHangRong", nil)
	h.nv:SetAttribute("HangNang", nil) -- 4.5 (#128)
	h.hop:Destroy()
end
local function capNhatHangTay(player: Player, s: TrangThai)
	local d = s.dangChay
	if not d and s.traHang then
		d = s.traHang.d -- bị bom: đang ôm hàng mang trả về quán (#103)
	end
	local canCam = d ~= nil and (d.trangThai == "diGiao" or d.trangThai == "traHang") and not XeService.DangLai(player)
	local cu = hangTay[player]
	if not canCam or not d then
		boHangTay(player)
		return
	end
	local nv = player.Character
	local than = nv and (nv:FindFirstChild("UpperTorso") or nv:FindFirstChild("Torso")) :: BasePart?
	if cu and cu.hop.Parent == nv then
		return
	end
	boHangTay(player)
	if not nv or not than then
		return
	end
	local nang = table.find(d.dacTinh, "nang") ~= nil or table.find(d.dacTinh, "ck") ~= nil
	-- #105 + 5.5: mô hình món dựng bằng Part (Shared/HinhHang + MoHinhHang), tem biểu tượng món dán phía trước
	local hop = HinhHang.TaoHop(d.mon.so, d.loai, d.mon.icon)
	hop.Name = "HangTrenTay"
	hop.Massless = true
	local co = hop.Size
	-- hộp trước ngực, nằm giữa 2 bàn tay đang đưa ra đỡ (R6 thân to hơn nên nâng lên một chút)
	local cao = if than.Name == "UpperTorso" then -0.2 else 0.1
	local lech = CFrame.new(0, cao, -(than.Size.Z / 2 + co.Z / 2 + 0.5))
	hop.CFrame = than.CFrame * lech
	-- Sửa 23/12 (anh: "nhận hàng rồi mà tay không cầm gì"): dùng Weld có C0 cố định thay WeldConstraint. WeldConstraint
	-- mỗi máy tự đo độ lệch lúc nối, mà máy người chơi (chủ vật lý nhân vật) thấy thân ở chỗ khác server (trễ mạng / vừa
	-- dịch chuyển) → hộp bị hàn lệch xa hàng trăm studs, tay không. Weld gửi C0 qua mạng nên máy nào cũng đúng chỗ.
	local han = Instance.new("Weld")
	han.Part0, han.Part1 = than, hop
	han.C0 = lech
	han.Parent = hop
	hop.Parent = nv
	nv:SetAttribute("BeHangRong", co.X) -- #105: mỗi máy khép 2 tay theo bề ngang món (cốc nhỏ thì tay khép sát)
	local hum = nv:FindFirstChildOfClass("Humanoid")
	local goc: number? = nil
	if nang and hum then
		goc = hum.WalkSpeed
		hum.WalkSpeed = goc * C.DI_BO_NANG
		nv:SetAttribute("HangNang", true) -- 4.5 (#128): leo cầu thang tốn năng lượng ×2
	end
	hangTay[player] = { hop = hop, hum = hum, tocDoGoc = goc, goc = datDangTay(nv), nv = nv }
end

-- ===================== 5.5: HÀNG TRÊN XE (mọi người cùng thấy) =====================
-- Đơn đang "đi giao" / "mang trả quán" mà shipper đang lái xe: món hiện trên xe theo HinhHang.CachChoTrenXe:
--   "moc"   xe số / xe ga: móc vào tay lái, món tựa lên đầu xe ngay trước bụng người lái (đáy cao hơn đùi, mặt
--           trước sát sau tay lái / yếm xe — sửa 14/12: trước treo thẳng xuống thì lọt vào đầu xe + chân người lái)
--           · xe đạp treo đầu tay lái bên TRÁI, đẩy ra ngoài cho khỏi chạm bánh trước (bên phải để móc mũ, 4.8)
--   "noc"   buộc dây chun trên nóc thùng hàng
--   "thung" cất trong thùng (không hiện gì thêm)
-- Mẫu xe đẹp về sau (5.4) có thể đặt sẵn khối tên "MocTreo" / "NocThung" để chỉnh chỗ treo / chỗ buộc.
-- Chỉ là hình: không va chạm, không nặng xe (Massless), không đổi tốc độ / độ ổn định của xe.
local MAU_DAY_CHUN = Color3.fromRGB(40, 40, 46)
local hangXe: { [Player]: { hop: BasePart?, mo: Model, id: any } } = {}

local function boHangXe(player: Player)
	local h = hangXe[player]
	if not h then
		return
	end
	hangXe[player] = nil
	if h.hop then
		h.hop:Destroy()
	end
end

-- thêm 1 khối phụ (dây chun, quai móc) vào món, hàn theo khối gốc của món
local function khoiPhu(hop: BasePart, ten: string, kt: Vector3, lech: CFrame, mau: Color3)
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = kt
	p.Color = mau
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = false
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.Massless = true
	p.CFrame = hop.CFrame * lech
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = hop, p
	w.C0 = lech
	w.Parent = p
	p.Parent = hop
end

-- xe số / xe ga: chỗ đặt món "moc" (so với tay lái): đáy cao hơn mặt yên (đùi người lái) và nóc đầu xe,
-- mặt trước sát sau tay lái; xe có yếm trước nghiêng (xe ga) thì lùi ra sau mặt trong của yếm
local function lechMocGiua(mo: Model, tay: BasePart, co: Vector3): CFrame
	local goc = mo.PrimaryPart or tay
	local function tuongDoi(p: BasePart): CFrame
		return goc.CFrame:ToObjectSpace(p.CFrame)
	end
	local tayL = tuongDoi(tay)
	local day = tayL.Y - 0.3
	local yen = mo:FindFirstChild("ChoNgoi", true)
	if yen and yen:IsA("BasePart") then
		day = tuongDoi(yen).Y + yen.Size.Y / 2 + 0.06
	end
	local dau = mo:FindFirstChild("DauXe", true)
	if dau and dau:IsA("BasePart") then
		day = math.max(day, tuongDoi(dau).Y + dau.Size.Y / 2 + 0.02)
	end
	local truoc = tayL.Z + tay.Size.Z / 2 + 0.02 -- đầu xe ở phía −Z: mặt sau tay lái
	local yem = mo:FindFirstChild("YemTruoc", true)
	if yem and yem:IsA("BasePart") then
		local y = tuongDoi(yem)
		local n = -y.LookVector -- pháp tuyến mặt trong của yếm (quay về người lái)
		local p0 = y.Position + n * (yem.Size.Z / 2)
		if math.abs(n.Z) > 0.1 then
			truoc = math.max(truoc, p0.Z - n.Y * (day - p0.Y) / n.Z + 0.03)
		end
	end
	return tay.CFrame:ToObjectSpace(goc.CFrame * CFrame.new(0, day + co.Y / 2, truoc + co.Z / 2))
end

local function capNhatHangXe(player: Player, s: TrangThai)
	local d = s.dangChay
	if not d and s.traHang then
		d = s.traHang.d
	end
	local mo: Model? = nil
	if d and (d.trangThai == "diGiao" or d.trangThai == "traHang") and XeService.DangLai(player) then
		mo = XeService.MoHinhXe(player) -- nil khi đang lái thử
	end
	if not mo or not d then
		boHangXe(player)
		return
	end
	local cu = hangXe[player]
	if cu and cu.mo == mo and cu.id == d.id and (cu.hop == nil or cu.hop.Parent == mo) then
		return
	end
	boHangXe(player)
	local thung = mo:FindFirstChild("ThungHang", true)
	local coThung = if thung and thung:IsA("BasePart") then thung.Size else nil
	local cach = HinhHang.CachChoTrenXe(d.mon.so, d.loai, coThung)
	local goc: BasePart? = nil -- khối của xe để gắn món vào
	local lech = CFrame.identity
	local hop: BasePart? = nil
	if cach == "noc" or cach == "moc" then
		hop = HinhHang.TaoHop(d.mon.so, d.loai, d.mon.icon)
	end
	if hop and cach == "noc" then
		local co = hop.Size
		local diem = mo:FindFirstChild("NocThung", true)
		if diem and diem:IsA("BasePart") then
			goc, lech = diem, CFrame.new(0, co.Y / 2, 0)
		elseif thung and thung:IsA("BasePart") then
			goc, lech = thung, CFrame.new(0, thung.Size.Y / 2 + co.Y / 2 + 0.02, 0)
		end
		-- 2 dây chun buộc ngang qua nóc món
		khoiPhu(hop, "DayChun1", Vector3.new(co.X + 0.06, 0.06, 0.08), CFrame.new(0, co.Y / 2 + 0.03, -co.Z * 0.2), MAU_DAY_CHUN)
		khoiPhu(hop, "DayChun2", Vector3.new(co.X + 0.06, 0.06, 0.08), CFrame.new(0, co.Y / 2 + 0.03, co.Z * 0.2), MAU_DAY_CHUN)
	elseif hop and cach == "moc" then
		local co = hop.Size
		local diem = mo:FindFirstChild("MocTreo", true)
		local tay = mo:FindFirstChild("TayLai", true)
		local maXe = player:GetAttribute("XeMau")
		local ts = if typeof(maXe) == "string" then ThongSoXe.Lay(maXe) else nil
		local dai = 0.4 -- quai móc: từ điểm treo xuống miệng túi
		local coQuai = true
		if diem and diem:IsA("BasePart") then
			goc, lech = diem, CFrame.new(0, -dai - co.Y / 2, 0)
		elseif tay and tay:IsA("BasePart") then
			if ts and ts.khung == "XeDap" then
				goc, lech = tay, CFrame.new(-math.max(tay.Size.X / 2 - 0.12, co.X / 2 + 0.15), -dai - co.Y / 2, 0)
			else
				goc, lech = tay, lechMocGiua(mo, tay, co) -- món tựa lên đầu xe, quai móc vào tay lái
				coQuai = false
			end
		end
		if coQuai then
			khoiPhu(hop, "QuaiMoc", Vector3.new(0.05, dai, 0.05), CFrame.new(0, co.Y / 2 + dai / 2, 0), MAU_DAY_CHUN)
		end
	end
	if hop and goc then
		hop.Name = "HangTrenXe"
		hop.CFrame = goc.CFrame * lech
		if goc.Anchored then
			hop.Anchored = true
		else
			local w = Instance.new("Weld")
			w.Name = "HanHangXe"
			w.Part0, w.Part1 = goc, hop
			w.C0 = lech
			w.Parent = hop
		end
		hop.Parent = mo
	elseif hop then
		hop:Destroy() -- xe không có thùng / tay lái để gắn: thôi không hiện
		hop = nil
	end
	hangXe[player] = { hop = hop, mo = mo, id = d.id }
end

-- ===================== TRẢ TIỀN =====================
local function traTien(player: Player, s: TrangThai, d: Don): { [string]: any }
	local tg = os.clock() - d.tNhan
	local tiLe = tg / d.tgChoPhep
	local hsGio, tenGio = 1.0, "Đúng giờ"
	for _, m in C.DUNG_GIO do
		if tiLe <= m[1] then
			hsGio, tenGio = m[2], m[3]
			break
		end
	end
	-- 3.13 (#123): đang bị nghi hack thì không thưởng "giao nhanh"
	local biNghi = hsGio > 1 and GiamSat.DangNghi(player)
	-- 4.2 (#125): chạy quá nhanh trong đoạn tắc (nhanh hơn 1,5 × giới hạn) → cũng không tính giao nhanh
	local vuotTac = hsGio > 1 and not biNghi and GiamSat.VuotTacTu(player, d.tNhan)
	if biNghi or vuotTac then
		hsGio, tenGio = 1.0, if vuotTac then "Đúng giờ (chạy quá nhanh trong đoạn tắc)" else "Đúng giờ"
	end
	local hsDacTinh, tenDacTinh = 1.0, nil
	-- 4.8 (#134): có túi giữ nhiệt thì hàng 🔥 / 🧊 trễ tới 20% vẫn "còn nóng / mát" (trừ 1 lượt túi mỗi đơn 🔥 / 🧊)
	local ds_ = OrderService.DoShipper
	local coTui = d.coNongLanh and ds_ ~= nil and ds_.Co(player, "TuiNhiet")
	local nhoTui = false
	if d.coVach and d.vach <= 0 then
		hsDacTinh, tenDacTinh = C.HANG_HU, "Hàng bị hư ×" .. soVN(C.HANG_HU)
	elseif (d.coVach and d.vach > 0) or (d.coNongLanh and (tiLe <= 1 or (coTui and tiLe <= C.TRE_TUI_NHIET))) then
		nhoTui = not d.coVach and tiLe > 1
		hsDacTinh, tenDacTinh = C.NGUYEN_VEN, (if d.coVach then (if d.dayChang then "Còn nguyên vẹn (dây chằng) ×" else "Còn nguyên vẹn ×")
			elseif nhoTui then "Còn nóng / mát (túi giữ nhiệt) ×" else "Còn nóng / mát ×") .. soVN(C.NGUYEN_VEN)
	end
	if ds_ then
		if coTui then
			ds_.Dung(player, "TuiNhiet")
		end
		if d.dayChang then
			ds_.Dung(player, "DayChang")
		end
	end
	local hsTong = math.max(C.HE_SO_TOI_THIEU, hsGio * hsDacTinh)
	-- 3.9 (#102): khách chấm sao theo giờ giao (Giao nhanh 5 · Đúng giờ 4 · Trễ 3 · Trễ nhiều 2), hàng hư −1 sao
	local sao = 2
	for i, m in C.DUNG_GIO do
		if tiLe <= m[1] then
			sao = math.max(2, 6 - i)
			break
		end
	end
	if biNghi then
		sao = math.min(sao, 4)
	end
	local hu = d.coVach and d.vach <= 0
	if hu then
		sao = math.max(1, math.min(sao - 1, 3))
	end
	local dsXet = if hu then C.NHAN_XET[1] else (C.NHAN_XET[sao] or C.NHAN_XET[4])
	local nhanXet = dsXet[math.random(1, #dsXet)]
	local bo = sao >= 4 and math.random() < C.TI_LE_BO -- khách vui mới bo
	local tong = d.goc * d.heSoTD * (if d.cod then C.PHU_PHI_COD else 1) * d.dacBiet * hsTong
		* (if d.thuongChuoi then C.THUONG_CHUOI else 1) * (if bo then C.KHACH_BO else 1) * (d.heSoTang or 1)
	tong = lamTron100(tong)

	local dong = {}
	table.insert(dong, string.format("Phí cơ bản %s + %s × %s/km", DonVi.DinhDangTien(C.PHI_CO_BAN),
		DonVi.DinhDangKhoangCach(d.quangGiao), DonVi.DinhDangTien(C.DON_GIA_KM)))
	local heSo = { string.format("%s ×%s", MonHang.TEN_LOAI[d.loai], soVN(C.HE_SO_LOAI[d.loai])) }
	if d.xa > 1 then table.insert(heSo, "Đường xa ×" .. soVN(d.xa)) end
	if d.heSoTD ~= 1 then table.insert(heSo, d.tenTD .. " ×" .. soVN(d.heSoTD)) end
	if d.cod then table.insert(heSo, "Thu hộ ×" .. soVN(C.PHU_PHI_COD)) end
	if d.tenDacBiet then table.insert(heSo, d.tenDacBiet) end
	table.insert(heSo, tenGio .. " ×" .. soVN(hsGio))
	if tenDacTinh then table.insert(heSo, tenDacTinh) end
	if d.nha.tang and (d.heSoTang or 1) > 1 then table.insert(heSo, string.format("🏢 Tầng %d ×%s", d.nha.tang, soVN(d.heSoTang))) end
	if d.thuongChuoi then table.insert(heSo, "🔥 Chuỗi " .. C.CHUOI_DU .. " đơn ×" .. soVN(C.THUONG_CHUOI)) end
	if bo then table.insert(heSo, "💝 Khách bo ×" .. soVN(C.KHACH_BO)) end
	table.insert(dong, table.concat(heSo, " · "))
	if d.cod then
		table.insert(dong, string.format("Thu hộ %s đã chuyển cho quán (không vào ví)", DonVi.DinhDangTien(d.mon.giaTri)))
	end
	table.insert(dong, string.format("Thời gian %s / cho phép %s", DonVi.DinhDangThoiGian(tg), DonVi.DinhDangThoiGian(d.tgChoPhep)))
	if d.buThung then
		table.insert(dong, "💥 Thủng xăm giữa đường · đã cộng " .. DonVi.DinhDangThoiGian(d.buThung)) -- 4.7 (#132)
	end
	if d.buNgo then
		table.insert(dong, "↩️ Bị dẫn nhầm vào ngõ cụt · đã cộng " .. DonVi.DinhDangThoiGian(d.buNgo))
	end

	local bien = {
		tong = tong, dong = dong, ten = d.mon.icon .. " " .. d.mon.ten, sao = sao, nhanXet = nhanXet,
		tu = if d.quan.ten ~= "" then d.quan.ten else d.quan.diaChi,
		den = if d.nha.ten ~= "" and d.nha.diaChi ~= "" then d.nha.ten .. ", " .. d.nha.diaChi elseif d.nha.ten ~= "" then d.nha.ten else d.nha.diaChi,
		thuHo = if d.cod then d.mon.giaTri else 0, tg = tg, quang = d.quangGiao,
	}
	-- 3.13 (#123): trần tiền công 60 phút (vượt thì đơn này không trả tiền, ghi log)
	if not GiamSat.DuocTraTien(player, tong) then
		bien.tong = 0
		table.insert(dong, "⚠️ Vượt trần thu nhập 60 phút · đơn này không tính tiền")
	elseif EconomyService.CongTien(player, tong, SoThuNhap.CatLyDo("Giao đơn: " .. d.mon.ten)) then
		-- Sửa 11/12 (soát lại): lý do cắt ≤ 64 byte (giữ tiền tố "Giao đơn" cho sổ thu nhập); chỉ ghi trần 60 phút khi đã cộng tiền
		GiamSat.GhiTraTien(player, tong)
		local daGiao = player:GetAttribute("SoDonDaGiao")
		DuLieuNguoiChoi.DatSo(player, "SoDonDaGiao", (if typeof(daGiao) == "number" then daGiao else 0) + 1)
		s.donTuNgo += 1 -- 4.4 (#127)
		-- 3.11 (#113): +10 EXP mỗi đơn, khách chấm 5 sao +5
		local exp = KinhNghiem.EXP_MOI_DON + (if sao >= 5 then KinhNghiem.EXP_THEM_5_SAO else 0)
		local capMoi, lenCap = DuLieuNguoiChoi.CongEXP(player, exp)
		bien.exp = exp
		bien.lenCap = if lenCap then capMoi else nil
		SoThuNhap.GhiDon(player, bien)
		task.defer(SoThuNhap.Gui, player) -- tab 💰 Thu nhập tự cập nhật
		-- 5.3: báo NhiemVuService (nhiệm vụ ngày / tuần, Sổ tay shipper). Chỉ đơn đã cộng tiền mới tính.
		local khiXong = OrderService.KhiGiaoXong
		if khiXong then
			task.spawn(khiXong, player, {
				so = d.mon.so, loai = d.loai, cod = d.cod == true, sao = sao, nhanh = hsGio > 1, dacSan = d.mon.dacSan ~= nil,
				conNong = table.find(d.dacTinh, "nong") ~= nil and not hu and (tiLe <= 1 or (coTui == true and tiLe <= C.TRE_TUI_NHIET)),
				nguyenVen = d.coVach and d.vach > 0, tang = d.nha.tang or 1,
			})
		end
	end
	return bien
end

-- ===================== BOM HÀNG (3.10, #103) =====================
-- Chỉ đơn 💵 thu hộ mới có thể bị bom. Server quyết định LÚC SẮP TỚI NƠI (còn ~33 m: app tự gọi báo khách như ngoài đời):
--   không bom → khách ra cửa đứng chờ ("KhachCho") · bom → cảnh cuộc gọi ("CuocGoi"), không ai ra cửa.
-- "Không nghe máy" / "Đang xuống" cứu được (gọi lại tối đa 2 lần, ~35% / lần); đổi ý / vắng nhà / "em không đặt" thì không.
-- Bị bom: nhận ngay 30% tiền công; đồ ăn thì "ăn luôn"; tạp hóa / hàng giá trị được mang trả quán trong 3 phút (+20%).
local function thongKe(player: Player, ten: string, so: number)
	local du = DuLieuNguoiChoi.LayHoSo(player) :: any
	if du and du.SoTay and du.SoTay.ThongKe then
		du.SoTay.ThongKe[ten] = (du.SoTay.ThongKe[ten] or 0) + so
	end
end

-- luật công bằng: người mới, không bom 2 đơn liền, tối đa 1 lần trong 10 đơn thu hộ (server kiểm tra)
local epBom: string? = nil -- chỉ Studio: đơn thu hộ kế tiếp chắc chắn bị bom với tình huống này
local function coTheBom(player: Player, s: TrangThai): boolean
	local du = DuLieuNguoiChoi.LayHoSo(player) :: any
	local tgChoi = if du then du.DongHo.TgChoi else 0
	local soCod = if du and du.SoTay.ThongKe then (du.SoTay.ThongKe.DonCOD or 0) else 0
	if tgChoi < C.BOM_MIEN_GIAY_DAU or soCod <= C.BOM_MIEN_SO_COD_DAU then
		return false
	end
	return not s.bomTruoc and s.codKeTuBom >= C.BOM_CACH_TOI_THIEU
end

local chotBom: (Player, TrangThai, Don) -> ()

local function cuuDon(player: Player, s: TrangThai, d: Don)
	if s.dangChay ~= d or d.bomTT ~= "goi" then
		return
	end
	d.bomTT = "khong"
	thongKe(player, "CuuDon", 1)
	SoThuNhap.GhiCuuDon(player)
	gui(player, "CuuDon", d.id, C.CAU_CUU_DON[math.random(1, #C.CAU_CUU_DON)])
end

-- 1 lần gọi điện (gọi lại / chờ khách xuống) xong: cứu được hay chưa
local function ketQuaGoi(player: Player, s: TrangThai, d: Don, tiLe: number)
	-- Sửa 11/12 (soát lại): chạy sau task.delay → người chơi đã rời hoặc phiên đã đổi thì thôi (tránh cộng tiền vào ví đã xoá)
	if player.Parent ~= Players or ds[player] ~= s then
		return
	end
	if s.dangChay ~= d or d.bomTT ~= "goi" then
		return
	end
	d.dangGoi = false
	if math.random() < tiLe then
		cuuDon(player, s, d)
	elseif d.luotGoiLai <= 0 then
		chotBom(player, s, d)
	else
		d.th = "KhongNghe"
		d.tBatDauGoi = os.clock() -- đếm lại thời gian chờ người chơi bấm gọi lại
		gui(player, "CuocGoi", d.id, { th = "KhongNghe", cau = C.TINH_HUONG_BOM.KhongNghe.cau, luot = d.luotGoiLai, cuu = true })
	end
end

local function quyetDinhBom(player: Player, s: TrangThai, d: Don)
	if d.bomTT ~= nil then
		return
	end
	if not d.cod and not epBom then
		d.bomTT = "khong"
		gui(player, "KhachCho", d.id)
		return
	end
	thongKe(player, "DonCOD", 1)
	local bom = coTheBom(player, s) and math.random() < (C.TI_LE_BOM[d.sao] or 0.04)
	local thEp: string? = nil
	if epBom then -- chỉ Studio (_KiemTraDon "EpBom")
		bom, thEp, epBom = true, epBom, nil
	end
	s.codKeTuBom += 1
	if not bom then
		s.bomTruoc = false
		d.bomTT = "khong"
		gui(player, "KhachCho", d.id)
		return
	end
	d.bomTT, d.luotGoiLai, d.dangGoi, d.tBatDauGoi = "goi", C.BOM_LUOT_GOI_LAI, false, os.clock()
	local th = thEp or chonTheoTiLe(C.TI_LE_TINH_HUONG)
	d.th = th
	local info = C.TINH_HUONG_BOM[th]
	gui(player, "CuocGoi", d.id, { th = th, cau = info.cau, luot = d.luotGoiLai, cuu = info.cuu == true, khach = d.khach })
	if th == "DangXuong" then -- "em đang xuống": chờ ~15 giây xem khách có ra không
		d.dangGoi = true
		task.delay(C.BOM_CHO_XUONG, ketQuaGoi, player, s, d, C.BOM_DANG_XUONG_RA)
	elseif not info.cuu then -- đổi ý / vắng nhà / không đặt: nghe xong câu thoại là chốt bom
		task.delay(C.BOM_NGHE_CAU, function()
			-- Sửa 11/12 (soát lại): người chơi đã rời / phiên đã đổi thì không chốt bom nữa
			if player.Parent ~= Players or ds[player] ~= s then
				return
			end
			if s.dangChay == d and d.bomTT == "goi" then
				chotBom(player, s, d)
			end
		end)
	end
end

chotBom = function(player: Player, s: TrangThai, d: Don)
	-- Sửa 11/12 (soát lại): chặn thêm ở đây (mọi đường gọi muộn đều qua hàm này)
	if player.Parent ~= Players or ds[player] ~= s then
		return
	end
	if s.dangChay ~= d or d.bomTT ~= "goi" then
		return
	end
	d.bomTT = "bom"
	s.dangChay = nil -- bỏ đơn ra TRƯỚC khi trả tiền bù
	s.choDu = 0
	s.bomTruoc, s.codKeTuBom = true, 0
	local bu = math.max(100, lamTron100(d.uocTinh * C.BOM_BU))
	local ten = d.mon.icon .. " " .. d.mon.ten
	local cau = C.TINH_HUONG_BOM[d.th or "KhongNghe"].cau
	EconomyService.CongTien(player, bu, SoThuNhap.CatLyDo("Bù bom hàng: " .. d.mon.ten)) -- Sửa 11/12 (soát lại): lý do ≤ 64 byte
	thongKe(player, "BiBom", 1)
	local an = d.loai == "A"
	local thuong = if an then 0 else math.max(100, lamTron100(d.uocTinh * C.BOM_TRA_THEM))
	SoThuNhap.GhiBom(player, {
		ten = ten, tu = if d.quan.ten ~= "" then d.quan.ten else d.quan.diaChi, den = d.nha.diaChi, tong = bu,
		dong = { "💣 Khách bom hàng: " .. cau, string.format("App bù 30%% tiền công: %s", DonVi.DinhDangTien(bu)),
			if an then "Đồ ăn: shipper ăn luôn cho đỡ phí 🍜" else "Có thể mang trả quán trong 3 phút: +20%" },
		thuHo = 0, nhanXet = cau,
	})
	if an then
		boHangTay(player)
		if OrderService.KhiBomAn then -- 4.5 (#128): ăn luôn cho đỡ phí → hồi năng lượng
			OrderService.KhiBomAn(player)
		end
	else
		d.trangThai = "traHang"
		s.traHang = { d = d, hetHan = os.clock() + C.BOM_TRA_GIAY, thuong = thuong }
	end
	gui(player, "BiBom", d.id, { tien = bu, an = an, traVe = not an, thuong = thuong, giay = C.BOM_TRA_GIAY, cau = cau })
	task.defer(SoThuNhap.Gui, player)
end

local function boTraHang(player: Player, s: TrangThai, ly: string)
	local t = s.traHang
	if not t then
		return
	end
	s.traHang = nil
	s.choDu = 0
	boHangTay(player)
	gui(player, ly, t.d.id)
end

-- ===================== XỬ LÝ YÊU CẦU CỦA CLIENT =====================
local function xuLy(player: Player, lenh: any, a: any)
	if not RemoteGuard.LaChuoi(lenh, 12) then
		return
	end
	local s = tt(player)
	if lenh == "Nghi" then
		if RemoteGuard.LaBoolean(a) then
			s.nghi = a
			s.choDu = 0
			if a and s.moi then -- chuyển sang nghỉ: rút đơn đang nổ, không tính bỏ qua
				gui(player, "Rut", s.moi.id)
				s.moi = nil
			end
		end
		return
	elseif lenh == "NgoCut" then
		-- 4.4 (#127): client báo đã đi tới cuối ngõ cụt. Server kiểm tra vị trí rồi đánh dấu vĩnh viễn; nếu đơn đang
		-- giao bị app dẫn nhầm vào đúng ngõ này thì cộng bù thời gian (1 lần / đơn)
		if not RemoteGuard.LaChuoi(a, 4) then
			return
		end
		local n = NgoCut.TheoMa[a]
		local p = viTri2(player)
		-- Sửa 13/12 (🟠4 mới): client gửi khi còn cách cuối ngõ ~dai/3 + 8 studs (NgoCut.OCuoiNgo tỉ lệ 2/3),
		-- ngõ dài ~214 studs là ~79 studs > 70 cũ → server từ chối. Nhận theo độ dài từng ngõ, cộng dư cho độ trễ mạng.
		if not n or not p or (p - n.cuoi).Magnitude > math.max(C.NGO_CUT_KC_KIEM, n.dai / 3 + 30) then
			return
		end
		local hs = DuLieuNguoiChoi.LayHoSo(player)
		if hs and hs.SoTay then
			hs.SoTay.NgoCut = hs.SoTay.NgoCut or {}
			if not hs.SoTay.NgoCut[a] then
				hs.SoTay.NgoCut[a] = true
				capNhatAttrNgo(player)
				local dem = 0
				for _ in hs.SoTay.NgoCut do
					dem += 1
				end
				gui(player, "NgoMoi", a, { ten = n.ten, so = dem, tong = NgoCut.TONG })
				hs.SoTay.HuyHieu = hs.SoTay.HuyHieu or {}
				if dem >= NgoCut.TONG and not hs.SoTay.HuyHieu[NgoCut.HUY_HIEU] then
					hs.SoTay.HuyHieu[NgoCut.HUY_HIEU] = os.time()
					gui(player, "HuyHieu", NgoCut.HUY_HIEU, NgoCut.TEN_HUY_HIEU)
					print(string.format("[NgoCut] %s (%d) đạt huy hiệu %s", player.Name, player.UserId, NgoCut.HUY_HIEU))
				end
			end
		end
		local d = s.dangChay
		if d and d.bayNgo == a and not d.buNgo and d.trangThai == "diGiao" then
			local vNgo = TimDuong.TocDoDoan(n.doan)
			local bu = math.clamp(math.floor(n.dai * 4 / 3 / vNgo + 12 + 0.5), C.NGO_CUT_BU_TU, C.NGO_CUT_BU_DEN)
			d.buNgo = bu
			d.tgChoPhep += bu
			s.donTuNgo = 0
			gui(player, "BuNgo", d.id, { giay = bu, tgChoPhep = d.tgChoPhep, ten = n.ten })
		end
		return
	elseif lenh == "GoiThu" then
		if laDev(player) and XeService.DangLai(player) and not s.dangChay then
			if not noDon(player) then
				gui(player, "Loi", "", "Không tạo được đơn ở chỗ này, thử chạy ra phố khác")
			end
		end
		return
	elseif lenh == "ChoXem" or lenh == "ChoMoi" then -- Chợ đơn (#97): xin danh sách / làm mới
		local bayGio = os.clock()
		if lenh == "ChoMoi" then
			if bayGio < s.choMoiDen then
				gui(player, "Loi", "", string.format("Đợi %d giây nữa mới làm mới được", math.ceil(s.choMoiDen - bayGio)))
				return
			end
			s.choMoiDen = bayGio + C.CHO_LAM_MOI
		elseif bayGio < s.choXemDen then
			return
		end
		s.choXemDen = bayGio + C.CHO_XEM_CACH
		napCho(player, s, lenh == "ChoMoi")
		return
	end
	if not RemoteGuard.LaMa(a) then
		return
	end
	if lenh == "Nhan" then
		local d = s.moi
		if d and d.id == a and os.clock() <= d.hetHan + 1 then
			s.moi = nil
			-- Sửa 13/12 (🟡): quãng tới quán tính lúc đơn nổ, nhưng đồng hồ "lấy hàng nhanh bất thường" tính từ lúc nhận →
			-- chạy về phía quán trong 15 giây chờ rồi mới nhận là bị báo oan "Chưa tới đúng quán". Đo lại từ chỗ đang đứng
			-- (chỉ dùng cho phép kiểm này; thời gian cho phép giữ nguyên như lúc nổ đơn).
			local hN = hrp(player)
			if hN then
				local lvN = hN.CFrame.LookVector
				local kqN = TimDuong.Tim(Vector2.new(hN.Position.X, hN.Position.Z), d.quan.ra, Vector2.new(lvN.X, lvN.Z))
				if kqN then
					d.quangToiQuan = math.min(d.quangToiQuan, kqN.dai)
				end
			end
			d.trangThai, d.tNhan = "toiQuan", os.clock()
			s.chuoi = if d.thuongChuoi then 0 else s.chuoi + 1
			s.dangChay = d
			SoThuNhap.GhiDonNo(player, true) -- tỉ lệ nhận đơn (#92), chỉ để xem
			gui(player, "DaNhan", d.id, if d.thuongChuoi then C.CHUOI_DU else s.chuoi)
		end
	elseif lenh == "NhanCho" then -- nhận 1 đơn trong Chợ đơn (#97)
		local d0 = s.dangChay
		if d0 then
			if d0.id ~= a then
				gui(player, "Loi", "", "Đang chạy 1 đơn: giao xong mới nhận thêm")
			end
			return
		end
		if os.clock() < s.khoaDen then
			gui(player, "Loi", "", string.format("Vừa hủy đơn · %d giây nữa mới nhận đơn mới", math.ceil(s.khoaDen - os.clock())))
			return
		end
		if not XeService.DangLai(player) then -- chỉ đường, đếm giờ, vạch an toàn chạy theo xe
			gui(player, "Loi", "", "Lên xe trước rồi mới nhận đơn")
			return
		end
		if s.traHang then
			gui(player, "Loi", "", "Đang mang hàng trả về quán: trả xong hoặc bấm \"Thôi, không trả\" trước")
			return
		end
		local vt: number? = nil
		for i, c in s.cho do
			if c.id == a then
				vt = i
				break
			end
		end
		local d = if vt then s.cho[vt] else nil
		if not vt or not d or os.clock() > d.hetHan then
			gui(player, "Loi", "", "Đơn này vừa hết hạn")
			guiCho(player, s)
			return
		end
		-- Sửa 13/12 (🟡): danh sách chợ tạo theo xe lúc đó; đổi xe ở gara rồi mới nhận thì kiểm lại cấp xe
		-- và tính thời gian theo xe đang đi (trước đây lách được luật cấp xe / thời gian)
		local xeNay = mauXe(player)
		if (C.XE_TOI_THIEU[d.loai] or 1) > math.clamp(xeNay.cap or 1, 1, 3) then
			gui(player, "Loi", "", "Xe đang đi không chở được đơn này")
			return
		end
		d.vXe = DonVi.KmhSangStudsGiay(xeNay.maxKmh or 29)
		;(d :: any).lach = xeNay.lach or 1 -- Don chưa khai báo trường lach (đọc kiểu này ở dòng tính tgChoPhep bên dưới)
		table.remove(s.cho, vt)
		-- người chơi có thể đã đi xa từ lúc đơn vào chợ: tính lại quãng tới quán + thời gian cho phép từ chỗ đang đứng
		local h = hrp(player)
		if h then
			local lv = h.CFrame.LookVector
			local kq = TimDuong.Tim(Vector2.new(h.Position.X, h.Position.Z), d.quan.ra, Vector2.new(lv.X, lv.Z))
			if kq then
				d.quangToiQuan = kq.dai
				d.tgChoPhep = (thoiGianHopLe(kq.diem, d.vXe, (d :: any).lach) + d.tgGiao) * C.HE_SO_THOI_GIAN + C.CONG_THEM_GIAY + C.THEM_GIAY_DI_BO
			end
		end
		if s.moi then -- đang có đơn nổ: rút đi, không tính bỏ qua
			gui(player, "Rut", s.moi.id)
			s.moi = nil
		end
		s.choDu = 0
		d.trangThai, d.tNhan = "toiQuan", os.clock()
		s.dangChay = d -- chuỗi giữ nguyên: đơn chợ không cộng, không làm mất chuỗi
		gui(player, "DaNhanCho", goiChoClient(d, -1))
	elseif lenh == "BoQua" then
		local d = s.moi
		if d and d.id == a then
			s.moi = nil
			s.chuoi = 0 -- #92: bỏ qua chỉ mất chuỗi
			s.choDu = 0
			SoThuNhap.GhiDonNo(player, false)
		end
	elseif lenh == "Huy" then
		local d = s.dangChay
		if d and d.id == a then
			s.dangChay = nil
			s.chuoi = 0
			s.khoaDen = os.clock() + C.KHOA_SAU_HUY -- #92: 60 giây không có đơn mới
			gui(player, "DaHuy", d.id)
		end
	elseif lenh == "LayHang" then
		local d = s.dangChay
		if not d or d.id ~= a or d.trangThai ~= "toiQuan" then
			return
		end
		local dung, ly = dungTruocCua(player, d.quan)
		if not dung then
			gui(player, "Loi", d.id, ly)
			return
		end
		local toiThieu = d.quangToiQuan / (d.vXe * C.NHANH_TOI_DA) - 2
		if os.clock() - d.tNhan < toiThieu then
			warn(string.format("[OrderService] %s lấy hàng nhanh bất thường (%.1f s < %.1f s)", player.Name, os.clock() - d.tNhan, toiThieu))
			gui(player, "Loi", d.id, "Chưa tới đúng quán")
			return
		end
		d.trangThai, d.tLay = "diGiao", os.clock()
		d.vach = C.SO_VACH
		-- 4.8 (#134): hàng 💥 dễ vỡ + có dây chằng → 4 vạch an toàn (trừ 1 lượt dây chằng lúc giao xong)
		local ds_ = OrderService.DoShipper
		d.dayChang = d.coVach and table.find(d.dacTinh, "vo") ~= nil and ds_ ~= nil and ds_.Co(player, "DayChang")
		if d.dayChang then
			d.vach = C.SO_VACH_DAY_CHANG
		end
		s.pPrev, s.tPrev, s.vMau = nil, nil, nil -- Sửa 13/12 (🔴B)
		gui(player, "DaLay", d.id, if d.coVach then d.vach else -1)
		capNhatHangTay(player, s) -- ôm hàng ngay
	elseif lenh == "GiaoHang" then
		local d = s.dangChay
		if not d or d.id ~= a or d.trangThai ~= "diGiao" then
			return
		end
		local dung, ly = dungTruocCua(player, d.nha)
		if not dung then
			gui(player, "Loi", d.id, ly)
			return
		end
		if d.bomTT == nil then -- phòng khi chưa kịp "gọi báo khách" (vd dịch chuyển thẳng tới cửa)
			quyetDinhBom(player, s, d)
		end
		if d.bomTT ~= "khong" then
			gui(player, "Loi", d.id, "Khách chưa ra nhận: gọi lại hoặc báo bom")
			return
		end
		local toiThieu = d.quangGiao / (d.vXe * C.NHANH_TOI_DA) - 2
		if os.clock() - d.tLay < toiThieu then
			warn(string.format("[OrderService] %s giao nhanh bất thường (%.1f s < %.1f s)", player.Name, os.clock() - d.tLay, toiThieu))
			gui(player, "Loi", d.id, "Chưa tới đúng nơi giao")
			return
		end
		-- 3.13 (#123): tối đa 3 đơn giao xong mỗi phút (chạy thật không thể nhanh hơn)
		if not GiamSat.DuocGiaoDon(player) then
			gui(player, "Loi", d.id, "Giao đơn nhanh bất thường · chờ một chút rồi gọi cửa lại")
			return
		end
		s.dangChay = nil -- bỏ đơn ra TRƯỚC khi trả tiền: bấm 2 lần cũng chỉ trả 1 lần
		s.choDu = 0
		boHangTay(player) -- trao hàng cho khách
		local bien = traTien(player, s, d)
		gui(player, "DaGiao", d.id, bien)
	elseif lenh == "GoiLai" then -- bom hàng (#103): gọi lại cho khách không nghe máy
		local d = s.dangChay
		if not d or d.id ~= a or d.bomTT ~= "goi" or d.dangGoi or d.luotGoiLai <= 0 or not C.TINH_HUONG_BOM[d.th].cuu then
			return
		end
		d.luotGoiLai -= 1
		d.dangGoi = true
		gui(player, "DangGoiLai", d.id, d.luotGoiLai)
		task.delay(C.BOM_GOI_LAI_GIAY, ketQuaGoi, player, s, d, C.BOM_GOI_LAI_NGHE)
	elseif lenh == "BaoBom" then -- chỉ chốt được khi server đã xác định khách có dấu hiệu bom
		local d = s.dangChay
		if d and d.id == a and d.bomTT == "goi" then
			chotBom(player, s, d)
		end
	elseif lenh == "TraHang" then -- mang hàng bị bom trả về quán (#103)
		local t = s.traHang
		if not t or t.d.id ~= a then
			return
		end
		if os.clock() > t.hetHan then
			boTraHang(player, s, "HetTraHang")
			return
		end
		local dung, ly = dungTruocCua(player, t.d.quan)
		if not dung then
			gui(player, "Loi", a, ly)
			return
		end
		-- Sửa 11/12 (soát lại): lý do cũ "Trả hàng về quán: <tên món>" vượt 64 byte với món tên dài → CongTien trả false
		-- mà client vẫn báo đã nhận. Dùng mã ngắn "TraHang" (tên hiển thị ở SoThuNhap) và chỉ báo khi cộng tiền thành công;
		-- cộng hụt thì giữ nguyên lượt trả hàng để người chơi thử lại.
		s.traHang = nil
		if not EconomyService.CongTien(player, t.thuong, "TraHang") then
			s.traHang = t
			gui(player, "Loi", a, "Chưa nhận được tiền trả hàng · thử gọi cửa lại")
			return
		end
		s.choDu = 0
		boHangTay(player)
		thongKe(player, "TraHang", 1)
		gui(player, "DaTraHang", a, t.thuong)
		task.defer(SoThuNhap.Gui, player)
	elseif lenh == "BoTraHang" then
		local t = s.traHang
		if t and t.d.id == a then
			boTraHang(player, s, "BoTraHang")
		end
	end
end

-- ===================== VÒNG LẶP: NỔ ĐƠN, HẾT GIỜ =====================
local function vongNoDon()
	while true do
		task.wait(0.5)
		local bayGio = os.clock()
		for player, s in ds do
			if player.Parent ~= Players then
				continue
			end
			if s.traHang and bayGio > s.traHang.hetHan then -- hết 3 phút mang trả hàng: app tự thu hồi (#103)
				boTraHang(player, s, "HetTraHang")
			end
			local dc = s.dangChay
			if dc and dc.bomTT == "goi" and not dc.dangGoi and bayGio - (dc.tBatDauGoi or bayGio) > C.BOM_CHO_TOI_DA then
				chotBom(player, s, dc) -- bỏ mặc cuộc gọi quá lâu: tự chốt bom để đi tiếp
			end
			local d = s.moi
			if d then
				if bayGio > d.hetHan then -- hết 15 giây: tự bỏ qua, mất chuỗi (#92)
					s.moi = nil
					s.chuoi = 0
					s.choDu = 0
					SoThuNhap.GhiDonNo(player, false)
					gui(player, "HetGio", d.id)
				elseif not XeService.DangLai(player) or s.nghi then -- xuống xe / nghỉ: rút đơn, không tính bỏ qua
					s.moi = nil
					gui(player, "Rut", d.id)
				end
			elseif duDieuKien(player, s) then
				s.choDu += 0.5
				if s.choDu >= s.canCho then
					s.choDu = 0
					s.canCho = C.CHO_NO_TU + math.random() * (C.CHO_NO_DEN - C.CHO_NO_TU)
					task.spawn(noDon, player) -- chạy riêng: taoDon nhường khung hình, không chặn vòng lặp chung
				end
			else
				s.choDu = 0
			end
		end
	end
end

-- ===================== VẠCH AN TOÀN (💥💧🐔) =====================
-- Server đọc vận tốc xe (nhân vật đang ngồi) ~5 lần / giây: giảm tốc quá mạnh khi đang chạy nhanh (phanh gấp, đâm)
-- hoặc vận tốc dọc đổi đột ngột (leo vỉa hè, ổ gà — chỉ 💧) thì mất 1 vạch. Không tin client tự báo.
local function vongVach()
	local tich = 0
	RunService.Heartbeat:Connect(function(dt: number)
		tich += dt
		if tich < 0.2 then
			return
		end
		local buoc = tich
		tich = 0
		for player, s in ds do
			capNhatHangTay(player, s) -- 3.8: lên xe thì hàng vào thùng, xuống xe thì ôm trên tay
			capNhatHangXe(player, s) -- 5.5: đang lái thì món hiện trên xe (treo móc / buộc nóc thùng)
			local dg = s.dangChay
			if dg and dg.trangThai == "diGiao" and dg.bomTT == nil then -- #103: còn ~33 m thì app gọi báo khách
				local p = viTri2(player)
				if p then
					local kc = (p - dg.nha.cua).Magnitude
					if dg.nha.chan then
						kc = math.min(kc, (p - dg.nha.chan).Magnitude)
					end
					if kc < C.KC_BAO_KHACH then
						quyetDinhBom(player, s, dg)
					end
				end
			end
			local d = s.dangChay
			if not d or d.trangThai ~= "diGiao" or not d.coVach or d.vach <= 0 then
				s.pPrev, s.tPrev, s.vMau = nil, nil, nil -- Sửa 13/12 (🔴B)
				continue
			end
			local h = hrp(player)
			-- Sửa 13/12 (🔴B): chỉ đo khi đang ngồi xe (đúng thiết kế "vận tốc xe"); đi bộ lên cầu thang / nhảy không tính
			if not h or not XeService.DangLai(player) then
				s.pPrev, s.tPrev, s.vMau = nil, nil, nil
				continue
			end
			-- Sửa 13/12 (🔴B): KHÔNG đọc h.AssemblyLinearVelocity. Client/LaiThuXe dời xe bằng CFrame và đặt vận tốc về 0 mỗi
			-- khung hình, nhân vật do máy người chơi sở hữu nên server luôn đọc ≈ 0 → trước đây vạch không bao giờ mất khi lái.
			-- Server tự tính vận tốc từ vị trí HumanoidRootPart (5 lần / giây), giữ 4 mẫu gần nhất.
			local p, bayGio = h.Position, os.clock()
			local pTruoc, tTruoc = s.pPrev, s.tPrev
			s.pPrev, s.tPrev = p, bayGio
			if not pTruoc or not tTruoc or bayGio - tTruoc < 0.05 then
				continue
			end
			local dtMau = bayGio - tTruoc
			local dich = p - pTruoc
			if dich.Magnitude > C.VACH_DICH_CHUYEN or dtMau > 1 then
				s.vMau = nil -- dịch chuyển tức thời (hồi sinh, game đưa đi) hoặc server khựng lâu: đo lại từ đầu
				continue
			end
			local mau = s.vMau or {}
			s.vMau = mau
			table.insert(mau, { v = dich / dtMau, dt = dtMau })
			if #mau > 4 then
				table.remove(mau, 1)
			end
			if #mau < 4 or bayGio < s.vachNghiDen then
				continue
			end
			-- mau[1..4]: 4 vận tốc trung bình liên tiếp (~0,2 giây mỗi mẫu). Xét cú giảm tốc từ mẫu 1 tới mẫu 3 (~0,4 giây),
			-- mẫu 4 dùng để loại "gói vị trí dồn" khi mạng lag: vị trí đứng im 1 nhịp rồi nhảy bù → mẫu 3 ≈ 0 nhưng mẫu 4
			-- vọt cao hơn hẳn mẫu 1. Đâm / phanh gấp thật thì mẫu 4 vẫn thấp.
			local function ngang(x: Vector3): number
				return Vector3.new(x.X, 0, x.Z).Magnitude
			end
			local v1, v2, v3, v4 = ngang(mau[1].v), ngang(mau[2].v), ngang(mau[3].v), ngang(mau[4].v)
			local khoang = (mau[1].dt + mau[3].dt) / 2 + mau[2].dt -- giây giữa tâm mẫu 1 và tâm mẫu 3
			local giamToc = (v1 - v3) / khoang
			local khongDon = v4 <= v1 * 1.15 + 2 -- không phải gói dồn
			local doDo = table.find(d.dacTinh, "do") ~= nil
			local nay = math.max(math.abs(mau[2].v.Y - mau[1].v.Y), math.abs(mau[3].v.Y - mau[2].v.Y))
			local matVach = (giamToc > C.VACH_GIAM_TOC and v1 > DonVi.KmhSangStudsGiay(C.VACH_TOC_DO_TU) and v2 <= v1 * 1.1 and khongDon)
				or (doDo and nay > C.VACH_NAY and v1 > 4 and khongDon)
			if matVach then
				d.vach -= 1
				s.vachNghiDen = os.clock() + C.VACH_NGHI
				s.vMau = nil -- không tính 1 cú 2 lần
				gui(player, "Vach", d.id, d.vach)
			end
		end
	end)
end

-- ===================== KHỞI ĐỘNG =====================
function OrderService.BatDau()
	RemoteGuard.KetNoi(remoteYeuCau, { ten = "DonYeuCau", soLan = 20, trongGiay = 5 }, xuLy)
	local function vao(player: Player)
		tt(player)
		-- 4.4 (#127): gửi danh sách ngõ cụt đã biết (bản đồ to ghim ⛔, client không tự báo dẫn nhầm ngõ đã biết)
		task.spawn(function()
			if DuLieuNguoiChoi.ChoSanSang(player, 90) then
				capNhatAttrNgo(player)
			end
		end)
	end
	Players.PlayerAdded:Connect(vao)
	for _, player in Players:GetPlayers() do
		vao(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		boHangTay(player)
		boHangXe(player)
		ds[player] = nil
	end)
	task.spawn(vongNoDon)
	vongVach()
	-- CHỈ TRONG STUDIO: công cụ thử cho Claude / chủ dự án (thanh lệnh Studio không đọc được biến trong module này)
	--   _KiemTraDon:Invoke("Xem", userId)  → trạng thái đơn
	--   _KiemTraDon:Invoke("DuaVe", userId) → dời quán + nơi giao của đơn đang chạy về chỗ người chơi đứng (thử trọn vòng)
	--   _KiemTraDon:Invoke("DuaVeQuan", userId) → chỉ dời quán (thử giao lên tầng với phòng thật)
	--   _KiemTraDon:Invoke("EpLenTang", userId) → đơn kế tiếp giao lên phòng trên tầng nhà tập thể
	--   _KiemTraDon:Invoke("EpBom", userId, "KhongNghe" | "DangXuong" | "DoiY" | "VangNha" | "KhongDat") → đơn đang / sắp chạy bị bom
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_KiemTraDon"
		bf.OnInvoke = function(lenh: string, userId: number, a2: any?): any
			local player = Players:GetPlayerByUserId(userId)
			local s = player and ds[player]
			if not player or not s then
				return "không có người chơi"
			end
			local d = s.dangChay
			if lenh == "EpBom" then
				epBom = if typeof(a2) == "string" and C.TINH_HUONG_BOM[a2] then a2 else "KhongNghe"
				return "đơn thu hộ kế tiếp bị bom: " .. epBom
			end
			if lenh == "EpNgoCut" then
				local ma = if typeof(a2) == "string" and NgoCut.TheoMa[a2] then a2 else "C2"
				epNgoCut = ma
				local n = NgoCut.TheoMa[ma]
				return string.format("đơn kế tiếp (phím O) lấy hàng tại chỗ, giao bên kia %s · đầu ngõ (%.0f, %.0f)", n.ten, n.dau.X, n.dau.Y)
			end
			if lenh == "QuenNgoCut" then -- xóa các ngõ đã biết (để thử lại)
				local hs = DuLieuNguoiChoi.LayHoSo(player)
				if hs and hs.SoTay then
					hs.SoTay.NgoCut = {}
					if hs.SoTay.HuyHieu then
						hs.SoTay.HuyHieu[NgoCut.HUY_HIEU] = nil
					end
				end
				capNhatAttrNgo(player)
				return "đã quên hết ngõ cụt"
			end
			if lenh == "EpLenTang" then
				epLenTang = true
				return string.format("đơn kế tiếp lên tầng (%d phòng)", #PHONG)
			end
			if lenh == "DuaVeQuan" and d then
				local p = viTri2(player)
				if p then
					d.quan = { mat = p, ra = p, cua = p, trong = p + Vector2.new(0, 4), diaChi = d.quan.diaChi, ten = d.quan.ten }
					d.quangToiQuan = 0
				end
			end
			if lenh == "DuaVe" and d then
				local p = viTri2(player)
				if p then
					d.quan = { mat = p, ra = p, cua = p, trong = p + Vector2.new(0, 4), diaChi = d.quan.diaChi, ten = d.quan.ten }
					d.nha = { mat = p, ra = p, cua = p, trong = p + Vector2.new(0, 4), diaChi = d.nha.diaChi, ten = d.nha.ten }
					d.quangToiQuan, d.quangGiao = 0, 0
				end
			end
			return string.format("nghi=%s chuoi=%d khoa=%.0fs moi=%s dangChay=%s %s vach=%s", tostring(s.nghi), s.chuoi,
				math.max(0, s.khoaDen - os.clock()), tostring(s.moi and s.moi.id), tostring(d and d.id),
				tostring(d and d.trangThai), tostring(d and d.vach))
				.. (if d and d.nha.tang then string.format(" phong=%s tang=%d y=%.1f cua=%s chan=%s", d.nha.phong, d.nha.tang, d.nha.y,
					tostring(d.nha.cua), tostring(d.nha.chan)) else "")
		end
		bf.Parent = ServerStorage
	end
end

-- 3.11 (#113): người chơi đang bận đơn (đang chạy đơn hoặc đang mang hàng trả quán) — cửa hàng xe / gara kiểm tra
-- 4.7 (#132): bị thủng xăm lúc đang chạy đơn → cộng thêm thời gian cho phép (1 lần mỗi đơn)
function OrderService.CongBuThungXam(player: Player, giay: number)
	local st = ds[player]
	local d = st and st.dangChay
	if not d or (d :: any).buThung then
		return
	end
	;(d :: any).buThung = giay
	d.tgChoPhep += giay
	gui(player, "BuThung", d.id, { giay = giay, tgChoPhep = d.tgChoPhep })
end

-- 4.10 (#138): bị CSGT dừng kiểm tra mà đi đúng luật → đơn đang chạy được cộng bù đúng số giây bị dừng (D4.4)
function OrderService.CongBuCSGT(player: Player, giay: number)
	local st = ds[player]
	if not st or giay <= 0 then
		return
	end
	local d = st.dangChay
	if d then
		d.tgChoPhep += giay
		gui(player, "BuThung", d.id, { giay = giay, tgChoPhep = d.tgChoPhep, lyDo = "CSGT" })
		return
	end
	-- Sửa 13/12 (🟠3 mới): đang mang hàng bị bom trả về quán (hạn 3 phút) mà bị CSGT kiểm tra đúng luật → cũng cộng bù
	-- (trước đây không cộng nhưng biên bản vẫn báo "đơn được cộng bù" vì CoDon tính cả traHang).
	-- Client/LaiThuXe nhận "BuThung" như đơn thường: d.tgChoPhep = tgChoPhep (đếm từ lúc bị bom).
	local t = st.traHang
	if t then
		t.hetHan += giay
		t.tgChoPhep = (t.tgChoPhep or C.BOM_TRA_GIAY) + giay
		gui(player, "BuThung", t.d.id, { giay = giay, tgChoPhep = t.tgChoPhep, lyDo = "CSGT" })
	end
end

function OrderService.CoDon(player: Player): boolean
	local s = ds[player]
	return s ~= nil and (s.dangChay ~= nil or s.traHang ~= nil)
end

-- 5.6 Phần 5b (#154): đơn đang chạy CHƯA lấy hàng → cửa quán phải tới lấy (GuiXeCho: vào chợ lấy đơn thì gửi xe miễn phí)
function OrderService.QuanDangLay(player: Player): Vector2?
	local s = ds[player]
	local d = s and s.dangChay
	if d and d.trangThai ~= "diGiao" and d.trangThai ~= "traHang" then
		return d.quan.cua
	end
	return nil
end

-- 4.5 (#128): vị trí cửa quán / điểm (NangLuong vẽ nút "Ăn tại quán", "Mua đồ")
function OrderService.ViTriDiem(i: number): ViTri?
	return DIEM[i]
end
OrderService.KhiBomAn = nil :: ((Player) -> ())?
-- 5.3 NhiemVuService gắn: gọi (task.spawn) sau mỗi đơn giao xong ĐÃ cộng tiền, kèm bảng
--   { so, loai, cod, sao, nhanh, dacSan, conNong, nguyenVen, tang } (chỉ để đếm nhiệm vụ, không đổi tiền)
OrderService.KhiGiaoXong = nil :: ((Player, { [string]: any }) -> ())?
-- 4.8 (#134) DoShipperService gắn: Co(player, "TuiNhiet" | "DayChang") còn lượt không · Dung(player, ma) trừ 1 lượt
OrderService.DoShipper = nil :: { Co: (Player, string) -> boolean, Dung: (Player, string) -> () }?

-- cho bài tự kiểm tra trong Studio
OrderService._taoDon = taoDon
OrderService._thoiGianHopLe = thoiGianHopLe
OrderService.SO_NHA = #NHA
OrderService.SO_PHONG = #PHONG

return OrderService
