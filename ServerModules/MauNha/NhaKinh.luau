--!strict
-- NhaKinh (ModuleScript, ServerStorage/ServerModules/MauNha) — MẪU 6: nhà mặt kính 5–8 tầng (phố lớn): mỗi tầng 1 dải kính xanh, viền sàn trắng, đố nhôm đứng (bước 5.6, #146)
-- Máy dựng (Generator) của ProceduralModel: sửa file này thì mọi nhà dùng mẫu này tự dựng lại.
-- Thuộc tính: Tang, Son, KieuTang1 (1 cửa cuốn · 2 cửa hàng mở · 3 cửa sắt xếp · 4 cửa gỗ), Hat (= mã nhà), LoaiHang + DemMo (xem MauCuaHang).


-- Nạp file chung MauNhaChung / MauCuaHang. Studio giữ bản đã nạp; ThayNhaKhu1.DungLai() tăng Attribute "PhienBan"
-- của file chung nên lần dựng sau nạp lại bản mới nhất (nạp bản sao, vì bản gốc đã nằm trong bộ nhớ đệm).
local THU_MUC = script.Parent
local daNap: { [string]: { m: any, ban: any } } = {}
local function lay(ten: string): any
	local nguon = THU_MUC:WaitForChild(ten) :: ModuleScript
	local ban = nguon:GetAttribute("PhienBan")
	local o = daNap[ten]
	if not o or o.ban ~= ban then
		o = { m = require(nguon:Clone()), ban = ban }
		daNap[ten] = o
	end
	return o.m
end

local NhaKinh = {}

NhaKinh.Attributes = {
	Tang = 6,
	Son = 1,
	KieuTang1 = 1,
	Hat = 0,
	LoaiHang = "TapHoa",
	DemMo = false,
	MatThoang = true,
}

function NhaKinh.OnGenerate(params: any, cha: Instance)
	local C = lay("MauNhaChung")
	local a = params.Attributes
	local k = C.khung(params, cha)
	-- tầng 1: cửa hàng mở (gian hàng + người) hoặc cửa đóng
	if a.KieuTang1 == 2 then
		lay("MauCuaHang").dung(C, k, a.LoaiHang, a.DemMo == true, false)
	else
		C.than(k)
		C.tang1(k, a.KieuTang1)
	end
	local MAU_KINH = Color3.fromRGB(92, 140, 160)
	local MAU_VIEN = Color3.fromRGB(226, 228, 230)
	for i = 2, k.T do
		params:Pause()
		local yF = k.y0 + (i - 1) * k.h
		C.tam(k, "VienSan", 0, yF - 0.45, k.W, 0.9, 0.35, MAU_VIEN, Enum.Material.SmoothPlastic)
		C.tam(k, "KinhTang", 0, yF + 0.45, k.W - 0.6, k.h - 0.9, 0.2, MAU_KINH, Enum.Material.Glass)
	end
	-- đố nhôm đứng chạy suốt các tầng trên
	if k.T >= 2 then
		local yDay = k.y0 + k.h
		local cao = k.H / 2 - yDay
		local n = math.clamp(math.floor(k.W / 6), 1, 4)
		for j = 0, n do
			local x = -k.W / 2 + 0.25 + (k.W - 0.5) * j / n
			C.tam(k, "DoNhom", x, yDay, 0.4, cao, 0.3, Color3.fromRGB(170, 172, 176), Enum.Material.Metal)
		end
	end
	C.lanCanMai(k)
	C.bonNuoc(k, k.H / 2, k.zM + math.min(k.D * 0.5, 14))
end

return NhaKinh
