--!strict
-- GiaoTanCua (ModuleScript, StarterPlayerScripts/Client) — bước 3.8 phần 1 (#98) + phần 2 (#100): lấy / giao hàng như ngoài đời
--   • #100 nhà tập thể: ~10% đơn giao lên phòng trên tầng — vòng xanh "⬆️ Cầu thang" ở chân cầu thang, vòng sáng trước
--     cửa phòng có nhãn "🚪 P.304 · Tầng 3" (nhìn xuyên tường); phải đứng đúng tầng, sát đúng cửa mới hiện nút gọi cửa.
--   • Tới nơi: xuống xe (xe dựng chân chống), đi bộ tới VÒNG SÁNG trước cửa quán / cửa nhà khách.
--   • Đứng trong vòng: giữ nút "📦 Lấy hàng" / "🔔 Gọi cửa" 0,5 giây (máy tính: giữ E, tay cầm: giữ X).
--   • Server kiểm tra lại (đã xuống xe, đứng đúng chỗ, thời gian hợp lý) rồi mới cho lấy / giao.
--   • Chủ quán ĐỨNG SẴN trước cửa, ôm hộp hàng chờ shipper (hiện khi còn cách quán ~55 m). Lấy hàng: hộp chuyển
--     sang tay mình, chủ quán nói 1 câu rồi đi vào. Giao hàng: shipper sắp tới (~33 m) thì khách đã ra ĐỨNG CHỜ
--     trước cửa (như ngoài đời shipper gọi điện báo); gọi cửa xong khách nói câu cảm ơn rồi vào.
--     Người khối thô, chỉ người chơi đó thấy; mô hình đẹp làm ở Giai đoạn 5.
-- Chỉ hiển thị trên máy người chơi; hàng trên tay do server gắn (mọi người cùng thấy).
-- Sửa 19/12 (#152): câu nói của chủ quán / khách hiện bằng bong bóng chung Client/BongThoai.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local DonVi = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DonVi") :: ModuleScript) :: any
local CauThoai = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CauThoai") :: ModuleScript) :: any -- 5.1

local nguoiChoi = Players.LocalPlayer

type NgCanh = {
	gui: ScreenGui,
	layDon: () -> any, -- đơn đang có (bảng Don của LaiThuXe) hoặc nil
	dangLai: () -> boolean, -- đang ngồi trên xe?
	guiYeuCau: (lenh: string, id: string) -> (), -- gửi "LayHang" / "GiaoHang" lên server
}

local GiaoTanCua = {}
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any -- #129: nút / phím E dùng chung
GiaoTanCua.kcCua = math.huge -- studs từ người chơi tới chỗ đứng trước cửa (LaiThuXe đọc để ghi lên thẻ đơn)

local BAN_KINH_NUT = 10 -- studs ≈ 2,8 m: đứng trong tầm này thì hiện nút (server cho tới 14 studs, trừ hao trễ mạng)
-- 3.8 phần 2 (#100): phòng trên tầng nhà tập thể — phòng cạnh nhau cách 11 studs nên phải đứng sát đúng cửa
local BAN_KINH_NUT_PHONG = 4.5 -- server cho tới 6 studs
local TANG_TU, TANG_DEN = 1.5, 5 -- studs: HumanoidRootPart cao hơn mặt sàn hành lang trong khoảng này = đúng tầng (server 1–5,5)
local MAU_CAU_THANG = Color3.fromRGB(70, 190, 255)
local GIU_GIAY = 0.5
local MAU_QUAN = Color3.fromRGB(255, 150, 40)
local MAU_NHA = Color3.fromRGB(60, 220, 120)

local nc: NgCanh? = nil
local ui: { [string]: any } = {}
local choServerDen = 0 -- vừa gửi yêu cầu: chờ server trả lời
local giu = { phien = 0, dang = false }

-- ===================== VÒNG SÁNG TRƯỚC CỬA =====================
local vong: BasePart? = nil
local vongDich: Vector2? = nil
local vongCoMat = false -- đã dò được mặt đất (StreamingEnabled: chỗ xa có thể chưa tải)

local thamSoDo = RaycastParams.new()
thamSoDo.FilterType = Enum.RaycastFilterType.Exclude
thamSoDo.RespectCanCollide = true -- bỏ qua biển hiệu, mái hiên… không va chạm
local function doMatDat(x: number, z: number): (number, boolean)
	local bo: { Instance } = {}
	if nguoiChoi.Character then
		table.insert(bo, nguoiChoi.Character)
	end
	if vong then
		table.insert(bo, vong)
	end
	local xeDo = workspace:FindFirstChild("XeDo")
	if xeDo then
		table.insert(bo, xeDo)
	end
	thamSoDo.FilterDescendantsInstances = bo
	-- Khu 1 phẳng (vỉa hè y = 4, #53): dò từ ngang đầu người xuống để không chạm mái nhà / tán cây phía trên
	local kq = workspace:Raycast(Vector3.new(x, 14, z), Vector3.new(0, -30, 0), thamSoDo)
	if kq then
		return kq.Position.Y, true
	end
	return 4, false -- vỉa hè Khu 1 ở y = 4 (#53)
end

local function datVong(dich: Vector2, mau: Color3, yCo: number?)
	local v = vong
	if not v then
		local p = Instance.new("Part")
		p.Name = "VongSangCua"
		p.Shape = Enum.PartType.Cylinder
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Transparency = 0.45
		p.Parent = workspace
		vong = p
		v = p
	end
	local vv = v :: BasePart
	vv.Color = mau
	local y, coMat = doMatDat(dich.X, dich.Y)
	if yCo then -- phòng trên tầng: server gửi sẵn mặt sàn hành lang
		y, coMat = yCo, true
	end
	vongCoMat = coMat
	-- trụ nằm ngang trục X → xoay 90° quanh Z cho mặt tròn quay lên trời
	vv.CFrame = CFrame.new(dich.X, y + 0.08, dich.Y) * CFrame.Angles(0, 0, math.rad(90))
	vongDich = dich
end

-- nhãn "🚪 P.304 · Tầng 3" trên vòng sáng (phòng trên tầng)
local function datNhanPhong(chu: string?)
	local v = vong
	if not v then
		return
	end
	local nhan = v:FindFirstChild("NhanPhong") :: BillboardGui?
	if not chu then
		if nhan then
			nhan.Enabled = false
		end
		return
	end
	if not nhan then
		local bb = Instance.new("BillboardGui")
		bb.Name = "NhanPhong"
		bb.AlwaysOnTop = true
		bb.LightInfluence = 0
		bb.MaxDistance = 160
		bb.Size = UDim2.fromOffset(150, 30)
		bb.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
		local chuNhan = Instance.new("TextLabel")
		chuNhan.Name = "Chu"
		chuNhan.Size = UDim2.fromScale(1, 1)
		chuNhan.BackgroundColor3 = Color3.fromRGB(30, 110, 60)
		chuNhan.BackgroundTransparency = 0.1
		chuNhan.TextColor3 = Color3.new(1, 1, 1)
		chuNhan.Font = Enum.Font.GothamBold
		chuNhan.TextSize = 15
		chuNhan.Parent = bb
		local bo = Instance.new("UICorner")
		bo.CornerRadius = UDim.new(0, 8)
		bo.Parent = chuNhan
		bb.Parent = v
		nhan = bb
	end
	local bb = nhan :: BillboardGui
	bb.Enabled = true
	local chuNhan = bb:FindFirstChild("Chu") :: TextLabel?
	if chuNhan and chuNhan.Text ~= chu then
		chuNhan.Text = chu
	end
end

local function anVong()
	if vong then
		vong:Destroy()
		vong = nil
	end
	vongDich = nil
end

-- vòng xanh nhỏ ở chân cầu thang: hiện khi phải giao lên tầng mà mình còn ở dưới
local vongThang: BasePart? = nil
local thangDich: Vector2? = nil
local function datVongThang(chan: Vector2?)
	if not chan then
		if vongThang then
			vongThang:Destroy()
			vongThang = nil
		end
		thangDich = nil
		return
	end
	local v = vongThang
	if not v then
		local p = Instance.new("Part")
		p.Name = "VongCauThang"
		p.Shape = Enum.PartType.Cylinder
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = MAU_CAU_THANG
		p.Transparency = 0.45
		p.Size = Vector3.new(0.12, 4.5, 4.5)
		local bb = Instance.new("BillboardGui")
		bb.AlwaysOnTop = true
		bb.LightInfluence = 0
		bb.MaxDistance = 120
		bb.Size = UDim2.fromOffset(120, 26)
		bb.StudsOffsetWorldSpace = Vector3.new(0, 4.5, 0)
		local chu = Instance.new("TextLabel")
		chu.Size = UDim2.fromScale(1, 1)
		chu.BackgroundColor3 = Color3.fromRGB(20, 90, 140)
		chu.BackgroundTransparency = 0.1
		chu.TextColor3 = Color3.new(1, 1, 1)
		chu.Font = Enum.Font.GothamBold
		chu.TextSize = 14
		chu.Text = "⬆️ Cầu thang"
		chu.Parent = bb
		local bo = Instance.new("UICorner")
		bo.CornerRadius = UDim.new(0, 8)
		bo.Parent = chu
		bb.Parent = p
		p.Parent = workspace
		vongThang = p
		v = p
	end
	local vv = v :: BasePart
	if thangDich ~= chan then -- chỉ dò mặt đất khi đổi chỗ (không dò mỗi khung hình)
		thangDich = chan
		local y = doMatDat(chan.X, chan.Y)
		vv.CFrame = CFrame.new(chan.X, y + 0.08, chan.Y) * CFrame.Angles(0, 0, math.rad(90))
	end
end

-- ===================== CẢNH NGẮN: CHỦ QUÁN / KHÁCH RA CỬA =====================
local CAU_QUAN: { string } = CauThoai.CHU_QUAN.DuaHang -- 5.1: sửa câu ở Shared/CauThoai
local CAU_KHACH: { string } = CauThoai.KHACH.RaCua
local MAU_AO = { Color3.fromRGB(200, 70, 60), Color3.fromRGB(60, 110, 200), Color3.fromRGB(240, 200, 70), Color3.fromRGB(90, 160, 90), Color3.fromRGB(230, 230, 230) }
-- hộp hàng theo loại (giống hộp trên tay shipper do server gắn)
local HinhHang = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("HinhHang") :: ModuleScript) :: any
local MAU_CHU_QUAN = Color3.fromRGB(232, 120, 20)
local TAM_CHO_SAN = 200 -- studs ≈ 55 m: chủ quán ra đứng chờ khi shipper còn cách quán chừng này

-- Sửa 19/12 (#152): lời chủ quán đưa hàng / khách nhận hàng dùng bong bóng chung Client/BongThoai (vẽ trên các bảng
-- thường, tự né thông báo / nút đang hiện), không còn BillboardGui gắn vào người.
local BongThoai = require(script.Parent:WaitForChild("BongThoai") :: ModuleScript) :: any
local bongGiao: any = nil
local function noiCau(m: Model, cau: string)
	local dau = m:FindFirstChild("Dau") :: BasePart?
	if not dau then
		return
	end
	if not bongGiao then
		bongGiao = BongThoai.Tao("BongThoaiGiaoHang", 220)
		bongGiao.xa = 80
	end
	BongThoai.Noi(bongGiao, dau, nil, cau, 0) -- tắt khi người đó đi vào (khối người bị xoá)
end

-- người khối thô; maLoaiHop ~= nil: 2 tay ôm hộp hàng trước ngực (chủ quán chờ shipper)
local function taoNguoi(viTri: Vector3, nhinVe: Vector3, cau: string?, mauAo: Color3, maLoaiHop: string?, soMon: number?, icon: string?): Model
	local m = Instance.new("Model")
	m.Name = "CanhGiaoHang"
	local goc = CFrame.lookAt(viTri, Vector3.new(nhinVe.X, viTri.Y, nhinVe.Z))
	local function khoi(ten: string, co: Vector3, cf: CFrame, mau: Color3): Part
		local p = Instance.new("Part")
		p.Name = ten
		p.Size = co
		p.CFrame = cf
		p.Color = mau
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.Parent = m
		return p
	end
	local da = Color3.fromRGB(234, 190, 150)
	local quan = Color3.fromRGB(50, 56, 70)
	khoi("ChanTrai", Vector3.new(0.9, 2, 0.9), goc * CFrame.new(-0.5, 1, 0), quan)
	khoi("ChanPhai", Vector3.new(0.9, 2, 0.9), goc * CFrame.new(0.5, 1, 0), quan)
	khoi("Than", Vector3.new(2, 2, 1), goc * CFrame.new(0, 3, 0), mauAo)
	if maLoaiHop then
		-- 2 tay đưa ra trước ôm hộp hàng
		khoi("TayTrai", Vector3.new(0.9, 0.9, 2), goc * CFrame.new(-1.2, 3.4, -0.6), mauAo)
		khoi("TayPhai", Vector3.new(0.9, 0.9, 2), goc * CFrame.new(1.2, 3.4, -0.6), mauAo)
		-- #105: hộp đúng cỡ / màu món, dán biểu tượng món (Shared/HinhHang)
		local hop = HinhHang.TaoHop(soMon, maLoaiHop, icon)
		hop.Name = "HopHang"
		hop.Anchored = true
		hop.CFrame = goc * CFrame.new(0, 3.4, -1.2 - hop.Size.Z / 2)
		hop.Parent = m
	else
		khoi("TayTrai", Vector3.new(0.9, 2, 0.9), goc * CFrame.new(-1.45, 3, 0), mauAo)
		-- tay phải đưa ra phía trước (nhận hàng)
		khoi("TayPhai", Vector3.new(0.9, 0.9, 2), goc * CFrame.new(1.45, 3.4, -0.6), mauAo)
	end
	khoi("Dau", Vector3.new(1.3, 1.3, 1.3), goc * CFrame.new(0, 4.65, 0), da)
	if cau then
		noiCau(m, cau)
	end
	m.Parent = workspace
	return m
end

-- chỗ người đứng: điểm "trong" server gửi (ngoài tường ~0,4 m), nhưng luôn cách tường ≥ 1,3 studs
-- (điểm quán nằm sát tường thì người đứng ngay mép vòng sáng, không lọt vào trong nhà)
local function choDungNguoi(cua: Vector2, trong: Vector2, yCo: number?): (Vector3, Vector3)
	local y = if yCo then yCo else doMatDat(cua.X, cua.Y)
	local huong = trong - cua
	if huong.Magnitude < 0.1 then
		return Vector3.new(cua.X, y, cua.Y + 2), Vector3.new(cua.X, y, cua.Y)
	end
	local xa = huong.Magnitude -- server đã tính chỗ đứng ngoài tường; ở đây chỉ chặn thêm nếu vẫn sát tường
	huong = huong.Unit
	local kq = workspace:Raycast(Vector3.new(cua.X, y + 3, cua.Y), Vector3.new(huong.X, 0, huong.Y) * 8, thamSoDo)
	if kq then
		xa = math.clamp(math.min(xa, kq.Distance - 1.3), 0.6, 3.2)
	end
	local p = cua + huong * xa
	return Vector3.new(p.X, y, p.Y), Vector3.new(cua.X, y, cua.Y)
end

-- chủ quán đứng chờ sẵn với hộp hàng (mỗi đơn 1 người, chỉ khi đang ở bước "tới quán")
local choSan: { m: Model?, donId: string? } = { m = nil, donId = nil }
local function boChoSan()
	if choSan.m then
		choSan.m:Destroy()
	end
	choSan.m, choSan.donId = nil, nil
end
local function capNhatChoSan(d: any, kc: number)
	local can = d ~= nil and d.trangThai == "toiQuan" and d.trongQuan ~= nil and kc < TAM_CHO_SAN
	if not can then
		if choSan.m then
			boChoSan()
		end
		return
	end
	if choSan.m and choSan.m.Parent and choSan.donId == d.id then
		return
	end
	boChoSan()
	local cho, nhin = choDungNguoi(d.cuaQuan, d.trongQuan)
	-- mang trả hàng (#103): chủ quán ra đứng chờ nhận lại, tay không
	choSan.m = taoNguoi(cho, nhin, nil, MAU_CHU_QUAN, if d.traHang then nil else (d.maLoai or "A"), d.soMon, d.iconMon)
	choSan.donId = d.id
end

-- khách đứng chờ trước cửa khi shipper sắp tới; server xác nhận giao xong thì nói câu cảm ơn
local TAM_KHACH_CHO = 120 -- studs ≈ 33 m
local khachRa: { m: Model?, donId: string? } = { m = nil, donId = nil }
local function boKhachRa()
	if khachRa.m then
		khachRa.m:Destroy()
	end
	khachRa.m, khachRa.donId = nil, nil
end
local function khachMoCua(d: any)
	if khachRa.m and khachRa.m.Parent and khachRa.donId == d.id then
		return -- đã đứng chờ sẵn
	end
	boKhachRa()
	local cho, nhin = choDungNguoi(d.cuaNha, d.trongNha, d.yNha)
	local m = taoNguoi(cho, nhin, nil, MAU_AO[math.random(1, #MAU_AO)], nil)
	khachRa.m, khachRa.donId = m, d.id
end
-- mỗi khung hình: đang đi giao và còn cách cửa ≤ ~33 m thì khách ra đứng chờ; đơn hủy / xong thì vào
local function capNhatKhachCho(d: any, kc: number)
	-- 3.10 (#103): khách chỉ ra khi server báo "KhachCho" (app đã gọi báo khách, không bị bom)
	if d and d.trangThai == "diGiao" and d.cuaNha and d.khachRa and kc < TAM_KHACH_CHO then
		khachMoCua(d)
	elseif khachRa.m then
		boKhachRa()
	end
end

-- loai = "quan" (vừa lấy hàng) / "nha" (vừa giao xong); gọi khi server đã xác nhận
function GiaoTanCua.Canh(d: any, loai: string, cauRieng: string?)
	if loai == "nha" and khachRa.m and khachRa.donId == d.id then
		local m = khachRa.m :: Model
		khachRa.m, khachRa.donId = nil, nil
		noiCau(m, CAU_KHACH[math.random(1, #CAU_KHACH)])
		task.delay(3, function()
			m:Destroy()
		end)
		return
	end
	local laQuan = loai == "quan"
	if laQuan and choSan.m and choSan.donId == d.id then
		-- chủ quán đang đứng chờ: trao hộp (hộp rời tay chủ quán; server gắn hộp lên tay shipper), nói 1 câu rồi đi vào
		local m = choSan.m :: Model
		choSan.m, choSan.donId = nil, nil
		local hop = m:FindFirstChild("HopHang")
		if hop then
			hop:Destroy()
		end
		noiCau(m, cauRieng or CAU_QUAN[math.random(1, #CAU_QUAN)])
		task.delay(3, function()
			m:Destroy()
		end)
		return
	end
	local trong: Vector2? = if laQuan then d.trongQuan else d.trongNha
	local cua: Vector2? = if laQuan then d.cuaQuan else d.cuaNha
	if not trong or not cua then
		return
	end
	local cau = cauRieng or (if laQuan then CAU_QUAN[math.random(1, #CAU_QUAN)] else CAU_KHACH[math.random(1, #CAU_KHACH)])
	local mau = if laQuan then MAU_CHU_QUAN else MAU_AO[math.random(1, #MAU_AO)]
	local cho, nhin = choDungNguoi(cua, trong, if laQuan then nil else d.yNha)
	local m = taoNguoi(cho, nhin, cau, mau)
	task.delay(2.2, function()
		m:Destroy()
	end)
end

-- server từ chối (vd đứng chưa đúng chỗ): cho bấm lại ngay
function GiaoTanCua.Loi()
	choServerDen = 0 -- khách vẫn đứng chờ, cho gọi lại
end

-- ===================== NÚT GIỮ =====================
local function thaGiu()
	giu.phien += 1
	giu.dang = false
	if ui.thanh then
		ui.thanh.Size = UDim2.fromScale(0, 1)
	end
end

local function lamHanhDong()
	local c = nc
	local d = c and c.layDon()
	if not c or not d or os.clock() < choServerDen then
		return
	end
	if d.trangThai == "toiQuan" then
		choServerDen = os.clock() + 3
		c.guiYeuCau(if d.traHang then "TraHang" else "LayHang", d.id)
	elseif d.trangThai == "diGiao" then
		choServerDen = os.clock() + 3
		if d.khachRa then
			khachMoCua(d) -- khách ra mở cửa ngay
		end
		c.guiYeuCau("GiaoHang", d.id)
	end
end

local function batDauGiu()
	if giu.dang or not ui.nut.Visible or os.clock() < choServerDen then
		return
	end
	giu.dang = true
	giu.phien += 1
	local phien, luc = giu.phien, os.clock()
	task.spawn(function()
		while giu.phien == phien do
			local t = (os.clock() - luc) / GIU_GIAY
			ui.thanh.Size = UDim2.fromScale(math.min(t, 1), 1)
			if t >= 1 then
				thaGiu()
				lamHanhDong()
				return
			end
			RunService.Heartbeat:Wait()
		end
	end)
end

local function taoGiaoDien(gui: ScreenGui)
	local nut = Instance.new("TextButton")
	nut.Name = "NutGoiCua"
	nut.AnchorPoint = Vector2.new(0.5, 1)
	nut.Position = UDim2.new(0.5, 0, 1, -106)
	nut.Size = UDim2.fromOffset(250, 54)
	nut.BackgroundColor3 = Color3.fromRGB(40, 150, 70)
	nut.TextColor3 = Color3.new(1, 1, 1)
	nut.Font = Enum.Font.GothamBold
	nut.TextSize = 19
	nut.AutoButtonColor = false
	nut.Visible = false
	nut.ZIndex = 16
	nut.Parent = gui
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(0, 14)
	bo.Parent = nut
	local thanh = Instance.new("Frame") -- vạch chạy khi đang giữ
	thanh.Size = UDim2.fromScale(0, 1)
	thanh.BackgroundColor3 = Color3.new(1, 1, 1)
	thanh.BackgroundTransparency = 0.6
	thanh.BorderSizePixel = 0
	thanh.ZIndex = 17
	thanh.Parent = nut
	local bo2 = bo:Clone()
	bo2.Parent = thanh
	nut.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			batDauGiu()
		end
	end)
	nut.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			thaGiu()
		end
	end)
	-- dòng nhắc khi đang đi bộ mà chưa tới cửa
	local nhac = Instance.new("TextLabel")
	nhac.Name = "NhacDiBo"
	nhac.AnchorPoint = Vector2.new(0.5, 1)
	nhac.Position = UDim2.new(0.5, 0, 1, -166) -- #129: nằm trên nút hành động chung, không đè
	nhac.Size = UDim2.fromOffset(60, 34)
	nhac.AutomaticSize = Enum.AutomaticSize.X
	nhac.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
	nhac.BackgroundTransparency = 0.2
	nhac.TextColor3 = Color3.new(1, 1, 1)
	nhac.Font = Enum.Font.GothamBold
	nhac.TextSize = 15
	nhac.Visible = false
	nhac.ZIndex = 16
	nhac.Parent = gui
	local bo3 = bo:Clone()
	bo3.CornerRadius = UDim.new(0, 10)
	bo3.Parent = nhac
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)
	dem.Parent = nhac
	ui.nut, ui.thanh, ui.nhac = nut, thanh, nhac
end

-- ===================== MỖI KHUNG HÌNH =====================
local function capNhat()
	local c = nc
	if not c then
		return
	end
	local d = c.layDon()
	local dich: Vector2? = nil
	local laQuan = false
	if d and d.trangThai == "toiQuan" then
		dich, laQuan = d.cuaQuan, true
	elseif d and d.trangThai == "diGiao" then
		dich = d.cuaNha
	end
	-- giao lên phòng trên tầng (#100)
	local yTang: number? = if d and d.trangThai == "diGiao" then d.yNha else nil
	if not dich then
		anVong()
		datVongThang(nil)
		boChoSan()
		if khachRa.m then
			boKhachRa()
		end
		ui.nut.Visible, ui.nhac.Visible = false, false
		HanhDong.Dat("GiaoHang", nil)
		GiaoTanCua.kcCua = math.huge
		if giu.dang then
			thaGiu()
		end
		return
	end
	local diem = dich :: Vector2
	local nv = nguoiChoi.Character
	local h = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	local kc = if h then (Vector2.new(h.Position.X, h.Position.Z) - diem).Magnitude else math.huge
	-- phòng trên tầng: đang đứng đúng tầng chưa? còn cách chân cầu thang bao xa?
	local dungTang = true
	local kcGan = kc -- khoảng cách "tới nơi" (tòa nhà dài: đứng ở chân cầu thang cũng tính là đã tới)
	local chan: Vector2? = if yTang then d.chanNha else nil
	if yTang then
		dungTang = h ~= nil and h.Position.Y - yTang >= TANG_TU and h.Position.Y - yTang <= TANG_DEN
		if chan and h and not dungTang then
			kcGan = math.min(kc, (Vector2.new(h.Position.X, h.Position.Z) - chan).Magnitude)
		end
	end
	GiaoTanCua.kcCua = kcGan
	capNhatChoSan(d, kc)
	capNhatKhachCho(d, kcGan)
	-- vòng sáng: đặt khi đổi điểm đến; chỗ chưa tải mặt đất thì dò lại khi tới gần
	if vongDich ~= diem or (not vongCoMat and kc < 120) then
		datVong(diem, if laQuan then MAU_QUAN else MAU_NHA, yTang)
	end
	-- 23/12 (anh: "sao lại không thấy chỗ lấy đồ ship đâu"): đỗ xe xa cửa (~21 m) hoặc vòng nằm trong quán sau quầy
	-- thì nhìn từ ngoài đường không thấy vòng → nhãn nổi trên vòng (luôn hiện, xuyên tường) khi còn cách > 12 studs
	local nhanXa = if kc > 12 then (if laQuan then "📦 Lấy hàng ở đây" else "🏠 Giao hàng ở đây") else nil
	datNhanPhong(if yTang and d.phongNha then string.format("🚪 P.%s · Tầng %d", d.phongNha, d.tangNha or 0) else nhanXa)
	-- còn ở dưới tầng mình cần lên (chưa leo tới) → vòng xanh ở chân cầu thang
	local duoiTang = yTang ~= nil and h ~= nil and h.Position.Y - yTang < TANG_TU
	-- chỉ hiện khi còn ở dưới đất (đã lên cầu thang rồi thì cứ leo tiếp, không chỉ ngược xuống)
	local oDuoiDat = h ~= nil and h.Position.Y < 11
	datVongThang(if duoiTang and oDuoiDat and kcGan < 160 then chan else nil)
	local v = vong
	if v then
		local nhip = 6.5 + math.sin(os.clock() * 4) * 0.5 -- phập phồng nhẹ cho dễ thấy
		v.Size = Vector3.new(0.12, nhip, nhip)
	end
	local diBo = not c.dangLai()
	local gan = diBo and dungTang and kc <= (if yTang then BAN_KINH_NUT_PHONG else BAN_KINH_NUT)
	local dangCho = os.clock() < choServerDen
	-- #129: nút hành động chung (ưu tiên cao nhất 100); không tự vẽ nút / bắt phím E nữa
	ui.nut.Visible = false
	if gan then
		local chu = if dangCho then "⏳ Đang chờ…"
			elseif laQuan and d.traHang then "↩️ Giữ để trả hàng"
			elseif laQuan then "📦 Giữ để lấy hàng"
			else "🔔 Giữ để gọi cửa"
		HanhDong.Dat("GiaoHang", chu, if laQuan then Color3.fromRGB(215, 110, 20) else Color3.fromRGB(40, 150, 70), not dangCho,
			if dangCho then function() end else lamHanhDong, 100, kc)
	else
		HanhDong.Dat("GiaoHang", nil)
		if giu.dang then
			thaGiu()
		end
	end
	ui.nhac.Visible = diBo and not gan
	if ui.nhac.Visible and yTang then
		local phong = d.phongNha or ""
		ui.nhac.Text = if kcGan > 80 then "🛵 Lên xe chạy tới nơi giao"
			elseif duoiTang then string.format("⬆️ Lên cầu thang tới tầng %d · cửa P.%s", d.tangNha or 0, phong)
			elseif not dungTang then string.format("⬇ Xuống tầng %d · cửa P.%s", d.tangNha or 0, phong)
			else string.format("🚶 Tới cửa P.%s · %d m", phong, math.max(1, math.floor(kc * DonVi.MET_MOI_STUD + 0.5)))
	elseif ui.nhac.Visible then
		ui.nhac.Text = if kc > 80 then string.format("🛵 Lên xe chạy tới %s", if laQuan then "quán" else "nơi giao")
			else string.format("🚶 Đi bộ tới vòng sáng trước %s · %d m", if laQuan then "quán" else "cửa",
				math.max(1, math.floor(kc * DonVi.MET_MOI_STUD + 0.5))) -- đi bộ: tính từng mét (không làm tròn 10 m như lúc chạy xe)
	end
end

-- Dáng bê hàng (28/11): server gắn thuộc tính "DangBeHang" cho nhân vật đang ôm hàng. Mỗi khung hình, sau bước hoạt ảnh
-- (trước bước vật lý), đặt góc khớp tay cho MỌI người đang bê hàng → 2 tay đưa ra trước đỡ hộp, không vung khi đi,
-- ai nhìn cũng thấy giống nhau. Ghi đè Transform (không đổi C0) nên nhân vật R15 tự dựng lại khớp cũng không mất dáng.
local DANG_TAY: { [string]: CFrame } = {
	-- R15: vai đưa tay ra trước ~55°, khép vào trong ~20°; khuỷu gập nhẹ ~10° → 2 bàn tay đỡ hai bên sát đáy hộp
	RightShoulder = CFrame.Angles(0, math.rad(20), 0) * CFrame.Angles(math.rad(55), 0, 0),
	LeftShoulder = CFrame.Angles(0, math.rad(-20), 0) * CFrame.Angles(math.rad(55), 0, 0),
	RightElbow = CFrame.Angles(math.rad(10), 0, 0),
	LeftElbow = CFrame.Angles(math.rad(10), 0, 0),
	RightWrist = CFrame.identity,
	LeftWrist = CFrame.identity,
	-- R6: khớp vai xoay quanh trục Z của khớp
	["Right Shoulder"] = CFrame.Angles(0, 0, math.rad(75)),
	["Left Shoulder"] = CFrame.Angles(0, 0, math.rad(-75)),
}
-- #105: khép 2 tay theo bề ngang món (server gắn "BeHangRong"): cốc trà sữa thì tay khép sát, chăn ga gối thì dang rộng.
-- Góc khép tính theo hình học vai R15 (vai cách giữa ngực ~1,5 studs, cánh tay ~1,58 studs), làm tròn 2° để dùng lại CFrame.
local VAI_THEO_GOC: { [number]: { CFrame } } = {}
local function vaiTheoRong(rong: number): (CFrame, CFrame)
	local x = rong / 2 + 0.15 -- bàn tay ôm sát mép hộp
	local goc = math.clamp(math.deg(math.asin(math.clamp((1.5 - x) / 1.58, -1, 1))), 6, 46)
	goc = math.floor(goc / 2 + 0.5) * 2
	local c = VAI_THEO_GOC[goc]
	if not c then
		c = {
			CFrame.Angles(0, math.rad(goc), 0) * CFrame.Angles(math.rad(55), 0, 0),
			CFrame.Angles(0, math.rad(-goc), 0) * CFrame.Angles(math.rad(55), 0, 0),
		}
		VAI_THEO_GOC[goc] = c
	end
	return c[1], c[2]
end
-- Sửa 11/12 (soát lại): nhớ sẵn các khớp tay của từng nhân vật (bảng khóa yếu: nhân vật cũ tự được dọn). Trước đây
-- mỗi khung gọi nv:FindFirstChild(ten, true) (duyệt cả cây nhân vật) cho từng khớp × từng người đang bê hàng.
-- Tìm lại khi có khớp đã bị gỡ (đổi avatar / hồi sinh) hoặc mỗi 2 giây (khớp tải muộn, R6 ↔ R15).
type KhopNV = { khop: { [string]: Instance }, tgTim: number }
local khopTheoNV: { [Model]: KhopNV } = setmetatable({}, { __mode = "k" }) :: any
local function layKhop(nv: Model): { [string]: Instance }
	local bay = os.clock()
	local c = khopTheoNV[nv]
	if c and bay - c.tgTim < 2 then
		local conDu = true
		for _, k in c.khop do
			if k.Parent == nil then
				conDu = false
				break
			end
		end
		if conDu then
			return c.khop
		end
	end
	local khop: { [string]: Instance } = {}
	for ten in DANG_TAY do
		-- avatar mới của Roblox dùng khớp AnimationConstraint, avatar cũ dùng Motor6D: cả 2 đều có Transform
		local k = nv:FindFirstChild(ten, true)
		if k and (k:IsA("AnimationConstraint") or k:IsA("Motor6D")) then
			khop[ten] = k
		end
	end
	khopTheoNV[nv] = { khop = khop, tgTim = bay }
	return khop
end

local function giuDangTay()
	for _, pl in Players:GetPlayers() do
		local nv = pl.Character
		if nv and nv:GetAttribute("DangBeHang") then
			local rong = nv:GetAttribute("BeHangRong")
			local vaiPhai, vaiTrai: CFrame? = nil, nil
			if typeof(rong) == "number" then
				vaiPhai, vaiTrai = vaiTheoRong(rong)
			end
			local dsKhop = layKhop(nv) -- Sửa 11/12 (soát lại): dùng khớp đã nhớ, không tìm đệ quy mỗi khung
			for ten, goc in DANG_TAY do
				if ten == "RightShoulder" and vaiPhai then
					goc = vaiPhai
				elseif ten == "LeftShoulder" and vaiTrai then
					goc = vaiTrai
				end
				local khop = dsKhop[ten]
				if khop then
					(khop :: any).Transform = goc
				end
			end
		end
	end
end

function GiaoTanCua.KhoiTao(c: NgCanh)
	nc = c
	taoGiaoDien(c.gui)
	RunService.Heartbeat:Connect(capNhat)
	-- Nối (lại) bước giữ dáng tay MỖI KHI có người bắt đầu / thôi bê hàng: kết nối tạo sớm lúc vào game chạy TRƯỚC
	-- bộ hoạt ảnh của nhân vật (sinh ra sau) nên bị hoạt ảnh ghi đè; kết nối tạo sau thì chạy sau và giữ được dáng.
	local ketNoiTay: RBXScriptConnection? = nil
	local function noiLaiDangTay()
		if ketNoiTay then
			ketNoiTay:Disconnect()
		end
		ketNoiTay = RunService.Stepped:Connect(giuDangTay)
	end
	local function theoDoiNhanVat(nv: Model)
		nv:GetAttributeChangedSignal("DangBeHang"):Connect(noiLaiDangTay)
		if nv:GetAttribute("DangBeHang") then
			noiLaiDangTay()
		end
	end
	local function theoDoiNguoi(pl: Player)
		if pl.Character then
			theoDoiNhanVat(pl.Character)
		end
		pl.CharacterAdded:Connect(theoDoiNhanVat)
	end
	for _, pl in Players:GetPlayers() do
		theoDoiNguoi(pl)
	end
	Players.PlayerAdded:Connect(theoDoiNguoi)
	-- #129: phím E / X do Client/HanhDong giữ (nút hành động chung)
end

return GiaoTanCua
