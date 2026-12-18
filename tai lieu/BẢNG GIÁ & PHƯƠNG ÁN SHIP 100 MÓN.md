# BẢNG GIÁ & PHƯƠNG ÁN SHIP 100 MÓN HÀNG (✅ đã chốt 20/11, chưa viết code)

> Đi kèm với "TÍNH NĂNG 100 MÓN HÀNG SHIP.md" (danh sách món, đặc tính, độ hiếm, món theo mùa) và "LỘ TRÌNH SHIPSTORY v2.md" mục D5 (công thức tiền công).
> **Không đổi công thức đã chốt.** Tiền công trong bảng này được tính thẳng từ công thức. Soạn ngày 20/11/2026.

---

## 1. Thống kê nhanh 100 món
| Loại hàng | Số món | Hệ số | Xe tối thiểu | Dải quãng đường thường gặp | Tiền công tham khảo / đơn | Giá trị hàng |
| --- | --- | --- | --- | --- | --- | --- |
| 🍜 Đồ ăn & đồ uống | 30 | ×1,0 | Xe đạp | Gần – Trung bình (vài món Xa) | **12.000 – 33.000đ** | 3.000đ – 400.000đ |
| 📦 Tạp hóa & cồng kềnh | 25 | ×1,4 | Xe số | Trung bình – Xa | **27.000 – 46.000đ** | 20.000đ – 800.000đ |
| 📱 Hàng giá trị | 18 | ×1,8 | Xe ga tầm trung | Xa – Liên khu | **59.000 – 103.000đ** | 0đ – 25 triệu |
| 💎 Hàng cao cấp | 14 | ×2,6 | Xe ga cao cấp | Xa – Liên khu | **86.000 – 149.000đ** | 2,5 – 50 triệu |
| ⚡ Hỏa tốc | 13 | ×3,8 | PKL | Liên khu | **218.000 – 253.000đ** | 0đ – 600.000đ |
| **Tổng** | **100** | | | | | |

- Có **33 món hài hoặc gây tranh cãi**, **14 món theo mùa hoặc theo giờ**, **6 món hàng sống**.
- Tiền công trong bảng tính theo **khung giờ bình thường, giao đúng giờ, đơn đã thanh toán**. Chưa cộng cao điểm, COD, đặc tính, cầu thang và tiền bo (xem mục 4).
- Các dải quãng đường: Gần 0,14 km · Trung bình 0,36 km · Xa 0,70 km · Liên khu 1,26 km. Riêng món #98 tính ở 1,5 km.
- **Giá trị hàng** là tiền thu hộ hiện trên đơn COD. Server chuyển số tiền này **thẳng cho quán**, không đi qua ví người chơi. Nó **không ảnh hưởng tiền công**, chỉ để cho thật và cho vui (ví dụ trà đá 3.000đ mà phí ship 32.900đ).

---

## 2. Phương án ship chung (một đơn diễn ra thế nào)
1. **Nhận đơn trên điện thoại.** Thẻ đơn hiện:
   - món hàng và đặc tính;
   - 💳 đã thanh toán / 💵 thu hộ;
   - sao của khách, quãng đường (km), tiền công;
   - thời gian cho phép, xăng ước tính, cảnh báo tắc đường;
   - ghi chú hài của khách.
2. **Chạy tới nơi lấy hàng.** Là một trong khoảng 35 loại điểm lấy hàng: quán ăn, tạp hóa, chợ, cửa hàng điện máy, tiệm bánh, tiệm cá cảnh, nhà khách (với đơn hỏa tốc "đồ để quên")… Nhân vật **cầm túi / thùng hàng** và mô hình hàng **gắn lên xe**.
3. **Chở hàng.**
   - Hàng 💥 dễ vỡ, 💧 dễ đổ, 🐔 hàng sống có **3 vạch an toàn**.
   - Hàng 📦 cồng kềnh và ⚖️ nặng làm xe chậm hoặc tốn xăng hơn.
   - Hàng 👃 có mùi không được đi thang máy chung cư.
   - Hàng 🔥 nóng / 🧊 lạnh phải giao đúng giờ.
4. **Tới nơi giao.** Các kiểu điểm giao:
   - **nhà ống**: giao ở cửa;
   - **nhà tập thể**: leo cầu thang, có phụ phí;
   - **chung cư**: có thang máy, trừ hàng có mùi;
   - **văn phòng / cổng trường / rạp / hội trường**: giao ở sảnh;
   - **biệt thự**: giao cho khách VIP.
