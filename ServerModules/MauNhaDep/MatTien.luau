--!strict
-- MatTien (ModuleScript, ServerStorage/ServerModules/MauNhaDep) — CÔNG CỤ DỰNG: mặt tiền đẹp cho nhà ống phố cổ (làm thử Hàng Bạc 26/12)
-- Giữ nguyên thân nhà + tầng 1 cửa hàng của MauNha (va chạm, tia dò, chủ quán, cửa cuốn đêm không đổi); chỉ thay đồ gắn tầng trên + mái
-- bằng khối lưới nhân bản từ ServerStorage/ChiTietNha (nạp bằng DungChiTietNha), tường dùng vật liệu "TuongVoiCu" + vết mưa.
-- Mỗi mẫu nhà là 1 máy dựng riêng (NhaCoDep, Nha3TangDep…) gọi vào M.dung(params, cha, kieu).
-- Toạ độ như MauNhaChung: gốc ở tâm khối, mặt tiền z = −D/2 nhìn ra −Z. Chọn kiểu theo Hat (mã nhà) nên dựng lại ra y hệt.
-- Đồ gắn thêm: không va chạm, không bị tia dò. Đơn vị studs (1 stud = 0,28 m).

local ServerStorage = game:GetService("ServerStorage")

local M = {}

local VET = { "rbxassetid://75868155014666", "rbxassetid://89199870090944", "rbxassetid://82362884589930" } -- 1, 2: vết mưa + vữa bong · 3: chỉ vết mưa (trong suốt)
local HOI = "rbxassetid://115010662558016" -- tường hồi: vữa xi măng trần loang nước
local VAT_LIEU_TUONG = "TuongVoiCu"

local BE_RONG = { 8, 11, 15, 20, 26 } -- các cỡ có sẵn của ban công, mái, bạt; lấy cỡ gần nhất rồi co giãn nhẹ
local MAU_CUA = { -- màu sơn cửa chớp hay gặp ở phố cổ
	Color3.fromRGB(58, 106, 80), Color3.fromRGB(58, 106, 80), Color3.fromRGB(44, 80, 66), Color3.fromRGB(78, 112, 126),
	Color3.fromRGB(112, 72, 44), Color3.fromRGB(150, 128, 92),
}
local MAU_NHOM = { Color3.fromRGB(226, 226, 220), Color3.fromRGB(98, 66, 44), Color3.fromRGB(150, 152, 154) }
local MAU_BAT = { Color3.fromRGB(168, 52, 44), Color3.fromRGB(40, 88, 140), Color3.fromRGB(44, 110, 72), Color3.fromRGB(196, 116, 36) }
local MAU_TON = { Color3.fromRGB(84, 112, 132), Color3.fromRGB(138, 74, 56), Color3.fromRGB(136, 138, 136) }
local TRANG = Color3.fromRGB(232, 228, 216)

type De = { x0: number, x1: number, cao: number } -- đoạn mặt tiền bị khối nhà bên cạnh đè, tới độ cao "cao" (khung nhà)
type Nha = { C: any, k: any, ng: Random, kho: Instance, cua: string, mauCua: Color3, hoaSat: string }

-- Bản đồ có nhiều khối nhà chồng nhau: ThuMatTien ghi các đoạn bị đè vào thuộc tính BiDe = "x0,x1,cao;…"
local function docBiDe(s: any): { De }
	local ds: { De } = {}
	for a, b, c in string.gmatch(tostring(s or ""), "([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)") do
		table.insert(ds, { x0 = tonumber(a) :: number, x1 = tonumber(b) :: number, cao = tonumber(c) :: number })
	end
	return ds
end

-- Khung con chỉ gồm khoảng mặt tiền còn trống dài nhất ở độ cao y (nil = bị đè gần hết, khỏi gắn gì)
local function khoangTrong(C: any, k: any, de: { De }, y: number): any
	local a, b = -k.W / 2, k.W / 2
	local ra, rb = a, a
	local dau = a
	local x = a
	while x <= b + 0.001 do
		local biDe = false
		for _, d in de do
			if d.cao > y and x > d.x0 and x < d.x1 then
				biDe = true
				break
			end
		end
		if biDe then
			dau = x + 0.25
		elseif x - dau > rb - ra then
			ra, rb = dau, x
		end
		x += 0.25
	end
	if rb - ra < 5 then
		return nil
	end
	if rb - ra > k.W - 0.6 then
		return k
	end
	return C.khungCon(k, (ra + rb) / 2, rb - ra)
