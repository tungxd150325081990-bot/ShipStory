--!strict
-- NhaNhieuGian (ModuleScript, ServerStorage/ServerModules/MauNha) — MẪU 7: nhà mặt tiền rộng chia 2–4 gian (bước 5.6, #146)
-- Khối thô rộng trên bản đồ thường là cả dãy nhà liền nhau: mỗi gian dựng như 1 nhà ống riêng (màu sơn, tầng 1, cửa tầng trên riêng).
-- Máy dựng (Generator) của ProceduralModel: sửa file này thì mọi nhà dùng mẫu này tự dựng lại.
-- Thuộc tính: Tang, Son, KieuTang1 + LoaiHang + DemMo (của gian đầu), Hat (= mã nhà),
--   MatThoang (false = mặt tiền bị khối nhà khác đè → mọi gian đóng cửa).
-- Ít khối cho nhẹ máy: chỉ ~1/3 số gian mở hàng; tầng trên dùng hàng cửa sổ, 1 gian có ban công.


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

local NhaNhieuGian = {}

NhaNhieuGian.Attributes = {
	Tang = 3,
	Son = 1,
	KieuTang1 = 1,
	Hat = 0,
	LoaiHang = "TapHoa",
	DemMo = false,
	MatThoang = true,
}

function NhaNhieuGian.OnGenerate(params: any, cha: Instance)
	local C = lay("MauNhaChung")
	local CH = lay("MauCuaHang")
	local a = params.Attributes
	local k = C.khung(params, cha)
	local n = math.clamp(math.floor(k.W / 18 + 0.5), 2, 4)
	local bw = k.W / n
	local moDuoc = a.MatThoang ~= false
	local banCong = k.ng:NextInteger(1, n) -- gian có ban công
	-- gian mang thuộc tính của nhà (LoaiHang…): gian đầu; quán vào được (LoaiHang "NT_…", 5.6 Phần 4) thì gian giữa, gần điểm quán
	local gianChinh = if string.sub(tostring(a.LoaiHang), 1, 3) == "NT_" then math.floor(n / 2) + 1 else 1
	for b = 1, n do
		params:Pause()
		local son = C.MAU_SON[k.ng:NextInteger(1, 10)]
		local g = C.khungCon(k, -k.W / 2 + bw * (b - 0.5), bw, if b == 1 then k.son else son)
		-- tầng 1 của gian
		local kieu: number
		local loai: string = a.LoaiHang
		local demMo = false
		if b == gianChinh then
			kieu, demMo = a.KieuTang1, a.DemMo == true
		elseif moDuoc and k.ng:NextNumber() < 0.35 then
			kieu = 2
			if k.ng:NextNumber() >= 0.6 then
				loai = CH.LOAI[k.ng:NextInteger(1, #CH.LOAI)]
			end
		else
			kieu = ({ 1, 1, 3, 4 })[k.ng:NextInteger(1, 4)]
		end
		if kieu == 2 then
			CH.dung(C, g, loai, demMo, false)
		else
			C.than(g)
			C.tang1(g, kieu)
		end
		-- tầng trên của gian
		local caoCua = math.min(7, g.h - 3.2)
		for i = 2, g.T do
			local yF = g.y0 + (i - 1) * g.h
			if b == banCong and i == 2 then
				C.cua(g, 0, yF + 0.5, math.min(g.W - 3, 8), math.min(8.2, g.h - 1.6), "kinh")
				C.banCong(g, yF, "sat")
			else
				C.hangCua(g, yF + 2.0, caoCua, if b % 2 == 0 then "chop" else "kinh", i % 2 == 1, 2)
			end
		end
		C.lanCanMai(g)
	end
	C.bonNuoc(k, k.H / 2, k.zM + math.min(k.D * 0.5, 14))
end

return NhaNhieuGian
