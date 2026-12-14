--!strict
-- NgayDauService (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 5.2 "Ngày đầu đi ship"
-- Phần hướng dẫn mở đầu cho người chơi MỚI: Anh Mười (vừa đón mình ở bến xe về tới nhà trọ) dúi 20.000đ tiền ăn sáng (#81),
-- dạy lên xe, dẫn ra cây xăng chỉ cách đổ xăng, dạy nhận + giao đơn đầu tiên, rồi rủ ra quán trà đá, mời 1 cốc.
--   • SERVER giữ bước hiện tại và tự kiểm tra điều kiện qua bước (đang lái xe, tới cây xăng, đã nhận đơn, đã giao đơn,
--     đã ngồi quán). Client chỉ gửi ý định: "San" (giao diện sẵn sàng), "TiepTuc" (đọc xong lời thoại), "BoQua" (bỏ qua
--     cả phần hướng dẫn), "BoQuaBuoc" (chỉ bước ra quán trà đá: để lúc khác).
--   • 20.000đ tiền ăn sáng cộng qua EconomyService đúng 1 lần (cờ NgayDau.DaNhanTien trong hồ sơ). Bỏ qua hướng dẫn
--     vẫn được nhận. Hồ sơ mới bắt đầu với 0đ (DuLieuNguoiChoi.TIEN_KHOI_DAU = 0) nên tổng tiền khởi đầu vẫn là 20.000đ.
--   • Người chơi cũ (đã vào game trước bản 5.2) tự được đánh dấu xong ở DuLieuNguoiChoi (không phải chơi lại, không nhận thêm tiền).
--   • Trong lúc học lên xe / ra cây xăng / ra quán trà đá, app tạm không nổ đơn: Attribute "NgayDauChanDon" trên Player
--     (OrderService.duDieuKien đọc). Bước nhận + giao đơn thì đơn nổ như bình thường.
--   • Tiến độ lưu trong hồ sơ (NgayDau.Buoc): thoát giữa chừng thì lần sau làm tiếp từ bước đó.
-- Lời thoại ở Shared/CauThoai (ANH_MUOI.NgayDau…). Mô hình Anh Mười do Client/NgayDau dựng trên máy người chơi (chỉ mình thấy).
--
-- Remote ReplicatedStorage/Remotes/NgayDau (server tự tạo):
--   client → server: ("San") · ("TiepTuc", soBuoc) · ("BoQua") · ("BoQuaBuoc", soBuoc)
--   server → client (chỉ hiển thị): ("Buoc", goi) · ("Nhac", chu) · ("Xong", daBoQua)
--     goi = { so, tong, ma, loai = "Thoai" | "Viec", trang = { chuoi… }, viec = chuoi, viTri = Vector3?, choBoQuaBuoc = bool }
--     viTri: chỗ Anh Mười đứng (Y = 0, client tự dò mặt đất); nil ở bước 1–3 = đứng trước mặt người chơi; "An" = ẩn.
-- Attribute trên Player (chỉ server ghi): NgayDauChanDon (true / nil), NgayDauXong (true khi đã xong hoặc bỏ qua).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")

local ServerModules = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")

local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any
local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any
local TramXang = require(Shared:WaitForChild("TramXang") :: ModuleScript) :: any
local N = require(Shared:WaitForChild("NangLuongChung") :: ModuleScript) :: any
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard") :: ModuleScript) :: any
local EconomyService = require(ServerModules:WaitForChild("EconomyService") :: ModuleScript) :: any
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi") :: ModuleScript) :: any
local XeService = require(ServerModules:WaitForChild("XeService") :: ModuleScript) :: any
local OrderService = require(ServerModules:WaitForChild("OrderService") :: ModuleScript) :: any
local NangLuong = require(ServerModules:WaitForChild("NangLuong") :: ModuleScript) :: any
local QuanTraDa = require(ServerModules:WaitForChild("QuanTraDa") :: ModuleScript) :: any

local NgayDauService = {}

-- ===================== CẤU HÌNH =====================
local TIEN_AN_SANG = 20000 -- #81 / #140: Anh Mười dúi 20.000đ "tiền ăn sáng" = tiền khởi đầu của người mới
local LY_DO_TIEN = "🛵 Anh Mười cho tiền ăn sáng" -- hiện nguyên văn trong sổ ví (SoThuNhap); < 64 byte
local XONG = 99 -- NgayDau.Buoc = 99: đã xong hoặc đã bỏ qua
local BAN_KINH_CAY_XANG = 45 -- studs (≈ 12,6 m) quanh chỗ Anh Mười đứng ở cây xăng là "đã tới"
local GIAY_DOC_TOI_THIEU = 0.6 -- chặn bấm "Tiếp" dồn (client gửi nhanh hơn thì bỏ qua)
local CHU_KY_KIEM_TRA = 0.5 -- giây: kiểm tra điều kiện các bước "Viec"

type Buoc = { ma: string, loai: string, chanDon: boolean, viec: string }
-- Thứ tự theo KẾ HOẠCH 5.2 ("dạy nhận đơn, đổ xăng, ngồi trà đá"); cây xăng đưa lên trước vì Cây xăng Phố 1 chỉ cách
-- nhà trọ ≈ 300 m (đạp ≈ 40 giây), còn sau khi giao đơn thì người chơi có thể ở rất xa cây xăng.
local BUOC: { Buoc } = {
	{ ma = "Chao", loai = "Thoai", chanDon = true, viec = "" },
	{ ma = "DuiTien", loai = "Thoai", chanDon = true, viec = "" },
	{ ma = "LenXe", loai = "Viec", chanDon = true, viec = "Bấm nút 🛵 ở góc trên bên phải: dắt xe ra, rồi lên xe" },
	{ ma = "DenCayXang", loai = "Viec", chanDon = true, viec = "Đạp xe tới chỗ Anh Mười đứng ở {ten}" },
	{ ma = "CayXang", loai = "Thoai", chanDon = true, viec = "" },
	{ ma = "NhanDon", loai = "Viec", chanDon = false, viec = "Ngồi trên xe chờ đơn kêu \"ting\" rồi bấm Nhận (chấm ở 📱 phải màu xanh)" },
	{ ma = "GiaoDon", loai = "Viec", chanDon = false, viec = "Theo đường xanh tới quán lấy hàng, rồi mang tới giao cho khách" },
	{ ma = "DenTraDa", loai = "Viec", chanDon = true, viec = "Tới {ten}, xuống xe rồi ngồi vào ghế nhựa" },
	{ ma = "TraDa", loai = "Thoai", chanDon = true, viec = "" },
	{ ma = "TamBiet", loai = "Thoai", chanDon = true, viec = "" },
}
local SO_BUOC = #BUOC
local function soCua(ma: string): number
	for i, b in BUOC do
		if b.ma == ma then
			return i
		end
	end
	warn("[NgayDau] không có bước " .. ma)
	return 0
end
local B_LEN_XE, B_DEN_CAY_XANG, B_NHAN_DON = soCua("LenXe"), soCua("DenCayXang"), soCua("NhanDon")
local B_GIAO_DON, B_DEN_TRA_DA, B_TRA_DA, B_TAM_BIET = soCua("GiaoDon"), soCua("DenTraDa"), soCua("TraDa"), soCua("TamBiet")

-- ===================== REMOTE =====================
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local remote = Remotes:FindFirstChild("NgayDau") :: RemoteEvent?
if not remote then
	local r = Instance.new("RemoteEvent")
	r.Name = "NgayDau"
	r.Parent = Remotes
	remote = r
end
local R = remote :: RemoteEvent

local function gui(player: Player, ...: any)
	if player.Parent == Players then
		R:FireClient(player, ...)
	end
end

-- ===================== TRẠNG THÁI =====================
type TT = {
	buoc: number,
	soDonGoc: number, -- số đơn đã giao lúc bắt đầu bước nhận đơn
	viTri: Vector3?, -- chỗ Anh Mười đứng (cây xăng / quán trà đá)
	tenCho: string, -- tên cây xăng / quán trà đá để điền vào việc cần làm
	luc: number, -- os.clock() lúc vào bước hiện tại
	daMoi: boolean, -- đã được mời trà đá (cộng năng lượng 1 lần)
}
local ds: { [Player]: TT } = {}

local function hoSoNgayDau(player: Player): { Buoc: number, DaNhanTien: boolean }?
	local du = DuLieuNguoiChoi.LayHoSo(player) :: any
	if du and typeof(du.NgayDau) == "table" then
		return du.NgayDau
	end
	return nil
end

local function hrp(player: Player): BasePart?
	local nv = player.Character
	return nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function soDonDaGiao(player: Player): number
	local v = player:GetAttribute("SoDonDaGiao")
	return if typeof(v) == "number" then v else 0
end

-- câu thứ i của 1 nhóm ANH_MUOI (sửa lời ở CauThoai mà xóa bớt câu thì tự chọn ngẫu nhiên trong nhóm)
local function cau(nhom: string, i: number?, thayThe: { [string]: any }?): string
	local ds2 = CauThoai.Lay("ANH_MUOI", nhom)
	if ds2 and i and ds2[i] then
		return CauThoai.Dien(ds2[i], thayThe)
	end
	return CauThoai.Noi("ANH_MUOI", nhom, thayThe)
end

-- lời thoại (các trang) của từng bước
local function trangCua(s: TT, ma: string): { string }
	local tien = DonVi.DinhDangTien(TIEN_AN_SANG)
	if ma == "Chao" then
		return { cau("NgayDauChao", 1), cau("NgayDauChao", 2) }
	elseif ma == "DuiTien" then
		return { cau("NgayDauDuiTien", nil, { tien = tien }) }
	elseif ma == "LenXe" then
		return { cau("NgayDauLenXe", 1) }
	elseif ma == "DenCayXang" then
		return { cau("NgayDauDiCayXang", 1) }
	elseif ma == "CayXang" then
		return { cau("NgayDauCayXang", 1), cau("NgayDauDoXang", 2) }
	elseif ma == "NhanDon" then
		return { cau("NgayDauNhanDon", 1), cau("NgayDauNhanDon", 2) }
	elseif ma == "GiaoDon" then
		return { cau("NgayDauNhanDon", 3) }
	elseif ma == "DenTraDa" then
		return { cau("NgayDauGiaoXong", 1), cau("NgayDauRuTraDa", 1, { quan = s.tenCho }) }
	elseif ma == "TraDa" then
		return { cau("NgayDauMoiTraDa", 1), cau("NgayDauTraDa") }
	elseif ma == "TamBiet" then
		return { cau("NgayDauTamBiet"), cau("LoiKhuyen", 1) }
	end
	return {}
end

local function guiBuoc(player: Player, s: TT)
	local b = BUOC[s.buoc]
	if not b then
		return
	end
	local viTri: any = nil
	if s.buoc >= B_DEN_CAY_XANG then
		viTri = s.viTri or "An"
	end
	if s.buoc == B_NHAN_DON or s.buoc == B_GIAO_DON then
		viTri = "An" -- lúc chạy đơn Anh Mười không đi theo; app Ship Phố tự chỉ đường
	end
	gui(player, "Buoc", {
		so = s.buoc,
		tong = SO_BUOC,
		ma = b.ma,
		loai = b.loai,
		trang = trangCua(s, b.ma),
		viec = CauThoai.Dien(b.viec, { ten = s.tenCho }),
		viTri = viTri,
		choBoQuaBuoc = s.buoc == B_DEN_TRA_DA,
	})
end

local function datChanDon(player: Player, chan: boolean)
	player:SetAttribute("NgayDauChanDon", if chan then true else nil)
end

-- đưa 20.000đ tiền ăn sáng (đúng 1 lần cho mỗi hồ sơ)
local function duaTienAnSang(player: Player)
	local nd = hoSoNgayDau(player)
	if not nd or nd.DaNhanTien then
		return
	end
	nd.DaNhanTien = true -- đặt cờ TRƯỚC khi cộng: gọi chồng (bấm 2 lần) không thể cộng 2 lần
	if EconomyService.CongTien(player, TIEN_AN_SANG, LY_DO_TIEN) then
		DuLieuNguoiChoi.LuuNgay(player)
	else
		nd.DaNhanTien = false -- cộng không được (ví chưa sẵn sàng) thì để lần sau
		warn("[NgayDau] Chưa cộng được tiền ăn sáng cho " .. player.Name)
	end
end

local function ketThuc(player: Player, s: TT?, daBoQua: boolean)
	duaTienAnSang(player) -- bỏ qua hướng dẫn vẫn được nhận tiền ăn sáng
	local nd = hoSoNgayDau(player)
	if nd then
		nd.Buoc = XONG
	end
	ds[player] = nil
	datChanDon(player, false)
	player:SetAttribute("NgayDauXong", true)
	DuLieuNguoiChoi.LuuNgay(player)
	gui(player, "Xong", daBoQua)
end

-- quán trà đá gần người chơi nhất
local function quanGanNhat(p: Vector3): (number?, any)
	local tot, totQ, kc = nil :: number?, nil :: any, math.huge
	for i, q in QuanTraDa.DS do
		local k = (Vector2.new(q.choMua.X, q.choMua.Z) - Vector2.new(p.X, p.Z)).Magnitude
		if k < kc then
			tot, totQ, kc = i, q, k
		end
	end
	return tot, totQ
end

local function datBuoc(player: Player, s: TT, so: number)
	if so > SO_BUOC then
		ketThuc(player, s, false)
		return
	end
	s.buoc = so
	s.luc = os.clock()
	local nd = hoSoNgayDau(player)
	if nd then
		nd.Buoc = so
	end
	local b = BUOC[so]
	datChanDon(player, b.chanDon)
	local h = hrp(player)
	if b.ma == "DuiTien" then
		duaTienAnSang(player)
	elseif b.ma == "DenCayXang" then
		local tram = TramXang.GanNhat(if h then h.Position else Vector3.zero, "Xang")
		if tram then
			local cho = tram.mat + tram.phap * 4 -- cạnh đảo bơm, không đứng giữa làn đổ xăng
			s.viTri = Vector3.new(cho.X, 0, cho.Y)
			s.tenCho = tram.ten
		else
			s.viTri, s.tenCho = nil, "cây xăng"
		end
	elseif b.ma == "NhanDon" then
		s.soDonGoc = soDonDaGiao(player)
		s.viTri = nil
	elseif b.ma == "DenTraDa" then
		local _, q = quanGanNhat(if h then h.Position else Vector3.zero)
		if q then
			-- Sửa 13/12: đứng ở khe giữa 2 bàn thấp, ngay trước mặt dãy ghế nhựa (trong quán, không bao giờ ra lòng đường —
			-- quán vỉa hè hẹp #39 bàn sát bó vỉa nên đứng trước bàn là đứng dưới đường)
			local p = q.choMua :: Vector3
			local g1, g2 = q.ghe[1] :: Seat?, q.ghe[#q.ghe] :: Seat?
			if g1 and g2 then
				local giua = (g1.Position + g2.Position) / 2
				local ban = g1.Parent and g1.Parent:FindFirstChild("BanThap") :: BasePart?
				local xa = if ban then (ban.Position - giua):Dot(g1.CFrame.LookVector) else 2.3
				p = giua + g1.CFrame.LookVector * xa
			end
			s.viTri = Vector3.new(p.X, 0, p.Z)
			s.tenCho = tostring(q.ten)
		else
			s.viTri, s.tenCho = nil, "quán trà đá"
		end
	elseif b.ma == "TraDa" then
		if not s.daMoi then
			s.daMoi = true
			NangLuong.Cong(player, N.TRA_DA.hoi) -- Anh Mười mời 1 cốc trà đá: hồi năng lượng như cốc trà đá thường, không trừ tiền
			gui(player, "Nhac", string.format("🍵 Anh Mười mời trà đá · +%d ⚡", N.TRA_DA.hoi))
		end
	end
	guiBuoc(player, s)
end

-- ===================== VÀO GAME =====================
local function vao(player: Player)
	if not DuLieuNguoiChoi.ChoSanSang(player, 90) or player.Parent ~= Players then
		return
	end
	local nd = hoSoNgayDau(player)
	if not nd then
		return
	end
	if nd.Buoc >= XONG then
		player:SetAttribute("NgayDauXong", true)
		-- người cũ đã nhận đủ tiền khởi đầu từ hồ sơ cũ; người bỏ qua đã nhận lúc bỏ qua
		return
	end
	local b = math.clamp(math.floor(nd.Buoc), 1, SO_BUOC)
	if b == B_GIAO_DON then
		b = B_NHAN_DON -- đơn không giữ qua lần vào game: nhận đơn mới
	end
	local s: TT = { buoc = b, soDonGoc = soDonDaGiao(player), viTri = nil, tenCho = "", luc = os.clock(), daMoi = false }
	ds[player] = s
	player:SetAttribute("NgayDauXong", false)
	-- chờ nhân vật xuất hiện để Anh Mười đứng đúng chỗ (tối đa 15 giây)
	local het = os.clock() + 15
	while not hrp(player) and player.Parent == Players and os.clock() < het do
		task.wait(0.2)
	end
	if ds[player] == s then
		datBuoc(player, s, b)
	end
end

-- ===================== Ý ĐỊNH TỪ CLIENT =====================
local function xuLy(player: Player, lenh: any, so: any)
	if not RemoteGuard.LaChuoi(lenh, 12) then
		return
	end
	local s = ds[player]
	if lenh == "San" then
		if s then
			guiBuoc(player, s)
		elseif player:GetAttribute("NgayDauXong") == true then
			gui(player, "Xong", false)
		end
		return
	end
	if not s then
		return
	end
	if lenh == "BoQua" then
		ketThuc(player, s, true)
	elseif lenh == "TiepTuc" then
		if not RemoteGuard.LaSoNguyen(so, 1, SO_BUOC) or so ~= s.buoc then
			return -- bấm "Tiếp" của bước cũ (mạng chậm): bỏ qua
		end
		if BUOC[s.buoc].loai ~= "Thoai" or os.clock() - s.luc < GIAY_DOC_TOI_THIEU then
			return
		end
		datBuoc(player, s, s.buoc + 1)
	elseif lenh == "BoQuaBuoc" then
		if RemoteGuard.LaSoNguyen(so, 1, SO_BUOC) and so == s.buoc and s.buoc == B_DEN_TRA_DA then
			datBuoc(player, s, B_TAM_BIET)
		end
	end
end

-- ===================== KIỂM TRA ĐIỀU KIỆN CÁC BƯỚC "VIỆC" =====================
local function kiemTra(player: Player, s: TT)
	local so = s.buoc
	if so == B_LEN_XE then
		if XeService.DangLai(player) then
			datBuoc(player, s, so + 1)
		end
	elseif so == B_DEN_CAY_XANG then
		local h = hrp(player)
		local vt = s.viTri
		if not vt then
			datBuoc(player, s, so + 1) -- không tìm thấy cây xăng (không xảy ra với bản đồ Khu 1): nói luôn
		elseif h and Vector2.new(h.Position.X - vt.X, h.Position.Z - vt.Z).Magnitude <= BAN_KINH_CAY_XANG then
			datBuoc(player, s, so + 1)
		end
	elseif so == B_NHAN_DON then
		if soDonDaGiao(player) > s.soDonGoc then
			datBuoc(player, s, B_DEN_TRA_DA) -- đã giao xong 1 đơn (vd nhận từ Chợ đơn)
		elseif OrderService.CoDon(player) then
			datBuoc(player, s, B_GIAO_DON)
		end
	elseif so == B_GIAO_DON then
		if soDonDaGiao(player) > s.soDonGoc then
			datBuoc(player, s, B_DEN_TRA_DA)
		elseif not OrderService.CoDon(player) then
			gui(player, "Nhac", "Đơn vừa rồi không thành, chờ đơn mới nhé")
			datBuoc(player, s, B_NHAN_DON)
		end
	elseif so == B_DEN_TRA_DA then
		if player:GetAttribute("NgoiQuan") ~= nil then
			datBuoc(player, s, B_TRA_DA)
		end
	end
end

-- ===================== KHỞI ĐỘNG =====================
function NgayDauService.BatDau()
	RemoteGuard.KetNoi(R, { ten = "NgayDau", soLan = 10, trongGiay = 5 }, xuLy)
	Players.PlayerAdded:Connect(function(player: Player)
		task.spawn(vao, player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(vao, player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		ds[player] = nil -- tiến độ đã nằm trong hồ sơ (NgayDau.Buoc), DuLieuNguoiChoi lưu khi thoát
	end)
	task.spawn(function()
		while true do
			task.wait(CHU_KY_KIEM_TRA)
			for player, s in ds do
				if player.Parent ~= Players then
					continue
				end
				local ok, loi = pcall(kiemTra, player, s)
				if not ok then
					warn("[NgayDau] kiểm tra lỗi: " .. tostring(loi))
				end
			end
		end
	end)

	-- CHỈ TRONG STUDIO: công cụ thử (thanh lệnh Studio, chế độ Play → chuyển sang Server)
	--   game.ServerStorage._KiemTraNgayDau:Invoke("Xem", userId)
	--   game.ServerStorage._KiemTraNgayDau:Invoke("LamLai", userId)        → làm lại từ bước 1 (KHÔNG cộng tiền lần nữa)
	--   game.ServerStorage._KiemTraNgayDau:Invoke("LamLaiCaTien", userId)  → làm lại + được nhận lại 20.000đ (thử như người mới)
	--   game.ServerStorage._KiemTraNgayDau:Invoke("Den", userId, soBuoc)   → nhảy tới bước soBuoc (1–10)
	-- Lưu ý: nếu màn hình đã nhận "Xong" (bảng Anh Mười đã tắt) thì sau LamLai / Den phải dừng Play rồi Play lại
	-- mới thấy bảng (script màn hình tự tắt hẳn sau khi xong). Tiến độ đã ghi vào hồ sơ nên vào lại sẽ chạy đúng bước.
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_KiemTraNgayDau"
		bf.OnInvoke = function(lenh: string, userId: number, a: any?): string
			local player = Players:GetPlayerByUserId(userId)
			local nd = player and hoSoNgayDau(player)
			if not player or not nd then
				return "không thấy người chơi / hồ sơ chưa mở"
			end
			if lenh == "LamLai" or lenh == "LamLaiCaTien" or lenh == "Den" then
				if lenh == "LamLaiCaTien" then
					nd.DaNhanTien = false
				end
				local so = if lenh == "Den" and typeof(a) == "number" then math.clamp(math.floor(a), 1, SO_BUOC) else 1
				local s: TT = ds[player] or { buoc = so, soDonGoc = soDonDaGiao(player), viTri = nil, tenCho = "", luc = os.clock(), daMoi = false }
				ds[player] = s
				player:SetAttribute("NgayDauXong", false)
				datBuoc(player, s, so)
			end
			local s = ds[player]
			return string.format("Buoc(hồ sơ)=%s DaNhanTien=%s · bước đang chạy=%s (%s) · chặn đơn=%s · tiền=%d",
				tostring(nd.Buoc), tostring(nd.DaNhanTien), tostring(s and s.buoc), if s then BUOC[s.buoc].ma else "-",
				tostring(player:GetAttribute("NgayDauChanDon")), EconomyService.LaySoDu(player))
		end
		bf.Parent = ServerStorage
	end
end

return NgayDauService
