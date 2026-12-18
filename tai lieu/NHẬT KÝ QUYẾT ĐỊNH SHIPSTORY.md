# NHẬT KÝ QUYẾT ĐỊNH & MỤC LỤC TÀI LIỆU — SHIPSTORY

> Đọc file này trước tiên để biết tài liệu nào là bản chuẩn, đã chốt những gì và còn gì chờ quyết định.
> Cập nhật lần cuối: 07/12/2026, 14:40.

---

## 1. Mục lục tài liệu (bản chuẩn)
- **"KẾ HOẠCH LÀM GAME THEO TỪNG BẢN.md"**: thứ tự việc cần làm cho Bản 1.0 và các bản cập nhật (20/11).
| Tài liệu | Nội dung | Ghi chú |
| --- | --- | --- |
| **LỘ TRÌNH SHIPSTORY v2.md** | Lộ trình 8 giai đoạn, đơn vị & thời gian, bảng thay thế nội dung, kinh tế (giá xe mới 20/11), Gara & Chợ xe cũ, Biến cố & Cầm đồ, CSGT, tiền công, Rạp phim, Giao diện (D7, có túi mù), Bom hàng & Tắc đường (D8), Robux, chống hack, checklist | **Bản chuẩn chính** |
| **LỐI CHƠI v2.md** | Ý tưởng gốc đã đổi sang phương án an toàn, kèm 11 nguyên tắc khi thêm ý mới (Mild, Robux chỉ để làm đẹp, quy định riêng của Việt Nam) | ✅ Đã đồng bộ ngày 20/11 |
| **TÍNH NĂNG RẠP CHIẾU PHIM.md** | Đi xem phim | |
| **TÍNH NĂNG TẮC ĐƯỜNG.md** | Tắc đường | ✅ Đã đồng bộ ngày 20/11: tiến trình mới, hệ số lách theo từng mẫu xe, bỏ tin đồn CSGT |
| **TÍNH NĂNG BOM HÀNG.md** | Bom hàng | |
| **TÍNH NĂNG 100 MÓN HÀNG SHIP.md** | 100 món, đặc tính, độ hiếm, món theo mùa, hàng sống, thưởng món đặc biệt | ✅ Đã chốt 20/11 |
| **BẢNG GIÁ & PHƯƠNG ÁN SHIP 100 MÓN.md** | Nơi lấy, nơi giao, quãng đường, tiền công từng món | ✅ Đã chốt 20/11 |
| **TÍNH NĂNG DANH SÁCH XE.md** | 35 xe chia 5 cấp, giá tăng dần, bằng lái, tiến trình | ✅ Đã chốt 20/11 |
| **BẢNG GIÁ XE CHI TIẾT.md** | Khung giá từng phân khúc (không chồng nhau), giá từng xe so với xe gốc, thu nhập ròng mỗi phút, thời gian cày, giá bán lại, tiền cầm giấy tờ, tiền phạt, lý do định giá | 🆕 20/11. Dùng giá đã chốt ở #27, kiểm chứng khớp |
| **TÍNH NĂNG CỬA HÀNG ĐẶC BIỆT & TÚI MÙ ROBUX.md** | Túi mù Shipper (ô "?" mua bằng Robux), 6 giao diện Đỉnh Nóc (có Sinh viên, Giám đốc vỡ nợ), 2 giao diện mùa, 4 xe Kịch Trần, gói nâng cấp, luật "xe đặc biệt chạy theo cấp" | 🟡 Đã chốt một phần 20/11, còn chờ 4 câu (mục 8) |
| **TÍNH NĂNG ĐẶC SẢN PHỐ.md** | 15 món đặc sản gắn đúng phố (#101–#115), món cũ gắn phố, khoảng 20 điểm lấy hàng mới, huy hiệu "Sành ăn phố cổ", "Thuộc 36 phố phường" | 🆕 22/11 (#58). Bổ sung cho 2 tài liệu 100 món, tổng 115 món |
| **TÍNH NĂNG TRƯỜNG HỌC, BỆNH VIỆN & SIÊU THỊ.md** | 8 trường, 2 bệnh viện (giao ở cổng), 5 siêu thị, 5 cửa hàng 24h đặt đúng chỗ thật, tên tự đặt; 11 món mới (#116–#126) | 🆕 22/11 (#59). Tổng 126 món |
| **DANH SÁCH 40 MÓN BẢN 1.0.md** | 40 món của Bản 1.0 (21 đồ ăn, 12 tạp hóa, 7 hàng giá trị), điểm lấy hàng, giờ bán, nơi giao | ✅ Đã duyệt 27/11 (#93); dữ liệu trong game ở `Shared/MonHang` |
| **KỊCH BẢN THU GIỌNG CHỈ ĐƯỜNG.md** | Kịch bản thu giọng người thật (dự phòng; hiện dùng giọng máy theo #89) | 27/11 (#88) |
| **LƯU Ý KỸ THUẬT ROBLOX v2.md** | Kỹ thuật, tài nguyên, plugin, bảo mật | |
| WEDPLUGIN ROBLOX.xlsx | Bảng plugin gốc | File tải lên, Claude không sửa được |
| *(đã xóa)* Các file .docx cũ, ROBLOXCODE.txt | | Đã thay bằng các bản v2. ROBLOXCODE.txt xóa vì lý do bảo mật |
| *(trong kho code)* `CongCu/BanDo/` | Bộ script Python dựng bản đồ Khu 1 (đường, vỉa hè, bó vỉa, nhà, biển số) + file bản đồ gốc + công cụ kiểm tra; cách dùng ở `README.md` | 🆕 22/11. Lỗi mặt đường sửa trong script này rồi dựng lại, không chỉnh tay trong Studio |

---

## 2. Các quyết định đã chốt
### Ngày 18/11/2026
1. **Bảo mật:** đã xóa ROBLOXCODE.txt. ✅ Chủ dự án đã đổi mật khẩu và hoàn tất các việc bảo mật tài khoản (xác nhận 20/11).
2. **Nhãn nội dung mục tiêu:** ~~Mild / Moderate~~ → **chỉ Mild** (đổi ngày 20/11, xem #31).
3. **Thuốc lào:** đổi thành Quán trà đá chém gió. Gỡ hiệu ứng điếu cày.
4. **Bia:** đổi thành nước tăng lực, quán ốc vỉa hè, cụng ly trà chanh.
5. **Tôm cua cá:** đổi thành trò hội chợ không đặt cược. **Hộp Quà Chăm Chỉ** (ba gác, xe lôi, Hoài Cổ Bạch Bạch, scooter) mở bằng điểm nhiệm vụ, miễn phí.
6. **Thương hiệu thật:** đổi thành tên tự đặt.
7. **Gara & Chợ xe cũ:**
   - Giá bán = 60% × độ bền.
   - Có mặc cả.
   - Thu mua tận nơi được 80%.
   - Ký gửi được +15%.
8. **Biến cố đời sống:** tiền trọ 150.000đ mỗi 60 phút chơi; có tin nhắn từ quê.
9. **Cầm giấy tờ xe:**
   - Nhận 40% giá xe.
   - Phí 10%, lãi 5% mỗi 20 phút.
   - Hạn chuộc 60 phút + 20 phút ân hạn.
10. **CSGT tuần tra lưu động:** lập chốt tạm, bắn tốc độ, không rượt đuổi.
11. **Tiền công:** 7.500đ + 32.000đ/km, nhân các hệ số.
12. **Đơn vị:** 1 stud = 0,28 m; hiển thị theo km / km/h.
13. **Hai đồng hồ:**
    - Đồng hồ thế giới: 24 phút thực = 1 ngày.
    - Đồng hồ cá nhân: chỉ chạy khi online.
14. **Không có người yêu / hẹn hò**, thay bằng bạn thân và gia đình.
15. **Rạp phim:** vé 60.000đ, chỉ có 1 phòng chiếu chung.
16. **Gói Robux:**
    - Không hiện khi người chơi đang gặp khó khăn.
    - Không bán thứ giúp né CSGT, chống bom hàng hay né tắc đường.
17. **Giai đoạn thảo luận:** chưa viết code cho tới khi được yêu cầu.
18. **Bỏ A10, A7.**
19. **Dầu gió đổi thành Khăn lạnh.**
20. **Giao diện Robux:**
    - Sinh viên 79 R$, Giám đốc vỡ nợ 149 R$, Combo 199 R$.
    - Chỉ thay ngoại hình.
    - *Đã đổi ngày 20/11 theo #29: hai giao diện này có thêm trong Túi mù Shipper và vẫn mua thẳng được.*
21. **Gamepass:**
    - Xe VIP 399 R$.
    - ~~Bình xăng lớn, Túi giữ nhiệt lớn, x2 tiền công~~: đã bỏ ngày 20/11, xem #31.
22. **"Lên đời xe"** = chơi để dành đủ tiền tự mua xe.
23. **Tắc đường:** 4 mức tắc; xe nhỏ lách giỏi hơn; mưa thì tắc thêm 1 mức.
24. **Giờ cao điểm:** hệ số ×1,2.
25. **Bom hàng:**
    - Đơn COD được +5% tiền công.
    - Tỉ lệ bom trung bình khoảng 4%.
    - Có gọi lại cứu đơn.
    - Bị bom vẫn nhận 30%.

### Ngày 19/11/2026
26. **100 món hàng:** giữ hàng sống; món theo mùa chạy theo ngày thật.

### Ngày 20/11/2026
27. **Danh sách xe & giá mới:**
    - Có 35 xe.
    - Giá xe gốc theo cấp: 250.000đ / 1,2 tr / 4,5 tr / 15 tr.
    - Thời gian lên đời: xe máy đầu tiên khoảng 22 phút → PKL khoảng 6,6–6,8 giờ.
    - Bằng lái:
      - Xe 50 cc không cần bằng.
      - Cấp 2–4 cần bằng A1.
      - PKL cần bằng A.
28. **100 món & bảng giá ship:**
    - Đặc tính hàng: +5% / −15%.
    - Thưởng món đặc biệt:
      - Món hiếm +20%.
      - Món theo mùa +10%.
      - Hàng sống +10%.
      - Không cộng dồn.
    - Giữ đủ 100 món. Thu nhập tăng khoảng +2–3%.
29. **Túi mù Shipper (Robux):**
    - "Túi mù" là **các ô vật phẩm bí ẩn "?" trong cửa hàng, mua bằng Robux**. Đây không phải Hộp Quà Chăm Chỉ.
    - **Sinh viên và Giám đốc vỡ nợ được cho vào túi mù**, cùng 4 giao diện mới và 4 xe Kịch Trần.
    - **Vẫn bán thẳng** mọi món, theo khuyến nghị bán trực tiếp của Roblox.
    - Bắt buộc:
      - Công bố tỉ lệ trước khi mua.
      - Dùng PolicyService.
      - Cấm trao đổi.
    - Không ra trùng, có bộ đếm đảm bảo.

30. **Rà soát tuân thủ Roblox và Việt Nam, bỏ hoặc sửa những chỗ vi phạm:**
    - ❌ **Bỏ tin đồn vị trí chốt CSGT** ở quán trà đá. Ở Việt Nam, "báo chốt" là chủ đề nhạy cảm. Không dùng câu chữ "né CSGT" trong UI.
    - **CSGT:**
      - Dùng đồng phục cách điệu; không dùng quân hiệu, cấp hiệu, phù hiệu, biển hiệu thật.
      - Không chế giễu, không hối lộ / "làm luật", không bạo lực.
      - Không trích dẫn điều luật hay mức phạt thật.
    - ❌ **Bỏ tem quốc kỳ.** Không dùng biểu tượng quốc gia làm đồ trang trí. Nếu có bản đồ Việt Nam thì phải đầy đủ Hoàng Sa, Trường Sa.
    - 🔁 **Đổi tên "Siêu Nhân Áo Mưa" thành "Siêu Nhân Ngày Mưa"**, vì "áo mưa" có nghĩa lóng nhạy cảm.
    - 🔁 **Sửa câu thoại món #60:** bỏ "giấu mẹ". Không có câu nào khuyến khích trẻ em giấu bố mẹ.
    - **Túi mù:** công bố cả **bộ đếm bảo hiểm** cùng bảng tỉ lệ. Đúng Nghị định 147/2024: không mua bán vật phẩm giữa người chơi, không quy đổi ra tiền thật, không khuyến mãi bằng hiện vật thật.
    - Không có hình ảnh lá bài; không có nội dung chính trị, tôn giáo, mê tín.
    - 🆕 **Bộ sưu tập giao diện "Phố Phường"** (chỉ mua thẳng, 79–149 R$), gồm 12 giao diện: Bộ Đồ Bộ Hoa, Cô Hàng Xôi, Ông Chú Tập Thể Dục, Chú Xe Ôm, Thợ Sửa Xe, Dân Văn Phòng, Bà Nội Trợ Săn Sale, Gymer Vỉa Hè, Ca Sĩ Loa Kẹo Kéo, Ông Đồ Ngày Tết, Shipper Mưa Phùn, Tân Sinh Viên Lạc Đường. Bán kèm 2 combo. *(Danh sách giao diện còn chờ chủ dự án duyệt.)*

31. **Nhãn mục tiêu chỉ Mild & bỏ 3 Gamepass "trả tiền để thắng":**
    - **Nhãn mục tiêu: chỉ Mild.** Nhãn này giúp game hiện cho cả Roblox Kids (5–8 tuổi) và Roblox Select (9–15 tuổi).
    - **Mild cho phép:** hài hước thô nhẹ.
    - **Không được có:** yêu đương, rượu bia, nội dung cờ bạc, ngôn ngữ mạnh, không gian riêng tư, game lấy "khu giao lưu" làm chính.
    - **Bỏ hẳn** 3 Gamepass: Bình xăng lớn, Túi giữ nhiệt lớn (nhận 2 đơn), x2 tiền công.
    - **Robux chỉ dùng để mua đồ làm đẹp:** giao diện, xe đặc biệt chạy theo cấp, túi mù, các gói, Xe VIP.
    - ✅ **Hướng dẫn Project** đã được chủ dự án thay bản mới ngày 20/11 (nhãn Mild, quy định riêng Việt Nam, Rojo, ngân sách hiệu năng).

32. **Xe VIP và mọi xe mở từ ô "?" (Túi mù Shipper) đều chạy theo cấp:**
    - Xe không có chỉ số riêng. Nó tự lấy tốc độ và loại hàng của **xe tốt nhất mà người chơi đã tự mua bằng tiền game**.
    - Ví dụ: người chơi mới có xe đạp thì Xe VIP chạy như xe đạp; khi đã mua PKL thì Xe VIP chạy như Ngầu Lòi.
    - Người chơi vẫn phải **lên cấp dần dần**. Robux chỉ mua được vẻ ngoài.

33. **Đổi tên các bậc độ hiếm của Túi mù Shipper** cho gần gũi, hiện đại, vui hơn:
    - Thường → 🟢 **Bình Dân**
    - Hiếm → 🔵 **Xịn Xò**
    - Sử thi → 🟣 **Đỉnh Nóc**
    - Huyền thoại → 🟡 **Kịch Trần**
    - Ghép lại đọc thành câu *"Bình dân → Xịn xò → Đỉnh nóc → Kịch trần"*.
    - Không dùng các từ ám chỉ cờ bạc như "nổ hũ", "jackpot".

34. **Đổi toàn bộ tên xe sang kiểu GenZ, hài hước, dễ thành trend** (bỏ các tên con vật):
    - Ví dụ: Chiến Mã Của Bố (xe đạp gốc), Lì Đòn (xe số gốc), Cốp Vô Cực (xe ga gốc), Sếp Ơi (xe ga cao cấp gốc), Ngầu Lòi (PKL gốc), Tới Công Chuyện, Thả Xích, Im Re Xanh…
    - Bảng đổi tên đầy đủ ở "TÍNH NĂNG DANH SÁCH XE.md", mục 4.
    - Tên xe lưu bằng mã; tên hiển thị để trong LocalizationTable để sau này dễ đổi.
    - Có câu khoe xe và khung ảnh check-in để người chơi chụp màn hình chia sẻ. Không có link ra ngoài Roblox.

35. **Xe nhiệm vụ & phân biệt 2 loại hộp:**
    - 6 xe nhiệm vụ / sự kiện (xe ba gác, xe lôi, Hoài Cổ Bạch Bạch, scooter, Đi Đâu Cũng Tới, Xe Lam) **không mua bằng tiền**. Người chơi nhận bằng:
      - Điểm Chăm Chỉ: nhiệm vụ ngày 10 điểm, tuần 40 điểm, cột mốc 50 điểm; khoảng 330 điểm mỗi tuần.
      - Chuỗi nhiệm vụ "Phượt".
      - Sự kiện Tết (30 Tem Tết).
    - **"Túi mù Nhiệm vụ" đổi tên thành 🎁 Hộp Quà Chăm Chỉ**: 100 điểm mở 1 hộp, miễn phí, không ra trùng.
    - **Ô "?" chỉ dùng cho Túi mù Shipper mua bằng Robux.** Hai loại hộp có biểu tượng và màu khác nhau để không bị nhầm.
    - **Luật đủ cấp:** xe nhiệm vụ chỉ chạy được khi người chơi đã tự mua xe ở cấp tương đương.

36. **Đổi tên 2 xe Robux:**
    - "Lấp Lánh Đêm" đổi thành **💡 Sáng Nhất Phố**: xe điện viền LED đổi màu, đèn pha hình mặt cười.
    - "Cá Chép Lên Đời" đổi thành **🧋 Trà Sữa Full Topping**: sơn màu trà sữa, khói pô ra bong bóng trân châu, còi kêu "sụp sụp".
    - Giữ nguyên quy tắc: ô "?" và mua thẳng có **cùng 4 xe**, ô "?" không có xe riêng. Xe VIP chỉ bán thẳng.

37. **Làm ô "?" hấp dẫn hơn (làm cả 2 hướng):**
    - **Bộ sơn hiếm (4 màu):** Cầu Vồng Sau Mưa, Dải Ngân Hà, Gốm Bát Tràng, Kim Tuyến Lấp Lánh.
      - Dùng được cho mọi xe.
      - Có trong ô "?" ở bậc Đỉnh Nóc, và **vẫn mua thẳng được 149 R$**.
    - **Xe theo mùa (4 xe):** Lộc Phát Đầy Xe (Tết), Dưa Hấu Mát Rượi (hè), Rước Đèn Ông Sao (Trung thu), Chăn Bông Di Động (đông).
      - Mỗi xe chỉ có trong mùa của nó, tính theo ngày thật, và năm sau quay lại.
      - Có trong ô "?" ở bậc Kịch Trần, và mua thẳng được 499 R$.
      - Xe chạy theo cấp.
      - Không đếm ngược, không giục mua.
    - **Tỉ lệ ô "?" mới (đề xuất):** Bình Dân 60% / Xịn Xò 27% / Đỉnh Nóc 11% / Kịch Trần 2%.

38. **Ngân sách hiệu năng & công cụ làm mô hình** (ghi ở "LƯU Ý KỸ THUẬT ROBLOX v2.md", mục 2 và 5b):
    - **Giới hạn số tam giác:**
      - Xe đạp ≤ 1.500.
      - Xe máy ≤ 3.000, tối đa 10 khối.
      - Món hàng ≤ 500.
    - **Texture:** xe 512 px, món hàng 256 px.
    - **Đèn:** dùng Neon, không gắn đèn thật lên xe.
    - **Hiệu ứng hạt:** tối đa 1 bộ mỗi xe, chỉ bật khi ở gần dưới 60 m.
    - **Toàn cảnh:** dưới 300.000 tam giác, bộ nhớ dưới 1 GB, FPS từ 30 trở lên.
    - **Quy trình làm mô hình:** AI trong Studio (Mesh Generation, Texture Generator) để làm nháp → Tripo / Meshy để làm xe và con vật → **Blender bắt buộc chỉnh lại** → nhập vào Studio.

39. **Cách làm đồ đã chốt** (chi tiết ở "LƯU Ý KỸ THUẬT ROBLOX v2.md", mục 2.0). Làm tất cả trong app Claude Desktop.
    - **Món hàng thường:** e dựng bằng Part.
    - **Xe, con vật:** Tripo → e sửa trong Blender → đẩy lên Studio.
    - **Icon:** e vẽ.
    - **Code:** e viết → ~~Rojo~~ **Script Sync** (đổi theo #50), có GitHub sao lưu.
    - **Anh:** test trên điện thoại rồi Publish.

40. **Công trình phụ trợ cho xe & hàng** (chi tiết ở LỘ TRÌNH, Giai đoạn 1 và 3, bảng chi phí):
    - **Ổ sạc ở gara nhà trọ:** giá bằng một nửa trạm sạc, nhưng sạc chậm.
    - **Hàng vá xe vỉa hè:** vá xăm 20.000đ.
    - **Cửa hàng đồ shipper** (chỉ bán bằng tiền game):
      - Mũ bảo hiểm 50.000đ / 150.000đ.
      - Túi giữ nhiệt 120.000đ: hàng 🔥 / 🧊 trễ tới 20% vẫn được +5%.
      - Dây chằng 20.000đ: hàng 💥 có 4 vạch an toàn.
      - Bộ đồ đi mưa 40.000đ. Khi trời mưa, không mặc thì năng lượng tụt nhanh hơn 10%.
      - Mỗi món dùng được khoảng 30 lần.
    - **Tiệm rửa xe** 15.000đ: xe bẩn chỉ đổi hình ảnh, không ảnh hưởng chỉ số.
    - **Điểm trú mưa gầm cầu vượt** và **Gốc cây chờ đơn:** không gian chung.
    - **Không làm:** hiệu thuốc, ATM / ngân hàng, tên hay logo hãng xăng / trạm sạc thật.
    - Mọi giá trị trên đều chờ playtest.
41. **Bản đồ Khu 1 – Hồ Gươm & Phố cổ** (chi tiết ở LỘ TRÌNH, mục A2.5 và Giai đoạn 1):
    - **Đúng tỉ lệ thật (1:1)**, dựng theo dữ liệu OpenStreetMap. Thay cho quyết định cũ "thu nhỏ cả bản đồ 1/4".
    - **Ranh giới:** Bắc Chợ Đồng Xuân, Nam Tràng Tiền – Hàng Khay, Tây Phùng Hưng – Hàng Bông, Đông Trần Quang Khải. Rộng khoảng 1 × 1,6 km.
    - **Đường:** khoảng 40 phố chính và 25–35 ngõ / đường nhỏ.
    - **Ngõ cụt:**
      - Có 4–6 ngõ, sâu tối đa 60 m, cuối ngõ có chỗ quay đầu.
      - Chỉ đường dẫn nhầm vào ngõ cụt tối đa 1 lần mỗi 10 đơn. Không áp dụng với người mới, đơn gấp, hàng sống.
      - Bị dẫn nhầm thì được cộng bù thời gian. Ngõ đã vào một lần thì được đánh dấu vĩnh viễn.
      - Có huy hiệu "Thổ địa phố cổ".
    - **Ghi công OpenStreetMap** trong Credits.
    - **Di tích chỉ làm cảnh**, không làm điểm giao hàng.
    - Khu sau nối bằng đường liên khu rút gọn.
42. **App nhận đơn "Ship Phố"** (chi tiết ở LỘ TRÌNH, Giai đoạn 3; bản mẫu 7 màn hình ở canvas "ShipStory – Giao diện app Ship Phố"):
    - **Đơn nổ từng đơn**, có 15 giây để nhận, bỏ qua không bị phạt. "Chợ đơn" là tab phụ.
    - **Không có mũi tên 3D**, vị trí chỉ hiện trên bản đồ (trừ 5 đơn đầu cho người mới).
    - Tìm đường bằng bản đồ nhỏ, giọng đọc, biển tên phố và biển số nhà.
    - Biên nhận ghi từng dòng tiền công. Tiền thu hộ ghi riêng, không vào ví.
43. **Cách điều khiển xe** (chi tiết ở LỘ TRÌNH, Giai đoạn 3):
    - **Điện thoại:** cần lái trái / phải ở tay trái; Ga to và Phanh ở tay phải.
      - Giữ Ga để tăng tốc, thả Ga thì xe tự chậm.
      - Phanh nhẹ hoặc mạnh dần tùy giữ lâu hay ngắn. Giữ Phanh khi đứng yên thì lùi.
    - **Máy tính:** WASD. **Tay cầm:** RT / LT.
    - **Đồng hồ tốc độ:** cam khi vượt giới hạn, đỏ khi vượt quá 10 km/h.
    - **Tùy chọn "Ga giới hạn"** miễn phí.
    - Xe tự sang số. Có thể đổi bên tay.
44. **Camera & thao tác** (chi tiết ở LỘ TRÌNH, Giai đoạn 3):
    - **Trên phố:** camera sau xe, tự lùi xa khi chạy nhanh.
    - **Trong ngõ:** camera hạ thấp, tường che thì tự mờ.
    - **Giao hàng:** xuống xe dựng chân chống, cầm hàng, bấm "Gọi cửa" (giữ 0,5 giây). **Không vào trong nhà khách.** Nhà tập thể có cầu thang và hành lang chung.
    - **Trà đá:** ngồi ghế nhựa, camera nhìn ra phố.
    - **Đổ xăng:** không cần xuống xe. **Sạc ở trạm:** khoảng 20–30 giây, trạm đặt cạnh quán trà đá. **Vá xe:** khoảng 10 giây.
    - **Nút bấm:** mỗi lúc 1 nút, ghi rõ giá, giữ 0,5 giây.
45. **Tự đổi góc camera** (chi tiết ở LỘ TRÌNH, Giai đoạn 3):
    - Game tự đổi góc theo tình huống: phố, ngõ, đi bộ, cầu thang, ngồi, đổ xăng, gọi cửa.
    - Đổi mượt trong 0,5–0,8 giây, có chống nhảy góc liên tục.
    - Người chơi có nút "Góc nhìn" (Tự động / Gần / Xa), vuốt, chụm 2 ngón, và tùy chọn tắt tự đổi góc trong ngõ.
    - Góc ngõ dựa vào mạng lưới đường.
46. **Lên đúng xe của mình khi đông** (chi tiết ở LỘ TRÌNH, Giai đoạn 3):
    - Nút "Lên xe" chỉ hiện ở xe của mình. Người khác không lên, không đẩy được. Mỗi người 1 xe ngoài đường.
    - Nhận ra xe bằng nút "Tìm xe" (bíp bíp, nháy xi-nhan), viền sáng chỉ mình thấy, biển số riêng, biểu tượng trên bản đồ nhỏ.
    - "Dắt xe lại gần" khi xe xa quá 60 m (miễn phí, cách nhau 60 giây) và "Dựng lại xe".
    - Rời xe lâu thì xe tự về gara.
47. **Biển số đẹp** (chi tiết ở "TÍNH NĂNG CỬA HÀNG ĐẶC BIỆT & TÚI MÙ ROBUX.md", mục 2.2d):
    - **Mẫu biển:** `29-SP xxx.xx`, chỉ biển trắng.
    - **Giá:**
      - Biển thường miễn phí. Tự chọn số thường 200.000đ tiền game.
      - Lặp, gánh 49 R$ · sảnh 99 R$ · tứ quý 149 R$ · ngũ quý 199 R$.
      - Khung biển 49 R$. Combo 229 R$.
    - **Chỉ mua thẳng**, không ngẫu nhiên, không độc quyền.
    - Biển gắn với người chơi, không bán lại hay cầm được.
    - Không dùng tên kiểu mê tín. Lọc dãy số nhạy cảm.
48. **Chia Bản 1.0 & các bản cập nhật** (chi tiết ở LỘ TRÌNH, mục C0):
    - **Bản 1.0** gồm Khu 1, 3 cấp xe đầu (khoảng 20 xe), khoảng 40 món, tắc đường, CSGT cơ bản, Gara, bom hàng, đồ Robux.
    - Các phần còn lại làm dần qua các bản cập nhật.
    - Bắt buộc có ngay từ 1.0: cài đặt Hiệu ứng Thấp / Vừa / Cao, nhà xa giản lược, chat có sẵn của Roblox.
    - Cách xếp các tính năng mới vào từng bản: xem quyết định #49.
49. **Kế hoạch theo từng bản** (tài liệu riêng **"KẾ HOẠCH LÀM GAME THEO TỪNG BẢN.md"**):
    - **Bản 1.0** có thêm: nhiệm vụ ngày / tuần, âm thanh phố, khung chụp ảnh, Shipper của tuần. Kèm 3 điều chỉnh:
      - Có Chợ xe cũ cơ bản.
      - CSGT chỉ phạt tiền, chưa tạm giữ xe.
      - Ô "?" ra ở bản 1.1.
    - **Các bản sau:**
      - **1.1:** đơn đội.
      - **1.2:** cấp 4–5, đủ 100 món, Tiệm Ship (Tycoon). Bản 1.0 đặt sẵn căn "Mặt bằng cho thuê – Sắp mở".
      - **1.3:** cầm đồ, biến cố, rạp phim.
      - **1.4:** Tết, thời tiết mùa, hội shipper.
      - **2.0:** Khu 2.
50. **Cài đặt Giai đoạn 0 bản gọn** (chi tiết ở "HƯỚNG DẪN CÀI ĐẶT GIAI ĐOẠN 0.md"):
    - **Phần 1 (làm ngay):** bảo mật tài khoản, Publish game Private, Claude Desktop + Studio MCP, **Script Sync + GitHub Desktop**.
    - **Phần 2 (khi tới Giai đoạn 5):** Blender + connector, Tripo (DCC Bridge), Roblox Blender plugin.
    - **Đổi quyết định #39:** dùng **Script Sync** có sẵn trong Studio **thay Rojo**. Lý do: đồng bộ 2 chiều, không phải cài thêm, không phải gõ lệnh, không lo bị ghi đè khi e sửa qua Studio MCP.
    - Chủ dự án cần sửa quy tắc số 8 trong Project instructions cho khớp.

51. **Làm game mới tinh từ đầu** (chủ dự án chọn 20/11):
    - Tạo experience mới tên **ShipStory** từ mẫu Baseplate.
    - 2 game cũ ("ShipStory" có Anh Mười, Anh Bảy và "ShipStory171" trống) **cho vào Archive**. Roblox không cho xóa vĩnh viễn; khi cần vẫn khôi phục được.
    - Anh Mười, Anh Bảy sẽ làm lại theo cấu trúc mới, hoặc lấy lại từ bản cũ khi cần.
52. **Sơ đồ Khu 1 đã duyệt** (21/11, dựng từ file OpenStreetMap anh tải, sửa một phần #41):
    - **Ranh giới thực tế:** Bắc Hàng Đậu – Chợ Đồng Xuân, Nam Tràng Tiền – Hàng Khay – Tràng Thi, Tây Phùng Hưng, Đông Trần Nhật Duật – Trần Quang Khải.
    - **Giữ đúng thật:** khu rộng khoảng **1,75 × 1,85 km (≈ 6.250 × 6.600 studs)**, tuyến dài nhất khoảng **2,2 km**. Thay cho ước tính cũ "1 × 1,6 km". Các dải quãng đường và tiền công ở mục D5 sẽ chỉnh lại khi lái thử (bước 1.8).
    - **Giữ hết phố thật:** 41 phố lớn + 72 phố nhỏ (113 phố), thay cho "khoảng 40 phố chính". Nhà dựng bằng 8–10 mẫu lặp lại, nhà xa giản lược, StreamingEnabled.
    - **Ngõ:** 18 ngõ thông (Ngõ Huyện, Ngõ Tạm Thương được nối thông) + **5 ngõ cụt**: C1 Ngõ Phủ Doãn, C2 Ngõ Hài Tượng, C3 Ngõ Hàng Khoai 1, C4 Ngõ 22 Hàng Vôi, C5 Ngõ 14 Lê Phụng Hiểu. Ngõ cụt sâu hơn 60 m thì cắt ngắn, cuối ngõ có chỗ quay đầu.
    - **Phố một chiều** theo đúng dữ liệu bản đồ.
    - Các ngõ cụt khác trong dữ liệu gốc không đưa vào game (để giữ đúng luật 4–6 ngõ cụt).
53. **Độ cao mặt phố Khu 1** (21/11, bước 1.4, ghi để các bước sau làm theo):
    - Mặt đất và vỉa hè ở **y = 4**; lòng đường phố thấp hơn **0,5 stud (≈ 14 cm)**, có bó vỉa; ngõ ngang mặt đất, đầu ngõ có dốc xuống phố.
    - Mặt nước Hồ Gươm thấp hơn bờ khoảng **1,1 m**; mỗi lối xuống hồ có 5 bậc + bến đá.
    - Vỉa hè phố nhỏ rộng 2 m (trước là 1,8 m); 45 đầu đường bị hở trong dữ liệu bản đồ đã được nối vào ngã ba gần nhất.
    - Đèn tín hiệu đặt theo vị trí thật trên OpenStreetMap (23 ngã tư); chu kỳ đèn làm cùng phần giao thông ở Giai đoạn 4.
    - **Số nhà** đánh theo quy ước Hà Nội: tính từ đầu phố phía Hồ Gươm, số lẻ bên trái, số chẵn bên phải; biển nền xanh chữ trắng. Nhà tập thể có hành lang chung mỗi tầng + lồng cầu thang ở 1 đầu.
54. **3 loại nhà theo mức vào được** (chủ dự án chốt 21/11, làm rõ thêm #44):
    | Loại | Vào được tới đâu | Giao / lấy hàng |
    | --- | --- | --- |
    | **Cửa hàng, quán** (tạp hóa, quán ăn, trà đá, cửa hàng xe, đồ shipper, sửa xe, chợ…) | Vào hẳn bên trong: quầy, kệ hàng, chủ quán NPC | Vào quầy lấy hàng, mua đồ, ngồi quán |
    | **Nhà tập thể, chung cư mini, văn phòng** | Cầu thang, hành lang chung, sảnh lễ tân | Lên đúng tầng, "Gọi cửa" trước cửa phòng; văn phòng giao ở lễ tân |
    | **Nhà dân thường** (phần lớn nhà ống) | Không vào | Đứng ở cửa bấm "Gọi cửa" |
    - Vẫn giữ: **không vào trong nhà riêng của khách** (nhãn Mild không cho có không gian riêng tư).
    - Chỉ khoảng **30–50 nhà vào được**, mỗi loại có mẫu nội thất riêng (Giai đoạn 5); khoảng 9.000 nhà còn lại chỉ có mặt tiền để điện thoại chạy mượt.
    - Gợi ý cân bằng sau: đơn giao lên tầng cao có thêm tiền công "giao tận tầng".
55. **Cách quản lý nhà trong map** (21/11):
    - Khối nhà thô hiện tại là chỗ giữ chỗ (vị trí, kích thước, hướng mặt tiền, số nhà). Ở Giai đoạn 5 dựng **8–10 mẫu nhà ống** rồi dùng công cụ **tự thay** vào từng khối; sửa 1 mẫu thì mọi nhà cùng mẫu đổi theo.
    - Mỗi nhà là **1 nhóm (khối nhà + biển số) có mã nhà cố định** (mã của OpenStreetMap).
    - Thêm / bớt / dời nhà ghi vào file **`ServerModules/SuaNhaKhu1`**, công cụ dựng áp dụng mỗi lần dựng lại nên không mất chỉnh sửa.
    - **Số nhà giữ cố định**: nhà chen thêm dùng số phụ **12A, 12B**; nhà bị bỏ thì để trống số đó.
    - Đơn hàng (Giai đoạn 3) đọc địa chỉ từ các nhà có trong map, không ghi cứng trong code.

### Ngày 22/11/2026
56. **Điều chỉnh điểm chức năng Khu 1 khi duyệt bước 1.6** (chủ dự án chốt 22/11):
    - **Chợ Đồng Xuân:** 2 nửa nhà chợ cũ gộp thành **1 khối chợ liền** (khoảng 134 × 76 m, 5 tầng, mã nhà −1 trong `SuaNhaKhu1`); mặt bắc lùi 3,5 stud để không đè vỉa hè; bỏ 1 nhà nhỏ dính tường phía đông. Điểm 17 gắn biển lên mặt tiền chợ, vòng đứng trên vỉa hè.
    - **Bên trong chợ** (gian hàng, lối đi, cầu thang lên tầng, trang trí) làm **đúng lịch ở Giai đoạn 5**, thành 1 mô hình riêng thay vào chỗ khối thô; công cụ dựng sẽ dùng mô hình riêng nếu có, để dựng lại bản đồ không mất.
    - **Trung tâm sát hạch A1 (điểm 28)** dời sang **bãi xe Trần Nhật Duật** (dải bãi dài khoảng 137 × 29 m, đủ chỗ sân thi vòng số 8). **Chợ xe cũ (điểm 29)** chuyển sang **dải bãi xe dọc chợ Đồng Xuân** (hẹp, hợp để bày xe thành hàng); bỏ dãy mái che dài trong dải đó.
    - Nền đánh dấu các khu đất riêng phủ **đúng hình khu đất** trên bản đồ gốc, không dùng khung chữ nhật bao ngoài.
    - **Quán cơm rang + quán đêm (điểm 7)** dời từ số 40 sang **số 44 Hàng Giấy** (nhà số 42 nhô ra che mặt tiền số 40).
57. **Điểm lập chốt CSGT Khu 1 – bước 1.7** (chủ dự án chốt 22/11, phương án A):
    - **15 điểm lập chốt trên phố** (giảm từ 25), rải đều cả khu, mỗi điểm có chỗ bắn tốc độ trước khoảng 50 m và luôn có đường vòng.
    - **5 chốt đầu ngõ** cho giống ngoài đời: Ngõ Trạm, Ngõ Hàng Đậu, Ngõ Nguyễn Hữu Huân, Ngõ Huyện, **Ngõ Đồng Xuân** (dời từ Ngõ Gạch theo #58: Ngõ Gạch và Ngõ Tạm Thương là ngõ đặc sản, không lập chốt).
      - Đội tuần tra **dừng ở đầu ngõ**, dựng chốt lùi vào trong ngõ khoảng 7 m (qua hết vỉa hè). **Không chạy sâu trong ngõ.**
      - Chỉ đặt ở **ngõ thông** (bỏ ngõ đó vẫn có đường khác), cách các chốt phố ít nhất khoảng 85 m. Không có bắn tốc độ.
      - Lập **ít hơn chốt phố**, khoảng **1/3 số lần** (`CSGT.tiLeChotNgo`).
    - Thay cho câu "ngõ nhỏ không đi" ở LỘ TRÌNH mục D4.1: tuyến tuần tra vẫn không đi trong ngõ, chỉ dừng ở 5 đầu ngõ trên.
    - Dữ liệu: `Shared/CSGTKhu1` (`chot`, `chotNgo`, `vungAnToan`, `tuyen`); đánh dấu tạm ở `Workspace/Khu1/CSGT_Nhap`; công cụ tạo `CongCu/BanDo/csgt.py`.
    - ✅ Chủ dự án duyệt bước 1.7 ngày 22/11.
58. **Đặc sản phố – "Phố nào món nấy"** (chủ dự án chốt 22/11, phương án B; chi tiết ở **"TÍNH NĂNG ĐẶC SẢN PHỐ.md"**):
    - **Giữ nguyên 100 món, thêm 15 món đặc sản (#101–#115)**, tổng **115 món**. Sửa một phần #26 / #28 ("đủ 100 món").
      - Đồ ăn: nộm bò khô (Phố Hồ Hoàn Kiếm), nem chua nướng (Ấu Triệu), nem chua rán (Ngõ Tạm Thương), chè theo mùa (Hàng Cân), chân gà nướng (Ngõ Gạch), bún thang và bánh khúc (Cầu Gỗ), bò nướng (Mã Mây), phở gà trộn (Hàng Hòm).
      - Hàng phố nghề: chăn ga gối (Hàng Bông), đồ gò thiếc (Hàng Thiếc), mâm đồng (Hàng Đồng), đèn lồng Tết (Hàng Mã), vòng bạc (Hàng Bạc), áo dài lụa (Hàng Gai).
    - Món cũ gắn thêm phố: phở Bát Đàn, bún chả Hàng Quạt, bún đậu Hàng Khay, kem Tràng Tiền + bờ hồ, chè và hoa quả dầm (Hàng Cân, Tô Tịch), bánh gối Lý Quốc Sư, nem rán Ấu Triệu, đèn ông sao Hàng Mã.
    - **Không đổi kinh tế** (không có hệ số đặc sản); có giờ bán theo đời thật; huy hiệu "Sành ăn phố cổ", "Thuộc 36 phố phường".
    - Tuân thủ: không vàng mã, không đồ thờ, không nhẫn; không tên quán thật, không đúng số nhà quán nổi tiếng; "Hàng kem Tràng Tiền" đổi thành "Kem que Cốm Xanh".
    - **20 điểm lấy hàng mới** đã thêm vào `Shared/DiemKhu1` (điểm 45–64, bước 1.6b): 6 hàng vỉa hè + 14 quán vào được.
59. **Trường học, bệnh viện, siêu thị** (chủ dự án chốt 22/11; chi tiết ở **"TÍNH NĂNG TRƯỜNG HỌC, BỆNH VIỆN & SIÊU THỊ.md"**):
    - **Tên tự đặt chung chung** (ví dụ "Trường Tiểu học Phố Cổ", "Bệnh viện Trung tâm", "Siêu thị Phố", "Tiện lợi 24h Phố Cổ"), đặt **đúng chỗ ngoài đời** theo OpenStreetMap.
    - **8 trường** (1 mầm non, 4 tiểu học, 3 THCS) + **2 bệnh viện**: chỉ **giao ở cổng** (trường: đưa bác bảo vệ / phụ huynh; bệnh viện: cổng / căng tin cho người nhà). **5 siêu thị mini** vào được; **5 cửa hàng tiện lợi 24h** mua ở quầy trước cửa.
    - **Thêm 11 món (#116–#126)**, tổng **126 món** (sửa tiếp #58). Không đổi kinh tế.
    - Giờ tan học: trước cổng trường lên mức Đông, biển "Khu vực trường học – 30 km/h"; gần bệnh viện có biển "hạn chế bóp còi" (NPC nhắc, không phạt) — làm ở Giai đoạn 4.
    - Tuân thủ: không hiệu thuốc (giữ #40), không cảnh khám chữa / người bị thương, không chữ thập đỏ, không tên / logo thật, không giao trực tiếp cho học sinh.
    - Đã đặt **20 điểm** (điểm 65–84 trong `Shared/DiemKhu1`, bước 1.6c). Thêm loại điểm **"cong"** (chỉ giao / mua ở cổng). Sửa luôn cách tìm chỗ đứng trên vỉa hè (lấy giữa dải vỉa hè, vỉa hè hẹp không bị đẩy xuống lòng đường).

60. **Ba vai trong một đơn hàng** (chủ dự án chốt 22/11; làm ở OrderService, bước 3.6 / 3.10):
    | Vai | Là ai | Ghi chú |
    | --- | --- | --- |
    | **Người đặt đơn** | Khách NPC có **sao uy tín**, trả trước (💳) hoặc thu hộ (💵) | Bom hàng tính theo sao **người đặt**; gọi lại cứu đơn gọi cho người đặt |
    | **Người gửi** (chỗ lấy hàng) | Thường là chủ quán / cửa hàng NPC; có đơn lấy ở **nhà dân** (hộp cơm #117, máy tính quên ở nhà #126, đồ để quên) | Đơn người nhà gửi cho nhau luôn 💳, không bị bom |
    | **Người nhận** | Thường là người đặt; có đơn **người nhận khác người đặt** (bác bảo vệ ở cổng trường, người nhà bệnh nhân ở cổng bệnh viện) | Giao đúng người nhận ghi trên đơn |
    - Thẻ đơn và biên nhận ghi 2 dòng, ví dụ: "📤 Gửi: Cô Lan, số 89 Hàng Buồm → 📥 Nhận: Bác bảo vệ, Trường Tiểu học Phố Cổ (cho bé Na lớp 3A)".
    - Người chơi **chưa** làm người gửi (để sau nếu cần).

61. **Điều khiển xe trên điện thoại: một cần lái ảo** (chủ dự án chốt 22/11, **sửa #43** phần điện thoại):
    - **Bỏ các nút ◀ ▶ / Ga / Phanh trên màn hình.** Đặt ngón cái ở **nửa trái màn hình**, cần lái hiện ra đúng chỗ chạm:
      - **đẩy lên = ga** (đẩy càng xa càng mạnh);
      - **kéo xuống = phanh**; đứng yên kéo xuống giữ khoảng 0,4 giây = **lùi chậm** (tối đa 5 km/h);
      - **kéo trái / phải = lái**; xe đứng yên vẫn xoay đầu tại chỗ được (như dắt xe quay đầu).
    - **Nửa phải màn hình** vuốt để nhìn quanh. Thả tay 1 giây thì camera tự về sau xe.
    - Mới lên xe có gợi ý mờ khoảng 6 giây rồi tự ẩn. Máy tính giữ W A S D / phím mũi tên, tay cầm giữ nguyên.
    - Giao diện lái tối giản: tên phố (giữa trên), đồng hồ km/h + biển giới hạn tốc độ (giữa dưới), bản đồ nhỏ mờ xoay theo hướng xe (góc trái trên), nút Menu (góc phải trên). Chỉ đường: biển xanh hướng dẫn rẽ + đường xanh trên bản đồ. Đã làm thử trong công cụ `Client/LaiThuXe` (bước 1.8); bản chính làm ở 3.1, 3.2, 3.5.
    - LỘ TRÌNH mục Giai đoạn 3 ("Cách điều khiển xe") còn ghi bản cũ của #43; khi sửa LỘ TRÌNH sẽ đổi theo #61.

### Ngày 23/11/2026
62. **Chỉ đường tối ưu cho tài xế** (chủ dự án yêu cầu 23/11; dùng cho app Ship Phố bước 3.5, đã làm thử trong `Client/LaiThuXe`):
    - Chọn đường **nhanh nhất theo thời gian**, không chỉ ngắn nhất: mỗi đoạn tính theo tốc độ đi được (khoảng 80% giới hạn của phố; ngõ chậm hơn) nên ưu tiên đường lớn.
    - **Phạt thời gian khi rẽ:** đi thẳng 0 · rẽ nhẹ 2 giây · rẽ phải 4 · rẽ trái 7 (cắt dòng xe) · quay đầu 25. Phải quay đầu ngay từ chỗ đứng thì +12 giây, và biển báo "↩ Quay đầu xe".
    - **Tôn trọng phố một chiều** (đi đúng luật). Đi lệch tuyến khoảng 10 m thì tự tìm đường lại; tìm 1 lần mất khoảng 10 mili giây.
    - Tới nơi: còn dưới khoảng 8 m theo tuyến thì báo "Đã tới quán / nơi giao" và hiện nút lớn **📦 Lấy hàng / 🏠 Giao hàng** (hoặc chạy chậm dưới ~3 km/h là tự làm).
    - ✅ Đã chốt thêm lỗi **"đi ngược chiều"** vào bảng phạt CSGT, xem #63.
63. **Phố một chiều thật & lỗi "Đi ngược chiều"** (chủ dự án chốt 23/11):
    - **Giữ phố một chiều đúng đời thật**, kể cả vòng quanh Hồ Gươm; chỉ đường luôn đi đúng chiều (#62).
    - **Thêm lỗi CSGT "Đi ngược chiều": phạt 3% giá mua xe** (ngang quá tốc độ). Thêm 1 dòng vào bảng mức phạt CSGT ở LỘ TRÌNH mục D1. Ví dụ: Lì Đòn 7.500đ, Cốp Vô Cực 36.000đ, Sếp Ơi 135.000đ, Ngầu Lòi 450.000đ.
    - **Chỉ bị phạt khi CSGT nhìn thấy**: đội tuần tra / chốt tạm trong tầm nhìn khoảng 30 m (110 studs), bị nhà che thì không thấy (D4.4). Phải đi ngược liên tục khoảng 1 giây mới tính (tránh bắt nhầm khi cắt qua ngã tư). Lùi xe chậm hay đứng yên không tính.
    - Bị tuýt thì xe tự giảm tốc rồi dừng; màn kiểm tra khoảng 5 giây (mũ, bằng lái, giấy tờ, lỗi) rồi biên bản + nút "Nộp phạt"; sau đó **miễn kiểm tra 3 phút** (D4.5).
    - **Xe đạp không bị phạt lỗi này** (giữ luật D4.4: xe đạp chỉ bị tuýt khi vượt đèn đỏ).
    - Tên phố trên màn hình hiện thêm **"⛔ Ngược chiều"** màu đỏ khi đang đi ngược (như biển cấm ngoài đời, để người chơi biết mà đi đúng luật; không báo vị trí chốt, giữ #30).
    - Bản chính (Giai đoạn 4): **server phát hiện và tính tiền phạt**, client không tự báo. Đã làm thử ở `Client/LaiThuXe` (Menu → "🚓 Thử lỗi ngược chiều"; bản thử coi như cả 20 chốt đều có CSGT và không trừ tiền thật).
    - Phát hiện khi thử: cột đèn tín hiệu ở ngã ba Lê Thái Tổ – Tràng Thi (nút 432) đứng giữa lòng đường, xe đâm vào. Cần sửa trong công cụ dựng bản đồ (chưa sửa).
64. **Chỉ đường gắn với đơn & đỗ xe đi bộ vào cửa** (chủ dự án góp ý khi test 23/11; làm ở app Ship Phố bước 3.5 và OrderService 3.6):
    - **Chỉ đường chỉ hiện khi đã nhận đơn**: tới quán rồi tới nhà khách, giao xong tự tắt. Bỏ chạm bản đồ lớn để tự đặt điểm đến, bỏ nút × hủy chỉ đường.
    - **Đỗ gần cửa là coi như tới nơi**: xe cách cửa dưới khoảng **21 m (75 studs)** đường thẳng và không có nhà chắn thì hiện "Đã tới nơi giao · Cửa cách 11 m · dựng xe đi bộ vào", bấm nút hoặc dừng xe là giao được. Như ngoài đời: nhà ở phố một chiều thì dựng xe đầu phố đi bộ vào, không phải vòng cả khu (trước đây có đơn bắt vòng thêm 480 m). Bản chính (#44): xuống xe đi bộ tới cửa bấm "Gọi cửa".
    - Điều khiển: cần lái ảo có **vùng chết 25%** (đẩy lên lệch tay không bị bẻ lái); tự nhả lái khi mất nhận nhả tay (nhả chuột ngoài khung giả lập, chuyển cửa sổ), chữa lỗi "kẹt lái một bên". **Rẽ nhanh hơn**: ở 30 km/h khoảng 80°/giây (trước 46°/giây), ở 60 km/h khoảng 55°/giây.
65. **Bớt đường một chiều – phương án B** (chủ dự án chốt 23/11, **sửa một phần #52** "phố một chiều theo đúng dữ liệu bản đồ"):
    - Trước đây 63% chiều dài đường là một chiều (đúng dữ liệu thật), nên 44% tuyến phải vòng thêm trên 150 m.
    - **Chỉ giữ một chiều ở:**
      - vòng quanh **Hồ Gươm**: Đinh Tiên Hoàng, Lê Thái Tổ;
      - **đường đôi có dải phân cách** và vòng xoay: Trần Quang Khải, Tràng Tiền, Hướng đi Trần Quang Khải, Hướng đi cầu Chương Dương, 2 vòng xoay, các nhánh nối không tên của đường lớn;
      - **trục phố cổ Hàng Đường – Hàng Ngang – Hàng Đào** (phố đi bộ cuối tuần).
    - **Các phố còn lại đi hai chiều** (278 đoạn đổi). Còn 6,1 km một chiều (17%). Tuyến đi chỉ dài thêm trung bình **5%**, 8% tuyến phải vòng thêm trên 150 m.
    - Lỗi "đi ngược chiều" (#63) chỉ còn ở các phố trên. Chốt CSGT giữ nguyên vị trí.
    - Cách làm: danh sách `GIU_MOT_CHIEU` trong `CongCu/BanDo/graph.py`; đã xuất lại `Shared/BanDoKhu1` và `HinhDuongKhu1` (khoảng 250 mảnh mặt đường ở chỗ nối thay đổi, **thêm 23 cột đèn tín hiệu** cho các hướng xe mới vào ngã tư), dựng lại Khu 1 (đường, nhà, 84 điểm, 20 chốt).
66. **Sắp xếp lại đèn tín hiệu toàn Khu 1** (chủ dự án yêu cầu 23/11; sửa ghi chú "đèn tín hiệu" ở #53):
    - Trước: 78 cột ở 23 ngã tư, mỗi hướng xe 1 cột (ngã tư nào cũng 4 cột cách nhau 10–14 m), **6 cột đứng giữa lòng đường** (đường đôi Trần Quang Khải, Trần Nhật Duật, ngã ba Lê Thái Tổ – Tràng Thi).
    - Sau: **40 cột, 75 mặt đèn** ở 21 ngã tư. Mỗi ngã tư **2 cột ở 2 góc chéo**, mỗi cột tối đa **2 mặt đèn** (1 cho xe tới gần cột, 1 cho xe bên kia ngã tư nhìn sang), giống ngã tư Hà Nội. Ngã ba: đủ cột để mọi hướng xe vào đều thấy đèn ở phía tay phải.
    - Cột đứng **sát mép bó vỉa trên vỉa hè**; công cụ kiểm tra trên mặt đường đã dựng xong, rơi vào lòng đường thì dời, không có chỗ thì bỏ. Đã kiểm tra trong Studio: 40/40 cột trên vỉa hè, không chạm nhà / biển / quầy, 2 cột gần nhau nhất cách khoảng 13 m.
    - **Bỏ đèn ở 2 nhánh lên vòng xoay cầu Chương Dương** (không có vỉa hè, không cần đèn riêng).
    - Cách làm: `CongCu/BanDo/xuat_duong.py` (đặt cột), `ServerModules/DungKhu1` (cột 2 mặt đèn); dữ liệu `den = {x, z, huongX, huongZ, nut, huongX2, huongZ2}` trong `HinhDuongKhu1`. Chu kỳ đèn vẫn làm ở Giai đoạn 4.
67. **Đèn giao thông chạy chu kỳ + số đếm ngược** (chủ dự án yêu cầu 23/11, làm sớm phần "chu kỳ đèn" của Giai đoạn 4):
    - Mỗi ngã tư **2 pha xen kẽ**: pha 1 = trục đường chính (2 hướng đối diện cùng xanh), pha 2 = đường cắt ngang. Thứ tự: pha 1 xanh → vàng 3 giây → cả 2 pha đỏ 2 giây → pha 2 xanh → vàng 3 giây → đỏ chung 2 giây → lặp lại. **Hai hướng cắt nhau không bao giờ cùng xanh** (đã giả lập 2 phút cả 21 ngã tư: 0 lần xung đột).
    - **Thời gian xanh:** trục có đường lớn 25 giây, phố thường 20 giây; đường cắt ngang 18 / 14 giây (10 giây nếu không có nhánh cắt ngang đi vào). Vòng đèn khoảng 40–50 giây; mỗi ngã tư **lệch nhịp** khác nhau.
    - **Số đếm ngược** dưới hộp đèn như đèn Hà Nội: xanh đếm giây xanh còn lại, đỏ đếm giây tới lúc được đi, vàng không hiện số.
    - Chạy theo **đồng hồ chung của server** (`workspace:GetServerTimeNow()`), mọi người chơi thấy cùng màu. Hàm tính dùng chung `Shared/DenTinHieu` (`TrangThai(pha, xanh1, xanh2, lech, t)`) — Giai đoạn 4 server dùng hàm này để CSGT xét **vượt đèn đỏ**, không tin client.
    - Hiển thị: `Client/DenGiaoThong` (4 lần/giây, chỉ đèn trong khoảng 170 m quanh camera, chỉ đổi khi màu / số thay đổi). Thông số chu kỳ tính trong `CongCu/BanDo/xuat_duong.py` (`chuKy`), `DungKhu1` gắn vào Attribute cột đèn (`XanhPha1`, `XanhPha2`, `LechNhip`) và mặt đèn (`Pha`).
    - Chưa có: xe thử chưa phải dừng đèn đỏ, chưa phạt vượt đèn đỏ (Giai đoạn 4). Đèn xanh hiện cho mọi xe, chưa tính đèn rẽ trái riêng.
68. **Bổ sung đèn ở ngã tư lớn còn thiếu** (chủ dự án yêu cầu 23/11, phát hiện thiếu ở Trần Nhật Duật):
    - Dữ liệu OpenStreetMap chỉ đánh dấu đèn ở 23 ngã tư. Thêm theo quy tắc như ngoài đời: **đường lớn gặp một phố lớn khác**, hoặc **2 phố lớn cắt nhau đủ 4 nhánh**. Ngã ba / ngã tư phố cổ nhỏ **không đặt đèn**. Hạng đường tính theo cả con phố. Hai ngã tư có đèn cách nhau ít nhất khoảng 34 m.
    - Kết quả: **44 ngã tư có đèn** (21 từ dữ liệu gốc + 23 bổ sung, gồm quanh Hồ Gươm, Lê Thạch, Trần Nguyên Hãn, Lò Sũ, Trần Nhật Duật – Nguyễn Hữu Huân, Hàng Cót – Hàng Lược…), **74 cột, 138 mặt đèn**; mọi hướng xe đi vào đều có đèn (thiếu góc phải thì đặt góc trái hoặc gắn vào cột phía trước). Bỏ hẳn 2 nút nhánh vòng xoay Chương Dương.
    - Đã kiểm tra: 74/74 cột trên vỉa hè, không chạm nhà / biển / quầy; giả lập 2 phút 0 lần xung đột pha.
    - Ảnh soát: `ban_do_den_giao_thong.png` (đánh số 44 ngã tư). Cách làm trong `CongCu/BanDo/xuat_duong.py` (`THEM_DEN`).
69. **Lược bớt đèn: 2 ngã tư có đèn cách nhau ít nhất 150 m** (chủ dự án chốt 23/11, sửa #68 vì quá dày):
    - Gặp 2 ngã tư sát nhau: giữ ngã tư có đường to hơn (xét 2 phố lớn nhất), cùng cỡ thì giữ ngã tư có trong dữ liệu gốc.
    - Còn **26 ngã tư** (15 từ dữ liệu gốc + 11 bổ sung), **45 cột, 83 mặt đèn**; mọi hướng xe vào vẫn có đèn. Trước: 44 ngã tư, 3,3 đèn/km, mỗi chuyến giao trung bình 3,5 đèn; sau: khoảng 1,6 đèn/km, mỗi chuyến trung bình 1,7 đèn (một nửa số chuyến chỉ gặp 0–1 đèn).
    - Đã kiểm tra: cột trên vỉa hè, không chạm vật khác, 0 lần xung đột pha. Ảnh soát `ban_do_den_giao_thong.png`. Cách làm: `_CACH_DEN` trong `CongCu/BanDo/xuat_duong.py`.
70. **Bớt đèn quanh bờ hồ** (chủ dự án yêu cầu 23/11): trên vòng hồ (Đinh Tiên Hoàng, Lê Thái Tổ) **chỉ đặt đèn ở chỗ gặp một đường lớn khác**. Bờ hồ còn 3 ngã tư có đèn: Đinh Tiên Hoàng – Hàng Khay – Tràng Tiền, Hàng Khay – Lê Thái Tổ – Tràng Thi, Đinh Tiên Hoàng – Trần Nguyên Hãn (bỏ Lê Thạch, Hàng Trống, Hàng Dầu, Hồ Hoàn Kiếm, đầu bắc hồ). Toàn khu còn **22 ngã tư, 42 cột, 78 mặt đèn** (giữ lại Lò Sũ – Hàng Dầu và Lương Văn Can – Hàng Gai cách hồ 1 dãy phố). Kiểm tra: 42/42 cột trên vỉa hè, không chạm vật khác, 0 xung đột pha. Cách làm: `VONG_HO` trong `xuat_duong.py`.
71. **Vạch qua đường + vạch dừng ở ngã tư có đèn** (chủ dự án yêu cầu 23/11): ở **mọi nhánh phố** của 22 ngã tư có đèn có **vạch ngựa vằn** ngay sau chỗ bo góc (bề ngang khoảng 3 m, sọc trắng khoảng 0,5 m xen khoảng trống 0,5 m, chừa sát bó vỉa) và **vạch dừng** trước vạch ngựa vằn ở làn xe chạy vào ngã tư. Tổng 790 sọc + 75 vạch dừng, tấm sơn mỏng không va chạm / không chặn xe. Đã kiểm tra: 100% nằm trên mặt đường. Cách làm: `VACH` trong `CongCu/BanDo/xuat_duong.py`, dựng ở `DungKhu1` (thư mục `Khu1/VachKeDuong`). Giai đoạn 4: CSGT xét vượt đèn đỏ tính từ **vạch dừng**.
72. **Chỉnh vạch ở ngã tư có đèn** (chủ dự án chốt 23/11): **vạch dừng lùi cách mép vạch qua đường 1,2 m**; thêm **vạch vàng liền giữa đường** ở các nhánh **phố lớn (loại 1–2) đi 2 chiều**, dài **15 m** tính từ vạch qua đường trở ra (ngắn hơn nếu đoạn phố ngắn, không quá nửa đoạn), rộng khoảng 17 cm, màu vàng theo chuẩn Việt Nam (vạch chia 2 chiều). Phố nhỏ phố cổ và đường 1 chiều không kẻ vạch vàng; đường 2 chiều thì vạch dừng chỉ ở nửa bên phải, chừa vạch vàng. Tổng: 790 sọc qua đường, 75 vạch dừng, 53 vạch vàng. Cách làm: `CACH_VACH_DUNG`, `DAI_VACH_VANG` trong `xuat_duong.py`.
73. **Sửa vạch qua đường bị chéo ở đường đôi** (chủ dự án phát hiện khi chạy trên điện thoại 23/11, ngã tư Lê Thái Tổ – Tràng Thi): đường đôi có dải phân cách bị dữ liệu tách thành 2 nhánh một chiều sát nhau nên mỗi nhánh có 1 dải vạch riêng, đè chéo vào giữa ngã tư. Sửa trong công cụ dựng: 2 nhánh mà **ở chỗ kẻ vạch gần song song (lệch < 25°) và sát cạnh nhau** thì coi là 1 con đường, kẻ **1 dải vạch liền suốt cả 2 làn**; vạch kẻ theo **đúng hướng con đường tại chỗ kẻ** (không theo hướng ở tâm ngã tư); vạch vàng uốn theo đường; sọc đè lên sọc của nhánh khác thì bỏ. Đã rà cả 22 ngã tư bằng ảnh nhìn từ trên xuống. Tổng: 778 sọc, 78 vạch dừng, vạch vàng chia thành 458 đoạn ngắn uốn theo đường.

74. **Giao diện lái gọn cho điện thoại** (chủ dự án duyệt bản phác 23/11; nguyên tắc: mỗi góc 1 thứ, mỗi thứ 1 dòng, chi tiết chỉ hiện khi cần):
    - **Giữa trên – biển chỉ đường 1 dòng:** [mũi tên] [số mét] [tên phố cần rẽ]. Còn xa chỗ rẽ trên 300 m thì thu nhỏ chỉ còn [⬆] [số mét]. Bỏ dòng "còn … m · ~… phút" trên biển.
    - **Phải trên – thẻ đơn thu gọn 2 dòng** dưới nút Menu (nhỏ lại): tới đâu (quán / người nhận + địa chỉ), quãng còn lại, thời gian còn lại (đỏ "trễ …" khi quá giờ). Chạm để mở thẻ đầy đủ, nút "▴ Thu gọn" để đóng. **Tự mở 4 giây** khi vừa nhận đơn, vừa lấy hàng, lần đầu bị trễ. Đơn đang nổ và biên nhận luôn hiện đầy đủ.
    - **Trái trên – bản đồ nhỏ** thu nhỏ (150 → 118 px, vẫn nhìn xa khoảng 137 m), mờ hơn; nút "Bản đồ" thành biểu tượng ở góc bản đồ.
    - **Giữa dưới:** tên phố đang đi thành chữ nhỏ ngay trên đồng hồ tốc độ; đồng hồ thu nhỏ khoảng một nửa.
    - **Biển giới hạn tốc độ chỉ hiện 5 giây khi vào phố có giới hạn khác, hoặc khi đang chạy quá tốc độ** (chốt câu hỏi cũ "luôn hiện hay chỉ khi đổi").
    - Dải đỏ đo thời gian / quãng đường (chỉ có ở công cụ lái thử) thu thành chấm đỏ nhỏ cạnh Menu; số liệu đầy đủ xem trong Menu.
    - Đã làm trong `Client/LaiThuXe` (bước 1.8); bản chính theo bố cục này ở 3.2, 3.5 và 6.1.


### Ngày 24/11/2026
75. **Sao lưu file game ngay trên máy** (chủ dự án chốt 24/11, không dùng Drive / OneDrive):
    - Thư mục riêng **`Documents/ShipStory_DuPhong`**, nằm **ngoài** kho `Documents/ShipStory` để không đẩy file nặng lên GitHub. Bên trong có:
      - `Place/`: file `.rbxl` lưu cuối buổi bằng **File → Download a Copy**, tên theo ngày, ví dụ `ShipStory_2026-11-24.rbxl`. Giữ khoảng 7 bản gần nhất, xóa bớt bản cũ.
      - `TaiNguyenGoc/`: file gốc ảnh, icon, âm thanh, mô hình (Blender) trước khi tải lên Roblox.
    - **Quy trình cuối buổi:** Stop Play → lưu Studio (Ctrl+S) → File → Download a Copy vào `ShipStory_DuPhong/Place` → GitHub Desktop Commit + Push → tắt máy.
    - Mục đích: có đủ code (GitHub) và bản đồ / cài đặt (file `.rbxl`) để dựng lại game y hệt ở tài khoản khác nếu sau này cần. Mọi mã tài nguyên, Gamepass, sản phẩm Robux gom vào **1 file cấu hình** để khi chuyển chỉ sửa 1 chỗ.
    - ✅ Đã tạo thư mục và lưu bản đầu tiên `ShipStory_2026-11-24.rbxl` (24/11, 9:52). Studio bản mới gọi mục này là **Download a Copy** (không còn "Save to File As"); tải bản sao không làm Studio rời bản online.
    - Lưu ý: bản sao chỉ nằm trên 1 máy; hỏng ổ cứng thì mất file `.rbxl` (code vẫn còn trên GitHub, game vẫn còn trên Roblox).

76. **Thả ga là xe dừng nhanh + chữ giao diện lái to hơn 20%** (chủ dự án yêu cầu 24/11 khi thử trên khung giả lập điện thoại):
    - **Thả ga:** xe giảm tốc mạnh như phanh động cơ, bằng **1,3 lần sức phanh** của xe (trước chỉ khoảng 4 studs/s², 40 km/h trôi tới khoảng 56 m mới dừng). Ví dụ Lì Đòn: 40 km/h dừng trong khoảng 1,7 giây, khoảng 10 m. **Dưới khoảng 10 km/h thì dừng gần như ngay** (khoảng 0,25 giây), giống thả nút khi đi bộ, để dừng đèn đỏ không bị nhích tới vạch.
    - **Phanh luôn mạnh hơn thả ga:** phanh = giảm tốc thả ga + phần phanh thêm (chạm nhẹ vẫn phanh, giữ lâu mạnh dần như #43).
    - **Chữ to hơn 20%** ở biển chỉ đường, thẻ đơn (thu gọn và đầy đủ), tên phố, đồng hồ tốc độ, biển giới hạn, chấm đo (bổ sung #74).
    - Cách làm: bảng `THA_GA` trong `Client/LaiThuXe` (bước 1.8); bản chính áp dụng cho xe thật ở 3.1.

77. **Bản đồ nhỏ hình tròn kiểu GPS** (chủ dự án duyệt 24/11; bản đồ lớn chỉ đổi theo màu đường):
    - **Hình tròn** đường kính 128 px, nhìn khoảng 150 m bề ngang; nền xanh xám **gần đặc** (88%, để biển tên phố, cột đèn phía sau không lọt qua làm rối), viền trắng mảnh. Nét đường, tuyến, hồ đều tự cắt theo vòng tròn (không dùng CanvasGroup).
    - **Màu đường theo loại:** đường lớn vàng cam, phố lớn trắng ngà (2 loại này có viền tối cho nổi khối), phố nhỏ xám nhạt, ngõ xám mảnh. Bản đồ lớn dùng cùng màu.
    - **Hồ Gươm màu xanh nước** (đường bờ OpenStreetMap rút gọn 44 đỉnh, tô bằng các hàng ngang 2 px).
    - **Chấm xe kiểu GPS:** tròn trắng, mũi tên xanh, quầng sáng xanh mờ. **Kim la bàn đỏ** nằm trên viền, luôn chỉ hướng Bắc (thay chữ "B").
    - **Tuyến chỉ đường** xanh có viền trắng; **đoạn đã đi tự ẩn**. Ghim 📦 / 🏠 nền tròn trắng, còn xa thì nằm ở mép đúng hướng.
    - **Cây xăng ⛽** hiện khi nằm trong tầm bản đồ; **sắp hết xăng** thì ghim cây gần nhất ở mép (nối vào hệ thống xăng ở Giai đoạn 3). Trạm sạc hiện tương tự cho xe điện (làm cùng xe điện). Không hiện chốt CSGT (#30).
    - Để sau: tự thu phóng theo tốc độ, đổi màu theo giờ ngày / đêm.
    - Cách làm: `Client/LaiThuXe` (bảng `BDN`, hàm `veHo`, `veXang`, `catDoan` cắt theo vòng tròn); bản chính ở 3.5 / 6.1.

78. **Ga giới hạn + thời gian giao theo luật + nước tăng lực** (chủ dự án chốt 24/11, làm cụ thể tùy chọn "Ga giới hạn" ở #43):
    - **Ga giới hạn:** bật thì giữ ga xe chỉ chạy tới **đúng giới hạn tốc độ của phố**; vào phố giới hạn thấp hơn thì tự giảm mượt (như thả ga), vào phố cao hơn thì tự lên nếu đang giữ ga. Phanh, thả ga vẫn như cũ.
      - **Mặc định BẬT** cho người chơi mới; game nhớ lựa chọn của từng người (lưu trong cài đặt, Giai đoạn 2).
      - Bật / tắt: **chạm vào đồng hồ tốc độ** (máy tính: phím **G**). Đang bật thì cạnh số km/h có **"🔒 40"**; lúc bật / tắt hiện dòng báo 2 giây ở chỗ tên phố.
      - **Miễn phí, không bán bằng Robux** (không "trả tiền để thắng").
      - **Tiếng "tít" nhẹ** 1 lần mỗi khi vừa vượt giới hạn, chỉ khi **tắt** Ga giới hạn; tắt được trong Cài đặt (6.2). Âm có sẵn của Roblox, không cần tải lên.
    - **Thời gian cho phép của đơn** (OrderService, bước 3.6): cộng thời gian từng đoạn đường theo **tốc độ hợp lệ = min(tốc độ xe, giới hạn phố)**, rồi **× 1,4 + 30 giây** (giữ hệ số cũ). Chạy đúng luật luôn kịp giờ và vẫn đạt "Giao nhanh" (khoảng 71% thời gian, dưới mốc 75%).
    - **Nước tăng lực Sấm Sét** (Giai đoạn 3): khi **bật** Ga giới hạn thì trong 30 giây **tăng tốc nhanh gấp rưỡi** nhưng không vượt giới hạn phố, kèm dòng nhắc "Đang bật Ga giới hạn: chỉ tăng tốc nhanh hơn, không vượt giới hạn phố"; khi **tắt** thì như thiết kế cũ.
    - Ảnh hưởng đã rà: xe đạp gần như không bị chặn; xe tốt vẫn hơn nhờ tăng tốc, loại đơn, quãng xa, lách tắc, và đường lớn giới hạn cao ở các khu sau. Xe Robux / VIP, tắc đường, bom hàng, đồ shipper, xăng không đổi. Bật Ga giới hạn thì không bị CSGT bắn tốc độ (các lỗi khác vẫn có).
    - Đã làm Ga giới hạn + tiếng "tít" trong `Client/LaiThuXe` (bước 1.8).

79. **Tăng tốc nhạy hơn** (chủ dự án chốt 24/11, thấy lúc đứng yên nhấn ga xe lên chậm):
    - **Cách tính mới "bốc đầu, êm dần":** gia tốc = (tốc độ tối đa ÷ `tgBoc`) × (1,8 − 1,3 × tốc độ hiện tại ÷ tốc độ tối đa). Mạnh lúc mới nhấn ga, giảm dần khi gần tối đa.
    - **0 → 30 km/h (tính toán):** xe đạp ~3,6 giây (lên ~26 km/h), Lì Đòn ~2,2 (trước 5,0), Cốp Vô Cực ~1,8, Sếp Ơi ~1,6, Ngầu Lòi ~1,1. Lên gần tối đa còn khoảng 3,7–4,4 giây (trước 7–10 giây). Đo thử trong Studio với Lì Đòn: 0 → 30 km/h khoảng 2,6 giây.
    - **Giữ thứ bậc giữa các xe:** `tgBoc` xe gốc 4,5 / 5 / 5,2 / 5,4 / 4,6 (PKL bốc nhất). Mẫu xe có điểm mạnh tăng tốc (vd Tới Công Chuyện) vẫn hơn xe gốc cùng cấp đúng tỉ lệ cũ (nhân chung một hệ số).
    - **Cần lái ảo nhạy hơn:** ga theo đường cong căn bậc hai, đẩy nửa đường đã ra ~70% ga.
    - Không đổi: nước tăng lực ×1,5 tăng tốc (#78), Ga giới hạn, xe Robux / VIP chạy theo cấp (#32), thời gian giao theo tốc độ hợp lệ (#78). Thu nhập có thể nhích ~2–3%, cân bằng lại ở 6.7.
    - Cách làm: trường `tgBoc` trong `CAP_XE` của `Client/LaiThuXe`; bản chính đưa vào thông số từng mẫu xe ở 3.1.

80. **Xong bước 1.8 và Giai đoạn 1, không đo thêm** (chủ dự án chốt 24/11): đã lái thử trên điện thoại thật và khung giả lập (không kẹt, giao diện, bản đồ, dừng xe, Ga giới hạn, tăng tốc đều ổn; lần đo dở 23/11: 1:24, 270 m, TB 12 km/h). Bỏ phần đo tốc độ trung bình từng cấp xe; con số tốc độ / thu nhập sẽ đo lại khi chơi thử 6.5–6.7. `Client/LaiThuXe` vẫn giữ làm công cụ thử cho tới khi có xe thật (3.1). Chuyển sang **Giai đoạn 2 – Dữ liệu người chơi & ví tiền**.

81. **Lưu dữ liệu người chơi bằng ProfileStore – Giai đoạn 2** (chủ dự án chốt 24/11):
    - **ProfileStore lấy từ GitHub chính chủ** `MadStudioRoblox/ProfileStore` **v1.0.3** (commit 45c9847, giấy phép Apache-2.0), đặt ở `ServerModules/ProfileStore`, **giữ nguyên, không tự cập nhật**; lên bản mới thì đọc thay đổi và chạy thử trước. Không lấy từ Toolbox (dễ gặp bản giả).
    - **Tiền khởi đầu 20.000đ** (gần như không làm lệch mốc ~22 phút mua xe máy đầu tiên, đủ 2–3 lần trà đá). Bước 5.2 đổi thành **Anh Mười dúi 20.000đ "tiền ăn sáng"**.
    - **Người mới được tặng xe đạp Chiến Mã Của Bố**, biển số thường ngẫu nhiên `29-SP xxx.xx`.
    - **Hồ sơ phiên bản 1** (`ServerModules/DuLieuNguoiChoi`): Tiền, EXP, cấp shipper, bằng lái A1/A, tổng km, số đơn; Cài đặt (Ga giới hạn, tiếng "tít", bên tay, góc nhìn, hiệu ứng); **Xe** (mỗi xe 1 bản ghi theo mã riêng: mẫu, giá mua, độ bền, km, xăng/pin, nguồn gốc, biển số, ngày có, trạng thái giấy tờ) + xe đang dùng; Sổ tay (huy hiệu, điểm Chăm Chỉ, nhiệm vụ, ngõ cụt đã biết, món đã giao, thống kê); **Đồng hồ cá nhân** (giây chơi online, cộng mỗi 10 giây, mốc kỳ trọ 60 phút); mã giao dịch Robux đã xử lý; số phiên bản + hàm nâng cấp cấu trúc.
    - **Khóa phiên** chống nhân bản; khóa hồ sơ `NC_<UserId>`, có gắn UserId (yêu cầu xóa dữ liệu của Roblox). Không mở được hồ sơ thì mời vào lại, **không cho chơi với hồ sơ trống**. Hồ sơ bị server khác giành thì mời người chơi ra.
    - **Kho riêng khi thử trong Studio** (`NguoiChoi_Studio_v1`), game thật dùng `NguoiChoi_v1`. Trong Studio lần mở hồ sơ đầu có thể mất tới ~1 phút (hàng đợi DataStore của Roblox).
    - **Ví tiền:** `EconomyService` thêm `GanNoiGhi`: mỗi lần cộng / trừ, số dư chép **ngay** vào hồ sơ (không đợi sự kiện). Client chỉ đọc Attribute (Tien, EXP, CapShipper, TongKm, TgChoi, CaiDat_…, XeDangDung, BienSo). Cài đặt gửi qua Remote `DoiCaiDat` (server kiểm tra tên + giá trị hợp lệ, tối đa 10 lần / 5 giây). `Client/LaiThuXe` đọc / lưu Ga giới hạn theo hồ sơ.
    - **Đã thử trong Studio 24/11:** cộng 12.345đ → dừng → chơi lại vẫn còn; Ga giới hạn tắt → chơi lại vẫn tắt; đồng hồ cá nhân cộng dồn qua các lần chơi; client gửi giá trị bậy hoặc đòi đổi "Tien" đều bị bỏ qua; tự kiểm tra 18/18 đạt. ✅ **Thử 2 người cùng lúc** (Server & Clients, 2 người): mỗi người có hồ sơ, xe, biển số riêng; cộng 50.000đ cho Player1 thì Player2 vẫn 20.000đ; Player2 tắt Ga giới hạn không ảnh hưởng Player1. → **Giai đoạn 2 đạt điều kiện "Xong khi"** (thoát đột ngột vẫn còn tiền / xe — đã thử bằng dừng Play; 2 tài khoản không lẫn).
    - Sao uy tín khách NPC là dữ liệu chung của game → làm cùng OrderService (3.6).

82. **Bước 3.1 – Xe của người chơi (khung xe, lên / xuống, còi, km thật)** (chủ dự án chốt 24/11):
    - **Cách A: xe gắn vào nhân vật.** Server dựng mô hình xe, hàn vào HumanoidRootPart (Weld có độ lệch cố định) và đặt trong Model nhân vật → mọi người cùng thấy, máy người lái điều khiển mượt, không lật, không đổ. Va chạm vẫn do bộ lái của client xử lý như trước.
    - **Thông số xe:** `Shared/ThongSoXe` (dùng chung client + server) có **19 xe cấp 1–3 bán ở 1.0** + Sếp Ơi, Ngầu Lòi chỉ để thử. Mỗi xe có **mã cố định không dấu** (vd `ChienMaCuaBo`, `LiDon`, `CopVoCuc`) lưu trong hồ sơ; tên hiển thị đổi được về sau. Mỗi xe: khung, giá, tốc độ tối đa, `tgBoc` (tăng tốc, #79), phanh, lách (Giai đoạn 4), xe điện, bằng lái cần có, màu sơn. Gét Gô (côn tay) bốc nhất xe số (`tgBoc` 4,4). Xe đạp / xe số / xe ga lần lượt dùng phanh 12 / 18–19 / 20.
    - **3 khung xe thô** (xe đạp, xe số, xe ga) trong `ServerModules/KhungXe`, mỗi khung 11–12 khối, không va chạm, không đổ bóng. Bảng `CAP_XE` cũ trong `Client/LaiThuXe` bỏ; client đọc thông số theo Attribute `XeMau`.
    - **"Chuẩn mô hình xe"** để thay mô hình đẹp ở 5.4 mà không sửa code: Model có PrimaryPart **`Goc`** (mặt đất ngay dưới chỗ ngồi, đầu xe hướng −Z), các phần tên cố định **BanhTruoc, BanhSau, ChoNgoi, TayLai, DenPha, DenHau, BienSo** (SurfaceGui "Chu"), **ThungHang, Than** (phần sơn màu). Mô hình đẹp đặt ở `ServerStorage/MauXe`, tên theo mã xe hoặc theo khung; không có thì dùng khung thô.
    - **Xe lấy từ hồ sơ:** lên xe = xe đang dùng trong hồ sơ, **biển số thật** của bản ghi xe (2 dòng, vd 29-SP / 982.86); xe đạp không có biển. Nút "🛵 Lái thử" đổi thành **"🛵 Lên xe"**.
    - **Km thật do server đo** mỗi giây từ vị trí nhân vật khi đang trên xe, cộng vào **km của bản ghi xe** và **TongKm**. Quãng đường quá tốc độ tối đa của xe × 1,25 bị cắt bớt (không cộng km "ảo" khi dịch chuyển / hack); game thật ghi cảnh báo khi vượt ×3 (chống hack đầy đủ ở 3.13).
    - **Còi + Xuống xe:** điện thoại có 2 nút tròn nhỏ 44 px, mờ 50% ở góc phải dưới (📢 còi, ⏏ xuống xe); **xuống xe phải giữ 0,5 giây** (có vạch chạy lên khi giữ). Máy tính: **H** còi, **F** xuống xe (L vẫn bật / tắt). Tay cầm: **Y** còi, **B** xuống xe. Còi tạm dùng âm có sẵn của Roblox kêu "bíp bíp", mọi người xung quanh nghe; tối đa 1 lần / 0,9 giây; âm còi thật làm ở 5.7.
    - **Công cụ thử chỉ hiện trong Studio hoặc với tài khoản chủ game:** Đơn thử (phím O / N), Đổi xe, Đo, Tới Đồng Xuân / Tràng Tiền / cây xăng, Thử lỗi ngược chiều. "Đổi xe" thử mẫu kế tiếp, **không lưu vào hồ sơ**; server cũng chỉ nhận lệnh này từ Studio / chủ game. Người chơi thật vẫn có "Dựng lại xe" và "Xuống xe" trong Menu.
    - Remote mới `Remotes/XeYeuCau` (server tự tạo): LenXe / XuongXe / Coi / DoiXeThu, tối đa 12 lần / 4 giây, có khóa chống bấm 2 lần khi lên xe.
    - **Để sau:** chân chống đầy đủ + "Tìm xe" (3.4); mô hình xe đẹp bằng Tripo + Blender (5.0 / 5.4); âm còi, tiếng máy (5.7).
    - **Đã thử trong Studio 24/11:** tự kiểm tra 5/5 đạt; lên xe có xe 12 khối, bánh chạm đất đúng; biển số đúng hồ sơ; chạy 4 giây cộng ≈ 15 m vào km; đổi sang Lì Đòn thì tên nút, thông số và mô hình đổi theo; phím F xuống xe → server cất xe, nhân vật đứng dậy.
    - **Sửa 24/11:** bánh xe bị nằm bẹp (đã xoay thừa 90°; khối trụ Roblox vốn đứng thẳng) → bỏ xoay. Chủ dự án đã thử 2 người: thấy xe, biển số, bánh xe của nhau.

83. **Bước 3.2 – Camera tự đổi góc** (chủ dự án chốt 24/11, làm theo #44, #45):
    - **Góc phố** giữ như bản lái thử: sau xe ≈ 3,1 m, chạy nhanh lùi tới ≈ 5 m, cao hơn, góc nhìn rộng thêm.
    - **Góc ngõ:** vào đoạn **ngõ / ngõ cụt** (theo mạng lưới đường) thì camera **hạ thấp, lại gần** (≈ 2,1–2,7 m). Phải ở trong ngõ **1 giây** mới đổi, ra phố **0,8 giây** mới trả lại; vừa đổi xong **2 giây** sau mới được đổi tiếp (chống nhảy góc). Đổi mượt ≈ 0,6 giây.
    - **Vật che** (nhà, cột…) giữa xe và camera thì **làm mờ 70% chỉ trên máy mình** (tối đa 3 vật), không giật camera vào sát xe; chạm sàn / dốc thì mới kéo camera lại gần.
    - **Nút 🎥 Góc nhìn** ở **mép dưới trái bản đồ nhỏ** (đối xứng nút 🗺️): bấm đổi **Tự động → Gần → Xa**, hiện dòng báo 2 giây ở chỗ tên phố; máy tính phím **V**. Gần / Xa dùng khoảng cách cố định, không tự đổi theo ngõ. **Lưu vào hồ sơ** (`CaiDat.GocNhin`).
    - **Phóng to / thu nhỏ:** chụm 2 ngón (điện thoại; không tính khi đang giữ cần lái), lăn chuột (máy tính), trong khoảng 0,7× – 1,4×.
    - **Xuống xe:** camera trượt ra sau lưng nhân vật trong 0,5 giây rồi trả lại camera đi bộ mặc định của Roblox (giữ hướng nhìn).
    - **Tùy chọn tắt tự đổi góc trong ngõ:** đã có trong hồ sơ (`CaiDat.TuDoiGocNgo`, mặc định bật); nút bật / tắt đặt ở màn Cài đặt (6.2).
    - **Chừa sẵn "cảnh đặc biệt"** (`VaoCanh` / `RaCanh`) cho ngồi trà đá (4.5), đổ xăng (3.3), gọi cửa / cầu thang (3.8).
    - Cách làm: module mới **`Client/CameraXe`** (ModuleScript, tách khỏi `Client/LaiThuXe` vì file đã gần giới hạn).
    - **Đã thử trong Studio 24/11:** vào Ngõ Trạm → camera 7,5 studs (góc ngõ); đổi Gần / Xa đúng khoảng cách và lưu hồ sơ; đặt tấm tường thử giữa camera và xe → tường mờ 0,7, camera không giật; xuống xe → camera về chế độ đi bộ, không còn vật nào bị mờ.

84. **Âm còi thật theo loại xe** (chủ dự án yêu cầu 24/11, làm sớm một phần bước 5.7):
    - Dùng **âm hiệu ứng có sẵn trên Roblox của Pro Sound Effects** (đối tác cấp phép của Roblox, dùng tự do trong game, không phải tải lên):
      - **Xe máy (xe số, xe ga):** còi điện "bíp" kiểu xe máy / xe nhỏ (`9120383440`, 0,55 giây). Xe số cao giọng hơn một chút (×1,08).
      - **Xe đạp:** chuông **"kính coong"** (`9125390319`, cắt còn 1,3 giây).
    - **Mỗi lần bấm kêu 1 tiếng**; bấm 2 lần liền là **"bíp bíp"** như ngoài đời. Chặn bấm dồn: tối thiểu 0,35 giây giữa 2 lần (server 0,25 giây).
    - Người xung quanh khoảng **40 m** mới nghe. Mã âm nằm trong bảng `AM_COI` của `ServerModules/XeService`; còi riêng từng mẫu xe / còi Robux (vd "sụp sụp" #36) thêm vào bảng này sau.

### Ngày 25/11/2026
85. **Bước 3.3 – Xăng / pin** (chủ dự án chốt 25/11):
    - **Đầy bình đi được 12 km** với xe gốc (≈ 20–25 phút chạy đơn). Giữ tiền xăng / km theo bảng D5: xe số 2.300đ, xe ga 3.300đ, ga cao cấp 4.600đ, PKL 6.900đ → **đổ đầy từ cạn**: xe số 27.600đ, xe ga 39.600đ. Xe có cột "Xăng" riêng thì cùng giá đổ đầy nhưng đi xa / gần hơn: Chưa Có Bằng 50 ≈ 17 km, Retro 81 16 km, Ăn Ít Xăng 14 km, Nhẹ Tênh 13,3 km, Chiến Thần Lướt 10,9 km, Gét Gô 10 km, Pô Kêu To 9,6 km, Thả Xích 9,2 km.
    - **Xe điện** (cùng tỉ lệ tăng 9 → 12 km): Khỏi Đạp Pro 4 km / 2.000đ, Im Re Xanh 8 km / 5.000đ. Xe đạp thường không tốn xăng.
    - **Server trừ xăng theo km thật** đã chạy (cùng chỗ ghi km, #82); đứng yên không tốn. Mức xăng lưu trong bản ghi xe (`Xang`, 0–100%).
    - **Hiển thị:** vạch xăng dưới số km/h (cam < 20%, đỏ < 10%); nhắc 1 lần khi xuống dưới 20% và 10% kèm khoảng cách tới cây xăng / trạm sạc gần nhất; bản đồ nhỏ ghim ⛽ (xe điện: 🔌) gần nhất ở mép khi < 20%.
    - **Đổ xăng không xuống xe:** dừng trong **làn đổ xăng** (vạch vàng + chữ "⛽ ĐỔ XĂNG" cạnh đảo bơm có sẵn của 2 cây xăng) → nút **"⛽ Đổ đầy · giá"** giữ 0,5 giây (máy tính: giữ **E**, tay cầm X) → server kiểm tra đúng làn, đã dừng, đủ tiền, khóa chống bấm 2 lần → trừ tiền → cảnh đổ xăng 3,5 giây (camera quay ngang xe, số lít và số tiền nhảy). Không đủ tiền đổ đầy thì **đổ theo số tiền đang có**.
    - **Sạc ở trạm (tạm thời):** dừng trong làn trạm sạc (vạch xanh ở mép đường + trụ sạc trên vỉa hè cạnh trà đá) → nút "🔌 Sạc đầy (15 giây)" → **ngồi trên xe chờ 15 giây**, có nút "✖ Dừng sạc"; trả tiền lúc sạc xong, rời làn thì hủy, không mất tiền. Bước 3.4 đổi sang xuống xe cắm sạc. Sạc ở gara (chậm, nửa giá) làm cùng Gara (3.11).
    - **Hết xăng – đủ 3 cách:**
      1. **Dắt xe** 5 km/h (xe đạp điện hết pin vẫn đạp được 20 km/h).
      2. **"📞 Gọi xăng cứu hộ"** (giữ 0,5 giây): chú xe ôm mang tới sau 20 giây, đủ đi ~2 km, giá gấp đôi (xe số 9.200đ, xe ga 13.200đ); trả tiền lúc tới, tự đổ xăng trước khi tới thì không mất tiền. **Không đủ tiền thì cứu miễn phí**, tối đa 1 lần / 3 phút. Chú xe ôm chưa có hình, chỉ có thông báo (mô hình NPC ở Giai đoạn 5).
      3. **Người chơi khác "🦶 Đẩy giúp"** (đứng cách ≤ 16 studs ≈ 4,5 m): xe hết xăng đi được 15 km/h, người đẩy cũng chỉ chạy tới 15 km/h; rời xa nhau quá 7 m hơn 3 giây, có xăng lại, hoặc bấm "✋ Thôi đẩy" thì dừng. **Đẩy được ≥ 100 m thì người đẩy được thưởng 2.000đ**, tối đa 3 lần mỗi giờ (chống 2 người đẩy qua đẩy lại để kiếm tiền).
    - Server: `ServerModules/XeService` (trừ xăng, đổ xăng, sạc, cứu hộ, đẩy giúp, kiểm tra tốc độ theo xăng); dữ liệu trạm `Shared/TramXang`; thông số `ThongSoXe.NhienLieu`; client `Client/XangXe`. Remote mới `Remotes/XeThongBao` (server → client, chỉ hiển thị).
    - Công cụ thử (Studio / chủ game) trong Menu: "🔌 Tới trạm sạc", "Thử: xăng còn 5%", "Thử: hết xăng ngay", "Thử: đầy bình".
    - **Đã thử trong Studio 25/11:** Lì Đòn 30% trong làn → "Đổ đầy · 19.400đ", giữ E → trừ tiền, đầy bình, cảnh đổ xăng chạy; hết xăng → đo được ≈ 4–5 km/h, nút cứu hộ 9.200đ → 20 giây sau có 16,7% xăng, trừ đúng tiền; Im Re Xanh ở Trạm sạc Xanh 1 → sạc 15 giây, không đủ tiền thì sạc theo số tiền có. **Đẩy giúp cần 2 người: chờ chủ dự án thử.**
    - ✅ Chủ dự án đã thử xong 25/11 → **bước 3.3 xong**.

86. **Bước 3.4 – Xuống xe & lên đúng xe** (chủ dự án chốt 25/11, làm theo #46):
    - **Xuống xe = dựng chân chống:** xe đứng lại đúng chỗ (nghiêng nhẹ 7°, có chân chống), mọi người thấy; nhân vật bước xuống bên trái xe. Ngã / hồi sinh khi đang lái thì xe cũng đứng lại chỗ cũ. Mỗi người tối đa **1 xe ngoài đường**.
    - **Xe đỗ không va chạm** (người, xe khác đi xuyên được) để không ai đỗ chắn ngõ phá người khác.
    - **Lên đúng xe:** chỉ chủ xe thấy nút "🛵 Lên xe" khi đứng cách xe ≤ ~3,4 m; server kiểm tra lại (≤ 5 m, có trừ hao độ trễ mạng). Lên xe là ngồi đúng chỗ, đúng hướng xe đang đỗ.
    - **Tìm xe:** xa xe thì góc phải trên có "🔍 Tìm xe · khoảng cách" → xe **bíp bíp + nháy đèn** (mọi người nghe / thấy), **viền sáng vàng nhìn xuyên nhà + nhãn khoảng cách chỉ mình thấy** trong 12 giây. Xe đỗ luôn được tải cho chủ xe dù ở xa (StreamingEnabled).
    - **Dắt xe lại gần:** xe xa > 60 m → nút "🛵 Dắt xe lại gần", miễn phí, 60 giây / lần: server đặt xe lên đoạn đường gần người chơi nhất (theo mạng lưới đường), sát lề về phía người chơi.
    - **Tự về gara:** rời xe **10 phút** (trừ lúc đang sạc; "đang có đơn" thêm ở 3.6) hoặc thoát game → xe biến khỏi đường. Chưa có Gara thật (3.11) nên **"🛵 Lấy xe" đặt xe ngay cạnh người**.
    - **Sạc đúng thiết kế:** xe điện **đỗ trong làn trạm sạc** → đứng cạnh xe bấm "🔌 Cắm sạc (15 giây) · giá" (giữ 0,5 giây) → **đi lại tự do** trong lúc sạc (vd ra trà đá); trả tiền khi sạc xong; lên xe / dắt xe / xe về gara thì tự rút sạc, không mất tiền. Đang lái trong làn sạc chỉ nhắc "Xuống xe (⏏) rồi cắm sạc".
    - **Nhà trọ & gara (định hướng, làm ở 3.11 / 4.6, chưa chốt chi tiết; vị trí đã đổi ở #114):** 1 nhà trọ dùng chung, **sân để xe chung**; gara mỗi người là **danh sách 3 chỗ trên màn hình** (lấy xe ra sân chung); vào được phần chung (cổng, sân, quầy cô chủ trọ, cầu thang + hành lang); **không có phòng riêng để vào** (luật Mild "không gian riêng tư"): "Về phòng ngủ" là cảnh ngắn trước cửa phòng.
    - Cách làm: `ServerModules/XeService` (đỗ xe, lên xe, tìm xe, dắt xe, về gara, sạc), client mới `Client/XeDoCuaToi`; Workspace/XeDo chứa xe đỗ (`Xe_<UserId>`); Attribute `XeDoCF`, `XeSacDen`.
    - **Đã thử trong Studio 25/11:** xuống xe → xe đứng lại có chân chống, nút "Lên xe" hiện khi đứng cạnh; đi xa 80 m → "Tìm xe · 80 m" + "Dắt xe lại gần" → xe được đặt ra đường gần nhất; quay lại lên xe đúng chỗ; Im Re Xanh đỗ ở Trạm sạc Xanh 1 → cắm sạc, đi ra xa vẫn sạc, 15 giây sau tăng pin, trừ đúng tiền.
    - **Sửa lỗi 27/11:** xuống xe thì chân chống bị rời khỏi xe trên máy người chơi (do bước xuống bên trái quá sớm, máy mình kéo xe theo). Giờ client chờ server tháo xe xong mới bước xuống; server ghi lại vị trí xe đỗ thêm 1 lần sau 0,4 giây để máy nào cũng thấy xe + chân chống đúng chỗ.

### Ngày 27/11/2026
87. **Bước 3.5 – App Ship Phố, phần khung** (chủ dự án chốt 27/11, theo #42, #61, #64, #74, #77):
    - **Nút 📱 thay chỗ nút "Menu"** (góc phải trên); máy tính phím **M**, tay cầm nút Select; bấm vào bản đồ nhỏ cũng mở app ở tab Bản đồ. **Menu chỉ còn là nút nhỏ 🛠 cho công cụ thử** (Studio / chủ game). Nút "Lên xe / Lấy xe / Tìm xe" dời sang trái nút 📱.
    - **Điện thoại dọc ở góc phải dưới** (vẫn thấy phố), 4 tab: 🛵 **Đơn** (khung chờ, đơn nổ + Chợ đơn ở 3.6–3.7) · 🗺️ **Bản đồ** · 💰 **Thu nhập** (số dư, tổng km, số đơn, thời gian chạy; biên nhận + lịch sử ở 3.9) · ⚙️ **Cài đặt nhanh** (Ga giới hạn, Góc nhìn, tiếng "tít", tự hạ camera trong ngõ, giọng đọc, Dựng lại xe).
    - **Bản đồ lớn trong app:** kéo để di chuyển, chụm 2 ngón / lăn chuột / nút + − để phóng to (0,6× – 4×), nút 📍 về chỗ mình; mũi tên vị trí, **🛵 chỗ xe đang đỗ**, tuyến chỉ đường xanh viền trắng + ghim 📦 / 🏠; biểu tượng điểm chức năng (🍜 🛒 💎 ⛽ 🔌 🍵 🔧 🏠 🏍️ 🏫 🏥…), chạm để xem tên + địa chỉ (không đặt điểm đến, #64). Bản đồ cũ toàn màn hình của công cụ thử bỏ.
    - **Nền bản đồ:** giữ #42 "ảnh vẽ sẵn" nhưng công cụ của Claude **không tải ảnh lên Roblox thay chủ dự án được**, nên app **tạm vẽ bằng nét** (≈ 1.600 đối tượng, vẽ 1 lần khi mở; chỉ đặt lại vị trí khi kéo / phóng). Khi cần (đo FPS điện thoại ở 6.5 thấy nặng, hoặc muốn đẹp hơn) thì Claude xuất 4 ô ảnh PNG, chủ dự án Import vào Studio, ghi mã vào `MaTaiNguyen.BAN_DO_O` là app tự dùng ảnh.
    - **Bản đồ nhỏ hiện cả khi đi bộ** (mờ hơn), xoay theo hướng camera.
    - **Tìm đường tách ra `Shared/TimDuong`** (dùng chung client + server): OrderService (3.6) dùng để tính quãng đường, thời gian cho phép theo đường đi thật. Đo thử: tuyến 972 m tìm trong ≈ 9 mili giây.
    - **Giọng đọc chỉ đường:** Roblox chưa có giọng đọc tự động tiếng Việt (Text-to-Speech hiện có tiếng Anh, Tây Ban Nha, Đức, Ý, Pháp, Trung, Hindi, Nhật, Ả Rập, Hàn, Bồ Đào Nha) → **chủ dự án tự thu 12 câu** giọng Hà Nội (phương án A). Báo ở ~100 m trước chỗ rẽ và lúc sắp rẽ (~20 m), quay đầu, tìm lại đường, tới quán / tới nơi giao. Câu nào chưa có thì phát tiếng "ting". Tắt được trong Cài đặt.
    - **File cấu hình tài nguyên duy nhất** `Shared/MaTaiNguyen` (đúng #75): mã giọng đọc, ô ảnh bản đồ; Gamepass / sản phẩm Robux thêm ở Giai đoạn 7.
    - Tiếng "tít" vượt tốc độ giờ theo cài đặt `TiengVuot` (tắt được trong app).
    - Cách làm: `Client/ShipPho`, `Client/GiongDoc`, `Shared/TimDuong`, `Shared/MaTaiNguyen`; sửa `Client/LaiThuXe`, `Client/XeDoCuaToi`.
    - **Đã thử trong Studio 27/11:** phím M mở app, bản đồ hiện hồ, đường theo màu, tên phố, mũi tên vị trí; nhận đơn thử thì tuyến xanh hiện trên bản đồ app; tìm đường dùng chung chạy đúng. **Chờ chủ dự án thử trên điện thoại + thu giọng.**

88. **Giọng chỉ đường kiểu Google Maps** (chủ dự án chốt 27/11, **thay phần "12 câu" của #87**):
    - **Ghép mẩu như GPS ngoài đời:** khoảng cách + hướng + tên phố, ví dụ "Sau hai trăm mét, rẽ phải vào Hàng Bạc", "Rẽ trái vào Mã Mây, sau đó rẽ phải vào Hàng Đào", "Sau một trăm mét, quán ở bên phải", "Hãy quay đầu xe", "Đang tìm đường khác".
    - **Mỗi chỗ rẽ đọc tối đa 3 lần:** khoảng 300–500 m ("Sau năm trăm / ba trăm mét…"), khoảng 50–200 m, và lúc sắp rẽ (~30 m). Vừa nhận đường đã sát chỗ rẽ thì chỉ đọc câu lúc rẽ. 2 chỗ rẽ cách nhau ≤ 60 m thì đọc gộp "…, sau đó rẽ…". Gần tới nơi mà không còn chỗ rẽ: báo quán / nơi giao ở bên trái hay phải.
    - **Thêm rẽ chếch** (rẽ nhẹ 35–60°): "chếch sang trái / phải", biển chỉ đường hiện ↖ / ↗.
    - **Giọng:** chủ dự án tự thu (giọng Hà Nội thật, không lo bản quyền) theo **"KỊCH BẢN THU GIỌNG CHỈ ĐƯỜNG.md"**: File 1 **22 mẩu câu**, File 2 **133 tên phố** ("vào Hàng Bạc"…; ngõ đọc "vào ngõ…"; "Hướng đi Trần Quang Khải" đọc chung với Trần Quang Khải; lối đi nội bộ, đường không tên thì không đọc tên).
    - **Chỉ 2 file âm thanh** (đủ trong giới hạn tải âm thanh miễn phí của Roblox): game phát đúng đoạn của từng mẩu (Sound.PlaybackRegion). Claude dùng công cụ `CongCu/GiongDoc/cat_giong.py` cắt câu theo khoảng lặng, bỏ câu đọc sai (im ≥ 3 giây rồi đọc lại), chỉnh âm lượng đều, ghép thành `GiongCau.ogg` + `GiongPho.ogg` và sinh `Shared/GiongDocDoan` (vị trí từng mẩu). Chủ dự án Import 2 file vào Studio, mã ghi ở `Shared/MaTaiNguyen.GIONG_DOC` (`cau`, `pho`).
    - Câu mới cắt ngang câu cũ; cùng 1 câu không đọc lại trong 6 giây; thiếu mẩu nào thì bỏ mẩu đó, không có giọng thì phát "ting". Tắt giọng trong app là im ngay.
    - Cách làm: `Client/GiongDoc` (ghép mẩu), `Client/LaiThuXe` (`giongRe`, `benCua`), danh sách câu ở `CongCu/GiongDoc/danh_sach.py` (nguồn duy nhất).
    - **Đã thử trong Studio 27/11:** phát đúng đoạn và nối mẩu liền nhau (thử bằng file âm có sẵn); đơn thử → "Bắt đầu chỉ đường" → "Sau một trăm mét, đi thẳng vào Hàng Dầu" → tới gần: "Đi thẳng vào Hàng Dầu"; 135/136 tên đường có câu đọc. **Chờ chủ dự án thu giọng.**

89. **Giọng chỉ đường bằng giọng máy, không thu âm** (chủ dự án chốt 27/11, **thay phần "chủ dự án tự thu" của #88**; cách đọc kiểu GPS của #88 giữ nguyên):
    - **Giọng:** Piper **"vi_VN-vais1000-medium"** (giọng nữ miền Bắc, chạy trên máy của Claude, miễn phí). Dữ liệu huấn luyện VAIS-1000 giấy phép **CC BY 4.0** → **bắt buộc ghi công** trong màn Credits (6.x): "Giọng chỉ đường: Piper (rhasspy), dữ liệu VAIS-1000 (CC BY 4.0)". Lưu ý: mẫu giọng này được tinh chỉnh từ 1 mẫu tiếng Anh (lessac) có giấy phép dữ liệu dành cho nghiên cứu, nên giấy phép không hoàn toàn "sạch" 100%; nếu sau này muốn chắc chắn thì thay bằng giọng thu thật hoặc dịch vụ đọc chữ có hợp đồng thương mại — chỉ cần thay 2 file âm thanh, không sửa code.
    - **Câu đổi cho máy đọc rõ hơn** (đo bằng máy nghe tiếng Việt zipformer-vi): "**Còn** hai trăm mét **nữa**, rẽ trái" thay "Sau hai trăm mét"; "**rẽ nhẹ** sang trái / phải" thay "chếch sang"; "Bạn đã **đến** nơi", "Đã **đến** quán / nơi giao".
    - **Cách tạo:** mỗi mẩu được máy đọc **trong cả câu mồi** (vd "Còn hai trăm mét nữa, rẽ trái vào Hàng Bạc.") rồi cắt đúng các chữ cần lấy theo vị trí từng âm → tự nhiên hơn đọc lẻ. File 1 có **56 mẩu** (5 khoảng cách × 6 hướng + 6 hướng lúc rẽ + 6 "sau đó…" + 8 "quán / nơi giao ở bên…" + 6 câu riêng), File 2 có **133 tên phố**. Máy nghe lại: câu ghép trong game rõ ngang câu máy đọc liền (khoảng 80% chữ khớp, lệch chủ yếu ở dấu thanh tên phố). Công cụ `CongCu/GiongDoc/tao_giong_may.py` (+ `asr.py` để nghe lại), file ra `CongCu/GiongDoc/Ra/GiongCau.ogg`, `GiongPho.ogg`, `bao_cao.txt`.
    - **Đã tải lên Roblox 27/11** bằng Open Cloud (chủ dự án cho phép `asset:read`, `asset:write` và thư mục `CongCu/GiongDoc/Ra` trong Assistant Settings → MCP Permissions): **GiongCau = 86883302827531**, **GiongPho = 81648606882178**, ghi ở `Shared/MaTaiNguyen.GIONG_DOC`. Lúc tải Roblox đang duyệt (Reviewing); trong Studio đã phát được. Đã thử: đơn thử → "Bắt đầu chỉ đường" → "Còn một trăm mét nữa, đi thẳng" + "vào Hàng Dầu" phát nối liền. Làm lại giọng: chạy lại `tao_giong_may.py` rồi tải lên lại (mã mới).
    - "KỊCH BẢN THU GIỌNG CHỈ ĐƯỜNG.md" và `cat_giong.py` giữ lại cho trường hợp sau này muốn thay bằng giọng người thật.

90. **Giọng chỉ đường bớt nói + đọc mượt hơn; sửa phím thử O / N** (chủ dự án góp ý khi thử 27/11, sửa một phần #88):
    - **Chỉ đọc khi sắp sang phố mới:** mỗi chỗ rẽ đọc **đúng 1 lần**, khoảng **8 giây trước khi tới** (hoặc khi còn ≤ 60 m), vd "Còn một trăm mét nữa, rẽ phải vào Hàng Bạc." Đang chạy trên cùng 1 phố thì im. **Đi thẳng sang phố khác tên** (phố cổ đổi tên liên tục) **không đọc**. Bỏ các lần báo sớm 300–500 m / 200 m của #88. Vẫn giữ: 2 chỗ rẽ sát nhau đọc gộp "…, sau đó rẽ trái vào …"; "Hãy quay đầu xe", "Đang tìm đường khác", "Còn một trăm mét nữa, quán ở bên phải", "Đã đến quán / nơi giao".
    - **Đọc mượt hơn:** mỗi "hướng + tên phố" là **1 câu liền** do máy đọc cả câu ("Rẽ trái vào Hàng Bạc."), chỉ ghép ở chỗ ngắt dấu phẩy ("Còn hai trăm mét nữa," + "Rẽ trái vào Hàng Bạc."), không ghép giữa câu nữa. Khoảng nghỉ giữa các câu trong file giảm 0,25 → 0,15 giây.
    - **5 file âm thanh** (đã tải lên 27/11, mã ở `Shared/MaTaiNguyen.GIONG_DOC`): `cau` 97690526730884 (23 mẩu), `re_trai` 131640372556522, `re_phai` 93034562407342, `cheo_trai` 113403322009742, `cheo_phai` 97423726022470 (mỗi file 133 câu, dài 2,7–4,1 phút). 2 file bản 1 của #89 (86883302827531, 81648606882178) không dùng nữa.
    - **Phím thử O / N** (chỉ Studio / chủ game): trước đây chỉ chạy khi đang ngồi trên xe và không có đơn thử dở → bấm không thấy gì. Giờ: đang đi bộ thì hiện nhắc "Lên xe trước (phím L)…"; đang có đơn thử dở thì O bỏ đơn cũ, gọi đơn mới; N khi chưa có đơn thì nhắc "bấm O trước".
    - Cách làm: `CongCu/GiongDoc/danh_sach.py` (HUONG, MAU_RE), `tao_giong_may.py`; `Client/GiongDoc` (`GiongDoc.Re(huong, tenPho)`), `Client/LaiThuXe` (`giongRe`, `nhacThu`).

91. **Bật / tắt nhận đơn: tự động là chính + công tắc "Nghỉ"** (chủ dự án chốt 27/11, phương án Claude đề xuất; dùng cho OrderService 3.6):
    - **Game tự tạm dừng nổ đơn** khi: đang đi bộ / chưa lên xe, đang chạy 1 đơn, đang đổ xăng / sạc / hết xăng chờ cứu hộ, đang bị CSGT kiểm tra (sau này thêm: ngồi trà đá 4.5, xem phim 1.3). Đủ điều kiện liên tục **6–12 giây** thì nổ 1 đơn (chờ cân bằng ở 6.7).
    - **Công tắc "Nghỉ":** chấm tròn ở góc nút 📱 — **xanh = đang nhận đơn, xám = đang nghỉ**; chạm chấm để đổi (vùng chạm 26 px), hiện dòng báo ngắn dưới 📱. Trong app 📱 tab Đơn có công tắc "🛵 Nhận đơn mới" tương tự. **Mỗi lần vào game mặc định ĐANG NHẬN** (không lưu) để người mới không phải tìm nút.
    - **Bỏ qua 3 đơn liền** → nhắc "Đang bận? Chạm chấm xanh ở 📱 để nghỉ nhận đơn", không phạt.
    - Chợ đơn (3.7) vẫn xem / chọn được khi đang nghỉ. Server chỉ phát đơn cho người đang nhận (đỡ tải phòng 15–20 người).
    - **Đã làm bản thử 27/11** (`Client/ShipPho`: `ShipPho.DatNghi`, `ShipPho.Nhac`; `Client/LaiThuXe`: vòng tự nổ đơn, `GD.nghiDon`, `GD.boQuaLien`): đơn thử tự nổ trên máy người chơi, chưa có tiền công. Bước 3.6 chuyển việc phát đơn lên server, giữ nguyên các điều kiện. Đã thử trong Studio: lên xe ~10 giây có đơn nổ; để 3 đơn hết giờ thì hiện câu nhắc; chấm xanh hiện đúng.

92. **Bỏ qua đơn: chỉ thưởng, không phạt — "Chuỗi nhận đơn"** (chủ dự án chốt 27/11, phương án Claude đề xuất; **giữ nguyên #42** "bỏ qua không bị phạt"; làm ở OrderService 3.6, server tính tiền):
    - Mỗi lần **nhận** đơn nổ (không bỏ qua) thì chuỗi +1; trên thẻ đơn hiện **🔥 Chuỗi N**. **Đủ 5 đơn liên tiếp** → đơn thứ 5 được **+10% tiền công** (hoặc điểm Chăm Chỉ, chốt ở 6.7), rồi chuỗi tính lại.
    - **Bỏ qua 1 đơn chỉ mất chuỗi**, không trừ tiền / không giảm đơn. Đang nghỉ (chấm xám) hoặc game tự tạm dừng thì **không tính là bỏ qua**.
    - **Nhận rồi hủy giữa chừng:** mất chuỗi + **60 giây không nổ đơn mới**, không trừ tiền.
    - Tab 💰 Thu nhập hiện **"Tỉ lệ nhận đơn"** cho giống app thật, chỉ để xem, không ảnh hưởng gì.
    - Lý do: nhãn Mild nhiều người chơi nhỏ tuổi, điện thoại dễ bấm trượt; khuyến khích chạy liên tục bằng thưởng chứ không ép bằng phạt. Con số 5 đơn / +10% cân bằng lại ở 6.7.

93. **Kế hoạch bước 3.6 – OrderService** (chủ dự án chốt 27/11):
    - **Làm thành 1 vòng đơn thật chơi trọn được:** server tạo đơn cho từng người (quán gần 80–170 m, nhà khách có số nhà, quãng đường theo đường đi thật bằng `Shared/TimDuong`, món hợp loại xe), **tiền công đúng công thức D5** (hệ số chốt lúc nhận), thời gian cho phép theo #78, sao khách (#60), ~40% COD; phát đơn theo #91, chuỗi nhận đơn #92; lấy / giao hàng **server kiểm tra vị trí và thời gian tối thiểu**; **giao xong server cộng tiền thật**, tăng số đơn, biên nhận gọn; **vạch an toàn** 💥💧🐔 do server đo phanh gấp / va chạm. Phím O trong Studio vẫn gọi đơn ngay.
    - **Đồng hồ thế giới bản tối giản làm luôn ở 3.6** (24 phút = 1 ngày, chung server; chỉ tính giờ, chưa có ngày / đêm, mưa — làm ở 4.1) để giờ bán món và hệ số cao điểm ×1,2 / đêm khuya ×1,15 chạy đúng ngay.
    - **Hủy đơn đã nhận theo #92** (mất chuỗi + 60 giây không có đơn), **thay cho LỘ TRÌNH mục D5.6** (bỏ "giảm điểm uy tín, ít đơn giá trị"); đã sửa LỘ TRÌNH.
    - **40 món Bản 1.0:** Claude chọn, chủ dự án duyệt → tài liệu **"DANH SÁCH 40 MÓN BẢN 1.0.md"** (21 đồ ăn · 12 tạp hóa · 7 hàng giá trị; 15 món gắn phố; mỗi món gắn điểm lấy hàng có sẵn; giờ bán theo giờ game). ✅ Chủ dự án đã duyệt 27/11.
    - **Đã làm 27/11:**
      - `Shared/MonHang` (40 món, sinh từ `CongCu/DonHang/gen_mon.py`), `Shared/DongHoTheGioi` (giờ game, hệ số cao điểm / đêm khuya), `ServerModules/CauHinhDon` (mọi con số của đơn ở 1 chỗ để cân bằng ở 6.7), `ServerModules/OrderService` (tạo đơn, phát đơn, nhận / bỏ qua / hủy, lấy / giao, vạch an toàn, trả tiền). Client `Client/LaiThuXe` chỉ hiển thị đơn server gửi và báo "đã tới nơi"; server tự kiểm tra lại.
      - Remote mới `Remotes/DonYeuCau` (client → server: Nghi, Nhan, BoQua, Huy, LayHang, GiaoHang; GoiThu chỉ Studio / chủ game; tối đa 20 lần / 5 giây) và `Remotes/DonThongBao` (server → client, chỉ hiển thị).
      - **Chỗ lấy hàng:** ưu tiên quán cách 80–170 m (286–607 studs); chỗ đứng xa quán (vd lúc mới vào game) thì nới dần 250 m → 500 m → cả khu.
      - **Chống gian lận:** lấy / giao phải đứng cách cửa ≤ 80 studs hoặc chỗ đỗ ≤ 35 studs; tới nhanh hơn 1,25 lần tốc độ xe thì không nhận và ghi cảnh báo. Giao xong server bỏ đơn ra **trước** khi trả tiền nên bấm 2 lần chỉ trả 1 lần.
      - **Tạo đơn không làm khựng server:** mỗi lần tìm đường ~2 ms (chậm nhất ~16 ms), giữa các lần tìm đường nhường khung hình (trước đó dồn 1 lần tới 43 ms); không tạo chồng 2 đơn cho 1 người.
    - **Đã thử trong Studio 27/11:** đơn tự nổ sau ~6–12 giây khi đang lái (vd "☕ Cà phê trứng · 26.500đ · 520 m · ⏱ 6:07"); O gọi đơn, N nhận → server ghi đơn đang chạy, 🔥 Chuỗi 1; lấy hàng → giao hàng (bấm giao 2 lần) → **cộng đúng 1 lần 45.300đ**, số đơn đã giao +1, biên nhận đủ dòng (phí cơ bản + km, các hệ số, tiền thu hộ ghi riêng "không vào ví", thời gian / cho phép); dừng rồi chơi lại vẫn còn tiền. Hủy đơn → mất chuỗi + khóa 60 giây; bỏ qua → mất chuỗi; để đơn quá 15 giây → tự bỏ qua. Nút thử 🛠 / phím O cố ý không bị khóa 60 giây (chỉ để thử).
    - **Còn thiếu, làm ở bước sau:** hiệu ứng 📦 cồng kềnh / ⚖️ nặng lên xe; xe đạp đôi khi nhận quãng giao hơi dài hơn dải (chọn gần đúng nhất trong 6 lần thử); thời gian cho phép chưa cộng tắc đường (Giai đoạn 4). ⏳ **Chờ chủ dự án chạy thử trọn 1 đơn bằng xe thật.**
    - Để bước sau: Chợ đơn (3.7), gọi cửa / cầu thang (3.8), biên nhận chi tiết (3.9), bom hàng (3.10), tắc đường (Giai đoạn 4).

### Ngày 28/11/2026
94. **Bản đồ nhỏ và bản đồ to – giữ 2 kiểu xoay, sửa cho dễ nhìn** (chủ dự án chốt 28/11, phương án Claude đề xuất; bổ sung #77, #87):
    - Chủ dự án thấy 2 bản đồ "ngược nhau". Đã kiểm tra code và toạ độ thật (Đồng Xuân ở phía Bắc, Tràng Tiền ở phía Nam): **cả 2 đều đúng**. Bản đồ nhỏ **xoay theo hướng xe** (phía trước luôn ở trên), bản đồ to **Bắc luôn ở trên**, giống Google Maps. Khi xe đi về phía Nam thì 2 bản đồ trông lật 180° so với nhau.
    - **Giữ nguyên 2 kiểu xoay**: bản đồ nhỏ dùng lúc lái (rẽ trái trên bản đồ là rẽ trái ngoài đường), bản đồ to dùng lúc xem toàn khu (đứng yên mới dễ nhớ đường).
    - **Bản đồ to sửa 3 chỗ:** ẩn **đoạn tuyến đã đi qua** (trước vẽ cả đoạn từ quán tới chỗ xe nên trông như đường đi ngược, đây là chỗ gây nhầm chính); thêm **kim chỉ Bắc** (▲ B đỏ) ở góc trái trên; **mũi tên vị trí to hơn** (28 px) có quầng xanh mờ như bản đồ nhỏ.
    - Tuỳ chọn "Bắc luôn ở trên" cho bản đồ nhỏ **để dành bước 6.2 Cài đặt**, chỉ thêm nếu chơi thử (6.6) có người thấy khó nhìn.
    - Cách làm: `Client/ShipPho` (`catTuyenDaDi`, `datNet`, kim Bắc, quầng sáng), `Client/LaiThuXe` (`GD.quangDaDi` = quãng đã đi trên tuyến). Đã thử trong Studio 28/11: chạy 4 giây thì đoạn phía sau xe ẩn, kim Bắc và mũi tên mới hiện đúng.
    - ⚠️ Phần "bản đồ to Bắc luôn ở trên" đã đổi ở #95.
95. **Bản đồ to xoay theo hướng nhìn, giống hệt bản đồ nhỏ** (chủ dự án yêu cầu 28/11 sau khi thử, **sửa #94** phần "giữ 2 kiểu xoay"):
    - Bản đồ to dùng **đúng góc xoay của bản đồ nhỏ** (theo hướng camera; lúc đi bộ cũng vậy) → 2 bản đồ luôn cùng chiều, phía trước luôn ở trên, mũi tên vị trí chỉ lên.
    - **Kim chỉ Bắc** (▲ B đỏ, hình tròn góc trái trên) xoay theo để luôn chỉ đúng hướng Bắc, như kim đỏ trên viền bản đồ nhỏ.
    - **Biểu tượng quán / điểm** nằm ở lớp riêng không xoay: luôn đứng thẳng, chạm đúng chỗ; chỉ hiện điểm trong khung. **Tên phố tự lật** khi bị ngược chữ.
    - **Kéo bản đồ** vẫn đi đúng chiều ngón tay dù bản đồ đang xoay; nút 📍 về chỗ mình như cũ. Giữ: ẩn đoạn tuyến đã đi (#94), mũi tên to + quầng xanh.
    - Cách làm: `Client/ShipPho` (khung `Xoay` cỡ 0 đặt giữa khung chứa tờ bản đồ, `lechKhung`, `latTenPho`, `datDiem`, lớp `LopDiem`), `Client/LaiThuXe` (`GD.gocBanDoNho`). Đã thử trong Studio 28/11: rẽ trên Đinh Tiên Hoàng → 2 bản đồ cùng chéo, hồ cùng phía, tuyến xanh + ghim 📦 cùng hướng; nét bị cắt gọn trong khung; Output không lỗi.
96. **Đơn hàng nằm trong app Ship Phố khi mở điện thoại** (chủ dự án chốt 28/11, phương án Claude đề xuất; phần đầu của bước 3.7, bổ sung #74):
    - Giống app shipper ngoài đời: **mở 📱 thì mọi thông tin đơn nằm trong điện thoại**, thẻ đơn nổi bên ngoài tự ẩn (trước đây thẻ ngoài bị điện thoại che một nửa). **Đóng 📱** thì thẻ ngoài như cũ (#74: thẻ gọn 2 dòng góc phải trên, tự mở đầy đủ 4 giây).
    - **Tab Bản đồ:** đang chạy đơn thì có **dải đơn gọn 2 dòng** trên đầu (vd "📦 Lấy: Bánh mì Phố Cổ · 1,1 km · còn 4:07"), bản đồ lùi xuống nhường chỗ; chạm dải → sang tab Đơn.
    - **Tab Đơn:** thẻ đơn đầy đủ (món, quán, người nhận, thu hộ / đã thanh toán, quãng đường, thời gian, ghi chú khách, vạch an toàn, nút Hủy đơn); "Thu gọn" → về tab Bản đồ. Chưa có đơn thì hiện "📭 Chưa có đơn mới".
    - **Đơn nổ khi đang mở app** (ở tab nào cũng vậy): thẻ đơn hiện ngay trong điện thoại, đè nửa dưới màn hình, có Nhận / Bỏ qua + đếm ngược 15 giây. **Biên nhận giao xong** cũng hiện trong điện thoại.
    - Chữ thẻ trong app nhỏ lại 18% cho vừa màn hình điện thoại; bề ngang thẻ tự khớp app theo cỡ màn hình.
    - Cách làm: dùng **chính thẻ đơn cũ** (không làm 2 bản), `Client/LaiThuXe` chuyển thẻ vào đúng chỗ mỗi khung hình (`GD.datTheDon`, `GD.hienDay` / `GD.hienGon`); `Client/ShipPho` có 3 chỗ đặt: `ODon` (tab Đơn), `ONo` (đè nửa dưới), `DaiDon` (đầu tab Bản đồ) + `ShipPho.KhungDon`, `Tab`, `DatDai`, `CoDon`.
    - **Đã thử trong Studio 28/11:** mở 📱 rồi gọi đơn → thẻ đơn nổ hiện trong điện thoại vừa khít; bấm N → dải 2 dòng hiện trên bản đồ, thẻ ngoài ẩn; đóng 📱 → thẻ gọn ngoài hiện lại; Output không lỗi. Chưa thử bằng chạm (công cụ của Claude không bấm chuột được): chạm dải → tab Đơn, nút Hủy / Thu gọn trong app.
    - Bước 3.7 còn lại: tab **Chợ đơn** (tự chọn đơn) → đã làm ở #97.
97. **Tab Chợ đơn – tự chọn đơn** (chủ dự án chốt 28/11, phương án Claude đề xuất; xong bước 3.7, làm cụ thể #42):
    - Ngoài đời có 2 kiểu: đơn tự nổ (GrabFood, ShopeeFood) và danh sách đơn tự chọn (kiểu Lalamove). Game có cả hai; khác đời thật ở chỗ **mỗi người 1 danh sách riêng** (#42), không tranh đơn với người khác.
    - **Tab 🏪 Chợ đơn** trong 📱 (app giờ có 5 tab: Đơn · Chợ đơn · Bản đồ · Thu nhập · Cài đặt): **5 đơn** xếp theo **quán gần nhất**; mỗi dòng có món, tiền công, khoảng cách tới quán (đường chim bay, tự cập nhật khi chạy), tên quán, quãng giao, thời gian cho phép, 💳 / 💵, sao khách, 📍 đặc sản, ⌛ thời gian còn lại + nút **Nhận**.
    - Mỗi đơn ở chợ **khoảng 3 phút** (150–210 giây, lệch nhau) rồi tự thay đơn mới; nút **🔄 Làm mới** tối đa 1 lần / 10 giây.
    - **Luật:** mỗi lúc chỉ chạy 1 đơn (đang chạy thì chỉ xem); **phải đang ngồi trên xe mới nhận** (đi bộ vẫn xem được); **tiền công như đơn nổ**; **chuỗi 🔥 chỉ tính với đơn nổ** — nhận ở chợ không cộng, không làm mất chuỗi; **đang nghỉ (chấm xám) vẫn nhận được**; vừa hủy đơn thì 60 giây cũng không nhận ở chợ được (#92); đang có đơn nổ mà nhận ở chợ thì đơn nổ bị rút, không tính bỏ qua.
    - Nhận ở chợ: server **tính lại quãng tới quán + thời gian cho phép từ chỗ đang đứng** (đơn vào chợ từ lúc mình còn ở chỗ khác), rồi app tự chuyển sang tab Bản đồ chỉ đường.
    - Server giữ danh sách (`OrderService`: `napCho`, `guiCho`, lệnh `ChoXem` / `ChoMoi` / `NhanCho`; `taoDon(player, true)`); client chỉ gửi mã đơn; số liệu ở `CauHinhDon` (`SO_DON_CHO`, `HET_HAN_CHO_TU/DEN`, `CHO_LAM_MOI`, `CHO_XEM_CACH`). Client: `Client/ShipPho` (`taoTabCho`, `veCho`, `capNhatCho`), `Client/LaiThuXe` (sự kiện `DaNhanCho`, `GD.coDonChay`).
    - **Đã thử trong Studio 28/11:** mở tab → có danh sách sau ~0,5 giây; đang đi bộ hiện "Lên xe để nhận đơn", nút mờ; lên xe bấm Nhận → server ghi đơn đang chạy (chuỗi giữ nguyên, đang nghỉ vẫn nhận được), app chuyển sang Bản đồ có đường + dải đơn; nhận thêm đơn khi đang chạy bị từ chối; Output không lỗi.
    - **Hạn chế biết trước:** ở chỗ vắng quán (vd chỗ xuất hiện lúc vào game) chợ chỉ có 2–3 đơn vì không để trùng món + quán; chạy vào phố cổ thì đủ 5. Cân bằng số đơn / thời gian ở 6.7.
98. **Bước 3.8 phần 1 – Xuống xe, đi bộ tới cửa lấy / giao hàng** (chủ dự án chốt 28/11, phương án Claude đề xuất; làm theo #44, #54; phần 2 = nhà tập thể, làm sau):
    - **Bắt buộc dừng và xuống xe**: tới gần quán / nơi giao chỉ hiện nút **⏏ Xuống xe** (bỏ kiểu dừng xe là tự lấy / giao của bản tạm). Xuống xe thì xe dựng chân chống (#86), **đơn đang chạy giữ nguyên** (trước đây xuống xe là mất đơn trên máy người chơi — đã sửa; đơn đang nổ chưa nhận thì vẫn bị rút).
    - **Vòng sáng** (cam = quán, xanh lá = nhà khách) trên vỉa hè trước cửa, phập phồng nhẹ cho dễ thấy; chỉ người chơi đó thấy. Đứng trong vòng (~2,8 m) thì hiện nút **"📦 Giữ để lấy hàng"** / **"🔔 Giữ để gọi cửa"**: giữ 0,5 giây (máy tính: giữ **E**, tay cầm: giữ **X**; phím E lúc lái xe vẫn là đổ xăng).
    - **Chủ quán đứng chờ sẵn** (chủ dự án yêu cầu sau khi thử, 28/11): đang tới quán, còn cách ~55 m thì chủ quán (áo cam) đã **đứng trước cửa ôm sẵn hộp hàng** (cỡ / màu theo loại hàng), quay mặt ra phía shipper. Giữ E lấy hàng → hộp chuyển sang tay shipper, chủ quán nói 1 câu (~3 giây) rồi đi vào.
    - **Sửa 28/11:** điểm quán trong `DiemKhu1` nằm đúng trên mặt tường nhà, bản đầu đặt chủ quán lùi vào trong nên bị khuất trong tường (80/82 điểm). Giờ server dò mặt tường lúc mở game: **chủ quán đứng ngoài tường ~0,4 m** (hàng vỉa hè có quầy / ô / biển thì đứng lệch sang cạnh quầy), **vòng sáng ngoài tường ~1,2 m**. Khoảng cách lúc đi bộ hiện từng mét (trước bị làm tròn 10 m thành "0 m").
    - **Khách chờ sẵn** (chủ dự án yêu cầu 28/11 chiều): đang đi giao, còn cách cửa ~33 m thì **khách đã ra đứng chờ trước cửa** (như ngoài đời shipper gọi điện báo sắp tới). Gọi cửa / giao xong thì khách nói câu cảm ơn (~3 giây) rồi vào; server từ chối thì khách vẫn đứng chờ để gọi lại.
    - **Cảnh khi giao**: khách ra đứng ở cửa, nói 1 câu (vd "Hàng của em đây, đi cẩn thận nhé!", "Đúng món rồi, cảm ơn em!"). Người khối thô, chỉ người chơi đó thấy; mô hình đẹp ở Giai đoạn 5. Không vào trong nhà khách (#44, #54).
    - **Hàng trên tay**: lấy hàng xong, lúc đi bộ thì nhân vật ôm hộp hàng trước ngực (server gắn, mọi người cùng thấy; màu / cỡ theo loại hàng); lên xe thì hàng vào thùng (hộp ẩn). **Hàng ⚖️ nặng / 📦 cồng kềnh: hộp to hơn, đi bộ chậm còn 80%.**
    - **Dáng bê hàng** (chủ dự án yêu cầu 28/11): **2 tay đưa ra trước đỡ hai bên hộp**, không vung tay khi đi; mọi người cùng thấy. Server gắn thuộc tính `DangBeHang` cho nhân vật; mỗi máy đặt góc khớp vai / khuỷu (bước `Stepped`, sau hoạt ảnh) cho mọi nhân vật đang bê hàng. Lưu ý kỹ thuật: avatar Roblox mới dùng khớp **AnimationConstraint** (không còn Motor6D) và tự dựng lại khớp nên không đổi C0 được; code nhận cả 2 loại khớp. Đã đo: 2 bàn tay ở 2 bên hộp, giữ yên khi đi.
    - **Thanh bước trên thẻ đơn**: ① Tới quán › ② Lấy hàng › ③ Tới nơi giao › ④ Gọi cửa (bước đang làm màu cam). Đi bộ mà còn xa cửa (> ~22 m) thì vẫn là bước "tới…", nhắc **"🛵 Lên xe chạy tới quán / nơi giao"**; gần cửa thì nhắc "🚶 Đi bộ tới vòng sáng · còn x m". Đi bộ vẫn đếm giờ, thẻ gọn ghi khoảng cách tới cửa.
    - **Server kiểm tra**: lấy / giao chỉ được khi **không ngồi trên xe** và đứng cách chỗ gọi cửa ≤ 14 studs (~4 m, trừ hao trễ mạng); giữ kiểm tra thời gian tối thiểu. Còn ngồi trên xe → báo "Xuống xe rồi đi bộ tới cửa".
    - **Thời gian cho phép +40 giây** cho phần đi bộ ở 2 đầu (`C.THEM_GIAY_DI_BO`); thu nhập mỗi phút giảm nhẹ, cân bằng ở 6.7.
    - Lúc đi bộ thẻ đơn lùi xuống dưới nút "Tìm xe" / "Dắt xe lại gần" (trước đây bị đè).
    - Cách làm: module mới `Client/GiaoTanCua` (vòng sáng, nút giữ, phím E / X, cảnh ngắn); `Client/LaiThuXe` (`GD.vietChuDon`, `GD.capNhatDonDiBo`, nút ⏏ Xuống xe, không xóa đơn khi xuống xe, vị trí thẻ đơn); `ServerModules/OrderService` (`dungTruocCua`, `capNhatHangTay` / `boHangTay`, điểm `cua` / `trong` cho mỗi quán / nhà gửi kèm đơn); `CauHinhDon` (`KC_GOI_CUA`, `THEM_GIAY_DI_BO`, `DI_BO_NANG`).
    - **Đã thử trong Studio 28/11:** còn trên xe gửi lấy hàng → bị từ chối; xuống xe → thẻ đơn còn, vòng sáng nằm sát vỉa hè, nhắc đúng; đứng trong vòng giữ E → lấy hàng, chủ quán ra nói, hộp hàng lên tay, thanh bước sang ③; tới nhà khách giữ E → khách ra cửa "Đúng món rồi, cảm ơn em!", cộng tiền, số đơn +1, hộp rời tay; Output không lỗi. **Chưa thử:** chạy thật bằng xe + đi bộ vào cửa trên điện thoại (anh thử), người khác có thấy hộp hàng không (cần 2 người).
99. **Biển tên phố không còn lẫn vào tường nhà** (chủ dự án phát hiện khi chơi thử 28/11):
    - Vị trí biển lấy theo góc ngã tư trên bản đồ (`Shared/NhaKhu1.bien`) nên **66/387 biển** (52 cột) cắm vào tường nhà, chữ bị che; 40 cột đứng giữa lòng đường ở chỗ bo góc.
    - Sửa trong công cụ dựng bản đồ `ServerModules/DungKhu1` (`TimChoBien`, `DatNhaChoBien`): biển chạm nhà hoặc đứng trên lòng đường thì tìm **chỗ trống trên vỉa hè gần nhất** (16 hướng, tối đa ~4 m), không có vỉa hè thì chỗ không chạm nhà gần nhất. Dựng lại bản đồ vẫn giữ đúng.
    - Đã chạy cho bản đồ hiện tại và lưu place (bản 174): **0 biển / cột lẫn tường**, 369/387 cột trên vỉa hè, 17 cột ở ngõ không có vỉa hè (đứng mép đường), 1 trên nền khu đất.
    - **Biển gắn trên đỉnh cột** (chủ dự án phát hiện 28/11: cột xuyên qua giữa biển che chữ): đỉnh cột dừng ngay mép dưới biển, như biển tên đường ở Hà Nội. Đã sửa cả 387 cột + công cụ dựng, lưu place (bản 175).
100. **Bước 3.8 phần 2 – Giao tận tầng nhà tập thể** (chủ dự án chốt 28/11, phương án Claude đề xuất; làm theo #44, #54):
    - **Khoảng 10% đơn giao lên phòng trên tầng** nhà tập thể (`C.TI_LE_LEN_TANG`). Nhà tập thể ít và rải rác nên khi trúng đơn lên tầng thì chọn phòng trong **cả tầm xe chạy được** (tiền vẫn tính theo quãng thật); không có phòng nào hợp thì giao nhà mặt phố như thường. Chợ đơn cũng có đơn lên tầng.
    - **Cửa phòng + số phòng** dọc hành lang mỗi tầng (cửa gỗ sơn xanh, biển số trên cửa), đánh số kiểu tập thể Hà Nội **P.301, P.302…** (tầng 3) tính từ đầu cầu thang ra, mỗi phòng rộng ~3,1 m. Chỗ hành lang bị nhà bên cạnh lấn thì bỏ phòng đó.
    - **6/7 nhà tập thể dùng được, 129 phòng:** 5 Tông Đản (25), 30 Hàng Gai (12), 19 Hàng Gai (12), 9 Ngô Quyền (48), 3 Lý Đạo Thành (28), 5 Lý Đạo Thành (4). **14 Hàng Gai bỏ** vì lồng cầu thang bị khối nhà số 16 bên cạnh đè lên (dữ liệu bản đồ chồng nhau), công cụ dựng tự phát hiện và đánh dấu `CauThangBiChan`; muốn dùng thì sửa nhà số 16 trong `SuaNhaKhu1` sau.
    - **Thẻ đơn** ghi "P.302 (tầng 3), tập thể số 19 Hàng Gai"; thanh bước đổi thành **"④ Lên tầng 3 gọi cửa"**.
    - **Tìm đường:** còn ở dưới đất thì có **vòng xanh "🪜 Cầu thang"** ở chân cầu thang và nhắc "🪜 Lên cầu thang tới tầng 3 · cửa P.302"; **vòng sáng xanh lá trước cửa phòng** có nhãn **"🚪 P.302 · Tầng 3" nhìn xuyên tường**; lên đúng tầng thì nhắc "🚶 Tới cửa P.302 · 5 m"; lên quá tầng thì nhắc xuống. **Khách đứng chờ ngay cửa phòng** trên hành lang.
    - **Phải đứng đúng tầng, sát đúng cửa** mới hiện nút gọi cửa (phòng cạnh nhau cách ~3 m): client 4,5 studs, server 6 studs (`KC_GOI_CUA_PHONG`) + kiểm tra độ cao so với sàn hành lang (`TANG_HRP_TU/DEN`). Sai tầng → server báo "Lên tầng 3, tới cửa P.302".
    - **Tiền + giờ:** từ tầng 2, **mỗi tầng +5% tiền công** (tầng 3 = +10%), biên nhận có dòng "🏢 Tầng 3 ×1,1"; thời gian cho phép **+20 giây mỗi tầng** (`THEM_TIEN_MOI_TANG`, `THEM_GIAY_MOI_TANG`, cân bằng ở 6.7). Hàng ⚖️ / 📦 vẫn đi chậm 20% khi leo.
    - **Sửa lỗi lớn có từ trước (bước 1.5):** các khối của nhà tập thể (306 khối: tường, hành lang, lan can, mái…) dùng ma trận xoay "tay trái" → Studio vẫn hiện đúng nhưng **gửi xuống máy người chơi bị mất góc xoay** (nhà xéo bị lệch hết, hành lang không khớp cầu thang, không leo được). Đã sửa cả map hiện tại và công cụ dựng (`dungTapThe`), quét lại toàn Workspace: 0 khối lỗi.
    - **Đã thử trong Studio 28/11:** leo bộ tới tầng trên cùng ở 30 Hàng Gai, 9 Ngô Quyền, 3 Lý Đạo Thành (≈ 14 giây từ chân cầu thang lên tầng 5); đơn P.202 / P.302 → đứng dưới đất gọi cửa bị từ chối, ở tầng 2 gọi P.302 bị từ chối, đứng trước P.301 không hiện nút, trước P.302 hiện nút → giao xong, biên nhận "🏢 Tầng 3 ×1,1"; vòng cầu thang / nhãn phòng / khách chờ hiện đúng chỗ. **Chưa thử:** camera khi đi trong hành lang hẹp (CameraXe làm mờ vật che), điện thoại thật.
    - Cách làm: `ServerModules/DungKhu1` (`DatCuaPhong`, `DatCuaPhongTatCa`: cửa `CuaPhong` có Attribute `Tang` / `Phong`, mốc vô hình `ChanCauThang`); `ServerModules/OrderService` (danh sách `PHONG` đọc từ map lúc mở server, `dungTruocCua` kiểm tra tầng, `heSoTang`; lệnh thử Studio `_KiemTraDon` "EpLenTang" / "DuaVeQuan"); `CauHinhDon`; `Client/GiaoTanCua` (vòng cầu thang, nhãn phòng, kiểm tra tầng); `Client/LaiThuXe` (thẻ đơn, thanh bước). Place đã lưu (bản 181).
101. **Cầu thang nhà tập thể rộng hơn, có bậc thật** (chủ dự án góp ý khi thử 28/11: "cầu thang bé quá, không có bậc"; sửa #100):
    - **Mỗi vế rộng 6 studs (≈ 1,7 m)**, trước 4,5 studs (≈ 1,26 m); lồng cầu thang sâu 12 studs (phần nhà phía sau lùi vào), hành lang và phòng giữ nguyên.
    - **11 bậc mỗi vế** (nửa tầng), mỗi bậc cao ≈ 16 cm, sâu ≈ 26 cm, có bản thang bên dưới (nhìn từ dưới không thấy răng cưa) và **tay vịn sắt** giữa 2 vế. Bậc chỉ để nhìn (không va chạm); **bên dưới là dốc vô hình** để đi lên mượt, không giật trên điện thoại. Đã đo: chân nhân vật lệch mặt bậc ≈ 3 cm.
    - **Nhà số 7 Ngô Quyền** lấn vào lồng cầu thang tập thể số 9 Ngô Quyền → dời dọc phố 8 studs (≈ 2,2 m) trong file sửa tay `SuaNhaKhu1` (dựng lại bản đồ vẫn giữ). Vẫn đủ **6 nhà / 129 phòng** (14 Hàng Gai vẫn bị chắn như #100).
    - Sửa kèm: danh sách nhà khách để giao đơn (`OrderService`) giờ **đọc file sửa tay** — nhà đã bỏ (vd 7 nhà chỗ 2 cây xăng) không còn ra đơn, nhà bị dời thì cửa dời theo, số nhà đổi thì ghi số mới.
    - Đã thử trong Studio 28/11: leo hết 5 tầng ở 30 Hàng Gai (≈ 10 giây) và 9 Ngô Quyền, không kẹt; 0 khối ma trận lỗi. Place đã lưu (bản 185).
    - Cách làm: `ServerModules/DungKhu1` (`dungTapThe` mới, `DungLaiTapThe()` dựng lại riêng 7 nhà tập thể), `SuaNhaKhu1`, `OrderService`.

### Ngày 29/11/2026
102. **Bước 3.9 – Biên nhận, ví, tab 💰 Thu nhập** (chủ dự án chốt 29/11, phương án Claude đề xuất):
    - **Biên nhận giao xong:** thêm **sao khách chấm** + 1 câu nhận xét (vd ⭐⭐⭐⭐⭐ "Hàng còn nguyên, giao chuẩn luôn!"); hiện 8 giây rồi tự thu, xem lại được ở tab Thu nhập. Tiền thu hộ vẫn ghi riêng "không vào ví".
    - **Sao khách chấm theo giờ giao:** Giao nhanh 5 · Đúng giờ 4 · Trễ 3 · Trễ nhiều 2; hàng bị hư −1 sao (tối đa 3 sao, câu nhận xét về hàng hỏng). **Khách chỉ bo khi chấm từ 4 sao** (trước bo ngẫu nhiên 10% mọi đơn → nay 10% các đơn 4–5 sao). Điểm sao trung bình dùng cho "Shipper của tuần" (6.3). Câu nhận xét ở `CauHinhDon.NHAN_XET`, sau này gom vào `Shared/CauThoai` (5.1).
    - **"Ting ting" ví:** tiền vào thì giữa phía trên màn hình hiện **"+19.300đ · 💰 số dư"**, số dư chạy lên trong ~1,2 giây rồi mờ đi.
    - **Tab 💰 Thu nhập:** ① **Lần chơi này**: thực nhận (= tiền công + thưởng khác − xăng / sạc − chi khác), số đơn, tiền công, xăng / sạc, trung bình mỗi phút, tỉ lệ nhận đơn + chuỗi 🔥 (#92, chỉ để xem), sao khách chấm; ② **Ví**: số dư + "Lịch sử ví" 50 dòng (giao đơn, đổ xăng, sạc, cứu hộ, thưởng đẩy xe…); ③ **Đơn gần đây**: 20 biên nhận, chạm để xem đủ dòng (lấy ở đâu, giao ở đâu, hệ số, thu hộ, lời khách); ④ **Từ trước tới nay**: tổng đơn, km, tiền công, xăng, sao trung bình, tỉ lệ nhận đơn, thời gian chơi (tiền công / xăng / sao / tỉ lệ tính từ 29/11).
    - **Server giữ sổ** (module mới `ServerModules/SoThuNhap`): nghe mọi lần cộng / trừ ví của `EconomyService`, ghi vào hồ sơ (`SoVi` 50 dòng, `LichSuDon` 20 biên nhận, thống kê trong `SoTay.ThongKe`); "lần chơi này" chỉ giữ trong bộ nhớ. Bỏ qua giao dịch tự kiểm tra lúc mở server trong Studio. Client chỉ xin xem (Remote mới `Remotes/ThuNhap`, tối đa 6 lần / 10 giây), không gửi số liệu.
    - Cách làm: `ServerModules/SoThuNhap` (mới), `OrderService` (sao, nhận xét, ghi đơn / tỉ lệ nhận đơn), `CauHinhDon` (`NHAN_XET`), `DuLieuNguoiChoi` (thêm `SoVi`, `LichSuDon` vào hồ sơ); `Client/ThuNhap` (mới: tab + ting ting), `Client/ShipPho`, `Client/LaiThuXe`.
    - **Đã thử trong Studio 29/11:** giao 1 đơn → biên nhận có ⭐⭐⭐⭐⭐ + lời khách, "+19.300đ · 💰 886.545đ" hiện và chạy số; tab Thu nhập đúng số (1 đơn, thực nhận +19.300đ, tỉ lệ nhận 100%, chuỗi 1/5); mở Lịch sử ví, chạm đơn xem đủ biên nhận; dừng rồi chơi lại: lịch sử + tổng vẫn còn, "lần chơi này" về 0. **Chưa thử:** trừ tiền xăng hiện đúng dòng (logic có sẵn), giao diện trên điện thoại thật.
103. **Bước 3.10 – Bom hàng** (chủ dự án chốt 29/11; làm theo "TÍNH NĂNG BOM HÀNG.md", #25, #60; **sửa 1 chỗ của tài liệu** theo đề xuất của Claude):
    - **Quyết định bom lúc sắp tới nơi, không phải lúc gọi cửa:** còn ~33 m (`C.KC_BAO_KHACH` 120 studs, cùng lúc khách ra đứng chờ ở #98) thì app **tự gọi báo khách** như shipper ngoài đời → server quyết định. Không bom: khách ra cửa đứng chờ như cũ. Bom: hiện **màn hình cuộc gọi**, không ai ra cửa. (Tài liệu cũ: quyết định lúc bấm "Giao hàng" — đổi vì đã có khách ra chờ sẵn.)
    - **Chỉ đơn 💵 thu hộ** bị bom; tỉ lệ theo sao khách 5★ 1% · 4★ 3% · 3★ 6% · 2★ 12% · 1★ 20% (≈ 4%). Hàng giá trị chỉ từ khách ≥ 3★ (có sẵn).
    - **Luật công bằng (server kiểm tra):** 10 phút chơi đầu + 5 đơn thu hộ đầu không bị bom; không bị bom 2 đơn thu hộ liền; tối đa 1 lần bom trong 10 đơn thu hộ.
    - **5 tình huống:** không nghe máy 35% · "Anh chờ em một tí, em đang xuống!" 20% · đổi ý 20% · vắng nhà 15% · "Ơ, em có đặt gì đâu ạ?" 10%. **Cứu được:** không nghe máy → **📞 Gọi lại** tối đa 2 lần (chuông ~8 giây, ~35% khách nghe máy); đang xuống → chờ 15 giây, ~60% khách xuống, không xuống thì thành "không nghe máy". **Không cứu được:** đổi ý / vắng nhà / không đặt → nghe câu thoại ~5 giây rồi chốt bom. Có nút **💣 Báo bom** để đi tiếp ngay; bỏ mặc cuộc gọi quá 60 giây thì tự chốt. Đang có cuộc gọi mà gọi cửa → server từ chối.
    - **Bị bom:** app **bù ngay 30% tiền công**; không tính trễ, không ảnh hưởng sao / xếp hạng. **Đồ ăn:** shipper "ăn luôn cho đỡ phí" (hồi năng lượng khi có thanh năng lượng ở 4.5). **Tạp hóa / hàng giá trị:** vẫn ôm hộp hàng, thẻ đơn chỉ đường về quán, **3 phút để trả → +20%** (tổng 50%); không bấm gì là mặc định mang trả; **"Thôi, không trả"** thì app thu hồi, chỉ giữ 30%.
    - **Khác tài liệu:** trong lúc mang trả hàng **tạm không nổ đơn mới / không nhận ở Chợ đơn** (tài liệu cho nhận đơn song song) — để 1 lúc chỉ có 1 việc, giao diện gọn; tối đa 3 phút hoặc bấm "Thôi, không trả" là nhận đơn lại ngay.
    - Thống kê: tab 💰 Thu nhập có "💣 Bom / cứu đơn" (lần chơi này) và "Bom / cứu / trả" (từ trước tới nay); đơn bị bom hiện trong "Đơn gần đây" với nhãn 💣. Tiền bù / thưởng trả hàng ghi vào sổ ví. Huy hiệu ("Shipper kiên cường"…), câu an ủi ở quán trà đá: làm ở Giai đoạn 5 như tài liệu.
    - **Chưa làm:** khách cố định "từng bom N lần" + tụt sao (khách hiện là tên ngẫu nhiên mỗi đơn) — làm khi có danh sách khách NPC cố định.
    - Cách làm: `ServerModules/OrderService` (`quyetDinhBom`, `chotBom`, `cuuDon`, lệnh `GoiLai` / `BaoBom` / `TraHang` / `BoTraHang`; lệnh thử Studio `_KiemTraDon` "EpBom"), `CauHinhDon` (mọi con số + câu thoại), `SoThuNhap` (`GhiBom`, `GhiCuuDon`); client mới `Client/CuocGoi` (màn hình cuộc gọi giữa màn hình), `Client/LaiThuXe` (sự kiện, thẻ đơn "↩️ Trả hàng"), `Client/GiaoTanCua` (khách chỉ ra khi server báo, nút "↩️ Giữ để trả hàng"), `Client/ThuNhap`.
    - **Đã thử trong Studio 29/11:** không nghe máy → gọi lại lần 2 khách nghe ("Alo, em xuống ngay đây ạ!") → giao bình thường đủ tiền; đổi ý (đồ ăn) → màn hình cuộc gọi → 5 giây sau "💣 Bị bom hàng · bù 30% +4.700đ · ăn luôn", hộp rời tay; vắng nhà (tạp hóa) → bù +16.900đ, thẻ đơn "↩️ Trả hàng · còn 2:58", trả về quán +11.300đ; sổ ví + lịch sử đơn + thống kê ghi đúng. **Chưa thử:** bấm nút trên màn hình cuộc gọi bằng tay (anh thử), "Thôi, không trả", để hết 3 phút.
104. **Biểu tượng emoji bị hiện thành ô vuông ▯** (chủ dự án phát hiện khi thử 29/11, món "Ấm, nồi gò thiếc"):
    - Đã thử trực tiếp trong Studio cả 118 emoji game đang dùng: **Roblox chỉ có emoji tới bản Emoji 12** (🪑 🧊 🟢 hiện được); emoji mới hơn (Emoji 13+) và ký hiệu ✕ hiện thành ô vuông; emoji ghép (😮‍💨) bị tách thành 2 hình.
    - Đã đổi: 🫖 → **🥘** (đồ gò thiếc), 🧋 → **🥤** (trà sữa), 🪜 → **⬆️** ("Cầu thang" ở nhà tập thể), 🪪 → **📝** (trung tâm sát hạch trên bản đồ app), 😮‍💨 → **😕** (màn hình cuộc gọi bom hàng).
    - **Quy tắc từ nay:** chỉ dùng emoji từ Emoji 12 trở về trước, không dùng emoji ghép; công cụ kiểm tra `kt_emoji.py` (Claude dùng khi thêm chữ / món mới). "DANH SÁCH 40 MÓN BẢN 1.0.md" đã sửa theo.
    - Cách làm: `Shared/MonHang` + `CongCu/DonHang/gen_mon.py`, `Client/GiaoTanCua`, `Client/LaiThuXe`, `Client/ShipPho`, `Client/CuocGoi`.
105. **Hộp hàng trên tay theo đúng món – bước 1 (tạm)** (chủ dự án chốt 29/11, phương án Claude đề xuất; mô hình thật vẫn làm ở 5.5):
    - Hộp shipper ôm và hộp chủ quán ôm chờ sẵn có **cỡ + màu riêng từng món** (40 món), **dán biểu tượng món** ở 4 mặt bên + mặt trên (ai đứng gần ~12 m cũng thấy). Ví dụ: cốc trà sữa nhỏ màu trà sữa, bình nước 20 lít cao xanh trong, chồng 10 ghế nhựa đỏ cao 2,2 studs, mâm đồng dẹt ánh kim, hộp điện thoại nhỏ đen, xô gà rán đỏ.
    - **2 tay khép theo bề ngang món:** cốc nhỏ thì tay khép sát (đo được: bàn tay cách giữa ±0,3 studs với cốc rộng 0,5), đồ to thì dang rộng. Server gắn thuộc tính `BeHangRong` cho nhân vật, mỗi máy tự tính góc vai.
    - Bỏ kiểu "hàng nặng phóng to hộp ×1,25" (cỡ từng món đã đúng); hàng ⚖️ / 📦 vẫn đi bộ chậm 20%.
    - **Bước 2 ở 5.5:** thay khối bằng 25 mô hình hàng dùng chung dựng bằng Part (≤ 500 tam giác / món) — chỉ thêm vào bảng trong `Shared/HinhHang`, không sửa code.
    - Cách làm: module mới `Shared/HinhHang` (bảng cỡ / màu theo số món + `TaoHop`), `OrderService` (hộp trên tay, gửi `soMon` cho client), `Client/GiaoTanCua` (hộp chủ quán, góc tay theo bề ngang), `Client/LaiThuXe`. Đã thử trong Studio 29/11: cà phê trứng → cốc 0,5 × 0,7 studs dán ☕ 5 mặt, 2 tay ôm sát cốc.
106. **Đi bộ trong nhà tập thể: đi thẳng + camera ra sau lưng** (chủ dự án yêu cầu 29/11 sau khi thử: đi hành lang bị xiên vào phòng, lên cầu thang camera khó chịu; bổ sung #45 "góc cầu thang"):
    - **Đi thẳng theo hành lang / vế thang:** đẩy cần lái lệch hướng hành lang dưới 55° thì nhân vật đi **thẳng dọc lối đi**, tự kéo nhẹ về giữa khi lệch quá ~0,6 studs → không còn xiên vào tường / cửa phòng. Đẩy ngang hẳn (rẽ vào cửa phòng) và ở chiếu nghỉ thì đi tự do để quay đầu.
    - **Camera tự xoay ra sau lưng** nhân vật khi đang đi trong nhà tập thể (hành lang, cầu thang, chiếu nghỉ), nhìn về phía trước, xoay theo nhân vật; người chơi vừa tự vuốt / kéo chuột phải xoay camera thì để yên 1,5 giây. Trong nhà camera kéo gần lại (tối đa 12 studs ≈ 3,4 m) cho đỡ vướng tường; ra khỏi nhà trả như cũ.
    - Chỉ chạy trên máy người chơi, chỉ khi đi bộ (không ảnh hưởng lúc lái xe, không gửi gì lên server).
    - Cách làm: module mới `Client/DiTrongNha` (gắn sau bộ điều khiển và camera có sẵn của Roblox), `Client/LaiThuXe` khởi động. Đã thử trong Studio 29/11 (30 Hàng Gai): camera lệch 35° mà giữ W → đi thẳng 28,7 studs dọc hành lang, lệch ngang 0, camera tự quay thẳng hành lang; chân cầu thang camera lệch 40° → leo thẳng lên chiếu nghỉ (+6,1 studs), camera thẳng theo vế thang. **Chưa thử:** điện thoại thật (cần lái ảo).

107. **Sửa nút lùi trong nhà tập thể: camera không theo nhân vật** (chủ dự án phát hiện khi thử #106, 29/11):
    - **Lỗi:** Roblox tính hướng đi theo camera. Bấm lùi (S / kéo cần xuống) thì nhân vật quay mặt về phía camera, camera (#106) xoay ra sau lưng, hướng "lùi" lại đổi theo, nhân vật quay tiếp. Nhân vật và camera đuổi nhau nên camera không bao giờ ra sau lưng được.
    - **Sửa:** lúc bắt đầu bấm (hoặc đổi phím / cần lệch quá 25°) thì **chốt hướng đi theo thế giới**; giữ nguyên phím thì đi đúng hướng đã chốt dù camera đang xoay. Bấm lùi là nhân vật **quay đầu đi ngược lại**, camera vòng ra sau lưng trong khoảng 0,75–1 giây rồi đứng yên. Áp dụng ở hành lang, cầu thang và chiếu nghỉ.
    - Đã thử trong Studio 29/11 (hành lang tập thể): giữ S 3,5 giây → nhân vật quay 180°, camera theo kịp sau ~1 giây, đi thẳng 52 studs; bấm W đi tiếp cùng hướng; bấm S lần nữa → quay đầu lại, camera theo sau ~0,75 giây.
    - Cách làm: `Client/DiTrongNha` (`khoaHuong`, `khoaNhap`, `GIU_NHAP`).

108. **Camera trong nhà tập thể giống lúc lái xe** (chủ dự án yêu cầu 29/11, **sửa phần camera của #106**):
    - Trong nhà tập thể (hành lang, cầu thang, chiếu nghỉ), camera do game điều khiển như camera xe: **luôn ở sau lưng nhân vật** khoảng 2,2 m, cao hơn tầm mắt một chút, nhìn hơi về phía trước. **Xoay theo hướng nhân vật cả lúc đứng yên**, cùng tốc độ đuổi như camera xe.
    - **Nhìn quanh:** vuốt nửa phải màn hình hoặc giữ chuột phải kéo; **thả tay 1 giây thì camera tự về sau lưng** (giống #61 lúc lái).
    - **Tường, trần, sàn tầng trên** che giữa nhân vật và camera thì **làm mờ 70%, chỉ máy mình thấy** (tối đa 3 vật); chạm sàn hay dốc thì kéo camera lại gần. Bỏ cách cũ "giới hạn zoom 12 studs".
    - Ra khỏi nhà quá 0,4 giây (khe giữa cầu thang và hành lang không làm camera giật) hoặc lên xe thì trả lại camera thường.
    - Đi lại giữ như #106 và #107: đi thẳng theo hành lang hay vế thang; bấm lùi thì quay đầu; bấm trái hoặc phải thì quay 90° rẽ vào cửa phòng.
    - Đã thử trong Studio 29/11: đứng yên thì camera ở sau lưng, cách 8,9 studs; đi W, S, A thì camera theo sau trong khoảng 1 giây; leo cầu thang lên chiếu nghỉ thì camera theo sau, 1 tường được làm mờ; ra phố thì về camera thường, không còn vật nào bị mờ.
    - Cách làm: `Client/DiTrongNha` (`camTheoNguoi`, `xuLyVatChe`, `tatCam`).

109. **Đi bộ trong nhà tập thể điều khiển kiểu lái xe** (chủ dự án chốt 29/11; **thay cách đi của #106 / #107**, camera giữ #108):
    - Áp dụng khi đi giao hàng trong nhà tập thể: hành lang, cầu thang, chiếu nghỉ. Ngoài phố vẫn đi bộ như cũ.
    - **Tiến** (W / đẩy cần lên): đi về phía trước mặt nhân vật. **Lùi** (S / kéo xuống): lùi chậm bằng nửa tốc độ, mặt vẫn nhìn về trước, camera không xoay.
    - **Trái / phải** (A D / kéo ngang): **xoay người tại chỗ** khoảng 150°/giây. Đứng yên thì chỉ xoay hướng nhìn, không bước ngang. Vừa tiến vừa kéo ngang thì vừa đi vừa rẽ như lái xe. Camera luôn ở sau lưng nên xoay người cũng là xoay camera.
    - **Tự đi thẳng:** đang tiến mà không rẽ, hướng lệch lối đi dưới 55° thì người tự xoay cho thẳng hành lang / vế thang và kéo về giữa lối đi.
    - **Sát tường hoặc cửa phòng mà rẽ** thì chỉ xoay, không đẩy vào tường. Trước đây va chạm với tường giữ người lại, không xoay được.
    - **Nhận ra đang ở trong nhà chắc hơn:** dò sàn bằng khối cầu bán kính 1 stud, bỏ qua cửa / lan can / bậc trang trí, mất sàn chốc lát vẫn giữ 0,5 giây. Trước đây đứng sát mép hành lang trước cửa phòng bị coi là ra khỏi nhà, nhân vật bước ngang.
    - Đã thử trong Studio 29/11: đứng giữa hành lang bấm D / A thì xoay tại chỗ, không xê dịch; W đi thẳng hành lang; S lùi chậm, mặt vẫn nhìn trước; leo cầu thang lệch 30° thì tự nắn thẳng lên chiếu nghỉ; ở chiếu nghỉ D rồi W thì vừa xoay vừa đi; đứng sát cửa phòng giữ W + A thì xoay tại chỗ rồi đi thẳng dọc hành lang.
    - Cách làm: `Client/DiTrongNha` (`nanHuongDi`, `dungTren`, `TOC_XOAY`, `TOC_LUI`, `VUNG_CHET`).

110. **Cầu thang nhà tập thể rộng thêm lần 2** (chủ dự án góp ý khi thử 29/11: "cầu thang vẫn hơi chật"; sửa #101):
    - **Mỗi vế rộng 8 studs (≈ 2,2 m)**, trước là 6 studs. Lồng cầu thang sâu 16 studs.
    - **Chiếu nghỉ rộng 4 studs (≈ 1,1 m)**, trước là 2,5 studs, cả chiếu nghỉ đầu cầu thang ở mỗi tầng lẫn chiếu nghỉ giữa 2 vế. Lối vào chân cầu thang ở tầng trệt cũng rộng hơn. Lồng cầu thang dài 18 studs (trước 15).
    - Số bậc, độ dốc, tay vịn, hành lang và cửa phòng giữ nguyên.
    - Lồng cầu thang dài hơn nên mất vài phòng sát cầu thang: còn **6 nhà / 122 phòng** (trước 129). 19 Hàng Gai còn 9 phòng, 3 Lý Đạo Thành còn 24 phòng. 14 Hàng Gai vẫn bị chắn (#100).
    - Tấm sàn đầu cầu thang mỗi tầng đổi tên thành `ChieuNghi` (trước là `HanhLang`), để không bị nhận nhầm là hành lang khi đặt cửa phòng và khi nắn đi thẳng (#109). Nhà ghi kích thước lồng cầu thang vào Attribute `RongLongThang`, `ChieuNghiThang`; `DatCuaPhong` đọc 2 Attribute này để dò lồng cầu thang và đặt mốc chân cầu thang.
    - Đã thử trong Studio 29/11 (30 Hàng Gai): leo vế 1 lên chiếu nghỉ giữa, leo vế 2 lên tầng 2, không kẹt. Place đã lưu (bản 200).
    - Cách làm: `ServerModules/DungKhu1` (`dungTapThe`, `DatCuaPhong`, chạy lại `DungLaiTapThe()`), `Client/DiTrongNha`.

111. **Gỡ nhà bên cạnh lấn vào chiếu nghỉ / lồng cầu thang** (chủ dự án phát hiện khi thử 29/11 ở 9 Ngô Quyền: lối đi ở chiếu nghỉ bị một cột tường chắn):
    - Lồng cầu thang nới ra ở #110 nên 3 nhà bên cạnh (dữ liệu bản đồ chồng lên nhau) **lấn vào trong**:
      - 7 Ngô Quyền lấn ~2,4 studs vào chiếu nghỉ đầu cầu thang của 9 Ngô Quyền. Đây là cột tường trong ảnh chủ dự án gửi.
      - Nhà cạnh 3 Lý Đạo Thành lấn ~0,9 stud vào đầu hồi.
      - Nhà cạnh 30 Hàng Gai lấn ~2,2 studs vào làn vế 2.
    - Đã dời 3 nhà đó ra (0,8–3 studs, ghi trong `SuaNhaKhu1.doi`, dựng lại bản đồ vẫn giữ). Kiểm tra lại toàn bộ lồng cầu thang 6 nhà dùng được: **không còn khối nào lấn**, nhà dời không đè vỉa hè / mặt đường. Vẫn 122 phòng. Place đã lưu (bản 201).
    - Lỗi gốc là bước dò "cầu thang bị chắn" chỉ dò 2 đường mảnh giữa 2 làn vế thang, không dò chiếu nghỉ đầu cầu thang. Khi dựng lại nhà tập thể sau này, cần dò cả khối lồng cầu thang.

112. **Cầu thang tập thể: lan can, biển số tầng, xoay ở chiếu nghỉ** (chủ dự án góp ý khi thử 29/11: thiếu lan can, chiếu nghỉ cần ghi số tầng):
    - **Lan can giữa 2 vế:** dưới tay vịn thêm **con tiện sắt** (thanh đứng, cứ 2 bậc 1 thanh, chỉ để nhìn). Thêm **1 vách chắn vô hình** giữa 2 làn vế thang, suốt chiều cao lồng cầu thang, chỉ ở đoạn có vế (chừa 2 chiếu nghỉ để quay đầu). Nhờ vậy không bước hụt sang vế bên cạnh hay rơi xuống khe giữa 2 vế.
    - **Tầng trên cùng:** chắn lan can ở chỗ khe cầu thang (không còn vế đi lên nữa).
    - **Biển số tầng** (nền kem chữ tối như biển số phòng):
      - **"TẦNG n"** trên tường đối diện chỗ vế thang lên tới, ở mỗi tầng. Tầng trệt là "TẦNG 1".
      - **"LÊN TẦNG n+1 / XUỐNG TẦNG n"** trên tường đầu hồi ở chiếu nghỉ giữa, nhìn thẳng khi đang leo lên.
    - **Xoay ở chiếu nghỉ hẹp** (sửa #109): trước đây đứng sát tường thì va chạm vật lý xoay người về lại sát tường. Giờ:
      - Game **giữ hướng người** theo phím trái / phải mỗi khung hình.
      - Đang xoay mà sát tường thì lùi nhẹ ra (cách 1,8 studs).
      - Chỉ tự nắn thẳng khi người lệch lối đi **dưới 30°** (trước 55°, xoay ở chiếu nghỉ bị kéo ngược về).
      - Dò sàn bằng tia thẳng xuống trước, khối cầu chỉ là dự phòng.
    - Camera bỏ qua vách vô hình (không tính vào 3 vật làm mờ).
    - Đã thử trong Studio 29/11 (30 Hàng Gai): leo vế 1 → chiếu nghỉ giữa → D xoay → W sang làn vế 2 → D xoay → W leo vế 2 lên tầng 2, không kẹt. Biển đủ 59 cái ở 7 nhà, không bị gì che. Place đã lưu (bản 204).
    - Cách làm: `ServerModules/DungKhu1` (`tayVin` có con tiện, `bienTang`, vách `LanCanAn`, chạy lại `DungLaiTapThe()`); `Client/DiTrongNha` (`yawGiu`, `CACH_TUONG_XOAY`, `GOC_BAT` 30°, `dungTren`, `xuLyVatChe`).

113. **Bước 3.11 phần 1 – Cửa hàng xe, Gara, cấp shipper** (chủ dự án chốt 29/11; phương án Claude đề xuất, làm theo LỘ TRÌNH mục D2 và "TÍNH NĂNG DANH SÁCH XE.md" mục 6):
    - **Bằng A1 tạm miễn tới bước 4.9** (chủ dự án chọn). Thẻ xe ghi "Bằng A1 · tạm miễn". Làm xong trung tâm sát hạch thì đổi 1 dòng `CAN_BANG_LAI = true` trong `ServerModules/CuaHangXe`.
    - **Cấp shipper / EXP** (làm luôn, theo gợi ý của Claude):
      - Mỗi đơn giao xong +10 EXP, khách chấm 5 sao +5.
      - Lên từ cấp n sang n+1 cần **30 + 10 × n** EXP: cấp 3 ≈ 9 đơn, cấp 5 ≈ 22, cấp 8 ≈ 49, cấp 10 ≈ 72, cấp 12 ≈ 99, cấp 15 ≈ 147 đơn, chưa tính thưởng 5 sao.
      - Đã sửa công thức "50 × n" lúc bàn: công thức đó làm 2 xe ga cần cấp 15 phải chờ khoảng 12 giờ, quá chậm so với lúc đủ tiền mua (khoảng 1,6–1,8 giờ).
      - Hồ sơ lưu **tổng EXP**, cấp suy ra từ đó (`Shared/KinhNghiem`).
      - Lên cấp có thông báo kèm các xe vừa mở khóa. Biên nhận ghi "+15 EXP". Tab 💰 Thu nhập có dòng "🏅 Cấp shipper · x/y EXP".
    - **Độ bền xe giữ 100% tới bước 4.7** (làm hao mòn cùng tiệm sửa xe). **Xe đang dùng gọi ra được mọi nơi** như cũ ("🛵 Lấy xe"); chỉ **đổi sang xe khác** mới phải về gara. Hai điểm này theo gợi ý của Claude.
    - **Cửa hàng xe** (số 30 Trần Quang Khải): quầy, người bán và 3 xe trưng bày (khối thô, nhãn "🛵 Cửa hàng xe").
      - Đứng ở vòng trước cửa thì hiện nút **"🛵 Cửa hàng xe"** (máy tính: phím E).
      - Bảng 3 tab Xe đạp / Xe số / Xe ga, liệt kê 19 xe, xe chưa đủ cấp có nhãn "🔒 Cấp n".
      - Thẻ xe gồm: câu giới thiệu vui, giá, tốc độ tối đa, thanh **Lách / Xăng / Bền / Êm** (5 ô, kèm số km 1 bình / 1 lần sạc), loại hàng chở được, điều kiện (cấp shipper, chỗ gara, bằng lái, tiền) có ✅ / ⛔.
      - **Mua:** giữ 0,5 giây rồi xác nhận lần 2. Server tự tra giá, kiểm tra đứng ở cửa hàng, đang đi bộ, đủ cấp, còn chỗ gara, đủ tiền. **Trừ tiền và tạo xe trong cùng một bước**, có khóa chống bấm 2 lần, ghi log.
      - Xe mới có biển số mới và thành xe đang dùng. Xe cũ đang đỗ ngoài đường tự về gara.
      - Thông báo khoe xe: "🎉 Hôm nay tôi đã lên đời Lì Đòn!".
      - Thêm 4 trường vào `Shared/ThongSoXe`: `capShipper`, `ben`, `em`, `gioiThieu`. Riêng **Lì Đòn "Bền −25%"** hiểu là hao mòn ít hơn 25%, nên lưu thành "bền hơn" (+25).
    - **Lái thử 60 giây:**
      - Miễn phí, không tốn xăng, không tính km, biển "LÁI THỬ". Dải cam trên cùng "Lái thử Gét Gô · còn 0:58" có nút Dừng.
      - Hết giờ, xuống xe hoặc bấm Dừng thì đưa về trước cửa hàng. Xe của mình vẫn đỗ nguyên chỗ.
      - Trong lúc lái thử **không nổ đơn**. Đang có đơn thì không lái thử được.
    - **Gara** (lúc đầu ở số 3 Ngõ Tạm Thương, **đã dời sang nhà trọ mới ở #114**; danh sách trên màn hình theo #86):
      - Mỗi xe hiện biển số, xăng / pin, km, xe đang dùng (trong gara hay ngoài đường), nút **"Lấy xe này"** (đổi xe đang dùng, chỉ khi đứng ở gara).
      - **3 chỗ**, Chiến Mã Của Bố không chiếm chỗ. Mua thêm **chỗ 4: 300.000đ, chỗ 5: 800.000đ** (giữ 0,5 giây rồi xác nhận). Gara đầy thì cửa hàng không bán.
      - **Sạc chậm xe điện ở gara:**
        - Giá bằng nửa trạm sạc, trả trước. Đầy sau 3 phút chơi online, tính theo đồng hồ cá nhân.
        - Lấy xe ra sớm thì hoàn tiền phần chưa sạc.
        - Đây là phần "sạc ở gara" còn lại từ 3.3.
    - **Tab Thu nhập:** mua xe và mua chỗ gara chỉ ghi vào sổ ví, **không tính vào "thực nhận"** của lần chơi. Sạc gara tính vào xăng / sạc.
    - Cách làm:
      - Mới: `ServerModules/CuaHangXe`, `Client/CuaHangXe`, `Shared/KinhNghiem`.
      - Sửa: `XeService` (`BatDauLaiThu`, `KetThucLaiThu`, `XeNgoai`, `CatVeGara`, sạc gara), `DuLieuNguoiChoi` (`SoChoGara`, `CongEXP`, `DatXeDangDung`), `OrderService` (EXP mỗi đơn, `CoDon`), `SoThuNhap`, `ThongSoXe`, `Client/LaiThuXe` (lên / xuống xe lái thử), `Client/ThuNhap`, `Server/KhoiDong`.
      - Remote mới: `Remotes/CuaHangXe`.
      - Công cụ thử trong Studio: `_CuaHangXe:Invoke("DenCuaHang" | "DenGara" | "CongEXP", userId, so)`.
    - **Đã thử trong Studio 29/11:**
      - Mua Lì Đòn: trừ 250.000đ, biển 29-SP 691.67, lên xe đúng mẫu.
      - Mua Êm Như Ru khi chưa đủ cấp bị từ chối; mua Sếp Ơi (chưa bán) bị từ chối.
      - Cộng EXP lên cấp 8: hiện thông báo mở khóa Off-road Vỉa Hè, Khỏi Đạp Pro, Êm Như Ru.
      - Lái thử Cốp Vô Cực và Gét Gô: tự hết sau 60 giây, đưa về cửa hàng, không nổ đơn nào.
      - Gara: đổi sang Lì Đòn. Im Re Xanh 30% sạc ở gara trả 1.800đ; lấy ra lúc pin 42% thì hoàn 1.500đ.
      - Dừng rồi Play lại: xe, EXP, chỗ gara vẫn còn.
      - ⚠️ Hồ sơ thử trong Studio của chủ dự án đã thay đổi: có thêm Lì Đòn, Im Re Xanh, cấp 8, tiền còn 122.945đ.
    - **Phần 2 (làm tiếp):** Chợ xe cũ (định giá, mặc cả theo cấp, bán ở chợ, thu mua tận nơi 80% trong 📱).

### Ngày 30/11/2026
114. **Nhà trọ + gara mới ở góc Hồng Hà – Trần Quang Khải** (chủ dự án chốt 29–30/11, phương án A; **thay vị trí điểm 35** ở #56 / #86 / #113):
    - **Lý do:** nhà trọ cũ ở số 3 Ngõ Tạm Thương chỉ khoảng 11 × 10 m, nằm trong ngõ, 15–20 người cùng về sẽ rất chật.
    - **Khu đất mới:** bãi đất trống góc Hồng Hà – Trần Quang Khải, khoảng **39 × 67 m**, cách cửa hàng xe khoảng 110 m, ngay rìa Khu 1. Trong game trước đó chỉ là đất trống nên không phải dỡ gì.
    - **Gara và nhà trọ ở cùng 1 chỗ duy nhất.** Các điểm khác giữ đúng chức năng của mình, không có gara ở nhiều nơi.
    - **Bố cục (khối thô, theo sơ đồ đã duyệt):**
      - **Dãy nhà trọ 3 tầng hình chữ U** ôm sân. Hành lang nhìn ra sân, cột, lan can.
      - **66 cửa phòng có số** (22 phòng mỗi tầng, số 101–322). **Không vào trong phòng** (luật Mild, #86).
      - **2 cầu thang ngoài** ở 2 đầu dãy sau. Mỗi vế rộng 8 studs, dốc khoảng 31°. Chiếu nghỉ nối thẳng vào hành lang tầng 2, tầng 3, có biển "TẦNG 2 / TẦNG 3".
      - **Mái che để xe + 6 trụ sạc gara** (xanh, đèn Neon) sát cánh bắc, có vạch ô đỗ.
      - **Quầy cô chủ trọ** (NPC khối thô) cạnh cổng, quay ra sân. Đóng tiền trọ ở bước 4.6.
      - **Tường rào + cổng 2 làn** (khoảng 9 m), bảng hiệu "NHÀ TRỌ + GARA" trên dầm cổng, **đường vào khoảng 9 m** từ vỉa hè Trần Quang Khải.
      - **Vòng GARA** giữa sân, cách cổng khoảng 10,6 m. Sân chung khoảng 31 × 51 m.
    - **Chỗ xuất hiện khi vào game dời từ bờ Hồ Gươm về sân nhà trọ** (chủ dự án chốt 30/11). Có **15 điểm xuất hiện ẩn** rải khắp sân, quay mặt về phía cổng, nên 20 người vào cùng lúc không chồng lên nhau. Ô xuất hiện cũ ở bờ hồ đã bỏ.
    - **Nhà số 3 Ngõ Tạm Thương trở lại thành nhà dân bình thường.**
    - Cách làm:
      - Công cụ dựng mới `ServerModules/DungNhaTro`, chạy trong Edit: `require(game.ServerStorage.ServerModules.DungNhaTro:Clone()).Dung()`. Nó dựng `Workspace/Khu1/NhaTro` và các SpawnLocation. Khi dựng lại cả Khu 1 thì chạy theo thứ tự `Dung` → `DungNha` → `DungDiem` → `DungNhaTro.Dung`.
      - Điểm 35 trong `Shared/DiemKhu1` đổi sang loại mới **"nhatro"** (x, z = giữa cổng; `sau` = khoảng cách từ cổng tới vòng gara). Sửa tay, có ghi chú.
      - `DungKhu1.DungDiem` gắn bảng hiệu cổng + vòng gara cho loại này. `DungKhu1.Dung` không còn dời ô xuất hiện ra bờ hồ.
      - `CuaHangXe` (server + client) chỉ đổi câu chữ địa chỉ gara. Vị trí gara vẫn đọc từ điểm 35 nên không phải sửa code.
    - **Đã thử trong Studio 30/11:**
      - Vào game thì xuất hiện trong sân nhà trọ.
      - Leo cầu thang đầu bắc lên chiếu nghỉ, vào hành lang tầng 2, rồi lên tầng 3; không kẹt.
      - Đứng ở vòng gara thì hiện nút "🏠 Mở gara".
      - Output không lỗi. Place đã lưu (bản 211).
    - **Chưa thử:**
      - Chạy xe từ Trần Quang Khải qua bậc bó vỉa vào cổng.
      - 2 người cùng xuất hiện.
      - Điện thoại thật.

115. **Sạc xe điện ở mái che sân nhà trọ** (chủ dự án phát hiện khi thử 30/11: dựng xe dưới mái che cạnh trụ sạc nhưng không sạc được):
    - **Lỗi:** 6 trụ sạc dưới mái che (#114) mới chỉ để trang trí. Sạc ở gara (#113) chỉ có nút trong danh sách gara và chỉ dùng cho xe đang nằm trong gara. Xe đang dùng thì luôn ở ngoài, nên không có nút sạc.
    - **Sửa:** dưới mái che có **6 ô sạc thật**, mỗi ô ngay trước 1 trụ xanh.
      - Xe điện đỗ trong ô, đứng cạnh xe thì hiện nút **"🔌 Cắm sạc nhà trọ (thời gian) · giá"** (giữ 0,5 giây), giống trạm sạc ngoài phố (#86). Trong lúc sạc cứ đi lại tự do.
      - **Sạc chậm, nửa giá** (đúng #40 / #113): từ cạn tới đầy mất 3 phút, đang 40% thì khoảng 1:48. Im Re Xanh sạc đầy từ cạn là 2.500đ.
      - **Rút sạc sớm** (bấm Rút sạc, lên xe, dắt xe) thì **vẫn giữ phần pin đã sạc, trả tiền đúng phần đó**. Trạm sạc ngoài phố vẫn như cũ: rút sớm thì không có pin, không mất tiền.
      - Xe xăng chạy vào ô sạc thì nhắc "Trạm này chỉ sạc xe điện".
    - Nút 🔌 Sạc trong danh sách gara vẫn giữ, dùng cho xe điện đang nằm trong gara.
    - **Sửa kèm 30/11:** lúc đầu bộ dựng trạm sạc của `XeService` coi 6 ô mới như trạm ngoài phố nên dựng thêm trụ + vạch làn lên nóc mái che. Giờ ô sạc nhà trọ bỏ qua bước đó, chỉ còn 6 trụ xanh có sẵn dưới mái. Place đã lưu (bản 215).
    - Cách làm:
      - `Shared/TramXang`: 6 ô loại `gara` tính từ điểm 35, có `banKinh` riêng; thêm `SAC_GARA` và `TgSacGara` dùng chung client + server.
      - `ServerModules/XeService`: `batDauSac` nhận biết ô gara, `napMotPhan` khi rút sớm; `muaNhienLieu` thêm hệ số giá và mức nạp tối đa.
      - `Client/XeDoCuaToi`, `Client/XangXe`: câu chữ, giá, thời gian.
    - **Đã thử trong Studio 30/11:** Im Re Xanh 40% ở ô 3 → cắm sạc, hẹn đầy sau 1:48. Rút sau 10 giây → pin 46%, trừ 200đ, sổ ví ghi "SacGara". Nút hiện "🔌 Cắm sạc nhà trọ (1:37) · 1.400đ". Output không lỗi.

116. **Nhà trọ: phím E cắm sạc, biển số phòng trên cửa, camera ở hành lang** (chủ dự án yêu cầu 30/11):
    - **Cắm / rút sạc giữ phím E** trên máy tính, giữ **X** trên tay cầm. Trên nút có ghi "[E]" hoặc "[X]".
      - Điện thoại: **chạm giữ nút 0,5 giây**, như đổ xăng hay gọi cửa. Thanh trắng chạy hết là xong. Thả tay sớm thì không làm gì.
      - Đứng ở vòng gara thì phím E vẫn mở gara (gara được ưu tiên).
      - Cách làm: `Client/XeDoCuaToi`.
    - **Số phòng chuyển lên biển nhỏ trên khung cửa** (nền kem chữ tối, giống biển số phòng nhà tập thể). Trước đây số in to lên cả cánh cửa. Cách làm: `ServerModules/DungNhaTro`, đã dựng lại nhà trọ.
    - **Camera ở nhà trọ** (theo đề xuất của Claude, chủ dự án đồng ý):
      - Giữ cách đi bộ + camera thường. **Không** dùng kiểu lái xe như nhà tập thể (#108, #109), vì cầu thang ngoài trời và hành lang mở ra sân.
      - Chỉ thêm: đứng trên khối nào của nhà trọ (sân, hành lang, cầu thang) mà **tường, trần, cột, cửa che camera thì làm mờ 70%, chỉ máy mình thấy** (tối đa 6 khối). Camera **không bị kéo sát vào người** nữa.
      - Ra khỏi nhà trọ hoặc lên xe thì trả lại như cũ.
      - Không dùng chế độ Invisicam của Roblox, vì máy người chơi không được đổi thuộc tính `DevCameraOcclusionMode`. Thay vào đó tự làm mờ bằng `LocalTransparencyModifier`, rồi để camera mặc định của Roblox bỏ qua các khối đã mờ.
      - Cách làm: `Client/DiTrongNha` (`DiTrongNha_NhaTro`, `zoomNho`).
    - **Đã thử trong Studio 30/11** ở hành lang tầng 2:
      - Nhìn dọc hành lang: không có gì bị mờ.
      - Xoay camera ra sân, camera nằm trong dãy phòng: dãy phòng mờ, camera vẫn cách 12,5 studs, thấy rõ nhân vật.
      - Camera ở phía sân sau cột: cột mờ.
      - Ra phố: hết mờ.
      - Biển số phòng hiện trên khung cửa. Output không lỗi. Place đã lưu (bản 217).

117. **Bỏ biển "TẦNG 2 / TẦNG 3" ở chiếu nghỉ nhà trọ** (chủ dự án chốt 30/11): nhà trọ chỉ 3 tầng, lên là biết tầng mấy, số phòng đã cho biết tầng (2xx, 3xx). Biển tầng ở nhà tập thể (#112) giữ nguyên. Cách làm: `ServerModules/DungNhaTro`, đã dựng lại nhà trọ.

118. **Nhà xe có bác trông xe thay vòng GARA** (chủ dự án chốt 30/11; đề xuất của Claude, chủ dự án chỉnh phần hiện xe):
    - **Không làm hầm xe.** Nhà trọ Hà Nội để xe ở tầng trệt hoặc sân, có bác trông xe; hầm xe là kiểu chung cư. Hầm cũng phải làm dốc cho bộ lái xe và xử lý camera trong chỗ kín.
    - **Chòi bác trông xe** sát đầu tây mái che (chòi màu xanh, biển "TRÔNG XE"). Bác trông xe là người khối thô, áo xanh, mũ vải, không đồng phục, không phù hiệu. **Bỏ vòng GARA hồng** giữa sân.
    - Đứng ở **vạch vàng trước chòi** → nút **"🎫 Đưa vé lấy xe"** (máy tính: phím E).
      - **Các xe của mình hiện ra thành hàng ở 6 ô bày xe** trong sân, mỗi xe có nhãn tên + biển số.
      - Camera quay ra nhìn xe đang chọn, xe đó có viền vàng.
      - Bảng nhỏ dưới màn hình: ◀ ▶ (máy tính A / D hoặc mũi tên, tay cầm LB / RB), thông tin xe (biển số, đang dùng / trong nhà xe / ngoài đường, xăng / pin, km), các nút **"🎫 Lấy xe này"**, **"🔌 Sạc"** (xe điện trong nhà xe), **+** thêm chỗ gara (giữ rồi xác nhận).
      - Bác trông xe nói 1 câu khi đưa vé và khi dắt xe ra.
      - Đóng bảng thì hàng xe biến mất, camera trở lại.
    - **Xe bày chỉ có trên máy mình** (chủ dự án chốt: chỉ hiện khi đưa vé, không hiện sẵn). Lý do:
      - Không làm nặng máy người khác: 20 người × 5 xe ≈ 300.000 tam giác khi có mô hình thật.
      - Không đè lên xe thật mọi người đang đỗ.
    - Giữ nguyên:
      - Không thu tiền vé; tiền gửi xe tính vào tiền trọ ở bước 4.6.
      - "🛵 Lấy xe" vẫn gọi xe đang dùng ra ở mọi nơi (#113).
      - Sạc ở 6 trụ dưới mái che (#115).
    - 6 điểm xuất hiện gần hàng bày xe lùi vào trong sân (t 66 / 84 → 80 / 94).
    - Cách làm:
      - `ServerModules/DungNhaTro` (`dungNhaXe`: chòi, `ChoLayXe`, `ChoBayXe1..6`, `CamNhaXe`).
      - `ServerModules/CuaHangXe` (`docGara` đọc chỗ đưa vé; `taoMauTrungBay` dựng 21 mẫu xe trưng bày vào `ReplicatedStorage/MauXeGara` để client clone; câu báo lỗi).
      - `Client/CuaHangXe` (`moNhaXe`, `bayXe`, `camNhaXe`, `veNhaXe`, `dongNhaXe`, bảng `BangNhaXe`).
      - `DungKhu1.DungDiem` chỉ dựng vòng khi `sau` > 0; điểm 35 trong `Shared/DiemKhu1` đặt `sau` = 0.
    - **Đã thử trong Studio 30/11:**
      - Đứng ở vạch vàng thì hiện "🎫 Đưa vé lấy xe". Bấm vào thì 3 xe (Im Re Xanh, Lì Đòn, Chiến Mã) hiện thành hàng, camera nhìn Im Re Xanh (đang dùng).
      - Phím D sang Lì Đòn → "Lấy xe này" → bác nói câu dắt xe ra, Lì Đòn thành xe đang dùng.
      - Đóng thì hàng xe biến mất, camera trở lại. Output không lỗi. Place đã lưu.
    - **Chưa thử:** điện thoại thật (bấm ◀ ▶), sạc từ bảng nhà xe, thêm chỗ gara qua bảng mới.

119. **Mỗi người 1 phòng trọ: làm ở bước 4.6** (chủ dự án chốt 30/11):
    - Nhà trọ có 66 phòng, mỗi server 15–20 người nên ai cũng có phòng.
    - Vào game thì nhận 1 phòng trống. Game nhớ phòng quen: phòng đó còn trống thì được lại đúng phòng cũ, không thì nhận phòng khác. Cửa phòng mình có viền sáng + tên (chỉ mình thấy hay mọi người cùng thấy: chốt khi làm 4.6).
    - Vẫn đúng luật Mild: không vào trong phòng, không vào phòng người khác; "Về phòng ngủ" là cảnh trước cửa (#86). Làm cùng tiền trọ.
    - **Giữ 15–20 người mỗi server** (không tăng): cái làm nặng là số nhân vật, xe và dữ liệu mạng trên cả bản đồ, không phải nhà trọ. Đông hơn thì Roblox tự mở thêm server, mỗi server có nhà trọ riêng.
    - Xe đang dùng dựng ở sân thì mọi người cùng thấy (như ngoài phố, mỗi người tối đa 1 xe ngoài đường, #86). Xe trong gara chỉ hiện trên máy mình lúc đưa vé (#118).

120. **Bước 3.11 phần 2 – Chợ xe cũ (chỉ thu mua)** (chủ dự án chốt 30/11; làm theo LỘ TRÌNH D2, #7):
    - **Chỗ:** dải bãi dọc chợ Đồng Xuân (điểm 29). Quầy Chú Tư buôn xe cũ (người khối thô, tóc muối tiêu), ô che, vạch vàng đứng trước quầy, 6 xe cũ bày dọc bãi để làm cảnh. Mọi người cùng thấy, dựng lúc mở server.
    - **Bán ở chợ:** đứng ở vạch vàng → **"🤝 Bán xe cho Chú Tư"** (máy tính: E) → bảng mỗi xe 1 dòng: giá mua, độ bền, km, nút **🗣️ Mặc cả** và **💰 Bán · giá** (giữ 0,5 giây rồi xác nhận lần 2 "Bán … cho Chú Tư giá …?").
    - **Giá:**
      - Giá chợ = **60% giá mua × độ bền** (đồ trang trí × 30% khi có).
      - **Mặc cả mỗi xe 1 lần: +1% mỗi 5 cấp shipper, tối đa +10%**, cố định theo cấp, không ngẫu nhiên. Chưa tới cấp 5 thì Chú Tư từ chối nhưng không tính là đã mặc cả.
      - **Giá sàn 20%** giá mua. Làm tròn xuống 100đ.
      - Ví dụ: Lì Đòn 250.000đ → 150.000đ; Lách Khe Mini 30.000đ, cấp 8 mặc cả +1% → 18.100đ.
    - **Thu mua tận nơi:** 📱 → tab Cài đặt → **"📞 Thu mua xe tận nơi (80% giá chợ)" → "Gọi Chú Tư"**. Bán ở bất kỳ đâu (phải đang đi bộ), **80% giá chợ, không mặc cả**. Ví dụ Lì Đòn 120.000đ. Trang Cài đặt trong app giờ **cuộn được** (thêm dòng mới thì không còn vừa màn hình).
    - **Không bán được (hiện lý do):**
      - Chiến Mã Của Bố ("xe bố cho").
      - **Xe đang dùng** ("về nhà xe đổi sang xe khác trước").
      - Xe không mua bằng tiền game (Robux / nhiệm vụ / sự kiện).
      - Xe đang cầm giấy tờ / bị giữ.
      - Khi đang chạy đơn hoặc đang lái thử.
      - Xe đang sạc chậm trong nhà xe thì tự rút sạc (hoàn tiền phần chưa sạc) rồi bán.
    - **Khác LỘ TRÌNH D2 bước 2** (chủ dự án duyệt cách này 30/11): ra chợ bán **xe đang cất trong gara**, không phải chạy chính chiếc xe cũ ra chợ. Lý do: luật "không bán xe đang cưỡi" và cách đổi xe ở nhà xe (#118). Vẫn phải tự ra chợ mới được giá đủ + mặc cả.
    - **Chưa có mua xe cũ:** Chú Tư bán lại xe cũ (≈ 70% giá mới, độ bền 70%) để **bước 4.7** (khi có độ bền / tiệm sửa), vì bây giờ xe cũ chạy y hệt xe mới mà rẻ hơn sẽ làm lệch cân bằng. **Không làm** mua bán xe giữa người chơi (quy định Việt Nam + lừa đảo / nhân bản).
    - **An toàn:**
      - Client chỉ gửi mã xe; server tự tính giá, kiểm tra cách Chú Tư ≤ 16 studs (≈ 4,5 m), khóa chống bấm 2 lần.
      - **Xóa xe rồi cộng tiền trong cùng 1 bước** (cộng lỗi thì trả xe lại), lưu ngay, ghi log.
      - Tiền bán xe ghi sổ ví ("Bán xe: …"), **không tính vào "thực nhận"** của lần chơi (giống mua xe).
    - Cách làm:
      - Mới: `ServerModules/ChoXeCu`, `Client/ChoXeCu`. Remote `Remotes/ChoXeCu` (Xem / MacCa / Ban; server trả DanhSach / DaMacCa / DaBan / Loi; Attribute `ViTriChoXe`).
      - Sửa: `Server/KhoiDong`, `Client/LaiThuXe` (khởi tạo, nối nút 📱), `Client/ShipPho` (dòng Thu mua + trang Cài đặt cuộn), `SoThuNhap` (`laMuaSam` thêm "Bán xe").
    - **Đã thử trong Studio 30/11:**
      - Mua Lách Khe Mini 30.000đ → đổi lại Im Re Xanh ở nhà xe → ra chợ: bảng hiện Lách 18.000đ.
      - Mặc cả (cấp 8) → "Thôi được, chú thêm cho cháu tí tiền xăng!" → 18.100đ → bán (bấm 2 lần) → **cộng đúng 1 lần 18.100đ**, lần 2 báo "Không thấy xe này trong gara", chỗ gara còn 2.
      - 📱 Cài đặt → "Gọi Chú Tư" → bảng thu mua tận nơi: Lì Đòn 120.000đ (giá chợ 150.000đ), không có nút mặc cả.
      - Output không lỗi. Place đã lưu (bản 222).
      - ⚠️ Hồ sơ thử trong Studio của chủ dự án: tiền còn 109.345đ (mua Lách 30.000đ, bán lại 18.100đ).
    - **Chưa thử:** điện thoại thật (giữ nút Bán, cuộn trang Cài đặt), bán Lì Đòn thật.

121. **Chợ xe cũ dùng được bằng phím** (chủ dự án hỏi khi thử 30/11: "nút này không phải bấm E à"):
    - Bảng Chú Tư: dòng đang chọn có **viền vàng**; nút của dòng đó ghi phím tắt.
    - **Máy tính:** W / S (↑ / ↓) chọn xe · **giữ E** để bán · R mặc cả · Q đóng bảng. Hộp xác nhận: **E / Enter = Bán**, **Q = Thôi**.
    - **Tay cầm:** D-pad chọn, giữ X bán, Y mặc cả, A / B xác nhận / thôi.
    - **Điện thoại:** chạm dòng để chọn, chạm giữ nút Bán 0,5 giây rồi bấm Bán trong hộp xác nhận (như cũ).
    - Lúc bảng mở thì W / S dùng để chọn xe, nhân vật đứng yên.
    - **Sửa 30/11** (chủ dự án: "không bấm để chọn xe được"):
      - Cả dòng xe là nút bấm: bấm / chạm vào dòng nào thì dòng đó có viền vàng.
      - **Xe không bán được cũng chọn được**; bấm E thì hiện lý do (vd "Đang dùng · về nhà xe đổi sang xe khác trước").
      - Trước đây chỉ xe bán được mới chọn được, mà chỉ có 1 xe nên bấm xe khác không thấy gì.
    - Cách làm: `Client/ChoXeCu` (`phimBang`, `veChon`; `ganGiu` trả về `bat` / `tha` để phím E dùng chung thanh giữ).
    - Đã thử trong Studio 30/11: E mở bảng, giữ E → hộp "Bán Lì Đòn (29-SP 691.67) cho Chú Tư giá 151.500đ?" (nút ghi [E] / [Q]), Q → đóng hộp, xe vẫn còn.

122. **Biển số (bước 3.12, chốt và làm 30/11)** — chủ dự án: "mỗi xe 1 biển, khi nào cần mua biển số đẹp mới cần ra cửa hàng":
    - **Mỗi xe máy 1 biển ngẫu nhiên miễn phí** lúc mua (`29-SP xxx.xx`); xe đạp không có biển.
    - **Biển mua thêm là của người chơi**, nằm trong **"Kho biển của tôi"**, tối đa **2 × số chỗ gara** (3 chỗ → 6 biển, 5 chỗ → 10 biển). Có hơn 10 xe thì các xe còn lại dùng biển gốc.
    - **Mua ở quầy biển số** = tab "🔢 Biển" trong bảng cửa hàng xe (số 30 Trần Quang Khải): **tự chọn số thường, gõ 5 chữ số, 200.000đ tiền game**. Xem trước tấm biển 2 dòng; giữ 0,5 giây + xác nhận.
    - **Số đẹp** (lặp, gánh, sảnh, tứ quý, ngũ quý) game nhận ra và báo **"Số đẹp · mở bán sau"**; bán bằng Robux ở Giai đoạn 7, cùng quầy (giữ #47).
    - **Gắn biển ở nhà xe nhà trọ** (bác trông xe), miễn phí: chọn xe → "🔢 Gắn biển" (phím B, tay cầm Y) → chọn biển trong kho hoặc biển gốc.
      - 1 biển chỉ ở 1 xe; chuyển sang xe khác thì xe cũ tự về biển gốc.
      - Bán xe đang đeo biển mua (Chú Tư) → biển **về kho**, Chú Tư nhận xe kèm biển gốc.
    - Chặn dãy số nhạy cảm (vd 1488). **Không độc quyền** (nhiều người trùng số được), **không bán lại, không cầm**, không đổi chác giữa người chơi.
    - Cách làm:
      - `Shared/BienSo` (mới): `PhanLoai`, `DinhDang`, `HopLe`, `BiChan`, `HaiDong`, `GIA_THUONG`, `KhoToiDa`.
      - `DuLieuNguoiChoi`: xe có `BienGoc` (biển gốc cất lại khi đang đeo biển mua); hồ sơ có `KhoBien`.
      - `CuaHangXe` (server): lệnh `XemBien`, `MuaBien`, `GanBien`. Server kiểm tra 5 chữ số, đứng ở quầy / nhà xe, số đẹp, số chặn, trùng kho, kho đầy, tiền. In lại biển trên xe đang đỗ / đang cưỡi.
      - `SoThuNhap`: "Mua biển…" không tính vào thực nhận.
      - `ChoXeCu`: báo biển về kho khi bán.
      - `Client/CuaHangXe`: tab 🔢 Biển (ô nhập chỉ nhận số), bảng "Gắn biển" ở nhà xe.
    - Đã thử trong Studio 30/11:
      - Tab Biển: gõ "5a2222" → ô tự bỏ chữ, còn 52222 → "✨ Số đẹp · Tứ quý · mở bán sau". Kho 0/6.
      - Server trả đúng: 52222 → số đẹp; 14880 → không dùng được; "1234" → nhập đủ 5 số; 20491 → chưa đủ tiền (hồ sơ thử có 109.345đ).
      - Nhà xe: phím B mở bảng "Gắn biển cho Im Re Xanh" (✅ biển gốc 29-SP 918.08, kho trống).
      - Sửa luôn: viền tấm biển xem trước làm nhòe chữ, thứ tự tab. Place đã lưu (bản 228).
    - **Chưa thử:** mua biển thật và gắn / chuyển biển (hồ sơ thử chưa đủ 200.000đ), điện thoại thật.
    - **Sửa 30/11** (chủ dự án: "biển số bị che"): trong khung xe thô biển số nằm lọt trong bánh sau nên bị che. Dời biển ra sau bánh sau, dưới đèn hậu: xe số (0; 1,85; 3,15), xe ga (0; 1,95; 2,75); đèn hậu nâng / lùi theo để không bị biển che. Cách làm: `ServerModules/KhungXe`. Mẫu xe đẹp ở 5.4 cũng đặt `BienSo` ở chỗ không bị bánh / thùng che.


### Ngày 04/12/2026
123. **Bước 3.13 – Chống hack** (chủ dự án chốt 04/12, làm theo đề xuất của Claude; checklist LỘ TRÌNH mục E):
    - **Đã có từ trước:** server tính mọi tiền / giá / EXP; 8 Remote đều có giới hạn tần suất + khóa giao dịch; lấy / giao / mua / bán phải đứng đúng chỗ; lấy / giao nhanh hơn tốc độ xe thì không nhận; km không cộng khi đi quá tốc độ.
    - **Theo dõi di chuyển** (module mới `ServerModules/GiamSat`): mỗi 0,5 giây server đo vị trí mọi người.
      - **Chạy quá nhanh:** đi bộ > WalkSpeed × 1,3; trên xe > tốc độ tối đa mẫu xe × 1,25. Dùng "ngân sách quãng đường" tích tối đa 3 giây, để người mạng lag (vị trí về dồn) không bị bắt nhầm.
      - **Dịch chuyển:** nhảy quá xa trong 1 lần đo, hoặc vọt lên cao > 25 studs.
      - **Bay:** cao hơn mặt đất / sàn > 12 studs mà không rơi xuống quá 3 giây.
      - Game tự đưa người đi (xuất hiện, hết lái thử, công cụ thử) thì được miễn (`GiamSat.ChoPhepDichChuyen`).
    - **Xử lý theo bậc** (điểm trong 2 phút gần nhất; chạy nhanh 1 điểm, dịch chuyển / bay / giao đơn quá nhanh 2 điểm):
      - Mỗi lần vi phạm lúc đi bộ: **kéo về chỗ hợp lệ gần nhất** (đang lái xe thì chỉ ghi điểm).
      - **≥ 3 điểm:** 5 phút không được thưởng "Giao nhanh" (tính như Đúng giờ, sao tối đa 4).
      - **≥ 8 điểm: mời ra khỏi phòng** kèm câu nhắc nhẹ. **Không cấm vĩnh viễn tự động** (có thể là mạng yếu); chủ game tự quyết sau khi xem log.
      - Hồ sơ có sổ **`ViPham`** (Tong, BiMoiRa, LanCuoi, LyDoCuoi); Output ghi dòng `[GiamSat]` có tên + UserId.
    - **Giới hạn đơn / tiền** (OrderService): tối đa **3 đơn giao xong mỗi phút** (đơn thứ 4 bị từ chối + 2 điểm); **trần tiền công 4.000.000đ trong 60 phút** (≈ 2 lần xe ga tốt nhất Bản 1.0, đã tính cao điểm / mưa), vượt thì đơn đó không trả tiền, biên nhận ghi "⚠️ Vượt trần thu nhập 60 phút". Cân lại ở 6.7.
    - **Người chơi không va chạm nhau** (CollisionGroup `NguoiChoi`): đi xuyên qua nhau, không ai đứng chặn cửa phòng, cầu thang, quầy.
    - 2 Remote một chiều (`DonThongBao`, `XeThongBao`): người hack gửi ngược lên thì bỏ qua (trước đó Output báo lỗi "queue exhausted").
    - **Chủ game và mọi người khi thử trong Studio được miễn theo dõi** (để công cụ thử dịch chuyển vẫn dùng được). Muốn thử chống hack trong Studio: lúc đang Play đặt Attribute `ServerStorage.GiamSatThu = true`. Công cụ thử Studio: `_GiamSat:Invoke("TrangThai" | "ThuDon" | "ThuTien", userId, so)`.
    - Cách làm: mới `ServerModules/GiamSat`; sửa `Server/KhoiDong` (khởi động ngay sau hồ sơ), `OrderService` (`DuocGiaoDon`, `DuocTraTien`, `DangNghi`), `XeService` (miễn khi hết lái thử), `CuaHangXe` (miễn khi dùng công cụ thử), `DuLieuNguoiChoi` (`ViPham`).
    - **Đã thử trong Studio 04/12** (bật chế độ thử):
      - Dịch chuyển 200 studs → bị kéo về đúng chỗ cũ.
      - Chạy 45 studs/giây (đi bộ tối đa 21) → bắt được sau ~3 giây.
      - Lơ lửng cao 20 studs → bắt được sau 3,1 giây.
      - Giao đơn thứ 4 trong 1 phút bị từ chối; tiền công 3.950.000đ + 100.000đ vượt trần bị từ chối.
      - Điểm lên 9 → bị mời ra khỏi phòng; hồ sơ ghi `ViPham` Tong 5, BiMoiRa 1.
      - Gửi 2.816 gói rác vào cả 8 Remote (số khổng lồ, NaN, chuỗi 5.000 ký tự, đòi "CongTien", "Tien"…) → tiền không đổi, server không lỗi script.
      - Chơi bình thường (đi bộ, nhảy, lái Lì Đòn hết ga, rẽ) → 0 lần bị tính vi phạm. Mọi khối va chạm được đều dò được bằng tia (không bắt nhầm "bay" trên cầu thang / hành lang).
      - Place đã lưu (bản 233).
    - **Chưa thử:** máy yếu / mạng lag thật trên điện thoại.
    - **Để sau:** CSGT xét tốc độ theo giới hạn phố (4.10), tốc độ theo mức tắc đường (4.2) cũng do server kiểm tra.
    - **Sửa 04/12** (chủ dự án thử 2 người: "vẫn chưa đi xuyên qua nhau được"):
      - **Nguyên nhân:** thân người đã đi xuyên được, nhưng bộ lái xe (`Client/LaiThuXe`) tự dò vật cản phía trước bằng tia / khối dò, và chỉ bỏ qua nhân vật + xe của chính mình. Vì vậy xe vẫn bị người khác chặn.
      - **Sửa:** các phép dò của bộ lái xe (`thamSoVa`, `thamSoDiBo`) và đi bộ trong nhà (`Client/DiTrongNha`: `thamSo`, `thamSoNT`) dùng nhóm va chạm `NguoiChoi`, nên bỏ qua người chơi khác.
      - Nhóm `NguoiChoi` được đăng ký sẵn trong place (không chờ server tạo), máy người chơi biết ngay khi vào game.
      - Đã thử trong Studio: đặt "người giả" thuộc nhóm `NguoiChoi` trước xe → xe đi xuyên qua. Đổi khối đó sang nhóm thường → xe dừng trước khối như gặp tường. Place đã lưu (bản 234).
    - **Va chạm giữa xe người chơi** (chủ dự án hỏi 04/12): **giữ đi xuyên qua nhau** ở Bản 1.0. Phương án **"va chạm mềm"** làm cùng bước 4.2 Tắc đường (sửa bộ lái 1 lần):
      - mỗi máy tự dò xe / người phía trước → tự phanh, dừng sát, phải lách; không đẩy hay húc được ai;
      - bị 1 người chặn đứng yên quá ~2 giây thì được đi xuyên; chỗ hẹp (cổng, cửa quán, cầu thang, hành lang, vạch trước quầy) luôn đi xuyên;
      - người đi bộ vẫn đi xuyên nhau;
      - va người chơi khác không trừ vạch an toàn hàng.
      - Dung lượng / độ nặng gần như ngang nhau (thêm vài KB code, mỗi khung hình < 0,1 mili giây). Không làm va chạm vật lý thật (giật khi lag, dễ bị phá, nặng điện thoại).

124. **Bước 4.1 – Ngày / đêm, đèn đường, mưa, đèn xe** (chủ dự án chốt 04/12):
    - **Chốt:** dựng cột đèn đường mới dọc phố; mưa khoảng **1 trận / 48 phút, mỗi trận 3–5 phút**; ban đêm **tối vừa** (vẫn đọc rõ đường, biển), **trong ngõ tối hơn**; **đèn xe tự bật** (gộp vào 4.1).
    - **Ngày / đêm** (`Client/NgayDem`, mỗi máy tự tính từ đồng hồ chung nên mọi người cùng giờ, không tốn mạng):
      - Trời theo giờ game: hửng sáng 05:00, trưa nắng, **hoàng hôn cam 17:00–18:30**, đêm xanh thẫm.
      - Đêm "tối vừa" (vẫn thấy rõ sân, đường, biển số nhà). **Vào ngõ lúc tối** thì máy tự giảm sáng thêm (phơi sáng −0,35, ánh sáng môi trường còn 60%).
      - **Dòng giờ dưới bản đồ nhỏ:** biểu tượng (☀️ 🌅 🌇 🌙 🌧️) + giờ game, dòng dưới ghi hệ số nếu có, vd "Đêm khuya ×1,15", "Cao điểm + Mưa ×1,4".
    - **Đèn đường** (công cụ dựng mới `ServerModules/DungDenDuong`, chạy trong Edit; dựng lại Khu 1 thì chạy sau `DungNhaTro`):
      - **807 đèn cột** trên vỉa hè sát bó vỉa, cần đèn vươn ra lòng đường, xen kẽ 2 bên; đường lớn / phố lớn cách ~34 m, phố nhỏ ~39 m.
      - **45 đèn treo tường trong ngõ**, thưa hơn (~45 m) → ngõ tối hơn phố.
      - Tránh ngã tư, không đè nhà / biển / đèn tín hiệu / điểm chức năng / nhà trọ; 2 đèn cách nhau ≥ 40 studs. Tổng 3.363 khối, không dùng đèn thật (#38).
      - Bóng Neon + **vũng sáng mờ** dưới chân cột; **tự sáng 18:30–05:30**, chỉ đèn trong ~150 m quanh camera (Tag `DenDuong`, chạy được với StreamingEnabled).
    - **Mưa** (module mới `ServerModules/ThoiTiet`, server quyết định, chung cả server):
      - Trận đầu sau khi mở server 8–30 phút, rồi cứ 38–58 phút (trung bình 48) một trận, mỗi trận 3–5 phút.
      - **Báo trước 30 giây** ("🌧️ Trời sắp mưa · đơn nhận lúc mưa tiền công ×1,25"), trời xám dần; lúc mưa / tạnh cũng có dòng báo.
      - Hiệu ứng trên máy mình: trời xám, mù, nhiều mây; **vệt mưa** sinh trong khung nhìn trước camera (Hiệu ứng Thấp / Vừa / Cao: 300 / 600 / 1.000 hạt mỗi giây; điện thoại tự giảm thêm theo đồ họa); **dưới mái / trong nhà thì tắt mưa**, tiếng mưa nhỏ lại.
      - **Tiếng mưa:** âm "Rain Sounds for Sleeping, Pt. 80" (mã 95205472346857, đối tác nhạc của Roblox, dùng miễn phí), có 2 âm dự phòng.
      - **Tiền công ×1,25** cho đơn tạo lúc đang mưa (`DongHoTheGioi.HeSoThoiDiem`), cộng dồn với cao điểm / đêm khuya, trần ×1,4 (vd đêm khuya + mưa = ×1,4).
      - Để sau: mưa làm tắc thêm 1 mức + ngập (4.2), năng lượng / bộ đồ đi mưa (4.5, 4.8).
    - **Đèn xe tự bật** (`Client/DenXe`, không cần nút, không có lỗi CSGT "đi không đèn"):
      - Ban ngày: đèn pha dịu. **18:30–05:30 hoặc khi mưa:** đèn pha, đèn hậu sáng Neon.
      - **Phanh** (xe giảm tốc nhanh): đèn hậu sáng bừng. **Xe đạp lúc tối:** đèn đỏ sau nhấp nháy.
      - **Xe của mình:** 1 đèn chiếu thật rọi mặt đường phía trước (độ sáng 5, xa 50 studs). **Xe người khác:** chỉ Neon + vệt sáng giả trên mặt đường, trong ~60 m. Mỗi máy tự đoán xe nào đang phanh, không tốn mạng. Xe đỗ tắt đèn.
      - Mô hình xe đẹp (5.4) chỉ cần giữ tên khối `DenPha` / `DenHau`.
    - **Công cụ thử trong Studio:** đặt Attribute `workspace.GioThu` (vd 12, 17.9, 22) để xem 1 giờ cố định; `ServerStorage._ThoiTiet:Invoke("Mua" | "MuaNgay" | "Tanh")`.
    - Cách làm: mới `ServerModules/ThoiTiet`, `ServerModules/DungDenDuong`, `Client/NgayDem`, `Client/DenXe`; sửa `Shared/DongHoTheGioi` (thời tiết, `TroiToi`, hệ số mưa, `GioThu`), `Server/KhoiDong`, `Client/LaiThuXe` (khởi tạo 2 module mới).
    - **Đã thử trong Studio 04/12:**
      - 23:03 đêm khuya: sân nhà trọ tối vừa, dòng giờ "🌙 23:06 · Đêm khuya ×1,15".
      - Ngoài phố: đèn đường sáng, có vũng sáng (đèn đã tải về máy: 144, trong 150 m đang sáng: 29).
      - Mưa ban đêm: trời mù, tiếng mưa chạy (dài 62 giây, lặp), "Đêm khuya + Mưa ×1,4".
      - 13:00 mưa: trời xám, có mây, vệt mưa, "Trời mưa ×1,25".
      - 17:53: hoàng hôn cam, "Cao điểm ×1,2".
      - 22:00 trong ngõ: tối hơn rõ, vẫn thấy đường.
      - Lên xe lúc 22:00: đèn pha, đèn hậu sáng, đèn chiếu rọi mặt đường phía trước.
      - Output không lỗi. FPS trong Studio không đổi so với ban ngày. Place đã lưu (bản 237).
    - **Chưa thử:** 2 người (vệt sáng + đèn phanh xe người khác), điện thoại thật (độ dày hạt mưa, FPS ban đêm có đèn).
    - **Sửa 04/12** (chủ dự án: "chưa thấy mưa"): hạt mưa (ParticleEmitter) bị Studio / điện thoại tự cắt bớt theo đồ họa nên gần như không thấy. Thêm **giọt mưa dạng khối mảnh** (70 / 130 / 220 giọt theo Hiệu ứng Thấp / Vừa / Cao) rơi trong khung nhìn 6–34 studs trước camera, dời cả loạt mỗi khung hình bằng `workspace:BulkMoveTo` (nhẹ). Dưới mái thì giấu hết. Đã thử: 130 giọt rơi, thấy rõ mưa. Place đã lưu (bản 238).
    - **Mưa giống thật hơn** (chủ dự án yêu cầu 04/12, không thêm tài nguyên tải về, không nặng thêm):
      - Mỗi giọt dài 1,3–2,7 studs, đậm nhạt khác nhau, rơi 58–74 studs/giây; mỗi trận có 1 hướng gió xiên nhẹ (mọi máy giống nhau).
      - Vệt giọt nghiêng theo chuyển động của camera: chạy xe nhanh thì mưa tạt xiên về phía mình.
      - **Giọt rơi tới đâu dừng ở đó** (đường, mái che, mái hiên…), chạm thì **bắn tóe 1 vòng nước nhỏ** (40 vòng dùng lại xoay vòng, tối đa 6 vòng mới mỗi khung hình, chỉ trong 30 studs quanh camera). Mỗi giọt dò 1 tia lúc sinh ra (~7 tia / khung hình).
      - Hạt mờ chỉ còn làm "màn mưa" phía xa (120 / 220 / 350 hạt mỗi giây).
      - Đứng dưới mái: tắt giọt, **tiếng mưa bị chắn** (lọc bớt âm cao bằng `EqualizerSoundEffect`, có sẵn trong Roblox).
      - Đã thử: 130 giọt + 12 vòng tóe đang hiện, chạy xe 30 km/h trong mưa (đèn pha tự bật), Output không lỗi. Place đã lưu (bản 240).
125. **Bước 4.2 – Tắc đường giống thật + va chạm mềm** (chủ dự án chốt 04/12: "ok e làm như này đi cho hợp lý"):
    - **Tắc có nguyên nhân, lan ngược từ 1 điểm nghẽn:** sát điểm nghẽn ≤ ~15 m là **Tắc cứng** (chỉ cao điểm tối), tới ~60% chiều dài hàng là **Tắc**, xa hơn là **Đông**. Hàng xe dài dần khi vào cao điểm, ngắn dần khi hết giờ.
    - **Nguyên nhân làm ở 4.2:**
      - 🚦 **Giờ cao điểm:** trưa 10–13 giờ 3 ngã tư, tối 17–20 giờ 5 ngã tư (chọn trong 21 ngã tư có đèn trên đường lớn / phố lớn, mỗi ngày game đổi chỗ). Hàng tắc tối đa ~62 m (trưa) / ~95 m (tối), lan sang đoạn trước cùng tên phố.
      - 🚚 **Xe tải nhỏ đỗ bốc hàng:** 08–16 giờ, 2 chỗ trên phố nhỏ phố cổ, đổi chỗ ~2,7 giờ game. Xe tải chắn 1 làn (có va chạm), người khuân thùng; tắc ~13 m sau xe tải rồi đông ~31 m, chiều ngược lại hơi đông.
      - 🏫 **Tan trường:** 10:45–11:30 và 16:45–17:30, 8 trường; 4 phụ huynh đỗ xe máy chờ trước cổng; tắc ±13 m, đông ±36 m.
      - Nền chung vẫn giữ: cao điểm đường lớn / phố lớn / phố nhỏ ít nhất "Đông", ngõ không tắc. **Mưa +1 mức** (tối đa Tắc; Tắc cứng giữ nguyên).
    - **Mọi người thấy cùng chỗ tắc:** server tính đám tắc 5 giây / lần, gửi bằng 1 Attribute chuỗi ngắn; xe tải / phụ huynh do server dựng (`Workspace/SuCoGiaoThong`). **Xe máy NPC** trong dòng tắc mỗi máy tự vẽ (khối thô, không va chạm, 15 / 25 / 40 xe theo Hiệu ứng, trong ~85 m quanh camera): dồn hàng, nhích từng đoạn, **dừng đèn đỏ**, bấm còi (tắc càng nặng còi càng nhiều), lách sang bên khi xe mình đi sát. Mô hình đẹp để 5.8.
    - **Tốc độ:** giữ 35 / 15 / 6 km/h × hệ số lách của xe. Đang tắc trên đồng hồ hiện nhãn "🔴 Tắc · tối đa 16 km/h · 🚚 Xe tải đỗ bốc hàng (phố …)".
    - **Chạy quá nhanh trong đoạn tắc** (> 1,5 × giới hạn, 2 lần đo liền): mất thưởng "giao nhanh" của đơn đó (dòng "Đúng giờ (chạy quá nhanh trong đoạn tắc)"), ghi log; **không** tính điểm vi phạm.
    - **Chỉ đường tránh tắc** (Dijkstra nhân hệ số theo mức tắc). **Thời gian cho phép của đơn tính theo tắc lúc nổ đơn**; thẻ đơn hiện "⚠️ Qua đoạn tắc · đã cộng X" khi được cộng ≥ 5 giây.
    - **Bản đồ:** bản đồ nhỏ và bản đồ to tô Đông vàng / Tắc đỏ / Tắc cứng nâu đỏ (dưới tuyến chỉ đường); bản đồ to ghim 🚦 / 🚚 / 🏫 ở điểm nghẽn.
    - **Va chạm mềm giữa xe người chơi:** sắp chạm xe / người phía trước (< ~3 m) thì xe tự phanh, dừng sát; bị chặn đứng yên quá 2 giây thì đi xuyên người đó; chỗ hẹp (ngõ, trước điểm chức năng, nhà trọ) luôn đi xuyên.
    - **Dời sang 4.3:** xe chết máy, đào đường, ngập, cây đổ, chợ họp, thủng lốp / tuột xích (thay va quẹt, bỏ hẳn va quẹt).
    - **File:** mới `Shared/TacDuong`, `ServerModules/GiaoThong`, `Client/GiaoThong`; sửa `TimDuong`, `GiamSat`, `OrderService`, `LaiThuXe`, `ShipPho`, `KhoiDong`.
    - **Đã thử trong Studio 04/12:** 18:12 → 5 ngã tư cao điểm, bản đồ có 238 đoạn đông / 115 tắc / 45 tắc cứng; 11:00 → 3 ngã tư + 2 xe tải + 6 trường tan học, vật gây tắc dựng đúng chỗ; 25 xe NPC hiện quanh người chơi; Output không lỗi. Place đã lưu (bản 241).
    - **Chủ dự án đã thử 04/12:** nhãn "🔴 Tắc / Tắc cứng · tối đa … km/h · 🚦 …", bản đồ nhỏ / to tô màu, xe chậm theo mức tắc đều hiện đúng. Nhận xét: "cảm giác tắc chưa thật, khung cảnh chưa nghẽn".
    - **Làm dòng xe giống tắc thật hơn** (chủ dự án chốt 04/12 các phương án A–F; G "xe mình bị NPC chắn, phải lách" **để sau** khi chơi thử):
      - **A. Xếp kín lòng đường:** hàng cách ~2 m; Tắc cứng 4–6 xe một hàng ngang (~95% chỗ), Tắc ~70%, Đông thưa, cách 1 hàng; không đặt xe giữa lòng ngã tư; dồn quanh camera, ưu tiên phía trước mặt (~73 m).
      - **B. Nhiều xe hơn:** xe máy 30 / 50 / 80 chiếc theo Hiệu ứng Thấp / Vừa / Cao; xe xa hơn ~40 m chỉ cập nhật 1/3 số khung hình.
      - **3 dáng xe khối thô:** xe ga (~50%), xe số (~40%), xe đạp (~10%); ~1/5 xe chở 2 người, một số xe chở thùng / bao hàng; người lái có đùi, áo, mặt, mũ bảo hiểm nhiều màu.
      - **C. Đèn:** đèn pha trắng + đèn hậu đỏ dạng Neon (không dùng đèn thật), bật từ chạng vạng 17:45 tới 06:00 hoặc khi mưa; đèn hậu sáng bừng khi xe phanh / dừng.
      - **D. Dòng xe nhích từng đợt** (đợt "đi" chạy từ đầu hàng ra sau ~5 m/giây), dừng đèn đỏ trước vạch dừng, qua ngã tư thì đi tiếp sang phố sau (ưu tiên cùng tên phố); lúc dừng người lái chống chân trái, xe hơi nghiêng; lúc chạy lắc lư nhẹ.
      - **E. Ô tô con + xe buýt nhỏ khối thô** (không logo, không tên hãng): đường đủ rộng mỗi khúc ~25 m có thể có 1 chiếc, xe buýt chỉ ở đường lớn / phố lớn; tối đa 2 / 5 / 8 ô tô và 0 / 1 / 2 xe buýt.
      - **F. Âm thanh + khói:** còi dày dần theo mức tắc (Tắc cứng ~1 tiếng / giây, có "bíp bíp", ô tô giọng trầm); khói ống pô mờ từ xe đang đứng (6 / 11 / 16 làn khói); tiếng ồn dòng xe "Traffic, Moderately Busy, Honks" (Pro Sound Effects, `9112887850`, dự phòng `9112888010`, `9112794617`) to dần theo mức tắc ở chỗ camera.
      - Không làm xe NPC leo vỉa hè (chưa chốt).
      - Đã thử trong Studio 04/12 (18:00, ngã tư Hàng Bông – Quán Sứ): 49 xe máy + 5 ô tô / buýt hiện quanh người chơi, 0 xe chồng lên nhau, FPS máy tính 60, tiếng ồn dòng xe chạy; Output không lỗi. Place đã lưu (bản 244).
    - **Chưa thử:** lái xe vào đoạn tắc (trần tốc độ + nhãn) với dòng xe mới, đơn có "đã cộng X", va chạm mềm 2 người, **FPS điện thoại với 50 xe NPC**.
    - **Tiếng động** (chủ dự án 04/12: "chưa nghe thấy"): lúc đó xe đang ở đoạn "Đông" nên tiếng nhỏ. Đã tăng: tiếng ồn dòng xe Đông 0,3 / Tắc 0,55 / Tắc cứng 0,8; còi xe máy 0,55, ô tô 0,7; Đông còi 2,5–5,5 giây / tiếng. Place đã lưu (bản 245).
    - **Độ dài ngày game:** đã bàn phương án 48 phút + đêm trôi nhanh gấp đôi; chủ dự án **giữ 24 phút (#13)**, xem lại sau playtest (mục 3).

126. **Bước 4.3 – Sự cố giao thông** (chủ dự án chốt 04/12: làm cả 6 sự cố, **đào đường / cây đổ chặn hẳn 1 con phố**, có **"📻 Đài Giao thông Phố"**):
    - Server quyết định (`ServerModules/GiaoThong`), mọi người thấy cùng chỗ, gửi cùng dữ liệu tắc của 4.2:
      | Sự cố | Khi nào | Trông thế nào | Ảnh hưởng |
      | --- | --- | --- | --- |
      | ~~🛵 Xe chết máy~~ → 🚗 Ô tô chết máy + 🛺 Ba gác đổ hàng (xem phần "Đổi sự cố xe" bên dưới) | Bất kỳ lúc nào | | |
      | 🔧 Thủng lốp / tuột xích | Bất kỳ lúc nào, 2–4 phút | Người ngồi sửa, bánh tháo ra, hộp đồ nghề | ~~Tắc~~ chỉ Đông nhẹ ~5 m |
      | 🚧 Đào đường | ~70% số ngày game, bắt đầu 07–12 giờ, tới 19:00 | Rào sọc đỏ trắng 2 đầu + biển "CÔNG TRƯỜNG · CẤM ĐI", hố, đống đất, cọc, 2 công nhân áo cam (không phù hiệu) | **Chặn hẳn cả đoạn phố**, phải đi vòng |
      | 🌊 Ngập | Khi mưa + 4 phút sau khi tạnh, 5 đoạn trũng cố định | Mặt nước trên lòng đường | Tắc; xe đạp chậm thêm 20% |
      | 🌳 Cây đổ | Lúc vừa tạnh mưa (60%), 6–10 phút | Thân cây nằm ngang đường, tán lá, gốc gãy, rào 2 đầu + biển "CÂY ĐỔ · CẤM ĐI", công nhân cây xanh | **Chặn hẳn cả đoạn phố** |
      | 🧺 Chợ họp | 05:00–08:00 mỗi ngày, 3 đoạn phố sát chợ Đồng Xuân | Sạp, bạt màu, thúng, người bán ngồi; sạp lấn ~1/3 nửa lòng đường | Tắc cả đoạn |
    - Xe chết máy + thủng lốp tối đa 3 vụ cùng lúc (trung bình ~1 vụ mới mỗi 70 giây).
    - **Chặn đường:** chỉ chặn **phố nhỏ** dài 22–90 m, 2 đầu đều là ngã ba / ngã tư (luôn có đường vòng), không có quán / điểm chức năng sát đoạn đó (77 phố đủ điều kiện). Rào có va chạm, chỉ ngang lòng đường. Chỉ đường tự tránh (đã thử: tuyến từ đầu này sang đầu kia đi vòng, không qua đoạn chặn); bản đồ tô đoạn chặn màu xám đậm; tắc dồn ~22 m ở các phố đổ vào 2 đầu.
    - Mọi sự cố có ghim trên bản đồ to (🛵 🔧 🚧 🌊 🌳 🧺, tối đa 16 ghim), nhãn trên đồng hồ tốc độ ghi nguyên nhân; thời gian cho phép của đơn tự cộng bù như 4.2.
    - **📻 Đài Giao thông Phố:** 1 dòng chữ trên đồng hồ tốc độ, 6,5 giây / câu, xếp hàng: chặn đường và chợ họp báo cho mọi người; xe chết máy / thủng lốp chỉ báo khi ở gần (~200 m); ngập gộp tên tối đa 3 phố vào 1 câu. Vd "📻 Đài Giao thông Phố: Cây đổ chắn ngang phố Hàng Vôi, cấm đi. Mời đi đường khác." Giọng đọc làm ở 5.7.
    - **Xe NPC:** không vào phố bị chặn, không đặt chồng lên xe tải / xe chết máy / sạp chợ; xe máy lách qua, ô tô đứng chờ phía sau.
    - **Công cụ thử Studio** (thanh lệnh, tab Server khi đang Play): `game.ServerStorage._GiaoThong:Invoke("DaoDuong" | "CayDo" | "Ngap" | "ChoHop" | "ChetMay" | "ThungLop", x, z)`: đặt sự cố ở đoạn gần (x, z) nhất, kéo dài 5 phút.
    - Cách làm: sửa `ServerModules/GiaoThong` (mục "SỰ CỐ GIAO THÔNG"), `Shared/TacDuong` (`CHAN`, `BiChan`, tên + biểu tượng sự cố, màu cấm đường), `Client/GiaoThong` (Đài, né vật cản, xe đạp lội nước), `Client/ShipPho` (16 ghim).
    - **Đã thử trong Studio 04/12:** ép đủ 6 sự cố quanh nhà trọ → vật dựng đúng (đào đường 44 khối, cây đổ 41, chợ họp 162…), 7 điểm nghẽn về máy người chơi, 2 đoạn bị chặn tô xám, Đài báo "Cây đổ chắn ngang phố Hàng Vôi…", chỉ đường tránh 2 đoạn chặn; Output không lỗi. Place đã lưu (bản 247).
    - **Chỉnh sau khi chủ dự án xem 04/12:**
      - Rào chắn thêm **2 đèn vàng nhấp nháy** ở 2 đầu (Neon, Tag `DenCanhBao`, máy người chơi tự nhấp nháy 0,5 giây).
      - **Cây đổ / hố đào dời lên ngay sau rào đầu phố** (trước ở giữa đoạn, đứng ngoài rào không thấy).
      - Xe NPC đang ở trong phố lúc phố bị chặn thì tự biến mất (trước còn sót 2 xe).
      - **Nước ngập giống thật hơn** (chủ dự án: "độ sóng sánh, xe bắn nước lên"), chỉ máy mình vẽ, trong ~60 m quanh camera, dùng lại khối có sẵn:
        - mặt nước độ trong / độ bóng dao động nhẹ + gợn tròn lan ra rải rác;
        - xe chạy qua (xe mình, xe người khác, xe NPC): **nước bắn tóe 2 bên bánh trước** theo đường cong (chạy nhanh bắn cao và nhiều hơn, ô tô bắn rộng hơn), gợn ở bánh trước, **vệt sóng loang sau đuôi xe**, giọt rơi xuống tạo gợn nhỏ;
        - giọt tối đa 30 / 60 / 90, gợn 14 / 26 / 40 theo Hiệu ứng Thấp / Vừa / Cao;
        - **tiếng lội nước** khi xe mình đi trong chỗ ngập, to dần theo tốc độ ("Water Lap, Small Waves, Slosh", Pro Sound Effects, `9120570701`).
        - Đã thử: 41 giọt + 26 gợn đang hiện khi xe NPC lội qua, FPS máy tính 60.
      - Thêm công cụ thử chỉ trong Studio: Attribute `DichChuyenThu` (CFrame) trên người chơi → xe đang lái nhảy tới đó (`Client/LaiThuXe`).
      - **Nước ngập (chỉnh tiếp):** màu đổi sang **xám nâu ngả xanh rêu, đục** (Transparency 0,16), các khúc nước nối khít (trước chồng 2 studs → vạch sẫm ngang đường); bỏ lớp "ô sóng" vuông (nhìn thành mảng), thay bằng ~14 gợn tròn rất mờ / giây lan chậm 2–4 giây. Đã thử: dùng nước Terrain (mép răng cưa 4 studs, màu nước dùng chung với Hồ Gươm) và vật liệu AI (giống bùn đóng băng) → không dùng.
      - Chợ họp chỉ chọn đoạn phố dài ≥ 100 studs (~28 m), đoạn ngắn không còn chỗ bày sạp.
    - **Đổi sự cố xe + làm lại dòng xe** (chủ dự án chốt 04/12: "xe chết máy như này không gây tắc được", "không phải dừng lại mới thấy xuất hiện xe", "đường thoáng cũng phải có thưa thớt vài xe", "tăng dần, không đột ngột"):
      - Bỏ "xe máy chết máy". Thay bằng **🚗 Ô tô chết máy** giữa làn (đèn khẩn cấp cam nháy, nắp ca-pô mở, tam giác cảnh báo đỏ phía sau ~3 m, tài xế đứng gọi điện; Tắc ~35 m, Đông ~90 m phía sau, chiều ngược lại Đông; 4–6 phút) và **🛺 Ba gác đổ hàng** (thùng, bao tải đổ ra làn bên cạnh, người cúi nhặt; Tắc ~28 m, Đông ~70 m; 3–5 phút). Chỉ ở đường rộng ≥ 18 studs. Tắc lan sang đoạn phía sau cùng tên phố nếu chỗ chắn gần đầu phố.
      - **🔧 Thủng lốp** giữ, hạ xuống **chỉ Đông nhẹ ~5 m** (xe dắt vào lề).
      - Tỉ lệ khi tự xuất hiện: ô tô 45% · ba gác 25% · thủng lốp 30%; tối đa 3 vụ cùng lúc.
      - **Dòng xe NPC làm lại** (`Client/GiaoThong`, mục "DÒNG XE NPC"):
        - đường nào cũng có xe, mật độ nền (xe / 100 studs / 1 chiều): đường lớn 2,6 · phố lớn 2,0 · phố nhỏ 1,3 · ngõ 0,25; đêm khuya ×0,3, 05–06 / 21–23 giờ ×0,6, cao điểm ×1,5; tắc càng nặng càng nhiều xe (× (1 + 2,2 × mức)), tối đa theo bề ngang làn;
        - xe chỉ **sinh / cất ở chỗ khuất tầm nhìn** (ngoài góc nhìn, xa > ~24 m, hoặc sau nhà); hết xe thì "mượn" xe xa nhất đang khuất; đã đo 8 giây: 0 xe hiện / mất trong tầm nhìn gần;
        - mỗi xe tự chạy kiểu **bám xe trước**: tốc độ muốn đi riêng (xe máy 28–45 km/h, xe đạp 14–20, ô tô 25–38), tăng tốc / phanh mượt, giữ khoảng cách 1,2 studs + 0,8 giây (ô tô 1,1 giây), dừng đèn đỏ trước vạch, tới ngã tư đi thẳng ~60% / rẽ, đúng chiều phố một chiều, xe máy thỉnh thoảng vào ngõ;
        - tốc độ bị giới hạn theo mức tắc tại chỗ và ~4 m phía trước → tới gần đoạn tắc chậm dần, dày dần; trong Tắc / Tắc cứng nhích từng đợt; xe máy bị chắn thì **lách sang khe bên cạnh**; gặp ô tô chết máy / ba gác / sạp chợ thì lách qua;
        - còi: cả lúc đường thoáng thỉnh thoảng 6–13 giây / tiếng.
      - Đã thử trong Studio 04/12: 30–41 xe đang chạy quanh người chơi, FPS 60, Output không lỗi.
      - Chủ dự án đã xem ô tô chết máy ở phố Hàng Đường (04/12): đúng chỗ, dòng xe máy dồn sang làn trái lách qua.
    - **Chỉnh ngày 05/12:**
      - **Ô tô chết máy:**
        - Đèn khẩn cấp gồm 4 đèn góc to hơn, cộng 2 gương chiếu hậu có đèn. Tất cả nhấp nháy cam (Tag `DenKhanCap`).
        - Tam giác cảnh báo là 3 thanh khép kín, chỉ phản quang (không dùng Neon), đặt cách đuôi xe ~5 m.
      - **Sạp chợ họp đẹp hơn** (chủ dự án duyệt 05/12), có 3 kiểu sạp:
        - **A:** bàn sạp + bạt nghiêng trên 2 cột (~55%).
        - **B:** ô dù tròn sọc màu + kệ thấp (~25%).
        - **C:** mẹt bày sát đất, người bán đội nón lá (~20%).
        - Mẹt nhiều màu hàng (rau, quả, cá…). Người bán ngồi ghế nhựa đỏ, áo nhiều màu.
      - **Sạp lên vỉa hè, đèn sạp, người bán cử động** (chủ dự án yêu cầu 05/12):
        - **Vị trí:** sạp A / B **bày trên vỉa hè** khi vỉa hè đủ rộng (≥ 4,5 studs ≈ 1,3 m). Sạp C (mẹt) vẫn **lấn xuống mép lòng đường** như chợ cóc. Cứ ~3 sạp lại có **1 khách dừng xe máy sát mép đường đứng mua**; chính chỗ này gây tắc.
        - **Đèn:**
          - Bóng đèn treo dưới bạt (2 bóng ở sạp A) và dưới ô (1 bóng ở sạp B), có dây điện.
          - Ánh sáng vàng ấm dạng Neon (không dùng đèn thật), kèm **vũng sáng mờ** dưới sạp.
          - Tự bật từ 17:45 tới 06:10 hoặc khi mưa (Tag `DenSap`, `VungDenSap`; máy người chơi tự bật / tắt).
        - **Người bán cử động** (chỉ máy mình vẽ, trong ~22 m quanh camera):
          - Khi ngồi: đung đưa nhẹ, ngó qua ngó lại.
          - Cứ 10–25 giây: đứng dậy, đi vòng ra trước sạp, cúi xếp hàng / chào khách ~2 giây, rồi quay về ghế ngồi.
          - Mỗi người bán là 1 Model (Tag `NguoiBanCho`, Attribute `GocNgoi`, ModelStreamingMode Atomic). Ghế ở ngoài Model nên vẫn đứng yên.
        - **Kết quả thử trong Studio 05/12** (chợ họp phố Đồng Xuân, 05:06 sáng):
          - 177 bóng đèn đều sáng.
          - 21/21 người bán trong tầm nhìn đều cử động.
          - Output không lỗi.
          - Chủ dự án đã xem: ổn.
      - **🛺 Ba gác đổ hàng** (chủ dự án yêu cầu 05/12: "người cúi nhặt hàng phải cử động nhặt hàng xong bốc lên xe"):
        - Người phụ xe có 2 chân, thân, đầu, 2 tay. Lần lượt nhặt 4 món hàng rơi:
          1. Đi tới món, cúi xuống ôm lấy, bê lên trước ngực.
          2. Đi về thành trái xe, nhấc qua thành rồi đặt lên thùng.
          3. Xếp xong cả 4 món thì đứng kéo dây chằng hàng.
        - Hoạt cảnh chỉ chạy trên máy mình, khi đứng trong ~30 m. Đi xa rồi quay lại thì người phụ xe nhặt lại từ đầu.
        - Đã kiểm tra trong Studio: cả 4 món lần lượt lên thùng. Chủ dự án đã xem: ổn.
      - **🔧 Thủng lốp → hàng vá xe vỉa hè** (chủ dự án yêu cầu 05/12: thợ bị mất nửa người, đồ nghề sơ sài, xe để dưới đường, thợ ngồi trên vỉa hè, thêm vài xe, khách ngồi ghế nhựa chờ, mọi người cử động):
        - **Xe:** 3 xe máy đỗ sát bó vỉa dưới lòng đường (1 xe đang vá + 2 xe khách), có yên, tay lái, đèn pha, chắn bùn, chân chống.
        - **Thợ:** ngồi ghế đẩu trên vỉa hè, có đủ đùi, cẳng chân, tay, mũ lưỡi trai. Làm theo vòng:
          1. Nhúng săm vào chậu nước tìm lỗ thủng.
          2. Giơ săm lên soi.
          3. Đứng dậy ra máy bơm cầm dây hơi bơm.
          4. Về ngồi, với ra bánh sau ráp săm.
          5. Nghỉ tay ngó ra đường.
        - **Đồ nghề:** máy bơm hơi (bình đỏ, đồng hồ, bánh, dây hơi), chậu nước, hộp đồ nghề mở nắp, ghế gỗ bày cờ lê / kìm / cuộn keo, chồng 3 lốp cũ, lốp dựng tường + tấm bìa **"VÁ XE · BƠM HƠI"** (không tên tiệm, không thương hiệu).
        - **2 khách** ngồi ghế nhựa đỏ trên vỉa hè. Khách xem điện thoại, ngẩng lên ngó quanh, thỉnh thoảng đứng dậy ra mép đường khoanh tay xem xe rồi về ngồi.
        - Vỉa hè hẹp thì cả hàng lùi ra mép đường. Vẫn chỉ Đông nhẹ ~5 m.
        - Người là Model riêng (Tag `NguoiDong`, Attribute `Kieu`, `GocNgoi`, `CaoHong`). Máy người chơi dựng dáng (khớp hông / gối, tay, đầu) trong ~22 m, dời cả loạt bằng `BulkMoveTo`. Dùng lại được cho NPC khác sau này.
        - Đã kiểm tra trong Studio: thợ ra máy bơm và về ghế, 2 khách đứng dậy xem xe rồi ngồi lại. Chủ dự án đã xem: ổn.
      - **Câu hỏi mở:** chợ họp chỉ có 05:00–08:00 nên đèn sạp chỉ thấy khoảng 30 phút game. Có thêm **chợ đêm phố cổ** cuối tuần 18–23 giờ không? Chưa chốt.
      - Sự cố thử trong Studio giữ 15 phút (`THU_GIAY`). Place đã lưu (bản 256).
    - **Chưa thử:** chủ dự án lái tới rào chắn, nhìn tận mắt các vật dựng, ngập khi mưa thật, chợ họp lúc 05:00–08:00 thật, điện thoại.

127. **Bước 4.4 – Ngõ cụt** (chủ dự án chốt 05/12, phương án Claude đề xuất; làm theo #41, #52):
    - **5 ngõ cụt** lấy từ bản đồ (loại 5): C1 Ngõ Phủ Doãn, C2 Ngõ Hài Tượng, C3 Ngõ Hàng Khoai 1, C4 Ngõ 22 Hàng Vôi, C5 Ngõ 14 Lê Phụng Hiểu (đều đã cắt còn ~60 m).
    - **Cách app "dẫn nhầm":**
      - App coi như bản đồ cũ chưa cập nhật: tưởng cuối ngõ có **lối tắt** thông sang phố bên kia (nút phố gần nhất phía trước cuối ngõ, ≤ ~73 m).
      - Đơn bị "dính" thì lúc đi giao, tuyến chỉ đường đi vào ngõ như đường thật.
      - **Ngõ 22 Hàng Vôi** không có phố nào đủ gần phía sau nên không bao giờ dẫn nhầm; chỉ được ghi nhớ khi tự đi vào.
    - **Khi nào bị dính** (server quyết định lúc nổ đơn, chỉ xét đoạn quán → nơi giao):
      - Không áp dụng cho: người mới (chưa giao đủ 10 đơn), hàng sống 🐔, đơn ở Chợ đơn.
      - Tối đa 1 lần mỗi 10 đơn (đếm từ lần bị dẫn nhầm gần nhất).
      - Chỉ xét ngõ người chơi **chưa biết**.
      - Tuyến qua lối tắt phải nhanh hơn tuyến thật ít nhất 8 giây. App tính lối tắt đi nhanh hơn ngõ thường 1,4 lần.
      - Tiền công và thời gian cho phép vẫn tính theo tuyến thật.
      - Chưa có đơn gấp nên chưa phải loại trừ.
    - **Tới ~2/3 ngõ:**
      - Biển chỉ đường hiện **"⛔ Ngõ cụt · Quay đầu xe · đang tìm đường khác"** 3 giây, giọng đọc "Đang tìm đường khác".
      - Dòng nhắc "⛔ Ngõ cụt! Bản đồ app chưa cập nhật · đang tìm đường khác".
      - App tìm lại đường thật (bỏ lối tắt).
    - **Bù thời gian:**
      - Server kiểm tra người chơi đứng cách cuối ngõ ≤ 70 studs, rồi cộng bù **25–60 giây** (theo quãng vào + ra ngõ). Ngõ ~60 m thì khoảng 27 giây.
      - Thẻ đơn có dòng "↩️ Ngõ cụt · đã cộng 0:27", biên nhận có dòng "↩️ Bị dẫn nhầm vào ngõ cụt · đã cộng 0:27".
      - Vẫn đạt "Giao nhanh" như thường.
    - **Đánh dấu vĩnh viễn:**
      - Vào tới 2/3 một ngõ cụt chưa biết (bị dẫn nhầm hay tự đi, lái xe hay đi bộ) thì ngõ đó được ghi vào hồ sơ (`SoTay.NgoCut`).
      - Hiện "⛔ Đã ghi nhớ: Ngõ Hài Tượng là ngõ cụt (1/5)".
      - Bản đồ to trong app 📱 vẽ **nét gạch đỏ dọc ngõ + ⛔ ở cuối ngõ**. App không dẫn nhầm vào ngõ đó nữa.
    - **Huy hiệu "🏅 Thổ địa phố cổ"** khi biết đủ 5 ngõ: lưu `SoTay.HuyHieu.ThoDiaPhoCo` và hiện thông báo. Trang xem huy hiệu làm ở Sổ tay sau.
    - **Cách làm:**
      - Mới: `Shared/NgoCut` (tìm ngõ theo tên trong bản đồ, lối tắt giả, `OCuoiNgo`, `DocDaBiet`).
      - Sửa:
        - `Shared/TimDuong`: tham số thứ 4 `canhGia`, kết quả có `loiGia`.
        - `OrderService`: `xetNgoCut`, lệnh `NgoCut`; server gửi `NgoMoi` / `BuNgo` / `HuyHieu`; Attribute `NgoCutDaBiet`.
        - `CauHinhDon`: `NGO_CUT_*`.
        - `Client/LaiThuXe`: `GD.ngoBay`, vòng kiểm tra 2,5 lần / giây, thẻ đơn.
        - `Client/ShipPho`: `veNgoCut`.
      - Công cụ thử Studio: `_KiemTraDon:Invoke("EpNgoCut", userId, "C2")` → đơn kế tiếp (phím O) lấy hàng ngay chỗ đứng, giao nhà phố bên kia ngõ; `"QuenNgoCut"` xóa các ngõ đã biết.
    - **Đã thử trong Studio 05/12:**
      - Ép C2 → đơn có `bayNgo = C2`, giao Số 2 Hàng Giầy. Tuyến client qua lối tắt 24 giây / 391 studs, tuyến thật 28 giây / 461 studs.
      - Lấy hàng rồi vào sâu trong ngõ → Attribute `NgoCutDaBiet = C2`.
      - Giao xong → biên nhận "↩️ Bị dẫn nhầm vào ngõ cụt · đã cộng 0:27". Output không lỗi.
      - ⚠️ Hồ sơ thử: +1 đơn, +18.700đ.
    - **Chưa thử:** chủ dự án lái xe trọn vòng, điện thoại.

128. **Bước 4.5 – Thanh năng lượng, quán trà đá chém gió, ăn tại quán, túi đồ, cụng ly** (chủ dự án chốt 05/12 theo phương án Claude đề xuất; Sấm Sét khi tắt Ga giới hạn **chỉ tăng tốc gấp rưỡi**; **cụng ly làm luôn**):
    - **Thanh ⚡ 0–100:**
      - Hiện ngay dưới dòng giờ (dưới bản đồ nhỏ). Màu xanh; dưới 30 chuyển vàng và nhắc "Mệt rồi… ghé quán trà đá"; dưới 15 chuyển đỏ.
      - **Tụt:** lái xe ~4 điểm mỗi phút (chạy liền ~25 phút thì hết). Ở đoạn Tắc / Tắc cứng tụt nhanh hơn 20%.
      - **Leo cầu thang:** −1 mỗi tầng (~10 studs độ cao của sàn dưới chân) trong nhà tập thể / nhà trọ; bê hàng ⚖️ / 📦 ×2. Nhảy không tính.
      - **Không tụt** khi đi bộ trên phố, đứng yên, ngồi quán.
      - **Khi mệt:** dưới 15 xe tối đa 85% tốc độ; còn 0 xe tối đa 70%. Không bao giờ dừng hẳn.
      - Đi bộ không bị chậm vì mệt, để không vướng với "bê hàng nặng đi chậm 20%" (#98).
      - Lưu trong hồ sơ (`NangLuong`, `TuiDo`).
    - **Cách hồi năng lượng:**
      | Cách | Giá | Hồi |
      | --- | --- | --- |
      | 🍵 Trà đá (ngồi quán) | 3.000đ | +25 trong 8 giây |
      | 🌻 Trà đá + hướng dương | 8.000đ | +40 và nghe 1 tin đồn |
      | 🍜 Ăn tại quán (23 quán đồ ăn) | món rẻ nhất của quán × 60%, 15.000–40.000đ (vd Phở bò 36.000đ) | +30 đến +60 |
      | 🧊 Khăn lạnh | 5.000đ | +10, dùng cả trên xe, chờ 60 giây |
      | ⚡ Sấm Sét | 15.000đ | 30 giây tăng tốc ×1,5 (không vượt tốc độ tối đa / Ga giới hạn), hết thì −15 |
      | 💣 Đồ ăn bị bom | — | +20 "ăn luôn cho đỡ phí" (#103) |
    - **Ăn tại quán:** chỉ khi không chạy đơn (tránh trùng phím E với lấy hàng).
    - **Túi 🎒:** mỗi loại mang tối đa 3.
      - Mua ở quầy bà chủ quán trà đá, 2 tạp hóa, 5 siêu thị mini, 5 cửa hàng 24h (15 chỗ).
      - Nút 🎒 cạnh nút còi; phím **K** khăn lạnh, **T** Sấm Sét.
    - **3 quán trà đá chém gió** (khối thô, dựng lúc mở server, không sửa place): bờ hồ Hàng Trống, gầm cầu Phùng Hưng, Trần Nhật Duật.
      - **Bày biện:**
        - Bà chủ ngồi ghế đẩu sau tủ kính nhỏ (ấm trà, phích đá, hũ hướng dương, chồng cốc, biển bìa "TRÀ ĐÁ").
        - **6 ghế nhựa thấp cho người chơi**, xếp 1 hàng quay mặt ra phố, cùng 2 bàn thấp có cốc trà và đĩa hướng dương.
        - 2 khách NPC ngồi đầu dãy quay vào nói chuyện.
        - Ô che to, 2 bóng đèn tối tự sáng.
      - Vỉa hè hẹp (Trần Nhật Duật) thì bà chủ ngồi đầu dãy, tự chọn đầu không vướng nhà. Đã kiểm tra: không khối nào lấn vào nhà.
      - **NPC cử động:**
        - Bà chủ: rót trà, cắn hạt, quay sang chém gió.
        - Khách NPC: nói chuyện khua tay, ngửa cổ uống trà, cắn hạt, ngó phố, cười ngả người.
        - Dùng chung bộ dựng dáng người của hàng vá xe (#126).
      - Cốc trà màu nâu trà, không giống bia (mục B LỘ TRÌNH).
    - **Ngồi quán:**
      1. Đứng gần ghế trống, giữ **"🍵 Ngồi uống trà" [E]**. Server cho ngồi; ghế không tự ngồi khi đi ngang. Đang chạy đơn thì không ngồi được.
      2. Camera chuyển ra sau lưng, nhìn ra phố (#44). Game không nổ đơn vì đang không trên xe (#91).
      3. Bảng có: 🍵 Trà đá (phím 1) · 🌻 + hướng dương (phím 2) · 🛒 Mua đồ · 🥤 Cụng ly (phím C) · ⬆ Đứng dậy (Space).
      4. Uống trà thì tay cầm cốc, ~6 giây nhấp 1 ngụm. Mọi người cùng thấy.
    - **Tin đồn:**
      - Chỉ nói chuyện giao thông **đang xảy ra thật** (đào đường, cây đổ, ngập, chợ họp, ô tô chết máy, ba gác, xe tải, cao điểm, tan trường), lấy từ dữ liệu tắc.
      - Không có thì nói trước giờ cao điểm / tan trường, hoặc câu chung.
      - Phần thưởng cố định. **Không bao giờ nói về CSGT** (#30).
    - **Cụng ly "1, 2, 3, Dô!":**
      - Từ 2 người chơi cùng ngồi 1 quán, bấm 🥤 trong vòng 5 giây. Người bấm trước làm nút của người kia nhấp nháy, kèm nhắc "… rủ cụng ly".
      - Cả nhóm giơ cốc lên cao, màn hình đếm "1… 2… 3… Dô! 🥤", có tiếng cốc chạm ("Glass Tinks", Pro Sound Effects `9114619050`).
      - Mỗi người +5, tối đa 1 lần mỗi 5 phút. Người ở gần (~40 m) cũng thấy.
    - **Cách làm:**
      - Mới: `Shared/NangLuongChung` (mọi con số), `ServerModules/NangLuong`, `ServerModules/QuanTraDa`, `Client/NangLuong`.
      - Sửa:
        - `DuLieuNguoiChoi`: thêm `NangLuong`, `TuiDo`.
        - `OrderService`: `ViTriDiem`, `KhiBomAn`, Attribute `HangNang`.
        - `Client/LaiThuXe`: `GD.heSoMet`, `GD.heSoBoc`.
        - `Client/GiaoThong`: dáng bà chủ / khách trà, đồ cầm tay `CamTay`.
        - `Server/KhoiDong`.
      - Remote mới `Remotes/NangLuong`.
      - Công cụ thử Studio: `_NangLuong:Invoke("Dat", userId, so)` · `"TuiDay"` · `"Xem"`.
    - **Đã thử trong Studio 05/12:**
      - Ngồi ghế quán bờ hồ: camera nhìn ra phố. Gọi trà + hướng dương: −8.000đ, 4 giây hồi +20, có cốc trên tay, có tin đồn "phố Nguyễn Siêu có xe tải đang bốc hàng…".
      - Mua khăn lạnh + Sấm Sét: túi 1/1. Dùng khăn +10; dùng lần 2 khi túi hết thì không có gì.
      - Sấm Sét hết 30 giây thì −15. Lái xe 30 giây −2.
      - Cụng ly 1 mình: "chờ người cùng quán…". Đứng dậy: hết cốc, camera trở lại.
      - Ăn Phở bò ở Quán phở 29 Bát Đàn: −36.000đ, +60 (tối đa 100).
      - Output không lỗi.
      - ⚠️ Hồ sơ thử của chủ dự án đã tiêu 64.000đ trong lúc thử.
    - **Chưa thử:** cụng ly 2 người (Team Test), xem NPC cử động tận mắt, điện thoại.

129. **Nút hành động chung + trạng thái sạc gọn + dời trạm sạc bờ hồ** (chủ dự án chốt 05/12 "làm cả 3", sau khi thấy thông báo sạc và nút "Ngồi uống trà" đè nhau, cùng phím E):
    - **Nút hành động chung (`Client/HanhDong`):**
      - Mọi việc bấm E trong game (giao hàng, đổ xăng, xe đỗ / sạc, cửa hàng xe, Chợ xe cũ, quán trà đá / ăn tại quán) không tự vẽ nút riêng nữa mà gửi đề xuất vào 1 nút chung ở giữa dưới màn hình.
      - Nút chính giữ **E** (tay cầm X). Khi có 2 việc thật sự sát nhau mới hiện thêm nút phụ nhỏ **[R]** (tay cầm D-pad phải).
      - Thứ tự ưu tiên: giao hàng 100 · xăng 90 · xe đỗ / sạc 80 · cửa hàng xe, Chợ xe cũ 60 · ghế quán / ăn 50 · mua đồ 45; bằng nhau thì việc gần hơn thắng.
    - **Trạng thái (đang sạc…)** là dòng nhỏ ngay dưới thanh ⚡ (góc trái), không chiếm giữa màn hình.
    - **Trạm sạc bờ hồ (điểm 25, 26)** dời dọc phố khoảng 9,4 m (`TramXang.DOI_DOC_PHO`) cho khỏi chồng lên ghế quán trà đá; đồ cũ của trạm ở chỗ quán được ẩn (`QuanTraDa`).
    - **Đã thử 05/12:** chủ dự án cắm sạc (−4.800đ) rồi sang ngồi quán trà đá: chỉ còn 1 bảng nút, không đè nhau. Câu cụng ly giữ nguyên **"1, 2, 3, Dô!"** (chủ dự án chốt).

130. **Sạc xe điện: sạc xong không tự rút, có dây sạc, nhãn % trên xe, báo đầy, tự rút sau 3 phút** (chủ dự án chốt 05/12 cả 5 ý Claude đề xuất, sau khi sạc xong quay lại không biết xe đã sạc tới đâu, rút được chưa):
    1. **Sạc xong không tự rút:**
       - Xe vẫn cắm tới khi chủ xe quay lại. Dòng nhỏ dưới ⚡ giữ "🔋 Xe đã sạc đầy · quay lại rút sạc" cho tới lúc rút.
       - Lại gần xe hiện nút "🔌 Rút sạc · pin 100% [E]".
       - Quên rút mà lên xe luôn thì tự rút, báo "Rút sạc để đi", không phạt.
       - Tiền vẫn trừ lúc sạc xong như cũ.
    2. **Dây sạc** (Beam võng xuống) nối từ trụ sạc (trạm hoặc ô sạc nhà trọ) vào dưới yên xe trong lúc cắm. Mọi người đều thấy.
    3. **Nhãn trên xe** (chỉ chủ xe thấy, trong ~30 m): đang sạc "🔌 68%" (vàng, tăng dần), xong "🔋 100%" (xanh). Dòng trạng thái và nút rút sạc cũng ghi % pin.
    4. **Pin vừa đầy:** tiếng "ting" (chỉ mình nghe) + báo "🔋 Xe sạc đầy rồi · tiền · quay lại rút sạc" 5 giây. Đang ngồi quán thì dòng báo hiện cao hơn để không bị bảng nút che.
    5. **Chống chiếm làn:** đầy pin mà để quá **3 phút** chưa rút thì tự rút, báo "Xe đầy pin để quá 3 phút · đã tự rút sạc nhường chỗ". Đang cắm (kể cả đã đầy) thì xe không tự về gara.
    - Áp dụng cho cả trạm sạc ngoài phố và ô sạc dưới mái che sân nhà trọ. Sạc trong gara (menu Gara, #113) giữ nguyên.
    - Code:
      - `ServerModules/XeService`: `camXong`, `rutSauSac`, `noiDaySac` / `goDaySac`.
      - Attribute mới trên Player: `XeSacBD`, `XeSacPin` (để client tính %) và `XeSacDay` (% pin khi đã xong mà còn cắm).
      - Thông báo mới `RutSac`; `XongSac` có thêm `conCam`.
      - Client: `XeDoCuaToi` (nhãn `NhanPin`, tiếng ting, nút rút sạc), `XangXe` (báo rút sạc khi lên xe).
    - **Đã thử 05/12:** chủ dự án cắm sạc ở trạm bờ hồ (Im Re Xanh 5%), sang quán trà đá, quay lại rút sạc: ổn. Chưa thử tự rút sau 3 phút, 2 người, điện thoại.

### Ngày 06/12/2026
131. **Bước 4.6 – Phòng trọ, tiền trọ, về phòng ngủ** (chủ dự án chốt 06/12 theo phương án Claude đề xuất; làm theo #8, #118, #119, LỘ TRÌNH D3 mục 2):
    - **Gán phòng (#119):**
      - Vào game nhận 1 trong 66 phòng còn trống, ưu tiên tầng 1. Phòng quen còn trống thì được lại phòng cũ. Rời game thì trả phòng.
      - Cửa phòng có **biển tên** (tên hiển thị Roblox), **mọi người cùng thấy** (chủ dự án chọn). Viền sáng vàng chỉ mình thấy.
      - Bản đồ 📱: chạm 🏠 nhà trọ thì ghi thêm "🚪 Phòng của bạn: 214 (tầng 2)".
    - **Tiền trọ:**
      - 150.000đ mỗi 60 phút chơi (đồng hồ cá nhân), đã gồm tiền gửi xe.
      - **Kỳ đầu miễn phí** cho người mới (chủ dự án chọn). Người chơi cũ: kỳ đầu tính từ lúc có tính năng, cũng miễn.
      - Còn 20 phút: cô chủ trọ nhắn tin; từ lúc đó đóng trước kỳ sau được.
      - **Đóng ở quầy cô chủ trọ** (giữ E) **hoặc chuyển khoản trong 📱** tab 💰 Thu nhập (chạm 2 lần) (chủ dự án chọn cả 2). Giá như nhau.
      - Trễ hạn: ân hạn 20 phút, quá hạn thì không được về phòng ngủ. **Nợ tối đa 2 kỳ** (300.000đ).
      - Không trừ tiền tự động, không đuổi, không mất xe. Không đủ tiền chỉ nhắc "chạy thêm vài đơn", **không hiện gói Robux**.
      - Tiền trọ ghi sổ ví ("🏠 Tiền trọ"), tính vào chi khác của lần chơi.
    - **Về phòng ngủ:**
      - Đứng trước cửa phòng mình, giữ "🛏 Về phòng ngủ" [E]. Màn hình tối ~3,5 giây "😴 Zzz…", nhân vật đứng yên, rồi sáng lại trước cửa.
      - **Năng lượng về 100, mỗi kỳ trọ 1 lần** (chủ dự án chốt sau khi hỏi rõ: để quán trà đá vẫn có ý nghĩa).
      - Không ngủ được khi đang lái xe, đang có đơn, quá hạn tiền trọ, hoặc kỳ này đã ngủ (hiện lý do).
      - **Sạc qua đêm:** xe điện đang cắm ô sạc nhà trọ hoặc đang sạc trong gara thì ngủ dậy là đầy pin, vẫn trả tiền sạc như thường.
    - **Tab 💰 Thu nhập** có thẻ "🏠 Nhà trọ · Phòng …" trên cùng: kỳ trọ đếm ngược (🎁 kỳ đầu miễn phí / ✅ đã đóng / ⏰ sắp sang kỳ mới / ⚠️ tới hạn · ân hạn còn … / ⛔ quá hạn), lượt ngủ, nút 💳 Chuyển khoản.
    - **Cách làm:**
      - Mới: `Shared/NhaTroChung` (mọi con số + hàm `TinhTrangThai` dùng chung), `ServerModules/NhaTroService`, `Client/NhaTro`.
      - Sửa:
        - `DuLieuNguoiChoi`: thêm `Tro = { MocBD, DaDong, DaNguKy, PhongQuen, DaChao }`.
        - `XeService`: tách `xongSac`, thêm `SacQuaDem`.
        - `SoThuNhap`: tên "🏠 Tiền trọ".
        - `Client/ThuNhap` (giữ thẻ `TheTro`), `Client/ShipPho` (phòng trên bản đồ), `Client/LaiThuXe`, `Server/KhoiDong`.
      - Remote mới `Remotes/NhaTro`. Attribute: Player `Phong`, `TroMocBD`, `TroDaDong`, `TroDaNguKy`; cửa phòng `ChuPhong`.
      - Công cụ thử Studio: `_NhaTro:Invoke("Xem" | "Tua" | "QuenNgu" | "DatLai", userId, giay)` (Tua = lùi mốc kỳ trọ, không đổi đồng hồ chơi thật).
    - **Đã thử trong Studio 06/12:**
      - Vào game nhận phòng 101, biển tên + viền vàng hiện đúng, nút "🛏 Về phòng ngủ".
      - Ngủ: ⚡ 40 → 100, cảnh tối hiện đúng, ngủ lần 2 bị từ chối "Kỳ này cháu ngủ rồi…".
      - Tua còn 17 phút: tin nhắn cô chủ hiện. Chuyển khoản khi chỉ có 71.245đ → "Chưa đủ tiền…".
      - Đóng ở quầy (cộng thử 150.000đ) → "✅ Đã đóng cả kỳ sau". Quá hạn: không ngủ được. Tua thêm 4 kỳ → nợ dừng ở 2 kỳ (300.000đ).
      - Output không lỗi. Đã đặt lại kỳ trọ của hồ sơ thử về kỳ đầu, tiền giữ nguyên 71.245đ.
    - **Chủ dự án đã thử 06/12:** ngủ ở phòng 101, tua tới lúc đóng tiền (hồ sơ thử được cộng 150.000đ) rồi đóng: ổn.
    - **Chưa thử:** 2 người (biển tên phòng người khác), điện thoại.

### Ngày 07/12/2026
132. **Bước 4.7 – Độ bền xe, thủng xăm, hàng vá xe vỉa hè, tiệm sửa xe, mua xe cũ ở Chú Tư** (chủ dự án chốt 07/12 theo phương án Claude đề xuất, hao mòn giãn ra **1% mỗi 1,5 km**):
    - **Độ bền:**
      - Mất **1% mỗi 1,5 km** chạy (sửa LỘ TRÌNH D2 "1% mỗi 0,5 km"): 1 bình xăng mất ~8%, từ 100% xuống 50% cần ~75 km (~3 giờ lái).
      - Hệ số theo cột "Bền" của mẫu xe (Lì Đòn +25 → hao ×0,75; Off-road Vỉa Hè −15 → ×1,15).
      - **Đâm mạnh** (đâm tường / vật cản khi > 25 km/h): −1%, tối đa 1 lần / 3 giây (client báo, server kiểm tra tốc độ đo được).
      - Thấp nhất 30%. **Chiến Mã Của Bố không hao mòn.** Lái thử không hao.
      - Ảnh hưởng: giá bán cho Chú Tư (công thức cũ), dưới 50% dễ thủng xăm gấp đôi; không giảm tốc độ.
      - Hiển thị: nhãn "🔧 78%" góc trên đồng hồ tốc độ khi đang lái (xanh ≥ 70, vàng ≥ 50, đỏ < 50); tụt dưới 50% nhắc 1 lần.
    - **Thủng xăm:**
      - Trung bình **15 km thủng 1 lần** (dưới 50% bền thì gấp đôi). Không thủng trong 10 phút chơi đầu, trong 15 phút sau lần thủng trước, khi lái thử.
      - Thủng thì chỉ lết **10 km/h** (client + server cùng chặn), báo to, nhãn "💥 Thủng xăm", dòng nhỏ dưới ⚡ ghi khoảng cách tới hàng vá gần nhất. Lưu trong hồ sơ (thoát game vẫn thủng).
      - **Đang chạy đơn thì đơn được cộng 2 phút** (thẻ đơn + biên nhận ghi "💥 Thủng xăm · đã cộng 2:00").
    - **Vá / sửa** (xe phải ở gần chỗ vá, dừng hẳn; thợ làm thì xe đứng yên):
      - **Hàng vá xe vỉa hè** ở điểm 31 Phủ Doãn, 33 Hàng Cót, 34 Phùng Hưng: vá xăm **20.000đ**, 10 giây. Dựng lại bằng chung bộ dựng với sự cố 🔧 (#126): thợ ngồi vá cử động, máy bơm, chậu nước, 2 khách ngồi ghế nhựa chờ, 3 xe dưới lòng đường.
      - **Tiệm sửa xe** ở điểm 32 số 4 Trần Quang Khải (đổi tên điểm từ "Hàng vá xe vỉa hè 2"): bộ trên + mái tôn xanh + biển "SỬA XE · BẢO DƯỠNG" + kệ phụ tùng. Vá xăm **30.000đ**; **sửa độ bền thẳng lên 100%: mỗi 1% = 0,5% giá mua xe**, 8 giây (vd Lì Đòn 60% → 50.000đ). Cần vá và sửa cùng lúc thì vá là nút chính [E], sửa là nút phụ [R].
      - **Vá lưu động** ở bất kỳ đâu (đứng yên): **40.000đ**, thợ tới sau 25 giây, trả tiền lúc thợ tới. Không đủ tiền thì **miễn phí**, tối đa 1 lần / 5 phút.
      - Khối thô cũ của 4 điểm bị ẩn. Vá / sửa tính vào chi phí xe trong tab Thu nhập.
    - **Mua xe cũ ở Chú Tư** (#120 để lại):
      - Ở Chợ xe cũ có nút phụ [R] "🛒 Mua xe cũ của Chú Tư", trong bảng có 2 tab "🤝 Bán xe" / "🛒 Mua xe cũ".
      - Mỗi người thấy **3 xe cũ**, đổi danh sách 20 phút / lần, **giá 70% xe mới, độ bền 70%**, chỉ mẫu đủ cấp shipper, đã chạy 80–300 km.
      - Giữ nút Mua 0,5 giây + xác nhận. Mua xong thành xe đang dùng, xe đang ngoài đường tự về gara (như cửa hàng). Gara đầy thì không mua được.
      - Không có vòng lặp kiếm lời: mua 70% + sửa ≈ 15% → bán lại tối đa 60%.
    - **Cách làm:**
      - Mới: `Shared/SuaXeChung` (mọi con số), `ServerModules/SuaXeService` (dựng 4 chỗ, vá / sửa / lưu động), `Client/SuaXe`.
      - Sửa:
        - `XeService`: `_haoMon`, `LamThung`, đâm mạnh, `XeNgoaiDuong`, `ViTriXe`, `TocDo`, trần 10 km/h; Attribute `DoBen`, `ThungXam`, `GiaSuaXe`.
        - `GiaoThong`: tách `dungHangVaTai`, thêm `GiaoThong.DungHangVa`.
        - `ChoXeCu` (server + client): mua xe cũ. `OrderService`: `CongBuThungXam`, dòng biên nhận. `SoThuNhap`: VaXam / VaLuuDong / SuaXe.
        - `DuLieuNguoiChoi` (`ThungXam` trong bản ghi xe), `Shared/DiemKhu1` (tên điểm 32), `Client/LaiThuXe` (khóa xe khi thợ làm, báo đâm mạnh, "BuThung", 2 nút thử), `Client/XangXe` (trần 10 km/h), `Server/KhoiDong`.
      - Remote mới `Remotes/SuaXe`. Công cụ thử 🛠: "🔧 Thử: thủng xăm", "🔧 Thử: độ bền 40%".
    - **Đã thử trong Studio 07/12:**
      - Im Re Xanh ở tiệm số 4 Trần Quang Khải: thử thủng + bền 40% → nút "🔧 Vá xăm · 30.000đ [E]" và "🛠 Sửa xe 40% → 100% · 405.000đ [R]", nhãn "💥 Thủng xăm".
      - Vá: trừ 30.000đ, 10 giây sau hết thủng. Sửa 40% khi không đủ tiền → "Chưa đủ tiền · cần 405.000đ". Bền 95% → sửa 33.800đ → 100%.
      - Chú Tư bày 3 xe cũ (Retro 81 154.000đ, Len Lỏi Pro 210.000đ, Cốp Vô Cực 840.000đ, bền 70%).
      - Vá lưu động: gọi → 25 giây thợ tới → trừ 40.000đ → 10 giây sau hết thủng.
      - Output không lỗi. Tiền hồ sơ thử đã trả lại về 71.245đ.
    - **Chưa thử:** chủ dự án tự lái, xem tận mắt 4 chỗ vá / tiệm, mua xe cũ, đâm mạnh, điện thoại. LỘ TRÌNH mục D2 vẫn ghi "1% mỗi 0,5 km": theo quyết định này là 1% mỗi 1,5 km.

133. **Bước 4.7 – Sửa sau góp ý chủ dự án (07/12): đâm ô tô NPC, vá lưu động có thợ chạy tới thật**
    - **Đâm mạnh** (sửa #132):
      - Tính khi đâm **vật cố định** (tường, nhà, cột, xe tải đỗ…) **và khối ô tô / buýt NPC** ở tốc độ ≥ 25 km/h.
      - Mỗi lần chỉ trừ **0,5% độ bền** (trước là 1%), tối đa 1 lần / 3 giây.
      - Ô tô / buýt NPC giờ chắn xe như vật cố định: đâm vào thì xe dừng, ô tô bấm còi. Xe máy NPC và người chơi khác vẫn đi xuyên (không trừ độ bền, chống cố tình đâm phá).
      - Đã chồng sẵn lên ô tô (ô tô chạy đè qua mình) thì bỏ qua, để xe không bao giờ bị kẹt trong ô tô.
    - **Vá lưu động** (sửa #132, bỏ "thợ tới sau 25 giây"):
      - Thợ xuất phát từ hàng vá / tiệm có **đường đi ngắn nhất** tới xe, chạy xe máy theo đường phố thật, khoảng **35 km/h** → thời gian chờ theo quãng đường.
      - Màn hình: "🧰 Thợ đang tới · 650 m · ~0:45"; bản đồ nhỏ có chấm 🧰 (ra ngoài tầm thì ghim ở mép).
      - Xe bị dắt / lết đi xa hơn 20 studs thì thợ đổi đường tới chỗ mới. Tới nơi mà xe chưa dừng hẳn thì đứng chờ ("dừng hẳn xe để thợ vá").
      - Thợ đỗ cạnh xe, ngồi xổm vá 10 giây (tay cử động), xong chạy về.
      - Tiền 40.000đ chỉ trừ lúc thợ tới. Nút "✖ Huỷ gọi thợ" (giữ E) lúc thợ chưa tới: không mất tiền. Tự vá ở hàng / cất xe trong lúc chờ → thợ quay về, không lấy tiền. Quá 5 phút chưa gặp được xe → thợ về.
      - Mọi người đều thấy thợ (khối thô: xe máy + hộp đồ nghề đỏ + người đội mũ bảo hiểm, chữ "🧰 Thợ vá xe"; không đồng phục, không logo).
    - **Cách làm:**
      - `Shared/SuaXeChung`: `DAM_MANH_MAT = 0.5`, thay `GIAY_LUU_DONG` bằng `KMH_THO` 35, `THO_DOI_DUONG` 20, `THO_TOI_DA` 300.
      - `SuaXeService`: tuyến thợ bằng `Shared/TimDuong` (không ra đường thì lấy tuyến ngược lại rồi đảo); server chỉ phát tuyến + giờ xuất phát qua Attribute Player `ThoLuuDong` (JSON), không dời mô hình. Lệnh mới `HuyLuuDong`, sự kiện `LuuDongHuy`.
      - `Client/SuaXe`: vẽ thợ của mọi người chơi theo giờ server (BulkMoveTo, xa camera > 450 studs thì cất), dòng trạng thái, nút huỷ.
      - `Client/GiaoThong`: `GiaoThong.OtoChan` (dò khối ô tô / buýt phía trước như Blockcast), `GiaoThong.CoiOto`.
      - `Client/LaiThuXe`: dò va thêm ô tô NPC, chấm 🧰 trên bản đồ nhỏ (`BDN.veTho`).
    - **Đã thử trong Studio 07/12:** gọi thợ ở gần tiệm số 4 Trần Quang Khải → thợ từ tiệm chạy ~540 studs, tới đỗ cách xe ~3,5 studs → trừ 40.000đ → vá 10 giây → hết thủng → thợ chạy về. Output không lỗi. Phát hiện chỗ xe đứng không tìm được đường theo chiều thợ đi (đoạn một chiều) → đã thêm tuyến ngược.
    - **Chủ dự án đã thử 07/12:** ổn hết.
    - **Biển quầy Chú Tư** đổi từ "🤝 Chú Tư · thu mua xe cũ" thành **"🤝 Chú Tư · mua bán xe cũ"** (chủ dự án chốt 07/12, vì Chú Tư giờ bán cả xe cũ). Cách làm: `ServerModules/ChoXeCu`.
134. **Bước 4.8 – Cửa hàng đồ shipper + đội / tháo mũ bảo hiểm** (chủ dự án chốt 07/12 theo phương án Claude đề xuất; làm theo #40):
    - **Cửa hàng** ở điểm 36, **số 27 Hàng Bông**: mái hiên vải đỏ, quầy (chồng túi giữ nhiệt, cuộn dây chằng), cô bán hàng khối thô, kệ bày 7 màu mũ, giá treo áo mưa, nhãn "⛑️ Đồ shipper · mũ, túi giữ nhiệt, áo mưa". Đứng ở vòng vàng trước cửa → nút "⛑️ Cửa hàng đồ shipper" [E] → bảng mua. Chỉ bán bằng tiền game. Mua: giữ nút 0,5 giây rồi xác nhận.
    - **⛑️ Mũ bảo hiểm** (chủ dự án chốt):
      - **Không hao mòn.** **Ai cũng được tặng mũ trắng** (người mới và tài khoản cũ).
      - Mũ màu chỉ để đẹp: xám, xanh rêu 50.000đ; đỏ, xanh dương, vàng, đen bóng 150.000đ. Mua mũ mới thì dùng luôn màu đó; đổi màu ở cửa hàng hoặc 📱.
      - **Người chơi tự đội / tháo** (chủ dự án muốn "có ý thức đội mũ như ngoài đời"): nút ⛑️ góc phải dưới (cạnh 🎒, máy tính phím **J**), mất 0,8 giây. Xe phải gần như đứng yên (≤ 3 km/h), đang bê hàng thì không đội / tháo được.
      - Đội: mũ trên đầu, mọi người thấy; xuống xe vẫn đội. Không đội: **mũ treo ở tay lái** xe đang ở ngoài.
      - Đang lái xe máy mà chưa đội: dòng nhỏ dưới ⚡ "⛑️ Chưa đội mũ bảo hiểm", nút ⛑️ chuyển màu cam. Xe đạp không nhắc. Chưa phạt gì; CSGT kiểm tra mũ ở bước 4.10 (đọc Attribute `DoiMu`).
      - **Làm lại hình mũ** (chủ dự án góp ý 07/12: mũ cũ chỉ là chỏm nhỏ, bị tóc che): vỏ to trùm kín tóc, đỉnh, 2 bên tai, gáy; phần trán tới ngang lông mày (lộ mắt, mũi, miệng); lưỡi trai ngắn; **quai đen ôm má cài dưới cằm + khóa nhựa**. Đội mũ thì tóc / mũ của avatar được giấu, tháo ra thì hiện lại. **Mũ treo xe:** móc quai vào đầu tay lái bên phải, 2 dây chụm lên tay lái, mũ lủng lẳng đỉnh chúc xuống, nghiêng ra ngoài cho khỏi chạm bánh trước. Mũ bày trên kệ cửa hàng có quai buông thõng.
    - **Đồ dùng có lượt** (hao theo đúng việc của nó, mua thêm cộng dồn tối đa 2 bộ, còn 3 lượt thì nhắc 1 lần, hết thì báo):
      | Món | Giá | Lượt | Tác dụng |
      | --- | --- | --- | --- |
      | 🎒 Túi giữ nhiệt | 120.000đ | 30 đơn 🔥 / 🧊 | Trễ tới 20% vẫn +5% "còn nóng / mát" (biên nhận ghi "(túi giữ nhiệt)"); thùng sau xe đổi vỏ bạc viền đỏ |
      | 🔗 Dây chằng hàng | 20.000đ | 30 đơn 💥 | Hàng 💥 có 4 vạch an toàn thay vì 3; 2 dây cam quấn thùng xe |
      | 🧥 Bộ đồ đi mưa | 40.000đ | **10 trận mưa** (chủ dự án chốt) | Mưa mà đang lái thì tự mặc (áo trùm xanh, mọi người thấy), trừ 1 lượt mỗi trận; không có thì năng lượng tụt nhanh hơn 10% |
    - **Nút 🎒 thành "🎒 Túi đồ"** (chủ dự án chọn phương án A 07/12; bỏ dòng "Đồ shipper" trong 📱 Cài đặt): nút 🎒 góc phải dưới luôn hiện, bấm mở bảng 3 tab **⚡ Dùng nhanh** (khăn lạnh, Sấm Sét; phím K / T giữ nguyên) · **🧰 Đồ shipper** (còn bao nhiêu lượt) · **⛑️ Mũ** (nút đội / tháo + đổi màu). **Cửa hàng nào bán gì thì chỉ hiện đúng thứ đó** (chủ dự án chốt 07/12): bảng cửa hàng đồ shipper (nút [E] ở số 27 Hàng Bông) chỉ có 2 tab 🧰 Đồ shipper · ⛑️ Mũ để mua, không có khăn lạnh / Sấm Sét. Nút 🎒 luôn là **túi đồ của mình** (kể cả khi đứng ở cửa hàng): đủ 3 tab, chỉ hiện đồ đang có (lượt còn lại, mũ đã mua), không có nút mua. Sau này có đồ mới thì thêm tab, không thêm nút. Nút ⛑️ vẫn để riêng. Túi giữ nhiệt đổi biểu tượng 🎒 → **🥡** cho khỏi trùng.
    - **Chỉnh thêm 07/12:** nhãn "🔧 64%" (độ bền) dời ra **sát mép trái đồng hồ tốc độ** (viên nhỏ nền tối) cho khỏi đè "🔒 50" và biển giới hạn tốc độ; cửa hàng có **3 bóng đèn treo dưới mái hiên + vũng sáng**, tự bật lúc chạng vạng tới 06:10 hoặc khi mưa (Tag `DenSap` / `VungDenSap` như sạp chợ).
    - Tiền đồ shipper ghi sổ ví "🎒 Đồ shipper", tính vào chi phí xe của lần chơi (như xăng, sửa xe).
    - **Cách làm:**
      - Mới: `Shared/DoShipperChung` (mọi con số), `ServerModules/DoShipperService` (dựng cửa hàng, mua, đội / tháo mũ, mũ treo tay lái, trang trí thùng xe, áo mưa), `Client/DoShipper` (bảng, nút ⛑️, phím J, nhắc).
      - Sửa: `DuLieuNguoiChoi` (`DoShipper = { Mu, MuDung, DoiMu, TuiNhiet, DayChang, AoMua }`), `XeService` (`KhiDungXe`, `MoHinhXe`), `OrderService` + `CauHinhDon` (túi giữ nhiệt, dây chằng: `OrderService.DoShipper`), `NangLuong` (`HeSoThem` khi mưa), `SoThuNhap`, `Server/KhoiDong`, `Client/LaiThuXe` (khởi tạo, thẻ đơn 4 vạch), `Client/NangLuong` (nút 🎒 mở Túi đồ), `Client/SuaXe` (nhãn độ bền).
      - Remote mới `Remotes/DoShipper` (Mua / ChonMu / DoiMu). Công cụ thử Studio: `_DoShipper:Invoke("Dat" | "Xem", userId, ma, so)`.
    - **Thử thêm 08/12:** trời mưa khi đang lái xe → tự mặc bộ đồ đi mưa (áo hiện trên người, còn 19 → 18 trận). 💥 4 vạch và 🔥 / 🧊 "(túi giữ nhiệt)" mới kiểm tra code, chưa chạy được trọn vòng vì đơn ra ngẫu nhiên.
    - **Đã thử trong Studio 07/12:** hồ sơ có mũ trắng; lên xe → mũ treo tay lái, dòng nhắc + nút ⛑️ cam; phím J → mũ lên đầu, hết nhắc, nút xanh; tới số 27 Hàng Bông → nút "⛑️ Cửa hàng đồ shipper [E]" → bảng hiện đủ 3 món + mũ. Output không lỗi.
135. **Dời cột biển tên phố đứng giữa lòng đường** (chủ dự án phát hiện 07/12: cột "Hàng Da" đứng giữa ngã tư gần số 27 Hàng Bông):
    - Rà cả 387 cột: **17 cột** đứng trên lòng đường (ngã tư rộng có góc vỉa hè bo tròn xa hơn 15 studs, và đầu ngõ; #99 trước chỉ tìm vỉa hè trong 15 studs nên để nguyên). Đã dời cả cột + biển lên **vỉa hè gần nhất** (9–33 studs ≈ 2,5–9 m), giữ hướng biển. Giờ **386/387 cột trên vỉa hè**, 1 cột trên nền khu đất; 0 cặp cột sát nhau. Cột đèn đường (807) và đèn tín hiệu (42) đã kiểm tra: tất cả trên vỉa hè.
    - Sửa công cụ dựng `ServerModules/DungKhu1` (`TimChoBien`: 24 hướng, tối đa 40 studs, ưu tiên vỉa hè; `DatNhaChoBien`: tránh cả cột đèn, đèn tín hiệu, điểm chức năng, nhà trọ) để dựng lại bản đồ vẫn đúng. Place đã lưu (bản 287).

### Ngày 08/12/2026
136. **Bước 4.9 – Bằng lái A1 ở trung tâm sát hạch** (chủ dự án chốt 08/12 theo phương án Claude đề xuất):
    - **Chỗ thi:** trung tâm sát hạch, bãi xe Trần Nhật Duật (điểm 28). Ra quầy bấm **E** → bảng "Thi bằng A1".
    - **Phần 1 – Lý thuyết** (~2 phút): **10 câu** trắc nghiệm lấy ngẫu nhiên từ khoảng 30 câu luật giao thông (đèn, mũ, làn, nhường đường, biển báo…). **Đúng từ 8/10 là đạt**; có **2 câu điểm liệt** (vd vượt đèn đỏ, đi ngược chiều), sai là trượt. **Không có câu nào về rượu bia / nồng độ cồn** (giữ nhãn Mild).
    - **Phần 2 – Thực hành** (~2 phút): đi **xe số của trung tâm** (ai chưa có xe số cũng thi được); **phải đội mũ mới vào sân** (nối 4.8). **4 bài:** vòng số 8, đường thẳng hẹp, đường quanh co, đường gồ ghề. Bắt đầu 100 điểm: chạm vạch −5, chống chân −5, quá giờ −5; đi ra ngoài hình là trượt; **còn từ 80 điểm là đạt**. Mỗi người chạy như sân riêng (xe người khác mờ, không va chạm), 15–20 người thi cùng lúc được; server kiểm tra qua đủ mốc + thời gian hợp lý.
    - **Lệ phí:** **50.000đ** cho cả 2 phần; trượt phần nào thi lại phần đó **20.000đ**.
    - **Khi đạt:** hồ sơ ghi bằng A1, **+50 EXP**, huy hiệu **"Có bằng rồi!"**, thẻ bằng hiện trong 📱. Bật lại kiểm tra bằng lái ở **cửa hàng xe** và **Chợ xe cũ** (thẻ xe hết "tạm miễn", hiện ✅ / ⛔). Chưa có bằng vẫn đi được xe đã có; đi xe không bằng bị phạt hay không là việc của bước CSGT.
    - **Sân thi:** khối thô có vạch và cọc; mô hình đẹp để bước 5.6.
    - **Cách làm (08/12):**
      - Mới: `Shared/SatHachChung` (hằng số, toạ độ sân theo trục bãi xe, đường thi ~214 mốc cách 2 studs, hàm tìm tiến độ chỉ dò trong cửa sổ gần nên không đi tắt vòng số 8 được), `ServerModules/CauHoiA1` (33 câu: 7 câu điểm liệt + 26 câu thường, nằm ở server nên client không đọc được đáp án), `ServerModules/SatHachService` (dựng sân + quầy, phí, đề, chấm thực hành 10 lần / giây, cấp bằng), `Client/SatHach` (bảng quầy, màn thi lý thuyết, kết quả, HUD thực hành + quả cầu vàng dẫn đường, xe người khác mờ).
      - Sửa: `XeService` (lái thử nhận thêm tuỳ chọn: thời gian, biển "SÁT HẠCH", loại), `DuLieuNguoiChoi` (`SatHach = { LuotLT, LuotTH, QuaLT, SoLanLT, SoLanTH }`, attribute `BangA1`), `SoThuNhap` (dòng "📝 Lệ phí thi bằng A1"), `CuaHangXe` (`CAN_BANG_LAI = true`), `ChoXeCu` (kiểm tra bằng khi mua xe cũ), `Server/KhoiDong`, `Client/LaiThuXe`, `Client/CuaHangXe`, `Client/ChoXeCu` ("⛔ Cần bằng A1"), `Client/ShipPho` (📱 Cài đặt có dòng "📄 Bằng lái A1").
      - Remote mới `Remotes/SatHach` (Xem / DongPhi / ThiLai / VaoLT / NopLT / VaoTH). Sân dựng tự động trong `Workspace/Khu1/SatHach` (348 khối, không va chạm). Công cụ thử Studio: `_SatHach:Invoke("DenQuay" | "Bang" | "Luot" | "Xem", userId, ...)`.
    - **Đã thử trong Studio 08/12:** đóng phí 50.000đ đúng; lý thuyết sai câu điểm liệt → trượt, 9/10 → đạt; thực hành chạy đúng đường → 100 điểm "Về đích"; chạy lấn vạch ở đường thẳng hẹp → −5, dừng hẳn trong đường quanh co → −5 chống chân, vẫn đạt 90 điểm; lệch ra khỏi hình → trượt ngay; đạt → bằng A1, +50 EXP, huy hiệu, bảng chúc mừng, đưa về quầy; chưa có bằng mua xe số ở cửa hàng xe → báo "Cần bằng lái A1 · thi ở trung tâm sát hạch". Output không lỗi.
    - **Sửa kèm (08/12):** hồ sơ tải chậm quá 90 giây (DataStore Studio chập chờn) thì đồ shipper, năng lượng, nhà trọ… bỏ qua người chơi luôn (mất mũ trên client, không tự mặc áo mưa). `DuLieuNguoiChoi.ChoSanSang` giờ chờ tiếp tới khi hồ sơ tải xong hoặc người chơi bị mời ra.

137. **Nhà chờ trung tâm sát hạch** (chủ dự án yêu cầu 08/12: thêm đèn, ghế chờ, bàn, máy lọc nước… cho giống ngoài đời, dời ra chỗ rộng hơn):
    - **Chỗ mới (anh chốt 08/12 theo phương án Claude đề xuất, sửa lại cùng ngày):** lần đầu đặt nhà chờ ở góc sau bãi thì đường thi bài 2–4 chạy ngang trước cửa, anh thấy không hợp lý. **Bố cục cuối:** nhà chờ có mái ~17 × 10 m **sát phố** (u 225–285, n 7–43), cửa mở thẳng ra vỉa hè Trần Nhật Duật, lối đi bộ ngắn lát xi măng, 2 đèn trụ + 2 xe thi trưng bày trước cửa. **Sân thi lùi hết ra sau và bên phải nhà** (như trung tâm thật: văn phòng ở cổng, sân ở trong): xuất phát bên phải nhà → vòng số 8 (giao điểm u 355, n 32) → rẽ trái 2 lần lên phía sông → bài 2–4 chạy dọc dải n = 82 sau lưng nhà → đích ở đầu bãi. Đường thi cách nhà chờ ít nhất 15 studs (≈ 4 m), không đi qua trước cửa. Bỏ quầy nhỏ sát vỉa hè của #136.
    - **Trong nhà:** sàn gạch, tường 3 mặt + kính mặt trước, mái hắt trước cửa, biển "TRUNG TÂM SÁT HẠCH LÁI XE" có dải đèn hắt; quầy 2 ô (Ô 1 tiếp nhận hồ sơ · lệ phí, Ô 2 thi lại · trả kết quả) có kính ngăn, máy tính, kệ hồ sơ, 2 cán bộ áo xanh trơn; màn hình gọi số (đổi số ~25 giây); đồng hồ treo tường; **20 ghế băng inox ngồi được** (đứng cạnh ghế trống → nút "💺 Ngồi chờ", nhảy để đứng dậy; đi ngang không tự ngồi); bàn khai hồ sơ; **máy lọc nước** + cốc giấy + biển "Nước uống miễn phí"; 2 quạt trần; 6 đèn tuýp trần (luôn sáng như văn phòng); bảng "Nội quy phòng thi" + "Lịch thi"; chậu cây, thùng rác. Không quốc huy, phù hiệu thật, thương hiệu thật. Khối thô, không dùng Light object (nhẹ máy điện thoại); mô hình đẹp vẫn để 5.6.
    - **Cách làm:** mới `ServerModules/NhaChoSatHach` (dựng theo 1 gốc toạ độ, dời chỗ chỉ cần đổi số); `Shared/SatHachChung` thêm `NHA_CHO`, `LOI_DI`, `KC_GHE`, `NEN_SAN`, đổi `QUAY` / `CHO_DUNG` vào trong nhà, `KC_QUAY` 14 → 9, vẽ lại đường thi (`XUAT_PHAT`, `SO_8`, `GO_GHE`); `SatHachService` dựng nhà + lối đi + đèn trụ, lệnh remote mới `Ngoi`, vòng đổi số màn hình; `Client/SatHach` thêm nút ngồi chờ.
    - **Đã thử trong Studio 08/12:** dựng đủ (574 khối cả sân + nhà), 20 ghế; đưa tới quầy hiện nút E; xin ngồi → ngồi đúng ghế; chạy hết đường thi mới → 100 điểm "Về đích", về lại quầy. Output không lỗi. Chờ anh xem tận mắt.
    - **Sửa thêm (anh yêu cầu 08/12):** đồ đạc trong nhà chờ **không đi xuyên được** (ghế, xà + chân ghế, tựa, chân bàn, chậu cây, thùng rác, cốc giấy, cán bộ, cột đèn, cột mái hắt, 2 xe trưng bày). **Uống nước ở máy lọc:** đứng trước máy → nút "💧 Uống nước" (miễn phí): **+5 ⚡**, cầm cốc giấy 4 giây, **5 phút mới uống lại** (bằng cụng ly; trà đá 3.000đ hồi 25), server kiểm tra khoảng cách + thời gian chờ. Đã thử: ⚡ 69 → 74, bấm lần 2 báo "Vừa uống rồi · 5 phút nữa".

### Ngày 10–11/12/2026
138. **Bước 4.10 phần 1 – CSGT tuần tra + chốt tạm** (chủ dự án chốt 10/12: chia 4.10 làm 2 phần, làm phần 1 trước; chốt 11/12 "ok làm phần 1"):
    - **Chốt thêm 10/12:**
      - Chốt tạm kiểm tra **mọi xe máy đi qua**, không ngẫu nhiên. Không kiểm tra người đi xe đạp, người đang trong 3 phút miễn kiểm tra, người vào game chưa đủ 2 phút.
      - **Đi xe máy không có bằng: chỉ phạt 5% giá xe, chưa giữ xe.** Biên bản nhắc đi thi bằng A1 ở Trần Nhật Duật. Giữ xe thật để bản 1.3, làm cùng Tiệm cầm đồ và Bãi giữ xe.
      - **Không đủ tiền nộp phạt: trừ hết số đang có, không để âm**, không hiện gói Robux.
    - **Đã làm:**
      - **Đội tuần tra:** 1 đội cho mỗi 5 người, ít nhất 1, tối đa 4. Mỗi đội 2 CSGT trên 2 xe máy trắng có thùng sau và đèn xoay xanh đỏ nhấp nháy. Đồng phục cách điệu: áo kaki, áo phản quang, mũ trắng, không phù hiệu, không chữ (#30).
      - Đội chạy khoảng 35 km/h theo tìm đường, đi đúng chiều phố một chiều. Điểm đến chọn theo trọng số tuyến tuần tra ở `CSGTKhu1`. Đội mới xuất hiện ở chỗ xa mọi người chơi.
      - **Chốt tạm:** 45–100 giây tuần tra thì đội lập chốt 2–3 phút ở 1 trong 20 điểm (#57). Ưu tiên điểm gần, đầu ngõ khoảng 1/3 số lần, không trùng chốt với đội khác, 2 phút đầu server không lập chốt.
        - Chốt có biển "TRẠM KIỂM SOÁT · Giảm tốc độ · Dừng xe khi có hiệu lệnh" và hàng cọc tiêu. 1 CSGT đứng giữa làn vẫy gậy, 1 CSGT đứng cạnh 2 xe đỗ sát lề.
        - Ở đầu ngõ thì CSGT đứng giữa ngõ nhìn ra phố, xe đỗ 1 bên mép ngõ.
      - **Tuýt và kiểm tra:** xe máy chạy tới chốt trong khoảng 13 m (hoặc vào sát chốt) thì bị tuýt. Xe tự phanh và dừng gần chốt, không ga, không lái được.
        - Màn kiểm tra khoảng 5 giây hiện dần: mũ bảo hiểm ✓/×, bằng lái ✓/× (xe 50 cc: "không cần"), giấy tờ xe ✓.
        - **Đủ giấy tờ:** hiện "Mời đi tiếp", đơn đang chạy được cộng bù đúng số giây bị dừng.
        - **Có lỗi:** biên bản ghi từng lỗi và mức phạt (không mũ 2%, không bằng 5% giá xe đang lái), giá xe, lời nhắc đội mũ / đi thi bằng, và nút "Nộp phạt" (máy tính: Enter).
        - Không bấm thì sau 25 giây tự nộp. Bỏ đi xa hơn khoảng 10 m giữa chừng thì vẫn bị trừ tiền phạt.
        - Sau đó miễn kiểm tra 3 phút. Đang bị kiểm tra thì chưa nổ đơn mới.
      - **Không đưa chốt vào dữ liệu tắc đường** (anh chốt 11/12, xem cuối mục).
      - Tắt bản thử CSGT phía máy người chơi từ bước 1.8 (coi 20 chốt luôn có CSGT). Vẫn giữ chữ "⛔ Ngược chiều" ở tên phố. Lỗi ngược chiều thật làm ở phần 2.
    - **Cách làm:**
      - Mới `ServerModules/CSGTService`: server quyết định đội đi đâu, lập chốt, ai bị tuýt, lỗi, tiền phạt.
        - Server chỉ gửi "chặng" (dãy điểm + giờ bắt đầu + tốc độ) qua Attribute của đội. Máy người chơi tự cho 2 xe chạy mượt theo chặng, nên không tốn mạng gửi vị trí từng khung hình.
        - Đội để chế độ tải luôn có (Persistent), chốt tải trọn bộ (Atomic).
      - Mới `Client/CSGT`: xe tuần tra chạy theo chặng (đội trong tầm khoảng 250 m), đèn xoay, CSGT vẫy gậy, biên bản.
      - `LaiThuXe`: đọc Attribute `CSGTDung` để xe tự dừng; bù giờ đơn thì không báo "thủng xăm".
      - `OrderService`: thêm `CongBuCSGT`; chưa nổ đơn khi đang bị kiểm tra.
      - Remote `Remotes/CSGT`.
      - Công cụ thử Studio `_CSGT`: `LapChot`, `DenChot`, `BoMien`, `ThoiChot`, `DenDoi`, `Xem`.
    - **Đã thử trong Studio 11/12 (xe Retro 81):**
      - Có mũ + bằng: tuýt, dừng cách CSGT khoảng 3 m, kiểm tra hiện dần, "Mời đi tiếp", +8 giây cho đơn.
      - Không mũ + không bằng: biên bản 2 lỗi, "Nộp phạt 15.400đ" (4.400 + 11.000). Bấm nút thì trừ đúng tiền.
      - Xe 50 cc không mũ: "Bằng lái: xe 50 cc không cần", phạt 3.600đ, để yên 25 giây thì tự nộp.
      - Chốt đầu ngõ Đồng Xuân: qua chốt đủ giấy tờ.
      - Xe tuần tra chạy đúng đường, qua góc cua mượt, 2 xe cách nhau khoảng 2 m, đèn xoay nhấp nháy, tay vẫy gậy chuyển động.
      - Output không lỗi.
      - Đã trả lại tiền, mũ, bằng và xe như cũ cho hồ sơ của anh.
      - Chưa xem được hình 3D bằng ảnh chụp (Studio trả về màn hình trắng lúc Play), **chờ anh xem tận mắt**.
    - ✅ **Anh chốt 11/12: bỏ "đoạn có chốt lên mức Đông", chỉ dùng hàng cọc tiêu** (đã sửa LỘ TRÌNH D4.1). D4.1 cũ ghi "Đoạn có chốt tạm lên mức Đông". Em **chưa làm** vì dữ liệu tắc đường đang được dùng để:
      - tô vàng đoạn đó trên bản đồ,
      - để app Ship Phố **tự chỉ đường vòng tránh**.
      Như vậy thành "báo chốt", trái #30.
    - **Sửa sau lượt anh thử 11/12:**
      - Chốt không còn đi xuyên qua được: mỗi CSGT, cọc tiêu, biển và 2 xe đỗ có khối va chạm vô hình. Xe và người đi bộ đều bị chắn, phải vòng qua. Đã thử: lái thẳng vào CSGT thì xe dừng cách khoảng 1 m.
      - Tấm biển xanh "TRạM KIểM SOáT · 07" bị cột che chữ là **biển đánh dấu bản nháp bước 1.7**, không phải chốt thật. Đã cất cả thư mục `Workspace/Khu1/CSGT_Nhap` sang `ServerStorage/CSGT_Nhap` (xong mục 1d). Chốt thật chỉ có biển trắng viền đỏ, đặt trước chốt khoảng 8 m.
    - ✅ **Anh chốt 11/12: dừng xe như ngoài đời, kiểu "game tự tấp lề, CSGT đi tới"** (thẻ chọn, phương án em đề xuất). Thay cho kiểu cũ "xe phanh giữa làn, kiểm tra ngay 5 giây":
      1. Bị tuýt thì xe tự lái chậm (tối đa khoảng 12 km/h) vào **sát bó vỉa bên phải** theo chiều đang đi, trước biển và hàng cọc. Người chơi không ga, không lái được.
      2. Xe dừng hẳn thì **tự xuống xe, bước lên phía vỉa hè** (không bước ra lòng đường). Kẹt vật cản quá 8 giây thì xuống xe tại chỗ.
      3. **CSGT đứng cạnh xe đi bộ tới** đứng trước mặt người chơi khoảng 1 m (khoảng 7 km/h, chân bước), rồi mới hiện màn kiểm tra như cũ. Quá 12 giây chưa xuống xe thì CSGT vẫn đi tới.
      4. Xong (qua chốt hoặc nộp phạt) thì CSGT đi về chỗ cũ, người chơi **tự lên xe đi tiếp**. Biên bản ghi "Mời lên xe đi tiếp".
      5. Bỏ đi xa hơn khoảng 10 m khi CSGT đang tới thì vẫn chấm lỗi, có lỗi thì trừ tiền phạt.
      - Không bắt dắt xe lên vỉa hè, vì ngoài đời CSGT thường cho tấp sát lề, và phần 2 có lỗi "đi lên vỉa hè".
      - Cả lượt mất khoảng 10–14 giây thay vì 5 giây. Người có đơn vẫn được cộng bù đúng số giây bị dừng.
      - Cách làm: server ghi Attribute `CSGTTapLe` (chỗ tấp lề, dò bó vỉa thật bằng tia vì điểm chốt trong dữ liệu có khi nằm giữa làn). LaiThuXe tự lái tới đó rồi gọi xuống xe. CSGT đi bộ do client vẽ theo Attribute `DiTu / DiDen / DiT0 / DiGiay` trên Model `CSGTDung`. Biển chốt trên phố chuyển lên vỉa hè cho khỏi chắn chỗ tấp.
      - Đã thử trong Studio 11/12: chốt phố Trần Nhật Duật (tấp sát bó vỉa, người đứng trên vỉa hè, CSGT đi tới cách khoảng 1 m, không mũ thì nộp 4.400đ, CSGT đi về, lên xe lại được), chốt đầu ngõ Đồng Xuân (qua chốt +9 và +13 giây). Output không lỗi. Đã trả lại tiền và mũ cho hồ sơ của anh.

139. **Bước 4.10 phần 2 – CSGT bắt lỗi khi đang chạy** (anh gửi bộ code `4.10P2.zip` + `BanGiao_4.10P2.md` 11/12, nhờ Claude cài vào Studio):
    - **Đã cài:** `Shared/CSGTLuatChung` (mọi con số phần 2), `ServerModules/CSGTDuongPho`, `CSGTCauNoi`, `CSGTBanTocDo`, `CSGTViPham`, `Client/CSGTBanDo` (chấm 🚨 trên bản đồ nhỏ); thay `CSGTService` và `Client/CSGT` bằng bản đi kèm (chỉ thêm phần 2, giữ nguyên phần 1 + tấp lề); thêm 2 dòng vào `Client/LaiThuXe`.
    - **KHÔNG cài `Shared/DenTinHieu` trong gói:** bản đó ghi đè module đèn thật (#67) bằng hàm khác (`Pha`, `NhomChoHuong`, `EpDo`) → đèn trên màn hình và xe NPC sẽ hỏng. Thay vào đó `CSGTCauNoi` đọc **cột đèn thật** `Workspace/Khu1/DenTinHieu` (Attribute Nut, XanhPha1/2, LechNhip, mặt đèn Pha) và tính màu bằng `DenTinHieu.TrangThai` y như `Client/GiaoThong` → server bắt lỗi đúng màu người chơi đang thấy. Giờ game lấy `DongHoTheGioi.Gio()`, mưa lấy `DongHoTheGioi.DangMua()`. Bản đồ nhỏ coi "trời tối" theo `DongHoTheGioi.TroiToi()`.
    - **Cách chạy:** server đo mỗi 0,25 giây (tốc độ, hướng, lỗi), xét "đội có thấy không" mỗi 0,5 giây (30 m phía trước hoặc 12 m quanh đội, không bị nhà che). Tổ đang tuần tra thấy thì tuýt ngay, xe tự tấp lề như phần 1, tổ chạy tới chỗ dừng rồi CSGT đi bộ ra. Chốt thấy thì ghi lỗi chờ, tới chốt mới xử lý, không đuổi theo. Máy bắn tốc độ đặt trên vỉa hè trước chốt phố. Không ai thấy thì không phạt; không có cảnh báo trước (#30).
    - **Đã thử trong Studio 11/12:** nạp 789 đoạn đường, 22 ngã tư có đèn, 84 điểm chức năng; không mũ chạy trước mặt tổ tuần tra → bị tuýt, tấp lề, biên bản "🚓 Tổ tuần tra", nộp 4.400đ, tổ chạy tiếp; ép đỏ 1 ngã tư rồi chạy qua → ghi lỗi vượt đèn đỏ; pha đèn server tính khớp đúng đèn trên màn hình (cả 2 hướng); chốt P7 dựng máy bắn tốc độ đúng trên vỉa hè. Output không lỗi. Chưa thử được: chạy quá tốc độ qua máy bắn (giới hạn P7 60 km/h, xe thử chưa đủ nhanh), ngược chiều, lên vỉa hè, xe đạp vượt đèn đỏ.
    - ⚠️ **Con số trong gói CHƯA có trong tài liệu, chờ anh xác nhận** (đang chạy tạm theo gói): đi ngược chiều 3% giá xe; mỗi lỗi tối thiểu 3.000đ; trần cả biên bản 12% giá xe; xe đạp chỉ bị bắt vượt đèn đỏ (4%); đêm khuya 23:00–05:00 số đội × 0,5; mưa chỉ 35% lượt lập chốt + tuần tra 30 km/h + cất máy bắn; máy bắn có ở 1/2 số chốt phố ban ngày, mọi chốt phố ban đêm; quá tốc độ: tổ tuần tra chỉ bắt khi vượt > 10 km/h, máy bắn > 5 km/h. Ý cũ "không bắt quá tốc độ khi đang bật Ga giới hạn" (#78) không có trong gói → ✅ **anh chốt 11/12 "thêm vào"**: đã thêm vào `CSGTViPham` — bật Ga giới hạn (Attribute `CaiDat_GaGioiHan`) thì cả tổ tuần tra lẫn máy bắn đều không ghi lỗi quá tốc độ, các lỗi khác vẫn bắt. Chạy Play không lỗi.
    - **Giao diện lúc bị kiểm tra (anh góp ý 11/12 khi thử):** thẻ biên bản không che giữa màn hình nữa mà nằm ở **mép phải phía trên**, tự co theo màn hình điện thoại. Anh chốt 11/12 làm kiểu **bong bóng thoại trên đầu như các game khác** và **CSGT giơ tay chào trước khi nói**: CSGT đi tới → giơ tay phải lên vành mũ chào (~1,6 giây) → bong bóng trên đầu CSGT "Chào bạn! Đề nghị bạn cho kiểm tra mũ bảo hiểm và giấy tờ xe." → bong bóng xanh trên đầu người chơi "Vâng, giấy tờ của tôi đây ạ." → CSGT đọc từng mục (✓ / ×) và kết quả lỗi, tiền phạt ngay trong bong bóng; trên màn hình chỉ còn nút **Nộp phạt** gọn ở mép phải. Không lỗi: "Giấy tờ đầy đủ. Cảm ơn bạn, mời lên xe đi tiếp!"; nộp xong: "Cảm ơn bạn đã hợp tác. Đi đường cẩn thận nhé!". Không tìm thấy CSGT đứng gần (≤ 60 studs) thì quay về thẻ như cũ. Server `CSGTService` tăng `KIEM_TRA_GIAY` 4,6 → 7,7 giây cho đủ màn chào hỏi. Đã tự thử: tay giơ lên rồi hạ đúng, thoại chạy đúng thứ tự, nộp phạt đúng. Ảnh chụp của công cụ không hiện bong bóng 3D nên phần nhìn chờ anh xem.

140. ✅ **Bước 5.1 – Nhân vật & câu thoại — XONG 11/12** (anh gửi `5.1.zip` + `BanGiao_5.1.md` 11/12, nhờ Claude cài vào Studio):
    - **Đã cài:** tạo `ReplicatedStorage/Shared/CauThoai` (nơi duy nhất chứa câu thoại; hàm `Chon`, `Dien`, `Noi`, `Lay`, `Ten`; 8 nhóm `ANH_MUOI`, `ANH_BAY`, `BA_CHU_QUAN`, `CHU_TU`, `KHACH`, `CHU_QUAN`, `CSGT`, `DAI`). 5 file `ServerModules/CauHinhDon`, `ChoXeCu`, `NangLuong`, `Client/GiaoThong`, `Client/GiaoTanCua` giờ trỏ về `CauThoai` thay vì giữ câu riêng (giữ nguyên tên biến, code gọi không đổi).
    - **Đối chiếu trước khi ghi:** 5 file trong Studio khớp 100% với bản trong gói ở mọi dòng ngoài chỗ câu thoại → thay không mất sửa đổi nào. Sau khi ghi, cả 6 file khớp từng byte với gói. Không đụng `Client/CSGT`, `Shared/CSGTLuatChung` (giữ luồng chào hỏi + bong bóng vừa làm).
    - **Đã thử Play 11/12:** Output không lỗi, không "Infinite yield"; server đọc đúng nhận xét sao (5★ có 5 câu), 5 tình huống bom hàng khớp `TI_LE_TINH_HUONG`, tin đồn trà đá, `CauThoai.Noi` điền `{tien}` đúng; client đọc được câu Đài.
    - **Đang hiện ngay trong game:** chỉ thêm 5 câu nhận xét mới của khách (mỗi mức sao 1 câu). Các câu mới khác **chưa nối**, để cho 5.2 / 5.3 / 5.7.
    - ✅ **Anh chốt 11/12 "chốt hết theo đề xuất"** (mục 8 trong `BanGiao_5.1.md`): **Anh Bảy** là thợ chính tiệm sửa xe số 4 Trần Quang Khải; **Anh Mười** là shipper lâu năm đón mình lên Hà Nội, dúi 20.000đ tiền ăn sáng (chính là tiền khởi đầu #81, người chơi được nhận, không mất tiền); giữ độ hài, các câu mới và biểu tượng tên (🛵 🔧 🍵 🧔 🙂 🏪 🚦 📻); Đài vẫn báo 7 loại sự cố như cũ. **Đổi duy nhất:** chủ quán trà đá xưng **cô – cháu** (không phải bà – cháu) → đã sửa trong `CauThoai` (tên hiện "🍵 Cô chủ quán", các câu "bà" → "cô"), dòng tin đồn trên màn hình "💬 Cô chủ quán: …" (Client/NangLuong) và nhãn "Quầy cô chủ" (ServerModules/NangLuong).
    - **Sau khi anh thử 11/12** ("chưa có nói chuyện"; "chỉnh tay cầm cốc cho giống thật"): ngồi xuống ghế quán trà đá thì 1 giây sau cô chủ quán mời 1 câu (`MoiNgoi`); gọi trà đá thì cô chém gió 1 câu (`ChuyenChung` + `ChuyenVui`); gọi hướng dương vẫn ra tin đồn đường như cũ (#128). Dáng cầm cốc mới: khuỷu sát người, cẳng tay nằm ngang, cốc đứng thẳng trong lòng bàn tay trước ngực; cứ ~6 giây đưa cốc lên miệng 1,6 giây rồi hạ xuống (Client/NangLuong + vị trí cốc ở ServerModules/NangLuong). Đã đo trong Studio: cốc thẳng đứng, khi nhấp cốc tới sát miệng.
    - **Sửa ô sạc trạm sạc Xanh 1 + 2 (anh báo 11/12 "ổ sạc bị lỗi"):** ô đỗ sạc + chữ "🔌 SẠC XE ĐIỆN" trước đây đè nửa lên vỉa hè / bó vỉa và chữ bị ngược. `XeService` giờ dò mép bó vỉa từ trụ sạc rồi vẽ ô đỗ nằm hẳn trên lòng đường (vạch gần cách bó vỉa ~1 stud), chữ quay cho người dưới đường đọc xuôi. Chỉ dời phần vẽ; vùng sạc (bán kính 16 quanh tâm làn) vẫn phủ trọn ô mới (tâm ô cách tâm làn 5–6 studs).
    - ✅ **Anh duyệt lần cuối 11/12 (17:19): giữ nguyên toàn bộ mục 8** (với chủ quán trà đá xưng cô – cháu như đã đổi) → bước 5.1 xong. Bước tiếp theo theo Kế hoạch: 5.2 "Ngày đầu đi ship" (dùng các câu `ANH_MUOI.NgayDau…`).

141. 🔄 **Sửa lỗi toàn diện 13/12** (anh gửi `PhuongAnSua_ToanDien.md` từ chat khác, 42 file, gồm gói `SuaLoi.zip` 11/12 ghép lại + sửa mới 13/12):
    - **Soát trước khi cài:** Studio trùng từng byte với repo `76b9c94` (83/83 script); 2 phụ lục áp sạch. Kiểm cú pháp bằng luau-compile thấy và sửa **2 lỗi của bản gửi**: dòng `(d :: any).lach` trong OrderService (lỗi cú pháp, OrderService sẽ không chạy) → thêm `;` đầu dòng; chú thích giữa dòng ở Client/CuaHangXe nuốt mất phím ←/→/LB/RB của bảng nhà xe → tách chú thích ra dòng riêng.
    - ✅ **Anh chốt 13/12: giữ #78** — bật Ga giới hạn là miễn hẳn lỗi quá tốc độ (bỏ ngưỡng "+15 km/h" của bản gửi; xoá hằng `GA_GIOI_HAN_VUOT`).
    - **Đã cài 13/12:** chuyển `NhaKhu1`, `CSGTKhu1` từ `ReplicatedStorage/Shared` sang `ServerStorage/ServerModules` (client không đọc được vị trí chốt, #30); thay 40 file; đặt PrimaryPart = HopDen cho 78 mặt đèn. Sau khi cài, cả 83 script khớp từng byte với bản gộp (`suaToanDien_13-12/TongHop_daSuaOrderService.diff`).
    - **Đã thử Play 13/12:** Output server không lỗi, không "Infinite yield", tự kiểm tra đều ✅; bấm L lên xe → server xác nhận `DangLaiXe` và vẫn giữ sau 4 giây (cơ chế chờ xác nhận 2,5 giây mới, 🔴C).
    - ✅ **Anh chốt 13/12: sửa xe ở tiệm giữ "đủ tiền mới sửa lên 100%"** (không sửa một phần theo số tiền đang có), vì độ bền tối thiểu 30%, độ bền thấp không làm xe chậm và hết tiền vẫn được vá lưu động miễn phí.
    - **Quán trà đá (anh yêu cầu 13/12 khi thử):** thêm khối chắn vô hình `VaCham` (CanCollide bật, CanQuery tắt) cho bàn, cô chủ + tủ, 2 khách NPC, cột ô ở cả 3 quán (`QuanTraDa`) → không đi xuyên / bước qua được, camera vẫn xoay kéo bình thường. Ghế khách để trống để vẫn ngồi được.
    - **Camera khi ngồi trà đá (anh báo lỗi 13/12):** `Client/NangLuong` camNgoi trước khóa camera Scriptable suốt lúc ngồi → giờ lia 0,7 s xong trả về Custom, chuột phải xoay + lăn chuột zoom như bình thường.
    - **Chỗ ngồi quán trà đá (anh yêu cầu 13/12):** 6 ghế cách 1,4 studs → **4 ghế** cách 1,9 studs (≈ 53 cm, như ngoài quán thật) cho vai không đè nhau; bàn lùi 2,3 studs trước ghế (chân không cắm vào bàn), bàn mỏng 0,9, không lấn bó vỉa; khách NPC dời ra ±6,6 (cách ghế đầu dãy 2,8). Áp cho cả 3 quán.
    - **Còn chờ:** anh thử theo danh sách mục 5 của bản gửi; `VACH_NAY = 6` là số tạm (phanh gấp / leo vỉa hè với hàng 💧); Q2 (nợ tiền trọ), Q3 (vá miễn phí), Q5–Q7 chạy theo đề xuất của bản gửi, Q2/Q3 chưa có code.

142. 🔄 **Bước 5.2 – "Ngày đầu đi ship" — ĐÃ CÀI 13/12, chờ anh thử** (anh gửi `5.2.zip` + `GiaoViec_5.2.md` từ chat khác, viết trên commit `e6c2822`):
    - **Soát trước khi cài:** Studio trùng từng byte với `e6c2822`; 4 file sửa (`CauThoai`, `DuLieuNguoiChoi`, `OrderService`, `KhoiDong`) chỉ khác đúng các chỗ ghi ở mục 3 của bản giao. Mọi hàm / thuộc tính bản giao gọi tới đều có thật. luau-compile 6 file đạt.
    - **Đã cài theo thứ tự mục 4:** 4 file sửa + tạo mới `ServerStorage/ServerModules/NgayDauService` (ModuleScript) và `StarterPlayerScripts/Client/NgayDau` (LocalScript). Sau khi ghi, cả 6 file khớp từng byte với bản giao (cộng 2 chỗ sửa dưới đây).
    - **Claude sửa thêm 2 lỗi thấy khi thử:** (1) bước 8 Anh Mười **đứng trên mái ô che** quán trà đá (chân cao 11,2 studs; tia dò mặt đất của client chạm ô) → tia dò giờ bỏ qua khối không va chạm (`RespectCanCollide`). (2) Chỗ đứng cũ "trước dãy ghế 4,5 studs" ở quán vỉa hè hẹp #39 rơi xuống lòng đường → giờ đứng ở khe giữa 2 bàn thấp, ngay trước mặt dãy ghế, cả 3 quán.
    - **Đã thử Play 13/12:** Output không lỗi, kiểm tra nhanh có dòng NgayDau ✅. Người cũ không thấy gì, số dư không đổi. Làm lại như người mới: bảng hiện 1/10 giữa trên, Anh Mười đứng trước mặt; bước 2 ví +20.000đ đúng 1 lần; bước 1–5 chặn đơn; lên xe → bước 4; Anh Mười ở Cây xăng Phố 1 (310 m, dưới mái che, không trên mái); tới gần → bước 5; bước 6 đơn nổ, nhận → 7; **hủy đơn → nhắc "Đơn vừa rồi không thành" và về bước 6**; giao xong → 8; ngồi ghế → 9, +25 ⚡ và dòng nhắc; bước 10 → xong, Anh Mười biến mất, bảng tắt. "Để lúc khác" ở bước 8 → bước 10. Bỏ qua (bấm 2 lần) → nhận 20.000đ nếu chưa nhận, xong. Phím Enter bấm được Tiếp. Remote giả (sai số bước, sai kiểu) không làm nhảy bước. Thoát giữa chừng vào lại tiếp đúng bước.
    - **Chưa thử được:** hồ sơ mới thật (Studio chỉ có hồ sơ cũ, thử bằng `LamLaiCaTien`); giả lập điện thoại; tin chào cô chủ trọ lần đầu có che bảng không. Ví Studio của anh dư thêm 40.000đ do thử 2 lần (kho Studio riêng, không ảnh hưởng game thật).
    - ✅ **Anh chốt 14/12: giữ cả 7 theo mặc định** (D1–D7 dưới đây; 6 câu "-- mới 5.2" trong CauThoai đã duyệt). Trước đó ghi: **Chờ anh chốt (mục 6 bản giao, code đang chạy theo mặc định):** D1 cây xăng chỉ giải thích; D2 cây xăng trước nhận đơn; D3 hồ sơ mới 0đ + 20.000đ từ Anh Mười; D4 mời trà đá +25 ⚡; D5 dài 5–8 phút (quán trà đá gần nhất có thể xa ~900 m sau khi giao đơn); D6 Anh Mười khối thô tới 5.4; D7 duyệt 6 nhóm câu mới `-- mới 5.2`.
    - **Sửa map 13/12 (anh báo khi thử: đầu ngõ ở ngã giao lớn gần (1189, −970) lỗi, xe NPC như đi trên vỉa hè):** dốc đầu ngõ ở đây quay sai hướng (theo khúc đầu tiên của ngõ, mà ngõ uốn ngay ở miệng) → tấm dốc vuông 11×11 studs chĩa ra, 40% nằm trên lòng đường phố. Sửa `CongCu/BanDo/duong.py`: đầu dốc phía trong ngõ lấy đúng điểm trên đường cong ngõ. Soát cả 42 dốc ngõ trên map: chỉ chỗ này đổi (còn 6% chạm mép đường, lệch 6°). Xuất lại `HinhDuongKhu1` (chỉ khác các mảnh quanh góc này) và vá cục bộ trong Studio (xoá 30 tấm cũ, dựng 45 tấm mới, đổi 4 ô đất hạ) — không dựng lại cả map.
    - **Sửa map 13/12 lần 2 (anh thử lại vẫn thấy bó vỉa + vỉa hè chắn ngang miệng ngõ):** lỗi thật là vỉa hè + bó vỉa của góc ngã giao không được khoét chỗ dốc (vỉa hè cao 4,05 phủ lên phần thấp của dốc). Soát cả 42 dốc: thêm 1 chỗ y hệt ở ngõ (991, −1306); 40 dốc còn lại chỉ bị đầu bó vỉa chạm ≤ 0,25 stud² (đúng thiết kế). Sửa `CongCu/BanDo/hau_ky.py` bước 3: mảnh vỉa hè / bó vỉa / nền lót nào lấn vào lòng dốc quá 0,3 stud² thì cắt bỏ phần trên dốc, phần còn lại chia tam giác. Vá Studio tại chỗ: xoá 19 tấm, dựng 60 tấm (Ctrl+Z được); `HinhDuongKhu1` sửa tối thiểu, bản ghi khớp 100% với công cụ xuất. Diff: buoc5.2_13-12/sua_doc_ngo_1196.diff.
    - **Sửa map 13/12 lần 3 (anh báo mép đảo giữa đường lớn cạnh ngã giao (1256, −951) bị lệch làn, muốn liền mạch như ngã giao thường):** 2 khúc đường lớn đi thẳng qua nút nhưng rộng khác nhau (nửa lòng đường 21,4 và 22,9 studs) → công cụ cũ nối 2 mép bằng 1 bậc vuông ngay tâm nút → bó vỉa + vỉa hè + dải cỏ gãy bậc ~1,4 stud. Sửa `duong.py` (góc 'thẳng' 2 nhánh rộng khác nhau: vuốt thẳng mép đường từ chỗ lùi nhánh này sang nhánh kia) + `xuat_duong.py` (không để lòng đường 'lý tưởng' cắt mất phần vuốt). Cả bản đồ chỉ 2 chỗ như vậy: (1256, −951) và (1545, 1775). Vá Studio: xoá 52 tấm, dựng 30 tấm, đổi 2 ô đất (Ctrl+Z được); `HinhDuongKhu1` khớp 100% công cụ. Diff gộp các lần sửa map: buoc5.2_13-12/sua_ban_do_13-12.diff.
    - **Sửa map 13/12 lần 4 (anh báo góc vỉa hè ở chân biển Hàng Mắm, miệng ngõ (1193, −957), chưa đẹp):** ngõ cắm chéo qua lõi ngã giao nên góc phố – ngõ để lại một mũi vỉa hè nhọn chĩa ra giữa ngã giao + góc gãy chữ V ở chân dốc. Sửa `duong.py` (góc phố có vỉa hè – ngõ mà mép ngõ chạy chéo qua lõi nút: bỏ mũi, bó vỉa từ mép phố bo tròn rồi vào góc thấp của dốc ngõ; anh chốt 13/12 bo to như góc phố bên kia: bán kính = khoảng cách từ mép phố tới góc dốc (≤ 8 studs), cong một mạch; phần mũi bỏ đi thành lòng đường) + `xuat_duong.py` (cắt vỉa hè trong vùng đó, thêm cuối danh sách để không xô chỗ khác). Cả bản đồ chỉ có 1 góc như vậy. Vá Studio: xoá 42 tấm, dựng 48 tấm, đổi 2 ô đất (Ctrl+Z được). **Lần 5 (anh gửi ảnh góc phố mẫu, chốt 13/12 "bo ra"):** đổi sang kiểu góc phố thường: mũi vỉa hè chìa ra, bó vỉa chạy theo mép phố → cung bo (R = 6 studs, quanh giao điểm mép phố với mép dốc kéo dài, góc ~61°) → chạy tiếp dọc hết mép trái dốc ngõ; phủ vỉa hè kín phần mũi mới, lấp khe hở cạnh mép dốc; `hau_ky.py` khoét sạch mảnh vụn vỉa hè / bó vỉa còn sót trong vùng bỏ. Vá Studio: xoá 70 tấm, dựng 115 tấm, đổi 1 ô đất (Ctrl+Z được); module HinhDuongKhu1 cập nhật khớp. **Lần 6 (anh gửi ảnh góc Trần Quang Khải, chốt 13/12 "ôm gọn, đừng tách ra"):** góc này giờ bo như góc phố thường: đoạn tiếp tuyến = 0,8 bề rộng vỉa hè (R ≈ 3,4 studs vì góc nhọn ~61°), bó vỉa liền một dải (không còn tấm bó vỉa bị băm thành tam giác thấp hơn). Cột đèn đường ở góc (trước đứng trên mũi vỉa hè cũ, sau khi bỏ mũi thì nằm dưới lòng đường) dời lên mũi vỉa hè mới (1193,0; −951,4), cần đèn vươn ra ngã giao. Vá Studio: xoá 108 tấm, dựng 73 tấm (Ctrl+Z được). **Lần 7 (anh gửi lại ảnh góc Trần Quang Khải 13/12 "bo vào gọn gàng như này"):** chụp trong game thấy mũi vỉa hè chìa xa khỏi góc nhà vàng (NhaOng (1168,9; −954,8)), giữa nhà và mép ngõ là bãi cỏ hở → nhìn như mũi vỉa hè tách khỏi dãy nhà. Phủ vỉa hè kín từ chân nhà tới mép ngõ / mép dốc (tới ngang lưng nhà, z ≈ −985) để góc phố thành một khối liền như ảnh mẫu. Vá Studio: xoá 31, dựng 28 tấm. **Lần 8 (anh chốt 13/12 "bo luôn mép ngoài đường đấy theo đường bo kia"):** mép ngoài (phía Trần Nhật Duật) của dốc ngõ Hàng Muối (Mặt Sau) chỗ chân dốc trước là góc vuông → bo tròn R = 3 studs giống góc bên kia: dốc chia thành 1 dốc chính + 4 lát mỏng cắt theo cung, phần góc bỏ ra thành lòng đường; bó vỉa chạy dọc mép ngoài dốc rồi bo vòng theo cung xuống mặt đường. `hau_ky.py` gộp các tấm dốc chạm nhau trước khi khoét vỉa hè (lát mỏng không còn sót mảnh vỉa hè). Vá Studio: xoá 16, dựng 51 tấm (Ctrl+Z được); module HinhDuongKhu1 cập nhật khớp. **Lần 9 (anh gửi ảnh góc phố mẫu 13/12, "gộp vào thành 1 đoạn bo gọn"):** lần 8 bó vỉa gãy khúc ~8° ở đầu dốc (dốc lệch so với mép ngõ) rồi mới tới cung bo nhỏ → nhìn như 2 đoạn. Giờ bó vỉa chạy thẳng tiếp mép ngõ xuống dốc rồi bo một cung R = 4 vào miệng dốc, liền một mạch; phần dốc nằm ngoài đường bao thành lòng đường (dốc chia phần chính + 10 dải 0,45), mảnh vỉa hè / bó vỉa vụn lộ ra ngoài cung bị cắt (`xuat_duong.py` BO_NGOAI). Miệng dốc phẳng còn ~7 studs + cung. Vá Studio: xoá 45, dựng 121 tấm (Ctrl+Z được); module HinhDuongKhu1 cập nhật khớp. **Lần 10 (anh gửi ảnh góc phố mẫu 13/12 "bên ngoài là bó vỉa và vỉa hè bo vào như này"; anh chọn 13/12 "suốt dọc ngõ, bo cả 2 đầu"):** ngõ Hàng Muối (Mặt Sau) chạy sát đường lớn (đoạn 11, 1 chiều) ~470 studs mà không có vỉa hè ngăn. Thêm dải vỉa hè rộng 5 studs (≈ 1,4 m) giữa ngõ và đường lớn, suốt dọc ngõ, bó vỉa bao quanh; 2 đầu (chân dốc đầu ngã giao Hàng Mắm và chân dốc đầu kia (991, −1306)) bo tròn R = 4 như góc phố; bó vỉa chạy dọc mép dốc. Bỏ cung bo trên dốc của lần 8–9 (dốc chỉ cắt theo mép ngõ). `xuat_duong.py` khối DAI_VH_NGO (sau hậu kỳ). Vạch dừng nhánh đường lớn ngắn lại tới mép vỉa hè (37,3 thay 41,7), bỏ 1 sọc ngựa vằn nằm trên vỉa hè. Xe NPC: `Client/GiaoThong` thêm LAN_PHAI_TOI_DA[11] = 11,8 (làn phải đường lớn không lấn vào dải vỉa hè; trước đây làn còn chạm mép ngõ). Vá Studio: xoá 123, dựng 241 tấm (Ctrl+Z được); module khớp. **Lần 11 (anh gửi lại ảnh góc phố mẫu 13/12 "chỉ có bó vỉa bo ngoài, đến vỉa hè, đến đường bên trong, 1 hệ gọn"; anh chọn 13/12 "giữ ngõ, bỏ gờ bên trong"):** thứ tự từ ngoài vào: lòng đường lớn → 1 lớp bó vỉa → vỉa hè 5 studs → mặt ngõ, vỉa hè liền mặt ngõ (bỏ hết bó vỉa / gờ giữa vỉa hè và ngõ, kể cả bó vỉa ẩn cũ ở mép ngõ). 2 đầu ngõ: dốc nới rộng hết bề ngang vỉa hè (mép ngoài dốc = mép ngoài vỉa hè), bó vỉa ngoài chạy xuống dọc mép dốc rồi bo R = 4 vào chân dốc; lát dốc ở chỗ bo cắt theo cả 2 mép nên không thò ra ngoài bó vỉa; bỏ mẩu bó vỉa vụn ở chân dốc đầu xa (991, −1306). `xuat_duong.py` khối DAI_VH_NGO viết lại (`_lamDoc`), `duong.py` MIENG_NGOAI thêm khung dốc gốc. Vạch kẻ đường và làn xe NPC giữ như lần 10. Vá Studio: xoá 196, dựng 178 tấm (Ctrl+Z được); module HinhDuongKhu1 cập nhật khớp. **Lần 12 (anh nhắc 13/12 "cho 2 cái vỉa hè giao nhau và đoạn giao nhau đó bo tròn vào"; anh chọn 13/12 "vỉa hè liền, hạ thấp cho xe vào"):** vỉa hè dọc ngõ (dọc đường lớn) nối liền vỉa hè phố Hàng Mắm thành 1 góc phố: bó vỉa ngoài chạy thẳng theo mép đường lớn rồi bo một cung R = 10 studs sang mép đường Hàng Mắm (giao 2 mép (1212,4; −951,1)). Phần lòng đường cũ trong góc (chỗ ngõ cắm chéo vào ngã giao + mũi bo cũ ở chân biển Hàng Mắm) thành vỉa hè; bỏ bó vỉa L1 và góc bo cũ. Miệng ngõ: hạ cốt 1 đoạn bó vỉa dài bằng bề ngang ngõ (≈ 11,4 studs) lấy tâm đúng chỗ tim ngõ (đường xe NPC / GPS) cắt bó vỉa, dốc dài 4 studs sát mép, 2 bên có bó vỉa ngắn chạy vào. Cột đèn tín hiệu không đổi. `xuat_duong.py` khối "lần 12" sau DAI_VH_NGO. Vá Studio: xoá 43, dựng 148 tấm (Ctrl+Z được); module HinhDuongKhu1 cập nhật khớp.
    - **Xe NPC dừng đèn đỏ đúng vạch (anh báo 13/12 xe dừng vượt quá vạch):** trước đây xe NPC dừng theo vòng cố định rongNut/2 + 3 quanh tâm ngã tư, trong khi vạch dừng sơn nằm xa hơn (sau vạch qua đường) → xe đứng lấn vào trong vạch trung bình ~28 studs (≈ 8 m). Thêm `ReplicatedStorage/Shared/VachDungKhu1` (tự sinh từ vạch dừng sơn của HinhDuongKhu1: [nút][đoạn] = chỗ mũi xe dừng, 75/78 vạch khớp; nhánh không có vạch sơn giữ cách cũ). `Client/GiaoThong`: xe dừng theo bảng này + không sinh xe ở khúc giữa vạch dừng và lòng ngã tư. CSGT giữ đúng luật #139 "vạch dừng = chỗ NPC dừng": `CSGTCauNoi` lấy vòng vạch dừng = vạch sơn gần nhất của nút (không phạt oan người dừng trước vạch), `CSGTDuongPho` nới lưới ô theo bán kính mới. **Bổ sung 13/12 (anh báo ở ngã ba Hàng Mắm xe vẫn đỗ quá vạch người đi bộ):** lòng đường lớn vào nút 7 có 2 đoạn chồng nhau (đoạn 11 một chiều + đoạn 296 hai chiều) mà vạch dừng sơn chỉ gán cho đoạn 11 → xe đi theo đoạn 296 dùng cách cũ, dừng cách tâm nút 25,9 studs (sát góc vỉa hè, quá vạch đi bộ). `vach_dung.py`: 1 vạch dừng gán cho MỌI đoạn đủ gần cùng vào nút (mỗi đoạn lấy vạch gần tim nhất); chỉ nút 7 đổi: [11] = 72,1, thêm [296] = 72,0. Thử Play: xe dừng đèn đỏ cách tâm nút ≥ 74,8, trước vạch. **Soát toàn bản đồ 13/12 (anh: "soát lại xem còn chỗ nào đỗ xe sai như này với vỉa hè"):** (1) Dừng đèn: quét 79 nhánh vào 22 ngã tư có đèn; 14 nhánh dừng sai (nhánh vào ngã tư quá ngắn nên vạch sơn nằm trên đoạn TRƯỚC: nút 108, 192, 286, 432, 435, 446; ngõ Hàng Muối vào nút 7 không có vạch). `VachDungKhu1` thêm bảng `truoc` ([nút đầu đoạn ngắn][đoạn trước] = {nút có đèn, quãng}) + ngõ dừng ở chân dốc; `GiaoThong` dừng theo đèn của nút phía trước; `CSGTCauNoi` đọc `VachDung.dung`. Đo Play ở nút 435: xe dừng trước vạch. (2) Làn xe NPC lấn vỉa hè: polyline BanDo là đường gấp khúc thô còn mặt đường vẽ đã bo cong → 107 đoạn xe đi lệch tới 6 stud lên bó vỉa ở khúc cua. Thêm `ReplicatedStorage/Shared/DuongNPCKhu1` (tự sinh `CongCu/BanDo/duong_npc*.py`: đường tâm thật theo HinhDuongKhu1); `GiaoThong.diemTai` đặt xe theo đường này (quãng s vẫn theo BanDo, 2 đầu đoạn giữ đúng khoảng cách nên vạch dừng không đổi). Thêm giới hạn làn ở 5 chỗ hẹp (296, 331, 383, 367 phải; 353 trái) và sửa xe máy lách trên đường 1 chiều không leo bó vỉa trái. Đo Play ở khúc cua đoạn 26: 4.346 mẫu vị trí xe, 0 mẫu trên bó vỉa / vỉa hè. (3) **Đã sửa 14/12 (lần 13):** 5 chỗ bó vỉa vụn / răng cưa: (1694, 919) gai bó vỉa, (974, −1447) đường 21,4 thu hẹp còn 11,6 nay vuốt thon, (−314, 15) bó vỉa bậc, (−163, 2153) mũi vỉa hè có móc nay bo tròn (cột đèn nút 432 dời 0,8 stud lên vỉa hè), (−1340, −3670) răng cưa cạnh ngõ nay là dải vỉa hè thẳng. Cách làm: khối "lần 13" trong `CongCu/BanDo/xuat_duong.py` (trước vòng BOVIA_SAU) dựng lại lòng đường / bó vỉa / vỉa hè trong từng vùng chữ nhật; Studio xoá 126 tấm, dựng 500 tấm, HinhDuongKhu1 khớp bản sinh mới. Còn lại (chưa hỏi anh): 2 mũi vỉa hè nhọn chỗ đường 1 chiều quay đầu (1265, −1057), (3183, 2798). **Sửa 14/12 (anh xem chỗ (974, −1447) thấy mép xiên sẹo, rồi: "bố trí lại cho hợp lý giống ngoài đời, cái nào thừa ở đường thì bỏ đi luôn"):** ngã ba nút 20 / 369 (đoạn 205, 204, 10, 288, 366, 136): bỏ 2 đảo tam giác nhỏ giữa lòng đường (994, −1407) và (885, −1420); lấp mũi đường cụt ~45 stud phía trên nút 369 thành vỉa hè, đầu đường bo R 5 cách nút 369 12 stud; mép vỉa hè từ (968, −1410) tới (992, −1501) thành 1 đường thẳng (bỏ vết lõm cũ + vết sửa lần 13); mũi vỉa hè nhọn (913, −1467) bo R 4. Giữ dải phân cách nhọn dài giữa đoạn 10 và 288 (~(1010, −1350)). Không đổi BanDo / làn NPC (tim đường gần nhất cách vỉa hè mới ≥ 11,6 stud). Cách làm: kiểu 'xoa' (bỏ đảo) và 'muc' (vẽ sẵn lòng đường đích) trong khối lần 13 của `xuat_duong.py`; Studio xoá 208 tấm, dựng 386 tấm. **Sửa 14/12 (lần 16, anh gửi ảnh ngã ba Lê Lai – Lý Thái Tổ – Ngô Quyền: "chỉnh lại vỉa hè cho bo đẹp vào… xem còn chỗ nào sót không thì xử lý"):** (a) mũi vỉa hè Lê Lai – Ngô Quyền (~(1480, 1530)) bo tròn liền 1 khối, bỏ 2 thùy + khe + mẩu bó vỉa thò ra (kiểu 'mucday' trong khối lần 13). (b) Soát cả bản đồ bằng máy (mở hình R 1,5 trên vỉa hè + ngõ + nền): **57 mũi vỉa hè nhọn / góc bó vỉa chéo nhau** được bo tròn R 1,5 (chỉ khoét phần nhọn thành lòng đường, kẻ bó vỉa mới theo mép), trong đó có mũi đối diện bên kia Ngô Quyền (1526, 1529). **6 đoạn bó vỉa răng cưa / bậc** kẻ lại thẳng theo mép đường: (1531, 1578) cạnh Lê Lai, (−332, 1421), (2330, 2707), (−654, 1797), (−2136, 185), (420, −2277). Bỏ qua: dải phân cách mỏng dài (−2713, 692), (1780, 144) và chỗ sát chân dốc ngõ. Còn sót nhỏ chưa sửa: bó vỉa răng cưa cạnh chân dốc (−2143, 190), mẩu bó vỉa (−1956, −31), mẩu nhỏ đầu dải phân cách (−2769, 999), mũi bó vỉa chạm nền nhựa (1806, 200). Cách làm: khối "lần 16" trong `CongCu/BanDo/xuat_duong.py` sau vòng BOVIA_SAU (tự bo mũi + bảng `_THANG16` kẻ thẳng); Studio xoá 924 tấm, dựng 4.488 nêm; HinhDuongKhu1 khớp bản sinh mới (1.677.301 byte). Không đổi đèn, vạch, dốc ngõ, BanDo / làn NPC. Ảnh trước / sau + diff: `ban_do_14-12/`. **Lần 17 (anh: "làm nốt đi cho gọn gàng"):** sườn bắc dốc ngõ (−2142, 190) bỏ bó vỉa răng cưa + dải nền nhựa bậc thang, thay bằng 1 dải bó vỉa thẳng dọc mép dốc, phía sau lấp nền lót; bỏ 2 sợi bó vỉa siêu mảnh thò ra đường ((−2770, 999), (1805, 200)); bỏ 3 mẩu vỉa hè / bó vỉa rời giữa lòng đường ((−1954, −32), (1014, −1364), (3138, 2761)) — quét cả bản đồ, chỉ có ngần ấy. Khối "lần 17" ngay sau lần 16 trong `xuat_duong.py`; Studio xoá 37 tấm, dựng 124 nêm; HinhDuongKhu1 1.679.484 byte.
143. 🔄 **Bước 5.3 – Nhiệm vụ ngày / tuần + điểm Chăm Chỉ + Hộp Quà Chăm Chỉ + huy hiệu + Sổ tay shipper — ĐÃ CÀI 14/12, D1–D10 đã chốt, chờ anh thử** (anh gửi `5.3.zip` + `GiaoViec_5.3.md` từ chat khác, viết trên commit `31cf21e`; anh chọn 14/12 "Cài + sửa 3 chỗ nhỏ"):
    - **Soát trước khi cài:** 6 file sửa trong Studio trùng từng byte với `31cf21e`; phần sửa của bản giao chỉ thêm (không xóa dòng cũ), khớp #35 và DANH SÁCH XE §3.6. Cả 9 file biên dịch được (luau-compile).
    - **Đã cài:** mới `Shared/NhiemVuChung`, `ServerModules/NhiemVuService` (ModuleScript), `StarterPlayerScripts/Client/SoTay` (LocalScript); sửa `ThongSoXe`, `DuLieuNguoiChoi`, `OrderService`, `CuaHangXe`, `ChoXeCu`, `KhoiDong`. Sau khi ghi, cả 9 file khớp từng byte với bản đã sửa (bản diff: `buoc5.3_14-12/cai_5.3_14-12.diff`).
    - **Claude sửa thêm khi cài:** (1) tem trên **xe đạp / Scooter**: khối "Than" của khung xe đạp chỉ là ống 0,22 stud nên tem gần như không thấy → khối "Than" mỏng hơn 0,6 stud thì dán lên 2 bên **thùng hàng**; dán tem mới thì gỡ tem cũ ở mọi khối. (2) **Hoài Cổ Bạch Bạch** dùng khung **XeGa** (xe ga cổ), không phải XeSo. (3) icon theo DANH SÁCH XE §3.6: Ba Gác 🛺, Xe Lôi 🛺, Hoài Cổ 🛵. (4) câu báo thiếu bằng bị lặp chữ "Xe Xe Ba Gác" → "Xe Ba Gác cần bằng A1…". (5) thêm lệnh chỉ có trong Studio `_KiemTraDuLieu:Invoke("XoaHop", userId)`: xóa quà đã mở (xe nhiệm vụ đang cất trong gara, tem, còi) để thử mở hộp lại từ đầu.
    - **Ghi nhận:** nhiệm vụ tuần cũ "cả tuần không bị phạt" được bản giao đổi thành **"40 đơn liền không bị phạt"** (bị CSGT phạt thì về 0) để người chơi ít giờ vẫn làm được.
    - **Đã thử Play 14/12:** Output không lỗi đỏ; tự kiểm tra 5.3 đạt 8/8 + "Hồ sơ có mục ChamChi". Hồ sơ cũ của anh được cộng 150 điểm cột mốc (xe máy đầu tiên, bằng A1, cấp shipper 10) 1 lần. Mở 10 hộp: 10 món khác nhau, hộp thứ 11 báo "Đã có đủ cả 10 món", trừ đúng 100 điểm/hộp. Tem đầu tiên tự dán 2 bên thân xe Retro 81; còi Kèn Đồng đổi tiếng còi (cao độ 0,7). Kiểm khung: Scooter dán lên thùng hàng, Ba Gác / Hoài Cổ dán lên thân. 4 xe nhiệm vụ không chiếm chỗ gara (gara vẫn dùng 2/3 chỗ). Luật đủ cấp: người mới chỉ lái được Scooter; Ba Gác cần tự mua xe số + bằng A1. Giao 1 đơn thử: "Giao 15 đơn" 1/15, "giao nhanh" 1/3, "đặc sản" tuần 1/10, "40 đơn liền" 1/40, Sổ tay mở trang 1/40.
    - **Chưa thử được:** bấm nút trên giao diện bảng 📒 bằng tay, giả lập điện thoại (nút 📒 có chật không), đổi xe nhiệm vụ ở nhà xe nhà trọ, chợ xe cũ chặn bán xe nhiệm vụ, bị CSGT phạt thì "40 đơn liền" về 0. Hồ sơ Studio của anh đã được xóa quà (XoaHop) và cộng sẵn tới 1.000 điểm để anh tự mở 10 hộp.
    - ✅ **Anh chốt 14/12: giữ cả 10 theo mặc định** (D1–D10 dưới đây, code không đổi). Ghi để sau: đủ 10 món rồi thì điểm Chăm Chỉ dồn mà không có chỗ tiêu → sau này thêm món mới vào hộp (tem / còi theo mùa). Trước đó ghi: **Chờ anh chốt (mục 6 bản giao, code đang chạy theo mặc định):** D1 3 nhiệm vụ ngày từ kho 9 + 3 tuần từ kho 6, mọi người giống nhau · D2 tự cộng điểm, ngày +10, tuần +40, cột mốc +50 · D3 100 điểm/hộp, 10 món, không trùng · D4 xe nhiệm vụ không chiếm gara, không bán, giá tham chiếu 30.000đ / 250.000đ / 1.200.000đ · D5 tự mua 1 xe cùng cấp + có bằng, bán đi vẫn giữ quyền · D6 tem = emoji, còi = đổi cao độ (hình thật 5.4, tiếng thật 5.7) · D7 40 trang = 40 món, người cũ bắt đầu từ 0 · D8 nút 📒 bên trái ⛑️ · D9 người cũ được ghi cột mốc 1 lần · D10 Ba Gác "không giảm tốc" chỉ ghi trong giới thiệu.
    - **Sửa 14/12 sau khi anh thử trên điện thoại thật:** (1) nút 📒 đè lên bảng nhà xe → `Client/SoTay` ẩn nút 📒 khi bảng nhà xe / cửa hàng xe / chợ xe cũ / đồ shipper / trà đá đang mở. (2) đi bộ đụng lan can cầu thang là nhân vật tự nhảy (Roblox mặc định tự nhảy trên màn hình cảm ứng) → tắt `StarterPlayer.AutoJumpEnabled` (thuộc tính của place, không nằm trong kho code; cầu thang trong game đều là dốc nghiêng nên vẫn đi lên được, muốn nhảy thì bấm nút nhảy). Bảng nhà xe trên điện thoại chỉ có "(1/1)" vì tài khoản ở game thật chỉ có Chiến Mã Của Bố: dữ liệu Studio (`NguoiChoi_Studio_v1`) tách riêng với game thật.
    - **Sửa cầu thang nhà trọ 14/12 (anh thử trên điện thoại: chân lún vào bậc, đi xuyên được vào khối bậc ở gầm thang):** `DungNhaTro` + sửa tại chỗ trong Studio (4 dốc, 32 bậc, 8 lan can, không dựng lại cả nhà): dốc va chạm ẩn nay đi qua **mũi các bậc** (trước đi qua góc trong chân bậc nên lún tới 1,5 stud); **bậc có va chạm** (trước không) nên không đi xuyên từ gầm / bên cạnh; lan can 2 bên vế thang cao thêm 1,5 để vẫn cao 3,4 tính từ chỗ chân đặt. Đã thử Play: đi lên 2 vế thang tới tầng 3 êm, đi ngang vào khối bậc bị chặn. Cầu thang trong nhà tập thể (DungKhu1) dựng kiểu khác, chưa đụng tới.
    - **Còn để ngỏ (bản giao ghi):** gara chưa vẽ 🔒 cho xe nhiệm vụ chưa đủ cấp (server đã gửi lý do); 2 huy hiệu "Có bằng rồi!" và "Thổ địa phố cổ" chờ SatHach / ngõ cụt trao; câu chữ nhiệm vụ / huy hiệu chưa chuyển vào CauThoai.

144. 🔄 **Bước 5.5 – Mô hình hàng 3D cho 40 món (25 dùng chung + 4 riêng) + icon 3D — ĐÃ CÀI 14/12, chờ anh thử** (anh gửi `5.5.zip` + `GiaoViec_5.5.md` từ chat khác, viết trên commit `7993d5b`; anh chọn 14/12 "Cài + thử, chỉnh hình xấu"):
    - **Đã cài:** mới `Shared/MoHinhHang` (bảng số 29 mô hình + 40 món), `Shared/IconHang` (icon 3D bằng ViewportFrame); sửa `Shared/HinhHang` (món = khối gốc trong suốt + các khối con hàn vào), `OrderService` (món hiện trên xe khi đang lái), `Client/ShipPho` (icon 3D 8 dòng đầu chợ đơn), `Client/SoTay` (icon 3D quay ở trang chi tiết), `KhoiDong` (tự kiểm tra 5.5 + lệnh Studio `_KiemTraDuLieu "XemHang"` bày 40 món). Studio khớp từng byte với kho (bản diff: `buoc5.5_14-12/cai_5.5_14-12.diff`).
    - **Claude chỉnh khi cài (hình xấu / dễ hiểu nhầm):** (1) túi trong món 122 "2 túi siêu thị": bỏ chai màu nâu, thay bó rau (#93). (2) **Hàng treo móc trên xe số / xe ga**: bản giao treo thẳng xuống từ giữa tay lái nên túi lọt nửa vào đầu xe + chân người lái → nay **móc vào tay lái nhưng món tựa lên đầu xe ngay trước bụng người lái** (đáy cao hơn đùi + nóc đầu xe, mặt trước sát sau tay lái / yếm xe ga), bỏ quai treo. Xe đạp vẫn treo đầu tay lái trái nhưng đẩy ra ngoài cho khỏi chạm bánh trước. (Đổi D4 của bản giao.) (3) **Lốc giấy vệ sinh**: 6 trụ cao trông như lốc lon → 8 cuộn thấp xếp 2 tầng (#93). (4) **Cốc trà đá**: thêm màng ép miệng cốc + ống hút, màu trà đậm hơn cho khỏi giống cốc bia (#93).
    - **Đã thử Play 14/12:** tự kiểm tra 5.5 đạt 7/7, Output không lỗi đỏ; nhận đơn → ôm hàng trên tay (khối con hàn đúng) → lên xe (Ba Gác, khung xe số) → món hiện trên đầu xe đúng chỗ tính. Duyệt hình cả 40 món + 12 tình huống trên 3 khung xe bằng ảnh dựng lại từ số đo (chụp màn hình Studio ra trắng vì cửa sổ đang ẩn).
    - **D1–D9 (mục 6 bản giao) đang chạy theo mặc định, chờ anh chốt** (D4 đã đổi như trên). **Chưa thử:** bấm tay icon chợ đơn / Sổ tay, giả lập điện thoại.

---

## 3. Câu hỏi còn mở / để sau
1. ⏳ **Để sau:** làm thêm, xe ôm, du lịch, từ thiện.
1a. ❓ **Rút tiền (DevEx) với tài khoản bản VNG — đang chờ hỏi hỗ trợ (23/11):** app Roblox trên điện thoại của chủ dự án là bản **Roblox – VNG**. Studio, Team Create, Publish và chơi thử trên điện thoại đều dùng bình thường. Nhưng **không đăng nhập được create.roblox.com** (Creator Hub) cả trên máy tính lẫn trong app (lỗi kết nối, nhiều khả năng bị chặn theo khu vực), nên chưa xem được mục Tài chính / DevEx. Điều kiện DevEx chính thức: từ 13 tuổi, ≥ 30.000 Robux kiếm được, email đã xác minh, tài khoản DevEx Portal, mẫu thuế W-8 (người ngoài Mỹ), tuân thủ điều khoản; trang hướng dẫn không ghi danh sách nước. Theo VNGGames, hơn 600 nhà phát triển Việt Nam đã có doanh thu từ Roblox; có bài viết (không chính thức) nói dev bản VNG khó truy cập DevEx quốc tế. **Việc cần làm:** hỏi hỗ trợ Roblox – VNG (và Roblox) xem tài khoản bản VNG có dùng được Creator Hub → Tài chính và DevEx không, đăng nhập thế nào. Không dùng VPN để lách (rủi ro khóa tài khoản). Không ảnh hưởng việc làm game.
    - **Gộp thêm vào câu hỏi gửi hỗ trợ (23/11, 18:05)** — 3 việc này cũng làm trên Creator Hub nên có thể vướng giống DevEx:
      - **Ads Manager:** chạy quảng cáo bằng Robux để kéo người chơi, và **đăng ký nội dung tài trợ** (bắt buộc từ 4/5/2026 nếu sau này hợp tác thương hiệu, ví dụ quán phở thương hiệu: phải đăng ký, ghi rõ "tài trợ", đồ ăn thương hiệu chỉ hiện cho người từ 13 tuổi).
      - **Payouts của Nhóm:** chia Robux cho người cùng làm game (cách chuyển Robux hợp lệ duy nhất).
      - Quảng cáo chạy trên Roblox **có hiện cho người chơi app VNG** không.
    - Đã kiểm tra 23/11: game ShipStory **đứng tên tài khoản cá nhân** của chủ dự án (không phải Nhóm), nên Robux bán đồ vào thẳng tài khoản. Robux kiếm được **luôn tiêu được trong Roblox** (đồ ở game khác, avatar, quảng cáo, tài nguyên) dù có rút tiền mặt được hay không. Chưa ký hợp đồng / nhận tiền thương hiệu và chưa bỏ tiền thật vào game cho tới khi có trả lời. Không bán Robux lấy tiền Việt. Vẫn giữ #6 (không thương hiệu thật) tới khi có đối tác thật.
1b. ⏳ **Để sau (khi Khu 1 xong, trước Bản 2.0):** ghép Khu 2. Còn chờ chốt: Khu 2 **chung một bản đồ** với Khu 1 (đề xuất, đúng #41) hay **tách bản đồ riêng**; **cửa ra phía tây** của Khu 1 (cuối Hàng Bông / Phùng Hưng) để nối đường liên khu. Đã thống nhất 23/11: Giai đoạn 3 viết tìm đường, đơn hàng, CSGT, đèn với **mã gắn kèm khu** ngay từ đầu; các khu dùng chung chuẩn độ cao / bề rộng đường (#53); công cụ dựng bản đồ sẽ nhận tham số theo khu ở Bản 2.0.
1c. ⏳ **Để sau (bước 5.1, chủ dự án chọn 28/11):** gom mọi câu thoại vào 1 file dữ liệu `Shared/CauThoai` (theo món, theo cách giao: nhanh / trễ / hàng hư / có bo, theo hoàn cảnh: đêm, cao điểm, mưa, thu hộ, cổng trường / bệnh viện, thêm câu "hiếm" ~1/50 lần) để chủ dự án tự thêm câu hài hước, gần gũi làm nguyên liệu video viral. Hiện câu nằm ở `Shared/MonHang` (ghi chú khách) và `Client/GiaoTanCua` (chủ quán / khách). Giữ luật Mild: không chửi thề, yêu đương, chính trị / tôn giáo / mê tín, thương hiệu thật, chê vùng miền / ngoại hình.
1d. ✅ **Xong 11/12 (#138): đã cất sang ServerStorage.** ~~Trước khi cho người khác chơi thử (6.6):~~ cất thư mục dấu đánh tạm `Workspace/Khu1/CSGT_Nhap` (biển "TRẠM KIỂM SOÁT · số") sang `ServerStorage` — đang hiện cho người chơi, lộ vị trí chốt (trái #30). Chủ dự án muốn giữ lại để tự kiểm tra (28/11).
1e. ❓ **Chợ đêm phố cổ** (05/12): chợ họp chỉ 05:00–08:00 nên đèn sạp chỉ thấy ~30 phút game. Có làm thêm chợ đêm cuối tuần 18–23 giờ không? Chưa chốt.
2. **Chốt sau playtest:** tần suất mưa, số đội CSGT, số đoạn Tắc cứng, tỉ lệ đơn COD, giá thi bằng lái; **độ dài ngày game** (04/12 chủ dự án giữ 24 phút theo #13; phương án đã bàn: 48 phút + đêm trôi nhanh gấp đôi còn ~11 phút, để cao điểm / tan trường dài hơn và 1 đơn không trôi quá 3–4 giờ game).
3. **Giao diện:** chồng lên avatar hay thay toàn bộ bộ đồ?
4. **Túi mù Shipper**, còn chờ chốt:
   1. ~~Có áp dụng luật "xe đặc biệt chạy theo cấp" cho cả Xe VIP không?~~ ✅ Đã chốt là có (#32).
   2. Giá: túi 49 R$, giao diện 149 R$, xe 499 R$, các gói 149–2.199 R$.
   3. Tỉ lệ 60 / 27 / 11 / 2% (đã chỉnh theo #37); đảm bảo 10 túi ra Đỉnh Nóc, 40 túi ra Kịch Trần; giới hạn 10 túi / ngày.
   4. Tên các món mới.
5. **Bộ sưu tập Phố Phường:** duyệt danh sách và giá.
6. ~~Tài liệu cần sửa cho khớp~~: ✅ đã sửa xong "LỐI CHƠI v2.md" và "TÍNH NĂNG TẮC ĐƯỜNG.md" ngày 20/11.
7. ✅ ~~Hướng dẫn Project còn ghi "Mild / Moderate"~~: đã sửa ngày 20/11.
8. ✅ Đã chốt luật đủ cấp cho xe nhiệm vụ (#35).

---

## 4. Việc tiếp theo gợi ý
- **Đang chờ anh:**
  - ✅ ~~Gửi file `map.osm`~~: đã nhận 21/11, sơ đồ Khu 1 đã duyệt (#52).
  - Chốt giá, tỉ lệ và bảo hiểm của ô "?", danh sách Phố Phường.
- **Có thể làm thêm:** vẽ 3 cảnh mẫu (ngồi trà đá, đổ xăng, gọi cửa) vào canvas "ShipStory – Giao diện app Ship Phố".
- Viết tài liệu nhân vật và câu thoại.
- ✅ Giai đoạn 0 xong 21/11 (còn 0.9 để sau). Giai đoạn 1: xong 1.1–1.6 (1.6 chốt 22/11 theo #56). ✅ 1.7 xong 22/11 (#57). ✅ 1.6b xong 22/11: 20 điểm đặc sản phố (#58). ✅ 1.6c xong 22/11: 20 điểm trường học, bệnh viện, siêu thị (#59), tổng 84 điểm chức năng. ✅ **1.8 xong 24/11 (#80) → Giai đoạn 1 xong.** ✅ **Giai đoạn 2 xong 24/11** (#81): 2.1–2.5, đã thử lưu / mở lại và 2 người cùng lúc. Đang làm **Giai đoạn 3 – Vòng ship chính**: 🔄 **3.1 khung xe đã làm 24/11 (#82)**, đã thử 2 người (thấy xe của nhau), còn thử còi / xuống xe / điện thoại. 🔄 **3.2 camera đã làm 24/11 (#83)**, chờ chủ dự án thử. ✅ **3.3 xăng / pin xong 25/11 (#85)**. 🔄 **3.4 xuống xe & lên đúng xe đã làm 25/11 (#86)**, chờ thử. 🔄 **3.5 app Ship Phố (phần khung) đã làm 27/11 (#87)**, chờ thử; giọng chỉ đường bằng giọng máy đã gắn vào game (#89). 🔄 **3.6 OrderService đã làm 27/11 (#93)**: vòng đơn thật chạy trọn (nhận → lấy → giao → cộng tiền), chờ anh thử. 🔄 **3.7 xong phần code 28/11 (#96, #97)**. 🔄 **3.8 phần 1 + phần 2 đã làm 28/11 (#98, #100, #101)**, chờ anh thử. 🔄 **3.9 đã làm 29/11 (#102)**, 🔄 **3.10 bom hàng đã làm 29/11 (#103)**, chờ anh thử. 🔄 **3.11 phần 1 (cửa hàng xe, gara, cấp shipper) đã làm 29/11 (#113)**, chờ anh thử; **phần 2 Chợ xe cũ đã làm 30/11 (#120)**, chờ anh thử. ✅ **Nhà trọ + gara mới ở góc Hồng Hà – Trần Quang Khải, vào game xuất hiện ở sân nhà trọ (#114).** ✅ **3.12 Biển số đã làm 30/11 (#122)**, anh đã thử mua + gắn biển. 🔄 **3.13 Chống hack đã làm 04/12 (#123)** → Giai đoạn 3 đã làm đủ các bước, chờ anh thử những bước còn "chờ thử". Đang làm **Giai đoạn 4**: 🔄 **4.1 ngày / đêm, đèn đường, mưa, đèn xe đã làm 04/12 (#124)** 🔄 **4.2 tắc đường + va chạm mềm đã làm 04/12 (#125)**, chờ anh thử. 🔄 **4.3 sự cố giao thông (6 sự cố + Đài Giao thông Phố) đã làm 04/12 (#126)**: anh đã xem đủ 6 sự cố 05/12. ✅ **4.4 ngõ cụt xong 05/12 (#127)**, anh đã lái thử. 🔄 **4.5 năng lượng + quán trà đá đã làm 05/12 (#128)**, anh đã thử ngồi quán; nút E dùng chung + sửa luồng sạc xe (#129, #130), anh đã thử sạc. ✅ **4.6 phòng trọ + tiền trọ + ngủ xong 06/12 (#131)**, anh đã thử. 🔄 **4.7 độ bền, thủng xăm, vá xe, tiệm sửa xe, mua xe cũ đã làm 07/12 (#132)**, sửa đâm ô tô NPC + thợ vá lưu động chạy tới thật (#133), chờ anh thử. 🔄 **4.8 cửa hàng đồ shipper đã làm 07/12 (#134)**, chờ anh thử. 🔄 **4.9 bằng lái A1 đã làm 08/12 (#136)**, đã tự thử trong Studio, chờ anh thử. 🔄 **4.10 phần 1 (đội tuần tra, chốt tạm, kiểm tra mũ + bằng, phạt tiền) đã làm 11/12 (#138)**, đã tự thử trong Studio, chờ anh thử. 🔄 **4.10 phần 2 (lỗi khi đang chạy, máy bắn tốc độ, mưa / đêm, 🚨 bản đồ nhỏ) đã cài từ gói của anh 11/12 (#139)**, nối đèn thật, đã tự thử phần chính, chờ anh xác nhận các con số mới và thử. ✅ **5.1 nhân vật & câu thoại xong 11/12 (#140).** 🔄 **5.2 "Ngày đầu đi ship" đã cài 13/12 (#142)**, D1–D7 chốt 14/12, chờ anh thử. 🔄 **5.3 nhiệm vụ + Hộp Quà Chăm Chỉ + Sổ tay đã cài 14/12 (#143)**, D1–D10 chốt 14/12, chờ anh thử. 🔄 **5.5 mô hình hàng 3D + icon 40 món đã cài 14/12 (#144)**, chờ anh thử + chốt D1–D9.
