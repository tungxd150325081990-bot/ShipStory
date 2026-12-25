--!strict
-- CheckInService (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 5.9 (khung chụp ảnh check-in)
-- Ghi lại chỗ đã chụp ảnh check-in và trao huy hiệu "Check-in Hà Nội" khi đủ 3 chỗ.
--   • Ảnh do máy người chơi chụp (Client/CheckIn), server KHÔNG nhận ảnh, chỉ nhận mã chỗ rồi kiểm tra người chơi đứng gần thật.
--   • Không thưởng tiền / EXP / điểm Chăm Chỉ, không thưởng cho việc chia sẻ.
-- Hồ sơ: SoTay.CheckIn { [mã chỗ] = os.time() } + SoTay.HuyHieu.CheckInHaNoi. Bảng số ở Shared/CheckInChung.
-- Remote: Remotes/CheckIn. Client → server: ("Chup", mã chỗ). Server → client: ("Xong", { ma, lanDau, dem, tong, huyHieu }) · ("Loi", chữ)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ServerModules = script.Parent
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard") :: ModuleScript) :: any
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi") :: ModuleScript) :: any
local CK = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CheckInChung") :: ModuleScript) :: any

local CheckInService = {}

local remote: RemoteEvent

local function chup(player: Player, ma: any)
	if not RemoteGuard.LaMa(ma) then
		return
	end
	local cho = CK.Lay(ma)
	if not cho or player:GetAttribute("DangLaiXe") == true then
		return
	end
	if not RemoteGuard.DuGan(player, cho.dung, CK.BAN_KINH_SERVER) then
		remote:FireClient(player, "Loi", "Đứng gần biển 📸 rồi chụp lại nhé")
		return
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return
	end
	-- hồ sơ cũ: Reconcile tự thêm mục CheckIn; dòng này phòng khi thiếu
	local da = du.SoTay.CheckIn or {}
	du.SoTay.CheckIn = da
	local lanDau = da[cho.ma] == nil
	if lanDau then
		da[cho.ma] = os.time()
	end
	local dem = CK.Dem(da)
	local huyHieu = false
	if dem >= #CK.DS and not du.SoTay.HuyHieu[CK.HUY_HIEU] then
		du.SoTay.HuyHieu[CK.HUY_HIEU] = os.time()
		huyHieu = true
	end
	remote:FireClient(player, "Xong", { ma = cho.ma, lanDau = lanDau, dem = dem, tong = #CK.DS, huyHieu = huyHieu })
end

function CheckInService.BatDau()
	local thuMuc = ReplicatedStorage:FindFirstChild("Remotes")
	if not thuMuc then
		thuMuc = Instance.new("Folder")
		thuMuc.Name = "Remotes"
		thuMuc.Parent = ReplicatedStorage
	end
	local cu = (thuMuc :: Instance):FindFirstChild("CheckIn")
	if cu and cu:IsA("RemoteEvent") then
		remote = cu
	else
		remote = Instance.new("RemoteEvent")
		remote.Name = "CheckIn"
		remote.Parent = thuMuc
	end
	RemoteGuard.KetNoi(remote, { ten = "CheckIn", soLan = 6, trongGiay = 10 }, function(player: Player, lenh: any, ma: any)
		if player.Parent == Players and lenh == "Chup" then
			chup(player, ma)
		end
	end)
	-- công cụ thử, chỉ có trong Studio: ServerStorage._CheckIn:Invoke("Xem" | "Xoa", userId)
	if RunService:IsStudio() then
		local thu = Instance.new("BindableFunction")
		thu.Name = "_CheckIn"
		thu.OnInvoke = function(lenh: any, userId: any): any
			local player = Players:GetPlayerByUserId(tonumber(userId) or 0)
			local du = player and DuLieuNguoiChoi.LayHoSo(player)
			if not du then
				return "Chưa có hồ sơ"
			end
			if lenh == "Xoa" then
				du.SoTay.CheckIn = {}
				du.SoTay.HuyHieu[CK.HUY_HIEU] = nil
			end
			return string.format("%d/%d chỗ, huy hiệu: %s", CK.Dem(du.SoTay.CheckIn or {}), #CK.DS, tostring(du.SoTay.HuyHieu[CK.HUY_HIEU]))
		end
		thu.Parent = ServerStorage
	end
end

return CheckInService
