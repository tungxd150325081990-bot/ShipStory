--!strict
-- KhoiCao (ModuleScript, ServerStorage/ServerModules/MauNha) — MẪU 8: khối cao 6–12 tầng (khách sạn, văn phòng): dải cửa sổ mỗi tầng, gờ đầu tường, tum kỹ thuật (bước 5.6, #146)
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

local KhoiCao = {}

KhoiCao.Attributes = {
	Tang = 9,
	Son = 1,
	KieuTang1 = 1,
	Hat = 0,
	LoaiHang = "TapHoa",
	DemMo = false,
	MatThoang = true,
}

function KhoiCao.OnGenerate(params: any, cha: Instance)
	local C = lay("MauNhaChung")
	local a = params.Attributes
	local k = C.khung(params, cha)
	-- tầng 1: cửa hàng mở (gian hàng + người) hoặc cửa đóng
	if a.KieuTang1 == 2 then
		lay("MauCuaHang").dung(C, k, a.LoaiHang, a.DemMo == true, true)
	else
		C.than(k)
		C.tang1(k, a.KieuTang1)
	end
	local MAU_CUA = Color3.fromRGB(70, 96, 110)
	for i = 2, k.T do
		if i % 3 == 0 then
			params:Pause()
		end
		local yF = k.y0 + (i - 1) * k.h
		C.tam(k, "DaiCua", 0, yF + k.h * 0.3, k.W - 2, k.h * 0.45, 0.15, MAU_CUA, Enum.Material.Glass)
	end
	C.goChi(k, k.H / 2 - 1.2, 1.2, 0.5)
	C.lanCanMai(k)
	C.tum(k)
end

return KhoiCao
