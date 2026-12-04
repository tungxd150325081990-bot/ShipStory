--!strict
-- DungDenDuong (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ DỰNG, chạy trong Studio (Edit) — bước 4.1 (#124)
-- Chạy: require(game.ServerStorage.ServerModules.DungDenDuong:Clone()).Dung()
-- Tự đặt đèn đường dọc phố theo mạng lưới đường (Shared/BanDoKhu1) vào Workspace/Khu1/DenDuong:
--   • phố (loại 1–3): cột đèn trên vỉa hè sát bó vỉa, cần đèn vươn ra lòng đường; xen kẽ 2 bên;
--     đường lớn / phố lớn cách ~120 studs (≈ 34 m), phố nhỏ ~140 studs (≈ 39 m);
--   • ngõ (loại 4–5): đèn treo tường thưa hơn (~160 studs ≈ 45 m) → ngõ tối hơn phố (chủ dự án chốt 04/12).
--   • tránh ngã tư, không đè nhà / biển / đèn tín hiệu / điểm chức năng / nhà trọ; 2 đèn cách nhau ≥ 40 studs.
-- Mỗi đèn là 1 Model gắn Tag "DenDuong" (Cot?, Can, Bong, VungSang). Ban ngày bóng tắt; client tự bật lúc 18:30–05:30
-- và chỉ cho đèn trong ~150 m quanh mình (Client/NgayDem). Không dùng đèn thật (PointLight) để nhẹ điện thoại (#38).
-- Dựng lại cả Khu 1 thì chạy sau DungNhaTro.Dung().

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DungDenDuong = {}

local CACH: { [number]: number } = { [1] = 120, [2] = 120, [3] = 140, [4] = 160, [5] = 160 }
local CACH_DAU = 26 -- studs: đèn đầu tiên cách đầu đoạn
local TRANH_NGA_TU = 16 -- studs: không đặt quá gần nút giao (≥ 3 nhánh)
local TOI_THIEU = 40 -- studs giữa 2 đèn bất kỳ
local CAO_COT = 13 -- ≈ 3,6 m
local DAI_CAN = 2.8
local MAU_COT = Color3.fromRGB(70, 74, 80)
local MAU_BONG_NGAY = Color3.fromRGB(210, 210, 200)
local MAU_VUNG = Color3.fromRGB(255, 205, 140)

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

-- bóng + vũng sáng dưới bóng (chung cho đèn cột và đèn tường)
local function bongVaVung(m: Model, dauCan: Vector3, huong: Vector3, matDuoi: number, coVung: number)
	local cfBong = CFrame.lookAt(dauCan - Vector3.new(0, 0.18, 0), dauCan - Vector3.new(0, 0.18, 0) + huong)
	khoi("Bong", Vector3.new(0.7, 0.22, 1.1), cfBong, MAU_BONG_NGAY, Enum.Material.SmoothPlastic, m)
	local vung = khoi("VungSang", Vector3.new(0.05, coVung, coVung),
		CFrame.new(dauCan.X, matDuoi + 0.07, dauCan.Z) * CFrame.Angles(0, 0, math.rad(90)), MAU_VUNG, Enum.Material.Neon, m, Enum.PartType.Cylinder)
	vung.Transparency = 1
end

function DungDenDuong.Dung(): string
	local BanDo = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BanDoKhu1") :: ModuleScript) :: any
	local khu = workspace:WaitForChild("Khu1")
	local cu = khu:FindFirstChild("DenDuong")
	if cu then
		cu:Destroy()
	end
	local thuMuc = Instance.new("Folder")
	thuMuc.Name = "DenDuong"

	-- tia dò mặt đất (vỉa hè / đường / nền) và vật cản (nhà, biển, đèn tín hiệu, điểm chức năng, nhà trọ)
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
	local viaHe = khu:FindFirstChild("ViaHe")
	local nenLot = khu:FindFirstChild("NenLot")

	local vatCan: { Instance } = { thuMuc }
	for _, ten in { "Nha", "BienPho", "DenTinHieu", "DiemChucNang", "NhaTro", "Ho", "QuayDau" } do
		local f = khu:FindFirstChild(ten)
		if f then
			table.insert(vatCan, f)
		end
	end
	local thamSoCan = OverlapParams.new()
	thamSoCan.FilterType = Enum.RaycastFilterType.Include
	thamSoCan.FilterDescendantsInstances = vatCan
	local nha = khu:FindFirstChild("Nha")
	local thamSoTuong = RaycastParams.new()
	thamSoTuong.FilterType = Enum.RaycastFilterType.Include
	thamSoTuong.FilterDescendantsInstances = if nha then { nha } else {}

	-- bậc của nút (nút giao ≥ 3 nhánh)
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

	local daDat: { Vector2 } = {}
	local function quaGan(p: Vector2): boolean
		for _, q in daDat do
			if (p - q).Magnitude < TOI_THIEU then
				return true
			end
		end
		return false
	end

	local function doMat(x: number, z: number): RaycastResult?
		return workspace:Raycast(Vector3.new(x, 80, z), Vector3.new(0, -120, 0), thamSoDat)
	end

	local soCot, soTuong, boQua = 0, 0, 0
	local choCha: { Model } = {}

	-- đèn cột trên vỉa hè
	local function datCot(p: Vector2, ra: Vector2): boolean
		local kq = doMat(p.X, p.Y)
		if not kq or not (kq.Instance:IsDescendantOf(viaHe :: Instance) or (nenLot and kq.Instance:IsDescendantOf(nenLot))) then
			return false -- rơi xuống lòng đường (đoạn cong) → thử chỗ khác
		end
		local y0 = kq.Position.Y
		local vaoDuong = Vector3.new(-ra.X, 0, -ra.Y) -- cần đèn vươn ra phía lòng đường
		local goc = Vector3.new(p.X, y0, p.Y)
		local dinh = goc + Vector3.new(0, CAO_COT, 0)
		-- cột + cần không được chạm nhà / biển / đèn khác…
		if #workspace:GetPartBoundsInBox(CFrame.new(goc + Vector3.new(0, CAO_COT / 2 + 0.4, 0)), Vector3.new(1.4, CAO_COT, 1.4), thamSoCan) > 0 then
			return false
		end
		if #workspace:GetPartBoundsInBox(CFrame.lookAt(dinh, dinh + vaoDuong) * CFrame.new(0, 0, -DAI_CAN / 2), Vector3.new(1.2, 1.2, DAI_CAN + 0.6), thamSoCan) > 0 then
			return false
		end
		local m = Instance.new("Model")
		m.Name = "Den"
		khoi("Cot", Vector3.new(CAO_COT, 0.35, 0.35), CFrame.new(goc + Vector3.new(0, CAO_COT / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)), MAU_COT, Enum.Material.Metal, m, Enum.PartType.Cylinder)
		khoi("Can", Vector3.new(0.22, 0.22, DAI_CAN), CFrame.lookAt(dinh, dinh + vaoDuong) * CFrame.new(0, 0, -DAI_CAN / 2), MAU_COT, Enum.Material.Metal, m)
		local dauCan = dinh + vaoDuong * DAI_CAN
		local duoi = doMat(dauCan.X, dauCan.Z)
		bongVaVung(m, dauCan, vaoDuong, if duoi then duoi.Position.Y else y0, 15)
		m.PrimaryPart = m:FindFirstChild("Cot") :: BasePart
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		CollectionService:AddTag(m, "DenDuong")
		table.insert(choCha, m)
		table.insert(daDat, p)
		soCot += 1
		return true
	end

	-- đèn tường trong ngõ: tìm tường nhà bên cạnh, treo bóng cách tường 1,6 studs
	local function datTuong(tam: Vector2, ra: Vector2, rong: number): boolean
		local kq = doMat(tam.X, tam.Y)
		if not kq then
			return false
		end
		local y0 = kq.Position.Y
		local goc = Vector3.new(tam.X, y0 + 11, tam.Y)
		local huongRa = Vector3.new(ra.X, 0, ra.Y)
		local tuong = workspace:Raycast(goc, huongRa * (rong / 2 + 6), thamSoTuong)
		if not tuong then
			return false
		end
		local vaoNgo = -huongRa
		local chan = tuong.Position + vaoNgo * 0.05
		if #workspace:GetPartBoundsInBox(CFrame.lookAt(chan, chan + vaoNgo) * CFrame.new(0, 0, -0.9), Vector3.new(1, 1, 1.4), thamSoCan) > 1 then
			return false
		end
		local m = Instance.new("Model")
		m.Name = "DenTuong"
		khoi("Can", Vector3.new(0.18, 0.18, 1.6), CFrame.lookAt(chan, chan + vaoNgo) * CFrame.new(0, 0, -0.8), MAU_COT, Enum.Material.Metal, m)
		bongVaVung(m, chan + vaoNgo * 1.6, vaoNgo, y0, 11)
		m.PrimaryPart = m:FindFirstChild("Can") :: BasePart
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		m:SetAttribute("Ngo", true)
		CollectionService:AddTag(m, "DenDuong")
		table.insert(choCha, m)
		table.insert(daDat, tam)
		soTuong += 1
		return true
	end

	for chiSo, d in BanDo.doan do
		local loai = d[4] or 3
		local rong = d[7] or 20
		local cach = CACH[loai] or 140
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
		local ben = if chiSo % 2 == 0 then 1 else -1 -- xen kẽ 2 bên, lệch giữa các đoạn
		local moc = CACH_DAU
		while moc <= tong - CACH_DAU do
			-- điểm + hướng trên đường gấp khúc tại quãng "moc"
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
				for _, lech in { 0, 8, -8, 16, -16 } do
					local q = p + huong * lech
					if quaGan(q) or ganNgaTu(q, math.max(TRANH_NGA_TU, rong * 0.7)) then
						continue
					end
					if loai >= 4 then
						xong = datTuong(q, ra, rong) or datTuong(q, -ra, rong)
					else
						-- dò từ mép lòng đường ra ngoài tới chỗ bắt đầu vỉa hè (qua bó vỉa) rồi lùi vào 0,7 stud
						local viaHeRong = d[8] or 6
						local off = rong / 2 - 3
						while off <= rong / 2 + math.min(viaHeRong, 8) do
							local t = q + ra * off
							local kq = doMat(t.X, t.Y)
							if kq and kq.Instance:IsDescendantOf(viaHe :: Instance) then
								xong = datCot(q + ra * (off + 0.7), ra)
								break
							end
							off += 0.5
						end
					end
					if xong then
						break
					end
				end
			end
			if not xong then
				boQua += 1
			end
			ben = -ben
			moc += cach
		end
		if chiSo % 40 == 0 then
			task.wait()
		end
	end

	thuMuc.Parent = khu
	for i, m in choCha do
		m.Parent = thuMuc
		if i % 150 == 0 then
			task.wait()
		end
	end
	return string.format("Đã dựng %d đèn cột + %d đèn tường ngõ (%d khối), bỏ %d chỗ (vướng nhà / ngã tư / lòng đường)",
		soCot, soTuong, soCot * 4 + soTuong * 3, boQua)
end

return DungDenDuong
