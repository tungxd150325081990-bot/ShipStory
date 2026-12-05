--!strict
-- NangLuongChung (ModuleScript, ReplicatedStorage/Shared) — bước 4.5 (#128), dùng chung client + server
-- Mọi con số của thanh năng lượng ở 1 chỗ (cân bằng lại ở 6.7). Server quyết định và trừ tiền; client chỉ đọc để hiển thị.
local Shared = script.Parent
local MonHang = require(Shared:WaitForChild("MonHang") :: ModuleScript) :: any
local DiemKhu1 = require(Shared:WaitForChild("DiemKhu1") :: ModuleScript) :: any

local N = {}

-- ===== Thanh năng lượng 0–100 =====
N.TOI_DA = 100
N.TUT_MOI_PHUT_LAI = 4 -- lái xe: ~4 điểm / phút (chạy liền ~25 phút thì hết)
N.TUT_TAC = 1.2 -- đang ở đoạn Tắc / Tắc cứng: tụt nhanh hơn 20% ("TÍNH NĂNG TẮC ĐƯỜNG.md" mục 7)
N.TUT_MOI_TANG = 1 -- leo cầu thang: −1 mỗi tầng (≈ 10 studs độ cao); bê hàng ⚖️ / 📦 ×2
N.CAO_MOI_TANG = 10
N.MUC_VANG = 30 -- dưới 30: thanh vàng + nhắc nghỉ chân
N.MUC_DO = 15 -- dưới 15: thanh đỏ, xe tối đa 85% tốc độ
N.HE_SO_DO = 0.85
N.HE_SO_CAN = 0.70 -- còn 0: xe tối đa 70% tốc độ (không bao giờ dừng hẳn)

-- ===== Quán trà đá chém gió (#3, #44) =====
N.TRA_DA = { ma = "TraDa", ten = "🍵 Trà đá", gia = 3000, hoi = 25 }
N.HUONG_DUONG = { ma = "HuongDuong", ten = "🌻 Trà đá + hướng dương", gia = 8000, hoi = 40 }
N.GIAY_UONG = 8 -- hồi dần trong 8 giây khi ngồi uống
N.QUAN_TRA = { 37, 38, 39 } -- điểm trong Shared/DiemKhu1: bờ hồ Hàng Trống, gầm cầu Phùng Hưng, Trần Nhật Duật
N.SO_GHE = 6
-- cụng ly "1, 2, 3, Dô!": ≥ 2 người chơi cùng ngồi 1 quán, bấm trong vòng 5 giây; +5 mỗi người, 5 phút / lần
N.CUNG_LY_CUA_SO = 5
N.CUNG_LY_HOI = 5
N.CUNG_LY_CHO = 300

-- ===== Đồ mang theo (túi 🎒, mỗi loại tối đa 3) =====
N.TUI_TOI_DA = 3
N.DO = {
	KhanLanh = { ma = "KhanLanh", ten = "🧊 Khăn lạnh", gia = 5000, hoi = 10, cho = 60, phim = "K" }, -- #19, dùng được cả trên xe
	SamSet = { ma = "SamSet", ten = "⚡ Nước tăng lực Sấm Sét", gia = 15000, giay = 30, mat = 15, phim = "T" }, -- #78
}
N.SAM_SET_BOC = 1.5 -- 30 giây tăng tốc nhanh gấp rưỡi (bật hay tắt Ga giới hạn đều chỉ tăng tốc, không vượt tốc độ tối đa)
N.BOM_AN_HOI = 20 -- bị bom đơn đồ ăn: "ăn luôn cho đỡ phí" (#103)

-- ===== Ăn tại quán: món rẻ nhất (đồ ăn) của quán, giá = 60% giá trị món (15.000–40.000đ) =====
local function lamTron1000(x: number): number
	return math.floor(x / 1000 + 0.5) * 1000
end
export type BuaAn = { diem: number, icon: string, ten: string, gia: number, hoi: number }
N.AN_TAI_QUAN = {} :: { [number]: BuaAn }
do
	local laTra: { [number]: boolean } = {}
	for _, i in N.QUAN_TRA do
		laTra[i] = true
	end
	for _, m in MonHang.DS do
		if m.loai == "A" and typeof(m.lay) == "table" and m.giaTri >= 10000 then
			for _, i in m.lay do
				local d = DiemKhu1.diem[i]
				if d and not laTra[i] and string.find(d[2], "đồ ăn", 1, true) then
					local cu = N.AN_TAI_QUAN[i]
					local gia = math.clamp(lamTron1000(m.giaTri * 0.6), 15000, 40000)
					if not cu or gia < cu.gia then
						local hoi = math.clamp(math.floor(gia / 1000 * 1.4 + 10 + 0.5), 30, 60)
						N.AN_TAI_QUAN[i] = { diem = i, icon = m.icon, ten = m.ten, gia = gia, hoi = hoi }
					end
				end
			end
		end
	end
end
-- nơi mua khăn lạnh / Sấm Sét: quầy bà chủ quán trà đá + tạp hóa + siêu thị mini + cửa hàng 24h
N.CHO_MUA = { 14, 15, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84 }

return N
