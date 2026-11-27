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
--
-- Remote (server tự tạo trong ReplicatedStorage/Remotes):
--   DonYeuCau (client → server): ("Nghi", bool) · ("Nhan", id) · ("BoQua", id) · ("Huy", id) · ("LayHang", id)
--                                ("GiaoHang", id) · ("GoiThu") chỉ Studio / chủ game
--   DonThongBao (server → client, chỉ hiển thị): ("No", don) · ("HetGio", id) · ("Rut", id) · ("DaNhan", id, chuoi)
--                                ("DaHuy", id) · ("DaLay", id, vach) · ("Vach", id, vach) · ("DaGiao", id, bienNhan) · ("Loi", id, chu)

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
local Nha = require(Shared:WaitForChild("NhaKhu1") :: ModuleScript) :: any
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local C = require(ServerModules:WaitForChild("CauHinhDon") :: ModuleScript) :: any
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard") :: ModuleScript) :: any
local EconomyService = require(ServerModules:WaitForChild("EconomyService") :: ModuleScript) :: any
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi") :: ModuleScript) :: any
local XeService = require(ServerModules:WaitForChild("XeService") :: ModuleScript) :: any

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
type ViTri = { mat: Vector2, ra: Vector2, diaChi: string, ten: string }

local function tenGon(s: string): string
	return s:match("^(.-)%s*%(") or s
end
local function diem(i: number): ViTri
	local d = DiemKhu1.diem[i]
	local mat = Vector2.new(d[6], d[7])
	return { mat = mat, ra = mat + Vector2.new(d[8], d[9]) * 8, diaChi = d[12] or "", ten = tenGon(d[3]) }
end
local DIEM: { [number]: ViTri } = {}
for i in DiemKhu1.diem do
	DIEM[i] = diem(i)
end
local TRUONG = { 65, 66, 67, 68, 69, 70, 71, 72 }
local BENH_VIEN = { 73, 74 }

-- nhà khách: nhà có số nhà, mặt tiền ra phố, nhà thấp (giống bản đơn thử). Điểm đứng trước cửa cách tường 6 studs.
local NHA: { ViTri } = {}
for _, h in Nha.nha do
	if h[8] ~= "" and h[9] ~= 0 and h[10] ~= 0 and h[7] <= 2 then
		local g = h[5]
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
		local mat = Vector2.new(h[1], h[2]) + u * dd
		table.insert(NHA, { mat = mat, ra = mat + u * 6, diaChi = string.format("Số %s %s", h[8], BanDo.ten[h[9]] or ""), ten = "" })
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
local function laDev(player: Player): boolean
	return RunService:IsStudio() or (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId)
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
local function thoiGianHopLe(diemTuyen: { any }, vXe: number): number
	local t = 0
	for k = 1, #diemTuyen - 1 do
		local a, b = diemTuyen[k].p, diemTuyen[k + 1].p
		local L = (b - a).Magnitude
		if L > 0.01 then
			local doan = TimDuong.ChieuLenDuong((a + b) / 2)
			local gioiHan = (BanDo.doan[doan] and BanDo.doan[doan][6]) or 30
			t += L / math.max(math.min(vXe, DonVi.KmhSangStudsGiay(gioiHan)), 3)
		end
	end
	return t
end

-- ===================== TRẠNG THÁI TỪNG NGƯỜI =====================
type Don = { [string]: any }
type TrangThai = {
	nghi: boolean, choDu: number, canCho: number, chuoi: number, khoaDen: number,
	moi: Don?, dangChay: Don?, vPrev: Vector3?, vachNghiDen: number, dangTao: boolean,
}
local ds: { [Player]: TrangThai } = {}
local soDon = 0

