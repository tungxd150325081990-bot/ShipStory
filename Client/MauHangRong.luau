--!strict
-- MauHangRong (ModuleScript, StarterPlayerScripts/Client) — CHỈ HIỂN THỊ — bước 5.8 Phần 3 + 4 (#157)
-- Hình đồ nghề của người bán hàng rong (người bán: MauNguoiNPC kiểu "BanRong"). Gốc = mặt vỉa hè giữa chỗ bày hàng,
-- −Z nhìn ra lòng đường, X dọc theo phố (đầu xe đạp về +X). Mỗi bộ ≤ 30 khối. Không thương hiệu, không chữ ngoài tên món.

export type Khoi = { kt: Vector3, vt: CFrame, mau: Color3, hinh: Enum.PartType?, chu: string?, trong: number? }

local M = {}

local V, C = Vector3.new, CFrame.new
local TRU, CAU = Enum.PartType.Cylinder, Enum.PartType.Ball
local DUNG = CFrame.Angles(0, 0, math.rad(90)) -- trụ đứng
local NGANG = CFrame.Angles(0, math.rad(90), 0) -- trụ nằm theo Z (bánh xe)
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local TRE, TRE_DAM, GO, INOX = rgb(205, 172, 112), rgb(160, 124, 74), rgb(140, 100, 62), rgb(196, 200, 206)
local DEN, XANH_LA = rgb(38, 38, 42), rgb(84, 140, 72)

type Ds = { Khoi }
local function khoi(ds: Ds, x: number, y: number, z: number, kx: number, ky: number, kz: number, mau: Color3, xoay: CFrame?)
	table.insert(ds, { kt = V(kx, ky, kz), vt = C(x, y, z) * (xoay or C()), mau = mau })
end
-- trụ đứng: đường kính d, cao h
local function tru(ds: Ds, x: number, y: number, z: number, d: number, h: number, mau: Color3)
	table.insert(ds, { kt = V(h, d, d), vt = C(x, y, z) * DUNG, mau = mau, hinh = TRU })
end
-- thanh tròn nối 2 điểm
local function thanh(ds: Ds, a: Vector3, b: Vector3, day: number, mau: Color3)
	table.insert(ds, { kt = V((b - a).Magnitude, day, day), vt = CFrame.lookAt((a + b) / 2, b) * NGANG, mau = mau, hinh = TRU })
end

-- xe đạp cũ (đầu xe về +X)
local function xeDap(ds: Ds, mau: Color3)
	for _, x in { -1.75, 1.75 } do
		table.insert(ds, { kt = V(0.16, 2, 2), vt = C(x, 1, 0) * NGANG, mau = DEN, hinh = TRU })
		table.insert(ds, { kt = V(0.2, 1.55, 1.55), vt = C(x, 1, 0) * NGANG, mau = INOX, hinh = TRU })
	end
	thanh(ds, V(-0.75, 2.3, 0), V(1.25, 2.4, 0), 0.16, mau) -- gióng ngang
	thanh(ds, V(-0.35, 0.95, 0), V(1.3, 2.3, 0), 0.16, mau) -- gióng chéo
	thanh(ds, V(-0.35, 0.95, 0), V(-0.85, 2.75, 0), 0.16, mau) -- cọc yên
	thanh(ds, V(1.75, 1, 0), V(1.2, 3.05, 0), 0.16, mau) -- càng trước
	khoi(ds, -0.9, 2.85, 0, 0.9, 0.2, 0.45, DEN) -- yên
	khoi(ds, 1.1, 3.1, 0, 0.16, 0.14, 1.7, INOX) -- tay lái
	khoi(ds, -1.95, 2.15, 0, 1.6, 0.12, 0.7, rgb(90, 92, 96)) -- gác ba ga
end

-- ô che nắng to cắm cạnh hàng
local function oChe(ds: Ds, x: number, z: number, mau: Color3)
	tru(ds, x, 3.3, z, 0.16, 6.6, rgb(150, 152, 156))
	tru(ds, x, 6.5, z, 5.6, 0.2, mau)
	tru(ds, x, 6.75, z, 3.6, 0.35, mau)
	tru(ds, x, 7.0, z, 1.5, 0.3, rgb(240, 236, 224))
end
local function thung(ds: Ds, x: number, z: number, y: number, d: number, cao: number)
	tru(ds, x, y + cao / 2, z, d, cao, TRE)
	tru(ds, x, y + cao - 0.08, z, d + 0.14, 0.18, TRE_DAM)
end
local function gheNhua(ds: Ds, x: number, z: number, mau: Color3)
	khoi(ds, x, 0.95, z, 0.95, 0.14, 0.95, mau)
	khoi(ds, x, 0.45, z, 0.75, 0.9, 0.75, mau)
end
local function bien(ds: Ds, x: number, y: number, z: number, rong: number, chu: string, nen: Color3)
	table.insert(ds, { kt = V(rong, 0.6, 0.1), vt = C(x, y, z), mau = nen, chu = chu })
end

-- chỗ người bán đứng so với gốc hàng
M.CHO_DUNG = {
	BanhMi = C(2.55, 0, 0.1), Xoi = C(0, 0, 0.55), BanhBao = C(0.2, 0, 0.95), BongNgo = C(0.4, 0, 0.95), HoaQua = C(2.6, 0, 0.1),
	DongNat = C(0.75, 0, 0.95), Choi = C(0.75, 0, 0.95),
} :: { [string]: CFrame }

function M.Tao(loai: string): { Khoi }
	local ds: Ds = {}
	if loai == "BanhMi" then
		khoi(ds, 0, 0.55, 0, 1.5, 1.1, 1.4, GO) -- kệ gỗ
		thung(ds, 0, 0, 1.1, 1.95, 0.95)
		khoi(ds, 0.45, 2.15, 0.35, 1.1, 0.16, 1, rgb(238, 234, 222), CFrame.Angles(0, 0.4, 0.12)) -- khăn ủ
		for k = 1, 6 do -- ổ bánh mì xếp nghiêng
			local a = (k - 3.5) * 0.24
			table.insert(ds, { kt = V(1.25, 0.36, 0.36), vt = C(-0.35 + a * 0.5, 2.15 + (k % 2) * 0.22, -0.1 + a * 0.7) * CFrame.Angles(0, 0.5 + a, 0.32), mau = if k % 2 == 0 then rgb(214, 148, 72) else rgb(196, 126, 58), hinh = TRU })
		end
		bien(ds, 0, 0.72, -0.76, 1.45, "BÁNH MÌ", rgb(190, 56, 44))
		gheNhua(ds, -1.75, 0.1, rgb(60, 110, 180))
		oChe(ds, -0.95, 0.75, rgb(206, 72, 60))
	elseif loai == "Xoi" then
		-- quang gánh: 2 thúng 2 bên, đòn gánh gác lên
		for _, x in { -1.65, 1.65 } do
			thung(ds, x, 0, 0.12, 1.8, 0.9)
			for _, k in { { -0.8, 0 }, { 0.8, 0 }, { 0, -0.8 }, { 0, 0.8 } } do
				thanh(ds, V(x + k[1], 1, k[2]), V(x, 2.7, 0), 0.07, TRE_DAM)
			end
		end
		thanh(ds, V(-2.2, 2.75, 0), V(2.2, 2.75, 0), 0.2, GO)
		tru(ds, -1.65, 1.12, 0, 1.5, 0.35, rgb(236, 190, 62)) -- xôi xéo
		tru(ds, -1.65, 1.34, 0, 0.9, 0.2, rgb(150, 92, 40)) -- hành phi
		tru(ds, 1.65, 1.1, 0, 1.5, 0.25, XANH_LA) -- lá chuối gói xôi
		khoi(ds, 1.5, 1.32, 0.15, 0.6, 0.35, 0.5, XANH_LA)
		khoi(ds, 1.95, 1.32, -0.25, 0.6, 0.35, 0.5, rgb(70, 122, 60))
		gheNhua(ds, 3.1, 0, rgb(200, 60, 56))
	elseif loai == "BanhBao" then
		xeDap(ds, rgb(70, 110, 90))
		khoi(ds, -1.95, 2.9, 0, 1.7, 1.35, 1.4, rgb(210, 228, 236)) -- tủ kính
		ds[#ds].trong = 0.55
		khoi(ds, -1.95, 2.28, 0, 1.75, 0.14, 1.45, INOX)
		khoi(ds, -1.95, 3.64, 0, 1.8, 0.16, 1.5, INOX)
		for _, k in { { -0.45, -0.32 }, { 0.42, -0.32 }, { -0.45, 0.34 }, { 0.42, 0.34 } } do
			table.insert(ds, { kt = V(0.62, 0.62, 0.62), vt = C(-1.95 + k[1], 2.65, k[2]), mau = rgb(250, 246, 236), hinh = CAU })
		end
		bien(ds, -1.95, 3.35, -0.74, 1.6, "BÁNH BAO", rgb(226, 120, 40))
	elseif loai == "BongNgo" then
		xeDap(ds, rgb(150, 60, 60))
		local mau = { rgb(250, 232, 170), rgb(246, 214, 214), rgb(252, 242, 205), rgb(214, 232, 246) }
		for k = 0, 7 do -- túi bỏng ngô treo 2 bên gác ba ga
			khoi(ds, -2.55 + (k % 4) * 0.42, if k < 4 then 2.2 else 3.05, if k % 2 == 0 then -0.38 else 0.38, 0.62, 0.95, 0.6, mau[k % 4 + 1], CFrame.Angles(0, k * 0.7, 0.08))
		end
		khoi(ds, 1.35, 2.55, -0.05, 0.6, 0.9, 0.75, mau[1], CFrame.Angles(0, 0.3, 0)) -- túi treo ghi đông
		bien(ds, -1.95, 1.55, -0.6, 1.5, "BỎNG NGÔ", rgb(240, 170, 40))
	elseif loai == "HoaQua" then
		khoi(ds, 0, 1.35, 0, 2.9, 1.1, 1.5, rgb(92, 160, 120)) -- xe đẩy
		for _, x in { -0.95, 0.95 } do
			table.insert(ds, { kt = V(1.66, 1.05, 1.05), vt = C(x, 0.53, 0) * NGANG, mau = DEN, hinh = TRU })
		end
		khoi(ds, 0, 2.55, 0, 2.7, 1.2, 1.3, rgb(214, 230, 238))
		ds[#ds].trong = 0.6
		khoi(ds, 0, 3.2, 0, 2.85, 0.12, 1.45, INOX)
		local qua = { rgb(232, 74, 60), rgb(250, 176, 50), rgb(120, 180, 70), rgb(246, 214, 80), rgb(236, 110, 130) }
		for k = 1, 5 do -- cốc hoa quả dầm
			tru(ds, -1.32 + k * 0.44, 2.2, -0.3, 0.38, 0.55, qua[k])
			table.insert(ds, { kt = V(0.42, 0.42, 0.42), vt = C(-1.32 + k * 0.44, 2.14, 0.3), mau = qua[(k + 1) % 5 + 1], hinh = CAU })
		end
		bien(ds, 0, 1.4, -0.8, 2.5, "HOA QUẢ DẦM", rgb(212, 66, 84))
		oChe(ds, -1.0, 0.95, rgb(240, 186, 66))
	elseif loai == "DongNat" then
		xeDap(ds, rgb(96, 100, 108))
		khoi(ds, -1.95, 1.75, -0.65, 1.7, 1.7, 0.75, rgb(196, 186, 160), CFrame.Angles(0.06, 0, 0)) -- 2 bao tải
		khoi(ds, -1.95, 1.7, 0.62, 1.6, 1.6, 0.7, rgb(170, 176, 150), CFrame.Angles(-0.06, 0, 0))
		for k = 0, 2 do -- bìa các tông bó chồng
			khoi(ds, -1.95 + k * 0.08, 2.75 + k * 0.32, 0, 1.9 - k * 0.2, 0.3, 1.5, if k == 1 then rgb(196, 152, 100) else rgb(178, 134, 84), CFrame.Angles(0, k * 0.12, 0))
		end
		khoi(ds, -1.95, 3.1, 0, 0.1, 1.1, 1.56, rgb(210, 60, 60)) -- dây buộc
		khoi(ds, 1.55, 2.55, 0, 0.75, 0.7, 0.95, TRE) -- giỏ trước
		tru(ds, 1.5, 2.95, 0.15, 0.36, 0.5, INOX) -- lon, chai trong giỏ
		tru(ds, 1.65, 2.95, -0.2, 0.3, 0.6, rgb(120, 170, 190))
	elseif loai == "Choi" then
		xeDap(ds, rgb(60, 90, 140))
		for k = 0, 5 do -- chổi quét nhà dựng 2 bên
			local z = if k % 2 == 0 then -0.5 else 0.5
			local x = -2.45 + math.floor(k / 2) * 0.5
			thanh(ds, V(x, 1.1, z), V(x - 0.35, 4.3, z * 1.15), 0.12, TRE_DAM)
			khoi(ds, x - 0.42, 4.75, z * 1.18, 0.6, 1, 0.34, if k % 3 == 0 then rgb(206, 176, 96) else rgb(188, 154, 78), CFrame.Angles(0, 0, 0.1))
		end
		for k = 0, 3 do -- chổi lông gà cắm sau yên
			local a = (k - 1.5) * 0.28
			thanh(ds, V(-1.15, 2.4, a * 0.5), V(-1.3, 4.0, a * 1.3), 0.08, GO)
			thanh(ds, V(-1.3, 3.9, a * 1.3), V(-1.4, 5.2, a * 2), 0.42, if k % 2 == 0 then rgb(150, 72, 44) else rgb(92, 56, 40))
		end
	end
	return ds
end

-- mẹt nước mía đeo trước ngực của người bán cạnh dòng xe tắc (gắn vào khớp "Than" của MauNguoiNPC)
M.TAY_BUNG = math.rad(52)
function M.MetNuocMia(): { Khoi }
	local ds: Ds = {}
	khoi(ds, 0, -0.55, -1.15, 2.1, 0.14, 1.3, TRE)
	khoi(ds, 0, -0.45, -1.78, 2.1, 0.3, 0.08, TRE_DAM)
	khoi(ds, -0.62, 0.35, -0.52, 0.12, 1.75, 0.08, rgb(70, 110, 160), CFrame.Angles(-0.1, 0, 0)) -- dây đeo
	khoi(ds, 0.62, 0.35, -0.52, 0.12, 1.75, 0.08, rgb(70, 110, 160), CFrame.Angles(-0.1, 0, 0))
	for k = 0, 5 do
		local x, z = -0.62 + (k % 3) * 0.62, if k < 3 then -0.85 else -1.42
		tru(ds, x, -0.16, z, 0.4, 0.62, rgb(206, 214, 110)) -- cốc nước mía
		tru(ds, x, 0.19, z, 0.44, 0.08, rgb(245, 245, 240))
	end
	return ds
end
-- cốc nước mía cầm trên tay lúc đưa cho khách (gốc = giữa cốc, đứng thẳng)
M.TAY_DUA = math.rad(84)
function M.CocNuocMia(): { Khoi }
	local ds: Ds = {}
	tru(ds, 0, 0, 0, 0.42, 0.66, rgb(206, 214, 110))
	tru(ds, 0, 0.36, 0, 0.46, 0.08, rgb(245, 245, 240))
	tru(ds, 0.06, 0.58, 0, 0.08, 0.42, rgb(226, 84, 70)) -- ống hút
	return ds
end

return M
