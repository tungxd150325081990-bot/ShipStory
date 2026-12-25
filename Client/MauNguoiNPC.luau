--!strict
-- MauNguoiNPC (ModuleScript, StarterPlayerScripts/Client) — CHỈ HIỂN THỊ — bước 5.8 Phần 2 (#157)
-- Hình người khối cho người đi đường + người bán hàng rong: dáng người, áo quần, đồ mang theo.
--   • Mỗi khối gắn vào 1 khớp: "ChanT" "ChanP" (hông) · "TayT" "TayP" (vai) · "Than" (tâm thân) · "Dau" (tâm đầu).
--   • Dang() tính vị trí 6 khớp theo góc lắc tay chân; khối = khớp × vt. Người nhìn về −Z, gốc = điểm giữa 2 bàn chân.
-- Không đồng phục trường / công an / quân đội thật, không logo.

export type Khoi = { kt: Vector3, vt: CFrame, mau: Color3, hinh: Enum.PartType?, khop: string, o: boolean? } -- o = thuộc cái ô (chỉ hiện khi mưa)
export type Dang = { lac: number, tayT: number?, tayP: number?, cui: number?, dau: number? } -- góc rad; tay nil = lắc theo chân

local M = {}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local TRU = Enum.PartType.Cylinder
local DUNG = CFrame.Angles(0, 0, math.rad(90)) -- khối trụ đứng (trục theo Y)

local MAU_DA = { rgb(234, 196, 160), rgb(214, 170, 130), rgb(196, 150, 114) }
local MAU_TOC = { rgb(30, 26, 24), rgb(50, 40, 34), rgb(30, 26, 24), rgb(125, 122, 120) }
local MAU_AO = { rgb(70, 120, 190), rgb(200, 75, 70), rgb(240, 200, 85), rgb(90, 160, 110), rgb(160, 110, 180), rgb(240, 155, 170), rgb(232, 232, 226), rgb(70, 72, 80), rgb(225, 130, 70) }
local MAU_SO_MI = { rgb(236, 238, 242), rgb(180, 205, 232), rgb(225, 214, 230), rgb(212, 226, 212) }
local MAU_HOA = { rgb(150, 70, 110), rgb(95, 75, 135), rgb(60, 110, 120), rgb(165, 85, 65) }
local MAU_QUAN = { rgb(50, 56, 70), rgb(40, 40, 44), rgb(110, 90, 70), rgb(80, 100, 140) }
local MAU_BALO = { rgb(50, 90, 150), rgb(185, 60, 60), rgb(70, 120, 85), rgb(230, 150, 60) }
local MAU_O = { rgb(60, 100, 170), rgb(190, 60, 70), rgb(80, 140, 100), rgb(235, 190, 70), rgb(120, 85, 150) }
local LA, LA_DAM = rgb(226, 206, 160), rgb(205, 182, 132) -- nón lá, làn cói

local function chon(ds: { Color3 }, r: Random): Color3
	return ds[r:NextInteger(1, #ds)]
end

-- nón lá: vành rộng + 2 bậc thu dần lên chóp
local function nonLa(ds: { Khoi })
	for _, b in { { 2.5, 0.62 }, { 1.7, 0.84 }, { 0.8, 1.06 } } do
		table.insert(ds, { kt = Vector3.new(0.24, b[1], b[1]), vt = CFrame.new(0, b[2], 0) * DUNG, mau = if b[1] > 2 then LA_DAM else LA, hinh = TRU, khop = "Dau" })
	end
end

-- danh sách khối của 1 người. kieu: "Thuong" "VanPhong" "DiCho" "DuLich" "HocSinh" "TapTheDuc" "BanRong"
function M.Tao(kieu: string, r: Random): { Khoi }
	local ds: { Khoi } = {}
	local function them(khop: string, kt: Vector3, vt: CFrame, mau: Color3, hinh: Enum.PartType?, o: boolean?)
		table.insert(ds, { kt = kt, vt = vt, mau = mau, hinh = hinh, khop = khop, o = o })
	end
	local da, toc, quan = chon(MAU_DA, r), chon(MAU_TOC, r), chon(MAU_QUAN, r)
	local ao = chon(MAU_AO, r)
	if kieu == "VanPhong" then
		ao, quan = chon(MAU_SO_MI, r), MAU_QUAN[r:NextInteger(1, 2)]
	elseif kieu == "DiCho" then
		ao = chon(MAU_HOA, r)
	elseif kieu == "HocSinh" then
		ao, toc = MAU_SO_MI[r:NextInteger(1, 2)], MAU_TOC[1]
	elseif kieu == "BanRong" then
		ao, quan = rgb(120, 85, 65):Lerp(chon(MAU_HOA, r), 0.5), rgb(40, 40, 44)
	end
	local giay = if kieu == "TapTheDuc" then rgb(240, 240, 240) else rgb(60, 50, 45)
	for _, k in { "ChanT", "ChanP" } do
		them(k, Vector3.new(0.68, 1.85, 0.72), CFrame.new(0, -0.93, 0), quan)
		them(k, Vector3.new(0.7, 0.24, 1.05), CFrame.new(0, -1.9, -0.14), giay)
	end
	them("Than", Vector3.new(1.6, 1.95, 0.9), CFrame.new(), ao)
	for _, k in { "TayT", "TayP" } do
		them(k, Vector3.new(0.5, 1.3, 0.55), CFrame.new(0, -0.6, 0), ao)
		them(k, Vector3.new(0.44, 0.75, 0.46), CFrame.new(0, -1.55, 0), da)
	end
	them("Dau", Vector3.new(1.05, 1.1, 1.05), CFrame.new(), da)
	local nu = kieu == "DiCho" or kieu == "BanRong" or r:NextNumber() < 0.5
	them("Dau", Vector3.new(1.14, 0.42, 1.14), CFrame.new(0, 0.46, 0.04), toc)
	them("Dau", if nu then Vector3.new(1.14, 1.35, 0.4) else Vector3.new(1.14, 0.7, 0.3), CFrame.new(0, if nu then -0.05 else 0.2, 0.46), toc)

	if kieu == "VanPhong" then
		them("TayT", Vector3.new(0.28, 0.85, 1.25), CFrame.new(0, -2.35, 0), rgb(70, 50, 40)) -- cặp
	elseif kieu == "DiCho" then
		them("TayT", Vector3.new(0.75, 0.6, 1.2), CFrame.new(-0.1, -2.6, 0), LA_DAM) -- làn cói
		them("TayT", Vector3.new(0.6, 0.35, 0.9), CFrame.new(-0.1, -2.2, 0), rgb(90, 150, 75)) -- rau
		if r:NextNumber() < 0.6 then
			nonLa(ds)
		end
	elseif kieu == "DuLich" then
		them("Dau", Vector3.new(0.16, 1.9, 1.9), CFrame.new(0, 0.6, 0) * DUNG, rgb(235, 225, 200), TRU) -- mũ rộng vành
		them("Dau", Vector3.new(0.45, 1.2, 1.2), CFrame.new(0, 0.82, 0) * DUNG, rgb(235, 225, 200), TRU)
		them("Than", Vector3.new(1.3, 1.6, 0.65), CFrame.new(0, 0.05, 0.75), chon(MAU_BALO, r))
		them("Than", Vector3.new(0.6, 0.42, 0.35), CFrame.new(0, -0.1, -0.6), rgb(35, 35, 38)) -- máy ảnh
	elseif kieu == "HocSinh" then
		them("Than", Vector3.new(1.25, 1.4, 0.6), CFrame.new(0, 0.1, 0.72), chon(MAU_BALO, r))
	elseif kieu == "TapTheDuc" then
		them("Dau", Vector3.new(1.16, 0.2, 1.16), CFrame.new(0, 0.22, 0), rgb(235, 80, 80)) -- băng đô
	elseif kieu == "BanRong" then
		nonLa(ds)
	elseif r:NextNumber() < 0.45 then
		them("TayT", Vector3.new(0.3, 0.8, 0.7), CFrame.new(0, -2.3, 0), chon(MAU_AO, r)) -- túi xách
	end
	return ds
end

-- cái ô (cầm tay phải) khi trời mưa; vt tính theo khớp "Than" để ô luôn đứng thẳng
function M.CaiO(r: Random): { Khoi }
	local mau = chon(MAU_O, r)
	local ds: { Khoi } = {}
	table.insert(ds, { kt = Vector3.new(2.9, 0.12, 0.12), vt = CFrame.new(0.75, 1.9, -0.75) * DUNG, mau = rgb(120, 120, 124), hinh = TRU, khop = "Than", o = true })
	table.insert(ds, { kt = Vector3.new(0.16, 4.3, 4.3), vt = CFrame.new(0.75, 3.1, -0.75) * DUNG, mau = mau, hinh = TRU, khop = "Than", o = true })
	table.insert(ds, { kt = Vector3.new(0.3, 2.5, 2.5), vt = CFrame.new(0.75, 3.3, -0.75) * DUNG, mau = mau, hinh = TRU, khop = "Than", o = true })
	return ds
end
M.TAY_CAM_O = math.rad(100)
M.TAY_XEM_MAY = math.rad(75)

-- vị trí 6 khớp; co = tỉ lệ chiều cao (học sinh 0,82) — khối và vt cũng nhân theo co
function M.Dang(goc: CFrame, co: number, d: Dang): { [string]: CFrame }
	local than = goc * CFrame.new(0, 2.02 * co, 0) * CFrame.Angles(-(d.cui or 0), 0, 0)
	return {
		ChanT = goc * CFrame.new(-0.4 * co, 2.02 * co, 0) * CFrame.Angles(d.lac, 0, 0),
		ChanP = goc * CFrame.new(0.4 * co, 2.02 * co, 0) * CFrame.Angles(-d.lac, 0, 0),
		Than = than * CFrame.new(0, 0.97 * co, 0),
		TayT = than * CFrame.new(-1.07 * co, 1.85 * co, 0) * CFrame.Angles(d.tayT or -d.lac * 0.8, 0, 0),
		TayP = than * CFrame.new(1.07 * co, 1.85 * co, 0) * CFrame.Angles(d.tayP or d.lac * 0.8, 0, 0),
		Dau = than * CFrame.new(0, 2.55 * co, 0) * CFrame.Angles(0, d.dau or 0, 0),
	}
end

return M