end

-- Nhân bản 1 chi tiết: cf = điểm neo (trong khung nhà), ty = tỉ lệ co giãn, mau = màu nền của khối
local function dat(n: Nha, ten: string, cf: CFrame, ty: Vector3?, mau: Color3?)
	local mau0 = n.kho:FindFirstChild(ten)
	if not (mau0 and mau0:IsA("MeshPart")) then
		warn("[MatTien] Thiếu chi tiết " .. ten .. ", chạy DungChiTietNha.Dung()")
		return
	end
	local t = ty or Vector3.one
	local p = mau0:Clone()
	p.Size = mau0.Size * t
	local g = if n.k.ox then CFrame.new(n.k.ox, 0, 0) * cf else cf
	p.CFrame = g * CFrame.new(mau0.Position * t)
	if mau then
		p.Color = mau
	end
	p.Parent = n.k.cha
end

-- cỡ có sẵn gần bề ngang w nhất → (đuôi tên, tỉ lệ ngang)
local function co(w: number): (string, number)
	local tot, lech = BE_RONG[1], math.huge
	for _, b in BE_RONG do
		local l = math.abs(math.log(w / b))
		if l < lech then
			tot, lech = b, l
		end
	end
	return "_" .. tostring(tot), w / tot
end

local function dam(c: Color3, h: number): Color3
	return Color3.new(c.R * h, c.G * h, c.B * h)
end

-- ============ TƯỜNG ============
local function tuong(n: Nha)
	local k = n.k
	for _, p in k.cha:GetChildren() do
		if not p:IsA("BasePart") then
			continue
		end
		local ten = p.Name
		if ten == "Than" or ten == "ThanTren" or ten == "TruCua" then
			p.Material = Enum.Material.Plaster
			p.MaterialVariant = VAT_LIEU_TUONG
		end
		if ten == "Than" or ten == "ThanTren" then
			-- vết mưa + vữa bong phủ mặt tiền (mỗi ~2 tầng 1 lần)
			local vet = Instance.new("Texture")
			vet.Name = "VetMua"
			vet.Face = Enum.NormalId.Front
			vet.Texture = VET[if n.ng:NextNumber() < 0.55 then 3 else n.ng:NextInteger(1, 2)]
			vet.StudsPerTileU = p.Size.X
			vet.StudsPerTileV = p.Size.Y / math.max(1, math.floor(p.Size.Y / 24 + 0.5))
			vet.Parent = p
			-- 2 tường hồi: vữa xi măng trần, chỉ thấy khi cao hơn nhà bên cạnh
			for _, mat in { Enum.NormalId.Left, Enum.NormalId.Right } do
				local h = Instance.new("Texture")
				h.Name = "TuongHoi"
				h.Face = mat
				h.Texture = HOI
				h.StudsPerTileU, h.StudsPerTileV = 24, 24
				h.OffsetStudsU = n.ng:NextInteger(0, 23)
				h.Parent = p
			end
		end
	end
end

-- ============ CỬA ============
-- 1 bộ cửa tâm x, đáy y, trong khoảng ngang o studs; cao = chiều cao ô cửa
local function motCua(n: Nha, x: number, y: number, o: number, cao: number)
	local kieu = n.cua
	local cf = CFrame.new(x, y, n.k.zM)
	if kieu == "nhom" then
		local w = math.min(o - 1.6, 7.6)
		dat(n, "CuaNhom", cf, Vector3.new(w / 6.5, cao / 8, 1), n.mauCua)
		return
	end
	-- cửa chớp: ô cửa rộng w, mở 2 cánh ra thì chiếm khoảng 2w
	local w = math.clamp(o / 2.15, 2.4, 4.4)
	if kieu == "vom" and cao >= 7 then
		dat(n, "CuaVom", cf, Vector3.new(w / 4, cao / 9.4, 1), n.mauCua)
		return
	end
	local r = n.ng:NextNumber()
	local ten = if r < 0.5 then "CuaChopMo" elseif r < 0.75 then "CuaChopHe" else "CuaChopDong"
	if ten == "CuaChopDong" then
		w = math.min(w * 1.15, o - 1.2)
	end
	dat(n, ten, cf, Vector3.new(w / 4, cao / 8, 1), n.mauCua)
