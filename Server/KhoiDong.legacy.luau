--!strict
-- KhoiDong (Script, ServerScriptService/Server)
-- Script khởi động server: nạp các module nền, mở / đóng ví tiền khi người chơi vào / ra.
-- Trong Studio tự chạy bài kiểm tra nhanh và in kết quả ra cửa sổ Output.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")

local ServerModules = ServerStorage:WaitForChild("ServerModules")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local EconomyService = require(ServerModules:WaitForChild("EconomyService"))
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard"))
local DonVi = require(Shared:WaitForChild("DonVi"))

-- Số tiền khi vào game. Giai đoạn 2 sẽ thay bằng số dư đã lưu trong ProfileStore.
local TIEN_BAN_DAU = 0

-- ========== VÀO / RA GAME ==========

local function khiVaoGame(player: Player)
	EconomyService.KhoiTaoNguoiChoi(player, TIEN_BAN_DAU)
end

Players.PlayerAdded:Connect(khiVaoGame)
-- Người vào trước khi script kịp chạy (hay gặp khi bấm Play trong Studio)
for _, player in Players:GetPlayers() do
	task.spawn(khiVaoGame, player)
end

Players.PlayerRemoving:Connect(function(player: Player)
	-- Giai đoạn 2: lấy số dư cuối để lưu vào ProfileStore
	EconomyService.XoaNguoiChoi(player)
end)

-- ========== BÀI KIỂM TRA NHANH (CHỈ CHẠY TRONG STUDIO) ==========

local function kiemTra(ten: string, dung: boolean)
	if dung then
		print("  ✅ " .. ten)
	else
		warn("  ❌ " .. ten)
	end
end

local function kiemTraDonViVaRemoteGuard()
	print("[Tự kiểm tra] DonVi + RemoteGuard")
	kiemTra("Tiền 74600 → 74.600đ", DonVi.DinhDangTien(74600) == "74.600đ")
	kiemTra("Tiền 1234567 → 1.234.567đ", DonVi.DinhDangTien(1234567) == "1.234.567đ")
	kiemTra("Tiền 500 → 500đ", DonVi.DinhDangTien(500) == "500đ")
	kiemTra("1250 studs → 350 m", DonVi.DinhDangKhoangCach(1250) == "350 m")
	kiemTra("5000 studs → 1,4 km", DonVi.DinhDangKhoangCach(5000) == "1,4 km")
	kiemTra("40 km/h ↔ studs/giây ↔ 40 km/h", DonVi.DinhDangTocDo(DonVi.KmhSangStudsGiay(40)) == "40 km/h")
	kiemTra("125 giây → 2:05", DonVi.DinhDangThoiGian(125) == "2:05")
	kiemTra("Mã hợp lệ 'Don_123'", RemoteGuard.LaMa("Don_123"))
	kiemTra("Mã lạ 'a b;c' bị chặn", not RemoteGuard.LaMa("a b;c"))
	kiemTra("Số NaN bị chặn", not RemoteGuard.LaSo(0 / 0))
	kiemTra("Số lẻ bị chặn khi cần số nguyên", not RemoteGuard.LaSoNguyen(1.5))
end

local function kiemTraViTien(player: Player)
	print("[Tự kiểm tra] Ví tiền của " .. player.Name)
	local truoc = EconomyService.LaySoDu(player)
	kiemTra("Cộng 1000", EconomyService.CongTien(player, 1000, "KiemTra"))
	kiemTra("Trừ 400", EconomyService.TruTien(player, 400, "KiemTra"))
	kiemTra("Trừ quá số dư bị từ chối", not EconomyService.TruTien(player, 10_000_000, "KiemTra"))
	kiemTra("Số tiền âm bị từ chối", not EconomyService.CongTien(player, -50, "KiemTra"))
	kiemTra("Số tiền lẻ bị từ chối", not EconomyService.CongTien(player, 10.5, "KiemTra"))
	kiemTra("Attribute Tien khớp số dư", player:GetAttribute("Tien") == EconomyService.LaySoDu(player))
	kiemTra("Khóa giao dịch chặn bấm 2 lần", RemoteGuard.ThuKhoa(player, "Test") and not RemoteGuard.ThuKhoa(player, "Test"))
	RemoteGuard.MoKhoa(player, "Test")
	-- Trả ví về như cũ
	local chenh = EconomyService.LaySoDu(player) - truoc
	if chenh > 0 then
		EconomyService.TruTien(player, chenh, "KiemTra_HoanLai")
	end
	print("[Tự kiểm tra] Xong. Số dư hiện tại: " .. DonVi.DinhDangTien(EconomyService.LaySoDu(player)))
end

if RunService:IsStudio() then
	kiemTraDonViVaRemoteGuard()
	Players.PlayerAdded:Connect(function(player: Player)
		task.wait(1) -- đợi ví khởi tạo xong
		kiemTraViTien(player)
	end)
	for _, player in Players:GetPlayers() do
		task.delay(1, kiemTraViTien, player)
	end
end

print("[ShipStory] Server đã khởi động — EconomyService, RemoteGuard, DonVi sẵn sàng")
