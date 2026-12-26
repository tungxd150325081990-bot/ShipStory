--!strict
-- BanhXeQuay (LocalScript, StarterPlayerScripts/Client) — chỉ chạy trên máy người chơi — bước 5.4 (#161)
-- Xe có mô hình đẹp (ServerStorage/MauXe) đang có người lái, trong ~50 m quanh camera:
--   • 2 bánh quay đúng theo quãng đường xe đi được (bánh có căm nên đứng im là thấy ngay);
--   • xe đạp: đĩa + đùi quay, 2 bàn chân người lái đạp theo (dời Attachment ChanTrai / ChanPhai mà IKControl của DangNgoiXe
--     đang bám). Thả ga / phanh thì ngừng đạp như xe thật; xe đạp điện chỉ đạp khi hết pin.
-- Mỗi máy tự tính từ vị trí xe, không gửi gì qua mạng. Xe khối thô và xe đang đỗ: bỏ qua.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local BAN_KINH = 180 -- studs ≈ 50 m
local TI_SO_LIP = 3 -- bánh quay 3 vòng thì đĩa quay 1 vòng
local GIAM_TOC_THA = 4 -- studs/s²: giảm tốc nhanh hơn chừng này = đang thả trôi / phanh, chân ngừng đạp

type Quay = { han: Weld, goc: CFrame, r: number }
type Xe = {
	goc: BasePart,
	banh: { Quay },
	dui: Quay?,
	chan: { { diem: Attachment, goc: CFrame, dau: number } },
	pos: Vector3?,
	v: number,
	aBanh: number,
	aDui: number,
}
local ds: { [Model]: Xe } = {}

local function quayCua(xe: Model, ten: string, r: number?): Quay?
	local p = xe:FindFirstChild(ten)
	local han = p and p:FindFirstChildOfClass("Weld")
	if p and p:IsA("MeshPart") and han then
		return { han = han, goc = han.C0, r = r or p.Size.Y / 2 }
	end
	return nil
end

local function docXe(xe: Model): Xe?
	local goc = xe.PrimaryPart
	local truoc, sau = quayCua(xe, "BanhTruoc"), quayCua(xe, "BanhSau")
	if not goc or not truoc or not sau then
		return nil -- xe khối thô, hoặc mối hàn chưa tải xong (khung hình sau thử lại)
	end
	local x: Xe = { goc = goc, banh = { truoc, sau }, dui = nil, chan = {}, pos = nil, v = 0, aBanh = 0, aDui = 0 }
	local dai = goc:GetAttribute("DuiDai")
	if typeof(dai) == "number" then
		x.dui = quayCua(xe, "DuiDia", dai)
		for ten, dau in { ChanTrai = -1, ChanPhai = 1 } do
			local a = goc:FindFirstChild(ten)
			if a and a:IsA("Attachment") then
				table.insert(x.chan, { diem = a, goc = a.CFrame + Vector3.new(0, 0, dai * dau), dau = dau }) -- về tâm đĩa
			end
		end
	end
	return x
end

RunService.PreAnimation:Connect(function(dt: number)
	local cam = workspace.CurrentCamera
	if not cam or dt <= 0 then
		return
	end
	local camPos = cam.CFrame.Position
	for _, pl in Players:GetPlayers() do
		local nv = pl.Character
		local xe = nv and nv:FindFirstChild("XeCuaToi")
		if not (xe and xe:IsA("Model")) then
			continue
		end
		local x = ds[xe]
		if not x then
			local moi = docXe(xe)
			if not moi then
				continue
			end
			ds[xe] = moi
			x = moi
			xe.AncestryChanged:Connect(function() -- xuống xe / cất xe
				if not xe:FindFirstAncestorOfClass("Workspace") or xe.Name ~= "XeCuaToi" then
					ds[xe] = nil
				end
			end)
		end
		local cf = x.goc.CFrame
		local truoc = x.pos
		x.pos = cf.Position
		if not truoc or (cf.Position - camPos).Magnitude > BAN_KINH then
			continue
		end
		local di = (cf.Position - truoc):Dot(cf.LookVector) -- quãng đi trong khung hình (âm = lùi)
		if math.abs(di) > 12 then
			continue -- dịch chuyển tức thời
		end
		local v = di / dt
		local vMoi = x.v + (v - x.v) * math.min(1, dt * 8)
		local thaTroi = (x.v - vMoi) / dt > GIAM_TOC_THA
		x.v = vMoi
		if math.abs(di) < 0.0005 then
			continue
		end
		local r = x.banh[1].r
		x.aBanh = (x.aBanh + di / r) % (2 * math.pi)
		for _, b in x.banh do
			b.han.C0 = b.goc * CFrame.Angles(-x.aBanh, 0, 0)
		end
		local dui = x.dui
		if dui and di > 0 and not thaTroi then
			if x.goc:GetAttribute("DapKhiHetPin") == true and (tonumber(pl:GetAttribute("Xang")) or 0) > 0 then
				continue
			end
			x.aDui = (x.aDui + di / r / TI_SO_LIP) % (2 * math.pi)
			dui.han.C0 = dui.goc * CFrame.Angles(-x.aDui, 0, 0)
			local s, c = math.sin(x.aDui) * dui.r, math.cos(x.aDui) * dui.r
			for _, ch in x.chan do
				ch.diem.CFrame = ch.goc + Vector3.new(0, -s * ch.dau, -c * ch.dau) -- bàn đạp phải ở trước thì đi xuống trước
			end
		end
	end
end)
