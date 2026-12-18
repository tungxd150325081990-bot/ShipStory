# TÍNH NĂNG: 100 MÓN HÀNG SHIP (✅ đã chốt 20/11, chưa viết code)

> Tài liệu này đi kèm với:
> - "LỘ TRÌNH SHIPSTORY v2.md": mục D5, tiền công theo loại hàng.
> - "TÍNH NĂNG BOM HÀNG.md".
> - **"BẢNG GIÁ & PHƯƠNG ÁN SHIP 100 MÓN.md"**: nơi lấy hàng, nơi giao, quãng đường, tiền công của từng món.
>
> **Không đổi công thức tiền công.** Mỗi món thuộc 1 trong 5 loại hàng đã chốt, giữ nguyên hệ số và xe tối thiểu. Món hàng chỉ thêm **đặc tính**, **thưởng món đặc biệt** và **ghi chú hài** trên thẻ đơn.
>
> ✅ **Đã chốt 19–20/11:**
> - Giữ **hàng sống**.
> - Món theo mùa chạy theo **ngày thật**.
> - Đặc tính có thưởng/phạt **+5% / −15%**.
> - **Thưởng món đặc biệt**: hiếm +20%, theo mùa +10%, hàng sống +10%.
> - Giữ nguyên đủ 100 món.

---

## 1. Nguyên tắc
- Món hàng gần gũi đời sống người Hà Nội và người Việt: đồ ăn sáng, đi chợ hộ mẹ, đồ Tết, đồ khai giảng, đồ quên ở nhà…
- **33 món 🤣 hài hoặc 🗯️ gây tranh cãi**: mắm tôm, sầu riêng, pizza dứa, rau mùi, bánh chưng hay bánh tét…
  - Chỉ là tranh cãi vui về ẩm thực và thói quen sinh hoạt.
  - **Không** đụng chính trị, tôn giáo, không chê bai vùng miền.
