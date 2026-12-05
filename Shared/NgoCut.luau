--!strict
-- NgoCut (ModuleScript, ReplicatedStorage/Shared) — bước 4.4 (#41, #52, #127), dùng chung client + server
-- 5 ngõ cụt Khu 1. Mỗi ngõ (trừ Ngõ 22 Hàng Vôi: phía sau không có phố nào đủ gần) có 1 "lối tắt giả": app chỉ đường
-- tưởng ngõ thông sang phố bên kia (như bản đồ cũ chưa cập nhật). Đơn bị "dính" thì tuyến đi vào ngõ; đi được ~2/3 ngõ
-- thì hiện "⛔ Ngõ cụt", app tìm đường khác, server cộng bù thời gian. Ngõ đã vào 1 lần được đánh dấu vĩnh viễn.
-- Dữ liệu ngõ tìm theo TÊN trong Shared/BanDoKhu1 (loại 5) nên dựng lại bản đồ không phải sửa file này.
local Shared = script.Parent
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local TimDuong = require(Shared:WaitForChild("TimDuong") :: ModuleScript) :: any

export type Ngo = {
	ma: string, ten: string, doan: number, nutVao: number, nutCut: number,
	cuoi: Vector2, dau: Vector2, dai: number, -- cuối ngõ (chỗ cụt), đầu ngõ (chỗ rẽ vào), chiều dài (studs)
	nutGia: number?, giaP: Vector2?, -- lối tắt giả: nút phố bên kia
}

local NgoCut = {}
NgoCut.HUY_HIEU = "ThoDiaPhoCo"
NgoCut.TEN_HUY_HIEU = "🏅 Thổ địa phố cổ"
local DS_TEN = {
	{ ma = "C1", ten = "Ngõ Phủ Doãn" },
	{ ma = "C2", ten = "Ngõ Hài Tượng" },
	{ ma = "C3", ten = "Ngõ Hàng Khoai 1" },
	{ ma = "C4", ten = "Ngõ 22 Phố Hàng Vôi", hien = "Ngõ 22 Hàng Vôi", khongBay = true },
	{ ma = "C5", ten = "Ngõ 14 Lê Phụng Hiểu" },
}
NgoCut.DS = {} :: { Ngo }
NgoCut.TheoMa = {} :: { [string]: Ngo }

do
	local bac: { [number]: number } = {}
	for _, d in BanDo.doan do
		bac[d[1]] = (bac[d[1]] or 0) + 1
		bac[d[2]] = (bac[d[2]] or 0) + 1
	end
	local function nut(i: number): Vector2
		return Vector2.new(BanDo.nut[i][1], BanDo.nut[i][2])
	end
	for _, mt in DS_TEN do
		for i, d in BanDo.doan do
			if d[4] == 5 and BanDo.ten[d[3]] == mt.ten then
				-- đầu cụt = nút chỉ có 1 đoạn nối
				local nutCut, nutVao = d[2], d[1]
				if (bac[d[1]] or 0) == 1 then
					nutCut, nutVao = d[1], d[2]
				end
				local ds = TimDuong.DiemDoan[i]
				local tl = TimDuong.TichLuyDoan[i]
				local cuoi, dau = nut(nutCut), nut(nutVao)
				-- hướng đi vào ngõ ở đoạn cuối
				local truoc = if nutCut == d[2] then ds[#ds - 1] else ds[2]
				local h = (cuoi - truoc)
				h = if h.Magnitude > 0.01 then h.Unit else Vector2.new(1, 0)
				local nutGia, giaP = nil, nil
				if not mt.khongBay then
					local tot = math.huge
					for k = 1, #BanDo.nut do
						if k ~= nutCut and k ~= nutVao and (bac[k] or 0) >= 2 then
							local v = nut(k) - cuoi
							local L = v.Magnitude
							if L > 5 and L < 260 and v:Dot(h) / L > 0.2 and L < tot then
								tot, nutGia, giaP = L, k, nut(k)
							end
						end
					end
				end
				local ngo: Ngo = {
					ma = mt.ma, ten = mt.hien or mt.ten, doan = i, nutVao = nutVao, nutCut = nutCut,
					cuoi = cuoi, dau = dau, dai = tl[#tl], nutGia = nutGia, giaP = giaP,
				}
				table.insert(NgoCut.DS, ngo)
				NgoCut.TheoMa[mt.ma] = ngo
				break
			end
		end
	end
end
NgoCut.TONG = #NgoCut.DS

-- lối tắt giả cho TimDuong.Tim (tham số thứ 4): chỉ đi được từ cuối ngõ sang phố bên kia.
-- App tưởng đây là ngõ thông nên tính đi nhanh hơn ngõ thường 1,4 lần (dễ "dính" hơn một chút).
function NgoCut.CanhGia(dsMa: { string }): { any }
	local kq = {}
	for _, ma in dsMa do
		local n = NgoCut.TheoMa[ma]
		if n and n.nutGia and n.giaP then
			table.insert(kq, { ma = ma, tu = n.nutCut, toi = n.nutGia, pA = n.cuoi, pB = n.giaP, ten = n.ten, giay = (n.giaP - n.cuoi).Magnitude / (TimDuong.TocDoDoan(n.doan) * 1.4) })
		end
	end
	return kq
end

-- p đang ở phần cuối ngõ (đã đi được ≥ tiLe chiều dài ngõ)? trả về mã ngõ hoặc nil. Nhẹ: chỉ xét 5 ngõ.
function NgoCut.OCuoiNgo(p: Vector2, tiLe: number): string?
	for _, n in NgoCut.DS do
		local conLai = n.dai * (1 - tiLe)
		if (p - n.cuoi).Magnitude <= conLai + 8 then
			-- xác nhận đang ở trong lòng ngõ (cách polyline của ngõ ≤ 9 studs), không phải nhà phố bên cạnh
			local ds = TimDuong.DiemDoan[n.doan]
			for k = 1, #ds - 1 do
				local a, b = ds[k], ds[k + 1]
				local ab = b - a
				local L2 = ab:Dot(ab)
				local t = if L2 > 0 then math.clamp((p - a):Dot(ab) / L2, 0, 1) else 0
				if (p - (a + ab * t)).Magnitude <= 9 then
					return n.ma
				end
			end
		end
	end
	return nil
end

-- danh sách mã đã biết từ chuỗi Attribute "NgoCutDaBiet" ("C1,C3")
function NgoCut.DocDaBiet(chuoi: any): { [string]: boolean }
	local kq = {}
	if typeof(chuoi) == "string" then
		for ma in chuoi:gmatch("[^,]+") do
			kq[ma] = true
		end
	end
	return kq
end

return NgoCut
