# LỘ TRÌNH LÀM GAME SHIPSTORY — BẢN 2 (cập nhật 20/11/2026)

> Bản này thay cho "LỘ TRÌNH LÀM SHIPSTORY.docx" (đã xóa). Thay đổi chính: thêm Giai đoạn 0 (nền tảng kỹ thuật), đưa StreamingEnabled và điện thoại nhận đơn lên sớm, thay các cơ chế dễ bị Roblox gỡ game, thêm bảng kinh tế khởi điểm và checklist trước khi Public.
>
> **Bổ sung 18/11:**
> - Tính năng **Gara xe & Chợ xe cũ**: lên đời xe thì xe cũ vào gara, mang ra chợ bán lấy tiền (mục D2).
> - Chốt phương án **giữ chất vỉa hè Việt Nam mà không dùng thuốc lào / bia**: Quán trà đá chém gió, Quán ốc vỉa hè "1, 2, 3, Dô!", CSGT kiểm tra giấy tờ (mục B).
> - Tính năng **Biến cố đời sống & Tiệm cầm đồ**: cần tiền gấp (đóng trọ, bố mẹ ở quê ốm…) thì **cầm giấy tờ xe (cà vẹt)**. Xe vẫn chạy được nhưng phải lo CSGT kiểm tra (mục D3).
> - **CSGT tuần tra lưu động trên đường**, không có chốt cố định: đội tuần tra di chuyển, dừng lập chốt tạm, bắn tốc độ (mục D4).
> - **Tiền công theo quãng đường**: đơn xa trả nhiều hơn, đã tính toán và cân bằng khớp bảng thu nhập mục D (mục D5).
> - **Quy ước đơn vị chuẩn**: tốc độ **km/h**, quãng đường **km / m**, thời gian **giây / phút thực** (mục A2).
> - **Tách 2 đồng hồ** và chỉnh **1 ngày trong game = 24 phút thực** (1 phút thực = 1 giờ trong game). Ngày nối tiếp ngày, **chơi bao lâu tùy thích** (mục A2).
> - **Bỏ toàn bộ yêu đương / hẹn hò / người yêu** (Roblox cấm ở game thường), thay bằng **bạn thân & gia đình**. Tính năng **Rạp chiếu phim** có tài liệu riêng **"TÍNH NĂNG RẠP CHIẾU PHIM.md"** (mục B và D6).
> - **Chốt thêm:**
>   - bỏ A10, A7;
>   - lọ dầu gió đổi thành **khăn lạnh**;
>   - **"Sinh viên" / "Giám đốc vỡ nợ" thành giao diện nhân vật đặc biệt bán bằng Robux** (mục D7).
> - **Tắc đường** (tài liệu riêng **"TÍNH NĂNG TẮC ĐƯỜNG.md"**) và **Bom hàng** (tài liệu riêng **"TÍNH NĂNG BOM HÀNG.md"**): xem mục D5.6, D8.
> - **Hệ số giờ cao điểm giữ ×1,2.** Sau khi tính tắc đường, thu nhập trung bình cả ngày chỉ cao hơn khung giờ bình thường **khoảng 3–4%** (không còn khoảng 9%).
>
> **Bổ sung 20/11 (sau):**
> - **Nhãn mục tiêu: chỉ Mild.**
> - **Bỏ 3 Gamepass** Bình xăng lớn, Túi giữ nhiệt, x2 tiền công. Robux giờ chỉ dùng để mua đồ làm đẹp.
> - Rà soát tuân thủ Việt Nam: bỏ tin đồn chốt CSGT, CSGT mặc đồng phục cách điệu, bỏ quốc kỳ (quyết định #30, #31).
>
> **Bổ sung 20/11:**
> - **35 mẫu xe**, chia theo 5 cấp (tài liệu riêng **"TÍNH NĂNG DANH SÁCH XE.md"**).
> - **Giá xe giãn ra và tăng dần theo cấp.** Thời gian lên đời: xe máy đầu tiên khoảng **22 phút**, xe số gốc khoảng **30 phút**, xe ga tầm trung khoảng **1,4 giờ**, xe ga cao cấp khoảng **3,3 giờ**, **PKL khoảng 6,8 giờ** (mục D). Thay cho mốc khoảng 4,5 giờ cũ.
>
> *Tài liệu này là bản thảo luận phương án và đường đi của game, chưa viết code.*
>
> Tài liệu liên quan:
> - **"LỐI CHƠI v2.md"**: toàn bộ ý tưởng gốc đã đổi sang phương án an toàn.
> - **"TÍNH NĂNG RẠP CHIẾU PHIM.md"**, **"TÍNH NĂNG TẮC ĐƯỜNG.md"**, **"TÍNH NĂNG BOM HÀNG.md"**, **"TÍNH NĂNG 100 MÓN HÀNG SHIP.md"**, **"TÍNH NĂNG DANH SÁCH XE.md"**.
> - **"LƯU Ý KỸ THUẬT ROBLOX v2.md"**.
> - **"NHẬT KÝ QUYẾT ĐỊNH SHIPSTORY.md"**: mục lục và các quyết định đã chốt.

---

## A. TẦM NHÌN NGẮN GỌN (mini GDD)

- **Thể loại:** Simulator / Tycoon về đời sống shipper Hà Nội, nhiều người chơi (15–20 người/phòng).
- **Vòng chơi chính (core loop):**
  1. Nhận đơn trên điện thoại. Xem trước **quãng đường (km), tiền công, xăng ước tính, sao khách, đoạn tắc**.
  2. Chạy xe tới quán lấy hàng.
  3. Giao tới nhà khách. Có thể phải leo cầu thang bộ, có thể bị bom hàng.
  4. Nhận tiền và EXP.
  5. Tiêu tiền: xăng, ăn uống, tiền trọ, gửi tiền về nhà.
  6. Tích lũy đủ tiền để **tự mua** xe tốt hơn. **Xe mới mở khóa loại đơn giá trị hơn và đi xa hơn.**
  7. Bán xe cũ ở Chợ xe cũ để bù tiền.
- **Áp lực đời sống:**
  - Tiền trọ đến hạn, **tin nhắn từ quê** (bố mẹ ốm, em đóng học phí…).
  - Thiếu tiền thì có thể **cầm giấy tờ xe** để lấy tiền ngay.
  - Vừa chạy đơn vừa để ý **CSGT tuần tra lưu động**; cày đủ tiền thì chuộc giấy tờ lại.
- **Vòng chơi phụ:**
  - Quán trà đá chém gió: hồi năng lượng, nghe tin đồn đơn giá cao, tin đồn đường tắc. (Đã bỏ tin đồn vị trí CSGT ngày 20/11, xem quyết định #30.)
  - Quán ốc vỉa hè đi nhóm.
  - Nhiệm vụ NPC (Anh Mười, Anh Bảy, **bạn thân**…), huy hiệu, bảng điện tử vinh danh.
  - **Đi chơi với bạn thân / hội bạn / gia đình**: xem phim ở rạp, **mua quà cho bạn thân và bố mẹ**.
  - **Giao diện nhân vật**: miễn phí, mở bằng nhiệm vụ, hoặc loại đặc biệt mua bằng Robux.
  - Du lịch, từ thiện, mini-game hội chợ.
- **Nhãn nội dung mục tiêu: chỉ Mild** (✅ chốt 20/11, quyết định #31).
  - Game nhãn Mild được hiện cho **Roblox Kids (5–8 tuổi)** và **Roblox Select (9–15 tuổi)**.
  - Nhãn Moderate thì mất nhóm người chơi nhỏ tuổi nhất.
  - **Mild cho phép:** hài hước thô nhẹ (giấy vệ sinh, mắm tôm, sầu riêng…), bạo lực hoạt hình nhẹ (game này không có).
  - **Để giữ được Mild, không được có:**
    - yêu đương;
    - rượu bia;
    - nội dung cờ bạc (kể cả loại không chơi được);
    - ngôn ngữ mạnh;
    - không gian riêng tư;
    - và **không được biến game thành "khu giao lưu" là chính**.
  - Quán ốc, rạp phim chỉ là tính năng phụ bên cạnh vòng chơi ship hàng.
  - Khi điền Maturity & Compliance Questionnaire phải trả lời trung thực.
- **Ngôn ngữ:** Tiếng Việt là chính. Chuẩn bị sẵn LocalizationTable để sau này thêm tiếng Anh.
- **Thiết bị ưu tiên:** Điện thoại tầm trung, nên mọi tính năng phải test trên mobile từ sớm.

---

## A2. QUY ƯỚC ĐƠN VỊ & THỜI GIAN

### 1. Chiều dài & tốc độ (theo tỉ lệ chuẩn của Roblox)
- **1 stud = 0,28 m (28 cm)**, theo tỉ lệ chính thức trong tài liệu Roblox (Roblox Units).
  - 100 studs = 28 m · 1.000 studs = 280 m · **1 km ≈ 3.571 studs**.
- **Tốc độ:** 1 m/s = 3,57 studs/s, nên **1 stud/s ≈ 1,008 km/h ≈ 1 km/h**.
  - Rất tiện: tốc độ xe tính bằng studs/s **gần như bằng đúng** số km/h hiển thị cho người chơi.
- **Trong code** vẫn dùng studs (đơn vị gốc của Roblox). **Mọi chỗ hiển thị cho người chơi** đổi sang **m / km / km/h**.

### 2. Hai đồng hồ riêng biệt (quan trọng)

> **Không phải chơi 20 phút rồi thoát.** 1 "ngày" trong game chỉ là **vòng sáng → trưa → tối → đêm** để phố xá đổi cảnh. Hết đêm thì sang **sáng hôm sau**, cứ thế lặp lại liên tục. Người chơi **chơi bao lâu tùy thích**, thoát lúc nào cũng được.

| | **Đồng hồ thế giới** | **Đồng hồ cá nhân** |
| --- | --- | --- |
| Dùng cho | Sáng / trưa / tối / đêm, giờ cao điểm, **tắc đường**, đèn đường, mưa, suất chiếu phim | Tiền trọ, hạn chuộc giấy tờ, lãi cầm đồ, biến cố từ quê, phí lưu bãi, ký gửi |
| Của ai | **Chung cả server**: mọi người cùng thấy trời tối cùng lúc | **Riêng từng người chơi** |
| Khi nào chạy | Luôn chạy khi server mở | **Chỉ chạy khi người chơi đang online**; thoát game là dừng |
| Đơn vị hiển thị | Giờ trong game (vd 18:30) | **Đếm ngược phút:giây thực** |
| Lưu dữ liệu | Không cần | Lưu trong Profile (thời gian chơi đã tích lũy) |

*Lý do phải tách: ngày/đêm là chung cả server nên không thể dừng riêng cho từng người. Còn hạn nợ thì phải dừng khi người chơi offline, để không ai bị phạt oan khi đi ngủ.*

### 3. Độ dài 1 ngày trong game: chọn **24 phút thực**
| Phương án | 1 phút thực = | Ban đêm (18:00–06:00) dài | Nhận xét |
| --- | --- | --- | --- |
| 20 phút / ngày (bản cũ) | 1 giờ 12 phút game | 10 phút | Đổi cảnh nhanh, nhưng giờ cao điểm quá ngắn (khoảng 1 phút 40 giây), số lẻ khó nhớ |
| **24 phút / ngày (chọn)** | **1 giờ game** | **12 phút** | **Dễ nhớ, dễ hiển thị**; 1 phiên chơi 20–30 phút thấy đủ cả ngày lẫn đêm |
| 48 phút / ngày | 30 phút game | 24 phút | Ngày dài, nhưng người chơi phiên ngắn (10–20 phút) dễ chỉ thấy ban ngày, không thấy không khí "ship đêm" |

**Lịch 1 ngày (24 phút thực):**
| Giờ trong game | Thời gian thực | Khung | Ảnh hưởng |
| --- | --- | --- | --- |
| 05:00 – 10:00 | 5 phút | Sáng | Bình thường (đường chính hơi đông 07:00–09:00) |
| 10:00 – 13:00 | 3 phút | **Cao điểm trưa** | Tiền công ×1,20 · đường chính **Đông**, vài đoạn **Tắc** |
| 13:00 – 17:00 | 4 phút | Chiều | Bình thường |
| 17:00 – 20:00 | 3 phút | **Cao điểm tối** (lên đèn) | Tiền công ×1,20 · đường chính **Tắc**, 1–2 đoạn **Tắc cứng** |
| 20:00 – 23:00 | 3 phút | Tối | Bình thường |
| 23:00 – 05:00 | 6 phút | **Đêm khuya** | Tiền công ×1,15, đường vắng, không tắc |

- **Mưa** là sự kiện thời tiết chung server, xuất hiện ngẫu nhiên vài phút. Không trả tiền gì để kích hoạt, nên không dính chính sách may rủi. Mưa làm **tắc thêm 1 mức**.
- **"Ngày làm shipper thứ N"**: điện thoại hiện số ngày theo **thời gian chơi cá nhân** (mỗi 24 phút chơi = 1 ngày). Chỉ để tạo cảm giác hành trình, không ảnh hưởng gameplay.
- Phần thưởng đăng nhập hằng ngày (nếu làm) tính theo **ngày lịch thật**, tách khỏi cả 2 đồng hồ trên.
- **Món hàng theo mùa** (Tết, Trung thu…) chạy theo **ngày thật**, giờ Việt Nam ("TÍNH NĂNG 100 MÓN HÀNG SHIP.md").

### 4. Các mốc thời gian (đồng hồ cá nhân, tính bằng phút chơi thực)
| Mốc | **Thời gian chơi thực** |
| --- | --- |
| Kỳ đóng tiền trọ | **60 phút** |
| Chủ trọ nhắc trước / ân hạn tiền trọ | **20 phút** |
| Hạn chuộc giấy tờ xe | **60 phút** (+20 phút ân hạn) |
| Đóng lãi gia hạn | **+60 phút** |
| Lãi cầm giấy tờ | **5% mỗi 20 phút** |
| Biến cố bố/mẹ ốm | **40 phút** |
| Biến cố học phí / sửa nhà | **60 phút** |
| Hiệu ứng "Tinh thần tốt" / "Lo lắng" | **20 phút** |
| Xe ở bãi giữ trước khi tính phí lưu bãi | **40 phút** |
| Chờ ký gửi bán hộ | **20 phút** |
| Thưởng tin đồn quán trà đá | **5 phút** |
| Miễn kiểm tra sau khi bị CSGT kiểm tra | **3 phút** |
| CSGT đứng chốt tạm | **2–3 phút** |
| Nước tăng lực | **30 giây** |
| Khăn lạnh: thời gian chờ giữa 2 lần dùng | **60 giây** |
| Xem 1 bộ phim ở rạp | **khoảng 1 phút 30 giây** |
| Hiệu ứng "Thư giãn" sau khi xem phim | **10 phút** (vé VIP 15 phút) |
| Bạn thân cho mượn tiền (không lãi): hạn trả | **60 phút** |
| Bị bom hàng: tối đa mất ở cửa nhà khách (gọi, gọi lại) | **khoảng 30 giây** |
| Mang hàng bị bom trả về quán (tùy chọn) | **trong 3 phút** |
| Lái thử xe ở cửa hàng | **60 giây** |

*Các mốc trên **không phụ thuộc** độ dài ngày/đêm, nên sau này muốn đổi 24 phút thành số khác cũng không phải sửa kinh tế.*

### 5. Kích thước bản đồ (✅ đổi 20/11, quyết định #41)
- **Khu 1 – Hồ Gươm & Phố cổ** làm trước, **đúng tỉ lệ thật (1:1)**, theo dữ liệu OpenStreetMap.
  - **Ranh giới:**
    - Bắc: **Chợ Đồng Xuân**.
    - Nam: **Tràng Tiền – Hàng Khay**.
    - Tây: **Phùng Hưng – Hàng Bông**.
    - Đông: **Trần Quang Khải**.
  - ~~Rộng khoảng 1 × 1,6 km~~ → **đo thật (21/11, #52): khoảng 1,75 × 1,85 km (≈ 6.250 × 6.600 studs), tuyến dài nhất khoảng 2,2 km.** Chủ dự án chọn giữ đúng thật; dải quãng đường và tiền công mục D5 sẽ chỉnh lại sau khi lái thử (bước 1.8).
- **Khu sau (Cầu Giấy…):** cũng làm đúng tỉ lệ thật trong khu. Nối giữa các khu bằng **một đoạn đường liên khu rút gọn**, không làm đủ 7 km như ngoài đời.
- *Thay cho quyết định cũ "thu nhỏ cả bản đồ khoảng 1/4".*

---

## B. BẢNG THAY THẾ NỘI DUNG DỄ BỊ GỠ GAME

### Kết luận chính sách (đã kiểm tra 18/11/2026)
- **Thuốc lào / điếu cày:** cấm ở **mọi** nhãn, kể cả Restricted 18+.
  - Cấm luôn cả **dụng cụ hút**, nên đặt cái điếu cày làm đồ trang trí cũng vi phạm.
  - Đổi tên hay đổi hình khói không giúp được.
- **Bia / quán nhậu:** chỉ được ở nhãn **Restricted** (người lớn đã xác minh tuổi; Help Center hiện ghi 18+).
  - Chỉ cần **nhắc tới** rượu bia, hoặc có **địa điểm bán rượu bia**, là phải khai báo.
  - Game Restricted không hạ nhãn được, nên sẽ mất gần hết người chơi học sinh.
- **Sản phẩm thuốc:** Community Standards cấm nội dung về **chất bị kiểm soát, gồm cả sản phẩm dược phẩm**.
  - **Không** dùng dầu gió, thuốc, cao dán, thuốc bổ… làm vật phẩm.
  - Hồi sức bằng **đồ ăn, nước uống, khăn lạnh, nghỉ ngơi**.
- **Yêu đương / hẹn hò / người yêu:** Roblox **cấm khắc họa quan hệ yêu đương** ở game thường.
  - Bao gồm animation nắm tay, hôn, cử chỉ lãng mạn, và **các sự kiện như hẹn hò, đám cưới**.
  - Chỉ nhãn **Restricted** mới cho phép một số chủ đề lãng mạn.
  - Vì vậy **bỏ hoàn toàn**, thay bằng **bạn thân & gia đình**.
- **Không gian riêng tư / khu giao lưu:** khu giao lưu là chính và không gian riêng tư đều đẩy game lên nhãn **Moderate** trở lên. Mục tiêu là **Mild**, nên cả hai đều không được có (quyết định #31).
  - Phòng kín riêng cho vài người (phòng ngủ, phòng chiếu riêng…) sẽ đẩy game lên nhãn cao hơn.
  - Vì vậy **mọi khu giao lưu trong game (quán, rạp, nhà trọ) phải là không gian chung**.
- **Nếu sau này vẫn muốn có bia:** làm **một game riêng bản 18+**, tách hẳn khỏi game chính (không khuyến khích lúc đầu).
  - Kể cả bản 18+ cũng **bỏ** cơ chế "uống bia chạy nhanh hơn", vì nó khuyến khích lái xe khi say.

### Bảng thay thế

| Nội dung cũ | Thay bằng | Giữ được gì |
| --- | --- | --- |
| Rít điếu cày / thuốc lào → say, đi chậm (**đã làm xong, cần gỡ**) | **Quán trà đá chém gió**: ngồi ghế nhựa, uống trà đá (3.000đ) hoặc trà đá + cắn hạt hướng dương (8.000đ) để hồi năng lượng. Gói có hướng dương được nghe **tin đồn** (đơn giá cao, đường tắc). **Không có tin đồn vị trí CSGT.** | Đúng chất quán trà đá Hà Nội, có công dụng gameplay |
| Quán nhậu | **Quán ốc / lẩu vỉa hè**: ghế nhựa đỏ xanh, mồi ốc luộc, nem chua rán, lạc rang | Không khí cả hội ngồi vỉa hè; cơ chế chia hóa đơn (có giới hạn chống phá, xem mục E) |
| Cốc bia | **Trà chanh / trà đá / nước mía** cốc nhựa có đá, với màn cụng ly **"1, 2, 3, Dô!"** (animation + âm thanh) | Nghi thức cụng ly tập thể |
| Uống bia → tăng tốc | **Nước tăng lực Sấm Sét**: tăng tốc 30 giây, hết tác dụng thì mệt hơn | Có lợi có hại, phải chọn lúc dùng |
| Công an thổi nồng độ cồn | **CSGT tuần tra lưu động**: kiểm tra mũ bảo hiểm, bằng lái, giấy tờ xe; bắn tốc độ; phạt vượt đèn đỏ. Phải **có bằng lái** mới được đi xe máy (trừ xe 50 cc). Đang **cầm giấy tờ xe** mà bị kiểm tra thì bị phạt / tạm giữ xe (mục D3, D4) | Cảnh bị tuýt còi rất Việt Nam, thêm 1 mốc tiến trình |
| **Lọ dầu gió** | **Khăn lạnh** (5.000đ, mua ở tạp hóa / quán trà đá): +10 năng lượng, dùng được cả khi đang trên xe, chờ 60 giây giữa 2 lần | Món "hồi tỉnh" rẻ tiền, đúng chất vỉa hè |
| **A10, A7** | **Bỏ** | |
| **Mua quà cho người yêu** | **Mua quà cho bạn thân** (tăng điểm tình bạn) và **gửi quà về cho bố mẹ** (tăng điểm Hiếu thảo) | Vẫn có lý do tiêu tiền cho người thân |
| **Rủ người yêu đi xem phim** | **Đi xem phim với bạn thân (NPC) / hội bạn trong server / bố mẹ lên thăm** (tài liệu riêng "TÍNH NĂNG RẠP CHIẾU PHIM.md") | Vẫn có buổi đi chơi tối sau giờ chạy ship |
| **Hẹn hò, tình cảm đôi lứa** | **Tình bạn & gia đình**: điểm tình bạn với NPC bạn thân, điểm Hiếu thảo với bố mẹ, nhiệm vụ và câu chuyện theo các mốc điểm | Cảm xúc, có người đồng hành, có câu chuyện |
| Tôm cua cá ở chợ | **Trò hội chợ không đặt cược**: ném vòng, bắn bóng bay, đập thú, thưởng vé đổi quà | Không khí chợ phiên |
| Túi mù xe | **Mở bằng điểm nhiệm vụ** (không liên quan Robux). Nếu sau này dính Robux trực tiếp hay gián tiếp: công bố tỉ lệ %, dùng PolicyService, cấm trao đổi | |
| Hoàn cảnh "Sinh viên / Giám đốc vỡ nợ" | **Giao diện nhân vật đặc biệt**, **mua thẳng** bằng Robux hoặc có trong **Túi mù Shipper** (công bố tỉ lệ). **Chỉ thay ngoại hình và câu chuyện, không tăng tiền** (mục D7) | Có hàng để bán mà không "trả tiền để thắng" |
| Mã giảm giá mua hàng thật trên page | Tạm bỏ. Nếu sau này hợp tác nhãn hàng thì làm theo Advertising Standards của Roblox | |
| Xe thương binh | **Xe ba gác / xe lôi / xe Vespa cổ** (tên trong game: "Hoài Cổ Bạch Bạch") | |
| Bơi ở Hồ Gươm | Cân nhắc chuyển sang **hồ Tây / bể bơi công cộng** | |

### Lưu ý khi làm các quán vỉa hè
- **Cốc trà chanh không được trông giống bia**: tránh màu vàng có bọt trắng, tránh vỏ chai xanh / thùng két. Kiểm duyệt dựa vào hình ảnh.
- **Không dùng các chữ "nhậu", "bia", "say", "rượu"** trong tên quán, biển hiệu, câu thoại, âm thanh.
- **Không có điếu cày, bật lửa, gạt tàn, lọ thuốc / dầu gió** trên bàn quán.
- Tin đồn ở quán trà đá chỉ khác nhau về **nội dung**, phần thưởng luôn **cố định**. Nhờ vậy nó không phải vật phẩm ngẫu nhiên trả phí, dù tiền VNĐ có bán bằng Robux.

### Lưu ý khi làm NPC, khu giao lưu & quan hệ giữa các nhân vật
- **Câu thoại NPC bạn thân giữ giọng bạn bè** ("mày – tao", "ông – tôi", "bà – tôi").
  - **Không** tán tỉnh, không khen ngoại hình theo kiểu lãng mạn, không xưng "anh – em" kiểu người yêu.
- **Không có** các từ "người yêu", "hẹn hò", "crush", "date", "thả thính" trong câu thoại, nhiệm vụ, tên vật phẩm, tên huy hiệu.
- **Không có** ghế đôi, bàn đôi trang trí trái tim, animation **nắm tay / khoác vai / tựa vai / ôm / hôn**, cả giữa NPC với người chơi và giữa người chơi với nhau.
- **Tương tác giữa người chơi chỉ là kiểu bạn bè**: vỗ tay, cười, đập tay, cụng ly trà chanh, chia bỏng.
- **Không làm phòng kín riêng** cho vài người (phòng chiếu riêng, phòng VIP đóng cửa, phòng ngủ cho khách vào).
  - Phòng trọ của người chơi chỉ để **ngủ hồi năng lượng / gara**, **không mời người chơi khác vào**.
- Quà tặng bạn thân / bố mẹ là **đồ thường ngày** (bánh, hoa quả, áo, mũ bảo hiểm mới…). **Không** có hoa hồng, nhẫn, socola trái tim.
- Câu thoại **khách bom hàng** hài, nhẹ nhàng, **không** xúc phạm, không chửi bới.

### Đổi tên thương hiệu thật → tên tự đặt

| Tên thật | Tên trong game (gợi ý) |
| --- | --- |
| Highlands Coffee | Cà phê Cao Nguyên |
| Vincom CGV | Trung tâm thương mại + Rạp chiếu phim Trung Tâm |
| Bánh mì Paparoti | Tiệm bánh Mũ Nâu |
| Bánh mì Tâm Cúc | Bánh mì Phố Cổ |
| Trà sữa Coco | Trà sữa Dừa Xanh |
| Bò Húc | Nước tăng lực Sấm Sét |
| Coca-Cola / Pepsi | Nước ngọt có ga / nước cô-la (không logo, không màu lon giống thật) |
| **Mọi tên xe thật** (Thống Nhất, Dream, Wave, Cub, Future, Sirius, Exciter, Winner, Raider, Lead, Vision, Air Blade, SH, SH Mode, Liberty, Vespa, Minsk…) | **35 tên xe tự đặt**, xem bảng ở **"TÍNH NĂNG DANH SÁCH XE.md"**. Ví dụ: Chiến Mã Của Bố, Lì Đòn, Ăn Ít Xăng, Cốp Vô Cực, Nhẹ Tênh, Sếp Ơi, Êm Ái Sang Chảnh, Ngầu Lòi |
| Đài VOV Giao thông | Đài Giao thông Phố |

- Địa danh (Hồ Gươm, Chợ Đồng Xuân, cầu Thê Húc, Hàng Ngang – Hàng Đào, Cầu Giấy) dùng bình thường.
- **Không** dùng logo thật, kiểu chữ thật, màu nhận diện y hệt.
- **Mô hình xe** không có logo, tem hay mặt nạ đèn y hệt xe thật.
- **Phim chiếu ở rạp** phải là phim **tự đặt tên, tự dựng**. Không chiếu trailer, poster, nhạc phim thật.
- **Đồng phục giao diện "Sinh viên"** không dùng logo / tên trường thật.
- **Xe NPC trang trí** (taxi, xe buýt) không dùng logo hãng thật.

---

## C0. ✅ BẢN 1.0 & CÁC BẢN CẬP NHẬT (chốt 20/11, quyết định #48, #49)
*Thứ tự làm chi tiết từng bước nằm ở tài liệu riêng **"KẾ HOẠCH LÀM GAME THEO TỪNG BẢN.md"**. Các giai đoạn 0–7 dưới đây là danh sách việc **đầy đủ** của cả game. Bản 1.0 chỉ làm phần ghi trong tài liệu kế hoạch.*

| Bản | Nội dung chính |
| --- | --- |
| **1.0 – Ra mắt** | Khu 1; vòng ship; app Ship Phố; **19 xe cấp 1–3**; **40 món**; xăng, sạc, vá xe, trà đá, đồ shipper; tắc đường; **CSGT cơ bản (chỉ phạt tiền)**; Gara + **Chợ xe cũ cơ bản**; bom hàng; nhiệm vụ ngày / tuần; âm thanh phố; khung chụp ảnh; Shipper của tuần; đồ Robux **mua thẳng** (kèm biển số đẹp) |
| **1.1 – Ship cùng hội bạn** | **Đơn đội**; **ô "?"**; thêm 10 món; sự kiện Tuần lễ Trà Sữa |
| **1.2 – Lên đời** | **Cấp 4–5**, bằng A; đủ 100 món; **Tiệm Ship của bạn** (Tycoon) |
| **1.3 – Đời shipper** | Cầm đồ & biến cố; CSGT tạm giữ xe; bạn thân; rạp phim; quán ốc; Phố Phường |
| **1.4 – Bốn mùa Hà Nội** | Sự kiện Tết; thời tiết theo mùa; **hội shipper**; ký gửi, rửa xe |
| **2.0 – Khu 2 Cầu Giấy** | Bản đồ mới, đơn liên khu |

**Bắt buộc có ngay từ Bản 1.0** (kỹ thuật & an toàn):
- **Cài đặt "Hiệu ứng"** (Thấp / Vừa / Cao): giảm hạt, số xe NPC trang trí, bóng đổ cho điện thoại yếu. Thanh chất lượng đồ họa có sẵn của Roblox vẫn giữ.
- **Nhà ống ở xa hiển thị giản lược**, bằng tính năng giảm chi tiết theo khoảng cách của Roblox.
- **Chat:** dùng chat có sẵn của Roblox (tự lọc). Mọi chữ do người chơi gõ mà hiện cho người khác (ví dụ tên hội sau này) phải qua bộ lọc chữ của Roblox.

## C. 8 GIAI ĐOẠN

### Giai đoạn 0: Nền tảng kỹ thuật & bảo mật (MỚI, làm trước tiên)
- [x] Bảo mật tài khoản: đổi mật khẩu, tạo lại mã dự phòng 2FA, không lưu mật khẩu trong tài liệu. ✅ *Xong 20/11.*
- [ ] Bật **Script Sync** (có sẵn trong Studio) + **GitHub Desktop**: lưu code thành file trên máy, đẩy lên GitHub private. Đưa code đã làm (Anh Mười, Anh Bảy, hiệu ứng điếu cày) vào kho. *(Thay Rojo, quyết định #50.)*
- [ ] Bật **StreamingEnabled** ngay bây giờ.
  - Quy ước: mọi LocalScript dùng `WaitForChild` và viết an toàn với StreamingEnabled.
  - Đặt `ModelStreamingMode = Persistent` cho xe của người chơi và các điểm giao nhận quan trọng.
- [ ] Chốt **cấu trúc Explorer chuẩn**:
  - `ServerScriptService/Services/`:
    - DataService, OrderService, RoadGraphService, **TrafficService** (mức tắc từng đoạn).
    - VehicleService (**bảng thông số 35 xe**), EconomyService.
    - UsedMarketService, PawnService, LifeEventService, TrafficPoliceService.
    - WorldClockService (ngày/đêm, mưa), PlaytimeService (đồng hồ cá nhân), **SeasonService** (món theo mùa theo ngày thật).
    - TraDaService, CinemaService, FriendshipService (điểm tình bạn, điểm Hiếu thảo), AppearanceService (giao diện nhân vật).
    - MonetizationService (Gamepass, Developer Product)…
  - `ReplicatedStorage/Shared/`: Config, Types, Util (**có hàm đổi đơn vị studs ↔ m/km/km/h dùng chung**).
  - `ReplicatedStorage/Remotes/`.
  - `StarterPlayer/StarterPlayerScripts/Controllers/`: UIController, VehicleController, **TrafficVisualController** (xe NPC trang trí)…
- [ ] Quy ước Remote an toàn: server kiểm tra kiểu dữ liệu, giới hạn tần suất (rate limit), không bao giờ tin số tiền / giá / quãng đường do client gửi.
- [ ] Bật bản nháp **Content Maturity Questionnaire** để biết trước nhãn sẽ nhận.

### Giai đoạn 1: Mặt bằng & giao thông thô
- [ ] **Khu 1 – Hồ Gươm & Phố cổ** đúng tỉ lệ thật (mục A2.5, quyết định #41). Có vỉa hè, ngã tư, đèn tín hiệu (dùng cho luật CSGT).
  - **Nguồn dữ liệu:** OpenStreetMap. Anh xuất file `.osm` gửi e. E lọc giữ khoảng 40 phố chính và **khoảng 25–35 ngõ / đường nhỏ**, vẽ sơ đồ để anh duyệt, rồi dựng khối thô. ✅ 21/11 (#52): đã duyệt **giữ hết 113 phố thật (41 lớn + 72 nhỏ), 18 ngõ thông, 5 ngõ cụt**.
  - Ghi trong Credits: "Dữ liệu bản đồ © OpenStreetMap contributors". Chỉ ghi chữ, không gắn link.
  - **Không** dùng ảnh Google Maps.
  - Tên phố thật dùng được. Tên cửa hàng thật thì không.
  - Tháp Rùa, Đền Ngọc Sơn, Nhà thờ Lớn, tượng đài chỉ làm cảnh nhìn từ xa: không làm điểm giao hàng, không có đồ cúng, không có hoạt động tôn giáo.
  - Nhà ống dùng khoảng **8–10 mẫu dựng sẵn**, lặp lại cho nhẹ máy.
- [ ] 🆕 **Ngõ cụt đặc sản Hà Nội** (quyết định #41):
  - **Số lượng ít:** khoảng **4–6 ngõ cụt** trong Khu 1, chiếm khoảng 15% số ngõ.
  - **Ngắn:** sâu tối đa khoảng 60 m (≈ 215 studs), cuối ngõ có **chỗ quay đầu xe**.
  - **Chỉ đường "dính" ngõ cụt rất hiếm:**
    - Điện thoại thỉnh thoảng dẫn vào ngõ cụt có ghi chú "bản đồ chưa cập nhật".
    - Tối đa **1 lần mỗi 10 đơn**.
    - **Không** xảy ra với người mới (15 phút đầu), đơn gấp ⏰, hàng sống 🐔.
  - **Không bị thiệt:**
    - Bị dẫn nhầm thì thời gian cho phép **tự động được cộng bù** (server biết ngõ nào là ngõ cụt).
    - Đi vào ngõ cụt một lần thì ngõ đó **được đánh dấu vĩnh viễn** trên bản đồ của người chơi, lần sau chỉ đường không dẫn vào nữa.
  - **Cho vui:**
    - Câu thoại hài khi vào ngõ cụt (ví dụ "Ơ… tường?!").
    - Huy hiệu **"Thổ địa phố cổ"** khi đã biết hết ngõ cụt.
    - Vài ngõ cụt có **lối đi bộ / bậc thang** xuyên sang phố khác: xe không qua được, phải xuống xe đi bộ giao hàng.
  - **Đường tránh tắc luôn là ngõ thông**, không bao giờ là ngõ cụt.
- [ ] **Kích thước bản đồ đủ cho 4 dải quãng đường** (mục D5):
  - Tuyến giao dài nhất khoảng **1,5–1,7 km (≈ 5.500–6.000 studs)**.
  - Mỗi khu có quán và nhà khách để tạo đủ đơn **Gần / Trung bình / Xa / Liên khu**.
- [ ] **Mạng lưới đường (road graph)**: đánh dấu nút giao lộ và các đoạn đường nối nhau.
  - Server dùng nó để tính **quãng đường theo đường đi thật**, không đo đường chim bay.
  - Dùng chung cho chỉ đường trên điện thoại, tuyến tuần tra CSGT và **mức tắc từng đoạn**.
- [ ] Các hạng mục đường xá cho tắc đường ("TÍNH NĂNG TẮC ĐƯỜNG.md"):
  - **Đường chính + đường tránh song song** (ngõ, phố nhỏ) ở mọi đoạn hay tắc.
  - **Điểm trũng** ngập nước khi mưa to.
  - **Khu phố đi bộ cuối tuần** quanh Hồ Gươm.
  - Vỉa hè có **bậc / cột chắn** ở các đoạn hay tắc.
- [ ] Gắn **giới hạn tốc độ (km/h)** cho từng loại đường (mục D4).
- [ ] Cây xăng, **trạm sạc xe điện**, quán lấy hàng và điểm giao hàng **phân bố đều 2 khu** (có nhà tập thể nhiều tầng phải leo cầu thang).
- [ ] Khối thô **Chợ xe cũ** (gợi ý gần khu Chợ Đồng Xuân / phố cổ), **Gara xe** ở nhà trọ, **Cửa hàng xe** (có khu lái thử) và **Trung tâm sát hạch** (thi bằng lái).
- [ ] Khối thô **Tiệm cầm đồ** (gần Chợ xe cũ) và **Bãi giữ xe CSGT**.
- [ ] Khối thô **Rạp chiếu phim Trung Tâm** (gần Hồ Gươm) và bãi giữ xe của rạp. Chỉ có **1 phòng chiếu chung lớn**, không có phòng chiếu riêng.
- [ ] Dựng hạ tầng cho CSGT (mục D4):
  - **Mạng lưới điểm đường đi (waypoints)** cho đội tuần tra.
  - Danh sách **điểm được phép lập chốt tạm** (lề đường rộng, gần ngã tư).
  - Đánh dấu **vùng an toàn** không có CSGT.
  - Đảm bảo luôn có **ngõ / đường nhỏ song song** để người chơi đi vòng.
- [ ] Khối thô **Quán trà đá** (2–3 điểm trên tuyến ship) và **Quán ốc vỉa hè**.
- [ ] 🆕 (20/11, quyết định #40) Khối thô các điểm phụ trợ:
  - **Hàng vá xe vỉa hè**: 3–4 điểm ở đầu ngõ.
  - **Cửa hàng đồ shipper**: 1 điểm mỗi khu.
  - **Tiệm rửa xe**: 1–2 điểm.
  - **Điểm trú mưa gầm cầu vượt**: 1–2 điểm.
  - **Gốc cây chờ đơn**: 2 điểm, có bảng đơn chung.
  - **Ổ sạc trong gara nhà trọ**.
  - Tên đặt chung chung, không dùng tên hay logo hãng thật (ví dụ "Cây xăng Phố", "Trạm sạc Xanh").
- [ ] Dựng khối thô (greybox) trước, chưa trang trí. Test chạy xe đạp và xe máy trên điện thoại, **đo tốc độ trung bình thực tế (km/h)** từng cấp xe để chỉnh lại mục D5.

### Giai đoạn 2: Dữ liệu & ví tiền
- [ ] **ProfileStore** (hoặc DataStore có khóa phiên), lưu:
  - tiền VNĐ, EXP, cấp shipper, xe sở hữu, huy hiệu, số đơn đã giao, **tổng số km đã chạy**, bằng lái;
  - **điểm tình bạn với NPC bạn thân**, **điểm Hiếu thảo**, album ảnh check-in;
  - **giao diện đã mở khóa và giao diện đang dùng**;
  - **"Sổ tay shipper"** (số lần bị bom, cứu đơn, món hàng đã giao…), thống kê.
- [ ] **Mỗi chiếc xe lưu thành 1 bản ghi riêng có mã định danh (UID)**, kèm **trạng thái giấy tờ** và **mức pin / xăng**. Gara, Chợ xe cũ, Tiệm cầm đồ và CSGT đều cần dữ liệu này.
- [ ] Lưu **tổng thời gian chơi online (đồng hồ cá nhân)**.
  - Dùng cho tiền trọ, hạn chuộc giấy tờ, hạn biến cố, thời gian tạm giữ xe, hạn trả tiền mượn bạn thân.
  - Mọi hạn lưu dưới dạng "mốc thời gian chơi", không phải giờ thật.
- [ ] Lưu khoản cầm giấy tờ đang mở, số lần bị CSGT kiểm tra trong kỳ cầm, xe đang bị tạm giữ, biến cố đang chờ, kỳ trọ tiếp theo, khoản mượn bạn thân.
- [ ] Lưu **sao uy tín của khách NPC**: đây là dữ liệu thế giới, lưu ở server; khách từng bom hàng bị tụt sao.
- [ ] Lưu tự động định kỳ và khi gọi `game:BindToClose`. Có **số phiên bản dữ liệu** để nâng cấp cấu trúc sau này.
- [ ] Mọi thay đổi tiền đi qua **một EconomyService duy nhất** ở server (có log).

### Giai đoạn 3: Vòng chơi chính (xe + đơn hàng)
- [ ] Lái xe mượt trên PC và mobile (nút ga/phanh cảm ứng).
  - **Đồng hồ tốc độ km/h**, thanh xăng / pin, đổ xăng / sạc pin.
  - Hết xăng thì xe chậm dần, phải đẩy xe hoặc gọi người đẩy.
- [ ] 🆕 **Cách điều khiển xe** (✅ chốt 20/11, quyết định #43):
  - **Điện thoại (cầm ngang):**
    - Ngón cái trái: **cần lái** (chỉ kéo trái / phải).
    - Ngón cái phải: nút **Ga** to và nút **Phanh** nhỏ hơn bên cạnh.
      - **Giữ Ga** là tăng tốc dần. **Thả Ga** là xe tự chậm dần.
      - **Chạm Phanh** là phanh nhẹ, **giữ lâu** thì phanh mạnh dần.
      - Đang đứng yên mà giữ Phanh 1 giây thì xe **lùi chậm**.
    - Có thêm nút Còi và nút Xuống xe.
  - **Máy tính:** W / ↑ ga · S / ↓ phanh, lùi · A / D lái · H còi · F xuống xe.
  - **Tay cầm:** RT ga · LT phanh · cần trái để lái.
  - **Đồng hồ tốc độ đổi màu:** vượt giới hạn là **cam**, vượt quá 10 km/h là **đỏ** kèm tiếng "tít tít".
  - **Tùy chọn "Ga giới hạn"** (miễn phí, bật / tắt trong Cài đặt): xe tự không vượt quá giới hạn tốc độ của đoạn đường.
  - **Phanh gấp** (làm mất vạch an toàn): server đo độ giảm tốc. Chỉ tính khi **giữ phanh mạnh lúc đang chạy nhanh**.
  - **Cảm giác từng loại xe:**
    - Xe đạp: nút Ga là "đạp", năng lượng thấp thì đạp chậm hơn.
    - Xe số, xe côn tay: **tự sang số**, có tiếng chuyển số.
    - PKL: bốc nhất, nhưng phanh cần quãng dài hơn.
  - **Cài đặt:** đổi bên tay (cho người thuận tay trái), chỉnh kích thước nút.
  - **Mỗi cấp dùng chung 1 khung vật lý và 1 script lái; 35 mẫu xe chỉ khác mô hình và bảng thông số** ("TÍNH NĂNG DANH SÁCH XE.md").
- [ ] 🆕 **Camera & thao tác** (✅ chốt 20/11, quyết định #44):
  - **Trên phố:**
    - Camera đặt sau lưng xe, hơi cao. Chạy nhanh thì camera tự lùi xa và góc nhìn rộng hơn; chạy chậm thì lại gần.
    - Camera tự quay theo hướng xe. Vuốt màn hình để nhìn quanh, buông tay 1 giây thì camera tự quay về.
    - Ban đêm chỉ xe của chính mình có đèn pha thật; xe người khác dùng đèn Neon.
  - **Trong ngõ:**
    - Camera tự hạ thấp và lại gần. Tường che camera thì tự mờ đi.
    - Ngõ tối hơn ngoài phố, có dây điện trên đầu, xe máy dựng hai bên, biển số ngõ.
  - **Xuống xe giao hàng:**
    - Xe tự dựng chân chống. Nhân vật cầm hàng trên tay; hàng nặng hay cồng kềnh thì đi chậm hơn.
    - Tới đúng số nhà thì có nút **"Gọi cửa"** (giữ 0,5 giây), sau đó cảnh ngắn khoảng 2 giây khách nhận hàng, bỏ qua được.
    - **Giao ở cửa, không vào trong nhà khách** (luật Mild, nhẹ máy, giống ngoài đời).
    - Nhà tập thể có cầu thang và hành lang chung. Phòng trọ của mình thì vào được.
  - **Quán trà đá:**
    - Đi tới ghế nhựa, nút ghi rõ giá.
    - Ngồi xuống thì camera hạ thấp, nhìn ra phố. Năng lượng hồi dần, có tin đồn trong bong bóng chữ.
    - Ngồi chung bàn với người chơi khác thì cụng ly được.
  - **Đổ xăng:** chạy vào làn, không cần xuống xe. Đồng hồ số lít và số tiền nhảy, khoảng 3–5 giây.
  - **Sạc ở trạm:** xuống xe cắm sạc, chờ khoảng 20–30 giây. Trạm sạc đặt cạnh quán trà đá.
  - **Vá xe:** khoảng 10 giây, ngồi ghế nhựa chờ.
  - **Quy tắc nút bấm:**
    - Mỗi lúc chỉ hiện 1 nút, nút to, ghi rõ giá.
    - Muốn mua phải giữ nút 0,5 giây.
    - Server kiểm tra người chơi đứng đúng chỗ và đủ tiền.
- [ ] 🆕 **Tự đổi góc camera** (✅ chốt 20/11, quyết định #45):
  - **Game tự đổi góc theo tình huống**, thứ tự ưu tiên: cảnh ngắn → ngồi → cầu thang → đổ xăng → ngõ → phố.
    - Góc phố: chạy càng nhanh camera càng lùi xa.
    - Góc ngõ: biết nhờ **mạng lưới đường** đã ghi đoạn nào là ngõ, không đặt thêm khối vô hình.
    - Góc đi bộ, góc cầu thang, góc ngồi, góc đổ xăng.
    - Cảnh gọi cửa dài 2 giây, bỏ qua được.
  - **Đổi mượt** trong khoảng 0,5–0,8 giây.
    - Lướt qua miệng ngõ dưới 1 giây thì không đổi.
    - Không đổi góc khi đang cua gắt hoặc phanh gấp.
  - **Người chơi tự chỉnh:**
    - Vuốt để nhìn quanh. Chụm 2 ngón để phóng to / thu nhỏ trong giới hạn, không xuyên tường.
    - Nút **"Góc nhìn"** đổi giữa Tự động / Gần / Xa. Game nhớ lựa chọn này.
    - Cài đặt có tùy chọn **"Tắt tự đổi góc trong ngõ"**.
  - **Nhẹ máy:** camera chạy ở máy người chơi, kiểm tra đoạn đường khoảng 5 lần mỗi giây.
- [ ] **Cửa hàng xe**: thẻ xe (tốc độ, các thanh Lách / Xăng / Bền / Êm, điều kiện mua), **lái thử 60 giây**.
- [ ] **Điện thoại nhận đơn: app "Ship Phố"** (chuyển từ giai đoạn 5 lên; ✅ chốt 20/11, quyết định #42; bản mẫu ở canvas "ShipStory – Giao diện app Ship Phố"):
  - **Đơn nổ từng đơn một**, giống app shipper ngoài đời: có chuông, rung, **15 giây để nhận**. Hết giờ thì đơn tự bỏ qua, không trừ uy tín.
  - Tab phụ **"Chợ đơn"**: danh sách đơn **riêng cho từng người chơi**, cho ai muốn tự chọn.
  - **Vị trí chỉ hiện trên bản đồ**, không có mũi tên hay cột sáng 3D giữa phố. Người chơi tìm đường bằng:
    - bản đồ nhỏ có đường đi;
    - giọng đọc chỉ đường;
    - **biển tên phố** ở mỗi góc phố;
    - **biển số nhà** trên từng nhà ống.
  - **Người mới:** 5 đơn đầu có mũi tên trợ giúp, sau đó tự tắt. Bật lại được trong Cài đặt.
  - Thanh bước ① Lấy hàng → ② Giao hàng. Nút "Đã lấy hàng" / "Đã giao" chỉ sáng khi người chơi đứng đúng chỗ (server kiểm tra).
  - **Biên nhận giao xong** ghi từng dòng tiền công. **Tiền thu hộ ghi riêng**, không cộng vào ví.
  - **Tab Thu nhập:** lãi thực sau chi phí, lịch sử đơn.
  - **Hiển thị tiền:** luôn ghi đủ số có dấu chấm ("74.600đ"). Chỉ ô nhỏ mới viết gọn "74,6k".
  - **Bản đồ** là ảnh 2D vẽ sẵn, chỉ vẽ thêm đường đi và icon lên trên (nhẹ cho điện thoại).
  - Mỗi đơn hiện: **loại hàng, 💳 đã thanh toán / 💵 thu hộ, sao khách, quãng đường (km), tiền công, thời gian cho phép (phút:giây), xăng ước tính, lời ước tính, cảnh báo đoạn tắc**.
  - Có nút nhận / hủy và chỉ đường **theo tắc**.
- [ ] **Tính tiền công theo quãng đường, loại hàng và điều kiện** (chi tiết mục D5).
- [ ] **100 món hàng** kèm đặc tính hàng ("TÍNH NĂNG 100 MÓN HÀNG SHIP.md").
- [ ] **Bom hàng** (chi tiết "TÍNH NĂNG BOM HÀNG.md", tóm tắt mục D8):
  - Đơn thu hộ, sao khách; server quyết định bom lúc shipper tới nơi.
  - Gọi lại cứu đơn; bồi thường 30%; trả hàng về quán được thêm 20%.
- [ ] Khách bo tiền, leo cầu thang nhà tập thể, thủng xăm.
  - Vá nhanh ở **hàng vá xe vỉa hè** (rẻ, ngay đầu ngõ), hoặc ở tiệm sửa xe.
  - Tiệm sửa xe còn dùng để sửa độ bền và nâng cấp xe.
- [ ] 🆕 **Sạc ở gara nhà trọ** (quyết định #40):
  - Giá bằng **một nửa** trạm sạc ngoài đường, nhưng **sạc chậm**: khoảng 3 phút thực, hoặc đầy luôn khi ngủ ở phòng trọ.
  - Trạm sạc ngoài đường thì nhanh và đắt hơn.
- [ ] 🆕 **Cửa hàng đồ shipper** (chỉ bán bằng tiền game VNĐ, không bán bằng Robux):
  - **Mũ bảo hiểm**: bắt buộc khi CSGT kiểm tra. Có mẫu cơ bản và vài mẫu màu đắt hơn (chỉ để trang trí).
  - **Túi giữ nhiệt**: hàng 🔥 / 🧊 vẫn được +5% "còn nóng / còn lạnh" dù trễ tới 20% thời gian cho phép.
    - Đây là **đồ mua bằng tiền game**, khác với gamepass "Túi giữ nhiệt nhận 2 đơn" đã bỏ.
  - **Dây chằng hàng**: hàng 💥 dễ vỡ được thêm 1 vạch an toàn (3 → 4).
  - **Bộ đồ đi mưa**: khi trời mưa, năng lượng không tụt thêm. Không mặc thì năng lượng tụt nhanh hơn 10%.
  - Đồ dùng có độ bền (khoảng 30 đơn), hết thì mua lại. Tiền game có thêm chỗ tiêu.
- [ ] 🆕 **Xe bẩn & tiệm rửa xe**:
  - Xe bẩn dần khi đi mưa, đường ngập, đường đất. Chỉ đổi **hình ảnh**, không ảnh hưởng chỉ số.
  - Rửa xong xe bóng loáng, có hiệu ứng lấp lánh 5 phút.
- [ ] 🆕 **Điểm trú mưa gầm cầu vượt** và **Gốc cây chờ đơn**:
  - Là **không gian chung**: ngồi ghế nhựa, xem bảng đơn chung, khoe xe.
  - Đứng trú ở gầm cầu thì năng lượng không tụt vì mưa.
- [ ] **Tắc đường** (chi tiết "TÍNH NĂNG TẮC ĐƯỜNG.md"):
  - VehicleController giới hạn tốc độ theo mức tắc và hệ số lách.
  - Thời gian cho phép tính theo tắc và được cộng bù.
- [ ] Mua xe mới thì **xe cũ tự vào Gara**; lấy xe ra / cất xe vào gara.
- [ ] 🆕 **Lên đúng xe của mình khi đông** (✅ chốt 20/11, quyết định #46):
  - Nút **"Lên xe"** chỉ hiện ở **xe của chính mình** (trong khoảng 3 m). Server kiểm tra chủ xe.
  - Người khác không lên, không đẩy, không dắt đi được. Xe đỗ thì đứng im tại chỗ.
  - **Mỗi người chỉ có 1 xe ngoài đường.**
  - **Cách nhận ra xe của mình:**
    - Nút **"Tìm xe"**: xe kêu "bíp bíp" và nháy xi-nhan 2 lần.
    - **Viền sáng** chỉ mình thấy, khi đứng cách xe dưới 30 m.
    - **Biển số** riêng.
    - Biểu tượng xe trên bản đồ nhỏ.
  - **"Dắt xe lại gần"** khi xe cách xa quá 60 m: miễn phí, mỗi lần cách nhau 60 giây. Chỉ đưa xe về chỗ người chơi, không đưa người chơi đi đâu.
  - Nút **"Dựng lại xe"** khi xe đổ hoặc kẹt.
  - Rời xe hơn 5 phút và đi xa quá 200 m, hoặc thoát game, thì xe **tự về gara**.
  - Xuống xe giữa lòng đường thì xe tự dắt lên lề gần nhất.
- [ ] 🆕 **Biển số xe & "Đăng ký biển"** trong Gara (quyết định #47; chi tiết ở "TÍNH NĂNG CỬA HÀNG ĐẶC BIỆT & TÚI MÙ ROBUX.md", mục 2.2d).
- [ ] **Độ bền xe**: giảm theo số km đã chạy và khi va chạm; sửa ở tiệm sửa xe.
- [ ] **Chợ xe cũ**: định giá, mặc cả, bán xe (chi tiết mục D2).
- [ ] **Tiệm cầm đồ**: cầm giấy tờ xe, đóng lãi gia hạn, chuộc giấy tờ, ký gửi bán hộ (chi tiết mục D3).
- [ ] Gửi tiền về cho gia đình, gắn với **biến cố từ quê** (mục D3).
- [ ] **Chống hack:** server kiểm tra quãng đường / thời gian tối thiểu cho mỗi đơn, chặn tốc độ bất thường, giới hạn số đơn mỗi phút.
- [ ] **Gỡ điếu cày, làm Quán trà đá chém gió** (tận dụng lại phần hiệu ứng đã làm).

### Giai đoạn 4: Đời sống & sinh tồn
- [ ] Thanh năng lượng (0–100).
  - Giảm khi chạy ship (đơn xa tốn nhiều hơn, **kẹt tắc tụt nhanh hơn 20%**), leo cầu thang, bơi.
  - Báo đỏ thì đi chậm, phải hồi bằng một trong các cách:
    - ăn (phở, xôi, bún riêu, bánh mì…, kể cả **đồ ăn bị bom**);
    - **dùng khăn lạnh**;
    - ngồi quán trà đá;
    - **đi xem phim**.
- [ ] **Tiền trọ đóng theo kỳ** (mỗi 60 phút chơi), có nhắc trước qua điện thoại (mục D3).
- [ ] **Biến cố từ quê** qua tin nhắn / cuộc gọi (mục D3):
  - bố mẹ ốm, em đóng học phí, sửa nhà sau bão, Tết gửi tiền về;
  - **bố mẹ lên Hà Nội thăm** (biến cố vui: đưa đi ăn, xem phim).
- [ ] **Ngày/đêm chung server: 1 ngày = 24 phút thực** (lịch ở mục A2).
  - Lên đèn đường lúc 18:00.
  - Giờ cao điểm trưa / tối **có tắc đường**, đêm khuya vắng.
  - Mưa: mặc áo mưa, đường trơn, tắc thêm 1 mức, **tiền công tăng** (mục D5).
- [ ] **Sự kiện giao thông ngẫu nhiên**: xe chết máy, xe tải rơi hàng, đào đường, ngập nước, cây đổ, phố đi bộ cuối tuần ("TÍNH NĂNG TẮC ĐƯỜNG.md").
- [ ] **Bằng lái** (thi ở trung tâm sát hạch):
  - **bằng A1** cho xe máy cấp 2–4;
  - **bằng A** cho PKL;
  - xe đạp, xe đạp điện và **xe 50 cc** không cần bằng.
- [ ] **CSGT tuần tra lưu động** (chi tiết mục D4):
  - Đội tuần tra chạy trên đường, dừng lập chốt tạm, bắn tốc độ.
  - Kiểm tra mũ bảo hiểm, bằng lái, giấy tờ xe.
  - **Tạm giữ xe** về Bãi giữ xe khi vi phạm giấy tờ lần 2.
- [ ] Nước tăng lực Sấm Sét: tăng tốc 30 giây, sau đó mệt hơn.
- [ ] **Khăn lạnh** (5.000đ): +10 năng lượng, dùng được cả khi đang trên xe, chờ 60 giây giữa 2 lần.
- [ ] Quán ốc vỉa hè đi nhóm, cụng ly "1, 2, 3, Dô!", chia hóa đơn.
- [ ] Hiệu ứng **"Thư giãn"** sau khi xem phim (mục D6).
- [ ] Đồ trang trí xe: còi, đèn, tem dán (có tính vào giá bán xe cũ và tiền cầm giấy tờ).

### Giai đoạn 5: NPC, nhiệm vụ & trang trí phố phường
- [ ] Viết **tài liệu nhân vật**: tính cách, câu thoại (**giọng bạn bè / gia đình**, xem lưu ý mục B), nhiệm vụ. Các nhân vật gồm:
  - Anh Mười, Anh Bảy, **bạn thân** (bạn cùng phòng trọ / bạn cùng quê);
  - cô tạp hóa, đội CSGT tuần tra, chủ quán, bà chủ quán trà đá;
  - Chú Tư buôn xe cũ, chủ tiệm cầm đồ, chủ nhà trọ;
  - bố mẹ ở quê (chỉ xuất hiện qua điện thoại, trừ biến cố "lên thăm");
  - **khách hàng NPC** (có sao uy tín)…
- [ ] Hệ thống nhiệm vụ và huy hiệu.
  - Ví dụ huy hiệu: **"Chạy đủ 100 km"**, **"Shipper ngày thứ 30"**, **"Mọt phim"**, **"Con hiếu thảo"**, **"Bạn chí cốt"**, **"Shipper kiên cường"**, **"Thánh gọi lại"**, **"Ăn bom no bụng"**, **"Shipper vạn năng"**.
  - Túi mù xe mở bằng điểm nhiệm vụ. Nhiệm vụ **"Phượt"** mở xe Đi Đâu Cũng Tới.
- [ ] **Điểm tình bạn với NPC bạn thân**:
  - Tăng khi đi xem phim, ngồi trà đá, tặng quà, làm nhiệm vụ của bạn.
  - Mở câu chuyện; bạn giới thiệu đơn giá cao; **bạn cho mượn tiền không lãi** lúc khó khăn.
- [ ] **Cửa hàng quà**: quà cho bạn thân (bánh, hoa quả, áo, mũ bảo hiểm mới…) và quà gửi về quê cho bố mẹ. **Chỉ đồ thường ngày, không có quà mang ý lãng mạn.**
- [ ] **Giao diện nhân vật** (mục D7): model, trang phục, emote, câu chuyện mở đầu cho:
  - **Shipper mới vào nghề** (miễn phí);
  - **Sinh viên**, **Giám đốc vỡ nợ** (Robux);
  - **Shipper kỳ cựu** (mở bằng nhiệm vụ).
- [ ] Người dân đi đường, hàng rong (cả **hàng rong bán nước trong dòng xe tắc**), quán trà đá (ban ngày đông hơn, về đêm thưa dần).
- [ ] Trang trí nhà ống, cột điện, biển hiệu. Dùng Texture/Decal; tắt CastShadow và CanCollide cho vật nhỏ hoặc vật trên cao.
- [ ] **Xe NPC trang trí** (xe máy chở hàng, xe ôm, taxi, xe buýt; tên và màu tự đặt), rào chắn đào đường, **Đài Giao thông Phố** (giọng đọc khi có sự kiện).
- [ ] **Đèn đường & biển hiệu ban đêm**: ưu tiên vật liệu **Neon** cho bóng đèn, chỉ đặt **ít PointLight/SpotLight thật** ở ngã tư và quán. Như vậy vừa đẹp vừa nhẹ cho điện thoại.
- [ ] Model **đội CSGT tuần tra**:
  - 2 CSGT trên xe máy, đèn xoay, còi tuýt;
  - đồ dựng **chốt tạm**: biển "Trạm kiểm soát", cọc tiêu, bàn ghế gấp;
  - **biển giới hạn tốc độ** trên đường.
- [ ] **Mô hình 35 xe** (low-poly, dùng chung bánh / đèn / gương theo cấp).
- [ ] Model hàng hóa gắn sau xe: khoảng 25 mô hình dùng chung và vài mô hình riêng cho các món đặc biệt ("TÍNH NĂNG 100 MÓN HÀNG SHIP.md").
- [ ] Trang trí Chợ xe cũ, Tiệm cầm đồ (biển "Cầm đồ – Cầm cà vẹt – Ký gửi", tủ kính, sổ ghi nợ) và Bãi giữ xe CSGT (hàng rào, dãy xe bị giữ).
- [ ] **Rạp chiếu phim**: quầy vé, quầy bỏng nước, phòng chiếu chung, **3–4 đoạn phim ngắn tự dựng** (chi tiết ở tài liệu "TÍNH NĂNG RẠP CHIẾU PHIM.md").
- [ ] Du lịch, từ thiện, mini-game hội chợ.

### Giai đoạn 6: UI, xã hội, tối ưu & Playtest
- [ ] **Menu vào game** và **Tủ đồ / Cửa hàng giao diện**: xem, thử, đổi giao diện; mua giao diện đặc biệt bằng Robux (chi tiết mục D7).
- [ ] **Hướng dẫn người mới** (tutorial 3–5 phút đầu).
- [ ] UI **Gara**: danh sách xe, độ bền, **số km đã chạy**, **biểu tượng giấy tờ** (có / đang cầm), nút lấy xe / cất xe.
- [ ] **Bảng định giá xe cũ** (mục D2).
- [ ] UI **Cửa hàng xe**: thẻ xe, so sánh xe cùng cấp, lái thử.
- [ ] UI **Tiệm cầm đồ** và biến cố (mục D3):
  - Biên nhận cầm giấy tờ: số tiền, lãi, hạn chuộc, **đếm ngược phút:giây thực**.
  - **Biểu tượng "Không giấy tờ"** trên màn hình khi đang lái xe đã cầm giấy.
  - **Tin nhắn biến cố** trên điện thoại.
- [ ] UI **CSGT** (mục D4):
  - Biểu tượng còi trên bản đồ nhỏ khi đội tuần tra **trong tầm nhìn**.
  - Màn hình kiểm tra giấy tờ.
  - Biên bản phạt, ghi rõ **tốc độ đo được / giới hạn (km/h)**.
- [ ] UI **thẻ đơn hàng** (sao khách, 💳 / 💵, cảnh báo tắc, **đặc tính hàng**) và **màn hình giao xong**: bảng chi tiết tiền công gồm phí cơ bản, quãng đường (km), các hệ số, thưởng/phạt (mục D5).
- [ ] UI **bản đồ tô màu tắc** 🟢 / 🟡 / 🔴 / 🟤, **màn hình cuộc gọi khách** (bom hàng, gọi lại), **"Sổ tay shipper"**.
- [ ] UI **rạp phim**: mua vé, chọn suất, combo, nút **"Rủ đi xem phim"** cho nhóm bạn 2–6 người, album ảnh check-in.
- [ ] **Danh bạ** trên điện thoại: bạn thân, bố mẹ, kèm điểm tình bạn / Hiếu thảo.
- [ ] **Điện thoại hiển thị**:
  - giờ trong game (vd 17:42);
  - biểu tượng **"Cao điểm"** / mưa;
  - **"Ngày làm shipper thứ N"**;
  - các đếm ngược theo **thời gian thực**.
- [ ] Bảng điện tử / bảng xếp hạng (OrderedDataStore), thông báo khi đạt mốc.
- [ ] Giới hạn 15–20 người mỗi phòng. Đo FPS và bộ nhớ trên điện thoại tầm trung trong điều kiện:
  - 3–4 đội CSGT chạy cùng lúc;
  - **khoảng 25 xe NPC trang trí**;
  - **cả ban ngày lẫn ban đêm**.
- [ ] Lighting: ShadowMap; kiểm tra bằng MicroProfiler.
- [ ] AnalyticsService, đo các chỉ số:
  - **Người chơi:** tỉ lệ hoàn thành tutorial, **độ dài phiên chơi trung bình** (để kiểm tra lại 24 phút/ngày có hợp lý không), số đơn mỗi phiên.
  - **Thu nhập & xe:**
    - **thu nhập thực tế mỗi phút theo từng xe**;
    - **tốc độ trung bình thực tế (km/h) từng xe**;
    - **xe nào được mua nhiều nhất trong mỗi cấp**;
    - **thời gian thực tế để lên từng cấp xe**.
  - **Đơn hàng:**
    - tỉ lệ nhận đơn theo dải quãng đường;
    - tiền mỗi phút giờ cao điểm so với giờ thường;
    - tỉ lệ đi đường tránh;
    - tỉ lệ bom / cứu đơn / né đơn COD.
  - **Hệ thống phụ:**
    - tỉ lệ bán xe cũ;
    - tỉ lệ cầm giấy tờ / chuộc được / bị thu xe;
    - số lần bị CSGT kiểm tra mỗi giờ chơi;
    - tỉ lệ hoàn thành biến cố;
    - số lần đi xem phim / tỉ lệ rời rạp giữa chừng.
  - **Doanh thu:** tỉ lệ mua từng giao diện / Gamepass.
- [ ] Playtest Friends Only 3–5 người, sửa lỗi, rồi tăng lên 15–20 người.

### Giai đoạn 7: Kiếm tiền & phát hành
- [ ] **Bảng giá Robux gợi ý** (chỉnh lại theo dữ liệu bán thực tế):

| Vật phẩm | Loại | Giá gợi ý | Ghi chú |
| --- | --- | --- | --- |
| Giao diện **Sinh viên** | Gamepass | **79 R$** | Chỉ ngoại hình + câu chuyện (mục D7) |
| Giao diện **Giám đốc vỡ nợ** | Gamepass | **149 R$** | Chỉ ngoại hình + câu chuyện, nhiều chi tiết hài hơn (mục D7) |
| **Combo 2 giao diện** | Gamepass | **199 R$** | Rẻ hơn mua lẻ 29 R$ |
| Xe VIP | Gamepass | 399 R$ | **Chạy theo cấp** (tự lấy chỉ số của xe tốt nhất người chơi đã mua bằng tiền game). Không bán, không cầm được |
| Giao diện, xe đặc biệt, Túi mù Shipper, gói nâng cấp, bộ sưu tập Phố Phường | Mua thẳng / Developer Product | 49 – 2.199 R$ |
| Biển số đẹp & khung biển | Mua thẳng | 49 – 229 R$ | Không độc quyền, không ngẫu nhiên, không bán lại (mục 2.2d tài liệu Cửa hàng đặc biệt) | Xem "TÍNH NĂNG CỬA HÀNG ĐẶC BIỆT & TÚI MÙ ROBUX.md" |

- ❌ **Đã bỏ 20/11 (quyết định #31):** Bình xăng lớn, Túi giữ nhiệt lớn (nhận 2 đơn), x2 tiền công.
  - Lý do: đây là kiểu **trả tiền để thắng**, trái nguyên tắc dự án.
  - Thay vào đó, **mọi thứ bán bằng Robux chỉ để làm đẹp**.

- [ ] **Không bán** Gamepass / Developer Product nào giúp **né hoặc miễn kiểm tra CSGT**, **chống bom hàng** hay **né tắc đường**. Những thứ này phá cơ chế và tạo cảm giác "trả tiền để thắng".
- [ ] Developer Product gói tiền mặt: `ProcessReceipt` xử lý **không cộng trùng**.
- [ ] **Không** hiện gói Robux trong các lúc sau (mục D3, D4, D8):
  - có biến cố;
  - tiền trọ đến hạn;
  - sắp bị thu xe;
  - đang bị CSGT kiểm tra hoặc giữ xe;
  - **vừa bị bom hàng**.
- [ ] **Túi mù Shipper (Robux):**
  - Công bố tỉ lệ, dùng PolicyService, cấm trao đổi.
  - Không ra trùng, có đảm bảo, giới hạn 10 túi / ngày.
  - Mọi món đều mua thẳng được.
  - Chi tiết: "TÍNH NĂNG CỬA HÀNG ĐẶC BIỆT & TÚI MÙ ROBUX.md".
- [ ] Hoàn tất **Maturity & Compliance Questionnaire**. Đây là bước bắt buộc; không làm thì không ai chơi được game.
  - **Trả lời trung thực** từng câu, đặc biệt các câu về **khu giao lưu giữa người chơi** (quán, rạp phim) và **không gian riêng tư**.
  - Trong game **không có** không gian riêng tư, **không có** nội dung lãng mạn.
- [ ] Rà lại checklist mục F rồi mới Public.

---

## D. BẢNG KINH TẾ KHỞI ĐIỂM (cân chỉnh lại khi playtest)

**Công thức tiền công:** xem chi tiết và bảng tính ở **mục D5**.

> "Thời gian cày để mua xe" là **thời gian chơi để dành đủ tiền tự mua** xe tiếp theo ở cửa hàng (xe **không** tự nâng cấp).

### ✅ Đã chốt 20/11: giá xe giãn ra, tăng dần theo cấp
- Mỗi lần lên cấp mất **khoảng gấp đôi** lần trước: khoảng 30 phút, 1 giờ, 2 giờ, 3,5 giờ.
- Trong mỗi cấp, các mẫu xe có **giá tăng dần**, tạo nhiều mốc nhỏ. Danh sách đủ 35 xe nằm ở "TÍNH NĂNG DANH SÁCH XE.md".
- Bảng dưới tính theo **xe gốc** của từng cấp.

| Cấp xe (xe gốc) | Giá mua | Thu nhập ròng ước tính / phút | Tiền bán xe cũ cấp trước* | Thời gian cày để mua xe này | Cộng dồn |
| --- | --- | --- | --- | --- | --- |
| Xe đạp (Chiến Mã Của Bố) | Miễn phí | ~8.000đ | — | — | — |
| *(mốc phụ)* Xe máy đầu tiên: Chưa Có Bằng 50 | 180.000đ | ~16.500đ | 0đ | ~22 phút | ~22 phút |
| Xe số (Lì Đòn) | **250.000đ** | ~18.500đ | 0đ (xe đạp không bán) | ~31 phút | ~31 phút |
| Xe ga tầm trung (Cốp Vô Cực) | **1.200.000đ** | ~34.400đ | ~120.000đ | ~58 phút | ~1,5 giờ |
| Xe ga cao cấp (Sếp Ơi) | **4.500.000đ** | ~59.100đ | ~576.000đ | ~114 phút | ~3,4 giờ |
| Phân khối lớn (Ngầu Lòi) | **15.000.000đ** | ~99.600đ | ~2.160.000đ | ~217 phút | ~7,0 giờ |

*\* Tiền bán xe cũ tính theo công thức mục D2 với độ bền 80%, chưa tính đồ trang trí và mặc cả.*

*"Thu nhập ròng" = tiền công trừ xăng, ăn uống, tiền trọ.*

*Thời gian cày = (Giá xe mới − Tiền bán xe cũ) ÷ thu nhập của xe cấp trước.*

*Bảng tính ở **khung giờ bình thường**: không mưa, không cao điểm, không tin đồn. Mọi thời gian là **thời gian chơi thực**.*

*Thu nhập mỗi phút của từng cấp **không đổi** so với bản 18/11. Chỉ giá xe tăng lên, nên công thức tiền công và mục D5 giữ nguyên.*

**✅ ĐÃ CHỐT: hệ số giờ cao điểm giữ ×1,2 (có tính tắc đường).**
- Khi **chưa có tắc**, giờ cao điểm ×1,2 cộng với đêm khuya ×1,15 giúp thu nhập trung bình cả ngày **cao hơn khung giờ bình thường khoảng 9%**.
- **Đã thêm tắc đường** (đường chính chậm khoảng 30–35% lúc cao điểm), nên phần cộng thêm **chỉ còn khoảng 3–4%**.
- **Bom hàng** gần như không ảnh hưởng (khoảng +0,6%, mục D8). Đặc tính hàng thêm khoảng +0,9% ("TÍNH NĂNG 100 MÓN HÀNG SHIP.md").
- **Giữ nguyên:** đơn giá 32.000đ/km, phí cơ bản 7.500đ, cao điểm ×1,2, trần cộng dồn ×1,4.
- Ý nghĩa: giờ cao điểm là **thử thách** (đơn trả cao hơn nhưng đường tắc); **đêm khuya** (×1,15, không tắc) là khung giờ dễ kiếm tiền nhất.
- Chỉ xem lại nếu playtest cho thấy người chơi **né hẳn giờ cao điểm**. Khi đó tăng nhẹ lên ×1,3.

| Mua được (xe gốc) | Cộng dồn ở khung giờ bình thường | **Cộng dồn thực tế (có tắc, cao điểm ×1,2)** |
| --- | --- | --- |
| Xe máy đầu tiên (Chưa Có Bằng 50) | ~22 phút | **~22 phút** |
| Xe số (Lì Đòn) | ~31 phút | **~30 phút** |
| Xe ga tầm trung | ~1,5 giờ | **~1,4 giờ** |
| Xe ga cao cấp | ~3,4 giờ | **~3,3 giờ** |
| Phân khối lớn | ~7,0 giờ | **~6,8 giờ** |

*(Bản 18/11 cũ: xe số khoảng 18 phút, ga tầm trung khoảng 57 phút, ga cao cấp khoảng 2,2 giờ, PKL khoảng 4,5 giờ. Đã thay bằng bảng trên theo yêu cầu "giãn ra, tăng dần theo cấp".)*

**Chi phí tham khảo:**
| Khoản | Giá |
| --- | --- |
| Đổ đầy xăng xe số | ~20.000đ |
| Sạc đầy xe đạp điện / xe máy điện / xe điện cao cấp | 2.000đ / 5.000đ / 8.000đ |
| Bát phở | 35.000đ |
| Bánh mì | 15.000đ |
| Trà đá | 3.000đ |
| Trà đá + hướng dương | 8.000đ |
| **Khăn lạnh** | 5.000đ |
| Tiền trọ | ~150.000đ / 60 phút chơi |
| Sửa xăm ở tiệm sửa xe | 30.000đ |
| 🆕 Vá xăm ở hàng vá xe vỉa hè | 20.000đ |
| 🆕 Sạc ở gara nhà trọ | Một nửa giá trạm (1.000đ / 2.500đ / 4.000đ), sạc chậm |
| 🆕 Mũ bảo hiểm cơ bản / mẫu màu | 50.000đ / 150.000đ |
| 🆕 Túi giữ nhiệt (~30 đơn) | 120.000đ |
| 🆕 Dây chằng hàng (~30 đơn) | 20.000đ |
| 🆕 Bộ đồ đi mưa (~30 lần mưa) | 40.000đ |
| 🆕 Rửa xe | 15.000đ |
| Vé xem phim | 60.000đ (VIP 90.000đ) |
| Combo bỏng + nước | 45.000đ (mục D6) |

**Mức phạt CSGT gợi ý:** tính theo **giá mua xe đang lái**, để luôn có ý nghĩa ở mọi cấp xe.
| Lỗi | Mức phạt |
| --- | --- |
| Không đội mũ bảo hiểm | 2% giá mua xe |
| Đi lên vỉa hè (chỗ leo được) | 2% giá mua xe |
| Quá tốc độ (bị bắn tốc độ) | 3% giá mua xe |
| Vượt đèn đỏ | 4% giá mua xe |
| Không có giấy tờ xe (đang cầm), lần 1 | 5% giá mua xe |
| Không có giấy tờ xe, lần 2 trở đi | Tạm giữ xe + 5% giá mua xe |
| Đi xe máy không có bằng lái (trừ xe 50 cc) | Tạm giữ xe + 5% giá mua xe |

**Mục tiêu cảm giác:**
- Có xe máy đầu tiên trong khoảng **20–25 phút** để giữ chân người chơi mới.
- Các cấp sau giãn dần, **mỗi cấp mất khoảng gấp đôi cấp trước**.
- Bán xe cũ giúp rút ngắn tổng thời gian khoảng 1 giờ.

---

## D2. GARA XE & CHỢ XE CŨ

### Luồng chơi
1. **Mua xe mới** ở cửa hàng. Xe đang dùng **tự chuyển vào Gara** ở nhà trọ (không mất, không tự bán).
2. Người chơi **lấy xe cũ ra khỏi Gara và tự chạy tới Chợ xe cũ**. Việc này tạo thêm một chuyến đi có ý nghĩa trên bản đồ.
   - Lối tắt: **"Gọi thu mua tận nơi"** qua điện thoại. Bán được ngay tại chỗ nhưng chỉ được **80%** giá chợ.
3. Gặp **Chú Tư buôn xe cũ** (NPC) để mở **bảng định giá**: giá gốc, khấu hao, tình trạng (độ bền, số km đã chạy), giá trị đồ trang trí, thưởng mặc cả, và **giá đề nghị**.
4. Nút **"Mặc cả"**: mỗi xe được mặc cả 1 lần. Kết quả **cố định theo cấp shipper**, không ngẫu nhiên, nên không bị xem là cờ bạc.
5. **Xác nhận 2 bước** ("Bạn chắc chắn bán xe Lì Đòn với giá 120.000đ?"). Sau đó xe biến mất khỏi dữ liệu, tiền được cộng, phát tiếng tiền và thông báo "Bán xe thành công".

### Công thức định giá
```
Giá chợ   = Giá mua × 60% × (Độ bền ÷ 100) + Tổng giá đồ trang trí × 30%
Giá chợ   = Giá chợ × (1 + Thưởng mặc cả)
Giá sàn   = Giá mua × 20%            (không bao giờ thấp hơn mức này)
Thu mua tận nơi = Giá chợ × 80%
```
- **Thưởng mặc cả:** +1% mỗi 5 cấp shipper, tối đa +10%.
- **Độ bền:**
  - Bắt đầu 100%, giảm khoảng **1% mỗi 0,5 km** đã chạy và khi va chạm mạnh; thấp nhất 30%.
  - Mỗi mẫu xe có tốc độ xuống cấp riêng (cột "Bền" trong "TÍNH NĂNG DANH SÁCH XE.md").
  - Sửa ở tiệm sửa xe để tăng lại độ bền (tốn tiền). Người chơi tự cân nhắc "sửa rồi bán" hay "bán luôn".

### Quy tắc
- **Chiến Mã Của Bố** là xe gốc:
  - không bán được, **không có giấy tờ (không cần)**;
  - CSGT không kiểm tra giấy tờ / bằng lái khi đi xe đạp;
  - luôn có trong Gara, làm xe dự phòng khi hết tiền xăng hoặc khi xe máy bị CSGT giữ.
- Các xe đạp mua thêm (Lách Khe Mini, Xe Đạp Ông Ngoại, Off-road Vỉa Hè, Khỏi Đạp Pro) **bán được** theo công thức chung.
- **Không bán được:** xe Gamepass (Xe VIP), xe túi mù, xe nhiệm vụ, xe sự kiện. Các xe này hiện nhãn "Không thể bán".
- Không bán xe **đang cưỡi**, **đang có đơn hàng**, **đang bị CSGT tạm giữ** hoặc **đang cầm giấy tờ ở tiệm** (Chú Tư: *"Xe không giấy tờ, chú không mua đâu!"*).
- **Gara giới hạn 3 chỗ** (nâng thêm chỗ bằng tiền game), tạo động lực bán xe cũ thay vì giữ hết.
- Cảnh báo riêng nếu xe có đồ trang trí đắt (đồ trang trí bán kèm xe, chỉ thu lại 30%).
- Giá bán xe cũ **luôn thấp hơn giá mua mới**, nên không có vòng lặp mua – bán kiếm lời.

### Dữ liệu cần lưu cho mỗi xe
- Mã định danh riêng (UID), mẫu xe.
- **Giá lúc mua**: giữ cố định dù sau này đổi giá cửa hàng.
- **Độ bền %**, **số km đã chạy**, **mức xăng / pin**, danh sách đồ trang trí.
- **Nguồn gốc**: cửa hàng / xe khởi đầu / Gamepass / túi mù / nhiệm vụ / sự kiện.
- **Đã mặc cả chưa.**
- **Trạng thái xe:** trong gara / đang dùng / đang bị CSGT tạm giữ / đang ký gửi.
- **Trạng thái giấy tờ:** có / đang cầm ở tiệm.
- Kèm theo trong dữ liệu người chơi: xe đang dùng, số chỗ Gara.

### Các thao tác client ↔ server cần có
| Thao tác | Client gửi | Server làm gì |
| --- | --- | --- |
| Lấy xe từ Gara | mã xe | Kiểm tra sở hữu, không có đơn đang giao, xe không bị tạm giữ, rồi cho xe ra |
| Xem giá | mã xe | Tự tính giá, trả bảng chi tiết để hiển thị |
| Mặc cả | mã xe | Áp thưởng mặc cả 1 lần, đánh dấu đã mặc cả |
| Bán xe | mã xe, bán tại chợ hay thu mua tận nơi | Kiểm tra toàn bộ quy tắc (kể cả giấy tờ), rồi xóa xe và cộng tiền |
| Mua xe mới | mã mẫu xe | Kiểm tra giá, bằng lái, cấp shipper, chỗ trống Gara, rồi trừ tiền và tạo xe |

### Chống hack riêng cho Chợ xe cũ & Cửa hàng xe
- Client **chỉ gửi mã xe / mã mẫu xe**. Server tự tra dữ liệu và tự tính giá, **không bao giờ nhận số tiền từ client**.
- Bán ở chợ: kiểm tra người chơi đứng **cách NPC ≤ 4 m (≈ 15 studs)** và xe đang ở **gần chợ**.
- **Khóa giao dịch theo người chơi**, chặn việc gửi 2 lần liên tiếp để bán 1 xe lấy 2 lần tiền.
- **Xóa xe và cộng tiền trong cùng một bước**, không có khoảng chờ ở giữa.
- Ghi log mỗi giao dịch (người chơi, mã xe, giá, thời gian).

### Mở rộng sau này (chưa làm ngay)
- Chú Tư **bán lại xe cũ giá rẻ** (≈70% giá mới, độ bền 70%), làm đường tắt cho người mới.
- **Chợ giữa người chơi** (P2P): có rủi ro lừa đảo và nhân bản đồ, nên chỉ làm khi đã có hệ thống giao dịch an toàn, 2 bên cùng xác nhận.

---

## D3. BIẾN CỐ ĐỜI SỐNG & TIỆM CẦM ĐỒ (CẦM GIẤY TỜ XE)

### Ý tưởng
- Tạo những lúc **cần tiền gấp** để người chơi phải tính toán: tiền trọ đến hạn, tin nhắn từ quê báo bố mẹ ốm…
- Nếu không đủ tiền, người chơi có 2 cách:
  - mang **giấy tờ xe (cà vẹt)** ra Tiệm cầm đồ để lấy tiền ngay;
  - **nhờ bạn thân cho mượn**, nếu điểm tình bạn đủ cao.
- Khi đã cầm giấy tờ, **xe vẫn chạy được, vẫn nhận đơn bình thường**. Nhưng từ giờ **mỗi lần thấy đội CSGT tuần tra là thót tim** (mục D4).
  - Phải chọn: chạy đường chính cho nhanh, hay **rẽ vào ngõ đi đường vòng**.
  - Cày đủ tiền thì chuộc giấy về. Đúng chất đời shipper.

### 1. Dùng đồng hồ cá nhân (thời gian chơi online)
- Mọi hạn trong mục này tính bằng **phút chơi thực** của riêng từng người và **chỉ chạy khi người chơi đang online**. Không ai thoát game đi ngủ một đêm, dậy thì bị mất xe hay nợ trọ.
- **Không liên quan** tới ngày/đêm của server (mục A2.2).
- Hiển thị cho người chơi bằng **đếm ngược phút:giây** (bảng mốc ở mục A2.4).

### 2. Tiền trọ đến hạn
- Đóng theo kỳ **60 phút chơi**, khoảng **150.000đ/kỳ** (≈ 2.500đ mỗi phút chơi, đã tính vào chi phí ở mục D5).
- **Chủ trọ nhắn tin trước 20 phút**. Đến hạn thì điện thoại hiện nút **"Đóng tiền trọ"**.
- Trễ hạn:
  - được **ân hạn 20 phút**;
  - sau đó **không được ngủ ở phòng trọ** (năng lượng hồi chậm hơn) cho tới khi đóng đủ.
  - **Không** xóa dữ liệu, không đuổi khỏi game.

### 3. Biến cố từ quê (qua tin nhắn / cuộc gọi trên điện thoại)
| Biến cố | Số tiền gợi ý | Hạn (thời gian chơi) | Gửi kịp / làm xong | Không gửi kịp |
| --- | --- | --- | --- | --- |
| Bố/mẹ bị ốm, cần tiền đi khám | ~10–15 phút thu nhập của xe đang dùng (vd xe số ≈ 200.000đ) | 40 phút | Cuộc gọi cảm ơn; **"Tinh thần tốt"** (hồi năng lượng nhanh hơn trong 20 phút); điểm "Hiếu thảo" | **"Lo lắng"**: năng lượng hồi chậm hơn trong 20 phút. Vẫn gửi muộn được, nhận phần thưởng nhỏ hơn |
| Em đóng học phí | ~10 phút thu nhập | 60 phút | Thư cảm ơn của em; điểm "Hiếu thảo" | Không phạt, chỉ mất phần thưởng |
| Sửa nhà sau bão | ~15–20 phút thu nhập | 60 phút | Ảnh nhà mới sửa gửi lên; điểm "Hiếu thảo" | "Lo lắng" nhẹ |
| **Bố mẹ lên Hà Nội thăm** (biến cố vui) | Tự chọn chi tiêu (ăn uống, xem phim, mua quà) | Trong lượt chơi | Ảnh chụp cả nhà; nhiều điểm "Hiếu thảo"; huy hiệu | Không phạt |
| Tết gửi tiền về quê (sự kiện mùa) | Tùy chọn mức gửi | Hết sự kiện | Huy hiệu Tết; quà sự kiện | Không phạt |

**Quy tắc biến cố:**
- Số tiền **tính theo thu nhập của xe đang dùng**, nên luôn có ý nghĩa và không bao giờ bất khả thi.
- Tối đa **1 biến cố mỗi 1–2 giờ chơi**. Không ra biến cố khi người chơi mới chơi dưới 30 phút.
- Giọng điệu **ấm áp, nhẹ nhàng**:
  - ốm thì đi khám rồi khỏe lại;
  - **không** có tình tiết qua đời hay bệnh nặng;
  - **không** nhắc tên thuốc cụ thể.
- **Điểm "Hiếu thảo"** tích lũy để mở huy hiệu "Con hiếu thảo", trang trí xe đặc biệt, câu thoại mới của bố mẹ.
- **Không bao giờ hiện gói Robux** trong popup biến cố, nhắc tiền trọ, cảnh báo sắp bị thu xe, hay lúc bị CSGT giữ xe.
  - Chỉ gợi ý cách kiếm tiền trong game: nhận thêm đơn, cầm giấy tờ, mượn bạn thân.
  - Tránh cảm giác "ép nạp tiền lúc khó khăn".

### 4. Tiệm cầm đồ: cầm giấy tờ xe (cà vẹt)

**Luồng chơi:**
1. Tới **Tiệm cầm đồ**, chọn xe muốn cầm giấy. Chủ tiệm định giá và hiện **"Biên nhận cầm đồ"** gồm:
   - số tiền nhận, phí, lãi;
   - hạn chuộc (đếm ngược), tiền chuộc dự kiến;
   - lời dặn: *"Đi đường cẩn thận, gặp CSGT là không có giấy tờ đâu nhé!"*.
2. Xác nhận thì **nhận tiền ngay, xe vẫn ở với người chơi**. Khi lái xe đó, màn hình hiện biểu tượng **"Không giấy tờ"**.
3. Trong thời gian cầm có 3 lựa chọn ở tiệm:
   - **Chuộc giấy tờ:** trả gốc + phí + lãi để lấy lại giấy, hết biểu tượng "Không giấy tờ".
   - **Đóng lãi gia hạn:** chỉ trả phần lãi đã phát sinh để được thêm **60 phút**. Tối đa **1 lần** cho mỗi khoản cầm.
   - Không làm gì: tới hạn thì vào **ân hạn**, sau đó bị **thu xe** (mục 6).

**Công thức gợi ý:**
```
Tiền cầm   = Giá chợ của xe (mục D2, chưa mặc cả) × 40%
             (thấp hơn cầm cả xe vì tiệm chịu rủi ro — xe vẫn ở với người chơi)
Phí cầm    = 10% tiền cầm (trả khi chuộc)
Lãi        = 5% tiền cầm mỗi 20 phút chơi
Tiền chuộc = Tiền cầm × (1 + 10% + 5% × số lần 20 phút đã cầm)
Hạn chuộc  = 60 phút chơi + ân hạn 20 phút (+60 phút nếu đóng lãi gia hạn)
```
**Ví dụ:** Xe ga tầm trung Cốp Vô Cực (giá mua 1.200.000đ, độ bền 80%).
- Giá chợ ≈ 576.000đ.
- **Cầm giấy được ≈ 230.000đ.**
- Chuộc sau 40 phút chơi: 230.000 × 1,2 ≈ **276.000đ**.

**Trong thời gian cầm giấy tờ:**
| Được làm | Không được làm |
| --- | --- |
| Chạy xe, nhận và giao đơn bình thường | Bán xe ở Chợ xe cũ / thu mua tận nơi |
| Cất xe vào gara, lấy xe ra | Ký gửi bán hộ |
| Mua xe mới (xe này vào gara, giấy vẫn ở tiệm) | Cầm thêm giấy tờ xe khác (chỉ 1 khoản cầm cùng lúc) |
| | Lấy xe ra khỏi Bãi giữ xe CSGT (phải có giấy tờ) |

### 5. Khi bị CSGT kiểm tra lúc đang cầm giấy tờ
*(Cách CSGT tuần tra và phát hiện người chơi: xem mục D4.)*
- **Lần 1 trong khoản cầm:** **phạt 5% giá mua xe** (vd Cốp Vô Cực: 60.000đ) và cảnh cáo *"Lần sau không có giấy tờ là tạm giữ xe đấy!"*.
- **Lần 2 trở đi:** **tạm giữ xe**.
  - Xe về **Bãi giữ xe CSGT**; người chơi quay về đi xe đạp hoặc xe khác trong gara.
  - Muốn lấy xe phải **chuộc giấy tờ ở tiệm, mang giấy ra bãi, nộp phạt**, rồi mới lấy xe về.
- Xe ở bãi quá **40 phút chơi** thì tính **phí lưu bãi** mỗi 20 phút. Phí nhỏ, chỉ để thúc người chơi xử lý; không bị mất xe.
- Không đủ tiền nộp phạt lần 1 thì xử lý như lần 2 (tạm giữ xe).
- Đang chở đơn mà bị giữ xe: **đơn được chuyển sang đi bộ / xe đạp** (thêm thời gian), hoặc hủy đơn mà không bị trừ uy tín. Không bắt người chơi mất trắng tiền đơn.

### 6. Quá hạn → thu xe (nhẹ tay)
- Tiệm nhắn tin nhắc **20 phút trước khi hết hạn** và **khi bắt đầu ân hạn**.
- Hết ân hạn, tiệm **cử người đến thu xe** và báo trên điện thoại.
  - Chỉ thu khi người chơi không đang chở đơn: lúc cất xe vào gara hoặc lúc xuống xe.
- Xe được bán theo **giá chợ**, trừ tiền nợ (gốc + phí + lãi tới lúc thu). **Phần dư trả lại cho người chơi**, nên **không bị mất trắng**.
  - Với ví dụ trên: 576.000 − (230.000 × 1,3 ≈ 299.000) ≈ **277.000đ trả lại**.
- Nếu lúc quá hạn xe đang ở Bãi giữ xe CSGT, tiệm tự lo thủ tục và trừ luôn tiền phạt vào phần dư.

### 7. Ký gửi bán hộ (tùy chọn, làm sau)
- Dành cho người chơi **muốn bán hẳn** nhưng **không cần tiền ngay**: gửi xe (**kèm giấy tờ**) cho Chú Tư **bán hộ**.
- Được **giá chợ +15%**, trừ **phí ký gửi 5%**, nhưng phải **chờ 20 phút chơi** mới nhận tiền. Trong lúc chờ có thể **rút lại xe** miễn phí.
- Như vậy có 3 cách bán xe rõ ràng:
  - **Thu mua tận nơi**: nhanh nhất, rẻ nhất.
  - **Bán ở chợ**: giá chuẩn.
  - **Ký gửi**: đắt nhất, chờ lâu nhất.
- Xe đang cầm giấy tờ **không ký gửi được**.

### 8. Mượn tiền bạn thân (thay thế nhẹ nhàng hơn tiệm cầm đồ)
- Mở khi **điểm tình bạn** với NPC bạn thân đạt mốc (vd 50 điểm).
- Mượn tối đa **≈ 10 phút thu nhập của xe đang dùng**, **không lãi**, hạn trả **60 phút chơi**.
- Trả đúng hạn thì được **cộng điểm tình bạn**. Trễ hạn thì bạn nhắc khéo, **trừ điểm tình bạn**, không phạt tiền.
- Chỉ **1 khoản mượn** cùng lúc. Mượn và trả đều **xử lý ở server**.

### Quy tắc chung của Tiệm cầm đồ
- Chỉ **1 khoản cầm** cùng lúc.
- Không nhận cầm giấy tờ của: xe đạp (không có giấy), xe VIP, xe túi mù, xe nhiệm vụ, xe sự kiện, xe đang bị CSGT tạm giữ.
- **Tiền cầm (40% giá chợ) luôn thấp hơn tiền bán (100% giá chợ)**, và tiền chuộc luôn cao hơn tiền cầm. Vì vậy không có vòng lặp cầm – chuộc kiếm lời.
- Giá chợ dùng để tính tiền cầm được **chốt lúc cầm**, không đổi khi độ bền giảm sau đó (để biên nhận minh bạch).

### Các thao tác client ↔ server cần có
| Thao tác | Client gửi | Server làm gì |
| --- | --- | --- |
| Xem biên nhận cầm đồ | mã xe | Tự tính tiền cầm, phí, lãi, hạn, rồi trả về để hiển thị |
| Cầm giấy tờ | mã xe | Kiểm tra quy tắc và khoảng cách tới tiệm; đổi trạng thái giấy tờ sang "đang cầm", cộng tiền, ghi khoản cầm |
| Đóng lãi gia hạn | (không cần tham số) | Kiểm tra chưa gia hạn lần nào; trừ lãi, cộng 60 phút |
| Chuộc giấy tờ | (không cần tham số) | Tự tính tiền chuộc theo thời gian chơi đã cầm; trừ tiền, trả giấy tờ |
| Lấy xe ở Bãi giữ xe | mã xe | Kiểm tra đã có giấy tờ, đủ tiền phạt và phí lưu bãi; trừ tiền, trả xe về gara |
| Ký gửi / rút ký gửi | mã xe | Kiểm tra có giấy tờ; đổi trạng thái xe, hẹn thời điểm trả tiền |
| Mượn / trả tiền bạn thân | (không cần tham số) | Kiểm tra điểm tình bạn và khoản mượn đang có; cộng / trừ tiền |
| Đóng tiền trọ / gửi tiền về quê | mã biến cố | Server tự biết số tiền cần trả, không nhận số tiền từ client |

### Chống hack riêng
- Client **không bao giờ gửi số tiền**. Server tự tính tiền cầm, tiền chuộc, tiền phạt, phí lưu bãi, tiền trọ, tiền biến cố, tiền mượn.
- **Đồng hồ cá nhân (thời gian chơi) do server đếm** và lưu trong dữ liệu người chơi. Client không chỉnh được để né lãi.
- Khóa giao dịch theo người chơi. Đổi trạng thái giấy tờ/xe và cộng/trừ tiền **trong cùng một bước**.
- Việc thu xe quá hạn chạy ở server khi người chơi vào game hoặc đang online, có ghi log.

---

## D4. CSGT TUẦN TRA LƯU ĐỘNG

### Ý tưởng
- **Không có chốt cố định.** CSGT là các **đội tuần tra di chuyển trên đường**.
- Người chơi không biết trước họ ở đâu. Chỉ biết khi **nhìn thấy** hoặc **nghe thấy** (còi, đèn xoay).
- Mỗi chuyến giao hàng thành một lần "đọc đường": thấy đèn xoay phía trước thì đi tiếp, giảm tốc hay rẽ ngõ?

### 1. Đội tuần tra
- Mỗi đội gồm **2 CSGT trên 1–2 xe máy**, có đèn xoay xanh đỏ và tiếng còi tuýt. Tốc độ tuần tra **khoảng 35 km/h**.
- Đội **chạy theo mạng lưới điểm đường đi (waypoints)** trên các tuyến chính.
  - Ngã rẽ tiếp theo được chọn theo bảng trọng số trong Config: đường lớn đi nhiều hơn, ngõ nhỏ không đi.
- Thỉnh thoảng đội **dừng lại lập chốt tạm** ở một trong các **điểm được phép lập chốt** (lề đường rộng, gần ngã tư):
  - Dựng biển "Trạm kiểm soát", cọc tiêu; 1 CSGT đứng giữa đường vẫy gậy.
  - Đứng **2–3 phút** rồi dọn đi chỗ khác.
  - ~~Đoạn có chốt tạm lên mức Đông~~ — **bỏ (11/12, #138)**: dữ liệu tắc hiện trên bản đồ và làm app chỉ đường vòng tránh, thành "báo chốt" (#30). Chỉ có hàng cọc tiêu thu hẹp làn.
- **Số đội theo số người trong server:** khoảng **1 đội / 5 người chơi**, tối đa **3–4 đội** (cân chỉnh khi playtest).

### 2. Giới hạn tốc độ trên đường (dùng cho bắn tốc độ)
| Loại đường | Giới hạn | Ghi chú |
| --- | --- | --- |
| Ngõ, phố cổ | **30 km/h** | Đường hẹp, đông người |
| Phố thường | **50 km/h** | |
| Đường lớn | **60 km/h** | |
| Đường vành đai / trục chính liên khu | **70 km/h** | |

- Đây là giới hạn **trong game** (để cân bằng gameplay), không phải trích dẫn luật giao thông thật.
- Xe đạp (tối đa 27–32 km/h) gần như không bao giờ quá tốc độ. Phân khối lớn (tối đa 76–82 km/h) phải tự kiềm chế khi đi trong phố.
- Khi đường tắc, tốc độ tối đa thực tế còn thấp hơn: Đông 35 / Tắc 15 / Tắc cứng 6 km/h, nhân với hệ số lách.

### 3. Ba trạng thái của đội tuần tra
| Trạng thái | CSGT làm gì | Người chơi cần lo gì |
| --- | --- | --- |
| **Đang chạy tuần tra** | Chạy trên đường, chỉ tuýt **vi phạm rõ ràng** trong tầm nhìn: vượt đèn đỏ, không đội mũ bảo hiểm, chạy quá tốc độ khi lướt qua, đi lên vỉa hè | Đi đúng luật là an toàn, kể cả khi đang cầm giấy tờ |
| **Lập chốt tạm** | Kiểm tra **mọi xe máy đi qua vùng chốt** (mũ bảo hiểm, bằng lái, giấy tờ xe) | Đang cầm giấy tờ / chưa có bằng lái thì **nên rẽ ngõ đi vòng** |
| **Bắn tốc độ** (đi kèm chốt tạm) | 1 CSGT cầm súng bắn tốc độ, đứng **trước chốt khoảng 50 m (≈ 180 studs)** | Chạy quá giới hạn của đoạn đường thì bị dừng ở chốt |

### 4. Phát hiện & tuýt còi
- CSGT có **vùng nhìn** hình nón phía trước, dài **khoảng 30 m (≈ 110 studs)**. Ngoài vùng nhìn hoặc bị nhà che thì không bị phát hiện.
- Khi bị phát hiện: có tiếng **tuýt còi**, CSGT vẫy gậy, và **xe người chơi tự giảm tốc rồi dừng lại**.
  - Không có cơ chế bỏ chạy, để đơn giản, dễ chơi trên điện thoại và không biến thành game rượt đuổi.
- **Màn kiểm tra khoảng 5 giây**:
  - CSGT đi tới, kiểm tra lần lượt (mũ bảo hiểm ✓, bằng lái ✓, giấy tờ ✗…).
  - Hiện **biên bản**: lỗi, tốc độ đo được / giới hạn (km/h), mức phạt (bảng mức phạt ở mục D).
  - Nộp phạt rồi đi tiếp, hoặc bị **tạm giữ xe** (mục D3.5).
- **Xe đạp** chỉ bị tuýt khi vượt đèn đỏ, không bị kiểm tra giấy tờ / bằng lái. **Xe 50 cc** không bị kiểm tra bằng lái.
- Nếu người chơi không có lỗi, thời gian bị kiểm tra được **cộng thêm vào thời gian cho phép của đơn**, để người đi đúng luật không bị trễ đơn oan.

### 5. Luật công bằng (để người chơi không bực mình)
- **Miễn kiểm tra 3 phút** sau mỗi lần bị kiểm tra (kể cả khi không có lỗi), để không bị bắt liên tục.
- **Vùng an toàn không có CSGT** (bán kính khoảng 30 m) quanh:
  - điểm hồi sinh, nhà trọ / gara;
  - Tiệm cầm đồ, Chợ xe cũ, Cửa hàng xe, Bãi giữ xe;
  - Rạp chiếu phim.

  Như vậy không ai bị "phục" ngay trước cửa.
- **Luôn có đường vòng:** điểm lập chốt nào cũng có ngõ / đường nhỏ song song để né, chỉ mất thêm thời gian giao đơn.
- **Không lập chốt** trong **2 phút đầu** khi người chơi mới vào game.
- **Trời mưa to**: đội tuần tra **ít lập chốt hơn** (trú mưa). Chi tiết vui, đúng chất Việt Nam.
- **Đêm khuya** (23:00–05:00 giờ game): ít đội tuần tra hơn nhưng **bắn tốc độ nhiều hơn**, vì đường vắng dễ phóng nhanh.
- Bị kiểm tra mà **đúng luật thì không mất gì** ngoài vài giây. Điều này khuyến khích người chơi đội mũ, có bằng lái, giữ giấy tờ.

### 6. Thông tin để người chơi "đọc đường"
- **Bản đồ nhỏ:** chỉ hiện biểu tượng còi **khi đội tuần tra đã trong tầm nhìn** của người chơi (không hiện trên toàn bản đồ).
- **Âm thanh:** nghe tiếng còi tuýt / loa từ xa (khoảng 80 m) khi lại gần chốt tạm. Ban đêm thấy **đèn xoay từ xa** rõ hơn.
- ❌ **Đã bỏ (20/11, quyết định #30): tin đồn vị trí chốt CSGT ở quán trà đá.**
  - Lý do: ở Việt Nam, việc "báo chốt" giúp người khác né lực lượng chức năng là chủ đề nhạy cảm và từng bị xử lý ngoài đời.
  - Game không nên dạy người chơi làm điều này.
- **Không** làm tính năng "báo chốt" giữa người chơi với nhau.
- Thông điệp của game là **đi đúng luật thì không sợ gì**. Đường vòng chỉ là lựa chọn đường đi bình thường, **không** dùng câu chữ kiểu "né CSGT" trong UI, hướng dẫn hay nhiệm vụ.

### 6b. Lưu ý riêng cho Việt Nam khi làm CSGT
- **Đồng phục cách điệu**: màu tương tự nhưng **không dùng quân hiệu, cấp hiệu, phù hiệu, biển hiệu hay chữ viết tắt thật của lực lượng Công an**. Xe tuần tra không in logo thật.
- Hình ảnh CSGT **lịch sự, đúng mực**:
  - Không chế giễu.
  - Không có cảnh hối lộ, "làm luật", nhận tiền ngoài biên bản.
  - Không có cảnh bạo lực.
- Tiền phạt trong game chỉ là **cơ chế trò chơi**. Không trích dẫn mức phạt hay điều luật thật.

### 7. Hiệu năng & kỹ thuật
- Đội tuần tra **do server điều khiển**: di chuyển theo waypoint, không dùng pathfinding nặng; số lượng ít (tối đa 3–4 đội).
- **Việc phát hiện tính ở server** (kiểm tra khoảng cách và vùng nhìn khoảng mỗi 0,5 giây). Client chỉ hiển thị hiệu ứng.
- Với StreamingEnabled:
  - Đội ở xa người chơi không cần tải.
  - Model đội tuần tra để **ModelStreamingMode = Atomic** (tải trọn bộ, không bị mất nửa người).
- Test trên điện thoại tầm trung với **3–4 đội và 15–20 người chơi** cùng lúc.

### Chống hack riêng
- **Server quyết định** ai bị phát hiện, kết quả kiểm tra, mức phạt. Client không tự báo "tôi có giấy tờ / tôi không bị thấy".
- Tốc độ của người chơi khi đi qua vùng bắn tốc độ được **đo ở server** (từ vị trí theo thời gian, đổi ra km/h), không lấy số từ client.
- Việc xe tự dừng khi bị tuýt được **khóa ở server** trong lúc kiểm tra. Nếu client cố chạy tiếp, server kéo xe về hoặc xử lý như tạm giữ xe.
- Không bán Gamepass / vật phẩm Robux nào giúp né hoặc miễn kiểm tra.

---

## D5. TIỀN CÔNG THEO QUÃNG ĐƯỜNG (đã tính toán cân bằng — đơn vị km, km/h, giây)

### Ý tưởng
- **Đơn càng xa càng nhiều tiền**, nhưng cũng **tốn xăng, tốn năng lượng, dễ gặp CSGT và tắc đường hơn**.
- **Xe chậm hợp đơn gần, xe nhanh hợp đơn xa.** Điều này tự nhiên mà có, không cần ép:
  - Với xe đạp, đơn gần hay trung bình đều cho tiền mỗi phút gần như nhau.
  - Với xe nhanh, thời gian chết (lấy hàng, giao hàng) chiếm tỉ lệ lớn ở đơn gần, nên chạy đơn xa mới "đáng".
- **Xe mới mở khóa loại hàng giá trị hơn**, tạo lý do để mua xe tốt hơn ngoài tốc độ.
- Người chơi luôn **thấy trước tiền công, quãng đường (km), xăng ước tính, sao khách, đoạn tắc** trên điện thoại, và tự quyết định đơn nào lời.

### 1. Công thức
```
Tiền công gốc = Phí cơ bản + Đơn giá × Quãng đường giao (km)
                Phí cơ bản = 7.500đ    (bù thời gian chạy tới quán + lấy hàng + giao tận tay)
                Đơn giá    = 32.000đ / km   (= 3.200đ / 100 m)

Tiền công     = Tiền công gốc
              × Hệ số loại hàng        (mục 3)
              × Thưởng đường xa        (mục 2)
              × Hệ số thời điểm        (mục 5)
              × Hệ số đúng giờ         (mục 4)
              × Phụ phí COD            (×1,05 nếu là đơn thu hộ — mục 6, D8)
              × Đặc tính hàng          (+5% / −15% — "TÍNH NĂNG 100 MÓN HÀNG SHIP.md")
              × Tin đồn quán trà đá    (×1,10 nếu đang có, 5 phút)
              × Thưởng món đặc biệt    (hiếm +20% / theo mùa +10% / hàng sống +10%)
              + Phụ phí cầu thang      (mục 6)
              + Khách bo               (mục 6)
```
- **Quãng đường giao** là quãng đường từ quán tới nhà khách, **tính theo đường đi thật trên mạng lưới đường** (server tính sẵn khi tạo đơn), **không** đo đường chim bay.
- Đoạn **chạy tới quán** không tính tiền riêng, vì đã nằm trong phí cơ bản. Điện thoại ưu tiên hiện đơn có quán **gần người chơi (trong khoảng 80–170 m)**.
- **Giao diện nhân vật không ảnh hưởng tiền công** (mục D7).

### 2. Bốn dải quãng đường
| Dải | Quãng đường giao | (studs, để dựng map) | Thưởng đường xa | Xe được nhận | Ví dụ |
| --- | --- | --- | --- | --- | --- |
| **Gần** | dưới 0,2 km | < ~700 | ×1,00 | Mọi xe | Trong cùng phố |
| **Trung bình** | 0,2 – 0,5 km | ~700 – 1.800 | ×1,00 | Mọi xe | Sang phố bên cạnh |
| **Xa** | 0,5 – 1,0 km | ~1.800 – 3.600 | ×1,10 | Xe số trở lên | Từ phố cổ ra rìa khu |
| **Liên khu** | 1,0 – 1,7 km | ~3.600 – 6.000 | ×1,20 | Xe ga tầm trung trở lên | Cầu Giấy ↔ Hồ Gươm |

*Thưởng đường xa bù cho rủi ro: tốn xăng, tốn năng lượng, đi qua nhiều đoạn có CSGT tuần tra và tắc đường.*

### 3. Loại hàng (mở khóa theo **cấp xe**, mọi mẫu xe trong cấp như nhau)
| Loại hàng | Hệ số | Xe tối thiểu | Lý do trong game |
| --- | --- | --- | --- |
| Đồ ăn, đồ uống | ×1,0 | Xe đạp | Nhẹ, gọn |
| Tạp hóa, hàng cồng kềnh | ×1,4 | Xe số | Xe đạp không chở nổi |
| Hàng giá trị (điện thoại, mỹ phẩm…) | ×1,8 | Xe ga tầm trung | Cần cốp xe, khách tin tưởng |
| Hàng cao cấp, khách VIP | ×2,6 | Xe ga cao cấp | Khách yêu cầu xe đẹp, giao lịch sự |
| Hỏa tốc liên khu | ×3,8 | Phân khối lớn | Cần chạy xa và nhanh |

- Có thể thêm điều kiện **cấp shipper** cho hàng giá trị trở lên (vd cấp 10, 20, 30), để người mua xe bằng Robux vẫn phải tích lũy uy tín.
- Không có đơn giao **thuốc / dược phẩm**.
- Đơn hàng giá trị trở lên chỉ đến từ khách **từ 3 sao** (mục D8).
- 100 món cụ thể của 5 loại hàng: xem "TÍNH NĂNG 100 MÓN HÀNG SHIP.md".

### 4. Thời gian cho phép & hệ số đúng giờ
```
Thời gian cho phép (giây) = (Quãng đường tới quán + Quãng đường giao) (km)
                            ÷ Tốc độ trung bình của xe đang dùng (km/h) × 3.600 × 1,4
                            + 30 giây
                            (đã tính tốc độ thật trên các đoạn tắc lúc nhận đơn)
                            (+ thời gian bị CSGT kiểm tra nếu người chơi không có lỗi)
                            (+ thời gian bù nếu tắc phát sinh sau khi nhận đơn)
```
| Giao trong | Hệ số |
| --- | --- |
| ≤ 75% thời gian cho phép (**giao nhanh**) | ×1,15 |
| ≤ 100% (**đúng giờ**) | ×1,00 |
| Trễ ≤ 50% | ×0,80 |
| Trễ hơn nữa | ×0,50 (**không bao giờ thấp hơn mức này**) |

- Thời gian cho phép tính theo **xe đang dùng** (theo đúng mẫu xe), nên xe đạp không bị thiệt so với PKL.

### 5. Hệ số thời điểm (theo đồng hồ thế giới, lịch ở mục A2.3)
| Điều kiện | Giờ trong game | Thời gian thực mỗi ngày | Hệ số |
| --- | --- | --- | --- |
| Bình thường | còn lại | 12 phút | ×1,00 |
| **Cao điểm trưa** (có tắc) | 10:00 – 13:00 | 3 phút | ×1,20 |
| **Cao điểm tối** (có tắc) | 17:00 – 20:00 | 3 phút | ×1,20 |
| **Đêm khuya** (không tắc) | 23:00 – 05:00 | 6 phút | ×1,15 |
| **Trời mưa** (sự kiện ngẫu nhiên chung server, tắc thêm 1 mức) | bất kỳ | vài phút | ×1,25 |
| **Trần tối đa khi cộng dồn** | | | **×1,40** |

- ✅ **Đã chốt giữ ×1,2.** Sau khi tính tắc đường, thu nhập trung bình cả ngày (không tính mưa) cao hơn khung giờ bình thường **khoảng 3–4%** (mục D).
- Hệ số được **chốt lúc nhận đơn** (hiện trên thẻ đơn) và không đổi giữa chừng, để người chơi không bị "hụt" khi hết giờ cao điểm lúc đang giao.

### 6. Cộng thêm, bom hàng
- **Phụ phí cầu thang** (nhà tập thể): **+3.000đ mỗi tầng, tính từ tầng 3**, kèm tốn năng lượng.
- **Khách bo:** khoảng **10% số đơn** được khách bo thêm **10% tiền công**. Khoản này miễn phí, không mua bằng gì, nên không dính chính sách vật phẩm ngẫu nhiên.
- **Đơn thu hộ (COD):** chiếm khoảng 40% số đơn, **trả thêm 5%** vì shipper chịu rủi ro bom hàng.
- **Bom hàng** (chi tiết **mục D8** và tài liệu **"TÍNH NĂNG BOM HÀNG.md"**):
  - Chỉ xảy ra với đơn COD, trung bình **khoảng 4%** (tùy sao khách).
  - Có **gọi lại cứu đơn**.
  - Bị bom thì nhận **30% tiền công**. Mang hàng trả về quán thì được thêm 20%. Đồ ăn được giữ lại ăn.
- **Hủy đơn sau khi nhận** (✅ đổi 27/11 theo quyết định #92, #93): không mất tiền, **mất chuỗi nhận đơn** và **60 giây không nổ đơn mới**. ~~Giảm điểm uy tín, hủy nhiều thì ít đơn giá trị hơn~~ (bỏ). **Bỏ qua đơn** (không bấm nhận) thì không mất gì; nhận liên tiếp 5 đơn được +10% tiền công ở đơn thứ 5 (#92).

### 7. Bảng tiền công mẫu (khung giờ bình thường, giao đúng giờ, đơn đã thanh toán)
| Loại hàng \ Quãng đường | Gần 0,14 km | Trung bình 0,36 km | Xa 0,70 km | Liên khu 1,26 km |
| --- | --- | --- | --- | --- |
| Đồ ăn (×1,0) | 12.000đ | 19.000đ | 32.900đ | 57.400đ* |
| Tạp hóa (×1,4) | 16.800đ | 26.600đ | 46.000đ | 80.300đ* |
| Hàng giá trị (×1,8) | 21.600đ | 34.200đ | 59.200đ | 103.300đ |
| Hàng cao cấp (×2,6) | 31.100đ | 49.500đ | 85.500đ | 149.200đ |
| Hỏa tốc (×3,8) | 45.500đ | 72.300đ | 125.000đ | 218.100đ |

*\* Đơn liên khu chỉ hiện cho xe ga tầm trung trở lên. Đơn thu hộ (COD) cộng thêm 5%.*

### 8. Thông số **xe gốc** dùng để cân bằng (đo lại khi playtest ở giai đoạn 1)
*Thông số các mẫu xe khác trong cùng cấp lệch tối đa khoảng ±5% (xem "TÍNH NĂNG DANH SÁCH XE.md").*

| Xe gốc | Tốc độ tối đa | Tốc độ trung bình thực tế* | Xăng / km | Chi phí / phút (xăng + ăn uống ~1.500đ + trọ ~2.500đ) |
| --- | --- | --- | --- | --- |
| Chiến Mã Của Bố | ~29 km/h | ~22 km/h | 0đ | ~4.000đ |
| Xe số Lì Đòn | ~50 km/h | ~38 km/h | ~2.300đ | ~5.500đ |
| Xe ga tầm trung Cốp Vô Cực | ~59 km/h | ~45 km/h | ~3.300đ | ~6.500đ |
| Xe ga cao cấp Sếp Ơi | ~68 km/h | ~52 km/h | ~4.600đ | ~8.000đ |
| PKL Ngầu Lòi | ~79 km/h | ~60 km/h | ~6.900đ | ~11.000đ |

*\* Tốc độ trung bình ở **khung giờ bình thường**, đã tính cả dừng đèn đỏ, vào cua, xe cộ thường ngày và việc tuân thủ giới hạn tốc độ, nên thấp hơn tốc độ tối đa. Giờ cao điểm có tắc thì chậm hơn nữa (tài liệu Tắc đường).*

*Trong code: tốc độ (studs/s) ≈ số km/h, vì 1 stud/s ≈ 1,008 km/h.*

*Mỗi đơn tốn thêm khoảng 25 giây (lấy hàng, đi bộ giao) và trung bình khoảng 0,08 km chạy tới quán.*

### 9. Kết quả cân bằng (mô phỏng xe gốc chạy các đơn điển hình của nó, khung giờ bình thường)
| Xe | Đơn điển hình | Tiền công TB / đơn | Thời gian TB / đơn | Thu nhập gộp / phút | Thu nhập ròng / phút | Mục tiêu (mục D) |
| --- | --- | --- | --- | --- | --- | --- |
| Xe đạp | Đồ ăn 0,14 & 0,36 km | ~15.500đ | ~1 phút 19 giây | ~11.700đ | **~7.700đ** | 8.000đ ✅ |
| Xe số | Tạp hóa 0,36/0,70 km + đồ ăn | ~31.100đ | ~1 phút 18 giây | ~24.000đ | **~18.500đ** | 18.000đ ✅ |
| Xe ga tầm trung | Hàng giá trị 0,70/1,26 km + tạp hóa | ~68.500đ | ~1 phút 40 giây | ~40.900đ | **~34.400đ** | 35.000đ ✅ |
| Xe ga cao cấp | Hàng cao cấp 1,26/0,70 km + hàng giá trị | ~122.700đ | ~1 phút 50 giây | ~67.100đ | **~59.100đ** | 60.000đ ✅ |
| Phân khối lớn | Hỏa tốc 1,40 km + hàng cao cấp | ~202.800đ | ~1 phút 50 giây | ~110.600đ | **~99.600đ** | 100.000đ ✅ |

- Sai lệch so với mục tiêu **dưới 3%**.
- Tính thêm giờ cao điểm có tắc và bom hàng thì thu nhập thực tế cao hơn bảng này **khoảng 3–4%**.
- Giá xe ở mục D đã được giãn ra (20/11). Thu nhập mỗi phút **không đổi**.

### 10. Vì sao xe nhanh nên chạy đơn xa (kiểm chứng)
Thời gian 1 đơn và tiền mỗi phút (chưa trừ chi phí) khi chạy **cùng một loại đơn đồ ăn**:
| Xe | Gần 0,14 km | Trung bình 0,36 km | Xa 0,70 km | Liên khu 1,26 km |
| --- | --- | --- | --- | --- |
| Xe đạp | 1:01 · 11.700đ/ph | 1:37 · 11.800đ/ph | *(không nhận)* | *(không nhận)* |
| Xe số | 0:46 · 15.600đ/ph | 1:07 · 17.100đ/ph | 1:39 · 20.000đ/ph | *(không nhận)* |
| Xe ga tầm trung | 0:43 · 16.800đ/ph | 1:00 · 19.000đ/ph | 1:27 · 22.600đ/ph | 2:12 · 26.200đ/ph |
| Xe ga cao cấp | 0:40 · 17.800đ/ph | 0:56 · 20.600đ/ph | 1:19 · 25.000đ/ph | 1:57 · 29.300đ/ph |
| Phân khối lớn | 0:38 · 18.800đ/ph | 0:51 · 22.200đ/ph | 1:12 · 27.500đ/ph | 1:45 · 32.800đ/ph |

*(Thời gian ghi dạng phút:giây.)*
- **Xe đạp:** đơn gần hay đơn trung bình cho tiền gần như nhau, nên người mới không bị ép chạy xa.
- **Xe nhanh:** đơn xa cho tiền mỗi phút cao hơn đơn gần **khoảng 75%**, nên người chơi tự nhiên chuyển sang đơn xa và **không tranh đơn gần** với người mới.
- Mỗi người có **danh sách đơn riêng**, nên người chơi xe xịn không "cướp" đơn của người mới.

### 11. Thẻ đơn hàng trên điện thoại (ví dụ: xe ga tầm trung)
```
🛵 HÀNG GIÁ TRỊ — Hộp điện thoại     💵 Thu hộ 450.000đ     🕔 17:42  🔥 Cao điểm ×1,2
Khách: Chị Lan ⭐⭐⭐⭐⭐
Quán: Tiệm Mũ Nâu (cách bạn 120 m)
Giao tới: Nhà tập thể Kim Liên, tầng 4
Quãng đường giao: 0,70 km (Xa)
⚠️ Tuyến có đoạn Tắc (Kim Liên) — dự kiến +40 giây
Tiền công: 74.600đ  (59.200đ × 1,2 cao điểm × 1,05 COD)  + cầu thang 6.000đ
Thời gian cho phép: 2 phút 41 giây (đã tính tắc)
Xăng ước tính: ~2.700đ  → Lời ước tính: ~77.900đ
[ NHẬN ĐƠN ]   [ BỎ QUA ]
```
Giao xong sẽ hiện **bảng chi tiết**: phí cơ bản, quãng đường (km), từng hệ số, thưởng/phạt. Người chơi hiểu vì sao mình được số tiền đó.

### 12. Chống hack riêng cho tiền công
- **Server tạo đơn, tính quãng đường, tính tiền công.** Client chỉ gửi **mã đơn** khi nhận / giao.
- **Hàng hóa được theo dõi ở server**: phải đã lấy hàng ở đúng quán và có mặt ở đúng nhà khách mới được giao.
- **Thời gian tối thiểu**: nếu giao nhanh hơn `Quãng đường ÷ (Tốc độ tối đa của mẫu xe × 1,2)` thì không trả thưởng và ghi log nghi hack. Lặp lại nhiều lần thì cảnh cáo.
- Giới hạn **số lần làm mới danh sách đơn** (vd 1 lần / 30 giây) và **số đơn giao mỗi phút**.
- Không cho nhận đơn liên khu hoặc loại hàng chưa mở khóa, dù client cố gửi mã đơn.
- Hệ số thời điểm và mức tắc lấy từ **server**, không lấy từ client.

### 13. Cần chỉnh khi playtest
- Đo lại **tốc độ trung bình thực tế (km/h)** từng xe trên bản đồ thật, rồi chỉnh Đơn giá / Hệ số loại hàng.
- Nếu người chơi **chỉ chạy một loại đơn**: điều chỉnh tỉ lệ xuất hiện các loại đơn trong danh sách.
- Nếu người chơi **né hẳn giờ cao điểm**: tăng nhẹ hệ số cao điểm lên ×1,3.
- Nếu **thời gian lên cấp quá dài** khiến người chơi bỏ game: giảm giá xe cấp đó (không cần sửa công thức tiền công).
- Theo dõi **thu nhập thực tế mỗi phút** và **độ dài phiên chơi** bằng AnalyticsService, so với bảng mục 9 và lịch ngày/đêm ở mục A2.

---

## D6. ĐI CHƠI VỚI BẠN THÂN & GIA ĐÌNH — RẠP CHIẾU PHIM

**Chi tiết đầy đủ ở tài liệu riêng "TÍNH NĂNG RẠP CHIẾU PHIM.md".** Tóm tắt:
- **Đi cùng:**
  - NPC bạn thân (nhắn tin rủ đi vào buổi tối);
  - hội bạn trong server (2–6 người, ngồi cạnh nhau trong **phòng chiếu chung**);
  - bố mẹ, khi có biến cố "lên Hà Nội thăm".
- **Giá:** vé 60.000đ (VIP 90.000đ), bỏng 30.000đ, nước ngọt có ga 20.000đ, combo 45.000đ. Một lần đi tốn khoảng **105.000đ**.
- **Thời gian:**
  - Suất chiếu mỗi 2 phút thực, từ 09:00 đến 23:00 giờ game.
  - Phim dài **khoảng 1 phút 30 giây**, có 2–3 lần bấm tương tác.
  - Cả lần đi mất khoảng 2–4 phút. Trong lúc đó không chạy đơn được, đây chính là chi phí cơ hội.
- **Thưởng cố định:** hồi đầy năng lượng, hiệu ứng **"Thư giãn"** 10–15 phút, **điểm tình bạn / điểm Hiếu thảo**, ảnh check-in, huy hiệu.
  - **Không tăng tiền công**: xem phim là giải trí, không phải cách cày tiền.
  - Nhận thưởng tối đa **1 lần / 24 phút chơi**.
- **Tuân thủ** (xem lưu ý mục B): không người yêu / hẹn hò, không ghế đôi, không animation thân mật, không phòng chiếu riêng, phim tự dựng, không thương hiệu thật.

---

## D7. GIAO DIỆN NHÂN VẬT (đã chốt)

### Ý tưởng
- "Sinh viên", "Giám đốc vỡ nợ"… **không phải chỉ số khởi đầu**. Đây là **giao diện nhân vật** (ngoại hình + câu chuyện riêng), bán trong **Cửa hàng giao diện**, cùng khu với cửa hàng xe đặc biệt.
- Giao diện **đặc biệt** thì **mua bằng Robux**. Có thêm giao diện **miễn phí** và giao diện **mở bằng nhiệm vụ**, để người không nạp tiền vẫn có lựa chọn.
- **Chỉ thay ngoại hình và câu chuyện, KHÔNG tăng tiền công, tốc độ, năng lượng.** Như vậy không có "trả tiền để thắng", người không nạp không bị thiệt.

### Danh sách giao diện
| Giao diện | Cách có | Giá | Ngoại hình | Câu chuyện & điểm riêng |
| --- | --- | --- | --- | --- |
| **Shipper mới vào nghề** | Mặc định | Miễn phí | Áo phông, quần bò, mũ bảo hiểm, túi giữ nhiệt | Câu chuyện chung: lên Hà Nội lập nghiệp |
| **Sinh viên** | **Gamepass** | **79 R$** | Áo đồng phục trường **tự thiết kế** (không logo trường thật), balo, kính cận, mũ bảo hiểm dán sticker | Vừa đi học vừa chạy ship kiếm tiền học phí. Câu chào riêng của NPC ("Lại tranh thủ chạy giữa giờ học à?"); emote **"ôm sách chạy"**; hình nền điện thoại "lịch thi" |
| **Giám đốc vỡ nợ** | **Gamepass** | **149 R$** | Vest nhàu, cà vạt lệch, cặp da cũ, kính râm, mũ bảo hiểm cũ | Từng làm giám đốc, công ty phá sản, làm lại từ đầu bằng chiếc xe đạp. Giọng hài, nhẹ nhàng; **không** nhắc cờ bạc / rượu bia là lý do phá sản. Câu chào riêng ("Ơ, giám đốc lại đi ship à?"); emote **"gọi điện thoại cục gạch"**; hình nền điện thoại "biểu đồ cổ phiếu đi xuống" |
| **Combo Sinh viên + Giám đốc vỡ nợ** | **Gamepass** | **199 R$** | Cả 2 | Rẻ hơn mua lẻ 29 R$ |
| **Shipper kỳ cựu** | **Nhiệm vụ** (giao 500 đơn) | Miễn phí | Áo khoác shipper bạc màu, găng tay, huy hiệu trên mũ | Phần thưởng cho người chơi chăm chỉ, không cần nạp |

*Sau này thêm giao diện mới theo cùng khuôn: **mua thẳng, biết trước mình nhận gì, chỉ thay ngoại hình và câu chuyện**.*

### ✅ Đổi 20/11 (quyết định #29): có thêm **Túi mù Shipper** bằng Robux
- Sinh viên, Giám đốc vỡ nợ và 4 giao diện mới **có trong Túi mù Shipper**. Túi mù là các **ô bí ẩn "?"** trong cửa hàng, mua bằng Robux.
- Mọi giao diện **vẫn mua thẳng được** với giá như bảng trên.
- Túi mù làm đúng luật Roblox:
  - **Công bố tỉ lệ %** trước khi mua.
  - Dùng **PolicyService**: nước bị hạn chế thì ẩn túi.
  - **Cấm trao đổi**.
  - Không ra trùng, có bộ đếm đảm bảo.
- Chi tiết: **"TÍNH NĂNG CỬA HÀNG ĐẶC BIỆT & TÚI MÙ ROBUX.md"**.
- **Hộp Quà Chăm Chỉ** (xe ba gác, xe lôi, Hoài Cổ Bạch Bạch, scooter) vẫn **mở bằng điểm nhiệm vụ**, miễn phí.

### Cân giá (lý do)
- Đặt giá **thấp hơn** Xe VIP (399 R$) và các xe đặc biệt (499 R$), vì giao diện chỉ thay ngoại hình nhân vật.
- **Giám đốc vỡ nợ đắt hơn Sinh viên** vì nhiều chi tiết hơn: vest, cặp da, emote điện thoại cục gạch, nhiều câu thoại hài.
- **Combo** khuyến khích người chơi mua cả 2.
- Giá chỉ là **gợi ý ban đầu**. Theo dõi tỉ lệ mua bằng AnalyticsService; có thể giảm giá dịp lễ (Tết; khai giảng cho giao diện "Sinh viên").

### Cách hoạt động
- **Tủ đồ** ở nhà trọ và trong menu điện thoại:
  - xem trước (xoay nhân vật);
  - **thử miễn phí 10 giây** trước khi mua;
  - đổi giao diện bất cứ lúc nào.
- Mua: bấm **"Mua bằng Robux"**, cửa sổ mua chính thức của Roblox hiện ra, mua xong mở khóa vĩnh viễn.
- Giao diện **chồng lên avatar Roblox** của người chơi hoặc thay bộ đồ (chọn 1 cách khi làm, test trên điện thoại).
- Giao diện **không đổi** cách CSGT và NPC xử lý về luật / tiền. Chỉ đổi **câu chào** và **câu chuyện mở đầu**.

### Kỹ thuật & chống hack
- Kiểm tra sở hữu Gamepass **ở server** (`MarketplaceService:UserOwnsGamePassAsync`) khi người chơi vào game và khi đổi giao diện. Client **chỉ gửi mã giao diện** muốn mặc.
- Lắng nghe sự kiện mua xong (`PromptGamePassPurchaseFinished`) ở server để mở khóa ngay. **Không tin** client tự báo "đã mua".
- Lưu **giao diện đang dùng** trong Profile. Giao diện mở bằng nhiệm vụ cũng lưu trong Profile, điều kiện kiểm tra ở server.
- Lưu ý nội dung: đồng phục không dùng logo trường thật; vest / cặp da không có logo hãng thật.

---

## D8. BOM HÀNG & TẮC ĐƯỜNG (tóm tắt — chi tiết ở tài liệu riêng)

### Bom hàng — **"TÍNH NĂNG BOM HÀNG.md"**
- **2 loại đơn:**
  - 💳 đã thanh toán: không bao giờ bị bom;
  - 💵 thu hộ (COD): khoảng 40% số đơn, **+5% tiền công**, có thể bị bom.
- **Sao uy tín của khách** hiện trên thẻ đơn: khách 5★ bom 1% … khách 1★ bom 20%, **trung bình khoảng 4%**. Khách từng bom bị tụt sao.
- **Server quyết định bom lúc shipper tới nơi.** Điện thoại tự gọi khách, với các tình huống: không nghe máy / đang bận / đổi ý / vắng nhà / "em không đặt".
- **Gọi lại cứu đơn:** tối đa 2 lần, mỗi lần khoảng 35% thành công; tối đa mất **khoảng 30 giây** ở cửa.
- **Bị bom:**
  - nhận **30% tiền công**, không bị tính trễ, không trừ uy tín;
  - **đồ ăn giữ lại ăn luôn**;
  - hàng khác **mang trả về quán trong 3 phút thì được thêm 20%**.
- **Luật công bằng:**
  - người mới không bị bom (10 phút đầu, 5 đơn COD đầu);
  - không bom 2 đơn liên tiếp;
  - tối đa 1 lần mỗi 10 đơn COD;
  - hàng giá trị chỉ đến từ khách từ 3★.
- **Kinh tế:** tổng thu nhập gần như không đổi (**khoảng +0,6%**).

### Tắc đường — **"TÍNH NĂNG TẮC ĐƯỜNG.md"**
- Tắc là **trạng thái của đoạn đường**, do server quyết định: 🟢 Thông thoáng · 🟡 Đông 35 km/h · 🔴 Tắc 15 km/h · 🟤 Tắc cứng 6 km/h.
- **Hệ số lách mặc định theo cấp:** xe đạp ×1,2 · xe số ×1,1 · ga tầm trung ×1,0 · ga cao cấp ×0,9 · PKL ×0,8. Từng mẫu xe lệch nhẹ ("TÍNH NĂNG DANH SÁCH XE.md").
- **Khi nào tắc:**
  - giờ cao điểm trên đường chính (ngõ không tắc theo giờ, nên luôn có đường tránh);
  - trời mưa: tắc thêm 1 mức;
  - sự kiện ngẫu nhiên: xe chết máy, rơi hàng, đào đường, ngập nước, cây đổ, phố đi bộ cuối tuần.
  - **Không** có tai nạn có người bị thương.
- **Công bằng:** bản đồ tô màu, chỉ đường theo tắc, thẻ đơn cảnh báo, thời gian giao tính theo tắc và được cộng bù.
- **Nhẹ cho điện thoại:**
  - xe NPC trang trí tạo ở client (khoảng 25 xe trên điện thoại), không cản đường;
  - giới hạn tốc độ do VehicleController áp, server kiểm tra.
- **Kinh tế:** giữ cao điểm ×1,2, thu nhập trung bình cả ngày **khoảng +3–4%** so với giờ bình thường (mục D).

---

## E. CHECKLIST CHỐNG HACK & CHỐNG PHÁ

- Tiền, EXP, mua bán, phạt: **chỉ server tính**.
- Remote: kiểm tra kiểu dữ liệu, rate limit, khoảng cách từ người chơi tới vật thể tương tác.
- **Xe:** client điều khiển vật lý, server kiểm tra:
  - vận tốc tối đa theo **mẫu xe** (km/h);
  - **mức tắc của đoạn đường**;
  - dịch chuyển bất thường.
- **Cửa hàng xe:** client chỉ gửi mã mẫu xe. Server kiểm tra giá, bằng lái, cấp shipper, chỗ Gara.
- **Đơn hàng & tiền công** (chi tiết mục D5):
  - server tạo đơn, tính quãng đường theo mạng lưới đường, tính tiền công;
  - server theo dõi hàng hóa và **đặc tính hàng** (vạch an toàn), kiểm tra thời gian giao tối thiểu;
  - không cho nhận lại ngay đơn vừa hủy.
- **Bom hàng** (chi tiết mục D8):
  - server quyết định bom và kết quả gọi lại;
  - người chơi không tự "báo bom" để giữ hàng;
  - tiền thu hộ không đi qua ví người chơi.
- **Tắc đường:** mức tắc, sự kiện, thời gian cho phép do server quyết định; client không tự báo "đường thông" (chi tiết mục D8).
- **Bán xe cũ:** chỉ nhận mã xe; server tự định giá, khóa giao dịch, xóa xe và cộng tiền cùng lúc (chi tiết mục D2).
- **Cầm / chuộc giấy tờ, bãi giữ xe, tiền trọ, biến cố, mượn tiền bạn thân:** server tự tính mọi số tiền và **tự đếm thời gian chơi cá nhân** (chi tiết mục D3).
- **Ngày/đêm, cao điểm, mưa, suất chiếu phim, món theo mùa:** đồng hồ thế giới và ngày thật lấy ở server; client chỉ hiển thị.
- **CSGT tuần tra** (chi tiết mục D4): server điều khiển đội tuần tra; server quyết định phát hiện, kết quả kiểm tra, tốc độ; khóa xe khi đang kiểm tra.
- **Rạp phim:** server bán vé, trừ tiền, xác nhận ngồi đủ thời gian mới trao thưởng. "Bao vé" phải được người nhận đồng ý (chi tiết ở tài liệu Rạp chiếu phim).
- **Gamepass / giao diện:** kiểm tra sở hữu ở server, không tin client báo "đã mua" (chi tiết mục D7).
- **Quán trà đá, khăn lạnh, nước tăng lực:** mua và dùng đều xử lý ở server, có thời gian chờ giữa 2 lần dùng.
- **Chia hóa đơn nhóm / rủ đi xem phim:** chỉ áp dụng khi người chơi **đã đồng ý vào nhóm**; rời nhóm được bất cứ lúc nào; có trần tối đa mỗi người phải trả.
- **Đẩy / chặn xe người khác:** tắt va chạm giữa xe người chơi (CollisionGroup) hoặc làm vùng an toàn. Xe NPC trang trí **không có va chạm**.
- **Free model / .rbxm / plugin lạ:** quét `require(số)`, `getfenv`, `loadstring`, script ẩn trước khi dùng. **Xe lấy từ Toolbox phải kiểm tra cả logo thật.**

---

## F. CHECKLIST TRƯỚC KHI PUBLIC

- [ ] Không còn thuốc lá, **dụng cụ hút (điếu cày, bật lửa, gạt tàn)**, rượu bia, các chữ "nhậu/bia/say", cờ bạc mô phỏng.
- [ ] **Không còn sản phẩm thuốc** (dầu gió, thuốc, cao dán, thuốc bổ) làm vật phẩm / đơn hàng / đồ trang trí. Không còn A10, A7.
- [ ] **Không còn nội dung yêu đương:**
  - không có "người yêu / hẹn hò / crush";
  - không ghế đôi;
  - không quà lãng mạn (hoa hồng, nhẫn, socola trái tim);
  - không animation nắm tay / khoác vai / tựa vai / ôm / hôn;
  - câu thoại NPC bạn thân đúng giọng bạn bè.
- [ ] **Không có không gian riêng tư:** không phòng chiếu riêng, không phòng VIP đóng cửa, không cho người chơi khác vào phòng trọ.
- [ ] **Không còn tên / logo thương hiệu thật**, kể cả:
  - Coca-Cola, CGV, VOV;
  - **tên và logo xe thật** (35 xe đều dùng tên tự đặt);
  - logo trường trên đồng phục "Sinh viên";
  - logo hãng taxi / xe buýt trên xe NPC.

  Phim chiếu ở rạp là phim tự dựng.
- [ ] **Không có tai nạn giao thông có người bị thương.** Câu thoại khách bom hàng không xúc phạm. **Hàng sống không bao giờ bị thương.**
- [ ] Mọi tài nguyên tải từ ngoài đều có ghi nguồn và giấy phép (CC-BY thì ghi công; không dùng NC / Editorial).
- [ ] **Túi mù Shipper** đã đạt các yêu cầu:
  - công bố tỉ lệ từng món **và cả bộ đếm bảo hiểm** trước khi mua;
  - ẩn ở nước bị hạn chế (PolicyService);
  - không trao đổi được;
  - mọi món đều có giá mua thẳng.
- [ ] **Riêng cho người chơi Việt Nam** (quyết định #30):
  - Không có **quốc kỳ, quốc huy** hay biểu tượng quốc gia làm tem / đồ trang trí.
  - Không có bản đồ Việt Nam. Nếu có thì **phải đầy đủ Hoàng Sa, Trường Sa**.
  - Không có nội dung chính trị, tôn giáo, mê tín, xuyên tạc lịch sử.
  - Không có hình ảnh **lá bài**.
  - Không mua bán vật phẩm giữa người chơi, không quy đổi ra tiền thật.
  - Không có khuyến mãi bằng hiện vật thật.
- [ ] **CSGT**: đồng phục cách điệu, không dùng phù hiệu thật, không có tin đồn hay "báo chốt" (mục D4.6b).
- [ ] **An toàn trẻ em**: không có câu thoại khuyến khích **giấu bố mẹ** hay giữ bí mật với người lớn.
- [ ] **Giao diện mua bằng Robux không tăng tiền công / tốc độ / năng lượng.** Không bán thứ gì chống bom hàng / né tắc đường / né CSGT.
- [ ] **Không có gói Robux nào hiện trong:** popup biến cố, nhắc tiền trọ, cảnh báo thu xe, lúc bị CSGT kiểm tra hoặc giữ xe, lúc vừa bị bom hàng.
- [ ] Đã làm Maturity & Compliance Questionnaire, **trả lời trung thực** (khu giao lưu, không gian riêng tư, nội dung lãng mạn), nhãn đúng với nội dung.
- [ ] Đã test trên điện thoại tầm trung với 15–20 người, 3–4 đội CSGT, **khoảng 25 xe NPC trang trí**; **cả ban ngày lẫn ban đêm, cả giờ tắc**.
- [ ] **Mọi chỗ hiển thị cho người chơi dùng km / m / km/h / phút:giây** (không lộ "studs").
- [ ] **Thu nhập thực tế mỗi phút của từng xe** khi playtest nằm trong khoảng ±15% so với bảng mục D5.9 (cộng thêm khoảng 3–4% do giờ cao điểm có tắc).
- [ ] Dữ liệu không mất khi thoát đột ngột / server đóng.
- [ ] **Test giao dịch khi mất mạng / bấm liên tục:** mua xe, bán xe, cầm / chuộc giấy tờ, lấy xe ở bãi, mua vé, bao vé, **mua Gamepass giao diện**, **bị bom hàng & trả hàng về quán**.
  - Kết quả phải đúng: không nhân đôi tiền, không mất xe oan, giao diện mở khóa đúng.
- [ ] **Test thoát game giữa chừng** trong các tình huống:
  - đang cầm giấy tờ / xe bị giữ / nợ trọ;
  - đang bị CSGT kiểm tra / đang giao đơn / **đang gọi khách bom hàng** / đang xem phim.

  Kết quả phải đúng: **đồng hồ cá nhân dừng đúng**, vào lại không bị phạt oan, không kẹt xe.
- [ ] Đã test vào server mới giữa đêm / giữa giờ cao điểm: hiển thị đúng giờ thế giới và mức tắc; đơn đang dở vẫn giữ hệ số đã chốt.
- [ ] Đã test luật công bằng CSGT (miễn kiểm tra 3 phút, vùng an toàn, luôn có đường vòng) và **luật công bằng bom hàng** (người mới, không bom liên tiếp).

---

## G. TÀI LIỆU CÒN CẦN VIẾT

1. **Tài liệu nhân vật & nhiệm vụ.**
   - Nhân vật: Anh Mười, Anh Bảy, **bạn thân**, bà chủ quán trà đá, Chú Tư buôn xe, chủ tiệm cầm đồ, chủ nhà trọ, đội CSGT, bố mẹ ở quê, **khách hàng NPC**…
   - Anh Mười, Anh Bảy đã làm nhưng chưa có mô tả.
   - Ghi rõ **các mốc điểm tình bạn / Hiếu thảo** và phần thưởng từng mốc.
2. **Kịch bản tin nhắn & câu thoại.**
   - Người nói: bố mẹ, em, bạn thân, chủ trọ, chủ tiệm cầm đồ, CSGT khi kiểm tra, khách hàng (khi nhận hàng, bo tiền, **bom hàng**, **ghi chú cho 100 món**), **Đài Giao thông Phố**, **câu chào riêng cho từng giao diện**.
   - Giọng ấm áp, hài hước nhẹ; **giọng bạn bè / gia đình, không lãng mạn**.
3. **Bản đồ mạng lưới đường.**
   - Nút giao lộ, tuyến tuần tra CSGT, điểm được phép lập chốt tạm và đường vòng tương ứng, vùng an toàn.
   - **Giới hạn tốc độ (km/h) từng đoạn**, **đường chính / đường tránh, điểm trũng, khu phố đi bộ**.
   - **Vị trí quán & nhà khách theo 4 dải quãng đường (km)**, **cây xăng và trạm sạc**.
   - **Ngõ, đường nhỏ và 4–6 ngõ cụt** của Khu 1 (quyết định #41).
4. **Danh sách quán & mặt hàng.**
   - Quán nào bán loại hàng nào, gắn với 100 món.
   - **Giờ mở cửa theo giờ trong game**: vd quán phở mở buổi sáng, quán ốc mở buổi tối, rạp 09:00–23:00.
5. **Danh sách phim tự dựng** cho rạp: tên phim, thể loại, nội dung 1 phút 30 giây, 2–3 khoảnh khắc tương tác.
6. **Bảng tài nguyên & giấy phép**: thêm cột Nguồn / Giấy phép vào bảng WEB & PLUGIN.
7. **Bảng cân bằng chi tiết còn lại**:
   - giá từng món ăn, đồ trang trí xe, quà tặng;
   - mức tiền biến cố theo cấp xe;
   - số đội CSGT, thời gian lập chốt;
   - tỉ lệ xuất hiện từng loại đơn, tần suất mưa, số đoạn Tắc cứng mỗi ngày;
   - **giá thi bằng lái**.
8. **Danh sách Remote đầy đủ**. Đã có phần Gara, Chợ xe cũ, Tiệm cầm đồ, Bãi giữ xe ở mục D2, D3.
9. **Công việc chưa thiết kế** (để sau): làm thêm ở quán / công trường, chở khách (xe ôm), du lịch, từ thiện.

---

## TRẠNG THÁI ĐÃ LÀM

- ✅ Anh Mười, Anh Bảy
- ⚠️ Rít điếu cày: **gỡ khỏi game**, thay bằng Quán trà đá chém gió trước khi Public
