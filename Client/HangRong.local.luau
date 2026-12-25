--!strict
-- HangRong (LocalScript, StarterPlayerScripts/Client) — CHỈ HIỂN THỊ + gửi Ý ĐỊNH — bước 5.8 Phần 3 + 4 (#157)
-- Người bán hàng rong (chỗ đứng + món: Shared/HangRongChung, hình: MauNguoiNPC "BanRong" + MauHangRong, lời: CauThoai.HANG_RONG):
--   • 11 chỗ có tiếng rao: 8 người bán đồ ăn đứng ở mép vỉa hè, 3 người (đồng nát, chổi) dắt xe đạp đi dọc phố, 06:00–21:00.
--     Đi bộ lại gần thì người bán mời bằng bong bóng. Nút mua: Client/NangLuong (điểm "an"), server trừ tiền.
--   • Người bán nước mía cạnh dòng xe tắc (Attribute workspace.HangRongTac do ServerModules/HangRongTac ghi): xe mình đứng yên
--     ở gần thì hiện nút mua ngay trên xe → Remotes/NangLuong ("MuaTac", id).
-- Chỉ dựng người ở gần camera. Tiếng rao: Client/AmThanhPho (cùng chỗ với người bán).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HR = require(Shared:WaitForChild("HangRongChung") :: ModuleScript) :: any
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any
local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local MauNguoi = require(script.Parent:WaitForChild("MauNguoiNPC") :: ModuleScript) :: any
local Mau = require(script.Parent:WaitForChild("MauHangRong") :: ModuleScript) :: any
local BongThoai = require(script.Parent:WaitForChild("BongThoai") :: ModuleScript) :: any
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any
local GiaoThong = require(script.Parent:WaitForChild("GiaoThong") :: ModuleScript) :: any
local R = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("NangLuong") :: RemoteEvent
local LOI = CauThoai.HANG_RONG

local nguoiChoi = Players.LocalPlayer
local HIEN, CAT = 200, 235 -- dựng / cất theo khoảng cách tới camera (studs)
local MOI_LAI = 120 -- giây: mỗi người bán chỉ mời lại sau chừng này
local TAC = HR.TAC

type Khop = { p: BasePart, khop: string?, vt: CFrame }
type NguoiBan = {
	m: Model, loai: string, phan: { Khop }, dongYen: boolean, daDat: boolean,
	viTri: () -> (Vector3, Vector2, boolean), -- chỗ đứng, hướng nhìn, đang đi?
	yaw: number?, pha: number, lac: number, p: Vector3,
}
local thuMuc = Instance.new("Folder")
thuMuc.Name = "HangRong"
thuMuc.Parent = workspace
local ban: { [string]: NguoiBan } = {} -- khóa: "P" .. số chỗ rao · "T" .. id người bán cạnh dòng tắc

local function khoi(m: Model, k: any, ten: string): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = k.kt
	p.Color = k.mau
	if k.hinh then
		p.Shape = k.hinh
	end
	p.Transparency = k.trong or 0
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.CFrame = CFrame.new(0, -500, 0)
	if k.chu then
		for _, mat in { Enum.NormalId.Front, Enum.NormalId.Back } do
			local g = Instance.new("SurfaceGui")
			g.Face = mat
			g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			g.PixelsPerStud = 50
			g.MaxDistance = 90
			local t = Instance.new("TextLabel")
			t.Size = UDim2.fromScale(1, 1)
			t.BackgroundTransparency = 1
			t.Font = Enum.Font.GothamBold
			t.TextScaled = true
			t.Text = k.chu
			t.TextColor3 = Color3.new(1, 1, 1)
			t.Parent = g
			g.Parent = p
		end
	end
	p.Parent = m
	return p
end

local function dung(khoa: string, loai: string, hat: number, dongYen: boolean, viTri: () -> (Vector3, Vector2, boolean))
	local m = Instance.new("Model")
	m.Name = khoa
	local n: NguoiBan = { m = m, loai = loai, phan = {}, dongYen = dongYen, daDat = false, viTri = viTri, yaw = nil, pha = 0, lac = 0, p = viTri() }
	for _, k in MauNguoi.Tao("BanRong", Random.new(hat * 7919)) do
		table.insert(n.phan, { p = khoi(m, k, k.khop), khop = k.khop, vt = k.vt })
	end
	if loai == "NuocMia" then
		for _, k in Mau.MetNuocMia() do
			table.insert(n.phan, { p = khoi(m, k, "Met"), khop = "Than", vt = k.vt })
		end
	else
		for _, k in Mau.Tao(loai) do
			table.insert(n.phan, { p = khoi(m, k, "Hang"), khop = nil, vt = k.vt })
		end
	end
	m.Parent = thuMuc
	ban[khoa] = n
end
local function bo(khoa: string)
	local n = ban[khoa]
	if n then
		n.m:Destroy()
		ban[khoa] = nil
	end
end

-- ===================== LỜI NÓI (bong bóng trên nón người bán) =====================
local bong: any = nil
local function noi(n: NguoiBan, chu: string)
	local dau = BongThoai.TimDau(n.m)
	if dau then
		bong = bong or BongThoai.Tao("BongThoaiHangRong", 230)
		BongThoai.Noi(bong, dau, LOI.TEN[n.loai], chu)
	end
end
R.OnClientEvent:Connect(function(loai: any, so: any, laTac: any, chu: any)
	if loai == "NguoiRong" and typeof(so) == "number" and typeof(chu) == "string" then
		local n = ban[if laTac then "T" .. so else "P" .. (so - HR.MA_DIEM)]
		if n then
			noi(n, chu)
		end
	end
end)

-- ===================== DỰNG / CẤT, MỜI KHÁCH, NÚT MUA (4 lần / giây) =====================
local dsTac: { any } = {}
local function napTac()
	dsTac = HR.MoTac(workspace:GetAttribute("HangRongTac"))
end
napTac()
workspace:GetAttributeChangedSignal("HangRongTac"):Connect(napTac)

local moiLai: { [string]: number } = {}

local function capNhat()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local camCF = cam.CFrame
	local t = workspace:GetServerTimeNow()
	-- 1) người bán ở chỗ rao
	local dangBan = HR.DangBan(DongHo.Gio())
	for i, r in HR.DS do
		local khoa = "P" .. i
		local p = HR.ViTri(i, t)
		local kc = (p - camCF.Position).Magnitude
		if ban[khoa] then
			-- hết giờ bán thì chờ lúc không ai nhìn mới dọn hàng
			if kc > CAT or (not dangBan and not GiaoThong.ThayDuoc(p + Vector3.new(0, 3, 0), camCF)) then
				bo(khoa)
			end
		elseif dangBan and kc < HIEN then
			dung(khoa, r.loai, i, r.p ~= nil, function()
				return HR.ViTri(i, workspace:GetServerTimeNow())
			end)
		end
	end
	-- 2) người bán nước cạnh dòng xe tắc
	local con: { [string]: boolean } = {}
	for _, b in dsTac do
		local khoa = "T" .. b.id
		local p = HR.ViTriTac(b, t)
		local kc = (Vector3.new(p.X, 4, p.Y) - camCF.Position).Magnitude
		if kc < (if ban[khoa] then CAT else HIEN) then
			con[khoa] = true
			if not ban[khoa] then
				dung(khoa, "NuocMia", b.id + 100, false, function()
					local q, h, di = HR.ViTriTac(b, workspace:GetServerTimeNow())
					return Vector3.new(q.X, 4.05, q.Y), h, di
				end)
			end
		end
	end
	for khoa in ban do
		if string.sub(khoa, 1, 1) == "T" and not con[khoa] then
			bo(khoa)
		end
	end
	-- 3) chỗ người đi đường phải đi vòng
	table.clear(GiaoThong.HangRong)
	for _, n in ban do
		local p, nhin, di = n.viTri()
		table.insert(GiaoThong.HangRong, { p = Vector2.new(p.X, p.Z), r = if n.loai == "NuocMia" then 4 else 6,
			trong = if n.dongYen or (n.loai == "NuocMia" and not di) then -nhin else Vector2.new(nhin.Y, -nhin.X) })
	end

	-- 4) mời khách + nút mua nước mía trên xe
	local nv = nguoiChoi.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		HanhDong.Dat("HangRong", nil)
		return
	end
	local dangLai = nguoiChoi:GetAttribute("DangLaiXe") == true
	local v = hrp.AssemblyLinearVelocity
	local dungYen = Vector2.new(v.X, v.Z).Magnitude < TAC.TOC_DUNG
	local bay = os.clock()
	local totT: string?, kcT = nil, TAC.TAM_MUA
	for khoa, n in ban do
		local laTac = n.loai == "NuocMia"
		local kc = Vector2.new(n.p.X - hrp.Position.X, n.p.Z - hrp.Position.Z).Magnitude
		if laTac and dangLai and dungYen and kc < kcT then
			totT, kcT = khoa, kc
		end
		local gan = if laTac then dangLai and dungYen and kc < TAC.TAM_MUA else not dangLai and kc < 9
		if gan and bay >= (moiLai[khoa] or 0) and not (bong and BongThoai.DangHien(bong)) then
			moiLai[khoa] = bay + MOI_LAI
			noi(n, CauThoai.Chon(if laTac then LOI.TacMoi else LOI.Moi[n.loai]))
		end
	end
	if totT then
		local id = tonumber(string.sub(totT, 2))
		HanhDong.Dat("HangRong", string.format("%s Mua %s · %s (+%d⚡)", TAC.MON.icon, TAC.MON.ten, DonVi.DinhDangTien(TAC.MON.gia), TAC.MON.hoi),
			Color3.fromRGB(112, 150, 50), true, function()
				R:FireServer("MuaTac", id)
			end, 50, kcT)
	else
		HanhDong.Dat("HangRong", nil)
	end
