--!strict
-- RemoteGuard (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER DÙNG
-- Bộ bảo vệ mọi tin nhắn client gửi lên server:
--   1) Kiểm tra kiểu dữ liệu (chuỗi, số, mã...)
--   2) Giới hạn tần suất (chống spam / hack bấm liên tục)
--   3) Khóa giao dịch (chống bấm 2 lần cùng lúc → trừ / cộng tiền 2 lần)
--   4) Kiểm tra khoảng cách (người chơi phải đứng gần mới được thao tác)
-- Nguyên tắc: client chỉ gửi MÃ / Ý ĐỊNH, không bao giờ gửi số tiền.

local Players = game:GetService("Players")

local RemoteGuard = {}

export type CauHinh = {
	ten: string, -- tên hành động, dùng làm khóa giới hạn tần suất
	soLan: number, -- số lần tối đa...
	trongGiay: number, -- ...trong khoảng thời gian này (giây)
}

-- Lịch sử thời điểm gọi theo từng người chơi + từng hành động
local lichSuGoi: { [Player]: { [string]: { number } } } = {}
-- Các khóa giao dịch đang giữ
local dangKhoa: { [Player]: { [string]: boolean } } = {}
-- Chống in cảnh báo liên tục (mỗi người + hành động tối đa 1 lần / 10 giây)
local lanCanhBaoCuoi: { [Player]: { [string]: number } } = {}

local function canhBao(player: Player, hanhDong: string, noiDung: string)
	local bang = lanCanhBaoCuoi[player]
	if not bang then
		bang = {}
		lanCanhBaoCuoi[player] = bang
	end
	local bayGio = os.clock()
	local cuoi = bang[hanhDong]
	if cuoi and bayGio - cuoi < 10 then
		return
	end
	bang[hanhDong] = bayGio
	warn(string.format("[RemoteGuard] %s (%d) — %s: %s", player.Name, player.UserId, hanhDong, noiDung))
end

-- ========== 1) KIỂM TRA KIỂU DỮ LIỆU ==========

-- Số thật (không NaN, không vô cực), có thể kèm khoảng [toiThieu, toiDa]
function RemoteGuard.LaSo(giaTri: any, toiThieu: number?, toiDa: number?): boolean
	if typeof(giaTri) ~= "number" then
		return false
	end
	if giaTri ~= giaTri or giaTri == math.huge or giaTri == -math.huge then
		return false
	end
	if toiThieu and giaTri < toiThieu then
		return false
	end
	if toiDa and giaTri > toiDa then
		return false
	end
	return true
end

-- Số nguyên, có thể kèm khoảng
function RemoteGuard.LaSoNguyen(giaTri: any, toiThieu: number?, toiDa: number?): boolean
	return RemoteGuard.LaSo(giaTri, toiThieu, toiDa) and giaTri == math.floor(giaTri)
end

-- Chuỗi, giới hạn độ dài (mặc định tối đa 200 ký tự)
function RemoteGuard.LaChuoi(giaTri: any, doDaiToiDa: number?): boolean
	if typeof(giaTri) ~= "string" then
		return false
	end
	return #giaTri <= (doDaiToiDa or 200)
end

-- Mã (id đơn hàng, mã xe, mã món...): chỉ gồm chữ, số, gạch dưới, gạch ngang; 1–64 ký tự
function RemoteGuard.LaMa(giaTri: any): boolean
	if typeof(giaTri) ~= "string" then
		return false
	end
	if #giaTri < 1 or #giaTri > 64 then
		return false
	end
	return string.match(giaTri, "^[%w_%-]+$") ~= nil
end

function RemoteGuard.LaBoolean(giaTri: any): boolean
	return typeof(giaTri) == "boolean"
end

-- Giá trị phải nằm trong danh sách cho phép (vd lựa chọn "Nhan" / "TuChoi")
function RemoteGuard.TrongDanhSach(giaTri: any, danhSach: { any }): boolean
	return table.find(danhSach, giaTri) ~= nil
end

