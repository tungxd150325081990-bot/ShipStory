# TÍNH NĂNG: TẮC ĐƯỜNG (bản thảo luận, chưa viết code; cập nhật 20/11/2026)

> Đi kèm "LỘ TRÌNH SHIPSTORY v2.md".
> Đơn vị: km/h, km/m, phút:giây thực. Giờ trong game theo lịch 24 phút thực = 1 ngày.
> Nhãn mục tiêu: **Mild**.

---

## 1. Ý tưởng
- Đúng chất Hà Nội: **giờ cao điểm là tắc**. Đơn giờ cao điểm **trả nhiều tiền hơn** (×1,2) nhưng **đường chậm hơn**. Người chơi phải tự chọn:
  - lao vào đường chính;
  - rẽ ngõ tránh tắc;
  - hay nghỉ uống trà đá chờ đường thông.
- Xe nhỏ **lách giỏi hơn** xe to, nên xe đạp và xe số có chỗ đứng riêng trong giờ tắc.
- Tắc phải **công bằng và dễ hiểu**:
  - Người chơi luôn **nhìn thấy trước** đoạn nào tắc.
  - Thời gian giao đơn được **tính bù**.

---

## 2. Cách làm cho nhẹ: tắc là "trạng thái của đoạn đường"
- **Không** mô phỏng hàng trăm xe NPC có vật lý, vì rất nặng cho điện thoại.
- Mỗi **đoạn đường** trong mạng lưới đường (road graph) có 1 **mức tắc**, do **server** quyết định.
- Mức tắc quyết định 3 thứ:
  1. **Giới hạn tốc độ thật** của xe người chơi khi đi trên đoạn đó.
  2. **Mật độ xe NPC trang trí** hiện trên màn hình (chỉ để nhìn, không cản đường).
  3. **Màu của đoạn đường** trên bản đồ điện thoại.

---

## 3. Bốn mức tắc
| Mức | Màu bản đồ | Tốc độ tối đa trên đoạn (xe cỡ trung) | Xe NPC trang trí | Cảm giác |
| --- | --- | --- | --- | --- |
| **Thông thoáng** | 🟢 Xanh | Theo giới hạn đường (30–70 km/h) | Thưa | Chạy thoải mái |
| **Đông** | 🟡 Vàng | **35 km/h** | Vừa | Hơi chậm |
| **Tắc** | 🔴 Đỏ | **15 km/h** | Dày, còi inh ỏi | Nhích từng đoạn |
| **Tắc cứng** | 🟤 Đỏ sẫm | **6 km/h** | Kín đường | Gần như đứng yên |

### Hệ số lách theo cỡ xe
Hệ số này nhân vào tốc độ tối đa khi đường Đông / Tắc / Tắc cứng.

| Xe (mặc định theo cấp) | Hệ số lách | Ở mức "Tắc" đi được | Ghi chú |
| --- | --- | --- | --- |
| Xe đạp | ×1,2 | ~18 km/h | Nhỏ gọn, lách tốt nhất |
| Xe số | ×1,1 | ~17 km/h | |
| Xe ga tầm trung | ×1,0 | ~15 km/h | |
| Xe ga cao cấp | ×0,9 | ~14 km/h | |
| Phân khối lớn | ×0,8 | ~12 km/h | To, khó lách, **nên đi đường tránh** |

- Xe không bao giờ chạy vượt tốc độ tối đa của chính nó.
- **Mỗi mẫu xe** có hệ số lách riêng, lệch nhẹ quanh mức mặc định. Ví dụ:
  - Lách Khe Mini 1,3;
  - Cốp Vũ Trụ 0,8;
  - Tới Công Chuyện 0,7.

  Danh sách đầy đủ ở "TÍNH NĂNG DANH SÁCH XE.md".
- Hàng 📦 cồng kềnh làm hệ số lách giảm 0,1. Hàng 👃 có mùi làm hệ số lách tăng 0,05 ("TÍNH NĂNG 100 MÓN HÀNG SHIP.md").

---

## 4. Khi nào tắc?

### 4.1. Theo giờ trong game (đồng hồ thế giới)
| Khung giờ game | Thời gian thực | Đường chính / trục liên khu | Phố thường | Ngõ, phố cổ |
| --- | --- | --- | --- | --- |
| 05:00 – 10:00 (sáng) | 5 phút | Thông thoáng → Đông lúc 07:00–09:00 | Thông thoáng | Thông thoáng |
| **10:00 – 13:00 (cao điểm trưa)** | 3 phút | **Đông, vài đoạn Tắc** | Đông | Thông thoáng |
| 13:00 – 17:00 (chiều) | 4 phút | Thông thoáng | Thông thoáng | Thông thoáng |
| **17:00 – 20:00 (cao điểm tối)** | 3 phút | **Tắc, 1–2 đoạn Tắc cứng** | Đông | Thông thoáng |
| 20:00 – 23:00 (tối) | 3 phút | Đông → Thông thoáng | Thông thoáng | Thông thoáng |
| 23:00 – 05:00 (đêm khuya) | 6 phút | **Thông thoáng** | Thông thoáng | Thông thoáng |

