--!strict
-- BienSo (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server — bước 3.12 (#122)
-- Quy tắc biển số kiểu Hà Nội "29-SP xxx.xx" (#47):
--   • Mỗi xe máy 1 biển ngẫu nhiên miễn phí lúc mua (xe đạp không có biển).
--   • Biển mua thêm là CỦA NGƯỜI CHƠI (kho biển, tối đa 2 × số chỗ gara), gắn vào xe nào tùy ý ở nhà xe;
--     bán xe thì biển mua tự về kho.
--   • Tự chọn số thường: 200.000đ tiền game, mua ở quầy biển số của cửa hàng xe. Chỉ nhập 5 chữ số.
--   • Số đẹp (lặp, gánh, sảnh, tứ quý, ngũ quý) bán bằng Robux ở Giai đoạn 7 (cùng quầy); bước này chỉ nhận ra và báo "mở bán sau".
--   • Không độc quyền (nhiều người dùng chung 1 số được), không bán lại, không cầm được.
-- Client dùng để xem trước; SERVER mới là bên quyết định nhóm số, giá, chặn số nhạy cảm.

local BienSo = {}

BienSo.DAU = "29-SP" -- đầu biển (Hà Nội)
BienSo.GIA_THUONG = 200000 -- đ, tự chọn số thường (#47)
BienSo.KHO_MOI_CHO = 2 -- kho tối đa = 2 × số chỗ gara (gara tối đa 5 chỗ → 10 biển)

-- tên các nhóm (trung tính, không dùng chữ kiểu mê tín, #47)
BienSo.TEN_NHOM = {
	Thuong = "Số thường",
	Lap = "Số lặp",
	Ganh = "Số gánh",
	Sanh = "Số sảnh",
	TuQuy = "Tứ quý",
	NguQuy = "Ngũ quý",
}

-- dãy số nhạy cảm (ký hiệu thù ghét trên mạng…) — server chặn, client chỉ báo trước
local CHAN = { "1488", "6969" }

-- "12345" → "29-SP 123.45"
function BienSo.DinhDang(so5: string): string
	return string.format("%s %s.%s", BienSo.DAU, string.sub(so5, 1, 3), string.sub(so5, 4, 5))
end

-- chuỗi người chơi gõ có đúng 5 chữ số không
function BienSo.HopLe(so5: any): boolean
	return typeof(so5) == "string" and string.match(so5, "^%d%d%d%d%d$") ~= nil
end

function BienSo.BiChan(so5: string): boolean
	for _, c in CHAN do
		if string.find(so5, c, 1, true) then
			return true
		end
	end
	return false
end

-- Nhóm số (ưu tiên nhóm hiếm hơn trước). Trả về mã nhóm: "Thuong" / "Lap" / "Ganh" / "Sanh" / "TuQuy" / "NguQuy"
function BienSo.PhanLoai(so5: string): string
	local d = {}
	for i = 1, 5 do
		d[i] = tonumber(string.sub(so5, i, i)) :: number
	end
	if d[1] == d[2] and d[2] == d[3] and d[3] == d[4] and d[4] == d[5] then
		return "NguQuy" -- 888.88
	end
	if d[2] == d[3] and d[3] == d[4] and d[4] == d[5] then
		return "TuQuy" -- 5.2222 (4 số cuối giống nhau)
	end
	local tien, lui = true, true
	for i = 2, 5 do
		tien = tien and d[i] == d[i - 1] + 1
		lui = lui and d[i] == d[i - 1] - 1
	end
	if tien or lui then
		return "Sanh" -- 123.45 hoặc 987.65
	end
	if d[1] == d[5] and d[2] == d[4] then
		return "Ganh" -- đối xứng 123.21
	end
	if d[2] == d[4] and d[3] == d[5] and d[2] ~= d[3] then
		return "Lap" -- 1.2121 (2 cặp số cuối lặp lại)
	end
	return "Thuong"
end

function BienSo.KhoToiDa(soChoGara: number): number
	return BienSo.KHO_MOI_CHO * soChoGara
end

-- "29-SP 123.45" → dòng 1 / dòng 2 để in lên biển xe 2 dòng
function BienSo.HaiDong(bien: string): string
	local d1, d2 = string.match(bien, "^(%S+)%s+(%S+)$")
	return if d1 and d2 then d1 .. "\n" .. d2 else bien
end

return BienSo