5. **Giao hàng.** Với đơn COD, server quyết định có bị bom hàng hay không ("TÍNH NĂNG BOM HÀNG.md").
6. **Nhận tiền.** Bảng chi tiết hiện: phí cơ bản, quãng đường, từng hệ số, thưởng/phạt, tiền bo.

### Cách tạo đơn (server)
- Mỗi món có **nơi lấy hàng** và **kiểu nơi giao** cố định. Server chọn cặp quán – nhà khách thật trên bản đồ sao cho khớp **dải quãng đường** của món đó.
- Chỉ hiện món phù hợp với **cấp xe**, **khung giờ** (ví dụ xôi chỉ có buổi sáng, mì tôm 2 giờ sáng chỉ có ban đêm) và **mùa theo ngày thật**.
- Danh sách đơn **riêng cho từng người chơi**, khoảng 4–6 đơn, ưu tiên quán gần người chơi.
- **Thanh toán:**
  - 💳💵 nghĩa là món có thể ra đơn COD hoặc đơn đã trả trước.
  - 💳 nghĩa là luôn trả trước, không bao giờ bị bom. Gồm đồ để quên, đồ sửa xong, hàng 0đ, hàng sống quý.

---

## 3. BẢNG GIÁ & PHƯƠNG ÁN SHIP TỪNG MÓN

