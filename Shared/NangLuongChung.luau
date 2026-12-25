--!strict
-- NangLuongChung (ModuleScript, ReplicatedStorage/Shared) — bước 4.5 (#128), dùng chung client + server
-- Mọi con số của thanh năng lượng ở 1 chỗ (cân bằng lại ở 6.7). Server quyết định và trừ tiền; client chỉ đọc để hiển thị.
-- 5.6 Phần 4b (#151): thực đơn ngồi ăn trong quán vào được (THUC_DON).
-- 5.6 Phần 5b (#154): món ăn vặt ở sạp chợ Đồng Xuân (AN_VAT_CHO) + mã điểm sạp chợ (MA_DIEM_CHO).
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
-- ===== 5.6 Phần 4b (#151): NGỒI ĂN trong quán vào được (MauNha/MauNoiThat có ghế) =====
-- Ngồi ghế trong quán → gọi 1 trong 2–3 món của quán, chủ quán mang ra bàn, ăn dần trong GIAY_AN giây.
-- Giá ghi sẵn (≈ 60% giá ngoài đời, trong khoảng 15.000–40.000đ như #128); hồi năng lượng tính theo giá đúng công thức #128.
-- Quán không có ghế (nhà bị nhà bên đè, không khoét được) thì vẫn "Ăn tại quán" ở cửa như cũ (AN_TAI_QUAN).
-- coc = true: đồ uống / kem (chủ quán mang ra cốc thay vì bát).
-- hinh (25/12, #160): "TraChanh" cầm cốc trên tay · "HuongDuong" đĩa hạt · "XoiCom" xôi trên lá sen; nil = bát / cốc như cũ.
export type MonQuan = { icon: string, ten: string, gia: number, hoi: number, coc: boolean?, hinh: string? }
N.GIAY_AN = 10 -- ăn dần trong 10 giây (ngồi yên trên ghế)
N.CHO_MANG_RA = 3 -- gọi xong 3 giây chủ quán mang món ra
-- 25/12 (#160): quán ngoài sân thì chủ quán bưng khay đi bộ ra tận bàn: pha CHUAN_BI giây, đi TOC studs/giây, đặt xuống DAT giây
N.BUNG = { CHUAN_BI = 1.2, TOC = 9, DAT = 0.45 }
local function mon(icon: string, ten: string, gia: number, coc: boolean?, hinh: string?): MonQuan
	gia = math.clamp(lamTron1000(gia), 15000, 40000)
	return { icon = icon, ten = ten, gia = gia, hoi = math.clamp(math.floor(gia / 1000 * 1.4 + 10 + 0.5), 30, 60), coc = coc, hinh = hinh }
end
N.THUC_DON = {
	[1] = { mon("🍜", "Phở bò tái chín", 36000), mon("🍜", "Phở gà", 30000), mon("🍜", "Phở đặc biệt + quẩy", 40000) },
	[2] = { mon("🥖", "Bánh mì pate trứng", 15000), mon("🥖", "Bánh mì thịt nướng", 18000), mon("🥛", "Sữa đậu nành", 15000, true) },
	[3] = { mon("🍚", "Xôi xéo hành phi", 15000), mon("🍚", "Xôi gà", 25000) },
	[4] = { mon("🥢", "Bún chả que tre", 30000), mon("🥢", "Bún chả + nem", 38000), mon("🥢", "Bún chả suất nhỏ", 22000) },
	[5] = { mon("🍢", "Bún đậu mắm tôm", 33000), mon("🍢", "Bún đậu thập cẩm", 40000) },
	[6] = { mon("🥟", "Bánh cuốn chả", 24000), mon("🥟", "Bánh cuốn trứng", 20000) },
	[7] = { mon("🍳", "Cơm rang dưa bò", 27000), mon("🍜", "Mì tôm trứng", 15000) },
	[8] = { mon("🥤", "Trà sữa trân châu", 27000, true), mon("🥤", "Trà chanh", 15000, true) },
	[9] = { mon("☕", "Cà phê trứng", 21000, true), mon("☕", "Cà phê nâu đá", 15000, true), mon("🍋", "Nước chanh", 15000, true) },
	[10] = { mon("☕", "Cà phê trứng", 21000, true), mon("☕", "Cà phê nâu đá", 15000, true) },
	[11] = { mon("🍦", "Kem que cốm (3 que)", 15000, true), mon("🍦", "Kem ốc quế", 15000, true) },
	[12] = { mon("🍰", "Bánh ngọt + trà", 25000), mon("🥐", "Bánh sừng bò", 15000), mon("☕", "Cà phê sữa", 18000, true) },
	[13] = { mon("🍗", "Gà rán 2 miếng", 35000), mon("🍕", "Pizza 1 miếng", 25000), mon("🍟", "Khoai tây chiên", 15000) },
	[51] = { mon("🥟", "Bánh gối 2 cái", 18000), mon("🍢", "Nem chua rán", 20000) },
	[52] = { mon("🍦", "Kem chanh bạc hà", 15000, true), mon("🍦", "Kem que cốm (3 que)", 15000, true) },
	[53] = { mon("🍧", "Chè thập cẩm", 18000, true), mon("🍧", "Chè bưởi", 15000, true) },
	[54] = { mon("🍜", "Bún thang", 30000), mon("🍜", "Bún thang đặc biệt", 38000) },
	[55] = { mon("🥩", "Bò nướng suất nhỏ", 40000), mon("🥗", "Nộm bò khô", 25000) },
	[56] = { mon("🥢", "Bún chả que tre", 30000), mon("🥢", "Bún chả + nem", 38000) },
	[57] = { mon("🍢", "Bún đậu mắm tôm", 33000), mon("🥟", "Há cảo hấp", 20000) },
	[58] = { mon("🍜", "Phở gà trộn", 30000), mon("🍜", "Phở gà nước", 30000) },
} :: { [number]: { MonQuan } }
-- 25/12 (#160): 4 quán bên trái sân Nhà thờ Lớn (mã 7001–7004, ghế do ServerModules/DungDiTich đặt mốc), bàn nào cũng gọi được cả 3 món
for i = 7001, 7004 do
	N.THUC_DON[i] = {
		mon("🍋", "Trà chanh", 15000, true, "TraChanh"),
		mon("🌻", "Đĩa hướng dương", 15000, nil, "HuongDuong"),
		mon("🍃", "Gói xôi cốm lá sen", 25000, nil, "XoiCom"),
	}
end

-- nơi mua khăn lạnh / Sấm Sét: quầy bà chủ quán trà đá + tạp hóa + siêu thị mini + cửa hàng 24h
-- (+ 5.6 Phần 5b: các sạp tạp hoá trong chợ Đồng Xuân, khối ẩn Tag "DiemMuaCho" Kieu = "TapHoa")
N.CHO_MUA = { 14, 15, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84 }

-- ===== 5.6 Phần 5b (#154): SẠP CHỢ ĐỒNG XUÂN (anh chọn 19/12 "Thêm đồ shipper ở sạp") =====
-- Sạp ăn vặt: ăn tại sạp như "Ăn tại quán" (đứng ăn luôn), mỗi sạp 1 món theo thứ tự dưới đây. Rẻ hơn bữa ăn
-- (8.000–15.000đ), hồi ít hơn: hồi = giá / 1.000 × 1,5 (10.000đ → +15). Sạp tạp hoá bán khăn lạnh / Sấm Sét như tạp hóa ngoài phố,
-- sạp đồ shipper mở bảng cửa hàng đồ shipper (Shared/DoShipperChung, cùng giá với số 27 Hàng Bông).
N.MA_DIEM_CHO = 9000 -- mã điểm sạp chợ = 9000 + STT (khối ẩn ChoDongXuan dựng), không trùng số điểm DiemKhu1
local function anVat(icon: string, ten: string, gia: number): BuaAn
	return { diem = 0, icon = icon, ten = ten, gia = gia, hoi = math.floor(gia / 1000 * 1.5 + 0.5) }
end
N.AN_VAT_CHO = {
	anVat("🍩", "Bánh rán nóng (2 cái)", 10000),
	anVat("🥤", "Nước mía", 10000),
	anVat("🍢", "Nem chua rán", 15000),
	anVat("🌽", "Ngô luộc", 10000),
	anVat("🥟", "Bánh bao", 12000),
	anVat("🍧", "Chè đỗ đen", 12000),
} :: { BuaAn }

return N
