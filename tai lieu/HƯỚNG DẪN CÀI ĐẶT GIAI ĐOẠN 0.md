# HƯỚNG DẪN CÀI ĐẶT GIAI ĐOẠN 0 — BẢN GỌN (chốt 20/11/2026, quyết định #50)

> **Nguyên tắc: chỉ cài những gì cần dùng ngay.**
> - **Phần 1 (làm ngay):** 4 việc, khoảng **1 buổi**. Đủ để e bắt đầu dựng bản đồ và viết code (Giai đoạn 1–4).
> - **Phần 2 (để sau):** Blender, Tripo, Roblox Blender plugin. **Chỉ cài khi bắt đầu Giai đoạn 5** (làm mô hình xe), vì từ Giai đoạn 1 đến 4 chỉ dựng khối thô.
>
> Xong bước nào thì đánh dấu ✅. Bị kẹt chỗ nào thì **chụp màn hình gửi e**. Tên menu có thể khác đôi chút theo bản cập nhật của Roblox.

---

# PHẦN 1 — LÀM NGAY

## Việc 1 — Bảo mật tài khoản Roblox ✅ ĐÃ XONG (chủ dự án xác nhận 20/11)
- [x] 1.1. roblox.com → **Settings → Account Info** → đổi **mật khẩu mới**, dài, không dùng lại mật khẩu cũ.
- [x] 1.2. **Settings → Security** → bật **2-Step Verification** bằng **Authenticator App** (ví dụ Google Authenticator).
- [x] 1.3. Tạo lại **Backup Codes**, chép ra giấy.
  - ⚠️ Không lưu mã vào file dự án, không gửi vào chat.
- [x] 1.4. Bấm **đăng xuất khỏi các phiên khác** trong mục Security.

## Việc 2 ✅ XONG 20/11 — Tạo game MỚI TINH trong Studio (khoảng 15 phút; chủ dự án chọn làm lại từ đầu 20/11)
- [x] 2.1. Đăng nhập Studio (dùng **Quick Sign In** từ app Roblox nếu đăng nhập bằng trình duyệt bị lỗi).
- [x] 2.2. **Dọn 2 game cũ:** bấm **⋮ → Archive** cho cả **ShipStory** cũ và **ShipStory171**.
  - Roblox **không cho xóa vĩnh viễn** game; Archive là cách gọn nhất. Game biến khỏi danh sách, không ai vào được, khi cần vẫn lấy lại được ở mục **Archive** bên trái.
- [x] 2.3. Trang chủ Studio → **New Experience** → chọn mẫu **Baseplate** (nền phẳng trống).
- [x] 2.4. **File → Publish to Roblox** (hoặc Save to Roblox):
  - **Name:** `ShipStory`
  - **Creator:** tài khoản cá nhân
  - **Devices:** tích **Computer, Phone, Tablet** (thêm Console nếu muốn)
  - Bấm **Create / Save**.
  - Game mới mặc định **riêng tư**, chưa ai vào được.
- [x] 2.5. **File → Experience Settings → Security** (Studio mới đổi tên Game Settings thành Experience Settings). Team Create để bật (tự lưu lên mạng), Drafts Mode để tắt → bật **Enable Studio Access to API Services** → **Save**.
- [ ] 2.6. Chưa chỉnh gì thêm. **Các cài đặt kỹ thuật e làm qua Studio MCP** ở Việc 3: StreamingEnabled, ánh sáng, cây thư mục, xóa khối mẫu thừa.

## Việc 3 ✅ XONG 21/11 (Studio báo "1 client connected – Claude") — Cài Claude Desktop và nối với Studio (khoảng 15 phút)
- [x] 3.1. Tải **Claude Desktop** ở claude.com/download, cài đặt, đăng nhập **đúng tài khoản Claude này**.
- [x] 3.2. Trong app, mở **Project "Roblox - ShipStory"**. Từ giờ làm việc với Studio thì dùng app Desktop.
- [x] 3.3. Trong Studio: mở **Assistant** (góc trên bên phải) → **… → Manage MCP Servers** → bật **Enable Studio as MCP server**.
- [x] 3.4. Ở mục **Quick connect** chọn **Claude Desktop**.
- [x] 3.5. **Thoát hẳn Claude Desktop** (cả biểu tượng ở khay góc phải dưới màn hình) rồi mở lại.
- [x] 3.6. Quay lại Studio, thấy **chấm xanh** là đã kết nối.
- [x] 3.7. **Thử:** trong Claude Desktop gõ *"Liệt kê Explorer của game đang mở"*. E trả lời đúng là xong.