end

local function hangCua(n: Nha, y: number, cao: number, maiHat: boolean)
	local k = n.k
	local so = if k.W >= 24 then 3 elseif k.W >= 15.5 then 2 else 1
	local o = (k.W - 0.6) / so
	for i = 1, so do
		local x = -k.W / 2 + 0.3 + o * (i - 0.5)
		motCua(n, x, y, o, cao)
		if maiHat then
			dat(n, "MaiHatTon", CFrame.new(x, y + cao + 1.5, k.zM), Vector3.new(math.min(o - 0.8, 6.6) / 6.4, 1, 0.9), n.C.chon({ ng = n.ng }, MAU_TON))
		end
	end
end

-- ============ ĐỒ TRANG TRÍ BAN CÔNG ============
local function doBanCong(n: Nha, yF: number, xay: boolean)
	local k, ng = n.k, n.ng
	local W = k.W
	local yTay = yF + (if xay then 3.7 else 3.75)
	local r = ng:NextNumber()
	local ben = if ng:NextNumber() < 0.5 then -1 else 1
	if r < 0.24 then
		dat(n, "HoaGiay", CFrame.new(ben * math.max(0, W / 2 - 4), yTay, k.zM - 2.55))
	elseif r < 0.46 and not xay then
		dat(n, "CayTreo", CFrame.new(ben * math.max(0, W / 2 - 3.4), yTay, k.zM - 2.6))
	elseif r < 0.72 then
		local rong = if W >= 11 then 1 else 0.8
		dat(n, "CayA", CFrame.new(ben * math.max(0, W / 2 - 3.2), yF + 0.5, k.zM - 1.75), Vector3.new(rong, 1, 0.8))
	elseif r < 0.88 then
		dat(n, "CayB", CFrame.new(ben * math.max(0, W / 2 - 2.6), yF + 0.5, k.zM - 1.7), Vector3.new(1, 1, 0.85))
	end
	-- dây phơi quần áo dưới trần ban công tầng trên
	if ng:NextNumber() < 0.26 and W >= 8 then
		local ten = if W >= 11 and ng:NextNumber() < 0.6 then "PhoiA" else "PhoiB"
		dat(n, ten, CFrame.new(-ben * math.max(0, W / 2 - (if ten == "PhoiA" then 3.8 else 3)), yF + 8.2, k.zM - 2))
	end
end

local function banCong(n: Nha, yF: number)
	local k = n.k
	local duoi, sx = co(k.W - 0.3)
	local cf = CFrame.new(0, yF, k.zM)
	if n.hoaSat == "Xay" then
		dat(n, "BanCongXay" .. duoi, cf, Vector3.new(sx, 1, 1), k.son)
	else
		dat(n, "BanCong" .. duoi, cf, Vector3.new(sx, 1, 1), k.son)
		dat(n, "HoaSat" .. n.hoaSat .. duoi, cf, Vector3.new(sx, 1, 1))
	end
	doBanCong(n, yF, n.hoaSat == "Xay")
end

local function chuongCop(n: Nha, yF: number)
	local k = n.k
	local w = math.min(k.W - 1.6, 11)
	local y = yF + 2.4
	dat(n, "CuaNhom", CFrame.new(0, y + 0.2, k.zM), Vector3.new((w - 1.2) / 6.5, 5.6 / 8, 0.6), MAU_NHOM[1])
	local ty = Vector3.new(w / 8, 1, 1)
	dat(n, "ChuongCop", CFrame.new(0, y, k.zM), ty, n.C.chon({ ng = n.ng }, MAU_TON))
	dat(n, "ChuongCopLuoi", CFrame.new(0, y, k.zM), ty)
end

local function cucNong(n: Nha, yF: number)
	local k = n.k
	if k.W < 9 then
		return
	end
	local ben = if n.ng:NextNumber() < 0.5 then -1 else 1
	dat(n, "CucNong", CFrame.new(ben * (k.W / 2 - 2), yF + math.min(9.1, k.h - 3), k.zM))
end

