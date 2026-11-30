--!strict
-- KinhNghiem (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server (bước 3.11, #113)
-- Cấp shipper tính từ TỔNG EXP (hồ sơ lưu tổng EXP, cấp suy ra từ đó → không bao giờ lệch nhau).
--   • Mỗi đơn giao xong +10 EXP; khách chấm 5 sao +5 nữa (server cộng, client chỉ hiển thị).
--   • Lên từ cấp n sang n+1 cần 30 + 10 × n EXP:
--       cấp 3 ≈ 9 đơn · cấp 5 ≈ 22 · cấp 8 ≈ 49 · cấp 10 ≈ 72 · cấp 12 ≈ 99 · cấp 15 ≈ 147 đơn (chưa tính thưởng 5 sao).
--   • Dùng cho: điều kiện mua xe (cấp shipper 3 / 5 / 8 / 10 / 12 / 15) và thưởng mặc cả ở Chợ xe cũ (+1% mỗi 5 cấp).
--   Mọi con số cân bằng lại ở bước 6.7.

local KinhNghiem = {}

KinhNghiem.EXP_MOI_DON = 10
KinhNghiem.EXP_THEM_5_SAO = 5
KinhNghiem.CAP_TOI_DA = 99

-- EXP cần để lên từ cấp n sang cấp n + 1
function KinhNghiem.CanLen(n: number): number
	return 30 + 10 * n
end

-- (cấp, EXP đã có trong cấp hiện tại, EXP cần để lên cấp kế) tính từ tổng EXP
function KinhNghiem.TuTong(tong: number): (number, number, number)
	local cap, con = 1, math.max(0, math.floor(tong))
	while cap < KinhNghiem.CAP_TOI_DA and con >= KinhNghiem.CanLen(cap) do
		con -= KinhNghiem.CanLen(cap)
		cap += 1
	end
	return cap, con, KinhNghiem.CanLen(cap)
end

return KinhNghiem
