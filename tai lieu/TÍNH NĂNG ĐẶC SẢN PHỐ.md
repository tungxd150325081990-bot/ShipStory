# TÍNH NĂNG ĐẶC SẢN PHỐ — "PHỐ NÀO MÓN NẤY" (chốt 22/11/2026, quyết định #58)

> Bổ sung cho **"TÍNH NĂNG 100 MÓN HÀNG SHIP.md"** và **"BẢNG GIÁ & PHƯƠNG ÁN SHIP 100 MÓN.md"**.
> Chủ dự án chọn **phương án B**: giữ nguyên 100 món đã chốt, **thêm nhóm "Đặc sản phố" gồm 15 món (#101–#115)**, tổng **115 món**.
> Mục đích: món ăn và hàng hóa gắn đúng con phố ngoài đời ở Khu 1 (Hồ Gươm – Phố cổ), để người chơi vừa ship vừa "thuộc phố".

---

## 1. Nguyên tắc
- **Món đặc sản chỉ lấy ở đúng phố của nó.** Thẻ đơn ghi thêm dòng **"📍 Đặc sản [tên phố]"**.
- **Không đổi kinh tế:** tiền công vẫn theo công thức LỘ TRÌNH mục D5 (loại hàng, quãng đường, đặc tính, giờ…). **Không có hệ số "đặc sản" riêng.**
- **Giờ bán theo đời thật** (giờ trong game): phở, bún thang buổi sáng; bún chả buổi trưa; nem nướng, chân gà, bò nướng buổi chiều tối. Server chỉ ra đơn món đó trong giờ bán.
- **Món đổi theo mùa** (#104 Chè Hàng Cân) đổi theo **ngày thật**, giờ Việt Nam (SeasonService).
- **Tên quán tự đặt**, chỉ dùng **tên phố thật**. Không dùng tên quán thật, không đặt đúng số nhà của quán nổi tiếng ngoài đời.
- **Phần lớn là hàng vỉa hè** (ghế nhựa, bếp than), vừa giống thật vừa giữ số nhà vào được dưới 50 (#54).
- Bản 1.0 có 40 món: khi chọn 40 món, **ưu tiên các món đặc sản** thuộc 3 loại hàng của Bản 1.0, vì Khu 1 chính là phố cổ.

## 2. Danh sách 15 món mới

### A2. Đồ ăn đặc sản (×1,0, từ xe đạp): 9 món
| # | Món | Lấy ở (phố) | Kiểu quán | Giờ bán | Đặc tính | Giá trị hàng | Hiếm | Giao tới | Dải | Tiền công tham khảo | Thanh toán | Ghi chú của khách / điểm hài |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 101 | 🥗 Nộm bò khô | Phố Hồ Hoàn Kiếm | Xe nộm vỉa hè | 13:00–21:00 | 💧 | 35.000đ | T | Văn phòng / nhà ống | Gần–TB | 12.000đ – 19.000đ | 💳💵 | "Nước chấm để riêng, đổ ra là thành nộm khô thật" |
| 102 | 🍢 Nem chua nướng (10 que) | Ấu Triệu | Bếp than vỉa hè | 15:00–23:00 | 🔥 | 50.000đ | T | Phòng trọ / nhà ống | Gần–TB | 12.000đ – 19.000đ | 💳💵 | "Xém cạnh, nhiều tương ớt nha" |
| 103 | 🍟 Nem chua rán + khoai chiên | Ngõ Tạm Thương | Ghế nhựa kín ngõ | 15:00–23:00 | 🔥 | 60.000đ | T | Phòng trọ / ký túc xá | Gần–TB | 12.000đ – 19.000đ | 💳💵 | "Thêm củ đậu chấm muối nha anh" |
| 104 | 🍧 Chè Hàng Cân theo mùa | Hàng Cân | Quán chè | 09:00–23:00 | Hè 🧊💧 / Đông 🔥💧 | 30.000đ | M (đổi theo mùa) | Nhà ống / văn phòng | Gần–TB | 12.000đ – 19.000đ | 💳💵 | Hè: chè sen, khúc bạch, sữa chua nếp cẩm. Đông: bánh trôi tàu, lục tào xá |
| 105 | 🍗 Chân gà, mề gà nướng mật ong | Ngõ Gạch | Bếp than vỉa hè | 17:00–23:00 | 🔥 | 60.000đ | T | Phòng trọ / nhà tập thể | Gần–TB | 12.000đ – 19.000đ | 💳💵 | Mùi nướng làm NPC trong ngõ quay đầu nhìn |
| 106 | 🍜 Bún thang | Cầu Gỗ | Quán | 05:00–10:00 | 🔥💧 | 50.000đ | T | Nhà ống | Gần–TB | 12.000đ – 19.000đ | 💳💵 | "Nước dùng trong, đổ là hết thanh tao" |
| 107 | 🟢 Bánh khúc | Cầu Gỗ | Hàng vỉa hè | 05:00–10:00 | 🔥 | 15.000đ | T | Nhà ống / cổng trường | Gần–TB | 12.000đ – 19.000đ | 💳💵 | "Bánh phải còn nóng, xôi phải dẻo" |
| 108 | 🥩 Bò nướng than hoa | Mã Mây | Quán | 17:00–23:00 | 🔥 | 120.000đ | T | Nhà ống (cả nhà ăn) | TB | 19.000đ | 💳💵 | "Nhớ mang thêm rau sống với nước chấm" |
| 109 | 🍜 Phở gà trộn | Hàng Hòm | Quán | 05:00–10:00 và 18:00–23:00 | 🔥 | 55.000đ | T | Văn phòng / nhà ống | Gần–TB | 12.000đ – 19.000đ | 💳💵 | "Trộn đều trước khi ăn, đừng để vón" |

### B2. Hàng phố nghề (×1,4, từ xe số): 4 món
| # | Món | Lấy ở (phố) | Đặc tính | Giá trị hàng | Hiếm | Giao tới | Dải | Tiền công tham khảo | Thanh toán | Ghi chú / điểm hài |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 110 | 🛏️ Bộ chăn ga gối | Hàng Bông | 📦 | 500.000đ | T | Phòng trọ / nhà tập thể | TB–Xa | 26.600đ – 46.000đ | 💳💵 | Cồng kềnh, che gần nửa người lái |
| 111 | 🫖 Ấm, nồi gò thiếc + đồ chơi sắt tây | Hàng Thiếc | 📦 | 250.000đ | T | Nhà ống | TB–Xa | 26.600đ – 46.000đ | 💳💵 | Qua ổ gà là kêu leng keng cả phố |
| 112 | 🍽️ Mâm đồng | Hàng Đồng | ⚖️ | 600.000đ | T | Nhà tập thể | TB–Xa | 26.600đ – 46.000đ | 💳💵 | Nặng: phụ phí cầu thang ×2 |
| 113 | 🏮 Đèn lồng trang trí Tết | Hàng Mã | 💥 | 200.000đ | M (Tết) | Nhà ống / văn phòng | TB–Xa | 26.600đ – 46.000đ | 💳💵 | "Treo trước cửa đón Tết, móp là mất đẹp" |

### C2. Hàng giá trị phố nghề (×1,8, từ xe ga tầm trung): 2 món
| # | Món | Lấy ở (phố) | Đặc tính | Giá trị hàng | Hiếm | Giao tới | Dải | Tiền công tham khảo | Thanh toán | Ghi chú / điểm hài |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 114 | 📿 Vòng, lắc bạc thủ công | Hàng Bạc | — | 1.500.000đ | T | Nhà ống / văn phòng | Xa | 59.200đ | 💳 | Hàng giá trị, luôn trả trước |
| 115 | 👘 Áo dài lụa | Hàng Gai | 💧 (mưa ướt là hỏng) | 1.800.000đ | T | Nhà ống / văn phòng | Xa | 59.200đ | 💳 | "Gấp cẩn thận, nhăn là em không nhận" |

*Tiền công tham khảo tính ở khung giờ bình thường, giao đúng giờ, đơn đã thanh toán (như bảng 100 món). Đơn COD +5%.*

## 3. Món cũ được gắn phố (không thêm món, chỉ thêm nơi lấy hàng)
| Món (bảng 100 món) | Phố lấy hàng |
| --- | --- |
| #1 Phở bò tái chín | Bát Đàn (đã có) |
| #5 Bún chả que tre | Hàng Mành (đã có) + **Hàng Quạt** |
| #6 Bún đậu mắm tôm | Ngõ Phất Lộc (đã có) + **Hàng Khay** (quán có thêm há cảo chiên trong ghi chú) |
| #16 Kem que phố cổ | Tràng Tiền (đã có, kem que cốm / đậu xanh) + **quầy kem bờ hồ Lê Thái Tổ** (kem chanh bạc hà) |
| #17 Chè thập cẩm | Hàng Cân (chung quán với #104) |
| #18 Hoa quả dầm | **Tô Tịch** (hàng vỉa hè) |
| #28 Bánh rán, bánh gối | **Lý Quốc Sư** (quán có tủ kính bánh) |
| #29 Nem rán | **Ấu Triệu** (chung bếp với #102) |
| #45 Đèn ông sao + mặt nạ giấy | **Hàng Mã** (mùa Trung thu) |
| Quần áo, giày (hàng giá trị) | Hàng Đào (đã có) |

## 4. Điểm lấy hàng cần thêm vào bản đồ (khoảng 20 điểm)
- **Hàng vỉa hè (6):** Phố Hồ Hoàn Kiếm, Ấu Triệu, Ngõ Tạm Thương, Ngõ Gạch, Tô Tịch, Cầu Gỗ (bánh khúc).
- **Quán / cửa hàng vào được (14):** Lý Quốc Sư, quầy kem bờ hồ Lê Thái Tổ, Hàng Cân, Cầu Gỗ, Mã Mây, Hàng Quạt, Hàng Khay, Hàng Hòm, Hàng Bông, Hàng Thiếc, Hàng Đồng, Hàng Mã, Hàng Bạc, Hàng Gai.
- Số nhà vào được tăng từ khoảng 26 lên khoảng 40, vẫn dưới mức 50 (#54).
- Tên quán tự đặt chung chung, ví dụ "Nem nướng Ấu Triệu", "Chè Hàng Cân", "Kem que Cốm Xanh". Điểm đang có tên "Hàng kem Tràng Tiền" đổi thành **"Kem que Cốm Xanh"** (tránh trùng thương hiệu kem thật).
### Đã đặt trong game (22/11, bước 1.6b) — `Shared/DiemKhu1` điểm 45–64
| Điểm | Tên | Kiểu | Địa chỉ |
| --- | --- | --- | --- |
| 45 | Nộm bò khô phố Hồ Hoàn Kiếm | Vỉa hè | Vỉa hè phố Hồ Hoàn Kiếm |
| 46 | Nem nướng Ấu Triệu (nem chua nướng, nem rán) | Vỉa hè | Số 12 Ấu Triệu |
| 47 | Nem chua rán Tạm Thương | Vỉa hè | Số 48 Ngõ Tạm Thương |
| 48 | Chân gà nướng Ngõ Gạch | Vỉa hè | Số 8 Ngõ Gạch |
| 49 | Hoa quả dầm Tô Tịch | Vỉa hè | Số 15 Tô Tịch |
| 50 | Hàng bánh khúc Cầu Gỗ | Vỉa hè | Số 54 Cầu Gỗ |
| 51 | Bánh gối Lý Quốc Sư | Vào được | Số 8 Lý Quốc Sư |
| 52 | Kem que Cốm Xanh (quầy bờ hồ, kem chanh bạc hà) | Vào được | Số 7 Lê Thái Tổ |
| 53 | Chè Hàng Cân | Vào được | Số 24 Hàng Cân |
| 54 | Bún thang Cầu Gỗ | Vào được | Số 23 Cầu Gỗ |
| 55 | Bò nướng Mã Mây | Vào được | Số 43 Mã Mây |
| 56 | Quán bún chả Hàng Quạt | Vào được | Số 35 Hàng Quạt |
| 57 | Bún đậu – há cảo Hàng Khay | Vào được | Số 22 Hàng Khay |
| 58 | Phở gà trộn Hàng Hòm | Vào được | Số 37 Hàng Hòm |
| 59 | Chăn ga gối Hàng Bông | Vào được | Số 98 Hàng Bông |
| 60 | Đồ gò thiếc Hàng Thiếc | Vào được | Số 31 Hàng Thiếc |
| 61 | Đồ đồng gia dụng Hàng Đồng | Vào được | Số 31 Hàng Đồng |
| 62 | Đèn lồng – đồ chơi Hàng Mã | Vào được | Số 52 Hàng Mã |
| 63 | Đồ bạc thủ công Hàng Bạc | Vào được | Số 81 Hàng Bạc |
| 64 | Lụa – áo dài Hàng Gai | Vào được | Số 17 Hàng Gai |

- Số nhà đều **khác** số nhà các quán nổi tiếng ngoài đời. Hàng vỉa hè có quầy + 2 bàn thấp + ghế nhựa (hàng nướng có bếp than đỏ), khối thô không va chạm để không chắn ngõ.
- Công cụ chọn nhà: `CongCu/BanDo/diem_dacsan.py`.

- **Ngõ Gạch và Ngõ Tạm Thương không lập chốt CSGT** (ngõ đặc sản ăn uống + nhà trọ người chơi). Chốt đầu ngõ cũ ở Ngõ Gạch đã dời sang **Ngõ Đồng Xuân** (#57).

## 5. Lối chơi đi kèm
- **Sổ tay shipper** thêm trang **"Phố nào món nấy"**: bản đồ nhỏ đánh dấu phố đã giao đặc sản.
- **Huy hiệu:**
  - **"Sành ăn phố cổ"**: giao đủ 9 món đặc sản ăn uống (#101–#109).
  - **"Thuộc 36 phố phường"**: giao đủ hàng của các phố nghề (#110–#115, #45, hàng Hàng Đào).
- **Giai đoạn 5** làm quầy riêng: bếp than đỏ (Neon, ít khói), tủ kính bánh gối, dãy ghế nhựa kín Ngõ Tạm Thương, gánh hoa quả dầm.

## 6. Tuân thủ (đã rà)
- **Hàng Mã:** **không có vàng mã / đồ cúng** (dính mê tín). Chỉ đèn lồng, đồ chơi Trung thu, đồ trang trí Tết.
- **Hàng Đồng:** **không có đồ thờ cúng**. Chỉ mâm, ấm, đồ gò dân dụng.
- **Hàng Bạc:** không có nhẫn (dễ thành quà lãng mạn). Chỉ vòng, lắc, khay bạc.
- **Nhà Thờ Lớn chỉ làm cảnh.** Trong game gọi theo tên phố (Ấu Triệu, Lý Quốc Sư), không gọi "khu Nhà Thờ".
- Không dùng tên quán thật, logo, kiểu chữ thật; không link ra ngoài Roblox.
