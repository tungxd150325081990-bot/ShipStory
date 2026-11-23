--!strict
-- DenTinHieu (ModuleScript) — ReplicatedStorage/Shared/DenTinHieu
-- Tính màu đèn giao thông và số giây đếm ngược theo ĐỒNG HỒ CHUNG của server (workspace:GetServerTimeNow()),
-- nên mọi người chơi thấy cùng một màu. Dùng chung cho:
--   • Client/DenGiaoThong: đổi màu bóng đèn + số đếm ngược (hiển thị);
--   • server (Giai đoạn 4): CSGT xét lỗi vượt đèn đỏ — server tự tính, không tin client.
-- Quyết định #67. Mỗi ngã tư 2 pha xen kẽ (pha 1 trục chính, pha 2 đường cắt ngang):
--   pha 1 XANH → VÀNG 3 giây → cả 2 pha ĐỎ 2 giây → pha 2 XANH → VÀNG 3 giây → cả 2 pha ĐỎ 2 giây → lặp lại.
-- Hai hướng cắt nhau không bao giờ cùng xanh.

local DenTinHieu = {}

DenTinHieu.VANG = 3 -- giây đèn vàng
DenTinHieu.DO_CHUNG = 2 -- giây cả 2 pha cùng đỏ (cho xe đang ở giữa ngã tư kịp đi hết)

export type Mau = "Xanh" | "Vang" | "Do"

-- Độ dài 1 vòng đèn (giây)
function DenTinHieu.ChuKy(xanh1: number, xanh2: number): number
	return xanh1 + xanh2 + 2 * (DenTinHieu.VANG + DenTinHieu.DO_CHUNG)
end

-- Màu đèn của 1 pha tại thời điểm t (giây, đồng hồ server) và số giây còn lại để hiện lên bảng đếm ngược:
--   đang xanh: số giây xanh còn lại; đang đỏ: số giây tới lúc được đi; đang vàng: số giây vàng còn lại.
function DenTinHieu.TrangThai(pha: number, xanh1: number, xanh2: number, lech: number, t: number): (Mau, number)
	local ck = DenTinHieu.ChuKy(xanh1, xanh2)
	local s = (t + lech) % ck
	-- pha 2 bắt đầu xanh sau khi pha 1 xong xanh + vàng + đỏ chung
	local xanh = xanh1
	if pha == 2 then
		s = (s - (xanh1 + DenTinHieu.VANG + DenTinHieu.DO_CHUNG)) % ck
		xanh = xanh2
	end
	if s < xanh then
		return "Xanh", xanh - s
	elseif s < xanh + DenTinHieu.VANG then
		return "Vang", xanh + DenTinHieu.VANG - s
	else
		return "Do", ck - s
	end
end

return DenTinHieu