### A. ĐỒ ĂN & ĐỒ UỐNG — ×1,0 · từ xe đạp · 30 món
| # | Món | Lấy hàng ở | Giao tới | Dải quãng đường | Tiền công tham khảo | Giá trị hàng | Thanh toán | Ghi chú ship |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 🍜 Phở bò tái chín | Quán phở | Nhà ống / văn phòng | Gần–TB | **12.000đ – 19.000đ** | 60.000đ | 💳💵 | Nước dùng để riêng; tránh ổ gà |
| 2 | 🥖 Bánh mì pate trứng | Tiệm bánh mì | Nhà ống / cổng trường | Gần–TB | **12.000đ – 19.000đ** | 25.000đ | 💳💵 | Giao sáng 05:00–10:00 nhiều nhất |
| 3 | 🍚 Xôi xéo hành phi | Hàng xôi | Nhà ống / văn phòng | Gần–TB | **12.000đ – 19.000đ** | 20.000đ | 💳💵 | Chỉ có buổi sáng |
| 4 | 🍲 Bún riêu cua | Quán bún | Nhà tập thể | Gần–TB | **12.000đ – 19.000đ** | 40.000đ | 💳💵 | Dễ đổ, đi chậm qua ổ gà |
| 5 | 🥢 Bún chả que tre | Quán bún chả | Văn phòng | Gần–TB | **12.000đ – 19.000đ** | 50.000đ | 💳💵 | Đơn cao điểm trưa |
| 6 | 🍢 Bún đậu mắm tôm | Quán bún đậu | Chung cư (đi thang bộ) | Gần–TB | **12.000đ – 19.000đ** | 55.000đ | 💳💵 | Có mùi: chung cư không cho đi thang máy |
| 7 | 🍳 Cơm rang dưa bò | Quán cơm rang | Phòng trọ | Gần–TB | **12.000đ – 19.000đ** | 45.000đ | 💳💵 | Đơn buổi tối |
| 8 | 🥟 Bánh cuốn nóng | Quán bánh cuốn | Nhà ống | Gần–TB | **12.000đ – 19.000đ** | 35.000đ | 💳💵 | Chỉ có buổi sáng |
| 9 | 🥚 Trứng vịt lộn 10 quả | Hàng trứng vỉa hè | Phòng trọ | Gần–TB | **12.000đ – 19.000đ** | 50.000đ | 💳💵 | Dễ vỡ: tránh phanh gấp |
| 10 | 🍠 Khoai lang nướng | Xe hàng rong | Nhà ống | Gần–TB | **12.000đ – 19.000đ** | 15.000đ | 💳💵 | Mùa đông |
| 11 | 🌽 Ngô nướng | Xe hàng rong | Nhà ống | Gần–TB | **12.000đ – 19.000đ** | 20.000đ | 💳💵 | Mùa đông, buổi tối |
| 12 | 🧋 Trà sữa 100% đường | Quán trà sữa Dừa Xanh | Văn phòng / cổng trường | Gần–TB | **12.000đ – 19.000đ** | 45.000đ | 💳💵 | Dễ đổ |
| 13 | ☕ Cà phê trứng | Quán cà phê phố cổ | Văn phòng | Gần–TB | **12.000đ – 19.000đ** | 35.000đ | 💳💵 | Nóng + dễ đổ |
| 14 | ☕ Cà phê muối | Cà phê Cao Nguyên | Văn phòng | Gần–TB | **12.000đ – 19.000đ** | 30.000đ | 💳💵 | Dễ đổ |
| 15 | 🧊 1 cốc trà đá ship 1 km | Quán trà đá | Nhà ống | Xa | **32.900đ** | 3.000đ | 💳 | Đơn hài: tiền ship gấp 10 lần tiền trà (cần xe số) |
| 16 | 🍦 Kem que phố cổ (10 que) | Hàng kem phố cổ | Nhà ống / công viên | Gần–TB | **12.000đ – 19.000đ** | 80.000đ | 💳💵 | Giao trễ là kem tan |
| 17 | 🍧 Chè thập cẩm | Quán chè | Phòng trọ | Gần–TB | **12.000đ – 19.000đ** | 30.000đ | 💳💵 | Lạnh + dễ đổ |
| 18 | 🥭 Hoa quả dầm | Quán chè | Văn phòng | Gần–TB | **12.000đ – 19.000đ** | 35.000đ | 💳💵 | Giao trễ là tan |
| 19 | 🍕 Pizza dứa | Tiệm pizza | Phòng trọ | Gần–TB | **12.000đ – 19.000đ** | 120.000đ | 💳💵 | Đơn tranh cãi |
| 20 | 🍗 Gà rán 1 xô | Tiệm gà rán | Phòng trọ / ký túc xá | Gần–TB | **12.000đ – 19.000đ** | 150.000đ | 💳💵 | Nóng |
| 21 | 🐌 Ốc luộc + nước chấm | Quán ốc vỉa hè | Nhà tập thể | Gần–TB | **12.000đ – 19.000đ** | 70.000đ | 💳💵 | Đơn buổi tối, dễ đổ |
| 22 | 🍲 Nồi lẩu riêu cua bắp bò | Quán lẩu | Nhà ống (cả nhà ăn) | TB–Xa | **19.000đ – 32.900đ** | 250.000đ | 💳💵 | Nóng + dễ đổ; đi xa thì cần xe số |
| 23 | 🎂 Bánh sinh nhật 2 tầng | Tiệm bánh Mũ Nâu | Nhà ống | TB–Xa | **19.000đ – 32.900đ** | 300.000đ | 💳💵 | Dễ vỡ: phanh nhẹ |
| 24 | 🥮 Hộp bánh trung thu 4 cái | Tiệm bánh | Nhà ông bà | TB–Xa | **19.000đ – 32.900đ** | 400.000đ | 💳💵 | Mùa Trung thu |
| 25 | 🍙 Bánh chưng | Hàng bánh chưng | Nhà ống | TB–Xa | **19.000đ – 32.900đ** | 120.000đ | 💳💵 | Mùa Tết, nặng |
| 26 | 🥗 Salad kèm 1 xô gà rán | Tiệm gà rán | Phòng gym | Gần–TB | **12.000đ – 19.000đ** | 180.000đ | 💳💵 | Đơn hài |
| 27 | 🍜 Mì tôm trứng 2 giờ sáng | Quán đêm | Ký túc xá | Gần | **12.000đ** | 20.000đ | 💳💵 | Chỉ có 23:00–05:00 |
| 28 | 🍩 Bánh rán, bánh gối | Hàng bánh vỉa hè | Nhà ống | Gần–TB | **12.000đ – 19.000đ** | 30.000đ | 💳💵 | Nóng |
| 29 | 🥢 Nem rán | Quán bún nem | Văn phòng | Gần–TB | **12.000đ – 19.000đ** | 60.000đ | 💳💵 | Đơn tranh cãi |
| 30 | 🥖 Bánh mì không rau mùi | Bánh mì Phố Cổ | Văn phòng | Gần–TB | **12.000đ – 19.000đ** | 25.000đ | 💳💵 | Đơn tranh cãi |

