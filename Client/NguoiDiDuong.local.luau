--!strict
-- NguoiDiDuong (LocalScript, StarterPlayerScripts/Client) — CHỈ HIỂN THỊ, chỉ máy mình thấy — bước 5.8 Phần 2 (#157)
-- Người đi trên vỉa hè quanh camera (Shared/LoiDiBoKhu1 = lối đi đã dò sẵn, tránh cột điện / hàng quán; hình ở Client/MauNguoiNPC):
--   • Số người theo Hiệu ứng: Thấp 8 · Vừa 16 · Cao 24, nhân theo giờ (đêm khuya rất thưa) và thời tiết (mưa còn một nửa, có cầm ô).
--     Ở trong chợ Đồng Xuân thì không có (đã có khách đi chợ, Client/NguoiCho).
--   • Hiện ra / biến mất ở chỗ camera không nhìn thấy. Đi bên phải lối, gặp nhau thì né, tránh hàng rong, thỉnh thoảng đứng xem điện thoại.
--   • Chỉ sang đường ở vạch có đèn, lúc đèn của xe vừa chuyển đỏ. Xe NPC nhường người đang qua vạch (GiaoThong.NguoiQuaDuong).
--   • Xe người chơi tới gần thì đứng lại và né sang bên; không va chạm, không ngã, không bị thương.
--   • Gặp chỗ server dựng sự cố trên vỉa hè (sạp chợ họp, hàng vá xe…) thì quay lại.
-- Không gửi gì lên server.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Loi = require(Shared:WaitForChild("LoiDiBoKhu1") :: ModuleScript) :: any
local BanDo = require(Shared:WaitForChild("BanDoKhu1") :: ModuleScript) :: any
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any
local Mau = require(script.Parent:WaitForChild("MauNguoiNPC") :: ModuleScript) :: any
local GiaoThong = require(script.Parent:WaitForChild("GiaoThong") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer
local ng = Random.new()

-- ===================== CẤU HÌNH =====================
local TOI_DA = { Thap = 8, Vua = 16, Cao = 24 }
local GAN, XA = 40, 190 -- hiện ra cách camera chừng này (studs)
local BO_XA = 235 -- xa hơn thì cất
local Y_VIA_HE = 4.05

local function hieuUng(): string
	local v = nguoiChoi:GetAttribute("CaiDat_HieuUng")
	if typeof(v) == "string" and TOI_DA[v] then
		return v
	end
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then "Thap" else "Vua"
end

-- đông / thưa theo giờ
local function heSoGio(g: number): number
	local h = if g >= 6 and g < 21 then 1 elseif g >= 21 and g < 22.5 then 0.6 elseif g >= 5 and g < 6 then 0.6 else 0.15
	return if DongHo.DangMua() then h * 0.5 else h
end

-- kiểu người theo giờ (trọng số)
local function chonKieu(g: number): string
	local ts = { Thuong = 5, VanPhong = 2, DiCho = 1.5, DuLich = 2, HocSinh = 0, TapTheDuc = 0 }
	if g >= 5 and g < 7.5 then
		ts.TapTheDuc, ts.DiCho, ts.DuLich = 4, 3, 0.3
	elseif g >= 17 and g < 19 then
		ts.TapTheDuc = 1.5
	elseif g >= 21 or g < 5 then
		ts.VanPhong, ts.DiCho, ts.DuLich = 0.5, 0, 1
	end
	if (g >= 6 and g < 7.5) or (g >= 10.5 and g < 12.5) or (g >= 16.5 and g < 18) then
		ts.HocSinh = 3
	end
	local tong = 0
	for _, v in ts do
		tong += v
	end
	local x = ng:NextNumber() * tong
	for k, v in ts do
		x -= v
		if x <= 0 then
			return k
		end
	end
	return "Thuong"
end

-- ===================== MẠNG LỐI ĐI =====================
type Canh = { a: number, b: number, loai: number, y: number, nut: number, doan: number, ds: { Vector2 }, tl: { number }, dai: number }
local dsCanh: { Canh } = {}
local canhCuaNut: { [number]: { number } } = {}
type Mau1 = { canh: number, s: number, p: Vector2 }
local O_LUOI = 64
local luoi: { [string]: { Mau1 } } = {} -- điểm mẫu trên lối vỉa hè (để chọn chỗ hiện ra)
do
	local function nut(i: number): Vector2
		return Vector2.new(Loi.nut[i * 2 - 1] / 10, Loi.nut[i * 2] / 10)
	end
	for i, e in Loi.canh do
		local ds = { nut(e[1]) }
		for k = 1, #e[7] - 1, 2 do
			table.insert(ds, Vector2.new(e[7][k] / 10, e[7][k + 1] / 10))
		end
		table.insert(ds, nut(e[2]))
		local tl = { 0 }
		for k = 2, #ds do
			tl[k] = tl[k - 1] + (ds[k] - ds[k - 1]).Magnitude
		end
		local c: Canh = { a = e[1], b = e[2], loai = e[3], y = e[4] / 100, nut = e[5], doan = e[6], ds = ds, tl = tl, dai = tl[#tl] }
		dsCanh[i] = c
		for _, n in { c.a, c.b } do
			canhCuaNut[n] = canhCuaNut[n] or {}
			table.insert(canhCuaNut[n], i)
		end
		if c.loai == 0 then
			for s = 6, c.dai, 14 do
				for k = 1, #ds - 1 do
					if s <= tl[k + 1] then
						local p = ds[k] + (ds[k + 1] - ds[k]) * ((s - tl[k]) / math.max(tl[k + 1] - tl[k], 0.01))
						local o = math.floor(p.X / O_LUOI) .. ":" .. math.floor(p.Y / O_LUOI)
						luoi[o] = luoi[o] or {}
						table.insert(luoi[o], { canh = i, s = s, p = p })
						break
					end
				end
			end
		end
	end
end

local function diemTren(c: Canh, s: number): (Vector2, Vector2)
	local ds, tl = c.ds, c.tl
	for k = 1, #ds - 1 do
		if s <= tl[k + 1] or k == #ds - 1 then
			local L = tl[k + 1] - tl[k]
			local h = if L > 0.01 then (ds[k + 1] - ds[k]) / L else Vector2.new(1, 0)
			return ds[k] + h * math.clamp(s - tl[k], 0, L), h
		end
	end
	return ds[1], Vector2.new(1, 0)
end

-- ===================== NGƯỜI =====================
type Phan = { p: BasePart, khop: string, vt: CFrame, o: boolean }
type Nguoi = {
	m: Model, phan: { Phan }, kieu: string, co: number, toc: number, coO: boolean, hienO: boolean,
	canh: number, s: number, h: number, -- h = 1 đi từ a → b
	p: Vector2, y: number, yaw: number, lech: number, v: number, pha: number,
	viec: string, den: number, toi: number?, doTu: boolean, sang: boolean, -- "di" · "dung" (nghỉ, quay lại) · "xem" (điện thoại) · "choDen"
	dtDon: number, lanVong: number,
}
local thuMuc = Instance.new("Folder")
thuMuc.Name = "NguoiDiDuong"
thuMuc.Parent = workspace
local dsNguoi: { Nguoi } = {}

local function themKhoi(n: Nguoi, ds: { any })
	for _, k in ds do
		local p = Instance.new("Part")
		p.Name = k.khop
		p.Size = k.kt * n.co
		p.Color = k.mau
		if k.hinh then
			p.Shape = k.hinh
		end
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.CFrame = CFrame.new(0, -500, 0)
		p.Parent = n.m
		local vt = k.vt :: CFrame
		table.insert(n.phan, { p = p, khop = k.khop, vt = vt.Rotation + vt.Position * n.co, o = k.o == true })
	end
end

local function taoNguoi(kieu: string, mau: any): Nguoi
	local m = Instance.new("Model")
	m.Name = kieu
	local n: Nguoi = {
		m = m, phan = {}, kieu = kieu, co = if kieu == "HocSinh" then 0.82 else ng:NextNumber(0.94, 1.04),
		toc = if kieu == "TapTheDuc" then ng:NextNumber(8, 10) else ng:NextNumber(3.8, 5.4), coO = false, hienO = false,
		canh = mau.canh, s = mau.s, h = if ng:NextNumber() < 0.5 then 1 else -1,
		p = mau.p, y = Y_VIA_HE, yaw = 0, lech = 0.5, v = 0, pha = ng:NextNumber(0, 6),
		viec = "di", den = 0, toi = nil, doTu = false, sang = false, dtDon = 0, lanVong = 0,
	}
	themKhoi(n, Mau.Tao(kieu, ng))
	local _, hv = diemTren(dsCanh[n.canh], n.s)
	n.yaw = math.atan2(-hv.X * n.h, -hv.Y * n.h)
	m.Parent = thuMuc
	return n
end

-- tới nút: chọn lối đi tiếp (nil = đường cụt)
local function chonTiep(n: Nguoi, nut: number): number?
	local bo, vach = {}, {}
	for _, i in canhCuaNut[nut] do
		if i ~= n.canh then
			table.insert(if dsCanh[i].loai == 3 then vach else bo, i)
		end
	end
	if #vach > 0 and dsCanh[n.canh].loai ~= 3 and (#bo == 0 or ng:NextNumber() < 0.4) then
		return vach[ng:NextInteger(1, #vach)]
	end
	return if #bo > 0 then bo[ng:NextInteger(1, #bo)] else nil
end

local function vaoCanh(n: Nguoi, i: number, nut: number)
	local c = dsCanh[i]
	n.canh = i
	n.h = if c.a == nut then 1 else -1
	n.s = if n.h == 1 then 0 else c.dai
end

-- đèn của xe trên đoạn phố có vạch c đang đỏ / vàng không
local function xeDangDo(c: Canh): boolean
	local g = (c.ds[1] + c.ds[#c.ds]) / 2
	local pn = BanDo.nut[c.nut]
	local d = Vector2.new(pn[1], pn[2]) - g
	return d.Magnitude > 1 and GiaoThong.DenDo(c.nut, d.Unit)
end

-- ===================== VẬT SERVER DỰNG TRÊN VỈA HÈ (chợ họp, vá xe…) =====================
local oChan: { [string]: boolean } = {}
local function napChan(camP: Vector3)
	table.clear(oChan)
	local f = workspace:FindFirstChild("SuCoGiaoThong")
	if not f then
		return
	end
	for _, p in f:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local q = p.Position
			if q.Y - p.Size.Y / 2 < 9 and math.abs(q.X - camP.X) < 240 and math.abs(q.Z - camP.Z) < 240 then
				local r = math.min(math.max(p.Size.X, p.Size.Z) / 2, 6) + 0.6
				for x = math.floor((q.X - r) / 3), math.floor((q.X + r) / 3) do
					for z = math.floor((q.Z - r) / 3), math.floor((q.Z + r) / 3) do
						oChan[x .. ":" .. z] = true
					end
				end
			end
		end
	end
end
local function biChan(p: Vector2): boolean
	return next(oChan) ~= nil and oChan[math.floor(p.X / 3) .. ":" .. math.floor(p.Y / 3)] == true
end

-- ===================== SINH / CẤT NGƯỜI (2 lần / giây) =====================
local function trongCho(p: Vector3): boolean
	local vung = workspace:FindFirstChild("ChoDongXuanVung")
	local k = vung and vung:FindFirstChild("TrongCho")
	if k and k:IsA("BasePart") then
		local q = k.CFrame:PointToObjectSpace(p)
		return math.abs(q.X) < k.Size.X / 2 and math.abs(q.Z) < k.Size.Z / 2 and math.abs(q.Y) < k.Size.Y / 2 + 5
	end
	return false
end

local function timCho(camCF: CFrame): Mau1?
	local c = camCF.Position
	for _ = 1, 12 do
		local g, r = ng:NextNumber(0, 2 * math.pi), ng:NextNumber(GAN, XA)
		local ds = luoi[math.floor((c.X + math.cos(g) * r) / O_LUOI) .. ":" .. math.floor((c.Z + math.sin(g) * r) / O_LUOI)]
		if ds then
			local u = ds[ng:NextInteger(1, #ds)]
			local kc = (u.p - Vector2.new(c.X, c.Z)).Magnitude
			if kc >= GAN and kc <= XA + 20 and not biChan(u.p) and not GiaoThong.ThayDuoc(Vector3.new(u.p.X, 7, u.p.Y), camCF) then
				local trung = false
				for _, n in dsNguoi do
					if (n.p - u.p).Magnitude < 7 then
						trung = true
						break
					end
				end
				if not trung then
					return u
				end
			end
		end
	end
	return nil
end

local function boNguoi(i: number)
	dsNguoi[i].m:Destroy()
	table.remove(dsNguoi, i)
end

local function capNhatCham()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local camCF = cam.CFrame
	local gio = DongHo.Gio()
	local can = if trongCho(camCF.Position) then 0 else math.ceil(TOI_DA[hieuUng()] * heSoGio(gio))
	local q = Vector2.new(camCF.Position.X, camCF.Position.Z)
	for i = #dsNguoi, 1, -1 do
		local n = dsNguoi[i]
		local kc = (n.p - q).Magnitude
		if kc > BO_XA or ((#dsNguoi > can or (kc > 150 and ng:NextNumber() < 0.05)) and not GiaoThong.ThayDuoc(Vector3.new(n.p.X, n.y + 3, n.p.Y), camCF)) then
			boNguoi(i)
		end
	end
	for _ = 1, 4 do
		if #dsNguoi >= can then
			break
		end
		local u = timCho(camCF)
		if u then
			table.insert(dsNguoi, taoNguoi(chonKieu(gio), u))
		end
	end
	-- trời mưa thì mở ô
	local mua = DongHo.DangMua()
	for _, n in dsNguoi do
		if mua and not n.coO and n.kieu ~= "TapTheDuc" then
			n.coO = true
			themKhoi(n, Mau.CaiO(ng))
		end
		n.hienO = mua and n.coO
	end
end

-- ===================== MỖI KHUNG HÌNH =====================
type Xe = { p: Vector2, v: Vector2, toc: number }
local xeGan: { Xe } = {}
local khung = 0
local dsP: { BasePart } = {}
local dsCF: { CFrame } = {}
local XUONG = CFrame.new(0, -500, 0)

local function moiKhung(dt: number)
	local qua: { Vector2 } = GiaoThong.NguoiQuaDuong
	table.clear(qua)
	local cam = workspace.CurrentCamera
	if #dsNguoi == 0 or not cam then
		return
	end
	khung += 1
	local bay = os.clock()
	local camP = Vector2.new(cam.CFrame.Position.X, cam.CFrame.Position.Z)
	table.clear(xeGan)
	for _, pl in Players:GetPlayers() do
		local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if hrp then
			local v = hrp.AssemblyLinearVelocity
			table.insert(xeGan, { p = Vector2.new(hrp.Position.X, hrp.Position.Z), v = Vector2.new(v.X, v.Z), toc = Vector2.new(v.X, v.Z).Magnitude })
		end
	end
	table.clear(dsP)
	table.clear(dsCF)
	for i, n in dsNguoi do
		if dsCanh[n.canh].loai == 3 then
			table.insert(qua, n.p)
		end
		n.dtDon += dt
		local buoc = if (n.p - camP).Magnitude > 110 then 3 else 1
		if (khung + i) % buoc ~= 0 then
			continue
		end
		local d = math.min(n.dtDon, 0.2)
		n.dtDon = 0
		local c = dsCanh[n.canh]
		local pTam, hv = diemTren(c, n.s)
		local di = hv * n.h
		local phai = Vector2.new(-di.Y, di.X)

		-- né: xe / người chơi tới gần, người đi ngược chiều
		local lechMuon, vMuon = 0.5, n.toc * (if c.loai == 3 then 1.35 else 1)
		for _, x in xeGan do
			local r = n.p - x.p
			local kc = r.Magnitude
			if x.toc > 22 and kc < 16 and x.v.Unit:Dot(r) > 0 then -- xe đang lao tới: đứng lại, né sang bên
				vMuon = 0
				lechMuon = if r:Dot(phai) > 0 then 1.4 else -1.4
			elseif kc < 4 then
				lechMuon = if r:Dot(phai) > 0 then 1.4 else -1.4
			end
		end
		for _, h in GiaoThong.HangRong do -- người bán hàng rong (Client/HangRong): đi vòng phía trong vỉa hè
			if (n.p - h.p).Magnitude < h.r then
				lechMuon = if h.trong:Dot(phai) > 0 then 1.7 else -1.7
			end
		end
		for j, o in dsNguoi do
			if j ~= i then
				local r = o.p - n.p
				local truoc = r:Dot(di)
				if truoc > 0 and truoc < 9 and math.abs(r:Dot(phai)) < 2.6 then
					if o.canh == n.canh and o.h == n.h and o.viec == "di" then
						if truoc < 4 then
							vMuon = math.min(vMuon, o.v) -- cùng chiều: đi sau
						end
					else
						lechMuon = 1.3 -- ngược chiều / đang đứng: né sang phải
					end
				end
			end
		end

		if n.viec == "di" then
			if c.loai ~= 3 and biChan(pTam + di * 3.5) then
				n.h = -n.h
				n.lanVong += 1
				n.viec, n.den = "xem", bay + ng:NextNumber(1, 3)
			end
			n.v += math.clamp(vMuon - n.v, -14 * d, 9 * d)
			n.s += n.h * n.v * d
			if n.s <= 0 or n.s >= c.dai then
				local nut = if n.s <= 0 then c.a else c.b
				n.s = math.clamp(n.s, 0, c.dai)
				local tiep = chonTiep(n, nut)
				if not tiep then
					n.h = -n.h
					n.viec, n.den = "xem", bay + ng:NextNumber(1.5, 5)
				elseif dsCanh[tiep].loai == 3 then
					n.viec, n.toi, n.den, n.doTu = "choDen", tiep, bay + 45, xeDangDo(dsCanh[tiep])
				else
					vaoCanh(n, tiep, nut)
					if ng:NextNumber() < 0.08 and dsCanh[tiep].loai == 0 then
						n.viec, n.den = "xem", bay + ng:NextNumber(3, 8)
					end
				end
			end
		else
			n.v = math.max(0, n.v - 14 * d)
			if n.viec == "xem" and bay >= n.den then
				n.viec = "di"
			elseif n.viec == "choDen" and n.toi then
				-- chờ lúc đèn của xe VỪA chuyển đỏ mới sang (đủ thời gian đi hết vạch)
				local v = dsCanh[n.toi]
				local nut = if n.s <= 0.01 then c.a else c.b
				local tamVach = (v.ds[1] + v.ds[#v.ds]) / 2
				di = (tamVach - n.p).Unit -- đứng nhìn sang bên kia
				local doDay = xeDangDo(v)
				if doDay and not n.doTu then
					vaoCanh(n, n.toi, nut)
					n.viec, n.toi = "di", nil
				elseif bay > n.den then
					n.h = -n.h -- chờ lâu quá thì quay lại
					n.viec, n.toi = "di", nil
				end
				n.doTu = doDay
			end
		end

		-- vị trí + hướng nhìn
		c = dsCanh[n.canh]
		pTam, hv = diemTren(c, n.s)
		if n.viec ~= "choDen" then
			di = hv * n.h
		end
		local phaiMoi = Vector2.new(-hv.Y, hv.X) * n.h
		n.lech += math.clamp(lechMuon - n.lech, -2.5 * d, 2.5 * d)
		local pMoi = pTam + phaiMoi * n.lech
		-- lúc rẽ góc: trượt dần tới chỗ mới, không nhảy
		local lechBuoc = pMoi - n.p
		local toiDa = math.max(n.v * 1.6, 3) * d
		n.p = if lechBuoc.Magnitude > toiDa then n.p + lechBuoc.Unit * toiDa else pMoi
		local yawDich = math.atan2(-di.X, -di.Y)
		local dy = (yawDich - n.yaw + math.pi) % (2 * math.pi) - math.pi
		n.yaw += math.clamp(dy, -7 * d, 7 * d)
		local yDich = Y_VIA_HE
		if c.loai >= 2 and n.s > 1.6 and n.s < c.dai - 1.6 then
			yDich = c.y
		end
		n.y += math.clamp(yDich - n.y, -5 * d, 5 * d)
		n.pha += d * n.v * 1.55

		local lac = math.sin(n.pha) * math.min(n.v / 5, 1.35) * 0.52
		local dang: any = { lac = lac }
		if n.kieu == "TapTheDuc" and n.v > 2 then
			dang.cui = 0.1
			dang.tayT, dang.tayP = 0.9 - lac, 0.9 + lac
		elseif n.viec == "xem" then
			dang.tayP, dang.dau = Mau.TAY_XEM_MAY, math.sin(bay * 0.7 + n.pha) * 0.15
		end
		if n.hienO then
			dang.tayP = Mau.TAY_CAM_O
		end
		local khop = Mau.Dang(CFrame.new(n.p.X, n.y, n.p.Y) * CFrame.Angles(0, n.yaw, 0), n.co, dang)
		for _, ph in n.phan do
			table.insert(dsP, ph.p)
			table.insert(dsCF, if ph.o and not n.hienO then XUONG else khop[ph.khop] * ph.vt)
		end
	end
	if #dsP > 0 then
		workspace:BulkMoveTo(dsP, dsCF, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

RunService.Heartbeat:Connect(moiKhung)
task.spawn(function()
	task.wait(3) -- chờ nhà cửa tải xong quanh chỗ đứng
	local dem = 0
	while true do
		if dem % 6 == 0 then
			local cam = workspace.CurrentCamera
			if cam then
				napChan(cam.CFrame.Position)
			end
		end
		dem += 1
		capNhatCham()
		task.wait(0.5)
	end
end)
