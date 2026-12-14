--!strict
-- ============================================================================
-- Explorer: ServerStorage/ServerModules/CSGTCauNoi      (ModuleScript) — CHỈ SERVER
-- Bước 4.10 Phần 2 – "CẦU NỐI": mọi chỗ Phần 2 đọc từ code cũ đều đi qua file này.
--
-- ĐÃ ĐỐI CHIẾU với code thật (11/12, bản anh gửi, hết 4.10 Phần 1):
--   • Shared/BanDoKhu1: nut[id] = {x, z}; doan[i] = {nutA, nutB, maTen, loai, mc, gioiHan, rong, ?, {điểm gấp x,z…}};
--     ten[maTen] = tên phố. mc: 0 hai chiều, 1 chỉ đi A→B, -1 chỉ đi B→A. loai: 1 đường lớn … 4 ngõ, 5 ngõ cụt.
--     (cách đọc y hệt Client/LaiThuXe)
--   • Shared/DiemKhu1.diem[i] = {so, loai, ten, ?, ?, x, z, huongX, huongZ}
--   • XeService.DangLai / DangLaiThu / XeNgoaiDuong → thông số ts (ts.khung "XeDap"/"XeSo"/"XeGa")
--   • Player Attribute "DoiMu"; workspace.Khu1 có thư mục Duong, ViaHe, BoVia, NenLot
--   • CSGTService.DanhSachDoi / DaMien / TuytTuanTra (thêm ở bản CSGTService đi kèm Phần 2)
--   • (11/12, nối khi cài vào Studio) ĐÈN THẬT: cột đèn workspace.Khu1.DenTinHieu (Attribute Nut, XanhPha1,
--     XanhPha2, LechNhip; con "MatDen" có Attribute Pha), màu tính bằng Shared/DenTinHieu.TrangThai — y hệt
--     Client/GiaoThong.denDo (xe NPC) và Client/DenGiaoThong (đèn người chơi nhìn thấy) → server và màn hình khớp nhau.
--   • GIỜ GAME = Shared/DongHoTheGioi.Gio() (đã tính cả workspace.GioThu khi thử trong Studio);
--     TRỜI MƯA = DongHoTheGioi.DangMua() (đọc workspace.ThoiTiet == "Mua" do ServerModules/ThoiTiet ghi).
--   MÓC NỐI M.Moc vẫn giữ để thay thế khi cần (vd thử trong Studio).
-- ============================================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ServerModules = ServerStorage:WaitForChild("ServerModules")

local Luat = require(Shared:WaitForChild("CSGTLuatChung") :: ModuleScript)
local DenTinHieu = require(Shared:WaitForChild("DenTinHieu") :: ModuleScript)
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript)
local DuongPho = require(ServerModules:WaitForChild("CSGTDuongPho") :: ModuleScript)
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local VachDung = require(Shared:WaitForChild("VachDungKhu1") :: ModuleScript) :: any -- sửa 13/12: vạch dừng sơn thật từng nhánh
local DiemKhu1 = require(Shared:WaitForChild("DiemKhu1") :: ModuleScript) :: any
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local XeService = require(ServerModules:WaitForChild("XeService")) :: any

export type ThongTinLai = {
	LaXeDap: boolean,
	MaXe: string,
	MaxKmh: number, -- Sửa 11/12 (soát lại): tốc độ tối đa của xe (ThongSoXe.maxKmh) để bỏ mẫu đo tốc độ ảo
}

export type ChotInfo = {
	Ma: string, -- "P1".."P15" (phố), "N1".."N5" (đầu ngõ) — đúng mã của CSGTService
	ViTri: Vector3, -- chỗ đứng chốt (Y = 0)
	HuongNhin: Vector3, -- hướng tổ CSGT nhìn ra = ngược chiều xe đang chạy tới chốt
	DiemBanTocDo: Vector3?, -- chỗ máy bắn tốc độ (CSGTKhu1.chot cột 7, 8: trên vỉa hè, trước chốt ≈ 50 m)
	LaNgo: boolean,
	TenPho: string,
	MaDoan: string?, -- Sửa 11/12 (soát lại): mã đoạn BanDoKhu1 của chính chốt (CSGTKhu1.chot cột 2) → giới hạn máy bắn
}

export type DoiCSGT = {
	Id: string, -- số đội (doi.so) dạng chuỗi
	ViTri: Vector3,
	Huong: Vector3,
	TrangThai: string, -- "Chay" | "Chot" | "XuLy" (đúng giá trị Attribute TrangThai của CSGTService)
	Chot: ChotInfo?,
}