- Tuân thủ nhãn **Mild** (quyết định #31). Đồ ăn có mùi hay giấy vệ sinh chỉ là hài hước thô nhẹ, Mild vẫn cho phép. Các món đã loại nằm ở mục 7.
- Mỗi món có:
  - **Biểu tượng** và **tên**
  - **Loại hàng**
  - **Đặc tính**
  - **Giá trị hàng**: tiền thu hộ hiện trên đơn COD. Server chuyển số tiền này cho quán, không vào ví người chơi.
  - **Độ hiếm**
  - **Ghi chú của khách**

### Độ hiếm
| Ký hiệu | Ý nghĩa | Tần suất gợi ý | Thưởng món đặc biệt ✅ |
| --- | --- | --- | --- |
| **T** | Thường | Xuất hiện liên tục | — |
| **Í** | Ít gặp | Khoảng 1 / 15 đơn | — |
| **H** | Hiếm | Khoảng 1 / 50 đơn, có thông báo "Đơn lạ!" | **+20%** |
| **M** | Theo mùa | Theo **ngày thật**, giờ Việt Nam (lịch ở mục 1.1) | **+10%** |
| **Đ** | Theo giờ | Chỉ có trong một khung giờ game | — |
| 🐔 | Hàng sống | 6 món | **+10%** |

*Thưởng món đặc biệt **không cộng dồn**. Nếu một món thuộc nhiều nhóm thì chỉ lấy mức cao nhất. Ví dụ: gà trống vừa hiếm vừa là hàng sống, nên chỉ được +20%.*

### 1.1. Lịch món theo mùa (✅ theo ngày thật, UTC+7)
| Mùa | Thời gian | Món |
| --- | --- | --- |
| **Tết Nguyên đán** | Khoảng 15 ngày trước Tết âm lịch → hết mùng 5 | #25 Bánh chưng, #41 Cây quất, #42 Cành đào, #87 Giỏ quà Tết |
| **Trung thu** | Khoảng 10 ngày trước 15/8 âm lịch → hết ngày đó | #24 Bánh trung thu, #45 Đèn ông sao |
| **Khai giảng** | 20/8 – 10/9 | #46 Thùng sách giáo khoa |
| **Mùa tốt nghiệp** | 1/6 – 31/7 | #94 Áo cử nhân |
| **Mùa hè** | 1/5 – 31/8 | #51 Quạt cây |
| **Mùa đông** | 1/11 – 28/2 | #10 Khoai lang nướng, #11 Ngô nướng, #54 Chăn bông |

- **Server** đọc giờ thật để bật/tắt món theo mùa. Client không quyết định.
- **Tết** và **Trung thu** tính theo âm lịch nên ngày dương lịch thay đổi mỗi năm.
  - Ghi sẵn ngày trong **bảng cấu hình sự kiện** (chỉ server đọc), điền trước vài năm.
  - Không tính âm lịch trong code.
- Có thể đổi lịch mà không cần cập nhật game (cách cụ thể chọn khi viết code).
- Khi mùa bắt đầu: báo cho cả server (ví dụ "🌸 Mùa Tết đã về!…") và đổi trang trí bản đồ nếu có.
- Món theo mùa **quay lại hằng năm**, nên người chơi lỡ một mùa vẫn không bị thiệt ở Sổ tay Shipper.

---

## 2. Đặc tính hàng (✅ có thưởng/phạt)
| Ký hiệu | Đặc tính | Khi giao | Nguyên vẹn | Hư hỏng |
| --- | --- | --- | --- | --- |
| 💥 | **Dễ vỡ** | Va chạm mạnh hoặc phanh gấp làm mất 1 trong 3 **vạch an toàn**. Mất hết vạch thì hàng hư | +5% | −15% |
| 💧 | **Dễ đổ** | Ổ gà, leo vỉa hè, ôm cua gắt làm mất vạch | +5% | −15% |
| 🐔 | **Hàng sống** | Phanh gấp làm con vật hoảng (kêu, gáy, vẫy) và mất vạch. **Con vật không bao giờ bị thương.** Được +10% thưởng món đặc biệt | +5% | −15% |
| 🔥 | **Nóng** | Giao đúng giờ là "còn nóng hổi" | +5% | Không trừ thêm (đã trừ ở hệ số đúng giờ) |
| 🧊 | **Lạnh / tan chảy** | Giao đúng giờ là "còn mát lạnh" | +5% | Không trừ thêm |
| 📦 | **Cồng kềnh** | Tốc độ tối đa −10% (trừ xe có cốp to), hệ số lách −0,1. Thời gian cho phép được tính lại theo tốc độ này | — | — |
| ⚖️ | **Nặng** | Tốn xăng +20%, leo cầu thang tốn gấp đôi năng lượng, **phụ phí cầu thang ×2** | — | — |
| 👃 | **Có mùi** | Không được đi thang máy chung cư, phải đi thang bộ (vẫn có phụ phí). NPC dạt ra, lách tắc +0,05 | — | — |
| ⏰ | **Gấp** | Có đồng hồ đếm ngược riêng. Chỉ có ở hàng hỏa tốc | — | — |

### Quy tắc
- Mỗi món có **tối đa 2 đặc tính**.
- 🆕 (20/11, #40) **Đồ shipper** mua bằng tiền game hỗ trợ đặc tính:
  - **Túi giữ nhiệt:** hàng 🔥 / 🧊 vẫn được +5% dù trễ tới 20% thời gian.
  - **Dây chằng:** hàng 💥 có 4 vạch an toàn thay vì 3.
  - Không bán bằng Robux.
- Dù hàng hư, tổng hệ số **không bao giờ dưới ×0,5**.
- Hàng hư vẫn giao được. Khách cằn nhằn và không bo, nhưng **không trừ uy tín** của người chơi.
- **Server tính vạch an toàn** dựa trên vận tốc xe mà server đọc được, không tin client tự báo.
- **Gamepass không ảnh hưởng** tới vạch an toàn, đặc tính hay thưởng món đặc biệt.
- Độ "Êm" của từng mẫu xe giúp mất vạch chậm hơn ("TÍNH NĂNG DANH SÁCH XE.md").

### Quy tắc riêng cho hàng sống
- Con vật **không bao giờ bị thương, không chết, không có hình ảnh đau đớn**. Chỉ có hiệu ứng vui: kêu, gáy, lông bay, cá quẫy.
- Không có cơ chế ăn thịt hay giết con vật.
- Bị bom hàng hoặc hủy đơn thì con vật **tự về quán**.
- Mô hình low-poly, hoạt ảnh đơn giản.

### Kinh tế (✅ đã chốt)
- **💥 💧 🐔:** nếu khoảng 75% đơn giữ nguyên vẹn thì kỳ vọng ≈ 0.
- **🔥 🧊:** cộng khoảng **+0,9%**.
- **Thưởng món đặc biệt** (hiếm / theo mùa / hàng sống): cộng khoảng **+1–2%**.
- **Tổng:** thu nhập trung bình tăng khoảng **+2–3%**. PKL còn khoảng **6,6 giờ** thay vì 6,8 giờ. **Đo lại khi playtest.**

---

## 3. DANH SÁCH 100 MÓN
*Nơi lấy hàng, nơi giao, quãng đường và tiền công từng món xem ở **"BẢNG GIÁ & PHƯƠNG ÁN SHIP 100 MÓN.md"**.*

### A. ĐỒ ĂN & ĐỒ UỐNG (×1,0, từ xe đạp): 30 món
| # | Món | Đặc tính | Giá trị hàng | Hiếm | Ghi chú của khách / điểm hài |
| --- | --- | --- | --- | --- | --- |
| 1 | 🍜 Phở bò tái chín | 🔥💧 | 60.000đ | T | "Nước dùng để riêng nha anh" |
| 2 | 🥖 Bánh mì pate trứng | 🔥 | 25.000đ | T | "Nhiều pate, ít tương ớt" |
| 3 | 🍚 Xôi xéo hành phi | 🔥 | 20.000đ | T | Món ăn sáng quốc dân |
| 4 | 🍲 Bún riêu cua | 🔥💧 | 40.000đ | T | "Thêm quả chuối với rau sống" |
| 5 | 🥢 Bún chả que tre | 🔥 | 50.000đ | T | "Chả viên nhiều hơn chả miếng" |
| 6 | 🍢 Bún đậu mắm tôm 🗯️ | 👃 | 55.000đ | T | "MẮM TÔM, KHÔNG PHẢI NƯỚC MẮM!" Tranh cãi muôn thuở |
| 7 | 🍳 Cơm rang dưa bò | 🔥 | 45.000đ | T | "Cơm rang phải cháy cạnh" |
| 8 | 🥟 Bánh cuốn nóng | 🔥 | 35.000đ | T | "Chả quế cắt riêng" |
| 9 | 🥚 Trứng vịt lộn 10 quả 🗯️ | 💥 | 50.000đ | Í | Người mê người sợ. Kèm rau răm, gừng, muối tiêu |
| 10 | 🍠 Khoai lang nướng | 🔥 | 15.000đ | M (đông) | "Củ nào cũng phải mật" |
| 11 | 🌽 Ngô nướng | 🔥 | 20.000đ | M (đông) | Mùi ngô nướng làm NPC quay đầu nhìn |
| 12 | 🧋 Trà sữa 100% đường 🤣 | 💧 | 45.000đ | T | "Ít đá, nhiều trân châu, 100% đường. Em đang ăn kiêng ạ" |
| 13 | ☕ Cà phê trứng | 🔥💧 | 35.000đ | T | "Đổ là mất cả lớp kem trứng đấy" |
| 14 | ☕ Cà phê muối 🗯️ | 💧 | 30.000đ | Í | "Muối với cà phê? Ngon thật hay chém gió?" |
| 15 | 🧊 1 cốc trà đá ship 1 km 🤣 | 💧 | 3.000đ | H | Tiền ship gấp 10 lần tiền trà. "Khát quá không đi nổi" |
| 16 | 🍦 Kem que phố cổ (10 que) | 🧊 | 80.000đ | T | "Tan là em không nhận đâu nha" (vẫn nhận, chỉ cằn nhằn) |
| 17 | 🍧 Chè thập cẩm | 🧊💧 | 30.000đ | T | "Nhiều thạch, ít đỗ" |
| 18 | 🥭 Hoa quả dầm | 🧊 | 35.000đ | T | "Sữa chua để riêng" |
| 19 | 🍕 Pizza dứa 🗯️ | 🔥 | 120.000đ | Í | "Dứa trên pizza: tội ác hay tuyệt tác?" |
| 20 | 🍗 Gà rán 1 xô | 🔥 | 150.000đ | T | "Xô to cho cả phòng trọ" |
| 21 | 🐌 Ốc luộc + nước chấm sả ớt | 💧 | 70.000đ | T | "Nhớ lấy tăm khều ốc!" |
| 22 | 🍲 Nồi lẩu riêu cua bắp bò | 🔥💧 | 250.000đ | Í | Chở cả nồi lẩu, đổ là toang |
| 23 | 🎂 Bánh sinh nhật 2 tầng | 💥 | 300.000đ | T | "Phanh gấp là thành bánh 1 tầng" |
| 24 | 🥮 Hộp bánh trung thu 4 cái | 💥 | 400.000đ | M (Trung thu) | "Biếu ông bà, móp hộp là mất mặt" |
| 25 | 🍙 Bánh chưng 🗯️ | ⚖️ | 120.000đ | M (Tết) | "Bánh chưng vuông hay bánh tét tròn mới đúng Tết?" |
| 26 | 🥗 Salad ăn kiêng kèm 1 xô gà rán 🤣 | 🔥 | 180.000đ | Í | "Ăn salad để cân bằng ạ" |
| 27 | 🍜 Mì tôm trứng lúc 2 giờ sáng 🤣 | 🔥 | 20.000đ | Đ (23:00–05:00) | Sinh viên ôn thi: "Anh ơi cứu em" |
| 28 | 🍩 Bánh rán, bánh gối | 🔥 | 30.000đ | T | "Bánh gối phải giòn" |
| 29 | 🥢 Nem rán 🗯️ | 🔥 | 60.000đ | T | Ghi chú đơn cãi nhau: "chả giò" hay "NEM RÁN" |
| 30 | 🥖 Bánh mì KHÔNG rau mùi 🗯️ | 🔥 | 25.000đ | T | "Có 1 lá rau mùi là em bom!" (đùa, không tăng tỉ lệ bom) |

### B. TẠP HÓA & HÀNG CỒNG KỀNH (×1,4, từ xe số): 25 món
| # | Món | Đặc tính | Giá trị hàng | Hiếm | Ghi chú của khách / điểm hài |
| --- | --- | --- | --- | --- | --- |
| 31 | 🧻 Giấy vệ sinh 1 lốc 🤣 | 📦 | 90.000đ | Í | "NHANH LÊN ANH ƠI!!!" (cứ 20 giây khách nhắn lại) |
| 32 | 💧 Bình nước 20 lít | ⚖️ | 60.000đ | T | Khách thường ở tầng 5 nhà tập thể |
| 33 | 🛢️ Bình gas nấu bếp | ⚖️ | 450.000đ | T | "Đang nấu dở nồi canh" |
| 34 | 🌾 Bao gạo 25 kg | ⚖️ | 400.000đ | T | "Gạo mới nha anh" |
| 35 | 🥚 Khay 30 trứng gà | 💥 | 90.000đ | T | Kẻ thù số 1: ổ gà |
| 36 | 🛒 Đi chợ hộ mẹ (rau, thịt, cá) | 💧 | 200.000đ | T | "Mẹ dặn: mớ rau muống phải non" |
| 37 | 🐟 Cá rô đồng còn sống (túi nước) | 🐔💧 | 120.000đ | Í | Cá quẫy làm túi nước rung trên xe |
| 38 | 🐠 Cá vàng trong túi nước | 🐔💧 | 50.000đ | Í | "Cho cháu nuôi, nhẹ tay nha chú" |
| 39 | 🐓 Gà trống biết gáy 🤣 | 🐔📦 | 300.000đ | H | Phanh là gà gáy, cả phố quay lại nhìn |
| 40 | 🪴 Chậu cây lưỡi hổ | 💥 | 150.000đ | T | "Cây để bàn làm việc" |
| 41 | 🍊 Cây quất Tết 🤣 | 📦💥 | 800.000đ | M (Tết) | Che gần hết tầm nhìn, đặc sản đường phố Hà Nội ngày Tết |
| 42 | 🌸 Cành đào Tết | 📦💥 | 500.000đ | M (Tết) | "Rụng nụ là mất lộc!" |
| 43 | 🍉 Quả dưa hấu ruột đỏ | ⚖️💥 | 80.000đ | T | Rơi là thành nước ép |
| 44 | 🍈 Thùng sầu riêng 🗯️ | 👃⚖️ | 600.000đ | Í | Chung cư cấm mang vào thang máy |
| 45 | 🏮 Đèn ông sao + mặt nạ giấy | 💥 | 100.000đ | M (Trung thu) | "Cho bé rước đèn tối nay" |
| 46 | 📚 Thùng sách giáo khoa | ⚖️ | 350.000đ | M (khai giảng) | "Bọc bìa giúp em luôn được không?" |
| 47 | 🎒 Vở bài tập con quên ở nhà | — | 20.000đ | Í | "Giao tới cổng trường trước tiết 2" |
| 48 | 🥤 50 cốc trà chanh cho văn phòng | 💧📦 | 500.000đ | Í | Treo kín hai bên ghi đông |
| 49 | 🪑 Chồng 10 ghế nhựa đỏ 🤣 | 📦 | 400.000đ | T | Biểu tượng vỉa hè Hà Nội |
| 50 | 👕 Đồ giặt là trả khách | — | 100.000đ | T | "Áo sơ mi đừng để nhàu" |
| 51 | 🌀 Quạt cây | 📦 | 450.000đ | M (hè) | "Nóng chảy mỡ rồi anh ơi" |
| 52 | 🧹 Chổi + cây lau nhà | 📦 | 150.000đ | T | Cắm ngang xe như cầm cờ |
| 53 | 🍳 Bộ xoong nồi 🤣 | ⚖️ | 700.000đ | T | Kêu loảng xoảng suốt đường |
| 54 | 🛏️ Chăn bông mùa đông | 📦 | 600.000đ | M (đông) | To như đám mây |
| 55 | 🧴 Thùng nước giặt | ⚖️ | 350.000đ | T | "Loại thơm thơm ấy" |

### C. HÀNG GIÁ TRỊ (×1,8, từ xe ga tầm trung; chỉ khách từ 3★): 18 món
| # | Món | Đặc tính | Giá trị hàng | Hiếm | Ghi chú của khách / điểm hài |
| --- | --- | --- | --- | --- | --- |
| 56 | 📱 Điện thoại màn hình gập | 💥 | 25.000.000đ | Í | "Gập sẵn rồi, rơi là gập đôi lần nữa" |
| 57 | 🎧 Tai nghe không dây | — | 3.000.000đ | T | "Hộp còn nguyên seal nha anh" |
| 58 | ⌨️ Bàn phím cơ 🗯️ | 💥 | 2.500.000đ | T | Bạn cùng phòng ghi thêm: "Đừng giao!!" |
| 59 | 💄 Bộ mỹ phẩm dưỡng da | 💥 | 1.500.000đ | T | "Hàng order, chờ 2 tuần rồi" |
| 60 | 🎮 Máy chơi game cầm tay 🤣 | 💥 | 8.000.000đ | Í | "Quà sinh nhật bất ngờ cho em trai, giao ở đầu ngõ thôi nha!" (đã sửa 20/11: bỏ câu "giấu mẹ") |
| 61 | ⌚ Đồng hồ thông minh | — | 5.000.000đ | T | "Để đếm bước chân" |
| 62 | 📷 Máy ảnh film cũ | 💥 | 4.000.000đ | Í | Hội mê chụp ảnh cổ điển |
| 63 | 👟 Giày thể thao bản giới hạn | — | 6.000.000đ | Í | "Săn 3 tháng mới được, hộp móp là em khóc" |
| 64 | 🎸 Đàn ghi-ta | 📦💥 | 3.500.000đ | T | Đeo sau lưng như ca sĩ đường phố |
| 65 | 🖥️ Màn hình máy tính 27 inch | 📦💥 | 7.000.000đ | T | "Để làm việc, không phải chơi game đâu" |
| 66 | 🔊 Loa kéo karaoke 🗯️ | 📦 | 4.000.000đ | Í | Nỗi sợ của hàng xóm lúc 10 giờ tối |
| 67 | 🧸 Gấu bông khổng lồ 1,8 m 🤣 | 📦 | 1.200.000đ | Í | Ngồi sau xe trông như chở người. Quà sinh nhật cho em gái khách |
| 68 | 👘 Áo dài may đo cho mẹ | — | 2.000.000đ | Í | "Mẹ mặc đi họp lớp, đừng để nhàu" |
| 69 | 🍯 Mật ong rừng (hũ thủy tinh) | 💥 | 800.000đ | T | Quà biếu quê. Không nói công dụng chữa bệnh |
| 70 | 🍟 Nồi chiên không dầu | 📦 | 2.500.000đ | T | "Món thần thánh của mọi nhà" |
| 71 | 💻 Laptop sửa xong trả khách | 💥 | 15.000.000đ | T | "Đồ án tốt nghiệp ở trong đó anh ơi!!!" |
| 72 | 🪞 Gương soi toàn thân 🤣 | 💥📦 | 1.000.000đ | Í | Người đi đường soi gương lúc dừng đèn đỏ |
| 73 | 📦 Hàng săn sale 0 đồng 🗯️ | — | 0đ | Í | Hàng 0đ mà khách vẫn hỏi "có bớt phí ship không anh?" |

### D. HÀNG CAO CẤP / KHÁCH VIP (×2,6, từ xe ga cao cấp): 14 món
| # | Món | Đặc tính | Giá trị hàng | Hiếm | Ghi chú của khách / điểm hài |
| --- | --- | --- | --- | --- | --- |
| 74 | 🐠 Bể cá cảnh kèm cá | 💥🐔 | 12.000.000đ | H | Vừa dễ vỡ vừa có cá sống: đơn khó nhất game |
| 75 | 🏺 Bình gốm cổ | 💥 | 30.000.000đ | Í | "Đồ gia truyền 3 đời" |
| 76 | 🍱 Mâm cỗ đặt tiệc 10 người | 🔥⚖️ | 3.000.000đ | Í | Giao cho đám mừng thọ ông bà |
| 77 | 🎂 Bánh kem 5 tầng mừng thọ bà 🤣 | 💥 | 5.000.000đ | H | "Rơi 1 tầng là cả họ biết" |
| 78 | 🖼️ Tranh sơn mài | 💥📦 | 20.000.000đ | Í | Tranh phong cảnh làng quê |
| 79 | 🍇 Hộp trái cây biếu cao cấp | 💥 | 2.500.000đ | T | "Biếu sếp, phải đẹp" |
| 80 | 🌳 Chậu bonsai 30 năm tuổi 🗯️ | 💥⚖️ | 50.000.000đ | H | "Đắt bằng 1 chiếc xe ga" (đùa, không phải đền) |
| 81 | 🎻 Đàn violin của nghệ sĩ | 💥 | 40.000.000đ | H | "Tối nay biểu diễn rồi!" |
| 82 | 🤵 Bộ vest đi phỏng vấn | — | 5.000.000đ | Í | "9 giờ phỏng vấn, giờ là 8 giờ 40 rồi!" |
| 83 | 🍵 Bộ ấm chén trà cổ | 💥 | 8.000.000đ | T | Dân sành trà Hà Nội |
| 84 | 🐦 Chim họa mi trong lồng | 🐔 | 6.000.000đ | Í | Đi êm thì chim hót, phanh gấp thì kêu loạn |
| 85 | 🎁 Hộp quà "Cấm mở, cấm lắc" 🤣 | 💥 | 10.000.000đ | H | Giao xong khách mới kể bên trong là gì (câu thoại cố định, không phải vật phẩm ngẫu nhiên) |
| 86 | 🎹 Đàn piano điện | 📦⚖️ | 25.000.000đ | Í | Món cồng kềnh nhất trong loại cao cấp |
| 87 | 🧺 Giỏ quà Tết cao cấp | 💥 | 3.000.000đ | M (Tết) | "Giỏ quà biếu đối tác" |

### E. HỎA TỐC LIÊN KHU (×3,8, PKL): 13 món
| # | Món | Đặc tính | Giá trị hàng | Hiếm | Ghi chú của khách / điểm hài |
| --- | --- | --- | --- | --- | --- |
| 88 | 🔑 Chìa khóa nhà khách để quên 🤣 | ⏰ | 0đ | T | "Em đang đứng trước cửa, trời sắp mưa!" |
| 89 | 📄 Hồ sơ nộp trước hạn 17:00 | ⏰ | 0đ | T | Đếm ngược theo đồng hồ thế giới |
| 90 | 🔋 Sạc dự phòng cho khách sắp hết pin 🤣 | ⏰ | 500.000đ | T | "Còn 3% pin": khách nhắn mỗi 30 giây, pin tụt dần |
| 91 | 🎫 Vé xem phim suất sắp chiếu | ⏰ | 120.000đ | Í | Phải giao kịp suất chiếu |
| 92 | 🪪 Giấy tờ xe khách để quên 🤣 | ⏰ | 0đ | Í | NPC đang bị CSGT kiểm tra: "Cứu em với!" |
| 93 | 🍼 Sữa bột cho em bé lúc nửa đêm | ⏰ | 600.000đ | Đ (23:00–05:00) | "Bé khóc từ nãy rồi anh ơi" |
| 94 | 🎓 Áo cử nhân quên mang tới lễ | ⏰ | 300.000đ | M (tốt nghiệp) | "Sắp gọi tên em rồi!" |
| 95 | 👔 Cà vạt cho bố đi họp phụ huynh 🤣 | ⏰ | 200.000đ | Í | "Bố ơi họp phụ huynh phải chỉnh tề" |
| 96 | 💾 Thẻ nhớ cho thợ chụp ảnh sự kiện | ⏰ | 400.000đ | Í | "Thẻ đầy rồi, sự kiện còn 2 tiếng" |
| 97 | 🧁 Bánh kem cho tiệc bất ngờ | ⏰💥 | 500.000đ | Í | "Khách sắp tới, nhanh mà phải nhẹ tay!" |
| 98 | 🍜 1 bát phở xuyên thành phố 🗯️ | ⏰🔥 | 60.000đ | H | "Em chỉ ăn phở quán này thôi" |
| 99 | 💼 Cặp tài liệu Giám đốc để quên 🤣 | ⏰ | 0đ | Í | Cameo giao diện "Giám đốc vỡ nợ": "Hợp đồng cứu công ty ở trong đó!" |
| 100 | 🐱 Mèo Mướp đi lạc về nhà 🤣 | 🐔⏰ | 0đ | H | Giao xong, mèo kêu "meo" cảm ơn |

---

## 4. Thống kê nhanh
| Loại | Số món | Hài / tranh cãi | Theo mùa / theo giờ |
| --- | --- | --- | --- |
| Đồ ăn & đồ uống | 30 | 11 | 5 |
| Tạp hóa & cồng kềnh | 25 | 6 | 6 |
| Hàng giá trị | 18 | 6 | 0 |
| Hàng cao cấp | 14 | 3 | 1 |
| Hỏa tốc | 13 | 7 | 2 |
| **Tổng** | **100** | **33** | **14** |

- **Hàng sống (6 món):** #37, #38, #39, #74, #84, #100.
- **Món hiếm H (9 món):** #15, #39, #74, #77, #80, #81, #85, #98, #100.

---

## 5. Hiển thị & trải nghiệm
### Thẻ đơn mẫu
```
🐓 TẠP HÓA — Gà trống biết gáy   ✨ ĐƠN LẠ +20%      💳 Đã thanh toán
Đặc tính: 🐔 Hàng sống · 📦 Cồng kềnh
Khách: Bác Hưng ⭐⭐⭐⭐⭐
Ghi chú: "Gà nhà bác nuôi để gáy sáng, đi êm thôi cháu!"
Quãng đường giao: 0,45 km · Thời gian: 1:32
Tiền công: 34.400đ (đã gồm +20% đơn lạ) · +5% nếu giữ nguyên vẹn
[ NHẬN ĐƠN ]   [ BỎ QUA ]
```
- Với hàng 💥 💧 🐔, góc màn hình hiện ô **vạch an toàn** (3 vạch).

### Sổ tay Shipper (bộ sưu tập miễn phí)
- Lần đầu giao một món thì mở 1 trang trong sổ.
- Phần thưởng theo mốc chỉ gồm huy hiệu, danh hiệu, đồ trang trí xe, **không cộng tiền công**:

| Mốc | Phần thưởng |
| --- | --- |
| 25 món | Huy hiệu "Shipper đa năng" |
| 50 món | Tem xe "Đi khắp phố" |
| 75 món | Danh hiệu "Cái gì cũng ship" |
| **100 món** | Huy hiệu "**Shipper vạn năng**" + còi xe đặc biệt |

- Sổ tay không bán bằng Robux.
- Món theo mùa chưa tới mùa thì hiện "🔒 Quay lại vào mùa Tết".

### Hình ảnh trên xe
- Dùng khoảng **25 mô hình low-poly dùng chung**, đổi màu và nhãn theo từng món.
- Một số món đặc biệt có mô hình riêng: gà trống, cây quất, cành đào, gấu bông, gương, bể cá, mèo.

---

## 6. Liên kết với các hệ thống đã chốt
- **Tiền công:** giữ nguyên công thức. Chỉ cộng thêm đặc tính (+5% / −15%) và thưởng món đặc biệt (+10% / +20%).
- **Bom hàng:**
  - Đồ ăn bị bom: người chơi giữ lại để ăn.
  - Hàng khác: mang trả về quán.
  - Hàng sống: tự về quán.
- **Tắc đường:** 📦 lách kém hơn, 👃 lách tốt hơn một chút.
- **Xe:** cốp to (Cốp Vô Cực, Cốp Vũ Trụ, ba gác…) giảm hoặc bỏ phạt tốc độ của hàng 📦. Độ "Êm" của xe giúp giữ vạch an toàn.
- **Hai đồng hồ:** món theo giờ (Đ) dùng đồng hồ thế giới; món theo mùa (M) dùng ngày thật.

---

## 7. Các món đã loại để tuân thủ Roblox
| Món bị loại | Lý do | Thay bằng |
| --- | --- | --- |
| Bia, rượu, rượu nếp | Đồ có cồn chỉ được ở nhãn 18+ | Trà chanh, nước tăng lực |
| Thuốc lá, thuốc lào | Cấm ở mọi nhãn | Trà đá |
| Thuốc, thực phẩm chức năng | Cấm sản phẩm thuốc | Mật ong (không nói công dụng chữa bệnh) |
| Vé số | Cờ bạc | Vé xem phim |
| Hoa Valentine, nhẫn cầu hôn, quà người yêu | Cấm yêu đương | Quà cho bạn thân, bố mẹ, ông bà |
| Vàng mã, hương, đồ cúng | Nội dung tôn giáo | Mâm cỗ, giỏ quà Tết |
| Dao, kéo | Hình ảnh vũ khí | Bộ xoong nồi |
| Thịt chó, tiết canh | Gây phản cảm | Bún chả, nem rán |
| Đồ lót | Không hợp nhãn Mild | Đồ giặt là |
| Hàng hiệu thật, "hàng fake" | Vi phạm thương hiệu | Tên chung chung |

---

## 8. ✅ Các quyết định đã chốt
1. **Giữ hàng sống** (19/11).
2. **Đặc tính hàng có thưởng/phạt +5% / −15%** (20/11).
3. **Món theo mùa chạy theo ngày thật** (19/11).
4. **Thưởng món đặc biệt:** hiếm +20%, theo mùa +10%, hàng sống +10%; không cộng dồn (20/11).
5. **Giữ nguyên đủ 100 món.** Sau này có thể thêm món qua các bản cập nhật (20/11).