- **Ngõ / phố cổ không bao giờ tắc theo giờ**, chỉ tắc khi có sự kiện. Vì vậy luôn có **đường tránh**, nhưng ngõ giới hạn **30 km/h** và thường **dài hơn**.
- Mỗi ngày game, server **chọn ngẫu nhiên** đoạn nào bị Tắc / Tắc cứng trong số các đoạn đường chính. Không ngày nào giống ngày nào, nên người chơi phải xem bản đồ.

### 4.2. Thời tiết
- **Trời mưa**: mọi đoạn **tăng 1 mức tắc** (Thông thoáng → Đông, Đông → Tắc…). Tiền công vẫn ×1,25 như đã chốt.
- **Mưa to kéo dài**: 1–2 điểm trũng bị **ngập nước**.
  - Đi qua chỉ được **10 km/h**.
  - Xe số / xe ga có thể **chết máy**, phải dắt xe 20–30 m ra khỏi chỗ ngập (không mất tiền).
  - **PKL Cân Mọi Địa Hình** không bị chậm và không chết máy ở chỗ ngập.

### 4.3. Sự kiện ngẫu nhiên (chung server, không mất tiền để kích hoạt)
| Sự kiện | Ảnh hưởng | Thời gian | Tần suất gợi ý |
| --- | --- | --- | --- |
| **Xe chết máy giữa ngã tư** | 1 ngã tư lên **Tắc** | 1–2 phút | 1–2 lần / ngày game |
| **Xe tải rơi hàng** (thùng hoa quả, bao gạo… rơi ra đường) | 1 đoạn **Tắc cứng**, có NPC nhặt hàng | 1–2 phút | 1 lần / ngày game |
| **Đào đường / sửa ống nước** | 1 đoạn hẹp lại, **Đông** cả ngày game; có rào chắn và biển báo | 1 ngày game (24 phút) | Thỉnh thoảng |
| **Ngập nước sau mưa to** | Xem mục 4.2 | Hết mưa + 2 phút | Khi mưa to |
| **Cây đổ sau bão** (gắn với biến cố "sửa nhà sau bão") | Chặn 1 làn, **Tắc** | 3 phút | Hiếm |
| **Phố đi bộ cuối tuần** (tối thứ 6 – Chủ nhật, **theo lịch thật**) | Khu quanh Hồ Gươm **cấm xe**, phải đi vòng; đông người, nhiều hàng rong | Tối cuối tuần | Theo lịch |
| **CSGT lập chốt tạm** | Đoạn có chốt lên **Đông** | 2–3 phút | Theo đội tuần tra (Lộ trình v2, mục D4) |

- **Không** có tai nạn có người bị thương, không có cảnh va chạm mạnh, để giữ đúng nhãn **Mild**.
- Sự kiện được báo **ngay** trên bản đồ và đài phát thanh (mục 6).

---

## 5. Người chơi làm gì khi gặp tắc?
| Lựa chọn | Được | Mất |
| --- | --- | --- |
| **Cứ đi đường chính** | Đường ngắn nhất | Đi chậm, tốn thời gian, tốn năng lượng hơn |
| **Rẽ ngõ đi đường tránh** | Không tắc | Giới hạn 30 km/h, đường dài hơn |
| **Dừng nghỉ** (trà đá, mua nước mía của hàng rong đứng ngay chỗ tắc) | Hồi năng lượng, chờ đường thông | Mất thời gian giao đơn (nếu đang có đơn) |
| **Chọn đơn khác** | Nhận đơn có tuyến không đi qua đoạn tắc | Có thể ít tiền hơn |

- **Leo vỉa hè để lách**:
  - Ở các đoạn hay tắc, vỉa hè có **bậc cao / cột chắn**, xe không leo lên được.
  - Chỗ nào leo được thì CSGT **phạt "đi lên vỉa hè" 2% giá mua xe**.
  - Game không khuyến khích việc này.
- **Hàng rong trong dòng xe tắc** (nước mía, bánh mì): mua được ngay khi đang kẹt xe. Chi tiết vui, đúng chất phố Hà Nội.

---