local M = {}

-- ---------------------------------------------------------------------------
-- MÓC NỐI (tùy chọn): để nil = dùng đèn / giờ / mưa thật ở dưới. Gán hàm khác vào đây nếu muốn thay khi thử.
-- ---------------------------------------------------------------------------
M.Moc = {
	GioGame = nil :: (() -> number)?, -- giờ game 0..24
	DangMua = nil :: (() -> boolean)?,
	PhaDen = nil :: ((maNut: string, huongVao: Vector3, t: number) -> (string, number))?,
	NutCoDen = nil :: (() -> { string })?, -- danh sách mã nút (khóa của BanDoKhu1.nut) có đèn tín hiệu
}

local csgt: any = nil -- CSGTService, gán qua GanCSGT (tránh vòng require)

local daCanhBao: { [string]: boolean } = {}
local function canhBao1Lan(khoa: string, noiDung: string)
	if daCanhBao[khoa] then
		return
	end
	daCanhBao[khoa] = true
	warn("[CSGT Phần 2] " .. noiDung)
end

local function phang(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

function M.GanCSGT(mod: any)
	csgt = mod
end

-- ---------------------------------------------------------------------------
-- 1. BẢN ĐỒ (Shared/BanDoKhu1) — đọc y như Client/LaiThuXe
-- ---------------------------------------------------------------------------
local function gioiHanMacDinh(loai: number): number
	if loai >= 4 then
		return 30 -- ngõ
	elseif loai == 1 then
		return 60 -- đường lớn
	end
	return 50
end

-- Ngã tư có đèn: mỗi cột đèn trong workspace.Khu1.DenTinHieu có Attribute Nut = mã nút BanDoKhu1 (giống Client/GiaoThong)
local function cacCotDen(): { Instance }
	local khu = workspace:FindFirstChild("Khu1")
	local f = khu and khu:FindFirstChild("DenTinHieu")
	return if f then f:GetChildren() else {}
end

local function maNutCoDen(viTriNut: { [string]: Vector3 }): { [string]: boolean }
	local ra: { [string]: boolean } = {}
	if M.Moc.NutCoDen then
		for _, ma in M.Moc.NutCoDen() do
			ra[tostring(ma)] = true
		end
		return ra
	end
	for _, cot in cacCotDen() do
		local n = cot:GetAttribute("Nut")
		if typeof(n) == "number" and viTriNut[tostring(n)] then
			ra[tostring(n)] = true
		end
	end
	return ra
end

function M.DocBanDo(): ({ DuongPho.Doan }, { DuongPho.NutDen })
	local dsDoan: { DuongPho.Doan } = {}
	local dsNut: { DuongPho.NutDen } = {}
	local nut = BanDo.nut
	local viTriNut: { [string]: Vector3 } = {}
	for k, v in nut do
		if typeof(v) == "table" and typeof(v[1]) == "number" and typeof(v[2]) == "number" then
			viTriNut[tostring(k)] = Vector3.new(v[1], 0, v[2])
		end
	end
	local trucNut: { [string]: Vector3 } = {}
	-- Sửa 11/12 (soát lại): bề rộng đường lớn nhất ở mỗi nút (y như rongNut của Client/GiaoThong) → vạch dừng NPC
	local rongNut: { [string]: number } = {}
	for i, d in BanDo.doan do
		local a, b = nut[d[1]], nut[d[2]]
		if not a or not b then
			continue
		end
		local diem = { a[1], a[2] }
		for _, v in d[9] or {} do
			table.insert(diem, v)
		end
		table.insert(diem, b[1])
		table.insert(diem, b[2])
		local loai = d[4] or 3
		local mc = d[5] or 0
		local gioiHan = if typeof(d[6]) == "number" then d[6] else gioiHanMacDinh(loai)
		local ten = BanDo.ten[d[3]] or ""
		local rong = if typeof(d[7]) == "number" then d[7] else Luat.DEN_RONG_MAC_DINH
		for _, n in { tostring(d[1]), tostring(d[2]) } do
			rongNut[n] = math.max(rongNut[n] or 0, rong)
		end
		for j = 1, #diem - 3, 2 do
			local p1 = Vector3.new(diem[j], 0, diem[j + 1])
			local p2 = Vector3.new(diem[j + 2], 0, diem[j + 3])
			-- đường một chiều: luôn để A → B là chiều được đi
			local A, B = p1, p2
			if mc == -1 then
				A, B = p2, p1
			end
			table.insert(dsDoan, {
				Ma = tostring(i),
				A = A,
				B = B,
				GioiHanKmh = gioiHan,
				MotChieu = mc ~= 0,
				LaNgo = loai >= 4,
				TenPho = ten,
				Rong = rong,
			})
		end
		-- trục chính ngã tư = hướng đoạn đầu tiên chạm vào nút
		local huong = Vector3.new(b[1] - a[1], 0, b[2] - a[2])
		if trucNut[tostring(d[1])] == nil then
			trucNut[tostring(d[1])] = huong
		end
		if trucNut[tostring(d[2])] == nil then
			trucNut[tostring(d[2])] = huong
		end
	end
	for ma in maNutCoDen(viTriNut) do
		local p = viTriNut[ma]
		if p then
			-- Sửa 11/12 (soát lại): 2 vòng theo bề rộng nút thay cho 22 studs cố định (xem CSGTLuatChung)
			local nua = (rongNut[ma] or Luat.DEN_RONG_MAC_DINH) / 2
			-- sửa 13/12: xe NPC giờ dừng đúng trước vạch sơn từng nhánh (Shared/VachDungKhu1) → vòng vạch dừng lấy vạch GẦN nhất
			-- của nút (không bao giờ phạt oan người dừng trước vạch); nút không có vạch sơn: giữ rongNut/2 + 3
			local vachGan: number? = nil
			for _, s in (VachDung.dung[tonumber(ma)] or {}) :: { [number]: number } do
				vachGan = if vachGan then math.min(vachGan, s) else s
			end
			table.insert(dsNut, {
				Ma = ma,
				ViTri = p,
				BanKinh = nua + Luat.DEN_LONG_THEM,
				BanKinhVach = if vachGan then math.max(nua + Luat.DEN_LUI_VACH, vachGan) else nua + Luat.DEN_LUI_VACH,
				TrucChinh = trucNut[ma] or Vector3.new(1, 0, 0),
			})
		end
	end
	if #dsNut == 0 then
		canhBao1Lan("khong_den", "Không thấy cột đèn nào trong workspace.Khu1.DenTinHieu → tạm tắt bắt vượt đèn đỏ.")
	end
	return dsDoan, dsNut
end

-- ---------------------------------------------------------------------------
-- 2. ĐIỂM CHỨC NĂNG (Shared/DiemKhu1.diem: cột 6, 7 = x, z mặt tiền) — gần đây được leo vỉa hè
-- ---------------------------------------------------------------------------
function M.DocDiemChucNang(): { Vector3 }
	local ra: { Vector3 } = {}
	for _, d in DiemKhu1.diem do
		if typeof(d[6]) == "number" and typeof(d[7]) == "number" then
			table.insert(ra, Vector3.new(d[6], 0, d[7]))
		end
	end
	return ra
end

-- ---------------------------------------------------------------------------
-- 3. NGƯỜI LÁI — cùng điều kiện với CSGTService (không bắt xe lái thử / xe thi sát hạch)
-- ---------------------------------------------------------------------------
function M.ThongTinLai(player: Player): ThongTinLai?
	if not XeService.DangLai(player) or XeService.DangLaiThu(player) then
		return nil
	end
	local _, _, ts = XeService.XeNgoaiDuong(player)
	if not ts then
		return nil
	end
	-- Sửa 11/12 (soát lại): kèm tốc độ tối đa của xe (thông số server tự tra; dự phòng Attribute XeMau do server ghi)
	local maxKmh = ts.maxKmh
	if typeof(maxKmh) ~= "number" then
		local mau = ThongSoXe.Lay(tostring(player:GetAttribute("XeMau") or ""))
		maxKmh = if mau then mau.maxKmh else 80
	end
	return { LaXeDap = ts.khung == "XeDap", MaXe = tostring(ts.ma or ""), MaxKmh = maxKmh :: number }
end

function M.DangDoiMu(player: Player): boolean
	return player:GetAttribute("DoiMu") == true
end

-- ---------------------------------------------------------------------------
-- 4. GIỜ GAME và MƯA — Shared/DongHoTheGioi
-- ---------------------------------------------------------------------------
function M.GioGame(): number
	if M.Moc.GioGame then
		return M.Moc.GioGame()
	end
	return DongHo.Gio() -- đã gồm workspace.GioThu khi thử trong Studio
end

function M.DangMua(): boolean
	if M.Moc.DangMua then
		return M.Moc.DangMua()
	end
	return DongHo.DangMua() -- workspace.ThoiTiet == "Mua" (ServerModules/ThoiTiet ghi); "SapMua" chưa tính là mưa
end

-- ---------------------------------------------------------------------------
-- 5. ĐÈN TÍN HIỆU — đèn thật (y hệt Client/GiaoThong.denDo, đồng hồ chung GetServerTimeNow)
-- Trả về (màu "Xanh"|"Vang"|"Do", số giây ĐÃ ở màu đó). Ngã tư không có mặt đèn nhìn về phía xe tới → "Xanh".
-- ---------------------------------------------------------------------------
type MatDen = { pha: number, nhin: Vector3, cot: Instance }
local matTheoNut: { [string]: { MatDen } }? = nil
local lanThuNapMat = -math.huge -- Sửa 11/12 (soát lại): lúc thử nạp gần nhất khi chưa thấy mặt đèn nào
local function napMatDen(): { [string]: { MatDen } }
	if matTheoNut then
		return matTheoNut
	end
	-- Sửa 11/12 (soát lại): chưa thấy đèn thì không lưu vĩnh viễn bảng rỗng, 10 giây sau thử nạp lại
	local bayGio = os.clock()
	if bayGio - lanThuNapMat < 10 then
		return {}
	end
	lanThuNapMat = bayGio
	local ra: { [string]: { MatDen } } = {}
	for _, cot in cacCotDen() do
		local n = cot:GetAttribute("Nut")
		if typeof(n) == "number" then
			local ma = tostring(n)
			for _, mat in cot:GetChildren() do
				if mat.Name == "MatDen" and mat:IsA("Model") then
					local pha = mat:GetAttribute("Pha")
					-- Sửa 11/12 (soát lại): hướng mặt đèn đọc từ khối "HopDen" (Model MatDen không có PrimaryPart nên
					-- GetPivot() có thể là khung thẳng trục thế giới → mọi mặt cùng một hướng, chọn sai pha đèn)
					local hop = mat:FindFirstChild("HopDen")
					local lv = if hop and hop:IsA("BasePart") then hop.CFrame.LookVector else mat:GetPivot().LookVector
					ra[ma] = ra[ma] or {}
					table.insert(ra[ma], {
						pha = if typeof(pha) == "number" then pha else 1,
						nhin = phang(lv),
						cot = cot,
					})
				end
			end
		end
	end
	if next(ra) ~= nil then
		matTheoNut = ra
	end
	return ra
end

-- CHỈ ĐỂ THỬ TRONG STUDIO (_CSGT2 "EpDoGan"): ép 1 ngã tư coi như đỏ trong vài giây (đèn hiển thị không đổi)
local epDo: { [string]: number } = {}
function M.EpDo(maNut: string, giay: number)
	epDo[maNut] = workspace:GetServerTimeNow() + giay
end

local function phaDenThat(maNut: string, huongVao: Vector3, t: number): (string, number)
	local het = epDo[maNut]
	if het and t < het then
		return "Do", 99
	end
	local ds = napMatDen()[maNut]
	if not ds then
		return "Xanh", 0
	end
	local huong = phang(huongVao)
	if huong.Magnitude < 0.01 then
		return "Xanh", 0
	end
	huong = huong.Unit
	local tot: MatDen? = nil
	local diem = -2
	for _, m in ds do
		local d = m.nhin:Dot(-huong) -- mặt đèn nhìn về phía xe đang tới
		if d > diem then
			tot, diem = m, d
		end
	end
	if tot == nil or diem < 0.5 then
		return "Xanh", 0
	end
	local cot = (tot :: MatDen).cot
	local pha = (tot :: MatDen).pha
	local x1 = (cot:GetAttribute("XanhPha1") :: number?) or 20
	local x2 = (cot:GetAttribute("XanhPha2") :: number?) or 14
	local lech = (cot:GetAttribute("LechNhip") :: number?) or 0
	local mau, conLai = DenTinHieu.TrangThai(pha, x1, x2, lech, t)
	local xanh = if pha == 2 then x2 else x1
	if mau == "Do" then
		-- đỏ bắt đầu ở s = xanh + VANG, kết thúc ở s = chu kỳ → đã đỏ = chu kỳ - còn lại - xanh - vàng
		return "Do", DenTinHieu.ChuKy(x1, x2) - conLai - xanh - DenTinHieu.VANG
	elseif mau == "Vang" then
		return "Vang", DenTinHieu.VANG - conLai
	end
	return "Xanh", xanh - conLai
end

function M.PhaDen(nut: DuongPho.NutDen, huongVao: Vector3, t: number): (string, number)
	if M.Moc.PhaDen then
		return M.Moc.PhaDen(nut.Ma, huongVao, t)
	end
	return phaDenThat(nut.Ma, huongVao, t)
end

-- ---------------------------------------------------------------------------
-- 6. MẶT ĐẤT, VỈA HÈ, TIA NHÌN — theo đúng thư mục workspace.Khu1 mà CSGTService dùng
-- ---------------------------------------------------------------------------
local thamSoDat = RaycastParams.new()
thamSoDat.FilterType = Enum.RaycastFilterType.Include
local function capNhatThamSoDat()
	local khu = workspace:FindFirstChild("Khu1")
	local ds: { Instance } = {}
	if khu then
		for _, ten in { "Duong", "ViaHe", "BoVia", "NenLot" } do
			local f = khu:FindFirstChild(ten)
			if f then
				table.insert(ds, f)
			end
		end
	end
	thamSoDat.FilterDescendantsInstances = ds
end

-- Bề mặt ngay dưới điểm p (tia từ trên xuống). Trả về chỗ chạm + Part chạm.
function M.DoMatDat(p: Vector3, tuCao: number?): (Vector3?, BasePart?)
	capNhatThamSoDat()
	local y0 = tuCao or 80
	local kq = workspace:Raycast(Vector3.new(p.X, y0, p.Z), Vector3.new(0, -(y0 + 40), 0), thamSoDat)
	if kq then
		return kq.Position, kq.Instance :: BasePart
	end
	return nil, nil
end

-- Có phải vỉa hè: Part nằm trong workspace.Khu1.ViaHe (bó vỉa BoVia không tính)
function M.LaViaHe(part: BasePart): boolean
	local khu = workspace:FindFirstChild("Khu1")
	local viaHe = khu and khu:FindFirstChild("ViaHe")
	return viaHe ~= nil and part:IsDescendantOf(viaHe)
end

function M.CoDuLieuViaHe(): boolean
	local khu = workspace:FindFirstChild("Khu1")
	return khu ~= nil and khu:FindFirstChild("ViaHe") ~= nil
end

-- Tia nhìn của CSGT: chỉ chạm bản đồ Khu1 (nhà, tường…), bỏ qua thứ đi xuyên được (giống bản thử ở LaiThuXe)
local thamSoNhin: RaycastParams? = nil
function M.ThamSoNhin(): RaycastParams
	if thamSoNhin == nil then
		local ts = RaycastParams.new()
		ts.RespectCanCollide = true
		ts.IgnoreWater = true
		local khu = workspace:FindFirstChild("Khu1")
		if khu then
			ts.FilterType = Enum.RaycastFilterType.Include
			ts.FilterDescendantsInstances = { khu }
		else
			canhBao1Lan("khu1", "Không thấy workspace.Khu1 → tia nhìn chạm cả vật khác.")
			ts.FilterType = Enum.RaycastFilterType.Exclude
			ts.FilterDescendantsInstances = {}
		end
		thamSoNhin = ts
	end
	return thamSoNhin :: RaycastParams
end

-- ---------------------------------------------------------------------------
-- 7. ĐỘI CSGT (CSGTService, gán qua GanCSGT)
-- ---------------------------------------------------------------------------
function M.DanhSachDoi(): { DoiCSGT }
	if csgt == nil or typeof(csgt.DanhSachDoi) ~= "function" then
		canhBao1Lan("doi", "CSGTService chưa có DanhSachDoi() → dùng bản CSGTService đi kèm Phần 2.")
		return {}
	end
	return csgt.DanhSachDoi()
end

function M.DaMien(player: Player): boolean
	if csgt == nil or typeof(csgt.DaMien) ~= "function" then
		return player:GetAttribute("CSGTDung") == true
	end
	return csgt.DaMien(player) == true
end

function M.TuytTuanTra(doiId: string, player: Player, loi: { Luat.Loi }): boolean
	if csgt == nil or typeof(csgt.TuytTuanTra) ~= "function" then
		return false
	end
	local ok, kq = pcall(csgt.TuytTuanTra, doiId, player, loi)
	if not ok then
		warn("[CSGT Phần 2] TuytTuanTra lỗi: " .. tostring(kq))
		return false
	end
	return kq == true
end

function M.ViTriNguoi(player: Player): Vector3?
	local nv = player.Character
	local goc = nv and nv:FindFirstChild("HumanoidRootPart")
	if goc and goc:IsA("BasePart") then
		return goc.Position
	end
	return nil
end

return M
