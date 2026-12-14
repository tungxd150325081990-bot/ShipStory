--!strict
-- HinhHang (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server
-- #105 (29/11/2026): hộp tạm 1 khối cỡ + màu theo món. Bước 5.5 (Giai đoạn 5): thay bằng MÔ HÌNH dựng bằng Part
-- (số liệu ở Shared/MoHinhHang: 25 mô hình dùng chung + 4 mô hình riêng cho 40 món).
-- Code gọi cũ KHÔNG phải sửa: HinhHang.TaoHop(soMon, maLoai, icon) vẫn trả về 1 Part, nay là KHỐI GỐC TRONG SUỐT
-- (Size = hộp bao của món) có các Part con hàn vào bằng Weld (C0) → ai đặt CFrame / hàn / neo khối gốc thì cả món đi theo.
--   • OrderService: ôm trên tay (WeldConstraint khối gốc vào thân) + 5.5: hàng trên xe (HinhHang.CachChoTrenXe)
--   • Client/GiaoTanCua: chủ quán ôm hàng chờ sẵn (khối gốc Anchored = true)
--   • Shared/IconHang: icon 3D trong ViewportFrame (Sổ tay, chợ đơn)
-- Mẫu ĐẸP về sau (Blender / Tripo, 5.4 trở đi): đặt Model vào ReplicatedStorage/MauHang, tên "Mon<số món>" (vd "Mon23")
-- hoặc tên mô hình dùng chung (vd "TuiGiay"); mặt trước nhìn về −Z. Có thì dùng mẫu đó (tự co cho vừa cỡ món), không
-- có thì dựng bằng Part như dưới. Không cần sửa code.
-- Đơn vị studs (1 stud = 0,28 m). Hộp ôm trước ngực: X = ngang, Y = cao, Z = sâu.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MoHinhHang = require(script.Parent:WaitForChild("MoHinhHang") :: ModuleScript) :: any

local HinhHang = {}

-- giữ kiểu cũ (#105) cho ai còn gọi HinhHang.Lay
export type Hinh = { co: Vector3, mau: Color3, vatLieu: Enum.Material?, trong: number?, moHinh: string? }

-- Cỡ + màu chính của 1 món (soMon có thể nil → mặc định theo loại)
function HinhHang.Lay(soMon: number?, maLoai: string?): Hinh
	local m = MoHinhHang.CuaMon(soMon, maLoai)
	return { co = m.co, mau = m.mau[1], moHinh = m.mh }
end

local MAT_MAC_DINH = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Top }

-- dán biểu tượng món (emoji ≤ Emoji 12, #104) lên các mặt của 1 khối
local function danNhan(p: BasePart, icon: string, mat: { Enum.NormalId })
	for _, m in mat do
		local sg = Instance.new("SurfaceGui")
		sg.Name = "Nhan"
		sg.Face = m
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 100 -- tem nhỏ vẫn đủ nét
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
		local vuong = Instance.new("UIAspectRatioConstraint") -- biểu tượng luôn vuông, không méo theo mặt khối
		vuong.AspectRatio = 1
		vuong.Parent = t
		t.Parent = sg
		sg.Parent = p
	end
end

-- cài chung cho mọi khối của món: không va chạm, không chặn tia, không đổ bóng, không nặng xe / người
local function caiKhoi(p: BasePart)
	p.Anchored = false
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.Massless = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
end

-- hàn khối con vào khối gốc bằng Weld cổ điển: Weld tự đặt khối con đúng chỗ (Part0.CFrame * C0) khi vào workspace,
-- kể cả khi khối gốc được dời / neo / hàn SAU khi dựng (WeldConstraint thì không làm vậy)
local function han(goc: BasePart, p: BasePart, lech: CFrame)
	p.CFrame = goc.CFrame * lech
	local w = Instance.new("Weld")
	w.Name = "HanHang"
	w.Part0, w.Part1 = goc, p
	w.C0 = lech
	w.Parent = p
end

-- cỡ + vị trí thật của 1 khối theo hộp bao `co`
local function coViTri(k: { [string]: any }, co: Vector3): (Vector3, CFrame)
	local s = (k.s :: Vector3) * co
	local cf = CFrame.new((k.p :: Vector3) * co)
	local xoay = k.xoay :: Vector3?
	if xoay then
		cf *= CFrame.Angles(math.rad(xoay.X), math.rad(xoay.Y), math.rad(xoay.Z))
	end
	if k.h == "T" then
		-- trụ Roblox nằm theo trục X → quay 90° quanh Z cho đứng; Size = (cao, đường kính, đường kính)
		local d = math.min(s.X, s.Z)
		return Vector3.new(s.Y, d, d), cf * CFrame.Angles(0, 0, math.rad(90))
	elseif k.h == "C" then
		local d = math.min(s.X, s.Y, s.Z)
		return Vector3.new(d, d, d), cf
	end
	return s, cf
end

-- dựng bằng Part theo bảng MoHinhHang
local function dungBangPart(goc: BasePart, mon: { [string]: any }, icon: string?)
	local mh = MoHinhHang.MO_HINH[mon.mh] or MoHinhHang.MO_HINH.ThungCarton
	local mau = mon.mau :: { Color3 }
	for i, k in mh.khoi do
		local size, lech = coViTri(k, mon.co)
		local p = Instance.new("Part")
		p.Name = "Khoi" .. i
		if k.h == "T" then
			p.Shape = Enum.PartType.Cylinder
		elseif k.h == "C" then
			p.Shape = Enum.PartType.Ball
		end
		p.Size = size
		local m = k.m
		p.Color = if typeof(m) == "Color3" then m else (mau[m :: number] or mau[1])
		p.Material = (k.vl :: Enum.Material?) or Enum.Material.SmoothPlastic
		p.Transparency = (k.tr :: number?) or 0
		caiKhoi(p)
		han(goc, p, lech)
		if k.nhan and icon and icon ~= "" then
			danNhan(p, icon, (k.mat :: { Enum.NormalId }?) or MAT_MAC_DINH)
		end
		p.Parent = goc
	end
end

-- mẫu đẹp đặt sẵn trong ReplicatedStorage/MauHang (nếu có)
local function timMauDep(soMon: number?, tenMh: string): Model?
	local thu = ReplicatedStorage:FindFirstChild("MauHang")
	if not thu then
		return nil
	end
	local m = (soMon and thu:FindFirstChild("Mon" .. tostring(soMon))) or thu:FindFirstChild(tenMh)
	return if m and m:IsA("Model") then m else nil
end

-- dùng mẫu đẹp: co đều cho vừa hộp bao, chuyển mọi Part sang khối gốc
local function dungTuMau(goc: BasePart, mau: Model, co: Vector3, icon: string?): boolean
	local ban = mau:Clone()
	local ok = pcall(function()
		local _, kt = ban:GetBoundingBox()
		local tiLe = math.min(co.X / math.max(kt.X, 0.01), co.Y / math.max(kt.Y, 0.01), co.Z / math.max(kt.Z, 0.01))
		ban:ScaleTo(ban:GetScale() * tiLe)
	end)
	if not ok then
		ban:Destroy()
		return false
	end
	local tam = ban:GetBoundingBox()
	local daDan = false
	for _, o in ban:GetDescendants() do
		if o:IsA("BasePart") then
			local lech = tam:ToObjectSpace(o.CFrame)
			caiKhoi(o)
			for _, j in o:GetChildren() do -- bỏ mối hàn cũ trong mẫu, hàn lại vào khối gốc
				if j:IsA("JointInstance") or j:IsA("WeldConstraint") then
					j:Destroy()
				end
			end
			han(goc, o, lech)
			o.Parent = goc
			if not daDan and icon and icon ~= "" and o.Name == "Nhan" then -- khối tên "Nhan" trong mẫu = chỗ dán tem
				danNhan(o, icon, MAT_MAC_DINH)
				daDan = true
			end
		end
	end
	ban:Destroy()
	return true
end

-- Tạo món hàng (chưa đặt vị trí, chưa gắn Parent). Trả về khối gốc trong suốt; các khối thấy được là con của nó.
-- icon = biểu tượng món (emoji ≤ Emoji 12, #104), nil thì không dán tem.
function HinhHang.TaoHop(soMon: number?, maLoai: string?, icon: string?): Part
	local mon = MoHinhHang.CuaMon(soMon, maLoai)
	local goc = Instance.new("Part")
	goc.Name = "Hang"
	goc.Size = mon.co
	goc.Transparency = 1
	goc.CFrame = CFrame.identity -- dựng quanh gốc toạ độ (icon 3D trong ViewportFrame dùng luôn vị trí này)
	caiKhoi(goc)
	goc:SetAttribute("SoMon", soMon or 0)
	goc:SetAttribute("MoHinh", mon.mh)
	local dep = timMauDep(soMon, mon.mh)
	if not (dep and dungTuMau(goc, dep, mon.co, icon)) then
		dungBangPart(goc, mon, icon)
	end
	return goc
end

-- món này chở trên xe thế nào: "moc" (treo móc tay lái) / "noc" (buộc trên nóc thùng) / "thung" (cất trong thùng).
-- coThung = cỡ khối ThungHang của xe: món "thung" to hơn lòng thùng thì chuyển sang "noc".
function HinhHang.CachChoTrenXe(soMon: number?, maLoai: string?, coThung: Vector3?): string
	local mon = MoHinhHang.CuaMon(soMon, maLoai)
	local mh = MoHinhHang.MO_HINH[mon.mh]
	local cach = if mh then mh.choTrenXe else "thung"
	if cach == "thung" and coThung then
		local a = { mon.co.X, mon.co.Y, mon.co.Z }
		local b = { coThung.X, coThung.Y, coThung.Z }
		table.sort(a)
		table.sort(b)
		for i = 1, 3 do
			if a[i] > b[i] * 1.05 then
				return "noc"
			end
		end
	end
	return cach
end

return HinhHang
