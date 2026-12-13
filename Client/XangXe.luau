--!strict
-- XangXe (ModuleScript, StarterPlayerScripts/Client) — bước 3.3 (#85)
-- Phần xăng / pin trên máy người chơi: CHỈ hiển thị và gửi Ý ĐỊNH lên server (không gửi số tiền, không tự đổ xăng).
--   • Vạch xăng dưới đồng hồ tốc độ (cam < 20%, đỏ < 10%), nhắc "sắp hết xăng", ghim ⛽ / 🔌 gần nhất trên bản đồ nhỏ.
--   • Trong làn cây xăng, xe dừng: nút "⛽ Đổ đầy · giá" (giữ 0,5 giây) → server trừ tiền → cảnh đổ xăng 3,5 giây.
--   • Trạm sạc (xe điện): từ bước 3.4 (#86) phải XUỐNG XE rồi cắm sạc — phần đó ở Client/XeDoCuaToi; ở đây chỉ nhắc.
--   • Hết xăng: chỉ dắt được 5 km/h; nút "📞 Gọi xăng cứu hộ" (giữ 0,5 giây); người khác "🦶 Đẩy giúp" → 15 km/h.
--   • Máy tính: phím E = nút đang hiện (giữ E với nút cần giữ). Tay cầm: ButtonX.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe") :: ModuleScript) :: any
local TramXang = require(Shared:WaitForChild("TramXang") :: ModuleScript) :: any
local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any

local nguoiChoi = Players.LocalPlayer

local XangXe = {}
-- #129: nút / phím E dùng chung (Client/HanhDong); thẻ trạng thái → dòng nhỏ dưới dòng giờ
local HanhDong = require(script.Parent:WaitForChild("HanhDong") :: ModuleScript) :: any
XangXe.khoa = false -- true: xe phải đứng yên (đang đổ xăng / đang sạc)

type NgCanh = {
	gui: ScreenGui,
	dongHo: Frame, -- khung đồng hồ tốc độ (vạch xăng nằm dưới đáy)
	nutHanhDong: GuiObject, -- nút Lấy hàng / Giao hàng (nút xăng tự né lên trên khi nút này đang hiện)
	GD: any, -- GD.thongBao / GD.thongBaoDen / GD.cam (camera)
	BDN: any, -- BDN.xang (danh sách điểm trên bản đồ nhỏ), BDN.canXang, BDN.kyHieu
	remote: RemoteEvent, -- ReplicatedStorage.Remotes.XeYeuCau
	layTrangThai: () -> (Vector3, number, number), -- vị trí xe, hướng xe, vận tốc (studs/s)
}
local nc: NgCanh? = nil

-- ===================== TRẠNG THÁI =====================
local dangLai = false
local nl: any = nil -- ThongSoXe.NhienLieu của xe đang chạy
local xangCu = 100
local choServerDen = 0 -- đang chờ server trả lời (đổ xăng / sạc), quá giờ thì mở khóa
local doXang: { tien: number, lit: number, tg: number }? = nil -- đang chạy cảnh đổ xăng
local sacDen = 0 -- os.clock() lúc sạc xong (0 = không sạc)
local tgQuet = 0
local nguoiCanDay: Player? = nil -- người hết xăng ở gần (để hiện nút Đẩy giúp)
local nutHienTai: { chu: string, giu: boolean, lam: () -> () }? = nil

-- ===================== GIAO DIỆN =====================
local ui: { [string]: any } = {}

local function thongBao(chu: string, giay: number?)
	local c = nc :: NgCanh
	c.GD.thongBao = chu
	c.GD.thongBaoDen = os.clock() + (giay or 3)
end

local function tien(x: number): string
	return DonVi.DinhDangTien(math.floor(x + 0.5))
end

local function soLit(x: number): string
	return (string.gsub(string.format("%.2f", x), "%.", ","))
end

local function taoGiaoDien(c: NgCanh)
	-- vạch xăng dưới đáy đồng hồ tốc độ
	local vach = Instance.new("Frame")
	vach.Name = "VachXang"
	vach.AnchorPoint = Vector2.new(0.5, 1)
	vach.Position = UDim2.new(0.5, 0, 1, -3)
	vach.Size = UDim2.new(1, -18, 0, 4)
	vach.BackgroundColor3 = Color3.fromRGB(70, 72, 82)
	vach.BorderSizePixel = 0
	vach.Visible = false
	vach.Parent = c.dongHo
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(1, 0)
	bo.Parent = vach
	local day = Instance.new("Frame")
	day.Name = "Muc"
	day.Size = UDim2.fromScale(1, 1)
	day.BackgroundColor3 = Color3.fromRGB(90, 205, 110)
	day.BorderSizePixel = 0
	day.Parent = vach
	local bo2 = bo:Clone()
	bo2.Parent = day
	ui.vach, ui.mucXang = vach, day

	-- thẻ trạng thái (đang đổ xăng, đang sạc, hết xăng, đang được đẩy…)
	local the = Instance.new("TextLabel")
	the.Name = "TheXang"
	the.AnchorPoint = Vector2.new(0.5, 1)
	the.Size = UDim2.fromOffset(320, 30)
	the.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
	the.BackgroundTransparency = 0.25
	the.TextColor3 = Color3.new(1, 1, 1)
	the.Font = Enum.Font.GothamBold
	the.TextSize = 15
	the.TextWrapped = true
	the.Visible = false
	the.Parent = c.gui
	local bo3 = Instance.new("UICorner")
	bo3.CornerRadius = UDim.new(0, 10)
	bo3.Parent = the
	ui.the = the

	-- nút hành động to (mỗi lúc 1 nút, ghi rõ giá; nút mua phải giữ 0,5 giây)
	local nut = Instance.new("TextButton")
	nut.Name = "NutXang"
	nut.AnchorPoint = Vector2.new(0.5, 1)
	nut.Size = UDim2.fromOffset(250, 50)
	nut.BackgroundColor3 = Color3.fromRGB(232, 120, 20)
	nut.BackgroundTransparency = 0.1
	nut.TextColor3 = Color3.new(1, 1, 1)
	nut.Font = Enum.Font.GothamBold
	nut.TextSize = 18
	nut.AutoButtonColor = false
	nut.Visible = false
	nut.Parent = c.gui
	local bo4 = Instance.new("UICorner")
	bo4.CornerRadius = UDim.new(0, 12)
	bo4.Parent = nut
	local giu = Instance.new("Frame") -- vạch trắng chạy khi đang giữ
	giu.Name = "DangGiu"
	giu.Size = UDim2.fromScale(0, 1)
	giu.BackgroundColor3 = Color3.new(1, 1, 1)
	giu.BackgroundTransparency = 0.6
	giu.BorderSizePixel = 0
	giu.ZIndex = 0
	giu.Parent = nut
	local bo5 = bo4:Clone()
	bo5.Parent = giu
	ui.nut, ui.giu = nut, giu
end

-- ===================== NÚT GIỮ 0,5 GIÂY =====================
local phienGiu = 0
local function batDauGiu()
	local n = nutHienTai
	if not n then
		return
	end
	if not n.giu then
		n.lam()
		return
	end
	phienGiu += 1
	local phien = phienGiu
	local batDau = os.clock()
	task.spawn(function()
		while phienGiu == phien do
			local t = (os.clock() - batDau) / 0.5
			ui.giu.Size = UDim2.fromScale(math.min(t, 1), 1)
			if t >= 1 then
				phienGiu += 1
				ui.giu.Size = UDim2.fromScale(0, 1)
				local hienTai = nutHienTai -- bảng nút được tạo lại mỗi khung hình: so theo chữ trên nút
				if hienTai and hienTai.chu == n.chu then
					hienTai.lam()
				end
				return
			end
			task.wait()
		end
		ui.giu.Size = UDim2.fromScale(0, 1)
	end)
end
local function thaGiu()
	phienGiu += 1
end

-- ===================== GỬI Ý ĐỊNH LÊN SERVER =====================
local function gui(lenh: string, thamSo: any?)
	(nc :: NgCanh).remote:FireServer(lenh, thamSo)
end

local function guiCho(lenh: string)
	XangXe.khoa = true
	choServerDen = os.clock() + 3
	gui(lenh)
end

-- ===================== NHẬN KẾT QUẢ TỪ SERVER =====================
local function nhanThongBao(loai: string, d: { [string]: any })
	if loai == "DoXang" then
		choServerDen = 0
		doXang = { tien = d.tien or 0, lit = d.lit or 0, tg = os.clock() }
		local c = nc :: NgCanh
		if c.GD.cam and c.GD.cam.VaoCanh then
			c.GD.cam.VaoCanh("DoXang", function(): (CFrame, number?)
				local viTri, huong = c.layTrangThai()
				local q = CFrame.Angles(0, huong, 0)
				local mat = viTri + q.RightVector * 7 + q.LookVector * 2 + Vector3.new(0, 4, 0)
				return CFrame.lookAt(mat, viTri + Vector3.new(0, 2, 0)), 60
			end)
		end
	elseif loai == "XongSac" and d.motPhan then
		-- #115: ô sạc nhà trọ, lên xe khi chưa đầy → được phần đã sạc
		thongBao(string.format("🔌 Đã rút sạc · pin %d%% · %s", math.floor((d.xang or 0) + 0.5), tien(d.tien or 0)), 3)
	elseif loai == "RutSac" then
		-- #130: lên xe khi xe đã sạc xong còn cắm → tự rút dây
		thongBao("🔌 " .. tostring(d.lyDo or "Đã rút sạc"), 2)
	elseif loai == "HuySac" then
		if d.lyDo then
			thongBao("🔌 " .. tostring(d.lyDo), 2) -- vd lên xe khi đang sạc: tự rút sạc
		end
	elseif loai == "KhongDuTien" then
		XangXe.khoa, choServerDen = false, 0
		thongBao("💸 Không đủ tiền · cần " .. tien(d.can or 0), 3)
	elseif loai == "SaiCho" then
		XangXe.khoa, choServerDen = false, 0
		thongBao("Chạy vào giữa làn rồi dừng xe nhé", 2)
	elseif loai == "DungLaiDa" then
		XangXe.khoa, choServerDen = false, 0
		thongBao("Dừng hẳn xe rồi mới đổ được", 2)
	elseif loai == "DayRoi" then
		XangXe.khoa, choServerDen = false, 0
		thongBao(if nl and nl.dien then "🔋 Pin đã đầy" else "⛽ Bình đã đầy", 2)
	elseif loai == "CuuHoToi" then
		thongBao(string.format("📞 Đã gọi · chú xe ôm mang %s tới sau %d giây%s", if d.dien then "pin dự phòng" else "xăng",
			d.giay or 20, if (d.tien or 0) > 0 then " · " .. tien(d.tien) else " · miễn phí"), 4)
	elseif loai == "CuuHoXong" then
		thongBao(string.format("🛵 Chú xe ôm đã tới · đi được ~%d km%s", d.km or 2,
			if (d.tien or 0) > 0 then " · " .. tien(d.tien) else " · miễn phí"), 4)
	elseif loai == "CuuHoCho" then
		local g = d.giay or 0
		thongBao(string.format("Hết lần cứu miễn phí · thử lại sau %d:%02d hoặc dắt xe tới cây xăng", g // 60, g % 60), 4)
	elseif loai == "CuuHoHuy" then
		thongBao("Chú xe ôm quay về (xe đã có xăng) · không mất tiền", 3)
	elseif loai == "BatDauDay" then
		if d.vaiTro == "NguoiDay" then
			thongBao("🦶 Đang đẩy giúp " .. tostring(d.ten) .. " · chạy cạnh bạn ấy tới cây xăng", 4)
		else
			thongBao("🦶 " .. tostring(d.ten) .. " đang đẩy giúp bạn · giữ ga để đi 15 km/h", 4)
		end
	elseif loai == "KetThucDay" then
		if d.vaiTro == "NguoiDay" then
			if (d.tien or 0) > 0 then
				thongBao("🦶 Cảm ơn bạn đã đẩy giúp! +" .. tien(d.tien), 4)
			else
				thongBao("🦶 Thôi đẩy · " .. tostring(d.lyDo), 3)
			end
		else
			thongBao("🦶 " .. tostring(d.ten) .. " thôi đẩy · " .. tostring(d.lyDo), 3)
		end
	end
end

-- ===================== GIỚI HẠN TỐC ĐỘ DO XĂNG =====================
-- km/h tối đa được phép lúc này (math.huge = không giới hạn). Khớp với XeService._tocDoChoPhep ở server.
function XangXe.TranKmh(): number
	if not dangLai then
		return math.huge
	end
	local tran = math.huge
	if nl and nl.coTon and (nguoiChoi:GetAttribute("Xang") or 100) <= 0 then
		local ma = nguoiChoi:GetAttribute("XeMau")
		local ts = typeof(ma) == "string" and ThongSoXe.Lay(ma)
		if nl.dien and ts and ts.khung == "XeDap" then
			tran = 20 -- xe đạp điện hết pin: vẫn đạp được
		elseif nguoiChoi:GetAttribute("NguoiDay") then
			tran = 15
		else
			tran = 5
		end
	end
	if nguoiChoi:GetAttribute("DangDay") then
		tran = math.min(tran, 15)
	end
	if nguoiChoi:GetAttribute("ThungXam") then
		tran = math.min(tran, 10) -- 4.7 (#132): thủng xăm chỉ lết được 10 km/h (khớp server)
	end
	return tran
end

-- ===================== MỖI KHUNG HÌNH =====================
-- Sửa 11/12 (soát lại): CapNhat chạy mỗi khung hình nhưng chỉ gửi đề xuất / dòng trạng thái sang HanhDong 5 lần mỗi giây
-- (hoặc ngay khi chữ đổi); xóa (chu = nil) thì xóa NGAY để nút không còn treo khi đã ra khỏi tầm
local NHIP_GUI = 0.2
local nutDaGui: string? = nil
local nutGuiLuc = -math.huge
local theDaGui: string? = nil
local theGuiLuc = -math.huge
local function datNut(chu: string?, mau: Color3?, giu: boolean?, lam: (() -> ())?)
	-- #129: không tự vẽ nút nữa — gửi đề xuất vào nút hành động chung (ưu tiên 90)
	ui.nut.Visible = false
	if not (chu and lam) then
		if nutDaGui ~= nil or nutHienTai ~= nil then
			nutHienTai, nutDaGui = nil, nil
			HanhDong.Dat("Xang", nil)
		end
		return
	end
	local bayGio = os.clock()
	if chu == nutDaGui and bayGio - nutGuiLuc < NHIP_GUI then
		return
	end
	nutHienTai = { chu = chu, giu = giu == true, lam = lam }
	nutDaGui, nutGuiLuc = chu, bayGio
	HanhDong.Dat("Xang", chu, mau or Color3.fromRGB(232, 120, 20), giu == true, lam, 90)
end

local function datThe(chu: string?)
	ui.the.Visible = false
	if not chu then
		if theDaGui ~= nil then
			theDaGui = nil
			HanhDong.TrangThai("Xang", nil)
		end
		return
	end
	local bayGio = os.clock()
	if theDaGui ~= nil and bayGio - theGuiLuc < NHIP_GUI then
		return -- chữ đổi liên tục (số lít đang đổ, giây đếm ngược) cũng chỉ cập nhật 5 lần / giây
	end
	theDaGui, theGuiLuc = chu, bayGio
	HanhDong.TrangThai("Xang", chu)
end

local function khoangCachTram(viTri: Vector3, loai: string): string
	local t, kc = TramXang.GanNhat(viTri, loai)
	if not t then
		return ""
	end
	return DonVi.DinhDangKhoangCach(kc)
end

local MOC_NHAC = { 20, 10 }
function XangXe.CapNhat(dt: number)
	local c = nc
	if not (c and dangLai) then
		return
	end
	local viTri, _, vanToc = c.layTrangThai()
	local xang = nguoiChoi:GetAttribute("Xang")
	xang = if typeof(xang) == "number" then xang else 100
	local coTon = nl and nl.coTon
	local loaiTram = if nl and nl.dien then "Sac" else "Xang"

	-- 1) vạch xăng
	ui.vach.Visible = coTon == true
	if coTon then
		ui.mucXang.Size = UDim2.fromScale(math.clamp(xang / 100, 0, 1), 1)
		ui.mucXang.BackgroundColor3 = if xang < 10 then Color3.fromRGB(235, 70, 60)
			elseif xang < 20 then Color3.fromRGB(245, 160, 30)
			else Color3.fromRGB(90, 205, 110)
		-- nhắc 1 lần khi tụt xuống dưới 20% và dưới 10%
		for _, moc in MOC_NHAC do -- Sửa 11/12 (soát lại): dùng bảng hằng, không tạo bảng mỗi khung hình
			if xangCu >= moc and xang < moc and xang > 0 then
				thongBao(string.format("%s Sắp hết %s · %s gần nhất %s", if nl.dien then "🔋" else "⛽",
					if nl.dien then "pin" else "xăng", if nl.dien then "trạm sạc" else "cây xăng", khoangCachTram(viTri, loaiTram)), 4)
			end
		end
	end
	xangCu = xang
	c.BDN.canXang = coTon and xang < 20

	-- 2) đang chờ server / cảnh đổ xăng / đang sạc
	if choServerDen > 0 and os.clock() > choServerDen then
		choServerDen, XangXe.khoa = 0, false
	end
	local nutY = if c.nutHanhDong.Visible then -164 else -106
	ui.nut.Position = UDim2.new(0.5, 0, 1, nutY)
	ui.the.Position = UDim2.new(0.5, 0, 1, if ui.nut.Visible then nutY - 56 else nutY)

	if doXang then
		local t = math.clamp((os.clock() - doXang.tg) / 3.5, 0, 1)
		datNut(nil)
		datThe(string.format("⛽ %s lít · %s", soLit(doXang.lit * t), tien(math.floor(doXang.tien * t / 100) * 100)))
		if t >= 1 then
			thongBao(string.format("⛽ Đã đổ %s lít · %s", soLit(doXang.lit), tien(doXang.tien)), 3)
			doXang = nil
			XangXe.khoa = false
			if c.GD.cam and c.GD.cam.RaCanh then
				c.GD.cam.RaCanh()
			end
		end
		return
	end
	if XangXe.khoa then
		datNut(nil)
		datThe("…")
		return
	end

	-- 3) quét người hết xăng ở gần (để hiện "Đẩy giúp"), 3 lần / giây
	tgQuet += dt
	if tgQuet > 0.3 then
		tgQuet = 0
		nguoiCanDay = nil
		local hrp = nguoiChoi.Character and nguoiChoi.Character:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") and not nguoiChoi:GetAttribute("HetXang") and not nguoiChoi:GetAttribute("DangDay") then
			local gan = 14
			for _, p in Players:GetPlayers() do
				if p ~= nguoiChoi and p:GetAttribute("HetXang") and p:GetAttribute("DangLaiXe") and not p:GetAttribute("NguoiDay") then
					local h2 = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if h2 and h2:IsA("BasePart") then
						local kc = (h2.Position - hrp.Position).Magnitude
						if kc < gan then
							gan, nguoiCanDay = kc, p
						end
					end
				end
			end
		end
	end

	-- 4) chọn 1 thứ để hiện (ưu tiên: đang đẩy / được đẩy → trong làn → hết xăng → đẩy giúp người khác)
	local dangDay = nguoiChoi:GetAttribute("DangDay")
	local nguoiDay = nguoiChoi:GetAttribute("NguoiDay")
	local het = nguoiChoi:GetAttribute("HetXang") == true
	local cuuHoDen = nguoiChoi:GetAttribute("CuuHoDen")
	local tienCo = nguoiChoi:GetAttribute("Tien")
	tienCo = if typeof(tienCo) == "number" then tienCo else 0

	if dangDay then
		datThe("🦶 Đang đẩy giúp " .. tostring(dangDay) .. " · tối đa 15 km/h")
		datNut("✋ Thôi đẩy", Color3.fromRGB(120, 124, 134), false, function()
			gui("ThoiDay")
		end)
		return
	end

	local tramXang = TramXang.TrongLan(viTri, "Xang")
	local tramSac = TramXang.TrongLan(viTri, "Sac")
	if coTon and (tramXang or tramSac) then
		local dungLoai = (tramXang and not nl.dien) or (tramSac and nl.dien)
		if not dungLoai then
			datThe(if nl.dien then "Xe điện · sạc ở Trạm sạc Xanh 🔌" else "Trạm này chỉ sạc xe điện · đổ xăng ở Cây xăng ⛽")
			datNut(nil)
			return
		end
		if xang >= 99.5 then
			datThe(if nl.dien then "🔋 Pin đã đầy" else "⛽ Bình xăng đã đầy")
			datNut(nil)
			return
		end
		if math.abs(vanToc) > 2.5 then
			datThe(if nl.dien then "Dừng xe trong làn rồi xuống xe cắm sạc" else "Dừng xe trong làn để đổ xăng")
			datNut(nil)
			return
		end
		local oGara = nl.dien and tramSac ~= nil and tramSac.gara == true -- #115: ô sạc nhà trọ, nửa giá
		local gia = math.ceil(nl.giaDay * (if oGara then TramXang.SAC_GARA.heSoGia else 1) * (100 - xang) / 100 / 100 - 1e-6) * 100
		local du = tienCo >= gia
		local tra = if du then gia else math.floor(tienCo / 100) * 100
		if nl.dien then
			datThe(string.format("🔌 Xuống xe (⏏) rồi cắm sạc%s · %s", if oGara then " nhà trọ" else "", tien(tra)))
			datNut(nil)
		else
			datThe(nil)
			datNut(if du then "⛽ Đổ đầy · " .. tien(gia) else "⛽ Đổ " .. tien(tra) .. " (hết tiền)",
				Color3.fromRGB(232, 120, 20), true, function()
					guiCho("DoXang")
				end)
		end
		return
	end

	if het then
		local tram = khoangCachTram(viTri, loaiTram)
		if nguoiDay then
			datThe(string.format("🦶 %s đang đẩy giúp · %s gần nhất %s", tostring(nguoiDay), if nl.dien then "trạm sạc" else "cây xăng", tram))
			datNut(nil)
		elseif typeof(cuuHoDen) == "number" then
			local con = math.max(0, math.ceil(cuuHoDen - workspace:GetServerTimeNow()))
			datThe(string.format("🛵 Chú xe ôm đang mang %s tới… %d giây", if nl.dien then "pin" else "xăng", con))
			datNut(nil)
		else
			datThe(string.format("%s Hết %s · dắt xe (5 km/h) · %s gần nhất %s", if nl.dien then "🔋" else "⛽",
				if nl.dien then "pin" else "xăng", if nl.dien then "trạm sạc" else "cây xăng", tram))
			local km = math.min(2, nl.binhKm)
			local gia = math.ceil(2 * nl.giaDay * (km / nl.binhKm) / 100 - 1e-6) * 100
			datNut(if tienCo >= gia then "📞 Gọi xăng cứu hộ · " .. tien(gia) else "📞 Gọi xăng cứu hộ (miễn phí)",
				Color3.fromRGB(25, 113, 194), true, function()
					gui("CuuHo")
				end)
		end
		return
	end

	local p = nguoiCanDay
	if p then
		datThe(nil)
		datNut("🦶 Đẩy giúp " .. p.DisplayName, Color3.fromRGB(40, 150, 70), false, function()
			gui("DayGiup", p.UserId)
		end)
		return
	end
	datThe(nil)
	datNut(nil)
end

-- ===================== BẬT / TẮT =====================
-- gọi khi lên xe và mỗi khi đổi mẫu xe
function XangXe.DoiXe()
	local ma = nguoiChoi:GetAttribute("XeMau") or nguoiChoi:GetAttribute("XeDangDung")
	local ts = typeof(ma) == "string" and ThongSoXe.Lay(ma)
	nl = if ts then ThongSoXe.NhienLieu(ts) else nil
	local c = nc
	if c then
		-- bản đồ nhỏ: xe điện hiện trạm sạc 🔌, xe xăng hiện cây xăng ⛽
		table.clear(c.BDN.xang)
		for _, t in TramXang.DS do
			if t.loai == (if nl and nl.dien then "Sac" else "Xang") then
				table.insert(c.BDN.xang, t.mat)
			end
		end
		c.BDN.kyHieu = if nl and nl.dien then "🔌" else "⛽"
	end
end

function XangXe.BatDau()
	dangLai = true
	XangXe.khoa, choServerDen, sacDen, doXang = false, 0, 0, nil
	local x = nguoiChoi:GetAttribute("Xang")
	xangCu = if typeof(x) == "number" then x else 100
	XangXe.DoiXe()
	-- #129: phím E do Client/HanhDong giữ
end

function XangXe.KetThuc()
	dangLai = false
	XangXe.khoa, choServerDen, sacDen = false, 0, 0
	if doXang then
		doXang = nil
		local c = nc
		if c and c.GD.cam and c.GD.cam.RaCanh then
			c.GD.cam.RaCanh()
		end
	end
	thaGiu()
	HanhDong.Dat("Xang", nil)
	HanhDong.TrangThai("Xang", nil)
	nutDaGui, theDaGui = nil, nil -- Sửa 11/12 (soát lại): lần lên xe sau gửi lại ngay
	if ui.nut then
		ui.nut.Visible, ui.the.Visible, ui.vach.Visible = false, false, false
	end
	nutHienTai = nil
	if nc then
		(nc :: NgCanh).BDN.canXang = false
	end
end

function XangXe.KhoiTao(c: NgCanh)
	nc = c
	taoGiaoDien(c)
	ui.nut.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			batDauGiu()
		end
	end)
	ui.nut.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			thaGiu()
		end
	end)
	task.spawn(function() -- server tạo Remote này lúc khởi động; chờ trong luồng riêng để không chặn script lái xe
		local tb = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("XeThongBao") :: RemoteEvent
		tb.OnClientEvent:Connect(function(loai: any, duLieu: any)
			if typeof(loai) == "string" then
				nhanThongBao(loai, if typeof(duLieu) == "table" then duLieu else {})
			end
		end)
	end)
	nguoiChoi:GetAttributeChangedSignal("XeMau"):Connect(function()
		XangXe.DoiXe()
	end)
end

return XangXe
