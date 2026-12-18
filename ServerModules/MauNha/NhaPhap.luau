--!strict
-- NhaPhap (ModuleScript, ServerStorage/ServerModules/MauNha) — MẪU 5: nhà kiểu Pháp tường vàng, cửa chớp xanh cao, gờ chỉ trắng mỗi tầng (Tràng Tiền, Ngô Quyền, Lý Thái Tổ…) (bước 5.6, #146)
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

local NhaPhap = {}

NhaPhap.Attributes = {
	Tang = 3,
	Son = 1,
	KieuTang1 = 1,
	Hat = 0,
	LoaiHang = "TapHoa",
	DemMo = false,
	MatThoang = true,
}

function NhaPhap.OnGenerate(params: any, cha: Instance)
	local C = lay("MauNhaChung")
	local a = params.Attributes
	local k = C.khung(params, cha, C.SON_PHAP)
	-- tầng 1: cửa hàng mở (gian hàng + người) hoặc cửa đóng
	if a.KieuTang1 == 2 then
		lay("MauCuaHang").dung(C, k, a.LoaiHang, a.DemMo == true, false)
	else
		C.than(k)
		C.tang1(k, a.KieuTang1)
	end
	local caoCua = math.min(8.6, k.h - 2.4)
	for i = 2, k.T do
		params:Pause()
		local yF = k.y0 + (i - 1) * k.h
		C.goChi(k, yF - 0.3)
		C.hangCua(k, yF + 1.0, caoCua, "chop", false)
		-- tầng 2 nhà rộng: ban công lan can sắt chạy ngang
		if i == 2 and k.W >= 12 then
			C.banCong(k, yF, "sat")
		end
	end
	-- gờ đầu tường + tường chắn mái có ụ giữa (kiểu biệt thự Pháp)
	C.goChi(k, k.H / 2 - 0.9, 0.9, 0.6)
	C.lanCanMai(k)
	if k.W >= 10 then
		C.khoi(k, "UMai", CFrame.new(0, k.H / 2 + 2.2, k.zM + 0.2), Vector3.new(math.min(k.W * 0.35, 8), 1.4, 0.4), k.son, Enum.Material.Plaster)
	end
	if k.T <= 2 then
		C.maiNgoi(k)
	end
end

return NhaPhap
