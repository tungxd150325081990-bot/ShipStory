--!strict
-- BongThoai (ModuleScript, StarterPlayerScripts/Client) — #152: bong bóng lời thoại trên đầu nhân vật nói, CHỈ MÁY MÌNH THẤY.
-- Dùng chung cho chủ quán / cô chủ trà đá / mình gọi món (Client/NangLuong), Chú Tư (Client/ChoXeCu), cô chủ trọ (Client/NhaTro),
-- Anh Mười (Client/NgayDau), CSGT (Client/CSGT), chủ quán đưa hàng / khách nhận hàng (Client/GiaoTanCua).
-- Sửa 19/12 (anh báo "vẫn bị đè lên nhau"): bong bóng KHÔNG còn là BillboardGui (luôn nằm dưới mọi bảng chữ của màn hình)
-- mà là khung trong ScreenGui riêng "BongThoaiGui" (DisplayOrder 8, trên các bảng thường, dưới bảng toàn màn hình), mỗi khung
-- hình chiếu theo đầu người nói. 4 lần / giây dò các bảng chữ đang hiện trên màn hình (thông báo, nút, khung hướng dẫn,
-- bong bóng khác) rồi chọn chỗ đặt ít chồng nhất: trên đầu → lệch trái / phải → dưới đầu. Đang mở bảng lớn (≥ 30% màn hình,
-- vd điện thoại 📱, bảng chợ xe) thì tạm ẩn bong bóng.
--   local b = BongThoai.Tao("BongThoaiChuTu", 240)                       -- tạo 1 lần cho mỗi người nói
--   BongThoai.Noi(b, dauNguoiNoi, "🧔 Chú Tư", "Thôi được, chú thêm cho!") -- tự tắt sau 5–9 giây theo độ dài câu
--   BongThoai.Noi(b, dau, tieuDe, chu, 0)                                -- giay = 0: hiện tới khi gọi BongThoai.Tat(b)
--   BongThoai.DangHien(b) · BongThoai.Tat(b) · BongThoai.TimDau(model) (Toc / Mu / Dau / Head)
--   BongThoai.AnKem(b, { nhanTen })  -- nhãn tên ngoài model người nói, tạm ẩn khi đang nói (nhãn trong model tự ẩn)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local BongThoai = {}

export type Bong = {
	khung: Frame, tieuDe: TextLabel, chu: TextLabel, duoi: Frame,
	rong: number, xa: number, dau: BasePart?, hien: boolean, ma: number, cach: number,
	anKem: { Instance }, daAn: { BillboardGui },
}

local nguoiChoi = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "BongThoaiGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true -- toạ độ = toạ độ khung nhìn của camera (WorldToViewportPoint)
gui.DisplayOrder = 8 -- trên giao diện thường + khung Anh Mười (6) + Sổ tay (7)
gui.Parent = nguoiChoi:WaitForChild("PlayerGui")

local dsBong: { Bong } = {}
local noiVong: RBXScriptConnection? = nil
local luaChonLuc = 0
local chuongNgai: { Rect } = {}
local coBangLon = false

local function tiLeManHinh(): number
	local cam = workspace.CurrentCamera
	local cao = if cam then cam.ViewportSize.Y else 720
	return math.clamp(cao / 560, 0.85, 1.1) -- chữ không nhỏ quá trên điện thoại
end

