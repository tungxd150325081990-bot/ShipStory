# TÍNH NĂNG: CỬA HÀNG ĐẶC BIỆT & TÚI MÙ ROBUX (✅ chốt một phần 20/11, chưa viết code)

> Tài liệu này đi kèm "LỘ TRÌNH SHIPSTORY v2.md" (mục C giai đoạn 7, mục D7) và "TÍNH NĂNG DANH SÁCH XE.md".
> Soạn ngày 20/11/2026 theo yêu cầu của chủ dự án: **giao diện và xe đặc biệt nằm trong túi mù, mở ra được món nào thì nhận món đó, bán bằng Robux**.
>
> ✅ **Chủ dự án đã chốt ngày 20/11:**
> - **"Túi mù" là các ô vật phẩm bí ẩn "?"** trong cửa hàng, **phải mua bằng Robux**. Đây không phải "Hộp Quà Chăm Chỉ" miễn phí.
> - **Giao diện Sinh viên và Giám đốc vỡ nợ được cho vào túi mù.** Hai giao diện này **vẫn mua thẳng được** như cũ, vì Roblox khuyến khích bán trực tiếp.
>
> **Cách hiển thị trong cửa hàng:**
> - Mỗi túi là **1 ô "?"**.
> - Bấm vào ô sẽ hiện **danh sách món có thể ra kèm tỉ lệ** rồi mới cho mua.
> - Mua xong ô mở ra, hiện món nhận được.

---

