--!strict
-- NhaSieuMongDep (ModuleScript, ServerStorage/ServerModules/MauNhaDep) — máy dựng (Generator) của ProceduralModel, bản mặt tiền đẹp (làm thử Hàng Bạc 26/12)
-- Thông số giống mẫu cũ trong MauNha nên đổi qua lại không mất gì (ThuMatTien.Bat / Tat). Phần dựng nằm ở MatTien.

local NHA_CU = game:GetService("ServerStorage"):WaitForChild("ServerModules"):WaitForChild("MauNha")
-- nạp bản sao, nạp lại khi Attribute "PhienBan" của file đổi (Studio giữ bản require cũ trong bộ nhớ)
local daNap: { [Instance]: { m: any, ban: any } } = {}
local function lay(nguon: Instance): any
	local ban = nguon:GetAttribute("PhienBan")
	local o = daNap[nguon]
	if not o or o.ban ~= ban then
		o = { m = require((nguon :: ModuleScript):Clone()) :: any, ban = ban }
		daNap[nguon] = o
	end
	return o.m
end

local Mau = {}

Mau.Attributes = {
	Tang = 3,
	Son = 1,
	KieuTang1 = 1,
	Hat = 0,
	LoaiHang = "TapHoa",
	DemMo = false,
	MatThoang = true,
	BiDe = "", -- các đoạn mặt tiền bị nhà bên đè (ThuMatTien tính)
}

function Mau.OnGenerate(params: any, cha: Instance)
	lay(script.Parent:WaitForChild("MatTien")).dung(params, cha, "Mong", lay(NHA_CU:WaitForChild("MauNhaChung")), lay(NHA_CU:WaitForChild("MauCuaHang")))
end

return Mau
