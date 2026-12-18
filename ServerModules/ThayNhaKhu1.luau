--!strict
-- ThayNhaKhu1 (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ (chỉ chạy ở Edit), bước 5.6 (#55, #146)
-- Thay khối nhà ống thô "NhaOng" (Part) bằng mẫu nhà dựng sẵn: ProceduralModel "NhaOng" dùng 1 máy dựng trong ServerModules/MauNha.
--   • Chỉ thay nhà ống CÓ MẶT TIỀN ra phố (Attribute MatTien). Nhà nằm sâu trong lõi khối giữ khối thô (D2).
--   • Thân nhà giữ đúng kích thước khối cũ → tường, va chạm, chỗ đứng chủ quán / vòng lấy hàng (OrderService dò tường) không đổi.
--   • Màu sơn + kiểu tầng 1 chọn theo MÃ NHÀ nên dựng lại bao nhiêu lần cũng ra y hệt.
--   • Tầng 1: phần lớn là cửa hàng mở bán theo phố nghề, có chủ quán + khách, 22:00–06:00 kéo cửa cuốn (#147, MauCuaHang).
--   • Nhà vào được (điểm "vao" trong DiemKhu1, #54) luôn là cửa hàng mở, bán đúng loại của điểm (nội thất thật ở Phần 4).
--   • Biển số nhà dời lên ngay trên cửa tầng 1, sát mép nhà (cũ ở giữa cửa, bị cửa cuốn che).
--   • Mặt tiền bị khối nhà khác đè lên (bản đồ có khối chồng nhau) thì tầng 1 đóng cửa, không mở hàng.
--   • Lưu vị trí khối thô cũ (CFTho, CoTho) để TraLai trả đúng y nguyên; MatTien tính theo trục khối đó.
-- Cách chạy (thanh lệnh Studio hoặc execute):
--   require(game.ServerStorage.ServerModules.ThayNhaKhu1:Clone()).Thay({ pho = "Hàng Bạc" })  -- 1 phố
--   require(game.ServerStorage.ServerModules.ThayNhaKhu1:Clone()).Thay({})                     -- cả Khu 1
--   require(game.ServerStorage.ServerModules.ThayNhaKhu1:Clone()).TraLai({ pho = "Hàng Bạc" }) -- trả lại khối thô
--   require(game.ServerStorage.ServerModules.ThayNhaKhu1:Clone()).DungLai({})                  -- dựng lại sau khi sửa MauNhaChung
--   require(game.ServerStorage.ServerModules.ThayNhaKhu1:Clone()).TrangTriLoi()                -- sơn nhà trong lõi khối (BoTrangTriLoi để bỏ)
--   require(game.ServerStorage.ServerModules.ThayNhaKhu1:Clone()).GomO()                       -- gom nhà theo ô + SLIM (BoGomO để bỏ)
-- Đơn vị studs (1 stud = 0,28 m).

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ThayNha = {}

local MO_DUN = ServerStorage:WaitForChild("ServerModules")
local MAU_NHA = MO_DUN:WaitForChild("MauNha")
local C = require((MAU_NHA:WaitForChild("MauNhaChung") :: ModuleScript):Clone()) :: any

export type TuyChon = {
	pho: string?, -- chỉ thay nhà của 1 phố (Attribute "Pho"); bỏ trống = cả Khu 1
	ma: { number }?, -- chỉ thay các mã nhà này
}

-- Chọn mẫu (#146 D1, 8 mẫu) theo số tầng, bề ngang mặt tiền (studs), tên phố; ngẫu nhiên riêng theo mã nhà (cố định)
-- Khu phố Pháp (quanh Hồ Gươm, Tràng Tiền): nhà ≤ 4 tầng dùng mẫu Pháp; nơi khác 6% nhà 2–3 tầng cũng kiểu Pháp.
local PHO_PHAP: { [string]: boolean } = {
	["Tràng Tiền"] = true, ["Ngô Quyền"] = true, ["Lý Thái Tổ"] = true, ["Lê Thái Tổ"] = true, ["Nhà Chung"] = true,
	["Lý Quốc Sư"] = true, ["Hàng Khay"] = true, ["Đinh Lễ"] = true, ["Tông Đản"] = true, ["Lê Phụng Hiểu"] = true,
	["Phủ Doãn"] = true, ["Quang Trung"] = true, ["Lê Lai"] = true, ["Hồ Hoàn Kiếm"] = true, ["Đinh Tiên Hoàng"] = true,
	["Nhà Thờ"] = true, ["Báo Khánh"] = true, ["Lê Thạch"] = true, ["Trần Nguyên Hãn"] = true, ["Lý Đạo Thành"] = true,
}
-- Phố lớn, đường rộng: nhà ≥ 5 tầng 40% mặt kính (nơi khác 10%)
local PHO_LON: { [string]: boolean } = {
	["Trần Quang Khải"] = true, ["Trần Nhật Duật"] = true, ["Tràng Thi"] = true, ["Phùng Hưng"] = true, ["Hàng Đậu"] = true,
	["Đinh Tiên Hoàng"] = true, ["Lê Thái Tổ"] = true, ["Hàng Bông"] = true, ["Nguyễn Hữu Huân"] = true, ["Hàng Đường"] = true,
}

local function chonMau(ma: number, tang: number, rong: number, pho: string?): string
	local ng = Random.new(ma + 7)
	local r = ng:NextNumber()
	local phap = pho ~= nil and PHO_PHAP[pho] == true
	local lon = pho ~= nil and PHO_LON[pho] == true
	if tang >= 6 then
		return "KhoiCao"
	elseif rong >= 30 then
		return "NhaNhieuGian"
	elseif phap and tang <= 4 then
		return "NhaPhap"
	elseif rong < 10 and tang >= 3 then
		return "NhaSieuMong"
	elseif tang >= 5 and r < (if lon then 0.4 else 0.1) then
		return "NhaKinh"
	elseif (tang == 2 or tang == 3) and r < 0.06 then
		return "NhaPhap"
	elseif tang <= 2 then
		return "NhaCo"
	elseif tang == 3 then
		return "Nha3Tang"
	end
	return "Nha5Tang"
end

-- Kiểu tầng 1 theo mã nhà (#147: ban ngày phần lớn tầng 1 là cửa hàng mở):
--   nhà thường 75% cửa hàng mở, 10% cửa cuốn, 8% cửa sắt xếp, 7% cửa gỗ · nhà cổ 80% cửa hàng mở, 20% cửa gỗ
local function chonTang1(ng: Random, mau: string): number
	local r = ng:NextNumber()
	if mau == "NhaCo" then
		return if r < 0.8 then 2 else 4
	end
	if r < 0.75 then
		return 2
	elseif r < 0.85 then
		return 1
	elseif r < 0.93 then
		return 3
	end
	return 4
end

-- Phố nghề (#58, phố cổ "phố nào món nấy"): 60% cửa hàng trên phố bán đúng món của phố, còn lại theo tỉ lệ chung
local PHO_NGHE: { [string]: { string } } = {
	["Hàng Bạc"] = { "DoBac" },
	["Hàng Mã"] = { "DenLong" },
	["Lương Văn Can"] = { "DenLong" },
	["Hàng Đường"] = { "BanhKeo" },
	["Hàng Buồm"] = { "BanhKeo" },
	["Hàng Bông"] = { "VaiVoc", "QuanAo" },
	["Hàng Gai"] = { "VaiVoc", "QuanAo" },
	["Hàng Vải"] = { "VaiVoc" },
	["Hàng Chiếu"] = { "VaiVoc" },
	["Hàng Đào"] = { "QuanAo" },
	["Hàng Ngang"] = { "QuanAo" },
	["Hàng Thiếc"] = { "GiaDung" },
	["Hàng Đồng"] = { "GiaDung" },
	["Hàng Quạt"] = { "DoDien" },
	["Hàng Bè"] = { "HoaQua" },
	["Hàng Cá"] = { "HoaQua", "TapHoa" },
	["Hàng Giầy"] = { "GiayDep" },
	["Mã Mây"] = { "QuanAn", "CaPhe" },
	["Tạ Hiện"] = { "QuanAn" },
	["Hàng Mành"] = { "QuanAn" },
}
-- tỉ lệ chung (cộng 100)
local TI_LE_HANG: { { any } } = {
	{ "TapHoa", 18 }, { "QuanAo", 13 }, { "QuanAn", 14 }, { "CaPhe", 10 }, { "GiayDep", 9 }, { "HoaQua", 8 },
	{ "DoDien", 8 }, { "BanhKeo", 6 }, { "DenLong", 5 }, { "VaiVoc", 5 }, { "GiaDung", 4 },
}
-- quán mở cả đêm (không kéo cửa cuốn): quán ăn đêm, tạp hóa, cà phê
local DEM_MO: { [string]: number } = { QuanAn = 0.4, TapHoa = 0.25, CaPhe = 0.2 }

local function chonLoaiHang(ng: Random, pho: string?): string
	local nghe = pho and PHO_NGHE[pho]
	if nghe and ng:NextNumber() < 0.6 then
		return nghe[ng:NextInteger(1, #nghe)]
	end
	local r = ng:NextNumber() * 100
	for _, d in TI_LE_HANG do
		r -= d[2]
		if r <= 0 then
			return d[1]
		end
	end
	return "TapHoa"
end

-- Nhà vào được (#54): loại hàng theo tên / nhóm điểm trong DiemKhu1
local function loaiHangDiem(ten: string, nhom: string): string
	local t = string.lower(ten)
	if t:find("cà phê") or t:find("trà sữa") or t:find("bánh mì") or t:find("tiệm bánh") or t:find("kem") then
		return "CaPhe"
	elseif nhom:find("đồ ăn") then
		return "QuanAn"
	elseif t:find("chăn") or t:find("lụa") then
		return "VaiVoc"
	elseif t:find("thiếc") or t:find("đồng") then
		return "GiaDung"
	elseif t:find("đèn lồng") then
		return "DenLong"
	elseif t:find("bạc") then
		return "DoBac"
	elseif t:find("hoa quả") then
		return "HoaQua"
	elseif t:find("quần áo") then
		return "QuanAo"
	elseif t:find("điện") or t:find("laptop") then
		return "DoDien"
	end
	return "TapHoa"
end

-- mã nhà vào được → loại hàng
local function maVaoDuoc(): { [number]: string }
	local t: { [number]: string } = {}
	local ok, Diem = pcall(function()
		return require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DiemKhu1") :: ModuleScript):Clone()) :: any
	end)
	if ok and Diem then
		for _, d in Diem.diem do
			if d[4] == "vao" and typeof(d[5]) == "number" then
				t[d[5]] = loaiHangDiem(tostring(d[3]), tostring(d[2]))
			end
		end
	end
	return t
end

-- Duyệt các nhóm nhà ống thoả tuỳ chọn
local function duyet(tc: TuyChon, lam: (Model) -> ())
	assert(not RunService:IsRunning(), "Chỉ chạy công cụ ở chế độ Edit, không chạy khi đang Play")
	local khu = workspace:FindFirstChild("Khu1")
	local thuMuc = khu and khu:FindFirstChild("Nha")
	assert(thuMuc, "Chưa có Workspace.Khu1.Nha")
	local chiMa: { [number]: boolean }? = nil
	if tc.ma then
		local t: { [number]: boolean } = {}
		for _, m in tc.ma do
			t[m] = true
		end
		chiMa = t
	end
	local dem = 0
	for _, m in thuMuc:GetDescendants() do
		if not m:IsA("Model") or m:GetAttribute("LoaiNha") ~= "NhaOng" or not m:GetAttribute("MatTien") then
			continue
		end
		if tc.pho and m:GetAttribute("Pho") ~= tc.pho then
			continue
		end
		local ma = m:GetAttribute("MaNha")
		if chiMa and not (typeof(ma) == "number" and chiMa[ma]) then
			continue
		end
		lam(m)
		dem += 1
		if dem % 200 == 0 then
			task.wait()
		end
	end
end

-- Pháp tuyến mặt tiền + bề ngang + chiều sâu của khối thô (MatTien: 1 = +X, 2 = −X, 3 = +Z, 4 = −Z của khối)
local function matTien(cf: CFrame, s: Vector3, mat: number): (Vector3, number, number)
	local R, Z = cf.RightVector, -cf.LookVector
	if mat == 1 then
		return R, s.Z, s.X
	elseif mat == 2 then
		return -R, s.Z, s.X
	elseif mat == 3 then
		return Z, s.X, s.Z
	end
	return -Z, s.X, s.Z
end

-- Nhà thay bằng bản đầu (18/12) chưa lưu CFTho: dựng lại khối thô sao cho MatTien vẫn đúng.
-- Hướng mặt tiền thật lấy theo biển số gốc (BienCF, DungKhu1 đặt biển nhìn ra phố), khớp vào 1 trong 4 mặt của hộp.
local function khoiThoCu(m: Model, pm: ProceduralModel): (CFrame, Vector3)
	local P, S = pm.WorldPivot, pm.Size
	local n = P.LookVector
	local bs = m:FindFirstChild("BienSoNha")
	local cu = bs and bs:GetAttribute("BienCF")
	if typeof(cu) == "CFrame" then
		local tot, chon = -2, n
		for _, v in { P.LookVector, -P.LookVector, P.RightVector, -P.RightVector } do
			if v:Dot(cu.LookVector) > tot then
				tot, chon = v:Dot(cu.LookVector), v
			end
		end
		n = chon
	end
	local w, d = S.X, S.Z
	if math.abs(n:Dot(P.RightVector)) > 0.7 then
		w, d = S.Z, S.X
	end
	local mat = (m:GetAttribute("MatTien") :: number?) or 4
	local goc = CFrame.lookAt(P.Position, P.Position + n)
	for k = 0, 3 do
		local cf = goc * CFrame.Angles(0, k * math.pi / 2, 0)
		local co = if k % 2 == 0 then Vector3.new(w, S.Y, d) else Vector3.new(d, S.Y, w)
		local n1 = matTien(cf, co, mat)
		if n1:Dot(n) > 0.99 then
			return cf, co
		end
	end
	return goc, Vector3.new(w, S.Y, d)
end

-- Đếm số điểm (trên 7 điểm dọc mặt tiền, cao ngang người, cách tường 1,5 stud) KHÔNG bị khối nhà khác đè
local function laKhoiNha(q: BasePart): boolean
	local a: Instance? = q.Parent
	while a and a ~= workspace do
		if a:IsA("Model") and a:GetAttribute("MaNha") ~= nil then
			return true
		end
		a = a.Parent
	end
	return false
end

local function matTienThoang(m: Model, pivot: CFrame, kt: Vector3): number
	local tham = OverlapParams.new()
	tham.FilterType = Enum.RaycastFilterType.Exclude
	tham.FilterDescendantsInstances = { m }
	local trong = 0
	for i = 1, 7 do
		local x = -kt.X / 2 + kt.X * (i - 0.5) / 7
		local o = pivot * CFrame.new(x, -kt.Y / 2 + C.CHAN + 4, -kt.Z / 2 - 1.5)
		local chan = false
		for _, q in workspace:GetPartBoundsInBox(o, Vector3.new(0.5, 2, 2), tham) do
			if q.CanCollide and laKhoiNha(q) then
				chan = true
				break
			end
		end
		if not chan then
			trong += 1
		end
	end
	return trong
end

-- Đặt biển số nhà ngay trên cửa tầng 1, sát mép nhà (giữ bên trái / phải như cũ)
local function datBienSo(m: Model, pivot: CFrame, kt: Vector3)
	local bs = m:FindFirstChild("BienSoNha")
	if not (bs and bs:IsA("BasePart")) then
		return
	end
	if bs:GetAttribute("BienCF") == nil then
		bs:SetAttribute("BienCF", bs.CFrame) -- chỗ cũ, để TraLai
	end
	local cu = bs:GetAttribute("BienCF") :: CFrame
	local ben = if pivot:PointToObjectSpace(cu.Position).X >= 0 then 1 else -1
	local x = ben * math.max(0, kt.X / 2 - 1.5)
	local viTri = pivot:PointToWorldSpace(Vector3.new(x, -kt.Y / 2 + C.CHAN + C.Y_BIEN_SO, -kt.Z / 2 - C.NHO_BIEN_SO - 0.06))
	bs.CFrame = CFrame.lookAt(viTri, viTri + pivot.LookVector)
end

function ThayNha.Thay(tc: TuyChon): string
	local vao = maVaoDuoc()
	local soThay, theoMau = 0, {} :: { [string]: number }
	duyet(tc, function(m: Model)
		local tho = m:FindFirstChild("NhaOng")
		if not (tho and tho:IsA("BasePart")) then
			return -- đã thay rồi
		end
		local ma = m:GetAttribute("MaNha") :: number
		local tang = (m:GetAttribute("SoTang") :: number?) or 3
		local n, w, d = matTien(tho.CFrame, tho.Size, m:GetAttribute("MatTien") :: number)
		local pivot = CFrame.lookAt(tho.Position, tho.Position + n)
		local mau = chonMau(ma, tang, w, m:GetAttribute("Pho") :: string?)
		local ng = Random.new(ma)
		local kieu = chonTang1(ng, mau)
		-- mặt tiền bị nhà khác đè lên (khối nhà trên bản đồ chồng nhau) thì không mở cửa hàng: không ai thấy, tốn khối
		local thoang = matTienThoang(m, pivot, Vector3.new(w, tho.Size.Y, d)) >= 5
		if kieu == 2 and not thoang then
			kieu = 1
		end
		local loaiHang = chonLoaiHang(ng, m:GetAttribute("Pho") :: string?)
		local demMo = ng:NextNumber() < (DEM_MO[loaiHang] or 0)
		if vao[ma] then
			kieu, loaiHang, demMo = 2, vao[ma], false
		end
		local pm = Instance.new("ProceduralModel")
		pm.Name = "NhaOng"
		pm:SetAttribute("Tang", tang)
		pm:SetAttribute("Son", ng:NextInteger(1, #C.MAU_SON))
		pm:SetAttribute("KieuTang1", kieu)
		pm:SetAttribute("LoaiHang", loaiHang)
		pm:SetAttribute("DemMo", demMo)
		pm:SetAttribute("MatThoang", thoang)
		pm:SetAttribute("Hat", ma % 1000003)
		pm:SetAttribute("MauTho", tho.Color) -- màu khối thô cũ, để TraLai
		pm:SetAttribute("CFTho", tho.CFrame) -- vị trí + hướng khối thô cũ (MatTien tính theo trục khối này), để TraLai
		pm:SetAttribute("CoTho", tho.Size)
		pm.Generator = MAU_NHA:FindFirstChild(mau) :: ModuleScript
		pm.Size = Vector3.new(w, tho.Size.Y, d)
		pm.WorldPivot = pivot
		pm.Parent = m
		tho:Destroy()
		datBienSo(m, pivot, pm.Size)
		soThay += 1
		theoMau[mau] = (theoMau[mau] or 0) + 1
	end)
	local ct = {}
	for k, v in theoMau do
		table.insert(ct, k .. " " .. v)
	end
	return string.format("Đã thay %d nhà (%s)", soThay, table.concat(ct, ", "))
end

-- Trả lại khối thô (cùng kích thước, màu cũ) + biển số về chỗ cũ
function ThayNha.TraLai(tc: TuyChon): string
	local so = 0
	duyet(tc, function(m: Model)
		local pm = m:FindFirstChild("NhaOng")
		if not (pm and pm:IsA("ProceduralModel")) then
			return
		end
		local p = Instance.new("Part")
		p.Name = "NhaOng"
		p.Anchored = true
		p.CastShadow = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Material = Enum.Material.SmoothPlastic
		p.Color = (pm:GetAttribute("MauTho") :: Color3?) or Color3.fromRGB(220, 210, 190)
		local cfTho, coTho = pm:GetAttribute("CFTho"), pm:GetAttribute("CoTho")
		if typeof(cfTho) == "CFrame" and typeof(coTho) == "Vector3" then
			p.CFrame, p.Size = cfTho, coTho
		else
			p.CFrame, p.Size = khoiThoCu(m, pm)
		end
		p.Parent = m
		pm:Destroy()
		m.PrimaryPart = p
		local bs = m:FindFirstChild("BienSoNha")
		local cu = bs and bs:GetAttribute("BienCF")
		if bs and bs:IsA("BasePart") and typeof(cu) == "CFrame" then
			bs.CFrame = cu
			bs:SetAttribute("BienCF", nil)
		end
		so += 1
	end)
	return string.format("Đã trả lại %d khối nhà thô", so)
end

-- Dựng lại các nhà đã thay (sau khi sửa MauNhaChung / MauCuaHang; sửa 1 file mẫu thì Studio tự dựng lại, không cần lệnh này)
function ThayNha.DungLai(tc: TuyChon): string
	-- báo các máy dựng nạp lại file chung MauNhaChung / MauCuaHang (xem đầu file NhaCo / Nha3Tang / Nha5Tang)
	for _, ten in { "MauNhaChung", "MauCuaHang" } do
		local chung = MAU_NHA:FindFirstChild(ten)
		if chung then
			chung:SetAttribute("PhienBan", ((chung:GetAttribute("PhienBan") :: number?) or 0) + 1)
		end
	end
	local so = 0
	duyet(tc, function(m: Model)
		local pm = m:FindFirstChild("NhaOng")
		if pm and pm:IsA("ProceduralModel") then
			-- ForceGeneration chỉ chạy khi có thông số đổi: đổi Hat rồi trả lại để đánh dấu "cần dựng lại"
			local hat = pm:GetAttribute("Hat")
			if typeof(hat) == "number" then
				pm:SetAttribute("Hat", hat + 1)
				pm:SetAttribute("Hat", hat)
			end
			pm:ForceGeneration()
			so += 1
		end
	end)
	return string.format("Đã cho dựng lại %d nhà", so)
end

-- ============ NHÀ TRONG LÕI KHỐI (D2): giữ khối hộp, chỉ sơn tường + bồn nước trên mái ============
local function nhaLoi(): { Model }
	local ds = {}
	local thuMuc = workspace:FindFirstChild("Khu1") and workspace.Khu1:FindFirstChild("Nha")
	assert(thuMuc, "Chưa có Workspace.Khu1.Nha")
	for _, m in thuMuc:GetDescendants() do
		if m:IsA("Model") and m:GetAttribute("LoaiNha") == "NhaOng" and not m:GetAttribute("MatTien") then
			table.insert(ds, m)
		end
	end
	return ds
end

function ThayNha.TrangTriLoi(): string
	assert(not RunService:IsRunning(), "Chỉ chạy công cụ ở chế độ Edit")
	local so, bon = 0, 0
	for i, m in nhaLoi() do
		local p = m:FindFirstChild("NhaOng")
		if not (p and p:IsA("BasePart")) or p:GetAttribute("MauTho") ~= nil then
			continue
		end
		local ma = (m:GetAttribute("MaNha") :: number?) or 0
		local ng = Random.new(ma + 13)
		p:SetAttribute("MauTho", p.Color)
		p:SetAttribute("VatLieuTho", p.Material.Name)
		p.Color = C.MAU_SON[ng:NextInteger(1, 10)]
		p.Material = Enum.Material.Plaster
		so += 1
		if ng:NextNumber() < 0.4 and p.Size.X > 7 and p.Size.Z > 7 then
			local b = Instance.new("Part")
			b.Name = "BonNuocLoi"
			b.Shape = Enum.PartType.Cylinder
			b.Anchored = true
			b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = false, false, false, false
			b.Material = Enum.Material.Metal
			b.Color = Color3.fromRGB(205, 208, 212)
			b.Size = Vector3.new(4, 2.6, 2.6)
			local lech = Vector3.new(ng:NextNumber(-0.25, 0.25) * p.Size.X, 0, ng:NextNumber(-0.25, 0.25) * p.Size.Z)
			b.CFrame = p.CFrame * CFrame.new(lech + Vector3.new(0, p.Size.Y / 2 + 1.3, 0))
			b.Parent = m
			bon += 1
		end
		if i % 300 == 0 then
			task.wait()
		end
	end
	return string.format("Đã sơn %d nhà trong lõi khối, thêm %d bồn nước", so, bon)
end

function ThayNha.BoTrangTriLoi(): string
	local so = 0
	for _, m in nhaLoi() do
		local p = m:FindFirstChild("NhaOng")
		if p and p:IsA("BasePart") and p:GetAttribute("MauTho") ~= nil then
			p.Color = p:GetAttribute("MauTho") :: Color3
			local vl = p:GetAttribute("VatLieuTho")
			p.Material = (Enum.Material :: any)[vl] or Enum.Material.SmoothPlastic
			p:SetAttribute("MauTho", nil)
			p:SetAttribute("VatLieuTho", nil)
			so += 1
		end
		local b = m:FindFirstChild("BonNuocLoi")
		if b then
			b:Destroy()
		end
	end
	return string.format("Đã trả lại %d nhà trong lõi khối", so)
end

-- ============ GOM NHÀ THEO Ô + NHÀ XA GIẢN LƯỢC (SLIM) ============
-- Roblox khuyên: bật SLIM cho Model gom nhiều nhà gần nhau, không bật cho từng nhà (hàng nghìn Model SLIM làm nặng máy).
-- Gom mọi nhóm nhà (trừ nhà tập thể: DiTrongNha làm mờ tường khi vào trong) vào Model "O_<x>_<z>" ô 400 × 400 studs.
-- Nhóm nhà nhớ thư mục cũ trong Attribute "CumCu" để BoGomO trả lại. Code game đều duyệt Khu1.Nha bằng GetDescendants nên không ảnh hưởng.
-- SLIM chỉ chạy khi place đã lưu lên Roblox và bật Team Create (anh bật); chưa bật thì nhà vẫn hiện bình thường.
local O = 400

function ThayNha.GomO(): string
	assert(not RunService:IsRunning(), "Chỉ chạy công cụ ở chế độ Edit")
	local thuMuc = workspace:FindFirstChild("Khu1") and workspace.Khu1:FindFirstChild("Nha")
	assert(thuMuc, "Chưa có Workspace.Khu1.Nha")
	local ds: { Model } = {}
	for _, cum in thuMuc:GetChildren() do
		if cum:IsA("Folder") then
			for _, m in cum:GetChildren() do
				if m:IsA("Model") and m:GetAttribute("MaNha") ~= nil and m:GetAttribute("LoaiNha") ~= "TapThe" then
					table.insert(ds, m)
				end
			end
		end
	end
	local oTheoTen: { [string]: Model } = {}
	for _, o in thuMuc:GetChildren() do
		if o:IsA("Model") and string.sub(o.Name, 1, 2) == "O_" then
			oTheoTen[o.Name] = o
		end
	end
	for i, m in ds do
		local p = m:GetPivot().Position
		local ten = string.format("O_%d_%d", math.floor(p.X / O), math.floor(p.Z / O))
		local o = oTheoTen[ten]
		if not o then
			local moi = Instance.new("Model")
			moi.Name = ten
			moi.LevelOfDetail = Enum.ModelLevelOfDetail.SLIM
			moi.Parent = thuMuc
			oTheoTen[ten] = moi
			o = moi
		end
		m:SetAttribute("CumCu", (m.Parent :: Instance).Name)
		m.Parent = o
		if i % 200 == 0 then
			task.wait()
		end
	end
	local soO = 0
	for _ in oTheoTen do
		soO += 1
	end
	return string.format("Đã gom %d nhóm nhà vào %d ô SLIM", #ds, soO)
end

function ThayNha.BoGomO(): string
	local thuMuc = workspace:FindFirstChild("Khu1") and workspace.Khu1:FindFirstChild("Nha")
	assert(thuMuc, "Chưa có Workspace.Khu1.Nha")
	local so = 0
	for _, o in thuMuc:GetChildren() do
		if o:IsA("Model") and string.sub(o.Name, 1, 2) == "O_" then
			for _, m in o:GetChildren() do
				local cu = m:GetAttribute("CumCu")
				local cum = typeof(cu) == "string" and thuMuc:FindFirstChild(cu)
				if cum then
					m:SetAttribute("CumCu", nil)
					m.Parent = cum
					so += 1
				end
			end
			if #o:GetChildren() == 0 then
				o:Destroy()
			end
			task.wait()
		end
	end
	return string.format("Đã trả %d nhóm nhà về thư mục cũ", so)
end

return ThayNha
