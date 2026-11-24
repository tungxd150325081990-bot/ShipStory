--!strict
-- XeService (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG (bước 3.1)
-- Quản lý chiếc xe người chơi đang đi:
--   • "LenXe": lấy XE ĐANG DÙNG trong hồ sơ, dựng mô hình (KhungXe), gắn vào nhân vật. Server dựng nên mọi người
--     đều thấy; xe gắn vào nhân vật (#82, cách A) nên máy người lái điều khiển mượt, không đổ, không lật.
--   • "XuongXe": cất xe.  • "Coi": bấm còi (mọi người nghe), có giới hạn tần suất.
--   • Mỗi giây server tự đo quãng đường thật của nhân vật khi đang trên xe → cộng km vào bản ghi xe và tổng km
--     (client KHÔNG gửi số km). Quãng đường vượt tốc độ tối đa của xe bị cắt bớt và ghi cảnh báo (chống hack, 3.13).
--   • "DoiXeThu": đổi sang mẫu xe khác để thử — CHỈ Studio / tài khoản chủ game, không lưu vào hồ sơ.
-- Attribute trên Player cho client đọc: "DangLaiXe" (bool), "XeMau" (mã mẫu xe đang chạy).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerModules = script.Parent
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi"))
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard"))
local KhungXe = require(ServerModules:WaitForChild("KhungXe"))
local ThongSoXe = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ThongSoXe"))

local XeService = {}

local STUDS_MOI_KM = 1000 / 0.28 -- 1 stud = 0,28 m
local DU_TOC_DO = 1.25 -- cho phép nhanh hơn tốc độ tối đa 25% (dốc, lệch thời gian mạng) trước khi coi là bất thường
local CHU_KY_DO = 1 -- giây

-- Âm còi theo khung xe (#84): âm hiệu ứng có sẵn trên Roblox của Pro Sound Effects (đối tác cấp phép của Roblox,
-- dùng tự do trong game). Xe máy: còi điện "bíp" kiểu xe máy / xe nhỏ châu Âu; xe đạp: chuông "kính coong".
--   id: mã âm thanh · toc: cao độ (PlaybackSpeed) · dai: cắt sau chừng này giây (nil = phát hết)
local AM_COI: { [string]: { id: number, toc: number, to: number, dai: number? } } = {
	XeDap = { id = 9125390319, toc = 1.0, to = 0.7, dai = 1.3 }, -- Bicycle Bell Ringing (2,6 giây → cắt 1,3 giây)
	XeSo = { id = 9120383440, toc = 1.08, to = 0.9 }, -- Vehicle Horn Honk European Buzzing Whine 2 (0,55 giây)
	XeGa = { id = 9120383440, toc = 1.0, to = 0.9 },
}

type DangLai = {
	mo: Model,
	maXe: string, -- mã bản ghi xe trong hồ sơ
	mau: string, -- mã mẫu xe đang chạy (có thể khác bản ghi khi thử trong Studio)
	viTriCu: Vector3?,
	lanCoi: number,
}
local dangLai: { [Player]: DangLai } = {}
local mauThu: { [Player]: string } = {} -- chỉ Studio: mẫu xe đang thử

-- Thông số mẫu xe người chơi đang chạy
local function thongSo(player: Player): ThongSoXe.MauXe?
	local d = dangLai[player]
	return if d then ThongSoXe.Lay(d.mau) else nil
end
XeService.ThongSo = thongSo

local function catXe(player: Player)
	local d = dangLai[player]
	if not d then
		return
	end
	dangLai[player] = nil
	if d.mo then
		d.mo:Destroy()
	end
	if player.Parent == Players then
		player:SetAttribute("DangLaiXe", false)
	end
end

local function lenXe(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local nv = player.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	if not (du and nv and hrp and hrp:IsA("BasePart") and hum) or hum.Health <= 0 then
		return
	end
	local banGhi = du.Xe[du.XeDangDung]
	if not banGhi then
		return
	end
	local maMau = mauThu[player] or banGhi.Mau
	local ts = ThongSoXe.Lay(maMau) or ThongSoXe.Lay(ThongSoXe.XE_KHOI_DAU)
	if not ts then
		return
	end
	catXe(player) -- đang có xe cũ thì cất trước

	-- Gốc xe: mặt đất ngay dưới nhân vật, cùng hướng nhân vật (chỉ lấy góc quay ngang)
	local caoHRP = hum.HipHeight + hrp.Size.Y / 2
	local _, yaw, _ = hrp.CFrame:ToOrientation()
	local goc = CFrame.new(hrp.Position - Vector3.new(0, caoHRP, 0)) * CFrame.Angles(0, yaw, 0)
	local mo = KhungXe.Dung(ts.ma, ts.khung, ThongSoXe.MauSon(ts), banGhi.BienSo)
	-- Hàn bằng Weld với độ lệch tính theo HumanoidRootPart (không theo vị trí hiện tại trên server):
	-- vị trí nhân vật trên server trễ hơn máy người lái một chút, dùng độ lệch cố định thì xe luôn nằm đúng dưới người.
	local duoiNguoi = CFrame.new(0, -caoHRP, 0)
	for _, p in mo:GetDescendants() do
		if p:IsA("BasePart") then
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = hrp, p
			w.C0 = duoiNguoi * p.CFrame -- mô hình đang đặt ở gốc toạ độ nên p.CFrame = vị trí so với Goc
			w.C1 = CFrame.identity
			w.Parent = p
		end
	end
	mo:PivotTo(goc)
	-- còi theo khung xe (#84); mỗi lần bấm kêu 1 tiếng, bấm 2 lần liền là "bíp bíp" như ngoài đời
	local den = mo:FindFirstChild("DenPha") or mo.PrimaryPart
	local am = AM_COI[ts.khung] or AM_COI.XeSo
	local coi = Instance.new("Sound")
	coi.Name = "Coi"
	coi.SoundId = "rbxassetid://" .. am.id
	coi.PlaybackSpeed = am.toc
	coi.Volume = am.to
	coi.RollOffMinDistance = 10
	coi.RollOffMaxDistance = 140 -- ≈ 40 m: người ở gần mới nghe
	coi:SetAttribute("DaiToiDa", am.dai or 0)
	coi.Parent = den
	mo.Parent = nv -- nằm trong nhân vật: máy người lái điều khiển, mọi người thấy

	dangLai[player] = { mo = mo, maXe = du.XeDangDung, mau = ts.ma, viTriCu = hrp.Position, lanCoi = 0 }
	player:SetAttribute("XeMau", ts.ma)
	player:SetAttribute("DangLaiXe", true)
end

local function boiCoi(player: Player)
	local d = dangLai[player]
	if not d or os.clock() - d.lanCoi < 0.25 then -- cho bấm "bíp bíp" liền tay, vẫn chặn bấm dồn
		return
	end
	d.lanCoi = os.clock()
	local coi = d.mo:FindFirstChild("Coi", true)
	if coi and coi:IsA("Sound") then
		coi.TimePosition = 0
		coi:Play()
		local dai = coi:GetAttribute("DaiToiDa")
		if typeof(dai) == "number" and dai > 0 then
			local lan = d.lanCoi
			task.delay(dai, function()
				if coi.Parent and d.lanCoi == lan then
					coi:Stop()
				end
			end)
		end
	end
end

-- ========== ĐO QUÃNG ĐƯỜNG THẬT (server) ==========
task.spawn(function()
	while true do
		task.wait(CHU_KY_DO)
		for player, d in dangLai do
			local nv = player.Character
			local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
			local du = DuLieuNguoiChoi.LayHoSo(player)
			local ts = ThongSoXe.Lay(d.mau)
			if hrp and hrp:IsA("BasePart") and du and ts then
				local p = hrp.Position
				if d.viTriCu then
					local doi = p - d.viTriCu
					local quang = Vector3.new(doi.X, 0, doi.Z).Magnitude
					local toiDa = ts.maxKmh / 1.008 * DU_TOC_DO * CHU_KY_DO -- studs đi được tối đa trong 1 chu kỳ
					if quang > toiDa then
						if quang > toiDa * 3 and not RunService:IsStudio() then
							warn(string.format("[XeService] %s di chuyển bất thường: %.0f studs / %ds (tối đa %.0f)", player.Name, quang, CHU_KY_DO, toiDa))
						end
						quang = toiDa -- không cộng km "ảo" khi dịch chuyển / hack tốc độ
					end
					if quang > 0.5 then
						local km = quang / STUDS_MOI_KM
						local banGhi = du.Xe[d.maXe]
						if banGhi then
							banGhi.Km += km
						end
						du.TongKm += km
						player:SetAttribute("TongKm", du.TongKm)
					end
				end
				d.viTriCu = p
			end
		end
	end
end)

-- Công cụ thử: chỉ trong Studio hoặc tài khoản chủ game (#82)
local function laCongCuThu(player: Player): boolean
	return RunService:IsStudio() or (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId)
end

-- ========== REMOTE ==========
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local remote = Remotes:FindFirstChild("XeYeuCau") :: RemoteEvent?
if not remote then
	local moi = Instance.new("RemoteEvent")
	moi.Name = "XeYeuCau"
	moi.Parent = Remotes
	remote = moi
end

RemoteGuard.KetNoi(remote :: RemoteEvent, { ten = "XeYeuCau", soLan = 12, trongGiay = 4 }, function(player: Player, lenh: any, thamSo: any)
	if lenh == "LenXe" then
		RemoteGuard.ChayCoKhoa(player, "Xe", function()
			lenXe(player)
		end)
	elseif lenh == "XuongXe" then
		catXe(player)
	elseif lenh == "Coi" then
		boiCoi(player)
	elseif lenh == "DoiXeThu" and laCongCuThu(player) then
		-- chỉ Studio: đổi mẫu xe để thử (không lưu). thamSo = mã mẫu xe, không gửi thì lấy mẫu kế tiếp
		local hienTai = mauThu[player] or (dangLai[player] and dangLai[player].mau) or ThongSoXe.XE_KHOI_DAU
		local ke: string? = nil
		if typeof(thamSo) == "string" and ThongSoXe.Lay(thamSo) then
			ke = thamSo
		else
			for i, x in ThongSoXe.DS do
				if x.ma == hienTai then
					ke = ThongSoXe.DS[i % #ThongSoXe.DS + 1].ma
				end
			end
		end
		mauThu[player] = ke or ThongSoXe.XE_KHOI_DAU
		player:SetAttribute("XeMau", mauThu[player])
		if dangLai[player] then
			RemoteGuard.ChayCoKhoa(player, "Xe", function()
				lenXe(player)
			end)
		end
	end
end)

-- ========== DỌN DẸP ==========
local function ganNhanVat(player: Player)
	player.CharacterRemoving:Connect(function()
		catXe(player)
	end)
end
for _, player in Players:GetPlayers() do
	ganNhanVat(player)
end
Players.PlayerAdded:Connect(ganNhanVat)
Players.PlayerRemoving:Connect(function(player: Player)
	catXe(player)
	mauThu[player] = nil
end)

-- Cất xe từ module khác (vd bị CSGT tạm giữ xe, bản 1.3)
XeService.CatXe = catXe
XeService.DangLai = function(player: Player): boolean
	return dangLai[player] ~= nil
end

return XeService
