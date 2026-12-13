--!strict
-- ============================================================================
-- Explorer: ReplicatedStorage/Shared/CSGTLuatChung      (ModuleScript)
-- Bước 4.10 Phần 2 – CSGT bắt lỗi khi đang chạy
--
-- Mọi con số của Phần 2 nằm ở đây để cân bằng ở bước 6.7 mà không sửa code.
-- Dùng chung client + server:
--   • Server: tính tiền phạt (TinhTienPhat) bằng giá xe server tự tra.
--   • Client: chỉ để HIỂN THỊ dòng biên bản (DongBienBan) và tầm nhìn bản đồ nhỏ.
-- Client không bao giờ gửi số tiền; module này chỉ là hàm tính thuần.
-- ============================================================================

export type MaLoi = "KhongMu" | "KhongBang" | "VuotDen" | "NguocChieu" | "ViaHe" | "QuaTocDo"

export type Loi = {
	Ma: MaLoi,
	DoKmh: number?, -- tốc độ đo được (chỉ QuaTocDo)
	GioiHanKmh: number?, -- giới hạn của đoạn đường (chỉ QuaTocDo)
	TenPho: string?, -- tên phố nơi vi phạm (để ghi biên bản)
	Nguon: string?, -- "TuanTra" | "Chot" | "BanTocDo" (chỉ để log)
}

export type DongTien = {
	Ma: MaLoi,
	PhanTram: number,
	Tien: number,
}

local M = {}