> **Ghi chú 20/11:** trên máy anh, Studio **không tự nhận** Claude Desktop ở mục Quick connect. E đã nối thủ công bằng cách thêm mục `mcpServers` → `Roblox_Studio` (lấy từ Studio: MCP Servers → Setup instructions → JSON Configuration) vào file cấu hình của Claude Desktop.
> - File cấu hình **không** nằm ở `%APPDATA%\Claude` mà nằm ở: `%LOCALAPPDATA%\Claude-Data\claude_pzs8sxrjxfjjc\claude_desktop_config.json`.
> - Sau khi sửa phải **thoát hẳn Claude Desktop (Quit ở khay hệ thống) rồi mở lại**.
> - Nếu Claude chỉ "điều khiển màn hình" mà không dùng được công cụ MCP: **tắt cả Studio và Claude Desktop, mở Studio + game trước, rồi mới mở Claude Desktop**. Đã kiểm tra 21/11: công cụ Roblox_Studio hoạt động (đọc được Explorer, placeId 74712627093250).

## Việc 4 ✅ XONG 21/11 — Lưu code ra máy & sao lưu (khoảng 20 phút)
*Dùng **Script Sync** có sẵn trong Studio (thay cho Rojo, quyết định #50): đồng bộ **2 chiều**, không phải cài thêm, không phải gõ lệnh.*

**4a. Tạo kho sao lưu:**
- [x] 4.1. ✅ (21/11) Tạo tài khoản **GitHub** (nếu chưa có), bật bảo mật 2 lớp.
- [x] 4.2. ✅ (21/11) Cài **GitHub Desktop** → đăng nhập GitHub.
- [x] 4.3. ✅ (21/11, kho private `ShipStory` đã Publish) **File → New repository** → tên `ShipStory`, đặt ở thư mục dễ nhớ (ví dụ `Documents\ShipStory`) → **Create repository** → **Publish repository**, **tích chọn "Keep this code private"**.

**4b. Bật Script Sync:**
- [x] 4.4. ✅ (21/11 e đã tạo qua MCP, đã lưu bản 8) Báo e: *"Tạo các thư mục code gốc"*. E sẽ dùng Studio MCP tạo sẵn các thư mục chứa code theo cấu trúc chuẩn:
  - `ServerScriptService/Server`
  - `ServerStorage/ServerModules`
  - `ReplicatedStorage/Shared`
  - `StarterPlayer/StarterPlayerScripts/Client`
  - `StarterGui/UI`
- [x] 4.5. ✅ (21/11) Đã bật cho cả 5 thư mục (cạnh tên có biểu tượng ⇆). Cách làm: chuột phải thư mục → **Script Sync → Sync to...** → chọn **`Documents\ShipStory`** → **Save to Folder**.
  - ⚠️ Script Sync **tự tạo thư mục con cùng tên** bên trong thư mục được chọn, nên chỉ cần chọn `ShipStory`, không tự tạo thư mục con.
  - Kết quả trên máy: `Documents\ShipStory\` gồm `Server`, `ServerModules`, `Shared`, `Client`, `UI` (đã làm gọn, không còn thư mục lồng).
  - Muốn bỏ đồng bộ 1 thư mục: chuột phải → **Script Sync → Stop Sync** (có nút xóa file trên máy nếu cần).
- [x] 4.6. ✅ (21/11, thấy `Shared\DonVi.luau`) Mở thư mục `ShipStory` trên máy, thấy có các file `.luau` là đồng bộ thành công.

**4c. Thói quen sao lưu (mỗi buổi làm, khoảng 1 phút):**
- [x] 4.7. ✅ Commit + Push lần đầu 21/11: "Giai doan 0: bo khung an toan" (4 file). Cuối buổi mở **GitHub Desktop** → ghi 1 dòng ở ô **Summary** (ví dụ "Làm xong cây xăng") → **Commit to main** → **Push origin**.
  - Lỡ hỏng code thì quay lại bản cũ được ngay.
- ⚠️ **Không bao giờ** đưa mật khẩu, mã 2FA, API key vào kho.

## ✅ Kiểm tra Phần 1
- [x] Studio MCP có chấm xanh, e đọc được Explorer.
- [x] Code trong các thư mục gốc hiện ra thành file trên máy.
- [x] Đã Push lên GitHub lần đầu.

→ Xong Phần 1 là **bắt đầu Giai đoạn 1**: anh gửi file `map.osm` của Khu 1. Các cài đặt kỹ thuật của place (StreamingEnabled, ánh sáng, gỡ điếu cày, cây thư mục) **e tự làm qua Studio MCP**.

---

# PHẦN 2 — ĐỂ SAU (cài khi bắt đầu Giai đoạn 5: làm mô hình)

## Việc 5 — Blender + connector (khoảng 15 phút)
- [ ] 5.1. Tải **Blender bản 5.1 trở lên** ở blender.org, cài, mở 1 lần.
- [ ] 5.2. Claude Desktop → **Customize → Connectors** → thêm **Blender** (của Blender Lab) → làm theo hướng dẫn cài add-on vào Blender.
- [ ] 5.3. **Thử:** gõ *"Kết nối Blender và cho biết cảnh đang mở có gì"*.
- ⚠️ Chỉ dùng connector chính chủ, **không cài "blender-mcp" hay "Tripo MCP"**, vì Blender chỉ nhận 1 kết nối mỗi lúc.

## Việc 6 — Tripo (khoảng 10 phút)
- [ ] 6.1. Tạo tài khoản ở **tripo3d.ai**.
  - **Gói miễn phí để thử.**
  - **Gói Pro 1 tháng** khi làm đồ thật (có quyền thương mại, mô hình riêng tư).
- [ ] 6.2. Nối Tripo với Blender bằng **DCC Bridge**: tải bridge từ Tripo Studio → Blender **Edit → Preferences → Add-ons → Install from Disk** → bật → trên web Tripo bấm **DCC Bridge**.
- [ ] 6.3. **Khi tạo hình:**
  - Bật **Low Poly / Smart Mesh**.
  - Số mặt mục tiêu: xe khoảng 3.000, con vật khoảng 1.500, món hàng khoảng 500.
  - Xuất **FBX / GLB**.
  - **Không ghi tên hãng thật** trong câu mô tả. E viết sẵn câu mô tả cho từng xe.

## Việc 7 — Roblox Blender plugin (khoảng 10 phút)
- [ ] 7.1. Tải bản mới nhất ở trang GitHub **Roblox/roblox-blender-plugin** (mục Releases).
- [ ] 7.2. Blender → **Edit → Preferences → Add-ons → Install from Disk** → bật add-on.
- [ ] 7.3. Mở bảng plugin (phím **N** → tab Roblox) → **đăng nhập Roblox** đúng tài khoản sở hữu game.
- [ ] 7.4. **Thử:** tải 1 khối lập phương lên, thấy hiện trong Studio là xong.
- *Nếu khác hướng dẫn này thì làm theo file README trên GitHub của plugin.*

---

## Quy trình làm việc hằng ngày sau khi cài xong
1. Mở **Roblox Studio** (game ShipStory) → mở **Claude Desktop** (Project ShipStory).
2. Anh nói việc cần làm. E viết code và dựng cảnh qua Studio MCP. Code tự lưu ra máy nhờ Script Sync.
3. Anh **bấm Play / Device Emulator** để test, báo e chỗ cần sửa.
4. Cuối buổi: **GitHub Desktop → Commit → Push**.
5. Khi muốn người khác chơi thử: anh **Publish**.
