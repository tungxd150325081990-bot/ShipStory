--!strict
-- NhaTroService (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG — bước 4.6 (#131, chủ dự án chốt 06/12)
-- Nhà trọ góc Hồng Hà – Trần Quang Khải (#114): mỗi người chơi 1 phòng, tiền trọ theo kỳ, về phòng ngủ.
--   • GÁN PHÒNG (#119): vào game nhận 1 trong 66 phòng còn trống; còn trống phòng quen thì được lại phòng cũ.
--     Cửa phòng có BIỂN TÊN (tên hiển thị Roblox, mọi người cùng thấy); viền sáng chỉ máy mình vẽ (Client/NhaTro).
--     Rời game thì trả phòng cho người khác.
--   • TIỀN TRỌ: 150.000đ / 60 phút chơi (đồng hồ cá nhân, chỉ chạy khi online), đã gồm tiền gửi xe (#118).
--     Kỳ đầu MIỄN PHÍ. Còn 20 phút thì cô chủ nhắn tin, đóng trước được. Trễ: ân hạn 20 phút, quá hạn thì không được
--     về phòng ngủ. Nợ tối đa 2 kỳ. KHÔNG trừ tiền tự động, không đuổi, không mất xe, KHÔNG hiện gói Robux.
--     Đóng ở QUẦY CÔ CHỦ TRỌ (đứng gần) hoặc CHUYỂN KHOẢN trong 📱 (ở đâu cũng được), giá như nhau.
--   • NGỦ: đứng trước cửa phòng mình → "🛏 Về phòng ngủ": năng lượng về 100, mỗi kỳ 1 lần. Xe điện đang cắm ô sạc nhà trọ
--     (hoặc đang sạc trong gara) thì ngủ dậy là đầy pin, vẫn trả tiền sạc như thường (XeService.SacQuaDem).
-- Mọi con số + cách tính kỳ ở Shared/NhaTroChung (client dùng chung để hiển thị). Client chỉ gửi ý định, server kiểm tra hết.
-- Attribute cho client trên Player: Phong (số phòng), TroMocBD, TroDaDong, TroDaNguKy. Cửa phòng: ChuPhong (UserId).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ServerModules = script.Parent
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi")) :: any
local EconomyService = require(ServerModules:WaitForChild("EconomyService")) :: any
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard")) :: any
local NangLuong = require(ServerModules:WaitForChild("NangLuong")) :: any
local XeService = require(ServerModules:WaitForChild("XeService")) :: any
local OrderService = require(ServerModules:WaitForChild("OrderService")) :: any
local Shared = ReplicatedStorage:WaitForChild("Shared")
local C = require(Shared:WaitForChild("NhaTroChung") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any

local NhaTroService = {}

local remote: RemoteEvent
local cua: { [number]: BasePart } = {} -- số phòng → cửa phòng
local dsPhong: { number } = {} -- số phòng xếp tăng dần (tầng 1 trước)
local quay: BasePart? = nil -- quầy cô chủ trọ
local chuPhong: { [number]: Player } = {} -- phòng → người đang ở
local phongCua: { [Player]: number } = {} -- người → phòng
local daNhac: { [Player]: { [string]: boolean } } = {} -- tin nhắn đã gửi trong lần chơi này (không nhắn trùng)

local function gui(player: Player, loai: string, d: { [string]: any }?)
	if player.Parent == Players then
		remote:FireClient(player, loai, d or {})
	end
end
local function tinNhan(player: Player, chu: string)
	gui(player, "TinNhan", { chu = chu })
end
local function tien(x: number): string
	return DonVi.DinhDangTien(x)
end
local function hrp(player: Player): BasePart?
	local nv = player.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart")
	return if h and h:IsA("BasePart") then h else nil
end
local function kcNgang(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- ===================== TÌM CỬA PHÒNG + QUẦY (dựng sẵn trong place bằng DungNhaTro) =====================
local function napNhaTro(): boolean
	local khu = workspace:FindFirstChild("Khu1")
	local m = khu and khu:FindFirstChild("NhaTro")
	if not m then
		warn("[NhaTro] Không thấy Workspace/Khu1/NhaTro")
		return false
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			if d.Name == "CuaPhong" and typeof(d:GetAttribute("SoPhong")) == "number" then
				cua[d:GetAttribute("SoPhong") :: number] = d
			elseif d.Name == "QuayChuTro" then
				quay = d
			end
		end
	end
	for so in cua do
		table.insert(dsPhong, so)
	end
	table.sort(dsPhong)
	return #dsPhong > 0
end

-- ===================== BIỂN TÊN TRÊN CỬA (mọi người cùng thấy) =====================
local function datBienTen(so: number, player: Player?)
	local c = cua[so]
	if not c then
		return
	end
	local cu = c:FindFirstChild("BienTen")
	if cu then
		cu:Destroy()
	end
	c:SetAttribute("ChuPhong", if player then player.UserId else nil)
	if not player then
		return
	end
	-- tên hiển thị Roblox (Roblox đã lọc sẵn), không phải chữ người chơi tự gõ trong game
	local sg = Instance.new("SurfaceGui")
	sg.Name = "BienTen"
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 40
	sg.MaxDistance = 70
	sg.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Name = "Ten"
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Position = UDim2.fromScale(0.5, 0.08)
	t.Size = UDim2.fromScale(0.9, 0.13)
	t.BackgroundColor3 = Color3.fromRGB(250, 244, 226)
	t.BorderSizePixel = 0
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.TextColor3 = Color3.fromRGB(50, 42, 36)
	t.Text = player.DisplayName
	t.Parent = sg
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(0.2, 0)
	bo.Parent = t
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0.06, 0), UDim.new(0.06, 0)
	dem.Parent = t
	sg.Parent = c
end

-- ===================== HỒ SƠ TIỀN TRỌ =====================
local function tro(player: Player): (any, any)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	return du and du.Tro, du
end
local function dayLenClient(player: Player)
	local t = tro(player)
	if not t then
		return
	end
	player:SetAttribute("TroMocBD", t.MocBD)
	player:SetAttribute("TroDaDong", t.DaDong)
	player:SetAttribute("TroDaNguKy", t.DaNguKy)
end
local function trangThai(player: Player): (any, any, any)
	local t, du = tro(player)
	if not (t and du) then
		return nil, nil, nil
	end
	local tt = C.TinhTrangThai(du.DongHo.TgChoi, t.MocBD, t.DaDong, t.DaNguKy)
	if tt.daDong ~= t.DaDong then
		t.DaDong = tt.daDong -- áp trần nợ 2 kỳ (bỏ các kỳ cũ hơn)
		player:SetAttribute("TroDaDong", t.DaDong)
	end
	return tt, t, du
end

-- ===================== GÁN / TRẢ PHÒNG =====================
local function ganPhong(player: Player)
	local t = tro(player)
	if not t or phongCua[player] then
		return
	end
	local so: number? = nil
	if typeof(t.PhongQuen) == "number" and cua[t.PhongQuen] and not chuPhong[t.PhongQuen] then
		so = t.PhongQuen -- được lại phòng quen
	else
		for _, s in dsPhong do
			if not chuPhong[s] then
				so = s
				break
			end
		end
	end
	if not so then
		warn("[NhaTro] Hết phòng trống cho " .. player.Name)
		return
	end
	local quen = t.PhongQuen == so
	chuPhong[so], phongCua[player] = player, so
	t.PhongQuen = so
	player:SetAttribute("Phong", so)
	datBienTen(so, player)
	task.delay(6, function()
		if phongCua[player] ~= so then
			return
		end
		if not t.DaChao then
			t.DaChao = true
			tinNhan(player, string.format("Cô xếp cho cháu phòng %d nhé. Kỳ đầu cô miễn tiền trọ, từ kỳ sau %s mỗi 60 phút chơi, nhớ đóng đúng hạn!", so, tien(C.GIA)))
		elseif not quen then
			tinNhan(player, string.format("Phòng cũ có người ở rồi, cô xếp cho cháu phòng %d nhé.", so))
		end
	end)
end
local function traPhong(player: Player)
	local so = phongCua[player]
	phongCua[player] = nil
	daNhac[player] = nil
	if so and chuPhong[so] == player then
		chuPhong[so] = nil
		datBienTen(so, nil)
	end
end

-- ===================== NHẮN TIN THEO KỲ (10 giây / lần) =====================
local function nhacMot(player: Player, khoa: string, chu: string)
	local d = daNhac[player]
	if not d then
		d = {}
		daNhac[player] = d
	end
	if not d[khoa] then
		d[khoa] = true
		tinNhan(player, chu)
	end
end
local function xetNhac(player: Player)
	local tt = trangThai(player)
	if not tt then
		return
	end
	if tt.no > 0 then
		local kyNo = tt.daDong + 1
		if tt.quaAnHan then
			nhacMot(player, "qua" .. kyNo, string.format("Quá hạn tiền trọ rồi cháu ơi (%s). Đóng xong cô mới mở cửa phòng cho ngủ nhé.", tien(tt.tienDong)))
		else
			nhacMot(player, "han" .. kyNo, string.format("Tới kỳ tiền trọ rồi: %s. Cô cho thêm %d phút nữa nhé.", tien(tt.tienDong), math.ceil(C.AN_HAN / 60)))
		end
	elseif tt.dongTruoc then
		nhacMot(player, "nhac" .. (tt.n + 1), string.format("Còn %d phút nữa là sang kỳ trọ mới, cháu nhớ đóng %s (ra quầy hoặc chuyển khoản trong 📱).", math.max(1, math.ceil(tt.con / 60)), tien(C.GIA)))
	end
end

-- ===================== ĐÓNG TIỀN =====================
local function dongTien(player: Player, cach: string)
	local tt, t = trangThai(player)
	if not (tt and t) then
		return
	end
	if not tt.dongDuoc then
		gui(player, "Loi", { chu = string.format("Chưa tới kỳ đóng tiền · kỳ sau còn %s", DonVi.DinhDangThoiGian(math.max(0, math.floor(tt.con - C.NHAC_TRUOC)))) })
		return
	end
	if cach == "Quay" then
		local h = hrp(player)
		local q = quay
		if not (h and q) or kcNgang(h.Position, q.Position) > C.KC_QUAY + 3 then
			gui(player, "Loi", { chu = "Ra quầy cô chủ trọ để đóng, hoặc chuyển khoản trong 📱" })
			return
		end
	end
	local soTien = tt.tienDong
	-- không đủ tiền: chỉ gợi ý cách kiếm trong game, KHÔNG bao giờ hiện gói Robux (LỘ TRÌNH D3)
	if not EconomyService.DuTien(player, soTien) then
		gui(player, "Loi", { chu = string.format("Chưa đủ tiền · cần %s · chạy thêm vài đơn rồi đóng nhé", tien(soTien)) })
		return
	end
	if not EconomyService.TruTien(player, soTien, "TienTro") then
		return
	end
	t.DaDong = if tt.dongTruoc then tt.n + 1 else tt.n
	player:SetAttribute("TroDaDong", t.DaDong)
	DuLieuNguoiChoi.LuuNgay(player)
	gui(player, "DaDong", { tien = soTien, cach = cach, truoc = tt.dongTruoc, soKy = if tt.dongTruoc then 1 else tt.no })
end

-- ===================== VỀ PHÒNG NGỦ =====================
local function ngu(player: Player)
	local tt, t = trangThai(player)
	local so = phongCua[player]
	local c = so and cua[so]
	local h = hrp(player)
	if not (tt and t and c and h) then
		return
	end
	if player:GetAttribute("DangLaiXe") then
		gui(player, "Loi", { chu = "Xuống xe rồi lên phòng ngủ nhé" })
		return
	end
	if player:GetAttribute("NgoiQuan") then
		return
	end
	if OrderService.CoDon(player) then
		gui(player, "Loi", { chu = "Đang có đơn · giao xong rồi hẵng về ngủ" })
		return
	end
	if kcNgang(h.Position, c.Position) > C.KC_CUA or math.abs(h.Position.Y - c.Position.Y) > 5 then
		gui(player, "Loi", { chu = string.format("Lại gần cửa phòng %d đã", so :: number) })
		return
	end
	if not tt.nguDuoc then
		gui(player, "Loi", { chu = tt.lyDoKhongNgu or "Chưa ngủ được" })
		return
	end
	t.DaNguKy = tt.n
	player:SetAttribute("TroDaNguKy", t.DaNguKy)
	NangLuong.Cong(player, 1000) -- về 100 (NangLuong tự chặn ở tối đa)
	local sac = XeService.SacQuaDem(player)
	gui(player, "Ngu", { sac = sac })
end

-- ===================== KHỞI ĐỘNG =====================
local function vao(player: Player)
	task.spawn(function()
		if not DuLieuNguoiChoi.ChoSanSang(player, 90) then
			return
		end
		dayLenClient(player)
		ganPhong(player)
	end)
end

function NhaTroService.BatDau()
	local Remotes = ReplicatedStorage:WaitForChild("Remotes")
	local r = Remotes:FindFirstChild("NhaTro") :: RemoteEvent?
	if not r then
		local moi = Instance.new("RemoteEvent")
		moi.Name = "NhaTro" -- client → server: ("Dong", "Quay" | "CK") · ("Ngu"); server → client: TinNhan / DaDong / Ngu / Loi
		moi.Parent = Remotes
		r = moi
	end
	remote = r :: RemoteEvent
	if not napNhaTro() then
		-- Sửa 11/12 (soát lại): thiếu bản đồ nhà trọ thì vẫn nghe remote và báo cho người chơi (trước đây bấm nút không phản hồi)
		warn("[NhaTro] Không nạp được nhà trọ → tắt dịch vụ nhà trọ, người chơi bấm sẽ nhận thông báo \"chưa mở\"")
		RemoteGuard.KetNoi(remote, { ten = "NhaTro", soLan = 6, trongGiay = 4 }, function(player: Player, _lenh: any, _a: any)
			gui(player, "Loi", { chu = "Nhà trọ đang sửa sang, tạm thời chưa mở cửa · quay lại sau nhé" })
		end)
		return
	end
	RemoteGuard.KetNoi(remote, { ten = "NhaTro", soLan = 6, trongGiay = 4 }, function(player: Player, lenh: any, a: any)
		if lenh == "Dong" and (a == "Quay" or a == "CK") then
			RemoteGuard.ChayCoKhoa(player, "TienTro", function()
				dongTien(player, a)
			end)
		elseif lenh == "Ngu" then
			RemoteGuard.ChayCoKhoa(player, "NguTro", function()
				ngu(player)
			end)
		end
	end)
	Players.PlayerAdded:Connect(vao)
	for _, player in Players:GetPlayers() do
		vao(player)
	end
	Players.PlayerRemoving:Connect(traPhong)
	task.spawn(function()
		task.wait(15) -- mới vào chưa nhắn ngay
		while true do
			for player in phongCua do
				xetNhac(player)
			end
			task.wait(10)
		end
	end)
	print(string.format("[NhaTro] %d phòng, quầy cô chủ trọ: %s", #dsPhong, if quay then "có" else "KHÔNG THẤY"))

	-- CHỈ TRONG STUDIO: _NhaTro:Invoke("Xem" | "Tua" | "QuenNgu" | "DatLai", userId, giay)
	--   Tua: lùi mốc kỳ trọ `giay` giây (như đã chơi thêm chừng đó) — KHÔNG đổi đồng hồ chơi thật
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_NhaTro"
		bf.OnInvoke = function(lenh: string, userId: number, giay: any): any
			local player = Players:GetPlayerByUserId(userId)
			local t = player and tro(player)
			if not (player and t) then
				return "không có người chơi"
			end
			if lenh == "Tua" and typeof(giay) == "number" then
				t.MocBD -= giay
			elseif lenh == "QuenNgu" then
				t.DaNguKy = -1
			elseif lenh == "DatLai" then
				local du = DuLieuNguoiChoi.LayHoSo(player)
				t.MocBD, t.DaDong, t.DaNguKy, t.DaChao = du.DongHo.TgChoi, 0, -1, false
			end
			dayLenClient(player)
			local tt = trangThai(player)
			return string.format("phòng=%s kỳ=%d đãĐóng=%d nợ=%d còn=%ds quáÂnHạn=%s đóngĐược=%s tiền=%d ngủĐược=%s",
				tostring(phongCua[player]), tt.n, tt.daDong, tt.no, math.floor(tt.con), tostring(tt.quaAnHan),
				tostring(tt.dongDuoc), tt.tienDong, tostring(tt.nguDuoc))
		end
		bf.Parent = ServerStorage
	end
end

return NhaTroService