end

-- ===================== CỬ ĐỘNG =====================
local dsP: { BasePart } = {}
local dsCF: { CFrame } = {}
local khung = 0
local tich: { [string]: number } = {}
RunService.Heartbeat:Connect(function(dt: number)
	local cam = workspace.CurrentCamera
	if not cam or next(ban) == nil then
		return
	end
	khung += 1
	local camP = cam.CFrame.Position
	table.clear(dsP)
	table.clear(dsCF)
	for khoa, n in ban do
		tich[khoa] = (tich[khoa] or 0) + dt
		-- xa thì cử động thưa hơn (người đứng yên cũng chỉ 10 lần / giây)
		local xa = (n.p - camP).Magnitude > 100
		if khung % (if xa then 6 elseif n.dongYen then 4 else 1) ~= 0 and n.daDat then
			continue
		end
		local d = math.min(tich[khoa], 0.25)
		tich[khoa] = 0
		local p, nhin, di = n.viTri()
		n.p = p
		local dich = math.atan2(-nhin.X, -nhin.Y)
		local yaw = n.yaw or dich
		local lech = (dich - yaw + math.pi) % (2 * math.pi) - math.pi
		yaw += math.clamp(lech, -2.5 * d, 2.5 * d)
		n.yaw = yaw
		n.pha += d * (if di then 4 else 0)
		n.lac += ((if di then math.sin(n.pha) * 0.38 else 0) - n.lac) * math.min(1, d * 12)
		local bay = os.clock()
		local goc = CFrame.new(p) * CFrame.Angles(0, yaw, 0)
		local gocHang, gocNguoi = goc, goc
		local dang: any = { lac = n.lac, dau = math.sin(bay * 0.5 + p.X) * 0.35 }
		if n.loai == "NuocMia" then
			dang.tayT, dang.tayP = Mau.TAY_BUNG, Mau.TAY_BUNG
		elseif n.dongYen then
			gocNguoi = goc * Mau.CHO_DUNG[n.loai]
			dang.tayP = 0.35 + math.max(0, math.sin(bay * 0.8 + p.Z)) * 0.5 -- tay mời hàng
		else
			-- dắt xe: đầu xe (+X) quay theo hướng đi, người đi bên trái, 2 tay giữ ghi đông
			gocHang = goc * CFrame.new(0.55, 0, 0) * CFrame.Angles(0, math.rad(90), 0)
			gocNguoi = goc * CFrame.new(-0.55, 0, -0.6)
			dang.tayT, dang.tayP = 0.75, 0.75
		end
		local dau = MauNguoi.Dang(gocNguoi, 1, dang)
		for _, k in n.phan do
			if k.khop then
				table.insert(dsP, k.p)
				table.insert(dsCF, dau[k.khop] * k.vt)
			elseif not (n.dongYen and n.daDat) then -- hàng đứng yên chỉ đặt 1 lần
				table.insert(dsP, k.p)
				table.insert(dsCF, gocHang * k.vt)
			end
		end
		n.daDat = true
	end
	if #dsP > 0 then
		workspace:BulkMoveTo(dsP, dsCF, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)

task.wait(3) -- chờ nhà cửa tải xong quanh chỗ đứng
while true do
	capNhat()
	task.wait(0.25)
end