local function tt(player: Player): TrangThai
	local s = ds[player]
	if not s then
		s = { nghi = false, choDu = 0, canCho = C.CHO_NO_TU + math.random() * (C.CHO_NO_DEN - C.CHO_NO_TU), chuoi = 0,
			khoaDen = 0, moi = nil, dangChay = nil, vPrev = nil, vachNghiDen = 0, dangTao = false }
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
local function nhaNgauNhien(goc: Vector2, tu: number, den: number, soLanThu: number): ViTri?
	for _ = 1, soLanThu do
		local h = NHA[math.random(1, #NHA)]
		local kc = (h.mat - goc).Magnitude
		if kc >= tu and kc <= den then
			return h
		end
	end
	return nil
end

local function taoDon(player: Player): Don?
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
	if typeof(mon.lay) == "string" then
		local nha = nhaNgauNhien(p, C.QUAN_GAN_TU, C.QUAN_GAN_DEN + 200, 60)
		if not nha then
			return nil
		end
		quan = { mat = nha.mat, ra = nha.ra, diaChi = nha.diaChi, ten = "Nhà khách" }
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
	if mon.giao == "truong" or mon.giao == "benhvien" then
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
		for _ = 1, 6 do
			local h2 = nhaNgauNhien(quan.ra, math.max(tu * 0.6, 60), den * 0.95, 80)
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
	local thuongChuoi = s.chuoi + 1 >= C.CHUOI_DU
	local uocTinh = goc * heSoTD * (if cod then C.PHU_PHI_COD else 1) * dacBiet * (if thuongChuoi then C.THUONG_CHUOI else 1)

	-- 5. thời gian cho phép (#78)
	local vXe = DonVi.KmhSangStudsGiay(xe.maxKmh or 29)
	local tgChoPhep = (thoiGianHopLe(tuyenToiQuan.diem, vXe) + thoiGianHopLe(tuyenGiao.diem, vXe)) * C.HE_SO_THOI_GIAN + C.CONG_THEM_GIAY

	soDon += 1
	local khach = C.TEN_KHACH[math.random(1, #C.TEN_KHACH)]
	return {
		id = "D" .. soDon, mon = mon, loai = mon.loai, dacTinh = dacTinh, coVach = coVach, coNongLanh = coNongLanh,
		quan = quan, nha = nhanV, khach = khach, nguoiNhan = nguoiNhan or khach, sao = sao, cod = cod,
		quangToiQuan = tuyenToiQuan.dai, quangGiao = tuyenGiao.dai, km = km, xa = xa, goc = goc,
		heSoTD = heSoTD, tenTD = tenTD, dacBiet = dacBiet, tenDacBiet = tenDacBiet, thuongChuoi = thuongChuoi,
		uocTinh = lamTron100(uocTinh), tgChoPhep = tgChoPhep, vXe = vXe, gioNo = gio,
		hetHan = os.clock() + C.HET_HAN_NO, trangThai = "moi", tNhan = 0, tLay = 0, vach = C.SO_VACH,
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
		dacTinh = icons, coVach = d.coVach, ghiChu = m.ghiChu, dacSan = m.dacSan,
		tenQuan = d.quan.ten, diaChiQuan = d.quan.diaChi, qx = d.quan.mat.X, qz = d.quan.mat.Y, qrx = d.quan.ra.X, qrz = d.quan.ra.Y,
		khach = d.khach, nguoiNhan = d.nguoiNhan, tenNoiNhan = d.nha.ten, diaChi = d.nha.diaChi,
		nx = d.nha.mat.X, nz = d.nha.mat.Y, nrx = d.nha.ra.X, nrz = d.nha.ra.Y,
		sao = d.sao, cod = d.cod, giaTri = m.giaTri, quangToiQuan = d.quangToiQuan, quangGiao = d.quangGiao,
		tienCong = d.uocTinh, tenTD = d.tenTD, heSoTD = d.heSoTD, tenDacBiet = d.tenDacBiet,
		chuoi = chuoiHienTai + 1, thuongChuoi = d.thuongChuoi, tgChoPhep = d.tgChoPhep, hetHan = C.HET_HAN_NO,
		gio = DongHo.DinhDang(d.gioNo), soVach = C.SO_VACH,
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
	s.moi = d
	gui(player, "No", goiChoClient(d, s.chuoi))
	return true
end

-- đủ điều kiện nhận đơn mới? (#91)
local function duDieuKien(player: Player, s: TrangThai): boolean
	return player:GetAttribute("DuLieuSanSang") == true and XeService.DangLai(player) and not s.nghi
		and s.dangChay == nil and os.clock() >= s.khoaDen and player:GetAttribute("HetXang") ~= true
end

local function dungCua(player: Player, vt: ViTri): boolean
	local p = viTri2(player)
	if not p then
		return false
	end
	return (p - vt.mat).Magnitude <= C.KC_TOI_CUA or (p - vt.ra).Magnitude <= C.KC_TOI_DUONG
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
	local hsDacTinh, tenDacTinh = 1.0, nil
	if d.coVach and d.vach <= 0 then
		hsDacTinh, tenDacTinh = C.HANG_HU, "Hàng bị hư ×" .. soVN(C.HANG_HU)
	elseif (d.coVach and d.vach > 0) or (d.coNongLanh and tiLe <= 1) then
		hsDacTinh, tenDacTinh = C.NGUYEN_VEN, (if d.coVach then "Còn nguyên vẹn ×" else "Còn nóng / mát ×") .. soVN(C.NGUYEN_VEN)
	end
	local hsTong = math.max(C.HE_SO_TOI_THIEU, hsGio * hsDacTinh)
	local bo = math.random() < C.TI_LE_BO
	local tong = d.goc * d.heSoTD * (if d.cod then C.PHU_PHI_COD else 1) * d.dacBiet * hsTong
		* (if d.thuongChuoi then C.THUONG_CHUOI else 1) * (if bo then C.KHACH_BO else 1)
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
	if d.thuongChuoi then table.insert(heSo, "🔥 Chuỗi " .. C.CHUOI_DU .. " đơn ×" .. soVN(C.THUONG_CHUOI)) end
	if bo then table.insert(heSo, "💝 Khách bo ×" .. soVN(C.KHACH_BO)) end
	table.insert(dong, table.concat(heSo, " · "))
	if d.cod then
		table.insert(dong, string.format("Thu hộ %s đã chuyển cho quán (không vào ví)", DonVi.DinhDangTien(d.mon.giaTri)))
	end
	table.insert(dong, string.format("Thời gian %s / cho phép %s", DonVi.DinhDangThoiGian(tg), DonVi.DinhDangThoiGian(d.tgChoPhep)))

	if EconomyService.CongTien(player, tong, "Giao đơn " .. d.id .. " " .. d.mon.ten) then
		local daGiao = player:GetAttribute("SoDonDaGiao")
		DuLieuNguoiChoi.DatSo(player, "SoDonDaGiao", (if typeof(daGiao) == "number" then daGiao else 0) + 1)
	end
	return { tong = tong, dong = dong, ten = d.mon.icon .. " " .. d.mon.ten }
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
	elseif lenh == "GoiThu" then
		if laDev(player) and XeService.DangLai(player) and not s.dangChay then
			if not noDon(player) then
				gui(player, "Loi", "", "Không tạo được đơn ở chỗ này, thử chạy ra phố khác")
			end
		end
		return
	end
	if not RemoteGuard.LaMa(a) then
		return
	end
	if lenh == "Nhan" then
		local d = s.moi
		if d and d.id == a and os.clock() <= d.hetHan + 1 then
			s.moi = nil
			d.trangThai, d.tNhan = "toiQuan", os.clock()
			s.chuoi = if d.thuongChuoi then 0 else s.chuoi + 1
			s.dangChay = d
			gui(player, "DaNhan", d.id, if d.thuongChuoi then C.CHUOI_DU else s.chuoi)
		end
	elseif lenh == "BoQua" then
		local d = s.moi
		if d and d.id == a then
			s.moi = nil
			s.chuoi = 0 -- #92: bỏ qua chỉ mất chuỗi
			s.choDu = 0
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
		if not dungCua(player, d.quan) then
			gui(player, "Loi", d.id, "Chưa tới đúng quán")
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
		s.vPrev = nil
		gui(player, "DaLay", d.id, if d.coVach then d.vach else -1)
	elseif lenh == "GiaoHang" then
		local d = s.dangChay
		if not d or d.id ~= a or d.trangThai ~= "diGiao" then
			return
		end
		if not dungCua(player, d.nha) then
			gui(player, "Loi", d.id, "Chưa tới đúng nơi giao")
			return
		end
		local toiThieu = d.quangGiao / (d.vXe * C.NHANH_TOI_DA) - 2
		if os.clock() - d.tLay < toiThieu then
			warn(string.format("[OrderService] %s giao nhanh bất thường (%.1f s < %.1f s)", player.Name, os.clock() - d.tLay, toiThieu))
			gui(player, "Loi", d.id, "Chưa tới đúng nơi giao")
			return
		end
		s.dangChay = nil -- bỏ đơn ra TRƯỚC khi trả tiền: bấm 2 lần cũng chỉ trả 1 lần
		s.choDu = 0
		local bien = traTien(player, s, d)
		gui(player, "DaGiao", d.id, bien)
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
			local d = s.moi
			if d then
				if bayGio > d.hetHan then -- hết 15 giây: tự bỏ qua, mất chuỗi (#92)
					s.moi = nil
					s.chuoi = 0
					s.choDu = 0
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
			local d = s.dangChay
			if not d or d.trangThai ~= "diGiao" or not d.coVach or d.vach <= 0 then
				s.vPrev = nil
				continue
			end
			local h = hrp(player)
			if not h then
				continue
			end
			local v = h.AssemblyLinearVelocity
			local vTruoc = s.vPrev
			s.vPrev = v
			if not vTruoc or os.clock() < s.vachNghiDen then
				continue
			end
			local ngangTruoc = Vector3.new(vTruoc.X, 0, vTruoc.Z).Magnitude
			local ngang = Vector3.new(v.X, 0, v.Z).Magnitude
			local giamToc = (ngangTruoc - ngang) / buoc
			local doDo = table.find(d.dacTinh, "do") ~= nil
			local nay = math.abs(v.Y - vTruoc.Y)
			local matVach = (giamToc > C.VACH_GIAM_TOC and ngangTruoc > DonVi.KmhSangStudsGiay(C.VACH_TOC_DO_TU))
				or (doDo and nay > C.VACH_NAY and ngangTruoc > 4)
			if matVach then
				d.vach -= 1
				s.vachNghiDen = os.clock() + C.VACH_NGHI
				gui(player, "Vach", d.id, d.vach)
			end
		end
	end)
end

-- ===================== KHỞI ĐỘNG =====================
function OrderService.BatDau()
	RemoteGuard.KetNoi(remoteYeuCau, { ten = "DonYeuCau", soLan = 20, trongGiay = 5 }, xuLy)
	Players.PlayerAdded:Connect(function(player)
		tt(player)
	end)
	for _, player in Players:GetPlayers() do
		tt(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		ds[player] = nil
	end)
	task.spawn(vongNoDon)
	vongVach()
	-- CHỈ TRONG STUDIO: công cụ thử cho Claude / chủ dự án (thanh lệnh Studio không đọc được biến trong module này)
	--   _KiemTraDon:Invoke("Xem", userId)  → trạng thái đơn
	--   _KiemTraDon:Invoke("DuaVe", userId) → dời quán + nơi giao của đơn đang chạy về chỗ người chơi đứng (thử trọn vòng)
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_KiemTraDon"
		bf.OnInvoke = function(lenh: string, userId: number): any
			local player = Players:GetPlayerByUserId(userId)
			local s = player and ds[player]
			if not player or not s then
				return "không có người chơi"
			end
			local d = s.dangChay
			if lenh == "DuaVe" and d then
				local p = viTri2(player)
				if p then
					d.quan = { mat = p, ra = p, diaChi = d.quan.diaChi, ten = d.quan.ten }
					d.nha = { mat = p, ra = p, diaChi = d.nha.diaChi, ten = d.nha.ten }
					d.quangToiQuan, d.quangGiao = 0, 0
				end
			end
			return string.format("nghi=%s chuoi=%d khoa=%.0fs moi=%s dangChay=%s %s vach=%s", tostring(s.nghi), s.chuoi,
				math.max(0, s.khoaDen - os.clock()), tostring(s.moi and s.moi.id), tostring(d and d.id),
				tostring(d and d.trangThai), tostring(d and d.vach))
		end
		bf.Parent = ServerStorage
	end
end

-- cho bài tự kiểm tra trong Studio
OrderService._taoDon = taoDon
OrderService._thoiGianHopLe = thoiGianHopLe
OrderService.SO_NHA = #NHA

return OrderService
