--!strict
-- TramXang (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server (bước 3.3, #85)
-- Danh sách cây xăng và trạm sạc lấy từ Shared/DiemKhu1 (tên bắt đầu bằng "Cây xăng" / "Trạm sạc").
-- Mỗi trạm có 1 "làn" trên lòng đường trước mặt tiền: đứng trong làn (bán kính BAN_KINH) thì đổ xăng / sạc được.
-- Server dùng chính danh sách này để kiểm tra vị trí — client không tự báo "đã ở cây xăng".

local DiemKhu1 = require(script.Parent:WaitForChild("DiemKhu1")) :: any

export type Tram = {
	so: number, -- số điểm trong DiemKhu1
	loai: string, -- "Xang" / "Sac"
	ten: string, -- tên ngắn, vd "Cây xăng Phố 2"
	mat: Vector2, -- điểm giữa mặt tiền (x, z)
	phap: Vector2, -- hướng từ mặt tiền ra đường (vector đơn vị)
	tam: Vector2, -- tâm làn đổ xăng / sạc (x, z)
	gara: boolean?, -- #115: ô sạc dưới mái che sân nhà trọ (sạc chậm, nửa giá)
	banKinh: number?, -- bán kính riêng của làn (không có thì dùng BAN_KINH)
}

local TramXang = {}
TramXang.BAN_KINH = 16 -- studs (≈ 4,5 m) quanh tâm làn
-- tâm làn cách mặt tiền bao nhiêu studs: cây xăng nằm trong sân (có sẵn đảo bơm, mái che từ bước 1.6) nên 10 studs
-- (≈ 2,8 m, cạnh đảo bơm); trạm sạc ở vỉa hè cạnh quán trà đá nên lùi ra mép lòng đường 15 studs (≈ 4,2 m)
TramXang.CACH_MAT_TIEN = { Xang = 10, Sac = 15 }
-- Sạc ở gara nhà trọ (#40, #113, #115): đầy từ cạn trong 3 phút, giá bằng nửa trạm sạc.
-- Dùng chung cho: xe nằm trong gara (CuaHangXe) và xe đỗ ở ô sạc dưới mái che sân nhà trọ (XeService).
TramXang.SAC_GARA = { giay = 180, heSoGia = 0.5 }
-- số giây cần để sạc thêm `thieu` % ở ô sạc nhà trọ (tối thiểu 20 giây)
function TramXang.TgSacGara(thieu: number): number
	return math.max(20, math.ceil(TramXang.SAC_GARA.giay * thieu / 100))
end

-- dời trạm dọc phố (studs, theo hướng "doc" = (−phap.Y, phap.X); trụ sạc vốn lệch +7 theo hướng này) — #129
TramXang.DOI_DOC_PHO = { [25] = 30, [26] = 30 } :: { [number]: number }

local DS: { Tram } = {}
for _, d in DiemKhu1.diem do
	local ten = tostring(d[3])
	local loai = if string.find(ten, "^Cây xăng") then "Xang" elseif string.find(ten, "^Trạm sạc") then "Sac" else nil
	if loai then
		local phap = Vector2.new(d[8], d[9])
		phap = if phap.Magnitude > 0.01 then phap.Unit else Vector2.new(0, 1)
		local mat = Vector2.new(d[6], d[7])
		-- #129: 2 trạm sạc cạnh quán trà đá (bờ hồ, Trần Nhật Duật) dời dọc phố ~30 studs (≈ 8,4 m) cho khỏi chồng lên
		-- quán (trước đây nút "cắm sạc" và "ngồi uống trà" đè nhau). Vẫn "cạnh quán trà đá" theo #40.
		local lechDoc = TramXang.DOI_DOC_PHO[d[1]]
		if lechDoc then
			mat += Vector2.new(-phap.Y, phap.X) * lechDoc
		end
		table.insert(DS, {
			so = d[1],
			loai = loai,
			ten = string.match(ten, "^(.-)%s*%(") or ten,
			mat = mat,
			phap = phap,
			tam = mat + phap * TramXang.CACH_MAT_TIEN[loai],
		})
	end
end

-- Ô sạc dưới mái che sân nhà trọ (#115). Toạ độ theo khu đất của ServerModules/DungNhaTro: s = từ cổng vào trong sân,
-- t = dọc phố (cổng ở t = 120). 6 ô đỗ trước 6 trụ sạc xanh (trụ ở t = 32, ô đỗ tới t = 52).
local O_SAC_S = { 25, 37, 49, 64, 76, 88 }
local O_SAC_T, CONG_T = 42, 120
for _, d in DiemKhu1.diem do
	if d[4] == "nhatro" then
		local ra = Vector2.new(d[8], d[9])
		if ra.Magnitude > 0.01 then
			local es = -ra.Unit -- từ cổng vào trong sân
			local et = Vector2.new(-es.Y, es.X) -- dọc phố
			local cong = Vector2.new(d[6], d[7])
			for i, s in O_SAC_S do
				local tam = cong + es * s + et * (O_SAC_T - CONG_T)
				table.insert(DS, {
					so = d[1],
					loai = "Sac",
					ten = "Ô sạc nhà trọ " .. i,
					mat = tam,
					phap = -et,
					tam = tam,
					gara = true,
					banKinh = 9,
				})
			end
		end
	end
end
TramXang.DS = DS

-- Trạm gần nhất (theo loại nếu có) và khoảng cách ngang (studs) tới tâm làn
function TramXang.GanNhat(p: Vector3, loai: string?): (Tram?, number)
	local tot, kc = nil :: Tram?, math.huge
	for _, t in DS do
		if not loai or t.loai == loai then
			local k = (Vector2.new(p.X, p.Z) - t.tam).Magnitude
			if k < kc then
				tot, kc = t, k
			end
		end
	end
	return tot, kc
end

-- Đang đứng trong làn của trạm loại `loai`?
function TramXang.TrongLan(p: Vector3, loai: string): Tram?
	local t, kc = TramXang.GanNhat(p, loai)
	if t and kc <= (t.banKinh or TramXang.BAN_KINH) then
		return t
	end
	return nil
end

return TramXang
