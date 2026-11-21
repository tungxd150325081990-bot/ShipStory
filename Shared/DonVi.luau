--!strict
-- DonVi (ModuleScript, ReplicatedStorage/Shared)
-- Dùng chung client + server: đổi đơn vị studs <-> m / km / km/h và định dạng chữ hiển thị.
-- Quy ước ShipStory: 1 stud = 0,28 m. Trong code luôn dùng studs, chỉ đổi khi hiển thị cho người chơi.

local DonVi = {}

DonVi.MET_MOI_STUD = 0.28

-- ===== Khoảng cách =====

function DonVi.StudsSangMet(studs: number): number
	return studs * DonVi.MET_MOI_STUD
end

function DonVi.MetSangStuds(met: number): number
	return met / DonVi.MET_MOI_STUD
end

function DonVi.StudsSangKm(studs: number): number
	return studs * DonVi.MET_MOI_STUD / 1000
end

function DonVi.KmSangStuds(km: number): number
	return km * 1000 / DonVi.MET_MOI_STUD
end

-- ===== Tốc độ =====
-- studs/giây -> m/giây (x 0,28) -> km/h (x 3,6)

function DonVi.StudsGiaySangKmh(studsMoiGiay: number): number
	return studsMoiGiay * DonVi.MET_MOI_STUD * 3.6
end

function DonVi.KmhSangStudsGiay(kmh: number): number
	return kmh / 3.6 / DonVi.MET_MOI_STUD
end

-- ===== Định dạng chữ =====

-- Thêm dấu chấm ngăn cách hàng nghìn: 74600 -> "74.600"
function DonVi.ThemDauCham(so: number): string
	local am = so < 0
	local nguyen = math.floor(math.abs(so) + 0.5)
	local chuoi = string.format("%d", nguyen)
	local dao = string.reverse(chuoi)
	local coCham = string.gsub(dao, "(%d%d%d)", "%1.")
	local ketQua = string.reverse(coCham)
	if string.sub(ketQua, 1, 1) == "." then
		ketQua = string.sub(ketQua, 2)
	end
	return if am then "-" .. ketQua else ketQua
end

-- Tiền: 74600 -> "74.600đ"
function DonVi.DinhDangTien(soTien: number): string
	return DonVi.ThemDauCham(soTien) .. "đ"
end

-- Số thập phân kiểu Việt Nam (dấu phẩy), 1 chữ số lẻ: 1.25 -> "1,3"
local function motSoLe(so: number): string
	local chuoi = string.format("%.1f", so)
	return (string.gsub(chuoi, "%.", ","))
end

-- Khoảng cách: dưới 1 km hiện mét (làm tròn 10 m), từ 1 km hiện km 1 số lẻ
-- 1250 studs -> "350 m"; 5000 studs -> "1,4 km"
function DonVi.DinhDangKhoangCach(studs: number): string
	local met = DonVi.StudsSangMet(math.max(studs, 0))
	if met < 1000 then
		local tron = math.floor(met / 10 + 0.5) * 10
		return string.format("%d m", tron)
	end
	return motSoLe(met / 1000) .. " km"
end

-- Tốc độ: studs/giây -> "35 km/h"
function DonVi.DinhDangTocDo(studsMoiGiay: number): string
	local kmh = math.floor(DonVi.StudsGiaySangKmh(math.abs(studsMoiGiay)) + 0.5)
	return string.format("%d km/h", kmh)
end

-- Thời gian: 125 giây -> "2:05"; từ 1 giờ trở lên -> "1:02:05"
function DonVi.DinhDangThoiGian(giay: number): string
	local tong = math.max(0, math.floor(giay + 0.5))
	local gio = tong // 3600
	local phut = (tong % 3600) // 60
	local s = tong % 60
	if gio > 0 then
		return string.format("%d:%02d:%02d", gio, phut, s)
	end
	return string.format("%d:%02d", phut, s)
end

return DonVi
