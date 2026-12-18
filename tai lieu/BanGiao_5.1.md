# Bàn giao 5.1 — Nhân vật & câu thoại cho Bản 1.0

> **BẢN NHÁP — chờ Anh duyệt** (kế hoạch ghi 5.1 là "E viết → Anh duyệt").
> Đối chiếu với code thật trên GitHub, commit `32d711a` ("4.10 CSGT hoan chinh"), ngày 11/12/2026.
> Code **chưa chạy thử trong Studio** và chưa qua trình kiểm tra Luau (máy của E không có Luau). Anh cho MCP gắn rồi bấm Play thử giúp E nhé.

## 1. Tóm tắt

- Tạo **1 ModuleScript mới `CauThoai`** ở `ReplicatedStorage/Shared`: nơi duy nhất chứa câu thoại của các nhân vật, client và server đều đọc được. Muốn sửa lời thoại thì chỉ sửa file này (giống `CauHinhDon` cho con số).
- **Chuyển nguyên chữ** các câu thoại đang nằm rải rác ở 5 file sang `CauThoai`, rồi cho 5 file đó trỏ về. Lối chơi không đổi: cùng câu, cùng cách chọn ngẫu nhiên, cùng `%s`.
- **Viết thêm câu mới, giọng hài hước kiểu phố Hà Nội** (theo lời Anh dặn), cho Anh Mười (dùng cho 5.2 "Ngày đầu đi ship"), Anh Bảy, bà chủ quán, Chú Tư, khách, chủ quán, CSGT, Đài Giao thông Phố. Câu mới ghi `-- mới 5.1` trong code.
- Phần lớn câu mới **chưa nối** vào script nào (để sẵn cho 5.2, 5.3, 5.7). Chỉ có **5 câu nhận xét mới của khách** là sẽ hiện ngay trong game, vì chúng nằm chung danh sách nhận xét đang chạy.
- **Không thêm RemoteEvent nào.** `CauThoai` nằm trong `Shared` nên server và client tự đọc, không cần gửi qua mạng.
- **Không đụng** tới luồng CSGT (Client/CSGT, Shared/CSGTLuatChung) vì phần dừng xe đã căn giờ kỹ ở 4.10.

## 2. Các file trong gói

| File trong zip | Vị trí trong Explorer | Loại | Việc cần làm |
|---|---|---|---|
| `ReplicatedStorage.Shared.CauThoai.lua` | ReplicatedStorage › Shared › **CauThoai** | ModuleScript | **Tạo mới** |
| `ServerStorage.ServerModules.CauHinhDon.lua` | ServerStorage › ServerModules › CauHinhDon | ModuleScript | Thay toàn bộ nội dung |
| `ServerStorage.ServerModules.ChoXeCu.lua` | ServerStorage › ServerModules › ChoXeCu | ModuleScript | Thay toàn bộ nội dung |
| `ServerStorage.ServerModules.NangLuong.lua` | ServerStorage › ServerModules › NangLuong | ModuleScript | Thay toàn bộ nội dung |
| `StarterPlayer.StarterPlayerScripts.Client.GiaoThong.lua` | StarterPlayer › StarterPlayerScripts › Client › GiaoThong | ModuleScript | Thay toàn bộ nội dung |
| `StarterPlayer.StarterPlayerScripts.Client.GiaoTanCua.lua` | StarterPlayer › StarterPlayerScripts › Client › GiaoTanCua | ModuleScript | Thay toàn bộ nội dung |
| `BanGiao_5.1.md` | (không gắn vào game) | Tài liệu | Đọc và duyệt |

5 file "thay toàn bộ" là **bản sao đầy đủ của file trên GitHub (commit 32d711a)**, chỉ khác vài dòng ghi ở mục 4. Nếu Anh đã sửa các file này sau lần push đó, Anh dùng cách sửa tay ở mục 4 cho an toàn.

**Thứ tự gắn:** tạo `CauThoai` trước, rồi mới thay 5 file kia (5 file đều `WaitForChild("CauThoai")`, thiếu thì Output sẽ báo "Infinite yield").

## 3. Cách dùng `CauThoai` trong code

Require giống các module Shared khác:

```lua
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any
```

