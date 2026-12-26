--!strict
-- ThuMatTien (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ, chỉ chạy ở chế độ Edit (làm thử mặt tiền đẹp Hàng Bạc 26/12)
-- Đổi máy dựng của ĐÚNG các nhà trong danh sách sang bản đẹp (MauNhaDep). Mẫu cũ trong MauNha giữ nguyên, phố khác không đổi.
--   require(game.ServerStorage.ServerModules.ThuMatTien:Clone()).Bat()      -- bật đoạn làm thử
--   require(game.ServerStorage.ServerModules.ThuMatTien:Clone()).Tat()      -- trả mọi nhà về mẫu cũ
--   require(game.ServerStorage.ServerModules.ThuMatTien:Clone()).DungLai()  -- dựng lại sau khi sửa MatTien / bộ chi tiết
-- Nhà đang dùng bản đẹp có Attribute "MatTienDep" = tên mẫu cũ (trên Model Nha_<mã>).

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local T = {}

-- Đoạn làm thử: phố Hàng Bạc, mặt tiền có x trong khoảng này (≈ 50 m, 2 bên phố)
local PHO, X0, X1 = "Hàng Bạc", 236, 420
local O = { "O_0_-3", "O_1_-3" } -- ô SLIM chứa đoạn này
local DOI: { [string]: string } = { NhaCo = "NhaCoDep", Nha3Tang = "Nha3TangDep", Nha5Tang = "Nha5TangDep", NhaSieuMong = "NhaSieuMongDep", NhaPhap = "NhaPhapDep" }

local function duyet(lam: (Model, ProceduralModel) -> ())
	assert(not RunService:IsRunning(), "Chỉ chạy công cụ ở chế độ Edit")
	local nha = (workspace :: any).Khu1.Nha
	for _, o in O do
		for _, m in nha[o]:GetChildren() do
			local pm = m:FindFirstChild("NhaOng")
			if m:GetAttribute("Pho") == PHO and pm and pm:IsA("ProceduralModel") then
				lam(m, pm)
				task.wait()
			end
		end
	end
end

-- Khối nhà trên bản đồ hay chồng nhau: tìm các đoạn mặt tiền nằm lọt trong khối nhà khác → "x0,x1,cao;…" (khung nhà, x sang phải)
-- cao = nóc của khối đè. Hai mặt tiền gần như trùng nhau thì nhà rộng hơn được gắn đồ, nhà kia nhường.
type Hop = { m: Instance, cf: CFrame, kt: Vector3 }
local function dsHop(): { Hop }
	local ds: { Hop } = {}
	local nha = (workspace :: any).Khu1.Nha
	for _, o in O do
		for _, m in nha[o]:GetChildren() do
			local q = m:FindFirstChild("NhaOng")
			if q and q:IsA("PVInstance") then
				table.insert(ds, { m = m, cf = q:GetPivot(), kt = (q :: any).Size })
			end
		end
	end
	return ds
end

local function biDe(m: Instance, pm: ProceduralModel, hop: { Hop }): string
	local cf, kt = pm:GetPivot(), pm.Size
	local giua = cf:PointToWorldSpace(Vector3.new(0, 0, -kt.Z / 2))
	local ra: { string } = {}
	for _, h in hop do
		if h.m == m or (Vector3.new(h.cf.X, 0, h.cf.Z) - Vector3.new(giua.X, 0, giua.Z)).Magnitude > (h.kt.Magnitude + kt.X) / 2 then
			continue
		end
		-- dò dọc mặt tiền, mỗi 0,25 stud: ai nhô ra trước thì được gắn đồ; trùng mặt nhau (lệch dưới 0,06) thì nhà hẹp hơn nhường
		local lui = if h.kt.X > kt.X then 0.06 else -0.06
		local dau: number?, cuoi = nil, 0
		for i = 0, math.floor(kt.X / 0.25) do
			local x = -kt.X / 2 + i * 0.25
			local q = h.cf:PointToObjectSpace(cf:PointToWorldSpace(Vector3.new(x, 0, -kt.Z / 2 + lui)))
			if math.abs(q.X) < h.kt.X / 2 - 0.05 and math.abs(q.Z) < h.kt.Z / 2 then
				dau = dau or x
				cuoi = x
			end
		end
		if dau and cuoi - dau > 0.7 then
			table.insert(ra, string.format("%.2f,%.2f,%.1f", dau - 0.1, cuoi + 0.1, h.cf.Y + h.kt.Y / 2 - cf.Y))
		end
	end
	return table.concat(ra, ";")
end

function T.Bat(): string
	local mo = ServerStorage.ServerModules
	local hop = dsHop()
	local so = 0
	duyet(function(m, pm)
		local x = pm:GetPivot():PointToWorldSpace(Vector3.new(0, 0, -pm.Size.Z / 2)).X
		local cu = pm.Generator
		if x < X0 or x > X1 or not cu or not DOI[cu.Name] or m:GetAttribute("MatTienDep") then
			return
		end
		m:SetAttribute("MatTienDep", cu.Name)
		pm:SetAttribute("BiDe", biDe(m, pm, hop))
		pm.Generator = mo.MauNhaDep[DOI[cu.Name]]
		so += 1
	end)
	return string.format("Đã đổi %d nhà sang mặt tiền đẹp", so)
end

function T.Tat(): string
	local mo = ServerStorage.ServerModules
	local so = 0
	duyet(function(m, pm)
		local cu = m:GetAttribute("MatTienDep")
		if typeof(cu) == "string" then
			pm.Generator = mo.MauNha[cu]
			pm:SetAttribute("BiDe", nil)
			m:SetAttribute("MatTienDep", nil)
			so += 1
		end
	end)
	return string.format("Đã trả %d nhà về mẫu cũ", so)
end

function T.DungLai(): string
	local mt = ServerStorage.ServerModules.MauNhaDep.MatTien
	mt:SetAttribute("PhienBan", ((mt:GetAttribute("PhienBan") :: number?) or 0) + 1)
	local so = 0
	duyet(function(m, pm)
		if m:GetAttribute("MatTienDep") then
			-- ForceGeneration chỉ chạy khi có thông số đổi: đổi Hat rồi trả lại
			local hat = pm:GetAttribute("Hat") :: number
			pm:SetAttribute("Hat", hat + 1)
			pm:SetAttribute("Hat", hat)
			pm:ForceGeneration()
			so += 1
		end
	end)
	return string.format("Đã dựng lại %d nhà", so)
end

return T
