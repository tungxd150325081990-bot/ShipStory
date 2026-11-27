--!strict
-- DongHoTheGioi (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server (bước 3.6, #93)
-- Đồng hồ thế giới BẢN TỐI GIẢN: 24 phút thực = 1 ngày game (1 phút thực = 1 giờ game, LỘ TRÌNH A2.3).
-- Tính thẳng từ giờ chung của server (workspace:GetServerTimeNow) nên mọi người chơi, mọi máy cùng thấy 1 giờ,
-- không cần gửi gì qua mạng. Chưa có ngày / đêm, đèn đường, mưa (bước 4.1 thêm vào đây).

local DongHo = {}

DongHo.PHUT_THUC_MOI_NGAY = 24
DongHo.LECH_GIO = 7 -- dời mốc cho dễ nhìn (không ảnh hưởng gì)

-- giờ game hiện tại, số thực 0 ≤ giờ < 24 (vd 17.7 = 17:42)
function DongHo.Gio(): number
	local t = workspace:GetServerTimeNow() -- giây, giống nhau trên server và mọi client
	local gioMoiGiay = 24 / (DongHo.PHUT_THUC_MOI_NGAY * 60)
	return (t * gioMoiGiay + DongHo.LECH_GIO) % 24
end

-- "17:42"
function DongHo.DinhDang(gio: number?): string
	local g = gio or DongHo.Gio()
	local h = math.floor(g)
	local m = math.floor((g - h) * 60)
	return string.format("%02d:%02d", h, m)
end

-- hệ số thời điểm theo LỘ TRÌNH D5.5 (chưa có mưa): cao điểm trưa 10–13 và tối 17–20 ×1,2; đêm khuya 23–05 ×1,15
function DongHo.HeSoThoiDiem(gio: number?): (number, string)
	local g = gio or DongHo.Gio()
	if (g >= 10 and g < 13) or (g >= 17 and g < 20) then
		return 1.2, "Cao điểm"
	elseif g >= 23 or g < 5 then
		return 1.15, "Đêm khuya"
	end
	return 1.0, ""
end

-- tháng hiện tại theo NGÀY THẬT giờ Việt Nam (UTC+7), cho món theo mùa
function DongHo.ThangVN(): number
	return tonumber(os.date("!%m", math.floor(workspace:GetServerTimeNow()) + 7 * 3600)) or 1
end

return DongHo
