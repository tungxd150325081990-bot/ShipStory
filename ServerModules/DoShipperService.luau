--!strict
-- DoShipperService (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 4.8 (#134, chủ dự án chốt 07/12)
-- Cửa hàng đồ shipper ở điểm 36 (số 27 Hàng Bông). Chỉ bán bằng tiền game. Mọi con số ở Shared/DoShipperChung.
--   • ⛑️ Mũ bảo hiểm: KHÔNG hao mòn. Người mới (và người chơi cũ) được tặng mũ trắng. Mũ màu 50.000đ / 150.000đ chỉ để đẹp.
--     Người chơi tự ĐỘI / THÁO (nút ⛑️, phím J): mất 0,8 giây, xe phải gần như đứng yên, không đang bê hàng.
--     Đội: mũ trên đầu (mọi người thấy). Không đội: mũ treo ở tay lái xe đang ở ngoài (đang lái hay đang đỗ).
--     Xuống xe thì mũ vẫn trên đầu. CSGT kiểm tra mũ ở bước 4.10 (đọc Attribute "DoiMu").
--   • 🥡 Túi giữ nhiệt (30 đơn): hàng 🔥 / 🧊 trễ tới 20% vẫn +5% — OrderService gọi Co / Dung.
--   • 🔗 Dây chằng (30 đơn): hàng 💥 có 4 vạch an toàn — OrderService gọi Co / Dung.
--   • 🧥 Bộ đồ đi mưa (10 trận mưa): trời mưa mà đang lái xe thì tự mặc (trừ 1 lượt mỗi trận); không có thì năng lượng
--     tụt nhanh hơn 10% (gắn NangLuong.HeSoThem).
--   • Trên xe: túi giữ nhiệt = thùng sau xe đổi sang vỏ bạc có viền đỏ; dây chằng = 2 dây cam quấn thùng (XeService.KhiDungXe).
-- Remote DoShipper (client → server): ("Mua", ma) · ("ChonMu", ma) · ("DoiMu")
--   Server → client (chỉ hiển thị): ("DaMua", { ten, con }) · ("Loi", chu) · ("Nhac", chu)
-- 5.6 Phần 5b (#154): mua được cả ở sạp đồ shipper trong chợ Đồng Xuân (khối ẩn Tag "DiemMuaCho" Kieu = "DoShipper",
--   cùng giá) → Remote Attribute "ViTriSapCho" (chuỗi JSON { {x, y, z}, … }) cho client vẽ nút.
-- Attribute: Remote "ViTriCuaHang" (Vector3 chỗ đứng mua) · Player "DoiMu" (bool), "MuDung" (mã màu), "DangDoiMu" (giờ server
--   xong đội / tháo), "DoShipper" (JSON { Mu = {…}, TuiNhiet, DayChang, AoMua }), "MacAoMua" (bool).

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ServerModules = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi")) :: any
local EconomyService = require(ServerModules:WaitForChild("EconomyService")) :: any
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard")) :: any
local XeService = require(ServerModules:WaitForChild("XeService")) :: any
local OrderService = require(ServerModules:WaitForChild("OrderService")) :: any
local NangLuong = require(ServerModules:WaitForChild("NangLuong")) :: any
local DS = require(Shared:WaitForChild("DoShipperChung") :: ModuleScript) :: any
local DiemKhu1 = require(Shared:WaitForChild("DiemKhu1") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any

local DoShipperService = {}

type TT = { dangDoi: boolean, aoTran: number?, khongAoTran: number?, nhac: { [string]: boolean } }
local tt: { [Player]: TT } = {}
local remote: RemoteEvent
local choDung: Vector3? = nil -- chỗ đứng mua (vòng vàng trước cửa hàng)
local sapCho: { Vector3 } = {} -- 5.6 Phần 5b: chỗ đứng mua ở các sạp đồ shipper trong chợ Đồng Xuân

local MAU_DAY = Color3.fromRGB(235, 125, 30)
local MAU_TUI = Color3.fromRGB(196, 200, 206)
local MAU_VIEN_TUI = Color3.fromRGB(200, 40, 40)
local MAU_AO_MUA = Color3.fromRGB(60, 125, 215)

local function gui(player: Player, loai: string, d: any)
	if player.Parent == Players then
		remote:FireClient(player, loai, d)
	end
end
local function tien(x: number): string
	return DonVi.DinhDangTien(x)
end
local function kcNgang(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- phần đồ shipper trong hồ sơ (hồ sơ cũ thiếu trường nào thì bù, luôn có mũ trắng)
local function doCua(player: Player): any
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not du then
		return nil
	end
	local d = du.DoShipper
	if typeof(d) ~= "table" then
		d = { Mu = {}, MuDung = DS.MU_TANG, DoiMu = false, TuiNhiet = 0, DayChang = 0, AoMua = 0 }
		du.DoShipper = d
	end
	if typeof(d.Mu) ~= "table" then
		d.Mu = {}
	end
	if not table.find(d.Mu, DS.MU_TANG) then
		table.insert(d.Mu, 1, DS.MU_TANG)
	end
	if not table.find(d.Mu, d.MuDung) then
		d.MuDung = DS.MU_TANG
	end
	d.DoiMu = d.DoiMu == true
	for _, k in { "TuiNhiet", "DayChang", "AoMua" } do
		if typeof(d[k]) ~= "number" or d[k] ~= d[k] then
			d[k] = 0
		end
	end
	return d
end

local function dayAttr(player: Player)
	local d = doCua(player)
	if not d or player.Parent ~= Players then
		return
	end
	player:SetAttribute("DoiMu", d.DoiMu)
	player:SetAttribute("MuDung", d.MuDung)
	player:SetAttribute("DoShipper", HttpService:JSONEncode({ Mu = d.Mu, TuiNhiet = d.TuiNhiet, DayChang = d.DayChang, AoMua = d.AoMua }))
end

-- ===================== KHỐI THÔ =====================
local function khoi(cha: Instance, ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = kt
	p.CFrame = cf
	p.Color = mau
	p.Material = vl or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = cha
	return p
end

-- gắn khối `p` theo khối `goc` với độ lệch `lech`: goc đang neo (xe đỗ / cảnh) thì neo luôn, không thì hàn vào goc
local function ganTheo(goc: BasePart, p: BasePart, lech: CFrame)
	p.CFrame = goc.CFrame * lech
	local mo = goc:FindFirstAncestorOfClass("Model")
	if not goc.Anchored and mo and mo.Parent == nil then
		-- xe vừa dựng, chưa hàn (XeService.KhiDungXe): để XeService tự hàn mọi khối theo người lái
		p.Anchored = false
		p.Massless = true
	elseif goc.Anchored then
		p.Anchored = true
	else
		p.Anchored = false
		p.Massless = true
		local w = Instance.new("Weld")
		w.Part0, w.Part1 = goc, p
		w.C0 = lech
		w.Parent = p
	end
end

-- ===================== MŨ BẢO HIỂM (khối thô giống mũ nửa đầu ngoài đời) =====================
-- Tính theo kích thước đầu (hx, hy, hz), gốc toạ độ = tâm đầu, mặt nhìn về −Z:
--   • vỏ: khối cầu dẹt TRÙM KÍN đỉnh, 2 bên tai và gáy; lùi về sau một chút để lộ mặt từ lông mày trở xuống;
--   • lưỡi trai ngắn phía trước;
--   • quai đeo: 2 dây đen từ 2 bên mũ chạy xuống cằm + dây ngang dưới cằm + khóa nhựa.
-- kieu: "dau" (đội trên đầu, quai cài dưới cằm) · "treo" (móc quai lên tay lái: 2 dây chụm lại ở điểm treo, cách tâm mũ L
--   theo −Y của mũ) · "ke" (bày trên kệ: quai buông thõng).
local MAU_QUAI = Color3.fromRGB(26, 26, 28)

type KhoiMu = { ten: string, kt: Vector3, off: CFrame, mau: Color3, cau: boolean? }

-- danh sách khối của mũ, toạ độ so với tâm đầu
local function khoiMu(ma: string, h: Vector3, kieu: string): ({ KhoiMu }, number)
	local m = DS.LayMu(ma) or DS.LayMu(DS.MU_TANG)
	local hx, hy, hz = h.X, h.Y, h.Z
	local ds: { KhoiMu } = {}
	-- vỏ: to hơn đầu (trùm kín tóc, đỉnh, 2 bên tai, gáy), lùi về sau một chút để mép trước không che mắt
	local vo = Vector3.new(hx * 1.42, hy * 1.1, hz * 1.36)
	table.insert(ds, { ten = "Vo", kt = vo, off = CFrame.new(0, hy * 0.3, hz * 0.16), mau = m.mau, cau = true })
	-- phần trán: trùm phía trước tới ngang lông mày (mắt, mũi, miệng vẫn lộ ra)
	table.insert(ds, { ten = "Tran", kt = Vector3.new(hx * 1.38, hy * 0.46, hz * 0.9), off = CFrame.new(0, hy * 0.48, -hz * 0.18), mau = m.mau, cau = true })
	-- lưỡi trai ngắn phía trước, chúc xuống nhẹ
	table.insert(ds, { ten = "LuoiTrai", kt = Vector3.new(hx * 0.8, 0.07, hz * 0.34),
		off = CFrame.new(0, hy * 0.35, -hz * 0.66) * CFrame.Angles(math.rad(-14), 0, 0), mau = m.mau })
	-- quai đeo
	local function day(ten: string, a: Vector3, b: Vector3)
		local giua = (a + b) / 2
		local dai = (b - a).Magnitude
		table.insert(ds, { ten = ten, kt = Vector3.new(0.07, 0.09, dai), off = CFrame.lookAt(giua, b), mau = MAU_QUAI })
	end
	local goc = { Vector3.new(-hx * 0.6, hy * 0.02, -hz * 0.02), Vector3.new(hx * 0.6, hy * 0.02, -hz * 0.02) } -- chân quai 2 bên mũ
	local L = 0
	if kieu == "dau" then
		-- quai ôm má, cài dưới cằm (nhìn thẳng mặt vẫn thấy 2 dây)
		local cam = { Vector3.new(-hx * 0.36, -hy * 0.54, -hz * 0.34), Vector3.new(hx * 0.36, -hy * 0.54, -hz * 0.34) }
		day("QuaiTrai", goc[1], cam[1])
		day("QuaiPhai", goc[2], cam[2])
		day("QuaiCam", cam[1], cam[2])
		table.insert(ds, { ten = "Khoa", kt = Vector3.new(0.18, 0.12, 0.1), off = CFrame.new(hx * 0.14, -hy * 0.54, -hz * 0.36), mau = Color3.fromRGB(60, 60, 64) })
	elseif kieu == "treo" then
		L = hy * 0.72
		local diem = Vector3.new(0, -L, 0)
		day("QuaiTrai", goc[1], diem)
		day("QuaiPhai", goc[2], diem)
		table.insert(ds, { ten = "Khoa", kt = Vector3.new(0.18, 0.12, 0.1), off = CFrame.new(0, -L * 0.82, 0), mau = Color3.fromRGB(60, 60, 64) })
	else
		day("QuaiTrai", goc[1], goc[1] + Vector3.new(0.05, -hy * 0.5, -hz * 0.05))
		day("QuaiPhai", goc[2], goc[2] + Vector3.new(-0.05, -hy * 0.5, -hz * 0.05))
	end
	return ds, L
end

-- dựng mũ. `cfTam` = vị trí "tâm đầu" của mũ trong thế giới. neo = true: neo hết tại chỗ (xe đỗ, kệ);
-- false: khối "Vo" hàn vào `ganVao`, các khối khác hàn vào "Vo". Trả về Model.
local function taoMu(cha: Instance, ten: string, ma: string, h: Vector3, kieu: string, cfTam: CFrame, neo: boolean, ganVao: BasePart?): Model
	local m = DS.LayMu(ma) or DS.LayMu(DS.MU_TANG)
	local ds = khoiMu(ma, h, kieu)
	local mo = Instance.new("Model")
	mo.Name = ten
	local vo: BasePart? = nil
	for _, k in ds do
		local p = Instance.new("Part")
		p.Name = k.ten
		p.Size = k.kt
		p.Color = k.mau
		p.Material = Enum.Material.SmoothPlastic
		p.Reflectance = if m.bong and k.mau == m.mau then 0.12 else 0
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Massless = true
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if k.cau then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		end
		p.CFrame = cfTam * k.off
		p.Anchored = neo
		p.Parent = mo
		if k.ten == "Vo" then
			vo = p
		end
	end
	if not neo and vo then
		local v = vo :: BasePart
		if ganVao then
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = ganVao, v
			w.C0 = ganVao.CFrame:ToObjectSpace(v.CFrame)
			w.Parent = v
		end
		for _, p in mo:GetChildren() do
			if p:IsA("BasePart") and p ~= v then
				local w = Instance.new("Weld")
				w.Part0, w.Part1 = v, p
				w.C0 = v.CFrame:ToObjectSpace(p.CFrame)
				w.Parent = p
			end
		end
	end
	mo.PrimaryPart = vo
	mo.Parent = cha
	return mo
end

-- ===================== MŨ: TRÊN ĐẦU HOẶC TREO Ở TAY LÁI =====================
-- đội mũ thì giấu tóc / mũ của avatar (để mũ bảo hiểm trùm gọn), tháo thì hiện lại như cũ
local function anToc(nv: Instance, an: boolean)
	for _, a in nv:GetChildren() do
		if a:IsA("Accessory") and (a.AccessoryType == Enum.AccessoryType.Hair or a.AccessoryType == Enum.AccessoryType.Hat) then
			local h = a:FindFirstChild("Handle")
			if h and h:IsA("BasePart") then
				if an then
					if h:GetAttribute("DS_TrongSuot") == nil then
						h:SetAttribute("DS_TrongSuot", h.Transparency)
					end
					h.Transparency = 1
				else
					local cu = h:GetAttribute("DS_TrongSuot")
					if typeof(cu) == "number" then
						h.Transparency = cu
						h:SetAttribute("DS_TrongSuot", nil)
					end
				end
			end
		end
	end
end

local function boMu(nv: Instance?)
	if not nv then
		return
	end
	for _, c in nv:GetDescendants() do
		if c.Name == "MuBaoHiem" or c.Name == "DS_MuTreo" then
			c:Destroy()
		end
	end
end

local KICH_MU_TREO = Vector3.new(0.95, 0.95, 0.95) -- mũ treo xe: vừa với khung xe khối thô

local function capNhatMu(player: Player)
	local d = doCua(player)
	local nv = player.Character
	local mo = XeService.MoHinhXe(player)
	boMu(nv)
	if mo then
		local cu = mo:FindFirstChild("DS_MuTreo")
		if cu then
			cu:Destroy()
		end
	end
	if nv then
		anToc(nv, d ~= nil and d.DoiMu)
	end
	if not d then
		return
	end
	if d.DoiMu then
		local dau = nv and nv:FindFirstChild("Head")
		if dau and dau:IsA("BasePart") then
			taoMu(nv :: Model, "MuBaoHiem", d.MuDung, dau.Size, "dau", dau.CFrame, false, dau)
		end
	elseif mo then
		-- móc quai lên đầu tay lái bên phải: mũ lủng lẳng dưới tay lái, đỉnh mũ chúc xuống, nghiêng ra ngoài
		-- cho khỏi chạm bánh trước (như ngoài đời móc mũ vào gương / tay lái)
		local tayLai = mo:FindFirstChild("TayLai")
		if tayLai and tayLai:IsA("BasePart") then
			local _, L = khoiMu(d.MuDung, KICH_MU_TREO, "treo")
			local diemTreo = tayLai.CFrame * CFrame.new(tayLai.Size.X / 2 - 0.12, 0, 0)
			-- (0, −L, 0) trong hệ mũ là điểm chụm quai → đặt đúng vào điểm treo; xoay π quanh trục Z cho đỉnh mũ chúc
			-- xuống, rồi đung đưa 32° ra phía ngoài xe (+X của tay lái là bên phải xe)
			local cfTam = diemTreo * CFrame.Angles(0, 0, math.rad(32)) * CFrame.Angles(math.rad(10), math.rad(90), math.pi) * CFrame.new(0, L, 0)
			taoMu(mo, "DS_MuTreo", d.MuDung, KICH_MU_TREO, "treo", cfTam, tayLai.Anchored, tayLai)
		end
	end
end

-- ===================== TRANG TRÍ THÙNG XE (túi giữ nhiệt, dây chằng) =====================
local function trangTriXe(player: Player, mo: Model)
	local d = doCua(player)
	for _, c in mo:GetChildren() do
		if string.sub(c.Name, 1, 3) == "DS_" and c.Name ~= "DS_MuTreo" then
			c:Destroy()
		end
	end
	local thung = mo:FindFirstChild("ThungHang")
	if not (d and thung and thung:IsA("BasePart")) then
		return
	end
	if thung:GetAttribute("MauGoc") == nil then
		thung:SetAttribute("MauGoc", thung.Color)
	end
	local co = thung.Size
	if d.TuiNhiet > 0 then
		thung.Color = MAU_TUI
		thung.Material = Enum.Material.Foil
		local vien = khoi(mo, "DS_VienTui", Vector3.new(co.X + 0.04, 0.16, co.Z + 0.04), thung.CFrame, MAU_VIEN_TUI)
		ganTheo(thung, vien, CFrame.new(0, co.Y * 0.28, 0))
	else
		local goc = thung:GetAttribute("MauGoc")
		if typeof(goc) == "Color3" then
			thung.Color = goc
		end
		thung.Material = Enum.Material.SmoothPlastic
	end
	if d.DayChang > 0 then
		for i, z in { -0.28, 0.28 } do
			local day = khoi(mo, "DS_DayChang" .. i, Vector3.new(co.X + 0.08, co.Y + 0.08, 0.14), thung.CFrame, MAU_DAY)
			ganTheo(thung, day, CFrame.new(0, 0, co.Z * z))
		end
	end
end

-- xe đang ở ngoài: vẽ lại theo đồ hiện có (vừa mua, vừa hết lượt)
local function capNhatXe(player: Player)
	local mo = XeService.MoHinhXe(player)
	if mo then
		trangTriXe(player, mo)
	end
end

-- ===================== ÁO MƯA TRÊN NGƯỜI =====================
local function datAoMua(player: Player, mac: boolean)
	local nv = player.Character
	if not nv then
		return
	end
	local cu = nv:FindFirstChild("DS_AoMua")
	if mac == (cu ~= nil) then
		return
	end
	if cu then
		cu:Destroy()
	end
	player:SetAttribute("MacAoMua", mac)
	if not mac then
		return
	end
	local than = nv:FindFirstChild("UpperTorso") or nv:FindFirstChild("Torso")
	if not (than and than:IsA("BasePart")) then
		return
	end
	local f = Instance.new("Model")
	f.Name = "DS_AoMua"
	local s = than.Size
	local ao = khoi(f, "Ao", Vector3.new(s.X * 1.35, s.Y * 1.2, s.Z * 1.55), than.CFrame, MAU_AO_MUA)
	ao.Transparency = 0.25
	ganTheo(than, ao, CFrame.new(0, -s.Y * 0.08, 0))
	-- vạt áo trùm xuống phía trước (như áo mưa cánh dơi của shipper)
	local vat = khoi(f, "Vat", Vector3.new(s.X * 1.45, s.Y * 0.9, 0.12), than.CFrame, MAU_AO_MUA)
	vat.Transparency = 0.3
	ganTheo(than, vat, CFrame.new(0, -s.Y * 0.85, -s.Z * 0.75) * CFrame.Angles(math.rad(12), 0, 0))
	-- mũ trùm
	local mu = khoi(f, "MuTrum", Vector3.new(s.X * 0.8, 0.5, s.Z * 1.4), than.CFrame, MAU_AO_MUA)
	mu.Transparency = 0.3
	ganTheo(than, mu, CFrame.new(0, s.Y * 0.62, s.Z * 0.25))
	for _, c in f:GetDescendants() do
		if c:IsA("BasePart") then
			c.Massless = true
		end
	end
	f.Parent = nv
end

-- ===================== MUA / CHỌN / ĐỘI MŨ =====================
local function nhacSapHet(player: Player, ma: string, con: number)
	local s = tt[player]
	local dd = DS.LayDo(ma)
	if not (s and dd) then
		return
	end
	if con == 0 then
		gui(player, "Nhac", string.format("%s đã hết · mua thêm ở cửa hàng đồ shipper số 27 Hàng Bông hoặc chợ Đồng Xuân", dd.ten))
	elseif con <= DS.NHAC_SAP_HET and not s.nhac[ma] then
		s.nhac[ma] = true
		gui(player, "Nhac", string.format("%s sắp hết · còn %d %s", dd.ten, con, dd.donVi))
	end
end

local function ganCuaHang(player: Player): boolean
	local nv = player.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	if not (h and h:IsA("BasePart")) then
		return false
	end
	local p = choDung
	if p ~= nil and kcNgang(h.Position, p) <= DS.KC_CUA_HANG + 3 then
		return true
	end
	for _, q in sapCho do -- 5.6 Phần 5b: sạp trong chợ (cùng tầng)
		if kcNgang(h.Position, q) <= 10 and math.abs(h.Position.Y - q.Y) < 8 then
			return true
		end
	end
	return false
end

local function mua(player: Player, ma: any)
	if not RemoteGuard.LaChuoi(ma, 20) then
		return
	end
	local d = doCua(player)
	if not d then
		return
	end
	if not ganCuaHang(player) then
		return gui(player, "Loi", "Tới cửa hàng đồ shipper (số 27 Hàng Bông) hoặc sạp đồ shipper ở chợ Đồng Xuân để mua nhé")
	end
	local mu = DS.LayMu(ma)
	if mu then
		if table.find(d.Mu, mu.ma) then
			return gui(player, "Loi", "Cháu có " .. mu.ten .. " rồi · chọn đội mũ này ở bảng nhé")
		end
		if mu.gia <= 0 then
			return
		end
		if not EconomyService.TruTien(player, mu.gia, "DoShipper") then
			return gui(player, "Loi", "Chưa đủ " .. tien(mu.gia))
		end
		table.insert(d.Mu, mu.ma)
		d.MuDung = mu.ma
		capNhatMu(player)
		dayAttr(player)
		DuLieuNguoiChoi.LuuNgay(player)
		return gui(player, "DaMua", { ten = "⛑️ " .. mu.ten, mu = true, doi = d.DoiMu })
	end
	local dd = DS.LayDo(ma)
	if not dd then
		return
	end
	local con = d[dd.ma]
	if con + dd.luot > dd.luot * DS.BO_TOI_DA then
		return gui(player, "Loi", string.format("%s còn %d %s · dùng bớt rồi mua thêm nhé", dd.ten, con, dd.donVi))
	end
	if not EconomyService.TruTien(player, dd.gia, "DoShipper") then
		return gui(player, "Loi", "Chưa đủ " .. tien(dd.gia))
	end
	d[dd.ma] = con + dd.luot
	local s = tt[player]
	if s then
		s.nhac[dd.ma] = nil
		-- đang mưa mà trận này chưa có áo: mua xong thì mặc luôn ở lần kiểm tra sau
		if dd.ma == "AoMua" then
			s.khongAoTran = nil
		end
	end
	dayAttr(player)
	capNhatXe(player)
	DuLieuNguoiChoi.LuuNgay(player)
	gui(player, "DaMua", { ten = dd.ten, con = d[dd.ma], donVi = dd.donVi })
end

local function chonMu(player: Player, ma: any)
	local d = doCua(player)
	if not d or not RemoteGuard.LaChuoi(ma, 20) or not table.find(d.Mu, ma) then
		return
	end
	d.MuDung = ma
	capNhatMu(player)
	dayAttr(player)
end

local function doiMu(player: Player)
	local d = doCua(player)
	local s = tt[player]
	if not (d and s) or s.dangDoi then
		return
	end
	local nv = player.Character
	if not nv or not nv:FindFirstChild("Head") then
		return
	end
	if nv:FindFirstChild("HangTrenTay") then
		return gui(player, "Loi", "Đang bê hàng · giao xong rồi hãy đội / tháo mũ")
	end
	if XeService.TocDo(player) > DS.TOC_DOI_MU then
		return gui(player, "Loi", "Dừng xe rồi hãy " .. (if d.DoiMu then "tháo" else "đội") .. " mũ")
	end
	s.dangDoi = true
	player:SetAttribute("DangDoiMu", workspace:GetServerTimeNow() + DS.GIAY_DOI_MU)
	task.delay(DS.GIAY_DOI_MU, function()
		s.dangDoi = false
		if player.Parent ~= Players then
			return
		end
		player:SetAttribute("DangDoiMu", nil)
		d.DoiMu = not d.DoiMu
		capNhatMu(player)
		dayAttr(player)
	end)
end

-- ===================== CỬA HÀNG (khối thô, dựng lúc mở server) =====================
local thamSoDat = RaycastParams.new()
thamSoDat.FilterType = Enum.RaycastFilterType.Include
local function matDat(x: number, z: number): number
	local kq = workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -100, 0), thamSoDat)
	return if kq then kq.Position.Y else 4
end

local function nhanNoi(p: BasePart, chu: string, cao: number)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Nhan"
	bb.Size = UDim2.fromOffset(250, 40)
	bb.StudsOffset = Vector3.new(0, cao, 0)
	bb.MaxDistance = 90
	bb.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
	t.BackgroundTransparency = 0.25
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Text = chu
	t.Parent = bb
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(0, 10)
	bo.Parent = t
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 4), UDim.new(0, 4)
	dem.Parent = t
	bb.Parent = p
end

-- cô bán hàng (khối thô, chân chạm đất tại goc, nhìn theo LookVector)
local function coBanHang(cha: Instance, goc: CFrame)
	local m = Instance.new("Model")
	m.Name = "CoBanDo"
	local ao = Color3.fromRGB(40, 150, 140)
	khoi(m, "Chan", Vector3.new(1.7, 2.2, 0.9), goc * CFrame.new(0, 1.1, 0), Color3.fromRGB(50, 50, 70))
	khoi(m, "Than", Vector3.new(1.9, 2.2, 1), goc * CFrame.new(0, 3.3, 0), ao)
	khoi(m, "TayTrai", Vector3.new(0.7, 2, 0.7), goc * CFrame.new(-1.3, 3.3, 0), ao)
	khoi(m, "TayPhai", Vector3.new(0.7, 2, 0.7), goc * CFrame.new(1.3, 3.3, 0), ao)
	khoi(m, "Dau", Vector3.new(1.25, 1.25, 1.25), goc * CFrame.new(0, 5.0, 0), Color3.fromRGB(234, 196, 160))
	khoi(m, "Toc", Vector3.new(1.32, 0.9, 1.32), goc * CFrame.new(0, 5.35, 0.12), Color3.fromRGB(30, 24, 22))
	m.Parent = cha
end

local function dungCuaHang()
	local d = DiemKhu1.diem[DS.DIEM]
	local khu = workspace:FindFirstChild("Khu1")
	if not (d and khu) then
		warn("[DoShipper] không thấy điểm " .. DS.DIEM)
		return
	end
	local ds = {}
	for _, ten in { "Duong", "ViaHe", "BoVia", "NenLot" } do
		local f = khu:FindFirstChild(ten)
		if f then
			table.insert(ds, f)
		end
	end
	thamSoDat.FilterDescendantsInstances = ds
	local p0 = Vector3.new(d[6], 0, d[7]) -- mặt tiền
	local h = Vector3.new(d[8], 0, d[9]) -- từ nhà ra phố
	h = if h.Magnitude > 0.01 then h.Unit else Vector3.new(0, 0, 1)
	local t = Vector3.new(-h.Z, 0, h.X) -- dọc phố
	local function tai(ra: number, doc: number, cao: number): Vector3
		local q = p0 + h * ra + t * doc
		return Vector3.new(q.X, matDat(q.X, q.Z) + cao, q.Z)
	end
	local function huongPho(q: Vector3): CFrame
		return CFrame.lookAt(q, q + h)
	end
	local cu = khu:FindFirstChild("CuaHangDoShipper")
	if cu then
		cu:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "CuaHangDoShipper"
	-- mái hiên vải đỏ từ mặt nhà vươn ra
	local mai = khoi(f, "MaiHien", Vector3.new(15, 0.15, 3.8), huongPho(tai(1.9, 0, 7.4)) * CFrame.Angles(math.rad(-10), 0, 0),
		Color3.fromRGB(200, 50, 45), Enum.Material.Fabric)
	mai.CastShadow = true
	-- quầy hàng sát cửa, quay ra phố; trên quầy: chồng túi giữ nhiệt, cuộn dây chằng
	local quay = khoi(f, "Quay", Vector3.new(6, 3, 1.5), huongPho(tai(2.2, 0, 1.5)), Color3.fromRGB(130, 96, 62), Enum.Material.Wood)
	quay.CanCollide, quay.CanQuery = true, true
	khoi(f, "MatQuay", Vector3.new(6.3, 0.2, 1.8), quay.CFrame * CFrame.new(0, 1.6, 0), Color3.fromRGB(232, 228, 218))
	for i = 0, 2 do
		local tui = khoi(f, "TuiGiuNhiet", Vector3.new(1.4, 1.1, 1.2), quay.CFrame * CFrame.new(-1.8, 2.25 + i * 1.12, 0), MAU_TUI, Enum.Material.Foil)
		khoi(f, "VienTui", Vector3.new(1.44, 0.14, 1.24), tui.CFrame * CFrame.new(0, 0.3, 0), MAU_VIEN_TUI)
	end
	for i = 0, 1 do
		local cuon = khoi(f, "CuonDay", Vector3.new(0.5, 0.9, 0.9), quay.CFrame * CFrame.new(1.4 + i * 1.0, 2.15, 0), MAU_DAY)
		cuon.Shape = Enum.PartType.Cylinder
	end
	coBanHang(f, huongPho(tai(0.8, 0, 0)))
	-- kệ mũ bảo hiểm bên phải cửa: 2 tầng bày đủ màu
	local ke = huongPho(tai(1.6, 5.2, 0))
	for tang = 0, 1 do
		khoi(f, "KeTang", Vector3.new(4.4, 0.15, 1.4), ke * CFrame.new(0, 1.6 + tang * 1.6, 0), Color3.fromRGB(110, 110, 116), Enum.Material.Metal)
	end
	for _, x in { -2.1, 2.1 } do
		khoi(f, "CotKe", Vector3.new(0.15, 3.4, 0.15), ke * CFrame.new(x, 1.7, 0), Color3.fromRGB(90, 90, 96), Enum.Material.Metal)
	end
	for i, m in DS.MU do
		local tang = if i <= 4 then 0 else 1
		local cot = if i <= 4 then i - 1 else i - 5
		-- mũ nhỏ hơn đầu người một chút, quay mặt ra phố, quai buông thõng
		local h = Vector3.new(0.85, 0.85, 0.85)
		taoMu(f, "MuBay", m.ma, h, "ke", ke * CFrame.new(-1.5 + cot * 1.0, 1.9 + tang * 1.6, 0) * CFrame.Angles(0, math.rad(180), 0), true, nil)
	end
	-- giá treo bộ đồ đi mưa bên trái cửa
	local gia = huongPho(tai(1.4, -5.2, 0))
	khoi(f, "CotTreo", Vector3.new(0.15, 4.6, 0.15), gia * CFrame.new(0, 2.3, 0), Color3.fromRGB(90, 90, 96), Enum.Material.Metal)
	khoi(f, "ThanhTreo", Vector3.new(3.2, 0.12, 0.12), gia * CFrame.new(0, 4.5, 0), Color3.fromRGB(90, 90, 96), Enum.Material.Metal)
	for i, mau in { MAU_AO_MUA, Color3.fromRGB(240, 196, 40), Color3.fromRGB(70, 160, 90) } do
		local ao = khoi(f, "AoMuaTreo", Vector3.new(0.9, 2.6, 0.25), gia * CFrame.new(-1.1 + (i - 1) * 1.1, 3.1, 0), mau)
		ao.Transparency = 0.15
	end
	-- 3 bóng đèn treo dưới mái hiên (trên kệ mũ, quầy, giá áo mưa) + vũng sáng trên vỉa hè. Dùng chung Tag "DenSap" /
	-- "VungDenSap" với sạp chợ, quán trà đá → máy người chơi tự bật lúc chạng vạng tới 06:10 sáng hoặc khi mưa (Client/GiaoThong)
	for _, doc in { -4.6, 0, 4.6 } do
		local tren = tai(2.6, doc, 7.05)
		khoi(f, "DayDen", Vector3.new(0.06, 0.6, 0.06), CFrame.new(tren - Vector3.new(0, 0.3, 0)), Color3.fromRGB(25, 25, 25))
		local bong = khoi(f, "BongDen", Vector3.new(0.5, 0.6, 0.5), CFrame.new(tren - Vector3.new(0, 0.9, 0)), Color3.fromRGB(200, 195, 170))
		bong.Shape = Enum.PartType.Ball
		CollectionService:AddTag(bong, "DenSap")
		local vung = khoi(f, "VungSang", Vector3.new(0.05, 7.5, 7.5), CFrame.new(tai(2.6, doc, 0.08)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 205, 130), Enum.Material.Neon)
		vung.Shape = Enum.PartType.Cylinder
		vung.Transparency = 1
		CollectionService:AddTag(vung, "VungDenSap")
	end
	nhanNoi(quay, "⛑️ Đồ shipper · mũ, túi giữ nhiệt, áo mưa", 6.5)
	f.Parent = khu
	-- chỗ đứng mua: vòng vàng có sẵn của điểm 36 (không có thì ngay trước quầy)
	local dcn = khu:FindFirstChild("DiemChucNang")
	local diem = dcn and dcn:FindFirstChild("Diem" .. DS.DIEM, true)
	local vong = diem and diem:FindFirstChild("VongDung")
	choDung = if vong and vong:IsA("BasePart") then vong.Position else tai(5, 0, 0)
end

-- ===================== VÒNG KIỂM TRA (áo mưa) =====================
local function vong()
	local dangMua = DongHo.DangMua()
	local tran = workspace:GetAttribute("MuaTu")
	local maTran = if typeof(tran) == "number" then tran else 0
	for player, s in tt do
		local d = doCua(player)
		if not d then
			continue
		end
		if dangMua and XeService.DangLai(player) and XeService.MoHinhXe(player) ~= nil
			and s.aoTran ~= maTran and s.khongAoTran ~= maTran then
			if d.AoMua > 0 then
				d.AoMua -= 1
				s.aoTran = maTran
				dayAttr(player)
				gui(player, "Nhac", string.format("🧥 Trời mưa · đã mặc bộ đồ đi mưa (còn %d trận)", d.AoMua))
				nhacSapHet(player, "AoMua", d.AoMua)
			else
				s.khongAoTran = maTran
				gui(player, "Nhac", "🌧️ Không có bộ đồ đi mưa · năng lượng tụt nhanh hơn 10% · mua ở số 27 Hàng Bông")
			end
		end
		datAoMua(player, dangMua and s.aoTran == maTran)
	end
end

-- ===================== KHỞI ĐỘNG =====================
-- Sửa 11/12 (soát lại): giữ kết nối CharacterAdded theo người để Disconnect khi rời
local ketNoiNhanVat: { [Player]: RBXScriptConnection } = {}
local function vao(player: Player)
	task.spawn(function()
		if not DuLieuNguoiChoi.ChoSanSang(player, 90) then
			return
		end
		tt[player] = { dangDoi = false, aoTran = nil, khongAoTran = nil, nhac = {} }
		doCua(player)
		dayAttr(player)
		capNhatMu(player)
	end)
	local cu = ketNoiNhanVat[player]
	if cu then
		cu:Disconnect()
	end
	ketNoiNhanVat[player] = player.CharacterAdded:Connect(function()
		task.wait(0.5) -- chờ nhân vật dựng xong đầu
		if tt[player] then
			capNhatMu(player)
		end
	end)
end

function DoShipperService.BatDau()
	local Remotes = ReplicatedStorage:WaitForChild("Remotes")
	local r = Remotes:FindFirstChild("DoShipper") :: RemoteEvent?
	if not r then
		local moi = Instance.new("RemoteEvent")
		moi.Name = "DoShipper"
		moi.Parent = Remotes
		r = moi
	end
	remote = r :: RemoteEvent
	dungCuaHang()
	if choDung then
		remote:SetAttribute("ViTriCuaHang", choDung)
	end
	-- 5.6 Phần 5b: sạp đồ shipper trong chợ Đồng Xuân
	local dsSap = {}
	for _, p in CollectionService:GetTagged("DiemMuaCho") do
		if p:IsA("BasePart") and p:GetAttribute("Kieu") == "DoShipper" and p:IsDescendantOf(workspace) then
			table.insert(sapCho, p.Position)
			table.insert(dsSap, { math.floor(p.Position.X * 10) / 10, math.floor(p.Position.Y * 10) / 10, math.floor(p.Position.Z * 10) / 10 })
		end
	end
	remote:SetAttribute("ViTriSapCho", HttpService:JSONEncode(dsSap))
	RemoteGuard.KetNoi(remote, { ten = "DoShipper", soLan = 8, trongGiay = 4 }, function(player: Player, lenh: any, a: any)
		if lenh == "Mua" then
			RemoteGuard.ChayCoKhoa(player, "DoShipper", function()
				mua(player, a)
			end)
		elseif lenh == "ChonMu" then
			chonMu(player, a)
		elseif lenh == "DoiMu" then
			doiMu(player)
		end
	end)
	-- xe vừa dựng (lên xe / lấy xe): trang trí thùng + treo mũ nếu đang không đội
	XeService.KhiDungXe = function(player: Player, mo: Model)
		trangTriXe(player, mo)
		local d = doCua(player)
		if d and not d.DoiMu then
			task.defer(capNhatMu, player) -- chờ XeService hàn xong mới treo mũ theo tay lái
		end
	end
	-- xe được đặt ra đường mà không qua lên xe ("🛵 Lấy xe", "Dắt xe lại gần", xuống xe): trang trí + treo mũ lại
	task.spawn(function()
		local thuMuc = workspace:WaitForChild("XeDo", 60)
		if not thuMuc then
			return
		end
		thuMuc.ChildAdded:Connect(function(mo: Instance)
			task.defer(function()
				local uid = mo:GetAttribute("ChuXe")
				local player = if typeof(uid) == "number" then Players:GetPlayerByUserId(uid) else nil
				if player and mo:IsA("Model") and mo.Parent and tt[player] then
					trangTriXe(player, mo)
					capNhatMu(player)
				end
			end)
		end)
	end)
	-- OrderService hỏi / trừ lượt túi giữ nhiệt, dây chằng
	OrderService.DoShipper = {
		Co = function(player: Player, ma: string): boolean
			local d = doCua(player)
			return d ~= nil and (d[ma] or 0) > 0
		end,
		Dung = function(player: Player, ma: string)
			local d = doCua(player)
			if not d or (d[ma] or 0) <= 0 then
				return
			end
			d[ma] -= 1
			dayAttr(player)
			nhacSapHet(player, ma, d[ma])
			if d[ma] == 0 then
				capNhatXe(player)
			end
		end,
	}
	-- mưa mà đang lái không mặc áo mưa → năng lượng tụt nhanh hơn 10%
	NangLuong.HeSoThem = function(player: Player): number
		local s = tt[player]
		if not s or not DongHo.DangMua() then
			return 1
		end
		local tran = workspace:GetAttribute("MuaTu")
		return if s.aoTran == (if typeof(tran) == "number" then tran else 0) then 1 else DS.MUA_TUT_THEM
	end
	Players.PlayerAdded:Connect(vao)
	for _, player in Players:GetPlayers() do
		vao(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		tt[player] = nil
		local kn = ketNoiNhanVat[player] -- Sửa 11/12 (soát lại): ngắt kết nối CharacterAdded
		if kn then
			kn:Disconnect()
			ketNoiNhanVat[player] = nil
		end
	end)
	local tich = 0
	RunService.Heartbeat:Connect(function(dt: number)
		tich += dt
		if tich >= 1 then
			tich = 0
			vong()
		end
	end)
	-- CHỈ TRONG STUDIO: _DoShipper:Invoke("Dat", userId, ma, so) đặt số lượt · ("Xem", userId)
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_DoShipper"
		bf.OnInvoke = function(lenh: string, uid: number, ma: string?, so: number?)
			local player = Players:GetPlayerByUserId(uid)
			local d = player and doCua(player)
			if not (player and d) then
				return "không thấy người chơi"
			end
			if lenh == "Dat" and ma and typeof(so) == "number" and d[ma] ~= nil then
				d[ma] = so
				dayAttr(player)
				capNhatXe(player)
			end
			return HttpService:JSONEncode(d)
		end
		bf.Parent = game:GetService("ServerStorage")
	end
	print(string.format("[DoShipper] cửa hàng đồ shipper %s", if choDung then "đã dựng" else "CHƯA dựng"))
end

return DoShipperService