-- ========== 2) GIỚI HẠN TẦN SUẤT ==========
-- Cho phép tối đa soLan lần trong trongGiay giây (cửa sổ trượt).
function RemoteGuard.ChoPhep(player: Player, hanhDong: string, soLan: number, trongGiay: number): boolean
	local theoNguoi = lichSuGoi[player]
	if not theoNguoi then
		theoNguoi = {}
		lichSuGoi[player] = theoNguoi
	end
	local ds = theoNguoi[hanhDong]
	if not ds then
		ds = {}
		theoNguoi[hanhDong] = ds
	end

	local bayGio = os.clock()
	-- Bỏ các lần gọi đã quá hạn (danh sách ngắn nên xóa đầu mảng là đủ nhanh)
	while #ds > 0 and bayGio - ds[1] > trongGiay do
		table.remove(ds, 1)
	end

	if #ds >= soLan then
		return false
	end
	table.insert(ds, bayGio)
	return true
end

-- ========== 3) KHÓA GIAO DỊCH ==========

-- Thử giữ khóa. Trả về false nếu khóa đang bị giữ (giao dịch trước chưa xong).
function RemoteGuard.ThuKhoa(player: Player, tenKhoa: string): boolean
	local bang = dangKhoa[player]
	if not bang then
		bang = {}
		dangKhoa[player] = bang
	end
	if bang[tenKhoa] then
		return false
	end
	bang[tenKhoa] = true
	return true
end

function RemoteGuard.MoKhoa(player: Player, tenKhoa: string)
	local bang = dangKhoa[player]
	if bang then
		bang[tenKhoa] = nil
	end
end

-- Chạy hàm trong khóa: luôn mở khóa kể cả khi hàm bị lỗi.
-- Trả về false nếu không giữ được khóa hoặc hàm bị lỗi.
function RemoteGuard.ChayCoKhoa(player: Player, tenKhoa: string, ham: () -> ()): boolean
	if not RemoteGuard.ThuKhoa(player, tenKhoa) then
		return false
	end
	local ok, loi = pcall(ham)
	RemoteGuard.MoKhoa(player, tenKhoa)
	if not ok then
		warn(string.format("[RemoteGuard] Lỗi trong giao dịch '%s' của %s: %s", tenKhoa, player.Name, tostring(loi)))
		return false
	end
	return true
end

-- ========== 4) KIỂM TRA KHOẢNG CÁCH ==========
-- Người chơi (nhân vật) phải ở trong bán kính toiDaStuds quanh viTri.
function RemoteGuard.DuGan(player: Player, viTri: Vector3, toiDaStuds: number): boolean
	local nhanVat = player.Character
	if not nhanVat then
		return false
	end
	local goc = nhanVat:FindFirstChild("HumanoidRootPart")
	if not goc or not goc:IsA("BasePart") then
		return false
	end
	return (goc.Position - viTri).Magnitude <= toiDaStuds
end

-- ========== KẾT NỐI REMOTEEVENT AN TOÀN ==========
-- Dùng thay cho remote.OnServerEvent:Connect(...).
-- Tự động: bỏ người chơi đã rời game, giới hạn tần suất, bắt lỗi để 1 lỗi không làm hỏng cả server.
-- Hàm xuLy vẫn phải tự kiểm tra kiểu từng tham số bằng các hàm La... ở trên.
function RemoteGuard.KetNoi(remote: RemoteEvent, cauHinh: CauHinh, xuLy: (Player, ...any) -> ()): RBXScriptConnection
	return remote.OnServerEvent:Connect(function(player: Player, ...: any)
		if player.Parent ~= Players then
			return
		end
		if not RemoteGuard.ChoPhep(player, cauHinh.ten, cauHinh.soLan, cauHinh.trongGiay) then
			canhBao(player, cauHinh.ten, "gọi quá nhanh, đã bỏ qua")
			return
		end
		local ok, loi = pcall(xuLy, player, ...)
		if not ok then
			canhBao(player, cauHinh.ten, "lỗi xử lý: " .. tostring(loi))
		end
	end)
end

-- ========== DỌN DẸP KHI NGƯỜI CHƠI RỜI GAME ==========
Players.PlayerRemoving:Connect(function(player: Player)
	lichSuGoi[player] = nil
	dangKhoa[player] = nil
	lanCanhBaoCuoi[player] = nil
end)

return RemoteGuard