-- nen: màu nền (mặc định trắng = người khác nói; xanh nhạt = mình nói) · richText: cho phép <b>…</b> (CSGT)
function BongThoai.Tao(ten: string, rong: number, nen: Color3?, richText: boolean?): Bong
	local mauNen = nen or Color3.fromRGB(252, 252, 250)
	local khung = Instance.new("Frame")
	khung.Name = ten
	khung.Size = UDim2.fromOffset(rong, 0)
	khung.AutomaticSize = Enum.AutomaticSize.Y
	khung.BackgroundColor3 = mauNen
	khung.Visible = false
	khung.ZIndex = 2
	local goc = Instance.new("UICorner")
	goc.CornerRadius = UDim.new(0, 12)
	goc.Parent = khung
	local vien = Instance.new("UIStroke")
	vien.Color = Color3.fromRGB(190, 196, 206)
	vien.Thickness = 1
	vien.Parent = khung
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 7), UDim.new(0, 9)
	pad.Parent = khung
	local ds = Instance.new("UIListLayout")
	ds.Padding = UDim.new(0, 3)
	ds.SortOrder = Enum.SortOrder.LayoutOrder
	ds.Parent = khung
	-- đuôi bong bóng (ô vuông xoay 45°) chỉ về người đang nói; nằm ngoài layout
	local duoi = Instance.new("Frame")
	duoi.Name = "Duoi"
	duoi.AnchorPoint = Vector2.new(0.5, 0.5)
	duoi.Size = UDim2.fromOffset(14, 14)
	duoi.Rotation = 45
	duoi.BackgroundColor3 = mauNen
	duoi.BorderSizePixel = 0
	duoi.Visible = false
	duoi.ZIndex = 1
	duoi.Parent = gui
	local function nhan(thuTu: number, co: number, mau: Color3): TextLabel
		local t = Instance.new("TextLabel")
		t.LayoutOrder = thuTu
		t.BackgroundTransparency = 1
		t.Size = UDim2.new(1, 0, 0, 0)
		t.AutomaticSize = Enum.AutomaticSize.Y
		t.TextWrapped = true
		t.RichText = richText == true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Font = Enum.Font.GothamMedium
		t.TextSize = co
		t.TextColor3 = mau
		t.ZIndex = 3
		t.Text = ""
		t.Parent = khung
		return t
	end
	local b: Bong = {
		khung = khung, tieuDe = nhan(1, 12, Color3.fromRGB(110, 116, 128)), chu = nhan(2, 15, Color3.fromRGB(28, 30, 36)),
		duoi = duoi, rong = rong, xa = 90, dau = nil, hien = false, ma = 0, cach = 1,
		anKem = {}, daAn = {},
	}
	khung.Parent = gui
	table.insert(dsBong, b)
	return b
end

-- ===================== DÒ BẢNG CHỮ ĐANG HIỆN (chướng ngại) =====================
local function vungHien(o: GuiObject, bu: Vector2): Rect
	local p = o.AbsolutePosition + bu
	return Rect.new(p, p + o.AbsoluteSize)
end

local function quet(o: Instance, bu: Vector2, dienTichMH: number, sau: number)
	for _, c in o:GetChildren() do
		if not c:IsA("GuiObject") or not c.Visible then
			continue
		end
		local kt = c.AbsoluteSize
		if kt.X < 4 or kt.Y < 4 then
			continue
		end
		local nen = c.BackgroundTransparency < 0.9
		local coChu = (c:IsA("TextLabel") or c:IsA("TextButton")) and (c :: any).Text ~= "" and (c :: any).TextTransparency < 0.9
		local coHinh = (c:IsA("ImageLabel") or c:IsA("ImageButton")) and (c :: any).Image ~= "" and (c :: any).ImageTransparency < 0.9
		local dienTich = kt.X * kt.Y
		if dienTich > dienTichMH * 0.3 then
			if c.BackgroundTransparency < 0.5 then
				coBangLon = true -- bảng lớn đang mở (điện thoại, bảng chợ xe, màn ngủ…)
				return
			end
			if sau < 5 then
				quet(c, bu, dienTichMH, sau + 1) -- khung chứa trong suốt: xem các con
			end
		elseif nen or coChu or coHinh then
			table.insert(chuongNgai, vungHien(c, bu))
		elseif sau < 5 then
			quet(c, bu, dienTichMH, sau + 1)
		end
		if coBangLon then
			return
		end
	end
end

local function doChuongNgai(vp: Vector2)
	table.clear(chuongNgai)
	coBangLon = false
	-- AbsolutePosition của MỌI ScreenGui tính từ dưới thanh trên cùng (gui bỏ inset có gốc âm),
	-- nên đổi sang toạ độ màn hình bằng cách trừ gốc của gui bong bóng (gui này bỏ inset)
	local bu = -gui.AbsolutePosition
	local dienTichMH = vp.X * vp.Y
	for _, sg in nguoiChoi.PlayerGui:GetChildren() do
		if sg == gui or not sg:IsA("ScreenGui") or not sg.Enabled then
			continue
		end
		quet(sg, bu, dienTichMH, 1)
		if coBangLon then
			return
		end
	end
