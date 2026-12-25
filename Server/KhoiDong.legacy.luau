--!strict
-- KhoiDong (Script, ServerScriptService/Server)
-- Script khởi động server: nạp các module nền, mở hồ sơ người chơi (ProfileStore) khi vào / đóng khi ra.
-- Trong Studio tự chạy bài kiểm tra nhanh và in kết quả ra cửa sổ Output.
-- 5.5: thêm kiểm tra mô hình hàng + lệnh Studio "XemHang" (bày 40 món để duyệt).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")

local ServerModules = ServerStorage:WaitForChild("ServerModules")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local EconomyService = require(ServerModules:WaitForChild("EconomyService"))
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard"))
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi"))
local DonVi = require(Shared:WaitForChild("DonVi"))

-- ========== VÀO / RA GAME ==========
-- Giai đoạn 2: hồ sơ người chơi (tiền, xe, cài đặt, đồng hồ cá nhân) do DuLieuNguoiChoi mở / lưu / đóng.
-- Ví tiền (EconomyService) được nạp số dư đã lưu ngay khi hồ sơ mở xong.
DuLieuNguoiChoi.BatDau()

-- Bước 3.13 (#123): chống hack — theo dõi di chuyển, điểm vi phạm, giới hạn đơn / tiền, người chơi không va chạm nhau
local GiamSat = require(ServerModules:WaitForChild("GiamSat"))
GiamSat.BatDau()

-- Bước 4.1 (#124): thời tiết chung server (mưa ~1 trận / 48 phút, 3–5 phút, báo trước 30 giây; đơn lúc mưa ×1,25)
local ThoiTiet = require(ServerModules:WaitForChild("ThoiTiet"))
ThoiTiet.BatDau()

-- Bước 4.2 (#125): tắc đường chung server (giờ cao điểm, xe tải đỗ bốc hàng, tan trường) — mọi người thấy cùng chỗ tắc
local GiaoThong = require(ServerModules:WaitForChild("GiaoThong"))
GiaoThong.BatDau()

-- Giai đoạn 3 (bước 3.1): xe của người chơi — lên / xuống xe, còi, ghi km thật vào bản ghi xe
local XeService = require(ServerModules:WaitForChild("XeService"))
local ThongSoXe = require(Shared:WaitForChild("ThongSoXe"))

-- Giai đoạn 3 (bước 3.6, #93): đơn hàng thật — server phát đơn, kiểm tra lấy / giao, trả tiền
local OrderService = require(ServerModules:WaitForChild("OrderService"))
OrderService.BatDau()

-- Giai đoạn 3 (bước 3.11, #113): cửa hàng xe (mua xe, lái thử 60 giây) + gara ở nhà trọ (đổi xe, thêm chỗ, sạc chậm)
local CuaHangXe = require(ServerModules:WaitForChild("CuaHangXe"))
CuaHangXe.BatDau()

-- Giai đoạn 3 (bước 3.11 phần 2, #120): Chợ xe cũ — Chú Tư thu mua xe (bán ở chợ / thu mua tận nơi qua 📱)
local ChoXeCu = require(ServerModules:WaitForChild("ChoXeCu"))
ChoXeCu.BatDau()

-- 4.5 (#128): thanh năng lượng, 3 quán trà đá chém gió, ăn tại quán, khăn lạnh, Sấm Sét, cụng ly
local NangLuong = require(ServerModules:WaitForChild("NangLuong"))
NangLuong.BatDau()

-- 4.6 (#131): phòng trọ, tiền trọ theo kỳ 60 phút chơi, về phòng ngủ
local NhaTroService = require(ServerModules:WaitForChild("NhaTroService"))
NhaTroService.BatDau()

-- 4.7 (#132): hàng vá xe vỉa hè, tiệm sửa xe, vá lưu động (độ bền + thủng xăm tính trong XeService)
local SuaXeService = require(ServerModules:WaitForChild("SuaXeService"))
SuaXeService.BatDau()
-- Bước 4.8 (#134): cửa hàng đồ shipper (số 27 Hàng Bông): mũ bảo hiểm (đội / tháo), túi giữ nhiệt, dây chằng, bộ đồ đi mưa
local DoShipperService = require(ServerModules:WaitForChild("DoShipperService"))
DoShipperService.BatDau()
-- Bước 5.6 Phần 5b (#154): bãi gửi xe chợ Đồng Xuân (3.000đ, vào lấy đơn miễn phí) + chắn xe ở cửa chợ
local GuiXeCho = require(ServerModules:WaitForChild("GuiXeCho"))
GuiXeCho.BatDau()
-- Bước 4.9 (#136): trung tâm sát hạch A1 (bãi xe Trần Nhật Duật): lệ phí, thi lý thuyết 10 câu, thi thực hành 4 bài
local SatHachService = require(ServerModules:WaitForChild("SatHachService"))
SatHachService.BatDau()
-- Bước 4.10 phần 1 (#138): CSGT tuần tra lưu động, chốt tạm, kiểm tra mũ + bằng lái, phạt tiền
local CSGTService = require(ServerModules:WaitForChild("CSGTService"))
CSGTService.BatDau()
-- Bước 5.2: hướng dẫn "Ngày đầu đi ship" cho người mới (Anh Mười, tiền ăn sáng 20.000đ, lên xe, cây xăng, đơn đầu, trà đá).
-- Bật SAU CÙNG: cần XeService, OrderService, NangLuong (đã dựng 3 quán trà đá) chạy xong.
local NgayDauService = require(ServerModules:WaitForChild("NgayDauService"))
NgayDauService.BatDau()
-- Bước 5.3: nhiệm vụ ngày / tuần, điểm Chăm Chỉ, Hộp Quà Chăm Chỉ, huy hiệu, Sổ tay shipper.
-- Bật SAU NgayDauService: bọc móc OrderService.KhiBomAn (NangLuong) và XeService.KhiDungXe (DoShipperService) đã gắn sẵn.
local NhiemVuService = require(ServerModules:WaitForChild("NhiemVuService"))
NhiemVuService.BatDau()
-- Bước 5.9: 3 chỗ chụp ảnh check-in (Hồ Gươm, Hàng Mã, gầm cầu Phùng Hưng) + huy hiệu "Check-in Hà Nội"
local CheckInService = require(ServerModules:WaitForChild("CheckInService"))
CheckInService.BatDau()
local NhiemVuChung = require(Shared:WaitForChild("NhiemVuChung"))
-- Bước 5.5: mô hình hàng dựng bằng Part (25 dùng chung + 4 riêng) cho 40 món + icon 3D (không có BatDau: chỉ là thư viện)
local HinhHang = require(Shared:WaitForChild("HinhHang"))
local MoHinhHang = require(Shared:WaitForChild("MoHinhHang"))

-- ========== BÀI KIỂM TRA NHANH (CHỈ CHẠY TRONG STUDIO) ==========

local function kiemTra(ten: string, dung: boolean)
	if dung then
		print("  ✅ " .. ten)
	else
		warn("  ❌ " .. ten)
	end
end

local function kiemTraDonViVaRemoteGuard()
	print("[Tự kiểm tra] DonVi + RemoteGuard")
	kiemTra("Tiền 74600 → 74.600đ", DonVi.DinhDangTien(74600) == "74.600đ")
	kiemTra("Tiền 1234567 → 1.234.567đ", DonVi.DinhDangTien(1234567) == "1.234.567đ")
	kiemTra("Tiền 500 → 500đ", DonVi.DinhDangTien(500) == "500đ")
	kiemTra("1250 studs → 350 m", DonVi.DinhDangKhoangCach(1250) == "350 m")
	kiemTra("5000 studs → 1,4 km", DonVi.DinhDangKhoangCach(5000) == "1,4 km")
	kiemTra("40 km/h ↔ studs/giây ↔ 40 km/h", DonVi.DinhDangTocDo(DonVi.KmhSangStudsGiay(40)) == "40 km/h")
	kiemTra("125 giây → 2:05", DonVi.DinhDangThoiGian(125) == "2:05")
	kiemTra("Mã hợp lệ 'Don_123'", RemoteGuard.LaMa("Don_123"))
	kiemTra("Mã lạ 'a b;c' bị chặn", not RemoteGuard.LaMa("a b;c"))
	kiemTra("Số NaN bị chặn", not RemoteGuard.LaSo(0 / 0))
	kiemTra("Số lẻ bị chặn khi cần số nguyên", not RemoteGuard.LaSoNguyen(1.5))
end

local function kiemTraXe()
	print("[Tự kiểm tra] Thông số xe (bước 3.1)")
	local soBan, soNhiemVu, maTrung, khungDung = 0, 0, false, true
	local daCo: { [string]: boolean } = {}
	for _, x in ThongSoXe.DS do
		if x.banCap then soBan += 1 end
		if (x :: any).nhiemVu then soNhiemVu += 1 end
		if daCo[x.ma] then maTrung = true end
		daCo[x.ma] = true
		if x.khung ~= "XeDap" and x.khung ~= "XeSo" and x.khung ~= "XeGa" then khungDung = false end
	end
	kiemTra("Bản 1.0 bán đúng 19 xe cấp 1–3", soBan == 19)
	kiemTra("Có 4 xe nhiệm vụ (5.3), không bán ở cửa hàng", soNhiemVu == 4)
	kiemTra("Không trùng mã xe", not maTrung)
	kiemTra("Mọi xe dùng 1 trong 3 khung", khungDung)
	kiemTra("Xe tặng người mới là xe đạp 0đ", (ThongSoXe.Lay("ChienMaCuaBo") :: any).gia == 0)
	kiemTra("XeService sẵn sàng", typeof(XeService.DangLai) == "function")
	kiemTra("OrderService: có nhà khách để giao (" .. OrderService.SO_NHA .. ")", OrderService.SO_NHA > 1000)
end

local function kiemTraNhiemVu()
	print("[Tự kiểm tra] Nhiệm vụ + Hộp Quà Chăm Chỉ (bước 5.3)")
	kiemTra("Kho nhiệm vụ: 9 ngày, 6 tuần", #NhiemVuChung.NGAY == 9 and #NhiemVuChung.TUAN == 6)
	local ky = NhiemVuChung.KyNgay()
	local a, b = NhiemVuChung.NhiemVuNgay(ky), NhiemVuChung.NhiemVuNgay(ky)
	local khacNhau = #a == NhiemVuChung.SO_NGAY and a[1].ma ~= a[2].ma and a[2].ma ~= a[3].ma and a[1].ma ~= a[3].ma
	kiemTra("Mỗi ngày 3 nhiệm vụ khác nhau, mọi người giống nhau", khacNhau and a[1].ma == b[1].ma and a[3].ma == b[3].ma)
	kiemTra("Mỗi tuần 3 nhiệm vụ", #NhiemVuChung.NhiemVuTuan(NhiemVuChung.KyTuan()) == NhiemVuChung.SO_TUAN)
	-- 14/12/2026 là thứ Hai: thứ Ba 15/12 cùng tuần, 23:59:59 Chủ nhật 13/12 thuộc tuần trước
	local thuHai = 1797181200 -- 14/12/2026 00:00 giờ VN (= 13/12 17:00 UTC)
	kiemTra("Tuần bắt đầu sáng thứ Hai (giờ VN)", NhiemVuChung.KyTuan(thuHai) == NhiemVuChung.KyTuan(thuHai + 86400)
		and NhiemVuChung.KyTuan(thuHai) ~= NhiemVuChung.KyTuan(thuHai - 1))
	local ds, tiLe = NhiemVuChung.ConLai({})
	kiemTra("Hộp đủ 10 món, tỉ lệ cộng lại 100%", #ds == 10 and math.abs(tiLe * #ds - 100) < 0.01)
	local xeDu = true
	for _, q in NhiemVuChung.HOP do
		if q.loai == "Xe" then
			local ts = ThongSoXe.Lay(q.ma) :: any
			if not ts or ts.banCap or not ts.nhiemVu or ts.gia <= 0 then xeDu = false end
		end
	end
	kiemTra("4 xe trong hộp có trong ThongSoXe (không bán, có giá tham chiếu)", xeDu)
	kiemTra("Sổ tay đủ 40 trang", NhiemVuChung.TONG_TRANG == 40)
	kiemTra("Remote SoTay đã tạo", ReplicatedStorage:WaitForChild("Remotes"):FindFirstChild("SoTay") ~= nil)
end

-- 5.5: 40 món đều có mô hình, đúng cỡ, nhẹ, không va chạm
local function kiemTraHang()
	print("[Tự kiểm tra] Mô hình hàng (5.5):")
	local chung, rieng = MoHinhHang.Dem()
	kiemTra(string.format("Có %d mô hình dùng chung + %d mô hình riêng (cần 25 + 4)", chung, rieng), chung == 25 and rieng == 4)
	local thieu: { string }, saiMoHinh: { string }, nang: { string }, coNhan = {}, {}, {}, true
	for ten, mh in MoHinhHang.MO_HINH do
		if #mh.khoi > 10 then
			table.insert(nang, ten)
		end
		local co = false
		for _, k in mh.khoi do
			co = co or k.nhan == true
		end
		coNhan = coNhan and co
	end
	for _, mon in NhiemVuChung.TRANG do
		local m = MoHinhHang.MON[mon.so]
		if not m then
			table.insert(thieu, tostring(mon.so))
		elseif not MoHinhHang.MO_HINH[m.mh] then
			table.insert(saiMoHinh, tostring(mon.so))
		end
	end
	kiemTra("Đủ 40 món có mô hình" .. (if #thieu > 0 then " — thiếu món " .. table.concat(thieu, ", ") else ""), #thieu == 0)
	kiemTra("Món nào cũng trỏ đúng tên mô hình" .. (if #saiMoHinh > 0 then " — sai ở món " .. table.concat(saiMoHinh, ", ") else ""),
		#saiMoHinh == 0)
	kiemTra("Mỗi mô hình ≤ 10 khối" .. (if #nang > 0 then " — quá ở " .. table.concat(nang, ", ") else ""), #nang == 0)
	kiemTra("Mô hình nào cũng có chỗ dán tem biểu tượng món", coNhan)
	-- dựng thử cả 40 món (không đưa vào workspace): khối gốc đúng cỡ, khối con nằm trong hộp bao, không va chạm, không nặng
	local loiDung: { string } = {}
	for _, mon in NhiemVuChung.TRANG do
		local ok, hop = pcall(HinhHang.TaoHop, mon.so, mon.loai, mon.icon)
		local dat = ok and hop ~= nil
		if dat then
			local h = hop :: BasePart
			local m = MoHinhHang.MON[mon.so]
			dat = m ~= nil and (h.Size - m.co).Magnitude < 0.001 and h.Transparency == 1
			local nuaCo = h.Size / 2 + Vector3.new(0.15, 0.15, 0.15)
			for _, c in h:GetChildren() do
				if c:IsA("BasePart") then
					local p = c.Position
					local ra = math.abs(p.X) > nuaCo.X or math.abs(p.Y) > nuaCo.Y or math.abs(p.Z) > nuaCo.Z
					if ra or c.CanCollide or c.CanQuery or c.CanTouch or not c.Massless or c.Anchored then
						dat = false
					end
				end
			end
			h:Destroy()
		end
		if not dat then
			table.insert(loiDung, tostring(mon.so))
		end
	end
	kiemTra("Dựng thử 40 món: đúng cỡ, nằm gọn trong hộp bao, không va chạm, không nặng"
		.. (if #loiDung > 0 then " — lỗi ở món " .. table.concat(loiDung, ", ") else ""), #loiDung == 0)
	local thungXeSo = Vector3.new(1.5, 1.3, 1.3)
	kiemTra("Chở trên xe: bánh sinh nhật buộc nóc, trà sữa treo móc, điện thoại cất thùng",
		HinhHang.CachChoTrenXe(23, "A", thungXeSo) == "noc" and HinhHang.CachChoTrenXe(12, "A", thungXeSo) == "moc"
			and HinhHang.CachChoTrenXe(56, "C", thungXeSo) == "thung")
end

local function kiemTraViTien(player: Player)
	-- Trong Studio lần mở hồ sơ đầu có thể mất tới ~1 phút (hàng đợi DataStore của Roblox); server thật nhanh hơn nhiều
	if not DuLieuNguoiChoi.ChoSanSang(player, 120) then
		warn("[Tự kiểm tra] Hồ sơ của " .. player.Name .. " chưa mở được, bỏ qua kiểm tra ví")
		return
	end
	print("[Tự kiểm tra] Ví tiền + hồ sơ của " .. player.Name)
	local truoc = EconomyService.LaySoDu(player)
	kiemTra("Cộng 1000", EconomyService.CongTien(player, 1000, "KiemTra"))
	kiemTra("Trừ 400", EconomyService.TruTien(player, 400, "KiemTra"))
	kiemTra("Trừ quá số dư bị từ chối", not EconomyService.TruTien(player, 10_000_000_000, "KiemTra"))
	kiemTra("Số tiền âm bị từ chối", not EconomyService.CongTien(player, -50, "KiemTra"))
	kiemTra("Số tiền lẻ bị từ chối", not EconomyService.CongTien(player, 10.5, "KiemTra"))
	kiemTra("Attribute Tien khớp số dư", player:GetAttribute("Tien") == EconomyService.LaySoDu(player))
	local du = DuLieuNguoiChoi.LayHoSo(player)
	kiemTra("Hồ sơ chép đúng số dư ví", du ~= nil and du.Tien == EconomyService.LaySoDu(player))
	kiemTra("Có ít nhất 1 xe và đang dùng 1 xe", du ~= nil and du.Xe[du.XeDangDung] ~= nil)
	kiemTra("Hồ sơ có mục NgayDau (5.2) đã xét người mới / người cũ", du ~= nil and typeof((du :: any).NgayDau) == "table"
		and typeof((du :: any).NgayDau.Buoc) == "number" and (du :: any).NgayDau.Buoc >= 0)
	kiemTra("Hồ sơ có mục ChamChi (5.3)", du ~= nil and typeof((du :: any).ChamChi) == "table"
		and typeof((du :: any).ChamChi.Qua) == "table" and typeof((du :: any).SoTay.DiemChamChi) == "number")
	kiemTra("Khóa giao dịch chặn bấm 2 lần", RemoteGuard.ThuKhoa(player, "Test") and not RemoteGuard.ThuKhoa(player, "Test"))
	RemoteGuard.MoKhoa(player, "Test")
	-- Trả ví về như cũ
	local chenh = EconomyService.LaySoDu(player) - truoc
	if chenh > 0 then
		EconomyService.TruTien(player, chenh, "KiemTra_HoanLai")
	end
	print("[Tự kiểm tra] Xong. Số dư hiện tại: " .. DonVi.DinhDangTien(EconomyService.LaySoDu(player)))
end

if RunService:IsStudio() then
	-- Công cụ thử dữ liệu (CHỈ có trong Studio, chỉ server gọi được): cộng tiền thử, xem tóm tắt hồ sơ
	local congCu = Instance.new("BindableFunction")
	congCu.Name = "_KiemTraDuLieu"
	congCu.OnInvoke = function(lenh: string, userId: number, soTien: number?): string
		local player = Players:GetPlayerByUserId(userId)
		if not player then
			return "không thấy người chơi"
		end
		if lenh == "CongTien" and soTien then
			EconomyService.CongTien(player, soTien, "KiemTra")
		end
		local du = DuLieuNguoiChoi.LayHoSo(player)
		if not du then
			return "hồ sơ chưa mở"
		end
		-- 5.3: cộng điểm Chăm Chỉ để thử mở hộp (chỉ Studio; game thật chỉ có điểm từ nhiệm vụ)
		if lenh == "ThemDiem" and soTien then
			local st = (du :: any).SoTay
			st.DiemChamChi = math.max(0, math.floor(st.DiemChamChi + soTien))
			player:SetAttribute("DiemChamChi", st.DiemChamChi)
			return "điểm Chăm Chỉ: " .. st.DiemChamChi
		end
		-- Studio: xóa quà Hộp Quà Chăm Chỉ đã mở (gỡ xe nhiệm vụ đang cất, tem, còi) để thử mở hộp lại từ đầu
		if lenh == "XoaHop" then
			local cc = (du :: any).ChamChi
			for ma, x in du.Xe do
				if (x :: any).NguonGoc == "NhiemVu" and ma ~= du.XeDangDung then
					du.Xe[ma] = nil
				end
			end
			cc.Qua, cc.SoHop, cc.TemDung, cc.CoiDung = {}, 0, "", ""
			player:SetAttribute("HopConLai", #NhiemVuChung.HOP)
			return "đã xóa quà trong hộp · xuống xe rồi lên lại để gỡ tem / còi"
		end
		-- 5.5: bày 40 món thành 5 hàng trước mặt để duyệt mô hình (gọi lại lần nữa để dọn)
		if lenh == "XemHang" then
			local cu = workspace:FindFirstChild("_XemHang")
			if cu then
				cu:Destroy()
				return "đã dọn dãy hàng mẫu"
			end
			local nv = player.Character
			local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
			if not hrp then
				return "nhân vật chưa có"
			end
			local thu = Instance.new("Folder")
			thu.Name = "_XemHang"
			local huong = CFrame.new(hrp.Position) * CFrame.Angles(0, select(2, hrp.CFrame:ToEulerAnglesYXZ()), 0)
			for i, mon in NhiemVuChung.TRANG do
				local hang, cot = (i - 1) // 8, (i - 1) % 8
				local hop = HinhHang.TaoHop(mon.so, mon.loai, mon.icon)
				hop.Name = string.format("Mon%d", mon.so)
				hop.Anchored = true
				hop.CFrame = huong * CFrame.new((cot - 3.5) * 3, -2.9 + hop.Size.Y / 2, -8 - hang * 3.5) * CFrame.Angles(0, math.pi, 0)
				local bang = Instance.new("BillboardGui") -- số + tên món nổi trên đầu, để đối chiếu danh sách
				bang.Size = UDim2.fromOffset(120, 30)
				bang.StudsOffset = Vector3.new(0, hop.Size.Y / 2 + 0.6, 0)
				bang.MaxDistance = 40
				local t = Instance.new("TextLabel")
				t.BackgroundTransparency = 1
				t.Size = UDim2.fromScale(1, 1)
				t.TextScaled = true
				t.TextColor3 = Color3.new(1, 1, 1)
				t.TextStrokeTransparency = 0.3
				t.Text = string.format("%d · %s", mon.so, mon.ten)
				t.Parent = bang
				bang.Parent = hop
				hop.Parent = thu
			end
			thu.Parent = workspace
			return "đã bày 40 món (5 hàng × 8) trước mặt · gọi \"XemHang\" lần nữa để dọn"
		end
		local soXe = 0
		local xe = du.Xe[du.XeDangDung]
		for _ in du.Xe do
			soXe += 1
		end
		return string.format("tiền %d · %d xe (đang dùng %s, biển %s) · Ga giới hạn %s · đã chơi %d giây · phiên bản %d",
			du.Tien, soXe, if xe then xe.Mau else "?", if xe then xe.BienSo else "?", tostring(du.CaiDat.GaGioiHan),
			du.DongHo.TgChoi, du.PhienBan)
	end
	congCu.Parent = ServerStorage

	kiemTraDonViVaRemoteGuard()
	kiemTraXe()
	kiemTraNhiemVu()
	kiemTraHang()
	Players.PlayerAdded:Connect(kiemTraViTien)
	for _, player in Players:GetPlayers() do
		task.spawn(kiemTraViTien, player)
	end
end

print("[ShipStory] Server đã khởi động — EconomyService, RemoteGuard, DonVi, DuLieuNguoiChoi sẵn sàng")