## 6. Thông tin cho người chơi
- **Bản đồ trên điện thoại** tô màu từng đoạn 🟢 / 🟡 / 🔴 / 🟤, cập nhật mỗi vài giây.
- **Chỉ đường thông minh**: tự gợi ý **tuyến nhanh nhất theo tắc hiện tại** (không phải tuyến ngắn nhất), kèm thời gian dự kiến.
- **Thẻ đơn hàng** có cảnh báo, ví dụ: *"⚠️ Tuyến có đoạn Tắc (Cầu Giấy) — dự kiến +40 giây"*.
- **Đài phát thanh giao thông**:
  - Tên tự đặt là **"Đài Giao thông Phố"**, không dùng tên đài thật.
  - Có giọng đọc ngắn khi có sự kiện, ví dụ: *"Ngã tư Kim Liên đang ùn tắc do xe chết máy, bà con shipper chú ý đi đường tránh!"*.
- **Tin đồn ở quán trà đá**:
  - Chỉ nói về **đường tắc**, ví dụ: *"Chiều nay đường Nguyễn Trãi đào đường đấy, đi lối khác mà đi!"*. Phần thưởng cố định như cũ.
  - ❌ **Không có tin đồn vị trí chốt CSGT** (quyết định #30).

---

## 7. Công bằng với tiền công & thời gian
- **Thời gian cho phép của đơn** (Lộ trình v2, mục D5.4) được server tính **theo tốc độ thật trên từng đoạn tại lúc nhận đơn** (đã tính tắc). Đơn nhận trong giờ tắc tự có thêm thời gian.
- Tắc **phát sinh sau khi đã nhận đơn** (sự kiện ngẫu nhiên, mưa): server **cộng bù** phần thời gian bị chậm thêm, nên không ai bị trễ đơn oan.
- **Xăng tính theo km** (cộng thêm một chút khi nổ máy đứng yên, rất nhỏ), nên tắc không làm tốn xăng vô lý.
- **Năng lượng** tụt nhanh hơn **20%** khi đang ở đoạn Tắc / Tắc cứng (mệt vì kẹt xe). Đây là lý do để ghé quán trà đá.
- Đi đúng tuyến gợi ý mà vẫn trễ vì tắc thì **không bị trừ uy tín**.

---

## 8. Cân bằng kinh tế: ✅ ĐÃ CHỐT GIỮ HỆ SỐ GIỜ CAO ĐIỂM ×1,2

### Ảnh hưởng của tắc đường (đã tính toán)
- Nếu không có tắc: giờ cao điểm ×1,2 cộng với đêm khuya ×1,15 làm thu nhập trung bình cả ngày **cao hơn khung giờ bình thường khoảng 9%**.
- **Có tắc** (đường chính chậm khoảng 30–35% lúc cao điểm): mỗi phút giao được ít đơn hơn, nên phần cộng thêm **chỉ còn khoảng +3–4%**.
- Cộng thêm đặc tính hàng và thưởng món đặc biệt (khoảng +2–3%, chốt 20/11): tổng cộng khoảng **+5–7%** so với giờ bình thường.

| | Không có tắc | **Có tắc (đã chốt)** |
| --- | --- | --- |
| Hệ số giờ cao điểm | ×1,2 | **×1,2** (giữ nguyên) |
| Trần cộng dồn | ×1,4 | **×1,4** (giữ nguyên) |
| Tiền mỗi phút giờ cao điểm so với giờ thường | ≈ ×1,2 | **≈ ×1,0** (đi đường tránh khéo có thể nhỉnh hơn) |
| Thu nhập trung bình cả ngày so với giờ thường | ~+9% | **~+3–4%** (chưa tính thưởng hàng) |

### Tiến trình mua xe thực tế (✅ cập nhật theo giá xe mới 20/11, quyết định #27)
| Mua được (xe gốc) | Giá | **Thực tế (cộng dồn)** |
| --- | --- | --- |
| Xe máy đầu tiên (Chưa Có Bằng 50) | 180.000đ | **~22 phút** |
| Xe số (Lì Đòn) | 250.000đ | **~30 phút** |
| Xe ga tầm trung (Cốp Vô Cực) | 1,2 triệu | **~1,4 giờ** |
| Xe ga cao cấp (Sếp Ơi) | 4,5 triệu | **~3,3 giờ** |
| Phân khối lớn (Ngầu Lòi) | 15 triệu | **~6,6 giờ** |

*(Bản cũ 18/11, với giá xe 150k / 800k / 3 tr / 10 tr: xe số khoảng 18 phút, PKL khoảng 4,5 giờ. Đã thay bằng bảng trên.)*

### Ý nghĩa với lối chơi
- Giờ cao điểm **không còn là "giờ vàng kiếm tiền"** mà là **thử thách**.
  - Đơn trả cao hơn 20% nhưng đường tắc.
  - Người chơi **giỏi đọc bản đồ, đi đường tránh, dùng xe nhỏ để lách** sẽ kiếm được nhiều hơn.
  - Người đi thẳng vào chỗ tắc sẽ thấy không lời hơn giờ thường.
- **Đêm khuya** (×1,15, không tắc) trở thành khung giờ **dễ kiếm tiền nhất**, hợp với không khí "ship đêm".
- Nếu playtest cho thấy người chơi **né hẳn giờ cao điểm**, cân nhắc tăng nhẹ hệ số lên ×1,3.

---

## 9. Hình ảnh, âm thanh (cho có không khí)
- **Xe NPC trang trí**: xe máy chở hàng cồng kềnh, xe ôm, taxi, xe buýt. Tên và màu **tự đặt**, không có logo hãng thật.
- **Còi xe inh ỏi** to dần theo mức tắc; tiếng rao của hàng rong; khói xe nhẹ (hiệu ứng hạt mờ).
- Người chơi bị kẹt lâu thì nhân vật có **animation lau mồ hôi / thở dài**.
- Mưa kèm tắc: áo mưa đủ màu, đèn xe lấp lánh, đúng cảnh đặc trưng Hà Nội.

---

## 10. Kỹ thuật & hiệu năng
- **Server** (trong RoadGraphService / TrafficService):
  - giữ **mức tắc của từng đoạn**;
  - cập nhật theo đồng hồ thế giới và sự kiện;
  - gửi xuống client qua **Attribute trên từng đoạn** (nhẹ, tự đồng bộ).
- **Xe NPC trang trí tạo ở client**, không đồng bộ qua mạng:
  - Mỗi máy tự sinh xe NPC đơn giản: **Anchored, CanCollide = false**, di chuyển bằng CFrame theo làn.
  - Chỉ sinh **trong bán kính khoảng 150 m** quanh người chơi.
  - Giới hạn số xe NPC: **khoảng 25 trên điện thoại**, **khoảng 60 trên PC** (theo chất lượng đồ họa).
  - Xe NPC **không cản đường thật**, nên không ai bị kẹt cứng vì lỗi vật lý. Cảm giác tắc đến từ **giới hạn tốc độ** và hình ảnh.
- **VehicleController** (client):
  - đọc mức tắc của đoạn đang đi;
  - giới hạn tốc độ theo **hệ số lách của mẫu xe** và **đặc tính hàng đang chở**.
- **Server kiểm tra** tốc độ thực tế không vượt giới hạn quá khoảng 15% (chống hack).
- **Chỉ đường**: tìm tuyến trên road graph với **trọng số = thời gian** (theo mức tắc). Server tính khi tạo đơn, client tính khi hiển thị.

---

## 11. Chống hack
- Mức tắc, sự kiện, thời gian cho phép của đơn **do server quyết định**.
- Server đo tốc độ người chơi theo vị trí và thời gian. Nếu vượt giới hạn đoạn tắc quá nhiều thì coi như hack tốc độ: ghi log, không trả thưởng giao nhanh.
- Client không được tự báo "đoạn này thông thoáng".

---

## 12. Cần đo khi playtest
- Tốc độ trung bình thực tế trong giờ cao điểm (km/h) và **tiền mỗi phút giờ cao điểm so với giờ thường** (dự kiến hiện tại ≈ ×1,0).
- Tỉ lệ người chơi **đi đường tránh** so với **đi thẳng vào chỗ tắc**.
- Người chơi có **né hẳn giờ cao điểm** không, có **bực mình** không (ví dụ bỏ game lúc tắc cứng).
  - Nếu có: giảm thời lượng hoặc số đoạn Tắc cứng, hoặc tăng nhẹ hệ số cao điểm.

---

## 13. Việc cần làm (gắn vào Lộ trình v2)
- [ ] **Giai đoạn 1:**
  - mạng lưới đường có **đường chính + đường tránh song song** (ngõ, phố nhỏ) ở mọi đoạn hay tắc;
  - điểm trũng ngập nước;
  - khu phố đi bộ cuối tuần;
  - vỉa hè có bậc / cột chắn ở đoạn hay tắc.
- [ ] **Giai đoạn 3:**
  - VehicleController giới hạn tốc độ theo mức tắc và hệ số lách của mẫu xe;
  - chỉ đường theo tắc;
  - thời gian cho phép tính theo tắc.
- [ ] **Giai đoạn 4:** lịch tắc theo giờ, mưa +1 mức, sự kiện ngẫu nhiên, năng lượng tụt nhanh khi kẹt.
- [ ] **Giai đoạn 5:** xe NPC trang trí, hàng rong trong dòng xe tắc, rào chắn đào đường, đài phát thanh giao thông.
- [ ] **Giai đoạn 6:** bản đồ tô màu tắc, cảnh báo trên thẻ đơn, đo hiệu năng xe NPC trên điện thoại.