### B. TẠP HÓA & HÀNG CỒNG KỀNH — ×1,4 · từ xe số · 25 món
| # | Món | Lấy hàng ở | Giao tới | Dải quãng đường | Tiền công tham khảo | Giá trị hàng | Thanh toán | Ghi chú ship |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 31 | 🧻 Giấy vệ sinh 1 lốc | Tạp hóa | Nhà ống | TB | **26.600đ** | 90.000đ | 💳💵 | Cồng kềnh; khách nhắn giục liên tục |
| 32 | 💧 Bình nước 20 lít | Đại lý nước | Nhà tập thể tầng 5 | TB–Xa | **26.600đ – 46.000đ** | 60.000đ | 💳💵 | Nặng: phụ phí cầu thang ×2 |
| 33 | 🛢️ Bình gas nấu bếp | Đại lý gas | Nhà ống | TB–Xa | **26.600đ – 46.000đ** | 450.000đ | 💳💵 | Nặng |
| 34 | 🌾 Bao gạo 25 kg | Đại lý gạo | Nhà tập thể | TB–Xa | **26.600đ – 46.000đ** | 400.000đ | 💳💵 | Nặng: phụ phí cầu thang ×2 |
| 35 | 🥚 Khay 30 trứng gà | Chợ | Nhà ống | TB–Xa | **26.600đ – 46.000đ** | 90.000đ | 💳💵 | Dễ vỡ |
| 36 | 🛒 Đi chợ hộ mẹ | Chợ Đồng Xuân | Nhà ống | TB–Xa | **26.600đ – 46.000đ** | 200.000đ | 💳💵 | Dễ đổ |
| 37 | 🐟 Cá rô đồng còn sống | Chợ | Nhà ống | TB–Xa | **26.600đ – 46.000đ** | 120.000đ | 💳💵 | Hàng sống, túi nước |
| 38 | 🐠 Cá vàng trong túi nước | Tiệm cá cảnh | Nhà ống (cho bé) | TB | **26.600đ** | 50.000đ | 💳💵 | Hàng sống |
| 39 | 🐓 Gà trống biết gáy | Chợ | Nhà vườn ven khu | TB–Xa | **26.600đ – 46.000đ** | 300.000đ | 💳 | Hàng sống + cồng kềnh; đơn hiếm |
| 40 | 🪴 Chậu cây lưỡi hổ | Hàng cây cảnh | Văn phòng | TB–Xa | **26.600đ – 46.000đ** | 150.000đ | 💳💵 | Dễ vỡ |
| 41 | 🍊 Cây quất Tết | Chợ hoa Tết | Nhà ống | Xa | **46.000đ** | 800.000đ | 💳💵 | Mùa Tết; cồng kềnh + dễ vỡ |
| 42 | 🌸 Cành đào Tết | Chợ hoa Tết | Nhà ống | Xa | **46.000đ** | 500.000đ | 💳💵 | Mùa Tết |
| 43 | 🍉 Quả dưa hấu | Hàng hoa quả | Nhà tập thể | TB | **26.600đ** | 80.000đ | 💳💵 | Nặng + dễ vỡ |
| 44 | 🍈 Thùng sầu riêng | Hàng hoa quả | Chung cư (đi thang bộ) | Xa | **46.000đ** | 600.000đ | 💳💵 | Có mùi + nặng |
| 45 | 🏮 Đèn ông sao + mặt nạ | Phố đồ chơi Trung thu | Nhà ống | TB | **26.600đ** | 100.000đ | 💳💵 | Mùa Trung thu |
| 46 | 📚 Thùng sách giáo khoa | Nhà sách | Nhà ống | TB–Xa | **26.600đ – 46.000đ** | 350.000đ | 💳💵 | Mùa khai giảng, nặng |
| 47 | 🎒 Vở bài tập con quên | Nhà phụ huynh | Cổng trường | TB | **26.600đ** | 20.000đ | 💳 | Giao trước tiết 2 |
| 48 | 🥤 50 cốc trà chanh văn phòng | Quán trà chanh | Văn phòng | TB–Xa | **26.600đ – 46.000đ** | 500.000đ | 💳💵 | Dễ đổ + cồng kềnh |
| 49 | 🪑 Chồng 10 ghế nhựa đỏ | Cửa hàng đồ nhựa | Quán vỉa hè | TB–Xa | **26.600đ – 46.000đ** | 400.000đ | 💳💵 | Cồng kềnh |
| 50 | 👕 Đồ giặt là trả khách | Tiệm giặt là | Chung cư | TB | **26.600đ** | 100.000đ | 💳 | Không để nhàu |
| 51 | 🌀 Quạt cây | Cửa hàng điện máy | Phòng trọ | TB–Xa | **26.600đ – 46.000đ** | 450.000đ | 💳💵 | Mùa hè, cồng kềnh |
| 52 | 🧹 Chổi + cây lau nhà | Tạp hóa | Nhà ống | TB | **26.600đ** | 150.000đ | 💳💵 | Cồng kềnh |
| 53 | 🍳 Bộ xoong nồi | Cửa hàng gia dụng | Nhà tập thể | TB–Xa | **26.600đ – 46.000đ** | 700.000đ | 💳💵 | Nặng |
| 54 | 🛏️ Chăn bông mùa đông | Cửa hàng chăn ga | Phòng trọ | TB–Xa | **26.600đ – 46.000đ** | 600.000đ | 💳💵 | Mùa đông, cồng kềnh |
| 55 | 🧴 Thùng nước giặt | Tạp hóa | Nhà tập thể | TB | **26.600đ** | 350.000đ | 💳💵 | Nặng |

