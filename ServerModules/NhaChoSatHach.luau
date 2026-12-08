--!strict
-- NhaChoSatHach (ModuleScript, ServerStorage/ServerModules) — nhà chờ + quầy của trung tâm sát hạch (bước 4.9, #137)
-- Dựng bằng khối thô theo 1 GỐC toạ độ (giữa sàn nhà, LookVector = phía cửa ra sân thi):
--   x: ngang nhà (−rộng/2 … +rộng/2), z: sâu (+sâu/2 = tường sau có quầy, −sâu/2 = mặt trước lắp kính, có cửa).
-- Có: sàn gạch, tường 3 mặt + kính mặt trước, mái + mái hắt trước cửa, biển hiệu có đèn hắt, quầy 2 ô
-- (máy tính, kệ hồ sơ, 2 cán bộ), màn hình gọi số (server đổi số), đồng hồ treo tường, 20 ghế băng inox ngồi được
-- (Seat, Tag "GheChoSatHach", CanTouch = false để đi ngang không tự ngồi; server gọi Seat:Sit khi bấm E), bàn khai hồ sơ,
-- máy lọc nước + cốc giấy, quạt trần, đèn tuýp trần (Neon, luôn sáng như văn phòng), bảng Nội quy / Lịch thi,
-- chậu cây, thùng rác. Đèn trụ lối đi: Model Tag "DenDuong" (Client/NgayDem tự bật ban đêm, như đèn đường).
-- Tường sau có 2 ô cửa sổ (trang trí) phía sân thi (sân nằm sau lưng nhà, #137 sửa 08/12).
-- Không dùng Light object (nhẹ máy điện thoại). Tường, kính, sàn có va chạm; đồ nhỏ không va chạm.
-- Không quốc huy, không phù hiệu / quân hiệu thật, không thương hiệu thật (luật Mild + riêng Việt Nam).

local CollectionService = game:GetService("CollectionService")

local NhaCho = {}

export type KetQua = {
	choDung: Vector3, -- chỗ người chơi đứng trước ô 1 (vòng vàng)
	cuaVao: Vector3, -- giữa cửa vào (mặt đất)
	mayNuoc: Vector3, -- trước mặt máy lọc nước (chỗ đứng uống)
	manHinh: { TextLabel }, -- 2 dòng chữ trên màn hình gọi số (server đổi số)
}

local MAU = {
	san = Color3.fromRGB(222, 218, 208),
	tuong = Color3.fromRGB(240, 234, 216),
	chan = Color3.fromRGB(130, 138, 148),
	mai = Color3.fromRGB(40, 110, 190),
	kinh = Color3.fromRGB(175, 210, 228),
	quay = Color3.fromRGB(236, 236, 230),
	xanh = Color3.fromRGB(40, 110, 190),
	inox = Color3.fromRGB(188, 194, 200),
	inoxDam = Color3.fromRGB(120, 126, 134),
	toi = Color3.fromRGB(30, 30, 34),
	go = Color3.fromRGB(150, 105, 65),
	la = Color3.fromRGB(60, 140, 70),
	chau = Color3.fromRGB(176, 92, 56),
	den = Color3.fromRGB(255, 250, 238),
	trang = Color3.fromRGB(245, 245, 245),
}

-- ===================== TIỆN ÍCH =====================
local function datKhoi(p: BasePart, cha: Instance, ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material?, vaCham: boolean?)
	p.Name = ten
	p.Size = kt
	p.CFrame = cf
	p.Color = mau
	p.Material = vl or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = vaCham == true
	p.CanQuery = vaCham == true -- tường / sàn / mái: cho camera + kiểm tra "đứng dưới mái" (hết mưa) thấy
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = cha
end
local function khoi(cha: Instance, ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material?, vaCham: boolean?): Part
	local p = Instance.new("Part")
	datKhoi(p, cha, ten, kt, cf, mau, vl, vaCham)
	return p
end
-- trụ tròn đứng (Cylinder của Roblox nằm theo trục X → xoay 90° quanh Z)
local function tru(cha: Instance, ten: string, cao: number, duongKinh: number, cf: CFrame, mau: Color3, vl: Enum.Material?, vaCham: boolean?): Part
	local p = khoi(cha, ten, Vector3.new(cao, duongKinh, duongKinh), cf * CFrame.Angles(0, 0, math.rad(90)), mau, vl, vaCham)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- chữ trên 1 mặt của khối (bảng, biển). Dòng đầu in đậm.
local function chuMat(p: BasePart, mat: Enum.NormalId, dong: { string }, mauChu: Color3, mauNen: Color3, xa: number?): { TextLabel }
	local g = Instance.new("SurfaceGui")
	g.Name = "Chu"
	g.Face = mat
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 30
	g.LightInfluence = 0
	g.MaxDistance = xa or 110
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = mauNen
	f.BorderSizePixel = 0
	f.Parent = g
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0.04, 0), UDim.new(0.04, 0)
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0.06, 0), UDim.new(0.06, 0)
	dem.Parent = f
	local ds: { TextLabel } = {}
	for i, s in dong do
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1 / #dong)
		t.Position = UDim2.fromScale(0, (i - 1) / #dong)
		t.Font = if i == 1 then Enum.Font.GothamBlack else Enum.Font.GothamMedium
		t.TextScaled = true
		t.TextColor3 = mauChu
		t.TextXAlignment = if #dong > 2 and i > 1 then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
		t.Text = s
		t.Parent = f
		table.insert(ds, t)
	end
	g.Parent = p
	return ds
end

-- người khối thô (cán bộ sát hạch: áo xanh trơn, không phù hiệu), chân chạm đất tại goc, nhìn theo LookVector
local function nguoi(cha: Instance, goc: CFrame, mauAo: Color3, mauToc: Color3)
	local m = Instance.new("Model")
	m.Name = "CanBoSatHach"
	local da = Color3.fromRGB(234, 192, 150)
	local quan = Color3.fromRGB(50, 56, 70)
	khoi(m, "ChanTrai", Vector3.new(0.9, 2.2, 0.9), goc * CFrame.new(-0.5, 1.1, 0), quan, nil, true)
	khoi(m, "ChanPhai", Vector3.new(0.9, 2.2, 0.9), goc * CFrame.new(0.5, 1.1, 0), quan, nil, true)
	khoi(m, "Than", Vector3.new(2, 2.2, 1), goc * CFrame.new(0, 3.3, 0), mauAo, nil, true)
	khoi(m, "TayTrai", Vector3.new(0.8, 2.1, 0.8), goc * CFrame.new(-1.4, 3.3, 0), mauAo)
	khoi(m, "TayPhai", Vector3.new(0.8, 2.1, 0.8), goc * CFrame.new(1.4, 3.3, -0.3) * CFrame.Angles(math.rad(-35), 0, 0), mauAo) -- tay đặt lên bàn phím
	khoi(m, "Dau", Vector3.new(1.3, 1.3, 1.3), goc * CFrame.new(0, 5.05, 0), da)
	khoi(m, "Toc", Vector3.new(1.36, 0.4, 1.36), goc * CFrame.new(0, 5.6, 0.04), mauToc)
	m.Parent = cha
end

-- đèn trụ lối đi (giống đèn đường: Model Tag "DenDuong", có "Bong" + "VungSang"; Client/NgayDem bật / tắt theo giờ)
function NhaCho.DenTru(cha: Instance, chan: Vector3)
	local m = Instance.new("Model")
	m.Name = "DenTruLoiDi"
	local cot = tru(m, "Cot", 7, 0.35, CFrame.new(chan + Vector3.new(0, 3.5, 0)), MAU.toi, Enum.Material.Metal)
	cot.CanCollide, cot.CanQuery = true, true -- không đi xuyên cột đèn
	khoi(m, "Choa", Vector3.new(1.3, 0.3, 1.3), CFrame.new(chan + Vector3.new(0, 7.15, 0)), MAU.toi, Enum.Material.Metal)
	local bong = khoi(m, "Bong", Vector3.new(0.9, 0.9, 0.9), CFrame.new(chan + Vector3.new(0, 6.6, 0)), Color3.fromRGB(205, 205, 195))
	bong.Shape = Enum.PartType.Ball
	local vung = tru(m, "VungSang", 0.05, 12, CFrame.new(chan + Vector3.new(0, 0.06, 0)), Color3.fromRGB(255, 214, 140), Enum.Material.Neon)
	vung.Transparency = 1
	m.PrimaryPart = cot
	m.Parent = cha
	CollectionService:AddTag(m, "DenDuong")
end

-- ===================== DỰNG NHÀ =====================
-- cha: thư mục chứa; goc: giữa sàn ở mặt đất, LookVector = hướng cửa; rong × sau (studs); cao = từ sàn tới trần
function NhaCho.Dung(cha: Instance, goc: CFrame, rong: number, sau: number, cao: number): KetQua
	local W, D, H = rong, sau, cao
	local SAN = 0.4 -- sàn cao 0,4 studs
	local function L(x: number, y: number, z: number): CFrame
		return goc * CFrame.new(x, y, z)
	end
	local NHIN_SAU = CFrame.Angles(0, math.pi, 0) -- xoay 180°: mặt nhìn về tường sau (+z), ví dụ ghế chờ nhìn về quầy
	local NHIN_TRAI_VAO = CFrame.Angles(0, -math.pi / 2, 0) -- bảng trên tường trái, mặt chữ nhìn vào trong (+x)
	local NHIN_PHAI_VAO = CFrame.Angles(0, math.pi / 2, 0) -- bảng trên tường phải, mặt chữ nhìn vào trong (−x)

	-- ===== vỏ nhà =====
	local vo = Instance.new("Folder")
	vo.Name = "VoNha"
	vo.Parent = cha
	khoi(vo, "San", Vector3.new(W, SAN, D), L(0, SAN / 2, 0), MAU.san, Enum.Material.SmoothPlastic, true)
	khoi(vo, "BacTamCap", Vector3.new(14, 0.2, 1.6), L(0, 0.1, -D / 2 - 0.8), MAU.chan, Enum.Material.Concrete, true)
	khoi(vo, "TuongSau", Vector3.new(W, H, 0.6), L(0, SAN + H / 2, D / 2 - 0.3), MAU.tuong, Enum.Material.SmoothPlastic, true)
	-- 2 dãy cửa kính trên tường sau, hai bên kệ hồ sơ (nhìn ra sân thi)
	for _, s in { -1, 1 } do
		local kSau = khoi(vo, "CuaSoSau", Vector3.new(10, 4, 0.2), L(s * (W / 2 - 8), SAN + 5.6, D / 2 - 0.65), MAU.kinh, Enum.Material.Glass)
		kSau.Transparency = 0.35
		khoi(vo, "KhungCuaSo", Vector3.new(10.6, 0.4, 0.3), L(s * (W / 2 - 8), SAN + 3.4, D / 2 - 0.7), MAU.inoxDam, Enum.Material.Metal)
	end
	for _, s in { -1, 1 } do
		khoi(vo, "TuongHong", Vector3.new(0.6, H, D), L(s * (W / 2 - 0.3), SAN + H / 2, 0), MAU.tuong, Enum.Material.SmoothPlastic, true)
		-- mặt trước: bệ tường thấp + kính, chừa cửa rộng 12 studs ở giữa
		local dai = W / 2 - 6
		local x = s * (6 + dai / 2)
		khoi(vo, "BeKinh", Vector3.new(dai, 3, 0.6), L(x, SAN + 1.5, -D / 2 + 0.3), MAU.chan, Enum.Material.SmoothPlastic, true)
		local kinh = khoi(vo, "Kinh", Vector3.new(dai, H - 4, 0.25), L(x, SAN + 3 + (H - 4) / 2, -D / 2 + 0.3), MAU.kinh, Enum.Material.Glass, true)
		kinh.Transparency = 0.6
		khoi(vo, "KhungCua", Vector3.new(0.5, H - 1, 0.7), L(s * 6, SAN + (H - 1) / 2, -D / 2 + 0.3), MAU.inoxDam, Enum.Material.Metal, true)
	end
	khoi(vo, "DamCua", Vector3.new(W, 1, 0.7), L(0, SAN + H - 0.5, -D / 2 + 0.3), MAU.tuong, Enum.Material.SmoothPlastic, true)
	khoi(vo, "ChanTuong", Vector3.new(W - 1.2, 0.8, 0.1), L(0, SAN + 0.4, D / 2 - 0.65), MAU.chan) -- len chân tường
	khoi(vo, "Mai", Vector3.new(W + 4, 0.6, D + 4), L(0, SAN + H + 0.3, 0), MAU.mai, Enum.Material.SmoothPlastic, true).CanCollide = false
	khoi(vo, "Tran", Vector3.new(W - 1.2, 0.15, D - 1.2), L(0, SAN + H - 0.08, 0), MAU.trang)
	-- mái hắt trước cửa + 2 cột
	khoi(vo, "MaiHat", Vector3.new(16, 0.4, 6), L(0, SAN + H - 1.5, -D / 2 - 3), MAU.mai, Enum.Material.SmoothPlastic, true).CanCollide = false
	for _, s in { -1, 1 } do
		tru(vo, "CotMaiHat", H - 1.7, 0.4, L(s * 7.5, SAN + (H - 1.7) / 2, -D / 2 - 5.6), MAU.inox, Enum.Material.Metal, true)
	end
	-- biển hiệu trên mép mái + dải đèn hắt
	local bien = khoi(vo, "BienHieu", Vector3.new(34, 3.4, 0.4), L(0, SAN + H + 2.3, -D / 2 - 1.6), MAU.xanh)
	chuMat(bien, Enum.NormalId.Front, { "TRUNG TÂM SÁT HẠCH LÁI XE", "Thi bằng A1 · Lý thuyết + Thực hành" }, Color3.new(1, 1, 1), MAU.xanh, 220)
	khoi(vo, "DenHat", Vector3.new(34, 0.25, 0.5), L(0, SAN + H + 0.75, -D / 2 - 2.1), MAU.den, Enum.Material.Neon)

	-- ===== đèn tuýp trần (6 bộ) + quạt trần (2 cái) =====
	local den = Instance.new("Folder")
	den.Name = "DenQuat"
	den.Parent = cha
	for _, x in { -W / 4 - 2, 0, W / 4 + 2 } do
		for _, z in { -D / 4, D / 4 - 2 } do
			khoi(den, "MangDen", Vector3.new(4.4, 0.2, 0.9), L(x, SAN + H - 0.25, z), MAU.trang)
			khoi(den, "BongTuyp", Vector3.new(4, 0.18, 0.35), L(x, SAN + H - 0.42, z), MAU.den, Enum.Material.Neon)
		end
	end
	for _, x in { -W / 6 - 2, W / 6 + 2 } do
		local z = -2
		khoi(den, "CanQuat", Vector3.new(0.2, 1.2, 0.2), L(x, SAN + H - 0.75, z), MAU.trang)
		tru(den, "BauQuat", 0.5, 1, L(x, SAN + H - 1.5, z), MAU.trang)
		for i = 0, 2 do
			khoi(den, "CanhQuat", Vector3.new(3.4, 0.08, 0.6), L(x, SAN + H - 1.55, z) * CFrame.Angles(0, math.rad(i * 120), 0) * CFrame.new(1.9, 0, 0), MAU.trang)
		end
	end

	-- ===== quầy 2 ô (sát tường sau) =====
	local q = Instance.new("Folder")
	q.Name = "Quay"
	q.Parent = cha
	local zQ = D / 2 - 7 -- mặt quầy
	local xO = { -7, 7 } -- tâm ô 1, ô 2
	khoi(q, "ThanQuay", Vector3.new(28, 3.6, 2), L(0, SAN + 1.8, zQ), MAU.quay, Enum.Material.SmoothPlastic, true)
	khoi(q, "MatQuay", Vector3.new(28.4, 0.25, 2.6), L(0, SAN + 3.72, zQ), MAU.xanh)
	khoi(q, "DaiQuay", Vector3.new(28.1, 0.6, 0.1), L(0, SAN + 3, zQ - 1.02), MAU.xanh) -- dải màu mặt trước quầy
	local kinhQ = khoi(q, "KinhNgan", Vector3.new(28, 2.4, 0.15), L(0, SAN + 5.05, zQ + 0.4), MAU.kinh, Enum.Material.Glass)
	kinhQ.Transparency = 0.75
	khoi(q, "VachNgan", Vector3.new(0.3, 2.4, 2.4), L(0, SAN + 5.05, zQ), MAU.inoxDam, Enum.Material.Metal)
	for i, x in xO do
		-- máy tính (màn hình quay về phía cán bộ) + bàn phím
		khoi(q, "ManHinhMay", Vector3.new(2.4, 1.6, 0.2), L(x - 1.5, SAN + 4.85, zQ + 0.7) * NHIN_SAU, MAU.toi)
		khoi(q, "ChanMay", Vector3.new(0.3, 0.6, 0.3), L(x - 1.5, SAN + 4.1, zQ + 0.75), MAU.toi)
		khoi(q, "BanPhim", Vector3.new(2, 0.12, 0.7), L(x - 1.5, SAN + 3.9, zQ + 1.15), MAU.toi)
		khoi(q, "ChongGiay", Vector3.new(1.2, 0.5, 1.6), L(x + 2.5, SAN + 4.1, zQ + 0.2), MAU.trang)
		nguoi(q, L(x, SAN, zQ + 2.4), Color3.fromRGB(70, 130, 200), -- đứng sau quầy, nhìn ra cửa
			if i == 1 then Color3.fromRGB(35, 30, 28) else Color3.fromRGB(70, 45, 30))
		-- biển ô treo trên quầy
		local bo = khoi(q, "BienO", Vector3.new(8, 1.5, 0.2), L(x, SAN + 7.6, zQ), MAU.xanh)
		chuMat(bo, Enum.NormalId.Front, { "Ô " .. i, if i == 1 then "Tiếp nhận hồ sơ · lệ phí" else "Thi lại · trả kết quả" }, Color3.new(1, 1, 1), MAU.xanh)
		for _, s in { -1, 1 } do
			khoi(q, "DayTreo", Vector3.new(0.08, H - 8.4, 0.08), L(x + s * 3.5, SAN + 8.35 + (H - 8.4) / 2, zQ), MAU.inoxDam)
		end
	end
	-- kệ hồ sơ sau lưng cán bộ (3 tầng bìa hồ sơ nhiều màu)
	for _, x in { -11, 11 } do
		khoi(q, "KeHoSo", Vector3.new(6, 7, 1.6), L(x, SAN + 3.5, D / 2 - 1.4), MAU.go, Enum.Material.Wood, true)
		for t, mau in { Color3.fromRGB(200, 60, 50), Color3.fromRGB(40, 110, 190), Color3.fromRGB(240, 190, 40) } do
			khoi(q, "BiaHoSo", Vector3.new(5.4, 1.6, 0.2), L(x, SAN + 0.9 + t * 1.8, D / 2 - 2.25), mau)
		end
	end
	-- màn hình gọi số (giữa tường sau, trên quầy) + đồng hồ treo tường
	local tv = khoi(q, "ManHinhGoiSo", Vector3.new(7, 2.6, 0.3), L(0, SAN + 9.3, D / 2 - 0.75), MAU.toi)
	local dongTV = chuMat(tv, Enum.NormalId.Front, { "MỜI SỐ 001", "→ Ô 1" }, Color3.fromRGB(255, 70, 60), MAU.toi)
	local tamDH = L(-W / 2 + 9, SAN + 9.3, D / 2 - 0.68)
	local matDH = khoi(q, "DongHo", Vector3.new(0.2, 2.6, 2.6), tamDH * CFrame.Angles(0, math.rad(90), 0), MAU.trang)
	matDH.Shape = Enum.PartType.Cylinder
	khoi(q, "KimGio", Vector3.new(0.14, 0.8, 0.05), tamDH * CFrame.new(0, 0, -0.14) * CFrame.Angles(0, 0, math.rad(60)) * CFrame.new(0, 0.38, 0), MAU.toi)
	khoi(q, "KimPhut", Vector3.new(0.1, 1.1, 0.05), tamDH * CFrame.new(0, 0, -0.15) * CFrame.Angles(0, 0, math.rad(-60)) * CFrame.new(0, 0.52, 0), MAU.toi)

	-- ===== ghế băng inox: 2 dãy × 2 khối × 5 ghế, quay mặt về quầy =====
	local gh = Instance.new("Folder")
	gh.Name = "GheCho"
	gh.Parent = cha
	local BUOC_GHE = 2.4
	for _, z in { zQ - 11, zQ - 18 } do
		for _, xk in { -11, 11 } do
			local dai = BUOC_GHE * 5
			khoi(gh, "XaGhe", Vector3.new(dai + 0.4, 0.3, 0.4), L(xk, SAN + 1.2, z), MAU.inoxDam, Enum.Material.Metal, true)
			for _, s in { -1, 1 } do
				khoi(gh, "ChanGhe", Vector3.new(0.3, 1.2, 1.8), L(xk + s * (dai / 2 - 0.4), SAN + 0.6, z), MAU.inoxDam, Enum.Material.Metal, true)
			end
			for i = 1, 5 do
				local x = xk - dai / 2 + BUOC_GHE * (i - 0.5)
				local ghe = Instance.new("Seat")
				datKhoi(ghe, gh, "GheCho", Vector3.new(2.1, 0.3, 2), L(x, SAN + 1.95, z) * NHIN_SAU, MAU.inox, Enum.Material.Metal, true)
				CollectionService:AddTag(ghe, "GheChoSatHach")
				-- tựa lưng phía sau ghế (ngược phía quầy)
				khoi(gh, "TuaGhe", Vector3.new(2.1, 2, 0.2), L(x, SAN + 3.05, z - 1.05) * CFrame.Angles(math.rad(-8), 0, 0), MAU.inox, Enum.Material.Metal, true)
			end
		end
	end

	-- ===== đồ đạc khác =====
	local dd = Instance.new("Folder")
	dd.Name = "DoDac"
	dd.Parent = cha
	-- bàn khai hồ sơ (sát tường trái) + giấy, ống bút + biển trên tường
	local xB, zB = -W / 2 + 3, zQ - 13
	khoi(dd, "MatBan", Vector3.new(3, 0.25, 9), L(xB, SAN + 3.4, zB), MAU.go, Enum.Material.Wood, true)
	for _, s in { -1, 1 } do
		khoi(dd, "ChanBan", Vector3.new(2.6, 3.3, 0.3), L(xB, SAN + 1.65, zB + s * 4), MAU.go, Enum.Material.Wood, true)
	end
	for i = -1, 1 do
		khoi(dd, "ToKhai", Vector3.new(1.4, 0.05, 1.9), L(xB, SAN + 3.55, zB + i * 2.6) * CFrame.Angles(0, math.rad(i * 8), 0), MAU.trang)
	end
	tru(dd, "OngBut", 0.7, 0.45, L(xB + 0.8, SAN + 3.85, zB + 3.6), MAU.xanh)
	local bkb = khoi(dd, "BienBanKhai", Vector3.new(6, 1.4, 0.15), L(-W / 2 + 0.7, SAN + 6.2, zB) * NHIN_TRAI_VAO, MAU.xanh)
	chuMat(bkb, Enum.NormalId.Front, { "BÀN KHAI HỒ SƠ" }, Color3.new(1, 1, 1), MAU.xanh)
	-- bảng nội quy (tường trái, gần cửa)
	local nq = khoi(dd, "BangNoiQuy", Vector3.new(9, 6, 0.2), L(-W / 2 + 0.7, SAN + 6.3, -D / 2 + 6.5) * NHIN_TRAI_VAO, MAU.trang)
	chuMat(nq, Enum.NormalId.Front, {
		"NỘI QUY PHÒNG THI",
		"1. Nộp hồ sơ, lệ phí tại Ô 1",
		"2. Đội mũ bảo hiểm khi vào sân thi",
		"3. Giữ trật tự, không chen lấn",
		"4. Ngồi ghế chờ đến lượt gọi số",
		"5. Thi xong nhận kết quả tại quầy",
	}, Color3.fromRGB(30, 40, 60), Color3.fromRGB(245, 245, 240))
	-- bảng lịch thi (tường phải, gần cửa)
	local lt = khoi(dd, "BangLichThi", Vector3.new(9, 6, 0.2), L(W / 2 - 0.7, SAN + 6.3, -D / 2 + 6.5) * NHIN_PHAI_VAO, MAU.trang)
	chuMat(lt, Enum.NormalId.Front, {
		"LỊCH THI BẰNG A1",
		"Sáng: 7:30 – 11:30",
		"Chiều: 13:30 – 17:00",
		"Lý thuyết: 10 câu · đúng từ 8 câu",
		"Thực hành: 4 bài · từ 80 điểm",
		"Lệ phí: 50.000đ · thi lại 20.000đ",
	}, Color3.fromRGB(30, 40, 60), Color3.fromRGB(245, 245, 240))
	-- máy lọc nước (sát tường phải) + cốc giấy + thùng rác nhỏ + biển
	local xN, zN = W / 2 - 2, zQ - 13
	khoi(dd, "MayLocNuoc", Vector3.new(1.9, 4.2, 1.9), L(xN, SAN + 2.1, zN), MAU.trang, Enum.Material.SmoothPlastic, true)
	khoi(dd, "MatMay", Vector3.new(0.1, 1.6, 1.5), L(xN - 0.98, SAN + 3.1, zN), Color3.fromRGB(70, 80, 95))
	khoi(dd, "VoiNong", Vector3.new(0.5, 0.25, 0.25), L(xN - 1.15, SAN + 3.0, zN - 0.4), Color3.fromRGB(210, 50, 45))
	khoi(dd, "VoiLanh", Vector3.new(0.5, 0.25, 0.25), L(xN - 1.15, SAN + 3.0, zN + 0.4), Color3.fromRGB(40, 120, 220))
	khoi(dd, "KhayHung", Vector3.new(0.9, 0.12, 1.4), L(xN - 1.3, SAN + 1.6, zN), Color3.fromRGB(70, 80, 95))
	local binh = tru(dd, "BinhNuoc", 2.2, 1.6, L(xN, SAN + 5.3, zN), Color3.fromRGB(120, 185, 235), Enum.Material.Glass)
	binh.Transparency = 0.25
	tru(dd, "CocGiay", 1.2, 0.45, L(xN, SAN + 0.6, zN - 2.2), MAU.trang, nil, true)
	tru(dd, "ThungRacNho", 1.4, 1.1, L(xN, SAN + 0.7, zN + 2.2), Color3.fromRGB(70, 150, 80), nil, true)
	local bn = khoi(dd, "BienNuoc", Vector3.new(5, 1.2, 0.15), L(W / 2 - 0.7, SAN + 6.4, zN) * NHIN_PHAI_VAO, MAU.xanh)
	chuMat(bn, Enum.NormalId.Front, { "NƯỚC UỐNG MIỄN PHÍ" }, Color3.new(1, 1, 1), MAU.xanh)
	-- chậu cây: 2 góc trong + 2 bên cửa ngoài
	for _, vt in { Vector2.new(-W / 2 + 2.5, -D / 2 + 2.5), Vector2.new(W / 2 - 2.5, -D / 2 + 2.5), Vector2.new(-9, -D / 2 - 2.5), Vector2.new(9, -D / 2 - 2.5) } do
		local ngoai = vt.Y < -D / 2
		local day = if ngoai then 0 else SAN
		tru(dd, "ChauCay", 1.8, 1.9, L(vt.X, day + 0.9, vt.Y), MAU.chau, nil, true)
		local la = khoi(dd, "LaCay", Vector3.new(3, 3.4, 3), L(vt.X, day + 3.3, vt.Y), MAU.la, Enum.Material.Grass, true)
		la.Shape = Enum.PartType.Ball
	end
	-- thùng rác cạnh cửa (trong nhà)
	for _, s in { -1, 1 } do
		tru(dd, "ThungRac", 2, 1.4, L(s * 8.5, SAN + 1, -D / 2 + 1.8), Color3.fromRGB(70, 150, 80), nil, true)
		tru(dd, "NapThung", 0.2, 1.5, L(s * 8.5, SAN + 2.1, -D / 2 + 1.8), Color3.fromRGB(50, 110, 60))
	end

	return {
		choDung = L(xO[1], 0, zQ - 4.5).Position,
		cuaVao = L(0, 0, -D / 2 - 1).Position,
		mayNuoc = L(W / 2 - 4.5, 0, zQ - 13).Position,
		manHinh = dongTV,
	}
end

return NhaCho
