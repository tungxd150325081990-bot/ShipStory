--!strict
-- HangRongTac (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 5.8 Phần 4 (#157)
-- Chọn chỗ cho người bán nước mía đi men mép đường cạnh dòng xe tắc:
--   • chỉ ở đám Tắc / Tắc cứng (Shared/TacDuong), gần người chơi, tối đa HangRongChung.TAC.TOI_DA người trên cả bản đồ;
--   • đi trên mép vỉa hè (dò mặt đất thật), qua lại ~12 m; hết tắc hoặc không còn ai ở gần thì đi mất.
-- Gửi xuống client bằng Attribute workspace.HangRongTac (chỉ đổi khi danh sách đổi). Vị trí lúc này: HangRongTac.ViTri(id).
-- NhanKhach: giữ người bán lại trong lúc mang nước tới tận xe cho 1 khách (sửa 25/12, #158).
-- Mua bán (giá, trừ tiền, kiểm khoảng cách + tốc độ xe): ServerModules/NangLuong, lệnh "MuaTac".
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local TimDuong = require(Shared:WaitForChild("TimDuong") :: ModuleScript) :: any
local TacDuong = require(Shared:WaitForChild("TacDuong") :: ModuleScript) :: any
local HR = require(Shared:WaitForChild("HangRongChung") :: ModuleScript) :: any
local T = HR.TAC

local HangRongTac = {}
local CHU_KY = 4 -- giây / lần xét

type Ban = { id: number, duong: { Vector2 }, nhin: Vector2, doan: number, s: number, h: number, giua: Vector2, banDen: number }
local dsBan: { Ban } = {}
local soId = 0
local hong: { [string]: number } = {} -- chỗ không có vỉa hè đi được: 2 phút sau mới thử lại

local thamSo = RaycastParams.new()
thamSo.FilterType = Enum.RaycastFilterType.Include

-- điểm + hướng trên đoạn phố
local function diemTai(doan: number, s: number): (Vector2, Vector2)
	local ds, tl = TimDuong.DiemDoan[doan], TimDuong.TichLuyDoan[doan]
	for k = 1, #ds - 1 do
		if s <= tl[k + 1] or k == #ds - 1 then
			local L = tl[k + 1] - tl[k]
			local h = if L > 0 then (ds[k + 1] - ds[k]) / L else Vector2.new(1, 0)
			return ds[k] + h * math.clamp(s - tl[k], 0, L), h
		end
	end
	return ds[1], Vector2.new(1, 0)
end

local function matDat(p: Vector2): string?
	local kq = workspace:Raycast(Vector3.new(p.X, 6, p.Y), Vector3.new(0, -4, 0), thamSo)
	return if kq then kq.Instance.Name else nil
end

-- dò mép vỉa hè bên phải theo chiều h quanh quãng s: đường đi của người bán (nil nếu không đủ dài)
local function doMep(doan: number, s: number, h: number, cot: { Vector2 }): ({ Vector2 }?, Vector2)
	local tl = TimDuong.TichLuyDoan[doan]
	local rong = BanDo.doan[doan][7] or 20
	local tot: { Vector2 }, nay: { Vector2 } = {}, {}
	local nhin = Vector2.new(1, 0)
	for x = math.max(2, s - T.DAI / 2), math.min(tl[#tl] - 2, s + T.DAI / 2), 4 do
		local p, huong = diemTai(doan, x)
		local di = huong * h
		local phai = Vector2.new(-di.Y, di.X)
		local diem: Vector2? = nil
		for k = rong / 2 - 4, rong / 2 + 4, 0.25 do
			local ten = matDat(p + phai * k)
			if ten == "BoVia" or ten == "ViaHe" then
				local q = p + phai * (k + 1) -- đứng trên mép vỉa hè, cách lòng đường 1 stud
				if matDat(p + phai * (k + 1.8)) == "ViaHe" then
					diem = q
					for _, c in cot do
						if (c - q).Magnitude < 1.1 then
							diem = q + phai * 0.9 -- lách vào trong tránh cột
							break
						end
					end
				end
				break
			end
		end
		if diem and (#nay == 0 or (diem - nay[#nay]).Magnitude < 7) then
			table.insert(nay, diem)
			if #nay > #tot then
				tot = table.clone(nay)
				nhin = -phai
			end
		else
			nay = {}
			if diem then
				table.insert(nay, diem)
			end
		end
	end
	return if #tot >= 4 then tot else nil, nhin
end

local function xetLai()
	local nguoi: { Vector2 } = {}
	for _, pl in Players:GetPlayers() do
		local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if hrp then
			table.insert(nguoi, Vector2.new(hrp.Position.X, hrp.Position.Z))
		end
	end
	local function gan(p: Vector2): number
		local kc = math.huge
		for _, q in nguoi do
			kc = math.min(kc, (q - p).Magnitude)
		end
		return kc
	end
	-- hết tắc / không còn ai gần → người bán đi
	for i = #dsBan, 1, -1 do
		local b = dsBan[i]
		if b.banDen > workspace:GetServerTimeNow() then
			continue -- đang mang nước cho khách thì chưa đi
		end
		if TacDuong.Muc(b.doan, b.s, b.h == 1) < 2 or TacDuong.BiChan(b.doan) or gan(b.giua) > T.GAN_NGUOI + 200 then
			table.remove(dsBan, i)
		end
	end
	if #dsBan < T.TOI_DA and #nguoi > 0 then
		local ung: { { doan: number, s: number, h: number, p: Vector2, kc: number } } = {}
		for _, d in TacDuong.DanhSachDam() do
			if d.m >= 2 and d.m <= 3 and d.s1 - d.s0 >= 20 and not TacDuong.BiChan(d.doan) and (BanDo.doan[d.doan][4] or 3) <= 3 then
				local s = (d.s0 + d.s1) / 2
				local h = if d.h == 0 then 1 else d.h
				local p = diemTai(d.doan, s)
				local kc = gan(p)
				if kc < T.GAN_NGUOI and os.clock() >= (hong[d.doan .. ":" .. h] or 0) then
					table.insert(ung, { doan = d.doan, s = s, h = h, p = p, kc = kc })
				end
			end
		end
		table.sort(ung, function(a, b)
			return a.kc < b.kc
		end)
		for _, u in ung do
			if #dsBan >= T.TOI_DA then
				break
			end
			local xa = true
			for _, b in dsBan do
				if (b.giua - u.p).Magnitude < T.CACH then
					xa = false
					break
				end
			end
			if xa then
				local cot: { Vector2 } = {}
				for _, c in CollectionService:GetTagged("CotDien") do
					local q = if c:IsA("PVInstance") then c:GetPivot().Position else nil
					if q and math.abs(q.X - u.p.X) < 60 and math.abs(q.Z - u.p.Y) < 60 then
						table.insert(cot, Vector2.new(q.X, q.Z))
					end
				end
				local duong, nhin = doMep(u.doan, u.s, u.h, cot)
				if duong then
					soId += 1
					-- sửa 25/12 (#158): dùng đúng số đã làm tròn như client nhận được. Lệch 0,1 stud thôi là vòng đi lại tính từ giờ
					-- server lệch hẳn pha: client thấy người bán ở gần mà server tưởng ở xa → bấm mua không ăn.
					local tron = HR.MoTac(HR.GoiTac({ { id = soId, duong = duong, nhin = nhin } }))[1]
					duong, nhin = tron.duong, tron.nhin
					table.insert(dsBan, { id = soId, duong = duong, nhin = nhin, doan = u.doan, s = u.s, h = u.h, giua = u.p, banDen = 0 })
				else
					hong[u.doan .. ":" .. u.h] = os.clock() + 120
				end
			end
		end
	end
	local chuoi = HR.GoiTac(dsBan)
	if workspace:GetAttribute("HangRongTac") ~= chuoi then
		workspace:SetAttribute("HangRongTac", chuoi)
	end
end

-- chỗ người bán `id` đang đứng (nil = không còn bán)
function HangRongTac.ViTri(id: number): Vector3?
	for _, b in dsBan do
		if b.id == id then
			local p = HR.ViTriTac(b, workspace:GetServerTimeNow())
			return Vector3.new(p.X, 4.05, p.Y)
		end
	end
	return nil
end

-- nhận 1 khách tới giờ server `den`; false = đang bận mang nước cho người khác
function HangRongTac.NhanKhach(id: number, den: number): boolean
	for _, b in dsBan do
		if b.id == id and b.banDen <= workspace:GetServerTimeNow() then
			b.banDen = den
			return true
		end
	end
	return false
end

local daBatDau = false
function HangRongTac.BatDau()
	if daBatDau then
		return
	end
	daBatDau = true
	local khu = workspace:WaitForChild("Khu1")
	thamSo.FilterDescendantsInstances = { khu:WaitForChild("ViaHe"), khu:WaitForChild("BoVia"), khu:WaitForChild("Duong") }
	workspace:SetAttribute("HangRongTac", "")
	task.spawn(function()
		while true do
			local ok, loi = pcall(xetLai)
			if not ok then
				warn("[HangRongTac] " .. tostring(loi))
			end
			task.wait(CHU_KY)
		end
	end)
end

return HangRongTac