### C. HÀNG GIÁ TRỊ — ×1,8 · từ xe ga tầm trung · chỉ khách từ 3★ · 18 món
| # | Món | Lấy hàng ở | Giao tới | Dải quãng đường | Tiền công tham khảo | Giá trị hàng | Thanh toán | Ghi chú ship |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 56 | 📱 Điện thoại màn hình gập | Cửa hàng điện thoại | Văn phòng | Xa–Liên khu | **59.200đ – 103.300đ** | 25.000.000đ | 💳💵 | Dễ vỡ; chỉ khách từ 3★ |
| 57 | 🎧 Tai nghe không dây | Cửa hàng điện thoại | Ký túc xá | Xa–Liên khu | **59.200đ – 103.300đ** | 3.000.000đ | 💳💵 |  |
| 58 | ⌨️ Bàn phím cơ | Cửa hàng máy tính | Phòng trọ | Xa–Liên khu | **59.200đ – 103.300đ** | 2.500.000đ | 💳💵 | Dễ vỡ; đơn tranh cãi |
| 59 | 💄 Bộ mỹ phẩm dưỡng da | Shop mỹ phẩm | Chung cư | Xa–Liên khu | **59.200đ – 103.300đ** | 1.500.000đ | 💳💵 | Dễ vỡ |
| 60 | 🎮 Máy chơi game cầm tay | Cửa hàng máy tính | Đầu ngõ | Xa–Liên khu | **59.200đ – 103.300đ** | 8.000.000đ | 💳💵 | Dễ vỡ; đơn hài |
| 61 | ⌚ Đồng hồ thông minh | Cửa hàng điện thoại | Văn phòng | Xa–Liên khu | **59.200đ – 103.300đ** | 5.000.000đ | 💳💵 |  |
| 62 | 📷 Máy ảnh film cũ | Tiệm đồ cũ | Quán cà phê | Xa–Liên khu | **59.200đ – 103.300đ** | 4.000.000đ | 💳💵 | Dễ vỡ |
| 63 | 👟 Giày bản giới hạn | Shop giày | Chung cư | Xa–Liên khu | **59.200đ – 103.300đ** | 6.000.000đ | 💳💵 |  |
| 64 | 🎸 Đàn ghi-ta | Cửa hàng nhạc cụ | Nhà ống | Xa | **59.200đ** | 3.500.000đ | 💳💵 | Cồng kềnh + dễ vỡ |
| 65 | 🖥️ Màn hình 27 inch | Cửa hàng máy tính | Văn phòng | Xa–Liên khu | **59.200đ – 103.300đ** | 7.000.000đ | 💳💵 | Cồng kềnh + dễ vỡ |
| 66 | 🔊 Loa kéo karaoke | Cửa hàng điện máy | Nhà ống | Xa | **59.200đ** | 4.000.000đ | 💳💵 | Cồng kềnh; đơn tranh cãi |
| 67 | 🧸 Gấu bông 1,8 m | Shop quà tặng | Nhà ống | Xa–Liên khu | **59.200đ – 103.300đ** | 1.200.000đ | 💳💵 | Cồng kềnh; đơn hài |
| 68 | 👘 Áo dài may đo cho mẹ | Tiệm may | Nhà ống | Xa–Liên khu | **59.200đ – 103.300đ** | 2.000.000đ | 💳 |  |
| 69 | 🍯 Mật ong rừng | Cửa hàng đặc sản | Nhà ống | Xa | **59.200đ** | 800.000đ | 💳💵 | Dễ vỡ |
| 70 | 🍟 Nồi chiên không dầu | Cửa hàng điện máy | Chung cư | Xa–Liên khu | **59.200đ – 103.300đ** | 2.500.000đ | 💳💵 | Cồng kềnh |
| 71 | 💻 Laptop sửa xong | Tiệm sửa laptop | Ký túc xá | Xa–Liên khu | **59.200đ – 103.300đ** | 15.000.000đ | 💳 | Dễ vỡ; trả hàng sau sửa |
| 72 | 🪞 Gương soi toàn thân | Cửa hàng nội thất | Chung cư | Xa | **59.200đ** | 1.000.000đ | 💳💵 | Dễ vỡ + cồng kềnh |
| 73 | 📦 Hàng săn sale 0 đồng | Kho hàng online | Phòng trọ | Xa–Liên khu | **59.200đ – 103.300đ** | 0đ | 💳 | Đơn tranh cãi |

