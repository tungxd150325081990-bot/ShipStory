--!strict
-- NguoiCho (LocalScript, StarterPlayerScripts/Client) — chỉ chạy trên máy người chơi — bước 5.6 Phần 5b (#154, anh góp ý 19/12:
-- "ít người quá, cho thêm ít người đi lại cũng như ghé vào mua hàng xong nói chuyện với chủ cửa hàng như ngoài đời vài câu")
--   • Khách đi chợ trong chợ Đồng Xuân: người khối thô (kiểu Client/PhoBanHang), đi theo lối đi tầng 1 (lối dọc + lối ngang,
--     đi bên phải lối), ghé sạp có người bán, đứng trả giá vài câu bằng bong bóng (Client/BongThoai, câu ở
--     Shared/CauThoai.CHO_DONG_XUAN), mua xong cầm túi đi tiếp. Chỉ khi camera ở trong / sát chợ và chợ mở (06:00–22:00).
--     Số khách theo cài đặt Hiệu ứng: Thấp 8 · Vừa 16 · Cao 24. Khách luôn quanh camera (đi xa quá thì hiện lại chỗ khác).
--     Bong bóng chỉ cho tối đa 2 cuộc trả giá gần camera (≤ 45 studs) cùng lúc.
--   • Bác bảo vệ bãi gửi xe nói bằng bong bóng (Remote ChoDongXuan "BaoVe", ServerModules/GuiXeCho) + báo vé gửi xe ("Ve").
--   • Đang lái xe tới gần cửa chợ: dòng nhắc "xe không vào chợ được, gửi ở bãi cạnh cổng" (Client/HanhDong.TrangThai).
-- Chỉ để nhìn: không gửi gì lên server, không va chạm.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local StarterGui = game:GetService("StarterGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any
local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local BongThoai = require(script.Parent:WaitForChild("BongThoai") :: ModuleScript) :: any
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer
local CDX = CauThoai.CHO_DONG_XUAN

-- ===================== CẤU HÌNH =====================
local TOI_DA = { Thap = 8, Vua = 16, Cao = 24 }
local GIO_MO, GIO_DONG = 6, 22
local LAN = 2.2 -- đi lệch phải giữa lối chừng này (2 chiều không đâm vào nhau, tránh cột giữa ngã tư)
local BAN_KINH_XA = 140 -- khách xa camera hơn thì hiện lại gần camera
local BAN_KINH_NOI = 45 -- cuộc trả giá trong khoảng này mới hiện bong bóng
local SO_CUOC_NOI = 2
-- lưới lối đi tầng 1 theo khung chợ (ServerModules/ChoDongXuan): u = từ mặt tiền vào, v = ngang
local U_NUT = { 30, 93, 151, 209, 267, 325, 383, 441 } -- sảnh + 7 lối ngang
local V_NUT = { -115, -93, -71, -49, -27, 0, 27, 49, 71, 93, 115 } -- lối giữa + 10 lối dọc

local MAU_DA = { Color3.fromRGB(234, 190, 150), Color3.fromRGB(220, 172, 130), Color3.fromRGB(200, 150, 110) }
local MAU_TOC = { Color3.fromRGB(30, 26, 24), Color3.fromRGB(50, 40, 34), Color3.fromRGB(120, 120, 120) }
local MAU_AO = { Color3.fromRGB(230, 230, 225), Color3.fromRGB(70, 120, 190), Color3.fromRGB(200, 70, 70), Color3.fromRGB(240, 200, 80),
	Color3.fromRGB(90, 160, 110), Color3.fromRGB(160, 110, 180), Color3.fromRGB(240, 150, 170), Color3.fromRGB(60, 60, 66) }
local MAU_QUAN = { Color3.fromRGB(50, 56, 70), Color3.fromRGB(40, 40, 44), Color3.fromRGB(110, 90, 70), Color3.fromRGB(80, 100, 140) }
local MAU_TUI = { Color3.fromRGB(240, 240, 236), Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 140, 220), Color3.fromRGB(250, 200, 60) }

local function hieuUng(): string
	local v = nguoiChoi:GetAttribute("CaiDat_HieuUng")
	if typeof(v) == "string" and TOI_DA[v] then
		return v
	end
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then "Thap" else "Vua"
end

