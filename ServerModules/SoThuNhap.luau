--!strict
-- SoThuNhap (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 3.9 (#102)
-- "Sổ thu nhập" của shipper: ghi lại mọi khoản vào / ra ví, lịch sử đơn đã giao, thống kê lần chơi này
-- và từ trước tới nay; gửi cho tab 💰 Thu nhập trong app Ship Phố.
--   • Sổ ví: nghe EconomyService.DaThayDoi (mọi lần cộng / trừ tiền) → ghi 50 dòng gần nhất vào hồ sơ (SoVi).
--   • Lịch sử đơn: OrderService gọi GhiDon sau khi giao xong → 20 biên nhận gần nhất (LichSuDon) + thống kê.
--   • Tỉ lệ nhận đơn (#92): OrderService gọi GhiDonNo(player, nhan) khi nhận / bỏ qua / để hết giờ 1 đơn nổ.
--   • "Hôm nay" = lần chơi này (tính từ lúc vào game), chỉ giữ trong bộ nhớ server.
-- Client KHÔNG gửi số liệu gì: chỉ xin xem ("Xem"); server tự gửi lại bảng số liệu.
-- Remote: ReplicatedStorage/Remotes/ThuNhap (server tự tạo) — client → server ("Xem"); server → client ("SoLieu", bang).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ServerModules = ServerStorage:WaitForChild("ServerModules")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local EconomyService = require(ServerModules:WaitForChild("EconomyService") :: ModuleScript) :: any
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi") :: ModuleScript) :: any
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard") :: ModuleScript) :: any

local SoThuNhap = {}

local SO_DONG_VI = 50 -- dòng sổ ví giữ trong hồ sơ
local SO_DON_GIU = 20 -- biên nhận gần nhất giữ trong hồ sơ

-- Tên hiển thị cho các lý do trừ / cộng tiền (lý do lạ thì hiện nguyên văn)
local TEN_LY_DO: { [string]: string } = {
	DoXang = "⛽ Đổ xăng",
	SacPin = "🔌 Sạc pin",
	CuuHoXang = "📞 Xăng cứu hộ",
	DayGiup = "🦶 Thưởng đẩy xe giúp",
	SacGara = "🔌 Sạc ở gara", -- 3.11 (#113)
	HoanSacGara = "🔌 Hoàn tiền sạc gara",
	MuaChoGara = "🏠 Thêm chỗ gara",
	TienTro = "🏠 Tiền trọ", -- 4.6 (#131): tính vào "chi khác" của lần chơi
	VaXam = "🔧 Vá xăm", -- 4.7 (#132)
	VaLuuDong = "🔧 Vá xe lưu động",
	SuaXe = "🛠 Sửa xe",
	DoShipper = "🎒 Đồ shipper", -- 4.8 (#134): mũ, túi giữ nhiệt, dây chằng, bộ đồ đi mưa
	LePhiThiA1 = "📝 Lệ phí thi bằng A1", -- 4.9 (#136): tính vào "chi khác" của lần chơi
	-- Sửa 11/12 (soát lại): mã CSGT trước đây hiện thô "PhatCSGT"; trả hàng về quán dùng mã ngắn cố định
	PhatCSGT = "🚓 Phạt CSGT", -- tính vào "chi khác"
	TraHang = "↩️ Trả hàng về quán", -- thưởng mang hàng bị bom trả quán, tính vào "thu khác"
}
-- Nhóm chi phí xe (trừ vào "thực nhận")
local LA_CHI_XE: { [string]: boolean } = { DoXang = true, SacPin = true, CuuHoXang = true, SacGara = true, HoanSacGara = true,
	VaXam = true, VaLuuDong = true, SuaXe = true, -- 4.7 (#132): vá / sửa xe cũng là chi phí xe
	DoShipper = true } -- 4.8 (#134): đồ shipper tính như chi phí xe
-- Mua sắm (mua xe, thêm chỗ gara) và bán xe cũ (#120): chỉ ghi sổ ví, không tính vào "thực nhận" của lần chơi
-- Sửa 11/12 (soát lại): "Hoàn tiền mua xe" / "Hoàn tiền mua xe cũ" (hoàn lại khi hồ sơ lỗi) cũng là mua sắm,
-- trước đây bị tính vào "thu khác" làm "thực nhận" bị đội lên (khoản mua tương ứng không tính là chi)
local function laMuaSam(lyDo: string): boolean
	return string.sub(lyDo, 1, #"Mua xe") == "Mua xe" or string.sub(lyDo, 1, #"Bán xe") == "Bán xe" or string.sub(lyDo, 1, #"Mua biển") == "Mua biển" or lyDo == "MuaChoGara"
		or string.sub(lyDo, 1, #"Hoàn tiền mua xe") == "Hoàn tiền mua xe"
end

-- Sửa 11/12 (soát lại): EconomyService chỉ nhận lý do ≤ 64 BYTE. Lý do có nối tên món / tên xe thì cắt bớt ở cuối,
-- đúng ranh giới ký tự UTF-8 (không cắt đôi chữ có dấu), giữ nguyên tiền tố ("Giao đơn: ", "Mua xe: "…) để phân loại.
local LY_DO_TOI_DA = 64
function SoThuNhap.CatLyDo(lyDo: string): string
	if #lyDo <= LY_DO_TOI_DA then
		return lyDo
	end
	if utf8.len(lyDo) == nil then
		return string.sub(lyDo, 1, LY_DO_TOI_DA) -- chuỗi không phải UTF-8 hợp lệ (không xảy ra với dữ liệu game): cắt theo byte
	end
	local cat = 0
	for viTri in utf8.codes(lyDo) do
		-- ký tự bắt đầu ở viTri: mọi ký tự trước nó kết thúc ở byte viTri - 1
		if viTri - 1 > LY_DO_TOI_DA then
			break
		end
		cat = viTri - 1
	end
	return string.sub(lyDo, 1, cat)
end

export type Phien = {
	tVao: number, -- os.time() lúc vào game
	soDon: number, -- đơn đã giao
	thuDon: number, -- tiền công từ đơn
	chiXe: number, -- xăng / sạc / cứu hộ
	thuKhac: number, -- tiền vào khác (thưởng đẩy xe…)
	chiKhac: number, -- tiền ra khác
	noNhan: number, -- đơn nổ đã nhận
	noBoQua: number, -- đơn nổ bỏ qua / để hết giờ
	saoTong: number, -- tổng sao khách chấm trong lần chơi này
	biBom: number, -- đơn bị bom (3.10, #103)
	cuuDon: number, -- gọi lại cứu được đơn
}
local phien: { [Player]: Phien } = {}

local function layPhien(player: Player): Phien
	local p = phien[player]
	if not p then
		p = { tVao = os.time(), soDon = 0, thuDon = 0, chiXe = 0, thuKhac = 0, chiKhac = 0, noNhan = 0, noBoQua = 0, saoTong = 0, biBom = 0, cuuDon = 0 }
		phien[player] = p
	end
	return p :: Phien
end

-- Hồ sơ cũ (trước 3.9) chưa có các mục này: tạo khi cần (Reconcile của ProfileStore cũng tự thêm)
local function hoSo(player: Player): any?
	local du = DuLieuNguoiChoi.LayHoSo(player) :: any
	if not du then
		return nil
	end
	if typeof(du.SoVi) ~= "table" then
		du.SoVi = {}
	end
	if typeof(du.LichSuDon) ~= "table" then
		du.LichSuDon = {}
	end
	du.SoTay.ThongKe = du.SoTay.ThongKe or {}
	return du
end

local function congThongKe(du: any, ten: string, so: number)
	local tk = du.SoTay.ThongKe
	tk[ten] = (tk[ten] or 0) + so
end

-- ===================== SỔ VÍ =====================
local function laDonGiao(lyDo: string): boolean
	return string.sub(lyDo, 1, #"Giao đơn") == "Giao đơn"
end

EconomyService.DaThayDoi:Connect(function(player: Player, soDuMoi: number, chenhLech: number, lyDo: string)
	if typeof(lyDo) ~= "string" or chenhLech == 0 or string.sub(lyDo, 1, 7) == "KiemTra" then
		return -- bỏ qua giao dịch tự kiểm tra lúc mở server trong Studio
	end
	local p = layPhien(player)
	if laDonGiao(lyDo) or laMuaSam(lyDo) then
		-- tiền đơn đã ghi ở GhiDon (cùng lúc); mua xe / chỗ gara không tính vào thực nhận — ở đây chỉ ghi sổ ví
	elseif LA_CHI_XE[lyDo] then
		p.chiXe += -chenhLech -- hoàn tiền sạc (dương) thì trừ bớt chi phí xe
	elseif chenhLech > 0 then
		p.thuKhac += chenhLech
	else
		p.chiKhac += -chenhLech
	end
	local du = hoSo(player)
	if not du then
		return
	end
	if LA_CHI_XE[lyDo] then
		congThongKe(du, "TongChiXe", -chenhLech)
	end
	table.insert(du.SoVi, { t = os.time(), so = chenhLech, lyDo = TEN_LY_DO[lyDo] or lyDo, du = soDuMoi })
	while #du.SoVi > SO_DONG_VI do
		table.remove(du.SoVi, 1)
	end
end)

-- ===================== LỊCH SỬ ĐƠN =====================
export type BienNhan = {
	ten: string, -- "🍜 Bún thang"
	tu: string, -- quán lấy hàng
	den: string, -- địa chỉ giao
	tong: number, -- tiền công nhận (đ)
	dong: { string }, -- các dòng biên nhận
	sao: number, -- 1–5 sao khách chấm
	nhanXet: string, -- câu khách nhận xét
	thuHo: number, -- tiền thu hộ (0 nếu đã thanh toán trước)
	tg: number, -- giây đã chạy
	quang: number, -- studs quãng giao
}

-- Gọi SAU khi đã cộng tiền giao đơn
function SoThuNhap.GhiDon(player: Player, b: BienNhan)
	local p = layPhien(player)
	p.soDon += 1
	p.thuDon += b.tong
	p.saoTong += b.sao
	local du = hoSo(player)
	if not du then
		return
	end
	congThongKe(du, "TongThuDon", b.tong)
	congThongKe(du, "TongSao", b.sao)
	congThongKe(du, "SoLanSao", 1)
	table.insert(du.LichSuDon, {
		t = os.time(), ten = b.ten, tu = b.tu, den = b.den, tong = b.tong, dong = b.dong,
		sao = b.sao, nhanXet = b.nhanXet, thuHo = b.thuHo, tg = math.floor(b.tg), quang = math.floor(b.quang),
	})
	while #du.LichSuDon > SO_DON_GIU do
		table.remove(du.LichSuDon, 1)
	end
end

-- Bị bom (3.10, #103): ghi vào lịch sử đơn (không tính số đơn đã giao, không tính sao). Tiền bù đã cộng qua ví.
function SoThuNhap.GhiBom(player: Player, b: { [string]: any })
	local p = layPhien(player)
	p.biBom += 1
	local du = hoSo(player)
	if not du then
		return
	end
	table.insert(du.LichSuDon, {
		t = os.time(), ten = b.ten, tu = b.tu, den = b.den, tong = b.tong, dong = b.dong,
		sao = 0, nhanXet = b.nhanXet, thuHo = 0, tg = 0, quang = 0, bom = true,
	})
	while #du.LichSuDon > SO_DON_GIU do
		table.remove(du.LichSuDon, 1)
	end
end

function SoThuNhap.GhiCuuDon(player: Player)
	layPhien(player).cuuDon += 1
end

-- Đơn nổ: nhận (true) hoặc bỏ qua / để hết giờ (false). Đơn bị rút (xuống xe, nghỉ) không tính.
function SoThuNhap.GhiDonNo(player: Player, nhan: boolean)
	local p = layPhien(player)
	if nhan then
		p.noNhan += 1
	else
		p.noBoQua += 1
	end
	local du = hoSo(player)
	if du then
		congThongKe(du, if nhan then "DonNoNhan" else "DonNoBoQua", 1)
	end
end

-- ===================== GỬI CHO CLIENT =====================
local function daoNguoc(ds: { any }): { any }
	local kq = {}
	for i = #ds, 1, -1 do
		table.insert(kq, ds[i])
	end
	return kq
end

local layChuoi: ((Player) -> number)? = nil
-- OrderService gắn hàm đọc chuỗi nhận đơn hiện tại (tránh 2 module require lẫn nhau)
function SoThuNhap.GanLayChuoi(ham: (Player) -> number)
	layChuoi = ham
end

local function soLieu(player: Player): { [string]: any }
	local p = layPhien(player)
	local du = hoSo(player)
	local tk = if du then du.SoTay.ThongKe else {}
	return {
		bayGio = os.time(),
		phien = {
			giay = os.time() - p.tVao, soDon = p.soDon, thuDon = p.thuDon, chiXe = p.chiXe, thuKhac = p.thuKhac,
			chiKhac = p.chiKhac, noNhan = p.noNhan, noBoQua = p.noBoQua, saoTong = p.saoTong, biBom = p.biBom, cuuDon = p.cuuDon,
		},
		chuoi = if layChuoi then layChuoi(player) else 0,
		soDu = EconomyService.LaySoDu(player),
		vi = if du then daoNguoc(du.SoVi) else {},
		don = if du then daoNguoc(du.LichSuDon) else {},
		tong = {
			soDon = if du then du.SoDonDaGiao else 0,
			km = if du then du.TongKm else 0,
			thuDon = tk.TongThuDon or 0,
			chiXe = tk.TongChiXe or 0,
			tongSao = tk.TongSao or 0,
			soLanSao = tk.SoLanSao or 0,
			noNhan = tk.DonNoNhan or 0,
			noBoQua = tk.DonNoBoQua or 0,
			giayChoi = if du then du.DongHo.TgChoi else 0,
			biBom = tk.BiBom or 0, cuuDon = tk.CuuDon or 0, traHang = tk.TraHang or 0,
		},
	}
end

local remote = Remotes:FindFirstChild("ThuNhap") :: RemoteEvent?
if not remote then
	local moi = Instance.new("RemoteEvent")
	moi.Name = "ThuNhap"
	moi.Parent = Remotes
	remote = moi
end
local remoteThuNhap = remote :: RemoteEvent

-- Gửi bảng số liệu mới cho 1 người (OrderService gọi ngay sau khi giao xong để tab tự cập nhật)
function SoThuNhap.Gui(player: Player)
	if player.Parent == Players then
		remoteThuNhap:FireClient(player, "SoLieu", soLieu(player))
	end
end

RemoteGuard.KetNoi(remoteThuNhap, { ten = "ThuNhap", soLan = 6, trongGiay = 10 }, function(player: Player, lenh: any)
	if lenh == "Xem" then
		SoThuNhap.Gui(player)
	end
end)

Players.PlayerAdded:Connect(function(player: Player)
	layPhien(player) -- bắt đầu đếm "hôm nay" từ lúc vào game
end)
for _, player in Players:GetPlayers() do
	layPhien(player)
end
Players.PlayerRemoving:Connect(function(player: Player)
	phien[player] = nil
end)

return SoThuNhap