end

local function chongLen(a: Rect, b: Rect): number
	local w = math.min(a.Max.X, b.Max.X) - math.max(a.Min.X, b.Min.X)
	local h = math.min(a.Max.Y, b.Max.Y) - math.max(a.Min.Y, b.Min.Y)
	return if w > 0 and h > 0 then w * h else 0
end

-- 7 chỗ đặt thử: trên đầu (giữa / lệch trái / lệch phải / lệch xa), dưới đầu (giữa / trái / phải)
local LECH = { 0, -0.42, 0.42, -0.85, 0.85 }
local function viTriTheoCach(cach: number, dx: number, dy: number, w: number, h: number): (number, number, boolean)
	if cach <= 5 then
		return dx - w / 2 + LECH[cach] * w, dy - 14 - h, true
	end
	local l = if cach == 6 then 0 elseif cach == 7 then -0.42 else 0.42
	return dx - w / 2 + l * w, dy + 64, false -- dưới đầu (che phần thân người nói, chỉ dùng khi trên đầu kín chỗ)
end

local function chonCach(b: Bong, dx: number, dy: number, w: number, h: number, vp: Vector2, daDat: { Rect }): number
	local tot, diemTot = b.cach, math.huge
	for cach = 1, 8 do
		local x, y = viTriTheoCach(cach, dx, dy, w, h)
		local r = Rect.new(x, y, x + w, y + h)
		local diem = 0
		for _, o in chuongNgai do
			diem += chongLen(r, o)
		end
		for _, o in daDat do
			diem += chongLen(r, o) * 2
		end
		-- ra ngoài màn hình: phạt nặng
		local trong = chongLen(r, Rect.new(0, 0, vp.X, vp.Y))
		diem += (w * h - trong) * 3
		-- ưu tiên trên đầu, ít lệch; giữ chỗ cũ cho đỡ nhảy
		diem += (if cach <= 5 then math.abs(LECH[cach]) * 0.08 else 0.25) * w * h
		if cach == b.cach then
			diem -= 0.05 * w * h
		end
		if diem < diemTot then
			tot, diemTot = cach, diem
		end
	end
	return tot
end

-- ===================== VÒNG VẼ (chỉ chạy khi có bong bóng đang hiện) =====================
local function capNhat()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local vp = cam.ViewportSize
	local bay = os.clock()
	local chonLai = bay >= luaChonLuc
	if chonLai then
		luaChonLuc = bay + 0.25
		doChuongNgai(vp)
	end
	local daDat: { Rect } = {}
	local conHien = false
	for _, b in dsBong do
		if not b.hien then
			continue
		end
		local dau = b.dau
		if not (dau and dau:IsDescendantOf(workspace)) then
			BongThoai.Tat(b) -- người nói đã biến mất
			continue
		end
		conHien = true
		local dinh = dau.Position + Vector3.new(0, dau.Size.Y / 2 + 0.35, 0)
		local sp, trongMH = cam:WorldToViewportPoint(dinh)
		local xa = (cam.CFrame.Position - dinh).Magnitude
		if sp.Z <= 0 or xa > b.xa or coBangLon or not trongMH and (sp.X < -200 or sp.X > vp.X + 200) then
			b.khung.Visible = false
			b.duoi.Visible = false
			continue
		end
		local s = tiLeManHinh()
		local w = math.floor(b.rong * s)
		if b.khung.Size.X.Offset ~= w then
			b.khung.Size = UDim2.fromOffset(w, 0)
			b.tieuDe.TextSize = math.floor(13 * s)
			b.chu.TextSize = math.floor(16 * s)
		end
		local h = b.khung.AbsoluteSize.Y
		if chonLai then
			b.cach = chonCach(b, sp.X, sp.Y, w, h, vp, daDat)
		end
		local x, y, trenDau = viTriTheoCach(b.cach, sp.X, sp.Y, w, h)
		x = math.clamp(x, 4, math.max(4, vp.X - w - 4))
		y = math.clamp(y, 4, math.max(4, vp.Y - h - 4))
		b.khung.Position = UDim2.fromOffset(x, y)
		b.khung.Visible = true
		-- đuôi chỉ về đầu người nói, nằm trên mép dưới (bong bóng trên đầu) hoặc mép trên (bong bóng dưới đầu)
		local xd = math.clamp(sp.X, x + 16, x + w - 16)
		b.duoi.Position = UDim2.fromOffset(xd, if trenDau then y + h else y)
		b.duoi.Visible = true
		table.insert(daDat, Rect.new(x, y, x + w, y + h))
	end
	if not conHien and noiVong then
		noiVong:Disconnect()
		noiVong = nil
	end
