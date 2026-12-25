--!strict
-- NhiemVuChung (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server — bước 5.3
-- "Nhiệm vụ ngày / tuần + điểm Chăm Chỉ + Hộp Quà Chăm Chỉ + huy hiệu + Sổ tay shipper (40 trang)" (#35, DANH SÁCH XE §3.6)
--   • Nhiệm vụ ngày: 3 cái / ngày, 10 điểm mỗi cái. Làm mới theo NGÀY THẬT giờ Việt Nam (0:00 UTC+7).
--   • Nhiệm vụ tuần: 3 cái / tuần, 40 điểm mỗi cái. Làm mới 0:00 thứ Hai giờ Việt Nam.
--     Cả server (mọi người chơi) cùng 1 bộ nhiệm vụ trong ngày / tuần: chọn từ danh sách bằng số ngày / số tuần làm "hạt giống".
--   • Cột mốc: làm 1 lần, 50 điểm mỗi cái. Tổng ≈ 3×10×7 + 3×40 = 330 điểm / tuần (đúng mức #35).
--   • Hộp Quà Chăm Chỉ: 100 điểm / hộp, 10 món (4 xe nhiệm vụ + 4 tem xe + 2 còi vui), KHÔNG RA TRÙNG,
--     tỉ lệ công khai = chia đều cho các món chưa có. Điểm Chăm Chỉ chỉ kiếm bằng làm nhiệm vụ (không mua bằng tiền / Robux).
--     Hộp này màu xanh lá, biểu tượng 🎁 (khác hẳn Túi mù Robux ở bản 1.1, #5). Không dùng ô "?" ở đây.
--   • Luật đủ cấp (#35): xe nhiệm vụ cấp N chỉ lái được khi đã TỰ MUA 1 xe cấp ≥ N và có bằng xe cần; không thì nằm gara.
--   • Sổ tay shipper 40 trang = 40 món của Bản 1.0 (Shared/MonHang): giao món nào lần đầu thì mở trang món đó.
-- Server (ServerModules/NhiemVuService) đếm tiến độ, cộng điểm, mở hộp. Client (Client/SoTay) chỉ hiển thị.
-- Sửa số / thêm nhiệm vụ: sửa các bảng dưới đây (mã "ma" đã dùng thì đừng đổi: hồ sơ lưu theo mã).

local Shared = script.Parent
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local MonHang = require(Shared:WaitForChild("MonHang") :: ModuleScript) :: any

local M = {}

-- ===================== SỐ CHÍNH =====================
M.DIEM_NGAY = 10
M.DIEM_TUAN = 40
M.DIEM_COT_MOC = 50
M.GIA_HOP = 100
M.SO_NGAY = 3
M.SO_TUAN = 3
M.LECH_GIO_VN = 7 * 3600 -- giờ Việt Nam = UTC+7 (không có giờ mùa hè)
M.GIAY_MOT_NGAY_GAME = 24 * 60 -- 24 phút chơi = 1 "ngày làm shipper" (LỘ TRÌNH)

-- ===================== NHIỆM VỤ =====================
-- sk = sự kiện server đếm (NhiemVuService):
--   GiaoDon: giao xong 1 đơn (đã cộng tiền) · GiaoNong: đơn có 🔥 tới nơi còn nóng · GiaoCOD: đơn 💵 thu hộ giao xong
--   GiaoNguyenVen: đơn 💥 / 💧 / 🐔 còn nguyên vẹn · Giao5Sao: khách chấm 5 sao · GiaoTang: giao từ tầng 2 trở lên
--   GiaoNhanh: mức "Giao nhanh" · GiaoDacSan: món đặc sản 📍 · TraDa: mua 1 cốc ở quán trà đá · Km: km chạy xe
--   CuuDon: gọi lại cứu được đơn suýt bom · KhongPhat: đơn giao liền nhau không bị CSGT phạt (bị phạt thì đếm lại từ 0)
export type NhiemVu = { ma: string, sk: string, can: number, ten: string, icon: string }

M.NGAY = {
	{ ma = "Giao15", sk = "GiaoDon", can = 15, ten = "Giao 15 đơn", icon = "🛵" },
	{ ma = "Nong5", sk = "GiaoNong", can = 5, ten = "Giao 5 đơn đồ nóng tới nơi còn nóng", icon = "🔥" },
	{ ma = "COD3", sk = "GiaoCOD", can = 3, ten = "Giao 3 đơn thu hộ trót lọt", icon = "💵" },
	{ ma = "TraDa2", sk = "TraDa", can = 2, ten = "Uống 2 cốc ở quán trà đá", icon = "🍵" },
	{ ma = "NamSao5", sk = "Giao5Sao", can = 5, ten = "Được khách chấm 5 sao 5 lần", icon = "⭐" },
	{ ma = "Tang3", sk = "GiaoTang", can = 3, ten = "Giao 3 đơn lên tầng", icon = "🏢" },
	{ ma = "Km5", sk = "Km", can = 5, ten = "Chạy xe 5 km", icon = "🛣️" },
	{ ma = "NguyenVen3", sk = "GiaoNguyenVen", can = 3, ten = "Giao 3 đơn dễ vỡ, dễ đổ còn nguyên vẹn", icon = "💥" },
	{ ma = "Nhanh3", sk = "GiaoNhanh", can = 3, ten = "Giao nhanh 3 đơn", icon = "⚡" },
} :: { NhiemVu }

M.TUAN = {
	{ ma = "Giao100", sk = "GiaoDon", can = 100, ten = "Giao 100 đơn", icon = "🛵" },
	{ ma = "Km20", sk = "Km", can = 20, ten = "Chạy xe 20 km", icon = "🛣️" },
	{ ma = "NguyenVen10", sk = "GiaoNguyenVen", can = 10, ten = "Giao 10 đơn dễ vỡ, dễ đổ, hàng sống còn nguyên vẹn", icon = "🐔" },
	{ ma = "KhongPhat40", sk = "KhongPhat", can = 40, ten = "Giao 40 đơn liền không bị CSGT phạt", icon = "👮" },
	{ ma = "DacSan10", sk = "GiaoDacSan", can = 10, ten = "Giao 10 món đặc sản phố cổ", icon = "📍" },
	{ ma = "CuuDon3", sk = "CuuDon", can = 3, ten = "Gọi lại cứu 3 đơn suýt bị bom", icon = "📞" },
} :: { NhiemVu }

M.SU_KIEN = {
	GiaoDon = true, GiaoNong = true, GiaoCOD = true, GiaoNguyenVen = true, Giao5Sao = true, GiaoTang = true,
	GiaoNhanh = true, GiaoDacSan = true, TraDa = true, Km = true, CuuDon = true, KhongPhat = true,
} :: { [string]: boolean }

-- ===================== NGÀY / TUẦN (GIỜ VIỆT NAM) =====================
-- số ngày kể từ 1/1/1970 theo giờ VN
function M.KyNgay(t: number?): number
	return math.floor(((t or os.time()) + M.LECH_GIO_VN) / 86400)
end
-- số tuần, tuần bắt đầu thứ Hai (1/1/1970 là thứ Năm → ngày 0 ứng với thứ tự 3 trong tuần, thứ Hai = 0)
function M.KyTuan(t: number?): number
	return math.floor((M.KyNgay(t) + 3) / 7)
end
function M.GiayConLaiNgay(t: number?): number
	local tt = (t or os.time()) + M.LECH_GIO_VN
	return 86400 - tt % 86400
end
function M.GiayConLaiTuan(t: number?): number
	local thu = (M.KyNgay(t) + 3) % 7 -- 0 = thứ Hai … 6 = Chủ nhật
	return (6 - thu) * 86400 + M.GiayConLaiNgay(t)
end

-- chọn k phần tử khác nhau từ danh sách, cố định theo hạt giống (mọi máy, mọi server ra cùng kết quả)
local function chon<T>(ds: { T }, k: number, hat: number): { T }
	local chiSo = {}
	for i = 1, #ds do
		chiSo[i] = i
	end
	local s = hat % 2147483646 + 1
	for i = #chiSo, 2, -1 do
		s = (s * 48271) % 2147483647 -- Park–Miller: số nhỏ, không tràn số thực
		local j = s % i + 1
		chiSo[i], chiSo[j] = chiSo[j], chiSo[i]
	end
	local kq = {}
	for i = 1, math.min(k, #chiSo) do
		table.insert(kq, ds[chiSo[i]])
	end
	return kq
end

function M.NhiemVuNgay(ky: number): { NhiemVu }
	return chon(M.NGAY, M.SO_NGAY, ky * 7919 + 17)
end
function M.NhiemVuTuan(ky: number): { NhiemVu }
	return chon(M.TUAN, M.SO_TUAN, ky * 104729 + 31)
end

-- ===================== SỐ LIỆU ĐỂ XÉT CỘT MỐC / HUY HIỆU =====================
-- server dựng từ hồ sơ (NhiemVuService.soLieu) rồi gửi kèm tiến độ cho client
export type SoLieu = {
	soDon: number, cap: number, bangA1: boolean, daMuaCap: number, soTrang: number, soDacSan: number,
	tongKm: number, tgChoi: number, biBom: number, cuuDon: number, anBom: number,
}

export type CotMoc = { ma: string, ten: string, icon: string, can: number, lay: (SoLieu) -> number }
M.COT_MOC = {
	{ ma = "XeMayDau", ten = "Tự mua chiếc xe máy đầu tiên", icon = "🛵", can = 1,
		lay = function(s: SoLieu): number return if s.daMuaCap >= 2 then 1 else 0 end },
	{ ma = "Giao100", ten = "Giao 100 đơn", icon = "📦", can = 100, lay = function(s: SoLieu): number return s.soDon end },
	{ ma = "BangA1", ten = "Thi đỗ bằng A1", icon = "📜", can = 1,
		lay = function(s: SoLieu): number return if s.bangA1 then 1 else 0 end },
	{ ma = "Cap10", ten = "Lên cấp shipper 10", icon = "🎖️", can = 10, lay = function(s: SoLieu): number return s.cap end },
	{ ma = "SoTay25", ten = "Mở 25 trang Sổ tay", icon = "📒", can = 25, lay = function(s: SoLieu): number return s.soTrang end },
	{ ma = "Giao500", ten = "Giao 500 đơn", icon = "🏆", can = 500, lay = function(s: SoLieu): number return s.soDon end },
} :: { CotMoc }

-- ===================== HUY HIỆU =====================
-- nguon = "" : NhiemVuService tự xét theo "lay"/"can" · "SatHach" / "NgoCut": module khác trao (ở đây chỉ để hiện trong Sổ tay)
export type HuyHieu = { ma: string, ten: string, icon: string, moTa: string, nguon: string, can: number, lay: ((SoLieu) -> number)? }
M.HUY_HIEU = {
	{ ma = "CoBangA1", ten = "Có bằng rồi!", icon = "📜", moTa = "Thi đỗ bằng lái A1", nguon = "SatHach", can = 1, lay = nil },
	{ ma = "ThoDiaPhoCo", ten = "Thổ địa phố cổ", icon = "🏅", moTa = "Thuộc hết ngõ cụt phố cổ", nguon = "NgoCut", can = 1, lay = nil },
	{ ma = "Chay100Km", ten = "Chạy đủ 100 km", icon = "🛣️", moTa = "Tổng quãng đường chạy xe đủ 100 km", nguon = "", can = 100,
		lay = function(s: SoLieu): number return s.tongKm end },
	{ ma = "NgayThu30", ten = "Shipper ngày thứ 30", icon = "📅", moTa = "Làm shipper đủ 30 ngày trong game (12 giờ chơi)", nguon = "",
		can = 30, lay = function(s: SoLieu): number return math.floor(s.tgChoi / M.GIAY_MOT_NGAY_GAME) end },
	{ ma = "KienCuong", ten = "Shipper kiên cường", icon = "💪", moTa = "Bị bom 10 đơn mà vẫn chạy tiếp", nguon = "", can = 10,
		lay = function(s: SoLieu): number return s.biBom end },
	{ ma = "ThanhGoiLai", ten = "Thánh gọi lại", icon = "📞", moTa = "Gọi lại cứu được 10 đơn suýt bị bom", nguon = "", can = 10,
		lay = function(s: SoLieu): number return s.cuuDon end },
	{ ma = "AnBomNoBung", ten = "Ăn bom no bụng", icon = "🍱", moTa = "Ăn luôn 5 phần đồ ăn bị bom", nguon = "", can = 5,
		lay = function(s: SoLieu): number return s.anBom end },
	{ ma = "SanhAn", ten = "Sành ăn phố cổ", icon = "🍜", moTa = "Giao đủ các món đặc sản phố cổ", nguon = "", can = 0,
		lay = function(s: SoLieu): number return s.soDacSan end },
	{ ma = "VanNang", ten = "Shipper vạn năng", icon = "🌟", moTa = "Mở đủ 40 trang Sổ tay (giao đủ 40 món)", nguon = "", can = 0,
		lay = function(s: SoLieu): number return s.soTrang end },
	{ ma = "CheckInHaNoi", ten = "Check-in Hà Nội", icon = "📸", moTa = "Chụp ảnh đủ 3 chỗ: Hồ Gươm, Hàng Mã, gầm cầu Phùng Hưng",
		nguon = "CheckIn", can = 1, lay = nil }, -- 5.9: CheckInService trao
} :: { HuyHieu }

-- ===================== SỔ TAY: 40 TRANG = 40 MÓN =====================
M.TRANG = {} :: { any } -- các món của MonHang, xếp theo số món
for _, m in MonHang.DS do
	table.insert(M.TRANG, m)
end
table.sort(M.TRANG, function(a: any, b: any): boolean
	return a.so < b.so
end)
M.TONG_TRANG = #M.TRANG
M.TONG_DAC_SAN = 0
for _, m in M.TRANG do
	if m.dacSan then
		M.TONG_DAC_SAN += 1
	end
end
-- 2 huy hiệu có mốc theo số món thật trong MonHang
for _, h in M.HUY_HIEU do
	if h.ma == "SanhAn" then
		h.can = M.TONG_DAC_SAN
	elseif h.ma == "VanNang" then
		h.can = M.TONG_TRANG
	end
end

-- đếm trang đã mở + số món đặc sản đã giao từ SoTay.MonDaGiao (khóa = số món dạng chuỗi)
function M.DemTrang(monDaGiao: { [string]: number }): (number, number)
	local trang, dacSan = 0, 0
	for _, m in M.TRANG do
		if (monDaGiao[tostring(m.so)] or 0) > 0 then
			trang += 1
			if m.dacSan then
				dacSan += 1
			end
		end
	end
	return trang, dacSan
end

-- ===================== HỘP QUÀ CHĂM CHỈ =====================
-- Xe: mã trùng mã mẫu xe trong Shared/ThongSoXe (banCap = false, nhiemVu = true).
-- Tem: dán 2 bên thân xe (SurfaceGui chữ biểu tượng, tạm tới khi có hình tem thật ở 5.4).
-- Còi: đổi cao độ tiếng còi có sẵn (toc = PlaybackSpeed), tạm tới khi có âm thanh riêng ở 5.7.
export type Qua = { ma: string, loai: string, ten: string, icon: string, toc: number? }
M.HOP = {
	{ ma = "XeScooter", loai = "Xe", ten = "Xe Scooter Lướt Phố", icon = "🛴" },
	{ ma = "BaGac", loai = "Xe", ten = "Xe Ba Gác", icon = "🛺" },
	{ ma = "XeLoi", loai = "Xe", ten = "Xe Lôi", icon = "🛺" },
	{ ma = "HoaiCoBachBach", loai = "Xe", ten = "Hoài Cổ Bạch Bạch", icon = "🛵" },
	{ ma = "TemHoaDao", loai = "Tem", ten = "Tem Hoa Đào", icon = "🌸" },
	{ ma = "TemNgoiSao", loai = "Tem", ten = "Tem Ngôi Sao", icon = "⭐" },
	{ ma = "TemRongMay", loai = "Tem", ten = "Tem Rồng Mây", icon = "🐉" },
	{ ma = "TemDenLong", loai = "Tem", ten = "Tem Đèn Lồng", icon = "🏮" },
	{ ma = "CoiVitCon", loai = "Coi", ten = "Còi Vịt Con", icon = "🦆", toc = 1.7 },
	{ ma = "CoiKenDong", loai = "Coi", ten = "Còi Kèn Đồng", icon = "🎺", toc = 0.7 },
} :: { Qua }
M.TEN_LOAI_QUA = { Xe = "Xe nhiệm vụ", Tem = "Tem xe", Coi = "Còi vui" } :: { [string]: string }

local quaTheoMa: { [string]: Qua } = {}
for _, q in M.HOP do
	quaTheoMa[q.ma] = q
end
function M.LayQua(ma: string): Qua?
	return quaTheoMa[ma]
end

-- các món còn có thể ra (chưa có) + tỉ lệ % của mỗi món (chia đều, công khai)
function M.ConLai(daCo: { [string]: any }): ({ Qua }, number)
	local ds = {}
	for _, q in M.HOP do
		if daCo[q.ma] == nil then
			table.insert(ds, q)
		end
	end
	return ds, if #ds > 0 then 100 / #ds else 0
end

-- ===================== LUẬT ĐỦ CẤP CHO XE NHIỆM VỤ (#35) =====================
-- cấp xe cao nhất người chơi đã TỰ MUA (cửa hàng / Chợ xe cũ). Lấy số lớn hơn giữa số đã ghi (đã bán xe vẫn giữ) và xe đang có.
function M.CapDaMua(du: any): number
	local cap = 1
	local cc = du and du.ChamChi
	if cc and typeof(cc.DaMuaCap) == "number" then
		cap = math.max(cap, cc.DaMuaCap)
	end
	for _, xe in (du and du.Xe) or {} do
		if xe.NguonGoc == "Mua" or xe.NguonGoc == "ChoXeCu" then
			local ts = ThongSoXe.Lay(xe.Mau)
			if ts then
				cap = math.max(cap, ts.cap)
			end
		end
	end
	return cap
end

-- xe nhiệm vụ này lái được chưa: (được không, lý do nếu không)
function M.DuCapXe(ts: any, du: any): (boolean, string?)
	if not ts or ts.cap <= 1 then
		return true, nil
	end
	local tenCap = string.lower(ThongSoXe.TEN_CAP[ts.cap] or ("cấp " .. ts.cap))
	if M.CapDaMua(du) < ts.cap then
		return false, string.format("Xe nhiệm vụ %s: tự mua 1 %s (hoặc xe cấp cao hơn) trước rồi mới lái được", ts.ten, tenCap)
	end
	local bang = du and du.BangLai
	if ts.bang ~= "" and not (bang and bang[ts.bang]) then
		return false, string.format("%s cần bằng %s · thi ở trung tâm sát hạch bãi xe Trần Nhật Duật", ts.ten, ts.bang)
	end
	return true, nil
end

-- "3 giờ 12 phút" / "2 ngày 5 giờ" / "45 phút"
function M.DinhDangConLai(giay: number): string
	giay = math.max(0, math.floor(giay))
	local ngay = math.floor(giay / 86400)
	local gio = math.floor(giay % 86400 / 3600)
	local phut = math.floor(giay % 3600 / 60)
	if ngay > 0 then
		return string.format("%d ngày %d giờ", ngay, gio)
	elseif gio > 0 then
		return string.format("%d giờ %d phút", gio, phut)
	end
	return string.format("%d phút", math.max(1, phut))
end

return M
