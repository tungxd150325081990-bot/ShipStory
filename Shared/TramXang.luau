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
}

local TramXang = {}
TramXang.BAN_KINH = 16 -- studs (≈ 4,5 m) quanh tâm làn
-- tâm làn cách mặt tiền bao nhiêu studs: cây xăng nằm trong sân (có sẵn đảo bơm, mái che từ bước 1.6) nên 10 studs
-- (≈ 2,8 m, cạnh đảo bơm); trạm sạc ở vỉa hè cạnh quán trà đá nên lùi ra mép lòng đường 15 studs (≈ 4,2 m)
TramXang.CACH_MAT_TIEN = { Xang = 10, Sac = 15 }

local DS: { Tram } = {}
for _, d in DiemKhu1.diem do
	local ten = tostring(d[3])
	local loai = if string.find(ten, "^Cây xăng") then "Xang" elseif string.find(ten, "^Trạm sạc") then "Sac" else nil
	if loai then
		local phap = Vector2.new(d[8], d[9])
		phap = if phap.Magnitude > 0.01 then phap.Unit else Vector2.new(0, 1)
		local mat = Vector2.new(d[6], d[7])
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
	if t and kc <= TramXang.BAN_KINH then
		return t
	end
	return nil
end

return TramXang