-- ============ MÁI ============
local function chanMai(n: Nha, ten: string)
	local k = n.k
	local duoi, sx = co(k.W)
	dat(n, "ChanMai" .. ten .. duoi, CFrame.new(0, k.H / 2, k.zM), Vector3.new(sx, 1, 1), k.son)
	local r = n.ng:NextNumber()
	if r < 0.22 then
		dat(n, "DayLeo", CFrame.new(n.ng:NextNumber(-0.25, 0.25) * k.W, k.H / 2 + 1.6, k.zM - 0.75), Vector3.new(math.min(1.2, k.W / 9), 1.1, 1))
	elseif r < 0.4 then
		dat(n, "HoaGiay", CFrame.new(n.ng:NextNumber(-0.2, 0.2) * k.W, k.H / 2 + 1.7, k.zM - 0.6), Vector3.new(math.min(1.1, k.W / 9), 1, 1))
	end
end

local function trenMai(n: Nha, tum: boolean)
	local k, ng = n.k, n.ng
	local yDe, zTam = k.H / 2, k.zM + math.min(k.D * 0.5, 12)
	local sau = math.min(16, k.D * 0.3)
	if tum and sau >= 6 and k.W >= 7 then
		-- tum cầu thang + mái tôn
		local w, cao = k.W - 1.2, k.h * 0.72
		zTam = k.zM + math.min(k.D * 0.35, 22) + sau / 2
		local p = n.C.khoi(k, "Tum", CFrame.new(0, k.H / 2 + cao / 2, zTam), Vector3.new(w, cao, sau), dam(k.son, 0.92), Enum.Material.Plaster)
		p.MaterialVariant = VAT_LIEU_TUONG
		dat(n, "MaiTon", CFrame.new(0, k.H / 2 + cao, zTam), Vector3.new((w + 1) / 12, 1, (sau + 1.6) / 12), n.C.chon({ ng = ng }, MAU_TON))
		yDe = k.H / 2 + cao + 0.5
	end
	if k.W >= 7 then
		dat(n, "BonNuoc", CFrame.new(ng:NextNumber(-1, 1) * math.max(0, k.W / 2 - 3.4), yDe, zTam))
	end
	if ng:NextNumber() < 0.4 then
		dat(n, "ChaoAngTen", CFrame.new(ng:NextNumber(-0.35, 0.35) * k.W, k.H / 2, k.zM + 2.5) * CFrame.Angles(0, ng:NextNumber(-0.6, 0.6), 0))
	end
end

-- ống nước mưa + hộp công tơ
local function ongVaCongTo(n: Nha)
	local k, ng = n.k, n.ng
	local ben = if ng:NextNumber() < 0.5 then -1 else 1
	if ng:NextNumber() < 0.6 then
		local y0 = k.y0 + (if k.T >= 2 then k.h else 0)
		dat(n, "OngNuoc", CFrame.new(ben * (k.W / 2 - 0.3), y0, k.zM), Vector3.new(1, (k.H / 2 - 0.6 - y0) / 12, 1))
	end
	if ng:NextNumber() < 0.5 then
		local tru = math.clamp(k.W * 0.08, 0.6, 1.5)
		dat(n, "CongTo", CFrame.new(-ben * (k.W / 2 - math.max(tru / 2, 0.6)), k.y0 + 5.8, k.zM), Vector3.new(0.72, 0.8, 0.8))
	end
end

