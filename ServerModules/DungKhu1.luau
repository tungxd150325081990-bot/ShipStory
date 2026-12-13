--!strict
-- DungKhu1 (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ DỰNG MAP, chỉ chạy trong Studio (Edit)
-- Đọc dữ liệu ReplicatedStorage/Shared/BanDoKhu1 rồi dựng KHỐI THÔ Khu 1 vào Workspace/Khu1:
--   lòng đường (thấp), vỉa hè nâng cao có bó vỉa, nút giao, dốc đầu ngõ, chỗ quay đầu cuối ngõ cụt, đèn tín hiệu;
--   nền đất, Hồ Hoàn Kiếm (nước thật), đá lát quanh hồ, tường vô hình quanh hồ và 3 lối xuống bậc thang.
-- Hình đường đã tính sẵn ở ServerStorage/ServerModules/HinhDuongKhu1 (tự sinh từ OpenStreetMap).
-- Không chạy khi game đang chơi. Gọi lại bao nhiêu lần cũng được: lần sau xóa bản cũ rồi dựng lại.
-- Cách gọi (Command Bar hoặc qua MCP): require(game.ServerStorage.ServerModules.DungKhu1).Dung()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DungKhu1 = {}

-- Độ cao mặt trên của từng lớp (studs). Đã đo: Terrain chỉ có mặt ở các mức chẵn 2 studs.
--   Mặt đất (Terrain) ở y = 4: lớp ô 0..4 độ đầy 0,5. Dưới lòng đường phố hạ Terrain xuống y = 2.
--   Vỉa hè ngang mặt đất, lòng đường phố thấp hơn vỉa hè 0,5 stud (≈ 14 cm, đúng chiều cao bó vỉa).
--   Ngõ không có vỉa hè, nằm ngang mặt đất; đầu ngõ có dốc xuống lòng đường phố.
local CAO_NEN = 4
local CAO_DAT_THAP = 2 -- mặt Terrain dưới lòng đường phố
local MUC_NUOC = 0 -- ô nước Terrain ghi tới độ cao này
local MAT_NUOC = MUC_NUOC -- mặt nước hiển thị, thấp hơn mặt đá lát ≈ 1,1 m
local CAO_VIA_HE = CAO_NEN + 0.05 -- nhô hơn mặt đất 1 chút cho khỏi chập hình
local CAO_BO_VIA = CAO_VIA_HE + 0.02
local CAO_DUONG = CAO_VIA_HE - 0.5
local CAO_NGO = CAO_NEN + 0.08
local DAY = 1 -- độ dày mỗi tấm

-- Màu theo loại đường (1 đường lớn, 2 phố lớn, 3 phố nhỏ, 4 ngõ, 5 ngõ cụt)
local MAU_DUONG: { [number]: Color3 } = {
	-- Mặt nhựa phố lớn / phố nhỏ cùng 1 màu như ngoài đời (khác màu sẽ lộ vết ghép ở ngã tư)
	[1] = Color3.fromRGB(68, 70, 76),
	[2] = Color3.fromRGB(68, 70, 76),
	[3] = Color3.fromRGB(68, 70, 76),
	-- Ngõ đổ bê tông; ngõ cụt cùng màu ngõ thường để người chơi không nhìn màu mà đoán được ngõ cụt
	[4] = Color3.fromRGB(150, 144, 134),
	[5] = Color3.fromRGB(150, 144, 134),
}
local MAU_VIA_HE = Color3.fromRGB(184, 176, 164) -- đá lát vỉa hè Hà Nội
local MAU_BO_VIA = Color3.fromRGB(214, 210, 202) -- bó vỉa đá sáng
local MAU_NEN = Color3.fromRGB(206, 198, 180)


local function taoTam(ten: string, cf: CFrame, size: Vector3, mau: Color3, vatLieu: Enum.Material, cha: Instance): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Anchored = true
	p.CanCollide = true
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = vatLieu
	p.Color = mau
	p.Size = size
	p.CFrame = cf
	p.Parent = cha
	return p
end

-- Tấm tròn (lấp góc ở điểm uốn và nút giao). Cylinder của Roblox nằm theo trục X nên xoay 90°.
local function taoDia(ten: string, x: number, z: number, banKinh: number, cao: number, mau: Color3, vatLieu: Enum.Material, cha: Instance): Part
	local p = taoTam(ten, CFrame.new(x, cao - DAY / 2, z) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(DAY, banKinh * 2, banKinh * 2), mau, vatLieu, cha)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- Tấm chữ nhật nối 2 điểm (x1,z1) → (x2,z2), mặt trên ở độ cao "cao"
local function taoDoanThang(ten: string, x1: number, z1: number, x2: number, z2: number, rong: number, cao: number, mau: Color3, vatLieu: Enum.Material, cha: Instance): Part?
	local a = Vector3.new(x1, cao - DAY / 2, z1)
	local b = Vector3.new(x2, cao - DAY / 2, z2)
	local dai = (b - a).Magnitude
	if dai < 0.05 then
		return nil
	end
	local cf = CFrame.lookAt((a + b) / 2, b)
	return taoTam(ten, cf, Vector3.new(rong, DAY, dai), mau, vatLieu, cha)
end

-- Chia 1 tam giác nằm ngang thành 2 khối nêm (cách làm quen thuộc của cộng đồng Roblox).
-- Trả về danh sách {CFrame, Size}; "day" là bề dày theo phương thẳng đứng.
type Nem = { cf: CFrame, size: Vector3 }
local function tamGiacThanhNem(a: Vector3, b: Vector3, c: Vector3, day: number): { Nem }
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	-- Đưa cạnh dài nhất về vị trí bc
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local phap = ac:Cross(ab)
	local ketQua: { Nem } = {}
	if phap.Magnitude < 1e-4 or bc.Magnitude < 1e-3 then
		return ketQua -- tam giác suy biến, bỏ qua
	end
	local right = phap.Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local cao = math.abs(ab:Dot(up))
	local d1 = math.abs(ab:Dot(back))
	if d1 > 0.01 and cao > 0.01 then
		table.insert(ketQua, { cf = CFrame.fromMatrix((a + b) / 2, right, up, back), size = Vector3.new(day, cao, d1) })
	end
	local d2 = math.abs(ac:Dot(back))
	if d2 > 0.01 and cao > 0.01 then
		table.insert(ketQua, { cf = CFrame.fromMatrix((a + c) / 2, -right, up, -back), size = Vector3.new(day, cao, d2) })
	end
	return ketQua
end

-- Tam giác vuông nằm ngang (A là góc vuông) = đúng 1 khối nêm
local function nemVuong(a: Vector3, b: Vector3, c: Vector3, day: number): Nem?
	local ab, ac = b - a, c - a
	local h, l = ab.Magnitude, ac.Magnitude
	if h < 0.02 or l < 0.02 then
		return nil
	end
	local yv = ab.Unit
	local zv = -ac.Unit
	local xv = yv:Cross(zv)
	return { cf = CFrame.fromMatrix((b + c) / 2, xv, yv, zv), size = Vector3.new(day, h, l) }
end

-- Điểm (x, z) có nằm trong đa giác không (đếm số lần cắt)
local function trongDaGiac(x: number, z: number, dg: { { number } }): boolean
	local trong = false
	local j = #dg
	for i = 1, #dg do
		local xi, zi, xj, zj = dg[i][1], dg[i][2], dg[j][1], dg[j][2]
		if (zi > z) ~= (zj > z) and x < (xj - xi) * (z - zi) / (zj - zi) + xi then
			trong = not trong
		end
		j = i
	end
	return trong
end

-- Khoảng cách nhỏ nhất từ điểm (x, z) tới đường viền đa giác
local function khoangCachToiVien(x: number, z: number, dg: { { number } }): number
	local tot = math.huge
	for i = 1, #dg - 1 do
		local ax, az, bx, bz = dg[i][1], dg[i][2], dg[i + 1][1], dg[i + 1][2]
		local dx, dz = bx - ax, bz - az
		local L2 = dx * dx + dz * dz
		local t = if L2 > 0 then math.clamp(((x - ax) * dx + (z - az) * dz) / L2, 0, 1) else 0
		local px, pz = ax + dx * t - x, az + dz * t - z
		tot = math.min(tot, px * px + pz * pz)
	end
	return math.sqrt(tot)
end

function DungKhu1.Dung()
	assert(not RunService:IsRunning(), "Chỉ dựng map ở chế độ Edit, không dựng khi đang Play")

	-- Dùng bản sao để luôn đọc dữ liệu mới nhất (require trong Studio nhớ kết quả lần trước)
	local nguon = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BanDoKhu1") :: ModuleScript
	local BanDo = require(nguon:Clone()) :: any

	-- Xóa bản cũ (nếu có)
	local cu = workspace:FindFirstChild("Khu1")
	if cu then
		cu:Destroy()
	end

	local goc = Instance.new("Model")
	goc.Name = "Khu1"
	local thuMuc: { [string]: Folder } = {}
	for _, ten in { "Ho", "ViaHe", "BoVia", "NenLot", "Duong", "QuayDau", "DenTinHieu" } do
		local f = Instance.new("Folder")
		f.Name = ten
		f.Parent = goc
		thuMuc[ten] = f
	end
	goc:SetAttribute("NguonDuLieu", "OpenStreetMap contributors")
	goc:SetAttribute("PhienBanDuLieu", BanDo.phienBan)

	local nut: { { number } } = BanDo.nut
	local doan: { any } = BanDo.doan
	local Hinh = require((game:GetService("ServerStorage"):WaitForChild("ServerModules"):WaitForChild("HinhDuongKhu1") :: ModuleScript):Clone()) :: any

	local khungX1, khungX2, khungZ1, khungZ2 = math.huge, -math.huge, math.huge, -math.huge
	for _, p in nut do
		khungX1 = math.min(khungX1, p[1])
		khungX2 = math.max(khungX2, p[1])
		khungZ1 = math.min(khungZ1, p[2])
		khungZ2 = math.max(khungZ2, p[2])
	end

	-- Mỗi lớp: độ cao mặt trên, màu, vật liệu, thư mục
	type Lop = { cao: number, mau: Color3, vl: Enum.Material, cha: Folder, ten: string }
	local LOP: { [number]: Lop } = {}
	for loai = 1, 5 do
		LOP[loai] = {
			cao = if loai >= 4 then CAO_NGO else CAO_DUONG,
			mau = MAU_DUONG[loai],
			vl = if loai >= 4 then Enum.Material.Concrete else Enum.Material.Asphalt,
			cha = thuMuc.Duong,
			ten = if loai >= 4 then "Ngo" else "Duong",
		}
	end
	LOP[6] = { cao = CAO_VIA_HE, mau = MAU_VIA_HE, vl = Enum.Material.Pavement, cha = thuMuc.ViaHe, ten = "ViaHe" }
	LOP[7] = { cao = CAO_BO_VIA, mau = MAU_BO_VIA, vl = Enum.Material.Concrete, cha = thuMuc.BoVia, ten = "BoVia" }
	-- Tấm nền lót: che chỗ dốc đất quanh phần đất đã hạ dưới lòng đường (ngang mặt đất, cao hơn đất 0,02)
	LOP[8] = { cao = CAO_NEN + 0.02, mau = MAU_NEN, vl = Enum.Material.Concrete, cha = thuMuc.NenLot, ten = "NenLot" }
	LOP[9] = { cao = CAO_NEN + 0.02, mau = Color3.fromRGB(205, 203, 198), vl = Enum.Material.Pavement, cha = thuMuc.NenLot, ten = "NenLotDa" }
	-- Tấm lót nhựa: dải sát mép đường không có vỉa hè, thấp hơn mặt đường 0,03 nên luôn nằm dưới lòng đường,
	-- chỉ lộ ra đúng chỗ khe hở giữa mép đường và nền đất (trông như lề đường nhựa)
	LOP[10] = { cao = CAO_DUONG - 0.03, mau = MAU_DUONG[1], vl = Enum.Material.Asphalt, cha = thuMuc.NenLot, ten = "NenLotNhua" }

	local soTam = 0
	local function nemTuNem(n: Nem, lop: Lop)
		local w = Instance.new("WedgePart")
		w.Name = lop.ten
		w.Anchored = true
		w.CastShadow = false
		w.TopSurface = Enum.SurfaceType.Smooth
		w.BottomSurface = Enum.SurfaceType.Smooth
		w.Material = lop.vl
		w.Color = lop.mau
		w.Size = n.size
		w.CFrame = n.cf
		w.Parent = lop.cha
		soTam += 1
	end

	-- Tấm chữ nhật: lòng đường, vỉa hè, bó vỉa
	for i, h in Hinh.hcn do
		local lop = LOP[h[6]]
		local cf = CFrame.new(h[1], lop.cao - DAY / 2, h[2]) * CFrame.Angles(0, -h[5], 0)
		-- goc tính trong mặt phẳng (X, Z): trục X của tấm quay theo hướng "dai"
		local tam = taoTam(lop.ten, cf, Vector3.new(h[3], DAY, h[4]), lop.mau, lop.vl, lop.cha)
		if h[6] == 9 then
			tam.MaterialVariant = "DaLatGranite"
		end
		soTam += 1
		if i % 800 == 0 then
			task.wait()
		end
	end
	-- Tam giác vuông (1 nêm) và tam giác thường (2 nêm)
	for i, t in Hinh.tgv do
		local lop = LOP[t[7]]
		local y = lop.cao - 0.01 - DAY / 2 -- thấp hơn tấm chữ nhật 1 chút: chỗ chồng mép không nhấp nháy
		local n = nemVuong(Vector3.new(t[1], y, t[2]), Vector3.new(t[3], y, t[4]), Vector3.new(t[5], y, t[6]), DAY)
		if n then
			nemTuNem(n, lop)
		end
		if i % 800 == 0 then
			task.wait()
		end
	end
	for i, t in Hinh.tg do
		local lop = LOP[t[7]]
		local y = lop.cao - 0.02 - DAY / 2
		for _, n in tamGiacThanhNem(Vector3.new(t[1], y, t[2]), Vector3.new(t[3], y, t[4]), Vector3.new(t[5], y, t[6]), DAY) do
			nemTuNem(n, lop)
		end
		if i % 800 == 0 then
			task.wait()
		end
	end

	-- Dốc đầu ngõ: từ lòng đường phố lên mặt ngõ, đi qua chỗ vỉa hè
	local CAO_DOC = CAO_NGO - CAO_DUONG
	for _, d in Hinh.doc do
		local p1 = Vector3.new(d[1], 0, d[2])
		local p2 = Vector3.new(d[3], 0, d[4])
		local dai = (p2 - p1).Magnitude
		if dai > 0.1 then
			local tam = Vector3.new((d[1] + d[3]) / 2, CAO_DUONG + CAO_DOC / 2, (d[2] + d[4]) / 2)
			local huong = (p2 - p1).Unit
			-- Khối nêm cao ở mặt sau (+Z): quay +Z về phía đầu cao (phía trong ngõ)
			local w = Instance.new("WedgePart")
			w.Name = "DocNgo"
			w.Anchored = true
			w.CastShadow = false
			w.Material = Enum.Material.Concrete
			w.Color = MAU_DUONG[4]
			w.Size = Vector3.new(d[5], CAO_DOC, dai)
			w.CFrame = CFrame.lookAt(tam, tam - huong)
			w.Parent = thuMuc.Duong
			-- lớp đệm dưới dốc cho khỏi hở
			taoTam("DocNgoDem", CFrame.lookAt(Vector3.new(tam.X, CAO_DUONG - DAY / 2, tam.Z), Vector3.new(tam.X, CAO_DUONG - DAY / 2, tam.Z) - huong), Vector3.new(d[5], DAY, dai), MAU_DUONG[4], Enum.Material.Concrete, thuMuc.Duong)
			soTam += 2
		end
	end

	-- Cuối ngõ cụt: bãi quay đầu đường kính 8 m (≈ 28,6 studs), ngang mặt ngõ
	for i, d in doan do
		if d[4] == 5 then
			local b = d[2]
			local qd = taoDia("QuayDau", nut[b][1], nut[b][2], 14.3, CAO_NGO - 0.01, MAU_DUONG[5], Enum.Material.Concrete, thuMuc.QuayDau)
			qd:SetAttribute("Doan", i)
			soTam += 1
		end
	end

	-- Vạch qua đường (ngựa vằn) + vạch dừng (#71) + vạch vàng liền giữa đường 2 chiều phố lớn (#72) ở ngã tư có đèn: tấm sơn mỏng nằm trên mặt đường,
	-- không va chạm / không nhận tia (xe và tia dò mặt đất đi xuyên qua), không đổ bóng.
	do
		local thuMucVach = Instance.new("Folder")
		thuMucVach.Name = "VachKeDuong"
		thuMucVach.Parent = goc
		local MAU_SON = Color3.fromRGB(236, 236, 230)
		local MAU_VANG = Color3.fromRGB(240, 190, 30) -- vạch chia 2 chiều xe chạy: màu vàng (chuẩn Việt Nam)
		local TEN_VACH = { "VachQuaDuong", "VachDung", "VachVang" }
		for _, v in Hinh.vach or {} do
			local p = Instance.new("Part")
			p.Name = TEN_VACH[v[6]] or "Vach"
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CastShadow = false
			p.Material = Enum.Material.SmoothPlastic
			p.Color = if v[6] == 3 then MAU_VANG else MAU_SON
			p.TopSurface = Enum.SurfaceType.Smooth
			p.BottomSurface = Enum.SurfaceType.Smooth
			p.Size = Vector3.new(v[3], 0.04, v[4])
			p.CFrame = CFrame.new(v[1], CAO_DUONG + 0.02, v[2]) * CFrame.Angles(0, -v[5], 0)
			p.Parent = thuMucVach
			soTam += 1
		end
	end

	-- Đèn tín hiệu, #66 + #67: mỗi ngã tư 2 cột ở 2 góc chéo, sát mép vỉa hè; mỗi cột tối đa 2 mặt đèn.
	-- Mỗi mặt đèn là 1 Model "MatDen" (Attribute Pha = 1 trục chính / 2 đường cắt ngang) gồm hộp, 3 bóng Do/Vang/Xanh
	-- và ô số đếm ngược (SurfaceGui). Màu đèn + số do Client/DenGiaoThong đổi theo đồng hồ chung (Shared/DenTinHieu).
	local MAU_COT = Color3.fromRGB(58, 60, 64)
	local chuKy: { [number]: { number } } = {}
	for _, c in Hinh.chuKy or {} do
		chuKy[c[1]] = c
	end
	for i, d in Hinh.den do
		local m = Instance.new("Model")
		m.Name = "DenTinHieu"
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic -- tải trọn cột + đèn cùng lúc
		m:SetAttribute("Nut", d[5])
		local ck = chuKy[d[5]]
		m:SetAttribute("XanhPha1", if ck then ck[2] else 20)
		m:SetAttribute("XanhPha2", if ck then ck[3] else 14)
		m:SetAttribute("LechNhip", if ck then ck[4] else 0)
		local CAO_COT = 11 -- ≈ 3,1 m
		local cot = taoTam("Cot", CFrame.new(d[1], CAO_VIA_HE - 1 + CAO_COT / 2, d[2]), Vector3.new(0.45, CAO_COT, 0.45), MAU_COT, Enum.Material.Metal, m)
		cot.CanCollide = true
		local dsMat = { { Vector3.new(d[3], 0, d[4]).Unit, d[8] or 1 } }
		if d[6] and d[7] and (d[6] ~= 0 or d[7] ~= 0) then
			table.insert(dsMat, { Vector3.new(d[6], 0, d[7]).Unit, d[9] or 2 })
		end
		for _, md0 in dsMat do
			local huong: Vector3 = md0[1]
			local mat = Instance.new("Model")
			mat.Name = "MatDen"
			mat:SetAttribute("Pha", md0[2])
			local tamHop = Vector3.new(d[1], CAO_VIA_HE + CAO_COT - 3, d[2]) + huong * 0.6
			local hop = taoTam("HopDen", CFrame.lookAt(tamHop, tamHop + huong), Vector3.new(1.3, 3.6, 0.8), Color3.fromRGB(25, 25, 28), Enum.Material.SmoothPlastic, mat)
			hop.CanCollide = false
			-- Sửa 11/12 (soát lại): pivot của mặt đèn = HopDen (LookVector = hướng mặt đèn nhìn về xe tới); trước đây
			-- không có PrimaryPart nên GetPivot() có thể thẳng trục thế giới → server/NPC chọn sai pha đèn
			mat.PrimaryPart = hop
			local mauDen = { { "Do", Color3.fromRGB(110, 20, 20), 1.1 }, { "Vang", Color3.fromRGB(110, 85, 15), 0 }, { "Xanh", Color3.fromRGB(15, 90, 40), -1.1 } }
			for _, md in mauDen do
				local tamDen = tamHop + huong * 0.42 + Vector3.new(0, md[3] :: number, 0)
				local den = taoTam(md[1] :: string, CFrame.lookAt(tamDen, tamDen + huong) * CFrame.Angles(0, math.rad(90), 0), Vector3.new(0.1, 0.9, 0.9), md[2] :: Color3, Enum.Material.SmoothPlastic, mat)
				den.Shape = Enum.PartType.Cylinder
				den.CanCollide = false
			end
			-- ô số đếm ngược (đèn Hà Nội): mặt trước nhìn về phía xe tới
			local tamSo = tamHop + Vector3.new(0, -2.4, 0)
			local so = taoTam("DemNguoc", CFrame.lookAt(tamSo, tamSo + huong), Vector3.new(1.3, 1, 0.6), Color3.fromRGB(20, 20, 22), Enum.Material.SmoothPlastic, mat)
			so.CanCollide = false
			local sg = Instance.new("SurfaceGui")
			sg.Name = "So"
			sg.Face = Enum.NormalId.Front
			sg.CanvasSize = Vector2.new(130, 100)
			sg.LightInfluence = 0
			sg.MaxDistance = 220 -- xa hơn ≈ 60 m thì không vẽ số (nhẹ máy)
			local chu = Instance.new("TextLabel")
			chu.Name = "Chu"
			chu.Size = UDim2.fromScale(1, 1)
			chu.BackgroundTransparency = 1
			chu.Font = Enum.Font.Arcade
			chu.TextScaled = true
			chu.Text = ""
			chu.TextColor3 = Color3.fromRGB(255, 60, 50)
			chu.Parent = sg
			sg.Parent = so
			mat.Parent = m
			soTam += 5
		end
		m.PrimaryPart = cot
		m.Parent = thuMuc.DenTinHieu
		soTam += 1
	end
	task.wait()

	-- ===== NỀN ĐẤT + HỒ HOÀN KIẾM bằng Terrain (nước thật, có gợn sóng) =====
	local Terrain = workspace.Terrain
	Terrain:Clear()
	Terrain:SetMaterialColor(Enum.Material.Concrete, MAU_NEN)
	Terrain:SetMaterialColor(Enum.Material.Pavement, Color3.fromRGB(205, 203, 198))
	-- Đá lát granite ô vuông (vật liệu DaLatGranite trong MaterialService) thay cho kiểu gạch mặc định
	local MaterialService = game:GetService("MaterialService")
	local daLat = MaterialService:FindFirstChild("DaLatGranite", true)
	if daLat and daLat:IsA("MaterialVariant") then
		daLat.StudsPerTile = 8
		MaterialService:SetBaseMaterialOverride(Enum.Material.Pavement, "DaLatGranite")
	end
	Terrain:SetMaterialColor(Enum.Material.Mud, Color3.fromRGB(70, 66, 52))
	Terrain.WaterColor = Color3.fromRGB(74, 104, 62) -- màu xanh rêu của Hồ Gươm
	Terrain.WaterTransparency = 0.3
	Terrain.WaterReflectance = 0.3 -- bớt chói: vệt nắng phản chiếu trông như vật nổi
	Terrain.WaterWaveSize = 0.06 -- gợn nhẹ như mặt Hồ Gươm
	Terrain.WaterWaveSpeed = 6

	-- Nền đất phủ toàn khu: khối đặc tới y = 0, rồi lớp ô 0..4 độ đầy 0,5 → mặt đất ở y = 4
	local LE = 150
	-- khung khớp lưới ô Terrain 4 studs: lệch lưới thì mép các khối lấp bị ô "nửa đầy", nổi lên thành vệt dưới mặt hồ
	local x0, x1 = math.floor((khungX1 - LE) / 4) * 4, math.ceil((khungX2 + LE) / 4) * 4
	local z0, z1 = math.floor((khungZ1 - LE) / 4) * 4, math.ceil((khungZ2 + LE) / 4) * 4
	local O = 1024
	local x = x0
	while x < x1 do
		local w = math.min(O, x1 - x)
		local z = z0
		while z < z1 do
			local h = math.min(O, z1 - z)
			Terrain:FillBlock(CFrame.new(x + w / 2, -8, z + h / 2), Vector3.new(w, 16, h), Enum.Material.Concrete)
			z += h
		end
		x += w
		task.wait()
	end

	-- Các ô 4×4 dưới lòng đường phố được hạ xuống y = 2 để lòng đường thấp hơn vỉa hè.
	-- Danh sách ô đã tính sẵn (HinhDuongKhu1.thap): chỉ hạ ô mà xung quanh đều có mặt đường / vỉa hè che kín,
	-- nên không bao giờ lộ hố đất.
	local O_VOXEL = 4
	local oThap: { [number]: boolean } = {}
	local function khoaO(ix: number, iz: number): number
		return (ix + 20000) * 40000 + (iz + 20000)
	end
	for _, r in Hinh.thap do
		for ix = r[2], r[3] do
			oThap[khoaO(ix, r[1])] = true
		end
	end
	do
		local CUM_NEN = 64 * O_VOXEL
		local gx0 = math.floor(x0 / O_VOXEL) * O_VOXEL
		local gz0 = math.floor(z0 / O_VOXEL) * O_VOXEL
		local cx = gx0
		while cx < x1 do
			local cz = gz0
			while cz < z1 do
				local vung = Region3.new(Vector3.new(cx, 0, cz), Vector3.new(cx + CUM_NEN, 4, cz + CUM_NEN))
				local vatLieu, doDay = Terrain:ReadVoxels(vung, O_VOXEL)
				for ix = 1, vatLieu.Size.X do
					local gx = cx // O_VOXEL + ix - 1
					for iz = 1, vatLieu.Size.Z do
						local gz = cz // O_VOXEL + iz - 1
						if oThap[khoaO(gx, gz)] then
							vatLieu[ix][1][iz] = Enum.Material.Air
							doDay[ix][1][iz] = 0
						else
							vatLieu[ix][1][iz] = Enum.Material.Concrete
							doDay[ix][1][iz] = 0.5
						end
					end
				end
				Terrain:WriteVoxels(vung, O_VOXEL, vatLieu, doDay)
				cz += CUM_NEN
			end
			cx += CUM_NEN
			task.wait()
		end
	end

	-- Hồ + đá lát quanh hồ: ghi thẳng từng ô Terrain 4×4 studs theo đúng viền thật.
	-- (Cách cũ ghép tam giác để lại mảnh vụn nổi trên mặt nước nên đã bỏ.)
	local vien: { { number } } = BanDo.hoVien or {}
	local dao: { { { number } } } = BanDo.hoDao or {}
	local function trongNuoc(px: number, pz: number): boolean
		if not trongDaGiac(px, pz, vien) then
			return false
		end
		for _, d in dao do
			if trongDaGiac(px, pz, d) then
				return false
			end
		end
		return true
	end
	local function trenDao(px: number, pz: number): boolean
		for _, d in dao do
			if trongDaGiac(px, pz, d) then
				return true
			end
		end
		return false
	end
	local DAI_LAT = 107 -- dải đá lát rộng ≈ 30 m tính từ mép nước
	local function catLoiXuong(px: number, pz: number): boolean
		for _, b in (BanDo.hoBac or {}) :: { { number } } do
			local dx, dz = px - b[1], pz - b[2]
			local s_ = dx * b[3] + dz * b[4]
			local l_ = -dx * b[4] + dz * b[3]
			if s_ > -7 and s_ < 30 and math.abs(l_) < 7.5 then
				return true
			end
		end
		return false
	end
	local hx0, hx1, hz0, hz1 = math.huge, -math.huge, math.huge, -math.huge
	for _, v in vien do
		hx0, hx1 = math.min(hx0, v[1]), math.max(hx1, v[1])
		hz0, hz1 = math.min(hz0, v[2]), math.max(hz1, v[2])
	end
	local CUM = 64 * O_VOXEL -- xử lý từng cụm 64 × 64 ô
	local gx0 = math.floor((hx0 - DAI_LAT) / O_VOXEL) * O_VOXEL
	local gz0 = math.floor((hz0 - DAI_LAT) / O_VOXEL) * O_VOXEL
	local gx1 = math.ceil((hx1 + DAI_LAT) / O_VOXEL) * O_VOXEL
	local gz1 = math.ceil((hz1 + DAI_LAT) / O_VOXEL) * O_VOXEL
	local cx = gx0
	while cx < gx1 do
		local cz = gz0
		while cz < gz1 do
			local vung = Region3.new(Vector3.new(cx, -16, cz), Vector3.new(math.min(cx + CUM, gx1), 4, math.min(cz + CUM, gz1)))
			local vatLieu, doDay = Terrain:ReadVoxels(vung, O_VOXEL)
			local sx, sy, sz = vatLieu.Size.X, vatLieu.Size.Y, vatLieu.Size.Z
			for ix = 1, sx do
				local px = cx + (ix - 0.5) * O_VOXEL
				for iz = 1, sz do
					local pz = cz + (iz - 0.5) * O_VOXEL
					if trongNuoc(px, pz) then
						-- Cột nước: đáy bùn → nước → mặt nước ở độ cao MUC_NUOC (-4)
						for iy = 1, sy do
							local y = -16 + (iy - 0.5) * O_VOXEL
							if y < -12 then
								vatLieu[ix][iy][iz] = Enum.Material.Mud
								doDay[ix][iy][iz] = 1
							elseif y < MUC_NUOC then
								vatLieu[ix][iy][iz] = Enum.Material.Water
								doDay[ix][iy][iz] = 1
							else
								vatLieu[ix][iy][iz] = Enum.Material.Air
								doDay[ix][iy][iz] = 0
							end
						end
					elseif catLoiXuong(px, pz) then
						-- đầu lối xuống bậc: bỏ lớp đất trên cùng, bậc đá và sân đá đầu lối sẽ phủ kín
						vatLieu[ix][sy - 1][iz] = Enum.Material.Pavement
						vatLieu[ix][sy][iz] = Enum.Material.Air
						doDay[ix][sy][iz] = 0
					elseif trenDao(px, pz) or khoangCachToiVien(px, pz, vien) <= DAI_LAT then
						-- Lớp trên cùng lát đá (giữ nguyên chỗ đã hạ thấp dưới lòng đường)
						vatLieu[ix][sy - 1][iz] = Enum.Material.Pavement
						if doDay[ix][sy][iz] > 0 then
							vatLieu[ix][sy][iz] = Enum.Material.Pavement
						end
					end
				end
			end
			Terrain:WriteVoxels(vung, O_VOXEL, vatLieu, doDay)
			task.wait()
			cz += CUM
		end
		cx += CUM
	end

	-- 3 lối xuống hồ: một khối bậc đá liền, nhô ra mặt nước, 2 bên có thành đá cùng màu đá bó kè
	--   (đi liền với đá bó 2 bên), bậc và bến lát cùng loại đá granite với bờ hồ.
	--   Khung tọa độ của mỗi lối: s = khoảng cách ra phía mặt hồ tính từ mép nước, l = lệch sang ngang.
	local MAU_KE = Color3.fromRGB(176, 172, 164)
	local MAU_DA_LAT = Color3.fromRGB(205, 203, 198)
	local MAU_LAN_CAN = Color3.fromRGB(46, 84, 62)
	local KE_TREN, KE_DUOI = CAO_NEN - 0.04, CAO_NEN - 9 -- thấp hơn mặt đất 1 chút: đất phẳng phủ lên, chỗ đất bị trũng thì lộ đá
	local bac: { { number } } = BanDo.hoBac or {}
	local RONG_BAC = 12 -- bề rộng lòng bậc
	local DAY_THANH = 1.5 -- bề dày thành đá 2 bên
	local SAU_BAC = 3 -- mỗi bậc sâu 3 studs (≈ 0,85 m)
	local CAO_BAC = 0.6 -- mỗi bậc cao 0,6 studs (≈ 17 cm)
	local DAI_BEN = 8 -- bến đá sát mặt nước
	local soBac = math.max(2, math.floor((CAO_NEN - (MAT_NUOC + 0.4)) / CAO_BAC - 0.5))
	local cuoiBen = SAU_BAC * soBac + DAI_BEN
	local function khoiLoi(ten: string, P: Vector3, n: Vector3, s1: number, s2: number, l1: number, l2: number, yTren: number, mau: Color3, vl: Enum.Material)
		-- khối hộp trong khung (s, l), đáy ở đáy kè
		local ngang = Vector3.new(-n.Z, 0, n.X)
		local tam = P + n * ((s1 + s2) / 2) + ngang * ((l1 + l2) / 2)
		local cao = yTren - KE_DUOI
		local y = KE_DUOI + cao / 2
		local cf = CFrame.lookAt(Vector3.new(tam.X, y, tam.Z), Vector3.new(tam.X, y, tam.Z) + n)
		local p = taoTam(ten, cf, Vector3.new(math.abs(l2 - l1), cao, math.abs(s2 - s1)), mau, vl, thuMuc.Ho)
		if vl == Enum.Material.Pavement then
			p.MaterialVariant = "DaLatGranite"
		end
		soTam += 1
		return p
	end
	local function lanCan(ax: number, az: number, bx: number, bz: number, yDay: number)
		-- Ngoài đời bờ Hồ Gươm không có lan can, nên đây là tường VÔ HÌNH:
		-- người và xe không rơi xuống hồ (không có bơi ở Hồ Gươm), nhưng nhìn vẫn thoáng như thật.
		local p = taoDoanThang("ChanVoHinh", ax, az, bx, bz, 0.5, 1, MAU_LAN_CAN, Enum.Material.SmoothPlastic, thuMuc.Ho)
		if p then
			p.Size = Vector3.new(0.5, 8, p.Size.Z + 0.4)
			p.CFrame = CFrame.new(p.Position.X, yDay + 4, p.Position.Z) * p.CFrame.Rotation
			p.Transparency = 1
			p.CastShadow = false
			soTam += 1
		end
	end
	-- (s, l) của 1 điểm so với 1 lối xuống: dùng để chừa chỗ cho đá bó và tường vô hình
	local function trongLoiXuong(x: number, z: number, nole: number): boolean
		for _, b in bac do
			local dx, dz = x - b[1], z - b[2]
			local s_ = dx * b[3] + dz * b[4]
			local l_ = -dx * b[4] + dz * b[3]
			if s_ > -6 and s_ < cuoiBen + 2 and math.abs(l_) < RONG_BAC / 2 + nole then
				return true
			end
		end
		return false
	end
	for _, b in bac do
		local P = Vector3.new(b[1], 0, b[2])
		local n = Vector3.new(b[3], 0, b[4]).Unit
		local ngang = Vector3.new(-n.Z, 0, n.X)
		local nua = RONG_BAC / 2
		-- các bậc: bậc 1 bắt đầu từ chỗ đá bó bị chừa (s = -1,5)
		for k = 1, soBac do
			local s1 = if k == 1 then -1.5 else SAU_BAC * (k - 1)
			khoiLoi("BacThang", P, n, s1, SAU_BAC * k, -nua, nua, CAO_NEN - CAO_BAC * k, MAU_DA_LAT, Enum.Material.Pavement)
		end
		-- sân đá đầu lối xuống, ngang mặt đá lát bờ hồ (che chỗ đất đã bỏ)
		khoiLoi("SanLoi", P, n, -12, -1.5, -(nua + DAY_THANH + 4), nua + DAY_THANH + 4, CAO_NEN + 0.02, MAU_DA_LAT, Enum.Material.Pavement)
		-- bến đá sát mặt nước
		khoiLoi("BenDa", P, n, SAU_BAC * soBac, cuoiBen, -nua, nua, MAT_NUOC + 0.4, MAU_DA_LAT, Enum.Material.Pavement)
		-- 2 thành đá 2 bên + gờ cuối bến (thấp), cùng màu đá bó kè để liền với kè
		for _, phia in { -1, 1 } do
			local l1, l2 = phia * nua, phia * (nua + DAY_THANH)
			khoiLoi("ThanhBac", P, n, -1.5, cuoiBen + DAY_THANH, math.min(l1, l2), math.max(l1, l2), KE_TREN, MAU_KE, Enum.Material.SmoothPlastic)
		end
		khoiLoi("GoBen", P, n, cuoiBen, cuoiBen + DAY_THANH, -nua, nua, MAT_NUOC + 0.7, MAU_KE, Enum.Material.SmoothPlastic)
		-- tường vô hình: 2 bên ngoài thành đá và cuối bến
		local ra = nua + DAY_THANH
		local g1, g2 = P + n * (cuoiBen + DAY_THANH) + ngang * ra, P + n * (cuoiBen + DAY_THANH) - ngang * ra
		local d1, d2 = P + n * -1 + ngang * ra, P + n * -1 - ngang * ra
		lanCan(g1.X, g1.Z, g2.X, g2.Z, MAT_NUOC + 0.4)
		lanCan(g1.X, g1.Z, d1.X, d1.Z, MAT_NUOC + 0.4)
		lanCan(g2.X, g2.Z, d2.X, d2.Z, MAT_NUOC + 0.4)
	end

	-- Kè đá liền mạch, uốn mềm theo mép hồ và mép 2 đảo:
	-- mỗi đoạn là 1 tứ giác (mép nước → mép bờ) chia 2 tam giác, dựng thành khối nêm đứng
	-- Dải 1 (mép nước → hết đá bó): đá bó kè màu sáng.
	-- Dải 2 (sát kè, rộng ≈ 3 m): đá lát granite dựng bằng khối, che chỗ mặt đất Terrain bị trũng ở mép nước.
	local function nemKe(a: Vector3, b: Vector3, c: Vector3, laDaLat: boolean)
		-- Đá bó: khối sâu xuống tận đáy kè. Đá lát ven: tấm mỏng 0,3 stud nằm ngay dưới mặt đất
		-- (đất phẳng thì phủ lên, chỗ đất trũng thì tấm này lộ ra che lỗ; không tạo vách tối khi nhìn xa)
		local day = if laDaLat then 0.3 else KE_TREN - KE_DUOI
		local yTam = KE_TREN - day / 2
		a, b, c = Vector3.new(a.X, yTam, a.Z), Vector3.new(b.X, yTam, b.Z), Vector3.new(c.X, yTam, c.Z)
		for _, nem in tamGiacThanhNem(a, b, c, day) do
			local w = Instance.new("WedgePart")
			w.Name = if laDaLat then "DaLatVen" else "KeDa"
			w.Anchored = true
			w.CastShadow = false
			w.TopSurface = Enum.SurfaceType.Smooth
			w.BottomSurface = Enum.SurfaceType.Smooth
			if laDaLat then
				w.Material = Enum.Material.Pavement
				w.MaterialVariant = "DaLatGranite"
				w.Color = Color3.fromRGB(205, 203, 198)
			else
				w.Material = Enum.Material.SmoothPlastic -- trơn để các mảnh ghép không lộ đường nối
				w.Color = MAU_KE
			end
			w.Size = nem.size
			w.CFrame = nem.cf
			w.Parent = thuMuc.Ho
			soTam += 1
		end
	end
	local yGiua = (KE_TREN + KE_DUOI) / 2
	local function v3(x: number, z: number): Vector3
		return Vector3.new(x, yGiua, z)
	end
	-- Cắt đa giác lồi theo nửa mặt phẳng: giữ phần có f(p) >= 0
	local function catNuaMP(dg: { Vector3 }, f: (Vector3) -> number): { Vector3 }
		local ra: { Vector3 } = {}
		for i = 1, #dg do
			local p, q = dg[i], dg[(i % #dg) + 1]
			local fp, fq = f(p), f(q)
			if fp >= 0 then
				table.insert(ra, p)
			end
			if (fp >= 0) ~= (fq >= 0) then
				table.insert(ra, p:Lerp(q, fp / (fp - fq)))
			end
		end
		return ra
	end
	local function nemDaGiac(dg: { Vector3 }, laDaLat: boolean)
		for i = 2, #dg - 1 do
			nemKe(dg[1], dg[i], dg[i + 1], laDaLat)
		end
	end
	-- Đá bó: phần nằm trong lòng lối xuống thì cắt bỏ đúng tới mép thành đá
	local function nemDaBo(dg: { Vector3 })
		local manh: { { Vector3 } } = { dg }
		for _, b in bac do
			local moi: { { Vector3 } } = {}
			local nua = RONG_BAC / 2
			for _, m in manh do
				local gan = false
				for _, p in m do
					local dx, dz = p.X - b[1], p.Z - b[2]
					local s_ = dx * b[3] + dz * b[4]
					if s_ > -8 and s_ < cuoiBen + 4 and math.abs(-dx * b[4] + dz * b[3]) < nua + 20 then
						gan = true
					end
				end
				if not gan then
					table.insert(moi, m)
				else
					for _, phia in { -1, 1 } do
						local phan = catNuaMP(m, function(p: Vector3): number
							local dx, dz = p.X - b[1], p.Z - b[2]
							return phia * (-dx * b[4] + dz * b[3]) - nua
						end)
						if #phan >= 3 then
							table.insert(moi, phan)
						end
					end
				end
			end
			manh = moi
		end
		for _, m in manh do
			nemDaGiac(m, false)
		end
	end
	for _, vong in BanDo.hoKe or {} do
		local n = #vong
		for k = 1, n do
			local q1, q2 = vong[k], vong[(k % n) + 1]
			-- Dải đá bó (cắt chừa lòng lối xuống)
			nemDaBo({ v3(q1[1], q1[2]), v3(q1[3], q1[4]), v3(q2[3], q2[4]), v3(q2[1], q2[2]) })
			-- Dải đá lát sát kè (liền cả chỗ bậc thang)
			nemKe(v3(q1[3], q1[4]), v3(q1[5], q1[6]), v3(q2[5], q2[6]), true)
			nemKe(v3(q1[3], q1[4]), v3(q2[5], q2[6]), v3(q2[3], q2[4]), true)
		end
	end

	-- Tường vô hình quanh hồ, chừa đúng lòng 3 lối xuống (lối xuống có tường riêng 2 bên)
	for k = 1, #vien - 1 do
		local ax, az, bx, bz = vien[k][1], vien[k][2], vien[k + 1][1], vien[k + 1][2]
		local dai = math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2)
		local mx, mz = (ax + bx) / 2, (az + bz) / 2
		if trongLoiXuong(mx, mz, dai / 2 + 25) then
			-- gần lối xuống: chia nhỏ 2 studs, bỏ khúc nằm trong lòng lối xuống
			local so = math.max(1, math.ceil(dai / 2))
			for i = 0, so - 1 do
				local t1, t2 = i / so, (i + 1) / so
				local x1, z1 = ax + (bx - ax) * t1, az + (bz - az) * t1
				local x2, z2 = ax + (bx - ax) * t2, az + (bz - az) * t2
				if not trongLoiXuong((x1 + x2) / 2, (z1 + z2) / 2, DAY_THANH) then
					lanCan(x1, z1, x2, z2, CAO_NEN - 0.5)
				end
			end
		else
			lanCan(ax, az, bx, bz, CAO_NEN - 0.5)
		end
	end

	goc.Parent = workspace

	-- Điểm xuất hiện nay ở sân nhà trọ mới (DungNhaTro, #114): không dời SpawnLocation ra bờ Hồ Gươm nữa.
	-- (BanDo.diemHoiSinh giữ lại trong BanDoKhu1 cho bản đồ cũ, không dùng.)

	return string.format("Đã dựng Khu1: %d tấm, %d đoạn đường, khung %.0f × %.0f studs", soTam, #doan, khungX2 - khungX1, khungZ2 - khungZ1)
end

-- ================== NHÀ THÔ & BIỂN TÊN PHỐ (bước 1.5) ==================
-- Bảng màu tường nhà ống Hà Nội (vàng, kem, hồng nhạt, xanh nhạt, xám)
local MAU_NHA_ONG: { Color3 } = {
	Color3.fromRGB(236, 205, 120),
	Color3.fromRGB(240, 226, 190),
	Color3.fromRGB(228, 190, 170),
	Color3.fromRGB(196, 214, 190),
	Color3.fromRGB(205, 205, 200),
	Color3.fromRGB(222, 180, 110),
	Color3.fromRGB(214, 222, 228),
}
local MAU_THEO_LOAI: { [number]: Color3 } = {
	[2] = Color3.fromRGB(170, 172, 168), -- nhà tập thể
	[3] = Color3.fromRGB(176, 190, 204), -- công trình lớn
	[4] = Color3.fromRGB(150, 70, 55), -- di tích (chỉ làm cảnh)
}
local TEN_LOAI_NHA = { "NhaOng", "TapThe", "CongTrinhLon", "DiTich" }
local MAU_BIEN = Color3.fromRGB(30, 80, 160)

-- Biển tên phố không được cắm lẫn vào tường nhà (28/11: 66/387 biển bị lẫn vì vị trí góc ngã tư lấy từ bản đồ,
-- không biết có nhà sát đó). Dò chạm nhà; chạm thì dịch cả cột + biển ra chỗ trống gần nhất (tối đa ~1,7 m).
local CAO_COT_BIEN = 10
local thamSoBien = OverlapParams.new()
thamSoBien.FilterType = Enum.RaycastFilterType.Include
local function bienChamNha(x: number, z: number, hx: number, hz: number): boolean
	local tam = Vector3.new(x, CAO_VIA_HE + CAO_COT_BIEN - 0.9, z)
	local cf = CFrame.lookAt(tam, tam - Vector3.new(hx, 0, hz))
	if #workspace:GetPartBoundsInBox(cf, Vector3.new(4.8, 1.4, 0.4), thamSoBien) > 0 then
		return true
	end
	return #workspace:GetPartBoundsInBox(CFrame.new(x, CAO_VIA_HE + 5, z), Vector3.new(0.6, 8, 0.6), thamSoBien) > 0
end
-- đứng trên cái gì (tên thư mục con của Khu1: ViaHe / Duong / BoVia / NenLot…)
local thamSoNen = RaycastParams.new()
thamSoNen.FilterType = Enum.RaycastFilterType.Exclude
local function nenDuoi(x: number, z: number): string
	local kq = workspace:Raycast(Vector3.new(x, 30, z), Vector3.new(0, -60, 0), thamSoNen)
	if not kq then
		return ""
	end
	local i: Instance = kq.Instance
	while i.Parent and i.Parent.Parent ~= workspace do
		i = i.Parent
	end
	return i.Name
end
-- Ưu tiên giữ nguyên chỗ; chạm nhà hoặc đứng giữa lòng đường thì tìm chỗ trống TRÊN VỈA HÈ gần nhất (24 hướng,
-- tối đa 40 studs ≈ 11 m — ngã tư rộng / góc bo tròn thì vỉa hè có thể xa tâm góc tới ~9 m); không có vỉa hè trống thì
-- chấp nhận chỗ không chạm nhà, không nằm trên lòng đường gần nhất (≤ 15 studs).
-- (Chạy lại cho bản đồ hiện tại 07/12, #135: 17 cột trước đứng giữa lòng đường / ngõ đã dời lên vỉa hè → 386/387 cột trên vỉa hè,
--  1 cột trên nền khu đất; 0 cặp cột sát nhau.)
function DungKhu1.TimChoBien(x: number, z: number, hx: number, hz: number): (number, number)
	local nen = nenDuoi(x, z)
	local cham = bienChamNha(x, z, hx, hz)
	if not cham and nen ~= "Duong" and nen ~= "BoVia" then
		return x, z
	end
	local duPhong: Vector2? = nil
	for buoc = 1, 80 do
		for i = 0, 23 do
			local g = i * math.pi / 12
			local p = Vector2.new(x + math.cos(g) * buoc * 0.5, z + math.sin(g) * buoc * 0.5)
			if not bienChamNha(p.X, p.Y, hx, hz) then
				local nn = nenDuoi(p.X, p.Y)
				if nn == "ViaHe" then
					return p.X, p.Y
				end
				if not duPhong and buoc <= 30 and nn ~= "Duong" and nn ~= "BoVia" and nn ~= "" and nn ~= "Ho" then
					duPhong = p
				end
			end
		end
	end
	if duPhong then
		return duPhong.X, duPhong.Y
	end
	return x, z
end
-- gọi trước khi dựng biển: chỉ dò va chạm với nhà của Khu 1
function DungKhu1.DatNhaChoBien(thuMucNha: Instance)
	-- #135: tránh cả cột đèn đường, đèn tín hiệu, điểm chức năng, nhà trọ nếu đã dựng (thư mục cùng cấp với Nha)
	local chan: { Instance } = { thuMucNha }
	local boQua: { Instance } = { thuMucNha }
	local khu = thuMucNha.Parent
	if khu then
		for _, ten in { "DenDuong", "DenTinHieu", "DiemChucNang", "NhaTro" } do
			local f = khu:FindFirstChild(ten)
			if f then
				table.insert(chan, f)
				table.insert(boQua, f)
			end
		end
		for _, ten in { "BienPho", "VachKeDuong" } do
			local f = khu:FindFirstChild(ten)
			if f then
				table.insert(boQua, f)
			end
		end
	end
	thamSoBien.FilterDescendantsInstances = chan
	thamSoNen.FilterDescendantsInstances = boQua
end

local function taoBienPho(x: number, z: number, hx: number, hz: number, ten: string, cha: Instance)
	x, z = DungKhu1.TimChoBien(x, z, hx, hz)
	local CAO_COT = CAO_COT_BIEN -- ≈ 2,8 m
	-- Mặt biển quay về phía ngã tư (hướng ngược với hướng đi ra), đọc được cả 2 mặt
	local tam = Vector3.new(x, CAO_VIA_HE + CAO_COT - 0.9, z)
	-- cột cắm sâu xuống 1,5 stud để đứng trên lòng đường hay vỉa hè đều không bị hở chân;
	-- đỉnh cột dừng NGAY MÉP DƯỚI BIỂN (biển gắn trên đỉnh cột như ngoài đời) — cột không xuyên qua che chữ (28/11)
	local dayCot, dinhCot = CAO_VIA_HE - 1.5, tam.Y - 0.65
	local cot = taoTam("CotBien", CFrame.new(x, (dayCot + dinhCot) / 2, z), Vector3.new(0.35, dinhCot - dayCot, 0.35), Color3.fromRGB(80, 80, 80), Enum.Material.Metal, cha)
	cot.CanCollide = false
	local bang = taoTam("BienTenPho", CFrame.lookAt(tam, tam - Vector3.new(hx, 0, hz)), Vector3.new(4.6, 1.3, 0.15), MAU_BIEN, Enum.Material.SmoothPlastic, cha)
	bang.CanCollide = false
	bang:SetAttribute("TenPho", ten)
	for _, mat in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local sg = Instance.new("SurfaceGui")
		sg.Face = mat
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 40
		sg.MaxDistance = 220 -- xa hơn ≈ 60 m thì không vẽ chữ cho nhẹ máy
		sg.LightInfluence = 0
		local chu = Instance.new("TextLabel")
		chu.BackgroundTransparency = 1
		chu.Size = UDim2.fromScale(1, 1)
		chu.Font = Enum.Font.GothamBold
		chu.TextScaled = true
		chu.TextColor3 = Color3.new(1, 1, 1)
		chu.Text = ten
		chu.Parent = sg
		sg.Parent = bang
	end
end

-- Mặt tiền của khối nhà: pháp tuyến ra phố, hướng dọc mặt, nửa bề sâu, bề rộng mặt
local function matTien(cf: CFrame, rong: number, sau: number, mat: number): (Vector3, Vector3, number, number)
	local R, Z = cf.RightVector, -cf.LookVector
	if mat == 1 then
		return R, Z, rong / 2, sau
	elseif mat == 2 then
		return -R, -Z, rong / 2, sau
	elseif mat == 3 then
		return Z, -R, sau / 2, rong
	end
	return -Z, R, sau / 2, rong
end

-- Biển số nhà kiểu Hà Nội: nền xanh, chữ trắng, số to + tên phố nhỏ, gắn cạnh cửa
local MAU_BIEN_SO = Color3.fromRGB(20, 72, 150)
local function taoBienSoNha(tam: Vector3, phapTuyen: Vector3, so: string, pho: string, cha: Instance)
	local bang = taoTam("BienSoNha", CFrame.lookAt(tam, tam + phapTuyen), Vector3.new(2.2, 1.5, 0.12), MAU_BIEN_SO, Enum.Material.SmoothPlastic, cha)
	bang.CanCollide = false
	bang.CanQuery = false
	bang:SetAttribute("SoNha", so)
	bang:SetAttribute("Pho", pho)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 50
	sg.MaxDistance = 60 -- ≈ 17 m, xa hơn không vẽ chữ cho nhẹ máy
	sg.LightInfluence = 0
	local soChu = Instance.new("TextLabel")
	soChu.BackgroundTransparency = 1
	soChu.Size = UDim2.fromScale(1, 0.66)
	soChu.Font = Enum.Font.GothamBold
	soChu.TextScaled = true
	soChu.TextColor3 = Color3.new(1, 1, 1)
	soChu.Text = so
	soChu.Parent = sg
	local phoChu = Instance.new("TextLabel")
	phoChu.BackgroundTransparency = 1
	phoChu.Position = UDim2.fromScale(0.05, 0.64)
	phoChu.Size = UDim2.fromScale(0.9, 0.3)
	phoChu.Font = Enum.Font.GothamMedium
	phoChu.TextScaled = true
	phoChu.TextColor3 = Color3.new(1, 1, 1)
	phoChu.Text = string.upper(pho)
	phoChu.Parent = sg
	sg.Parent = bang
end

-- Nhà tập thể: hành lang chung chạy dọc mặt tiền mỗi tầng + lồng cầu thang ở 1 đầu (2 vế/tầng).
-- Hệ tọa độ mặt tiền: u dọc mặt tiền, v đi vào trong nhà (0 = mặt tiền), y = độ cao.
-- Cầu thang (#101, #110): mỗi vế rộng 8 studs (≈ 2,2 m), chiếu nghỉ 4 studs, 11 BẬC THẬT (≈ 16 cm × 26 cm) chỉ để nhìn (không va chạm);
-- bên dưới là 1 DỐC VÔ HÌNH để đi lên mượt (đi trên bậc thật hay giật / khựng trên điện thoại); có tay vịn giữa 2 vế.
local MAU_HANH_LANG = Color3.fromRGB(196, 192, 184)
local MAU_BAC = Color3.fromRGB(214, 210, 200)
local MAU_LAN_CAN_TT = Color3.fromRGB(92, 98, 96)
local SO_BAC = 11 -- bậc mỗi vế (nửa tầng)
local function dungTapThe(cf: CFrame, rong: number, cao: number, sau: number, mat: number, mau: Color3, cha: Instance): boolean
	local n, t, nuaSau, FL = matTien(cf, rong, sau, mat)
	local D = nuaSau * 2
	-- #110: rộng hơn — chiếu nghỉ 2,5 → 4 studs (≈ 1,1 m), mỗi vế 6 → 8 studs (≈ 2,2 m)
	local LANH, VE = 4, 10
	local TW = LANH + VE + LANH -- lồng cầu thang dài 18: chiếu nghỉ tầng 4 + vế 10 + chiếu nghỉ giữa 4
	local HL, LT = 5, 16 -- hành lang sâu 5, lồng cầu thang sâu 16 (2 vế × 8)
	if FL < 32 or D < LT + 4 then
		return false
	end
	cha:SetAttribute("RongLongThang", LT) -- DatCuaPhong đọc để dò làn vế thang / đặt mốc chân cầu thang
	cha:SetAttribute("ChieuNghiThang", LANH)
	local tamMat = Vector3.new(cf.Position.X, 0, cf.Position.Z) + n * nuaSau
	local up = Vector3.yAxis
	local function diem(u: number, v: number, y: number): Vector3
		return tamMat + t * u - n * v + up * y
	end
	-- hộp theo khoảng (u1..u2, v1..v2, y1..y2)
	local function hop(ten: string, u1: number, u2: number, v1: number, v2: number, y1: number, y2: number, m: Color3, vl: Enum.Material): Part
		local c = diem((u1 + u2) / 2, (v1 + v2) / 2, (y1 + y2) / 2)
		-- trục Z = −n (hướng vào trong nhà): t × up = −n → ma trận "tay phải". (Trước #100 dùng n → ma trận tay trái,
		-- server vẫn giữ nhưng gửi xuống client bị đặt lại về không xoay → nhà tập thể xéo bị lệch hết ở máy người chơi.)
		return taoTam(ten, CFrame.fromMatrix(c, t, up, -n), Vector3.new(math.abs(u2 - u1), math.abs(y2 - y1), math.abs(v2 - v1)), m, vl, cha)
	end
	-- 1 vế cầu thang từ (u1, y1) lên (u2, y2) trong làn v1..v2
	local function ve(u1: number, u2: number, v1: number, v2: number, y1: number, y2: number)
		local huongU = if u2 > u1 then 1 else -1
		local dai = math.abs(u2 - u1)
		local chay, cao1 = dai / SO_BAC, (y2 - y1) / SO_BAC -- mặt bậc, chiều cao 1 bậc
		local vg = (v1 + v2) / 2
		local rongLan = math.abs(v2 - v1)
		-- (1) dốc vô hình để đi: bắt đầu lùi nửa bậc ra chiếu nghỉ dưới, lên tới mép chiếu nghỉ trên → đi qua giữa mũi bậc
		local uDau = u1 - huongU * chay / 2
		local thap = diem(uDau, vg, 0)
		local caoD = diem(u2, vg, 0)
		local huong = (caoD - thap).Unit
		local tam = (thap + caoD) / 2 + up * ((y1 + y2) / 2)
		local w = Instance.new("WedgePart")
		w.Name = "CauThang"
		w.Anchored = true
		w.Transparency = 1
		w.CastShadow = false
		w.Material = Enum.Material.Concrete
		w.Size = Vector3.new(rongLan, math.abs(y2 - y1), (caoD - thap).Magnitude)
		w.CFrame = CFrame.lookAt(tam, tam - huong)
		w.Parent = cha
		-- (2) bản thang nghiêng bên dưới các bậc (nhìn từ dưới lên không thấy răng cưa)
		local a0, a1 = diem(u1, vg, y1), diem(u2, vg, y2)
		local doc = (a1 - a0).Unit
		local phapDoc = doc:Cross(t * huongU):Cross(doc).Unit -- vuông góc mặt dốc, hướng lên
		if phapDoc.Y < 0 then
			phapDoc = -phapDoc
		end
		local ban = taoTam("BanThang", CFrame.fromMatrix((a0 + a1) / 2 - phapDoc * 0.4, doc:Cross(phapDoc), phapDoc),
			Vector3.new(rongLan, 0.8, (a1 - a0).Magnitude), MAU_HANH_LANG, Enum.Material.Concrete, cha)
		ban.CanCollide, ban.CanQuery, ban.CanTouch = false, false, false
		-- (3) bậc thang (chỉ để nhìn)
		for k = 1, SO_BAC do
			local ua, ub = u1 + huongU * (k - 1) * chay, u1 + huongU * k * chay
			local bac = hop("BacThang", ua, ub, v1, v2, y1 + (k - 1) * cao1 - 0.2, y1 + k * cao1, MAU_BAC, Enum.Material.Concrete)
			bac.CanCollide, bac.CanQuery, bac.CanTouch = false, false, false
		end
	end
	-- tay vịn nghiêng theo vế thang ở mép làn (cao ~0,9 m trên mũi bậc) + 2 trụ ở 2 đầu
	local function tayVin(u1: number, u2: number, v: number, y1: number, y2: number)
		local a0, a1 = diem(u1, v, y1 + 3.2), diem(u2, v, y2 + 3.2)
		local doc = (a1 - a0)
		local tv = taoTam("TayVin", CFrame.lookAt((a0 + a1) / 2, a1), Vector3.new(0.25, 0.25, doc.Magnitude), MAU_LAN_CAN_TT, Enum.Material.Metal, cha)
		tv.CanCollide, tv.CanQuery, tv.CanTouch = false, false, false
		for _, d in { { u1, y1 }, { u2, y2 } } do
			local tru = hop("TayVin", d[1] - 0.12, d[1] + 0.12, v - 0.12, v + 0.12, d[2], d[2] + 3.2, MAU_LAN_CAN_TT, Enum.Material.Metal)
			tru.CanCollide, tru.CanQuery, tru.CanTouch = false, false, false
		end
		-- #112: con tiện (thanh sắt đứng) từ mặt bậc lên tay vịn, cách 1 bậc 1 thanh
		for k = 1, SO_BAC, 2 do
			local f = (k - 0.5) / SO_BAC
			local u = u1 + (u2 - u1) * f
			local yBac = y1 + (y2 - y1) * k / SO_BAC
			local yTay = y1 + (y2 - y1) * f + 3.2
			local con = hop("ConTien", u - 0.07, u + 0.07, v - 0.07, v + 0.07, yBac, yTay, MAU_LAN_CAN_TT, Enum.Material.Metal)
			con.CanCollide, con.CanQuery, con.CanTouch, con.CastShadow = false, false, false, false
		end
	end
	-- #112: biển số tầng gắn tường (chữ tối trên nền kem, như biển số phòng)
	local function bienTang(viTri: Vector3, huongNhin: Vector3, dong1: string, dong2: string?, rong: number)
		local bang = taoTam("BienTang", CFrame.lookAt(viTri, viTri + huongNhin), Vector3.new(rong, if dong2 then 2.2 else 1.6, 0.1),
			Color3.fromRGB(240, 236, 222), Enum.Material.SmoothPlastic, cha)
		bang.CanCollide, bang.CanQuery, bang.CanTouch, bang.CastShadow = false, false, false, false
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 40
		sg.LightInfluence = 0.6
		sg.MaxDistance = 70
		local chu = Instance.new("TextLabel")
		chu.BackgroundTransparency = 1
		chu.Size = UDim2.fromScale(1, if dong2 then 0.6 else 1)
		chu.Font = Enum.Font.GothamBold
		chu.TextScaled = true
		chu.TextColor3 = Color3.fromRGB(30, 34, 40)
		chu.Text = dong1
		chu.Parent = sg
		if dong2 then
			local phu = Instance.new("TextLabel")
			phu.BackgroundTransparency = 1
			phu.Position = UDim2.fromScale(0.05, 0.6)
			phu.Size = UDim2.fromScale(0.9, 0.34)
			phu.Font = Enum.Font.GothamMedium
			phu.TextScaled = true
			phu.TextColor3 = Color3.fromRGB(70, 76, 84)
			phu.Text = dong2
			phu.Parent = sg
		end
		sg.Parent = bang
	end
	local soTang = math.max(2, math.floor(cao / 12.14 + 0.5))
	local TANG = cao / soTang
	local y0 = CAO_NEN
	local uT = FL / 2 - TW -- đầu lồng cầu thang
	local U0, U1 = uT + LANH, uT + LANH + VE
	-- khối nhà chính (lùi vào sau hành lang) và phần nhà sau lồng cầu thang
	local chinh = hop("TapThe", -FL / 2, uT, HL, D, CAO_DAT_THAP, y0 + cao, mau, Enum.Material.SmoothPlastic)
	chinh.CastShadow = true
	hop("TapThe", uT, FL / 2, LT, D, CAO_DAT_THAP, y0 + cao, mau, Enum.Material.SmoothPlastic)
	-- mái che hành lang + lồng cầu thang
	hop("Mai", -FL / 2, FL / 2, 0, LT, y0 + cao - 0.8, y0 + cao, mau, Enum.Material.SmoothPlastic)
	-- tường ngoài lồng cầu thang (mặt trước + đầu hồi), chừa lối vào từ phía hành lang
	hop("TuongCauThang", U0, FL / 2, -0.4, 0, y0 + 3, y0 + cao - 0.8, mau, Enum.Material.SmoothPlastic)
	hop("TuongCauThang", FL / 2, FL / 2 + 0.4, 0, LT, y0, y0 + cao - 0.8, mau, Enum.Material.SmoothPlastic)
	for k = 1, soTang - 1 do
		local h = y0 + k * TANG
		-- sàn hành lang + chiếu nghỉ tầng, lan can phía ngoài
		hop("HanhLang", -FL / 2, U0, 0, HL, h - 0.8, h, MAU_HANH_LANG, Enum.Material.Concrete)
		hop("ChieuNghi", uT, U0, HL, LT, h - 0.8, h, MAU_HANH_LANG, Enum.Material.Concrete) -- chiếu nghỉ tầng (đầu cầu thang)
		hop("LanCan", -FL / 2, U0, 0, 0.3, h, h + 3.2, MAU_LAN_CAN_TT, Enum.Material.Metal)
		hop("LanCan", -FL / 2, -FL / 2 + 0.3, 0.3, HL, h, h + 3.2, MAU_LAN_CAN_TT, Enum.Material.Metal)
	end
	-- #112: biển "TẦNG n" ở chiếu nghỉ đầu cầu thang mỗi tầng (tường đối diện chỗ vế thang đi lên tới), tầng trệt = tầng 1
	for k = 0, soTang - 1 do
		local h = y0 + k * TANG
		bienTang(diem(uT + 0.06, (HL + LT) / 2, h + 5.4), t, "TẦNG " .. (k + 1), nil, 3.6)
	end
	-- #112: vách chắn vô hình giữa 2 làn vế thang, suốt chiều cao lồng cầu thang (chỉ trong đoạn có vế, chừa 2 chiếu nghỉ
	-- để quay đầu) → không bước hụt sang vế bên cạnh / rơi xuống khe giữa 2 vế. Nhìn thấy là con tiện + tay vịn.
	do
		local vach = hop("LanCanAn", U0, U1, LT / 2 - 0.15, LT / 2 + 0.15, y0, y0 + cao - 0.8, MAU_LAN_CAN_TT, Enum.Material.SmoothPlastic)
		vach.Transparency = 1
		vach.CastShadow, vach.CanTouch = false, false
	end
	-- #112: tầng trên cùng không còn vế đi lên → chắn lan can chỗ khe cầu thang (làn vế 1)
	do
		local hTop = y0 + (soTang - 1) * TANG
		local lc = hop("LanCan", U0, U0 + 0.3, 0, LT / 2, hTop, hTop + 3.2, MAU_LAN_CAN_TT, Enum.Material.Metal)
		lc.CastShadow = false
	end
	for k = 0, soTang - 2 do
		local h = y0 + k * TANG
		-- #112: biển ở chiếu nghỉ giữa (tường đầu hồi, nhìn về phía người đang leo lên)
		bienTang(diem(FL / 2 - 0.06, LT / 2, h + TANG / 2 + 5), -t, "LÊN TẦNG " .. (k + 2), "XUỐNG TẦNG " .. (k + 1), 4.4)
		ve(U0, U1, 0, LT / 2, h, h + TANG / 2) -- vế 1: đi ra phía đầu hồi
		hop("ChieuNghi", U1, FL / 2, 0, LT, h + TANG / 2 - 0.8, h + TANG / 2, MAU_HANH_LANG, Enum.Material.Concrete)
		ve(U1, U0, LT / 2, LT, h + TANG / 2, h + TANG) -- vế 2: quay về hành lang tầng trên
		-- tay vịn giữa 2 vế (mỗi vế 1 thanh, sát đường chia làn)
		tayVin(U0, U1, LT / 2 - 0.2, h, h + TANG / 2)
		tayVin(U1, U0, LT / 2 + 0.2, h + TANG / 2, h + TANG)
	end
	return true
end

-- 3.8 phần 2 (#100): cửa phòng + biển số phòng dọc hành lang các tầng nhà tập thể, mốc chân cầu thang.
-- Dò theo các tấm "HanhLang" đã dựng (dùng được cho cả map cũ, không cần dựng lại nhà).
-- Hệ tọa độ tấm hành lang: RightVector dọc hành lang (+X/2 = đầu cầu thang), ZVector hướng vào trong nhà (tường phòng ở +2,5).
-- Phòng đánh số từ đầu cầu thang ra: P.301, P.302… (tầng 3); chỗ hành lang bị nhà bên cạnh lấn thì bỏ phòng đó.
local PHONG_RONG = 11 -- studs ≈ 3,1 m mỗi phòng
local MAU_CUA_PHONG = Color3.fromRGB(70, 118, 104) -- cửa gỗ sơn xanh kiểu tập thể cũ
local thamSoPhong = OverlapParams.new()
thamSoPhong.FilterType = Enum.RaycastFilterType.Exclude
thamSoPhong.RespectCanCollide = true
function DungKhu1.DatCuaPhong(nhom: Model): number
	for _, c in nhom:GetChildren() do
		if c.Name == "CuaPhong" or c.Name == "ChanCauThang" then
			c:Destroy()
		end
	end
	local hanhLang: { BasePart } = {}
	for _, p in nhom:GetChildren() do
		if p.Name == "HanhLang" and p:IsA("BasePart") and p.Size.X > 8 then
			table.insert(hanhLang, p)
		end
	end
	if #hanhLang == 0 then
		return 0
	end
	table.sort(hanhLang, function(a, b)
		return a.Position.Y < b.Position.Y
	end)
	thamSoPhong.FilterDescendantsInstances = { nhom }
	local cf0, X = hanhLang[1].CFrame, hanhLang[1].Size.X
	local t, up, vao = cf0.RightVector, Vector3.yAxis, cf0.ZVector -- dọc hành lang, lên, vào trong nhà
	-- lồng cầu thang bị nhà bên cạnh lấn (dữ liệu bản đồ chồng nhau) → không leo được: không đặt phòng ở tòa này.
	-- Dò 2 "đường đi" mảnh dọc 2 làn vế thang, cao suốt các tầng (bỏ qua phần của chính tòa nhà).
	local dinh = hanhLang[#hanhLang].Position.Y + 3
	local biChan = false
	-- kích thước lồng cầu thang ghi trên nhà (#110); nhà dựng trước #110 thì là 12 / 2,5
	local LT = tonumber(nhom:GetAttribute("RongLongThang")) or 12
	local LANH = tonumber(nhom:GetAttribute("ChieuNghiThang")) or 2.5
	local daiDo = 10 + LANH - 0.7 -- u từ đầu vế thang tới chiếu nghỉ giữa (bỏ mép ngoài 0,7)
	for _, z in { LT / 4 - 2.5, LT * 3 / 4 - 2.5 } do -- giữa làn vế 1 và giữa làn vế 2 (tâm hành lang ở v = 2,5)
		local tam = cf0.Position + t * (X / 2 + daiDo / 2) + vao * z
		local hop = CFrame.fromMatrix(Vector3.new(tam.X, (CAO_NEN + 0.6 + dinh) / 2, tam.Z), t, up, vao)
		if #workspace:GetPartBoundsInBox(hop, Vector3.new(daiDo, dinh - CAO_NEN - 0.6, 0.6), thamSoPhong) > 0 then
			biChan = true
		end
	end
	nhom:SetAttribute("CauThangBiChan", if biChan then true else nil)
	if biChan then
		return 0
	end
	-- mốc chân cầu thang (vô hình): ngay trước bậc đầu tiên, ở tầng trệt (giữa làn vế thang thứ nhất)
	local chan = Instance.new("Part")
	chan.Name = "ChanCauThang"
	chan.Anchored, chan.CanCollide, chan.CanQuery, chan.CanTouch = true, false, false, false
	chan.Transparency = 1
	chan.Size = Vector3.new(1, 1, 1)
	local pChan = cf0.Position + t * (X / 2 - math.min(2, LANH / 2)) + vao * (LT / 4 - 2.5) -- giữa làn vế thang thứ nhất
	chan.CFrame = CFrame.fromMatrix(Vector3.new(pChan.X, CAO_NEN + 0.5, pChan.Z), t, up, vao)
	chan.Parent = nhom
	local soCua = 0
	local uDau = X / 2 - 2.5 -- đầu khối phòng phía cầu thang
	for i, hl in hanhLang do
		local tang = i + 1
		local c = hl.Position
		local j = 0
		local u = uDau - PHONG_RONG / 2
		while u - 1.6 > -X / 2 + 0.5 do
			-- hành lang trước cửa phải trống (nhà bên cạnh không lấn vào)
			local vuong = workspace:GetPartBoundsInBox(CFrame.fromMatrix(c + t * u + up * 3.6, t, up, vao), Vector3.new(3.6, 5.4, 4.4), thamSoPhong)
			if #vuong == 0 then
				j += 1
				local so = string.format("%d%02d", tang, j)
				local cua = Instance.new("Part")
				cua.Name = "CuaPhong"
				cua.Anchored, cua.CanCollide, cua.CanQuery, cua.CanTouch = true, false, false, false
				cua.CastShadow = false
				cua.Material = Enum.Material.Wood
				cua.Color = MAU_CUA_PHONG
				cua.Size = Vector3.new(3.2, 6.5, 0.2)
				-- mặt Front (LookVector) nhìn ra hành lang
				cua.CFrame = CFrame.fromMatrix(c + t * u + up * (0.4 + 3.25) + vao * (2.5 - 0.1), t, up, vao)
				cua:SetAttribute("Tang", tang)
				cua:SetAttribute("Phong", so)
				local sg = Instance.new("SurfaceGui")
				sg.Face = Enum.NormalId.Front
				sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				sg.PixelsPerStud = 30
				sg.LightInfluence = 0.6
				sg.MaxDistance = 90
				local bien = Instance.new("TextLabel")
				bien.AnchorPoint = Vector2.new(0.5, 0)
				bien.Position = UDim2.fromScale(0.5, 0.06)
				bien.Size = UDim2.fromScale(0.62, 0.11)
				bien.BackgroundColor3 = Color3.fromRGB(240, 236, 222)
				bien.BorderSizePixel = 0
				bien.TextColor3 = Color3.fromRGB(30, 34, 40)
				bien.Font = Enum.Font.GothamBold
				bien.TextScaled = true
				bien.Text = so
				bien.Parent = sg
				sg.Parent = cua
				cua.Parent = nhom
				soCua += 1
			end
			u -= PHONG_RONG
		end
	end
	return soCua
end
function DungKhu1.DatCuaPhongTatCa(thuMucNha: Instance): number
	local tong = 0
	for _, m in thuMucNha:GetDescendants() do
		if m:IsA("Model") and m:FindFirstChild("HanhLang") then
			tong += DungKhu1.DatCuaPhong(m)
		end
	end
	return tong
end

-- Dựng lại RIÊNG các nhà tập thể có hành lang (sau khi đổi cách dựng cầu thang, #101) — không đụng nhà khác.
-- Chạy ở Edit: require(ServerStorage.ServerModules.DungKhu1:Clone()).DungLaiTapThe()
function DungKhu1.DungLaiTapThe(): string
	assert(not RunService:IsRunning(), "Chỉ dựng map ở chế độ Edit")
	local thuMucNha = workspace:FindFirstChild("Khu1") and workspace.Khu1:FindFirstChild("Nha")
	assert(thuMucNha, "Chưa có Workspace.Khu1.Nha")
	-- Sửa 11/12 (soát lại): NhaKhu1 đã chuyển sang ServerStorage/ServerModules (không còn trong Shared)
	local Nha = require((game:GetService("ServerStorage"):WaitForChild("ServerModules"):WaitForChild("NhaKhu1") :: ModuleScript):Clone()) :: any
	local Sua: any = { doi = {} }
	local nguonSua = script.Parent and script.Parent:FindFirstChild("SuaNhaKhu1")
		or game:GetService("ServerStorage"):FindFirstChild("SuaNhaKhu1", true)
	if nguonSua and nguonSua:IsA("ModuleScript") then
		Sua = require(nguonSua:Clone())
	end
	local theoMa: { [number]: { any } } = {}
	for _, n in Nha.nha do
		theoMa[n[11] or 0] = n
	end
	local soDung, loi = 0, {}
	for _, nhom in thuMucNha:GetDescendants() do
		if nhom:IsA("Model") and (nhom:FindFirstChild("HanhLang") or nhom:GetAttribute("CauThangBiChan")) then
			local ma = nhom:GetAttribute("MaNha")
			local n = typeof(ma) == "number" and theoMa[ma] or nil
			local khoi = nhom:FindFirstChild("TapThe") :: BasePart?
			if not n or not khoi then
				table.insert(loi, tostring(nhom.Name))
				continue
			end
			local x, z, rong, sau, goc, cao, mat = n[1], n[2], n[3], n[4], n[5], n[6], n[10] or 0
			local doi = Sua.doi and Sua.doi[ma]
			if doi then
				x += doi[1] or 0
				z += doi[2] or 0
				goc += math.rad(doi[3] or 0)
			end
			local mau = khoi.Color
			for _, c in nhom:GetChildren() do
				if c.Name ~= "BienSoNha" then
					c:Destroy()
				end
			end
			if dungTapThe(CFrame.new(x, 0, z) * CFrame.Angles(0, goc, 0), rong, cao, sau, mat, mau, nhom) then
				nhom.PrimaryPart = nhom:FindFirstChild("TapThe") :: BasePart?
				soDung += 1
			else
				table.insert(loi, tostring(nhom.Name) .. " (không dựng được)")
			end
		end
	end
	local soCua = DungKhu1.DatCuaPhongTatCa(thuMucNha)
	return string.format("Dựng lại %d nhà tập thể, %d cửa phòng%s", soDung, soCua, if #loi > 0 then " · lỗi: " .. table.concat(loi, ", ") else "")
end

function DungKhu1.DungNha()
	assert(not RunService:IsRunning(), "Chỉ dựng map ở chế độ Edit, không dựng khi đang Play")
	local khu = workspace:FindFirstChild("Khu1")
	assert(khu, "Chưa có Workspace.Khu1 — chạy DungKhu1.Dung() trước")
	local Shared = ReplicatedStorage:WaitForChild("Shared")
	local BanDo = require((Shared:WaitForChild("BanDoKhu1") :: ModuleScript):Clone()) :: any
	-- Sửa 11/12 (soát lại): NhaKhu1 đã chuyển sang ServerStorage/ServerModules (không còn trong Shared)
	local Nha = require((game:GetService("ServerStorage"):WaitForChild("ServerModules"):WaitForChild("NhaKhu1") :: ModuleScript):Clone()) :: any

	for _, ten in { "Nha", "BienPho" } do
		local cu = khu:FindFirstChild(ten)
		if cu then
			cu:Destroy()
		end
	end
	local thuMucNha = Instance.new("Folder")
	thuMucNha.Name = "Nha"
	thuMucNha.Parent = khu
	local thuMucBien = Instance.new("Folder")
	thuMucBien.Name = "BienPho"

	-- Nhà: chia thành từng cụm 400 khối, đưa vào game từng cụm cho Studio khỏi treo
	local soNha = 0
	local cum = Instance.new("Folder")
	cum.Name = "Cum1"
	-- File sửa tay (#55): bỏ / dời / đổi số / thêm nhà
	local Sua: any = { bo = {}, doi = {}, soNha = {}, them = {} }
	local nguonSua = script.Parent and script.Parent:FindFirstChild("SuaNhaKhu1")
		or game:GetService("ServerStorage"):FindFirstChild("SuaNhaKhu1", true)
	if nguonSua and nguonSua:IsA("ModuleScript") then
		Sua = require(nguonSua:Clone())
	end
	local biBo: { [number]: boolean } = {}
	for _, ma in Sua.bo or {} do
		biBo[ma] = true
	end
	-- Ghép danh sách nhà: nhà từ bản đồ + nhà thêm tay
	local tenSangSo: { [string]: number } = {}
	for k, ten in BanDo.ten do
		tenSangSo[ten] = k
	end
	local dsNha: { { any } } = {}
	for _, n in Nha.nha do
		table.insert(dsNha, n)
	end
	for k, t in Sua.them or {} do
		-- { x, z, rong, sau, gocDo, soTang, loai, soNha, tenPho, mat } → cùng dạng dữ liệu bản đồ, mã âm để không trùng
		table.insert(dsNha, { t[1], t[2], t[3], t[4], math.rad(t[5] or 0), (t[6] or 3) * 12.14, t[7] or 1, t[8] or "", tenSangSo[t[9] or ""] or 0, t[10] or 0, -k })
	end

	local soBienSo, soTapThe, soBo = 0, 0, 0
	for i, n in dsNha do
		local x, z, rong, sau, goc, cao, loai, so, pho, mat, ma = n[1], n[2], n[3], n[4], n[5], n[6], n[7], n[8], n[9] or 0, n[10] or 0, n[11] or 0
		if biBo[ma] then
			soBo += 1
			continue
		end
		local doi = Sua.doi and Sua.doi[ma]
		if doi then
			x += doi[1] or 0
			z += doi[2] or 0
			goc += math.rad(doi[3] or 0)
		end
		if Sua.soNha and Sua.soNha[ma] then
			so = Sua.soNha[ma]
		end
		local tenPho = BanDo.ten[pho] or ""
		local mau = MAU_THEO_LOAI[loai] or MAU_NHA_ONG[(i % #MAU_NHA_ONG) + 1]
		local cfNha = CFrame.new(x, 0, z) * CFrame.Angles(0, goc, 0)
		-- Mỗi nhà là 1 nhóm (khối nhà + biển số) có mã cố định: dời nhóm thì biển số đi theo
		local nhom = Instance.new("Model")
		nhom.Name = "Nha_" .. ma
		nhom:SetAttribute("MaNha", ma)
		nhom:SetAttribute("LoaiNha", TEN_LOAI_NHA[loai] or "NhaOng")
		nhom:SetAttribute("SoTang", math.max(1, math.floor(cao / 12.14 + 0.5)))
		if mat > 0 then
			nhom:SetAttribute("MatTien", mat)
		end
		if so ~= "" then
			nhom:SetAttribute("SoNha", so)
			nhom:SetAttribute("Pho", tenPho)
		end
		local daDung = false
		if loai == 2 and mat > 0 then
			daDung = dungTapThe(cfNha, rong, cao, sau, mat, mau, nhom)
			if daDung then
				soTapThe += 1
				nhom.PrimaryPart = nhom:FindFirstChild("TapThe") :: BasePart?
			end
		end
		if not daDung then
			-- chân nhà cắm xuống tới mặt đất thấp nhất (y = 2) để nhà sát lòng đường không bị hở chân
			local p = taoTam(TEN_LOAI_NHA[loai] or "NhaOng", CFrame.new(x, CAO_DAT_THAP + (cao + CAO_NEN - CAO_DAT_THAP) / 2, z) * CFrame.Angles(0, goc, 0), Vector3.new(rong, cao + CAO_NEN - CAO_DAT_THAP, sau), mau, Enum.Material.SmoothPlastic, nhom)
			p.CastShadow = true
			nhom.PrimaryPart = p
		end
		-- biển số nhà trên mặt tiền, cạnh cửa (cao ≈ 2,2 m)
		if so ~= "" and mat > 0 then
			local nrm, tg, nuaSau, fw = matTien(cfNha, rong, sau, mat)
			local lech = math.clamp(fw / 2 - 1.6, 0, 3)
			local tam = Vector3.new(x, CAO_NEN + 8, z) + nrm * (nuaSau + 0.07) + tg * lech
			taoBienSoNha(tam, nrm, so, tenPho, nhom)
			soBienSo += 1
		end
		nhom.Parent = cum
		soNha += 1
		if soNha % 400 == 0 then
			cum.Parent = thuMucNha
			cum = Instance.new("Folder")
			cum.Name = "Cum" .. (soNha // 400 + 1)
			task.wait()
		end
	end
	cum.Parent = thuMucNha
	-- cửa phòng các tầng nhà tập thể (#100): dựng sau khi đủ nhà để biết chỗ nào bị nhà bên cạnh lấn
	local soCuaPhong = DungKhu1.DatCuaPhongTatCa(thuMucNha)

	-- Biển tên phố ở các góc ngã tư (né tường nhà)
	local soBien = 0
	DungKhu1.DatNhaChoBien(thuMucNha)
	for _, b in Nha.bien do
		taoBienPho(b[1], b[2], b[3], b[4], BanDo.ten[b[5]] or "", thuMucBien)
		soBien += 1
	end
	thuMucBien.Parent = khu

	return string.format("Đã dựng %d nhà (%d nhà tập thể có hành lang + cầu thang, %d cửa phòng; bỏ %d nhà theo file sửa tay), %d biển số nhà, %d biển tên phố", soNha, soTapThe, soCuaPhong, soBo, soBienSo, soBien)
end


-- =====================================================================
-- ĐIỂM CHỨC NĂNG (bước 1.6): dựng khối thô từ ReplicatedStorage/Shared/DiemKhu1
-- Mỗi điểm là 1 Model trong Workspace/Khu1/DiemChucNang, có Attribute: SoDiem, Ten, Nhom, Loai, MaNha, DiaChi.
-- Nhãn nổi (BillboardGui) chỉ để dễ tìm khi kiểm tra bản nháp; khi duyệt xong sẽ bỏ.
-- =====================================================================
local MAU_NHOM: { [string]: Color3 } = {
	["Quán lấy hàng – đồ ăn"] = Color3.fromRGB(232, 89, 12),
	["Quán lấy hàng – tạp hóa"] = Color3.fromRGB(47, 158, 68),
	["Quán lấy hàng – hàng giá trị"] = Color3.fromRGB(112, 72, 232),
	["Xe & dịch vụ cho xe"] = Color3.fromRGB(25, 113, 194),
	["Đời sống shipper"] = Color3.fromRGB(194, 37, 92),
	["Nơi giao – trường học"] = Color3.fromRGB(240, 170, 0), -- #59
	["Nơi giao – bệnh viện"] = Color3.fromRGB(21, 150, 170), -- #59: không dùng chữ thập đỏ (biểu tượng được pháp luật bảo hộ)
}

local function nhanNoi(cha: BasePart, chu: string, mau: Color3, caoThem: number)
	local bb = Instance.new("BillboardGui")
	bb.Name = "NhanNoi"
	bb.Size = UDim2.fromScale(7, 1.3) -- kích thước theo studs (≈ 2 m): ở xa tự nhỏ lại, đến gần mới to dần
	bb.StudsOffsetWorldSpace = Vector3.new(0, caoThem, 0)
	bb.AlwaysOnTop = true -- không bị chính cái cây / mái che che mất; ở xa đã mờ hẳn nên không lộ xuyên nhà
	bb.MaxDistance = 150 -- xa hơn ≈ 42 m thì ẩn hẳn
	game:GetService("CollectionService"):AddTag(bb, "NhanDiem") -- script NhanDiemGan (phía người chơi) làm mờ dần theo khoảng cách
	bb.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = mau
	t.BackgroundTransparency = 0.1
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Text = chu
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(0, 8)
	bo.Parent = t
	t.Parent = bb
	bb.Parent = cha
end

-- Bảng hiệu gắn lên mặt tiền (2 mặt chữ)
local function bangHieu(cha: Instance, tam: Vector3, huong: Vector3, rong: number, chu: string, mau: Color3): Part
	local b = taoTam("BangHieu", CFrame.lookAt(tam, tam + huong), Vector3.new(rong, 2.2, 0.3), mau, Enum.Material.SmoothPlastic, cha)
	b.CanCollide = false
	for _, mat in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local sg = Instance.new("SurfaceGui")
		sg.Face = mat
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 40
		sg.MaxDistance = 150
		sg.LightInfluence = 0
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(0.94, 0.86)
		t.Position = UDim2.fromScale(0.03, 0.07)
		t.Font = Enum.Font.GothamBold
		t.TextScaled = true
		t.TextColor3 = Color3.new(1, 1, 1)
		t.Text = string.upper(chu)
		t.Parent = sg
		sg.Parent = b
	end
	return b
end

-- Tìm chỗ đứng trên vỉa hè trước mặt tiền: dò từ mặt tiền đi ra phía phố
local function choTrenViaHe(goc: Vector3, huong: Vector3): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	local khu = workspace:FindFirstChild("Khu1")
	params.FilterDescendantsInstances = { khu and khu:FindFirstChild("ViaHe") or workspace.Terrain, workspace.Terrain }
	-- dò từ mặt nhà ra phố (bước 0,5 stud): lấy GIỮA dải vỉa hè đầu tiên gặp, để vỉa hè hẹp không bị đẩy xuống lòng đường
	local dau: number?, cuoi: number?, y = nil, nil, CAO_VIA_HE
	for k = 2, 60 do
		local d = k * 0.5
		local p = goc + huong * d
		local r = workspace:Raycast(Vector3.new(p.X, 30, p.Z), Vector3.new(0, -60, 0), params)
		local laVia = r ~= nil and r.Instance ~= workspace.Terrain and r.Instance.Name == "ViaHe"
		if laVia then
			dau = dau or d
			cuoi = d
			y = (r :: RaycastResult).Position.Y
		elseif dau then
			break
		end
	end
	if dau and cuoi then
		local giua = goc + huong * ((dau + cuoi) / 2)
		return Vector3.new(giua.X, y, giua.Z)
	end
	return Vector3.new(goc.X, CAO_VIA_HE, goc.Z) + huong * 4
end

-- Chỗ sát mép vỉa hè phía lòng đường (cây ven phố trồng ở đây)
local function choSatBoVia(goc: Vector3, huong: Vector3): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	local khu = workspace:FindFirstChild("Khu1")
	params.FilterDescendantsInstances = { khu and khu:FindFirstChild("Duong") or workspace.Terrain }
	for d = 2, 40, 1 do
		local p = goc + huong * d
		local r = workspace:Raycast(Vector3.new(p.X, 30, p.Z), Vector3.new(0, -60, 0), params)
		if r then
			local cho = goc + huong * (d - 3.5)
			return Vector3.new(cho.X, CAO_VIA_HE, cho.Z)
		end
	end
	return choTrenViaHe(goc, huong)
end

-- Vòng tròn đánh dấu chỗ đứng lấy / giao hàng (trong suốt, không va chạm)
local function vongDung(cha: Instance, tam: Vector3, mau: Color3)
	local v = taoTam("VongDung", CFrame.new(tam.X, tam.Y + 0.06, tam.Z) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(0.1, 7, 7), mau, Enum.Material.Neon, cha)
	v.Shape = Enum.PartType.Cylinder
	v.Transparency = 0.55
	v.CanCollide = false
	v.CanQuery = false
	v.CastShadow = false
end

local function moHinhVia(cha: Instance, ten: string, tam: Vector3, huong: Vector3, mau: Color3)
	local ngang = Vector3.new(-huong.Z, 0, huong.X)
	local y = tam.Y
	local function hop(tenP: string, p: Vector3, size: Vector3, m: Color3, vl: Enum.Material?): Part
		return taoTam(tenP, CFrame.lookAt(p, p + huong), size, m, vl or Enum.Material.SmoothPlastic, cha)
	end
	local thap = string.lower(ten)
	if string.find(thap, "trà đá") or string.find(thap, "quán ốc") then
		-- bàn thấp + 4 ghế nhựa + ô che
		hop("BanThap", Vector3.new(tam.X, y + 0.9, tam.Z), Vector3.new(3, 0.3, 2), Color3.fromRGB(70, 110, 160))
		-- 4 ghế xếp dọc theo vỉa hè (vỉa hè phố cổ hẹp: không đặt ghế phía trong / phía ngoài bàn)
		for _, o in { Vector3.new(2.1, 0, 0), Vector3.new(-2.1, 0, 0), Vector3.new(3.4, 0, 0), Vector3.new(-3.4, 0, 0) } do
			local p = tam + ngang * o.X + huong * o.Z
			hop("GheNhua", Vector3.new(p.X, y + 0.6, p.Z), Vector3.new(1.1, 1.2, 1.1), Color3.fromRGB(220, 50, 50))
		end
		local cot = hop("CotO", Vector3.new(tam.X, y + 4, tam.Z) - huong * 2.5, Vector3.new(0.25, 8, 0.25), Color3.fromRGB(90, 90, 90), Enum.Material.Metal)
		local o = taoTam("OChe", CFrame.new(cot.Position.X, y + 8, cot.Position.Z) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(0.3, 10, 10), mau, Enum.Material.Fabric, cha)
		o.Shape = Enum.PartType.Cylinder
		o.CanCollide = false
	elseif string.find(thap, "nem") or string.find(thap, "chân gà") or string.find(thap, "nộm") or string.find(thap, "hoa quả dầm") or string.find(thap, "bánh khúc") then
		-- hàng ăn vỉa hè đặc sản phố (#58): quầy / xe hàng sát nhà + 2 bàn thấp, ghế nhựa; hàng nướng có bếp than đỏ (Neon)
		local quay = tam - huong * 2.2
		hop("QuayHang", Vector3.new(quay.X, y + 1.5, quay.Z), Vector3.new(4, 3, 1.6), Color3.fromRGB(150, 110, 70), Enum.Material.Wood).CanCollide = false
		hop("BienQuay", Vector3.new(quay.X, y + 3.4, quay.Z), Vector3.new(4.2, 0.8, 0.2), mau)
		if string.find(thap, "nướng") or string.find(thap, "chân gà") then
			local bep = quay + ngang * 3
			hop("BepThan", Vector3.new(bep.X, y + 1.1, bep.Z), Vector3.new(1.8, 2.2, 1.2), Color3.fromRGB(70, 70, 74), Enum.Material.Metal)
			local than = hop("Than", Vector3.new(bep.X, y + 2.25, bep.Z), Vector3.new(1.6, 0.1, 1), Color3.fromRGB(255, 110, 30), Enum.Material.Neon)
			than.CanCollide = false
		end
		-- bàn ghế xếp dọc theo mặt nhà (không lấn ra mép vỉa hè / giữa ngõ); khối thô không va chạm để xe đi qua ngõ không bị kẹt
		for _, b in { -2.6, 2.6 } do
			local c = tam + huong * 0.2 + ngang * b
			hop("BanThap", Vector3.new(c.X, y + 0.9, c.Z), Vector3.new(2.4, 0.3, 1.4), Color3.fromRGB(70, 110, 160)).CanCollide = false
			for _, g in { -1.6, 1.6 } do
				local pg = c + ngang * g * 0.7
				hop("GheNhua", Vector3.new(pg.X, y + 0.6, pg.Z), Vector3.new(1, 1.2, 1), Color3.fromRGB(220, 50, 50)).CanCollide = false
			end
		end
	elseif string.find(thap, "trạm sạc") then
		for _, s in { -1.8, 1.8 } do
			local p = tam + ngang * s
			hop("TruSac", Vector3.new(p.X, y + 2.2, p.Z), Vector3.new(1.2, 4.4, 0.9), Color3.fromRGB(40, 170, 110))
		end
	elseif string.find(thap, "vá xe") then
		hop("HopDoNghe", Vector3.new(tam.X, y + 1, tam.Z), Vector3.new(2.2, 2, 1.4), Color3.fromRGB(60, 60, 64), Enum.Material.Metal)
		for k = 0, 2 do
			local p = tam + ngang * 2.5
			local lop = taoTam("LopXe", CFrame.new(p.X, y + 0.4 + k * 0.8, p.Z) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(0.7, 2.2, 2.2), Color3.fromRGB(25, 25, 25), Enum.Material.Rubber, cha)
			lop.Shape = Enum.PartType.Cylinder
		end
	elseif string.find(thap, "gốc cây") then
		-- Cây cổ thụ ven phố (kiểu cây sấu / xà cừ Hà Nội): thân to hơi nghiêng, rễ bạnh, vài cành, tán xòe nhiều khối
		local MAU_THAN = Color3.fromRGB(96, 78, 62)
		local function khucGo(tenP: string, a: Vector3, b: Vector3, duongKinh: number)
			local dai = (b - a).Magnitude
			local k = taoTam(tenP, CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.rad(90), 0), Vector3.new(dai, duongKinh, duongKinh), MAU_THAN, Enum.Material.Wood, cha)
			k.Shape = Enum.PartType.Cylinder
			return k
		end
		local goc0 = Vector3.new(tam.X, y, tam.Z)
		local nghieng = huong * 0.8 + ngang * 0.4 -- thân hơi nghiêng ra phía phố như cây thật
		-- bồn cây: viền đá vuông quanh gốc
		for _, c in { { 2.6, 0, 0.5, 5.7 }, { -2.6, 0, 0.5, 5.7 }, { 0, 2.6, 5.7, 0.5 }, { 0, -2.6, 5.7, 0.5 } } do
			local p = goc0 + ngang * c[1] + huong * c[2]
			taoTam("BonCay", CFrame.lookAt(Vector3.new(p.X, y + 0.25, p.Z), Vector3.new(p.X, y + 0.25, p.Z) + huong), Vector3.new(c[3], 0.5, c[4]), Color3.fromRGB(170, 166, 158), Enum.Material.Slate, cha)
		end
		taoTam("DatBon", CFrame.new(goc0 + Vector3.new(0, 0.06, 0)), Vector3.new(4.8, 0.12, 4.8), Color3.fromRGB(92, 70, 52), Enum.Material.Ground, cha)
		-- rễ bạnh
		for k = 0, 3 do
			local g = math.rad(45 + k * 90)
			local d = Vector3.new(math.cos(g), 0, math.sin(g))
			khucGo("Re", goc0 + Vector3.new(0, 0.5, 0), goc0 + d * 2.3 + Vector3.new(0, 0.15, 0), 0.9)
		end
		-- thân 2 khúc thon dần
		local giua = goc0 + Vector3.new(0, 9, 0) + nghieng
		local ngon = goc0 + Vector3.new(0, 17, 0) + nghieng * 1.6
		khucGo("ThanCay", goc0 + Vector3.new(0, -0.5, 0), giua, 2.8)
		khucGo("ThanCay", giua, ngon, 2.0)
		-- cành chính
		local canh = {
			{ 12, Vector3.new(6, 7, 1) }, { 13, Vector3.new(-5, 6, 3) }, { 14, Vector3.new(1, 7, -6) },
			{ 15.5, Vector3.new(-2, 6, -4) }, { 16, Vector3.new(4, 5, 5) },
		}
		for _, cn in canh do
			local a = goc0 + Vector3.new(0, cn[1], 0) + nghieng * (cn[1] / 10)
			local dx = ngang * cn[2].X + huong * cn[2].Z + Vector3.new(0, cn[2].Y, 0)
			khucGo("Canh", a, a + dx, 1)
		end
		-- tán lá: nhiều khối cầu xanh đậm nhạt chồng lên nhau, xòe rộng ≈ 8 m
		local MAU_LA = { Color3.fromRGB(58, 112, 52), Color3.fromRGB(72, 128, 60), Color3.fromRGB(48, 98, 46), Color3.fromRGB(84, 138, 66) }
		local tan = {
			{ 0, 23, 0, 14 }, { 6, 21, 2, 10 }, { -6, 21, 3, 11 }, { 2, 22, -6, 11 }, { -3, 22, -5, 10 },
			{ 5, 24, 6, 9 }, { -4, 26, 1, 9 }, { 3, 26, -2, 8 }, { 8, 19, -3, 7 }, { -8, 19, -2, 7 },
		}
		for i, t in tan do
			local p = goc0 + nghieng * 1.6 + ngang * t[1] + huong * t[3] + Vector3.new(0, t[2], 0)
			local la = taoTam("TanLa", CFrame.new(p), Vector3.new(t[4], t[4] * 0.8, t[4]), MAU_LA[(i % #MAU_LA) + 1], Enum.Material.LeafyGrass, cha)
			la.Shape = Enum.PartType.Ball
			la.Size = Vector3.one * t[4]
			la.CanCollide = false
			la.CastShadow = true
		end
		-- ghế đá + bảng đơn chung đặt bên cạnh, quay ra phố
		local pg = goc0 - huong * 4.5 + ngang * 4
		taoTam("GheDa", CFrame.lookAt(Vector3.new(pg.X, y + 0.9, pg.Z), Vector3.new(pg.X, y + 0.9, pg.Z) + huong), Vector3.new(5, 0.5, 1.6), Color3.fromRGB(160, 156, 148), Enum.Material.Slate, cha)
		for _, s2 in { -2, 2 } do
			local q = pg + ngang * s2
			taoTam("ChanGhe", CFrame.lookAt(Vector3.new(q.X, y + 0.33, q.Z), Vector3.new(q.X, y + 0.33, q.Z) + huong), Vector3.new(0.6, 0.66, 1.4), Color3.fromRGB(140, 136, 128), Enum.Material.Slate, cha)
		end
		local pb = goc0 - huong * 4.5 - ngang * 4.5
		taoTam("CotBang", CFrame.new(pb.X, y + 2.5, pb.Z), Vector3.new(0.3, 5, 0.3), Color3.fromRGB(70, 70, 70), Enum.Material.Metal, cha)
		local bang = taoTam("BangDonChung", CFrame.lookAt(Vector3.new(pb.X, y + 4.6, pb.Z), Vector3.new(pb.X, y + 4.6, pb.Z) + huong), Vector3.new(3.4, 2.4, 0.2), Color3.fromRGB(245, 240, 225), Enum.Material.SmoothPlastic, cha)
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 40
		sg.MaxDistance = 60
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(0.9, 0.8)
		t.Position = UDim2.fromScale(0.05, 0.1)
		t.Font = Enum.Font.GothamBold
		t.TextScaled = true
		t.TextColor3 = Color3.fromRGB(40, 40, 40)
		t.Text = "BẢNG ĐƠN CHUNG"
		t.Parent = sg
		sg.Parent = bang
	elseif string.find(thap, "gầm cầu") then
		-- đoạn vòm cầu đường sắt: 2 trụ + bản mặt cầu, đặt dọc phố
		for _, s in { -9, 9 } do
			local p = tam + ngang * s
			hop("TruCau", Vector3.new(p.X, y + 5, p.Z), Vector3.new(2, 10, 6), Color3.fromRGB(150, 120, 100), Enum.Material.Brick)
		end
		hop("MatCau", Vector3.new(tam.X, y + 11, tam.Z), Vector3.new(22, 2, 8), Color3.fromRGB(140, 112, 94), Enum.Material.Brick)
	end
end

-- Cây xăng: mái che trên 4 cột + 2 đảo bơm, quay ra phố
local function dungCayXang(cha: Instance, tam: Vector3, huong: Vector3, rong: number, sau: number, mau: Color3)
	local ngang = Vector3.new(-huong.Z, 0, huong.X)
	local y = CAO_NEN
	local cf = CFrame.lookAt(Vector3.new(tam.X, y, tam.Z), Vector3.new(tam.X, y, tam.Z) + huong)
	local nen = taoTam("SanCayXang", cf * CFrame.new(0, 0.02, 0), Vector3.new(rong, 1, sau), Color3.fromRGB(120, 122, 126), Enum.Material.Concrete, cha)
	nen.CFrame = cf * CFrame.new(0, 0.05 - 0.5, 0)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			taoTam("CotMai", cf * CFrame.new(sx * rong * 0.32, 8, sz * sau * 0.28), Vector3.new(1, 16, 1), Color3.fromRGB(235, 235, 235), Enum.Material.SmoothPlastic, cha)
		end
	end
	local mai = taoTam("MaiCayXang", cf * CFrame.new(0, 16.6, 0), Vector3.new(rong * 0.8, 1.2, sau * 0.75), Color3.fromRGB(240, 240, 240), Enum.Material.SmoothPlastic, cha)
	mai.CastShadow = true
	taoTam("VienMai", cf * CFrame.new(0, 16.6, -sau * 0.375), Vector3.new(rong * 0.8, 1.6, 0.4), mau, Enum.Material.Neon, cha)
	for _, sx in { -1, 1 } do
		taoTam("DaoBom", cf * CFrame.new(sx * rong * 0.16, 0.5, 0), Vector3.new(3, 1, 10), Color3.fromRGB(200, 200, 200), Enum.Material.Concrete, cha)
		local cot = taoTam("CotBom", cf * CFrame.new(sx * rong * 0.16, 3, 0), Vector3.new(1.6, 4.5, 2.2), mau, Enum.Material.SmoothPlastic, cha)
		cot:SetAttribute("CotBom", true)
	end
end

function DungKhu1.DungDiem(): string
	local BanDo = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BanDoKhu1") :: ModuleScript):Clone()) :: any
	local _ = BanDo
	local DiemMod = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DiemKhu1") :: ModuleScript):Clone()) :: any
	local khu = workspace:FindFirstChild("Khu1")
	assert(khu, "Chưa có Workspace/Khu1: chạy Dung() trước")
	local cu = khu:FindFirstChild("DiemChucNang")
	if cu then
		cu:Destroy()
	end
	-- tìm nhóm nhà theo mã
	local nhaTheoMa: { [number]: Model } = {}
	local thuMucNha = khu:FindFirstChild("Nha")
	if thuMucNha then
		for _, m in thuMucNha:GetDescendants() do
			if m:IsA("Model") and m:GetAttribute("MaNha") then
				nhaTheoMa[m:GetAttribute("MaNha") :: number] = m
			end
		end
	end
	local thuMuc = Instance.new("Folder")
	thuMuc.Name = "DiemChucNang"
	local dem = 0
	for _, d in DiemMod.diem do
		local so, nhom, ten, loai, maNha = d[1], d[2], d[3], d[4], d[5]
		local x, z, hx, hz, rong, sau, diaChi = d[6], d[7], d[8], d[9], d[10], d[11], d[12]
		local mau = MAU_NHOM[nhom] or Color3.fromRGB(80, 80, 80)
		local huong = Vector3.new(hx, 0, hz)
		if huong.Magnitude < 0.01 then
			huong = Vector3.new(0, 0, 1)
		end
		huong = huong.Unit
		local m = Instance.new("Model")
		m.Name = string.format("Diem%02d", so)
		m:SetAttribute("SoDiem", so)
		m:SetAttribute("Ten", ten)
		m:SetAttribute("Nhom", nhom)
		m:SetAttribute("Loai", loai)
		m:SetAttribute("DiaChi", diaChi)
		if maNha ~= 0 then
			m:SetAttribute("MaNha", maNha)
		end
		local tenNgan = (string.split(ten, " (")[1])
		local goc = Vector3.new(x, CAO_NEN, z)
		local moc: BasePart
		if loai == "vao" or loai == "khoa" or loai == "cong" then
			-- nhà: bảng hiệu trên mặt tiền + vòng đứng trước cửa
			local nha = nhaTheoMa[maNha]
			if nha then
				nha:SetAttribute("ChucNang", ten)
				nha:SetAttribute("VaoDuoc", loai == "vao")
				nha:SetAttribute("GiaoTaiCong", loai == "cong") -- #59: trường, bệnh viện, cửa hàng 24h: chỉ giao / mua ở cổng, quầy trước cửa
			end
			local chu = if loai == "khoa" then "Mặt bằng cho thuê – Sắp mở" else tenNgan
			moc = bangHieu(m, goc + Vector3.new(0, 12, 0) + huong * 0.5, huong, math.clamp(rong * 0.85, 6, 16), chu, if loai == "khoa" then Color3.fromRGB(60, 60, 60) else mau)
			if loai == "khoa" then
				-- cửa cuốn đóng kín
				taoTam("CuaCuon", CFrame.lookAt(goc + Vector3.new(0, 5, 0) + huong * 0.3, goc + Vector3.new(0, 5, 0) + huong * 2), Vector3.new(math.clamp(rong * 0.8, 4, 14), 9, 0.3), Color3.fromRGB(150, 155, 160), Enum.Material.CorrodedMetal, m)
			end
			vongDung(m, choTrenViaHe(goc, huong), mau)
		elseif loai == "via" then
			local cho = if string.find(string.lower(ten), "gốc cây") then choSatBoVia(goc, huong) else choTrenViaHe(goc, huong)
			moHinhVia(m, ten, cho, huong, mau)
			moc = taoTam("Moc", CFrame.new(cho + Vector3.new(0, 0.3, 0)), Vector3.new(0.5, 0.5, 0.5), mau, Enum.Material.SmoothPlastic, m)
			moc.Transparency = 1
			moc.CanCollide = false
		elseif loai == "nhatro" then
			-- #114: nhà trọ + gara ở khu đất riêng (nhà do DungNhaTro dựng). Ở đây chỉ gắn bảng hiệu trên dầm cổng
			-- (x, z = giữa cổng, huong = ra phố) + vòng GARA trong sân, cách cổng `sau` studs.
			moc = bangHieu(m, goc + Vector3.new(0, 12, 0) + huong * 0.5, huong, math.clamp(rong * 0.5, 8, 16), tenNgan, mau)
			if sau > 0 then -- #118: sau = 0 → không có vòng gara (đổi xe ở chòi bác trông xe, DungNhaTro dựng)
				vongDung(m, goc - huong * sau, mau)
			end
		elseif loai == "baidat" then
			dungCayXang(m, goc, huong, rong, sau, mau)
			moc = bangHieu(m, goc + Vector3.new(0, 20, 0) + huong * (sau * 0.38), huong, 14, "Cây xăng Phố", mau)
		else -- "lo": khu đất riêng, có biển lớn + nền đánh dấu
			local tg = d[13]
			if tg then
				-- nền đánh dấu phủ đúng hình khu đất (các tam giác), không phải khung chữ nhật bao ngoài
				local y = CAO_NEN + 0.03
				for i = 1, #tg, 6 do
					for _, n in tamGiacThanhNem(Vector3.new(tg[i], y, tg[i + 1]), Vector3.new(tg[i + 2], y, tg[i + 3]), Vector3.new(tg[i + 4], y, tg[i + 5]), 0.1) do
						local w = Instance.new("WedgePart")
						w.Name = "NenKhu"
						w.Anchored = true
						w.CanCollide = false
						w.CanQuery = false
						w.CastShadow = false
						w.Material = Enum.Material.SmoothPlastic
						w.Color = mau
						w.Transparency = 0.75
						w.Size = n.size
						w.CFrame = n.cf
						w.Parent = m
					end
				end
			else
				local nen = taoTam("NenKhu", CFrame.new(x, CAO_NEN + 0.03, z), Vector3.new(rong, 0.1, sau), mau, Enum.Material.SmoothPlastic, m)
				nen.Transparency = 0.75
				nen.CanCollide = false
				nen.CastShadow = false
			end
			moc = bangHieu(m, goc + Vector3.new(0, 14, 0), Vector3.new(0, 0, 1), 18, tenNgan, mau)
			taoTam("CotBien", CFrame.new(x, CAO_NEN + 6.5, z), Vector3.new(0.6, 13, 0.6), Color3.fromRGB(80, 80, 80), Enum.Material.Metal, m)
		end
		m.PrimaryPart = moc
		local cfHop, sizeHop = m:GetBoundingBox()
		local dinh = cfHop.Position.Y + sizeHop.Y / 2
		-- nhãn ngang tầm mắt: đồ ngoài vỉa hè (cây, trà đá…) đặt cao ≈ 2,5 m; nhà / cây xăng đặt ngay trên bảng hiệu
		-- (nhãn nổi dùng khi duyệt bước 1.6 đã gỡ ngày 22/11; muốn bật lại để kiểm tra thì bỏ chú thích 2 dòng dưới)
		-- local caoNhan = if loai == "via" then 9 else math.clamp(dinh - moc.Position.Y + 2, 3, 6)
		-- nhanNoi(moc, string.format("%d · %s", so, tenNgan), mau, caoNhan)
		local _ = dinh
		m.Parent = thuMuc
		dem += 1
	end
	thuMuc.Parent = khu
	return string.format("Đã dựng %d điểm chức năng", dem)
end

-- Bước 1.7 (bản nháp để duyệt): đánh dấu điểm được lập chốt tạm, chỗ bắn tốc độ, vùng an toàn từ Shared/CSGTKhu1.
-- Chỉ là khối đánh dấu tĩnh (cọc tiêu + biển), chưa có đội tuần tra / kiểm tra / phạt (làm ở Giai đoạn 4).
function DungKhu1.DungCSGT(): string
	-- Sửa 11/12 (soát lại): CSGTKhu1 đã chuyển sang ServerStorage/ServerModules (client không được đọc vị trí chốt)
	local CSGT = require((game:GetService("ServerStorage"):WaitForChild("ServerModules"):WaitForChild("CSGTKhu1") :: ModuleScript):Clone()) :: any
	local khu = workspace:FindFirstChild("Khu1")
	assert(khu, "Chưa có Workspace/Khu1: chạy Dung() trước")
	local cu = khu:FindFirstChild("CSGT_Nhap")
	if cu then
		cu:Destroy()
	end
	local thuMuc = Instance.new("Folder")
	thuMuc.Name = "CSGT_Nhap"
	local CAM = Color3.fromRGB(255, 120, 20)
	local XANH = Color3.fromRGB(30, 80, 200)
	-- tìm chỗ trên vỉa hè gần điểm p theo phương ngang (không dưới nhà)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { thuMuc, khu:FindFirstChild("DiemChucNang") or thuMuc, khu:FindFirstChild("BienPho") or thuMuc }
	local thuMucNha = khu:FindFirstChild("Nha")
	local function choViaHe(p: Vector3, ngang: Vector3, chiRaNgoai: boolean): Vector3?
		for k = 0, 100 do
			local d = if chiRaNgoai then k * 0.5 else (if k % 2 == 0 then k / 2 else -(k + 1) / 2) * 0.5
			local q = p + ngang * d
			local r = workspace:Raycast(Vector3.new(q.X, 80, q.Z), Vector3.new(0, -100, 0), rp)
			if r and r.Instance.Name == "ViaHe" and not (thuMucNha and r.Instance:IsDescendantOf(thuMucNha)) then
				-- lùi thêm 1,5 stud vào trong vỉa hè cho khỏi sát bó vỉa
				local q2 = q + ngang * (if d >= 0 then 1.5 else -1.5)
				local r2 = workspace:Raycast(Vector3.new(q2.X, 80, q2.Z), Vector3.new(0, -100, 0), rp)
				if r2 and r2.Instance.Name == "ViaHe" then
					return Vector3.new(q2.X, CAO_VIA_HE, q2.Z)
				end
				return Vector3.new(q.X, CAO_VIA_HE, q.Z)
			end
		end
		return nil
	end
	for _, c in CSGT.chot do
		local so, x, z, hx, hz, bx, bz, tenPho = c[1], c[3], c[4], c[5], c[6], c[7], c[8], c[9]
		local huong = Vector3.new(hx, 0, hz).Unit
		local ngang = Vector3.new(-huong.Z, 0, huong.X) -- bên phải theo chiều xe tới
		local m = Instance.new("Model")
		m.Name = string.format("Chot%02d", so)
		m:SetAttribute("SoChot", so)
		m:SetAttribute("Pho", tenPho)
		local goc = Vector3.new(x, CAO_DUONG, z)
		-- 4 cọc tiêu xếp chéo từ lề vào giữa đường
		for k = 0, 3 do
			local p = goc - huong * (k * 5) - ngang * (k * 1.6)
			local coc = taoTam("CocTieu", CFrame.new(p.X, CAO_DUONG + 1.4, p.Z), Vector3.new(1.2, 2.8, 1.2), CAM, Enum.Material.SmoothPlastic, m)
			coc.CanCollide = false
		end
		-- biển trên vỉa hè lề phải
		local cot = choViaHe(goc + ngang * 3, ngang, true) or (goc + ngang * 3)
		taoTam("CotBien", CFrame.new(cot.X, cot.Y + 4, cot.Z), Vector3.new(0.4, 8, 0.4), Color3.fromRGB(90, 90, 90), Enum.Material.Metal, m)
		local bien = bangHieu(m, Vector3.new(cot.X, cot.Y + 7.2, cot.Z) - ngang * 0.3, -huong, 7, string.format("Trạm kiểm soát · %02d", so), XANH)
		m.PrimaryPart = bien
		-- chỗ bắn tốc độ (trên vỉa hè, trước chốt ≈ 50 m)
		local b: Vector3? = nil
		for _, t in { 0, -10, 10, -20, 20, -30, 30, -45, 45 } do -- dịch dọc đường nếu chỗ đó bị nhà che vỉa hè
			b = choViaHe(Vector3.new(bx, CAO_VIA_HE, bz) + huong * t, ngang, false)
			if b then
				break
			end
		end
		b = b or Vector3.new(bx, CAO_VIA_HE, bz)
		taoTam("ChoBanTocDo", CFrame.new(b.X, CAO_VIA_HE + 1.5, b.Z), Vector3.new(0.6, 3, 0.6), XANH, Enum.Material.Neon, m)
		local vong = taoTam("VongBanTocDo", CFrame.new(b.X, CAO_VIA_HE + 0.06, b.Z) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(0.1, 5, 5), XANH, Enum.Material.Neon, m)
		vong.Shape = Enum.PartType.Cylinder
		vong.Transparency = 0.5
		vong.CanCollide = false
		vong.CanQuery = false
		m.Parent = thuMuc
	end
	-- chốt đầu ngõ (phương án A): 3 cọc tiêu chắn nửa ngõ + biển nhỏ sát mép ngõ
	for _, c in CSGT.chotNgo or {} do
		local so, x, z, hx, hz, rong, tenNgo = c[1], c[3], c[4], c[5], c[6], c[7], c[8]
		local huong = Vector3.new(hx, 0, hz).Unit
		local ngang = Vector3.new(-huong.Z, 0, huong.X)
		local m = Instance.new("Model")
		m.Name = string.format("ChotNgo%d", so)
		m:SetAttribute("SoChot", "N" .. so)
		m:SetAttribute("Pho", tenNgo)
		local yNgo = CAO_NEN + 0.08
		local r = workspace:Raycast(Vector3.new(x, 80, z), Vector3.new(0, -100, 0), rp)
		if r then
			yNgo = r.Position.Y
		end
		local goc = Vector3.new(x, yNgo, z)
		for k = 0, 2 do
			local p = goc + ngang * (rong / 2 - 1 - k * 1.6)
			local coc = taoTam("CocTieu", CFrame.new(p.X, yNgo + 1.4, p.Z), Vector3.new(1.2, 2.8, 1.2), CAM, Enum.Material.SmoothPlastic, m)
			coc.CanCollide = false
		end
		local cot = goc - ngang * (rong / 2 - 0.6)
		taoTam("CotBien", CFrame.new(cot.X, yNgo + 4, cot.Z), Vector3.new(0.4, 8, 0.4), Color3.fromRGB(90, 90, 90), Enum.Material.Metal, m)
		local bien = bangHieu(m, Vector3.new(cot.X, yNgo + 7.2, cot.Z) + ngang * 0.3, -huong, 6, string.format("Trạm kiểm soát · N%d", so), XANH)
		m.PrimaryPart = bien
		m.Parent = thuMuc
	end
	for i, v in CSGT.vungAnToan do
		local d = taoTam("VungAnToan", CFrame.new(v[1], CAO_NEN + 0.08, v[2]) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(0.12, v[3] * 2, v[3] * 2), Color3.fromRGB(40, 180, 90), Enum.Material.SmoothPlastic, thuMuc)
		d.Name = "VungAnToan_" .. i
		d.Shape = Enum.PartType.Cylinder
		d.Transparency = 0.8
		d.CanCollide = false
		d.CanQuery = false
		d.CastShadow = false
		d:SetAttribute("Ten", v[4])
	end
	thuMuc.Parent = khu
	return string.format("Đã đánh dấu %d chốt tạm trên phố, %d chốt đầu ngõ, %d vùng an toàn, %d đoạn tuyến tuần tra", #CSGT.chot, #(CSGT.chotNgo or {}), #CSGT.vungAnToan, (function()
		local n = 0
		for _ in CSGT.tuyen do
			n += 1
		end
		return n
	end)())
end

return DungKhu1
