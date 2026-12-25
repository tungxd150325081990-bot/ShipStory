--!strict
-- QuanAnVao (ModuleScript, ServerStorage/ServerModules) — bước 5.6 Phần 4b (#151): ghế ngồi ăn + chỗ chào khách
-- trong các quán / cửa hàng vào được (nội thất MauNha/MauNoiThat, LoaiHang "NT_…").
--   • Ghế: mỗi khối ẩn "GheAn" (trên mặt ghế nhựa) của quán có thực đơn (Shared/NangLuongChung.THUC_DON) → 1 Seat thật
--     trong thư mục workspace.GheQuanAn (nhà không bị sửa lúc chạy, giữ SLIM). Seat: CanTouch = false (không tự ngồi khi
--     đi ngang, server gọi Seat:Sit), Tag "GheQuanAn", Attribute QuanAn (số điểm), BanCao, BanCach (để client đặt bát lên bàn).
--   • Chỗ chào: khối ẩn "ChoLayHang" (trước quầy) của mọi quán vào được → client cho chủ quán chào khi bước vào.
--     Gửi kèm hướng nhìn vào quầy (lx, lz) để client dựng chủ quán đứng sau quầy + bong bóng thoại trên đầu (sửa 18/12).
--   • 25/12 (#160): bàn ghế nhựa ngoài sân Nhà thờ Lớn (ServerModules/DungDiTich "QuanNhaTho"): mốc ẩn Tag "GheAnSan" (ghế)
--     và "ChaoSan" (trước quầy), Attribute QuanAn = mã quán 7001–7004 (không trùng số điểm DiemKhu1).
--     Chủ quán bưng đồ ra bàn: QuanAnVao.DuongBung(ghe) = đường đi bộ từ sau quầy tới cạnh bàn, né bàn ghế và khách đứng.
-- ServerModules/NangLuong gọi QuanAnVao.Dung() 1 lần lúc mở server, rồi lo ngồi / gọi món / trừ tiền.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DiemKhu1 = require(Shared:WaitForChild("DiemKhu1") :: ModuleScript) :: any
local N = require(Shared:WaitForChild("NangLuongChung") :: ModuleScript) :: any

local QuanAnVao = {}
export type Quan = { diem: number, ten: string, ghe: { Seat } }
export type Chao = { diem: number, x: number, y: number, z: number, kieu: string, lx: number, lz: number }
QuanAnVao.DS = {} :: { [number]: Quan } -- quán có ghế ngồi ăn, theo số điểm DiemKhu1
QuanAnVao.CHAO = {} :: { Chao } -- chỗ chủ quán chào (trước quầy) của mọi quán vào được

local MAU_GHE = Color3.fromRGB(210, 50, 50)

-- nhà của các điểm "vao": Khu1/Nha/(O_x_z | CumN)/Nha_<MaNha> (2 tầng, không quét cả cây cho nhanh)
local function nhaTheoMa(can: { [number]: boolean }): { [number]: Model }
	local kq: { [number]: Model } = {}
	local khu = workspace:FindFirstChild("Khu1")
	local nha = khu and khu:FindFirstChild("Nha")
	if not nha then
		return kq
	end
	for _, o in nha:GetChildren() do
		for _, m in o:GetChildren() do
			local ma = m:GetAttribute("MaNha")
			if typeof(ma) == "number" and can[ma] and m:IsA("Model") then
				kq[ma] = m
			end
		end
	end
	return kq
end

-- Seat thật trùng mặt ghế nhựa c (c nhìn vào bàn)
local function taoGhe(c: BasePart, i: number, cha: Instance): Seat
	local s = Instance.new("Seat")
	s.Name = "GheAn"
	s.Size = Vector3.new(1.1, 0.2, 1.1)
	s.CFrame = c.CFrame * CFrame.new(0, -0.1, 0) -- mặt Seat trùng mặt ghế nhựa
	s.Color = MAU_GHE
	s.Transparency = 1 -- ghế nhựa của nhà đã có hình, Seat chỉ để ngồi
	s.Anchored = true
	s.CanCollide = false
	s.CanTouch = false -- không tự ngồi khi đi ngang; server gọi Sit khi người chơi giữ nút
	s.CanQuery = false
	s.CastShadow = false
	s:SetAttribute("QuanAn", i)
	s:SetAttribute("BanCao", c:GetAttribute("BanCao"))
	s:SetAttribute("BanCach", c:GetAttribute("BanCach"))
	s.Parent = cha
	CollectionService:AddTag(s, "GheQuanAn")
	return s
end

-- ===== ĐƯỜNG CHỦ QUÁN BƯNG ĐỒ (quán ngoài sân) =====
-- Tính trên mặt phẳng của quán: gốc = trước quầy (mốc "ChaoSan"), +Z ra sân, +X dọc dãy quán. vat = { x, z, bán kính } bàn, ghế, khách.
-- Sau quầy → lối trống cạnh quầy → vỉa trước cửa → 1 đoạn thẳng tới góc bàn (giữa 2 ghế, không đứng đè ghế).
local SAU_QUAY, LOI_RA, TRUOC_CUA = -3.2, 7.7, 4.8
local CACH_BAN, HO = 3.2, 1.2 -- đứng cách tâm bàn · khoảng hở tối thiểu từ giữa người tới vật
type Vat = { number }
local function tinhDuong(gx: number, gz: number, bx: number, bz: number, vat: { Vat }): { Vat }
	local tot: { Vat } = {}
	local diemTot = math.huge
	local a0 = math.atan2(gz - bz, gx - bx) -- hướng từ bàn tới ghế khách
	for k = 0, 3 do
		local a = a0 + math.pi / 4 + k * math.pi / 2
		local sx, sz = bx + math.cos(a) * CACH_BAN, bz + math.sin(a) * CACH_BAN
		local xaKhach = if k == 0 or k == 3 then 0 else 14 -- ưu tiên 2 góc ngay cạnh khách
		for e = -24, 24 do
			local ex = sx + e * 0.5
			local dx, dz = sx - ex, sz - TRUOC_CUA
			local dai2 = dx * dx + dz * dz
			local ho = math.huge
			for _, v in vat do
				local t = if dai2 > 0 then math.clamp(((v[1] - ex) * dx + (v[2] - TRUOC_CUA) * dz) / dai2, 0, 1) else 0
				local ux, uz = ex + dx * t - v[1], TRUOC_CUA + dz * t - v[2]
				ho = math.min(ho, math.sqrt(ux * ux + uz * uz) - v[3])
			end
			local d = math.abs(ex - LOI_RA) + math.sqrt(dai2) + xaKhach + math.max(HO - ho, 0) * 100
			if d < diemTot then
				diemTot = d
				tot = { { 0, SAU_QUAY }, { LOI_RA, SAU_QUAY }, { LOI_RA, TRUOC_CUA }, { ex, TRUOC_CUA }, { sx, sz } }
			end
		end
	end
	return tot
end

export type Duong = { dg: { Vector3 }, dai: number, ban: Vector3 }
local duongNho: { [Seat]: Duong } = {} -- mỗi ghế tính 1 lần rồi nhớ

-- nil = quán trong nhà (chủ quán mang ra như cũ, không đi bộ)
function QuanAnVao.DuongBung(ghe: Seat): Duong?
	if duongNho[ghe] then
		return duongNho[ghe]
	end
	local i = ghe:GetAttribute("QuanAn")
	local moc: Chao? = nil
	for _, c in QuanAnVao.CHAO do
		if c.diem == i and c.kieu == "SanNhaTho" then
			moc = c
		end
	end
	if not moc then
		return nil
	end
	local p = Vector3.new(moc.x, moc.y, moc.z)
	local K = CFrame.lookAt(p, p + Vector3.new(moc.lx, 0, moc.lz)) -- −Z nhìn vào quầy, +Z ra sân
	local function banCua(s: Seat): Vector3
		return (s.CFrame * CFrame.new(0, 0, -((s:GetAttribute("BanCach") :: number?) or 2.7))).Position
	end
	local vat: { Vat } = {}
	local function them(v: Vector3, r: number)
		local q = K:PointToObjectSpace(v)
		if math.abs(q.X) < 60 and math.abs(q.Z) < 60 then
			table.insert(vat, { q.X, q.Z, r })
		end
	end
	for _, q in QuanAnVao.DS do
		for _, s in q.ghe do
			if s:GetAttribute("BanCach") and (s.Position - p).Magnitude < 60 then
				them(s.Position, 0.9)
				them(banCua(s), 1.65)
			end
		end
	end
	for _, c in CollectionService:GetTagged("ChoNguoiCuaHang") do
		if c:IsA("BasePart") and c:GetAttribute("Vai") == "Khach" and (c.Position - p).Magnitude < 60 then
			them(c.Position, 0.9)
		end
	end
	-- cột mắc dây đèn giữa sân (ServerModules/DungDiTich "QuanNhaTho")
	local khu = workspace:FindFirstChild("Khu1")
	local dt = khu and khu:FindFirstChild("DiTich")
	local qn = dt and dt:FindFirstChild("QuanNhaTho")
	local san = qn and qn:FindFirstChild("BanGhe")
	if san then
		for _, c in san:GetChildren() do
			if c.Name == "CotDay" and c:IsA("BasePart") then
				them(c.Position, 0.3)
			end
		end
	end
	local g, b = K:PointToObjectSpace(ghe.Position), K:PointToObjectSpace(banCua(ghe))
	local dg: { Vector3 } = {}
	local dai = 0
	for k, d in tinhDuong(g.X, g.Z, b.X, b.Z, vat) do
		-- nền quán cao hơn mặt sân 0,16 stud
		local v = (K * CFrame.new(d[1], if k <= 2 then 0 else -0.16, d[2])).Position
		if #dg > 0 then
			dai += (v - dg[#dg]).Magnitude
		end
		table.insert(dg, v)
	end
	local kq = { dg = dg, dai = dai, ban = banCua(ghe) }
	duongNho[ghe] = kq
	return kq
end

function QuanAnVao.Dung()
	local can: { [number]: boolean } = {}
	for _, d in DiemKhu1.diem do
		if d[4] == "vao" and typeof(d[5]) == "number" then
			can[d[5]] = true
		end
	end
	local nha = nhaTheoMa(can)
	local thuMuc = workspace:FindFirstChild("GheQuanAn")
	if thuMuc then
		thuMuc:Destroy()
	end
	local tm = Instance.new("Folder")
	tm.Name = "GheQuanAn"
	local soGhe = 0
	for i, d in DiemKhu1.diem do
		if d[4] ~= "vao" or typeof(d[5]) ~= "number" then
			continue
		end
		local m = nha[d[5]]
		local pm = m and m:FindFirstChild("NhaOng")
		local loai = pm and pm:GetAttribute("LoaiHang")
		if not (pm and typeof(loai) == "string" and string.sub(loai, 1, 3) == "NT_") then
			continue -- không phải quán vào được (vd nhà bị nhà bên đè, để cửa hàng thường)
		end
		local kieu = string.match(loai, "^NT_(%a+)") or "TapHoa"
		local quay = pm:FindFirstChild("ChoLayHang", true)
		if quay and quay:IsA("BasePart") then
			local p = quay.Position
			local nhin = quay.CFrame.LookVector -- từ chỗ shipper đứng nhìn vào quầy
			table.insert(QuanAnVao.CHAO, { diem = i, x = p.X, y = p.Y, z = p.Z, kieu = kieu,
				lx = math.round(nhin.X * 1000) / 1000, lz = math.round(nhin.Z * 1000) / 1000 })
		end
		if not N.THUC_DON[i] then
			continue
		end
		local ghe: { Seat } = {}
		for _, c in pm:GetDescendants() do
			if c.Name == "GheAn" and c:IsA("BasePart") then
				table.insert(ghe, taoGhe(c, i, tm))
			end
		end
		if #ghe > 0 then
			QuanAnVao.DS[i] = { diem = i, ten = tostring(d[3]), ghe = ghe }
			soGhe += #ghe
		end
	end
	-- quán ngoài sân (không nằm trong nhà nào của DiemKhu1)
	for _, c in CollectionService:GetTagged("ChaoSan") do
		local i = c:GetAttribute("QuanAn")
		if c:IsA("BasePart") and c:IsDescendantOf(workspace) and typeof(i) == "number" and N.THUC_DON[i] then
			local p, nhin = c.Position, c.CFrame.LookVector
			table.insert(QuanAnVao.CHAO, { diem = i, x = p.X, y = p.Y, z = p.Z, kieu = tostring(c:GetAttribute("Kieu")),
				lx = math.round(nhin.X * 1000) / 1000, lz = math.round(nhin.Z * 1000) / 1000 })
			QuanAnVao.DS[i] = { diem = i, ten = "Quán trước Nhà thờ Lớn", ghe = {} }
		end
	end
	for _, c in CollectionService:GetTagged("GheAnSan") do
		local q = QuanAnVao.DS[c:GetAttribute("QuanAn")]
		if q and c:IsA("BasePart") and c:IsDescendantOf(workspace) then
			table.insert(q.ghe, taoGhe(c, q.diem, tm))
			soGhe += 1
		end
	end
	tm.Parent = workspace
	local soQuan = 0
	for _ in QuanAnVao.DS do
		soQuan += 1
	end
	print(string.format("[QuanAnVao] %d quán ngồi ăn được (%d ghế) · %d chỗ chủ quán chào", soQuan, soGhe, #QuanAnVao.CHAO))
end

return QuanAnVao