-- ============ DỰNG CẢ NHÀ ============
-- kieu: "Co" · "3Tang" · "5Tang" · "Mong" · "Phap". C, CH = MauNhaChung, MauCuaHang (nạp ở máy dựng)
function M.dung(params: any, cha: Instance, kieu: string, C: any, CH: any)
	local a = params.Attributes
	local k = C.khung(params, cha, if kieu == "Co" then C.SON_NHA_CO elseif kieu == "Phap" then C.SON_PHAP else nil)
	local ng = Random.new((tonumber(a.Hat) or 0) + 99) -- ngẫu nhiên riêng, không làm lệch tầng 1
	local kho = ServerStorage:FindFirstChild("ChiTietNha")
	assert(kho, "Chưa có ServerStorage/ChiTietNha, chạy DungChiTietNha.Dung()")
	-- tầng 1 giữ nguyên mẫu cũ (bạt che thay bằng bạt có diềm)
	if a.KieuTang1 == 2 then
		CH.dung(C, k, a.LoaiHang, a.DemMo == true, false)
	else
		C.than(k)
		C.tang1(k, a.KieuTang1)
	end
	local r1, r2, r3 = ng:NextNumber(), ng:NextNumber(), ng:NextNumber()
	local cua = if kieu == "Phap" then "vom" elseif kieu == "Co" then "chop" elseif r1 < 0.5 then "chop" elseif r1 < 0.72 then "vom" else "nhom"
	local n: Nha = {
		C = C, k = k, ng = ng, kho = kho :: Instance, cua = cua,
		mauCua = if cua == "nhom" then MAU_NHOM[ng:NextInteger(1, #MAU_NHOM)] elseif kieu == "Phap" then MAU_CUA[1] else MAU_CUA[ng:NextInteger(1, #MAU_CUA)],
		hoaSat = if kieu ~= "Mong" and r2 < 0.24 then "Xay" elseif r3 < 0.4 then "A" elseif r3 < 0.72 then "B" else "C",
	}
	tuong(n)
	local de = docBiDe(a.BiDe)
	local caoCua = math.min(8.2, k.h - 2.6)
	local bat2: any = nil -- khoảng ban công tầng 2 (để thả bạt che)
	for i = 2, k.T do
		params:Pause()
		local yF = k.y0 + (i - 1) * k.h
		local kt = khoangTrong(C, k, de, yF + 1)
		if not kt then
			continue
		end
		n.k = kt
		if kieu == "Co" then
			hangCua(n, yF + 2.3, math.min(6.4, k.h - 4.4), false)
		else
			local coBanCong
			if kieu == "Phap" then
				coBanCong = i == 2 and kt.W >= 9
			elseif kieu == "Mong" then
				coBanCong = i % 2 == 0
			else
				coBanCong = i == 2 or ng:NextNumber() < 0.5
			end
			if kieu == "5Tang" and i == 3 and kt.W >= 8 then
				chuongCop(n, yF)
			elseif coBanCong then
				hangCua(n, yF + 0.5, caoCua, false)
				banCong(n, yF)
				if i == 2 then
					bat2 = kt
				end
			else
				dat(n, "GoChi", CFrame.new(0, yF, k.zM), Vector3.new((kt.W + 0.1) / 16, 1, 1), if kieu == "Phap" then TRANG else k.son)
				hangCua(n, yF + 2.2, math.min(6.6, k.h - 4.4), kieu ~= "Phap" and n.cua == "nhom")
			end
			if ng:NextNumber() < 0.5 and kieu ~= "Phap" then
				cucNong(n, yF)
			end
		end
	end
	-- mái hiên / bạt che ngay trên tầng 1
	local k1 = khoangTrong(C, k, de, k.y0 + k.h * 0.9)
	if kieu == "Co" and k.T >= 2 and k1 then
		n.k = k1
		local duoi, sx = co(k1.W)
		dat(n, "MaiHien" .. duoi, CFrame.new(0, k.y0 + C.Y_BAT, k.zM), Vector3.new(sx, 1, 1), k.son)
		if ng:NextNumber() < 0.45 then
			dat(n, "CayTreo", CFrame.new(ng:NextNumber(-0.2, 0.2) * k1.W, k.y0 + C.Y_BAT + 2.4, k.zM - 0.3), Vector3.new(math.min(1, k1.W / 9), 0.9, 1))
		end
	elseif bat2 and a.KieuTang1 == 2 and string.sub(tostring(a.LoaiHang), 1, 3) ~= "NT_" then
		n.k = bat2
		local duoi, sx = co(bat2.W - 0.6)
		dat(n, "BatChe" .. duoi, CFrame.new(0, k.y0 + k.h, k.zM - 2.62), Vector3.new(sx, 1, 1), MAU_BAT[ng:NextInteger(1, #MAU_BAT)])
	end
	-- mái
	local km = khoangTrong(C, k, de, k.H / 2 + 0.5)
	if km then
		n.k = km
		if kieu == "Co" then
			local duoi, sx = co(km.W)
			local sau = math.min(k.D * 0.4, 28)
			dat(n, "MaiNgoi" .. duoi, CFrame.new(0, k.H / 2, k.zM), Vector3.new(sx, math.clamp(sau * 0.42, 3, 8) / 8.5, sau / 24), k.son)
		else
			chanMai(n, if kieu == "Phap" or ng:NextNumber() < 0.4 then "B" else "A")
			trenMai(n, kieu == "5Tang" or (kieu == "Mong" and k.T >= 4))
		end
		if km == k then -- nhà không bị đè mới gắn ống nước + công tơ ở 2 mép
			ongVaCongTo(n)
		end
	end
end

return M
