--!strict
-- MoHinhHang (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server — bước 5.5 (Giai đoạn 5)
-- SỐ LIỆU mô hình hàng dựng bằng Part cho 40 món Bản 1.0 (#93): 25 mô hình DÙNG CHUNG + 4 mô hình RIÊNG
-- (bánh sinh nhật 2 tầng, chồng ghế nhựa đỏ, mâm đồng, túi cá rô) — đúng ý LỘ TRÌNH v2: "khoảng 25 mô hình
-- dùng chung và vài mô hình riêng cho các món đặc biệt".
-- Chỉ là bảng số; code dựng nằm ở Shared/HinhHang (HinhHang.TaoHop), icon 3D ở Shared/IconHang.
--
-- CÁCH ĐỌC 1 KHỐI (toạ độ TƯƠNG ĐỐI theo hộp bao của món, -0,5 … 0,5 mỗi chiều; X ngang, Y cao, Z sâu, mặt trước = −Z):
--   h  : "K" khối hộp · "T" trụ ĐỨNG (s.X = s.Z = đường kính, s.Y = cao) · "C" cầu (lấy cạnh nhỏ nhất làm đường kính)
--   s  : cỡ (phần của hộp bao) · p : tâm (phần của hộp bao)
--   m  : 1 / 2 / 3 = màu thứ 1 / 2 / 3 của món (bảng MON bên dưới) · hoặc Color3 cố định
--   tr : độ trong (0 – 1) · vl : chất liệu · nhan : true = dán biểu tượng món (emoji) lên khối này
--   mat: các mặt dán (mặc định: khối thường Front + Back + Top; tem giấy mỏng chỉ Front) · xoay: độ (X, Y, Z)
-- Cỡ thật của món = cột `co` trong bảng MON (studs, 1 stud = 0,28 m) → cùng 1 mô hình dùng cho món to / nhỏ.
-- Ngân sách (LƯU Ý KỸ THUẬT 5b: ≤ 500 tam giác / món): mọi mô hình ≤ 10 Part đơn giản (≈ 12–60 tam giác / Part).
-- Không chữ, không logo, không nhãn hiệu thật; không món nào trông giống chai / lon bia (#93).
--
-- choTrenXe (lúc đang lái, đơn đang "đi giao"):
--   "moc"   xe số / xe ga: móc tay lái, món tựa lên đầu xe trước bụng người lái · xe đạp treo đầu tay lái bên TRÁI
--           (bên phải để móc mũ, 4.8)
--   "noc"   buộc dây chun trên nóc thùng hàng
--   "thung" cất trong thùng (không hiện) — món to hơn lòng thùng tự chuyển sang "noc" (HinhHang.CachChoTrenXe)

local MoHinhHang = {}

export type Khoi = { [string]: any } -- { h, s, p, m, tr?, vl?, nhan?, mat?, xoay? }
export type MoHinh = { moTa: string, rieng: boolean?, choTrenXe: string, khoi: { Khoi } }
export type MonMoHinh = { mh: string, co: Vector3, mau: { Color3 } }

local V = Vector3.new
local RGB = Color3.fromRGB

-- màu cố định hay dùng
local TRANG = RGB(245, 245, 242)
local GO = RGB(196, 150, 95) -- que tre, đũa
local DEN = RGB(38, 40, 46)
local CHUN_DO = RGB(220, 50, 60) -- dây chun buộc túi

-- ===== hàm tạo khối (cho bảng gọn) =====
local function K(s: Vector3, p: Vector3, m: any, them: { [string]: any }?): Khoi
	local k: Khoi = { h = "K", s = s, p = p, m = m }
	if them then
		for a, b in them do
			k[a] = b
		end
	end
	return k
end
local function T(s: Vector3, p: Vector3, m: any, them: { [string]: any }?): Khoi
	local k = K(s, p, m, them)
	k.h = "T"
	return k
end
local function C(s: Vector3, p: Vector3, m: any, them: { [string]: any }?): Khoi
	local k = K(s, p, m, them)
	k.h = "C"
	return k
end
-- tem đơn hàng dán phía trước (tờ giấy trắng mỏng có biểu tượng món) — giống tem app dán ngoài đời
local function tem(rong: number, cao: number, x: number, y: number, z: number): Khoi
	return K(V(rong, cao, 0.03), V(x, y, z), TRANG, { nhan = true, mat = { Enum.NormalId.Front } })
end
-- quai xách: 2 cọc đứng + 1 thanh ngang, ở độ sâu z
local function quai(z: number, rong: number, yDuoi: number, m: any): { Khoi }
	local cao = 0.5 - yDuoi
	return {
		K(V(0.05, cao, 0.04), V(-rong / 2, yDuoi + cao / 2, z), m),
		K(V(0.05, cao, 0.04), V(rong / 2, yDuoi + cao / 2, z), m),
		K(V(rong + 0.05, 0.05, 0.04), V(0, 0.475, z), m),
	}
end
local function noi(...: { Khoi }): { Khoi }
	local kq: { Khoi } = {}
	for _, ds in { ... } do
		for _, k in ds do
			table.insert(kq, k)
		end
	end
	return kq
end

local NOI_THAT = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Top }

-- ===================== 29 MÔ HÌNH =====================
MoHinhHang.MO_HINH = {
	-- ---------- 🍜 đồ ăn (dùng chung) ----------
	TuiGiay = { moTa = "Túi giấy kraft có quai", choTrenXe = "moc", khoi = noi({
		K(V(1, 0.78, 1), V(0, -0.11, 0), 1, { nhan = true, mat = NOI_THAT }),
		K(V(1.01, 0.06, 1.01), V(0, 0.25, 0), 2), -- mép gấp
	}, quai(-0.3, 0.42, 0.28, 2), quai(0.3, 0.42, 0.28, 2)) },

	BanhMi = { moTa = "Ổ bánh mì gói nửa giấy", choTrenXe = "thung", khoi = {
		K(V(0.96, 0.7, 0.62), V(0.02, -0.05, 0), 2), -- ổ bánh vàng
		K(V(0.42, 0.1, 0.5), V(0.24, 0.25, 0), RGB(90, 160, 70)), -- rau thơm thò ra
		K(V(0.56, 0.86, 0.72), V(-0.22, -0.07, 0), 1, { nhan = true, mat = NOI_THAT }), -- giấy gói
	} },

	GoiLa = { moTa = "Gói lá buộc dây", choTrenXe = "thung", khoi = {
		K(V(1, 0.84, 1), V(0, -0.08, 0), 1, { nhan = true, mat = NOI_THAT }),
		K(V(1.02, 0.86, 0.08), V(0, -0.08, 0), 2), -- dây buộc ngang
		K(V(0.08, 0.86, 1.02), V(0, -0.08, 0), 2), -- dây buộc dọc
		K(V(0.16, 0.16, 0.16), V(0, 0.42, 0), 2), -- nút dây
	} },

	HopGiay = { moTa = "Hộp giấy nắp gập", choTrenXe = "thung", khoi = {
		K(V(1, 0.84, 1), V(0, -0.08, 0), 1, { nhan = true, mat = NOI_THAT }),
		K(V(1.02, 0.12, 1.02), V(0, 0.42, 0), 2), -- nắp
		K(V(0.24, 0.16, 0.05), V(0, 0.32, -0.52), 2), -- lưỡi gài
	} },

	CocNap = { moTa = "Cốc nhựa nắp vòm + ống hút", choTrenXe = "moc", khoi = {
		T(V(0.86, 0.7, 0.86), V(0, -0.15, 0), 1, { tr = 0.1 }),
		T(V(0.94, 0.08, 0.94), V(0, 0.22, 0), TRANG, { tr = 0.35 }), -- vành nắp
		T(V(0.62, 0.12, 0.62), V(0, 0.31, 0), TRANG, { tr = 0.35 }), -- vòm nắp
		K(V(0.1, 0.3, 0.1), V(0.08, 0.35, 0), 2), -- ống hút
		tem(0.5, 0.26, 0, -0.18, -0.45),
	} },

	CocGiay = { moTa = "Cốc giấy nắp phẳng (đồ nóng)", choTrenXe = "moc", khoi = {
		T(V(0.82, 0.84, 0.82), V(0, -0.08, 0), 1),
		T(V(0.86, 0.34, 0.86), V(0, -0.1, 0), 2), -- ống giấy chống nóng
		T(V(0.9, 0.1, 0.9), V(0, 0.42, 0), TRANG), -- nắp
		tem(0.46, 0.24, 0, -0.1, -0.45),
	} },

	CocTraDa = { moTa = "Cốc nhựa trong có đá, ép màng + ống hút", choTrenXe = "moc", khoi = {
		-- sửa 14/12: thêm màng ép miệng cốc + ống hút cho rõ là cốc mang đi, không giống cốc bia (#93)
		T(V(0.92, 0.88, 0.92), V(0, -0.06, 0), TRANG, { tr = 0.6 }),
		T(V(0.8, 0.6, 0.8), V(0, -0.18, 0), 1, { tr = 0.2 }), -- nước trà
		K(V(0.26, 0.18, 0.26), V(0.12, 0.17, 0.06), TRANG, { tr = 0.3 }), -- viên đá
		K(V(0.22, 0.16, 0.22), V(-0.13, 0.14, -0.08), TRANG, { tr = 0.3 }),
		T(V(0.94, 0.04, 0.94), V(0, 0.39, 0), TRANG, { tr = 0.25 }), -- màng ép miệng cốc
		K(V(0.09, 0.32, 0.09), V(0.1, 0.4, 0.05), RGB(60, 160, 90)), -- ống hút
		tem(0.46, 0.22, 0, -0.22, -0.48),
	} },

	HopXop = { moTa = "Hộp xốp có nắp, quấn băng dính", choTrenXe = "thung", khoi = {
		K(V(1, 0.8, 1), V(0, -0.1, 0), 1, { nhan = true, mat = NOI_THAT }),
		K(V(1.01, 0.2, 1.01), V(0, 0.4, 0), 1), -- nắp
		K(V(1.02, 1.02, 0.12), V(0, 0, 0), 2, { tr = 0.35 }), -- băng dính
	} },

	HopHoaQua = { moTa = "Cốc nhựa to, hoa quả + sữa chua", choTrenXe = "moc", khoi = {
		T(V(1, 0.86, 1), V(0, -0.07, 0), TRANG, { tr = 0.55 }),
		T(V(0.9, 0.44, 0.9), V(0, -0.26, 0), RGB(250, 245, 230)), -- sữa chua
		K(V(0.26, 0.22, 0.26), V(-0.2, 0.08, 0.1), 1), -- xoài
		K(V(0.24, 0.2, 0.24), V(0.18, 0.1, -0.1), 2), -- dưa hấu
		K(V(0.22, 0.2, 0.22), V(0.02, 0.14, 0.22), 3), -- kiwi
		T(V(1.02, 0.06, 1.02), V(0, 0.4, 0), TRANG, { tr = 0.6 }), -- nắp
		tem(0.46, 0.24, 0, -0.2, -0.52),
	} },

	XoGa = { moTa = "Xô giấy có nắp", choTrenXe = "thung", khoi = {
		T(V(1, 0.86, 1), V(0, -0.07, 0), 1),
		T(V(1.02, 0.24, 1.02), V(0, -0.02, 0), TRANG), -- vạch trắng quanh xô
		T(V(1.04, 0.1, 1.04), V(0, 0.43, 0), TRANG), -- nắp
		tem(0.4, 0.22, 0, -0.3, -0.52),
	} },

	BatXop = { moTa = "Bát xốp có nắp + đôi đũa", choTrenXe = "thung", khoi = {
		T(V(1, 0.72, 1), V(0, -0.14, 0), 1),
		T(V(1.03, 0.12, 1.03), V(0, 0.27, 0), TRANG), -- nắp
		K(V(0.06, 0.06, 0.92), V(0.22, 0.37, 0), GO), -- đũa
		K(V(0.06, 0.06, 0.92), V(0.32, 0.37, 0), GO),
		tem(0.46, 0.24, 0, -0.14, -0.52),
	} },

	XienQue = { moTa = "Khay giấy + que nướng bọc túi", choTrenXe = "thung", khoi = {
		K(V(1, 0.36, 1), V(0, -0.32, 0), 2, { nhan = true, mat = NOI_THAT }), -- khay
		K(V(1, 0.08, 0.06), V(0, -0.04, -0.26), GO), -- 3 que
		K(V(1, 0.08, 0.06), V(0, -0.04, 0), GO),
		K(V(1, 0.08, 0.06), V(0, -0.04, 0.26), GO),
		K(V(0.56, 0.38, 0.2), V(0.1, 0.02, -0.26), 1), -- 3 xiên thịt / nem
		K(V(0.56, 0.38, 0.2), V(0.1, 0.02, 0), 1),
		K(V(0.56, 0.38, 0.2), V(0.1, 0.02, 0.26), 1),
		K(V(1.02, 0.7, 1.02), V(0, -0.14, 0), TRANG, { tr = 0.75 }), -- túi nilon bọc ngoài
	} },

	HopCom = { moTa = "Hộp cơm 2 tầng bọc khăn buộc nơ", choTrenXe = "moc", khoi = {
		K(V(0.94, 0.6, 0.94), V(0, -0.2, 0), 1),
		K(V(0.98, 0.12, 0.98), V(0, 0.15, 0), 2), -- nắp
		K(V(1, 0.5, 0.3), V(0, -0.1, 0), 3), -- khăn vải quấn ngang
		K(V(0.28, 0.26, 0.28), V(0, 0.33, 0), 3), -- nút buộc
		K(V(0.26, 0.12, 0.12), V(-0.2, 0.42, 0), 3, { xoay = V(0, 0, 25) }), -- 2 tai nơ
		K(V(0.26, 0.12, 0.12), V(0.2, 0.42, 0), 3, { xoay = V(0, 0, -25) }),
		tem(0.4, 0.22, 0, -0.32, -0.49),
	} },

	-- ---------- 📦 tạp hóa (dùng chung) ----------
	LocGiay = { moTa = "Lốc 8 cuộn (2 tầng) bọc nilon", choTrenXe = "noc", khoi = {
		-- sửa 14/12: cuộn thấp, bè (cao ≈ rộng), xếp 2 tầng × 2 × 2 — trước là 6 trụ cao, nhìn như lốc lon nước (#93)
		T(V(0.36, 0.47, 0.48), V(-0.18, -0.245, -0.25), 1), T(V(0.36, 0.47, 0.48), V(0.18, -0.245, -0.25), 1),
		T(V(0.36, 0.47, 0.48), V(-0.18, -0.245, 0.25), 1), T(V(0.36, 0.47, 0.48), V(0.18, -0.245, 0.25), 1),
		T(V(0.36, 0.47, 0.48), V(-0.18, 0.245, -0.25), 1), T(V(0.36, 0.47, 0.48), V(0.18, 0.245, -0.25), 1),
		T(V(0.36, 0.47, 0.48), V(-0.18, 0.245, 0.25), 1), T(V(0.36, 0.47, 0.48), V(0.18, 0.245, 0.25), 1),
		K(V(0.76, 1.02, 1.02), V(0, 0, 0), 2, { tr = 0.7, nhan = true, mat = NOI_THAT }), -- nilon bọc ngoài
	} },

	BinhNuoc = { moTa = "Bình nước to có nắp", choTrenXe = "noc", khoi = {
		T(V(1, 0.74, 1), V(0, -0.13, 0), 1, { tr = 0.35 }),
		T(V(0.7, 0.12, 0.7), V(0, 0.3, 0), 1, { tr = 0.35 }), -- vai bình
		T(V(0.32, 0.1, 0.32), V(0, 0.41, 0), 1, { tr = 0.35 }), -- cổ
		T(V(0.36, 0.08, 0.36), V(0, 0.46, 0), 2), -- nắp
		tem(0.5, 0.3, 0, -0.1, -0.52),
	} },

	KhayTrung = { moTa = "Chồng khay trứng giấy", choTrenXe = "noc", khoi = {
		K(V(1, 0.2, 1), V(0, -0.4, 0), 1, { nhan = true, mat = NOI_THAT }),
		K(V(1, 0.2, 1), V(0, -0.18, 0), 1),
		K(V(1, 0.2, 1), V(0, 0.04, 0), 1),
		C(V(0.3, 0.42, 0.3), V(-0.22, 0.28, -0.22), 2), -- vài quả trứng trên cùng
		C(V(0.3, 0.42, 0.3), V(0.22, 0.28, -0.22), 2),
		C(V(0.3, 0.42, 0.3), V(-0.22, 0.28, 0.22), 2),
		C(V(0.3, 0.42, 0.3), V(0.22, 0.28, 0.22), 2),
	} },

	TuiNilon = { moTa = "Túi nilon có quai, đồ thò ra", choTrenXe = "moc", khoi = {
		K(V(1, 0.74, 0.82), V(0, -0.13, 0), 1, { tr = 0.1, nhan = true, mat = NOI_THAT }),
		K(V(0.62, 0.16, 0.52), V(0, 0.3, 0), 1, { tr = 0.1 }), -- miệng túi túm lại
		K(V(0.18, 0.24, 0.16), V(-0.18, 0.38, 0), 1, { tr = 0.1 }), -- 2 quai
		K(V(0.18, 0.24, 0.16), V(0.18, 0.38, 0), 1, { tr = 0.1 }),
		K(V(0.24, 0.3, 0.2), V(-0.22, 0.22, 0.12), 2), -- đồ thò ra (rau / bánh)
	} },

	HaiTui = { moTa = "2 túi xách đứng cạnh nhau", choTrenXe = "moc", khoi = {
		K(V(0.48, 0.8, 0.9), V(-0.26, -0.1, 0), 1, { tr = 0.1, nhan = true, mat = NOI_THAT }),
		K(V(0.48, 0.7, 0.9), V(0.26, -0.15, 0), 1, { tr = 0.1 }),
		K(V(0.12, 0.2, 0.14), V(-0.34, 0.4, 0), 1), K(V(0.12, 0.2, 0.14), V(-0.18, 0.4, 0), 1), -- quai túi 1
		K(V(0.12, 0.2, 0.14), V(0.18, 0.3, 0), 1), K(V(0.12, 0.2, 0.14), V(0.34, 0.3, 0), 1), -- quai túi 2
		K(V(0.2, 0.28, 0.5), V(-0.26, 0.24, 0.12), 2), -- ổ bánh / hộp thò ra
		K(V(0.16, 0.34, 0.16), V(0.24, 0.2, 0.2), RGB(90, 160, 70)), -- bó rau thò ra (sửa 14/12: bỏ dáng chai màu nâu cho khỏi giống chai bia, #93)
	} },

	ChanGaGoi = { moTa = "Chồng chăn ga gối trong túi trong", choTrenXe = "noc", khoi = {
		K(V(0.98, 0.36, 0.98), V(0, -0.31, 0), 1), -- chăn
		K(V(0.94, 0.3, 0.94), V(0, 0.02, 0), 2), -- ga
		K(V(0.84, 0.3, 0.58), V(0, 0.33, 0), 3), -- gối
		K(V(1.02, 1.02, 1.02), V(0, 0, 0), TRANG, { tr = 0.75, nhan = true, mat = NOI_THAT }), -- túi trong
	} },

	DoThiec = { moTa = "Nồi thiếc có nắp + ca thiếc", choTrenXe = "noc", khoi = {
		T(V(0.74, 0.6, 0.86), V(-0.12, -0.2, 0.04), 1, { vl = Enum.Material.Metal }),
		T(V(0.78, 0.08, 0.9), V(-0.12, 0.14, 0.04), 1, { vl = Enum.Material.Metal }), -- nắp
		K(V(0.14, 0.1, 0.14), V(-0.12, 0.23, 0.04), 2, { vl = Enum.Material.Metal }), -- núm nắp
		T(V(0.28, 0.4, 0.28), V(0.33, -0.3, -0.24), 1, { vl = Enum.Material.Metal }), -- ca thiếc
		K(V(0.08, 0.22, 0.06), V(0.5, -0.28, -0.24), 2, { vl = Enum.Material.Metal }), -- quai ca
		K(V(0.24, 0.3, 0.03), V(-0.12, -0.2, -0.42), TRANG, { nhan = true, mat = { Enum.NormalId.Front } }), -- thẻ treo
	} },

	ThungCarton = { moTa = "Thùng các-tông dán băng dính", choTrenXe = "noc", khoi = {
		K(V(1, 1, 1), V(0, 0, 0), 1, { nhan = true, mat = NOI_THAT }),
		K(V(0.26, 0.03, 1.02), V(0, 0.5, 0), 2, { tr = 0.2 }), -- băng dính nắp
		K(V(0.26, 0.3, 0.03), V(0, 0.36, -0.505), 2, { tr = 0.2 }),
		K(V(0.26, 0.3, 0.03), V(0, 0.36, 0.505), 2, { tr = 0.2 }),
	} },

	-- ---------- 📱 hàng giá trị (dùng chung) ----------
	HopNho = { moTa = "Hộp cứng nhỏ có nắp + ruy băng", choTrenXe = "thung", khoi = {
		K(V(1, 0.64, 1), V(0, -0.18, 0), 1, { nhan = true, mat = NOI_THAT }),
		K(V(1.03, 0.38, 1.03), V(0, 0.31, 0), 2), -- nắp
		K(V(1.05, 0.39, 0.12), V(0, 0.31, 0), 3), -- ruy băng
	} },

	HopGiayDep = { moTa = "Hộp giày nắp rời", choTrenXe = "thung", khoi = {
		K(V(1, 0.74, 1), V(0, -0.13, 0), 1, { nhan = true, mat = NOI_THAT }),
		K(V(1.03, 0.28, 1.03), V(0.01, 0.36, 0), 2), -- nắp
		K(V(0.5, 0.29, 1.04), V(-0.2, 0.36, 0), 3), -- sọc nắp
	} },

	TuiLaptop = { moTa = "Cặp chống sốc có quai", choTrenXe = "thung", khoi = {
		K(V(1, 0.78, 1), V(0, -0.11, 0), 1, { nhan = true, mat = NOI_THAT }),
		K(V(0.6, 0.5, 0.06), V(0, -0.18, -0.52), 2), -- túi phụ phía trước
		K(V(1.02, 0.06, 1.02), V(0, 0.24, 0), 2), -- đường khóa kéo
		K(V(0.06, 0.2, 0.08), V(-0.16, 0.38, 0), DEN), -- quai
		K(V(0.06, 0.2, 0.08), V(0.16, 0.38, 0), DEN),
		K(V(0.38, 0.07, 0.08), V(0, 0.465, 0), DEN),
	} },

	HopAoDai = { moTa = "Hộp dẹt nắp có ô trong nhìn thấy lụa", choTrenXe = "thung", khoi = {
		K(V(1, 0.68, 1), V(0, -0.16, 0), 1, { nhan = true, mat = { Enum.NormalId.Front, Enum.NormalId.Back } }),
		K(V(1.02, 0.3, 1.02), V(0, 0.35, 0), 1), -- nắp
		K(V(0.6, 0.04, 0.6), V(0, 0.49, 0), 2, { vl = Enum.Material.Fabric }), -- lụa nhìn qua ô
		K(V(0.64, 0.03, 0.64), V(0, 0.51, 0), TRANG, { tr = 0.55 }), -- ô trong
		K(V(1.03, 0.31, 0.1), V(0, 0.35, 0.32), 3), -- dải nơ
	} },

	-- ---------- mô hình RIÊNG cho món đặc biệt ----------
	HopBanhKem = { moTa = "Hộp nhựa trong, bánh 2 tầng", rieng = true, choTrenXe = "noc", khoi = {
		K(V(1, 0.06, 1), V(0, -0.47, 0), 2), -- đế giấy vàng
		T(V(0.8, 0.36, 0.8), V(0, -0.26, 0), 1), -- tầng dưới
		T(V(0.52, 0.3, 0.52), V(0, 0.07, 0), 1), -- tầng trên
		T(V(0.84, 0.06, 0.84), V(0, -0.08, 0), 3), -- viền kem tầng dưới
		C(V(0.14, 0.14, 0.14), V(0, 0.29, 0), RGB(200, 30, 50)), -- quả anh đào
		K(V(1, 1, 1), V(0, 0, 0), TRANG, { tr = 0.7 }), -- hộp nhựa trong
		K(V(1.02, 0.06, 0.12), V(0, 0.5, 0), 3), -- dây buộc hộp
		tem(0.34, 0.2, 0.26, -0.3, -0.52),
	} },

	ChongGhe = { moTa = "Chồng 10 ghế nhựa đỏ", rieng = true, choTrenXe = "noc", khoi = {
		K(V(0.1, 0.42, 0.1), V(-0.43, -0.29, -0.43), 1), K(V(0.1, 0.42, 0.1), V(0.43, -0.29, -0.43), 1), -- 4 chân
		K(V(0.1, 0.42, 0.1), V(-0.43, -0.29, 0.43), 1), K(V(0.1, 0.42, 0.1), V(0.43, -0.29, 0.43), 1),
		K(V(0.98, 0.4, 0.98), V(0, 0.1, 0), 1, { nhan = true, mat = { Enum.NormalId.Front, Enum.NormalId.Back } }), -- 10 mặt ghế chồng
		K(V(0.98, 0.2, 0.12), V(0, 0.4, 0.43), 1), -- tựa lưng
		K(V(1, 0.025, 1), V(0, 0.02, 0), 2), -- khe giữa các ghế
		K(V(1, 0.025, 1), V(0, 0.18, 0), 2),
	} },

	MamDong = { moTa = "Mâm đồng có vành", rieng = true, choTrenXe = "noc", khoi = {
		T(V(1, 0.7, 1), V(0, -0.15, 0), 1, { vl = Enum.Material.Metal }), -- vành
		T(V(0.86, 0.72, 0.86), V(0, -0.2, 0), 2, { vl = Enum.Material.Metal }), -- lòng mâm (thấp hơn vành)
		T(V(0.3, 0.74, 0.3), V(0, -0.19, 0), 3, { vl = Enum.Material.Metal }), -- hoa văn giữa
		K(V(0.24, 0.5, 0.03), V(0, -0.15, -0.51), TRANG, { nhan = true, mat = { Enum.NormalId.Front } }), -- thẻ treo
	} },

	TuiCa = { moTa = "Túi nước buộc chun có cá", rieng = true, choTrenXe = "moc", khoi = {
		T(V(0.9, 0.74, 0.9), V(0, -0.13, 0), 1, { tr = 0.55 }), -- nước
		K(V(0.32, 0.22, 0.32), V(0, 0.32, 0), 1, { tr = 0.45 }), -- túm túi
		K(V(0.16, 0.1, 0.16), V(0, 0.45, 0), CHUN_DO), -- dây chun
		K(V(0.36, 0.17, 0.08), V(-0.04, -0.14, 0), 2), -- thân cá
		K(V(0.12, 0.15, 0.05), V(0.19, -0.14, 0), 2, { xoay = V(0, 0, 45) }), -- đuôi cá
		tem(0.34, 0.2, 0, -0.36, -0.46),
	} },
} :: { [string]: MoHinh }

-- ===================== 40 MÓN → MÔ HÌNH + CỠ + MÀU =====================
-- co: hộp bao (studs) — giữ đúng cỡ đã duyệt ở #105 để dáng ôm tay / thùng hàng không đổi
local KRAFT, KRAFT_DAM = RGB(205, 160, 105), RGB(165, 120, 75)
local XOP = RGB(240, 240, 235)
local MON: { [number]: MonMoHinh } = {
	-- 🍜 đồ ăn
	[1] = { mh = "TuiGiay", co = V(1.2, 1.0, 0.9), mau = { KRAFT, KRAFT_DAM } }, -- phở (bánh + nước riêng)
	[2] = { mh = "BanhMi", co = V(1.0, 0.45, 0.6), mau = { KRAFT, RGB(225, 165, 80) } },
	[3] = { mh = "GoiLa", co = V(0.9, 0.5, 0.9), mau = { RGB(110, 165, 80), RGB(200, 180, 120) } }, -- xôi gói lá
	[5] = { mh = "TuiGiay", co = V(1.3, 0.8, 1.0), mau = { KRAFT, RGB(150, 60, 40) } }, -- bún chả
	[6] = { mh = "HopGiay", co = V(1.3, 0.7, 1.0), mau = { KRAFT, RGB(120, 150, 80) } }, -- bún đậu (mẹt giấy)
	[12] = { mh = "CocNap", co = V(0.5, 0.9, 0.5), mau = { RGB(205, 165, 125), RGB(40, 40, 45) } }, -- trà sữa
	[13] = { mh = "CocGiay", co = V(0.5, 0.7, 0.5), mau = { TRANG, KRAFT } }, -- cà phê trứng
	[15] = { mh = "CocTraDa", co = V(0.45, 0.7, 0.45), mau = { RGB(160, 95, 45) } }, -- trà đá (màu trà đậm, sửa 14/12)
	[16] = { mh = "HopXop", co = V(1.0, 0.6, 0.8), mau = { XOP, RGB(230, 225, 190) } }, -- kem que (giữ lạnh)
	[18] = { mh = "HopHoaQua", co = V(0.8, 0.6, 0.8), mau = { RGB(250, 190, 60), RGB(230, 70, 80), RGB(120, 190, 80) } },
	[20] = { mh = "XoGa", co = V(1.0, 1.0, 1.0), mau = { RGB(200, 40, 40) } }, -- gà rán: xô đỏ
	[23] = { mh = "HopBanhKem", co = V(1.4, 1.4, 1.4), mau = { RGB(252, 240, 225), RGB(230, 190, 80), RGB(240, 150, 170) } },
	[27] = { mh = "BatXop", co = V(0.9, 0.6, 0.9), mau = { XOP } }, -- mì tôm
	[101] = { mh = "HopGiay", co = V(0.9, 0.5, 0.9), mau = { KRAFT, RGB(200, 110, 60) } }, -- nộm bò khô
	[102] = { mh = "XienQue", co = V(1.2, 0.5, 0.8), mau = { RGB(200, 90, 80), KRAFT } }, -- nem chua nướng
	[103] = { mh = "HopGiay", co = V(1.0, 0.6, 0.9), mau = { KRAFT, RGB(240, 200, 70) } }, -- nem rán + khoai
	[104] = { mh = "CocNap", co = V(0.6, 0.8, 0.6), mau = { RGB(150, 200, 120), RGB(60, 120, 60) } }, -- chè
	[105] = { mh = "XienQue", co = V(1.1, 0.6, 0.9), mau = { RGB(180, 100, 40), KRAFT } }, -- chân gà nướng
	[106] = { mh = "TuiGiay", co = V(1.2, 1.0, 0.9), mau = { KRAFT, RGB(230, 200, 90) } }, -- bún thang
	[108] = { mh = "HopGiay", co = V(1.3, 0.7, 1.0), mau = { KRAFT_DAM, RGB(80, 50, 35) } }, -- bò nướng
	[117] = { mh = "HopCom", co = V(1.0, 0.6, 0.7), mau = { RGB(240, 140, 160), RGB(250, 245, 240), RGB(90, 130, 200) } },
	-- 📦 tạp hóa
	[31] = { mh = "LocGiay", co = V(1.6, 1.2, 1.2), mau = { RGB(250, 250, 250), RGB(200, 220, 240) } },
	[32] = { mh = "BinhNuoc", co = V(1.0, 1.8, 1.0), mau = { RGB(120, 180, 230), RGB(30, 90, 190) } },
	[35] = { mh = "KhayTrung", co = V(1.1, 0.6, 1.1), mau = { RGB(200, 190, 170), RGB(240, 215, 170) } },
	[36] = { mh = "TuiNilon", co = V(1.4, 1.2, 0.9), mau = { RGB(80, 160, 90), RGB(70, 140, 60) } }, -- đi chợ hộ
	[37] = { mh = "TuiCa", co = V(0.9, 1.1, 0.9), mau = { RGB(150, 200, 230), RGB(90, 100, 70) } }, -- cá rô
	[49] = { mh = "ChongGhe", co = V(1.6, 2.2, 1.6), mau = { RGB(210, 40, 40), RGB(150, 25, 25) } },
	[110] = { mh = "ChanGaGoi", co = V(1.9, 1.0, 1.4), mau = { RGB(170, 190, 230), RGB(240, 200, 210), RGB(250, 250, 245) } },
	[111] = { mh = "DoThiec", co = V(1.4, 1.0, 1.2), mau = { RGB(190, 195, 200), RGB(140, 145, 150) } },
	[112] = { mh = "MamDong", co = V(2.0, 0.3, 2.0), mau = { RGB(200, 150, 70), RGB(220, 175, 90), RGB(170, 120, 50) } },
	[120] = { mh = "ThungCarton", co = V(1.6, 1.0, 1.2), mau = { RGB(170, 120, 70), RGB(220, 200, 150) } }, -- đồ trông bệnh
	[122] = { mh = "HaiTui", co = V(1.8, 1.3, 1.0), mau = { RGB(240, 120, 40), RGB(225, 170, 90), RGB(200, 120, 40) } },
	[123] = { mh = "TuiNilon", co = V(1.2, 1.0, 0.9), mau = { RGB(60, 130, 200), RGB(240, 200, 60) } }, -- đồ ăn đêm 24h
	-- 📱 hàng giá trị
	[56] = { mh = "HopNho", co = V(0.8, 0.4, 0.6), mau = { RGB(30, 32, 38), RGB(45, 48, 56), RGB(45, 48, 56) } }, -- điện thoại gập
	[57] = { mh = "HopNho", co = V(0.6, 0.4, 0.6), mau = { RGB(240, 240, 245), RGB(250, 250, 252), RGB(120, 170, 230) } },
	[61] = { mh = "HopNho", co = V(0.6, 0.4, 0.6), mau = { RGB(40, 44, 52), RGB(55, 60, 70), RGB(200, 160, 70) } }, -- đồng hồ
	[63] = { mh = "HopGiayDep", co = V(1.3, 0.6, 0.8), mau = { RGB(235, 110, 40), RGB(240, 130, 60), TRANG } },
	[71] = { mh = "TuiLaptop", co = V(1.6, 0.4, 1.1), mau = { RGB(120, 125, 135), RGB(95, 100, 110) } },
	[114] = { mh = "HopNho", co = V(0.6, 0.3, 0.6), mau = { RGB(150, 30, 50), RGB(165, 40, 60), RGB(220, 210, 200) } }, -- hộp nhung đồ bạc
	[115] = { mh = "HopAoDai", co = V(1.4, 0.4, 1.0), mau = { RGB(190, 40, 50), RGB(250, 225, 120), RGB(240, 200, 90) } },
}
MoHinhHang.MON = MON

-- mặc định theo loại (món chưa có trong bảng MON, vd món mới thêm sau Bản 1.0)
MoHinhHang.MAC_DINH = {
	A = { mh = "HopGiay", co = V(1.3, 0.9, 1.1), mau = { KRAFT, KRAFT_DAM } },
	B = { mh = "ThungCarton", co = V(1.8, 1.4, 1.4), mau = { RGB(170, 120, 70), RGB(220, 200, 150) } },
	C = { mh = "HopNho", co = V(1.1, 0.6, 0.9), mau = { RGB(60, 64, 78), RGB(75, 80, 95), RGB(200, 160, 70) } },
} :: { [string]: MonMoHinh }

-- món soMon (nil → mặc định theo loại)
function MoHinhHang.CuaMon(soMon: number?, maLoai: string?): MonMoHinh
	return (soMon and MON[soMon]) or MoHinhHang.MAC_DINH[maLoai or "A"] or MoHinhHang.MAC_DINH.A
end

-- số mô hình dùng chung / riêng (để tự kiểm tra và ghi vào bàn giao)
function MoHinhHang.Dem(): (number, number)
	local chung, rieng = 0, 0
	for _, mh in MoHinhHang.MO_HINH do
		if mh.rieng then
			rieng += 1
		else
			chung += 1
		end
	end
	return chung, rieng
end

return MoHinhHang
