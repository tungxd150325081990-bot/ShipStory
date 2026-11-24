--!strict
-- EconomyService (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG
-- "KÉT TIỀN" của game: đây là nơi DUY NHẤT được cộng / trừ tiền người chơi.
-- Mọi tính năng khác (giao đơn, mua xe, đổ xăng, phạt CSGT...) đều phải gọi vào đây.
-- Mỗi lần cộng / trừ đều ghi sổ (nhật ký) kèm lý do.
--
-- Số dư giữ trong bộ nhớ server. Giai đoạn 2: DuLieuNguoiChoi nạp số dư đã lưu qua KhoiTaoNguoiChoi,
-- và gắn "nơi ghi" (GanNoiGhi) để MỖI lần cộng / trừ, số dư mới được chép NGAY vào hồ sơ ProfileStore
-- (không đợi sự kiện, tránh trường hợp lưu đúng lúc tiền vừa đổi mà hồ sơ còn số cũ).
--
-- Client xem số dư qua Attribute "Tien" trên Player (chỉ server ghi được, client chỉ đọc).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local EconomyService = {}

-- Giới hạn an toàn (chặn lỗi số liệu hoặc lỗi code làm tiền nhảy vô lý)
local SO_DU_TOI_DA = 999_999_999_999 -- trần số dư mỗi người
local MOT_LAN_TOI_DA = 2_000_000_000 -- 1 lần cộng / trừ tối đa (xe đắt nhất vẫn dưới mức này)
local SO_DONG_NHAT_KY = 50 -- giữ 50 giao dịch gần nhất mỗi người
local TEN_ATTRIBUTE = "Tien"

export type GiaoDich = {
	thoiGian: number, -- os.time() lúc giao dịch
	loai: string, -- "Cong" hoặc "Tru"
	soTien: number,
	lyDo: string, -- vd "GiaoDon", "MuaXe", "DoXang"
	soDuSau: number,
}

local soDu: { [Player]: number } = {}
local nhatKy: { [Player]: { GiaoDich } } = {}
local noiGhi: { [Player]: (number) -> () } = {} -- hàm chép số dư vào hồ sơ đã lưu (do DuLieuNguoiChoi gắn)

-- Sự kiện cho các module server khác (bảng xếp hạng, thống kê...): (player, soDuMoi, chenhLech, lyDo)
local suKienThayDoi = Instance.new("BindableEvent")
EconomyService.DaThayDoi = suKienThayDoi.Event

-- Số tiền 1 lần giao dịch hợp lệ: số nguyên dương, không NaN, không vượt giới hạn
local function laSoTienHopLe(soTien: any): boolean
	if typeof(soTien) ~= "number" then
		return false
	end
	if soTien ~= soTien then -- NaN
		return false
	end
	if soTien ~= math.floor(soTien) then
		return false
	end
	return soTien > 0 and soTien <= MOT_LAN_TOI_DA
end

local function laLyDoHopLe(lyDo: any): boolean
	return typeof(lyDo) == "string" and #lyDo > 0 and #lyDo <= 64
end

local function ghiNhatKy(player: Player, loai: string, soTien: number, lyDo: string, soDuSau: number)
	local ds = nhatKy[player]
	if not ds then
		return
	end
	table.insert(ds, {
		thoiGian = os.time(),
		loai = loai,
		soTien = soTien,
		lyDo = lyDo,
		soDuSau = soDuSau,
	})
	-- Chỉ giữ N dòng gần nhất để không tốn bộ nhớ
	if #ds > SO_DONG_NHAT_KY then
		table.remove(ds, 1)
	end
	-- Trong Studio in ra để dễ kiểm tra; server thật không in để tránh rác log
	if RunService:IsStudio() then
		print(string.format("[Tiền] %s %s %d (%s) → số dư %d", player.Name, loai, soTien, lyDo, soDuSau))
	end
end

local function capNhat(player: Player, soDuMoi: number, chenhLech: number, lyDo: string)
	soDu[player] = soDuMoi
	local ghi = noiGhi[player]
	if ghi then
		ghi(soDuMoi) -- chép ngay vào hồ sơ (chạy đồng bộ, cùng lúc với lần đổi tiền)
	end
	player:SetAttribute(TEN_ATTRIBUTE, soDuMoi)
	suKienThayDoi:Fire(player, soDuMoi, chenhLech, lyDo)
end

-- ========== VÀO / RA GAME ==========

-- Gọi khi người chơi vào game. Giai đoạn 2 sẽ truyền số dư đọc từ ProfileStore.
function EconomyService.KhoiTaoNguoiChoi(player: Player, soDuBanDau: number)
	local batDau = 0
	if typeof(soDuBanDau) == "number" and soDuBanDau == soDuBanDau then
		batDau = math.clamp(math.floor(soDuBanDau), 0, SO_DU_TOI_DA)
	end
	soDu[player] = batDau
	nhatKy[player] = {}
	player:SetAttribute(TEN_ATTRIBUTE, batDau)
end

-- Gắn hàm chép số dư vào hồ sơ đã lưu (DuLieuNguoiChoi gọi sau KhoiTaoNguoiChoi)
function EconomyService.GanNoiGhi(player: Player, ham: (number) -> ())
	noiGhi[player] = ham
end

-- Gọi khi người chơi rời game. Trả về số dư cuối cùng.
function EconomyService.XoaNguoiChoi(player: Player): number?
	local cuoi = soDu[player]
	soDu[player] = nil
	nhatKy[player] = nil
	noiGhi[player] = nil
	return cuoi
end

-- ========== ĐỌC ==========

function EconomyService.LaySoDu(player: Player): number
	return soDu[player] or 0
end

function EconomyService.DuTien(player: Player, soTien: number): boolean
	local hienCo = soDu[player]
	if hienCo == nil or not laSoTienHopLe(soTien) then
		return false
	end
	return hienCo >= soTien
end

-- Bản sao nhật ký (để tab Thu nhập hoặc kiểm tra gian lận)
function EconomyService.LayNhatKy(player: Player): { GiaoDich }
	local ds = nhatKy[player]
	return if ds then table.clone(ds) else {}
end

-- ========== GHI (CHỈ 2 HÀM NÀY ĐƯỢC ĐỔI TIỀN) ==========

-- Cộng tiền. Trả về true nếu thành công.
function EconomyService.CongTien(player: Player, soTien: number, lyDo: string): boolean
	local hienCo = soDu[player]
	if hienCo == nil then
		warn("[EconomyService] CongTien: chưa khởi tạo ví cho " .. player.Name)
		return false
	end
	if not laSoTienHopLe(soTien) or not laLyDoHopLe(lyDo) then
		warn(string.format("[EconomyService] CongTien bị từ chối: soTien=%s lyDo=%s", tostring(soTien), tostring(lyDo)))
		return false
	end
	local moi = math.min(hienCo + soTien, SO_DU_TOI_DA)
	local thucCong = moi - hienCo
	capNhat(player, moi, thucCong, lyDo)
	ghiNhatKy(player, "Cong", thucCong, lyDo, moi)
	return true
end

-- Trừ tiền. Không đủ tiền thì KHÔNG trừ và trả về false (không bao giờ âm tiền).
function EconomyService.TruTien(player: Player, soTien: number, lyDo: string): boolean
	local hienCo = soDu[player]
	if hienCo == nil then
		warn("[EconomyService] TruTien: chưa khởi tạo ví cho " .. player.Name)
		return false
	end
	if not laSoTienHopLe(soTien) or not laLyDoHopLe(lyDo) then
		warn(string.format("[EconomyService] TruTien bị từ chối: soTien=%s lyDo=%s", tostring(soTien), tostring(lyDo)))
		return false
	end
	if hienCo < soTien then
		return false
	end
	local moi = hienCo - soTien
	capNhat(player, moi, -soTien, lyDo)
	ghiNhatKy(player, "Tru", soTien, lyDo, moi)
	return true
end

-- Dọn dẹp phòng khi script khởi động muộn hoặc quên gọi XoaNguoiChoi
Players.PlayerRemoving:Connect(function(player: Player)
	-- Đợi 1 nhịp để module lưu dữ liệu (Giai đoạn 2) kịp đọc số dư trước
	task.defer(function()
		soDu[player] = nil
		nhatKy[player] = nil
		noiGhi[player] = nil
	end)
end)

return EconomyService
