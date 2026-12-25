--!strict
-- NangLuong (ModuleScript, ServerStorage/ServerModules) — bước 4.5 (#128): thanh năng lượng, trà đá chém gió,
-- ăn tại quán, khăn lạnh, nước tăng lực Sấm Sét, cụng ly "1, 2, 3, Dô!". SERVER tính hết, trừ tiền qua EconomyService;
-- client chỉ gửi ý định. Mọi con số ở Shared/NangLuongChung.
--   • Tụt: lái xe ~4 / phút (đoạn Tắc / Tắc cứng ×1,2); leo cầu thang −1 mỗi tầng trong nhà tập thể / nhà trọ (bê hàng nặng ×2).
--   • Đi bộ trên phố, đứng yên, ngồi quán: không tụt. Lưu trong hồ sơ (NangLuong, TuiDo).
--   • Attribute cho client: NangLuong (số nguyên), TuiKhanLanh, TuiSamSet, SamSetDen, KhanChoDen (giờ server), NgoiQuan.
-- Remote NangLuong (client → server): ("Ngoi", seat) · ("Uong", "TraDa" | "HuongDuong") · ("DungDay") · ("CungLy")
--   · ("Mua", "KhanLanh" | "SamSet") · ("Dung", "KhanLanh" | "SamSet") · ("An", soDiem)
-- Server → client (chỉ hiển thị): ("Nhac", chu) · ("TinDon", chu) · ("CungLy", { userId… }, soQuan) · ("MoiCungLy", ten)
-- 5.6 Phần 4b (#151): NGỒI ĂN trong quán vào được (ghế từ ServerModules/QuanAnVao, Tag "GheQuanAn", Attribute QuanAn):
--   ("Ngoi", seat) ngồi ghế quán → Attribute NgoiQuanAn = số điểm · ("Goi", k) gọi món thứ k của Shared/NangLuongChung.THUC_DON
--   → trừ tiền, sau CHO_MANG_RA giây chủ quán mang ra, hồi dần trong GIAY_AN giây (đứng dậy giữa chừng vẫn cộng đủ).
--   Server → client: ("ChuQuan", chu) chủ quán nói · ("MangMon", { coc, icon, ten }) đặt bát / cốc lên bàn (chỉ máy mình).
--   25/12 (#160), quán ngoài sân: ("BungMon", { dg, ban, luc, toc, coc, hinh }) chủ quán bưng khay đi theo đường dg từ giờ server luc; tới bàn mới MangMon.
--   Quán có ghế thì bỏ nút "Ăn tại quán" ở quầy; DiemAnMua có thêm loai = "chao" (trước quầy mọi quán vào được).
-- 5.6 Phần 5b (#154): sạp chợ Đồng Xuân (khối ẩn Tag "DiemMuaCho" do ServerModules/ChoDongXuan dựng, mã điểm 9000 + STT):
--   sạp ăn vặt = "an" (món N.AN_VAT_CHO), sạp tạp hoá = "mua" (khăn lạnh / Sấm Sét), sạp nào cũng có "chao" (chủ sạp chào
--   bằng bong bóng). Mua / ăn xong chủ sạp nói 1 câu cảm ơn (CauThoai.CHU_QUAN.BanCho).
-- 5.8 (#157): hàng rong. 8 chỗ trên vỉa hè = "an" (mã điểm 8000 + số chỗ rao, Shared/HangRongChung, chỉ bán 06:00–21:00).
--   ("MuaTac", id) mua nước mía của người bán cạnh dòng xe tắc: phải đang ngồi trên xe đứng yên, ở gần (ServerModules/HangRongTac).
--   Server → mọi client: ("TacMang", id, userId, { t0, tMang, phia }) người bán mang cốc tới · ("TacHuy", id, userId) khách đi mất (#158).
--   Attribute: Player ChoNuocMia (đang chờ mang tới) · nhân vật CamCoc = giờ server lúc nhận cốc, NhanCocPhia = 1 phải / −1 trái.
--   Server → client: ("NguoiRong", mã điểm | id, là người bán cạnh dòng tắc?, chu) người bán nói bằng bong bóng (Client/HangRong).
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ServerModules = ServerStorage:WaitForChild("ServerModules")
local N = require(Shared:WaitForChild("NangLuongChung") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any
local TacDuong = require(Shared:WaitForChild("TacDuong") :: ModuleScript) :: any
local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any -- 5.1: câu bà chủ quán
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard") :: ModuleScript) :: any
local EconomyService = require(ServerModules:WaitForChild("EconomyService") :: ModuleScript) :: any
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi") :: ModuleScript) :: any
local XeService = require(ServerModules:WaitForChild("XeService") :: ModuleScript) :: any
local OrderService = require(ServerModules:WaitForChild("OrderService") :: ModuleScript) :: any
local QuanTraDa = require(ServerModules:WaitForChild("QuanTraDa") :: ModuleScript) :: any
local QuanAnVao = require(ServerModules:WaitForChild("QuanAnVao") :: ModuleScript) :: any -- 5.6 Phần 4b
local HangRong = require(Shared:WaitForChild("HangRongChung") :: ModuleScript) :: any -- 5.8
local HangRongTac = require(ServerModules:WaitForChild("HangRongTac") :: ModuleScript) :: any -- 5.8 Phần 4

local NangLuong = {}
NangLuong.HeSoThem = nil :: ((Player) -> number)? -- 4.8 (#134): hệ số tụt thêm khi lái (mưa không áo mưa ×1,1)

local remote = ReplicatedStorage:WaitForChild("Remotes"):FindFirstChild("NangLuong") :: RemoteEvent?
if not remote then
	local r = Instance.new("RemoteEvent")
	r.Name = "NangLuong"
	r.Parent = ReplicatedStorage:WaitForChild("Remotes")
	remote = r
end
local R = remote :: RemoteEvent

type TT = {
	nl: number, tich: number, sanY: number?, uongCon: number, uongToc: number, quan: number?, ghe: Seat?,
	cungLuc: number, cungCho: number, tacLuc: number, laTac: boolean, khoa: boolean,
	muaLuc: number, -- 5.8: lúc vừa trả tiền ăn / uống (bấm 2 lần liền trong 1 giây chỉ tính 1 suất)
	quanAn: number?, choMon: boolean, -- 5.6 Phần 4b: đang ngồi quán ăn nào · đang chờ món mang ra
}
local ds: { [Player]: TT } = {}

local function gui(player: Player, ...: any)
	R:FireClient(player, ...)
end
local function hoSo(player: Player): any
	return DuLieuNguoiChoi.LayHoSo(player)
end
local function hrp(player: Player): BasePart?
	local nv = player.Character
	return nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- đặt năng lượng (lưu hồ sơ + Attribute số nguyên cho client)
local function datNL(player: Player, s: TT, nl: number)
	s.nl = math.clamp(nl, 0, N.TOI_DA)
	local du = hoSo(player)
	if du then
		du.NangLuong = s.nl
	end
	local so = math.floor(s.nl + 0.5)
	if player:GetAttribute("NangLuong") ~= so then
		player:SetAttribute("NangLuong", so)
	end
end
-- cộng năng lượng (server gọi: ăn, trà, khăn lạnh, đồ ăn bị bom, cụng ly)
function NangLuong.Cong(player: Player, so: number)
	local s = ds[player]
	if s then
		datNL(player, s, s.nl + so)
	end
end
function NangLuong.Lay(player: Player): number
	local s = ds[player]
	return if s then s.nl else N.TOI_DA
end

local function tui(player: Player): { [string]: number }
	local du = hoSo(player)
	if not du then
		return {}
	end
	du.TuiDo = du.TuiDo or { KhanLanh = 0, SamSet = 0 }
	return du.TuiDo
end
local function dayTui(player: Player)
	local t = tui(player)
	player:SetAttribute("TuiKhanLanh", t.KhanLanh or 0)
	player:SetAttribute("TuiSamSet", t.SamSet or 0)
end

-- ===================== CHỖ ĂN / MUA (gửi cho client vẽ nút) =====================
-- danh sách điểm: { loai = "an" | "mua", diem, x, y, z, ten, icon, mon, gia, hoi }
local DIEM_AN_MUA: { [number]: { [string]: any } } = {}
local anVatCho: { [number]: any } = {} -- 5.6 Phần 5b: mã điểm sạp ăn vặt → món (N.AN_VAT_CHO)
local hangRong: { [number]: any } = {} -- 5.8: mã điểm hàng rong → món (HangRongChung.MON)
local function dungDanhSachDiem()
	local ds2 = {}
	local function them(loai: string, i: number, vt: Vector3, ten: string, them2: { [string]: any }?)
		local t: { [string]: any } = { loai = loai, diem = i, x = vt.X, y = vt.Y, z = vt.Z, ten = ten }
		for k, v in them2 or {} do
			t[k] = v
		end
		table.insert(ds2, t)
		DIEM_AN_MUA[i * 10 + (if loai == "an" then 1 else 2)] = t
	end
	-- 5.6 Phần 4: chỗ đứng của quán vào được nằm TRONG quán (trước quầy) → dò từ ngang đầu người (y = 14) xuống,
	-- bỏ khối không va chạm, như Client/GiaoTanCua (dò từ y = 60 thì chạm mái nhà)
	local thamSoCua = RaycastParams.new()
	thamSoCua.FilterType = Enum.RaycastFilterType.Exclude
	thamSoCua.RespectCanCollide = true
	local function oCua(i: number): Vector3?
		local vt = OrderService.ViTriDiem(i)
		if not vt then
			return nil
		end
		local kq = workspace:Raycast(Vector3.new(vt.cua.X, 14, vt.cua.Y), Vector3.new(0, -30, 0), thamSoCua)
		return Vector3.new(vt.cua.X, if kq then kq.Position.Y else 4, vt.cua.Y)
	end
	for i, b in N.AN_TAI_QUAN do
		local vt = if QuanAnVao.DS[i] then nil else oCua(i) -- quán có ghế ngồi ăn thì vào ngồi gọi món
		if vt then
			them("an", i, vt, OrderService.ViTriDiem(i).ten, { icon = b.icon, mon = b.ten, gia = b.gia, hoi = b.hoi })
		end
	end
	for _, i in N.CHO_MUA do
		local vt = oCua(i)
		if vt then
			them("mua", i, vt, OrderService.ViTriDiem(i).ten)
		end
	end
	for i, q in QuanTraDa.DS do
		them("mua", i, q.choMua, "Quầy cô chủ · " .. tostring(q.ten))
	end
	-- 5.6 Phần 5b (#154): sạp chợ Đồng Xuân (ăn vặt / tạp hoá / đồ shipper), xếp theo STT cho mã điểm cố định
	local sap: { BasePart } = {}
	for _, p in CollectionService:GetTagged("DiemMuaCho") do
		if p:IsA("BasePart") and p:IsDescendantOf(workspace) and typeof(p:GetAttribute("STT")) == "number" then
			table.insert(sap, p)
		end
	end
	table.sort(sap, function(a, b)
		return (a:GetAttribute("STT") :: number) < (b:GetAttribute("STT") :: number)
	end)
	local soAnVat, tongAnVat = 0, 0
	for _, p in sap do
		if p:GetAttribute("Kieu") == "AnVat" then
			tongAnVat += 1
		end
	end
	for _, p in sap do
		local ma = N.MA_DIEM_CHO + (p:GetAttribute("STT") :: number)
		local kieu = p:GetAttribute("Kieu")
		local vt = p.Position
		if kieu == "AnVat" then
			soAnVat += 1
			-- mỗi sạp 1 món; ít sạp hơn món thì sạp cuối bán hết các món còn lại (25/12, anh: "bánh bao và chè đỗ đen
			-- cho cùng 1 sạp"). Nhiều món 1 sạp: mỗi món 1 điểm xếp dọc quầy cách 3,2 studs (đứng lệch bên nào hiện món đó),
			-- mã món thứ 2 trở đi = mã sạp + 500·(thứ tự − 1).
			local dsMon = { (soAnVat - 1) % #N.AN_VAT_CHO + 1 }
			if soAnVat == tongAnVat and tongAnVat < #N.AN_VAT_CHO then
				for j = soAnVat + 1, #N.AN_VAT_CHO do
					table.insert(dsMon, j)
				end
			end
			local lx, lz = (p:GetAttribute("LX") :: number?) or 0, (p:GetAttribute("LZ") :: number?) or 1
			local ngang = Vector3.new(-lz, 0, lx)
			for j, iMon in dsMon do
				local b = N.AN_VAT_CHO[iMon]
				local maMon = ma + 500 * (j - 1)
				local vtMon = vt + ngang * ((j - (#dsMon + 1) / 2) * 3.2)
				anVatCho[maMon] = b
				them("an", maMon, vtMon, "Sạp ăn vặt · Chợ Đồng Xuân", { icon = b.icon, mon = b.ten, gia = b.gia, hoi = b.hoi })
			end
		elseif kieu == "TapHoa" then
			them("mua", ma, vt, "Sạp tạp hoá · Chợ Đồng Xuân")
		end
		table.insert(ds2, { loai = "chao", diem = ma, x = vt.X, y = vt.Y, z = vt.Z, kieu = "Cho" .. tostring(kieu),
			lx = p:GetAttribute("LX"), lz = p:GetAttribute("LZ") })
	end
	-- 5.8 (#157): hàng rong trên vỉa hè, chỉ bán trong giờ rao (tu / den: client ẩn nút ngoài giờ, server kiểm lại lúc mua)
	for i, r in HangRong.DS do
		if r.mon and r.p then
			local ma = HangRong.MA_DIEM + i
			hangRong[ma] = r.mon
			them("an", ma, r.p, "Hàng rong", { icon = r.mon.icon, mon = r.mon.ten, gia = r.mon.gia, hoi = r.mon.hoi,
				tu = HangRong.GIO_TU, den = HangRong.GIO_DEN })
		end
	end
	-- 5.6 Phần 4b: chỗ chủ quán chào (client tự chào khi bước tới gần, không gửi gì lên server)
	for _, c in QuanAnVao.CHAO do
		table.insert(ds2, { loai = "chao", diem = c.diem, x = c.x, y = c.y, z = c.z, kieu = c.kieu, lx = c.lx, lz = c.lz })
	end
	-- client đọc 1 lần (Attribute chuỗi JSON trên thư mục Remotes, có sẵn ở mọi máy)
	R:SetAttribute("DiemAnMua", HttpService:JSONEncode(ds2))
end

-- ===================== TIN ĐỒN QUÁN TRÀ ĐÁ (chỉ giao thông, không bao giờ nói về CSGT — #30) =====================
-- 5.1: câu nằm ở Shared/CauThoai (BA_CHU_QUAN) — sửa lời ở đó
local BCQ = CauThoai.BA_CHU_QUAN
local CAU_DON: { [string]: { string } } = BCQ.TinDon
local CAU_CHUNG: { string } = BCQ.ChuyenChung
-- 5.1: câu chém gió khi uống trà đá = chuyện chung + chuyện vui
local CAU_CHEM_GIO: { string } = table.clone(BCQ.ChuyenChung)
for _, cau in BCQ.ChuyenVui do
	table.insert(CAU_CHEM_GIO, cau)
end
local function tinDon(): string
	local gio = DongHo.Gio()
	local ung: { string } = {}
	for _, n in TacDuong.DiemNghen() do
		local mau = CAU_DON[n.loai]
		if mau and typeof(n.ten) == "string" and n.ten ~= "" then
			table.insert(ung, string.format(mau[math.random(1, #mau)], n.ten))
		end
	end
	if #ung > 0 and math.random() < 0.85 then
		local cau = ung[math.random(1, #ung)]
		return string.upper(string.sub(cau, 1, 1)) .. string.sub(cau, 2) -- "phố …" đầu câu → "Phố …"
	end
	if (gio >= 9.3 and gio < 10) or (gio >= 16.3 and gio < 17) then
		return if gio < 12 then CauThoai.Chon(BCQ.SapTrua) else CauThoai.Chon(BCQ.SapChieu)
	end
	if (gio >= 10.4 and gio < 10.75) or (gio >= 16.4 and gio < 16.75) then
		return CauThoai.Chon(BCQ.SapTanTruong)
	end
	return CAU_CHUNG[math.random(1, #CAU_CHUNG)]
end

-- ===================== NGỒI QUÁN TRÀ ĐÁ =====================
local function boCoc(nv: Model)
	nv:SetAttribute("CamCoc", nil)
	local coc = nv:FindFirstChild("CocTraDa")
	if coc then
		coc:Destroy()
	end
end
local function dungDay(player: Player, s: TT)
	local g = s.ghe
	-- Sửa 13/12 (🟡, rất có thể là lỗi #128 "thử chỉ thấy +20"): đứng dậy giữa chừng thì cộng nốt phần chưa hồi
	-- (đã trả tiền đủ). Trước đây phần còn lại bị xóa.
	if s.uongCon > 0 then
		datNL(player, s, s.nl + s.uongCon)
	end
	s.ghe, s.quan, s.uongCon = nil, nil, 0
	s.quanAn, s.choMon = nil, false
	player:SetAttribute("NgoiQuan", nil)
	player:SetAttribute("NgoiQuanAn", nil)
	local nv = player.Character
	if nv then
		boCoc(nv)
	end
	if g then
		local han = g:FindFirstChild("SeatWeld")
		if han then
			han:Destroy()
		end
	end
end

-- nuocMia = giờ server lúc nhận cốc nước mía trên xe (#158); nil = cốc trà đá ở quán
local function camCoc(nv: Model, nuocMia: number?)
	if nv:FindFirstChild("CocTraDa") then
		return
	end
	local tay = (nv:FindFirstChild("RightHand") or nv:FindFirstChild("Right Arm")) :: BasePart?
	if not tay then
		return
	end
	local coc = Instance.new("Part")
	coc.Name = "CocTraDa"
	coc.Shape = Enum.PartType.Cylinder
	coc.Size = Vector3.new(0.55, 0.36, 0.36)
	coc.Color = Color3.fromRGB(150, 95, 45)
	coc.Transparency = 0.15
	coc.Material = Enum.Material.SmoothPlastic
	coc.Massless = true
	coc.CanCollide = false
	coc.CanTouch = false
	coc.CanQuery = false
	coc.CastShadow = false
	if tay.Name == "RightHand" then
		-- R15: cốc nằm trong lòng bàn tay, đứng thẳng khi tay ở dáng cầm cốc trước ngực (Client/NangLuong:
		-- vai 20°, khuỷu 75°, xoay vào trong 30°). Số đo trong Studio 11/12.
		coc.CFrame = tay.CFrame * CFrame.new(0.025, -0.064, -0.117, 0.209, 0.866, 0.454, -0.115, 0.483, -0.868, -0.971, 0.129, 0.201)
	else
		-- R6: giữ cách cũ
		coc.CFrame = tay.CFrame * CFrame.new(0, -(tay.Size.Y / 2 - 0.1), -0.15) * CFrame.Angles(0, 0, math.pi / 2)
	end
	local han = Instance.new("WeldConstraint")
	han.Part0, han.Part1 = tay, coc
	han.Parent = coc
	if nuocMia then
		-- cốc nhựa cao hơn, có nắp + ống hút (trục X của khối trụ = chiều đứng của cốc)
		coc.Size = Vector3.new(0.66, 0.42, 0.42)
		coc.Color = Color3.fromRGB(206, 214, 110)
		for _, k in { { 0.36, 0.08, 0.46, Color3.fromRGB(245, 245, 240) }, { 0.58, 0.42, 0.08, Color3.fromRGB(226, 84, 70) } } do
			local p = coc:Clone()
			p:ClearAllChildren()
			p.Name = "Nap"
			p.Size = Vector3.new(k[2] :: number, k[3] :: number, k[3] :: number)
			p.Color = k[4] :: Color3
			p.Transparency = 0
			p.CFrame = coc.CFrame * CFrame.new(k[1] :: number, 0, 0)
			local h2 = Instance.new("WeldConstraint")
			h2.Part0, h2.Part1 = coc, p
			h2.Parent = p
			p.Parent = coc
		end
	end
	coc.Parent = nv
	nv:SetAttribute("CamCoc", nuocMia or true)
end

local function ngoiQuanAn(player: Player, s: TT, ghe: Seat, i: number)
	if XeService.DangLai(player) then
		return
	end
	if OrderService.CoDon(player) then
		gui(player, "Nhac", "Đang chạy đơn: giao xong rồi hãy ngồi ăn nhé")
		return
	end
	local h = hrp(player)
	local nv = player.Character
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	if not h or not hum or hum.Health <= 0 or (h.Position - ghe.Position).Magnitude > 9 then
		return
	end
	if s.ghe then
		dungDay(player, s)
	end
	ghe:Sit(hum)
	s.ghe, s.quanAn = ghe, i
	player:SetAttribute("NgoiQuanAn", i)
	task.delay(0.8, function()
		if s.ghe == ghe then
			gui(player, "ChuQuan", CauThoai.Chon(CauThoai.CHU_QUAN.MoiNgoi))
		end
	end)
end

local function ngoi(player: Player, s: TT, ghe: any)
	if typeof(ghe) ~= "Instance" or not ghe:IsA("Seat") or ghe.Occupant then
		return
	end
	-- 5.6 Phần 4b: ghế trong quán ăn / cà phê vào được
	local qa = ghe:GetAttribute("QuanAn")
	if typeof(qa) == "number" and QuanAnVao.DS[qa] and CollectionService:HasTag(ghe, "GheQuanAn") then
		ngoiQuanAn(player, s, ghe, qa)
		return
	end
	local q = ghe:GetAttribute("Quan")
	if typeof(q) ~= "number" or not QuanTraDa.DS[q] or XeService.DangLai(player) or OrderService.CoDon(player) then
		if OrderService.CoDon(player) then
			gui(player, "Nhac", "Đang chạy đơn: giao xong rồi hãy ngồi uống trà nhé")
		end
		return
	end
	local h = hrp(player)
	local nv = player.Character
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	if not h or not hum or hum.Health <= 0 or (h.Position - ghe.Position).Magnitude > 9 then
		return
	end
	if s.ghe then
		dungDay(player, s)
	end
	ghe:Sit(hum)
	s.ghe, s.quan = ghe, q
	player:SetAttribute("NgoiQuan", q)
	-- 5.1: cô chủ quán mời ngồi
	task.delay(1, function()
		if s.ghe == ghe then
			gui(player, "TinDon", CauThoai.Chon(BCQ.MoiNgoi))
		end
	end)
end

local function uong(player: Player, s: TT, ma: any)
	local goi = if ma == "TraDa" then N.TRA_DA elseif ma == "HuongDuong" then N.HUONG_DUONG else nil
	if not goi or not s.ghe or not s.quan or s.khoa then -- chỉ ở quán trà đá (5.6: không gọi trà ở quán ăn)
		return
	end
	if s.uongCon > 0.5 then
		gui(player, "Nhac", "Uống hết cốc này đã nhé")
		return
	end
	if s.nl >= N.TOI_DA - 0.5 and ma == "TraDa" then
		gui(player, "Nhac", "Đang khỏe re, chưa cần uống đâu")
		return
	end
	s.khoa = true
	local ok = EconomyService.TruTien(player, goi.gia, "Quán trà đá: " .. goi.ten)
	s.khoa = false
	if not ok then
		gui(player, "Nhac", "Không đủ tiền · " .. DonVi.DinhDangTien(goi.gia))
		return
	end
	s.uongCon = goi.hoi
	s.uongToc = goi.hoi / N.GIAY_UONG
	local nv = player.Character
	if nv then
		camCoc(nv)
	end
	-- Sửa 13/12 (🟡): báo số hồi thật (gần đầy thì không còn +40 thật)
	local hoiThat = math.max(0, math.floor(math.min(goi.hoi, N.TOI_DA - s.nl) + 0.5))
	gui(player, "Nhac", string.format("%s · −%s · đang hồi +%d", goi.ten, DonVi.DinhDangTien(goi.gia), hoiThat))
	if ma == "HuongDuong" then
		task.delay(2.5, function()
			if s.ghe then
				gui(player, "TinDon", tinDon())
			end
		end)
	else
		-- 5.1: uống trà đá thì cô chủ quán chém gió 1 câu (không phải tin đồn đường)
		task.delay(2.5, function()
			if s.ghe then
				gui(player, "TinDon", CauThoai.Chon(CAU_CHEM_GIO))
			end
		end)
	end
end

-- cụng ly: người bấm trong 5 giây gần nhất, cùng ngồi 1 quán
local function cungLy(player: Player, s: TT)
	if not s.ghe or not s.quan then
		return
	end
	local bayGio = os.clock()
	s.cungLuc = bayGio
	local nhom: { Player } = {}
	for p2, s2 in ds do
		if s2.quan == s.quan and s2.ghe and bayGio - s2.cungLuc <= N.CUNG_LY_CUA_SO then
			table.insert(nhom, p2)
		end
	end
	if #nhom < 2 then
		-- mời người cùng quán
		for p2, s2 in ds do
			if p2 ~= player and s2.quan == s.quan and s2.ghe then
				gui(p2, "MoiCungLy", player.DisplayName)
			end
		end
		gui(player, "Nhac", "🥤 Chờ người cùng quán bấm Cụng ly trong 5 giây…")
		return
	end
	local ids = {}
	for _, p2 in nhom do
		local s2 = ds[p2]
		s2.cungLuc = 0 -- xong nhóm này
		table.insert(ids, p2.UserId)
		local nv = p2.Character
		if nv then
			camCoc(nv)
			nv:SetAttribute("CungLyDen", workspace:GetServerTimeNow() + 2.6)
		end
		if bayGio >= s2.cungCho then
			s2.cungCho = bayGio + N.CUNG_LY_CHO
			NangLuong.Cong(p2, N.CUNG_LY_HOI)
		end
	end
	local q = QuanTraDa.DS[s.quan]
	-- báo cho mọi người ở gần quán (để thấy cả nhóm giơ cốc, nghe "1, 2, 3, Dô!")
	for _, p3 in Players:GetPlayers() do
		local h3 = hrp(p3)
		if h3 and q and (h3.Position - q.F.Position).Magnitude < 150 then
			gui(p3, "CungLy", ids, s.quan)
		end
	end
end

-- ===================== MUA / DÙNG ĐỒ, ĂN TẠI QUÁN =====================
local function ganDiem(player: Player, loai: string, i: number, banKinh: number): boolean
	local t = DIEM_AN_MUA[i * 10 + (if loai == "an" then 1 else 2)]
	local h = hrp(player)
	return t ~= nil and h ~= nil and (h.Position - Vector3.new(t.x, t.y, t.z)).Magnitude <= banKinh
end

local function mua(player: Player, s: TT, ma: any, i: any)
	local mon = if typeof(ma) == "string" then N.DO[ma] else nil
	if not mon or typeof(i) ~= "number" or s.khoa then
		return
	end
	-- đứng ở quầy (bà chủ quán trà đá / tạp hóa / siêu thị / 24h) hoặc đang ngồi trong quán trà đá
	if not (ganDiem(player, "mua", i, 16) or (s.quan == i and s.ghe)) then
		gui(player, "Nhac", "Ra quầy rồi hãy mua nhé")
		return
	end
	local t = tui(player)
	if (t[ma] or 0) >= N.TUI_TOI_DA then
		gui(player, "Nhac", string.format("Túi đầy rồi (tối đa %d %s)", N.TUI_TOI_DA, mon.ten))
		return
	end
	s.khoa = true
	local ok = EconomyService.TruTien(player, mon.gia, "Mua " .. mon.ten)
	s.khoa = false
	if not ok then
		gui(player, "Nhac", "Không đủ tiền · " .. DonVi.DinhDangTien(mon.gia))
		return
	end
	t[ma] = (t[ma] or 0) + 1
	dayTui(player)
	gui(player, "Nhac", string.format("Đã mua %s · −%s · trong túi %d/%d", mon.ten, DonVi.DinhDangTien(mon.gia), t[ma], N.TUI_TOI_DA))
	if i > N.MA_DIEM_CHO then
		gui(player, "ChuQuan", CauThoai.Chon(CauThoai.CHU_QUAN.BanCho)) -- 5.6 Phần 5b: chủ sạp chợ cảm ơn
	end
end

local function dung(player: Player, s: TT, ma: any)
	local mon = if typeof(ma) == "string" then N.DO[ma] else nil
	local t = tui(player)
	if not mon or (t[ma] or 0) <= 0 then
		return
	end
	local bayGio = workspace:GetServerTimeNow()
	if ma == "KhanLanh" then
		local cho = player:GetAttribute("KhanChoDen")
		if typeof(cho) == "number" and bayGio < cho then
			gui(player, "Nhac", string.format("Khăn lạnh: chờ %d giây nữa", math.ceil(cho - bayGio)))
			return
		end
		t[ma] -= 1
		player:SetAttribute("KhanChoDen", bayGio + mon.cho)
		NangLuong.Cong(player, mon.hoi)
		gui(player, "Nhac", string.format("🧊 Lau mặt mát lạnh · +%d năng lượng", mon.hoi))
	elseif ma == "SamSet" then
		local den = player:GetAttribute("SamSetDen")
		if typeof(den) == "number" and bayGio < den then
			gui(player, "Nhac", "Đang có tác dụng rồi, uống thêm không nhanh hơn đâu")
			return
		end
		t[ma] -= 1
		player:SetAttribute("SamSetDen", bayGio + mon.giay)
		gui(player, "Nhac", string.format("⚡ Sấm Sét: %d giây tăng tốc nhanh gấp rưỡi · hết thì mệt hơn (−%d)", mon.giay, mon.mat))
	end
	dayTui(player)
end

local CHO_BAM = 1 -- giây
local function an(player: Player, s: TT, i: any)
	if typeof(i) ~= "number" or s.khoa or os.clock() - s.muaLuc < CHO_BAM then
		return
	end
	local b = N.AN_TAI_QUAN[i] or anVatCho[i] or hangRong[i] -- 5.6 Phần 5b: món ăn vặt ở sạp chợ · 5.8: hàng rong
	if not b or XeService.DangLai(player) or not ganDiem(player, "an", i, 16) then
		return
	end
	if hangRong[i] and not HangRong.DangBan(DongHo.Gio()) then
		gui(player, "Nhac", "Hàng rong nghỉ rồi, 6 giờ sáng lại bán")
		return
	end
	if OrderService.CoDon(player) then
		gui(player, "Nhac", "Đang chạy đơn: giao xong rồi hãy ăn nhé")
		return
	end
	if s.nl >= N.TOI_DA - 0.5 then
		gui(player, "Nhac", "No căng rồi, để lúc khác ăn")
		return
	end
	s.khoa = true
	local ok = EconomyService.TruTien(player, b.gia, (if hangRong[i] then "Hàng rong: " else "Ăn tại quán: ") .. b.ten)
	s.khoa = false
	if not ok then
		gui(player, "Nhac", "Không đủ tiền · " .. DonVi.DinhDangTien(b.gia))
		return
	end
	s.muaLuc = os.clock()
	NangLuong.Cong(player, b.hoi)
	gui(player, "DaAn", { icon = b.icon, ten = b.ten, gia = b.gia, hoi = b.hoi })
	if anVatCho[i] then
		gui(player, "ChuQuan", CauThoai.Chon(CauThoai.CHU_QUAN.BanCho)) -- 5.6 Phần 5b: chủ sạp chợ cảm ơn
	elseif hangRong[i] then
		gui(player, "NguoiRong", i, false, CauThoai.Chon(CauThoai.HANG_RONG.CamOn))
	end
end

-- 5.8 Phần 4 (#157): mua nước mía ngay trên xe khi đang kẹt. Đang chạy đơn vẫn mua được (không phải xuống xe).
-- Sửa 25/12 (#158): bấm mua → người bán đi tới cạnh xe → đưa cốc, LÚC ĐÓ mới trừ tiền → mình uống từng ngụm, mỗi ngụm hồi 1 phần.
-- Xe chạy đi trước khi nhận cốc: không mất tiền. Chạy đi lúc đang uống: cộng nốt phần còn lại.
local TAC = HangRong.TAC
local function dangDung(player: Player, cho: Vector3?): BasePart?
	local h = hrp(player)
	if not h or not XeService.DangLai(player) then
		return nil
	end
	local v = h.AssemblyLinearVelocity
	if Vector2.new(v.X, v.Z).Magnitude > TAC.TOC_DUNG + 1 then
		return nil
	end
	if cho and Vector2.new(h.Position.X - cho.X, h.Position.Z - cho.Z).Magnitude > 3 then
		return nil
	end
	return h
end

local function uongNuocMia(player: Player, s: TT, nv: Model, cho: Vector3)
	local mon = TAC.MON
	local con = mon.hoi
	task.wait(0.5) -- kéo cốc về trước ngực (Client/NangLuong KEO)
	for k = 1, TAC.NGUM do
		task.wait(TAC.GIAY_NGUM / 2)
		if ds[player] ~= s then
			return
		end
		if not dangDung(player, cho) or player.Character ~= nv then
			break
		end
		local ngum = if k == TAC.NGUM then con else math.floor(mon.hoi / TAC.NGUM)
		con -= ngum
		NangLuong.Cong(player, ngum)
		task.wait(TAC.GIAY_NGUM / 2)
	end
	if ds[player] ~= s then
		return
	end
	if con > 0 then
		NangLuong.Cong(player, con)
	else
		task.wait(0.35) -- hạ tay xuống
	end
	if nv.Parent and typeof(nv:GetAttribute("CamCoc")) == "number" then
		boCoc(nv)
	end
end

local function muaTac(player: Player, s: TT, id: any)
	if typeof(id) ~= "number" or s.khoa or os.clock() - s.muaLuc < CHO_BAM or not XeService.DangLai(player) then
		return
	end
	local nv = player.Character
	if not nv or player:GetAttribute("ChoNuocMia") or nv:GetAttribute("CamCoc") then
		return -- đang chờ / đang uống cốc trước
	end
	local cho = HangRongTac.ViTri(id)
	local h = hrp(player)
	if not cho or not h then
		return
	end
	local kc = Vector2.new(h.Position.X - cho.X, h.Position.Z - cho.Z).Magnitude
	if kc > TAC.TAM_MUA + 3 then
		return
	end
	if not dangDung(player) then
		gui(player, "Nhac", "Dừng hẳn xe rồi hãy mua nhé")
		return
	end
	if s.nl >= N.TOI_DA - 0.5 then
		gui(player, "Nhac", "Đang khỏe re, chưa cần uống đâu")
		return
	end
	local mon = TAC.MON
	if (tonumber(player:GetAttribute("Tien")) or 0) < mon.gia then
		gui(player, "Nhac", "Không đủ tiền · " .. DonVi.DinhDangTien(mon.gia))
		return
	end
	local t0 = workspace:GetServerTimeNow() + 0.15 -- chờ tin tới các máy
	local tMang = HangRong.GiayMang(kc)
	if not HangRongTac.NhanKhach(id, t0 + 2 * tMang + TAC.DUA + 0.5) then
		gui(player, "Nhac", "Chị đang bán dở cho người khác, chờ một chút nhé")
		return
	end
	s.muaLuc = os.clock()
	player:SetAttribute("ChoNuocMia", true)
	local choXe = h.Position
	local phia = if (cho - choXe):Dot(h.CFrame.RightVector) >= 0 then 1 else -1
	R:FireAllClients("TacMang", id, player.UserId, { t0 = t0, tMang = tMang, phia = phia })
	gui(player, "NguoiRong", id, true, CauThoai.Chon(CauThoai.HANG_RONG.TacCoNgay))

	task.spawn(function()
		local tNhan = t0 + tMang + TAC.NHAN
		task.wait(math.max(tNhan - 0.6 - workspace:GetServerTimeNow(), 0))
		local function hut(chu: string?)
			player:SetAttribute("ChoNuocMia", nil)
			nv:SetAttribute("CamCoc", nil)
			R:FireAllClients("TacHuy", id, player.UserId)
			if player.Parent then
				if chu then
					gui(player, "Nhac", chu)
				else
					gui(player, "NguoiRong", id, true, CauThoai.Chon(CauThoai.HANG_RONG.TacHut))
				end
			end
		end
		if ds[player] ~= s or player.Character ~= nv or not dangDung(player, choXe) then
			hut()
			return
		end
		nv:SetAttribute("NhanCocPhia", phia)
		nv:SetAttribute("CamCoc", tNhan) -- mọi máy: với tay ra nhận
		task.wait(math.max(tNhan - workspace:GetServerTimeNow(), 0))
		if ds[player] ~= s or player.Character ~= nv or s.khoa or not dangDung(player, choXe) then
			hut()
			return
		end
		s.khoa = true
		local ok = EconomyService.TruTien(player, mon.gia, "Hàng rong: " .. mon.ten)
		s.khoa = false
		if not ok then
			hut("Không đủ tiền · " .. DonVi.DinhDangTien(mon.gia))
			return
		end
		s.muaLuc = os.clock()
		camCoc(nv, tNhan)
		player:SetAttribute("ChoNuocMia", nil)
		gui(player, "Nhac", string.format("%s Uống %s mát quá · −%s · +%d⚡", mon.icon, mon.ten, DonVi.DinhDangTien(mon.gia), mon.hoi))
		gui(player, "NguoiRong", id, true, CauThoai.Chon(CauThoai.HANG_RONG.TacCamOn))
		uongNuocMia(player, s, nv, choXe)
	end)
end

-- 5.6 Phần 4b (#151): gọi món khi ngồi trong quán ăn vào được
local function goiMon(player: Player, s: TT, k: any)
	local i = s.quanAn
	local td = if i then N.THUC_DON[i] else nil
	local mon = if td and typeof(k) == "number" then td[k] else nil
	local ghe = s.ghe
	if not mon or not ghe or s.khoa then
		return
	end
	if s.choMon or s.uongCon > 0.5 then
		gui(player, "Nhac", "Ăn hết phần này đã nhé")
		return
	end
	if s.nl >= N.TOI_DA - 0.5 then
		gui(player, "Nhac", "No căng rồi, để lúc khác ăn")
		return
	end
	s.khoa = true
	local ok = EconomyService.TruTien(player, mon.gia, "Ngồi ăn: " .. mon.ten)
	s.khoa = false
	if not ok then
		gui(player, "Nhac", "Không đủ tiền · " .. DonVi.DinhDangTien(mon.gia))
		return
	end
	s.choMon = true
	gui(player, "ChuQuan", CauThoai.Dien(CauThoai.Chon(CauThoai.CHU_QUAN.GoiMon), { mon = mon.ten }))
	local cho = N.CHO_MANG_RA
	local duong = QuanAnVao.DuongBung(ghe)
	if duong then -- 25/12 (#160): chủ quán đi bộ bưng ra tận bàn, tới nơi mới tính là có món
		cho = N.BUNG.CHUAN_BI + duong.dai / N.BUNG.TOC + N.BUNG.DAT
		gui(player, "BungMon", { dg = duong.dg, ban = duong.ban, luc = workspace:GetServerTimeNow() + N.BUNG.CHUAN_BI,
			toc = N.BUNG.TOC, coc = mon.coc == true, hinh = mon.hinh })
	end
	task.delay(cho, function()
		if ds[player] ~= s then
			return -- đã rời game
		end
		s.choMon = false
		if s.ghe ~= ghe then
			NangLuong.Cong(player, mon.hoi) -- đứng dậy trước khi món ra: đã trả tiền nên vẫn cộng đủ
			return
		end
		s.uongCon = mon.hoi
		s.uongToc = mon.hoi / N.GIAY_AN
		local hoiThat = math.max(0, math.floor(math.min(mon.hoi, N.TOI_DA - s.nl) + 0.5))
		gui(player, "MangMon", { coc = mon.coc == true, icon = mon.icon, ten = mon.ten, hinh = mon.hinh })
		-- 25/12 (#160): trà chanh trước Nhà thờ thì cầm cốc trên tay như trà đá (đứng dậy thì bỏ cốc)
		local nv = player.Character
		if mon.hinh == "TraChanh" and nv then
			camCoc(nv)
			local coc = nv:FindFirstChild("CocTraDa")
			if coc and coc:IsA("BasePart") then
				coc.Color = Color3.fromRGB(214, 200, 96)
			end
		end
		local cau = CauThoai.CHU_QUAN
		gui(player, "ChuQuan", CauThoai.Dien(CauThoai.Chon(if mon.coc then cau.MangRaCoc elseif mon.hinh == "HuongDuong" then cau.MangRaHat else cau.MangRa), { mon = mon.ten }))
		gui(player, "Nhac", string.format("%s %s · −%s · đang hồi +%d", mon.icon, mon.ten, DonVi.DinhDangTien(mon.gia), hoiThat))
	end)
end

local function xuLy(player: Player, lenh: any, a: any, b: any)
	if not RemoteGuard.LaChuoi(lenh, 12) then
		return
	end
	local s = ds[player]
	if not s then
		return
	end
	if lenh == "Ngoi" then
		ngoi(player, s, a)
	elseif lenh == "Uong" then
		uong(player, s, a)
	elseif lenh == "DungDay" then
		dungDay(player, s)
	elseif lenh == "CungLy" then
		cungLy(player, s)
	elseif lenh == "Mua" then
		mua(player, s, a, b)
	elseif lenh == "Dung" then
		dung(player, s, a)
	elseif lenh == "An" then
		an(player, s, a)
	elseif lenh == "Goi" then
		goiMon(player, s, a)
	elseif lenh == "MuaTac" then
		muaTac(player, s, a)
	end
end

-- ===================== VÒNG TỤT / HỒI (2 lần / giây) =====================
local thamSoSan = RaycastParams.new()
thamSoSan.FilterType = Enum.RaycastFilterType.Exclude
local khuNha = workspace:FindFirstChild("Khu1") and workspace.Khu1:FindFirstChild("Nha")
local nhaTro = workspace:FindFirstChild("Khu1") and workspace.Khu1:FindFirstChild("NhaTro")
local function trongNha(p: Instance): boolean
	return (khuNha ~= nil and p:IsDescendantOf(khuNha)) or (nhaTro ~= nil and p:IsDescendantOf(nhaTro))
end

local function vong(dt: number)
	local bayGio = workspace:GetServerTimeNow()
	for player, s in ds do
		local h = hrp(player)
		local nl = s.nl
		-- đang ngồi quán mà ghế không còn (nhảy khỏi ghế, xe tới đón…) → coi như đứng dậy
		if s.ghe and s.ghe.Occupant == nil then
			dungDay(player, s)
			nl = s.nl -- dungDay vừa cộng nốt phần trà chưa hồi
		end
		if s.ghe and s.uongCon > 0 then
			local them = math.min(s.uongCon, s.uongToc * dt)
			s.uongCon -= them
			nl += them
		end
		if h then
			if XeService.DangLai(player) then
				if os.clock() - s.tacLuc > 2 then
					s.tacLuc = os.clock()
					local ok, muc = pcall(TacDuong.MucTai, h.Position, h.CFrame.LookVector)
					s.laTac = ok and typeof(muc) == "number" and muc >= 2 and muc <= 3
				end
				-- 4.8 (#134): mưa mà không mặc bộ đồ đi mưa thì tụt nhanh hơn (DoShipperService gắn hàm HeSoThem)
				local hsThem = 1
				local f = NangLuong.HeSoThem
				if f then
					local ok, hs = pcall(f, player)
					if ok and typeof(hs) == "number" then
						hsThem = hs
					end
				end
				nl -= N.TUT_MOI_PHUT_LAI / 60 * dt * (if s.laTac then N.TUT_TAC else 1) * hsThem
				s.sanY = nil
			else
				-- leo cầu thang: chỉ tính độ cao của SÀN dưới chân tăng lên trong nhà tập thể / nhà trọ (nhảy không tính)
				thamSoSan.FilterDescendantsInstances = { player.Character :: Instance }
				local kq = workspace:Raycast(h.Position, Vector3.new(0, -8, 0), thamSoSan)
				if kq then
					local y = kq.Position.Y
					if s.sanY and y > s.sanY + 0.2 and trongNha(kq.Instance) then
						s.tich += y - s.sanY
						if s.tich >= N.CAO_MOI_TANG then
							s.tich -= N.CAO_MOI_TANG
							local nang = player.Character and player.Character:GetAttribute("HangNang")
							nl -= N.TUT_MOI_TANG * (if nang then 2 else 1)
						end
					end
					s.sanY = y
				end
			end
		end
		-- Sấm Sét hết tác dụng: mệt hơn
		local den = player:GetAttribute("SamSetDen")
		if typeof(den) == "number" and bayGio >= den then
			player:SetAttribute("SamSetDen", nil)
			nl -= N.DO.SamSet.mat
			gui(player, "Nhac", string.format("⚡ Hết tác dụng Sấm Sét · mệt hơn (−%d năng lượng)", N.DO.SamSet.mat))
		end
		if nl ~= s.nl then
			datNL(player, s, nl)
		end
	end
end

-- ===================== KHỞI ĐỘNG =====================
local function vao(player: Player)
	task.spawn(function()
		if not DuLieuNguoiChoi.ChoSanSang(player, 90) then
			return
		end
		local du = hoSo(player)
		local nl = if du and typeof(du.NangLuong) == "number" then du.NangLuong else N.TOI_DA
		local s: TT = { nl = nl, tich = 0, sanY = nil, uongCon = 0, uongToc = 0, quan = nil, ghe = nil,
			cungLuc = 0, cungCho = 0, tacLuc = 0, laTac = false, khoa = false, muaLuc = 0, quanAn = nil, choMon = false }
		ds[player] = s
		datNL(player, s, nl)
		dayTui(player)
	end)
end

function NangLuong.BatDau()
	QuanTraDa.Dung()
	QuanAnVao.Dung() -- 5.6 Phần 4b: ghế ngồi ăn trong quán vào được (trước dungDanhSachDiem: quán có ghế bỏ nút ăn ở quầy)
	dungDanhSachDiem()
	HangRongTac.BatDau() -- 5.8 Phần 4: người bán nước cạnh dòng xe tắc
	RemoteGuard.KetNoi(R, { ten = "NangLuong", soLan = 12, trongGiay = 4 }, xuLy)
	Players.PlayerAdded:Connect(vao)
	for _, player in Players:GetPlayers() do
		vao(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		local s = ds[player]
		if s then
			dungDay(player, s)
		end
		ds[player] = nil
	end)
	-- bị bom đơn đồ ăn: "ăn luôn cho đỡ phí" (+20)
	OrderService.KhiBomAn = function(player: Player)
		NangLuong.Cong(player, N.BOM_AN_HOI)
	end
	local tich = 0
	RunService.Heartbeat:Connect(function(dt: number)
		tich += dt
		if tich >= 0.5 then
			vong(tich)
			tich = 0
		end
	end)
	-- CHỈ TRONG STUDIO: _NangLuong:Invoke("Dat", userId, so) · ("Xem", userId) · ("TuiDay", userId)
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_NangLuong"
		bf.OnInvoke = function(lenh: string, userId: number, so: any): any
			local player = Players:GetPlayerByUserId(userId)
			local s = player and ds[player]
			if not player or not s then
				return "không có người chơi"
			end
			if lenh == "Dat" and typeof(so) == "number" then
				datNL(player, s, so)
			elseif lenh == "TuiDay" then
				local t = tui(player)
				t.KhanLanh, t.SamSet = N.TUI_TOI_DA, N.TUI_TOI_DA
				dayTui(player)
			end
			return string.format("nl=%.1f quan=%s uong=%.1f tac=%s", s.nl, tostring(s.quan), s.uongCon, tostring(s.laTac))
		end
		bf.Parent = ServerStorage
	end
end

return NangLuong
