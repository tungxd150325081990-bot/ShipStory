--!strict
-- NhaTroChung (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server (bước 4.6, #131)
-- Mọi con số của TIỀN TRỌ + NGỦ ở 1 chỗ, và 1 hàm tính trạng thái kỳ trọ để client hiển thị y hệt server kiểm tra.
-- Thời gian tính bằng ĐỒNG HỒ CÁ NHÂN (TgChoi, giây chơi online — chỉ chạy khi online, #13 / #81).
--   • Kỳ trọ thứ n = [MocBD + n × KY, MocBD + (n+1) × KY). Kỳ 0 MIỄN PHÍ (người mới, chủ dự án chốt 06/12).
--   • DaDong = kỳ cao nhất đã đóng (kỳ 0 coi như đã đóng). Nợ = n − DaDong, tối đa NO_TOI_DA kỳ (không nợ chồng nợ mãi).
--   • Còn ≤ NHAC_TRUOC giây là được đóng trước kỳ sau. Trễ thì ân hạn AN_HAN giây, quá ân hạn thì không được về phòng ngủ.
--   • Ngủ: mỗi kỳ 1 lần (DaNguKy = n), năng lượng về 100.

local NhaTroChung = {}

NhaTroChung.GIA = 150000 -- đ mỗi kỳ (đã gồm tiền gửi xe, #118)
NhaTroChung.KY = 60 * 60 -- 60 phút chơi
NhaTroChung.NHAC_TRUOC = 20 * 60 -- cô chủ nhắn trước 20 phút, từ lúc này đóng trước được
NhaTroChung.AN_HAN = 20 * 60 -- ân hạn 20 phút sau khi tới hạn
NhaTroChung.NO_TOI_DA = 2 -- nợ tối đa 2 kỳ (300.000đ)
NhaTroChung.KC_QUAY = 16 -- studs: đứng cách quầy cô chủ trọ ≤ 16 (≈ 4,5 m) mới đóng ở quầy được
NhaTroChung.KC_CUA = 9 -- studs: đứng cách cửa phòng mình ≤ 9 (≈ 2,5 m) mới về phòng ngủ được
NhaTroChung.GIAY_NGU = 3.5 -- giây cảnh ngủ (màn hình tối, "Zzz…")

export type TrangThai = {
	n: number, -- kỳ hiện tại
	daDong: number, -- kỳ cao nhất đã đóng (đã áp trần nợ)
	no: number, -- số kỳ đang nợ (0–2)
	con: number, -- giây tới hết kỳ hiện tại
	anHanCon: number?, -- đang nợ: còn bao nhiêu giây ân hạn (âm = đã quá ân hạn)
	quaAnHan: boolean,
	dongDuoc: boolean, -- bây giờ có đóng được không (đang nợ, hoặc sắp tới kỳ mới)
	tienDong: number, -- số tiền đóng nếu bấm bây giờ
	dongTruoc: boolean, -- đóng trước cho kỳ sau
	nguDuoc: boolean,
	lyDoKhongNgu: string?,
}

function NhaTroChung.TinhTrangThai(tgChoi: number, mocBD: number, daDong: number, daNguKy: number): TrangThai
	local K = NhaTroChung.KY
	local n = math.max(0, math.floor((tgChoi - mocBD) / K))
	daDong = math.max(daDong, n - NhaTroChung.NO_TOI_DA)
	local no = math.max(0, n - daDong)
	local con = mocBD + (n + 1) * K - tgChoi
	local anHanCon: number? = nil
	local quaAnHan = false
	if no > 0 then
		local batDauNo = mocBD + (daDong + 1) * K -- lúc bắt đầu nợ kỳ đầu tiên chưa đóng
		anHanCon = batDauNo + NhaTroChung.AN_HAN - tgChoi
		quaAnHan = (anHanCon :: number) <= 0
	end
	local dongDuoc, tienDong, dongTruoc = false, 0, false
	if no > 0 then
		dongDuoc, tienDong = true, no * NhaTroChung.GIA
	elseif daDong <= n and con <= NhaTroChung.NHAC_TRUOC then
		dongDuoc, tienDong, dongTruoc = true, NhaTroChung.GIA, true
	end
	local lyDo: string? = nil
	if quaAnHan then
		lyDo = "Cháu đóng tiền trọ rồi hẵng về ngủ nhé!"
	elseif daNguKy == n then
		lyDo = "Kỳ này cháu ngủ rồi, ra quán trà đá nghỉ chân đi!"
	end
	return {
		n = n, daDong = daDong, no = no, con = con, anHanCon = anHanCon, quaAnHan = quaAnHan,
		dongDuoc = dongDuoc, tienDong = tienDong, dongTruoc = dongTruoc,
		nguDuoc = lyDo == nil, lyDoKhongNgu = lyDo,
	}
end

return NhaTroChung
