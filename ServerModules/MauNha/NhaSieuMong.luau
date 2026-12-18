--!strict
-- NhaSieuMong (ModuleScript, ServerStorage/ServerModules/MauNha) — MẪU 4: nhà ống siêu mỏng (mặt tiền dưới ≈ 2,8 m), mỗi tầng 1 cửa đứng, ban công nhỏ xen mái hắt (bước 5.6, #146)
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

local NhaSieuMong = {}

NhaSieuMong.Attributes = {
	Tang = 4,
	Son = 1,
	KieuTang1 = 1,
	Hat = 0,
	LoaiHang = "TapHoa",
	DemMo = false,
	MatThoang = true,
}

function NhaSieuMong.OnGenerate(params: any, cha: Instance)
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
	local rong = math.max(1.6, k.W - 2.6)
	local caoCua = math.min(8.2, k.h - 1.6)
	for i = 2, k.T do
		params:Pause()
		local yF = k.y0 + (i - 1) * k.h
		C.cua(k, 0, yF + 0.5, rong, caoCua, "kinh")
		if i % 2 == 0 then
			C.banCong(k, yF, "sat")
		else
			C.tam(k, "MaiHat", 0, yF + 0.5 + caoCua + 0.4, rong + 1.2, 0.25, 1.2, Color3.fromRGB(196, 194, 188), Enum.Material.Concrete)
		end
	end
	C.lanCanMai(k)
	if k.T >= 4 then
		C.tum(k)
	end
end

return NhaSieuMong
