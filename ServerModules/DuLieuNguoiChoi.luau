--!strict
-- DuLieuNguoiChoi (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG
-- "Hồ sơ" của từng người chơi, lưu bằng ProfileStore (Giai đoạn 2, bước 2.1–2.5):
--   • Khóa phiên: tại một lúc chỉ 1 server được mở hồ sơ của 1 người → không nhân bản tiền / xe.
--   • Tự lưu định kỳ (ProfileStore lưu mỗi 5 phút), lưu khi người chơi thoát, lưu khi server tắt (BindToClose).
--   • Mỗi người 1 khóa riêng "NC_<UserId>" → 2 người chơi cùng lúc không bao giờ lẫn dữ liệu.
--   • Có số phiên bản dữ liệu (PhienBan) để sau này nâng cấp cấu trúc mà không mất dữ liệu cũ.
-- Tiền KHÔNG sửa trực tiếp ở đây: mọi cộng / trừ vẫn đi qua EconomyService; module này chỉ nạp số dư lúc vào
-- và chép số dư mới vào hồ sơ mỗi khi ví thay đổi.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerModules = script.Parent
local ProfileStore = require(ServerModules:WaitForChild("ProfileStore"))
local KinhNghiem = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("KinhNghiem")) -- 3.11: cấp shipper từ EXP
local BienSoLuat = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BienSo")) -- sửa 13/12: chặn số nhạy cảm / số đẹp khi phát biển miễn phí
local EconomyService = require(ServerModules:WaitForChild("EconomyService"))
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard"))

local DuLieuNguoiChoi = {}

-- ========== CẤU HÌNH ==========

