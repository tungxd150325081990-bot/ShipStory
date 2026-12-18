--!strict
-- NhaCo (ModuleScript, ServerStorage/ServerModules/MauNha) — MẪU 1: nhà cổ phố cổ 1–2 tầng, mái ngói dốc ra phố (bước 5.6, #146)
-- Máy dựng (Generator) của ProceduralModel: sửa file này thì mọi nhà dùng mẫu này tự dựng lại.
-- Thuộc tính: Tang (số tầng), Son (số màu sơn), KieuTang1 (1 cửa cuốn · 2 cửa hàng mở · 3 cửa sắt xếp · 4 cửa gỗ), Hat (hạt ngẫu nhiên = mã nhà),
-- LoaiHang + DemMo (cửa hàng mở, xem MauCuaHang).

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

local NhaCo = {}

NhaCo.Attributes = {
	Tang = 2,
	Son = 1,
	KieuTang1 = 4,
	Hat = 0,
	LoaiHang = "TapHoa",
	DemMo = false,
}

function NhaCo.OnGenerate(params: any, cha: Instance)
	local C = lay("MauNhaChung")
	local a = params.Attributes
	local k = C.khung(params, cha, C.SON_NHA_CO)
	-- tầng 1: cửa hàng mở (gian hàng + người) hoặc cửa đóng; nhà cổ dùng mái hiên ngói thay cho bạt
	if a.KieuTang1 == 2 then
		lay("MauCuaHang").dung(C, k, a.LoaiHang, a.DemMo == true, false)
	else
		C.than(k)
		C.tang1(k, a.KieuTang1)
	end
	if k.T >= 2 then
		C.maiHien(k)
		for i = 2, k.T do
			params:Pause()
			local yF = k.y0 + (i - 1) * k.h
			C.hangCua(k, yF + 2.4, math.min(6.4, k.h - 3.6), "chop", false)
		end
	end
	C.maiNgoi(k)
end

return NhaCo
