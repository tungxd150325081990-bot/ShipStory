--!strict
-- HinhHang (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server — #105 (29/11/2026)
-- Hình "tạm" của từng món hàng khi cầm trên tay (shipper ôm, chủ quán ôm chờ sẵn): khối có CỠ + MÀU riêng theo món,
-- 4 mặt bên + mặt trên dán BIỂU TƯỢNG MÓN (vd 🥤, 🧻, 📱) để ai đứng gần cũng biết đang ôm gì.
-- Bước 5.5 (Giai đoạn 5) sẽ thay bằng 25 mô hình hàng dùng chung dựng bằng Part (≤ 500 tam giác / món):
-- chỉ cần thêm mô hình vào bảng THEO_MON (trường `moHinh`), code gọi HinhHang.TaoHop không phải sửa.
-- Đơn vị studs (1 stud = 0,28 m). Hộp ôm trước ngực: X = ngang, Y = cao, Z = sâu.

local HinhHang = {}

export type Hinh = { co: Vector3, mau: Color3, vatLieu: Enum.Material?, trong: number? }

-- mặc định theo loại hàng (món chưa khai báo riêng)
local MAC_DINH: { [string]: Hinh } = {
	A = { co = Vector3.new(1.3, 0.9, 1.1), mau = Color3.fromRGB(214, 160, 90) }, -- túi / hộp đồ ăn giấy kraft
	B = { co = Vector3.new(1.8, 1.4, 1.4), mau = Color3.fromRGB(170, 120, 70) }, -- thùng các-tông
	C = { co = Vector3.new(1.1, 0.6, 0.9), mau = Color3.fromRGB(60, 64, 78) }, -- hộp hàng giá trị
}

local KRAFT = Color3.fromRGB(205, 160, 105)
local XOP = Color3.fromRGB(240, 240, 235) -- hộp xốp trắng
local CARTON = Color3.fromRGB(170, 120, 70)

-- theo số món (cột "so" trong Shared/MonHang)
local THEO_MON: { [number]: Hinh } = {
	-- 🍜 đồ ăn
	[1] = { co = Vector3.new(1.2, 1.0, 0.9), mau = KRAFT }, -- phở: túi giấy (bánh + nước riêng)
	[2] = { co = Vector3.new(1.0, 0.45, 0.6), mau = KRAFT }, -- bánh mì
	[3] = { co = Vector3.new(0.9, 0.5, 0.9), mau = Color3.fromRGB(120, 170, 90) }, -- xôi gói lá
	[5] = { co = Vector3.new(1.3, 0.8, 1.0), mau = KRAFT }, -- bún chả
	[6] = { co = Vector3.new(1.3, 0.7, 1.0), mau = KRAFT }, -- bún đậu
	[12] = { co = Vector3.new(0.5, 0.9, 0.5), mau = Color3.fromRGB(205, 165, 125) }, -- cốc trà sữa
	[13] = { co = Vector3.new(0.5, 0.7, 0.5), mau = Color3.fromRGB(240, 220, 170) }, -- cốc cà phê trứng
	[15] = { co = Vector3.new(0.45, 0.7, 0.45), mau = Color3.fromRGB(190, 140, 70), trong = 0.25 }, -- cốc trà đá
	[16] = { co = Vector3.new(1.0, 0.6, 0.8), mau = XOP }, -- kem: hộp xốp giữ lạnh
	[18] = { co = Vector3.new(0.8, 0.6, 0.8), mau = Color3.fromRGB(250, 200, 90) }, -- hoa quả dầm
	[20] = { co = Vector3.new(1.0, 1.0, 1.0), mau = Color3.fromRGB(200, 40, 40) }, -- gà rán: xô đỏ
	[23] = { co = Vector3.new(1.4, 1.4, 1.4), mau = Color3.fromRGB(250, 245, 240) }, -- hộp bánh sinh nhật 2 tầng
	[27] = { co = Vector3.new(0.9, 0.6, 0.9), mau = XOP }, -- mì tôm: bát xốp
	[101] = { co = Vector3.new(0.9, 0.5, 0.9), mau = KRAFT }, -- nộm bò khô
	[102] = { co = Vector3.new(1.2, 0.5, 0.8), mau = KRAFT }, -- nem nướng
	[103] = { co = Vector3.new(1.0, 0.6, 0.9), mau = KRAFT }, -- nem rán + khoai
	[104] = { co = Vector3.new(0.6, 0.8, 0.6), mau = Color3.fromRGB(150, 200, 120), trong = 0.2 }, -- cốc chè
	[105] = { co = Vector3.new(1.1, 0.6, 0.9), mau = KRAFT }, -- chân gà nướng
	[106] = { co = Vector3.new(1.2, 1.0, 0.9), mau = KRAFT }, -- bún thang
	[108] = { co = Vector3.new(1.3, 0.7, 1.0), mau = KRAFT }, -- bò nướng
	[117] = { co = Vector3.new(1.0, 0.6, 0.7), mau = Color3.fromRGB(240, 140, 160) }, -- hộp cơm mẹ nấu
	-- 📦 tạp hóa
	[31] = { co = Vector3.new(1.6, 1.2, 1.2), mau = Color3.fromRGB(245, 245, 245) }, -- lốc giấy vệ sinh
	[32] = { co = Vector3.new(1.0, 1.8, 1.0), mau = Color3.fromRGB(120, 180, 230), trong = 0.3 }, -- bình nước 20 lít
	[35] = { co = Vector3.new(1.1, 0.6, 1.1), mau = Color3.fromRGB(235, 215, 170) }, -- khay 30 trứng
	[36] = { co = Vector3.new(1.4, 1.2, 0.9), mau = Color3.fromRGB(80, 160, 90) }, -- túi đi chợ
	[37] = { co = Vector3.new(0.9, 1.1, 0.9), mau = Color3.fromRGB(150, 200, 230), trong = 0.35 }, -- túi nước cá rô
	[49] = { co = Vector3.new(1.6, 2.2, 1.6), mau = Color3.fromRGB(210, 40, 40) }, -- chồng 10 ghế nhựa đỏ
	[110] = { co = Vector3.new(1.9, 1.0, 1.4), mau = Color3.fromRGB(170, 190, 230) }, -- bộ chăn ga gối
	[111] = { co = Vector3.new(1.4, 1.0, 1.2), mau = Color3.fromRGB(190, 195, 200), vatLieu = Enum.Material.Metal }, -- đồ gò thiếc
	[112] = { co = Vector3.new(2.0, 0.3, 2.0), mau = Color3.fromRGB(200, 150, 70), vatLieu = Enum.Material.Metal }, -- mâm đồng
	[120] = { co = Vector3.new(1.6, 1.0, 1.2), mau = CARTON }, -- đồ trông bệnh
	[122] = { co = Vector3.new(1.8, 1.3, 1.0), mau = Color3.fromRGB(240, 120, 40) }, -- 2 túi siêu thị
	[123] = { co = Vector3.new(1.2, 1.0, 0.9), mau = Color3.fromRGB(60, 130, 200) }, -- túi đồ ăn đêm 24h
	-- 📱 hàng giá trị
	[56] = { co = Vector3.new(0.8, 0.4, 0.6), mau = Color3.fromRGB(30, 32, 38) }, -- hộp điện thoại
	[57] = { co = Vector3.new(0.6, 0.4, 0.6), mau = Color3.fromRGB(240, 240, 245) }, -- hộp tai nghe
	[61] = { co = Vector3.new(0.6, 0.4, 0.6), mau = Color3.fromRGB(40, 44, 52) }, -- hộp đồng hồ
	[63] = { co = Vector3.new(1.3, 0.6, 0.8), mau = Color3.fromRGB(235, 110, 40) }, -- hộp giày
	[71] = { co = Vector3.new(1.6, 0.4, 1.1), mau = Color3.fromRGB(120, 125, 135) }, -- túi laptop
	[114] = { co = Vector3.new(0.6, 0.3, 0.6), mau = Color3.fromRGB(150, 30, 50) }, -- hộp nhung đồ bạc
	[115] = { co = Vector3.new(1.4, 0.4, 1.0), mau = Color3.fromRGB(190, 40, 50) }, -- hộp áo dài
}

-- Cỡ + màu của 1 món (soMon có thể nil → mặc định theo loại)
function HinhHang.Lay(soMon: number?, maLoai: string?): Hinh
	return (soMon and THEO_MON[soMon]) or MAC_DINH[maLoai or "A"] or MAC_DINH.A
end

local MAT_DAN = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Top }

