# KẾ HOẠCH LÀM GAME THEO TỪNG BẢN — SHIPSTORY (soạn 20/11/2026)

> **Cách dùng tài liệu này**
> - Tài liệu này sắp xếp **thứ tự làm việc** cho Bản 1.0 và các bản cập nhật sau đó.
> - Chi tiết từng tính năng (công thức, con số, luật) vẫn nằm ở "LỘ TRÌNH SHIPSTORY v2.md" và các file "TÍNH NĂNG …". Ở đây chỉ ghi **làm gì, làm theo thứ tự nào, và khi nào thì coi là xong**.
> - Xếp lịch theo quyết định #48 (chia Bản 1.0) và #49 (xếp các tính năng mới vào từng bản).
>
> **Ký hiệu:**
> - ✅ **Xong khi**: điều kiện để chuyển sang bước sau.
> - 📱 **Test điện thoại**: phải chạy thử trên Device Emulator và trên 1 điện thoại Android tầm trung thật.
> - ⚖️ **Nhỏ / Vừa / Lớn**: độ khó tương đối của việc.

---

## 0. Nguyên tắc làm việc (áp dụng cho mọi giai đoạn)
1. **Thô trước, đẹp sau:** dựng khối thô để chơi được trước, rồi mới làm mô hình và trang trí.
2. **Test trên điện thoại sau mỗi bước lớn**, không để dồn đến cuối.
3. **Server quyết định mọi thứ liên quan đến tiền**, làm đúng ngay từ đầu, không để "sửa sau".
4. **Mỗi bước có điều kiện "Xong khi" rõ ràng.** Chưa đạt thì chưa làm bước sau.
5. **Code đồng bộ 2 chiều bằng Script Sync, sao lưu bằng GitHub** (#50). Cuối mỗi buổi Commit + Push.
6. **Chia việc:**
   - **E** làm code, dựng khối thô, dựng món hàng bằng Part, sửa mô hình trong Blender, vẽ icon.
   - **Anh** tạo hình xe bằng Tripo, duyệt sơ đồ và thiết kế, test trên điện thoại, bấm Publish.

---

# PHẦN A — BẢN 1.0 (RA MẮT)

**Nội dung Bản 1.0:**
- Khu 1 (Hồ Gươm – Phố cổ), đúng tỉ lệ thật.
- Vòng ship chính và app Ship Phố.
- **3 cấp xe đầu: 19 xe mua bằng tiền game**, cộng các xe nhiệm vụ thuộc cấp 1–3.
- **40 món hàng** thuộc 3 loại: đồ ăn, tạp hóa, hàng giá trị.
- Cây xăng, trạm sạc, vá xe, trà đá, cửa hàng đồ shipper.
- Tắc đường, CSGT cơ bản, bom hàng.
- Gara và Chợ xe cũ cơ bản.
- Nhiệm vụ ngày / tuần, âm thanh phố, khung chụp ảnh, bảng "Shipper của tuần".
- Đồ Robux **mua thẳng**.

> **3 điều chỉnh nhỏ so với bản tóm tắt #48** (cần để game cân bằng và an toàn):
> 1. **Có Chợ xe cũ cơ bản** (chỉ bán ở chợ, chưa có ký gửi). Bảng thời gian lên cấp đã tính tiền bán xe cũ, thiếu chợ thì người chơi lên cấp chậm hơn dự tính.
> 2. **CSGT cơ bản chỉ phạt tiền, chưa tạm giữ xe.** Tạm giữ xe gắn với cầm giấy tờ, nên ra cùng Tiệm cầm đồ ở bản 1.3.
> 3. **Ô "?" (Túi mù Shipper) ra ở bản 1.1**, chưa có lúc ra mắt. Bản 1.0 chỉ bán mua thẳng để giảm rủi ro kiểm duyệt khi game còn mới, và để kịp chốt tỉ lệ.

## Giai đoạn 0 — Chuẩn bị & nền tảng kỹ thuật
| # | Việc | Ai | ⚖️ |
| --- | --- | --- | --- |
| 0.1 | ✅ ~~**Bảo mật tài khoản:** đổi mật khẩu Roblox, tạo lại mã dự phòng 2FA~~: đã xong 20/11 | Anh | Nhỏ |
| 0.2 | ✅ ~~Sửa Project instructions thành "Mild"~~: đã xong 20/11 | Anh | Nhỏ |
| 0.3 | ✅ (21/11) Cài **Claude Desktop**, bật **Studio MCP**. *(Blender, Tripo, Roblox Blender plugin **để tới Giai đoạn 5** mới cài, #50)* | Anh (theo "HƯỚNG DẪN CÀI ĐẶT GIAI ĐOẠN 0.md") | Nhỏ |
| 0.4 | ✅ (21/11) GitHub kho private + Script Sync 5 thư mục + Push lần đầu đều xong. **Script Sync + GitHub Desktop**, kho private. Đưa code cũ (Anh Mười, Anh Bảy) vào kho | Anh + e | Nhỏ |
| 0.5 | ⏭️ Bỏ (21/11): game làm mới từ đầu, không còn code cũ. **Gỡ hiệu ứng điếu cày** khỏi code cũ (giữ lại phần hiệu ứng để làm trà đá sau) | E | Nhỏ |
| 0.6 | ✅ (21/11) Tạo **cây thư mục Explorer chuẩn**: Services, Shared, Remotes, Controllers | E | Nhỏ |
| 0.7 | ✅ StreamingEnabled đã bật qua MCP (21/11). Lighting **Technology** (ShadowMap): bản Studio 2026 **không còn hiện thuộc tính này** trong Properties, MCP cũng không đổi được → **bỏ qua**, điện thoại tự giảm chất lượng ánh sáng; đo FPS ở Giai đoạn 6. Viết quy ước an toàn khi dùng StreamingEnabled | E | Nhỏ |
| 0.8 | ✅ (21/11, bản 11) Đã có `Shared/DonVi`, `ServerModules/RemoteGuard`, `ServerModules/EconomyService`, `Server/KhoiDong` (tự kiểm tra trong Studio: 18/18 đạt). **Bộ khung an toàn dùng chung:** module kiểm tra Remote (kiểu dữ liệu, giới hạn tần suất), **EconomyService** (duy nhất được cộng / trừ tiền, có log), hàm đổi đơn vị studs ↔ m/km/km/h | E | Vừa |
| 0.9 | ⏸️ Để sau (21/11, anh chọn): làm lúc nào rảnh hoặc gộp vào bước 7.3. Điền nháp **Maturity & Compliance Questionnaire** để xem trước nhãn | Anh | Nhỏ |

✅ **Xong khi:**
- Code trong Studio đồng bộ được với file trên máy và lên Git.
- Một place trống bật StreamingEnabled chạy được trên điện thoại.
- Bảng nháp Questionnaire ra nhãn **Mild**.

## Giai đoạn 1 — Bản đồ Khu 1 (khối thô)
| # | Việc | Ai | ⚖️ |
| --- | --- | --- | --- |
| 1.1 | ✅ (21/11) Xuất file **`map.osm`** Khu 1 từ openstreetmap.org | Anh | Nhỏ |
| 1.2 | ✅ (21/11, #52) Đã duyệt: giữ hết 113 phố thật, 18 ngõ thông, 5 ngõ cụt; khu 1,75 × 1,85 km. *(Chỗ đặt quán làm ở bước 1.6.)* E lọc giữ khoảng 40 phố chính và 25–35 ngõ, vẽ **sơ đồ** (tên phố, phố một chiều, ngõ cụt, chỗ đặt quán) để anh **duyệt** | E → Anh duyệt | Vừa |
| 1.3 | ✅ (21/11) Có `Shared/BanDoKhu1` (504 nút, 587 đoạn, giới hạn tốc độ, một chiều, ngõ, 5 ngõ cụt cắt ≤ 60 m). Làm **mạng lưới đường** (dữ liệu): nút giao, đoạn đường, loại đường, **giới hạn tốc độ**, một chiều, **đoạn nào là ngõ**, **4–6 ngõ cụt** | E | Vừa |
| 1.4 | ✅ (21/11; làm đẹp lại 22/11) Lòng đường thấp hơn vỉa hè 0,5 stud (≈ 14 cm) có **bó vỉa**; vỉa hè lát đá ngang mặt đất; ngõ ngang mặt đất, **đầu ngõ có dốc**; nút giao dựng theo góc thật; **55 cột đèn tín hiệu ở 23 ngã tư** theo vị trí OpenStreetMap (khối thô, chưa chạy chu kỳ đèn: làm ở Giai đoạn 4). Hình đường tính sẵn trong `ServerModules/HinhDuongKhu1`. **22/11:** góc vỉa hè ở ngã giao được **bo tròn**, chỗ đường gãy khúc được uốn cung, phố cụt có vỉa hè chắn ngang, đã rà và vá hết khe hở / mảnh vụn trên mặt đường; bộ công cụ dựng bản đồ lưu ở `CongCu/BanDo/` trong kho code. **Dựng khối thô đường, vỉa hè, ngã tư, đèn tín hiệu** từ dữ liệu ở bước 1.3 | E | Vừa |
| 1.5 | ✅ (21/11) **9.118 khối nhà** theo nền nhà thật (OpenStreetMap, `Shared/NhaKhu1`), **387 biển tên phố**, **5.351 biển số nhà** (nền xanh chữ trắng, đánh số kiểu Hà Nội: tính từ đầu phố phía Hồ Gươm, lẻ bên trái, chẵn bên phải; nhà nằm sâu trong khối không có số), **7 nhà tập thể có hành lang chung + lồng cầu thang** (các nhà tập thể còn lại quá nhỏ hoặc không quay ra phố). Mô hình đẹp sẽ thay vào đúng chỗ ở Giai đoạn 5. **Khối nhà thô** dọc phố: **biển tên phố** ở mỗi góc, **biển số nhà**, nhà tập thể có cầu thang (nếu Khu 1 có) | E | Lớn |
| 1.6 | ✅ (22/11, #56) **44 điểm chức năng** đã dựng khối thô trong game (`Shared/DiemKhu1`, `Workspace/Khu1/DiemChucNang`), anh đã duyệt; đã chỉnh chợ Đồng Xuân thành 1 khối liền, đổi chỗ Trung tâm sát hạch A1 (bãi Trần Nhật Duật) với Chợ xe cũ (dải bãi dọc chợ), dời quán cơm rang sang số 44 Hàng Giấy; nhãn nổi dùng để duyệt đã gỡ. **Đặt điểm chức năng** (khối thô; đánh dấu luôn nhà nào là "cửa hàng vào được" theo #54):<br>• khoảng **20 quán lấy hàng**, nhà khách;<br>• **2 cây xăng**, **1–2 trạm sạc** (cạnh quán trà đá), **3–4 hàng vá xe**;<br>• **2–3 quán trà đá**, quán ăn;<br>• nhà trọ + gara, **cửa hàng xe** (có khu lái thử), **cửa hàng đồ shipper**, **trung tâm sát hạch** (bằng A1), **Chợ xe cũ**;<br>• gầm cầu trú mưa, gốc cây chờ đơn;<br>• căn nhà treo biển **"Mặt bằng cho thuê – Sắp mở"** (gợi ý trước cho Tiệm Ship ở bản 1.2) | E (anh duyệt vị trí) | Vừa |
| 1.6b | ✅ (22/11, #58) Đã đặt **20 điểm** (điểm 45–64 trong `Shared/DiemKhu1`, sơ đồ `SoDo_DacSanPho_Khu1.png`). **Thêm khoảng 20 điểm lấy hàng đặc sản phố** ("TÍNH NĂNG ĐẶC SẢN PHỐ.md", mục 4): 6 hàng vỉa hè + 14 quán / cửa hàng vào được, đặt đúng phố; đổi tên "Hàng kem Tràng Tiền" thành "Kem que Cốm Xanh" | E (anh duyệt vị trí) | Nhỏ |
| 1.6c | ✅ (22/11, #59) Đã đặt **20 điểm** (điểm 65–84 trong `Shared/DiemKhu1`, sơ đồ `SoDo_TruongBenhVienSieuThi_Khu1.png`): 8 trường + 2 bệnh viện (chỉ giao ở cổng), 5 siêu thị mini (vào được), 5 cửa hàng tiện lợi 24h (mua ở quầy trước cửa); tên tự đặt, đúng chỗ ngoài đời | E (anh duyệt vị trí) | Nhỏ |
| 1.7 | ✅ (22/11, #57) `Shared/CSGTKhu1`: 556 đoạn phố trong tuyến tuần tra (trọng số đường lớn 3 / phố lớn 2 / phố nhỏ 1, không chạy trong ngõ); **15 điểm lập chốt trên phố** (mỗi chốt có chỗ bắn tốc độ trước ≈ 50 m và có đường vòng) + **5 chốt đầu ngõ** (Ngõ Trạm, Ngõ Hàng Đậu, Ngõ Nguyễn Hữu Huân, Ngõ Huyện, Ngõ Đồng Xuân; lùi vào ngõ ≈ 7 m, chỉ ngõ thông, lập ≈ 1/3 số lần); **5 vùng an toàn** bán kính 30 m. Đánh dấu tạm trong `Workspace/Khu1/CSGT_Nhap`, sơ đồ `SoDo_CSGT_Khu1.png`. Đánh dấu tuyến tuần tra CSGT, điểm được lập chốt, vùng an toàn | E | Nhỏ |
| 1.8 | ✅ (24/11, #80) Đã lái thử trên điện thoại thật và Device Emulator, không đo thêm. Đã có công cụ tạm `StarterPlayerScripts/Client/LaiThuXe` (nút "🛵 Lái thử", 5 xe gốc theo D5.8, Ga / Phanh / lái cảm ứng, đồng hồ km/h đổi màu theo giới hạn phố, đo quãng đường / thời gian / tốc độ TB, FPS, RAM, nút dịch chuyển tới Chợ Đồng Xuân và Tràng Tiền), **chờ anh chạy đo** trên Device Emulator và điện thoại thật. Xe thật làm ở 3.1. 📱 **Lái thử một khối xe đơn giản trên điện thoại**, đo tốc độ trung bình thực tế và thời gian chạy hết tuyến dài nhất | Anh + e | Nhỏ |

✅ **Xong khi:**
- Chạy được từ Đồng Xuân xuống Tràng Tiền trên điện thoại, không bị kẹt, FPS ổn.
- ~~Tuyến dài nhất khoảng 1,5–1,7 km~~ → khoảng 2,2 km (giữ đúng thật, #52); đo lại khi lái thử.
- Anh đã duyệt sơ đồ.

## Giai đoạn 2 — Dữ liệu người chơi & ví tiền
| # | Việc | ⚖️ |
| --- | --- | --- |
| 2.1 | ✅ (24/11, #81) **ProfileStore**: lưu tiền, EXP, cấp shipper, bằng lái, tổng km, **cài đặt** (bên tay, góc nhìn, Ga giới hạn, Hiệu ứng) | Vừa |
| 2.2 | ✅ (24/11) **Mỗi xe là 1 bản ghi có mã riêng:** mẫu xe, giá lúc mua, độ bền, km, xăng / pin, nguồn gốc, **biển số** | Vừa |
| 2.3 | ✅ (24/11; sao uy tín khách NPC làm cùng 3.6) Lưu **Sổ tay shipper**, huy hiệu, điểm Chăm Chỉ, tiến độ nhiệm vụ, **ngõ cụt đã biết**, sao uy tín của khách NPC | Vừa |
| 2.4 | ✅ (24/11) **Đồng hồ cá nhân** (thời gian chơi online), dùng cho tiền trọ ở Bản 1.0 | Nhỏ |
| 2.5 | ✅ (24/11) Tự lưu định kỳ, lưu khi thoát, `BindToClose`, số phiên bản dữ liệu | Nhỏ |

✅ **Xong khi:** thoát đột ngột rồi vào lại không mất tiền, không mất xe. Test với 2 tài khoản cùng lúc. → **✅ Đạt 24/11 (#81), Giai đoạn 2 xong.**

## Giai đoạn 3 — Vòng ship chính (trái tim của game)
*Làm đúng thứ tự dưới đây: mỗi bước dựa vào bước trước.*

| # | Việc | ⚖️ |
| --- | --- | --- |
| 3.1 | 🔄 (24/11, #82) Đã có `Shared/ThongSoXe` (19 xe + 2 xe thử), `ServerModules/KhungXe` (3 khung thô theo "chuẩn mô hình xe"), `ServerModules/XeService` (lên / xuống xe, còi, km thật); nút Còi + Xuống xe, phím H / F, tay cầm Y / B; công cụ thử chỉ hiện trong Studio. Đã thử 2 người 24/11 (thấy xe của nhau); còn thử còi, xuống xe, điện thoại. Chân chống, "Tìm xe" làm ở 3.4. **Khung xe chung cho từng cấp** (3 khung cho cấp 1–3) và **cách điều khiển** (#43): cần lái, Ga, Phanh, lùi, Còi, Xuống xe; WASD; tay cầm | Lớn |
| 3.2 | 🔄 (24/11, #83) Đã có `Client/CameraXe`: góc phố / góc ngõ tự đổi (chống nhảy góc), làm mờ vật che, nút 🎥 Tự động / Gần / Xa cạnh bản đồ nhỏ (phím V, lưu hồ sơ), chụm 2 ngón / lăn chuột, xuống xe trượt mượt sang camera đi bộ. Góc ngồi, đổ xăng, gọi cửa thêm ở 4.5 / 3.3 / 3.8. **Chờ anh thử.** **Camera** (#44, #45): góc phố, góc ngõ (lấy từ mạng lưới đường), góc đi bộ; đổi mượt; nút Góc nhìn | Vừa |
| 3.3 | ✅ (25/11, #85) Đầy bình 12 km, server trừ xăng theo km; vạch xăng + nhắc + ghim ⛽ trên bản đồ nhỏ; đổ xăng trong làn không xuống xe (giữ 0,5 giây, cảnh 3,5 giây); sạc ở trạm ngồi trên xe chờ 15 giây (3.4 đổi sang xuống xe cắm sạc; sạc gara làm ở 3.11); hết xăng: dắt 5 km/h, gọi xăng cứu hộ, người khác đẩy giúp. ✅ Anh đã thử xong 25/11. **Xăng / pin:** tiêu hao, hết xăng thì xe chậm dần, đẩy xe; **đổ xăng không cần xuống xe**; sạc ở trạm và ở gara | Vừa |
| 3.4 | 🔄 (25/11, #86) Xuống xe dựng chân chống (xe đứng lại, không va chạm), chỉ chủ xe lên được, "Tìm xe" (bíp bíp, nháy đèn, viền sáng chỉ mình thấy), "Dắt xe lại gần" (> 60 m, 60 giây / lần), rời xe 10 phút / thoát game thì xe về gara ("Lấy xe" đặt cạnh người tới khi có Gara 3.11), sạc ở trạm: xuống xe cắm sạc 15 giây. **Chờ anh thử.** **Xuống xe & lên đúng xe** (#46): chân chống, "Tìm xe", viền sáng, "Dắt xe lại gần", tự về gara | Vừa |
| 3.5 | 🔄 (27/11, #87) Nút 📱 (phím M), điện thoại 4 tab (Đơn · Bản đồ · Thu nhập · Cài đặt nhanh); bản đồ lớn kéo / phóng, vị trí mình, 🛵 xe đỗ, tuyến + ghim, biểu tượng điểm (tạm vẽ bằng nét, ảnh vẽ sẵn khi cần); bản đồ nhỏ hiện cả lúc đi bộ; tìm đường tách ra `Shared/TimDuong` cho server dùng; giọng đọc chỉ đường bằng **giọng máy** kiểu GPS (#89, #90: chỉ đọc khi sắp rẽ sang phố mới), đã tải lên Roblox. Bật / tắt nhận đơn: chấm xanh / xám ở 📱, tự nổ đơn thử khi đang lái (#91). **Chờ anh thử trên điện thoại.** **App Ship Phố, phần khung:** điện thoại, các tab, **bản đồ 2D** (ảnh vẽ sẵn từ mạng lưới đường), bản đồ nhỏ, chỉ đường theo đường đi thật + **giọng đọc** | Lớn |
| 3.6 | 🔄 (27/11, #93) Đã có `ServerModules/OrderService` + `CauHinhDon`, `Shared/MonHang` (40 món đã duyệt), `Shared/DongHoTheGioi`: server tạo đơn theo loại xe / giờ bán / quán gần, tiền công D5, thời gian theo #78, ~40% COD, sao khách, chuỗi nhận đơn #92, hủy khóa 60 giây, vạch an toàn do server đo, lấy / giao server kiểm tra vị trí + thời gian tối thiểu, giao xong cộng tiền thật + biên nhận. Đã thử trọn vòng trong Studio. **Chờ anh thử bằng xe thật.** **OrderService:** phát đơn từ server theo điều kiện "đang nhận đơn" (#91), **chuỗi nhận đơn** + phạt nhẹ khi hủy đơn đã nhận (#92); tạo đơn cho từng người, **40 món** (ưu tiên món đặc sản phố, #58; món đặc sản chỉ lấy ở đúng phố, có giờ bán), tiền công theo công thức D5, đặc tính hàng, vạch an toàn, thời gian cho phép (có tính tắc) | Lớn |
| 3.7 | 🔄 (28/11, #96, #97) Đơn nằm trong app khi mở 📱 (đơn nổ / biên nhận đè nửa dưới app, tab Đơn thẻ đầy đủ, tab Bản đồ dải đơn gọn); **tab 🏪 Chợ đơn**: 5 đơn riêng, ~3 phút / đơn, làm mới 10 giây / lần, phải lên xe mới nhận, không tính chuỗi. Đã thử trong Studio. **Chờ anh thử.** **Đơn nổ 15 giây** và tab **Chợ đơn** (#42) | Vừa |
| 3.8 | 🔄 (28/11, #98, #100) **Phần 1 xong**: xuống xe bắt buộc, vòng sáng trước cửa, giữ 📦 Lấy hàng / 🔔 Gọi cửa 0,5 giây (phím E), cảnh chủ quán / khách 2 giây, hàng trên tay (⚖️ / 📦 đi chậm 20%), thanh bước ①–④, server kiểm tra đã xuống xe + đứng đúng chỗ, +40 giây đi bộ. **Phần 2 xong** (#100, #101): ~10% đơn giao lên phòng nhà tập thể (6 nhà, 129 phòng, P.301…), cầu thang rộng 1,7 m có bậc + tay vịn, vòng 🪜 chân cầu thang, nhãn phòng nhìn xuyên tường, phải đúng tầng + đúng cửa, +5% tiền / tầng, +20 giây / tầng; sửa lỗi nhà tập thể bị lệch trên máy người chơi. **Chờ anh thử.** **Lấy hàng, giao hàng:** thanh bước, nút chỉ sáng khi đứng đúng chỗ, **"Gọi cửa"** (giữ 0,5 giây), cảnh khách nhận hàng 2 giây, mang hàng trên tay, cầu thang | Vừa |
| 3.9 | 🔄 (29/11, #102) Biên nhận có sao khách chấm + lời khách; "ting ting" số dư chạy lên khi tiền vào; tab 💰 Thu nhập: lần chơi này (thực nhận, đơn, xăng, TB / phút, tỉ lệ nhận đơn, chuỗi, sao), ví + lịch sử 50 dòng, 20 biên nhận gần nhất, từ trước tới nay; server giữ sổ (`SoThuNhap`). Đã thử trong Studio. **Chờ anh thử.** **Biên nhận giao xong, ví, tab Thu nhập.** Tiền thu hộ ghi riêng | Vừa |
| 3.10 | 🔄 (29/11, #103) Còn ~33 m app tự gọi báo khách → server quyết định bom (chỉ đơn 💵, theo sao khách, luật công bằng); màn hình cuộc gọi 5 tình huống, gọi lại tối đa 2 lần, Báo bom; bù 30%, đồ ăn ăn luôn, tạp hóa / hàng giá trị trả quán 3 phút +20%. Đã thử trong Studio. **Chờ anh thử.** **Bom hàng:** đơn COD, sao khách, gọi lại cứu đơn, nhận 30%, trả hàng về quán | Vừa |
| 3.11 | 🔄 (29/11, #113) **Phần 1 xong:** cửa hàng xe số 30 Trần Quang Khải (19 xe, 3 tab, thẻ xe có thanh Lách / Xăng / Bền / Êm, giữ 0,5 giây + xác nhận để mua, server trừ tiền + tạo xe 1 bước), lái thử 60 giây (không tốn xăng, không nổ đơn), gara ở nhà trọ (3 chỗ, thêm chỗ 4–5, đổi xe, sạc chậm xe điện nửa giá; **30/11:** nhà trọ + gara dời ra góc Hồng Hà – Trần Quang Khải, vào game xuất hiện ở sân nhà trọ #114, 6 ô sạc dưới mái che #115, nhà xe có bác trông xe: đưa vé → xe của mình hiện thành hàng để chọn #118), **cấp shipper / EXP** (+10 / đơn, 5 sao +5); bằng A1 tạm miễn tới 4.9, độ bền giữ 100% tới 4.7. Đã thử trong Studio. **Chờ anh thử.** ✅ **Phần 2 xong (30/11, #120):** Chợ xe cũ ở dải bãi dọc chợ Đồng Xuân, Chú Tư thu mua (60% giá mua × độ bền, mặc cả 1 lần +1% / 5 cấp tối đa +10%, sàn 20%), thu mua tận nơi 80% qua 📱 tab Cài đặt; **mua xe cũ để bước 4.7**. Đã thử trong Studio, **chờ anh thử**. **Cửa hàng xe:** 19 xe cấp 1–3, thẻ xe, **lái thử 60 giây**. **Gara 3 chỗ**. **Chợ xe cũ cơ bản** (định giá, mặc cả, bán) | Lớn |
| 3.12 | ✅ (30/11, #122) Mỗi xe máy 1 biển ngẫu nhiên; biển mua là của người chơi ("Kho biển của tôi", tối đa 2 × số chỗ gara); quầy biển số = tab 🔢 Biển ở cửa hàng xe: tự chọn 5 số thường 200.000đ, số đẹp báo "mở bán sau"; gắn / chuyển / trả biển gốc ở nhà xe (bác trông xe, phím B), miễn phí; bán xe thì biển mua về kho. Đã thử các đường chặn trong Studio. **Chờ anh thử mua + gắn biển.** **Biển số:** biển thường tự có; tự chọn số thường bằng tiền game; **"Đăng ký biển"** (gắn biển ở nhà xe; phần bán số đẹp bằng Robux làm ở Giai đoạn 7) | Nhỏ |
| 3.13 | 🔄 (04/12, #123) `ServerModules/GiamSat`: server đo vị trí 0,5 giây/lần, bắt chạy quá nhanh / dịch chuyển / bay (miễn khi game tự đưa người đi); vi phạm → kéo về, ≥ 3 điểm mất thưởng giao nhanh, ≥ 8 điểm mời ra khỏi phòng (không cấm vĩnh viễn), hồ sơ ghi `ViPham`; tối đa 3 đơn giao xong / phút, trần tiền công 4.000.000đ / 60 phút; người chơi không va chạm nhau; đã thử gửi 2.816 gói rác vào 8 Remote. Đã thử trong Studio. Sửa 04/12: bộ lái xe bỏ qua người chơi khác (xe đi xuyên được). **Chờ anh thử lại 2 người (Team Test).** **Chống hack:** quãng đường / thời gian tối thiểu, chặn tốc độ bất thường, giới hạn số đơn mỗi phút, khóa giao dịch | Vừa |

✅ **Xong khi:**
- Một người chơi mới mua được xe máy đầu tiên sau khoảng **20–25 phút**, chỉ bằng vòng ship.
- Giao đơn, nhận tiền, đổ xăng, bán xe cũ đều chạy đúng.
- 📱 Chơi mượt trên điện thoại.

## Giai đoạn 4 — Đời sống, giao thông & luật
| # | Việc | ⚖️ |
| --- | --- | --- |
| 4.1 | 🔄 (04/12, #124) Trời đổi theo giờ game (hoàng hôn cam, đêm tối vừa, **ngõ tối hơn**), dòng giờ + hệ số dưới bản đồ nhỏ; **852 đèn đường** (807 cột trên vỉa hè + 45 đèn tường trong ngõ, tự sáng 18:30–05:30, chỉ trong 150 m); **mưa** chung server ~1 trận / 48 phút, 3–5 phút, báo trước 30 giây, vệt mưa + tiếng mưa + mây, đơn lúc mưa ×1,25 (trần ×1,4); **đèn xe tự bật** (pha / hậu / phanh, xe đạp nhấp nháy, xe mình có đèn chiếu thật). Đã thử trong Studio. **Chờ anh thử (2 người, điện thoại).** **Ngày / đêm 24 phút**, đèn đường Neon, **mưa** (tiền công ×1,25) | Vừa |
| 4.2 | **Tắc đường (#125):** tắc lan ngược từ điểm nghẽn có nguyên nhân (🚦 giờ cao điểm, 🚚 xe tải đỗ bốc hàng, 🏫 tan trường), mưa +1 mức, xe máy NPC khối thô dừng đèn đỏ, 35 / 15 / 6 km/h × hệ số lách, đường tránh, bản đồ tô màu tắc, cộng bù thời gian. **Kèm "va chạm mềm" giữa xe người chơi (#123):** tự phanh khi sắp chạm xe / người khác, không húc được ai, bị chặn ~2 giây thì đi xuyên, chỗ hẹp luôn đi xuyên. 🔄 Đã làm 04/12, chờ thử | Lớn |
| 4.3 | **Sự cố giao thông** (#125, #126): 🚗 ô tô chết máy, 🛺 ba gác đổ hàng, 🔧 thủng lốp / tuột xích (bỏ va quẹt, bỏ xe máy chết máy), 🚧 đào đường và 🌳 cây đổ (**chặn hẳn 1 phố nhỏ**, phải đi vòng), 🌊 ngập khi mưa, 🧺 chợ họp sáng sớm quanh chợ Đồng Xuân; ghim bản đồ, chỉ đường tránh, **📻 Đài Giao thông Phố** (dòng chữ; giọng đọc ở 5.7). 🔄 Đã làm 04/12; 05/12 anh đã xem đủ 6 sự cố (ba gác có người bốc hàng, thủng lốp thành hàng vá xe vỉa hè) | Vừa |
| 4.4 | **Ngõ cụt** (#127): chỉ đường "dính" tối đa 1 lần mỗi 10 đơn (app tưởng có lối tắt cuối ngõ), tới 2/3 ngõ báo ⛔ và tìm đường khác, cộng bù 25–60 giây, đánh dấu vĩnh viễn (nét gạch đỏ + ⛔ trên bản đồ to), huy hiệu "Thổ địa phố cổ". ✅ Xong 05/12 (anh đã lái thử) | Nhỏ |
| 4.5 | **Thanh năng lượng** (#128): thanh ⚡ 0–100 (lái xe ~4 / phút, tắc ×1,2, leo cầu thang −1 / tầng; < 15 xe 85%, 0 xe 70%), **3 quán trà đá chém gió** (6 ghế nhựa, bà chủ + khách NPC cử động, camera nhìn ra phố, trà đá 3.000đ +25, + hướng dương 8.000đ +40 + tin đồn giao thông thật, **cụng ly "1, 2, 3, Dô!"**), ăn tại 23 quán (+30–60), túi 🎒 khăn lạnh / Sấm Sét (tăng tốc ×1,5). Kèm: nút E dùng chung + trạng thái nhỏ dưới ⚡ (#129), sạc xe không tự rút / dây sạc / nhãn % / tự rút sau 3 phút (#130). 🔄 Đã làm 05/12, anh đã thử ngồi quán; chờ thử luồng sạc mới + cụng ly 2 người | Vừa |
| 4.6 | ✅ (06/12, #131) Xong, anh đã thử: gán phòng (biển tên mọi người thấy, viền vàng chỉ mình thấy), tiền trọ 150.000đ / 60 phút chơi (kỳ đầu miễn, nhắn trước 20 phút, đóng ở quầy hoặc chuyển khoản trong 📱, ân hạn 20 phút, nợ tối đa 2 kỳ), về phòng ngủ 1 lần / kỳ ⚡ về 100, sạc qua đêm. **Tiền trọ** theo kỳ 60 phút (đóng ở quầy cô chủ trọ, đã tính tiền gửi xe #118), ngủ ở phòng trọ (sạc xe qua đêm). **Gán phòng (#119):** vào game nhận 1 trong 66 phòng còn trống, game nhớ phòng quen (còn trống thì được lại phòng cũ), cửa phòng mình có viền sáng + tên; không vào trong phòng, "Về phòng ngủ" là cảnh trước cửa (#86). Chưa có biến cố từ quê | Nhỏ |
| 4.7 | ✅ (07/12, #132, #133) Xong, anh đã thử: độ bền 1% / 1,5 km (đâm vật cố định / ô tô NPC −0,5%, thấp nhất 30%), thủng xăm ~15 km / lần (lết 10 km/h, đơn +2 phút), 3 hàng vá vỉa hè 20.000đ, tiệm sửa xe số 4 Trần Quang Khải (vá 30.000đ, sửa 0,5% giá / 1%), vá lưu động 40.000đ có thợ chạy xe tới thật (thiếu tiền thì miễn phí), Chú Tư bán 3 xe cũ 70% giá / bền 70% (biển "Chú Tư · mua bán xe cũ"). **Hàng vá xe vỉa hè**, độ bền xe, tiệm sửa xe | Nhỏ |
| 4.8 | 🔄 (07/12, #134) Đã làm: cửa hàng số 27 Hàng Bông; mũ bảo hiểm không hao mòn (tặng mũ trắng, 6 mũ màu 50.000đ / 150.000đ), **tự đội / tháo** (nút ⛑️, phím J; không đội thì mũ treo tay lái, lái xe máy chưa đội thì nhắc); túi giữ nhiệt 120.000đ / 30 đơn, dây chằng 20.000đ / 30 đơn (4 vạch), bộ đồ đi mưa 40.000đ / 10 trận (không có thì ⚡ tụt nhanh hơn 10%); nút 🎒 thành "Túi đồ" 3 tab (Dùng nhanh · Đồ shipper · Mũ); đèn cửa hàng; nhãn độ bền dời sang trái đồng hồ. **Chờ anh thử.** **Cửa hàng đồ shipper:** mũ bảo hiểm, túi giữ nhiệt, dây chằng, bộ đồ đi mưa | Nhỏ |
| 4.9 | 🔄 (08/12, #136) Đã làm: trung tâm sát hạch ở bãi xe Trần Nhật Duật; lệ phí 50.000đ (thi lại 1 phần 20.000đ); lý thuyết 10 câu / ~30 câu, đúng 8 là đạt, 2 câu điểm liệt; thực hành xe số của trung tâm, phải đội mũ, 4 bài (số 8, thẳng hẹp, quanh co, gồ ghề), 100 điểm, chạm vạch / chống chân / quá giờ −5, ra ngoài hình trượt, đạt từ 80; đạt → bằng A1, +50 EXP, huy hiệu, thẻ bằng trong 📱; cửa hàng xe + Chợ xe cũ kiểm tra bằng. Đã thử trong Studio. **Chờ anh thử.** **Bằng lái A1** ở trung tâm sát hạch (bài thi ngắn) | Vừa |
| 4.10 | 🔄 (11/12, #138) **Phần 1 đã làm:** đội tuần tra (1 đội / 5 người, tối đa 4, 2 xe máy đèn xoay, đồng phục cách điệu) chạy theo tuyến; chốt tạm 2–3 phút ở 15 điểm phố + 5 đầu ngõ (biển, cọc tiêu, CSGT vẫy gậy); mọi xe máy qua chốt bị tuýt → xe tự tấp sát lề, tự xuống xe → CSGT đi bộ tới (anh chốt 11/12) → kiểm tra mũ + bằng (xe 50 cc không cần bằng) → biên bản + Nộp phạt (không mũ 2%, không bằng 5%, chưa giữ xe; thiếu tiền thì trừ hết số đang có); đủ giấy tờ thì đơn được bù giờ; miễn 3 phút, 2 phút đầu, vùng an toàn. Chốt có va chạm (không đi xuyên); đã cất biển chốt nháp 1.7. Đã thử trong Studio. **Chờ anh thử.** **Phần 2 (#139, cài 11/12 từ gói anh gửi):** lỗi khi đang chạy (không mũ, vượt đèn đỏ theo đèn thật, ngược chiều, vỉa hè, quá tốc độ), máy bắn tốc độ ở chốt phố, mưa / đêm ít chốt ít đội, chấm 🚨 trên bản đồ nhỏ khi nhìn thấy đội. Đã tự thử phần chính. **Chờ anh xác nhận con số mới (xem #139) và thử.** **CSGT cơ bản:** đội tuần tra, chốt tạm, bắn tốc độ, kiểm tra mũ bảo hiểm và bằng lái, **phạt tiền**, luật công bằng (miễn kiểm tra 3 phút, vùng an toàn). **Chưa có tạm giữ xe**. Dùng dữ liệu tuyến / chốt / vùng an toàn ở `Shared/CSGTKhu1` (bước 1.7) | Lớn |

✅ **Xong khi:**
- Chơi trọn 1 ngày game (24 phút) có cao điểm, mưa, tắc và CSGT mà không bị bực.
- Thu nhập mỗi phút nằm trong khoảng ±15% so với bảng D5.

## Giai đoạn 5 — Nhân vật, nhiệm vụ & trang trí
| # | Việc | Ai | ⚖️ |
| --- | --- | --- | --- |
| 5.1 | ✅ **Xong 11/12 (#140):** `Shared/CauThoai` (mọi câu thoại), 5 file cũ trỏ về đó; anh duyệt toàn bộ mục 8 (Anh Bảy thợ sửa xe, Anh Mười shipper lâu năm, chủ quán trà đá xưng cô – cháu, câu mới, biểu tượng, Đài giữ 7 loại). Quán trà đá: cô chủ quán mời ngồi / chém gió khi uống trà, dáng cầm cốc mới. Sửa ô sạc trạm Xanh 1–2. **Tài liệu nhân vật & câu thoại** cho Bản 1.0: Anh Mười, Anh Bảy, bà chủ quán trà đá, Chú Tư (cửa hàng xe, chợ xe cũ), khách NPC, CSGT, Đài Giao thông Phố | E viết → Anh duyệt | Vừa |
| 5.2 | 🔄 **Đã cài 13/12; D1–D7 anh chốt 14/12 giữ mặc định (#142). Chờ anh thử trọn phần hướng dẫn.** **Câu chuyện mở đầu "Ngày đầu đi ship"** (hướng dẫn 3–5 phút): lên Hà Nội, Anh Mười dạy nhận đơn, đổ xăng, ngồi trà đá | E | Vừa |
| 5.3 | 🔄 **Đã cài 14/12 (#143), đã tự thử trong Studio; D1–D10 anh chốt 14/12 giữ mặc định. Chờ anh thử.** **Nhiệm vụ ngày / tuần** + **điểm Chăm Chỉ** + **Hộp Quà Chăm Chỉ** (xe nhiệm vụ cấp 1–3) + huy hiệu + **Sổ tay shipper** (40 trang) | E | Vừa |
| 5.0 | **Cài Blender + connector, Tripo, Roblox Blender plugin** (Phần 2 của hướng dẫn cài đặt) | Anh | Nhỏ |
| 5.4 | **Mô hình 19 xe:** anh tạo hình bằng Tripo → e sửa trong Blender (tách bánh xe, ≤ 3.000 tam giác) → đưa lên Studio | Anh + e | Lớn |
| 5.5 | 🔄 **Đã cài 14/12 (#144), đã tự thử trong Studio + chỉnh 4 hình xấu. Chờ anh thử + chốt D1–D9.** **25 mô hình hàng dùng chung** (e dựng bằng Part) + **icon 40 món** | E | Vừa |
| 5.6 | **Nhà ống:** 8–10 mẫu dựng sẵn, **công cụ tự thay vào từng khối thô theo mã nhà** (#55), **hiển thị giản lược khi ở xa**. **30–50 nhà vào được** (cửa hàng, quán, tập thể, văn phòng) có mẫu nội thất riêng (#54). Thêm biển hiệu, dây điện, cột điện; ngõ tối có xe dựng.<br>• **Chợ Đồng Xuân** (#56): mô hình riêng thay khối thô mã −1, vào được, có gian hàng, lối đi, cầu thang lên tầng, trang trí; gian hàng dùng vài mẫu sạp nhân bản cho nhẹ máy.<br>• **Trung tâm sát hạch A1** và **Chợ xe cũ**: mô hình riêng đặt trong bãi (mái che khu chờ / dãy xe bày bán, quầy, sân thi vòng số 8 có vạch và cọc mốc); mái che chừa trống sân thi để camera xe không bị khuất.<br>• Công cụ dựng bản đồ dùng mô hình riêng thay khối thô nếu có, để dựng lại bản đồ không mất | E (anh duyệt) | Lớn |
| 5.7 | **Âm thanh phố phường:** tiếng rao, còi, pô xe, chuông đơn, tiếng mưa, Đài Giao thông Phố | E chọn từ Pixabay / Freesound, anh duyệt | Nhỏ |
| 5.8 | **Xe NPC trang trí** (khoảng 25 xe trên điện thoại), người đi đường, hàng rong | E | Vừa |
| 5.9 | **Khung chụp ảnh check-in** ở Hồ Gươm, phố cổ, cầu trú mưa | E | Nhỏ |
| 5.10 | Di tích (Tháp Rùa, Đền Ngọc Sơn…) **chỉ làm cảnh nhìn từ xa** | E | Nhỏ |

✅ **Xong khi:**
- Người chưa từng chơi làm xong hướng dẫn mà không cần ai chỉ.
- Phố nhìn ra Hà Nội.
- 📱 Bộ nhớ dưới 1 GB, FPS từ 30 trở lên.

## Giai đoạn 6 — Giao diện, xã hội, tối ưu & chơi thử
| # | Việc | ⚖️ |
| --- | --- | --- |
| 6.1 | **Hoàn thiện giao diện** theo bản mẫu canvas: màn chờ, đơn nổ, đang giao, biên nhận, bản đồ, thu nhập, màn hình lái | Lớn |
| 6.2 | **Cài đặt:** Hiệu ứng (Thấp / Vừa / Cao), đổi bên tay, cỡ nút, Ga giới hạn, góc nhìn, tắt tự đổi góc trong ngõ, âm lượng | Nhỏ |
| 6.3 | **Bảng xếp hạng** + **"Shipper của tuần"** (theo sao khách chấm) | Nhỏ |
| 6.4 | **AnalyticsService:** hoàn thành hướng dẫn, độ dài phiên chơi, thu nhập mỗi phút theo xe, thời gian lên cấp, tỉ lệ bom hàng | Vừa |
| 6.5 | 📱 **Tối ưu:** test 15–20 người, 3–4 đội CSGT, ban đêm, giờ tắc, trời mưa. Đo bằng MicroProfiler và F9 | Vừa |
| 6.6 | **Chơi thử vòng 1:** Friends Only, 3–5 người. Sửa lỗi | Vừa |
| 6.7 | **Chơi thử vòng 2:** 15–20 người. **Cân bằng lại giá xe và tiền công** theo số liệu thật | Vừa |

✅ **Xong khi:**
- Không còn lỗi kẹt xe hay mất tiền.
- Người chơi thử chơi trung bình **từ 20 phút trở lên** mỗi phiên.

## Giai đoạn 7 — Đồ Robux & ra mắt
| # | Việc | ⚖️ |
| --- | --- | --- |
| 7.1 | **Đồ Robux mua thẳng:** giao diện Sinh viên, Giám đốc vỡ nợ, 4 giao diện Đỉnh Nóc; Xe VIP; 4 xe Kịch Trần (**chạy theo cấp**); 4 sơn hiếm; **biển số đẹp & khung biển** | Vừa |
| 7.2 | Gói tiền mặt (nếu bán): `ProcessReceipt` không cộng trùng. **Không hiện gói Robux** khi người chơi đang gặp khó khăn | Nhỏ |
| 7.3 | **Điền thật Questionnaire**, rà **checklist mục F** (không thuốc lá, rượu bia, thương hiệu thật…), ghi công OpenStreetMap trong Credits | Nhỏ |
| 7.4 | **Chuẩn bị ra mắt:** tên game, mô tả tiếng Việt, icon, ảnh bìa, video ngắn (quay cảnh phố cổ, trà đá, đơn bom hài) | Vừa |
| 7.5 | **Sự kiện tuần đầu ra mắt:** "Tuần lễ Khai trương". Thưởng huy hiệu "Shipper đời đầu" cho người chơi tuần đầu, nhiệm vụ đặc biệt | Nhỏ |
| 7.6 | **Ra mắt:** Public, theo dõi lỗi và số liệu mỗi ngày trong 2 tuần đầu | — |

✅ **Xong khi:** game Public, nhãn Mild, không có lỗi nghiêm trọng trong 48 giờ đầu.

---

# PHẦN B — CÁC BẢN CẬP NHẬT

> **Công thức giữ chân người chơi:** mỗi bản cập nhật có **1 tính năng chính lớn**, **1 sự kiện**, **món hàng / đồ mới** và **trang mới trong Sổ tay**.
> - Trong game có bảng **"Sắp có"** ở cửa hàng xe để người chơi chờ đợi.
> - Ra bản cập nhật **đều đặn** (gợi ý mỗi 3–5 tuần), tốt hơn để lâu rồi ra một lần thật to.

## Bản 1.1 — "Ship cùng hội bạn" (khoảng 3–4 tuần sau ra mắt)
| Thứ tự | Việc |
| --- | --- |
| 1 | **Sửa lỗi và cân bằng** theo số liệu 2 tuần đầu: giá xe, tiền công, tần suất bom hàng, ngõ cụt |
| 2 | ⭐ **Đơn đội:** mâm cỗ, chuyển nhà trọ, 50 cốc trà chanh… 2–3 người cùng nhận, mỗi người chở một phần, giao đủ thì cả đội được thưởng thêm |
| 3 | **Ô "?" (Túi mù Shipper)**, sau khi anh chốt tỉ lệ và bảo hiểm: công bố tỉ lệ, PolicyService, không trùng, tối đa 10 túi / ngày |
| 4 | **Thêm 10 món** (lên 50 món) và thêm sự kiện giao thông |
| 5 | Sự kiện **"Tuần lễ Trà Sữa"**: đơn trà sữa có thưởng thêm, huy hiệu riêng |

## Bản 1.2 — "Lên đời" (khoảng 4–6 tuần sau bản 1.1)
| Thứ tự | Việc |
| --- | --- |
| 1 | ⭐ **Cấp xe 4–5:** 10 xe (xe ga cao cấp, PKL), **bằng A**. Mở **hàng cao cấp** và **hàng hỏa tốc** |
| 2 | **Đủ 126 món** (100 món + 15 món đặc sản phố #58 + 11 món trường học, bệnh viện, siêu thị #59), đủ trang Sổ tay, huy hiệu "Shipper vạn năng" |
| 3 | ⭐ **Tiệm Ship của bạn** (phần Tycoon): căn "Mặt bằng cho thuê" ở bản 1.0 giờ mở cửa |
|   | • Mua mặt bằng, sửa sang thành tiệm |
|   | • Thuê shipper NPC chạy đơn hộ |
|   | • Nâng cấp tiệm: thêm NPC, đơn giá trị hơn, biển hiệu đẹp hơn |
|   | • Thu nhập **chỉ tính khi online**, có trần mỗi giờ |
|   | • **Chỉ mua bằng tiền game** |
| 4 | **Xe nhiệm vụ** cấp 4–5 trong Hộp Quà Chăm Chỉ |
| 5 | Sự kiện **"Đua đơn hỏa tốc"**: bảng xếp hạng tuần cho đơn hỏa tốc |

## Bản 1.3 — "Đời shipper" (khoảng 4–6 tuần sau bản 1.2)
| Thứ tự | Việc |
| --- | --- |
| 1 | ⭐ **Tiệm cầm đồ & biến cố từ quê:** cầm giấy tờ xe, lãi, chuộc; tin nhắn bố mẹ; điểm Hiếu thảo |
| 2 | **CSGT đầy đủ:** kiểm tra giấy tờ, **tạm giữ xe**, Bãi giữ xe. Khi đặt Tiệm cầm đồ, Bãi giữ xe, Rạp phim trên bản đồ thì **thêm vùng an toàn** cho các điểm này vào `Shared/CSGTKhu1` |
| 3 | **Bạn thân NPC:** điểm tình bạn, cho mượn tiền, cửa hàng quà |
| 4 | **Rạp chiếu phim** (đi cùng hội bạn) và **quán ốc vỉa hè** (cụng ly "1, 2, 3, Dô!") |
| 5 | Bộ sưu tập giao diện **Phố Phường** (mua thẳng) |

## Bản 1.4 — "Bốn mùa Hà Nội" (canh ra **trước Tết khoảng 2 tuần**)
| Thứ tự | Việc |
| --- | --- |
| 1 | ⭐ **Sự kiện Tết:** trang trí phố, món hàng Tết (bánh chưng, cây quất, cành đào…), xe Lam Ba Bánh (30 tem), xe theo mùa Lộc Phát Đầy Xe, giao diện Shipper Tết, Ông Đồ |
| 2 | **Thời tiết theo mùa:** hè nắng gắt, đông rét. Khung lịch làm sẵn cho Trung thu, hè, đông |
| 3 | **Hội shipper:** lập hội, mục tiêu tuần chung, bảng xếp hạng hội. Tên hội phải qua bộ lọc chữ của Roblox |
| 4 | Ký gửi bán xe ở Chợ xe cũ, rửa xe |

*Các sự kiện mùa sau (Trung thu, hè, đông) dùng lại khung này, mỗi năm quay lại theo ngày thật.*

## Bản 2.0 — "Khu 2: Cầu Giấy"
| Thứ tự | Việc |
| --- | --- |
| 1 | ⭐ **Bản đồ Khu 2** đúng tỉ lệ thật, nối với Khu 1 bằng **đường liên khu rút gọn** |
| 2 | **Đơn liên khu** (đã có trong công thức tiền công) |
| 3 | Địa điểm mới: văn phòng, nhà tập thể nhiều tầng, chợ mới |
| 4 | Món hàng và giao diện mới theo khu |

## Để sau (chưa xếp lịch)
- Làm thêm ở quán / công trường.
- Chở khách (xe ôm).
- Du lịch, từ thiện.
- Mini-game hội chợ (không đặt cược).
- Bơi ở hồ Tây.

---

## PHẦN C — BẢNG THEO DÕI NHANH
| Bản | Tính năng chính | Mục tiêu giữ chân người chơi |
| --- | --- | --- |
| **1.0** | Khu 1, vòng ship, 19 xe, 40 món, tắc đường, CSGT cơ bản | Có xe máy sau 20–25 phút, phố cổ thật, hài hước |
| **1.1** | Đơn đội, ô "?" | Rủ bạn bè cùng chơi |
| **1.2** | Cấp 4–5, đủ 100 món, **Tiệm Ship** | Mục tiêu dài hạn cho người chơi lâu năm |
| **1.3** | Cầm đồ, biến cố, rạp phim, bạn thân | Chiều sâu câu chuyện "đời shipper" |
| **1.4** | Tết, thời tiết mùa, hội shipper | Sự kiện theo ngày thật, quay lại mỗi năm |
| **2.0** | Khu 2 Cầu Giấy | Thế giới rộng hơn, đơn liên khu |