local PHIEN_BAN_DU_LIEU = 1
-- Dữ liệu khi thử trong Studio để ở kho riêng, không lẫn với game thật (#81)
local TEN_KHO = if RunService:IsStudio() then "NguoiChoi_Studio_v1" else "NguoiChoi_v1"
-- 5.2: hồ sơ mới bắt đầu với 0đ; 20.000đ khởi đầu (#81) do Anh Mười dúi "tiền ăn sáng" ở phần hướng dẫn "Ngày đầu đi ship"
-- (ServerModules/NgayDauService, cộng qua EconomyService đúng 1 lần, bỏ qua hướng dẫn vẫn nhận) → tổng vẫn 20.000đ.
local TIEN_KHOI_DAU = 0
local XE_TANG_NGUOI_MOI = "ChienMaCuaBo" -- xe đạp gốc, miễn phí
local CHU_KY_DONG_HO = 10 -- giây: cộng dồn thời gian chơi online mỗi 10 giây
local KY_TRO_GIAY = 60 * 60 -- tiền trọ mỗi 60 phút chơi (#8)
local SO_GIAO_DICH_ROBUX_GIU = 200 -- giữ mã các giao dịch Robux gần nhất để không cộng trùng (Giai đoạn 7)

-- ========== CẤU TRÚC HỒ SƠ (phiên bản 1) ==========
-- Lưu ý của ProfileStore: chỉ dùng số, chuỗi, true/false và bảng; không lưu Instance, Vector3, Color3...;
-- không trộn bảng dạng danh sách với bảng dạng tên.

export type XeBanGhi = {
	Mau: string, -- mã mẫu xe, vd "ChienMaCuaBo", "LiDon"
	GiaMua: number, -- giá lúc mua (đ), dùng cho bán lại, cầm giấy tờ, phạt theo % giá xe
	DoBen: number, -- 0–100 (%)
	Km: number, -- km đã chạy
	Xang: number, -- 0–100 (%), xe điện thì là pin
	NguonGoc: string, -- "TangNguoiMoi" / "Mua" / "NhiemVu" / "Robux" / "ChoXeCu"
	BienSo: string, -- vd "29-SP 123.45"
	NgayCo: number, -- os.time() lúc có xe
	GiayTo: string, -- "BinhThuong" / "DangCam" / "TamGiu" (dùng ở bản 1.3)
	-- 3.11 (#113): xe điện đang sạc chậm ở gara (tính theo đồng hồ cá nhân TgChoi; nil = không sạc)
	SacGara: { bd: number, xangDau: number, them: number, tien: number }?,
	DaMacCa: boolean?, -- 3.11 phần 2: đã mặc cả ở Chợ xe cũ chưa (mỗi xe 1 lần)
	-- 3.12 (#122): đang đeo biển mua trong KhoBien thì BienSo = biển mua, còn biển ngẫu nhiên gốc cất ở đây (nil = đang đeo biển gốc)
	BienGoc: string?,
	ThungXam: boolean?, -- 4.7 (#132): xe đang thủng xăm (chỉ lết 10 km/h tới khi vá); lưu cả khi thoát game
}

export type HoSo = {
	PhienBan: number,
	Tien: number,
	EXP: number,
	CapShipper: number,
	BangLai: { A1: boolean, A: boolean },
	TongKm: number,
	SoDonDaGiao: number,
	CaiDat: {
		GaGioiHan: boolean, -- #78: mặc định bật
		TiengVuot: boolean, -- tiếng "tít" khi vượt tốc độ
		BenTay: string, -- "Trai" / "Phai": cần lái bên nào
		GocNhin: string, -- "TuDong" / "Gan" / "Xa"
		TuDoiGocNgo: boolean, -- #83: tự hạ camera khi vào ngõ
		HieuUng: string, -- "TuDong" / "Thap" / "Vua" / "Cao" (TuDong: điện thoại → Thap, máy khác → Vua)
		AmXe: number, -- 5.7 (#155): âm lượng % tiếng xe & còi (100 / 75 / 50 / 25 / 0)
		AmPho: number, -- 5.7: tiếng phố, mưa, rao
		AmGiong: number, -- 5.7: giọng đọc & chuông app
	},
	Xe: { [string]: XeBanGhi }, -- theo mã xe
	XeDangDung: string,
	SoTay: {
		HuyHieu: { [string]: number }, -- mã huy hiệu → os.time() lúc đạt
		DiemChamChi: number,
		NhiemVu: { [string]: number }, -- mã nhiệm vụ → tiến độ
		NgoCut: { [string]: boolean }, -- mã ngõ cụt đã biết (đánh dấu vĩnh viễn, #41)
		MonDaGiao: { [string]: number }, -- mã món → số lần đã giao
		ThongKe: { [string]: number }, -- "BiBom", "CuuDon", "BiPhat"...
		CheckIn: { [string]: number }, -- 5.9 (CheckInService ghi): mã chỗ chụp ảnh → os.time() lần đầu
	},
	DongHo: {
		TgChoi: number, -- tổng giây chơi online (đồng hồ cá nhân, chỉ chạy khi online)
		MocTro: number, -- mốc TgChoi tới hạn đóng tiền trọ kỳ tiếp theo
	},
	GiaoDichRobux: { [string]: number }, -- mã giao dịch đã xử lý → os.time() (chống cộng trùng)
	LanVaoCuoi: number,
	-- 3.9 (#102, SoThuNhap ghi): sổ ví 50 dòng gần nhất + 20 biên nhận gần nhất (hồ sơ cũ được Reconcile tự thêm)
	SoVi: { { t: number, so: number, lyDo: string, du: number } },
	LichSuDon: { { [string]: any } },
	SoChoGara: number, -- 3.11 (#113): số chỗ trong gara (Chiến Mã Của Bố không chiếm chỗ); mua thêm tối đa 5
	-- 3.12 (#122): kho biển số đã mua (của người chơi, bán xe không mất), tối đa 2 × số chỗ gara
	KhoBien: { { so: string, nhom: string, ngay: number } },
	-- 3.13 (#123): sổ vi phạm do GiamSat ghi (số lần, số lần bị mời ra, lần cuối, lý do cuối) — để chủ game xem lại
	ViPham: { Tong: number, BiMoiRa: number, LanCuoi: number, LyDoCuoi: string },
	-- 4.5 (#128): thanh năng lượng 0–100 (NangLuong ghi) + túi đồ mang theo (mỗi loại tối đa 3)
	NangLuong: number,
	TuiDo: { KhanLanh: number, SamSet: number },
	-- 4.6 (#131, NhaTroService ghi): tiền trọ theo kỳ 60 phút chơi + ngủ + phòng quen. Cách tính ở Shared/NhaTroChung.
	--   MocBD: TgChoi lúc bắt đầu kỳ 0 (−1 = chưa khởi tạo); DaDong: kỳ cao nhất đã đóng (kỳ 0 miễn phí);
	--   DaNguKy: kỳ đã ngủ gần nhất; PhongQuen: số phòng lần trước; DaChao: đã nhận tin chào của cô chủ trọ
	Tro: { MocBD: number, DaDong: number, DaNguKy: number, PhongQuen: number, DaChao: boolean },
	-- 4.8 (#134, DoShipperService ghi): mũ bảo hiểm (không hao mòn; Mu = danh sách mã màu đã có, MuDung = mũ đang dùng,
	--   DoiMu = đang đội) + số lượt còn lại của túi giữ nhiệt / dây chằng / bộ đồ đi mưa. Mọi con số ở Shared/DoShipperChung.
	DoShipper: { Mu: { string }, MuDung: string, DoiMu: boolean, TuiNhiet: number, DayChang: number, AoMua: number },
	-- 4.9 (#136, SatHachService ghi): thi bằng A1 — lượt thi còn lại (đóng phí 50.000đ được 1 lượt mỗi phần, thi lại 20.000đ / phần),
	--   đã đạt lý thuyết chưa, số lần đã thi mỗi phần. Đỗ thì BangLai.A1 = true.
	SatHach: { LuotLT: number, LuotTH: number, QuaLT: boolean, SoLanLT: number, SoLanTH: number },
	-- 5.2 (NgayDauService ghi): hướng dẫn "Ngày đầu đi ship". Buoc: −1 = chưa xét (hồ sơ vừa được Reconcile thêm mục này),
	--   0 = người mới chưa bắt đầu, 1–10 = đang ở bước đó, 99 = đã xong / đã bỏ qua. DaNhanTien: đã nhận 20.000đ tiền ăn sáng.
	NgayDau: { Buoc: number, DaNhanTien: boolean },
	-- 5.3 (NhiemVuService ghi): nhiệm vụ ngày / tuần + cột mốc + Hộp Quà Chăm Chỉ. Điểm Chăm Chỉ đang có vẫn ở SoTay.DiemChamChi.
	--   KyNgay / KyTuan: số ngày / tuần (giờ VN) của bộ nhiệm vụ đang giữ (−1 = chưa có) · TienDo / Xong: khóa "N:<mã>" / "T:<mã>"
	--   CotMoc: mã cột mốc → os.time() lúc đạt · Qua: mã quà trong hộp đã có → os.time() · SoHop: số hộp đã mở
	--   TemDung / CoiDung: mã tem / còi đang dùng ("" = không) · DaMuaCap: cấp xe cao nhất từng TỰ MUA (luật đủ cấp xe nhiệm vụ)
	--   TongDiem: tổng điểm từng kiếm · DaXetCu: đã xét cột mốc cũ lần đầu (người cũ được cộng 1 lần, gộp 1 thông báo)
	ChamChi: {
		KyNgay: number, KyTuan: number, TienDo: { [string]: number }, Xong: { [string]: boolean }, CotMoc: { [string]: number },
		Qua: { [string]: number }, SoHop: number, TemDung: string, CoiDung: string, DaMuaCap: number, TongDiem: number, DaXetCu: boolean,
	},
}

local MAU_HO_SO: HoSo = {
	PhienBan = PHIEN_BAN_DU_LIEU,
	Tien = TIEN_KHOI_DAU,
	EXP = 0,
	CapShipper = 1,
	BangLai = { A1 = false, A = false },
	TongKm = 0,
	SoDonDaGiao = 0,
	CaiDat = { GaGioiHan = true, TiengVuot = true, BenTay = "Trai", GocNhin = "TuDong", TuDoiGocNgo = true, HieuUng = "TuDong", AmXe = 100, AmPho = 100, AmGiong = 100 }, -- HieuUng "TuDong": sửa 13/12 (🟠8 mới), client tự chọn Thấp (điện thoại) / Vừa
	Xe = {},
	XeDangDung = "",
	SoTay = { HuyHieu = {}, DiemChamChi = 0, NhiemVu = {}, NgoCut = {}, MonDaGiao = {}, ThongKe = {}, CheckIn = {} },
	DongHo = { TgChoi = 0, MocTro = KY_TRO_GIAY },
	GiaoDichRobux = {},
	LanVaoCuoi = 0,
	SoVi = {},
	LichSuDon = {},
	SoChoGara = 3,
	KhoBien = {},
	ViPham = { Tong = 0, BiMoiRa = 0, LanCuoi = 0, LyDoCuoi = "" },
	NangLuong = 100,
	TuiDo = { KhanLanh = 0, SamSet = 0 },
	Tro = { MocBD = -1, DaDong = 0, DaNguKy = -1, PhongQuen = 0, DaChao = false },
	DoShipper = { Mu = { "Trang" }, MuDung = "Trang", DoiMu = false, TuiNhiet = 0, DayChang = 0, AoMua = 0 }, -- tặng mũ trắng
	SatHach = { LuotLT = 0, LuotTH = 0, QuaLT = false, SoLanLT = 0, SoLanTH = 0 },
	NgayDau = { Buoc = -1, DaNhanTien = false }, -- 5.2: −1 = chưa xét, nangCapHoSo quyết định người mới / người cũ
	ChamChi = { -- 5.3: hồ sơ cũ được Reconcile tự thêm mục này
		KyNgay = -1, KyTuan = -1, TienDo = {}, Xong = {}, CotMoc = {}, Qua = {}, SoHop = 0,
		TemDung = "", CoiDung = "", DaMuaCap = 0, TongDiem = 0, DaXetCu = false,
	},
}

-- Các cài đặt client được phép đổi, kèm giá trị hợp lệ (server kiểm tra, không tin client)
local CAI_DAT_HOP_LE: { [string]: { any } } = {
	GaGioiHan = { true, false },
	TiengVuot = { true, false },
	BenTay = { "Trai", "Phai" },
	GocNhin = { "TuDong", "Gan", "Xa" },
	TuDoiGocNgo = { true, false }, -- #83: tự đổi sang góc ngõ (tắt được trong Cài đặt, 6.2)
	HieuUng = { "TuDong", "Thap", "Vua", "Cao" }, -- "TuDong" thêm 13/12 (🟠8 mới)
	AmXe = { 100, 75, 50, 25, 0 }, -- 5.7 (#155): 3 mức âm lượng (Shared/AmThanhChung.MUC_AM_LUONG)
	AmPho = { 100, 75, 50, 25, 0 },
	AmGiong = { 100, 75, 50, 25, 0 },
}

local kho = ProfileStore.New(TEN_KHO, MAU_HO_SO)
local hoSo: { [Player]: any } = {} -- Player → Profile đang mở
local dangTai: { [Player]: boolean } = {} -- đang mở hồ sơ (chưa xong)

-- ========== TIỆN ÍCH ==========

-- Biển số thường kiểu Hà Nội "29-SP xxx.xx" (#47); biển đẹp bán riêng ở bước 3.12 / 7.1
-- Sửa 13/12 (🟠5 mới): quay lại tới khi không dính dãy bị chặn (1488, 6969) và là "Số thường"
-- (số đẹp để bán ở Giai đoạn 7, không phát không). Tối đa 20 lần, rồi dùng số an toàn cố định.
local function bienSoNgauNhien(): string
	for _ = 1, 20 do
		local so5 = tostring(math.random(10000, 99999))
		if not BienSoLuat.BiChan(so5) and BienSoLuat.PhanLoai(so5) == "Thuong" then
			return BienSoLuat.DinhDang(so5)
		end
	end
	return BienSoLuat.DinhDang("10203")
end

local function maXeMoi(): string
	-- GUID bỏ dấu gạch cho gọn; chỉ gồm chữ + số (hợp lệ với RemoteGuard.LaMa)
	return (string.gsub(HttpService:GenerateGUID(false), "-", ""))
end

-- Nâng cấp hồ sơ cũ lên cấu trúc mới (sau này thêm các bước 1 → 2, 2 → 3...)
local function nangCapHoSo(du: HoSo)
	if typeof(du.PhienBan) ~= "number" then
		du.PhienBan = 1
	end
	-- 3.11 (#113): cấp shipper luôn suy ra từ tổng EXP
	du.CapShipper = (KinhNghiem.TuTong(du.EXP))
	-- 4.6 (#131): kỳ trọ đầu tiên bắt đầu từ lúc có tính năng (người cũ không bị tính nợ các giờ đã chơi trước đó)
	if typeof(du.Tro) == "table" and (typeof(du.Tro.MocBD) ~= "number" or du.Tro.MocBD < 0) then
		du.Tro.MocBD = du.DongHo.TgChoi
		du.Tro.DaDong = 0
	end
	-- 5.2: hướng dẫn "Ngày đầu đi ship". Hàm này chạy TRƯỚC khi ghi LanVaoCuoi của lần vào này, nên:
	--   LanVaoCuoi > 0 → hồ sơ đã từng vào game trước bản 5.2 (người cũ): coi như đã xong, đã nhận tiền khởi đầu từ hồ sơ cũ.
	--   LanVaoCuoi = 0 → hồ sơ vừa tạo (người mới): bắt đầu hướng dẫn từ bước 1, chưa nhận tiền.
	if typeof(du.NgayDau) == "table" and (typeof(du.NgayDau.Buoc) ~= "number" or du.NgayDau.Buoc < 0) then
		if typeof(du.LanVaoCuoi) == "number" and du.LanVaoCuoi > 0 then
			du.NgayDau.Buoc = 99
			du.NgayDau.DaNhanTien = true
		else
			du.NgayDau.Buoc = 0
			du.NgayDau.DaNhanTien = false
		end
	end
	-- if du.PhienBan < 2 then ... du.PhienBan = 2 end
end

-- Người chơi mới (hoặc lỡ mất hết xe): tặng xe đạp gốc
local function damBaoCoXe(du: HoSo)
	if next(du.Xe) ~= nil and du.Xe[du.XeDangDung] then
		return
	end
	if next(du.Xe) ~= nil then
		-- còn xe nhưng mã xe đang dùng bị lệch: chọn lại 1 xe bất kỳ
		du.XeDangDung = (next(du.Xe)) :: string
		return
	end
	local ma = maXeMoi()
	du.Xe[ma] = {
		Mau = XE_TANG_NGUOI_MOI,
		GiaMua = 0,
		DoBen = 100,
		Km = 0,
		Xang = 100,
		NguonGoc = "TangNguoiMoi",
		BienSo = bienSoNgauNhien(),
		NgayCo = os.time(),
		GiayTo = "BinhThuong",
	}
	du.XeDangDung = ma
end

-- Đẩy các số liệu client cần hiển thị lên Attribute của Player (client chỉ đọc, chỉ server ghi được)
local function dayLenClient(player: Player, du: HoSo)
	player:SetAttribute("EXP", du.EXP)
	player:SetAttribute("CapShipper", du.CapShipper)
	player:SetAttribute("TongKm", du.TongKm)
	player:SetAttribute("SoDonDaGiao", du.SoDonDaGiao)
	player:SetAttribute("SoChoGara", du.SoChoGara)
	player:SetAttribute("TgChoi", du.DongHo.TgChoi)
	player:SetAttribute("BangA1", du.BangLai.A1 == true) -- 4.9 (#136): thẻ xe, 📱, Chợ xe cũ đọc
	player:SetAttribute("DiemChamChi", du.SoTay.DiemChamChi) -- 5.3: nút 📒 Sổ tay hiện chấm đỏ khi đủ điểm mở hộp
	for ten, giaTri in du.CaiDat :: any do
		player:SetAttribute("CaiDat_" .. ten, giaTri)
	end
	local xe = du.Xe[du.XeDangDung]
	player:SetAttribute("XeDangDung", if xe then xe.Mau else "")
	player:SetAttribute("BienSo", if xe then xe.BienSo else "")
end

-- ========== VÀO / RA GAME ==========

local function khiVaoGame(player: Player)
	if hoSo[player] or dangTai[player] then
		return
	end
	dangTai[player] = true

	-- Mở hồ sơ (có khóa phiên). Người chơi thoát giữa chừng thì hủy.
	local profile = kho:StartSessionAsync("NC_" .. player.UserId, {
		Cancel = function(): boolean
			return player.Parent ~= Players
		end,
	})
	if profile == nil then
		-- Không mở được (DataStore lỗi hoặc đang bị khóa quá lâu): mời vào lại, KHÔNG cho chơi với hồ sơ trống
		dangTai[player] = nil
		if player.Parent == Players then
			player:Kick("Chưa tải được dữ liệu của bạn. Vui lòng vào lại sau ít phút.")
		end
		return
	end

	profile:AddUserId(player.UserId) -- để xử lý yêu cầu xóa dữ liệu của Roblox (GDPR)
	profile:Reconcile() -- thêm các trường mới trong mẫu mà hồ sơ cũ chưa có

	-- Hồ sơ bị server khác giành (người chơi vào game ở nơi khác) hoặc kết thúc: mời người chơi ra
	profile.OnSessionEnd:Connect(function()
		hoSo[player] = nil
		if player.Parent == Players then
			player:Kick("Dữ liệu của bạn đang được mở ở nơi khác. Vui lòng vào lại.")
		end
	end)

	if player.Parent ~= Players then
		profile:EndSession() -- thoát trong lúc đang tải
		dangTai[player] = nil
		return
	end

	local du = profile.Data :: HoSo
	nangCapHoSo(du)
	damBaoCoXe(du)
	du.LanVaoCuoi = os.time()
	hoSo[player] = profile

	-- Ví tiền: nạp số dư đã lưu; mỗi lần ví đổi, EconomyService chép số dư mới vào hồ sơ ngay lập tức
	EconomyService.KhoiTaoNguoiChoi(player, du.Tien)
	EconomyService.GanNoiGhi(player, function(soDuMoi: number)
		if hoSo[player] == profile then
			du.Tien = soDuMoi
		end
	end)

	dayLenClient(player, du)
	player:SetAttribute("DuLieuSanSang", true)
	if RunService:IsStudio() then
		print(string.format("[DuLieu] Đã mở hồ sơ %s (lần vào thứ %d) · tiền %d · %d xe · đã chơi %d giây",
			player.Name, profile.SessionLoadCount, du.Tien, (function()
				local n = 0
				for _ in du.Xe do
					n += 1
				end
				return n
			end)(), du.DongHo.TgChoi))
	end
	dangTai[player] = nil
end

local function khiRaGame(player: Player)
	-- Sửa 11/12 (soát lại): người thoát game giữa lúc CSGT kiểm tra → trừ phạt TRƯỚC khi chép số dư và đóng hồ sơ.
	-- require lúc này (không require ở đầu file) để tránh vòng require; CSGTService đã nạp xong từ lúc khởi động.
	local mCSGT = ServerModules:FindFirstChild("CSGTService")
	if mCSGT and mCSGT:IsA("ModuleScript") then
		local ok, CSGTService = pcall(require, mCSGT)
		if ok and type(CSGTService) == "table" and type((CSGTService :: any).KhiRoiGame) == "function" then
			local ok2, loi = pcall((CSGTService :: any).KhiRoiGame, player)
			if not ok2 then
				warn("[DuLieuNguoiChoi] CSGTService.KhiRoiGame lỗi:", loi)
			end
		end
	end
	local profile = hoSo[player]
	if profile then
		-- chép số dư cuối cùng một lần nữa cho chắc rồi đóng hồ sơ (ProfileStore lưu lần cuối)
		local du = profile.Data :: HoSo
		du.Tien = EconomyService.LaySoDu(player)
		hoSo[player] = nil
		profile:EndSession()
	end
	EconomyService.XoaNguoiChoi(player)
end

-- ========== ĐỌC / GHI CHO CÁC MODULE SERVER KHÁC ==========

-- Đợi hồ sơ người chơi tải xong (tối đa thoiGianToiDa giây). Trả về true nếu đã sẵn sàng.
-- 4.9: hồ sơ ĐANG tải (DataStore chậm / thử lại) thì chờ tiếp tới khi xong: tải hỏng thì người chơi bị mời ra,
-- nên không sợ chờ mãi. Trước đây quá 90 giây là các module (đồ shipper, năng lượng...) bỏ qua người chơi luôn.
function DuLieuNguoiChoi.ChoSanSang(player: Player, thoiGianToiDa: number?): boolean
	local hetGio = os.clock() + (thoiGianToiDa or 30)
	while not hoSo[player] and player.Parent == Players and (os.clock() < hetGio or dangTai[player] == true) do
		task.wait(0.1)
	end
	return hoSo[player] ~= nil
end

-- Hồ sơ đang mở (bảng Data). CHỈ module server dùng; tiền phải đổi qua EconomyService, không ghi Tien ở đây.
function DuLieuNguoiChoi.LayHoSo(player: Player): HoSo?
	local profile = hoSo[player]
	return if profile then profile.Data :: HoSo else nil
end

-- Thêm 1 xe vào gara (mua, nhiệm vụ, Robux...). Trả về mã xe mới.
function DuLieuNguoiChoi.ThemXe(player: Player, mau: string, giaMua: number, nguonGoc: string): string?
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return nil
	end
	local ma = maXeMoi()
	du.Xe[ma] = {
		Mau = mau,
		GiaMua = math.max(0, math.floor(giaMua)),
		DoBen = 100,
		Km = 0,
		Xang = 100,
		NguonGoc = nguonGoc,
		BienSo = bienSoNgauNhien(),
		NgayCo = os.time(),
		GiayTo = "BinhThuong",
	}
	return ma
end

-- Đổi một thông số đơn giản và cập nhật Attribute cho client (EXP, CapShipper, TongKm, SoDonDaGiao)
function DuLieuNguoiChoi.DatSo(player: Player, ten: string, giaTri: number)
	local du = DuLieuNguoiChoi.LayHoSo(player) :: any
	if not du or typeof(du[ten]) ~= "number" or ten == "Tien" or ten == "PhienBan" then
		return
	end
	du[ten] = giaTri
	player:SetAttribute(ten, giaTri)
end

-- 3.11 (#113): cộng EXP (chỉ server gọi, vd giao đơn xong). Trả về (cấp mới, có lên cấp không)
function DuLieuNguoiChoi.CongEXP(player: Player, so: number): (number, boolean)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du or typeof(so) ~= "number" or so <= 0 or so ~= so then
		return 1, false
	end
	local capCu = du.CapShipper
	du.EXP += math.floor(so)
	du.CapShipper = (KinhNghiem.TuTong(du.EXP))
	player:SetAttribute("EXP", du.EXP)
	player:SetAttribute("CapShipper", du.CapShipper)
	return du.CapShipper, du.CapShipper > capCu
end

-- 3.11 (#113): đổi xe đang dùng (mua xe mới, lấy xe khác trong gara) + cập nhật Attribute cho client
function DuLieuNguoiChoi.DatXeDangDung(player: Player, ma: string): boolean
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local xe = du and du.Xe[ma]
	if not (du and xe) then
		return false
	end
	du.XeDangDung = ma
	player:SetAttribute("XeDangDung", xe.Mau)
	player:SetAttribute("BienSo", xe.BienSo)
	player:SetAttribute("XeMau", xe.Mau)
	return true
end

-- Lưu ngay (dùng sau giao dịch quan trọng như mua xe đắt, nhận đồ Robux)
-- Sửa 13/12 (🟡): giới hạn mỗi người 1 lần lưu / LUU_NGAY_CACH giây. Gọi dồn (vd gắn / tháo biển liên tục ~2 lần / giây)
-- thì hẹn đúng 1 lần lưu ở cuối khoảng chờ, không mất thay đổi, không làm đầy hàng đợi DataStore.
local LUU_NGAY_CACH = 12
local luuLuc: { [Player]: number } = {}
local henLuu: { [Player]: boolean } = {}
function DuLieuNguoiChoi.LuuNgay(player: Player)
	local profile = hoSo[player]
	if not (profile and profile:IsActive()) then
		return
	end
	local con = (luuLuc[player] or -math.huge) + LUU_NGAY_CACH - os.clock()
	if con <= 0 then
		luuLuc[player] = os.clock()
		profile:Save()
	elseif not henLuu[player] then
		henLuu[player] = true
		task.delay(con, function()
			henLuu[player] = nil
			local p = hoSo[player]
			if p and p:IsActive() and player.Parent then
				luuLuc[player] = os.clock()
				p:Save()
			end
		end)
	end
end
Players.PlayerRemoving:Connect(function(player: Player)
	luuLuc[player] = nil -- henLuu tự xóa khi task.delay chạy; hồ sơ đã nhả thì không lưu
end)

-- ========== ĐỒNG HỒ CÁ NHÂN (bước 2.4) ==========
-- Chỉ chạy khi người chơi online; thoát game là dừng (không ai bị phạt oan khi đi ngủ).
task.spawn(function()
	while true do
		task.wait(CHU_KY_DONG_HO)
		for player, profile in hoSo do
			if profile:IsActive() then
				local du = profile.Data :: HoSo
				du.DongHo.TgChoi += CHU_KY_DONG_HO
				player:SetAttribute("TgChoi", du.DongHo.TgChoi)
			end
		end
	end
end)

-- ========== CÀI ĐẶT TỪ CLIENT ==========
-- Client gửi (tên cài đặt, giá trị); server kiểm tra hợp lệ rồi mới lưu.
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local remoteCaiDat = Remotes:FindFirstChild("DoiCaiDat") :: RemoteEvent?
if not remoteCaiDat then
	local moi = Instance.new("RemoteEvent")
	moi.Name = "DoiCaiDat"
	moi.Parent = Remotes
	remoteCaiDat = moi
end
RemoteGuard.KetNoi(remoteCaiDat :: RemoteEvent, { ten = "DoiCaiDat", soLan = 10, trongGiay = 5 }, function(player: Player, ten: any, giaTri: any)
	if typeof(ten) ~= "string" then
		return
	end
	local hopLe = CAI_DAT_HOP_LE[ten]
	if not hopLe or not RemoteGuard.TrongDanhSach(giaTri, hopLe) then
		return
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	(du.CaiDat :: any)[ten] = giaTri
	player:SetAttribute("CaiDat_" .. ten, giaTri)
end)

-- ========== KHỞI ĐỘNG ==========

-- Gọi 1 lần từ KhoiDong
function DuLieuNguoiChoi.BatDau()
	Players.PlayerAdded:Connect(khiVaoGame)
	for _, player in Players:GetPlayers() do
		task.spawn(khiVaoGame, player) -- người vào trước khi script chạy (hay gặp khi bấm Play trong Studio)
	end
	Players.PlayerRemoving:Connect(khiRaGame)
	-- Ghi chú: ProfileStore tự xử lý BindToClose (lưu hết hồ sơ trước khi server tắt)
	if RunService:IsStudio() then
		print("[DuLieu] Kho dữ liệu: " .. TEN_KHO .. " (trong Studio, lần mở hồ sơ đầu có thể mất tới ~1 phút)")
	end
end

return DuLieuNguoiChoi
