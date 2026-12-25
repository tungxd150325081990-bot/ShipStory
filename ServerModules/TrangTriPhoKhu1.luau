--!strict
-- TrangTriPhoKhu1 (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ DỰNG, chỉ chạy trong Studio (Edit) — bước 5.6 Phần 3 (#146 D6)
-- Chạy (thanh lệnh hoặc execute):
--   require(game.ServerStorage.ServerModules.TrangTriPhoKhu1:Clone()).CotDien()  -- cột điện dọc phố (Workspace/Khu1/CotDien)
--   require(game.ServerStorage.ServerModules.TrangTriPhoKhu1:Clone()).XeNgo()    -- xe máy dựng dọc tường trước cửa nhà trong ngõ
--   require(game.ServerStorage.ServerModules.TrangTriPhoKhu1:Clone()).BoXeNgo()  -- bỏ hết xe dựng trong ngõ
-- • Cột điện bê tông trên vỉa hè sát bó vỉa, 1 bên mỗi đoạn phố (loại 1–3 trong Shared/BanDoKhu1), cách ~100 studs (≈ 28 m),
--   tránh ngã tư, nhà, đèn đường, biển, đèn tín hiệu. Không va chạm (như cột đèn). Mỗi cột có 3 Attachment "Day1..3"
--   + Attribute Doan / Thu: Client/DayDien nối dây điện (Beam) giữa 2 cột liền nhau, chỉ ở Hiệu ứng Vừa / Cao (D6).
-- • Cột gom vào Model ô 400 × 400 studs bật SLIM (tĩnh, không sửa lúc chạy).
-- • Xe dựng: khối thô 5 khối, không va chạm (không chặn lối ngõ hẹp), đặt vào Model "XeDung" trong nhóm nhà.
-- Đơn vị studs (1 stud = 0,28 m).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TrangTri = {}

local CACH = 100 -- studs giữa 2 cột (≈ 28 m)
local CACH_DAU = 20
local TRANH_NGA_TU = 18
local CAO_COT = 22 -- ≈ 6,2 m
local MAU_COT = Color3.fromRGB(160, 160, 154)
local MAU_SAT = Color3.fromRGB(60, 62, 66)
local O = 400 -- cạnh ô gom SLIM

local function khoi(ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material, cha: Instance, hinh: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = kt
	p.CFrame = cf
	p.Color = mau
	p.Material = vl
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if hinh then
		p.Shape = hinh
	end
	p.Parent = cha
	return p
end

-- ===================== CỘT ĐIỆN =====================
-- 25/12 (#160): bỏ cột điện + dây trên các phố vòng quanh Hồ Gươm cho gọn (số thứ tự trong BanDoKhu1.doan)
local BO_QUANH_HO: { [number]: boolean } = {
	[117] = true, [118] = true, [238] = true, [239] = true, [352] = true, [419] = true, -- Lê Thái Tổ
	[183] = true, [184] = true, [185] = true, [186] = true, [236] = true, [237] = true, [240] = true, [387] = true, -- Đinh Tiên Hoàng
	[38] = true, -- Hàng Khay
}
function TrangTri.CotDien(): string
	assert(not RunService:IsRunning(), "Chỉ chạy công cụ ở chế độ Edit")
	local BanDo = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BanDoKhu1") :: ModuleScript) :: any
	local khu = workspace:WaitForChild("Khu1")
	local cu = khu:FindFirstChild("CotDien")
	if cu then
		cu:Destroy()
	end
	local thuMuc = Instance.new("Folder")
	thuMuc.Name = "CotDien"

	local matDat: { Instance } = {}
	for _, ten in { "ViaHe", "Duong", "BoVia", "NenLot" } do
		local f = khu:FindFirstChild(ten)
		if f then
			table.insert(matDat, f)
		end
	end
	local thamSoDat = RaycastParams.new()
	thamSoDat.FilterType = Enum.RaycastFilterType.Include
	thamSoDat.FilterDescendantsInstances = matDat
	local viaHe = khu:FindFirstChild("ViaHe") :: Instance

	local daDung: { Model } = {}
	local vatCan: { Instance } = {}
	for _, ten in { "Nha", "BienPho", "DenTinHieu", "DiemChucNang", "NhaTro", "Ho", "QuayDau", "DenDuong" } do
		local f = khu:FindFirstChild(ten)
		if f then
			table.insert(vatCan, f)
		end
	end
	local thamSoCan = OverlapParams.new()
	thamSoCan.FilterType = Enum.RaycastFilterType.Include
	thamSoCan.FilterDescendantsInstances = vatCan

	-- nút giao ≥ 3 nhánh
	local bac: { [number]: number } = {}
	for _, d in BanDo.doan do
		bac[d[1]] = (bac[d[1]] or 0) + 1
		bac[d[2]] = (bac[d[2]] or 0) + 1
	end
	local ngaTu: { Vector2 } = {}
	for i, n in BanDo.nut do
		if (bac[i] or 0) >= 3 then
			table.insert(ngaTu, Vector2.new(n[1], n[2]))
		end
	end
	local function ganNgaTu(p: Vector2, r: number): boolean
		for _, q in ngaTu do
			if (p - q).Magnitude < r then
				return true
			end
		end
		return false
	end
	local function doMat(x: number, z: number): RaycastResult?
		return workspace:Raycast(Vector3.new(x, 80, z), Vector3.new(0, -120, 0), thamSoDat)
	end

	local soCot, boQua = 0, 0
	-- lưới 25 studs các cột đã dựng: 2 đoạn bản đồ chồng nhau trên cùng 1 phố không mọc 2 hàng cột
	local luoi: { [string]: { Vector2 } } = {}
	local CACH_TOI_THIEU = 25
	-- Phần lớn khối nhà (ProceduralModel) và đèn đường có CanQuery = false nên GetPartBoundsInBox không thấy:
	-- tự kiểm tra bằng hộp nhà (mặt tiền −Z nhô ban công / mái hiên ≤ 3,8) và chân đèn đường.
	local O_NHA = 64
	local hopNha: { [string]: { { cf: CFrame, w: number, d: number } } } = {}
	for _, pm in (khu:FindFirstChild("Nha") :: Instance):GetDescendants() do
		if pm:IsA("ProceduralModel") and pm.Name == "NhaOng" then
			local cf = pm:GetPivot()
			local kt = pm.Size
			local r = math.sqrt(kt.X * kt.X + kt.Z * kt.Z) / 2 + 4
			local muc = { cf = cf, w = kt.X / 2, d = kt.Z / 2 }
			for ix = math.floor((cf.X - r) / O_NHA), math.floor((cf.X + r) / O_NHA) do
				for iz = math.floor((cf.Z - r) / O_NHA), math.floor((cf.Z + r) / O_NHA) do
					local k = ix .. "_" .. iz
					hopNha[k] = hopNha[k] or {}
					table.insert(hopNha[k], muc)
				end
			end
		end
	end
	local chanDen: { Vector2 } = {}
	for _, den in CollectionService:GetTagged("DenDuong") do
		if den:IsA("Model") or den:IsA("BasePart") then
			local v = (den :: any):GetPivot().Position
			table.insert(chanDen, Vector2.new(v.X, v.Z))
		end
	end
	local function vuongNha(p: Vector2): boolean
		for _, h in hopNha[math.floor(p.X / O_NHA) .. "_" .. math.floor(p.Y / O_NHA)] or {} do
			local lp = h.cf:PointToObjectSpace(Vector3.new(p.X, h.cf.Y, p.Y))
			if math.abs(lp.X) < h.w + 1 and lp.Z > -h.d - 4.2 and lp.Z < h.d + 1 then
				return true
			end
		end
		return false
	end
	local function ganDen(p: Vector2): boolean
		for _, q in chanDen do
			if (p - q).Magnitude < 6 then
				return true
			end
		end
		return false
	end
	local function ganCotKhac(p: Vector2): boolean
		local gx, gz = math.floor(p.X / CACH_TOI_THIEU), math.floor(p.Y / CACH_TOI_THIEU)
		for ix = gx - 1, gx + 1 do
			for iz = gz - 1, gz + 1 do
				for _, q in luoi[ix .. "_" .. iz] or {} do
					if (p - q).Magnitude < CACH_TOI_THIEU then
						return true
					end
				end
			end
		end
		return false
	end
	local function datCot(p: Vector2, ra: Vector2, doc: Vector2, chiSo: number, thu: number): boolean
		local kq = doMat(p.X, p.Y)
		if not kq or not kq.Instance:IsDescendantOf(viaHe) then
			return false
		end
		if ganCotKhac(p) or ganDen(p) or vuongNha(p) or vuongNha(p + ra * 1.7) or vuongNha(p - ra * 1.7) then
			return false
		end
		local goc = Vector3.new(p.X, kq.Position.Y, p.Y)
		-- thân cột + xà ngang không chạm nhà / đèn / biển…
		if #workspace:GetPartBoundsInBox(CFrame.new(goc + Vector3.new(0, CAO_COT / 2 + 0.4, 0)), Vector3.new(1.6, CAO_COT, 1.6), thamSoCan) > 0 then
			return false
		end
		local doc3 = Vector3.new(doc.X, 0, doc.Y)
		local vao = Vector3.new(-ra.X, 0, -ra.Y) -- về phía lòng đường
		local huong = CFrame.lookAt(goc, goc + doc3) -- −Z dọc theo phố, X ngang phố
		-- xà ngang (chạy ngang phố) không đâm vào tường nhà
		if #workspace:GetPartBoundsInBox(huong * CFrame.new(0, CAO_COT - 1.4, 0), Vector3.new(3.8, 0.8, 0.8), thamSoCan) > 0 then
			return false
		end
		local m = Instance.new("Model")
		m.Name = "Cot"
		local cot = khoi("Cot", Vector3.new(0.8, CAO_COT, 0.8), huong * CFrame.new(0, CAO_COT / 2, 0), MAU_COT, Enum.Material.Concrete, m)
		khoi("XaNgang", Vector3.new(3.4, 0.3, 0.3), huong * CFrame.new(0, CAO_COT - 1.4, 0), MAU_SAT, Enum.Material.Metal, m)
		-- 3 chỗ móc dây (trục X của Attachment chĩa xuống để dây võng xuống)
		-- Day1 / Day2 ở 2 đầu xà (dây chạy dọc phố), Day3 thấp hơn sát thân cột (dây cáp)
		for i, x in { -1.5, 1.5, 0.45 } do
			local a = Instance.new("Attachment")
			a.Name = "Day" .. i
			local y = if i == 3 then CAO_COT / 2 - 3.2 else CAO_COT / 2 - 1.2
			-- toạ độ trong khối cột: cột không xoay theo X/Z nên "xuống" là −Y của khối
			a.Position = Vector3.new(x, y, 0)
			a.Axis = Vector3.new(0, -1, 0)
			a.SecondaryAxis = Vector3.new(0, 0, 1)
			a.Parent = cot
		end
		local ng = Random.new(chiSo * 1000 + thu)
		if ng:NextNumber() < 0.3 then
			khoi("HopDien", Vector3.new(1.0, 1.4, 0.6), huong * CFrame.new(0, 9, 0) * CFrame.new(0, 0, 0) + vao * 0.7, Color3.fromRGB(200, 200, 196), Enum.Material.Metal, m)
		end
		if ng:NextNumber() < 0.3 then
			-- cuộn dây thừa quấn quanh cột (cảnh quen phố cổ)
			khoi("BoDay", Vector3.new(0.7, 1.6, 1.6), huong * CFrame.new(0, CAO_COT - 4.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(28, 28, 30), Enum.Material.SmoothPlastic, m, Enum.PartType.Cylinder)
		end
		m.PrimaryPart = cot
		m:SetAttribute("Doan", chiSo)
		m:SetAttribute("Thu", thu)
		CollectionService:AddTag(m, "CotDien")
		local khoa = math.floor(p.X / CACH_TOI_THIEU) .. "_" .. math.floor(p.Y / CACH_TOI_THIEU)
		luoi[khoa] = luoi[khoa] or {}
		table.insert(luoi[khoa], p)
		table.insert(daDung, m)
		soCot += 1
		return true
	end

	for chiSo, d in BanDo.doan do
		local loai = d[4] or 3
		if loai >= 4 then
			continue -- ngõ: không dựng cột (đã có đèn tường)
		end
		if BO_QUANH_HO[chiSo] then
			continue
		end
		local rong = d[7] or 20
		local diem: { Vector2 } = { Vector2.new(BanDo.nut[d[1]][1], BanDo.nut[d[1]][2]) }
		local uon = d[9] or {}
		for i = 1, #uon - 1, 2 do
			table.insert(diem, Vector2.new(uon[i], uon[i + 1]))
		end
		table.insert(diem, Vector2.new(BanDo.nut[d[2]][1], BanDo.nut[d[2]][2]))
		local tong = 0
		for i = 1, #diem - 1 do
			tong += (diem[i + 1] - diem[i]).Magnitude
		end
		if tong < CACH_DAU * 2 then
			continue
		end
		local ben = if chiSo % 2 == 0 then -1 else 1 -- ngược bên với đèn đường đầu đoạn; cả đoạn 1 bên để dây chạy liền
		local moc = CACH_DAU
		local thu = 0
		while moc <= tong - CACH_DAU do
			local con = moc
			local p, huong = diem[1], Vector2.new(1, 0)
			for i = 1, #diem - 1 do
				local L = (diem[i + 1] - diem[i]).Magnitude
				if con <= L or i == #diem - 1 then
					huong = if L > 0 then (diem[i + 1] - diem[i]) / L else huong
					p = diem[i] + huong * math.min(con, L)
					break
				end
				con -= L
			end
			local ra = Vector2.new(-huong.Y, huong.X) * ben
			local xong = false
			if not ganNgaTu(p, math.max(TRANH_NGA_TU, rong * 0.7)) then
				for _, lech in { 0, 6, -6, 12, -12 } do
					local q = p + huong * lech
					if ganNgaTu(q, math.max(TRANH_NGA_TU, rong * 0.7)) then
						continue
					end
					-- dò từ mép lòng đường ra tới vỉa hè rồi lùi vào 0,8 stud
					local viaHeRong = d[8] or 6
					local off = rong / 2 - 3
					while off <= rong / 2 + math.min(viaHeRong, 8) do
						local t = q + ra * off
						local kq = doMat(t.X, t.Y)
						if kq and kq.Instance:IsDescendantOf(viaHe) then
							thu += 1
							xong = datCot(q + ra * (off + 0.8), ra, huong, chiSo, thu)
							if not xong then
								thu -= 1
							end
							break
						end
						off += 0.5
					end
					if xong then
						break
					end
				end
			end
			if not xong then
				boQua += 1
				thu += 1 -- bỏ 1 cột thì đứt dây chỗ đó (Client/DayDien chỉ nối cột liền số)
			end
			moc += CACH
		end
		if chiSo % 40 == 0 then
			task.wait()
		end
	end

	-- gom theo ô 400 × 400 vào Model bật SLIM
	thuMuc.Parent = khu
	local o: { [string]: Model } = {}
	for i, m in daDung do
		local p = m:GetPivot().Position
		local ten = string.format("O_%d_%d", math.floor(p.X / O), math.floor(p.Z / O))
		local mo = o[ten]
		if not mo then
			local moi = Instance.new("Model")
			moi.Name = ten
			moi.LevelOfDetail = Enum.ModelLevelOfDetail.SLIM
			moi.Parent = thuMuc
			o[ten] = moi
			mo = moi
		end
		m.Parent = mo
		if i % 200 == 0 then
			task.wait()
		end
	end
	local khoiSo = 0
	for _, m in daDung do
		khoiSo += #m:GetChildren()
	end
	return string.format("Đã dựng %d cột điện (%d khối), bỏ %d chỗ (vướng nhà / ngã tư / đèn)", soCot, khoiSo, boQua)
end

-- ===================== XE MÁY DỰNG TRONG NGÕ =====================
local MAU_XE = { Color3.fromRGB(200, 40, 40), Color3.fromRGB(30, 30, 34), Color3.fromRGB(230, 230, 228), Color3.fromRGB(40, 80, 160), Color3.fromRGB(150, 150, 156), Color3.fromRGB(120, 30, 40) }
local TI_LE_XE = 0.4 -- 40% nhà trong ngõ có xe dựng trước cửa

local function laNgo(pho: string?): boolean
	if not pho then
		return false
	end
	return string.sub(pho, 1, #"Ngõ") == "Ngõ" or string.sub(pho, 1, #"Lối đi") == "Lối đi" or string.find(pho, "Mặt Sau", 1, true) ~= nil
end

-- 1 xe khối thô nằm vuông góc với tường, đầu xe chĩa vào nhà
local function xeMay(cha: Model, goc: CFrame, mau: Color3)
	khoi("ThanXe", Vector3.new(1.0, 1.5, 3.0), goc * CFrame.new(0, 1.55, 0), mau, Enum.Material.SmoothPlastic, cha)
	khoi("Yen", Vector3.new(0.9, 0.3, 1.5), goc * CFrame.new(0, 2.45, 0.55), Color3.fromRGB(25, 25, 28), Enum.Material.Fabric, cha)
	khoi("BanhTruoc", Vector3.new(0.4, 1.6, 1.6), goc * CFrame.new(0, 0.8, -1.5) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(30, 30, 32), Enum.Material.SmoothPlastic, cha, Enum.PartType.Cylinder)
	khoi("BanhSau", Vector3.new(0.4, 1.6, 1.6), goc * CFrame.new(0, 0.8, 1.5) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(30, 30, 32), Enum.Material.SmoothPlastic, cha, Enum.PartType.Cylinder)
	khoi("GhiDong", Vector3.new(1.9, 0.18, 0.18), goc * CFrame.new(0, 3.0, -1.4), Color3.fromRGB(40, 40, 44), Enum.Material.Metal, cha)
end

function TrangTri.XeNgo(): string
	assert(not RunService:IsRunning(), "Chỉ chạy công cụ ở chế độ Edit")
	local khu = workspace:WaitForChild("Khu1")
	local matDat: { Instance } = {}
	for _, ten in { "ViaHe", "Duong", "BoVia", "NenLot" } do
		local f = khu:FindFirstChild(ten)
		if f then
			table.insert(matDat, f)
		end
	end
	table.insert(matDat, workspace.Terrain) -- nhiều ngõ là nền Terrain chứ không phải khối đường
	local thamSoDat = RaycastParams.new()
	thamSoDat.FilterType = Enum.RaycastFilterType.Include
	thamSoDat.FilterDescendantsInstances = matDat
	local nha = khu:FindFirstChild("Nha") :: Instance
	local thamSoNha = OverlapParams.new()
	thamSoNha.FilterType = Enum.RaycastFilterType.Include
	thamSoNha.FilterDescendantsInstances = { nha }
	local soXe, soNha = 0, 0
	local dem = 0
	local dsNha: { Instance } = {}
	-- hộp khối nhà theo lưới 64 studs (khối nhà phần lớn CanQuery = false nên GetPartBoundsInBox không thấy)
	local hop: { [string]: { { cf: CFrame, kt: Vector3 } } } = {}
	for _, o in nha:GetChildren() do -- Khu1/Nha/(O_x_z | CumN)/Nha_<MaNha>: chỉ duyệt 2 tầng, không quét hết khối nhà
		for _, m in o:GetChildren() do
			table.insert(dsNha, m)
			local pm = m:FindFirstChild("NhaOng")
			if pm and pm:IsA("ProceduralModel") then
				local cf = pm:GetPivot()
				local k = math.floor(cf.X / 64) .. "_" .. math.floor(cf.Z / 64)
				hop[k] = hop[k] or {}
				table.insert(hop[k], { cf = cf, kt = pm.Size })
			end
		end
	end
	local function trongNha(v: Vector3): boolean
		local gx, gz = math.floor(v.X / 64), math.floor(v.Z / 64)
		for ix = gx - 1, gx + 1 do
			for iz = gz - 1, gz + 1 do
				for _, h in hop[ix .. "_" .. iz] or {} do
					local lp = h.cf:PointToObjectSpace(v)
					if math.abs(lp.X) < h.kt.X / 2 + 0.3 and math.abs(lp.Z) < h.kt.Z / 2 + 0.3 and math.abs(lp.Y) < h.kt.Y / 2 then
						return true
					end
				end
			end
		end
		return false
	end
	for _, m in dsNha do
		if not (m:IsA("Model") and m:GetAttribute("MaNha") ~= nil and laNgo(m:GetAttribute("Pho") :: string?)) then
			continue
		end
		local pm = m:FindFirstChild("NhaOng")
		if not (pm and pm:IsA("ProceduralModel")) or pm:GetAttribute("MatThoang") == false or m:FindFirstChild("XeDung") then
			continue
		end
		local ma = (m:GetAttribute("MaNha") :: number?) or 0
		local ng = Random.new(ma + 29)
		if ng:NextNumber() >= TI_LE_XE then
			continue
		end
		local piv = pm:GetPivot()
		local W, D = pm.Size.X, pm.Size.Z
		local dayNha = piv.Y - pm.Size.Y / 2
		local so = if W >= 9 and ng:NextNumber() < 0.5 then 2 else 1
		local chieu = if ng:NextNumber() < 0.5 then 1 else -1
		local nhom = Instance.new("Model")
		nhom.Name = "XeDung"
		for i = 1, so do
			local x = (if so == 2 then (i - 1.5) * 4.2 else ng:NextNumber(-0.3, 0.3) * math.max(W - 4, 0)) + ng:NextNumber(-0.3, 0.3)
			-- dựng dọc sát tường (tâm xe cách tường 1,5 studs) để ngõ hẹp không bị chắn lối
			local truoc = piv * CFrame.new(x, 0, -D / 2 - 1.5)
			local kq = workspace:Raycast(truoc.Position + Vector3.new(0, 40, 0), Vector3.new(0, -80, 0), thamSoDat)
			if not kq or math.abs(kq.Position.Y - dayNha) > 2 then
				continue -- trước cửa là nhà khác / dốc / hụt nền
			end
			local viTri = Vector3.new(truoc.X, kq.Position.Y, truoc.Z)
			-- thân xe song song mặt tiền, lệch góc chút cho tự nhiên
			local goc = CFrame.lookAt(viTri, viTri + piv.RightVector * chieu) * CFrame.Angles(0, math.rad(ng:NextNumber(-6, 6)), 0)
			-- không lọt vào khối nhà khác
			local giua = (goc * CFrame.new(0, 1.6, 0)).Position
			if trongNha(giua) or trongNha(giua + goc.LookVector * 2.3) or trongNha(giua - goc.LookVector * 2.3)
				or #workspace:GetPartBoundsInBox(goc * CFrame.new(0, 1.6, 0), Vector3.new(1.2, 2.8, 3.4), thamSoNha) > 0 then
				continue
			end
			xeMay(nhom, goc, MAU_XE[ng:NextInteger(1, #MAU_XE)])
			soXe += 1
		end
		if #nhom:GetChildren() > 0 then
			nhom.Parent = m
			soNha += 1
		else
			nhom:Destroy()
		end
		dem += 1
		if dem % 100 == 0 then
			task.wait()
		end
	end
	return string.format("Đã dựng %d xe dựng trước %d nhà trong ngõ (%d khối)", soXe, soNha, soXe * 5)
end

function TrangTri.BoXeNgo(): string
	local nha = workspace:WaitForChild("Khu1"):WaitForChild("Nha")
	local so = 0
	for _, o in nha:GetChildren() do
		for _, m in o:GetChildren() do
			local xe = m:FindFirstChild("XeDung")
			if xe then
				xe:Destroy()
				so += 1
			end
		end
	end
	return string.format("Đã bỏ xe dựng ở %d nhà", so)
end

return TrangTri
