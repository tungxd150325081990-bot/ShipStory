--!strict
-- NhiemVuService (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 5.3
-- Nhiệm vụ ngày / tuần + cột mốc → điểm Chăm Chỉ → 🎁 Hộp Quà Chăm Chỉ (xe nhiệm vụ, tem xe, còi vui) + huy hiệu + Sổ tay shipper.
-- Mọi bảng số (nhiệm vụ, điểm, quà, huy hiệu) ở Shared/NhiemVuChung. Module này chỉ ĐẾM, CỘNG ĐIỂM, MỞ HỘP; client chỉ hiển thị.
--
-- Nguồn sự kiện (không phải sửa thêm module nào ngoài OrderService):
--   • OrderService.KhiGiaoXong (móc mới 5.3): mỗi đơn giao xong đã cộng tiền → GiaoDon, GiaoNong, GiaoCOD, GiaoNguyenVen,
--     Giao5Sao, GiaoTang, GiaoNhanh, GiaoDacSan, KhongPhat; ghi SoTay.MonDaGiao (mở trang Sổ tay).
--   • EconomyService.DaThayDoi: lý do "Quán trà đá: …" (mua cốc ở quán) → TraDa; lý do "PhatCSGT" → đếm lại KhongPhat từ 0.
--   • Hồ sơ (soát mỗi 2 giây): TongKm tăng → Km; SoTay.ThongKe.CuuDon tăng → CuuDon; cấp xe tự mua cao nhất (DaMuaCap).
--   • Bọc OrderService.KhiBomAn (NangLuong gắn ở 4.5): đếm SoTay.ThongKe.AnBom cho huy hiệu "Ăn bom no bụng".
--   • Bọc XeService.KhiDungXe (DoShipperService gắn ở 4.8): dán tem + đổi tiếng còi đang dùng lên xe vừa dựng.
-- Điểm Chăm Chỉ cộng NGAY khi xong nhiệm vụ (không phải bấm nhận). Điểm KHÔNG đổi ra tiền, KHÔNG mua bằng tiền / Robux.
--
-- Remote ReplicatedStorage/Remotes/SoTay (server tự tạo):
--   client → server: ("Xem") mở bảng (server gửi trạng thái, rồi gửi lại mỗi khi đổi) · ("Dong") đóng bảng
--                    ("MoHop") mở 1 hộp (100 điểm) · ("DungDo", "Tem" | "Coi", ma | "") dùng / tháo tem, còi
--   server → client: ("TrangThai", goi) · ("Bao", { icon, chu }) thông báo ngắn · ("MoHop", qua) kết quả mở hộp · ("Loi", chu)
-- Attribute trên Player (chỉ server ghi): DiemChamChi (điểm đang có), HopConLai (số món còn trong hộp).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ServerModules = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")

local M = require(Shared:WaitForChild("NhiemVuChung") :: ModuleScript) :: any
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard") :: ModuleScript) :: any
local EconomyService = require(ServerModules:WaitForChild("EconomyService") :: ModuleScript) :: any
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi") :: ModuleScript) :: any
local OrderService = require(ServerModules:WaitForChild("OrderService") :: ModuleScript) :: any
local XeService = require(ServerModules:WaitForChild("XeService") :: ModuleScript) :: any

local NhiemVuService = {}

-- ===================== CẤU HÌNH =====================
local CHU_KY_SOAT = 2 -- giây: soát km, cứu đơn, đổi ngày / tuần, cột mốc, huy hiệu
local LY_DO_TRA_DA = "Quán trà đá: " -- NangLuong.uong trừ tiền với lý do "Quán trà đá: <tên>" (trà đá / trà đá + hướng dương)
local LY_DO_PHAT = "PhatCSGT" -- CSGTService trừ tiền phạt với lý do này

-- ===================== REMOTE =====================
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local remote = Remotes:FindFirstChild("SoTay") :: RemoteEvent?
if not remote then
	local r = Instance.new("RemoteEvent")
	r.Name = "SoTay"
	r.Parent = Remotes
	remote = r
end
local R = remote :: RemoteEvent

local function gui(player: Player, ...: any)
	if player.Parent == Players then
		R:FireClient(player, ...)
	end
end
local function bao(player: Player, icon: string, chu: string)
	gui(player, "Bao", { icon = icon, chu = chu })
end

-- ===================== TRẠNG THÁI TRONG PHIÊN (không lưu) =====================
type TT = {
	km: number, -- TongKm lần soát trước
	cuuDon: number, -- SoTay.ThongKe.CuuDon lần soát trước
	dangXem: boolean, -- đang mở bảng Sổ tay
	doi: boolean, -- có thay đổi chưa gửi
}
local ds: { [Player]: TT } = {}

local function hoSo(player: Player): any
	local du = DuLieuNguoiChoi.LayHoSo(player) :: any
	if du and typeof(du.ChamChi) == "table" and typeof(du.SoTay) == "table" then
		return du
	end
	return nil
end

local function danhDau(player: Player)
	local s = ds[player]
	if s then
		s.doi = true
	end
end

local function datAttribute(player: Player, du: any)
	player:SetAttribute("DiemChamChi", du.SoTay.DiemChamChi)
	local conLai = M.ConLai(du.ChamChi.Qua)
	player:SetAttribute("HopConLai", #conLai)
end

local function congDiem(player: Player, du: any, diem: number)
	du.SoTay.DiemChamChi = math.max(0, math.floor((du.SoTay.DiemChamChi or 0) + diem))
	du.ChamChi.TongDiem = (du.ChamChi.TongDiem or 0) + diem
	datAttribute(player, du)
	danhDau(player)
end

-- bỏ tiến độ của kỳ cũ khi sang ngày / tuần mới (giờ Việt Nam). Trả về true nếu có làm mới.
local function lamMoiKy(du: any): boolean
	local cc = du.ChamChi
	local doi = false
	local function xoa(tienTo: string)
		local bo = {}
		for k in cc.TienDo do
			if string.sub(k, 1, 2) == tienTo then
				table.insert(bo, k)
			end
		end
		for k in cc.Xong do
			if string.sub(k, 1, 2) == tienTo then
				table.insert(bo, k)
			end
		end
		for _, k in bo do
			cc.TienDo[k] = nil
			cc.Xong[k] = nil
		end
	end
	local ngay, tuan = M.KyNgay(), M.KyTuan()
	if cc.KyNgay ~= ngay then
		xoa("N:")
		cc.KyNgay = ngay
		doi = true
	end
	if cc.KyTuan ~= tuan then
		xoa("T:")
		cc.KyTuan = tuan
		doi = true
	end
	return doi
end

-- cộng tiến độ cho mọi nhiệm vụ ngày / tuần đang có đúng sự kiện sk
local function cong(player: Player, du: any, sk: string, so: number)
	if so <= 0 or not M.SU_KIEN[sk] then
		return
	end
	local cc = du.ChamChi
	lamMoiKy(du)
	local nhom = {
		{ tienTo = "N:", ds = M.NhiemVuNgay(cc.KyNgay), diem = M.DIEM_NGAY, ten = "Nhiệm vụ ngày" },
		{ tienTo = "T:", ds = M.NhiemVuTuan(cc.KyTuan), diem = M.DIEM_TUAN, ten = "Nhiệm vụ tuần" },
	}
	for _, n in nhom do
		for _, nv in n.ds do
			if nv.sk == sk then
				local k = n.tienTo .. nv.ma
				if not cc.Xong[k] then
					local moi = math.min(nv.can, (cc.TienDo[k] or 0) + so)
					cc.TienDo[k] = math.floor(moi * 100 + 0.5) / 100 -- km lẻ: giữ 2 chữ số
					danhDau(player)
					if moi >= nv.can then
						cc.Xong[k] = true
						congDiem(player, du, n.diem)
						bao(player, nv.icon, string.format("%s xong: %s · +%d điểm Chăm Chỉ", n.ten, nv.ten, n.diem))
					end
				end
			end
		end
	end
end

-- bị CSGT phạt: nhiệm vụ "giao N đơn liền không bị phạt" đếm lại từ 0 (nếu chưa xong)
local function datLai(player: Player, du: any, sk: string)
	local cc = du.ChamChi
	lamMoiKy(du)
	for _, nv in M.NhiemVuTuan(cc.KyTuan) do
		local k = "T:" .. nv.ma
		if nv.sk == sk and not cc.Xong[k] and (cc.TienDo[k] or 0) > 0 then
			cc.TienDo[k] = 0
			danhDau(player)
			bao(player, nv.icon, "Bị phạt rồi · \"" .. nv.ten .. "\" đếm lại từ đầu")
		end
	end
end

-- ===================== SỐ LIỆU, CỘT MỐC, HUY HIỆU =====================
local function soLieu(du: any): any
	local tk = du.SoTay.ThongKe or {}
	local trang, dacSan = M.DemTrang(du.SoTay.MonDaGiao or {})
	return {
		soDon = du.SoDonDaGiao or 0, cap = du.CapShipper or 1, bangA1 = du.BangLai and du.BangLai.A1 == true,
		daMuaCap = M.CapDaMua(du), soTrang = trang, soDacSan = dacSan, tongKm = du.TongKm or 0,
		tgChoi = du.DongHo and du.DongHo.TgChoi or 0, biBom = tk.BiBom or 0, cuuDon = tk.CuuDon or 0, anBom = tk.AnBom or 0,
	}
end

-- imLang = true: lần xét đầu tiên của hồ sơ (người cũ đã đạt sẵn nhiều mốc) → gộp thành 1 thông báo
local function xetCotMocVaHuyHieu(player: Player, du: any, imLang: boolean)
	local cc = du.ChamChi
	local s = soLieu(du)
	local soMoc, diemGop = 0, 0
	for _, m in M.COT_MOC do
		if not cc.CotMoc[m.ma] and m.lay(s) >= m.can then
			cc.CotMoc[m.ma] = os.time()
			congDiem(player, du, M.DIEM_COT_MOC)
			if imLang then
				soMoc += 1
				diemGop += M.DIEM_COT_MOC
			else
				bao(player, m.icon, string.format("Cột mốc: %s · +%d điểm Chăm Chỉ", m.ten, M.DIEM_COT_MOC))
			end
		end
	end
	local soHuy = 0
	for _, h in M.HUY_HIEU do
		if h.nguon == "" and h.lay and h.can > 0 and not du.SoTay.HuyHieu[h.ma] and h.lay(s) >= h.can then
			du.SoTay.HuyHieu[h.ma] = os.time()
			danhDau(player)
			if imLang then
				soHuy += 1
			else
				bao(player, h.icon, "Huy hiệu mới: " .. h.ten)
			end
		end
	end
	if imLang and (soMoc > 0 or soHuy > 0) then
		local phan = {}
		if soMoc > 0 then
			table.insert(phan, string.format("%d cột mốc đã đạt (+%d điểm Chăm Chỉ)", soMoc, diemGop))
		end
		if soHuy > 0 then
			table.insert(phan, string.format("%d huy hiệu", soHuy))
		end
		bao(player, "📒", "Sổ tay đã ghi lại " .. table.concat(phan, " và "))
	end
end

-- ===================== TEM XE + CÒI VUI =====================
local TEN_TEM = "TemChamChi"
local function apTem(mo: Model, ma: string)
	-- gỡ tem cũ (ở bất kỳ khối nào)
	for _, c in mo:GetDescendants() do
		if c.Name == TEN_TEM and c:IsA("SurfaceGui") then
			c:Destroy()
		end
	end
	-- Sửa 14/12 (Claude, khi cài): khung xe đạp có "Than" chỉ là ống 0,22 stud → tem gần như không thấy;
	--   khối "Than" mỏng (mặt bên cao < 0,6 stud) thì dán lên 2 bên thùng hàng "ThungHang" thay thế
	local than = mo:FindFirstChild("Than", true)
	if than and than:IsA("BasePart") and math.min(than.Size.Y, than.Size.Z) < 0.6 then
		local thung = mo:FindFirstChild("ThungHang", true)
		than = if thung and thung:IsA("BasePart") then thung else than
	end
	-- 5.4: xe mô hình đẹp có "Than" là lưới cong (tem dán lên hộp bao sẽ lơ lửng) → dán lên khối ẩn "ChoTem" ốp sát hông xe
	local choTem = mo:FindFirstChild("ChoTem", true)
	if choTem and choTem:IsA("BasePart") then
		than = choTem
	end
	if not (than and than:IsA("BasePart")) then
		return -- mô hình riêng (ServerStorage/MauXe) không có khối "Than": chưa dán được, chờ tem hình ở 5.4
	end
	local q = if ma ~= "" then M.LayQua(ma) else nil
	if not q or q.loai ~= "Tem" then
		return
	end
	for _, mat in { Enum.NormalId.Left, Enum.NormalId.Right } do
		local sg = Instance.new("SurfaceGui")
		sg.Name = TEN_TEM
		sg.Face = mat
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 40
		sg.LightInfluence = 1
		sg.CanvasSize = Vector2.new(0, 0)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Text = q.icon
		t.TextScaled = true
		t.Font = Enum.Font.GothamBold
		t.Parent = sg
		sg.Parent = than
	end
end

local function apCoi(mo: Model, ma: string)
	local coi = mo:FindFirstChild("Coi", true)
	if not (coi and coi:IsA("Sound")) then
		return
	end
	local goc = coi:GetAttribute("TocGoc")
	if typeof(goc) ~= "number" then
		goc = coi.PlaybackSpeed
		coi:SetAttribute("TocGoc", goc)
	end
	local q = if ma ~= "" then M.LayQua(ma) else nil
	coi.PlaybackSpeed = if q and q.loai == "Coi" and q.toc then q.toc else goc :: number
end

-- xe người chơi đang lái (mô hình nằm trong nhân vật, có Sound "Coi")
local function xeDangLai(player: Player): Model?
	local nv = player.Character
	if not nv then
		return nil
	end
	for _, c in nv:GetChildren() do
		if c:IsA("Model") and c:FindFirstChild("Coi", true) then
			return c
		end
	end
	return nil
end

-- ===================== GÓI TRẠNG THÁI CHO CLIENT =====================
local function goiTrangThai(du: any): { [string]: any }
	local cc = du.ChamChi
	lamMoiKy(du)
	local function dsNhiemVu(tienTo: string, dsNv: { any }, diem: number): { any }
		local kq = {}
		for _, nv in dsNv do
			local k = tienTo .. nv.ma
			table.insert(kq, { ma = nv.ma, ten = nv.ten, icon = nv.icon, can = nv.can, co = cc.TienDo[k] or 0,
				xong = cc.Xong[k] == true, diem = diem })
		end
		return kq
	end
	local s = soLieu(du)
	local cotMoc = {}
	for _, m in M.COT_MOC do
		table.insert(cotMoc, { ma = m.ma, ten = m.ten, icon = m.icon, can = m.can, co = math.min(m.can, m.lay(s)),
			xong = cc.CotMoc[m.ma] ~= nil, diem = M.DIEM_COT_MOC })
	end
	local conLai, tiLe = M.ConLai(cc.Qua)
	local hop = {}
	for _, q in M.HOP do
		local muc: { [string]: any } = { ma = q.ma, ten = q.ten, icon = q.icon, loai = q.loai, co = cc.Qua[q.ma] ~= nil,
			tiLe = if cc.Qua[q.ma] == nil then tiLe else 0 }
		if q.loai == "Xe" and muc.co then
			local ts = ThongSoXe.Lay(q.ma)
			local _, lyDo = M.DuCapXe(ts, du)
			muc.khoa = lyDo -- nil = lái được (đổi xe ở nhà xe nhà trọ)
		end
		table.insert(hop, muc)
	end
	local huyHieu = {}
	for _, h in M.HUY_HIEU do
		table.insert(huyHieu, { ma = h.ma, ten = h.ten, icon = h.icon, moTa = h.moTa, luc = du.SoTay.HuyHieu[h.ma] or 0,
			can = h.can, co = if h.lay then math.min(h.can, h.lay(s)) else 0 })
	end
	local mon = {}
	for k, v in du.SoTay.MonDaGiao or {} do
		mon[k] = v
	end
	return {
		diem = du.SoTay.DiemChamChi or 0, tongDiem = cc.TongDiem or 0,
		ngay = dsNhiemVu("N:", M.NhiemVuNgay(cc.KyNgay), M.DIEM_NGAY), conNgay = M.GiayConLaiNgay(),
		tuan = dsNhiemVu("T:", M.NhiemVuTuan(cc.KyTuan), M.DIEM_TUAN), conTuan = M.GiayConLaiTuan(),
		cotMoc = cotMoc,
		hop = hop, giaHop = M.GIA_HOP, conLai = #conLai, soHop = cc.SoHop or 0, temDung = cc.TemDung, coiDung = cc.CoiDung,
		huyHieu = huyHieu,
		mon = mon, soTrang = s.soTrang, tongTrang = M.TONG_TRANG,
	}
end

local function guiTrangThai(player: Player)
	local du = hoSo(player)
	local s = ds[player]
	if du and s then
		s.doi = false
		gui(player, "TrangThai", goiTrangThai(du))
	end
end

-- ===================== MỞ HỘP / DÙNG ĐỒ =====================
local function moHop(player: Player)
	RemoteGuard.ChayCoKhoa(player, "HopChamChi", function()
		local du = hoSo(player)
		if not du then
			return
		end
		local cc = du.ChamChi
		local conLai = M.ConLai(cc.Qua)
		if #conLai == 0 then
			gui(player, "Loi", "Đã có đủ cả " .. #M.HOP .. " món trong Hộp Quà Chăm Chỉ")
			return
		end
		if (du.SoTay.DiemChamChi or 0) < M.GIA_HOP then
			gui(player, "Loi", string.format("Cần %d điểm Chăm Chỉ để mở hộp (đang có %d)", M.GIA_HOP, du.SoTay.DiemChamChi or 0))
			return
		end
		local q = conLai[math.random(1, #conLai)] -- chia đều cho các món chưa có (tỉ lệ công khai trong bảng)
		du.SoTay.DiemChamChi -= M.GIA_HOP
		cc.Qua[q.ma] = os.time()
		cc.SoHop = (cc.SoHop or 0) + 1
		local ketQua: { [string]: any } = { ma = q.ma, ten = q.ten, icon = q.icon, loai = q.loai }
		if q.loai == "Xe" then
			local ts = ThongSoXe.Lay(q.ma)
			-- xe nhiệm vụ vào gara (không chiếm chỗ), không tự đổi sang xe này; giá mua = giá tham chiếu (hao mòn, giá sửa)
			DuLieuNguoiChoi.ThemXe(player, q.ma, if ts then ts.gia else 0, "NhiemVu")
			local _, lyDo = M.DuCapXe(ts, du)
			ketQua.khoa = lyDo
		elseif q.loai == "Tem" and cc.TemDung == "" then
			cc.TemDung = q.ma -- chưa dán tem nào: dán luôn
			ketQua.dungLuon = true
			local mo = xeDangLai(player)
			if mo then
				apTem(mo, q.ma)
			end
		elseif q.loai == "Coi" and cc.CoiDung == "" then
			cc.CoiDung = q.ma
			ketQua.dungLuon = true
			local mo = xeDangLai(player)
			if mo then
				apCoi(mo, q.ma)
			end
		end
		datAttribute(player, du)
		DuLieuNguoiChoi.LuuNgay(player) -- quà vừa nhận: lưu ngay
		if RunService:IsStudio() then
			print(string.format("[NhiemVu] %s mở hộp thứ %d → %s (%s)", player.Name, cc.SoHop, q.ten, q.loai))
		end
		gui(player, "MoHop", ketQua)
		danhDau(player)
		guiTrangThai(player)
	end)
end

local function dungDo(player: Player, loai: any, ma: any)
	if loai ~= "Tem" and loai ~= "Coi" then
		return
	end
	if ma ~= "" and not RemoteGuard.LaMa(ma) then
		return
	end
	local du = hoSo(player)
	if not du then
		return
	end
	local cc = du.ChamChi
	if ma ~= "" then
		local q = M.LayQua(ma)
		if not q or q.loai ~= loai or cc.Qua[ma] == nil then
			return
		end
	end
	if loai == "Tem" then
		cc.TemDung = ma
	else
		cc.CoiDung = ma
	end
	local mo = xeDangLai(player)
	if mo then
		if loai == "Tem" then
			apTem(mo, ma)
		else
			apCoi(mo, ma)
		end
	end
	danhDau(player)
	guiTrangThai(player)
end

-- ===================== VÀO / RA GAME =====================
local function khiVao(player: Player)
	if not DuLieuNguoiChoi.ChoSanSang(player, 120) then
		return
	end
	local du = hoSo(player)
	if not du or ds[player] then
		return
	end
	local tk = du.SoTay.ThongKe or {}
	ds[player] = { km = du.TongKm or 0, cuuDon = tk.CuuDon or 0, dangXem = false, doi = false }
	lamMoiKy(du)
	du.ChamChi.DaMuaCap = M.CapDaMua(du)
	datAttribute(player, du)
	-- lần đầu có 5.3: người cũ đã đạt sẵn cột mốc / huy hiệu thì ghi 1 lần, báo gộp 1 dòng
	local lanDau = du.ChamChi.DaXetCu ~= true
	du.ChamChi.DaXetCu = true
	task.delay(if lanDau then 8 else 1, function()
		if ds[player] and hoSo(player) == du then
			xetCotMocVaHuyHieu(player, du, lanDau)
		end
	end)
end

-- ===================== KHỞI ĐỘNG =====================
function NhiemVuService.BatDau()
	-- 1) đơn giao xong (móc mới ở OrderService)
	OrderService.KhiGiaoXong = function(player: Player, t: { [string]: any })
		local du = hoSo(player)
		if not du then
			return
		end
		-- Sổ tay: số lần đã giao từng món (khóa = số món dạng chuỗi, bảng dạng tên → ProfileStore lưu được)
		local k = tostring(t.so)
		local daGiao = du.SoTay.MonDaGiao
		local lanDau = (daGiao[k] or 0) == 0
		daGiao[k] = (daGiao[k] or 0) + 1
		if lanDau and M.DemTrang then
			local trang = M.DemTrang(daGiao)
			bao(player, "📒", string.format("Sổ tay mở trang mới (%d/%d)", trang, M.TONG_TRANG))
		end
		cong(player, du, "GiaoDon", 1)
		cong(player, du, "KhongPhat", 1)
		if t.conNong then cong(player, du, "GiaoNong", 1) end
		if t.cod then cong(player, du, "GiaoCOD", 1) end
		if t.nguyenVen then cong(player, du, "GiaoNguyenVen", 1) end
		if (t.sao or 0) >= 5 then cong(player, du, "Giao5Sao", 1) end
		if (t.tang or 1) >= 2 then cong(player, du, "GiaoTang", 1) end
		if t.nhanh then cong(player, du, "GiaoNhanh", 1) end
		if t.dacSan then cong(player, du, "GiaoDacSan", 1) end
		danhDau(player)
	end

	-- 2) tiền đổi: mua cốc ở quán trà đá, bị CSGT phạt
	EconomyService.DaThayDoi:Connect(function(player: Player, _soDu: number, chenhLech: number, lyDo: string)
		if typeof(lyDo) ~= "string" or chenhLech >= 0 then
			return
		end
		local du = hoSo(player)
		if not du or not ds[player] then
			return
		end
		if string.sub(lyDo, 1, #LY_DO_TRA_DA) == LY_DO_TRA_DA then
			cong(player, du, "TraDa", 1)
		elseif lyDo == LY_DO_PHAT then
			datLai(player, du, "KhongPhat")
		end
	end)

	-- 3) bọc móc "ăn luôn đồ bị bom" của NangLuong (giữ nguyên việc hồi năng lượng)
	local anBomCu = OrderService.KhiBomAn
	OrderService.KhiBomAn = function(player: Player)
		if anBomCu then
			anBomCu(player)
		end
		local du = hoSo(player)
		if du then
			du.SoTay.ThongKe.AnBom = (du.SoTay.ThongKe.AnBom or 0) + 1
			danhDau(player)
		end
	end

	-- 4) bọc móc dựng xe của DoShipperService: dán tem + đổi còi đang dùng (xe lái thử không qua móc này)
	local dungXeCu = XeService.KhiDungXe
	XeService.KhiDungXe = function(player: Player, mo: Model)
		if dungXeCu then
			dungXeCu(player, mo)
		end
		local du = hoSo(player)
		if not du then
			return
		end
		apTem(mo, du.ChamChi.TemDung or "")
		local coi = du.ChamChi.CoiDung or ""
		task.defer(function() -- Sound "Coi" được XeService tạo SAU móc này
			if mo.Parent then
				apCoi(mo, coi)
			end
		end)
	end

	-- 5) remote
	RemoteGuard.KetNoi(R, { ten = "SoTay", soLan = 8, trongGiay = 4 }, function(player: Player, lenh: any, a: any, b: any)
		local s = ds[player]
		if not s then
			return
		end
		if lenh == "Xem" then
			s.dangXem = true
			guiTrangThai(player)
		elseif lenh == "Dong" then
			s.dangXem = false
		elseif lenh == "MoHop" then
			moHop(player)
		elseif lenh == "DungDo" then
			dungDo(player, a, b)
		end
	end)

	-- 6) vào / ra
	Players.PlayerAdded:Connect(khiVao)
	for _, p in Players:GetPlayers() do
		task.spawn(khiVao, p)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		ds[player] = nil
	end)

	-- 7) soát định kỳ: km, cứu đơn, đổi ngày / tuần, cấp xe tự mua, cột mốc, huy hiệu, gửi bảng đang mở
	task.spawn(function()
		while true do
			task.wait(CHU_KY_SOAT)
			for player, s in ds do
				local du = hoSo(player)
				if not du then
					continue
				end
				local ok, loi = pcall(function()
					if lamMoiKy(du) then
						danhDau(player)
					end
					local km = du.TongKm or 0
					if km > s.km then
						cong(player, du, "Km", km - s.km)
					end
					s.km = km
					local cuu = (du.SoTay.ThongKe or {}).CuuDon or 0
					if cuu > s.cuuDon then
						cong(player, du, "CuuDon", cuu - s.cuuDon)
					end
					s.cuuDon = cuu
					local cap = M.CapDaMua(du)
					if cap ~= du.ChamChi.DaMuaCap then
						du.ChamChi.DaMuaCap = cap
						danhDau(player)
					end
					if du.ChamChi.DaXetCu then
						xetCotMocVaHuyHieu(player, du, false)
					end
					if s.doi and s.dangXem then
						guiTrangThai(player)
					end
				end)
				if not ok then
					warn("[NhiemVuService] lỗi khi soát " .. player.Name .. ": " .. tostring(loi))
				end
			end
		end
	end)
end

-- cho bài tự kiểm tra trong Studio (KhoiDong)
NhiemVuService._goiTrangThai = goiTrangThai
NhiemVuService._cong = cong

return NhiemVuService