### D. HÀNG CAO CẤP / KHÁCH VIP — ×2,6 · từ xe ga cao cấp · 14 món
| # | Món | Lấy hàng ở | Giao tới | Dải quãng đường | Tiền công tham khảo | Giá trị hàng | Thanh toán | Ghi chú ship |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 74 | 🐠 Bể cá cảnh kèm cá | Tiệm cá cảnh | Biệt thự | Xa–Liên khu | **85.500đ – 149.200đ** | 12.000.000đ | 💳💵 | Đơn khó nhất: dễ vỡ + hàng sống |
| 75 | 🏺 Bình gốm cổ | Tiệm đồ cổ | Biệt thự | Xa–Liên khu | **85.500đ – 149.200đ** | 30.000.000đ | 💳💵 | Dễ vỡ |
| 76 | 🍱 Mâm cỗ 10 người | Nhà hàng tiệc | Nhà mừng thọ | Xa–Liên khu | **85.500đ – 149.200đ** | 3.000.000đ | 💳💵 | Nóng + nặng |
| 77 | 🎂 Bánh kem 5 tầng mừng thọ | Tiệm bánh Mũ Nâu | Nhà hàng tiệc | Xa | **85.500đ** | 5.000.000đ | 💳💵 | Dễ vỡ; đơn hiếm |
| 78 | 🖼️ Tranh sơn mài | Phòng tranh | Biệt thự | Xa–Liên khu | **85.500đ – 149.200đ** | 20.000.000đ | 💳💵 | Dễ vỡ + cồng kềnh |
| 79 | 🍇 Hộp trái cây biếu | Cửa hàng trái cây nhập | Văn phòng sếp | Xa–Liên khu | **85.500đ – 149.200đ** | 2.500.000đ | 💳💵 | Dễ vỡ |
| 80 | 🌳 Bonsai 30 năm tuổi | Vườn bonsai | Biệt thự | Xa–Liên khu | **85.500đ – 149.200đ** | 50.000.000đ | 💳💵 | Dễ vỡ + nặng; đơn hiếm |
| 81 | 🎻 Đàn violin nghệ sĩ | Cửa hàng nhạc cụ | Nhà hát | Xa–Liên khu | **85.500đ – 149.200đ** | 40.000.000đ | 💳 | Dễ vỡ; đơn hiếm |
| 82 | 🤵 Bộ vest phỏng vấn | Tiệm may cao cấp | Tòa văn phòng | Xa–Liên khu | **85.500đ – 149.200đ** | 5.000.000đ | 💳 |  |
| 83 | 🍵 Bộ ấm chén trà cổ | Tiệm đồ cổ | Biệt thự | Xa–Liên khu | **85.500đ – 149.200đ** | 8.000.000đ | 💳💵 | Dễ vỡ |
| 84 | 🐦 Chim họa mi trong lồng | Tiệm chim cảnh | Nhà vườn | Xa–Liên khu | **85.500đ – 149.200đ** | 6.000.000đ | 💳💵 | Hàng sống |
| 85 | 🎁 Hộp quà "Cấm mở, cấm lắc" | Khách VIP gửi | Biệt thự | Xa–Liên khu | **85.500đ – 149.200đ** | 10.000.000đ | 💳 | Dễ vỡ; đơn hiếm |
| 86 | 🎹 Đàn piano điện | Cửa hàng nhạc cụ | Nhà ống | Xa | **85.500đ** | 25.000.000đ | 💳💵 | Cồng kềnh + nặng |
| 87 | 🧺 Giỏ quà Tết cao cấp | Cửa hàng quà Tết | Văn phòng | Xa–Liên khu | **85.500đ – 149.200đ** | 3.000.000đ | 💳💵 | Mùa Tết |

