--!strict
-- KhungXe (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG
-- Dựng mô hình xe theo "CHUẨN MÔ HÌNH XE" (#82) để sau này thay mô hình đẹp (Tripo + Blender, bước 5.4) mà không sửa code:
--   • Model có PrimaryPart tên "Goc": điểm trên MẶT ĐẤT ngay dưới chỗ ngồi, mặt trước của xe hướng về -Z (LookVector).
--   • Các phần có tên cố định: BanhTruoc, BanhSau (khối trụ không xoay, trục theo X), ChoNgoi, TayLai, DenPha, DenHau,
--     BienSo (có SurfaceGui "Chu" ở mặt sau), ThungHang (thùng giữ nhiệt), Than (phần sơn màu của mẫu xe).
--   • Mô hình đẹp: đặt Model vào ServerStorage/MauXe, đặt tên theo MÃ MẪU XE (vd "LiDon") hoặc theo KHUNG
--     ("XeDap" / "XeSo" / "XeGa"). Có mô hình thì dùng mô hình, không có thì dựng khung khối thô dưới đây.
-- Ngân sách hiệu năng (#38): khung thô chỉ 10–13 khối; mô hình đẹp ≤ 3.000 tam giác, đèn dùng Neon, không gắn đèn thật.

local ServerStorage = game:GetService("ServerStorage")

local KhungXe = {}

type Khoi = { ten: string, kt: Vector3, vt: CFrame, mau: Color3?, vl: Enum.Material?, hinh: Enum.PartType?, son: boolean? }

local DEN = Color3.fromRGB(28, 28, 30)
local XAM = Color3.fromRGB(110, 112, 118)
local DEN_PHA = Color3.fromRGB(255, 244, 205)
local DEN_HAU = Color3.fromRGB(220, 30, 30)
local THUNG = Color3.fromRGB(232, 96, 32) -- thùng giữ nhiệt (không logo, không thương hiệu)
-- Bánh xe: khối trụ (Cylinder) của Roblox có trục dọc theo X, Size = (bề dày, đường kính, đường kính)
-- → để nguyên, KHÔNG xoay, bánh đã đứng thẳng và lăn theo hướng −Z.

-- Vị trí các khối so với "Goc" (mặt đất dưới chỗ ngồi), đơn vị studs (1 stud = 0,28 m). Đầu xe ở phía -Z.
local KHUNG: { [string]: { Khoi } } = {
	XeSo = { -- dài ≈ 6,8 studs (≈ 1,9 m), bánh ≈ 0,6 m
		{ ten = "BanhTruoc", kt = Vector3.new(0.45, 2.1, 2.1), vt = CFrame.new(0, 1.05, -2.3), mau = DEN, hinh = Enum.PartType.Cylinder },
		{ ten = "BanhSau", kt = Vector3.new(0.5, 2.1, 2.1), vt = CFrame.new(0, 1.05, 2.2), mau = DEN, hinh = Enum.PartType.Cylinder },
		{ ten = "Than", kt = Vector3.new(0.9, 0.8, 3.4), vt = CFrame.new(0, 1.75, -0.1), son = true },
		{ ten = "DauXe", kt = Vector3.new(0.95, 0.65, 0.95), vt = CFrame.new(0, 2.35, -1.5), son = true },
		{ ten = "Phuoc", kt = Vector3.new(0.3, 1.7, 0.3), vt = CFrame.new(0, 1.95, -2.15) * CFrame.Angles(math.rad(-18), 0, 0), mau = XAM, vl = Enum.Material.Metal },
		{ ten = "ChoNgoi", kt = Vector3.new(1.0, 0.35, 2.0), vt = CFrame.new(0, 2.35, 0.6), mau = DEN },
		{ ten = "TayLai", kt = Vector3.new(2.2, 0.15, 0.15), vt = CFrame.new(0, 2.95, -1.95), mau = DEN },
		{ ten = "DenPha", kt = Vector3.new(0.55, 0.45, 0.2), vt = CFrame.new(0, 2.6, -2.3), mau = DEN_PHA, vl = Enum.Material.Neon },
		{ ten = "DenHau", kt = Vector3.new(0.5, 0.25, 0.15), vt = CFrame.new(0, 2.25, 2.6), mau = DEN_HAU, vl = Enum.Material.Neon },
		-- biển số sau bánh sau, ngay dưới đèn hậu (trước đây nằm lọt trong bánh sau nên bị che, #122)
		{ ten = "BienSo", kt = Vector3.new(0.95, 0.55, 0.06), vt = CFrame.new(0, 1.85, 3.15), mau = Color3.new(1, 1, 1) },
		{ ten = "ThungHang", kt = Vector3.new(1.5, 1.3, 1.3), vt = CFrame.new(0, 3.0, 1.85), mau = THUNG },
	},
	XeGa = { -- thân to, bánh nhỏ, có sàn để chân
		{ ten = "BanhTruoc", kt = Vector3.new(0.5, 1.85, 1.85), vt = CFrame.new(0, 0.93, -2.2), mau = DEN, hinh = Enum.PartType.Cylinder },
		{ ten = "BanhSau", kt = Vector3.new(0.55, 1.85, 1.85), vt = CFrame.new(0, 0.93, 2.1), mau = DEN, hinh = Enum.PartType.Cylinder },
		{ ten = "Than", kt = Vector3.new(1.15, 1.3, 2.5), vt = CFrame.new(0, 1.65, 1.0), son = true },
		{ ten = "YemTruoc", kt = Vector3.new(1.05, 1.9, 0.5), vt = CFrame.new(0, 1.95, -1.6) * CFrame.Angles(math.rad(-15), 0, 0), son = true },
		{ ten = "SanDeChan", kt = Vector3.new(1.0, 0.25, 1.5), vt = CFrame.new(0, 1.05, -0.55), mau = DEN },
		{ ten = "ChoNgoi", kt = Vector3.new(1.05, 0.35, 2.1), vt = CFrame.new(0, 2.45, 0.9), mau = DEN },
		{ ten = "TayLai", kt = Vector3.new(2.1, 0.18, 0.18), vt = CFrame.new(0, 3.0, -1.85), mau = DEN },
		{ ten = "DenPha", kt = Vector3.new(0.6, 0.35, 0.15), vt = CFrame.new(0, 2.75, -1.95), mau = DEN_PHA, vl = Enum.Material.Neon },
		{ ten = "DenHau", kt = Vector3.new(0.7, 0.25, 0.15), vt = CFrame.new(0, 2.4, 2.3), mau = DEN_HAU, vl = Enum.Material.Neon },
		-- biển số sau đuôi xe, trên bánh sau, dưới đèn hậu (#122)
		{ ten = "BienSo", kt = Vector3.new(0.95, 0.55, 0.06), vt = CFrame.new(0, 1.95, 2.75), mau = Color3.new(1, 1, 1) },
		{ ten = "ThungHang", kt = Vector3.new(1.5, 1.3, 1.3), vt = CFrame.new(0, 3.15, 2.05), mau = THUNG },
	},
	XeDap = { -- khung mảnh, bánh to, không có biển số
		{ ten = "BanhTruoc", kt = Vector3.new(0.2, 2.4, 2.4), vt = CFrame.new(0, 1.2, -1.95), mau = DEN, hinh = Enum.PartType.Cylinder },
		{ ten = "BanhSau", kt = Vector3.new(0.2, 2.4, 2.4), vt = CFrame.new(0, 1.2, 1.9), mau = DEN, hinh = Enum.PartType.Cylinder },
		{ ten = "Than", kt = Vector3.new(0.22, 0.22, 3.0), vt = CFrame.new(0, 2.35, -0.15), son = true },
		{ ten = "OngXien", kt = Vector3.new(0.22, 0.22, 2.4), vt = CFrame.new(0, 1.75, -0.8) * CFrame.Angles(math.rad(38), 0, 0), son = true },
		{ ten = "OngYen", kt = Vector3.new(0.22, 1.5, 0.22), vt = CFrame.new(0, 1.9, 0.55), son = true },
		{ ten = "Phuoc", kt = Vector3.new(0.15, 1.6, 0.15), vt = CFrame.new(0, 2.0, -1.85) * CFrame.Angles(math.rad(-15), 0, 0), mau = XAM, vl = Enum.Material.Metal },
		{ ten = "ChoNgoi", kt = Vector3.new(0.5, 0.2, 0.8), vt = CFrame.new(0, 2.8, 0.65), mau = DEN },
		{ ten = "TayLai", kt = Vector3.new(1.8, 0.12, 0.12), vt = CFrame.new(0, 2.95, -1.75), mau = DEN },
		{ ten = "DenPha", kt = Vector3.new(0.3, 0.3, 0.15), vt = CFrame.new(0, 2.6, -2.0), mau = DEN_PHA, vl = Enum.Material.Neon },
		{ ten = "DenHau", kt = Vector3.new(0.25, 0.2, 0.1), vt = CFrame.new(0, 2.2, 2.35), mau = DEN_HAU, vl = Enum.Material.Neon },
		{ ten = "ThungHang", kt = Vector3.new(1.3, 1.1, 1.1), vt = CFrame.new(0, 2.85, 1.75), mau = THUNG },
	},
}

-- Ghi biển số lên tấm biển (2 dòng như biển xe máy Việt Nam: "29-SP" / "982.86")
local function ghiBienSo(bien: BasePart, bienSo: string)
	local gui = bien:FindFirstChild("Chu") :: SurfaceGui?
	if not gui then
		local moi = Instance.new("SurfaceGui")
		moi.Name = "Chu"
		moi.Face = Enum.NormalId.Back -- mặt +Z = phía sau xe
		moi.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		moi.PixelsPerStud = 60
		moi.LightInfluence = 0
		moi.MaxDistance = 60
		moi.Parent = bien
		gui = moi
	end
	local nhan = (gui :: SurfaceGui):FindFirstChild("So") :: TextLabel?
	if not nhan then
		local moi = Instance.new("TextLabel")
		moi.Name = "So"
		moi.Size = UDim2.fromScale(1, 1)
		moi.BackgroundTransparency = 1
		moi.TextColor3 = Color3.fromRGB(15, 15, 15)
		moi.Font = Enum.Font.GothamBold
		moi.TextScaled = true
		moi.Parent = gui
		nhan = moi
	end
	local dong1, dong2 = string.match(bienSo, "^(%S+)%s+(%S+)$")
	;(nhan :: TextLabel).Text = if dong1 and dong2 then dong1 .. "\n" .. dong2 else bienSo
end

-- Dựng xe (chưa gắn vào nhân vật). Model trả về có PrimaryPart "Goc" ở gốc toạ độ (0, 0, 0).
function KhungXe.Dung(maMau: string, khung: string, mauSon: Color3, bienSo: string): Model
	local thuVien = ServerStorage:FindFirstChild("MauXe")
	local mau = thuVien and (thuVien:FindFirstChild(maMau) or thuVien:FindFirstChild(khung))
	local m: Model
	if mau and mau:IsA("Model") and mau:FindFirstChild("Goc") then
		-- mô hình đẹp (bước 5.4): đặt Goc về gốc toạ độ
		m = mau:Clone()
		m.PrimaryPart = m:FindFirstChild("Goc") :: BasePart
		m:PivotTo(CFrame.identity)
		local than = m:FindFirstChild("Than")
		if than and than:IsA("BasePart") then
			than.Color = mauSon
		end
	else
		m = Instance.new("Model")
		local goc = Instance.new("Part")
		goc.Name = "Goc"
		goc.Size = Vector3.new(1, 0.1, 1)
		goc.Transparency = 1
		goc.CFrame = CFrame.identity
		goc.Parent = m
		m.PrimaryPart = goc
		for _, k in KHUNG[khung] or KHUNG.XeSo do
			local p = Instance.new("Part")
			p.Name = k.ten
			p.Size = k.kt
			p.Shape = k.hinh or Enum.PartType.Block
			p.Color = if k.son then mauSon else (k.mau or XAM)
			p.Material = k.vl or Enum.Material.SmoothPlastic
			p.CFrame = k.vt
			p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			p.Parent = m
		end
	end
	-- Xe chỉ để nhìn: không va chạm, không nặng, không đổ bóng (nhẹ cho điện thoại)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			d.Massless = true
			d.CastShadow = false
		end
	end
	local bien = m:FindFirstChild("BienSo")
	if bien and bien:IsA("BasePart") then
		ghiBienSo(bien, bienSo)
	end
	m.Name = "XeCuaToi"
	return m
end

return KhungXe
