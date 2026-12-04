--!strict
-- ThoiTiet (ModuleScript, ServerStorage/ServerModules) — chỉ server — bước 4.1 (#124)
-- Thời tiết CHUNG cả server, server quyết định (client chỉ đọc Attribute để vẽ hiệu ứng):
--   • khoảng 1 trận mưa mỗi 48 phút chơi (2 ngày game), mỗi trận 3–5 phút (chủ dự án chốt 04/12, cân lại ở 6.7);
--   • báo trước 30 giây: ThoiTiet = "SapMua" (trời tối dần, app báo "Trời sắp mưa");
--   • đang mưa: ThoiTiet = "Mua" → đơn tạo lúc này tiền công ×1,25 (DongHoTheGioi.HeSoThoiDiem).
-- Không ai trả tiền để gọi mưa → không dính chính sách vật phẩm may rủi.
-- Để sau: mưa làm tắc thêm 1 mức + ngập nước (4.2), năng lượng tụt nhanh khi không mặc đồ đi mưa (4.5 / 4.8).

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ThoiTiet = {}

-- ===================== CẤU HÌNH =====================
local GIUA_HAI_TRAN_TU, GIUA_HAI_TRAN_DEN = 38 * 60, 58 * 60 -- giây giữa 2 lần bắt đầu mưa (trung bình 48 phút)
local TRAN_DAU_TU, TRAN_DAU_DEN = 8 * 60, 30 * 60 -- trận đầu tiên sau khi mở server
local MUA_TU, MUA_DEN = 3 * 60, 5 * 60 -- độ dài 1 trận
local BAO_TRUOC = 30 -- giây

local function dat(trangThai: string, tu: number?, den: number?)
	workspace:SetAttribute("ThoiTiet", trangThai)
	workspace:SetAttribute("MuaTu", tu)
	workspace:SetAttribute("MuaDen", den)
	print(string.format("[ThoiTiet] %s", if trangThai == "" then "Tạnh" elseif trangThai == "SapMua" then "Sắp mưa" else "Mưa"))
end

local phien = 0 -- đổi phiên = hủy lịch đang chờ (dùng khi thử trong Studio)

-- 1 trận mưa: báo trước → mưa → tạnh
local function motTran(p: number)
	local bay = workspace:GetServerTimeNow()
	local tu = bay + BAO_TRUOC
	local den = tu + math.random(MUA_TU, MUA_DEN)
	dat("SapMua", tu, den)
	task.wait(BAO_TRUOC)
	if p ~= phien then
		return
	end
	dat("Mua", tu, den)
	task.wait(math.max(0, den - workspace:GetServerTimeNow()))
	if p ~= phien then
		return
	end
	dat("")
end

local function lich(p: number, choDau: number)
	task.wait(choDau)
	while p == phien do
		local batDau = os.clock()
		motTran(p)
		if p ~= phien then
			return
		end
		local cho = math.random(GIUA_HAI_TRAN_TU, GIUA_HAI_TRAN_DEN) - (os.clock() - batDau)
		task.wait(math.max(60, cho))
	end
end

local daBatDau = false
function ThoiTiet.BatDau()
	if daBatDau then
		return
	end
	daBatDau = true
	dat("")
	phien += 1
	task.spawn(lich, phien, math.random(TRAN_DAU_TU, TRAN_DAU_DEN))

	-- CHỈ TRONG STUDIO: _ThoiTiet:Invoke("Mua" | "Tanh") để thử ngay
	if RunService:IsStudio() then
		local bf = Instance.new("BindableFunction")
		bf.Name = "_ThoiTiet"
		bf.OnInvoke = function(lenh: string): string
			phien += 1
			local p = phien
			if lenh == "Mua" then
				task.spawn(function()
					motTran(p)
					if p == phien then
						lich(p, math.random(GIUA_HAI_TRAN_TU, GIUA_HAI_TRAN_DEN))
					end
				end)
				return "sắp mưa (30 giây)"
			elseif lenh == "MuaNgay" then
				local bay = workspace:GetServerTimeNow()
				dat("Mua", bay, bay + MUA_DEN)
				task.delay(MUA_DEN, function()
					if p == phien then
						dat("")
						lich(p, math.random(GIUA_HAI_TRAN_TU, GIUA_HAI_TRAN_DEN))
					end
				end)
				return "mưa ngay (5 phút)"
			end
			dat("")
			task.spawn(lich, p, math.random(GIUA_HAI_TRAN_TU, GIUA_HAI_TRAN_DEN))
			return "tạnh"
		end
		bf.Parent = ServerStorage
	end
end

return ThoiTiet