### E. HỎA TỐC LIÊN KHU — ×3,8 · chỉ PKL · 13 món
| # | Món | Lấy hàng ở | Giao tới | Dải quãng đường | Tiền công tham khảo | Giá trị hàng | Thanh toán | Ghi chú ship |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 88 | 🔑 Chìa khóa khách để quên | Văn phòng của khách | Nhà khách | Liên khu | **218.100đ** | 0đ | 💳 | Đơn gấp |
| 89 | 📄 Hồ sơ nộp trước 17:00 | Nhà khách | Tòa hành chính | Liên khu | **218.100đ** | 0đ | 💳 | Hạn theo đồng hồ thế giới |
| 90 | 🔋 Sạc dự phòng (khách 3% pin) | Cửa hàng điện thoại | Công viên | Liên khu | **218.100đ** | 500.000đ | 💳💵 | Đơn hài |
| 91 | 🎫 Vé xem phim sắp chiếu | Nhà khách | Rạp Trung Tâm | Liên khu | **218.100đ** | 120.000đ | 💳 | Phải kịp suất chiếu |
| 92 | 🪪 Giấy tờ xe khách để quên | Nhà khách | Chốt CSGT (NPC) | Liên khu | **218.100đ** | 0đ | 💳 | Đơn hài |
| 93 | 🍼 Sữa bột lúc nửa đêm | Cửa hàng mẹ & bé 24h | Nhà ống | Liên khu | **218.100đ** | 600.000đ | 💳💵 | Chỉ có 23:00–05:00 |
| 94 | 🎓 Áo cử nhân quên mang | Ký túc xá | Hội trường | Liên khu | **218.100đ** | 300.000đ | 💳 | Mùa tốt nghiệp |
| 95 | 👔 Cà vạt bố đi họp phụ huynh | Nhà khách | Cổng trường | Liên khu | **218.100đ** | 200.000đ | 💳 | Đơn hài |
| 96 | 💾 Thẻ nhớ cho thợ ảnh | Cửa hàng máy ảnh | Hội trường sự kiện | Liên khu | **218.100đ** | 400.000đ | 💳💵 |  |
| 97 | 🧁 Bánh kem tiệc bất ngờ | Tiệm bánh Mũ Nâu | Nhà ống | Liên khu | **218.100đ** | 500.000đ | 💳💵 | Gấp + dễ vỡ |
| 98 | 🍜 1 bát phở xuyên thành phố | Quán phở gia truyền | Nhà khách đầu kia bản đồ | Liên khu | **253.100đ** | 60.000đ | 💳💵 | Đơn tranh cãi; phí ship gấp 4 lần bát phở |
| 99 | 💼 Cặp tài liệu Giám đốc | Quán cà phê | Tòa văn phòng | Liên khu | **218.100đ** | 0đ | 💳 | Cameo giao diện Giám đốc vỡ nợ |
| 100 | 🐱 Mèo Mướp đi lạc | Nơi tìm thấy mèo | Nhà chủ mèo | Liên khu | **218.100đ** | 0đ | 💳 | Hàng sống; đơn hiếm |

---

## 4. Các khoản cộng / trừ thêm (theo luật đã chốt)
| Khoản | Mức | Áp dụng |
| --- | --- | --- |
| Giờ cao điểm trưa / tối | ×1,20 | 10:00–13:00 và 17:00–20:00 giờ game |
| Đêm khuya | ×1,15 | 23:00–05:00 |
| Trời mưa | ×1,25 | Khi đang mưa (trần cộng dồn tối đa ×1,40) |
| Giao nhanh (≤ 75% thời gian cho phép) | ×1,15 | Mọi đơn |
| Trễ ≤ 50% / trễ hơn nữa | ×0,80 / ×0,50 | Không bao giờ thấp hơn ×0,5 |
| Đơn thu hộ (COD) | ×1,05 | Món có 💵 |
| Đặc tính hàng: nguyên vẹn / hư hỏng | +5% / −15% | 💥 💧 🐔 (✅ chốt 20/11). Riêng 🔥 🧊 chỉ có +5% khi giao đúng giờ |
| **Thưởng món đặc biệt** ✅ | **Hiếm (H) +20% · Theo mùa (M) +10% · Hàng sống 🐔 +10%** | Không cộng dồn: món thuộc nhiều nhóm chỉ lấy mức cao nhất |
| Phụ phí cầu thang | +3.000đ mỗi tầng từ tầng 3 (hàng ⚖️ ×2) | Nhà tập thể |
| Khách bo | +10% | Khoảng 10% số đơn |
| Bị bom hàng | Nhận 30% (+20% nếu trả hàng về quán) | Chỉ đơn COD |