-- ---------------------------------------------------------------------------
-- 1. MỨC PHẠT (% giá mua xe đang lái) — theo LỘ TRÌNH mục D "Mức phạt CSGT"
-- ---------------------------------------------------------------------------
M.PHAN_TRAM_PHAT = {
	KhongMu = 2, -- đã chốt (#138)
	KhongBang = 5, -- đã chốt (#138), chưa giữ xe
	VuotDen = 4, -- LỘ TRÌNH D
	ViaHe = 2, -- LỘ TRÌNH D
	QuaTocDo = 3, -- LỘ TRÌNH D
	NguocChieu = 3, -- ⚠️ tài liệu chưa có con số: chọn tạm 3% (giữa vỉa hè 2% và đèn đỏ 4%)
} :: { [string]: number }

-- Tiền phạt tối thiểu mỗi lỗi (xe miễn phí như Chiến Mã Của Bố vẫn có mức nhỏ)
M.PHAT_TOI_THIEU = 3000
-- Trần cả 1 biên bản: tối đa 12% giá xe (để 3–4 lỗi cùng lúc không quá nặng)
M.TRAN_PHAN_TRAM = 12
-- Làm tròn tiền phạt tới 100đ (giữ đúng kết quả Phần 1: 4.400đ, 11.000đ, 3.600đ)
M.LAM_TRON = 100

-- ---------------------------------------------------------------------------
-- 2. PHÁT HIỆN KHI ĐANG CHẠY (server, đơn vị studs / giây / km/h)
-- 1 stud = 0,28 m · 1 stud/s ≈ 1,008 km/h
-- ---------------------------------------------------------------------------
M.CHU_KY_DO = 0.25 -- giây giữa 2 lần đo vị trí mỗi người
M.CHU_KY_DOI = 0.5 -- giây giữa 2 lần xét "đội có thấy không" (D4.7)
M.CUA_SO_TOC_DO = 1.0 -- đo tốc độ trên quãng 1 giây gần nhất
M.STUD_RA_KMH = 1.008

-- Vùng nhìn của đội tuần tra (D4.4): nón phía trước ~30 m + quanh người ~12 m
M.TAM_NHIN = 110 -- ≈ 30 m
M.NUA_GOC_NHIN = 60 -- độ, mỗi bên
M.TAM_GAN = 43 -- ≈ 12 m, nhìn quanh 360°
M.NHO_VI_PHAM = 2.0 -- vi phạm xảy ra trong 2 giây gần nhất mới tính là "thấy"

-- Không đội mũ: phải thấy liên tục ≥ 1 giây, đang chạy > 6 km/h
M.MU_THAY_GIAY = 1.0
M.MU_TOC_DO = 6 -- sửa 13/12: 5 trùng tốc độ dắt xe hết xăng (XeService.TOC_DAT = 5), đặt 6 như vỉa hè

-- Vượt đèn đỏ
-- Sửa 11/12 (soát lại): bỏ vòng cố định 22 studs (lệch vạch dừng / chỗ xe NPC dừng). Mỗi ngã tư giờ có 2 vòng
--   theo bề rộng đường lớn nhất ở nút (rongNut, cùng cách Client/GiaoThong tính chỗ NPC dừng):
--   • vòng VẠCH DỪNG = rongNut/2 + DEN_LUI_VACH (đúng chỗ xe NPC dừng chờ đèn);
--   • LÒNG NGÃ TƯ = rongNut/2 + DEN_LONG_THEM.
--   Chỉ tính vượt đèn khi xe vượt vạch dừng lúc đèn đã đỏ > DEN_AN_HAN, rồi đi VÀO lòng ngã tư khi đèn vẫn đỏ,
--   đang chạy > DEN_TOC_DO. Dừng sau xe NPC / nhích tới vạch thì không bao giờ bị tính.
M.DEN_RONG_MAC_DINH = 20 -- studs, đoạn không ghi bề rộng
M.DEN_LUI_VACH = 3 -- vạch dừng = rongNut/2 + 3 (giống chỗ NPC dừng)
M.DEN_LONG_THEM = 0 -- lòng ngã tư = rongNut/2 (mép phố cắt ngang)
M.DEN_AN_HAN = 1.0 -- đèn vừa chuyển đỏ dưới 1 giây thì bỏ qua
M.DEN_TOC_DO = 5 -- km/h, nhích sát vạch không tính

-- Đi ngược chiều (chỉ xe máy, đường một chiều)
M.NGUOC_QUANG_DUONG = 36 -- ≈ 10 m đi ngược liên tục mới tính (chừa chỗ quay đầu)
M.NGUOC_GOC = 120 -- lệch ≥ 120° so với chiều cho phép
M.NGUOC_TOC_DO = 5

-- Đi lên vỉa hè (chỉ xe máy)
M.VIAHE_QUANG_DUONG = 29 -- ≈ 8 m chạy trên vỉa hè mới tính
M.VIAHE_TOC_DO = 6 -- km/h; dắt xe hết xăng (5 km/h) không tính
M.VIAHE_MIEN_GAN_DIEM = 43 -- ≈ 12 m quanh điểm chức năng (cây xăng, trạm sạc, quán…) được miễn
M.VIAHE_CHU_KY = 0.5 -- dò tia xuống mặt đất mỗi 0,5 giây

-- Quá tốc độ
M.DUNG_SAI_TUAN_TRA = 10 -- đội đang chạy chỉ tuýt khi vượt giới hạn > 10 km/h (lỗi "rõ ràng")
M.DUNG_SAI_BAN = 5 -- máy bắn tốc độ ở chốt: vượt > 5 km/h
-- Sửa 11/12 (soát lại): vị trí xe do máy người chơi gửi lên, lag dồn gói có thể ra tốc độ ảo →
M.TOC_DO_AO = 1.1 -- mẫu đo > tốc độ tối đa của xe × 1,1 là tốc độ ảo: bỏ, không tính quá tốc độ
M.VUOT_GIAY = 2.0 -- tuần tra: phải vượt liên tục ≥ 2 giây trên CÙNG một phố mới ghi lỗi (2 cửa sổ đo 1 giây liền nhau)
M.DOAN_SONG_SONG = 0.7 -- |cos góc| giữa hướng xe và đoạn đường ≥ 0,7 thì coi là đang đi DỌC đoạn đó
M.DOAN_THEM_LE = 4 -- bán kính tìm đoạn đường = nửa bề rộng đoạn + 4 studs

-- ---------------------------------------------------------------------------
-- 3. BẮN TỐC ĐỘ (đi kèm chốt tạm, đặt ở "chỗ bắn" ≈ 50 m trước chốt, #57)
-- ---------------------------------------------------------------------------
M.BAN_BAN_KINH = 43 -- đi qua trong ≈ 12 m quanh máy thì bị đo
M.BAN_HIEU_LUC = 25 -- giây: kết quả đo chờ chốt phía trước xử lý
M.BAN_CACH_CHOT = 250 -- ≈ 70 m: rẽ đi xa hơn thì kết quả hết hiệu lực (luôn có đường vòng)
M.BAN_TI_LE_NGAY = 0.5 -- ban ngày 1/2 số chốt có máy bắn tốc độ
M.BAN_TI_LE_DEM = 1.0 -- đêm khuya mọi chốt phố đều có (D4.5)
M.BAN_KHI_MUA = false -- trời mưa: máy cất, không đo

-- ---------------------------------------------------------------------------
-- 4. MƯA / ĐÊM (D4.5)
-- ---------------------------------------------------------------------------
M.DEM_TU = 23 -- giờ game
M.DEM_DEN = 5
M.HE_SO_DOI_DEM = 0.5 -- đêm khuya: số đội × 0,5 (làm tròn lên, ít nhất 1)
M.MUA_TI_LE_LAP_CHOT = 0.35 -- mưa: tới lượt lập chốt chỉ 35% là lập, còn lại "trú mưa", tuần tra tiếp
M.TOC_DO_TUAN_TRA = 35 -- km/h
M.TOC_DO_TUAN_TRA_MUA = 30
M.SO_NGUOI_MOI_DOI = 5
M.SO_DOI_TOI_DA = 4

-- ---------------------------------------------------------------------------
-- 5. BẢN ĐỒ NHỎ (client): biểu tượng 🚨 chỉ khi đội ĐÃ TRONG TẦM NHÌN (D4.6, #30)
-- ---------------------------------------------------------------------------
M.BD_TAM_NGAY = 286 -- ≈ 80 m, phải nhìn thấy (không bị nhà che)
M.BD_TAM_DEM = 536 -- ≈ 150 m lúc trời tối: đèn xoay thấy từ xa
M.BD_TAM_GAN = 107 -- ≈ 30 m: ở gần thì luôn thấy (nghe tiếng)
M.BD_GIU = 3 -- giây giữ biểu tượng sau khi khuất
M.BD_KIEM_TRA = 0.3 -- giây giữa 2 lần dò tầm nhìn
M.BD_TROI_TOI_TU = 18.5 -- ClockTime: từ 18:30 tới 05:30 coi là tối (cùng giờ đèn đường #124)
M.BD_TROI_TOI_DEN = 5.5

-- ---------------------------------------------------------------------------
-- 6. CHỮ HIỂN THỊ
-- ---------------------------------------------------------------------------
M.TEN_LOI = {
	KhongMu = "Không đội mũ bảo hiểm",
	KhongBang = "Đi xe máy không có bằng lái",
	VuotDen = "Vượt đèn đỏ",
	NguocChieu = "Đi ngược chiều đường một chiều",
	ViaHe = "Đi xe lên vỉa hè",
	QuaTocDo = "Chạy quá tốc độ",
} :: { [string]: string }

-- Lời nhắc lịch sự trên biên bản (không trích luật thật, #30 / D4.6b)
M.LOI_NHAC = {
	KhongMu = "Lên xe là đội mũ, cài quai cẩn thận nhé.",
	KhongBang = "Thi bằng A1 ở trung tâm sát hạch Trần Nhật Duật nhé.",
	VuotDen = "Đèn đỏ thì dừng trước vạch, chờ đèn xanh nhé.",
	NguocChieu = "Phố này đi một chiều, xem biển tên phố trước khi rẽ nhé.",
	ViaHe = "Vỉa hè dành cho người đi bộ, mời xuống lòng đường.",
	QuaTocDo = "Đi chậm lại, phố đông người lắm.",
} :: { [string]: string }

-- Thứ tự in trên biên bản
M.THU_TU = { "VuotDen", "QuaTocDo", "NguocChieu", "ViaHe", "KhongMu", "KhongBang" } :: { string }

-- Tiền có dấu chấm: 15400 → "15.400đ"
function M.DinhDangTien(so: number): string
	local s = tostring(math.floor(so + 0.5))
	local am = false
	if string.sub(s, 1, 1) == "-" then
		am = true
		s = string.sub(s, 2)
	end
	local ra = ""
	local dem = 0
	for i = #s, 1, -1 do
		ra = string.sub(s, i, i) .. ra
		dem += 1
		if dem % 3 == 0 and i > 1 then
			ra = "." .. ra
		end
	end
	return (if am then "-" else "") .. ra .. "đ"
end

local function lamTron(so: number): number
	return math.floor(so / M.LAM_TRON + 0.5) * M.LAM_TRON
end

-- Gộp lỗi trùng mã (giữ bản có số đo tốc độ cao nhất) và sắp theo THU_TU
function M.GopLoi(ds: { Loi }): { Loi }
	local theoMa: { [string]: Loi } = {}
	for _, l in ds do
		local cu = theoMa[l.Ma]
		if cu == nil then
			theoMa[l.Ma] = l
		elseif l.Ma == "QuaTocDo" and (l.DoKmh or 0) > (cu.DoKmh or 0) then
			theoMa[l.Ma] = l
		elseif cu.TenPho == nil and l.TenPho ~= nil then
			theoMa[l.Ma] = l
		end
	end
	local ra: { Loi } = {}
	for _, ma in M.THU_TU do
		local l = theoMa[ma]
		if l then
			table.insert(ra, l)
		end
	end
	return ra
end

-- Tính tiền phạt. SERVER gọi với giá mua xe server tự tra trong hồ sơ.
-- Trả về: tổng tiền, các dòng, có bị cắt theo trần không
function M.TinhTienPhat(giaXe: number, ds: { Loi }): (number, { DongTien }, boolean)
	local gia = math.max(0, giaXe)
	local dong: { DongTien } = {}
	local tong = 0
	for _, l in M.GopLoi(ds) do
		local pt = M.PHAN_TRAM_PHAT[l.Ma] or 0
		local tien = math.max(M.PHAT_TOI_THIEU, lamTron(gia * pt / 100))
		table.insert(dong, { Ma = l.Ma, PhanTram = pt, Tien = tien })
		tong += tien
	end
	local tran = math.max(M.PHAT_TOI_THIEU, lamTron(gia * M.TRAN_PHAN_TRAM / 100))
	if tong > tran then
		return tran, dong, true
	end
	return tong, dong, false
end

-- 1 dòng biên bản cho client hiển thị
function M.DongBienBan(l: Loi): string
	local ten = M.TEN_LOI[l.Ma] or l.Ma
	if l.Ma == "QuaTocDo" and l.DoKmh and l.GioiHanKmh then
		ten ..= string.format(" · đo %d / giới hạn %d km/h", math.floor(l.DoKmh + 0.5), math.floor(l.GioiHanKmh + 0.5))
	end
	if l.TenPho and l.TenPho ~= "" and l.Ma ~= "KhongMu" and l.Ma ~= "KhongBang" then
		ten ..= " · phố " .. l.TenPho
	end
	return ten
end

-- Giờ game có phải đêm khuya không (23:00–05:00)
function M.LaDemKhuya(gio: number): boolean
	return gio >= M.DEM_TU or gio < M.DEM_DEN
end

-- Số đội theo số người (luật Phần 1) + đêm khuya ít đội hơn (Phần 2)
function M.SoDoi(soNguoi: number, demKhuya: boolean): number
	local n = math.clamp(math.ceil(soNguoi / M.SO_NGUOI_MOI_DOI), 1, M.SO_DOI_TOI_DA)
	if demKhuya then
		n = math.max(1, math.ceil(n * M.HE_SO_DOI_DEM))
	end
	return n
end

return M
