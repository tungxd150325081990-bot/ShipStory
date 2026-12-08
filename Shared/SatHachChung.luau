--!strict
-- SatHachChung (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server (bước 4.9, #136, chủ dự án chốt 08/12)
-- Mọi con số của TRUNG TÂM SÁT HẠCH A1 (điểm 28, bãi xe Trần Nhật Duật) + hình SÂN THI ở 1 chỗ để cân bằng ở 6.7.
-- Ở đây KHÔNG có đáp án lý thuyết (đáp án nằm ở ServerStorage/ServerModules/CauHoiA1, client không đọc được).
-- Server tự chấm điểm thực hành theo vị trí nhân vật nó thấy; client chỉ dùng hình sân để vẽ mũi chỉ đường.

local SatHachChung = {}

SatHachChung.DIEM = 28 -- Shared/DiemKhu1: "Trung tâm sát hạch bằng A1"
SatHachChung.KC_QUAY = 9 -- studs (≈ 2,5 m): đứng gần Ô 1 chừng này mới mở bảng / đóng phí / vào thi (#137: thu lại vì trong nhà có ghế chờ)
SatHachChung.KC_GHE = 4.5 -- studs: đứng cạnh ghế trống chừng này thì hiện nút "🪑 Ngồi chờ"

-- ===== Lệ phí (chỉ tiền game) =====
SatHachChung.LE_PHI = 50000 -- thi cả 2 phần (lý thuyết + thực hành)
SatHachChung.LE_PHI_LAI = 20000 -- trượt phần nào thi lại phần đó

-- ===== Lý thuyết =====
SatHachChung.SO_CAU = 10 -- 10 câu: 2 câu điểm liệt + 8 câu thường
SatHachChung.SO_CAU_LIET = 2
SatHachChung.CAU_DAT = 8 -- đúng từ 8/10 là đạt (sai câu điểm liệt là trượt luôn)
SatHachChung.GIAY_LY_THUYET = 150 -- 2 phút 30 giây

-- ===== Thực hành =====
SatHachChung.XE_THI = "LiDon" -- xe số của trung tâm (ai chưa có xe số cũng thi được)
SatHachChung.BIEN_XE_THI = "SÁT HẠCH"
SatHachChung.DIEM_GOC = 100
SatHachChung.DIEM_DAT = 80
SatHachChung.TRU_CHAM_VACH = 5
SatHachChung.TRU_CHONG_CHAN = 5
SatHachChung.TRU_QUA_GIO = 5
SatHachChung.GIAY_TOI_DA = 240 -- cả bài thực hành tối đa 4 phút, quá thì trượt
SatHachChung.EXP_DAT = 50
SatHachChung.HUY_HIEU = "CoBangA1" -- huy hiệu "Có bằng rồi!"

-- Bánh xe chạm vạch: tâm xe lệch khỏi tim làn quá (nửa bề rộng làn − LECH_CHAM). Ra ngoài hình: quá (nửa bề rộng + LECH_RA)
SatHachChung.LECH_CHAM = 0.7 -- ≈ nửa bề ngang xe
SatHachChung.LECH_RA = 0.9
-- Chống chân: đang trong bài mà xe gần như đứng yên quá 1 giây
SatHachChung.TOC_CHONG_CHAN = 1.2 -- studs/giây (≈ 1 km/h)
SatHachChung.GIAY_CHONG_CHAN = 1.0

-- 4 bài thi (thứ tự chạy). gioiHan = giây, quá thì −5 (1 lần mỗi bài)
export type Bai = { ten: string, nuaRong: number, gioiHan: number }
SatHachChung.BAI = {
	{ ten = "Vòng số 8", nuaRong = 3.0, gioiHan = 40 },
	{ ten = "Đường thẳng hẹp", nuaRong = 2.2, gioiHan = 15 },
	{ ten = "Đường quanh co", nuaRong = 2.8, gioiHan = 20 },
	{ ten = "Đường gồ ghề", nuaRong = 3.0, gioiHan = 15 },
} :: { Bai }
SatHachChung.NUA_RONG_NOI = 8 -- đoạn nối giữa các bài: không chấm vạch, chỉ trượt khi đi ra khỏi sân

-- ===== Toạ độ sân: bãi Trần Nhật Duật là dải đất chéo, dùng hệ (u, n) cho dễ dựng =====
-- u: dọc bãi (từ đầu Bắc xuống Nam), n: ngang bãi (0 = mép vỉa hè phố, tăng dần ra phía sông)
local GOC = Vector3.new(-6.8, 0, -2824.8)
local U = Vector3.new(-256.9, 0, -316.3).Unit
local N = Vector3.new(-U.Z, 0, U.X) -- vuông góc U, hướng ra phía sông (xa phố)
SatHachChung.MAT_SAN = 4.0 -- mặt đất của bãi (studs)
function SatHachChung.TheGioi(u: number, n: number, y: number?): Vector3
	local p = GOC + U * u + N * n
	return Vector3.new(p.X, y or SatHachChung.MAT_SAN, p.Z)
end
SatHachChung.HUONG_U = U
SatHachChung.HUONG_N = N

-- Nhà chờ + quầy (#137, 08/12): SÁT PHỐ, cửa mở thẳng ra vỉa hè (hướng −n); sân thi nằm phía sau và bên phải nhà
-- (như trung tâm sát hạch thật: văn phòng ở cổng, sân ở trong), đường thi không đi qua trước cửa.
-- Gốc (u, n) = giữa sàn; rộng dọc u, sâu dọc n (tường sau ở n + sau/2). ServerModules/NhaChoSatHach dựng theo số này.
SatHachChung.NHA_CHO = { u = 255, n = 25, rong = 60, sau = 36, cao = 11 }
-- Quầy (Ô 1) và chỗ người chơi đứng (vòng vàng) — PHẢI khớp NhaChoSatHach: ô 1 ở x = −7, mặt quầy z = sau/2 − 7, đứng lùi 4,5
SatHachChung.QUAY = { u = 248, n = 36 }
SatHachChung.CHO_DUNG = { u = 248, n = 31.5 }
-- Lối đi bộ ngắn từ mép vỉa hè tới cửa nhà chờ
SatHachChung.LOI_DI = { u = 255, n1 = -3, n2 = 6 }
SatHachChung.XUAT_PHAT = { u = 305, n = 32 } -- xe thi đặt ở đây (bên phải nhà chờ), nhìn theo +u

-- ===== Đường thi: dãy điểm tim làn cách nhau ~2 studs, mỗi điểm ghi thuộc bài nào (0 = đoạn nối) =====
export type DiemSan = { p: Vector3, bai: number, nuaRong: number }
local BUOC = 2

local function dungDuong(): { DiemSan }
	local ds: { DiemSan } = {}
	local function them(u: number, n: number, bai: number)
		local nr = if bai > 0 then SatHachChung.BAI[bai].nuaRong else SatHachChung.NUA_RONG_NOI
		table.insert(ds, { p = SatHachChung.TheGioi(u, n), bai = bai, nuaRong = nr })
	end
	local function thang(u1: number, n1: number, u2: number, n2: number, bai: number)
		local dai = math.sqrt((u2 - u1) ^ 2 + (n2 - n1) ^ 2)
		local so = math.max(1, math.floor(dai / BUOC + 0.5))
		for i = 1, so do
			local t = i / so
			them(u1 + (u2 - u1) * t, n1 + (n2 - n1) * t, bai)
		end
	end
	-- vòng tròn: tâm (cu, cn), bán kính r, góc t chạy từ 0 → 2π (hoặc tới tMax), hàm f trả (du, dn) theo t
	local function cung(cu: number, cn: number, r: number, tMax: number, f: (number) -> (number, number), bai: number)
		local so = math.max(4, math.floor(r * tMax / BUOC + 0.5))
		for i = 1, so do
			local du, dn = f(tMax * i / so)
			them(cu + du * r, cn + dn * r, bai)
		end
	end
	-- #137 (08/12): đường thi vòng ra sau nhà chờ: số 8 bên phải nhà → rẽ lên phía sông → bài 2–4 chạy dọc dải n = 82
	local X, R8 = SatHachChung.XUAT_PHAT, 10
	local U8, N8 = 355, X.n -- điểm giao số 8
	local NS = 82 -- dải bài 2–4 (phía sông, sau lưng nhà chờ)
	them(X.u, X.n, 0)
	-- vào sân → điểm giao của số 8
	thang(X.u, X.n, U8, N8, 0)
	-- Bài 1: vòng số 8 = vòng A (tâm phía phố) rồi vòng B (tâm phía sông), đều quay về điểm giao, nhìn theo +u
	cung(U8, N8 - R8, R8, 2 * math.pi, function(t) return math.sin(t), math.cos(t) end, 1)
	cung(U8, N8 + R8, R8, 2 * math.pi, function(t) return math.sin(t), -math.cos(t) end, 1)
	-- nối: chạy thẳng, rẽ trái (bán kính 12) lên phía sông, thẳng, rẽ trái lần nữa vào dải n = 82 chạy ngược về đầu bãi
	thang(U8, N8, 385, N8, 0)
	cung(385, N8 + 12, 12, math.pi / 2, function(t) return math.sin(t), -math.cos(t) end, 0)
	thang(397, N8 + 12, 397, NS - 12, 0)
	cung(385, NS - 12, 12, math.pi / 2, function(t) return math.cos(t), math.sin(t) end, 0)
	thang(385, NS, 377, NS, 0)
	-- Bài 2: đường thẳng hẹp 40 studs (≈ 11 m)
	thang(377, NS, 337, NS, 2)
	thang(337, NS, 327, NS, 0)
	-- Bài 3: đường quanh co (hình sin biên độ 5, bước sóng 40, dài 60 studs)
	local soQC = 30
	for i = 1, soQC do
		local d = 60 * i / soQC
		them(327 - d, NS + 5 * math.sin(2 * math.pi * d / 40), 3)
	end
	thang(267, NS, 257, NS, 0)
	-- Bài 4: đường gồ ghề 30 studs (có gờ ngang)
	thang(257, NS, 227, NS, 4)
	-- về đích
	thang(227, NS, 215, NS, 0)
	return ds
end
SatHachChung.DUONG = dungDuong()
SatHachChung.GO_GHE = { u1 = 255, u2 = 229, n = 82, cach = 3 } -- gờ ngang ở bài 4 (chỉ để nhìn và rung xe)
SatHachChung.SO_8 = { u = 355, n = 32, r = 10 } -- điểm giao + bán kính 2 vòng (cọc mốc đặt theo đây)
-- nền bê tông dưới sân thi (u1, n1, u2, n2)
SatHachChung.NEN_SAN = { { 298, 6, 410, 60 }, { 385, 58, 410, 72 }, { 210, 70, 410, 94 } }

-- khoảng cách từ điểm p tới đoạn a–b (mặt phẳng ngang)
function SatHachChung.KcDoan(p: Vector3, a: Vector3, b: Vector3): number
	local ab = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local ap = Vector3.new(p.X - a.X, 0, p.Z - a.Z)
	local d2 = ab:Dot(ab)
	local t = if d2 > 1e-6 then math.clamp(ap:Dot(ab) / d2, 0, 1) else 0
	return (ap - ab * t).Magnitude
end

-- Tìm điểm gần nhất trong cửa sổ [i − lui, i + toi] (đi theo thứ tự, không nhảy cóc qua vòng số 8).
-- Trả (chỉ số mới, độ lệch khỏi tim làn tính theo studs)
function SatHachChung.TimTienDo(p: Vector3, i: number, lui: number?, toi: number?): (number, number)
	local ds = SatHachChung.DUONG
	local tot, lech = i, math.huge
	for k = math.max(1, i - (lui or 2)), math.min(#ds, i + (toi or 8)) do
		local a = ds[math.max(1, k - 1)].p
		local b = ds[k].p
		local d = SatHachChung.KcDoan(p, a, b)
		if d < lech - 1e-3 then
			tot, lech = k, d
		end
	end
	return tot, lech
end

return SatHachChung