### Ví dụ tính thật
- **#32 Bình nước 20 lít, nhà tập thể tầng 5, đi xe số, đường Xa, cao điểm tối:**
  - Tiền công: 46.000 × 1,2 = 55.200đ.
  - Phụ phí cầu thang: 3 tầng × 3.000đ × 2 (hàng nặng) = 18.000đ.
  - **Tổng ≈ 73.200đ.**
- **#98 Bát phở xuyên thành phố, PKL, đêm khuya, giao nhanh:**
  - 253.100 × 1,15 (đêm khuya) × 1,15 (giao nhanh) ≈ **334.700đ**.
  - Bát phở chỉ giá 60.000đ 🤣.
- **#15 Một cốc trà đá ship 1 km, xe số:**
  - **32.900đ** tiền ship cho cốc trà đá 3.000đ.
  - Khách bo thêm 10%: **≈ 36.200đ**.

---

## 5. Danh sách nơi lấy hàng & nơi giao cần dựng trên bản đồ
**Nơi lấy hàng (khoảng 35 loại, mỗi loại 1–3 điểm):**
- **Đồ ăn:** quán phở, tiệm bánh mì, hàng xôi, quán bún / bún chả / bún đậu, quán cơm rang, bánh cuốn, hàng trứng vỉa hè, xe hàng rong, quán trà sữa, quán cà phê, hàng kem, quán chè, tiệm pizza, tiệm gà rán, quán ốc, quán lẩu, tiệm bánh, quán đêm.
- **Hàng hóa:** tạp hóa, đại lý nước / gas / gạo, chợ (Đồng Xuân), tiệm cá cảnh, hàng cây cảnh, chợ hoa Tết (theo mùa), hàng hoa quả, phố đồ chơi Trung thu (theo mùa), nhà sách, tiệm giặt là, cửa hàng điện máy / gia dụng / đồ nhựa / chăn ga.
- **Hàng giá trị trở lên:** cửa hàng điện thoại, máy tính, máy ảnh, shop mỹ phẩm, shop giày, cửa hàng nhạc cụ, tiệm may, tiệm sửa laptop, tiệm đồ cũ / đồ cổ, cửa hàng nội thất, phòng tranh, vườn bonsai, tiệm chim cảnh, nhà hàng tiệc, cửa hàng quà Tết, cửa hàng mẹ & bé 24h.

**Nơi giao (8 kiểu):** nhà ống · nhà tập thể (cầu thang) · chung cư (thang máy) · phòng trọ / ký túc xá · văn phòng / tòa hành chính · cổng trường · rạp / hội trường / nhà hát · biệt thự / nhà vườn.

*Có thể gộp nhiều loại vào cùng một dãy phố, ví dụ một "phố điện máy" chung cho điện thoại, máy tính, điện máy. Như vậy đỡ công dựng và nhẹ cho điện thoại.*

---

## 6. ✅ Đã chốt (20/11/2026)
1. **Đặc tính hàng có thưởng/phạt:**
   - 💥 dễ vỡ, 💧 dễ đổ, 🐔 hàng sống: **+5%** nếu giao nguyên vẹn, **−15%** nếu hư hỏng.
   - 🔥 nóng, 🧊 lạnh: **+5%** nếu giao đúng giờ.
2. **Bảng tiền công tham khảo giữ nguyên** như mục 3.
3. **Thưởng món đặc biệt:**
   - Món hiếm (H) **+20%**.
   - Món theo mùa (M) **+10%**.
   - Hàng sống **+10%**.
   - Không cộng dồn, chỉ lấy mức cao nhất.
4. **Giữ nguyên đủ 100 món.**
5. **Kinh tế:**
   - Hai khoản thưởng trên cộng lại làm thu nhập trung bình tăng khoảng **+2–3%**, gồm:
     - đặc tính hàng khoảng +0,9%;
     - thưởng món đặc biệt khoảng +1–2%.
   - Tiến trình lên đời rút ngắn rất nhẹ: PKL còn khoảng **6,6 giờ** thay vì 6,8 giờ.
   - **Đo lại khi playtest.**
