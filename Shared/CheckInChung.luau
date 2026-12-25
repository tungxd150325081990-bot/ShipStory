--!strict
-- CheckInChung (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server — bước 5.9 (khung chụp ảnh check-in)
-- Bảng số của 3 chỗ chụp ảnh: chỗ đứng, chỗ dựng xe, góc máy, màu khung, chỗ đặt biển 📸, danh sách dáng.
--   • Client/CheckIn đọc để hiện nút, đặt máy quay, vẽ khung ảnh. ServerModules/CheckInService đọc để kiểm tra khoảng cách.
--   • ServerModules/DungCheckIn (công cụ Edit) đọc để dựng biển, vòng sáng, đèn lồng, vòm gầm cầu.
-- Tọa độ studs (X = Đông, Z = Nam), mặt đất y = 4. Sửa góc máy thì chỉ sửa ở đây.
-- Mã chỗ ("ma") đã lưu vào hồ sơ người chơi (SoTay.CheckIn): KHÔNG đổi.

local M = {}

export type Cho = {
	ma: string, ten: string, moTa: string,
	mau: Color3, -- màu khung ảnh
	dung: Vector3, -- chỗ nhân vật đứng (mặt đất)
	xe: Vector3, -- chỗ dựng xe trong ảnh (mặt đất)
	xeHuong: Vector3, -- đầu xe quay về hướng này
	cam: Vector3, nhin: Vector3, fov: number, -- máy quay
	bien: Vector3, -- chân biển 📸 (nằm sau lưng máy quay nên không lọt vào ảnh)
}

M.BAN_KINH_NUT = 9 -- studs quanh chỗ đứng / biển thì hiện nút
M.BAN_KINH_SERVER = 24 -- server chấp nhận check-in trong tầm này quanh chỗ đứng (rộng hơn nút để bù độ trễ mạng)
M.HUY_HIEU = "CheckInHaNoi"
M.TEN_HUY_HIEU = "Check-in Hà Nội"

local V3 = Vector3.new
M.DS = {
	-- bờ tây Hồ Gươm, nhìn ra đảo Tháp Rùa (tâm đảo ≈ 108, 1435; tháp làm ở bước 5.10)
	{
		ma = "HoGuom", ten = "Hồ Gươm, Hà Nội", moTa = "bờ hồ phía Lê Thái Tổ", mau = Color3.fromRGB(31, 111, 168),
		dung = V3(-193.7, 4, 1458.5), xe = V3(-189.6, 4, 1463.2), xeHuong = V3(-0.55, 0, 0.83),
		cam = V3(-206, 8.4, 1466), nhin = V3(-177.6, 6.4, 1456.4), fov = 42,
		bien = V3(-208.5, 4, 1470.5),
	},
	-- phố Hàng Mã, trước cửa hàng đèn lồng số 52, nhìn dọc phố về phía tây
	{
		ma = "HangMa", ten = "Phố Hàng Mã, Hà Nội", moTa = "trước cửa hàng đèn lồng số 52", mau = Color3.fromRGB(192, 57, 43),
		dung = V3(-1475, 4, -2062.8), xe = V3(-1476.2, 4, -2067.4), xeHuong = V3(0.72, 0, 0.69),
		cam = V3(-1461, 8.4, -2066), nhin = V3(-1490.7, 8.6, -2061.6), fov = 52,
		bien = V3(-1458, 4, -2067.6),
	},
	-- gầm cầu (vòm cầu đường sắt) Phùng Hưng trước số 110, nhìn dọc vòm về phía bắc
	{
		ma = "GamCau", ten = "Gầm cầu Phùng Hưng, Hà Nội", moTa = "chỗ trú mưa trước số 110 Phùng Hưng", mau = Color3.fromRGB(138, 90, 43),
		dung = V3(-2418.2, 4, -671.4), xe = V3(-2414.4, 4, -671.4), xeHuong = V3(-0.75, 0, 0.66),
		cam = V3(-2420, 8.2, -656), nhin = V3(-2415.3, 8.0, -685.5), fov = 52,
		bien = V3(-2416.8, 4, -653.2),
	},
} :: { Cho }

-- 4 dáng (hình khớp tay ở Client/CheckIn)
M.DANG = {
	{ ma = "Vay", icon = "👋", ten = "Vẫy tay" },
	{ ma = "Khoanh", icon = "😎", ten = "Khoanh tay" },
	{ ma = "ChiCanh", icon = "👉", ten = "Chỉ cảnh" },
	{ ma = "HaiTay", icon = "🙌", ten = "Giơ hai tay" },
}

function M.Lay(ma: any): Cho?
	for _, c in M.DS do
		if c.ma == ma then
			return c
		end
	end
	return nil
end

-- số chỗ đã check-in trong bảng SoTay.CheckIn { [mã] = os.time() }
function M.Dem(da: { [string]: any }): number
	local n = 0
	for _, c in M.DS do
		if da[c.ma] then
			n += 1
		end
	end
	return n
end

return M
