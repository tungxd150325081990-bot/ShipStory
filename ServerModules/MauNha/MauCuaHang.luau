--!strict
-- MauCuaHang (ModuleScript, ServerStorage/ServerModules/MauNha) — tầng 1 CỬA HÀNG MỞ của nhà ống (bước 5.6, #146, #147)
-- Dùng cho nhà có KieuTang1 = 2 (LoaiHang "NT_…" = quán vào được: chuyển sang MauNoiThat, 5.6 Phần 4). Thay "thân nhà" 1 khối bằng 5 khối để tầng 1 có 1 gian hàng sâu ~2 m nhìn thấy từ phố:
--   ThanTren (tầng 2 trở lên) · ThanSau (phần nhà sau gian hàng) · NenCuaHang (sàn gian) · 2 TruCua (cột 2 bên).
-- Gian hàng bày hàng theo LoaiHang (12 loại, phố nghề chọn ở ThayNhaKhu1), có đèn tuýp, quầy.
-- Cửa cuốn: dải cuộn tĩnh dưới hộp (Tag "CuaCuonDem", không sửa lúc chạy để giữ SLIM); 22:00–06:00 Client/PhoBanHang
--   tự tạo tấm cửa riêng trên máy người chơi rồi kéo xuống (trừ quán DemMo).
-- Khối "VaCham" vô hình lấp lòng gian (25/12): không đi bộ xuyên vào hàng bày / chủ quán; camera, tia dò bỏ qua.
-- Chỗ chủ quán / khách đứng: khối ẩn Tag "ChoNguoiCuaHang" (Attribute Vai = "Chu" / "Khach"); Client/PhoBanHang dựng người ở gần.
-- Toạ độ như MauNhaChung: mặt tiền z = −D/2 nhìn ra −Z; trong gian hàng z tăng dần vào trong. Đơn vị studs (1 stud = 0,28 m).

local CollectionService = game:GetService("CollectionService")

local CH = {}

CH.CAO_MO = 9.2 -- miệng gian hàng cao ≈ 2,6 m
CH.SAU = 7 -- gian hàng sâu 7 studs ≈ 2 m

CH.LOAI = { "TapHoa", "QuanAo", "GiayDep", "HoaQua", "DenLong", "DoBac", "DoDien", "QuanAn", "CaPhe", "BanhKeo", "VaiVoc", "GiaDung" }

local MAU_TUONG_TRONG = Color3.fromRGB(238, 234, 222)
local MAU_GO = Color3.fromRGB(112, 70, 40)
local MAU_KE = Color3.fromRGB(150, 110, 70)
local MAU_GHE = { Color3.fromRGB(40, 110, 200), Color3.fromRGB(210, 50, 50), Color3.fromRGB(240, 190, 40) } -- ghế nhựa
local MAU_HANG = { Color3.fromRGB(220, 70, 60), Color3.fromRGB(250, 200, 60), Color3.fromRGB(70, 150, 220), Color3.fromRGB(90, 180, 90), Color3.fromRGB(240, 240, 235), Color3.fromRGB(200, 120, 60), Color3.fromRGB(150, 80, 170) }
local MAU_BAT = { Color3.fromRGB(200, 60, 50), Color3.fromRGB(40, 110, 190), Color3.fromRGB(40, 140, 80), Color3.fromRGB(230, 140, 30), Color3.fromRGB(120, 60, 150) }

-- khối va chạm (thân nhà): cho tia dò, đổ bóng
local function thanKhoi(C: any, k: any, ten: string, cf: CFrame, size: Vector3, mau: Color3, vl: Enum.Material): BasePart
	local p = C.khoi(k, ten, cf, size, mau, vl)
	p.CanCollide = true
	p.CanQuery = true
	p.CastShadow = true
	return p
end

-- chỗ đứng của người (khối ẩn); nhìn theo hướng (dx, dz)
local function choNguoi(C: any, k: any, vai: string, x: number, z: number, nhinX: number, nhinZ: number, demMo: boolean)
	local viTri = Vector3.new(x, k.y0, z)
	local p = C.khoi(k, "ChoNguoi", CFrame.lookAt(viTri, viTri + Vector3.new(nhinX, 0, nhinZ)), Vector3.new(0.2, 0.2, 0.2), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	p.Transparency = 1
	p:SetAttribute("Vai", vai)
	p:SetAttribute("DemMo", demMo)
	CollectionService:AddTag(p, "ChoNguoiCuaHang")
end

-- ======= các món bày (toạ độ trong gian: x ngang, y tính từ sàn, d = sâu từ mặt tiền vào) =======
type Gian = { C: any, k: any, ow: number, sau: number }

-- y = đáy món (tính từ sàn); món xoay thì tính lại nửa chiều cao thật sau khi xoay
local function hop(g: Gian, ten: string, x: number, y: number, d: number, sx: number, sy: number, sz: number, mau: Color3, vl: Enum.Material?, loai: string?, xoay: CFrame?): BasePart
	local nuaCao = sy / 2
	if xoay then
		nuaCao = (math.abs(xoay.RightVector.Y) * sx + math.abs(xoay.UpVector.Y) * sy + math.abs(xoay.LookVector.Y) * sz) / 2
	end
	local cf = CFrame.new(x, g.k.y0 + y + nuaCao, g.k.zM + d)
	if xoay then
		cf *= xoay
	end
	return g.C.khoi(g.k, ten, cf, Vector3.new(sx, sy, sz), mau, vl or Enum.Material.SmoothPlastic, loai)
end

-- kệ sát tường sau: khung + 3 tầng hàng (mỗi tầng 2 khối màu)
local function keSau(g: Gian, mauHang: { Color3 })
	local w = g.ow * 0.8
	hop(g, "KeSau", 0, 0, g.sau - 0.7, w, 6.6, 1.2, MAU_KE, Enum.Material.Wood)
	for t = 0, 2 do
		-- mỗi tầng kệ 1 dải hàng (ít khối cho nhẹ máy)
		local mau = mauHang[g.k.ng:NextInteger(1, #mauHang)]
		hop(g, "HangKe", 0, 0.9 + t * 2, g.sau - 1.35, w - 0.4, 1.3, 0.3, mau)
	end
end

local function quay(g: Gian, ben: number): number
	local x = ben * (g.ow / 2 - 1.4)
	hop(g, "Quay", x, 0, g.sau - 3.4, 2.4, 3.2, 1.2, MAU_GO, Enum.Material.Wood)
	return x
end

local function gheNhua(g: Gian, x: number, d: number)
	hop(g, "GheNhua", x, 0, d, 1.1, 1.3, 1.1, g.C.chon(g.k, MAU_GHE), Enum.Material.Plastic)
end

-- ======= BIỂN HIỆU (#146 D4): chữ chung chung "loại hàng + tên chủ", KHÔNG tên / logo thương hiệu thật =======
-- Không có biển thuốc, bia rượu, nhà nghỉ, xổ số, vàng mã (các loại hàng ở đây đều an toàn nhãn Mild).
local TEN_HANG: { [string]: string } = {
	TapHoa = "TẠP HÓA", QuanAo = "THỜI TRANG", GiayDep = "GIÀY DÉP", HoaQua = "HOA QUẢ", DenLong = "ĐÈN LỒNG",
	DoBac = "ĐỒ BẠC", DoDien = "ĐIỆN MÁY", QuanAn = "CƠM PHỞ", CaPhe = "CÀ PHÊ", BanhKeo = "BÁNH KẸO",
	VaiVoc = "VẢI VÓC", GiaDung = "GIA DỤNG",
}
-- chỉ tên riêng 1 chữ kiểu "Tạp hóa Hương" (tránh trùng tên chuỗi cửa hàng thật)
local TEN_CHU = { "HƯƠNG", "LAN", "THU", "HÀ", "TUẤN", "HẢI", "MAI", "THẮNG", "NGA", "TÂM", "HÙNG", "YẾN", "DŨNG", "HẠNH", "BÌNH", "LINH" }
local MAU_BIEN = {
	{ Color3.fromRGB(200, 40, 40), Color3.fromRGB(255, 240, 120) }, -- đỏ chữ vàng
	{ Color3.fromRGB(30, 80, 170), Color3.fromRGB(255, 255, 255) }, -- xanh dương chữ trắng
	{ Color3.fromRGB(245, 240, 230), Color3.fromRGB(200, 30, 30) }, -- trắng chữ đỏ
	{ Color3.fromRGB(250, 205, 40), Color3.fromRGB(180, 20, 20) }, -- vàng chữ đỏ
	{ Color3.fromRGB(30, 120, 70), Color3.fromRGB(255, 255, 255) }, -- xanh lá chữ trắng
}
CH.TI_LE_BIEN = 0.45 -- ~45% cửa hàng có biển (≈ 1/3 nhà mặt phố)
CH.TI_LE_NEON = 0.12 -- trong số đó ~12% biển Neon (sáng cả đêm)

local function bienHieu(C: any, k: any, loai: string, ow: number, yMo: number)
	-- ngẫu nhiên riêng theo mã nhà (không làm lệch hàng bày / chỗ người đã có)
	-- (hạt từ kích thước nhà + vị trí gian: cố định, dựng lại ra y hệt)
	local ng = Random.new(math.floor((k.W * 1000 + k.D * 10 + k.H) % 100000) + (if k.ox then math.floor(k.ox * 7) else 0))
	if ng:NextNumber() >= CH.TI_LE_BIEN then
		return
	end
	local rong = ow - 3.2 -- chừa chỗ biển số nhà ở mép
	if rong < 4 then
		return
	end
	local cap = MAU_BIEN[ng:NextInteger(1, #MAU_BIEN)]
	local neon = ng:NextNumber() < CH.TI_LE_NEON
	local cao = 1.3
	local p = C.tam(k, "BienHieu", 0, yMo + 0.55, rong, cao, 0.25, cap[1], if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, 0.3)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = if neon then 0 else 1
	local chu = Instance.new("TextLabel")
	chu.BackgroundTransparency = 1
	chu.Size = UDim2.fromScale(0.94, 0.8)
	chu.Position = UDim2.fromScale(0.03, 0.1)
	chu.TextScaled = true
	chu.TextColor3 = cap[2]
	chu.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
	chu.Text = (TEN_HANG[loai] or "TẠP HÓA") .. " " .. TEN_CHU[ng:NextInteger(1, #TEN_CHU)]
	chu.Parent = gui
	gui.Parent = p
end

local BAY: { [string]: (Gian) -> () } = {}

BAY.TapHoa = function(g)
	keSau(g, MAU_HANG)
	-- két nước xếp chồng 2 bên cửa
	for _, ben in { -1, 1 } do
		hop(g, "KetNuoc", ben * (g.ow / 2 - 1.1), 0, 1.2, 1.8, 2.4, 1.6, g.C.chon(g.k, MAU_HANG))
	end
end

BAY.QuanAo = function(g)
	keSau(g, MAU_HANG)
	local w = math.min(g.ow * 0.6, 6)
	hop(g, "GiaTreo", 0, 5.2, 2.2, w, 0.15, 0.15, Color3.fromRGB(60, 60, 64), Enum.Material.Metal)
	local so = math.clamp(math.floor(w / 1.3), 2, 4)
	for i = 1, so do
		hop(g, "Ao", -w / 2 + w * (i - 0.5) / so, 2.6, 2.2, w / so - 0.25, 2.6, 0.25, g.C.chon(g.k, MAU_HANG), Enum.Material.Fabric)
	end
end

BAY.GiayDep = function(g)
	keSau(g, { Color3.fromRGB(40, 40, 44), Color3.fromRGB(240, 240, 235), Color3.fromRGB(150, 90, 50), Color3.fromRGB(200, 60, 60) })
	local w = math.min(g.ow * 0.7, 7)
	hop(g, "BucGiay", 0, 0, 1.4, w, 1.6, 1.8, MAU_KE, Enum.Material.Wood, "Wedge") -- bục dốc, cao dần vào trong
	local so = math.clamp(math.floor(w / 1.4), 2, 4)
	for i = 1, so do
		hop(g, "DoiGiay", -w / 2 + w * (i - 0.5) / so, 1.6, 1.6, 0.9, 0.5, 1.2, g.C.chon(g.k, { Color3.fromRGB(40, 40, 44), Color3.fromRGB(240, 240, 235), Color3.fromRGB(200, 60, 60), Color3.fromRGB(60, 110, 200) }))
	end
end

BAY.HoaQua = function(g)
	local qua = { Color3.fromRGB(240, 170, 40), Color3.fromRGB(220, 50, 40), Color3.fromRGB(120, 190, 60), Color3.fromRGB(250, 220, 70) }
	for _, ben in { -1, 1 } do
		local x = ben * (g.ow / 4)
		hop(g, "SapQua", x, 0, 1.6, g.ow / 2 - 0.8, 2.2, 2.2, MAU_KE, Enum.Material.WoodPlanks, "Wedge")
		for i = -1, 1 do
			hop(g, "Qua", x + i * 0.9, 2.2, 1.9, 1.1, 1.1, 1.1, g.C.chon(g.k, qua), Enum.Material.SmoothPlastic, "Ball")
		end
	end
	quay(g, 1)
end

BAY.DenLong = function(g)
	keSau(g, MAU_HANG)
	local so = math.clamp(math.floor(g.ow / 1.8), 2, 5)
	for i = 1, so do
		local x = -g.ow / 2 + g.ow * (i - 0.5) / so
		hop(g, "DenLong", x, CH.CAO_MO - 2.4, 0.9, 1.3, 1.6, 1.3, g.C.chon(g.k, { Color3.fromRGB(220, 40, 40), Color3.fromRGB(250, 190, 40), Color3.fromRGB(230, 90, 40) }), Enum.Material.Fabric, "Cylinder", CFrame.Angles(0, 0, math.rad(90)))
	end
end

BAY.DoBac = function(g)
	local w = math.min(g.ow * 0.7, 6)
	hop(g, "TuKinh", 0, 0, 2.2, w, 3.2, 1.4, Color3.fromRGB(70, 60, 50), Enum.Material.Wood)
	hop(g, "MatKinh", 0, 3.2, 2.2, w, 0.9, 1.4, Color3.fromRGB(190, 215, 225), Enum.Material.Glass).Transparency = 0.5
	for i = 1, 3 do
		hop(g, "DoBac", -w / 2 + w * (i - 0.5) / 3, 3.2, 2.2, 0.7, 0.35, 0.7, Color3.fromRGB(215, 218, 224), Enum.Material.Metal, "Cylinder", CFrame.Angles(0, 0, math.rad(90)))
	end
	keSau(g, { Color3.fromRGB(215, 218, 224), Color3.fromRGB(70, 60, 50) })
end

BAY.DoDien = function(g)
	keSau(g, { Color3.fromRGB(240, 240, 235), Color3.fromRGB(70, 150, 220), Color3.fromRGB(60, 60, 64) })
	for _, ben in { -1, 1 } do
		local x = ben * (g.ow / 2 - 1.3)
		hop(g, "ChanQuat", x, 0, 1.6, 0.25, 3.6, 0.25, Color3.fromRGB(60, 60, 64), Enum.Material.Metal)
		hop(g, "CanhQuat", x, 3.6, 1.6, 0.3, 1.8, 1.8, Color3.fromRGB(240, 240, 235), Enum.Material.SmoothPlastic, "Cylinder", CFrame.Angles(0, math.rad(90), 0))
	end
end

BAY.QuanAn = function(g)
	-- bếp + nồi nước dùng sát cửa, bàn ghế nhựa thấp trong gian
	local xb = -(g.ow / 2 - 1.5)
	hop(g, "Bep", xb, 0, 1.3, 2.6, 2.8, 1.8, Color3.fromRGB(170, 172, 176), Enum.Material.Metal)
	hop(g, "Noi", xb, 2.8, 1.3, 1.6, 1.6, 1.6, Color3.fromRGB(200, 202, 206), Enum.Material.Metal, "Cylinder", CFrame.Angles(0, 0, math.rad(90)))
	local xt = g.ow / 6
	hop(g, "BanThap", xt, 0, 3.6, 2.4, 1.9, 1.8, g.C.chon(g.k, { Color3.fromRGB(40, 110, 200), Color3.fromRGB(230, 230, 225) }), Enum.Material.Plastic)
	gheNhua(g, xt - 1.8, 3.6)
	gheNhua(g, xt + 1.8, 3.6)
end

BAY.CaPhe = function(g)
	quay(g, -1)
	local xt = g.ow / 6
	hop(g, "BanThap", xt, 0, 2.6, 1.8, 1.6, 1.8, Color3.fromRGB(120, 82, 52), Enum.Material.Wood)
	gheNhua(g, xt - 1.6, 2.6)
	gheNhua(g, xt + 1.6, 2.6)
	hop(g, "BangMenu", -(g.ow / 2 - 1.0), 0, 0.6, 1.4, 3.0, 0.2, Color3.fromRGB(40, 44, 40), Enum.Material.SmoothPlastic)
end

BAY.BanhKeo = function(g)
	keSau(g, MAU_HANG)
	local w = math.min(g.ow * 0.6, 6)
	hop(g, "BanBay", 0, 0, 1.6, w, 2.6, 1.6, MAU_KE, Enum.Material.Wood)
	for i = 1, 3 do
		hop(g, "LoKeo", -w / 2 + w * (i - 0.5) / 3, 2.6, 1.6, 1.3, 1.0, 1.0, g.C.chon(g.k, MAU_HANG), Enum.Material.Glass, "Cylinder", CFrame.Angles(0, 0, math.rad(90)))
	end
end

BAY.VaiVoc = function(g)
	local w = g.ow * 0.8
	hop(g, "KeSau", 0, 0, g.sau - 0.7, w, 6.6, 1.2, MAU_KE, Enum.Material.Wood)
	for t = 0, 2 do
		hop(g, "CuonVai", -w / 4, 0.7 + t * 2, g.sau - 1.4, w / 2 - 0.3, 1.2, 1.2, g.C.chon(g.k, MAU_HANG), Enum.Material.Fabric, "Cylinder")
		hop(g, "CuonVai", w / 4, 0.7 + t * 2, g.sau - 1.4, w / 2 - 0.3, 1.2, 1.2, g.C.chon(g.k, MAU_HANG), Enum.Material.Fabric, "Cylinder")
	end
	hop(g, "ChongVai", 0, 0, 1.6, math.min(g.ow * 0.5, 5), 2.2, 1.6, g.C.chon(g.k, MAU_HANG), Enum.Material.Fabric)
end

BAY.GiaDung = function(g)
	keSau(g, { Color3.fromRGB(200, 202, 206), Color3.fromRGB(190, 150, 70) })
	for _, ben in { -1, 1 } do
		local x = ben * (g.ow / 2 - 1.4)
		for t = 0, 2 do
			hop(g, "ChauMam", x, t * 0.8, 1.4, 0.8, 2.2 - t * 0.4, 2.2 - t * 0.4, g.C.chon(g.k, { Color3.fromRGB(200, 202, 206), Color3.fromRGB(190, 150, 70) }), Enum.Material.Metal, "Cylinder", CFrame.Angles(0, 0, math.rad(90)))
		end
	end
end

-- Dựng thân nhà có gian hàng + bày hàng + cửa cuốn đêm + chỗ người. coBat: bạt che nắng thả từ mép ban công tầng 2.
-- 5.6 Phần 4 (#146 D3): quán / cửa hàng vào được (LoaiHang "NT_…") dựng bằng MauNoiThat.
-- File này được nạp từ BẢN SAO (không có thư mục cha) nên tìm MauNoiThat theo đường dẫn đầy đủ; nạp lại khi PhienBan đổi.
local noiThatNap: { m: any, ban: any }? = nil
local function noiThat(): any
	local nguon = game:GetService("ServerStorage"):WaitForChild("ServerModules"):WaitForChild("MauNha"):WaitForChild("MauNoiThat") :: ModuleScript
	local ban = nguon:GetAttribute("PhienBan")
	local n = noiThatNap
	if not n or n.ban ~= ban then
		n = { m = require(nguon:Clone()), ban = ban }
		noiThatNap = n
	end
	return (n :: any).m
end

function CH.dung(C: any, k: any, loai: string, demMo: boolean, coBat: boolean)
	if string.sub(loai, 1, 3) == "NT_" then
		noiThat().dung(C, k, loai)
		return
	end
	local sau = math.clamp(k.D * 0.4, 4, CH.SAU)
	local caoMo = math.min(CH.CAO_MO, k.h - 2.6)
	local tru = math.clamp(k.W * 0.08, 0.6, 1.5)
	local ow = math.max(2, k.W - 2 * tru)
	local yMo = k.y0 + caoMo -- trần gian hàng
	local day = -k.H / 2
	-- thân nhà chia khối (đều va chạm + cho tia dò như thân cũ)
	thanKhoi(C, k, "ThanTren", CFrame.new(0, (yMo + k.H / 2) / 2, 0), Vector3.new(k.W, k.H / 2 - yMo, k.D), k.son, Enum.Material.Plaster)
	thanKhoi(C, k, "ThanSau", CFrame.new(0, (day + yMo) / 2, (k.zM + sau + k.D / 2) / 2), Vector3.new(k.W, yMo - day, k.D / 2 - k.zM - sau), MAU_TUONG_TRONG, Enum.Material.Plaster)
	thanKhoi(C, k, "NenCuaHang", CFrame.new(0, (day + k.y0) / 2, k.zM + sau / 2), Vector3.new(k.W, k.y0 - day, sau), Color3.fromRGB(214, 206, 192), Enum.Material.CeramicTiles)
	for _, ben in { -1, 1 } do
		thanKhoi(C, k, "TruCua", CFrame.new(ben * (k.W / 2 - tru / 2), (k.y0 + yMo) / 2, k.zM + sau / 2), Vector3.new(tru, caoMo, sau), k.son, Enum.Material.Plaster)
	end
	-- Khối chắn vô hình lấp lòng gian hàng (25/12, anh: "sao vẫn bị đi xuyên vào thế này"): hàng bày, quầy và chủ quán
	-- (người dựng ở Client/PhoBanHang) đều không va chạm nên trước đây đi bộ xuyên vào được. Khối nằm giữa 2 cột, từ ngay sau
	-- mép cửa tới tường sau. CanCollide bật để chặn người; CanQuery tắt để camera và tia dò chỗ đứng bỏ qua (giống trà đá, #141).
	local chan = C.khoi(k, "VaCham", CFrame.new(0, (k.y0 + yMo) / 2, k.zM + 0.2 + (sau - 0.2) / 2), Vector3.new(ow, caoMo, sau - 0.2), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	chan.Transparency = 1
	chan.CanCollide = true
	-- đèn tuýp trần
	C.khoi(k, "DenTuyp", CFrame.new(0, yMo - 0.12, k.zM + sau * 0.55), Vector3.new(ow * 0.6, 0.15, 0.25), Color3.fromRGB(245, 250, 255), Enum.Material.Neon)
	-- bày hàng
	local g: Gian = { C = C, k = k, ow = ow, sau = sau }
	local bay = BAY[loai] or BAY.TapHoa
	bay(g)
	-- cửa cuốn: ban ngày cuộn gọn dưới hộp cuốn (Client/PhoBanHang kéo xuống ban đêm)
	C.khoi(k, "HopCuon", CFrame.new(0, yMo + 0.25, k.zM - 0.02 - 0.175), Vector3.new(ow + 0.4, 0.5, 0.35), Color3.fromRGB(110, 112, 116), Enum.Material.Metal)
	bienHieu(C, k, loai, ow, yMo)
	if not demMo then
		local cc = C.khoi(k, "CuaCuon", CFrame.new(0, yMo - 0.2, k.zM - 0.02 - 0.075), Vector3.new(ow, 0.4, 0.15), C.chon(k, { Color3.fromRGB(150, 156, 160), Color3.fromRGB(96, 120, 150), Color3.fromRGB(120, 140, 120) }), Enum.Material.Metal)
		cc:SetAttribute("CaoDay", caoMo)
		CollectionService:AddTag(cc, "CuaCuonDem")
	end
	-- bạt che nắng thả xiên từ mép ban công tầng 2 xuống (ban công nhô 2,6 studs)
	if coBat then
		local y1, y2 = k.y0 + k.h, k.y0 + k.h - 1.6
		local z1, z2 = k.zM - 2.6, k.zM - 3.3
		local tam = Vector3.new(0, (y1 + y2) / 2, (z1 + z2) / 2)
		local dai = (Vector3.new(0, y1, z1) - Vector3.new(0, y2, z2)).Magnitude
		local cf = CFrame.lookAt(tam, tam + Vector3.new(0, y1 - y2, z1 - z2)) -- trục −Z dọc theo bạt
		C.khoi(k, "BatChe", cf, Vector3.new(k.W - 0.6, 0.12, dai), C.chon(k, MAU_BAT), Enum.Material.Fabric)
	end
	-- chủ quán đứng sau quầy / trong gian, nhìn ra phố; 0–2 khách xem hàng
	local ben = if k.ng:NextNumber() < 0.5 then -1 else 1
	choNguoi(C, k, "Chu", ben * math.max(0, ow / 2 - 1.6), k.zM + sau - 2.2, 0, -1, demMo)
	local soKhach = k.ng:NextInteger(0, 2)
	for i = 1, soKhach do
		local x = (if i == 1 then -ben else ben) * math.max(0, ow / 2 - 2.2) * k.ng:NextNumber(0.2, 0.9)
		choNguoi(C, k, "Khach", x, k.zM + k.ng:NextNumber(0.4, 1.4), k.ng:NextNumber(-0.4, 0.4), 1, demMo)
	end
end

return CH
