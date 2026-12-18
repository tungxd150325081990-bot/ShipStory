# TÍNH NĂNG: BỊ BOM HÀNG (đã làm ở bước 3.10 — #103, 29/11/2026)

> Đi kèm "LỘ TRÌNH SHIPSTORY v2.md" (mục D5.6). Đơn vị: tiền VNĐ trong game, thời gian **giây / phút thực**.
> **Cập nhật 29/11 (#103):** server quyết định bom **lúc còn ~33 m tới nơi** (app tự gọi báo khách), không phải lúc bấm "Giao hàng" (mục 4); đang mang hàng trả về quán thì **tạm không nhận đơn mới** (mục 5). Mọi con số nằm ở `ServerModules/CauHinhDon` để cân bằng ở 6.7.

---

## 1. Ý tưởng
- "Bom hàng" là nỗi ám ảnh rất thật của shipper Việt Nam: chạy tới nơi thì **khách không nghe máy**, **đổi ý**, **"em không đặt"**…
- Trong game: bom hàng tạo **chút hồi hộp & hài hước**, cho người chơi **tự cân nhắc rủi ro** khi nhận đơn — nhưng **không được làm người chơi mất trắng hay bực mình**.
- Nguyên tắc: **rủi ro nhìn thấy trước** (sao của khách), **có cách cứu đơn** (gọi lại), **bị bom vẫn có bù**, **tổng thu nhập gần như không đổi** so với bảng đã cân bằng.

---

## 2. Hai loại đơn
| Loại đơn | Hiển thị trên thẻ đơn | Bị bom? | Tiền công |
| --- | --- | --- | --- |
| **Đã thanh toán** (khách trả trước qua app) | 💳 Đã thanh toán | **Không bao giờ** | Bình thường |
| **Thu hộ (COD)** (khách trả tiền khi nhận hàng) | 💵 Thu hộ 250.000đ | **Có thể** | **+5%** (phụ phí COD — vì shipper chịu rủi ro) |

- Tỉ lệ đơn trong danh sách: khoảng **60% đã thanh toán / 40% thu hộ** (chỉnh khi playtest).
- **Tiền thu hộ** (tiền hàng khách trả) do server **tự chuyển cho quán** — **không** đi qua ví người chơi → không ai lợi dụng "ôm tiền thu hộ", ví người chơi chỉ nhận **tiền công**.

---

## 3. Uy tín của khách (sao) — rủi ro nhìn thấy trước
Mỗi khách hàng (NPC) có **số sao uy tín** hiện ngay trên thẻ đơn COD:

| Sao khách | Tỉ lệ khách | **Tỉ lệ bom** | Gợi ý cho người chơi |
| --- | --- | --- | --- |
| ⭐⭐⭐⭐⭐ | 40% | **1%** | Yên tâm |
| ⭐⭐⭐⭐ | 30% | **3%** | Yên tâm |
| ⭐⭐⭐ | 18% | **6%** | Bình thường |
| ⭐⭐ | 9% | **12%** | Cân nhắc |
| ⭐ | 3% | **20%** | Rủi ro cao |
| **Trung bình** | | **≈ 4%** | Khớp con số đã chốt trong Lộ trình v2 |

- Khách **đã từng bom** sẽ **bị tụt sao** (thế giới tự cập nhật) → người chơi học được "khách khu này hay bom". *(Chưa làm ở 3.10: khách hiện là tên ngẫu nhiên mỗi đơn; làm khi có danh sách khách NPC cố định.)*
- Thẻ đơn ví dụ:
```
🍜 ĐỒ ĂN — 2 bát phở bò             💵 Thu hộ 120.000đ
Khách: Anh Tuấn ⭐⭐ (từng bom 2 lần)
Quãng đường giao: 0,36 km
Tiền công: 20.000đ (đã cộng 5% phụ phí COD)
[ NHẬN ĐƠN ]   [ BỎ QUA ]
```
- Bỏ qua đơn khách ít sao **không bị trừ uy tín** của người chơi.

---

## 4. Diễn biến khi sắp tới nơi giao (sửa 29/11, #103)
1. Đang đi giao, **còn ~33 m tới cửa nhà khách** (cùng lúc khách ra đứng chờ ở bước 3.8) → điện thoại **tự gọi báo khách** như shipper ngoài đời ("anh sắp tới").
2. **Server quyết định** đơn này có bị bom hay không (theo sao khách + luật công bằng) **ngay lúc này** — không biết trước khi nhận.
3. Nếu **không bom** → khách ra cửa đứng chờ, giao bình thường, nhận tiền công.
4. Nếu **có dấu hiệu bom** → **màn hình cuộc gọi** hiện giữa màn hình, **không ai ra cửa**; bấm gọi cửa lúc này server từ chối. 1 trong các tình huống:

| Tình huống | Tỉ lệ | Lời thoại (ví dụ) | Cơ hội cứu đơn |
| --- | --- | --- | --- |
| **Không nghe máy** | 35% | *Tút… tút… tút…* | Gọi lại được |
| **Khách đang xuống** | 20% | *"Anh chờ em một tí, em đang xuống!"* | Chờ **15 giây** → ~60% khách xuống nhận; không xuống thì thành "không nghe máy" |
| **Khách đổi ý** | 20% | *"Thôi anh ơi, em không lấy nữa…"* | Không cứu được (nghe xong ~5 giây là chốt bom) |
| **Khách vắng nhà** | 15% | *"Em đi vắng rồi, mai anh giao lại nhé!"* | Không cứu được |
| **"Em không đặt"** | 10% | *"Ơ, em có đặt gì đâu ạ?"* | Không cứu được |

### Nút "Gọi lại" (cứu đơn)
- Với tình huống **Không nghe máy / Đang xuống**: người chơi được **gọi lại tối đa 2 lần**, mỗi lần chuông đổ **~8 giây**.
- Mỗi lần gọi lại có **~35% khách nghe máy & ra nhận** → **cứu được đơn**, nhận **đủ tiền công** (khách ra cửa đứng chờ như đơn thường).
- Hết lượt gọi mà vẫn không được → **xác nhận bị bom**.
- Có nút **"💣 Báo bom"** để đi tiếp ngay; bỏ mặc cuộc gọi quá **60 giây** thì tự chốt bom.

---

## 5. Khi bị bom — người chơi nhận được gì?
| Khoản | Chi tiết |
| --- | --- |
| **Bồi thường từ app** | **30% tiền công** (nhận ngay) |
| **Thời gian đơn** | Không tính trễ, **không trừ uy tín** của người chơi |
| **Hàng bị bom** | Xử lý tùy loại hàng (bảng dưới) |

### Xử lý hàng bị bom
| Loại hàng | Cách xử lý | Thêm |
| --- | --- | --- |
| **Đồ ăn, đồ uống** | **Giữ lại ăn luôn** ("bị bom bát phở thì ăn bát phở") → hồi năng lượng theo món (khi có thanh năng lượng ở bước 4.5) | Miễn phí bữa ăn |
| **Tạp hóa, hàng cồng kềnh** | Tùy chọn **mang trả về quán** trong **3 phút** | **+20% tiền công** (tổng 50%) |
| **Hàng giá trị, hàng cao cấp** | Tùy chọn **mang trả về quán** trong **3 phút** | **+20% tiền công** (tổng 50%) |
| **Hỏa tốc** | Tùy chọn **mang trả về quán** trong **3 phút** | **+20% tiền công** (tổng 50%) |

- **Không bắt buộc** mang trả hàng: bấm **"Thôi, không trả"** (hoặc để quá 3 phút) thì app tự thu hồi, người chơi chỉ giữ 30%. Không bấm gì thì mặc định mang trả: thẻ đơn chỉ đường về quán, ôm hộp hàng, giữ **E** ở vòng sáng trước quán để trả.
- ~~Đang mang hàng trả về quán vẫn nhận đơn mới được~~ → **sửa 29/11 (#103): đang mang trả hàng thì tạm không nổ đơn mới / không nhận ở Chợ đơn** (1 lúc chỉ 1 việc, giao diện gọn); tối đa 3 phút, hoặc bấm "Thôi, không trả" là nhận đơn lại ngay.
- **Không được bán** hàng bị bom ra ngoài (tránh lợi dụng).

---

## 6. Luật công bằng (để không bực mình)
- **Người mới:** **không bị bom** trong **10 phút chơi đầu** và **5 đơn COD đầu tiên**.
- **Không bị bom 2 đơn liên tiếp**; tối đa **1 lần bom trong mỗi 10 đơn COD** → không có "chuỗi xui".
- **Đơn hàng giá trị trở lên** (hàng giá trị, cao cấp, hỏa tốc) chỉ đến từ khách **từ 3 sao trở lên** → đơn càng đắt, khách càng uy tín.
- Bị bom **không** ảnh hưởng điểm uy tín, bảng xếp hạng hay huy hiệu của người chơi.
- Câu thoại khách bom **hài, nhẹ nhàng**, **không** xúc phạm, **không** chửi bới.

---

## 7. Cho vui: thống kê & huy hiệu
- Tab **💰 Thu nhập** (đã có từ 3.9–3.10): số lần bị bom, số lần **cứu đơn thành công**, số lần trả hàng; đơn bị bom hiện trong "Đơn gần đây" với nhãn 💣. "Sổ tay shipper" đầy đủ + món ăn "bị bom" ngon nhất làm ở Giai đoạn 5.
- Huy hiệu hài hước (Giai đoạn 5):
  - **"Shipper kiên cường"** — bị bom 10 lần mà vẫn chạy tiếp.
  - **"Thánh gọi lại"** — cứu đơn thành công 20 lần.
  - **"Ăn bom no bụng"** — ăn 10 món đồ ăn bị bom.
- **Đồng nghiệp ở quán trà đá** an ủi: *"Bị bom à? Thôi ngồi uống cốc trà đá đi, chuyện thường ngày ở huyện!"* (tin đồn có thể là *"Khu tập thể X dạo này hay bom lắm đấy"*).

---

## 8. Cân bằng kinh tế (đã tính toán)
| Chỉ số | Giá trị |
| --- | --- |
| Tỉ lệ bom trung bình trên đơn COD | **≈ 4,06%** |
| Tiền kỳ vọng 1 đơn COD so với 1 đơn đã thanh toán (gồm +5% phụ phí, bồi thường 30%, một nửa người chơi trả hàng về quán +20%) | **≈ ×1,024** |
| Thời gian kỳ vọng thêm do bom (chờ, gọi lại ~20 giây) | **≈ +0,8%** |
| Tiền/phút đơn COD so với đơn đã thanh toán | **≈ ×1,016** |
| **Ảnh hưởng lên tổng thu nhập** (40% là đơn COD) | **≈ +0,6% — gần như không đổi** ✅ |

→ **Bảng thu nhập & tiến trình mua xe không phải chỉnh** vì bom hàng. Đơn COD **hơi lời hơn một chút** để bù rủi ro, người chơi khôn (chọn khách nhiều sao, biết gọi lại) sẽ được lợi hơn.

---

## 9. Kỹ thuật & chống hack
- **Server** tạo đơn, gán khách & sao, quyết định **bom / không bom lúc người chơi còn ~33 m tới nơi** (`C.KC_BAO_KHACH`; không quyết định sẵn lúc tạo đơn để tránh lộ dữ liệu cho client).
- Kết quả **gọi lại** (khách nghe máy hay không) cũng **do server quyết định**; client chỉ hiển thị cuộc gọi (`Client/CuocGoi`).
- Người chơi **không thể tự "báo bom"** để giữ hàng khi server chưa xác nhận dấu hiệu bom.
- Tiền thu hộ **không đi qua ví người chơi**; bồi thường & thưởng trả hàng tính ở server.
- Trả hàng về quán: server kiểm tra **đúng hàng, đúng quán, trong 3 phút, đã xuống xe và đứng ở vòng sáng trước quán**.
- Luật công bằng (người mới, không bom liên tiếp, 1 lần / 10 đơn) **kiểm tra ở server**.
- Không có Gamepass / vật phẩm Robux nào **chống bom hàng** (giữ rủi ro công bằng cho mọi người).

---

## 10. Cần đo khi playtest
- Tỉ lệ bom thực tế, tỉ lệ cứu đơn bằng gọi lại, tỉ lệ người chơi trả hàng về quán.
- Người chơi có **né hẳn đơn COD** không → nếu có, tăng phụ phí COD lên +8–10%.
- Người chơi có **bực mình** không → nếu có, giảm tỉ lệ bom khách 1–2 sao.

---

## 11. Việc cần làm (gắn vào Lộ trình v2)
- [x] Giai đoạn 3 (bước 3.10, 29/11): loại đơn đã thanh toán / thu hộ, sao khách, quyết định bom ở server, cuộc gọi & gọi lại, bồi thường, trả hàng về quán.
- [ ] Khách NPC cố định "từng bom N lần" + tụt sao.
- [ ] Giai đoạn 5: câu thoại khách bom gom vào `Shared/CauThoai`, câu an ủi của đồng nghiệp ở quán trà đá, huy hiệu, "Sổ tay shipper".
- [ ] Giai đoạn 6: làm đẹp UI thẻ đơn có sao khách & 💳 / 💵, màn hình cuộc gọi.