## 0. ⚠️ Cảnh báo tuân thủ & quyết định cũ bị ảnh hưởng
**Túi mù trả bằng Robux được phép trên Roblox, nhưng bắt buộc phải làm đúng các luật sau.** Làm sai thì game có thể bị gỡ.
1. **Công bố tỉ lệ (%) của từng món** ngay trên màn hình mua, **trước khi** người chơi bấm mua.
2. Dùng **PolicyService** (`ArePaidRandomItemsRestricted`). Ở các nước cấm vật phẩm ngẫu nhiên trả phí, **ẩn túi mù**, chỉ cho **mua thẳng**.
3. **Không cho trao đổi hay bán lại** đồ lấy từ túi mù. Không bán được ở Chợ xe cũ, không cầm đồ được.
4. **Không "trả tiền để thắng":** đồ trong túi mù **chỉ để làm đẹp**. Xe đặc biệt chạy **đúng chỉ số theo cấp xe người chơi đã tự mua** (mục 3).
5. **Không làm giống sòng bạc:** không vòng quay kiểu máy đánh bạc, không âm thanh "jackpot", không đếm ngược ép mua.
6. **Không hiện túi mù / gói Robux** khi người chơi đang gặp khó khăn (quyết định #16).

**Quyết định cũ bị ảnh hưởng:**
- **#20** ("giao diện bán trực tiếp, không túi mù") **đã được đổi theo quyết định #29**:
  - Sinh viên, Giám đốc vỡ nợ và 4 giao diện mới đều **có trong túi mù**.
  - Tất cả **vẫn mua thẳng được**.
- **#5**: túi mù xe mở bằng điểm nhiệm vụ.
  - **Giữ nguyên**, gọi là **"Hộp Quà Chăm Chỉ"**: miễn phí, có ba gác, xe lôi, Hoài Cổ Bạch Bạch, scooter.
  - Túi mù Robux là **túi riêng**, tên **"Túi mù Shipper"**.

---

## 0b. ✅ Tên các bậc độ hiếm (đổi ngày 20/11, quyết định #33)
Bỏ các tên kiểu game nước ngoài (Thường / Hiếm / Sử thi / Huyền thoại). Thay bằng tiếng lóng đời thường, vừa hiện đại vừa hài:

| Bậc | Tên mới | Màu khung ô "?" | Câu hiện khi mở ra | Gồm gì |
| --- | --- | --- | --- | --- |
| 1 | 🟢 **Bình Dân** | Xanh lá | *"Cũng được, đỡ hơn không!"* | Tem xe, còi vui, móc khóa, sticker mũ |
| 2 | 🔵 **Xịn Xò** | Xanh dương | *"Ô, xịn xò phết!"* | Mũ bảo hiểm đặc biệt, áo khoác, khói pô màu, đèn xe màu |
| 3 | 🟣 **Đỉnh Nóc** | Tím | *"Đỉnh nóc rồi! Cả phố phải ngước nhìn!"* | 6 giao diện nhân vật (có Sinh viên, Giám đốc vỡ nợ) |
| 4 | 🟡 **Kịch Trần** | Vàng lấp lánh | *"ĐỈNH NÓC KỊCH TRẦN! Chú Tư cũng phải xin chụp ảnh!"* | 4 xe đặc biệt (Flex Vàng Chóe, Sáng Nhất Phố, Trà Sữa Full Topping, Xích Lô Sang Chảnh) |

- Ghép lại thành câu quen thuộc **"Bình dân → Xịn xò → Đỉnh nóc → Kịch trần"**, người chơi nhìn là biết bậc nào cao hơn.
- Từ ngữ trong sáng, không tục, không ám chỉ cờ bạc (không dùng "nổ hũ", "jackpot", "trúng lớn"), hợp nhãn Mild.

## 0c. ✅ Phân biệt 2 loại hộp (quyết định #35)
| | ❓ **Ô "?" — Túi mù Shipper** | 🎁 **Hộp Quà Chăm Chỉ** |
| --- | --- | --- |
| Trả bằng | **Robux** | **Điểm Chăm Chỉ** (làm nhiệm vụ, miễn phí) |
| Giá | 49 / 229 / 449 R$ | 100 điểm / hộp |
| Bên trong | Phụ kiện Bình Dân / Xịn Xò, 6 giao diện Đỉnh Nóc, 4 xe Kịch Trần | 4 xe nhiệm vụ (ba gác, xe lôi, Hoài Cổ Bạch Bạch, scooter) + tem, còi |
| Xe chạy | Theo cấp xe người chơi đã tự mua | Phải đủ cấp tương đương mới chạy được |
| Hình trong cửa hàng | Ô vuông có dấu **"?"**, khung màu theo bậc | Hộp quà màu đỏ có nơ, nằm trong **tab Nhiệm vụ** (không nằm trong cửa hàng Robux) |

## 1. Tổng quan cửa hàng đặc biệt
| Khu | Bán gì | Cách mua |
| --- | --- | --- |
| **Giao diện** | Sinh viên, Giám đốc vỡ nợ (đã chốt) + 4 giao diện mới + 2 giao diện theo mùa | Mua thẳng bằng Robux, hoặc trúng từ Túi mù Shipper |
| **Xe đặc biệt** | Xe VIP (đã chốt) + 4 xe Kịch Trần mới | Mua thẳng bằng Robux, hoặc trúng từ Túi mù Shipper |
| **Túi mù Shipper** (Robux) | Phụ kiện, giao diện, xe đặc biệt | Robux, **có công bố tỉ lệ** |
| **Hộp Quà Chăm Chỉ** (miễn phí) | Ba gác, xe lôi, Hoài Cổ Bạch Bạch, scooter (đã chốt) | Điểm nhiệm vụ |
| **Gói nâng cấp** | Các gói gộp sẵn (mục 5) | Robux |

---

## 2. Danh sách đồ đặc biệt mới
### 2.1. Giao diện trong túi mù (Đỉnh Nóc): 6 giao diện
Chỉ thay ngoại hình, câu chào và emote. Không tăng chỉ số.

| Giao diện | Ngoại hình | Điểm vui | Mua thẳng |
| --- | --- | --- | --- |
| 🎓 **Sinh viên** (đã có) | Đồng phục tự thiết kế, balo, kính cận | Emote "ôm sách chạy" | 79 R$ (Gamepass, đã chốt) |
| 💼 **Giám đốc vỡ nợ** (đã có) | Vest nhàu, cặp da, kính râm | Emote "gọi điện thoại cục gạch" | 149 R$ (Gamepass, đã chốt) |
| 🥷 **Ninja Chống Nắng** (dùng chung cho cả nam và nữ, không nhắm chế giễu riêng phụ nữ) | Áo chống nắng trùm kín, khẩu trang, găng tay, kính râm | NPC hỏi: "Ai đấy? Shipper hay ninja?"; emote "kéo khẩu trang" | 149 R$ |
| 🦇 **Siêu Nhân Ngày Mưa** (đổi tên 20/11: chữ "áo mưa" có nghĩa lóng nhạy cảm trong tiếng Việt) | Áo mưa cánh dơi bay phấp phới | Trời mưa thì áo phồng to; emote "tạo dáng siêu nhân" | 149 R$ |
| 🎸 **Rocker Phố Cổ** | Áo da, tóc dài, kính đen, vòng tay | Câu chào "Yeah!"; emote "đánh đàn tưởng tượng" | 149 R$ |
| 🎒 **Dân Phượt** | Mũ 3/4, khăn rằn, balo to, áo gió | Emote "chụp ảnh check-in"; câu chuyện vừa đi phượt về hết tiền | 149 R$ |

**Giao diện theo mùa** (chỉ mua thẳng, không có trong túi mù; mỗi năm quay lại theo ngày thật):
| Giao diện | Mùa | Mua thẳng |
| --- | --- | --- |
| 🧧 **Shipper Tết** (áo dài đỏ, khăn vàng) | Tết | 99 R$ |
| 🌕 **Chú Cuội đi ship** (dân gian, không dính bản quyền) | Trung thu | 99 R$ |

### 2.1b. 🆕 Bộ sưu tập "Phố Phường": giao diện **chỉ mua thẳng** (không có trong túi mù)
Các nhân vật đời thường, gần gũi và hài hước với người Việt.
- Chỉ thay ngoại hình, câu chào và emote, **không tăng chỉ số**.
- Không dựa trên người thật hay người nổi tiếng.
- Không dùng đồng phục lực lượng vũ trang hay công an.
- Không dùng nhân vật tôn giáo.

| Giao diện | Ngoại hình | Điểm hài / câu chào / emote | Giá |
| --- | --- | --- | --- |
| 🩳 **Bộ Đồ Bộ Hoa** | Bộ đồ bộ in hoa sặc sỡ, dép tổ ong, kẹp tóc càng cua | Mặc đồ ở nhà đi ship. NPC: "Ra đường mà mặc đồ bộ à?"; emote "phẩy quạt nan" | **79 R$** |
| 🧺 **Cô Hàng Xôi Đầu Ngõ** | Nón lá, áo bà ba, thúng xôi đeo hông | Câu chào: "Xôi đây, xôi nóng đây!"; emote "mời xôi" | **79 R$** |
| 🏃 **Ông Chú Tập Thể Dục Hồ Gươm** | Bộ đồ thể thao cũ, khăn vắt vai, đài cassette nhỏ | 5 giờ sáng đã ra hồ; emote "vươn vai vẫy tay" | **79 R$** |
| 🏍️ **Chú Xe Ôm Đầu Ngõ** | Áo khoác da sờn, mũ cối, tăm trên miệng (không thuốc lá) | Câu chào: "Đi đâu cháu ơi?"; emote "vẫy khách" | **99 R$** |
| 🧰 **Thợ Sửa Xe Vỉa Hè** | Quần áo dính dầu, cờ lê, lốp xe đeo vai | Câu chào: "Vá xăm không?"; emote "bơm lốp" | **99 R$** |
| 💼 **Dân Văn Phòng Đeo Thẻ** | Sơ mi, cà vạt, thẻ nhân viên, cốc cà phê mang đi | Tranh thủ giờ nghỉ trưa chạy ship; emote "nhìn đồng hồ hốt hoảng" | **99 R$** |
| 🛍️ **Bà Nội Trợ Săn Sale** | Áo chống nắng, túi chợ to, điện thoại kẹp tai | Câu chào: "Có mã giảm giá không?"; emote "mặc cả" | **99 R$** |
| 🏋️ **Gymer Vỉa Hè** | Áo ba lỗ, bình nước to, khăn lau mồ hôi | Câu chào: "Hôm nay tập chân!"; emote "khoe cơ bắp" | **99 R$** |
| 🎤 **Ca Sĩ Loa Kẹo Kéo** | Áo hoa lấp lánh, mic không dây, loa kéo mini | Câu chào: "Một bài nữa thôi!"; emote "cầm mic hát" | **149 R$** |
| 🖌️ **Ông Đồ Ngày Tết** *(theo mùa Tết)* | Áo dài the, khăn xếp, bút lông, giấy đỏ | Emote "viết chữ thư pháp" (chữ Phúc, Lộc, Thọ) | **99 R$** |
| 🌧️ **Shipper Mưa Phùn** | Áo nilon đi mưa mỏng màu xanh, ủng nhựa | Áo mưa phồng như bóng bay khi chạy nhanh | **79 R$** |
| 🧑‍🎓 **Tân Sinh Viên Lạc Đường** | Balo to, bản đồ giấy, áo đồng phục tự thiết kế | Câu chào: "Anh ơi ký túc xá ở đâu ạ?"; emote "xoay bản đồ" | **79 R$** |

**Gói gộp (mua thẳng):**
| Gói | Nội dung | Giá | Mua lẻ |
| --- | --- | --- | --- |
| 🏘️ **Combo Đầu Ngõ** | Đồ Bộ Hoa + Cô Hàng Xôi + Chú Xe Ôm + Thợ Sửa Xe | **279 R$** | 356 R$ |
| 🏙️ **Combo Phố Phường** | Cả 12 giao diện của bộ sưu tập | **899 R$** | 1.138 R$ |

**Đã cân nhắc và KHÔNG làm:**
| Ý tưởng | Lý do |
| --- | --- |
| Chú bộ đội, công an | Đồng phục lực lượng vũ trang / công an thật |
| Táo Quân | Gắn với chương trình truyền hình có bản quyền |
| Thần Tài, ông Địa, sư thầy | Nhân vật tôn giáo / tín ngưỡng |
| Fan bóng đá đi bão cầm cờ | Dính quốc kỳ và đội bóng thật |
| Học sinh trốn học | Khuyến khích hành vi xấu cho trẻ em |
| Nhân vật nhại người nổi tiếng hay YouTuber | Người thật, quyền hình ảnh |
| Ông chú cầm điếu cày / cốc bia | Thuốc lá, rượu bia |

### 2.2. Xe đặc biệt mới (Kịch Trần)
| Xe | Ngoại hình | Hiệu ứng (chỉ để làm đẹp) | Mua thẳng |
| --- | --- | --- | --- |
| 🐉 **Flex Vàng Chóe** | Thân xe vảy rồng vàng, đèn mắt rồng | Khói pô vàng lấp lánh | 499 R$ |
| 💡 **Sáng Nhất Phố** | Xe điện viền đèn LED đổi màu, đèn pha hình mặt cười | Ban đêm sáng rực cả đoạn đường, NPC đứng lại quay phim | 499 R$ |
| 🧋 **Trà Sữa Full Topping** | Sơn màu trà sữa, tem trân châu, thạch, kem cheese | Khói pô ra **bong bóng trân châu**; còi kêu tiếng "sụp sụp" như hút trà sữa | 499 R$ |
| 🛺 **Xích Lô Sang Chảnh** | Xích lô sơn vàng, mui đỏ | Chuông leng keng | 499 R$ |

*✅ Xe VIP (Gamepass 399 R$) **cũng chạy theo cấp** như mọi xe đặc biệt (chốt 20/11, quyết định #32).*

### 2.2b. 🆕 Bộ sơn hiếm (chốt 20/11, quyết định #37)
Sơn **dùng được cho mọi xe người chơi đang có**, kể cả xe mua bằng tiền game. Chỉ để làm đẹp.

| Sơn | Hiệu ứng | Cách có |
| --- | --- | --- |
| 🌈 **Cầu Vồng Sau Mưa** | Thân xe đổi màu cầu vồng chậm rãi; khi trời mưa thì sáng hơn | Ô "?" (bậc Đỉnh Nóc) **hoặc mua thẳng 149 R$** |
| 🌌 **Dải Ngân Hà** | Nền xanh tím có sao lấp lánh, ban đêm nhìn rõ hơn | Ô "?" hoặc mua thẳng 149 R$ |
| 🏺 **Gốm Bát Tràng** | Men trắng, hoa văn xanh lam kiểu gốm | Ô "?" hoặc mua thẳng 149 R$ |
| ✨ **Kim Tuyến Lấp Lánh** | Phủ kim tuyến, đi dưới đèn đường lóe sáng | Ô "?" hoặc mua thẳng 149 R$ |

- Sơn hiếm **vẫn mua thẳng được**, giữ đúng nguyên tắc *mọi món trong ô "?" đều mua thẳng được* (#29).
- Ô "?" chỉ hấp dẫn hơn ở chỗ mỗi lần mở có cơ hội ra sơn, kèm các món khác.

### 2.2c. 🆕 Xe theo mùa (chốt 20/11, quyết định #37)
Mỗi mùa có 1 xe mới, **theo ngày thật** (cùng lịch với món hàng theo mùa). Xe chạy theo cấp như mọi xe Robux.

| Mùa | Xe | Ngoại hình & hiệu ứng | Cách có |
| --- | --- | --- | --- |
| 🧧 Tết | **Lộc Phát Đầy Xe** | Chở cành đào và cây quất mini; khói pô ra hoa giấy đỏ vàng | Ô "?" bậc Kịch Trần **hoặc mua thẳng 499 R$** |
| 🍉 Hè | **Dưa Hấu Mát Rượi** | Sơn vỏ dưa hấu; khói pô ra hơi mát; còi kêu "rột rột" như cắn dưa | Ô "?" hoặc mua thẳng 499 R$ |
| 🏮 Trung thu | **Rước Đèn Ông Sao** | Gắn đèn lồng ông sao; xe chạy phát tiếng trống "tùng tùng" vui tai | Ô "?" hoặc mua thẳng 499 R$ |
| ❄️ Đông | **Chăn Bông Di Động** | Xe quấn len đan, yên lót bông; khói pô ra hơi ấm | Ô "?" hoặc mua thẳng 499 R$ |

- Trong mùa, xe theo mùa được **thêm vào ô "?"** (bậc Kịch Trần). Bảng tỉ lệ **tự cập nhật** và hiện rõ trước khi mua.
- Hết mùa thì xe tạm ẩn, **năm sau quay lại**. Người đã có xe thì giữ mãi.
- **Không** có đếm ngược ép mua, không có câu kiểu "sắp hết, mua ngay!" Chỉ ghi nhẹ "Có trong mùa Tết".

### 2.2d. 🆕 Biển số đẹp (chốt 20/11, quyết định #47): **chỉ mua thẳng**, không có trong ô "?"
- **Kiểu biển:** nền trắng chữ đen, dáng biển xe máy Hà Nội, ví dụ **`29-SP 888.88`**.
  - Ký hiệu **"SP"** (Ship Phố) cố định cho mọi biển, để không trùng biển thật ngoài đời.
  - **Không có biển xanh** (cơ quan nhà nước) hay **biển đỏ** (quân đội).

| Loại | Ví dụ | Cách có | Giá |
| --- | --- | --- | --- |
| Biển thường | 29-SP 472.15 | Tự có khi mua xe | Miễn phí |
| Tự chọn số thường | Số bất kỳ không thuộc nhóm đẹp | **Tiền game** | 200.000đ |
| Lặp, gánh | 686.86 · 123.12 | Robux | **49 R$** |
| Sảnh tiến | 123.45 · 567.89 | Robux | **99 R$** |
| Tứ quý | 288.88 · 199.99 | Robux | **149 R$** |
| Ngũ quý | 888.88 · 999.99 | Robux | **199 R$** |
| Khung biển | Gỗ, Kim tuyến, Neon phát sáng | Robux | **49 R$ / khung** |
| Combo | Ngũ quý + khung Neon | Robux | **229 R$** |

**Quy tắc:**
- **Chỉ mua thẳng, chọn đúng số mình muốn.** Không bán ngẫu nhiên, không cho vào ô "?", không đấu giá.
- **Không độc quyền:** nhiều người được dùng cùng một biển. Không có "số hiếm" bị đẩy giá, không có nhu cầu mua bán biển giữa người chơi.
- **Biển gắn với người chơi, không gắn với xe:**
  - Đổi xe thì biển đi theo.
  - Bán xe cũ hay cầm giấy tờ cũng không mất biển.
  - Biển không bán lại, không cầm được.
- **Chỉ làm đẹp:** không tăng chỉ số, không ảnh hưởng khi CSGT kiểm tra.
- **Tên nhóm số trung tính:** lặp, gánh, sảnh, tứ quý, ngũ quý. Không dùng "thần tài", "phong thủy", "lộc phát" (tránh mê tín).
- **Chỉ nhập số, không gõ chữ tự do.**
  - Server chặn các dãy số nhạy cảm (ví dụ ký hiệu thù ghét trên mạng).
  - Không gợi ý nhập năm sinh hay ngày sinh.
- **Không hiện gói biển số** khi người chơi đang gặp khó khăn.
- **Cách mua:** Gara → **"Đăng ký biển"**.
  - Gõ 5 số, game hiện ngay nhóm số và giá, xem trước biển trên xe rồi mới mua.
  - **Server tự xếp nhóm số và giá**, không tin số tiền client gửi.

### 2.3. Phụ kiện trong túi mù
| Độ hiếm | Số món | Ví dụ |
| --- | --- | --- |
| 🟢 **Bình Dân** | 12 | Tem xe (hoa sen, hoa đào, mèo, "Ship có tâm"…), còi vui (tiếng gà gáy, tiếng "bíp bíp"), móc khóa, sticker mũ bảo hiểm |
| 🔵 **Xịn Xò** | 8 | Mũ bảo hiểm đặc biệt (tai mèo, sừng trâu), áo khoác shipper màu, khung điện thoại, khói pô màu, đèn xe màu |

*❌ Đã bỏ tem quốc kỳ (20/11). Không dùng quốc kỳ, quốc huy hay biểu tượng quốc gia làm đồ trang trí.*

---

## 3. ✅ Quy tắc "Xe đặc biệt chạy theo cấp" (chống trả tiền để thắng; đã chốt 20/11, áp dụng cho cả Xe VIP)
- Xe đặc biệt **không có chỉ số riêng**. Nó **tự lấy chỉ số của xe gốc thuộc cấp cao nhất mà người chơi đã tự mua bằng tiền game**.
  - Ví dụ: người chơi mới có xe số → Flex Vàng Chóe chạy như Lì Đòn (50 km/h, chở tạp hóa).
  - Lên PKL → Flex Vàng Chóe chạy như Ngầu Lòi.
- **Chưa có xe máy** (mới có xe đạp) thì xe đặc biệt chạy như xe đạp Chiến Mã Của Bố (29 km/h). Hiệu ứng vẫn đẹp, vẫn vui.
- **Bằng lái vẫn bắt buộc** theo cấp (cấp 2–4: A1, PKL: A).
- **Loại hàng mở khóa theo cấp**, không theo xe đặc biệt.
- Không bán ở Chợ xe cũ, không cầm đồ được, CSGT kiểm tra như xe thường.
- Kết quả: **mua bằng Robux chỉ để đẹp, không nhanh hơn, không mở khóa sớm.**

---

## 4. Túi mù Shipper (Robux)
### 4.1. Giá
| Gói | Giá | Ghi chú |
| --- | --- | --- |
| 1 túi | **49 R$** | |
| 5 túi | **229 R$** | Rẻ hơn khoảng 7% |
| 10 túi | **449 R$** | Rẻ hơn khoảng 8%, **chắc chắn có ít nhất 1 món Đỉnh Nóc trở lên** |

### 4.2. Tỉ lệ (công bố công khai trong game)
| Độ hiếm | Tỉ lệ cả nhóm | Số món | Tỉ lệ mỗi món |
| --- | --- | --- | --- |
| 🟢 Bình Dân | **60%** | 12 | 5% |
| 🔵 Xịn Xò | **27%** | 8 | 3,375% |
| 🟣 Đỉnh Nóc (6 giao diện + 4 sơn hiếm) | **11%** | 10 | 1,1% |
| 🟡 Kịch Trần (4 xe; trong mùa thêm 1 xe theo mùa) | **2%** | 4 (trong mùa: 5) | 0,5% (trong mùa: 0,4%) |
| **Tổng** | **100%** | 34 (trong mùa: 35) | |

*Cập nhật 20/11 (#37): Bình Dân giảm từ 62% xuống 60%, Đỉnh Nóc tăng từ 9% lên 11% để thêm 4 sơn hiếm. Bảng tỉ lệ trong game luôn hiện **đúng con số lúc mua**, gồm cả khi có xe theo mùa và khi người chơi đã có sẵn một số món (vì không ra trùng).*

### 4.3. Luật bảo vệ người mua (minh bạch, không ép)
- **Không bao giờ trùng:**
  - Món đã có thì **không ra lại**.
  - Nhóm nào đã có đủ thì phần tỉ lệ của nhóm đó **chia sang các nhóm còn lại**.
  - Tỉ lệ hiển thị **tự cập nhật theo đồ người chơi đang có**.
- **Đảm bảo:**
  - Cứ **10 túi** chắc chắn có ít nhất **1 Đỉnh Nóc trở lên**.
  - Cứ **40 túi** chắc chắn có **1 Kịch Trần**.
  - Bộ đếm hiện rõ trên màn hình, ví dụ "Còn 7 túi nữa chắc chắn có Đỉnh Nóc".
- **Mọi món đều mua thẳng được:** giao diện 149 R$, xe 499 R$. Ai muốn chắc chắn thì mua thẳng, không cần thử vận may.
- **Không giới hạn thời gian.** Không có chữ "sắp hết", không đếm ngược ép mua.
- Hoạt ảnh mở túi đơn giản: túi giao hàng mở ra, món đồ hiện lên. Không có vòng quay.
- **Giới hạn mua: tối đa 10 túi / ngày** để tránh tiêu quá tay.
- Người chơi ở nước bị hạn chế (PolicyService) **không thấy túi mù**, chỉ thấy mua thẳng.

### 4.4. Tính toán tham khảo
| Trường hợp | Chi phí |
| --- | --- |
| Mua đủ 34 món bằng túi (không trùng) | 34 túi ≈ **1.550 R$** |
| Mua thẳng 6 giao diện + 4 xe + 4 sơn | 79 + 149 + 4 × 149 + 4 × 499 + 4 × 149 = **3.416 R$** |
| Tệ nhất để có 1 xe Kịch Trần | 40 túi ≈ **1.800 R$**, nhưng được thêm khoảng 39 món khác |
| Muốn đúng 1 xe cụ thể | **Mua thẳng 499 R$** (rẻ và chắc chắn hơn) |

→ Túi mù hợp với người **thích sưu tập nhiều món**. Mua thẳng hợp với người **muốn đúng một món**. Không ai bị ép phải mở túi.

---

## 5. Gói nâng cấp (Robux, mua thẳng)
| Gói | Nội dung | Giá | Ghi chú |
| --- | --- | --- | --- |
| 🎁 **Gói Khởi Nghiệp** (mua 1 lần) | 1 giao diện Đỉnh Nóc tự chọn + mũ bảo hiểm tai mèo + 3 Túi mù Shipper | **199 R$** | Mua lẻ khoảng 297 R$ |
| 🏍️ **Gói Xế Xịn** | 1 xe Kịch Trần tự chọn + khói pô màu + đèn xe màu | **599 R$** | Mua lẻ khoảng 650 R$ |
| 👕 **Gói Tủ Đồ** | Cả 6 giao diện Đỉnh Nóc (gồm Sinh viên và Giám đốc vỡ nợ) | **549 R$** | Mua lẻ 824 R$ |
| 🌟 **Gói Đại Gia Phố Cổ** | Cả 4 xe Kịch Trần + 6 giao diện Đỉnh Nóc | **2.199 R$** | Mua lẻ 2.820 R$ |
| Gói theo mùa: **Combo Tết / Combo Trung thu** | Giao diện mùa + tem mùa + 2 túi mù | **149 R$** | Chỉ bán trong mùa, năm sau quay lại |

- Gói **chỉ có đồ làm đẹp và túi mù**, **không có tiền game**. Gói tiền mặt Developer Product đã chốt vẫn bán riêng như cũ.
- Đã có món nào trong gói thì gói **tự giảm giá** tương ứng, hoặc cho đổi món khác cùng độ hiếm.

---

## 6. Bảng giá Robux tổng hợp (cũ + mới)
| Vật phẩm | Loại | Giá |
| --- | --- | --- |
| Giao diện Sinh viên / Giám đốc vỡ nợ / Combo | Gamepass (đã chốt) | 79 / 149 / 199 R$ |
| 4 giao diện Đỉnh Nóc mới | Mua thẳng | 149 R$ / cái |
| 2 giao diện theo mùa | Mua thẳng | 99 R$ / cái |
| 4 xe Kịch Trần mới | Mua thẳng | 499 R$ / cái |
| Xe VIP | Gamepass (đã chốt) | 399 R$ |
| Túi mù Shipper | Developer Product | 49 / 229 / 449 R$ |
| Gói nâng cấp | Developer Product / Gamepass | 149 – 1.999 R$ |
| ~~Bình xăng lớn / Túi giữ nhiệt / x2 tiền công~~ | ❌ **Đã bỏ 20/11** (vì là trả tiền để thắng) | — |
| Bộ sưu tập Phố Phường (12 giao diện) / Combo Đầu Ngõ / Combo Phố Phường | Mua thẳng | 79–149 / 279 / 899 R$ |
| Biển số đẹp (lặp / sảnh / tứ quý / ngũ quý), khung biển, combo | Mua thẳng | 49 / 99 / 149 / 199 R$; khung 49 R$; combo 229 R$ |

---

## 7. Kỹ thuật & chống hack
- **Server bốc túi mù:**
  - Bốc bằng `Random.new()` ở server.
  - Có tính luật không trùng và bộ đếm đảm bảo.
  - Client chỉ hiển thị kết quả.
- **ProcessReceipt:**
  - Mỗi giao dịch có **mã riêng**, ghi vào dữ liệu người chơi **trước khi** trả kết quả `PurchaseGranted`.
  - Không bao giờ bốc 2 lần cho 1 giao dịch.
  - Mất mạng giữa chừng thì lần vào sau nhận đúng món đã bốc.
- **Lưu đồ đã sở hữu** và **bộ đếm đảm bảo** trong Profile (ProfileStore).
- **PolicyService** kiểm tra ở server lúc người chơi vào game. Bị hạn chế thì server **từ chối** mọi yêu cầu mua túi mù, kể cả khi client cố gửi.
- **Log giao dịch** gồm: người chơi, món bốc được, tỉ lệ lúc đó, bộ đếm.

---

## 7b. Rà soát tuân thủ Roblox & Việt Nam (20/11, quyết định #30)
| Nội dung | Vấn đề | Đã xử lý |
| --- | --- | --- |
| Tem xe "cờ đỏ sao vàng" | Biểu tượng quốc gia, nhạy cảm ở Việt Nam | ❌ Bỏ, thay bằng tem hoa đào |
| "Siêu Nhân Áo Mưa" | "Áo mưa" có nghĩa lóng nhạy cảm trong tiếng Việt | 🔁 Đổi tên thành "Siêu Nhân Ngày Mưa" |
| Bộ đếm bảo hiểm (10 / 40 túi) | Roblox xếp cơ chế "pity" vào nhóm vật phẩm ngẫu nhiên | ✅ **Bắt buộc công bố cùng bảng tỉ lệ** |
| Túi mù | Nghị định 147/2024: cấm mua bán vật phẩm ảo giữa người chơi, cấm quy đổi ra tiền thật | ✅ Đã có sẵn: cấm trao đổi, không quy đổi |
| Ninja Chống Nắng | Dễ bị hiểu là chế giễu phụ nữ | 🔁 Làm giao diện dùng chung nam nữ |

## 8. Đã chốt & còn chờ chốt
1. ✅ Túi mù là các **ô bí ẩn "?" mua bằng Robux**. **Sinh viên** và **Giám đốc vỡ nợ** có trong túi mù và vẫn mua thẳng được (20/11).
2. ✅ **Chốt 20/11:** Xe VIP và mọi xe mở từ ô "?" đều **chạy theo cấp**. Người chơi vẫn phải tự lên cấp dần bằng tiền trong game. *(Câu hỏi gốc:)* Đồng ý luật **"xe đặc biệt chạy theo cấp"** và áp dụng luôn cho **Xe VIP**?
3. ⏳ Giá **túi 49 R$**, **giao diện 149 R$**, **xe 499 R$**, các gói 149–2.199 R$ ổn chưa?
4. ⏳ Tỉ lệ **60 / 27 / 11 / 2%**, đảm bảo **10 túi có Đỉnh Nóc**, **40 túi có Kịch Trần**, giới hạn **10 túi / ngày**: ổn chưa?
5. ⏳ Tên 4 giao diện và 4 xe mới: có muốn đổi hay thêm không?
