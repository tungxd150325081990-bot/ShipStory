--!strict
-- SuaNhaKhu1 (ModuleScript, ServerStorage/ServerModules) — FILE SỬA TAY nhà Khu 1 (quyết định #55)
-- Công cụ DungKhu1.DungNha() đọc file này SAU khi dựng nhà từ dữ liệu bản đồ, nên dựng lại bao nhiêu lần cũng không mất chỉnh sửa.
-- Mã nhà: xem Attribute "MaNha" của nhóm nhà trong Explorer (Workspace/Khu1/Nha/CumN/Nha_<mã>).
-- Đơn vị studs (1 stud = 0,28 m), góc tính bằng độ.

local SuaNha = {}

-- Bỏ nhà: ghi mã nhà. Số nhà của nhà bị bỏ để trống, các nhà khác giữ nguyên số.
-- Ví dụ: SuaNha.bo = { 28847036, 28912942 }
SuaNha.bo = {
	1306746732, 1306746735, -- 2 nhà nằm đúng chỗ đặt Cây xăng Phố 1 (bước 1.6, 22/11)
	1510688929, 1510688930, 1510688931, 1510688936, 1510688937, -- 5 nhà nằm đúng chỗ đặt Cây xăng Phố 2
	1255852379, 1255852382, -- 2 nửa nhà chợ Đồng Xuân: thay bằng 1 khối chợ liền (xem SuaNha.them, bước 1.6, 22/11)
	700627473, -- mái che dài nằm trong bãi xe dọc chợ Đồng Xuân (Chợ xe cũ)
	1511147492, -- nhà nhỏ dính sát tường phía đông chợ Đồng Xuân (22/11)
} :: { number }

-- Dời / xoay nhà: [mã nhà] = { dichX, dichZ, xoayDo }
-- Ví dụ: SuaNha.doi = { [28847036] = { 5, 0, 0 } }  -- dời sang phía Đông 5 studs
SuaNha.doi = {
	[1234095154] = { -0.5, -8, 0 }, -- nhà số 7 Ngô Quyền lấn vào lồng cầu thang tập thể số 9 Ngô Quyền → dời dọc phố 8 studs (#101, 28/11)
} :: { [number]: { number } }

-- Đổi số nhà: [mã nhà] = "số mới"
-- Ví dụ: SuaNha.soNha = { [28847036] = "12A" }
SuaNha.soNha = {} :: { [number]: string }

-- Thêm nhà mới: { x, z, rong, sau, gocDo, soTang, loai, soNha, tenPho, mat }
--   loai: 1 nhà ống, 2 nhà tập thể, 3 công trình lớn, 4 di tích
--   soNha: dùng số phụ kiểu "12A" cho nhà chen giữa (không đánh số lại nhà khác)
--   mat: mặt tiền 1 = +X, 2 = -X, 3 = +Z, 4 = -Z (trục của khối nhà); 0 = không gắn biển số
-- Ví dụ: SuaNha.them = { { 700, 760, 14, 40, 0, 3, 1, "12A", "Hàng Bạc", 3 } }
SuaNha.them = {
	-- mã -1: chợ Đồng Xuân 1 khối liền (gộp 2 nửa cũ, lấp lối giữa), 5 tầng, công trình lớn; điểm chức năng 17 gắn vào nhà này
	-- mặt bắc lùi 3,5 studs để không đè lên vỉa hè (22/11)
	{ -880.5, -2635.7, 480.4, 270.5, 23.72, 5, 3, "", "", 0 },
} :: { { any } }

return SuaNha