-- ===================== KHUNG CHỢ =====================
-- lấy từ khối ẩn Workspace/ChoDongXuanVung/TrongCho (luôn tải): goc = góc mặt tiền tây, mặt sàn tầng 1
local goc: CFrame? = nil
local coVung: Vector3 = Vector3.zero
local function docKhung(): boolean
	local vung = workspace:FindFirstChild("ChoDongXuanVung")
	local k = vung and vung:FindFirstChild("TrongCho")
	if not (k and k:IsA("BasePart")) then
		return false
	end
	goc = k.CFrame * CFrame.new(-k.Size.X / 2, -k.Size.Y / 2 + 1, 0)
	coVung = k.Size
	return true
end
local function veTheGioi(u: number, v: number): Vector3
	return (goc :: CFrame):PointToWorldSpace(Vector3.new(u, 0, v))
end
local function veCho(p: Vector3): Vector3 -- thế giới → (u, y so với sàn, v)
	return (goc :: CFrame):PointToObjectSpace(p)
end

-- ===================== SẠP CÓ NGƯỜI BÁN (chỗ khách đứng) =====================
type Sap = { u: number, v: number, cho: BasePart, loai: string, dang: boolean }
local dsSap: { Sap } = {}
local lanDocSap = 0
local function docSap()
	table.clear(dsSap)
	for _, cho in CollectionService:GetTagged("ChoNguoiCuaHang") do
		if not cho:IsA("BasePart") or cho:GetAttribute("Vai") ~= "Chu" or typeof(cho:GetAttribute("Loai")) ~= "string" then
			continue
		end
		local s = veCho((cho.CFrame * CFrame.new(0, 0, -5.4)).Position) -- khách đứng trước quầy, cách người bán 5,4 studs
		if math.abs(s.Y) > 2 or s.X < 40 or s.X > 476 then
			continue -- chỉ sạp tầng 1 trong các dãy
		end
		for _, vn in V_NUT do
			if math.abs(s.Z - vn) < 3 then
				table.insert(dsSap, { u = s.X, v = s.Z, cho = cho, loai = cho:GetAttribute("Loai") :: string, dang = false })
				break
			end
		end
	end
end

-- ===================== NGƯỜI KHỐI THÔ =====================
type Khach = {
	m: Model, than: { BasePart }, tui: BasePart, tocDai: boolean,
	u: number, v: number, yaw: number, toc: number, pha: number,
	duong: { Vector2 }, sap: Sap?, viec: string, den: number, xa: number, cuoc: number?,
}
local thuMuc = Instance.new("Folder")
thuMuc.Name = "KhachDiCho"
local dsKhach: { Khach } = {}
local ng = Random.new()

local function khoi(m: Model, ten: string, co: Vector3, mau: Color3): BasePart
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = co
	p.Color = mau
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.Parent = m
	return p
end

