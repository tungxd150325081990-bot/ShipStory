--!strict
-- DungChiTietNha (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ DỰNG, chỉ chạy ở chế độ Edit trong Studio (làm thử mặt tiền Hàng Bạc 26/12)
-- Nạp bộ chi tiết mặt tiền đã tải lên Roblox (72 khối lưới: ban công, hoa sắt, cửa chớp, mái ngói, cục nóng, cây, dây phơi…),
-- gắn ảnh màu rồi cất vào ServerStorage/ChiTietNha; tạo vật liệu tường vôi cũ "TuongVoiCu" trong MaterialService.
-- Game không gọi file này khi chạy: nhà được dựng sẵn ở Edit (MauNhaDep/MatTien nhân bản khối lưới từ ServerStorage/ChiTietNha).
--   • Dùng: require(game.ServerStorage.ServerModules.DungChiTietNha:Clone()).Dung()   ·   bỏ hết: .Bo()
-- 2 ảnh dùng chung cho mọi chi tiết (nhẹ máy: khối giống nhau được vẽ gộp):
--   ANH_DAC: ảnh khối đặc, chỗ trong suốt lộ Color của khối → đổi màu cửa / tường chỉ cần đổi Color. ANH_TRONG: hoa sắt, lá cây, quần áo.
-- File gốc (Blender + ảnh): CongCu/MoHinhXe/Nha

local InsertService = game:GetService("InsertService")
local MaterialService = game:GetService("MaterialService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local MO_HINH = 95702938283083
local ANH_DAC, PHAP_DAC, NHAM_DAC = "rbxassetid://101556304994262", "rbxassetid://70782178566821", "rbxassetid://78718162607943"
local ANH_TRONG = "rbxassetid://80279521727993"
local TUONG_MAU, TUONG_PHAP, TUONG_NHAM = "rbxassetid://97567654505636", "rbxassetid://91184937052627", "rbxassetid://134061153648820"
local TEN_VAT_LIEU = "TuongVoiCu"

-- các khối dùng ảnh trong suốt
local TRONG = { "^HoaSat", "^Cay", "^HoaGiay", "^DayLeo", "^Phoi", "^ChuongCopLuoi" }
-- các khối lớn nhô ra khỏi tường: có đổ bóng (máy yếu Roblox tự tắt bóng)
local BONG = { "^BanCong", "^MaiNgoi", "^MaiHien", "^BatChe", "^ChanMai", "^MaiHatTon" }

local function khop(ten: string, ds: { string }): boolean
	for _, m in ds do
		if string.find(ten, m) then
			return true
		end
	end
	return false
end

local D = {}

function D.Bo(): string
	assert(not RunService:IsRunning(), "Chỉ chạy công cụ ở chế độ Edit")
	local cu = ServerStorage:FindFirstChild("ChiTietNha")
	if cu then
		cu:Destroy()
	end
	local vl = MaterialService:FindFirstChild(TEN_VAT_LIEU)
	if vl then
		vl:Destroy()
	end
	return "Đã bỏ bộ chi tiết nhà"
end

function D.Dung(): string
	D.Bo()
	local vl = Instance.new("MaterialVariant")
	vl.Name = TEN_VAT_LIEU
	vl.BaseMaterial = Enum.Material.Plaster
	vl.ColorMap = TUONG_MAU
	vl.NormalMap = TUONG_PHAP
	vl.RoughnessMap = TUONG_NHAM
	vl.StudsPerTile = 26
	vl.Parent = MaterialService

	local goc = InsertService:LoadAsset(MO_HINH)
	local kho = Instance.new("Folder")
	kho.Name = "ChiTietNha"
	local so = 0
	for _, p in goc:GetDescendants() do
		if not p:IsA("MeshPart") then
			continue
		end
		-- vị trí khối trong mẫu = tâm khối so với điểm neo (mặt tường z = 0, giữa cửa x = 0): MatTien dùng để đặt đúng chỗ
		p.Parent = kho
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = khop(p.Name, BONG)
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.RenderFidelity = Enum.RenderFidelity.Automatic -- ở xa Roblox tự dùng lưới đơn giản hơn
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(236, 234, 226)
		for _, c in p:GetChildren() do
			c:Destroy()
		end
		local sa = Instance.new("SurfaceAppearance")
		if khop(p.Name, TRONG) then
			sa.AlphaMode = Enum.AlphaMode.Transparency
			sa.ColorMap = ANH_TRONG
		else
			sa.AlphaMode = Enum.AlphaMode.Overlay
			sa.ColorMap = ANH_DAC
			sa.NormalMap = PHAP_DAC
			sa.RoughnessMap = NHAM_DAC
		end
		sa.Parent = p
		so += 1
	end
	goc:Destroy()
	kho.Parent = ServerStorage
	return string.format("Đã nạp %d chi tiết vào ServerStorage/ChiTietNha", so)
end

return D