end

local function batVong()
	if not noiVong then
		luaChonLuc = 0
		noiVong = RunService.RenderStepped:Connect(capNhat)
	end
end

-- ===================== ẨN NHÃN TÊN CỦA NGƯỜI ĐANG NÓI =====================
-- Bong bóng đã ghi tên người nói, nên lúc đang nói thì tạm ẩn các nhãn tên (BillboardGui) nằm trong model người nói
-- và các nhãn ghi thêm bằng BongThoai.AnKem (vd nhãn "Chú Tư · mua bán xe cũ" gắn trên quầy). Chỉ đổi trên máy mình.
local function hienTen(b: Bong)
	for _, bb in b.daAn do
		if bb.Parent then
			bb.Enabled = true
		end
	end
	table.clear(b.daAn)
end

local function anMot(b: Bong, bb: Instance)
	if bb:IsA("BillboardGui") and bb.Enabled then
		bb.Enabled = false
		table.insert(b.daAn, bb)
	end
end

local function anTen(b: Bong)
	local dau = b.dau
	local m = dau and dau:FindFirstAncestorOfClass("Model")
	if m and m ~= workspace and #m:GetChildren() <= 40 then -- chỉ model người (nhỏ), không quét cả dãy nhà
		for _, c in m:GetDescendants() do
			anMot(b, c)
		end
	end
	for _, c in b.anKem do
		if c.Parent then
			anMot(b, c)
		end
	end
end

-- ghi thêm các nhãn tên cần ẩn khi người này nói (nhãn không nằm trong model người nói)
function BongThoai.AnKem(b: Bong, ds: { Instance })
	b.anKem = ds
end

-- thời gian hiện câu: câu dài đọc lâu hơn (5–9 giây)
function BongThoai.GiayDoc(chu: string): number
	return math.clamp(3 + (utf8.len(chu) or #chu) / 14, 5, 9)
end

-- dau: phần đầu người nói (BasePart) · giay: nil = theo độ dài câu · 0 = hiện mãi tới khi Tat
function BongThoai.Noi(b: Bong, dau: Instance, tieuDe: string?, chu: string, giay: number?)
	b.ma += 1
	local ma = b.ma
	hienTen(b)
	b.dau = if dau:IsA("BasePart") then dau else nil
	b.tieuDe.Text = tieuDe or ""
	b.tieuDe.Visible = tieuDe ~= nil and tieuDe ~= ""
	b.chu.Text = chu
	b.hien = b.dau ~= nil
	luaChonLuc = 0 -- câu mới: chọn lại chỗ đặt ngay
	if b.hien then
		anTen(b)
		batVong()
	end
	local g = if giay == nil then BongThoai.GiayDoc(chu) else giay
	if g > 0 then
		task.delay(g, function()
			if b.ma == ma then
				BongThoai.Tat(b)
			end
		end)
	end
end

function BongThoai.Tat(b: Bong)
	b.ma += 1
	b.hien = false
	b.khung.Visible = false
	b.duoi.Visible = false
	hienTen(b)
end

function BongThoai.DangHien(b: Bong): boolean
	return b.hien
end

-- phần trên cùng của đầu người khối thô để gắn bong bóng (nil nếu chưa tải — StreamingEnabled)
function BongThoai.TimDau(m: Instance?): BasePart?
	if not m then
		return nil
	end
	for _, ten in { "Toc", "Mu", "Dau", "Head" } do
		local p = m:FindFirstChild(ten)
		if p and p:IsA("BasePart") then
			return p
		end
	end
	return nil
end

return BongThoai