| Hàm | Làm gì | Ví dụ |
|---|---|---|
| `CauThoai.Chon(ds)` | Chọn ngẫu nhiên 1 câu, tránh lặp lại câu vừa chọn | `CauThoai.Chon(CauThoai.CHU_TU.Chao)` |
| `CauThoai.Dien(cau, bang)` | Điền chỗ trống `{khoa}` | `CauThoai.Dien("Lên cấp {cap}!", { cap = 5 })` |
| `CauThoai.Lay(nhanVat, tinhHuong)` | Lấy cả danh sách câu, không có thì `nil` | `CauThoai.Lay("ANH_MUOI", "LoiKhuyen")` |
| `CauThoai.Noi(nhanVat, tinhHuong, bang?)` | Chọn 1 câu + điền chỗ trống. Không có tình huống thì trả `""` và `warn` trong Output | `CauThoai.Noi("ANH_MUOI", "NgayDauDuiTien", { tien = DonVi.DinhDangTien(20000) })` → "Cầm lấy 20.000đ này, tiền ăn sáng…" |
| `CauThoai.Ten(nhanVat)` | Tên kèm biểu tượng | `CauThoai.Ten("ANH_MUOI")` → "🛵 Anh Mười" |

Quy ước chỗ trống:
- Câu **cũ** giữ `%s` và vẫn dùng `string.format` như trước (không đổi code gọi).
- Câu **mới** dùng `{ten}`, `{tien}`, `{cap}`, `{nguoiGui}`, `{nguoiNhan}`. Tiền phải định dạng sẵn bằng `DonVi.DinhDangTien`.

Tên nhóm nhân vật: `ANH_MUOI`, `ANH_BAY`, `BA_CHU_QUAN`, `CHU_TU`, `KHACH`, `CHU_QUAN`, `CSGT`, `DAI`.

## 4. Các chỗ sửa trong 5 file cũ (để sửa tay nếu cần)

### 4.1 ServerStorage › ServerModules › CauHinhDon
1. **Thêm** ngay trên dòng `local C = {}`:
   ```lua
   -- 5.1: câu thoại của khách đã gom về Shared/CauThoai (sửa lời thoại ở đó, file này chỉ trỏ tới)
   local CauThoai = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("CauThoai") :: ModuleScript) :: any
   ```
2. **Thay** cả khối từ dòng `-- 3.9 (#102): câu khách nhận xét theo số sao…` tới hết `} :: { [number]: { string } }` bằng:
   ```lua
   -- 3.9 (#102): câu khách nhận xét theo số sao → nằm ở Shared/CauThoai (KHACH.NhanXet) từ 5.1. Giữ luật Mild.
   C.NHAN_XET = CauThoai.KHACH.NhanXet :: { [number]: { string } }
   ```
3. **Thay** cả khối từ dòng `-- câu thoại hài, nhẹ nhàng, không xúc phạm (sau này gom vào Shared/CauThoai ở 5.1)` tới hết dòng `C.CAU_CUU_DON = { … }` bằng:
   ```lua
   -- câu thoại hài, nhẹ nhàng, không xúc phạm → nằm ở Shared/CauThoai (KHACH.TinhHuongBom, KHACH.CuuDon) từ 5.1
   C.TINH_HUONG_BOM = CauThoai.KHACH.TinhHuongBom :: { [string]: { cau: string, cuu: boolean } }
   C.CAU_CUU_DON = CauThoai.KHACH.CuuDon :: { string }
   ```
   `C.TI_LE_TINH_HUONG` giữ nguyên. OrderService không cần sửa (vẫn đọc `C.NHAN_XET`, `C.TINH_HUONG_BOM[...].cau/.cuu`, `C.CAU_CUU_DON`).

### 4.2 ServerStorage › ServerModules › ChoXeCu
1. **Thêm** ngay dưới dòng `local DonVi = require(Shared:WaitForChild("DonVi") :: ModuleScript) :: any`:
   ```lua
   local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any -- 5.1: câu thoại Chú Tư
   ```
2. **Thay** cả khối `local CAU_MAC_CA = { … }` (4 dòng) bằng:
   ```lua
   local CAU_MAC_CA: { string } = CauThoai.CHU_TU.MacCa -- 5.1: sửa câu ở Shared/CauThoai
   ```

### 4.3 ServerStorage › ServerModules › NangLuong
1. **Thêm** ngay dưới dòng `local TacDuong = require(Shared:WaitForChild("TacDuong") :: ModuleScript) :: any`:
   ```lua
   local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any -- 5.1: câu bà chủ quán
   ```
2. **Thay** cả hai khối `local CAU_DON: { [string]: { string } } = { … }` và `local CAU_CHUNG = { … }` (nằm ngay dưới dòng `-- ===================== TIN ĐỒN QUÁN TRÀ ĐÁ …`) bằng:
   ```lua
   -- 5.1: câu nằm ở Shared/CauThoai (BA_CHU_QUAN) — sửa lời ở đó
   local BCQ = CauThoai.BA_CHU_QUAN
   local CAU_DON: { [string]: { string } } = BCQ.TinDon
   local CAU_CHUNG: { string } = BCQ.ChuyenChung
   ```