-- Tạo khối hàng (chưa đặt vị trí, chưa gắn Parent). icon = biểu tượng món (emoji ≤ Emoji 12, #104).
function HinhHang.TaoHop(soMon: number?, maLoai: string?, icon: string?): Part
	local h = HinhHang.Lay(soMon, maLoai)
	local p = Instance.new("Part")
	p.Size = h.co
	p.Color = h.mau
	p.Material = h.vatLieu or Enum.Material.SmoothPlastic
	p.Transparency = h.trong or 0
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	if icon and icon ~= "" then
		for _, mat in MAT_DAN do
			local sg = Instance.new("SurfaceGui")
			sg.Face = mat
			sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sg.PixelsPerStud = 50
			sg.LightInfluence = 0
			sg.MaxDistance = 45 -- ≈ 12,6 m: xa hơn không vẽ cho nhẹ máy
			sg.AlwaysOnTop = false
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency = 1
			t.AnchorPoint = Vector2.new(0.5, 0.5)
			t.Position = UDim2.fromScale(0.5, 0.5)
			t.Size = UDim2.fromScale(0.85, 0.85)
			t.TextScaled = true
			t.Text = icon
			local vuong = Instance.new("UIAspectRatioConstraint") -- biểu tượng luôn vuông, không méo theo mặt hộp
			vuong.AspectRatio = 1
			vuong.Parent = t
			t.Parent = sg
			sg.Parent = p
		end
	end
	return p
end

return HinhHang
