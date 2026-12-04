--!strict
-- DongHoTheGioi (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server (bước 3.6 #93, bước 4.1 #124)
-- Đồng hồ thế giới: 24 phút thực = 1 ngày game (1 phút thực = 1 giờ game, LỘ TRÌNH A2.3).
-- Tính thẳng từ giờ chung của server (workspace:GetServerTimeNow) nên mọi người chơi, mọi máy cùng thấy 1 giờ,
-- không cần gửi gì qua mạng.
-- 4.1 (#124): thời tiết do SERVER quyết định (ServerModules/ThoiTiet) và ghi vào Attribute của workspace:
--   ThoiTiet = "" (tạnh) / "SapMua" (30 giây trước khi mưa, trời tối dần) / "Mua"
--   MuaTu, MuaDen = mốc giờ server (GetServerTimeNow) lúc bắt đầu / hết mưa
-- Client chỉ đọc để vẽ hiệu ứng; tiền công ×1,25 khi mưa do server tính lúc tạo đơn.

local DongHo = {}

DongHo.PHUT_THUC_MOI_NGAY = 24
DongHo.LECH_GIO = 7 -- dời mốc cho dễ nhìn (không ảnh hưởng gì)
DongHo.HE_SO_MUA = 1.25 -- tiền công khi trời mưa (D5.5); cộng dồn với cao điểm / đêm khuya, trần ×1,4 ở OrderService

-- giờ lên đèn / tắt đèn (đèn đường + đèn xe)
DongHo.GIO_LEN_DEN = 18.5
DongHo.GIO_TAT_DEN = 5.5

-- giờ game hiện tại, số thực 0 ≤ giờ < 24 (vd 17.7 = 17:42)
local laStudio = game:GetService("RunService"):IsStudio()
function DongHo.Gio(): number
	-- CHỈ TRONG STUDIO: đặt Attribute workspace.GioThu (vd 12 hoặc 18.4) để xem thử 1 giờ cố định; xóa Attribute để chạy lại
	if laStudio then
		local thu = workspace:GetAttribute("GioThu")
		if typeof(thu) == "number" then
			return thu % 24
		end
	end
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

-- "" / "SapMua" / "Mua"
function DongHo.ThoiTiet(): string
	local v = workspace:GetAttribute("ThoiTiet")
	return if typeof(v) == "string" then v else ""
end

function DongHo.DangMua(): boolean
	return DongHo.ThoiTiet() == "Mua"
end

-- trời tối (đèn đường + đèn xe bật): từ 18:30 tới 05:30
function DongHo.TroiToi(gio: number?): boolean
	local g = gio or DongHo.Gio()
	return g >= DongHo.GIO_LEN_DEN or g < DongHo.GIO_TAT_DEN
end

-- hệ số thời điểm theo LỘ TRÌNH D5.5: cao điểm trưa 10–13 và tối 17–20 ×1,2; đêm khuya 23–05 ×1,15; mưa ×1,25
-- (cộng dồn bằng phép nhân; OrderService chặn trần ×1,4)
function DongHo.HeSoThoiDiem(gio: number?, coMua: boolean?): (number, string)
	local g = gio or DongHo.Gio()
	local hs, ten = 1.0, ""
	if (g >= 10 and g < 13) or (g >= 17 and g < 20) then
		hs, ten = 1.2, "Cao điểm"
	elseif g >= 23 or g < 5 then
		hs, ten = 1.15, "Đêm khuya"
	end
	local mua = if coMua == nil then DongHo.DangMua() else coMua
	if mua then
		hs *= DongHo.HE_SO_MUA
		ten = if ten ~= "" then (ten .. " + Mưa") else "Trời mưa"
	end
	return hs, ten
end

-- tháng hiện tại theo NGÀY THẬT giờ Việt Nam (UTC+7), cho món theo mùa
function DongHo.ThangVN(): number
	return tonumber(os.date("!%m", math.floor(workspace:GetServerTimeNow()) + 7 * 3600)) or 1
end

return DongHo