3. Trong hàm `tinDon`, **thay** 2 dòng `return if gio < 12 then "Sắp trưa rồi…"` / `else "Sắp 5 giờ chiều…"` bằng:
   ```lua
   		return if gio < 12 then CauThoai.Chon(BCQ.SapTrua) else CauThoai.Chon(BCQ.SapChieu)
   ```
   và dòng `return "Sắp tan trường đấy, qua cổng trường nhớ đi chậm."` bằng:
   ```lua
   		return CauThoai.Chon(BCQ.SapTanTruong)
   ```

### 4.4 StarterPlayer › StarterPlayerScripts › Client › GiaoThong
1. **Thêm** ngay dưới dòng `local DongHo = require(Shared:WaitForChild("DongHoTheGioi") :: ModuleScript) :: any`:
   ```lua
   local CauThoai = require(Shared:WaitForChild("CauThoai") :: ModuleScript) :: any -- 5.1: câu Đài Giao thông Phố
   ```
2. **Thay** cả khối `local CAU_DAI: { [string]: string } = { … }` (ngay dưới dòng `-- ===================== 📻 ĐÀI GIAO THÔNG PHỐ (4.3 #126)`) bằng:
   ```lua
   local CAU_DAI: { [string]: string } = CauThoai.DAI.SuCo -- 5.1: sửa câu ở Shared/CauThoai (thêm/bớt khóa = đổi loại Đài báo)
   ```
   Lưu ý: hàm `kiemTraDai` chỉ báo những loại sự cố có khóa trong bảng này. E giữ đúng 7 khóa cũ để Đài báo y như trước.

### 4.5 StarterPlayer › StarterPlayerScripts › Client › GiaoTanCua
1. **Thêm** ngay dưới dòng `local DonVi = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DonVi") :: ModuleScript) :: any`:
   ```lua
   local CauThoai = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CauThoai") :: ModuleScript) :: any -- 5.1
   ```
2. **Thay** 2 dòng `local CAU_QUAN = { … }` và `local CAU_KHACH = { … }` (dưới dòng `-- ===================== CẢNH NGẮN: CHỦ QUÁN / KHÁCH RA CỬA`) bằng:
   ```lua
   local CAU_QUAN: { string } = CauThoai.CHU_QUAN.DuaHang -- 5.1: sửa câu ở Shared/CauThoai
   local CAU_KHACH: { string } = CauThoai.KHACH.RaCua
   ```

## 5. Hồ sơ nhân vật

Ký hiệu: **[cũ]** = câu đã có trong game, chuyển nguyên chữ. **[mới]** = câu E viết ở 5.1, chờ Anh duyệt. **(chưa nối)** = chưa script nào đọc.

Giọng chung cho câu mới (theo lời Anh dặn): **hài hước kiểu phố Hà Nội**, chơi chữ nhẹ, shipper tự trêu mình, chuyện ngõ cụt, chuyện khách bom, tin đồn trà đá. Không chê bai ai, không chửi bậy, không đồ uống có cồn, không tên thương hiệu hay người thật. CSGT đùa nhẹ mà vẫn đứng đắn, không trêu chọc CSGT.

