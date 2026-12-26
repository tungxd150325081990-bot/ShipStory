--!strict
-- XeService (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG (bước 3.1)
-- Quản lý chiếc xe người chơi đang đi:
--   • "LenXe": lấy XE ĐANG DÙNG trong hồ sơ, dựng mô hình (KhungXe), gắn vào nhân vật. Server dựng nên mọi người
--     đều thấy; xe gắn vào nhân vật (#82, cách A) nên máy người lái điều khiển mượt, không đổ, không lật.
--   • "XuongXe": cất xe.  • "Coi": bấm còi (mọi người nghe), có giới hạn tần suất.
--   • Mỗi giây server tự đo quãng đường thật của nhân vật khi đang trên xe → cộng km vào bản ghi xe và tổng km
--     (client KHÔNG gửi số km). Quãng đường vượt tốc độ tối đa của xe bị cắt bớt và ghi cảnh báo (chống hack, 3.13).
--   • "DoiXeThu": đổi sang mẫu xe khác để thử — CHỈ Studio, không lưu vào hồ sơ.
--   • Xăng / pin (bước 3.3, #85): server trừ xăng theo km thật; đổ xăng / sạc / gọi cứu hộ / đẩy giúp đều do
--     server kiểm tra (đứng đúng làn, đủ tiền, khóa chống bấm 2 lần) rồi mới trừ tiền qua EconomyService.
-- Attribute trên Player cho client đọc: "DangLaiXe" (bool), "XeMau" (mã mẫu xe đang chạy),
--   "Xang" (% xăng / pin của xe đang dùng), "HetXang" (bool, đang lái và hết xăng → người khác "Đẩy giúp" được),
--   "NguoiDay" (tên người đang đẩy giúp mình), "DangDay" (tên người mình đang đẩy), "CuuHoDen" (giờ server xăng cứu hộ tới),
--   "XeDoCF" (CFrame chỗ xe đang đỗ, nil = xe ở gara), "XeSacDen" (giờ server sạc xong).
--   • Xuống xe & lên đúng xe (bước 3.4, #86): xuống xe → xe đứng lại trên chân chống (Workspace/XeDo, không va chạm,
--     chỉ chủ xe lên được, server kiểm tra khoảng cách). "TimXe": bíp bíp + nháy đèn. "DatXeLaiGan": xe xa > 60 m thì
--     đặt xe lên đường cạnh chủ (60 giây / lần). Rời xe 10 phút (trừ lúc đang sạc) hoặc thoát game → xe về gara.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerModules = script.Parent
local DuLieuNguoiChoi = require(ServerModules:WaitForChild("DuLieuNguoiChoi"))
local RemoteGuard = require(ServerModules:WaitForChild("RemoteGuard"))
local KhungXe = require(ServerModules:WaitForChild("KhungXe"))
local DangNgoiXe = require(ServerModules:WaitForChild("DangNgoiXe")) -- 5.4 (#161): tay cầm lái, chân lên gác chân
local EconomyService = require(ServerModules:WaitForChild("EconomyService"))
local ThongSoXe = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ThongSoXe"))
local TramXang = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TramXang"))
local GiamSat = require(ServerModules:WaitForChild("GiamSat")) -- 3.13 (#123): miễn kiểm tra khi game tự đưa người đi
local SX = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SuaXeChung")) :: any -- 4.7 (#132): độ bền, thủng xăm
local DonVi = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DonVi")) :: any -- sửa 13/12: định dạng tiền trong câu báo

local XeService = {}

local STUDS_MOI_KM = 1000 / 0.28 -- 1 stud = 0,28 m
local DU_TOC_DO = 1.25 -- cho phép nhanh hơn tốc độ tối đa 25% (dốc, lệch thời gian mạng) trước khi coi là bất thường
local CHU_KY_DO = 1 -- giây

-- ===== Xăng / pin (#85) =====
local TOC_DAT = 5 -- km/h: hết xăng thì chỉ còn dắt xe
local TOC_DAY = 15 -- km/h: được người khác đẩy giúp (người đẩy cũng chỉ chạy tới mức này)
local TOC_DAP_HET_PIN = 20 -- km/h: xe đạp điện hết pin thì vẫn đạp được như xe đạp thường
local TG_SAC = 15 -- giây ngồi trên xe chờ sạc ở trạm (chủ dự án chốt 25/11; bước 3.4 đổi sang xuống xe cắm sạc)
local CUU_HO = { giay = 20, km = 2, heSoGia = 2, choMienPhi = 180 } -- xăng cứu hộ: tới sau 20 giây, đủ ~2 km, giá gấp đôi;
-- không đủ tiền thì cứu miễn phí, tối đa 1 lần / 3 phút (không bao giờ bị kẹt vì hết xăng + hết tiền)
-- ===== Xe đỗ (#86) =====
local XE_DO = {
	ganLen = 18, -- studs: đứng cách xe ≤ 18 (≈ 5 m, có trừ hao độ trễ mạng) mới cho lên xe / cắm sạc
	datLaiGan = 214, -- studs (≈ 60 m): xa hơn mới được "Dắt xe lại gần"
	choDat = 60, -- giây giữa 2 lần dắt xe lại gần
	veGara = 600, -- giây (10 phút) rời xe thì xe tự về gara
	nghieng = 7, -- độ nghiêng khi đứng trên chân chống
}
local DAY = { banKinh = 16, xaToiDa = 25, giayXa = 3, quangThuong = 357, thuong = 2000, soLanMoiGio = 3 }
-- đẩy giúp: đứng cách ≤ 16 studs mới bắt đầu; rời xa > 25 studs quá 3 giây thì thôi; đẩy được ≥ 100 m (357 studs)
-- thì người đẩy được thưởng 2.000đ, tối đa 3 lần mỗi giờ (chống 2 người "đẩy qua đẩy lại" để kiếm tiền)

-- Âm còi theo khung xe (#84): âm hiệu ứng có sẵn trên Roblox của Pro Sound Effects (đối tác cấp phép của Roblox,
-- dùng tự do trong game). Xe máy: còi điện "bíp" kiểu xe máy / xe nhỏ châu Âu; xe đạp: chuông "kính coong".
--   id: mã âm thanh · toc: cao độ (PlaybackSpeed) · dai: cắt sau chừng này giây (nil = phát hết)
local AM_COI: { [string]: { id: number, toc: number, to: number, dai: number? } } = {
	XeDap = { id = 9125390319, toc = 1.0, to = 0.7, dai = 1.3 }, -- Bicycle Bell Ringing (2,6 giây → cắt 1,3 giây)
	XeSo = { id = 9120383440, toc = 1.08, to = 0.9 }, -- Vehicle Horn Honk European Buzzing Whine 2 (0,55 giây)
	XeGa = { id = 9120383440, toc = 1.0, to = 0.9 },
}

type DangLai = {
	mo: Model,
	maXe: string, -- mã bản ghi xe trong hồ sơ
	mau: string, -- mã mẫu xe đang chạy (có thể khác bản ghi khi thử trong Studio)
	viTriCu: Vector3?,
	lanCoi: number,
	tocDo: number, -- studs/giây đo ở chu kỳ vừa rồi (để kiểm tra "đã dừng trong làn đổ xăng")
	laiThu: boolean?, -- 3.11: xe lái thử của cửa hàng (không có bản ghi, không tính km / xăng, không nhận đơn)
}
local dangLai: { [Player]: DangLai } = {}
local mauThu: { [Player]: string } = {} -- chỉ Studio: mẫu xe đang thử
-- 3.11 (#113): lái thử 60 giây ở cửa hàng xe
-- 4.9 (#136): thi thực hành bằng A1 dùng chung cơ chế này (loai = "SatHach", biển "SÁT HẠCH", thời gian riêng)
type LaiThu = { mau: string, phien: number, xangCu: any, bien: string?, loai: string? }
export type TuyChonLaiThu = { giay: number?, bien: string?, lyDoHet: string?, loai: string? }
local laiThu: { [Player]: LaiThu } = {}
local phienLaiThu = 0
local TG_LAI_THU = 60 -- giây
-- 3.11 (#113): sạc chậm ở gara — đầy pin trong 3 phút chơi, giá bằng nửa trạm sạc
local SAC_GARA = TramXang.SAC_GARA -- { giay = 180, heSoGia = 0.5 }, dùng chung với client
local dangSac: { [Player]: number } = {} -- phiên sạc đang chờ (mã phiên)
-- #115: thông tin phiên sạc đang chạy (ô sạc nhà trọ rút sớm thì tính tiền theo phần đã sạc)
type PhienSac = { bd: number, tg: number, thieu: number, gara: boolean }
local thongTinSac: { [Player]: PhienSac } = {}
local napMotPhan: (Player, PhienSac) -> boolean -- gán ở phần sạc bên dưới
-- #130: sạc xong KHÔNG tự rút — xe vẫn cắm tới khi chủ xe rút (bấm Rút sạc / lên xe / dắt xe đi).
-- Đầy mà để quá 3 phút chưa rút thì tự rút để nhường làn sạc cho người khác (15–20 người / phòng).
local CHO_RUT = 180 -- giây
local camXong: { [Player]: number } = {} -- os.clock() lúc sạc xong (xe vẫn cắm sạc)
local daySac: { [Player]: { Instance } } = {} -- dây sạc đang nối từ trụ sạc vào xe (Beam + 2 Attachment)
local rutSauSac: (Player, string?, boolean?) -> boolean -- gán ở phần sạc bên dưới
local goDaySac: (Player) -> () -- gán ở phần sạc bên dưới
local noiDaySac: (Player, any) -> () -- gán ở phần sạc bên dưới
local xongSac: (Player, number, any, boolean) -> () -- gán ở phần sạc bên dưới
type XeDo = { mo: Model, cf: CFrame, maXe: string, mau: string, tgDo: number }
local lanThung: { [Player]: number } = {} -- 4.7 (#132): os.clock() lần thủng xăm gần nhất
local lanDam: { [Player]: number } = {} -- 4.7: lần đâm mạnh gần nhất (mất 1% độ bền, tối đa 1 lần / 3 giây)
XeService.KhiThungXam = nil :: ((Player) -> ())? -- SuaXeService gắn: cộng bù thời gian cho đơn đang chạy
XeService.KhiDungXe = nil :: ((Player, Model) -> ())? -- 4.8 (#134) DoShipperService gắn: dây chằng, túi giữ nhiệt, mũ treo tay lái
local xeDo: { [Player]: XeDo } = {} -- xe đang đỗ ngoài đường (mỗi người tối đa 1 xe ngoài đường: hoặc đang lái, hoặc đang đỗ)
local lanDat: { [Player]: number } = {}
local lanTim: { [Player]: number } = {}
local thuMucXeDo = Instance.new("Folder")
thuMucXeDo.Name = "XeDo"
thuMucXeDo.Parent = workspace
local cuuHo: { [Player]: boolean } = {} -- đang chờ xăng cứu hộ
-- Sửa 11/12 (soát lại): hạn cứu hộ miễn phí và trần thưởng đẩy giúp lưu theo UserId, KHÔNG xoá khi rời game
-- (trước đây xoá khi rời → thoát vào lại là reset, 2 tài khoản đẩy nhau in tiền). Mốc cũ được dọn khi có người rời.
local lanCuuMienPhi: { [number]: number } = {} -- UserId → os.clock() lần cứu hộ miễn phí gần nhất
type PhienDay = { nguoi: Player, quang: number, tgXa: number }
local duocDay: { [Player]: PhienDay } = {} -- người hết xăng → phiên đẩy
local dangDay: { [Player]: Player } = {} -- người đẩy → người được đẩy
local lanThuongDay: { [number]: { number } } = {} -- UserId → các mốc os.clock() được thưởng đẩy trong 60 phút

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local thongBao = Remotes:FindFirstChild("XeThongBao") :: RemoteEvent?
if not thongBao then
	local moi = Instance.new("RemoteEvent")
	moi.Name = "XeThongBao" -- server → client: kết quả đổ xăng, sạc, cứu hộ, đẩy giúp (client chỉ hiển thị)
	moi.Parent = Remotes
	thongBao = moi
end
local function bao(player: Player, loai: string, duLieu: { [string]: any }?)
	if player.Parent == Players then
		(thongBao :: RemoteEvent):FireClient(player, loai, duLieu or {})
	end
end

local function lamTron100(x: number): number
	return math.ceil(x / 100 - 1e-6) * 100
end

-- Thông số mẫu xe người chơi đang chạy
local function thongSo(player: Player): ThongSoXe.MauXe?
	local d = dangLai[player]
	return if d then ThongSoXe.Lay(d.mau) else nil
end
XeService.ThongSo = thongSo

local function catXe(player: Player)
	local d = dangLai[player]
	if not d then
		return
	end
	dangLai[player] = nil
	if d.mo then
		d.mo:Destroy()
	end
	if player.Parent == Players then
		player:SetAttribute("DangLaiXe", false)
		player:SetAttribute("HetXang", false)
	end
	XeService._ketThucDayCua(player, "Xuống xe")
end

local function huySac(player: Player, lyDo: string?)
	if rutSauSac(player, lyDo) then
		return -- xe đã sạc xong, đang còn cắm → rút dây
	end
	if dangSac[player] then
		dangSac[player] = nil
		local tt = thongTinSac[player]
		thongTinSac[player] = nil
		goDaySac(player)
		if player.Parent == Players then
			player:SetAttribute("XeSacDen", nil)
			player:SetAttribute("XeSacBD", nil)
			player:SetAttribute("XeSacPin", nil)
		end
		-- ô sạc nhà trọ: rút sớm thì vẫn được phần pin đã sạc, trả tiền đúng phần đó
		if tt and tt.gara and player.Parent == Players and napMotPhan(player, tt) then
			return
		end
		bao(player, "HuySac", { lyDo = lyDo })
	end
end

-- xe đang đỗ biến khỏi đường, coi như đã về gara (Gara thật làm ở bước 3.11)
local function veGara(player: Player, lyDo: string?)
	local x = xeDo[player]
	if not x then
		return
	end
	xeDo[player] = nil
	huySac(player, "Xe về gara")
	x.mo:Destroy()
	if player.Parent == Players then
		player:SetAttribute("XeDoCF", nil)
		if lyDo then
			bao(player, "VeGara", { lyDo = lyDo })
		end
	end
end
XeService.VeGara = veGara

-- đặt mô hình xe đỗ: cf = gốc xe trên mặt đất (không nghiêng); xe nghiêng nhẹ trên chân chống
local function datMoHinhDo(mo: Model, cf: CFrame)
	mo:PivotTo(cf * CFrame.Angles(0, 0, math.rad(XE_DO.nghieng)))
end

-- xuống xe: xe đứng lại trên chân chống ngay chỗ đang đứng (#86)
-- goiY: chỗ đỗ do máy người lái gửi (đúng chỗ xe trên màn hình người lái); chỉ dùng nếu gần vị trí server thấy
local function dungChanChong(player: Player, goiY: any?)
	local d = dangLai[player]
	if not d then
		return
	end
	if d.laiThu then
		XeService.KetThucLaiThu(player, "Đã xuống xe") -- xe lái thử không đỗ lại ngoài đường
		return
	end
	dangLai[player] = nil
	XeService._ketThucDayCua(player, "Xuống xe")
	local mo = d.mo
	-- gốc xe hiện tại (đang hàn dưới người lái): bỏ phần nghiêng, chỉ giữ hướng ngang
	local goc = mo:GetPivot()
	if typeof(goiY) == "CFrame" and (goiY.Position - goc.Position).Magnitude < 12 then
		goc = goiY
	end
	local nhin = Vector3.new(goc.LookVector.X, 0, goc.LookVector.Z)
	nhin = if nhin.Magnitude > 0.01 then nhin.Unit else Vector3.new(0, 0, -1)
	local cf = CFrame.lookAt(goc.Position, goc.Position + nhin)
	for _, p in mo:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
		elseif p:IsA("Weld") or p:IsA("WeldConstraint") then
			p:Destroy()
		end
	end
	-- chân chống: mô hình đẹp (5.4) có sẵn khối "ChanChong" đang ẩn lúc chạy; xe khối thô thì dựng khối mảnh bên trái, chạm đất
	local chanSan = mo:FindFirstChild("ChanChong")
	if chanSan and chanSan:IsA("BasePart") then
		chanSan.Transparency = 0
	else
		local chan = Instance.new("Part")
		chan.Name = "ChanChong"
		chan.Size = Vector3.new(0.18, 1.4, 0.18)
		chan.Color = Color3.fromRGB(60, 60, 64)
		chan.Material = Enum.Material.Metal
		chan.Anchored = true
		chan.CanCollide, chan.CanQuery, chan.CanTouch = false, false, false
		chan.CastShadow = false
		chan.CFrame = CFrame.new(-0.45, 0.6, 0.6) * CFrame.Angles(0, 0, math.rad(-25))
		chan.CFrame = mo:GetPivot() * chan.CFrame
		chan.Parent = mo
	end
	mo.Name = "Xe_" .. player.UserId
	mo:SetAttribute("ChuXe", player.UserId)
	mo.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer -- chủ xe ở xa vẫn thấy xe (để "Tìm xe")
	datMoHinhDo(mo, cf)
	mo.Parent = thuMucXeDo
	pcall(function()
		mo:AddPersistentPlayer(player)
	end)
	xeDo[player] = { mo = mo, cf = cf, maXe = d.maXe, mau = d.mau, tgDo = os.clock() }
	-- ghi lại vị trí 1 lần nữa sau khi xe đã thôi thuộc quyền máy người lái, để máy nào cũng thấy xe và chân chống
	-- đúng chỗ (lệch 0,002 studs để chắc chắn có thay đổi được gửi đi; mắt thường không thấy)
	task.delay(0.4, function()
		local x = xeDo[player]
		if x and x.mo == mo and mo.Parent then
			datMoHinhDo(mo, cf * CFrame.new(0, 0.002, 0))
		end
	end)
	if player.Parent == Players then
		player:SetAttribute("DangLaiXe", false)
		player:SetAttribute("HetXang", false)
		player:SetAttribute("XeDoCF", cf)
	end
end
XeService.DungChanChong = dungChanChong

local function lenXe(player: Player)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local nv = player.Character
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	if not (du and nv and hrp and hrp:IsA("BasePart") and hum) or hum.Health <= 0 then
		return
	end
	local lt = laiThu[player]
	local banGhi = du.Xe[du.XeDangDung]
	if not banGhi and not lt then
		return
	end
	if banGhi and not lt then
		XeService.ChotSacGara(player, du.XeDangDung) -- lấy xe ra: xe đang sạc ở gara thì rút sạc (#113)
	end
	local maMau = if lt then lt.mau else (mauThu[player] or banGhi.Mau)
	local ts = ThongSoXe.Lay(maMau) or ThongSoXe.Lay(ThongSoXe.XE_KHOI_DAU)
	if not ts then
		return
	end
	-- xe đang đỗ ngoài đường: phải đứng cạnh đúng xe của mình mới lên được (#86). Lái thử thì xe mình cứ đỗ nguyên.
	local x = if lt then nil else xeDo[player]
	if x then
		if (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(x.cf.X, 0, x.cf.Z)).Magnitude > XE_DO.ganLen then
			bao(player, "XaXe")
			return
		end
		huySac(player, "Rút sạc để đi")
		xeDo[player] = nil
		x.mo:Destroy()
		player:SetAttribute("XeDoCF", nil)
	end
	catXe(player) -- đang có xe cũ thì cất trước

	-- Gốc xe: mặt đất ngay dưới nhân vật, cùng hướng nhân vật (chỉ lấy góc quay ngang)
	local caoHRP = hum.HipHeight + hrp.Size.Y / 2
	local _, yaw, _ = hrp.CFrame:ToOrientation()
	local goc = CFrame.new(hrp.Position - Vector3.new(0, caoHRP, 0)) * CFrame.Angles(0, yaw, 0)
	local mo = KhungXe.Dung(ts.ma, ts.khung, ThongSoXe.MauSon(ts), if lt then (lt.bien or "LÁI THỬ") else banGhi.BienSo)
	-- 4.8 (#134): trang trí theo đồ shipper (thêm khối vào mô hình TRƯỚC khi hàn để khối mới cũng được hàn theo xe)
	local khiDung = XeService.KhiDungXe
	if khiDung and not lt then
		local ok, loi = pcall(khiDung, player, mo)
		if not ok then
			warn("[XeService] KhiDungXe lỗi: " .. tostring(loi))
		end
	end
	-- Hàn bằng Weld với độ lệch tính theo HumanoidRootPart (không theo vị trí hiện tại trên server):
	-- vị trí nhân vật trên server trễ hơn máy người lái một chút, dùng độ lệch cố định thì xe luôn nằm đúng dưới người.
	local duoiNguoi = CFrame.new(0, -caoHRP, 0)
	for _, p in mo:GetDescendants() do
		if p:IsA("BasePart") then
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = hrp, p
			w.C0 = duoiNguoi * p.CFrame -- mô hình đang đặt ở gốc toạ độ nên p.CFrame = vị trí so với Goc
			w.C1 = CFrame.identity
			w.Parent = p
		end
	end
	mo:PivotTo(goc)
	-- còi theo khung xe (#84); mỗi lần bấm kêu 1 tiếng, bấm 2 lần liền là "bíp bíp" như ngoài đời
	local den = mo:FindFirstChild("DenPha") or mo.PrimaryPart
	local am = AM_COI[ts.khung] or AM_COI.XeSo
	local coi = Instance.new("Sound")
	coi.Name = "Coi"
	coi.SoundId = "rbxassetid://" .. am.id
	coi.PlaybackSpeed = am.toc
	coi.Volume = am.to
	coi.RollOffMinDistance = 10
	coi.RollOffMaxDistance = 140 -- ≈ 40 m: người ở gần mới nghe
	coi:SetAttribute("DaiToiDa", am.dai or 0)
	coi.Parent = den
	mo.Parent = nv -- nằm trong nhân vật: máy người lái điều khiển, mọi người thấy
	local okDang, loiDang = pcall(DangNgoiXe.Gan, nv, mo) -- lỗi dáng ngồi thì vẫn lên xe bình thường
	if not okDang then
		warn("[XeService] DangNgoiXe lỗi: " .. tostring(loiDang))
	end

	dangLai[player] = { mo = mo, maXe = if lt then "" else du.XeDangDung, mau = ts.ma, viTriCu = hrp.Position, lanCoi = 0, tocDo = 0, laiThu = lt ~= nil }
	player:SetAttribute("XeMau", ts.ma)
	player:SetAttribute("DangLaiXe", true)
	if lt then
		player:SetAttribute("Xang", 100) -- xe lái thử luôn đầy bình
		player:SetAttribute("HetXang", false)
	else
		XeService._capNhatXang(player)
	end
end

local function boiCoi(player: Player)
	local d = dangLai[player]
	if not d or os.clock() - d.lanCoi < 0.25 then -- cho bấm "bíp bíp" liền tay, vẫn chặn bấm dồn
		return
	end
	d.lanCoi = os.clock()
	local coi = d.mo:FindFirstChild("Coi", true)
	if coi and coi:IsA("Sound") then
		coi.TimePosition = 0
		coi:Play()
		local dai = coi:GetAttribute("DaiToiDa")
		if typeof(dai) == "number" and dai > 0 then
			local lan = d.lanCoi
			task.delay(dai, function()
				if coi.Parent and d.lanCoi == lan then
					coi:Stop()
				end
			end)
		end
	end
end

-- ========== ĐO QUÃNG ĐƯỜNG THẬT (server) ==========
task.spawn(function()
	while true do
		task.wait(CHU_KY_DO)
		for player, d in dangLai do
			if d.laiThu then
				continue -- xe lái thử: không tính km, không trừ xăng
			end
			local nv = player.Character
			local hrp = nv and nv:FindFirstChild("HumanoidRootPart")
			local du = DuLieuNguoiChoi.LayHoSo(player)
			local ts = ThongSoXe.Lay(d.mau)
			if hrp and hrp:IsA("BasePart") and du and ts then
				local p = hrp.Position
				if d.viTriCu then
					local doi = p - d.viTriCu
					local quang = Vector3.new(doi.X, 0, doi.Z).Magnitude
					d.tocDo = quang / CHU_KY_DO
					local tocKmh = XeService._tocDoChoPhep(player, d, ts)
					local toiDa = tocKmh / 1.008 * DU_TOC_DO * CHU_KY_DO -- studs đi được tối đa trong 1 chu kỳ
					if quang > toiDa then
						if quang > toiDa * 3 and not RunService:IsStudio() then
							warn(string.format("[XeService] %s di chuyển bất thường: %.0f studs / %ds (tối đa %.0f)", player.Name, quang, CHU_KY_DO, toiDa))
						end
						quang = toiDa -- không cộng km "ảo" khi dịch chuyển / hack tốc độ
					end
					if quang > 0.5 then
						local km = quang / STUDS_MOI_KM
						local banGhi = du.Xe[d.maXe]
						if banGhi then
							banGhi.Km += km
							XeService._haoMon(player, du, banGhi, ts, km) -- 4.7 (#132): độ bền + thủng xăm
							-- trừ xăng / pin theo km thật (hết xăng đang dắt / được đẩy thì không trừ nữa)
							local nl = ThongSoXe.NhienLieu(ts)
							if nl.coTon and banGhi.Xang > 0 then
								banGhi.Xang = math.max(0, banGhi.Xang - km / nl.binhKm * 100)
							end
						end
						du.TongKm += km
						player:SetAttribute("TongKm", du.TongKm)
						if duocDay[player] then
							duocDay[player].quang += quang
						end
					end
					XeService._capNhatXang(player)
				end
				d.viTriCu = p
			end
		end
	end
end)

-- ========== XĂNG / PIN (#85) ==========
local function hoSoXe(player: Player): (any, any, ThongSoXe.MauXe?, ThongSoXe.NhienLieu?)
	local d: { maXe: string, mau: string }? = dangLai[player] or xeDo[player]
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if not (d and du) then
		return nil, nil, nil, nil
	end
	local ts = ThongSoXe.Lay(d.mau)
	return du, du.Xe[d.maXe], ts, if ts then ThongSoXe.NhienLieu(ts) else nil
end

local function laHetXang(ts: ThongSoXe.MauXe, nl: ThongSoXe.NhienLieu, banGhi: any): boolean
	-- xe đạp điện hết pin vẫn đạp được → không tính là "hết xăng phải dắt"
	return nl.coTon and banGhi.Xang <= 0 and not (nl.dien and ts.khung == "XeDap")
end

-- tốc độ tối đa server chấp nhận (km/h) — khớp với giới hạn bên client
function XeService._tocDoChoPhep(player: Player, d: DangLai, ts: ThongSoXe.MauXe): number
	local toc = ts.maxKmh
	local _, banGhi, _, nl = hoSoXe(player)
	if banGhi and nl and nl.coTon and banGhi.Xang <= 0 then
		toc = if nl.dien and ts.khung == "XeDap" then math.min(toc, TOC_DAP_HET_PIN)
			elseif duocDay[player] then TOC_DAY
			else TOC_DAT
	end
	if dangDay[player] then
		toc = math.min(toc, TOC_DAY)
	end
	if banGhi and banGhi.ThungXam then
		toc = math.min(toc, SX.TOC_THUNG) -- 4.7 (#132): thủng xăm chỉ lết được 10 km/h
	end
	return toc
end

-- ========== ĐỘ BỀN + THỦNG XĂM (4.7, #132) ==========
-- Gọi mỗi giây khi đang lái (đã có km thật do server đo). Lái thử không vào đây.
function XeService._haoMon(player: Player, du: any, banGhi: any, ts: any, km: number)
	if SX.CoHaoMon(ts.gia) then
		local truoc = banGhi.DoBen or 100
		banGhi.DoBen = math.max(SX.BEN_TOI_THIEU, truoc - km / SX.KM_MOI_PHAN * SX.HeSoHao(ts.ben))
		if truoc >= SX.BEN_THAP and banGhi.DoBen < SX.BEN_THAP then
			bao(player, "BenThap", { ben = math.floor(banGhi.DoBen) })
		end
	end
	if banGhi.ThungXam or (du.DongHo.TgChoi or 0) < SX.KHONG_THUNG_DAU then
		return
	end
	if os.clock() - (lanThung[player] or -1e9) < SX.CACH_THUNG then
		return
	end
	local p = km / SX.KM_MOI_LAN_THUNG * (if (banGhi.DoBen or 100) < SX.BEN_THAP then 2 else 1)
	if math.random() < p then
		XeService.LamThung(player, banGhi)
	end
end
function XeService.LamThung(player: Player, banGhi: any)
	banGhi.ThungXam = true
	lanThung[player] = os.clock()
	XeService._capNhatXang(player)
	bao(player, "ThungXam", {})
	local f = XeService.KhiThungXam
	if f then
		task.spawn(f, player)
	end
end
-- client báo đâm mạnh (đâm tường / ô tô khi > 25 km/h). Chỉ làm GIẢM độ bền của chính mình nên không cần tin tuyệt đối;
-- vẫn kiểm tra đang lái thật + tốc độ server đo + tối đa 1 lần / 3 giây
local function damManh(player: Player)
	local d = dangLai[player]
	if not d or d.laiThu or os.clock() - (lanDam[player] or -1e9) < SX.DAM_MANH_CACH then
		return
	end
	if (d.tocDo or 0) < SX.DAM_MANH_KMH / 3.6 / 0.28 * 0.5 then
		return -- server không thấy xe đang chạy nhanh (lệch 1 chu kỳ đo nên chỉ đòi một nửa)
	end
	local du, banGhi, ts = hoSoXe(player)
	if not (du and banGhi and ts) or not SX.CoHaoMon(ts.gia) then
		return
	end
	lanDam[player] = os.clock()
	banGhi.DoBen = math.max(SX.BEN_TOI_THIEU, (banGhi.DoBen or 100) - SX.DAM_MANH_MAT * SX.HeSoHao(ts.ben))
	XeService._capNhatXang(player)
end
-- xe đang ở ngoài (đang lái / đang đỗ): hồ sơ, bản ghi xe, thông số
function XeService.XeNgoaiDuong(player: Player): (any, any, any)
	local du, banGhi, ts = hoSoXe(player)
	return du, banGhi, ts
end
-- vị trí xe đang ở ngoài (đang lái: chỗ người; đang đỗ: chỗ xe)
function XeService.ViTriXe(player: Player): Vector3?
	if dangLai[player] then
		local nv = player.Character
		local h = nv and nv:FindFirstChild("HumanoidRootPart")
		return if h and h:IsA("BasePart") then h.Position else nil
	end
	local x = xeDo[player]
	return if x then x.cf.Position else nil
end
-- 4.8 (#134): mô hình xe đang ở ngoài (đang lái: hàn dưới người; đang đỗ: neo tại chỗ), nil nếu xe trong gara
function XeService.MoHinhXe(player: Player): Model?
	local d = dangLai[player]
	if d then
		return if d.laiThu then nil else d.mo
	end
	local x = xeDo[player]
	return if x then x.mo else nil
end
-- km/h server đo được lúc này (đang lái), 0 nếu không lái
function XeService.TocDo(player: Player): number
	local d = dangLai[player]
	return if d then (d.tocDo or 0) * 0.28 * 3.6 else 0
end

-- chép mức xăng ra Attribute cho client
function XeService._capNhatXang(player: Player)
	local _, banGhi, ts, nl = hoSoXe(player)
	if not (banGhi and ts and nl) or player.Parent ~= Players then
		return
	end
	player:SetAttribute("Xang", math.floor(banGhi.Xang * 10 + 0.5) / 10)
	player:SetAttribute("DoBen", math.floor((banGhi.DoBen or 100) * 10) / 10) -- 4.7 (#132)
	player:SetAttribute("ThungXam", banGhi.ThungXam == true)
	player:SetAttribute("GiaSuaXe", if SX.CoHaoMon(ts.gia) then SX.GiaSua(banGhi.GiaMua, banGhi.DoBen or 100) else 0)
	local het = dangLai[player] ~= nil and laHetXang(ts, nl, banGhi) -- chỉ "hết xăng" khi đang lái (để người khác đẩy giúp)
	if player:GetAttribute("HetXang") ~= het then
		player:SetAttribute("HetXang", het)
	end
	if not het and duocDay[player] then
		XeService._ketThucDay(player, "Đã có xăng")
	end
end

-- kết thúc phiên đẩy của người được đẩy `mucTieu`; đủ quãng thì thưởng người đẩy
function XeService._ketThucDay(mucTieu: Player, lyDo: string)
	local phien = duocDay[mucTieu]
	if not phien then
		return
	end
	duocDay[mucTieu] = nil
	local nguoi = phien.nguoi
	dangDay[nguoi] = nil
	if mucTieu.Parent == Players then
		mucTieu:SetAttribute("NguoiDay", nil)
		bao(mucTieu, "KetThucDay", { vaiTro = "DuocDay", lyDo = lyDo, ten = nguoi.DisplayName })
	end
	if nguoi.Parent ~= Players then
		return
	end
	nguoi:SetAttribute("DangDay", nil)
	local tien = 0
	if phien.quang >= DAY.quangThuong then
		local ds = lanThuongDay[nguoi.UserId] or {} -- Sửa 11/12 (soát lại): khoá theo UserId
		local bayGio = os.clock()
		for i = #ds, 1, -1 do
			if bayGio - ds[i] > 3600 then
				table.remove(ds, i)
			end
		end
		if #ds < DAY.soLanMoiGio and EconomyService.CongTien(nguoi, DAY.thuong, "DayGiup") then
			table.insert(ds, bayGio)
			tien = DAY.thuong
		end
		lanThuongDay[nguoi.UserId] = if #ds > 0 then ds else nil
	end
	bao(nguoi, "KetThucDay", { vaiTro = "NguoiDay", lyDo = lyDo, ten = mucTieu.DisplayName, tien = tien, quang = phien.quang })
end

-- người này rời xe / rời game: kết thúc mọi phiên đẩy có dính tới họ
function XeService._ketThucDayCua(player: Player, lyDo: string)
	if duocDay[player] then
		XeService._ketThucDay(player, lyDo)
	end
	local mucTieu = dangDay[player]
	if mucTieu then
		XeService._ketThucDay(mucTieu, lyDo)
	end
end

-- tính tiền đổ đầy (hoặc theo số tiền đang có) rồi trừ tiền + đổ xăng. Trả về (tiền, % đã thêm) hoặc nil
-- heSo: hệ số giá (sạc gara 0,5); toiDa: chỉ nạp tối đa bao nhiêu % (rút sạc sớm)
local function muaNhienLieu(player: Player, banGhi: any, nl: ThongSoXe.NhienLieu, lyDo: string, heSo: number?, toiDa: number?): (number?, number?)
	local thieu = math.min(100 - banGhi.Xang, toiDa or 100)
	if thieu < 0.5 then
		bao(player, "DayRoi")
		return nil, nil
	end
	local giaDay = nl.giaDay * (heSo or 1)
	local tienDay = lamTron100(giaDay * thieu / 100)
	local soDu = EconomyService.LaySoDu(player)
	local tien = math.min(tienDay, math.floor(soDu / 100) * 100)
	if tien < 100 then
		bao(player, "KhongDuTien", { can = tienDay })
		return nil, nil
	end
	if not EconomyService.TruTien(player, tien, lyDo) then
		return nil, nil
	end
	local them = if tien >= tienDay then thieu else tien / giaDay * 100
	banGhi.Xang = math.min(100, banGhi.Xang + them)
	XeService._capNhatXang(player)
	return tien, them
end

local function doXang(player: Player)
	local d = dangLai[player]
	local _, banGhi, _, nl = hoSoXe(player)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not (d and banGhi and nl and nl.coTon and not nl.dien and hrp and hrp:IsA("BasePart")) then
		return
	end
	if not TramXang.TrongLan(hrp.Position, "Xang") then
		bao(player, "SaiCho")
		return
	end
	if d.tocDo > 6 then
		bao(player, "DungLaiDa")
		return
	end
	local tien, them = muaNhienLieu(player, banGhi, nl, "DoXang")
	if tien and them then
		bao(player, "DoXang", { tien = tien, lit = them / 100 * nl.binhLit, xang = banGhi.Xang })
	end
end

-- Ô sạc nhà trọ rút sớm (#115): nạp phần đã sạc theo thời gian, tính nửa giá
napMotPhan = function(player: Player, tt: PhienSac): boolean
	local phan = math.clamp((os.clock() - tt.bd) / tt.tg, 0, 1) * tt.thieu
	local _, bg, _, nl = hoSoXe(player)
	if not (bg and nl and nl.dien) or phan < 1 then
		return false
	end
	local tien = muaNhienLieu(player, bg, nl, "SacGara", SAC_GARA.heSoGia, phan)
	if tien then
		bao(player, "XongSac", { tien = tien, xang = bg.Xang, motPhan = true, gara = true })
		return true
	end
	return false
end

-- ===== #130: DÂY SẠC từ trụ sạc vào xe (mọi người đều thấy xe đang cắm sạc) =====
local truSac: { BasePart } = {} -- trụ sạc trạm (TruSac) + trụ sạc nhà trọ (TruSacGara), tìm 1 lần rồi nhớ
local function timTruSac(p: Vector3): BasePart?
	local cu = #truSac == 0
	for _, t in truSac do
		if not t.Parent then
			cu = true -- trạm được dựng lại → tìm lại
			break
		end
	end
	if cu then
		table.clear(truSac)
		for _, d in workspace:GetDescendants() do
			if d:IsA("BasePart") and (d.Name == "TruSac" or d.Name == "TruSacGara") then
				table.insert(truSac, d)
			end
		end
	end
	local tot: BasePart?, kcTot = nil, 40 -- studs: trụ xa hơn 40 thì không nối dây
	for _, t in truSac do
		local kc = (Vector3.new(t.Position.X - p.X, 0, t.Position.Z - p.Z)).Magnitude
		if kc < kcTot then
			tot, kcTot = t, kc
		end
	end
	return tot
end

goDaySac = function(player: Player)
	local ds = daySac[player]
	daySac[player] = nil
	if ds then
		for _, i in ds do
			i:Destroy()
		end
	end
end

noiDaySac = function(player: Player, x: XeDo)
	goDaySac(player)
	local tru = timTruSac(x.cf.Position)
	local than = x.mo.PrimaryPart or x.mo:FindFirstChildWhichIsA("BasePart", true)
	if not (tru and than) then
		return
	end
	local xe = x.cf.Position
	local ngang = Vector3.new(xe.X - tru.Position.X, 0, xe.Z - tru.Position.Z)
	local huong = if ngang.Magnitude > 0.1 then ngang.Unit else Vector3.xAxis
	local diemTru = tru.Position + huong * 0.7 + Vector3.new(0, tru.Size.Y / 2 - 1, 0) -- ổ cắm trên thân trụ
	local diemXe = xe + Vector3.new(0, 2.3, 0) - x.cf.LookVector * 1.2 -- cổng sạc dưới yên xe
	-- trục X của Attachment chĩa xuống: Beam cong võng xuống giữa như dây thật
	local xuong = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, -1, 0), Vector3.new(1, 0, 0))
	local a0 = Instance.new("Attachment")
	a0.Name = "DaySac_" .. player.UserId
	a0.Parent = tru
	a0.WorldCFrame = CFrame.new(diemTru) * xuong
	local a1 = Instance.new("Attachment")
	a1.Name = "DaySac"
	a1.Parent = than
	a1.WorldCFrame = CFrame.new(diemXe) * xuong
	local b = Instance.new("Beam")
	b.Name = "DaySac"
	b.Attachment0, b.Attachment1 = a0, a1
	b.Width0, b.Width1 = 0.16, 0.16
	b.Color = ColorSequence.new(Color3.fromRGB(28, 30, 34))
	b.Transparency = NumberSequence.new(0)
	b.LightInfluence = 1
	b.FaceCamera = true
	b.Segments = 12
	local vong = math.clamp((diemXe - diemTru).Magnitude * 0.35, 1, 4)
	b.CurveSize0, b.CurveSize1 = vong, -vong
	b.Parent = a0
	daySac[player] = { b, a0, a1 }
end

-- Sạc ở trạm (#86): xe ĐỖ trong làn trạm sạc, chủ xe đứng cạnh bấm "Cắm sạc" → 15 giây sau đầy pin.
-- Trong lúc sạc chủ xe đi lại tự do; lên xe / dắt xe / xe về gara thì rút sạc, không mất tiền.
-- Ô sạc dưới mái che sân nhà trọ (#115): sạc chậm (đầy từ cạn trong 3 phút), nửa giá; rút sớm thì được phần đã sạc.
local function batDauSac(player: Player)
	local x = xeDo[player]
	local _, banGhi, _, nl = hoSoXe(player)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not (x and banGhi and nl and nl.dien and hrp and hrp:IsA("BasePart")) or dangSac[player] then
		return
	end
	local tram = TramXang.TrongLan(x.cf.Position, "Sac")
	if not tram then
		bao(player, "SaiCho")
		return
	end
	local gara = tram.gara == true
	if (hrp.Position - x.cf.Position).Magnitude > XE_DO.ganLen then
		bao(player, "XaXe")
		return
	end
	if banGhi.Xang >= 99.5 then
		bao(player, "DayRoi")
		return
	end
	local thieu = 100 - banGhi.Xang
	-- Sửa 13/12 (🟡): ví dưới 100đ thì báo ngay lúc cắm (trước đây chờ 15–180 giây, pin trên màn hình vẫn tăng,
	-- tới cuối mới báo không đủ tiền). Cùng ngưỡng 100đ với muaNhienLieu.
	if EconomyService.LaySoDu(player) < 100 then
		bao(player, "KhongDuTien", { can = lamTron100(nl.giaDay * (if gara then SAC_GARA.heSoGia else 1) * thieu / 100) })
		return
	end
	local tg = if gara then TramXang.TgSacGara(thieu) else TG_SAC
	local phien = os.clock()
	dangSac[player] = phien
	thongTinSac[player] = { bd = phien, tg = tg, thieu = thieu, gara = gara }
	local bayGio = workspace:GetServerTimeNow()
	player:SetAttribute("XeSacBD", bayGio) -- #130: client tự tính % pin đang sạc để hiện nhãn trên xe
	player:SetAttribute("XeSacPin", math.floor(banGhi.Xang + 0.5))
	player:SetAttribute("XeSacDen", bayGio + tg)
	noiDaySac(player, x)
	bao(player, "BatDauSac", { giay = tg, gara = gara })
	task.delay(tg, function()
		xongSac(player, phien, x, gara)
	end)
end

-- Sạc xong (hết giờ, hoặc ngủ ở phòng trọ khi xe đang cắm ô sạc nhà trọ — #131 "sạc qua đêm")
xongSac = function(player: Player, phien: number, x: any, gara: boolean)
	if dangSac[player] ~= phien then
		return -- đã rút sạc
	end
	dangSac[player] = nil
	thongTinSac[player] = nil
	if player.Parent ~= Players then
		goDaySac(player)
		return
	end
	player:SetAttribute("XeSacDen", nil)
	player:SetAttribute("XeSacBD", nil)
	player:SetAttribute("XeSacPin", nil)
	local _, bg2, _, nl2 = hoSoXe(player)
	if xeDo[player] ~= x or not (bg2 and nl2) then
		goDaySac(player)
		bao(player, "HuySac")
		return
	end
	local tien = if gara
		then muaNhienLieu(player, bg2, nl2, "SacGara", SAC_GARA.heSoGia)
		else muaNhienLieu(player, bg2, nl2, "SacPin")
	if tien then
		-- #130: sạc xong vẫn để cắm, chờ chủ xe quay lại rút (tối đa 3 phút)
		camXong[player] = os.clock()
		player:SetAttribute("XeSacDay", math.floor(bg2.Xang + 0.5))
		bao(player, "XongSac", { tien = tien, xang = bg2.Xang, gara = gara, conCam = true })
	else
		goDaySac(player)
	end
end

-- #131: ngủ ở phòng trọ → xe điện đang cắm ở ô sạc nhà trọ (hoặc đang sạc trong gara) sạc đầy luôn; vẫn trả tiền sạc như thường
function XeService.SacQuaDem(player: Player): boolean
	local co = false
	local tt = thongTinSac[player]
	if dangSac[player] and tt and tt.gara then
		xongSac(player, dangSac[player], xeDo[player], true)
		co = true
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	if du then
		for _, xe in du.Xe do
			if xe.SacGara then
				xe.SacGara.bd = du.DongHo.TgChoi - SAC_GARA.giay - 1 -- tiến độ = 100%
				co = true
			end
		end
	end
	return co
end

-- #130: rút dây khi xe đã sạc xong (chủ xe bấm Rút sạc / lên xe / dắt xe đi / để quá 3 phút / xe về gara)
rutSauSac = function(player: Player, lyDo: string?, tuRut: boolean?): boolean
	if not camXong[player] then
		return false
	end
	camXong[player] = nil
	goDaySac(player)
	if player.Parent == Players then
		local pin = player:GetAttribute("XeSacDay")
		player:SetAttribute("XeSacDay", nil)
		bao(player, "RutSac", { lyDo = lyDo or "Đã rút sạc", pin = pin, tu = tuRut == true })
	end
	return true
end

-- ========== XE ĐỖ: TÌM XE, DẮT XE LẠI GẦN, TỰ VỀ GARA (#86) ==========
local function timXe(player: Player)
	local x = xeDo[player]
	if not x or os.clock() - (lanTim[player] or 0) < 3 then
		return
	end
	lanTim[player] = os.clock()
	local coi = x.mo:FindFirstChild("Coi", true)
	local den: { BasePart } = {}
	for _, ten in { "DenPha", "DenHau" } do
		local p = x.mo:FindFirstChild(ten)
		if p and p:IsA("BasePart") then
			table.insert(den, p)
		end
	end
	task.spawn(function()
		for i = 1, 6 do -- nháy đèn 3 lần, bíp 2 tiếng
			for _, p in den do
				p.Transparency = if i % 2 == 1 then 0.85 else 0
			end
			if coi and coi:IsA("Sound") and (i == 1 or i == 3) then
				coi.TimePosition = 0
				coi:Play()
			end
			task.wait(0.25)
		end
		for _, p in den do
			p.Transparency = 0
		end
	end)
end

-- Mạng lưới đường để tìm điểm trên đường gần người chơi nhất (dắt xe lại gần)
local BanDo = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BanDoKhu1")) :: any
local function diemDuongGanNhat(p: Vector3): (Vector2, Vector2)
	local q0 = Vector2.new(p.X, p.Z)
	local tot, huong, kcTot = q0, Vector2.new(0, -1), math.huge
	for _, d in BanDo.doan do
		local diem = { BanDo.nut[d[1]][1], BanDo.nut[d[1]][2] }
		for _, v in d[9] or {} do
			table.insert(diem, v)
		end
		table.insert(diem, BanDo.nut[d[2]][1])
		table.insert(diem, BanDo.nut[d[2]][2])
		for i = 1, #diem - 3, 2 do
			local a, b = Vector2.new(diem[i], diem[i + 1]), Vector2.new(diem[i + 2], diem[i + 3])
			local ab = b - a
			local L2 = ab:Dot(ab)
			local t = if L2 > 0 then math.clamp((q0 - a):Dot(ab) / L2, 0, 1) else 0
			local q = a + ab * t
			local kc = (q0 - q).Magnitude
			if kc < kcTot and L2 > 0 then
				tot, huong, kcTot = q, ab.Unit, kc
			end
		end
	end
	-- lệch từ tim đường về phía người chơi một chút (sát lề), tối đa 6 studs
	local veNguoi = q0 - tot
	if veNguoi.Magnitude > 0.1 then
		tot += veNguoi.Unit * math.min(6, veNguoi.Magnitude)
	end
	return tot, huong
end

local function datXeLaiGan(player: Player)
	local x = xeDo[player]
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not (x and hrp and hrp:IsA("BasePart")) then
		return
	end
	if (hrp.Position - x.cf.Position).Magnitude <= XE_DO.datLaiGan then
		bao(player, "XeDaGan")
		return
	end
	local con = XE_DO.choDat - (os.clock() - (lanDat[player] or -1e9))
	if con > 0 then
		bao(player, "ChoDatXe", { giay = math.ceil(con) })
		return
	end
	lanDat[player] = os.clock()
	local q, h = diemDuongGanNhat(hrp.Position)
	local thamSo = RaycastParams.new()
	thamSo.FilterType = Enum.RaycastFilterType.Exclude
	thamSo.FilterDescendantsInstances = { thuMucXeDo, player.Character :: Model }
	thamSo.RespectCanCollide = true
	local kq = workspace:Raycast(Vector3.new(q.X, hrp.Position.Y + 20, q.Y), Vector3.new(0, -60, 0), thamSo)
	local y = if kq then kq.Position.Y else hrp.Position.Y - 3
	local viTri = Vector3.new(q.X, y, q.Y)
	local cf = CFrame.lookAt(viTri, viTri + Vector3.new(h.X, 0, h.Y))
	huySac(player, "Dắt xe đi")
	x.cf, x.tgDo = cf, os.clock()
	datMoHinhDo(x.mo, cf)
	player:SetAttribute("XeDoCF", cf)
	bao(player, "DaDatXe")
end

-- rời xe quá 10 phút (trừ lúc đang sạc) → xe về gara
task.spawn(function()
	while true do
		task.wait(5)
		for player, tg in camXong do
			if os.clock() - tg > CHO_RUT then
				rutSauSac(player, "Xe đầy pin để quá 3 phút · đã tự rút sạc nhường chỗ", true)
			end
		end
		for player, x in xeDo do
			if not dangSac[player] and not camXong[player] and os.clock() - x.tgDo > XE_DO.veGara then
				veGara(player, "Rời xe lâu")
			end
		end
	end
end)

local function goiCuuHo(player: Player)
	local d = dangLai[player]
	local du, banGhi, ts, nl = hoSoXe(player)
	if not (d and du and banGhi and ts and nl) or cuuHo[player] or not laHetXang(ts, nl, banGhi) then
		return
	end
	local km = math.min(CUU_HO.km, nl.binhKm)
	local them = km / nl.binhKm * 100
	local tien = lamTron100(CUU_HO.heSoGia * nl.giaDay * them / 100)
	local mienPhi = EconomyService.LaySoDu(player) < tien
	if mienPhi then
		local con = CUU_HO.choMienPhi - (os.clock() - (lanCuuMienPhi[player.UserId] or -1e9)) -- Sửa 11/12 (soát lại): theo UserId
		if con > 0 then
			bao(player, "CuuHoCho", { giay = math.ceil(con) })
			return
		end
	end
	cuuHo[player] = true
	local maXe = d.maXe
	player:SetAttribute("CuuHoDen", workspace:GetServerTimeNow() + CUU_HO.giay)
	bao(player, "CuuHoToi", { giay = CUU_HO.giay, tien = if mienPhi then 0 else tien, dien = nl.dien })
	task.delay(CUU_HO.giay, function()
		cuuHo[player] = nil
		if player.Parent ~= Players then
			return
		end
		player:SetAttribute("CuuHoDen", nil)
		local du2 = DuLieuNguoiChoi.LayHoSo(player)
		local bg = du2 and du2.Xe[maXe]
		if not bg or bg.Xang > 0 then
			bao(player, "CuuHoHuy")
			return -- đã tự đổ xăng / đổi xe trong lúc chờ: không thu tiền
		end
		local mien = mienPhi
		if not mien and not EconomyService.TruTien(player, tien, "CuuHoXang") then
			mien = true -- vừa tiêu hết tiền trong lúc chờ: vẫn cứu, tính là lần miễn phí
		end
		if mien then
			lanCuuMienPhi[player.UserId] = os.clock() -- Sửa 11/12 (soát lại): theo UserId
		end
		bg.Xang = math.max(bg.Xang, them)
		XeService._capNhatXang(player)
		bao(player, "CuuHoXong", { tien = if mien then 0 else tien, km = km })
	end)
end

local function batDauDay(nguoi: Player, maNguoi: any)
	if typeof(maNguoi) ~= "number" or dangDay[nguoi] or duocDay[nguoi] then
		return
	end
	local mucTieu = Players:GetPlayerByUserId(maNguoi)
	local dN, dM = dangLai[nguoi], mucTieu and dangLai[mucTieu]
	if not (mucTieu and mucTieu ~= nguoi and dN and dM) or duocDay[mucTieu] or dangDay[mucTieu] then
		return
	end
	local _, bgN, tsN, nlN = hoSoXe(nguoi)
	local _, bgM, tsM, nlM = hoSoXe(mucTieu)
	if not (bgN and tsN and nlN and bgM and tsM and nlM) or laHetXang(tsN, nlN, bgN) or not laHetXang(tsM, nlM, bgM) then
		return
	end
	local hN = nguoi.Character and nguoi.Character:FindFirstChild("HumanoidRootPart")
	local hM = mucTieu.Character and mucTieu.Character:FindFirstChild("HumanoidRootPart")
	if not (hN and hM and hN:IsA("BasePart") and hM:IsA("BasePart")) or (hN.Position - hM.Position).Magnitude > DAY.banKinh then
		return
	end
	duocDay[mucTieu] = { nguoi = nguoi, quang = 0, tgXa = 0 }
	dangDay[nguoi] = mucTieu
	mucTieu:SetAttribute("NguoiDay", nguoi.DisplayName)
	nguoi:SetAttribute("DangDay", mucTieu.DisplayName)
	bao(mucTieu, "BatDauDay", { vaiTro = "DuocDay", ten = nguoi.DisplayName })
	bao(nguoi, "BatDauDay", { vaiTro = "NguoiDay", ten = mucTieu.DisplayName })
end

-- mỗi giây: phiên đẩy nào 2 người rời xa nhau quá lâu thì thôi
task.spawn(function()
	while true do
		task.wait(1)
		for mucTieu, phien in duocDay do
			local hN = phien.nguoi.Character and phien.nguoi.Character:FindFirstChild("HumanoidRootPart")
			local hM = mucTieu.Character and mucTieu.Character:FindFirstChild("HumanoidRootPart")
			if not (hN and hM and hN:IsA("BasePart") and hM:IsA("BasePart")) then
				XeService._ketThucDay(mucTieu, "Rời xe")
			elseif (hN.Position - hM.Position).Magnitude > DAY.xaToiDa then
				phien.tgXa += 1
				if phien.tgXa >= DAY.giayXa then
					XeService._ketThucDay(mucTieu, "Đi xa nhau quá")
				end
			else
				phien.tgXa = 0
			end
		end
	end
end)

-- ========== VẠCH LÀN ĐỔ XĂNG / TRẠM SẠC (khối thô, chỉ để nhìn) ==========
-- Cây xăng đã có sẵn sân, đảo bơm, mái che (dựng ở bước 1.6, Khu1/DiemChucNang): chỉ kẻ thêm vạch làn + chữ "ĐỔ XĂNG".
-- Trạm sạc: kẻ vạch làn ở mép đường + 1 trụ sạc trên vỉa hè. Không va chạm (xe đi xuyên được).
-- Dựng lúc server chạy từ Shared/TramXang: sửa vị trí chỉ cần sửa dữ liệu, không chỉnh tay trong Studio.
local function dungTram()
	local cha = workspace:FindFirstChild("Khu1") or workspace
	local cu = cha:FindFirstChild("TramXang")
	if cu then
		cu:Destroy()
	end
	local thuMuc = Instance.new("Folder")
	thuMuc.Name = "TramXang"
	local function khoi(m: Model, ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Name = ten
		p.Size = kt
		p.CFrame = cf
		p.Color = mau
		p.Material = vl or Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = m
		return p
	end
	local function chu(p: BasePart, mat: Enum.NormalId, noiDung: string, mauChu: Color3)
		local g = Instance.new("SurfaceGui")
		g.Face = mat
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 40
		g.LightInfluence = 0
		g.MaxDistance = 120
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.GothamBlack
		t.TextScaled = true
		t.TextColor3 = mauChu
		t.Text = noiDung
		t.Parent = g
		g.Parent = p
	end
	local thamSo = RaycastParams.new()
	thamSo.FilterType = Enum.RaycastFilterType.Exclude
	thamSo.RespectCanCollide = true -- bỏ qua biển, đồ trang trí không va chạm: chỉ lấy mặt đường / vỉa hè / sân
	local function matDat(x: number, z: number): number
		-- dò từ độ cao 18 (dưới mái che cây xăng ở ≈ 20,6) xuống
		local kq = workspace:Raycast(Vector3.new(x, 18, z), Vector3.new(0, -40, 0), thamSo)
		return if kq then kq.Position.Y else 4
	end
	for _, t in TramXang.DS do
		if t.gara then
			continue -- #115: ô sạc nhà trọ đã có trụ sạc + vạch ô đỗ (DungNhaTro), không kẻ thêm làn / trụ (trước bị dựng lên nóc mái che)
		end
		local m = Instance.new("Model")
		m.Name = t.ten
		local laXang = t.loai == "Xang"
		local y = matDat(t.tam.X, t.tam.Y)
		local ra = Vector3.new(t.phap.X, 0, t.phap.Y) -- hướng ra đường
		local doc = Vector2.new(-t.phap.Y, t.phap.X) -- dọc theo phố
		local function cf(vt: Vector2, cao: number): CFrame
			local p = Vector3.new(vt.X, cao, vt.Y)
			return CFrame.lookAt(p, p + ra)
		end
		-- vạch làn: 2 vạch dọc phố + chữ trên mặt đường
		local mauVach = if laXang then Color3.fromRGB(245, 200, 40) else Color3.fromRGB(60, 200, 120)
		local tamVe = t.tam
		if not laXang then
			-- 11/12 (anh báo "ổ sạc bị lỗi"): tâm làn cũ nằm sát bó vỉa nên ô đỗ + chữ đè nửa lên vỉa hè.
			-- Dò từ trụ sạc ra đường tới chỗ mặt đất hạ xuống (mép bó vỉa), vẽ ô đỗ nằm hẳn trên lòng đường.
			-- Chỉ dời phần vẽ: vùng sạc (TramXang.BAN_KINH 16 quanh t.tam) vẫn phủ trọn ô đỗ mới.
			local goc = t.tam - t.phap * 5 + Vector2.new(-t.phap.Y, t.phap.X) * 7
			local yHe = matDat(goc.X, goc.Y)
			local bo = 5
			for d = 0, 14, 0.25 do
				local q = goc + t.phap * d
				if matDat(q.X, q.Y) < yHe - 0.3 then
					bo = d
					break
				end
			end
			tamVe = t.tam + t.phap * (bo + 6.6 - 5) -- vạch gần cách mép bó vỉa ~1 stud
			y = matDat(tamVe.X, tamVe.Y)
		end
		for _, lech in { -5.5, 5.5 } do
			khoi(m, "VachLan", Vector3.new(22, 0.06, 0.4), cf(tamVe + t.phap * lech, y + 0.04), mauVach)
		end
		-- chữ quay đầu về phía vỉa hè để người đi dưới lòng đường đọc xuôi (trước bị ngược)
		local nen = khoi(m, "ChuLan", Vector3.new(12, 0.05, 4), cf(tamVe, y + 0.03) * CFrame.Angles(0, math.pi, 0), Color3.new(0, 0, 0))
		nen.Transparency = 1
		chu(nen, Enum.NormalId.Top, if laXang then "⛽ ĐỔ XĂNG" else "🔌 SẠC XE ĐIỆN", mauVach)
		if not laXang then
			-- trụ sạc trên vỉa hè sát mép đường, lệch sang 1 bên cho khỏi vướng bàn ghế quán trà đá
			local goc = t.tam - t.phap * 5 + doc * 7
			local yHe = matDat(goc.X, goc.Y)
			local than = khoi(m, "TruSac", Vector3.new(1.8, 4.4, 1.2), cf(goc, yHe + 2.2), Color3.fromRGB(40, 170, 110))
			khoi(m, "Nap", Vector3.new(2, 0.4, 1.4), cf(goc, yHe + 4.6), Color3.fromRGB(245, 245, 245))
			local manHinh = khoi(m, "ManHinh", Vector3.new(1.2, 0.8, 0.1), cf(goc + t.phap * 0.65, yHe + 3.4), Color3.fromRGB(120, 255, 160), Enum.Material.Neon)
			manHinh.Transparency = 0.1
			chu(than, Enum.NormalId.Front, "SẠC", Color3.new(1, 1, 1))
		end
		m.Parent = thuMuc
	end
	thuMuc.Parent = cha
end
task.defer(dungTram)

-- Công cụ thử: chỉ trong Studio (#82)
-- Sửa 11/12 (soát lại): công cụ thử chỉ bật trong Studio, bỏ nhánh chủ game ngoài server live
local function laCongCuThu(_player: Player): boolean
	return RunService:IsStudio()
end

-- ========== REMOTE ==========
local remote = Remotes:FindFirstChild("XeYeuCau") :: RemoteEvent?
if not remote then
	local moi = Instance.new("RemoteEvent")
	moi.Name = "XeYeuCau"
	moi.Parent = Remotes
	remote = moi
end

RemoteGuard.KetNoi(remote :: RemoteEvent, { ten = "XeYeuCau", soLan = 12, trongGiay = 4 }, function(player: Player, lenh: any, thamSo: any)
	if lenh == "DoXang" then
		RemoteGuard.ChayCoKhoa(player, "Xang", function()
			doXang(player)
		end)
	elseif lenh == "Sac" then
		RemoteGuard.ChayCoKhoa(player, "Xang", function()
			batDauSac(player)
		end)
	elseif lenh == "HuySac" then
		huySac(player, "Đã rút sạc")
	elseif lenh == "TimXe" then
		timXe(player)
	elseif lenh == "DatXeLaiGan" then
		RemoteGuard.ChayCoKhoa(player, "Xe", function()
			datXeLaiGan(player)
		end)
	elseif lenh == "CuuHo" then
		RemoteGuard.ChayCoKhoa(player, "Xang", function()
			goiCuuHo(player)
		end)
	elseif lenh == "DayGiup" then
		batDauDay(player, thamSo)
	elseif lenh == "ThoiDay" then
		XeService._ketThucDayCua(player, "Thôi đẩy")
	elseif lenh == "DamManh" then
		damManh(player) -- 4.7 (#132)
	elseif lenh == "ThuThungXam" and laCongCuThu(player) then
		local _, banGhi = hoSoXe(player)
		if banGhi then
			XeService.LamThung(player, banGhi)
		end
	elseif lenh == "DatBenThu" and laCongCuThu(player) then
		local _, banGhi = hoSoXe(player)
		if banGhi and typeof(thamSo) == "number" and thamSo == thamSo then
			banGhi.DoBen = math.clamp(thamSo, SX.BEN_TOI_THIEU, 100)
			XeService._capNhatXang(player)
		end
	elseif lenh == "DatXangThu" and laCongCuThu(player) then
		-- công cụ thử: đặt mức xăng (0–100) cho xe đang dùng
		local _, banGhi = hoSoXe(player)
		if banGhi and typeof(thamSo) == "number" and thamSo == thamSo then
			banGhi.Xang = math.clamp(thamSo, 0, 100)
			XeService._capNhatXang(player)
		end
	elseif lenh == "LenXe" then
		RemoteGuard.ChayCoKhoa(player, "Xe", function()
			lenXe(player)
		end)
	elseif lenh == "XuongXe" then
		dungChanChong(player, thamSo)
	elseif lenh == "ThoiLaiThu" then
		XeService.KetThucLaiThu(player, "Đã dừng lái thử")
	elseif lenh == "Coi" then
		boiCoi(player)
	elseif lenh == "DoiXeThu" and laCongCuThu(player) then
		-- chỉ Studio: đổi mẫu xe để thử (không lưu). thamSo = mã mẫu xe, không gửi thì lấy mẫu kế tiếp
		local hienTai = mauThu[player] or (dangLai[player] and dangLai[player].mau) or ThongSoXe.XE_KHOI_DAU
		local ke: string? = nil
		if typeof(thamSo) == "string" and ThongSoXe.Lay(thamSo) then
			ke = thamSo
		else
			for i, x in ThongSoXe.DS do
				if x.ma == hienTai then
					ke = ThongSoXe.DS[i % #ThongSoXe.DS + 1].ma
				end
			end
		end
		mauThu[player] = ke or ThongSoXe.XE_KHOI_DAU
		player:SetAttribute("XeMau", mauThu[player])
		veGara(player) -- xe thử đang đỗ thì cất đi; "Lấy xe" sẽ ra mẫu mới
		if dangLai[player] then
			RemoteGuard.ChayCoKhoa(player, "Xe", function()
				lenXe(player)
			end)
		end
	end
end)

-- ========== DỌN DẸP ==========
local function ganNhanVat(player: Player)
	player.CharacterRemoving:Connect(function()
		dungChanChong(player) -- ngã / hồi sinh: xe đứng lại chỗ cũ, không mất xe
	end)
end
for _, player in Players:GetPlayers() do
	ganNhanVat(player)
end
Players.PlayerAdded:Connect(ganNhanVat)
Players.PlayerRemoving:Connect(function(player: Player)
	thongTinSac[player] = nil -- rời game: rút sạc không tính tiền
	catXe(player)
	veGara(player)
	lanDat[player] = nil
	lanTim[player] = nil
	XeService._ketThucDayCua(player, "Rời game")
	mauThu[player] = nil
	laiThu[player] = nil
	dangSac[player] = nil
	camXong[player] = nil
	lanThung[player] = nil
	lanDam[player] = nil
	goDaySac(player)
	cuuHo[player] = nil
	-- Sửa 11/12 (soát lại): không xoá lanCuuMienPhi / lanThuongDay của người rời (giữ trần khi vào lại);
	-- chỉ dọn mốc đã hết hạn của mọi người (nhẹ: mỗi người tối đa vài mốc)
	local bayGio = os.clock()
	for id, t in lanCuuMienPhi do
		if bayGio - t >= CUU_HO.choMienPhi then
			lanCuuMienPhi[id] = nil
		end
	end
	for id, ds in lanThuongDay do
		local conMoc = false
		for _, t in ds do
			if bayGio - t <= 3600 then
				conMoc = true
				break
			end
		end
		if not conMoc then
			lanThuongDay[id] = nil
		end
	end
end)

-- Cất xe từ module khác (vd bị CSGT tạm giữ xe, bản 1.3)
XeService.CatXe = catXe
XeService.DangLai = function(player: Player): boolean
	local d = dangLai[player]
	return d ~= nil and not d.laiThu -- đang lái thử không tính là "đang lái" (không nổ đơn, không nhận đơn)
end

-- ===================== 3.11 (#113): LÁI THỬ, ĐỔI XE, SẠC GARA =====================
-- Xe đang ở ngoài (đang lái hoặc đang đỗ) — mã bản ghi xe, nil = xe ở gara
function XeService.XeNgoai(player: Player): string?
	local d = dangLai[player]
	if d and not d.laiThu then
		return d.maXe
	end
	local x = xeDo[player]
	return if x then x.maXe else nil
end
XeService.DangLaiThu = function(player: Player): boolean
	return laiThu[player] ~= nil
end

-- Cất xe đang ở ngoài về gara (mua xe mới / đổi xe ở gara). Đang lái thì không cất (người gọi kiểm tra trước).
function XeService.CatVeGara(player: Player)
	if not dangLai[player] then
		veGara(player)
	end
end

-- Bắt đầu lái thử: người gọi (CuaHangXe) đã kiểm tra đứng ở cửa hàng, đi bộ, không có đơn.
-- Server ghi Attribute "LaiThuMau" → client tự lên xe lái thử (gửi "LenXe"); hết 60 giây / xuống xe thì kết thúc,
-- client đưa người về chỗ "LaiThuVe" (trước cửa hàng). Xe của người chơi vẫn đỗ nguyên chỗ cũ.
-- 4.9 (#136): tuyChon (không bắt buộc) — giay: thời gian tối đa, bien: chữ trên biển số, lyDoHet: câu báo khi hết giờ,
--   loai: "SatHach" (thi thực hành A1, SatHachService chấm điểm).
function XeService.BatDauLaiThu(player: Player, maMau: string, cfVe: CFrame, tuyChon: TuyChonLaiThu?): boolean
	if laiThu[player] or dangLai[player] or not ThongSoXe.Lay(maMau) then
		return false
	end
	local tc: TuyChonLaiThu = tuyChon or {}
	local giay = tc.giay or TG_LAI_THU
	phienLaiThu += 1
	local phien = phienLaiThu
	laiThu[player] = { mau = maMau, phien = phien, xangCu = player:GetAttribute("Xang"), bien = tc.bien, loai = tc.loai }
	player:SetAttribute("LaiThuVe", cfVe)
	player:SetAttribute("LaiThuDen", workspace:GetServerTimeNow() + giay)
	player:SetAttribute("LaiThuMau", maMau)
	task.delay(giay, function()
		local lt = laiThu[player]
		if lt and lt.phien == phien then
			XeService.KetThucLaiThu(player, tc.lyDoHet or "Hết 60 giây lái thử")
		end
	end)
	return true
end

function XeService.KetThucLaiThu(player: Player, lyDo: string)
	local lt = laiThu[player]
	if not lt then
		return
	end
	laiThu[player] = nil
	local d = dangLai[player]
	if d and d.laiThu then
		catXe(player)
	end
	if player.Parent ~= Players then
		return
	end
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local xe = du and du.Xe[du.XeDangDung]
	player:SetAttribute("XeMau", if xe then xe.Mau else ThongSoXe.XE_KHOI_DAU)
	player:SetAttribute("Xang", lt.xangCu)
	XeService._capNhatXang(player)
	player:SetAttribute("LaiThuMau", nil)
	player:SetAttribute("LaiThuDen", nil)
	GiamSat.ChoPhepDichChuyen(player, 8) -- máy người chơi sắp đưa người về trước cửa hàng (LaiThuVe)
	bao(player, "LaiThuXong", { lyDo = lyDo, satHach = lt.loai == "SatHach" }) -- 4.9: thi xong thì Client/SatHach tự báo kết quả
	task.delay(5, function()
		if player.Parent == Players and not laiThu[player] then
			player:SetAttribute("LaiThuVe", nil)
		end
	end)
end

-- Sạc ở gara: tiến độ (0–1) theo đồng hồ cá nhân (chỉ chạy khi online)
local function tienDoSacGara(du: any, xe: any): number
	local sg = xe.SacGara
	if not sg then
		return 1
	end
	return math.clamp((du.DongHo.TgChoi - sg.bd) / SAC_GARA.giay, 0, 1)
end
function XeService.TienDoSacGara(du: any, xe: any): number
	return tienDoSacGara(du, xe)
end
function XeService.GiaSacGara(xe: any): number?
	local ts = ThongSoXe.Lay(xe.Mau)
	local nl = ts and ThongSoXe.NhienLieu(ts)
	if not (nl and nl.dien) then
		return nil
	end
	return lamTron100(nl.giaDay * SAC_GARA.heSoGia * (100 - xe.Xang) / 100)
end

-- Bắt đầu sạc 1 xe điện đang nằm trong gara: trả trước nửa giá trạm; lấy xe ra sớm thì hoàn phần chưa sạc
function XeService.BatDauSacGara(player: Player, maXe: string): (boolean, string?)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local xe = du and du.Xe[maXe]
	if not (du and xe) then
		return false, "Không thấy xe"
	end
	if XeService.XeNgoai(player) == maXe then
		return false, "Xe đang ở ngoài đường, cất vào gara rồi mới sạc được"
	end
	if xe.SacGara then
		return false, "Xe đang sạc rồi"
	end
	local gia = XeService.GiaSacGara(xe)
	if not gia then
		return false, "Xe này không phải xe điện"
	end
	if xe.Xang >= 99.5 then
		return false, "Pin đã đầy"
	end
	local tien = math.max(100, gia)
	if not EconomyService.TruTien(player, tien, "SacGara") then
		return false, "Không đủ tiền · cần " .. DonVi.DinhDangTien(tien) -- sửa 13/12: trước in "cần 2500" thiếu dấu chấm và "đ"
	end
	xe.SacGara = { bd = du.DongHo.TgChoi, xangDau = xe.Xang, them = 100 - xe.Xang, tien = tien }
	return true, nil
end

-- Chốt sạc gara (lúc xem gara / lấy xe ra): cộng pin theo tiến độ; lấy ra sớm thì hoàn tiền phần chưa sạc
function XeService.ChotSacGara(player: Player, maXe: string, rutRa: boolean?)
	local du = DuLieuNguoiChoi.LayHoSo(player)
	local xe = du and du.Xe[maXe]
	local sg = xe and xe.SacGara
	if not (du and xe and sg) then
		return
	end
	local p = tienDoSacGara(du, xe)
	xe.Xang = math.min(100, sg.xangDau + sg.them * p)
	if p >= 1 then
		xe.SacGara = nil
	elseif rutRa ~= false then
		xe.SacGara = nil
		local hoan = math.floor(sg.tien * (1 - p) / 100) * 100
		if hoan >= 100 then
			EconomyService.CongTien(player, hoan, "HoanSacGara")
		end
		bao(player, "RutSacGara", { pin = math.floor(xe.Xang + 0.5), hoan = hoan })
	end
end

return XeService
