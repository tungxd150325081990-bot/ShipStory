--!strict
-- Nha5Tang (ModuleScript, ServerStorage/ServerModules/MauNha) — MẪU 3: nhà ống 4–5 tầng, chuồng cọp, tum mái tôn + bồn nước (bước 5.6, #146)
-- Máy dựng (Generator) của ProceduralModel: sửa file này thì mọi nhà dùng mẫu này tự dựng lại.
-- Tầng 2 ban công; tầng 3 chuồng cọp; các tầng trên xen kẽ cửa sổ có mái hắt / ban công. Trên sân thượng có tum + bồn nước.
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

local Nha5Tang = {}

Nha5Tang.Attributes = {
	Tang = 5,
	Son = 1,
	KieuTang1 = 1,
	Hat = 0,
	LoaiHang = "TapHoa",
	DemMo = false,
}

function Nha5Tang.OnGenerate(params: any, cha: Instance)
	local C = lay("MauNhaChung")
	local a = params.Attributes
	local k = C.khung(params, cha)
	-- tầng 1: cửa hàng mở (gian hàng + người, bạt thả từ ban công tầng 2) hoặc cửa đóng
	if a.KieuTang1 == 2 then
		lay("MauCuaHang").dung(C, k, a.LoaiHang, a.DemMo == true, k.T >= 2)
	else
		C.than(k)
		C.tang1(k, a.KieuTang1)
	end
	local lanCan = if k.ng:NextNumber() < 0.6 then "sat" else "xay"
	local caoCua = math.min(8.2, k.h - 1.6)
	for i = 2, k.T do
		params:Pause()
		local yF = k.y0 + (i - 1) * k.h
		if i == 2 then
			C.cua(k, 0, yF + 0.5, math.min(k.W - 3, 8), caoCua, "kinh")
			C.banCong(k, yF, lanCan)
		elseif i == 3 then
			C.chuongCop(k, yF)
		elseif i % 2 == 0 then
			C.cua(k, 0, yF + 0.5, math.min(k.W - 3, 8), caoCua, "kinh")
			C.banCong(k, yF, lanCan)
		else
			C.hangCua(k, yF + 2.4, math.min(6, k.h - 4), "kinh", true)
		end
		if k.ng:NextNumber() < 0.4 then
			C.dieuHoa(k, yF)
		end
	end
	C.lanCanMai(k)
	C.tum(k)
end

return Nha5Tang
