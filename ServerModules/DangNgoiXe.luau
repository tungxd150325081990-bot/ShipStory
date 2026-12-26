--!strict
-- DangNgoiXe (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG (bước 5.4, #161)
-- Người lái cầm tay lái, đặt chân lên gác chân khi ngồi xe có mô hình đẹp. XeService gọi 1 lần lúc lên xe.
--   • Mẫu xe khai báo chỗ đặt tay / chân bằng 4 Attachment trong khối "Goc": TayTrai, TayPhai, ChanTrai, ChanPhai (DungMauXe tạo).
--     Xe khối thô không có 4 điểm này → không làm gì, giữ dáng ngồi mặc định như cũ.
--   • Dùng IKControl có sẵn của Roblox: server tạo, mỗi máy tự tính góc khớp nên ai nhìn cũng thấy giống nhau,
--     người to / nhỏ đều với tới, không tốn mạng.
--   • Đang nhận / uống cốc nước trên xe (CamCoc, #158): tạm thả tay phải để hoạt cảnh uống chạy đúng.
--   • Xe đang chạy thì gạt chân chống (ẩn khối "ChanChong" của mô hình); XeService hiện lại khi xuống xe.

local DangNgoiXe = {}

-- tay / chân: khớp gốc, đầu mút, hướng gập khuỷu / gối so với Goc (x tính cho bên phải, bên trái tự đảo dấu)
local CHI = {
	{ ten = "Tay", goc = "UpperArm", mut = "Hand", gap = Vector3.new(3.2, 1.2, 0.2), kieu = Enum.IKControlType.Position },
	{ ten = "Chan", goc = "UpperLeg", mut = "Foot", gap = Vector3.new(1, 3.2, -4), kieu = Enum.IKControlType.Transform },
}
local BEN = { { vn = "Trai", en = "Left", dau = -1 }, { vn = "Phai", en = "Right", dau = 1 } }

function DangNgoiXe.Gan(nv: Model, mo: Model)
	local chanChong = mo:FindFirstChild("ChanChong")
	if chanChong and chanChong:IsA("BasePart") then
		chanChong.Transparency = 1
	end
	local goc = mo.PrimaryPart
	local hum = nv:FindFirstChildOfClass("Humanoid")
	if not goc or not hum or not goc:FindFirstChild("TayPhai") then
		return
	end
	local ds: { IKControl } = {}
	local tayPhai: IKControl? = nil
	for _, c in CHI do
		for _, b in BEN do
			local dich = goc:FindFirstChild(c.ten .. b.vn)
			local dau, mut = nv:FindFirstChild(b.en .. c.goc), nv:FindFirstChild(b.en .. c.mut)
			if dich and dau and mut then -- nhân vật R6 không có các khối này: bỏ qua
				local huong = Instance.new("Attachment")
				huong.Name = "Gap" .. c.ten .. b.vn
				huong.Position = Vector3.new(c.gap.X * b.dau, c.gap.Y, c.gap.Z)
				huong.Parent = goc
				local k = Instance.new("IKControl")
				k.Name = "NgoiXe_" .. c.ten .. b.vn
				k.Type = c.kieu
				k.ChainRoot, k.EndEffector = dau, mut
				k.Target, k.Pole = dich, huong
				k.SmoothTime = 0.08
				k.Parent = hum
				table.insert(ds, k)
				if c.ten == "Tay" and b.vn == "Phai" then
					tayPhai = k
				end
			end
		end
	end
	if #ds == 0 then
		return
	end
	local function xemCoc()
		if tayPhai then
			tayPhai.Enabled = nv:GetAttribute("CamCoc") == nil
		end
	end
	xemCoc()
	local noiCoc = nv:GetAttributeChangedSignal("CamCoc"):Connect(xemCoc)
	-- xuống xe (mô hình chuyển sang Workspace/XeDo) hoặc cất xe: trả lại dáng bình thường
	local noiXe: RBXScriptConnection? = nil
	noiXe = mo.AncestryChanged:Connect(function()
		if mo:IsDescendantOf(nv) then
			return
		end
		noiCoc:Disconnect()
		if noiXe then
			noiXe:Disconnect()
		end
		for _, k in ds do
			k:Destroy()
		end
	end)
end

return DangNgoiXe