### 5.1 🛵 Anh Mười — người dắt mình vào nghề
- **Vai trò:** shipper lâu năm ở phố cổ, người đón mình khi mới lên Hà Nội và dạy nghề trong 5.2 (nhận đơn, đổ xăng, ngồi trà đá). Dúi 20.000đ "tiền ăn sáng" thay cho tiền khởi đầu (#81).
- **Tính cách:** tốt bụng, hay tự trêu mình, kể chuyện nghề bằng chuyện "hồi anh mới lên".
- **Xưng hô:** anh – em.
- **Xuất hiện:** đầu game (5.2), quán trà đá; sau này giao nhiệm vụ (LỘ TRÌNH: "Nhiệm vụ NPC").
- **Câu theo tình huống** (nhóm `ANH_MUOI`, tất cả **[mới]**, chưa nối):
  - `NgayDauChao`: "Lên tới nơi rồi à? Trông em ngơ ngác y hệt anh hồi mới lên, chỉ thiếu mỗi cái bao tải! Anh là Mười, từ nay anh dắt em đi ship." · "Chào mừng em tới phố cổ: ba mươi sáu phố phường, còn ngõ thì… anh đếm mười năm chưa hết." · "Ngõ phố cổ nhiều như mắt lưới. Nhưng yên tâm, có anh đây thì hai anh em mình lạc… cùng nhau!"
  - `NgayDauDuiTien` (`{tien}`): "Cầm lấy {tien} ăn sáng. Không phải trả, sau này nổi tiếng thì nhớ kể tên anh là được!" · "Đây, {tien} tiền ăn sáng. Ăn no vào, shipper đói thì đi qua phố Hàng Bánh cũng thấy chóng mặt."
  - `NgayDauNhanDon`: "Mở app Ship Phố lên. Đơn kêu "ting" một cái là bấm nhận ngay, chần chừ là đơn chạy mất đấy." · "Đơn đầu cứ chọn đơn gần. Tiền ít, nhưng ít ra mình còn tìm được đường về." · "Nhớ: ghé quán lấy hàng trước rồi mới tới nhà khách. Anh từng tới nhà khách tay không, hai bên đứng nhìn nhau ngượng chín cả mặt."
  - `NgayDauDoXang`: "Kim xăng chạm vạch đỏ rồi kìa. Xe cũng phải ăn sáng, mà nó không ăn bánh mì đâu, đổ xăng cho nó." · "Hết xăng giữa đường là thành "shipper dắt bộ" ngay. Tập thể dục thì tốt, nhưng khách không chờ đâu."
  - `NgayDauTraDa`: "Ngồi đi. Quán trà đá là trung tâm tin tức lớn nhất phố cổ, tin nào cũng có, chỉ thiếu mỗi tin chính xác." · "Một cốc trà đá, hai câu chém gió, ba đơn chạy tiếp. Bí kíp thành công của anh đấy!" · "Nào, cụng cốc trà đá nào! 1, 2, 3, Dô!"
  - `NgayDauTamBiet`: "Hôm nay thế là ổn. Từ mai em tự chạy, lạc thì gọi anh, anh lạc thì… gọi bà chủ quán." · "Chính thức thành shipper rồi! Giờ chỉ còn tập quen với câu "em ơi tới đâu rồi" nữa thôi."
  - `LoiKhuyen`: "Lên xe là đội mũ, cài quai. Đội mũ mà không cài quai thì cũng như nồi cơm quên cắm điện." · "Đèn đỏ thì dừng. Nhanh hơn ba giây cũng chẳng ai trao huy chương đâu em." · "Hàng dễ vỡ thì phanh nhẹ. Trứng mà vỡ là khách được món trứng đánh tan miễn phí, còn em thì mất tiền." · "Ngõ phố cổ có cái thông, có cái cụt. Mà cái cụt nào cũng thích hiện ra đúng lúc em đang vội." · "Mệt thì nghỉ, đói thì ăn. Shipper chạy bằng cơm, không chạy bằng lời khen đâu."
  - `KhenLenCap` (`{cap}`): "Lên cấp {cap} rồi à? Cứ đà này anh phải gọi em là sư phụ mất." · "Cấp {cap} rồi cơ á! Đi qua quán trà đá bà chủ phải rót cho cốc to." · "Cấp {cap}! Anh mất mười năm, em mất có mấy hôm. Thôi, anh đi uống cốc trà đá cho đỡ tủi."
  - `AnUiBom`: "Bị bom hàng à? Anh bị nhiều đến mức thuộc lòng câu "em có đặt gì đâu ạ" rồi." · "Khách không nhận thì thôi, app vẫn bù một ít. Coi như hôm nay mình đi tham quan phố cổ có lương."

### 5.2 🔧 Anh Bảy — thợ tiệm sửa xe *(vai trò E đoán)*
- **Vì sao đoán:** tài liệu chỉ ghi Anh Bảy là nhân vật đã có ở game cũ (#51) chứ không ghi làm gì. Trong game hiện có **tiệm sửa xe số 4 Trần Quang Khải** và thợ vá nhưng thợ chưa có tên, nên E đề xuất Anh Bảy là thợ chính ở tiệm này. Nếu Anh định cho Anh Bảy vai khác (ví dụ một shipper đàn anh khác), Anh nói E đổi.
- **Tính cách:** ít nói, nói câu nào trúng câu đấy, coi xe như người ốm. Câu cửa miệng: "Xe cũng như người, phải chăm."
- **Xưng hô:** anh – em.
- **Xuất hiện:** tiệm sửa xe số 4 Trần Quang Khải.
- **Câu** (nhóm `ANH_BAY`, tất cả **[mới]**, chưa nối):
  - `ChaoKhach`: "Vào đi em. Xe kêu "lạch cạch" hay "cành cạch"? Mỗi tiếng là một bệnh đấy." · "Lại em à? Anh bắt đầu nghĩ xe em thích anh hơn thích em rồi đấy."
  - `DangSua`: "Ngồi chờ tí. Anh sửa nhanh lắm, chỉ có nói chuyện là chậm thôi." · "Xe cũng như người, phải chăm. Người thì ăn sáng, xe thì thay dầu."
  - `SuaXong`: "Xong rồi! Giờ xe chạy êm đến mức em nghe rõ cả tiếng bụng mình kêu." · "Anh siết hết ốc rồi. Chạy thử một vòng, có tiếng lạ thì quay lại, không có thì… cứ ghé chơi."
  - `XeConTot`: "Xe còn ngon lắm, chưa cần sửa. Cầm tiền đi ăn sáng, anh không sửa xe "cho vui" đâu." · "Xe này còn khỏe hơn cả anh. Em về đi, đừng làm anh tủi thân."
  - `XeYeu`: "Xe yếu rồi em ạ, nghe máy cứ như đang ho. Ghé anh sớm thì đỡ tốn hơn ghé muộn." · "Nghe tiếng máy này là biết nó đang thì thầm "cứu tôi với" đấy."
  - `VaXam`: "Thủng xăm à? Đinh phố cổ có vẻ quý em lắm. Vá cái là xong." · "Vá xong rồi. Lần sau thấy cái gì lấp lánh trên đường thì đừng tưởng là tiền nhé."

### 5.3 🍵 Bà chủ quán trà đá — "biết tuốt" đường phố
- **Vai trò:** chủ các quán trà đá (bờ hồ Hàng Trống, gầm cầu Phùng Hưng, Trần Nhật Duật). Kể tin đồn đường xá giúp người chơi tránh tắc.
- **Tính cách:** nhanh nhảu, hay chuyện, thương shipper, hay khoe mình biết tin trước cả Đài.
- **Xưng hô:** bà – cháu *(E đề xuất, để khác cô chủ trọ đang xưng cô – cháu)*.
- **Luật riêng:** tin đồn chỉ nói chuyện giao thông, **không bao giờ nói về CSGT** (#30).
- **Câu** (nhóm `BA_CHU_QUAN`):
  - `TinDon` **[cũ]**: 9 loại sự cố × 2 câu, `%s` = tên phố (đang chạy).
  - `ChuyenChung` **[cũ]**: 5 câu chung (đang chạy).
  - `SapTrua`, `SapChieu`, `SapTanTruong` **[cũ]**: câu theo giờ (đang chạy).
  - `ChuyenVui` **[mới]**: "Hôm qua có cậu shipper đi vòng quanh hồ ba lần vẫn hỏi bà hồ ở đâu. Bà chịu!" · "Bà bán trà ở đây mấy chục năm, chưa thấy cái ngõ cụt nào tự thông ra cả. Cháu đừng chờ." · "Có cái ngõ đi vào thì dễ, đi ra phải hỏi đường con mèo nhà bên." · "Tin gì ở phố này bà cũng biết trước Đài Giao thông Phố năm phút. Đài phải sang đây hỏi bà đấy!" *(Muốn mấy câu này hiện trong game ngay thì chép thêm vào `ChuyenChung`.)*
  - `MoiNgoi` **[mới]**: "Ngồi đi cháu! Trà đá mát lạnh, tin đường nóng hổi, còn ghế nhựa thì… hơi lùn." · "Mặt lạ thế, mới chạy ship à? Ngồi đây bà kể cho, chuyện phố này bà thuộc hơn thuộc bài." · "Lại đây, lại đây! Ghế còn một cái, bà để dành cho người chịu nghe bà kể chuyện."
  - `AnUiBom` **[mới]** (#103): "Bị bom hàng à? Uống cốc trà đá cho mát ruột. Khách bom thì bom, trà đá của bà chưa bom ai bao giờ." · "Gặp khách thế thì chịu. Hồi trước có người gọi mười cốc trà rồi đi mất, bà ngồi uống một mình đến trưa đấy!"
  - `TamBiet` **[mới]**: "Đi cẩn thận nhé, có tin gì mới thì mang về đây đổi trà!" · "Chạy chậm thôi cháu. Đi nhanh quá bà chưa kịp kể hết chuyện."

### 5.4 🧔 Chú Tư — buôn xe cũ
- **Vai trò:** chủ quầy chợ xe cũ (Diem29), mua bán xe cũ, cho mặc cả từ cấp shipper 5.
- **Tính cách:** sang sảng, khéo miệng, xe nào cũng có một câu chuyện.
- **Xưng hô:** chú – cháu.
- **Câu** (nhóm `CHU_TU`):
  - `MacCa` **[cũ]**: 3 câu (đang chạy).
  - `Chao` **[mới]**: "Vào xem xe đi cháu! Xe nào chú cũng chạy thử rồi, xe nào cũng đang nháy mắt với cháu đấy." · "Xe cũ nhưng máy khỏe lắm. Cũ là cũ cái vỏ, còn cái tâm thì mới tinh!"
  - `KeChuyen` **[mới]**: "Cái xe này ngày xưa chở cả gánh hàng rong đi khắp phố, giờ chở cháu thì nó nhẹ tênh." · "Chú buôn xe mấy chục năm, nghe tiếng máy là biết xe khỏe hay yếu, nghe tiếng thở dài là biết cháu sắp mặc cả." · "Xe này chủ cũ quý lắm, tuần nào cũng lau. Có điều lau nhiều hơn chạy."
- Các câu khác của Chú Tư đang nằm ở Client/ChoXeCu và ServerModules/ChoXeCu: E để nguyên (xem mục 6).

### 5.5 🙂 Khách NPC
- **Tính cách chung:** người phố cổ, lịch sự, chê cũng nhẹ nhàng, hay đùa một câu.
- **Xưng hô:** gọi shipper là "em"; khi bom hàng khách xưng "em" gọi "anh" (giữ như câu cũ).
- **Câu** (nhóm `KHACH`):
  - `NhanXet` **[cũ]** theo 1–5 sao, **thêm 1 câu [mới] mỗi mức** (sẽ hiện ngay trong game): 5★ "Nhanh thế! Chị vừa bấm đặt, quay ra đã thấy em đứng cửa." · 4★ "Đúng giờ, chuẩn như đồng hồ báo thức nhà chị." · 3★ "Hơi lâu, nhưng thấy em mồ hôi nhễ nhại thế thì chị thông cảm." · 2★ "Chờ lâu đến mức chị đọc xong nửa tờ báo rồi em ạ…" · 1★ "Ôi, cái hộp móp như vừa đi tập võ về…"
  - `TinhHuongBom` **[cũ]**: 5 tình huống bom hàng (#103), giữ nguyên chữ và cờ `cuu`.
  - `TinhHuongBomThem` **[mới]**, chưa nối, cùng tên khóa để thay phiên với câu cũ: "Tút… tút… Khách đang để máy ở chế độ ngủ trưa." · "Em xuống ngay! Nhà em tầng năm, không có thang máy, anh chờ em tí nhé!" · "Thôi anh ơi, em vừa nấu mì xong rồi, em không lấy nữa ạ…" · "Em đi Hải Phòng chơi rồi anh ơi, mai anh giao nhé!" · "Ơ, em có đặt gì đâu ạ? Hay con mèo nhà em bấm nhầm…"
  - `CuuDon` **[cũ]**: 3 câu khi gọi lại được.
  - `RaCua` **[cũ]**: 4 câu cảm ơn khi ra cửa nhận hàng.
  - `NguoiNhanHo` **[mới]** (đơn 3 vai #60, `{nguoiGui}`): "Đồ {nguoiGui} gửi à? Chắc lại rau, tuần nào cũng gửi rau. Cảm ơn em nhé!" · "Của {nguoiGui} gửi đúng không? Để chú nhận cho, em đứng thở tí đã."
  - `NguoiGuiDanDo` **[mới]** (`{nguoiNhan}`): "Gửi giúp cô cho {nguoiNhan} nhé. Cẩn thận kẻo vỡ, vỡ là cô nghe kể cả tuần đấy!" · "Đồ này cho {nguoiNhan}, em đưa tận tay giúp chị. Đưa nhầm người là chị lại phải gửi thêm đơn nữa đấy!"
  - `GoiHoi` **[mới]**: "Em ơi tới đâu rồi? Chị nghe tiếng xe máy nào đi qua cũng tưởng là em." · "Alo, sắp tới chưa em? Chị đứng ở cửa lâu đến mức hàng xóm tưởng chị mở hàng." · "Không vội đâu em, cứ đi cẩn thận. Chỉ có cái bụng chị là hơi vội thôi."

### 5.6 🏪 Chủ quán (chỗ lấy hàng)
- **Xưng hô:** chị – em (giữ như câu cũ).
- **Câu** (nhóm `CHU_QUAN`): `DuaHang` **[cũ]** 3 câu (đang chạy) · `NhanTraHang` **[mới]** khi mang hàng bị bom trả về quán: "Khách bom à? Thôi để đây chị nhận lại. Hộp này chắc thành bữa trưa của chị rồi." · "Mang trả tận nơi thế này thì quý quá. Cả phố có mỗi em là shipper chạy hai chiều!"

### 5.7 🚦 CSGT — tuần tra lưu động
- **Tính cách:** lịch sự, thân thiện, thỉnh thoảng đùa nhẹ một câu nhưng vẫn đứng đắn. Không nhắc điều luật hay mức phạt thật.
- **Xưng hô:** tôi – bạn (giữ như code 4.10).
- **Câu đang chạy:** E **giữ nguyên chỗ cũ** (Client/CSGT và `LOI_NHAC` trong Shared/CSGTLuatChung) vì luồng dừng xe đã căn giờ kỹ.
- **Câu mới** (nhóm `CSGT`, chưa nối):
  - `ChaoHoi`: "Chào bạn, bạn tấp vào lề giúp tôi một chút nhé. Kiểm tra nhanh thôi, chưa kịp tan đá trong cốc trà đâu." · "Chào bạn! Bạn đừng lo, tôi chỉ xem giấy tờ thôi, không kiểm tra bài cũ đâu."
  - `KhenTuanThu`: "Mũ cài quai chuẩn thế này thì đáng làm ảnh mẫu đấy! Mời bạn đi tiếp." · "Giấy tờ đầy đủ, đi đúng làn. Bạn đúng là shipper gương mẫu!"
  - `NhacTroiMua`: "Trời mưa đường trơn, bạn đi chậm thôi, kẻo hàng biến thành canh mất."
  - `ChucDiTiep`: "Chúc bạn giao hàng suôn sẻ, khách nào cũng cho năm sao!" · "Đi đường bình an nhé!"

### 5.8 📻 Đài Giao thông Phố — giọng phát thanh viên
- **Tính cách:** rõ ràng, ngắn gọn, giọng phát thanh, thỉnh thoảng chêm một câu đùa. Giọng đọc làm ở 5.7.
- **Câu** (nhóm `DAI`): `SuCo` **[cũ]** 7 loại sự cố (đang chạy). **[mới]** chưa nối:
  - `MoDau`: "Đài Giao thông Phố xin chào các bạn shipper, và cả các bạn đang lạc trong ngõ!" · "Đài Giao thông Phố đây! Tin đường nóng hổi, nóng hơn cả nồi phở lúc sáu giờ sáng."
  - `TroiMua`: "Trời đang mưa, mặt đường trơn. Các bạn shipper đi chậm, và nhớ mặc áo mưa đúng chiều."
  - `GioCaoDiem`: "Đã vào giờ cao điểm, các ngã tư lớn đông như hội. Lúc này ngõ nhỏ chính là bạn thân của shipper."
  - `KetThuc`: "Chúc các bạn chạy đơn thuận lợi, khách nào cũng ở tầng một!" · "Hết bản tin. Ai đang nghe mà vẫn đứng yên ở đèn xanh thì mời đi tiếp ạ!"

### 5.9 Nhân vật phụ đã có (chưa gom ở 5.1)
- **Cô chủ trọ** (cô – cháu): câu ở ServerModules/NhaTroService và Client/NhaTro.
- **Bác trông xe** (bác – cháu): câu ở Client/CuaHangXe.
- **Thợ vá lưu động, chú xe ôm cứu hộ**: câu ở Client/SuaXe, Client/XangXe.
- **Bạn thân, bố mẹ ở quê, Cô tạp hóa, chủ quán ốc vỉa hè**: có trong danh sách LỐI CHƠI nhưng không nằm trong mục 5.1, E chưa viết.

## 6. Chỗ có thể nối sau (E chưa sửa)

| Câu đang nằm ở | Gom vào nhóm | Vì sao chưa sửa |
|---|---|---|
| Client/CSGT (các câu "Chào bạn!…", "Giấy tờ đầy đủ…") và Shared/CSGTLuatChung `LOI_NHAC` | `CSGT` | Luồng dừng xe căn giờ kỹ, sửa dễ lệch |
| Client/ChoXeCu: "🧔 Chú Tư: Xe cũ nhưng còn chạy ngon…", "…Người của chú tới lấy xe rồi nhé!", "…Xe ngon, lần sau có xe cũ cứ mang ra chú!" | `CHU_TU` | Câu nằm lẫn trong code giao diện |
| ServerModules/ChoXeCu: "Cháu mới vào nghề, chú trả thế là đúng giá rồi!…", "Xe này mặc cả rồi…" | `CHU_TU` | Là câu báo lỗi, đi kèm logic |
| ServerModules/NangLuong: các câu "Nhac" ("Đang chạy đơn: giao xong rồi hãy ngồi uống trà nhé"…) | `BA_CHU_QUAN` | Là thông báo hệ thống hơn là lời nhân vật |
| ServerModules/NhaTroService, Client/NhaTro | (nhóm cô chủ trọ, sau) | Ngoài mục 5.1 |
| Client/LaiThuXe ngõ cụt, Client/CuocGoi | (sau) | Ngoài mục 5.1 |
| `ANH_MUOI.NgayDau…` | Script câu chuyện 5.2 | Chưa có script 5.2 |
| `ANH_MUOI.AnUiBom`, `BA_CHU_QUAN.AnUiBom` | ServerModules/NangLuong khi người chơi ngồi quán sau khi bị bom (#103) | Cần cờ "vừa bị bom", để 5.2/5.3 |
| `ANH_MUOI.KhenLenCap` | Chỗ báo lên cấp shipper | Ngoài mục 5.1 |
| `ANH_BAY.*` | Client/SuaXe, ServerModules/SuaXeService | Chờ Anh duyệt vai Anh Bảy |
| `KHACH.TinhHuongBomThem` | ServerModules/OrderService: chỗ gửi `"CuocGoi"` và `chotBom`, chọn 1 câu ở đây thay cho `info.cau` (cờ `cuu` vẫn lấy ở `TinhHuongBom`) | Đụng logic bom hàng, để Anh duyệt câu trước |
| `BA_CHU_QUAN.ChuyenVui` | Chép thêm vào `BA_CHU_QUAN.ChuyenChung` là hiện ngay | Giữ câu đang chạy y như cũ cho tới khi Anh duyệt |
| `DAI.MoDau/TroiMua/GioCaoDiem/KetThuc` | Client/GiaoThong `kiemTraDai` + giọng đọc 5.7 | Để làm cùng giọng đọc |

## 7. Đã đối chiếu với repo

- Tên module và vị trí `Shared/CauThoai`: đúng như ghi chú có sẵn trong CauHinhDon ("sau này gom vào Shared/CauThoai ở 5.1").
- Cách require, header, `--!strict`, chú thích tiếng Việt: chép theo các module Shared và ServerModules hiện có.
- Tên biến cũ giữ nguyên: `C.NHAN_XET`, `C.TINH_HUONG_BOM`, `C.CAU_CUU_DON`, `CAU_MAC_CA`, `CAU_DON`, `CAU_CHUNG`, `CAU_DAI`, `CAU_QUAN`, `CAU_KHACH`. Code gọi chúng (OrderService, hàm `tinDon`, `kiemTraDai`, cảnh ra cửa) không đổi một dòng.
- Khóa bom hàng khớp `C.TI_LE_TINH_HUONG` (KhongNghe, DangXuong, DoiY, VangNha, KhongDat). Khóa Đài khớp 7 loại cũ. Khóa tin đồn khớp 9 loại trong NangLuong.
- Không có script nào ghi đè vào các bảng câu thoại (E đã tìm), nên dùng chung bảng từ `CauThoai` là an toàn.
- Emoji: đã chạy `CongCu/KiemTra/kt_emoji.py`, file `CauThoai` không có emoji lỗi và không có emoji ghép. Mấy dòng nó báo ở CauHinhDon, NangLuong, GiaoThong là emoji có sẵn từ trước, E không đụng.
- Không thêm RemoteEvent, không đổi DataStore, không đổi tiền.

## 8. Những điểm E đoán — Anh duyệt giúp

- [ ] **Anh Bảy là thợ tiệm sửa xe số 4 Trần Quang Khải** (tài liệu chưa ghi vai Anh Bảy).
- [ ] **Anh Mười là shipper lâu năm** đón mình ở bến xe khách (kế hoạch 5.2 chỉ ghi "lên Hà Nội").
- [ ] **Bà chủ quán xưng bà – cháu.**
- [ ] **5 câu nhận xét mới của khách** (sẽ hiện ngay trong game khi gắn).
- [ ] Độ hài của câu mới: có câu nào quá đà hoặc chưa đủ vui không.
- [ ] Các câu **[mới]** còn lại ở mục 5 (chưa hiện trong game, dùng cho 5.2 / 5.3 / 5.7).
- [ ] Biểu tượng tên nhân vật: 🛵 Anh Mười, 🔧 Anh Bảy, 🍵 bà chủ quán, 🧔 Chú Tư, 🙂 khách, 🏪 chủ quán, 🚦 CSGT, 📻 Đài.
- [ ] Cách nối Đài: Đài vẫn chỉ báo 7 loại cũ. Nếu Anh muốn Đài báo thêm xe tải, giờ cao điểm, tan trường thì thêm khóa vào `DAI.SuCo` là xong.

Anh sửa thẳng câu nào không ưng trong `CauThoai` cũng được, hoặc nhắn E sửa.

## 9. Cách thử nhanh trong Studio

1. Gắn file theo mục 2, bấm Play. Output **không** được có dòng "Infinite yield … CauThoai" hay lỗi đỏ ở 5 script.
2. Nhận và giao 1 đơn: khách ra cửa nói câu cảm ơn, bảng thu nhập hiện "💬 Khách: …".
3. Ngồi quán trà đá: bà chủ quán kể tin đồn như cũ.
4. Đợi một sự cố đường (đào đường, chợ họp…): Đài Giao thông Phố hiện câu như cũ.
5. Chợ xe cũ, cấp shipper 5 trở lên: mặc cả thành công thì Chú Tư nói 1 trong 3 câu cũ.
6. Đơn bị bom: câu khách bom và câu gọi lại vẫn hiện.
7. Thử hàm mới trong Command Bar (chạy ở chế độ Play, phía server):
   ```lua
   local C = require(game.ReplicatedStorage.Shared.CauThoai)
   print(C.Noi("ANH_MUOI", "NgayDauDuiTien", { tien = "20.000đ" }))
   print(C.Ten("ANH_MUOI"), C.Noi("CHU_TU", "Chao"))
   ```