local function taoKhach(): Khach
	local m = Instance.new("Model")
	m.Name = "Khach"
	local quan = MAU_QUAN[ng:NextInteger(1, #MAU_QUAN)]
	local ao = MAU_AO[ng:NextInteger(1, #MAU_AO)]
	local tocDai = ng:NextNumber() < 0.5
	local than = {
		khoi(m, "ChanTrai", Vector3.new(0.9, 2, 0.9), quan),
		khoi(m, "ChanPhai", Vector3.new(0.9, 2, 0.9), quan),
		khoi(m, "Than", Vector3.new(2, 2, 1), ao),
		khoi(m, "TayTrai", Vector3.new(0.9, 2, 0.9), ao),
		khoi(m, "TayPhai", Vector3.new(0.9, 2, 0.9), ao),
		khoi(m, "Dau", Vector3.new(1.3, 1.3, 1.3), MAU_DA[ng:NextInteger(1, #MAU_DA)]),
		khoi(m, "Toc", if tocDai then Vector3.new(1.4, 1.4, 0.6) else Vector3.new(1.4, 0.5, 1.4), MAU_TOC[ng:NextInteger(1, #MAU_TOC)]),
	}
	local tui = khoi(m, "Tui", Vector3.new(0.8, 0.9, 0.35), MAU_TUI[ng:NextInteger(1, #MAU_TUI)])
	tui.Transparency = 1
	table.insert(than, tui)
	return {
		m = m, than = than, tui = tui, tocDai = tocDai, u = 0, v = 0, yaw = 0, toc = ng:NextNumber(4, 5.4), pha = ng:NextNumber(0, 6),
		duong = {}, sap = nil, viec = "di", den = 0, xa = 0, cuoc = nil,
	}
end

-- đặt các khối theo dáng: lắc tay chân khi đi (sw = góc lắc), goc ở mặt sàn nhìn theo −Z
local cfDem: { CFrame } = {}
local function datDang(k: Khach, out: { BasePart }, outCF: { CFrame })
	local root = CFrame.new(veTheGioi(k.u, k.v)) * CFrame.Angles(0, k.yaw, 0)
	local sw = if k.viec == "di" then math.sin(k.pha) * 0.55 else 0
	cfDem[1] = root * CFrame.new(-0.5, 2, 0) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, -1, 0)
	cfDem[2] = root * CFrame.new(0.5, 2, 0) * CFrame.Angles(-sw, 0, 0) * CFrame.new(0, -1, 0)
	cfDem[3] = root * CFrame.new(0, 3, 0)
	cfDem[4] = root * CFrame.new(-1.45, 4, 0) * CFrame.Angles(-sw * 0.8, 0, 0) * CFrame.new(0, -1, 0)
	local tayPhai = root * CFrame.new(1.45, 4, 0) * CFrame.Angles(sw * 0.8, 0, 0) * CFrame.new(0, -1, 0)
	cfDem[5] = tayPhai
	cfDem[6] = root * CFrame.new(0, 4.65, 0)
	cfDem[7] = if k.tocDai then root * CFrame.new(0, 4.6, 0.55) else root * CFrame.new(0, 5.4, 0.05)
	cfDem[8] = tayPhai * CFrame.new(0, -1.35, 0)
	for i = 1, 8 do
		table.insert(out, k.than[i])
		table.insert(outCF, cfDem[i])
	end
end

-- ===================== TÌM ĐƯỜNG TRÊN LƯỚI LỐI ĐI =====================
local function gan(ds: { number }, x: number): number
	local tot, kc = ds[1], math.huge
	for _, a in ds do
		if math.abs(a - x) < kc then
			tot, kc = a, math.abs(a - x)
		end
	end
	return tot
end
local function lech(d: Vector2): Vector2 -- bên phải theo hướng đi
	return Vector2.new(d.Y, -d.X) * LAN
end
-- tâm các nút (đường giữa lối) → điểm đi thật lệch phải; cuoi = điểm đích chính xác (chỗ đứng trước sạp) hoặc nil
local function lechDuong(tam: { Vector2 }, cuoi: Vector2?): { Vector2 }
	local kq: { Vector2 } = {}
	for i = 2, #tam do
		local d = (tam[i] - tam[i - 1])
		if d.Magnitude < 0.01 then
			continue
		end
		d = d.Unit
		local dSau: Vector2? = nil
		if i < #tam then
			local d2 = tam[i + 1] - tam[i]
			if d2.Magnitude > 0.01 then
				dSau = d2.Unit
			end
		end
		if dSau and math.abs(d:Dot(dSau)) < 0.5 then
			table.insert(kq, tam[i] + lech(d) + lech(dSau)) -- rẽ: giao 2 làn
		elseif dSau and d:Dot(dSau) < -0.5 then
			table.insert(kq, tam[i] + lech(d)) -- quay đầu
			table.insert(kq, tam[i] + lech(dSau))
		elseif i == #tam and cuoi then
			table.insert(kq, cuoi)
		else
			table.insert(kq, tam[i] + lech(d))
		end
	end
	if #kq == 0 and cuoi then
		table.insert(kq, cuoi)
	end
	return kq
end
-- khách đang ở lối dọc vD (gần đúng) tại u → tới (uDich, vDich); sap: đích là chỗ đứng trước sạp
local function lapDuong(k: Khach, uDich: number, vDich: number, laSap: boolean)
	local vD = gan(V_NUT, k.v)
	local p0 = Vector2.new(k.u, vD)
	local tam: { Vector2 } = { p0 }
	local vDichNut = gan(V_NUT, vDich)
	if math.abs(vDichNut - vD) < 0.5 then
		table.insert(tam, Vector2.new(uDich, vD))
	else
		-- chọn lối ngang ít vòng nhất
		local tot, kc = U_NUT[1], math.huge
		for _, un in U_NUT do
			local c = math.abs(un - k.u) + math.abs(un - uDich)
			if c < kc then
				tot, kc = un, c
			end
		end
		table.insert(tam, Vector2.new(tot, vD))
		table.insert(tam, Vector2.new(tot, vDichNut))
		table.insert(tam, Vector2.new(uDich, vDichNut))
	end
	k.duong = lechDuong(tam, if laSap then Vector2.new(uDich, vDich) else nil)
end

-- chọn việc tiếp: 55% ghé 1 sạp có người bán (ưu tiên sạp gần camera để người chơi thấy trả giá), còn lại đi tới 1 ngã tư gần
local camL = Vector3.zero -- camera theo khung chợ (capNhatCham cập nhật 2 lần / giây)
local ganCam: { Sap } = {}
local function chonViec(k: Khach)
	k.viec, k.sap = "di", nil
	if #dsSap > 0 and ng:NextNumber() < 0.55 then
		if ng:NextNumber() < 0.6 then
			table.clear(ganCam)
			for _, s in dsSap do
				if not s.dang and math.abs(s.u - camL.X) + math.abs(s.v - camL.Z) < 50
					and math.abs(s.u - k.u) + math.abs(s.v - k.v) < 110 then
					table.insert(ganCam, s)
				end
			end
			if #ganCam > 0 then
				local s = ganCam[ng:NextInteger(1, #ganCam)]
				s.dang = true
				k.sap = s
				lapDuong(k, s.u, s.v, true)
				return
			end
		end
		for _ = 1, 6 do
			local s = dsSap[ng:NextInteger(1, #dsSap)]
			if not s.dang and math.abs(s.u - k.u) + math.abs(s.v - k.v) < 110 then
				s.dang = true
				k.sap = s
				lapDuong(k, s.u, s.v, true)
				return
			end
		end
	end
	local uD = U_NUT[ng:NextInteger(1, #U_NUT)]
	local vD = V_NUT[ng:NextInteger(1, #V_NUT)]
	if math.abs(uD - k.u) > 130 then
		uD = gan(U_NUT, k.u + ng:NextNumber(-100, 100))
	end
	lapDuong(k, uD, vD, false)
end

-- ===================== CUỘC TRẢ GIÁ (bong bóng) =====================
type Cuoc = { bK: any, bC: any, dang: boolean }
local cuoc: { Cuoc } = {}
for i = 1, SO_CUOC_NOI do
	cuoc[i] = {
		bK = BongThoai.Tao("BongKhachCho" .. i, 210, Color3.fromRGB(235, 245, 255)),
		bC = BongThoai.Tao("BongChuSap" .. i, 210, Color3.fromRGB(252, 252, 250)),
		dang = false,
	}
end
local TEN_KHACH = "🛍️ Khách"
local TEN_CHU = CauThoai.Ten("CHU_SAP")

local function dauNguoiBan(cho: BasePart): BasePart?
	local tm = workspace:FindFirstChild("NguoiCuaHang")
	if not tm then
		return nil
	end
	local p = cho.Position
	for _, n in tm:GetChildren() do
		local dau = n:FindFirstChild("Dau")
		if dau and dau:IsA("BasePart") and Vector2.new(dau.Position.X - p.X, dau.Position.Z - p.Z).Magnitude < 2.2
			and math.abs(dau.Position.Y - p.Y - 4.65) < 1.5 then
			return BongThoai.TimDau(n) or dau
		end
	end
	return nil
end
local function viet(cau: string): string -- viết hoa chữ cái đầu (chữ Latin)
	local dau = string.sub(cau, 1, 1)
	if string.match(dau, "%l") then
		return string.upper(dau) .. string.sub(cau, 2)
	end
	return cau
end

-- chạy 1 lượt trả giá; xong gọi xong(muaDuoc)
local function traGia(k: Khach, s: Sap, c: Cuoc?, xong: (boolean) -> ())
	local xh = CDX.XUNG_HO[ng:NextInteger(1, #CDX.XUNG_HO)]
	local monSap = CDX.MON_SAP[s.loai] or CDX.MON_SAP.TapHoa
	local mon = monSap[1][ng:NextInteger(1, #monSap[1])]
	local gia = ng:NextInteger(monSap[2], monSap[3])
	gia = if gia >= 20 then math.floor(gia / 5 + 0.5) * 5 else gia
	local gia2 = math.max(1, math.floor(gia * ng:NextNumber(0.7, 0.85) / 5 + 0.5) * 5)
	if gia < 20 then
		gia2 = math.max(1, gia - ng:NextInteger(1, 3))
	end
	local thay = { mon = mon, gia = gia, gia2 = gia2, toi = xh.toi, xung = xh.xung, ban = xh.ban, goi = xh.goi }
	local dongY = ng:NextNumber() < 0.7
	local loi: { { any } } = {
		{ "K", "Hoi" }, { "C", "BaoGia" }, { "K", "TraGia" },
	}
	if dongY then
		table.insert(loi, { "C", "DongY" })
		table.insert(loi, { "K", "MuaLuon" })
		table.insert(loi, { "K", "CamOn" })
		table.insert(loi, { "C", "ChaoLai" })
	else
		table.insert(loi, { "C", "KhongBot" })
		table.insert(loi, { "K", "BoDi" })
	end
	task.spawn(function()
		for _, l in loi do
			if k.viec ~= "mua" then
				break -- khách bị đưa đi chỗ khác (camera đi xa)
			end
			local cau = viet(CauThoai.Dien(CauThoai.Chon(CDX[l[2]]), thay))
			local giay = 2.4 + utf8.len(cau) / 28
			if c then
				local dau: Instance? = if l[1] == "K" then k.than[6] else dauNguoiBan(s.cho)
				if dau then
					BongThoai.Noi(if l[1] == "K" then c.bK else c.bC, dau, if l[1] == "K" then TEN_KHACH else TEN_CHU, cau, giay + 0.6)
				end
			end
			task.wait(giay)
		end
		if c then
			BongThoai.Tat(c.bK)
			BongThoai.Tat(c.bC)
			c.dang = false
		end
		xong(dongY)
	end)
end

-- ===================== VÒNG CHÍNH =====================
local hoatDong = false

local function datLai(k: Khach, xaToiThieu: number)
	-- hiện ở 1 nút lưới cách camera xaToiThieu … 110 studs, ưu tiên chỗ camera không nhìn thấy
	local cam = workspace.CurrentCamera
	local nhin = if cam and goc then (goc :: CFrame):VectorToObjectSpace(cam.CFrame.LookVector) else Vector3.zero
	local tot: Vector2? = nil
	for lan = 1, 14 do
		local u = U_NUT[ng:NextInteger(1, #U_NUT)] + ng:NextNumber(-20, 20)
		local v = V_NUT[ng:NextInteger(1, #V_NUT)]
		u = math.clamp(u, 32, 470)
		local d = Vector2.new(u - camL.X, v - camL.Z)
		if d.Magnitude >= xaToiThieu and d.Magnitude <= 110 then
			tot = Vector2.new(u, v)
			local thay = d.Magnitude > 0 and (d.Unit:Dot(Vector2.new(nhin.X, nhin.Z).Unit) > 0.3)
			if not thay or lan > 10 then
				break
			end
		end
	end
	if not tot then
		tot = Vector2.new(gan(U_NUT, camL.X), gan(V_NUT, camL.Z))
	end
	if k.sap then
		k.sap.dang = false
	end
	k.u, k.v = tot.X, tot.Y + (if ng:NextNumber() < 0.5 then LAN else -LAN)
	k.tui.Transparency = if ng:NextNumber() < 0.3 then 0 else 1
	chonViec(k)
end

local function batDau()
	if hoatDong then
		return
	end
	hoatDong = true
	docSap()
	lanDocSap = os.clock()
	thuMuc.Parent = workspace
end
local function dungLai()
	if not hoatDong then
		return
	end
	hoatDong = false
	for _, k in dsKhach do
		k.viec = "di"
		if k.sap then
			k.sap.dang = false
		end
		k.m.Parent = nil
	end
	for _, c in cuoc do
		BongThoai.Tat(c.bK)
		BongThoai.Tat(c.bC)
		c.dang = false
	end
	thuMuc.Parent = nil
end

local demKhung = 0
local function moiKhung(dt: number)
	if not hoatDong or not goc then
		return
	end
	demKhung += 1
	local bay = os.clock()
	local dsKhoi: { BasePart } = {}
	local dsCF: { CFrame } = {}
	for i, k in dsKhach do
		local kcCam = Vector2.new(k.u - camL.X, k.v - camL.Z).Magnitude
		-- khách xa thì 4 khung mới cập nhật 1 lần (đỡ tốn máy)
		local buoc = if kcCam > 100 then 4 else 1
		if (demKhung + i) % buoc ~= 0 then
			continue
		end
		local dtK = dt * buoc
		if k.viec == "di" then
			local dich = k.duong[1]
			if not dich then
				if k.sap then
					-- tới sạp: quay mặt vào người bán, đứng trả giá
					local s = k.sap :: Sap
					local vb = veCho(s.cho.Position)
					k.yaw = math.atan2(-(vb.X - k.u), -(vb.Z - k.v))
					k.viec = "mua"
					local c: Cuoc? = nil
					if kcCam < BAN_KINH_NOI then
						for _, cc in cuoc do
							if not cc.dang then
								cc.dang = true
								c = cc
								break
							end
						end
					end
					if c then
						traGia(k, s, c, function(mua: boolean)
							if k.viec == "mua" then
								if mua then
									k.tui.Transparency = 0
								end
								s.dang = false
								k.sap = nil
								chonViec(k)
							end
						end)
					else
						k.den = bay + ng:NextNumber(4, 9)
						k.viec = "dung"
					end
				else
					chonViec(k)
				end
			else
				local d = Vector2.new(dich.X - k.u, dich.Y - k.v)
				local buocDi = k.toc * dtK
				if d.Magnitude <= buocDi then
					k.u, k.v = dich.X, dich.Y
					table.remove(k.duong, 1)
				else
					local h = d.Unit
					k.u += h.X * buocDi
					k.v += h.Y * buocDi
					-- quay dần về hướng đi
					local yawDich = math.atan2(-h.X, -h.Y)
					local da = (yawDich - k.yaw + math.pi) % (2 * math.pi) - math.pi
					k.yaw += math.clamp(da, -8 * dtK, 8 * dtK)
				end
				k.pha += dtK * k.toc * 1.6
			end
		elseif k.viec == "dung" and bay >= k.den then
			if k.sap then
				if ng:NextNumber() < 0.5 then
					k.tui.Transparency = 0
				end
				k.sap.dang = false
				k.sap = nil
			end
			chonViec(k)
		end
		datDang(k, dsKhoi, dsCF)
	end
	if #dsKhoi > 0 then
		workspace:BulkMoveTo(dsKhoi, dsCF, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- 2 lần / giây: bật / tắt theo vị trí camera + giờ, số khách theo cài đặt, đưa khách xa về gần camera
local function capNhatCham()
	if not goc and not docKhung() then
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	camL = veCho(cam.CFrame.Position)
	local gio = DongHo.Gio()
	local mo = gio >= GIO_MO and gio < GIO_DONG
	local gan2 = camL.X > -25 and camL.X < coVung.X + 25 and math.abs(camL.Z) < coVung.Z / 2 + 25 and camL.Y < coVung.Y + 12
	if not (mo and gan2) then
		dungLai()
		return
	end
	batDau()
	if os.clock() - lanDocSap > 5 then
		lanDocSap = os.clock()
		-- sạp tải dần theo StreamingEnabled: đọc lại, giữ cờ "đang có khách"
		local dang: { [BasePart]: boolean } = {}
		for _, s in dsSap do
			if s.dang then
				dang[s.cho] = true
			end
		end
		docSap()
		for _, s in dsSap do
			s.dang = dang[s.cho] == true
		end
		for _, k in dsKhach do
			if k.sap and not k.sap.cho.Parent then
				k.sap = nil
				if k.viec ~= "mua" then
					chonViec(k)
				end
			end
		end
	end
	local can = TOI_DA[hieuUng()] or 16
	while #dsKhach < can do
		local k = taoKhach()
		table.insert(dsKhach, k)
		datLai(k, 15)
	end
	while #dsKhach > can do
		local k = table.remove(dsKhach) :: Khach
		if k.sap then
			k.sap.dang = false
		end
		k.viec = "bo"
		k.m:Destroy()
	end
	for _, k in dsKhach do
		if k.m.Parent ~= thuMuc then
			k.m.Parent = thuMuc
		end
		if k.viec ~= "mua" and Vector2.new(k.u - camL.X, k.v - camL.Z).Magnitude > BAN_KINH_XA then
			datLai(k, 55)
		end
	end
end

-- ===================== BÁC BẢO VỆ + VÉ GỬI XE =====================
local bongBaoVe = BongThoai.Tao("BongBaoVe", 230, Color3.fromRGB(252, 252, 250))
local function thongBao(tieuDe: string, chu: string)
	pcall(function()
		StarterGui:SetCore("SendNotification", { Title = tieuDe, Text = chu, Duration = 5 })
	end)
end
local function baoVeNoi(ten: string, cau: string)
	local vung = workspace:FindFirstChild("ChoDongXuanVung")
	local bv = if ten ~= "" and vung then vung:FindFirstChild(ten) else nil
	if not bv and vung then
		-- không ghi tên (vd nhắc trong chợ): bác gần nhất trong 60 studs
		local nv = nguoiChoi.Character
		local h = nv and nv:FindFirstChild("HumanoidRootPart")
		local kcTot = 60
		if h and h:IsA("BasePart") then
			for _, m in vung:GetChildren() do
				if m:IsA("Model") and string.sub(m.Name, 1, 6) == "BaoVe_" then
					local kc = (m:GetPivot().Position - h.Position).Magnitude
					if kc < kcTot then
						bv, kcTot = m, kc
					end
				end
			end
		end
	end
	local dau = bv and BongThoai.TimDau(bv)
	if dau then
		BongThoai.Noi(bongBaoVe, dau, CauThoai.Ten("BAO_VE"), cau)
	else
		thongBao(CauThoai.Ten("BAO_VE"), cau)
	end
end

-- đang lái xe sát cửa chợ (tấm chắn ChanXe): nhắc gửi xe
local function nhacCua()
	if nguoiChoi:GetAttribute("DangLaiXe") ~= true then
		HanhDong.TrangThai("GuiXeCho", nil)
		return
	end
	local nv = nguoiChoi.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	local vung = workspace:FindFirstChild("ChoDongXuanVung")
	local ganCua = false
	if h and h:IsA("BasePart") and vung then
		for _, p in vung:GetChildren() do
			if p.Name == "ChanXe" and p:IsA("BasePart") then
				local l = p.CFrame:PointToObjectSpace(h.Position)
				local n = p.Size / 2
				if math.abs(l.X) < n.X + 8 and math.abs(l.Z) < n.Z + 8 and math.abs(l.Y) < n.Y + 4 then
					ganCua = true
					break
				end
			end
		end
	end
	HanhDong.TrangThai("GuiXeCho", if ganCua then "🅿️ Xe không vào chợ được · gửi xe ở bãi cạnh cổng rồi đi bộ vào" else nil)
end

task.spawn(function()
	local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ChoDongXuan", 60)
	if remote and remote:IsA("RemoteEvent") then
		remote.OnClientEvent:Connect(function(loai: string, a: any, b: any)
			if loai == "BaoVe" then
				baoVeNoi(tostring(a), tostring(b))
			elseif loai == "Ve" and typeof(a) == "table" then
				local tien = tonumber(a.tien) or 0
				thongBao("🎫 Vé gửi xe", string.format("%s · %s", tostring(a.ten),
					if tien > 0 then "−" .. DonVi.DinhDangTien(tien) else "miễn phí"))
			end
		end)
	end
end)

RunService.Heartbeat:Connect(moiKhung)
task.spawn(function()
	while true do
		local ok, loi = pcall(capNhatCham)
		if not ok then
			warn("[NguoiCho] " .. tostring(loi))
		end
		pcall(nhacCua)
		task.wait(0.5)
	end
end)
