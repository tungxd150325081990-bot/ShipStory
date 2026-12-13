--!strict
-- ============================================================================
-- Explorer: ServerStorage/ServerModules/CSGTViPham      (ModuleScript) — CHỈ SERVER
-- Bước 4.10 Phần 2 – CSGT bắt lỗi KHI ĐANG CHẠY (server quyết định tất cả)
--
-- Cách chạy (không có vòng lặp mỗi khung hình):
--   • Mỗi 0,25 giây: đo vị trí từng người đang lái → tốc độ, hướng đi,
--     phát hiện vi phạm (vượt đèn đỏ, ngược chiều, vỉa hè, không mũ, quá tốc độ)
--     và ghi thành "sự kiện" sống 2 giây.
--   • Mỗi 0,5 giây: xét từng đội CSGT có NHÌN THẤY sự kiện không
--     (trong 30 m phía trước hoặc 12 m quanh người, không bị nhà che).
--       - Đội đang tuần tra thấy → tuýt dừng ngay (gọi CSGTService.TuytTuanTra).
--       - Đội đang lập chốt thấy → ghi lỗi chờ, chỉ khi người đó đang đi VỀ
--         PHÍA chốt; tới chốt mới xử lý. Không đuổi theo ai cả.
--   • Máy bắn tốc độ (đi kèm chốt phố): xe máy đi qua chỗ bắn, hướng về chốt,
--     vượt giới hạn > 5 km/h → ghi lỗi chờ ở chốt phía trước (hết hạn 25 giây
--     hoặc khi rẽ đi xa > 70 m, vì luôn có đường vòng).
-- Không ai thấy thì không bị phạt. Không có cảnh báo trước nào ("báo chốt" cấm, #30).
-- Xe đạp chỉ bị bắt lỗi vượt đèn đỏ. Tiền phạt Phần 2 tính bằng CSGTLuatChung.TinhTienPhat
-- với giá xe server tự tra (ts.gia), ghi thêm dòng vào đúng biên bản "KiemTra" của Phần 1.
--
-- Nối với code thật (đã đối chiếu 11/12): CSGTService (bản đi kèm Phần 2) gọi
--   ViPham.KhoiDong(CSGTService) ở cuối BatDau, ViPham.LaDem / NenLapChot / TocDoTuanTra khi chạy đội,
--   ViPham.ThemVaoBienBan trong vaoKiemTra, ViPham.XeDapCoLoi trong quetChot, ViPham.DaXuLy trong ketThuc.
--   Trạng thái đội đúng Attribute TrangThai của CSGTService: "Chay" | "Chot" (+ "XuLy" khi đang dừng 1 người).
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ServerModules = ServerStorage:WaitForChild("ServerModules")

local Luat = require(Shared:WaitForChild("CSGTLuatChung") :: ModuleScript)
local DuongPho = require(ServerModules:WaitForChild("CSGTDuongPho") :: ModuleScript)
local CauNoi = require(ServerModules:WaitForChild("CSGTCauNoi") :: ModuleScript)
local BanTocDo = require(ServerModules:WaitForChild("CSGTBanTocDo") :: ModuleScript)

type Mau = { T: number, P: Vector3 }
type SuKien = { T: number, ViTri: Vector3, Loi: Luat.Loi }
type Cho = { Loi: Luat.Loi, Het: number }

type TheoDoi = {
	LichSu: { Mau }, -- vị trí 2 giây gần nhất
	TocDo: number, -- km/h
	TocDoTruoc: number, -- Sửa 11/12 (soát lại): km/h của cửa sổ 1 giây NGAY TRƯỚC (để đòi 2 cửa sổ liền nhau cùng vượt)
	MaxKmh: number, -- Sửa 11/12 (soát lại): tốc độ tối đa của xe đang lái (mẫu > × 1,1 là tốc độ ảo do lag)
	VuotMa: string?, -- Sửa 11/12 (soát lại): mã phố đang bị đo vượt tốc độ liên tục (tuần tra)
	VuotTu: number, -- lúc bắt đầu vượt liên tục trên phố VuotMa
	Huong: Vector3, -- hướng đang đi (XZ, đơn vị)
	Buoc: number, -- quãng đi được từ lần đo trước (studs)
	Nut: DuongPho.NutDen?, -- ngã tư có đèn đang đứng trong
	ViTriNgoaiNut: Vector3?, -- vị trí cuối cùng còn ở NGOÀI vạch dừng (Sửa 11/12: trước là ngoài vòng 22 studs)
	LucNgoaiNut: number?, -- Sửa 11/12 (soát lại): lúc ghi ViTriNgoaiNut (≈ lúc vượt vạch dừng)
	QuangNguoc: number,
	QuangViaHe: number,
	TrenViaHe: boolean,
	LanDoViaHe: number,
	KhongMuTu: number?,
	SuKien: { [string]: SuKien }, -- mã lỗi → lần gần nhất
	ChoChot: { [string]: { [string]: Cho } }, -- mã chốt → mã lỗi → lỗi chờ
	BanLuc: { [string]: number }, -- mã chốt → lúc bị máy bắn đo
	LaXeDap: boolean,
}

type ChotBan = {
	DiemBan: Vector3,
	ChotViTri: Vector3,
	GioiHan: number,
	TenPho: string,
}

local M = {}

local theoDoi: { [Player]: TheoDoi } = {}
local chotDangLap: { [string]: CauNoi.ChotInfo } = {}
local doiChot: { [string]: string } = {} -- id đội → mã chốt
local chotCoBan: { [string]: ChotBan } = {}
local diemChucNang: { Vector3 } = {}
local coViaHe = false
local ghiLog = false
local epBan = false
local daKhoiDong = false
local rng = Random.new()

local COS_NHIN = math.cos(math.rad(Luat.NUA_GOC_NHIN))
local COS_NGUOC = math.cos(math.rad(Luat.NGUOC_GOC))

local function phang(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function log(...: any)
	if ghiLog then
		print("[CSGT Phần 2]", ...)
	end
end

local function taoTheoDoi(): TheoDoi
	return {
		LichSu = {},
		TocDo = 0,
		TocDoTruoc = 0,
		MaxKmh = 80,
		VuotMa = nil,
		VuotTu = 0,
		Huong = Vector3.new(0, 0, -1),
		Buoc = 0,
		Nut = nil,
		ViTriNgoaiNut = nil,
		LucNgoaiNut = nil,
		QuangNguoc = 0,
		QuangViaHe = 0,
		TrenViaHe = false,
		LanDoViaHe = 0,
		KhongMuTu = nil,
		SuKien = {},
		ChoChot = {},
		BanLuc = {},
		LaXeDap = false,
	}
end

-- Xoá phần đo đạc tạm (khi xuống xe, bị dừng, mất nhân vật)
local function datLaiTam(td: TheoDoi)
	table.clear(td.LichSu)
	td.TocDo = 0
	td.TocDoTruoc = 0
	td.VuotMa = nil
	td.Buoc = 0
	td.Nut = nil
	td.ViTriNgoaiNut = nil
	td.LucNgoaiNut = nil
	td.QuangNguoc = 0
	td.QuangViaHe = 0
	td.TrenViaHe = false
	td.KhongMuTu = nil
end

local function ghiSuKien(td: TheoDoi, now: number, pos: Vector3, loi: Luat.Loi)
	local cu = td.SuKien[loi.Ma]
	if cu == nil or now - cu.T > Luat.NHO_VI_PHAM then
		log("vi phạm", loi.Ma, loi.DoKmh or "")
	end
	td.SuKien[loi.Ma] = { T = now, ViTri = pos, Loi = loi }
end

local function themCho(td: TheoDoi, maChot: string, loi: Luat.Loi, now: number)
	local ds = td.ChoChot[maChot]
	if ds == nil then
		ds = {}
		td.ChoChot[maChot] = ds
	end
	local cu = ds[loi.Ma]
	-- quá tốc độ: giữ lần đo cao hơn
	if cu and loi.Ma == "QuaTocDo" and (cu.Loi.DoKmh or 0) > (loi.DoKmh or 0) then
		cu.Het = now + Luat.BAN_HIEU_LUC
		return
	end
	ds[loi.Ma] = { Loi = loi, Het = now + Luat.BAN_HIEU_LUC }
end

-- Đang bật Ga giới hạn (Cài đặt, server ghi Attribute "CaiDat_GaGioiHan") → không bị bắt quá tốc độ,
-- cả tổ tuần tra lẫn máy bắn (Nhật ký #78; anh xác nhận lại 11/12, #139). Các lỗi khác vẫn bắt bình thường.
-- Sửa 13/12: anh chốt giữ miễn TUYỆT ĐỐI như #78 (không dùng ngưỡng +15 km/h của bản soát lại).
local function gaGioiHan(player: Player): boolean
	return player:GetAttribute("CaiDat_GaGioiHan") == true
end

local function ganDiemChucNang(pos: Vector3): boolean
	local p = phang(pos)
	for _, d in diemChucNang do
		if (p - d).Magnitude <= Luat.VIAHE_MIEN_GAN_DIEM then
			return true
		end
	end
	return false
end

-- ---------------------------------------------------------------------------
-- ĐO TỐC ĐỘ VÀ HƯỚNG
-- ---------------------------------------------------------------------------
local function capNhatDo(td: TheoDoi, now: number, pos: Vector3)
	local ls = td.LichSu
	local truoc = ls[#ls]
	table.insert(ls, { T = now, P = pos })
	while #ls > 9 do
		table.remove(ls, 1)
	end
	if truoc then
		local d = phang(pos - truoc.P)
		td.Buoc = d.Magnitude
		if d.Magnitude > 0.3 then
			td.Huong = d.Unit
		end
		-- dịch chuyển bất thường (dịch chuyển tức thời, hồi sinh) → đo lại từ đầu
		if td.Buoc > 60 then
			datLaiTam(td)
			table.insert(ls, { T = now, P = pos })
			return
		end
	else
		td.Buoc = 0
	end
	-- tốc độ trên cửa sổ ≈ 1 giây
	local goc: Mau? = nil
	for _, m in ls do
		if now - m.T <= Luat.CUA_SO_TOC_DO + 0.13 then
			goc = m
			break
		end
	end
	if goc and now - goc.T > 0.2 then
		td.TocDo = phang(pos - goc.P).Magnitude / (now - goc.T) * Luat.STUD_RA_KMH
	else
		td.TocDo = 0
	end
	-- Sửa 11/12 (soát lại): tốc độ cửa sổ 1 giây liền trước (mẫu cũ nhất cách `goc` ≤ ~1 giây → goc)
	td.TocDoTruoc = 0
	if goc then
		local g = goc :: Mau
		for _, m in ls do
			if m ~= g and g.T - m.T <= Luat.CUA_SO_TOC_DO + 0.13 then
				if g.T - m.T > 0.2 then
					td.TocDoTruoc = phang(g.P - m.P).Magnitude / (g.T - m.T) * Luat.STUD_RA_KMH
				end
				break
			end
		end
	end
end

-- Sửa 11/12 (soát lại): vị trí do máy người chơi gửi lên; lag dồn gói ra tốc độ ảo. Cả 2 cửa sổ đo gần nhất phải
-- không vượt tốc độ tối đa của xe × TOC_DO_AO thì mới dùng để bắt quá tốc độ (mẫu ảo bị bỏ).
local function tocDoTin(td: TheoDoi): boolean
	local tran = td.MaxKmh * Luat.TOC_DO_AO
	return td.TocDo <= tran and td.TocDoTruoc <= tran
end

-- ---------------------------------------------------------------------------
-- PHÁT HIỆN VI PHẠM (chỉ ghi sự kiện; phạt hay không là do đội có thấy không)
-- ---------------------------------------------------------------------------
local function phatHien(player: Player, td: TheoDoi, now: number, pos: Vector3)
	-- Sửa 11/12 (soát lại): bán kính theo bề rộng đoạn (nil) + ưu tiên đoạn đi dọc theo hướng xe (không khớp nhầm ngõ)
	local doan = DuongPho.DoanGan(pos, nil, td.Huong)
	local tenPho = if doan then doan.TenPho else nil

	-- 1. Vượt đèn đỏ (cả xe đạp)
	-- Sửa 11/12 (soát lại): luật mới (thay vòng 22 studs): chỉ tính khi xe vượt VẠCH DỪNG (rongNut/2 + 3, đúng chỗ
	-- xe NPC dừng) lúc đèn hướng mình đã đỏ > DEN_AN_HAN, rồi đi VÀO LÒNG ngã tư (rongNut/2) khi đèn vẫn đỏ, đang
	-- chạy > DEN_TOC_DO. Dừng sau xe NPC / nhích sát vạch / lỡ qua vạch rồi chờ xanh mới đi đều không bị tính.
	local nut, kcNut = DuongPho.NutDenGan(pos)
	if nut == nil then
		-- ngoài vạch dừng của mọi ngã tư có đèn
		td.Nut = nil
		td.ViTriNgoaiNut = pos
		td.LucNgoaiNut = now
	elseif kcNut <= nut.BanKinh then
		if td.Nut == nil or (td.Nut :: DuongPho.NutDen).Ma ~= nut.Ma then
			td.Nut = nut
			local truoc = td.ViTriNgoaiNut
			local lucTruoc = td.LucNgoaiNut
			if truoc and lucTruoc and td.TocDo > Luat.DEN_TOC_DO then
				local vao = nut.ViTri - phang(truoc)
				if vao.Magnitude > 1 and vao.Magnitude < 80 then
					local phaVach, giayVach = CauNoi.PhaDen(nut, vao.Unit, lucTruoc)
					local phaNay = CauNoi.PhaDen(nut, vao.Unit, now)
					if phaVach == "Do" and giayVach > Luat.DEN_AN_HAN and phaNay == "Do" then
						ghiSuKien(td, now, pos, { Ma = "VuotDen", TenPho = tenPho })
					end
				end
			end
		end
	end
	-- (giữa vạch dừng và lòng ngã tư: giữ nguyên, chờ xem có đi vào lòng ngã tư không)

	if td.LaXeDap then
		return -- xe đạp chỉ bị bắt vượt đèn đỏ
	end

	-- 2. Đi ngược chiều đường một chiều
	if doan and doan.MotChieu and td.TocDo > Luat.NGUOC_TOC_DO then
		local chieu = doan.B - doan.A
		if chieu.Magnitude > 1e-3 and td.Huong:Dot(chieu.Unit) <= COS_NGUOC then
			td.QuangNguoc += td.Buoc
			if td.QuangNguoc >= Luat.NGUOC_QUANG_DUONG then
				ghiSuKien(td, now, pos, { Ma = "NguocChieu", TenPho = doan.TenPho })
			end
		else
			td.QuangNguoc = 0
		end
	elseif td.Nut == nil then
		-- trong lòng ngã tư thì giữ nguyên quãng đang đếm
		td.QuangNguoc = 0
	end

	-- 3. Đi lên vỉa hè (dò tia xuống mỗi 0,5 giây)
	if coViaHe then
		if now - td.LanDoViaHe >= Luat.VIAHE_CHU_KY then
			td.LanDoViaHe = now
			local _, mat = CauNoi.DoMatDat(pos, pos.Y + 2)
			td.TrenViaHe = mat ~= nil and CauNoi.LaViaHe(mat :: BasePart)
		end
		if td.TrenViaHe and td.TocDo > Luat.VIAHE_TOC_DO and not ganDiemChucNang(pos) then
			td.QuangViaHe += td.Buoc
			if td.QuangViaHe >= Luat.VIAHE_QUANG_DUONG then
				ghiSuKien(td, now, pos, { Ma = "ViaHe", TenPho = tenPho })
			end
		else
			td.QuangViaHe = 0
		end
	end

	-- 4. Không đội mũ khi đang chạy
	-- Sửa 13/12 (🟡): dắt xe hết xăng (TOC_DAT = 5 km/h) không tính lỗi mũ
	if not CauNoi.DangDoiMu(player) and td.TocDo > Luat.MU_TOC_DO and player:GetAttribute("HetXang") ~= true then
		local tu = td.KhongMuTu
		if tu == nil then
			td.KhongMuTu = now
		elseif now - tu >= Luat.MU_THAY_GIAY then
			ghiSuKien(td, now, pos, { Ma = "KhongMu", TenPho = tenPho }) -- TenPho chỉ để biên bản tuần tra ghi đúng tên phố
		end
	else
		td.KhongMuTu = nil
	end

	-- 5. Quá tốc độ rõ ràng (đội tuần tra nhìn thấy)
	-- Sửa 11/12 (soát lại):
	--   • đoạn để lấy giới hạn: đi dọc theo hướng xe, nhiều đoạn song song thì lấy giới hạn CAO nhất (miệng ngõ,
	--     ngõ chạy sát phố lớn không còn làm giới hạn tụt xuống 30 km/h);
	--   • bỏ mẫu tốc độ ảo (> tốc độ tối đa của xe × 1,1) và phải vượt LIÊN TỤC ≥ VUOT_GIAY trên CÙNG một phố;
	--   • bật Ga giới hạn: miễn hẳn lỗi quá tốc độ (#78, anh chốt lại 13/12).
	local doanTD = DuongPho.DoanGan(pos, nil, td.Huong, true)
	local dangVuot = false
	if doanTD and tocDoTin(td) and not gaGioiHan(player) then
		local d = doanTD :: DuongPho.Doan
		local nguong = d.GioiHanKmh + Luat.DUNG_SAI_TUAN_TRA
		if td.TocDo > nguong then
			dangVuot = true
			if td.VuotMa ~= d.Ma then
				td.VuotMa = d.Ma
				td.VuotTu = now
			elseif now - td.VuotTu >= Luat.VUOT_GIAY then
				ghiSuKien(td, now, pos, {
					Ma = "QuaTocDo",
					DoKmh = td.TocDo,
					GioiHanKmh = d.GioiHanKmh,
					TenPho = d.TenPho,
					Nguon = "TuanTra",
				})
			end
		end
	end
	if not dangVuot then
		td.VuotMa = nil
	end
end

-- Máy bắn tốc độ ở các chốt đang lập
local function kiemTraBan(player: Player, td: TheoDoi, now: number, pos: Vector3, dangMua: boolean)
	-- Sửa 11/12 (soát lại): mẫu tốc độ ảo (lag) thì bỏ. Ga giới hạn: miễn hẳn (#78, anh chốt lại 13/12)
	if td.LaXeDap or (dangMua and not Luat.BAN_KHI_MUA) or not tocDoTin(td) or gaGioiHan(player) then
		return
	end
	local dungSai = Luat.DUNG_SAI_BAN
	for ma, b in chotCoBan do
		local tuMay = phang(pos) - b.DiemBan
		if tuMay.Magnitude > Luat.BAN_BAN_KINH then
			continue
		end
		local veChot = b.ChotViTri - phang(pos)
		if veChot.Magnitude < 1 or td.Huong:Dot(veChot.Unit) < 0.3 then
			continue -- đi ngược ra xa chốt thì không tính
		end
		-- Sửa 11/12 (soát lại): 2 cửa sổ đo 1 giây liền nhau đều phải vượt (1 gói lag dồn không đủ để bị phạt)
		if td.TocDo <= b.GioiHan + dungSai or td.TocDoTruoc <= b.GioiHan + dungSai then
			continue
		end
		local lan = td.BanLuc[ma]
		if lan and now - lan < Luat.BAN_HIEU_LUC then
			continue
		end
		td.BanLuc[ma] = now
		themCho(td, ma, {
			Ma = "QuaTocDo",
			DoKmh = td.TocDo,
			GioiHanKmh = b.GioiHan,
			TenPho = b.TenPho,
			Nguon = "BanTocDo",
		}, now)
		log("máy bắn", ma, math.floor(td.TocDo), "/", b.GioiHan)
	end
end

-- Bỏ lỗi chờ đã hết hạn, hoặc khi người chơi đã rẽ đi xa chốt
local function donCho(td: TheoDoi, now: number, pos: Vector3?)
	for ma, ds in td.ChoChot do
		local chot = chotDangLap[ma]
		local xa = chot == nil or (pos ~= nil and (phang(pos :: Vector3) - chot.ViTri).Magnitude > Luat.BAN_CACH_CHOT)
		if xa then
			td.ChoChot[ma] = nil
			continue
		end
		local conLai = false
		for maLoi, c in ds do
			if now > c.Het then
				ds[maLoi] = nil
			else
				conLai = true
			end
		end
		if not conLai then
			td.ChoChot[ma] = nil
		end
	end
end

-- ---------------------------------------------------------------------------
-- VÒNG ĐO 0,25 GIÂY
-- ---------------------------------------------------------------------------
local function vongDo()
	local now = workspace:GetServerTimeNow()
	local dangMua = CauNoi.DangMua()
	for _, player in Players:GetPlayers() do
		local td = theoDoi[player]
		if td == nil then
			td = taoTheoDoi()
			theoDoi[player] = td
		end
		local pos = CauNoi.ViTriNguoi(player)
		local info = if pos then CauNoi.ThongTinLai(player) else nil
		if pos == nil or info == nil then
			-- không lái / xe lái thử / xe thi sát hạch: không theo dõi
			datLaiTam(td)
			donCho(td, now, pos)
			continue
		end
		if player:GetAttribute("CSGTDung") == true or CauNoi.DaMien(player) then
			-- đang bị kiểm tra / đang được miễn: không ghi gì cả
			datLaiTam(td)
			table.clear(td.SuKien)
			table.clear(td.ChoChot)
			continue
		end
		td.LaXeDap = (info :: CauNoi.ThongTinLai).LaXeDap
		td.MaxKmh = (info :: CauNoi.ThongTinLai).MaxKmh -- Sửa 11/12 (soát lại): để bỏ mẫu tốc độ ảo
		capNhatDo(td, now, pos :: Vector3)
		phatHien(player, td, now, pos :: Vector3)
		kiemTraBan(player, td, now, pos :: Vector3, dangMua)
		donCho(td, now, pos)
	end
end

-- ---------------------------------------------------------------------------
-- ĐỘI CÓ NHÌN THẤY KHÔNG
-- ---------------------------------------------------------------------------
local function doiThay(doi: CauNoi.DoiCSGT, diem: Vector3): boolean
	local v = phang(diem) - doi.ViTri
	local d = v.Magnitude
	if d > Luat.TAM_NHIN then
		return false
	end
	if d > Luat.TAM_GAN and doi.Huong:Dot(v.Unit) < COS_NHIN then
		return false
	end
	if d < 2 then
		return true
	end
	-- Khu 1 gần như phẳng: bắn tia ngang ở độ cao ≈ 1,4 m trên chỗ vi phạm
	local goc = Vector3.new(doi.ViTri.X, diem.Y + 2, doi.ViTri.Z)
	local dich = diem + Vector3.new(0, 2, 0)
	local kq = workspace:Raycast(goc, dich - goc, CauNoi.ThamSoNhin())
	return kq == nil
end

local function cacLoiDuocThay(td: TheoDoi, doi: CauNoi.DoiCSGT, now: number): { Luat.Loi }
	local ra: { Luat.Loi } = {}
	for _, sk in td.SuKien do
		if now - sk.T <= Luat.NHO_VI_PHAM and doiThay(doi, sk.ViTri) then
			table.insert(ra, sk.Loi)
		end
	end
	return ra
end

local function chuanHoaChot(chot: CauNoi.ChotInfo): CauNoi.ChotInfo
	-- CSGTService đưa sẵn chỗ bắn (CSGTKhu1.chot cột 7, 8). Dự phòng: 180 studs (≈ 50 m) về phía xe chạy tới
	if chot.DiemBanTocDo == nil and not chot.LaNgo then
		chot.DiemBanTocDo = chot.ViTri + chot.HuongNhin * 180
	end
	return chot
end

local function vongNhin()
	local now = workspace:GetServerTimeNow()
	local dsDoi = CauNoi.DanhSachDoi()

	-- đồng bộ chốt đang lập / đã dỡ theo danh sách đội của CSGTService
	local conChot: { [string]: boolean } = {}
	for _, doi in dsDoi do
		local c = doi.Chot
		-- Sửa 13/12 (🟠1 mới): đội đứng chốt đang kiểm 1 người (TrangThai "XuLy", Chot vẫn có) = chốt còn lập. Trước đây
		-- coi như dỡ chốt → gỡ máy bắn, xoá lỗi chờ của mọi người, kiểm xong lại tung xúc xắc máy bắn lần nữa.
		if (doi.TrangThai == "Chot" or doi.TrangThai == "XuLy") and c and c.Ma ~= "" then
			conChot[c.Ma] = true
			if chotDangLap[c.Ma] == nil then
				M.KhiLapChot(doi.Id, c)
			end
		end
	end
	for ma in chotDangLap do
		if not conChot[ma] then
			M.KhiDonChot(nil, ma)
		end
	end

	local daChon: { [Player]: boolean } = {}
	for _, doi in dsDoi do
		if doi.TrangThai == "Chay" then
			-- chọn người gần nhất mà đội thấy vi phạm (mỗi đội 1 người)
			local tot: Player? = nil
			local loiTot: { Luat.Loi } = {}
			local kcTot = math.huge
			for player, td in theoDoi do
				if daChon[player] or next(td.SuKien) == nil then
					continue
				end
				local pos = CauNoi.ViTriNguoi(player)
				if pos == nil then
					continue
				end
				local kc = (phang(pos :: Vector3) - doi.ViTri).Magnitude
				if kc >= kcTot then
					continue
				end
				local loi = cacLoiDuocThay(td, doi, now)
				if #loi > 0 then
					tot, loiTot, kcTot = player, loi, kc
				end
			end
			if tot then
				local p = tot :: Player
				daChon[p] = true
				local ok = CauNoi.TuytTuanTra(doi.Id, p, Luat.GopLoi(loiTot))
				log("đội", doi.Id, "tuýt", p.Name, #loiTot, "lỗi →", ok)
				if ok then
					M.DaXuLy(p)
				end
			end
		elseif (doi.TrangThai == "Chot" or doi.TrangThai == "XuLy") and doi.Chot then -- Sửa 13/12 (🟠1 mới): chốt có 2–3 người, đang kiểm 1 người vẫn ghi lỗi người khác
			local chot = doi.Chot :: CauNoi.ChotInfo
			for player, td in theoDoi do
				if next(td.SuKien) == nil or (td.LaXeDap and td.SuKien.VuotDen == nil) then
					continue
				end
				local pos = CauNoi.ViTriNguoi(player)
				if pos == nil then
					continue
				end
				local veChot = chot.ViTri - phang(pos :: Vector3)
				if veChot.Magnitude > Luat.BAN_CACH_CHOT then
					continue
				end
				if veChot.Magnitude > 4 and td.Huong:Dot(veChot.Unit) < 0.3 then
					continue -- đang đi xa chốt: không đuổi theo
				end
				for _, loi in cacLoiDuocThay(td, doi, now) do
					local l = table.clone(loi)
					l.Nguon = "Chot"
					themCho(td, chot.Ma, l, now)
				end
			end
		end
	end
end

-- ---------------------------------------------------------------------------
-- API CHO CSGTService
-- ---------------------------------------------------------------------------

-- Đêm khuya 23:00–05:00 (giờ game)?
function M.LaDem(): boolean
	return Luat.LaDemKhuya(CauNoi.GioGame())
end

-- Số đội nên có: 1 đội / 5 người, 1–4 đội (đúng công thức Phần 1); đêm khuya × 0,5 (ít nhất 1); 0 người = 0 đội
function M.SoDoi(soNguoi: number): number
	if soNguoi <= 0 then
		return 0
	end
	return Luat.SoDoi(soNguoi, M.LaDem())
end

-- Tới lượt lập chốt: trời mưa thì phần lớn "trú mưa", tuần tra tiếp
function M.NenLapChot(): boolean
	if CauNoi.DangMua() then
		return rng:NextNumber() < Luat.MUA_TI_LE_LAP_CHOT
	end
	return true
end

-- Tốc độ chạy tuần tra (km/h): mưa chạy chậm hơn
function M.TocDoTuanTra(): number
	return if CauNoi.DangMua() then Luat.TOC_DO_TUAN_TRA_MUA else Luat.TOC_DO_TUAN_TRA
end

-- Đội vừa lập chốt xong → quyết định có đặt máy bắn tốc độ không
function M.KhiLapChot(doiId: string, chotGoc: CauNoi.ChotInfo)
	local chot = chuanHoaChot(chotGoc)
	chotDangLap[chot.Ma] = chot
	doiChot[doiId] = chot.Ma
	if chot.LaNgo or chot.DiemBanTocDo == nil then
		return
	end
	if CauNoi.DangMua() and not Luat.BAN_KHI_MUA then
		return
	end
	local tiLe = if M.LaDem() then Luat.BAN_TI_LE_DEM else Luat.BAN_TI_LE_NGAY
	if not epBan and rng:NextNumber() >= tiLe then
		return
	end
	local diem = chot.DiemBanTocDo :: Vector3
	-- Sửa 11/12 (soát lại): giới hạn lấy theo ĐOẠN CỦA CHÍNH CHỐT (CSGTKhu1.chot cột 2), không lấy đoạn gần điểm bắn
	-- nhất (chốt P5 trên phố 60 km/h từng lấy nhầm ngõ 30 km/h cách điểm bắn 2,9 studs). Dự phòng: đoạn gần nhất đi
	-- DỌC theo hướng xe tới chốt (= -HuongNhin), ưu tiên giới hạn cao.
	local doan = if chot.MaDoan then DuongPho.DoanTheoMa(chot.MaDoan :: string) else nil
	if doan == nil then
		doan = DuongPho.DoanGan(diem, 30, -chot.HuongNhin, true)
	end
	chotCoBan[chot.Ma] = {
		DiemBan = phang(diem),
		ChotViTri = chot.ViTri,
		GioiHan = if doan then doan.GioiHanKmh else 50,
		TenPho = if doan then doan.TenPho else "",
	}
	BanTocDo.Dat(chot.Ma, diem, chot.HuongNhin)
	log("chốt", chot.Ma, "có máy bắn tốc độ")
end

-- Đội dọn chốt → cất máy, bỏ mọi lỗi chờ ở chốt đó
function M.KhiDonChot(doiId: string?, maChot: string?)
	local ma = maChot
	if ma == nil and doiId then
		ma = doiChot[doiId]
	end
	if ma == nil then
		return
	end
	local m = ma :: string
	for id, c in doiChot do
		if c == m then
			doiChot[id] = nil
		end
	end
	chotDangLap[m] = nil
	chotCoBan[m] = nil
	BanTocDo.Go(m)
	for _, td in theoDoi do
		td.ChoChot[m] = nil
		td.BanLuc[m] = nil
	end
end

-- Chốt đang kiểm tra người chơi → lấy các lỗi đã ghi chờ cho chốt này (rồi xoá)
function M.LayLoiChoChot(player: Player, maChot: string): { Luat.Loi }
	local td = theoDoi[player]
	if td == nil then
		return {}
	end
	local ds = td.ChoChot[maChot]
	td.ChoChot[maChot] = nil
	local ra: { Luat.Loi } = {}
	if ds then
		local now = workspace:GetServerTimeNow()
		for _, c in ds do
			if now <= c.Het then
				table.insert(ra, c.Loi)
			end
		end
	end
	return Luat.GopLoi(ra)
end

local function lamTron(so: number): number
	return math.floor(so / Luat.LAM_TRON + 0.5) * Luat.LAM_TRON
end

-- CSGTService.vaoKiemTra gọi: thêm dòng lỗi Phần 2 (lỗi chờ ở chốt này + lỗi đội tuần tra vừa thấy) vào
-- đúng bảng `loi` của biên bản Phần 1 (mỗi dòng { ten, phanTram, tien } + ma để client hiện lời nhắc).
-- Không đổi 2 dòng mũ / bằng của Phần 1. Cả biên bản không quá TRAN_PHAN_TRAM % giá xe.
function M.ThemVaoBienBan(player: Player, maChot: string, loiThem: { Luat.Loi }?, gia: number, laXeDap: boolean, coMu: boolean, loi: { any })
	local ds: { Luat.Loi } = M.LayLoiChoChot(player, maChot)
	for _, l in loiThem or {} do
		table.insert(ds, l)
	end
	local loc: { Luat.Loi } = {}
	for _, l in Luat.GopLoi(ds) do
		if laXeDap and l.Ma ~= "VuotDen" then
			continue -- xe đạp chỉ phạt vượt đèn đỏ
		end
		if l.Ma == "KhongBang" or (l.Ma == "KhongMu" and not coMu) then
			continue -- Phần 1 đã có dòng riêng cho 2 lỗi này
		end
		table.insert(loc, l)
	end
	if #loc == 0 then
		return
	end
	local _, dong = Luat.TinhTienPhat(gia, loc)
	local daCo = 0
	for _, r in loi do
		daCo += tonumber(r.tien) or 0
	end
	local conDuoc = math.max(0, math.max(Luat.PHAT_TOI_THIEU, lamTron(gia * Luat.TRAN_PHAN_TRAM / 100)) - daCo)
	for i, l in loc do
		local d = dong[i]
		local tien = math.min(d.Tien, conDuoc)
		conDuoc -= tien
		local ten = Luat.DongBienBan(l)
		if l.Ma == "KhongMu" then
			ten = "Không đội mũ bảo hiểm khi đang chạy"
		end
		-- Sửa 13/12 (🟡): toiThieu = tiền dòng này là mức tối thiểu (xe rẻ / miễn phí), biên bản không in "x% giá xe"
		table.insert(loi, { ten = ten, phanTram = d.PhanTram, tien = tien, ma = l.Ma,
			toiThieu = tien > 0 and lamTron(gia * d.PhanTram / 100) < Luat.PHAT_TOI_THIEU })
	end
end

-- CSGTService.quetChot gọi cho người đi XE ĐẠP tới chốt: chỉ dừng nếu tổ ở chốt (hoặc ai đó) đã ghi lỗi
-- vượt đèn đỏ chờ ở chốt này
function M.XeDapCoLoi(player: Player, maChot: string): boolean
	local td = theoDoi[player]
	if td == nil or not td.LaXeDap then
		return false
	end
	local ds = td.ChoChot[maChot]
	local c = ds and ds.VuotDen
	return c ~= nil and workspace:GetServerTimeNow() <= c.Het
end

-- Gọi sau khi đã lập biên bản xong (dù ở chốt hay tuần tra)
function M.DaXuLy(player: Player)
	local td = theoDoi[player]
	if td then
		table.clear(td.SuKien)
		table.clear(td.ChoChot)
		datLaiTam(td)
	end
end

-- ---------------------------------------------------------------------------
-- CÔNG CỤ THỬ TRONG STUDIO: game.ServerStorage._CSGT2:Invoke("Xem")
-- ---------------------------------------------------------------------------
local function taoCongCuThu()
	if not RunService:IsStudio() then
		return
	end
	local bf = Instance.new("BindableFunction")
	bf.Name = "_CSGT2"
	bf.OnInvoke = function(lenh: string, a: any, b: any): any
		if lenh == "Xem" then
			local dong: { string } = {}
			table.insert(dong, string.format("Đêm khuya: %s · Mưa: %s · Giờ game: %.1f", tostring(M.LaDem()), tostring(CauNoi.DangMua()), CauNoi.GioGame()))
			for ma, bb in chotCoBan do
				table.insert(dong, string.format("Chốt %s: có máy bắn, giới hạn %d km/h", ma, bb.GioiHan))
			end
			for player, td in theoDoi do
				local sk: { string } = {}
				for maLoi in td.SuKien do
					table.insert(sk, maLoi)
				end
				local cho: { string } = {}
				for maChot, ds in td.ChoChot do
					for maLoi in ds do
						table.insert(cho, maChot .. ":" .. maLoi)
					end
				end
				table.insert(dong, string.format("%s · %d km/h · sự kiện [%s] · chờ chốt [%s]", player.Name, math.floor(td.TocDo), table.concat(sk, ","), table.concat(cho, ",")))
			end
			local s = table.concat(dong, "\n")
			print(s)
			return s
		elseif lenh == "EpDoGan" then
			-- EpDoGan(tênNgườiChơi, giây): ép đỏ ngã tư có đèn gần người đó nhất (trong 200 studs)
			local pl = Players:FindFirstChild(tostring(a))
			local pos = if pl and pl:IsA("Player") then CauNoi.ViTriNguoi(pl) else nil
			if pos == nil then
				return "Không thấy người chơi"
			end
			local _, dsNut = CauNoi.DocBanDo()
			local tot: DuongPho.NutDen? = nil
			local kcTot = 200
			for _, n in dsNut do
				local kc = (n.ViTri - phang(pos :: Vector3)).Magnitude
				if kc < kcTot then
					tot, kcTot = n, kc
				end
			end
			if tot == nil then
				return "Không có ngã tư có đèn trong 200 studs"
			end
			CauNoi.EpDo((tot :: DuongPho.NutDen).Ma, tonumber(b) or 30)
			return "Đã ép đỏ ngã tư " .. (tot :: DuongPho.NutDen).Ma .. " trong " .. tostring(tonumber(b) or 30) .. " giây (chỉ server coi là đỏ, đèn hiển thị không đổi)"
		elseif lenh == "Log" then
			ghiLog = not ghiLog
			return "Log: " .. tostring(ghiLog)
		elseif lenh == "BatBan" then
			epBan = not epBan
			return "Mọi chốt phố có máy bắn: " .. tostring(epBan)
		elseif lenh == "XoaCho" then
			for _, td in theoDoi do
				table.clear(td.SuKien)
				table.clear(td.ChoChot)
				table.clear(td.BanLuc)
			end
			return "Đã xoá mọi lỗi đang ghi"
		end
		return "Lệnh: Xem | EpDoGan(tên, giây) | Log | BatBan | XoaCho"
	end
	bf.Parent = ServerStorage
end

-- ---------------------------------------------------------------------------
-- KHỞI ĐỘNG (CSGTService.BatDau gọi ở cuối, truyền chính CSGTService vào)
-- ---------------------------------------------------------------------------
function M.KhoiDong(csgtService: any)
	if daKhoiDong then
		return
	end
	daKhoiDong = true
	CauNoi.GanCSGT(csgtService)

	local dsDoan, dsNut = CauNoi.DocBanDo()
	DuongPho.Nap(dsDoan, dsNut)
	diemChucNang = CauNoi.DocDiemChucNang()
	coViaHe = CauNoi.CoDuLieuViaHe()
	if not coViaHe then
		warn("[CSGT Phần 2] Không thấy thư mục workspace.Khu1.ViaHe → tạm tắt bắt lỗi đi lên vỉa hè.")
	end
	local nD, nN = DuongPho.ThongKe()
	print(string.format("[CSGT Phần 2] Đã nạp %d đoạn đường, %d ngã tư có đèn, %d điểm chức năng.", nD, nN, #diemChucNang))

	Players.PlayerRemoving:Connect(function(player: Player)
		theoDoi[player] = nil
	end)

	taoCongCuThu()

	task.spawn(function()
		while true do
			task.wait(Luat.CHU_KY_DO)
			local ok, loi = pcall(vongDo)
			if not ok then
				warn("[CSGT Phần 2] vòng đo lỗi: " .. tostring(loi))
			end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(Luat.CHU_KY_DOI)
			local ok, loi = pcall(vongNhin)
			if not ok then
				warn("[CSGT Phần 2] vòng nhìn lỗi: " .. tostring(loi))
			end
		end
	end)
end

return M
