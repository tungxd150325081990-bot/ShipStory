--!strict
-- QuanAnVao (ModuleScript, ServerStorage/ServerModules) — bước 5.6 Phần 4b (#151): ghế ngồi ăn + chỗ chào khách
-- trong các quán / cửa hàng vào được (nội thất MauNha/MauNoiThat, LoaiHang "NT_…").
--   • Ghế: mỗi khối ẩn "GheAn" (trên mặt ghế nhựa) của quán có thực đơn (Shared/NangLuongChung.THUC_DON) → 1 Seat thật
--     trong thư mục workspace.GheQuanAn (nhà không bị sửa lúc chạy, giữ SLIM). Seat: CanTouch = false (không tự ngồi khi
--     đi ngang, server gọi Seat:Sit), Tag "GheQuanAn", Attribute QuanAn (số điểm), BanCao, BanCach (để client đặt bát lên bàn).
--   • Chỗ chào: khối ẩn "ChoLayHang" (trước quầy) của mọi quán vào được → client cho chủ quán chào khi bước vào.
--     Gửi kèm hướng nhìn vào quầy (lx, lz) để client dựng chủ quán đứng sau quầy + bong bóng thoại trên đầu (sửa 18/12).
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
				s.Parent = tm
				CollectionService:AddTag(s, "GheQuanAn")
				table.insert(ghe, s)
			end
		end
		if #ghe > 0 then
			QuanAnVao.DS[i] = { diem = i, ten = tostring(d[3]), ghe = ghe }
			soGhe += #ghe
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
