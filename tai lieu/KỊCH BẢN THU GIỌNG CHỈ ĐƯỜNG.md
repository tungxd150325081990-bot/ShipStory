# KỊCH BẢN THU GIỌNG CHỈ ĐƯỜNG — SHIPSTORY

> ⚠️ **27/11: KHÔNG CẦN THU NỮA.** Game dùng giọng máy (Nhật ký #89). Kịch bản này chỉ để dự phòng nếu sau này muốn thay bằng giọng người thật; câu đọc mới nhất ("Còn … mét nữa", "rẽ nhẹ"…) nằm ở `CongCu/GiongDoc/danh_sach.py`.

> Giọng chỉ đường kiểu Google Maps (#88). Game ghép các mẩu lại thành câu, ví dụ:
> "Sau hai trăm mét," + "rẽ phải" + "vào Hàng Bạc" · "Rẽ trái" + "vào Mã Mây" + "sau đó" + "rẽ phải" + "vào Hàng Đào".
> Danh sách này sinh tự động từ `CongCu/GiongDoc/danh_sach.py` (27/11/2026). Đổi câu thì sửa file đó.

## Cách thu (khoảng 10–15 phút)
1. **Chỗ yên tĩnh**, tắt quạt / điều hòa, đóng cửa sổ. Điện thoại cách miệng khoảng 20 cm, dùng app ghi âm có sẵn của điện thoại.
2. **Giọng:** giọng Hà Nội tự nhiên, rõ, vui vẻ như chị GPS; tốc độ vừa phải, không đọc số thứ tự.
3. **Thu 2 file riêng:** File 1 đọc 22 dòng mẩu câu, File 2 đọc 133 dòng tên phố.
4. **Giữa 2 dòng nghỉ khoảng 1,5 giây** (đếm thầm "một, hai").
5. **Đọc sai:** im lặng **khoảng 3–4 giây** (đếm thầm tới năm) rồi **đọc lại đúng dòng đó** và đọc tiếp. Máy sẽ tự bỏ câu đọc sai.
6. Mệt thì dừng và thu tiếp file mới được, miễn là đọc tiếp từ dòng chưa đọc (đặt tên `pho_1`, `pho_2`…).
7. **Các mẩu viết thường** (rẽ trái, sau đó, vào Hàng Bạc…) là phần giữa câu: đọc liền giọng như đang nói giữa câu, không lên giọng hỏi, không hạ giọng kết thúc quá mạnh.

## Gửi file cho Claude
- Đặt tên file: `cau` (File 1) và `pho` (File 2), đuôi gì cũng được (m4a, mp3, wav…).
- Chép vào thư mục **`Documents/ShipStory/CongCu/GiongDoc/ThuAm`** (thư mục này không đẩy lên GitHub; muốn giữ bản gốc thì chép thêm vào `ShipStory_DuPhong/TaiNguyenGoc`).
- Nhắn Claude "đã thu xong". Claude cắt từng câu, chỉnh âm lượng đều nhau, ghép thành `GiongCau.ogg` + `GiongPho.ogg`, báo câu nào cần thu lại.
- Anh Import 2 file .ogg vào Studio (**Window → Asset Manager → Import**), gửi Claude 2 mã âm thanh để ghi vào game.

## File 1 – `cau` (22 dòng)

1. Bắt đầu chỉ đường.
2. Sau năm mươi mét,
3. Sau một trăm mét,
4. Sau hai trăm mét,
5. Sau ba trăm mét,
6. Sau năm trăm mét,
7. rẽ trái
8. rẽ phải
9. chếch sang trái
10. chếch sang phải
11. đi thẳng
12. quay đầu xe
13. sau đó
14. Hãy quay đầu xe.
15. Đang tìm đường khác.
16. quán ở bên trái.
17. quán ở bên phải.
18. nơi giao ở bên trái.
19. nơi giao ở bên phải.
20. Đã tới quán, dừng xe lấy hàng nhé.
21. Đã tới nơi giao, dừng xe giao hàng nhé.
22. Bạn đã tới nơi.

## File 2 – `pho` (133 dòng)

1. vào Mã Mây
2. vào Hàng Cót
3. vào Tràng Tiền
4. vào Hàng Mắm
5. vào Lãn Ông
6. vào Hàng Thiếc
7. vào Nhà Hỏa
8. vào Hàng Ngang
9. vào Hàng Đường
10. vào vòng xoay cầu Chương Dương
11. vào Trần Quang Khải
12. theo hướng cầu Chương Dương
13. vào Hà Trung
14. vào Trần Nguyên Hãn
15. vào Tông Đản
16. vào Lý Đạo Thành
17. vào Nhà Chung
18. vào Chân Cầm
19. vào Đường Thành
20. vào Nguyễn Quang Bích
21. vào Lương Văn Can
22. vào Lý Thái Tổ
23. vào Lò Sũ
24. vào Tràng Thi
25. vào Nguyễn Thiện Thuật
26. vào Đào Duy Từ
27. vào Bát Sứ
28. vào Hàng Phèn
29. vào Hàng Khay
30. vào Hàng Trống
31. vào Lý Quốc Sư
32. vào Hàng Mành
33. vào Hàng Gai
34. vào Hàng Dầu
35. vào Nguyễn Hữu Huân
36. vào Hàng Buồm
37. vào Đồng Xuân
38. vào Hàng Than
39. vào Hàng Cân
40. vào Chả Cá
41. vào Hàng Lược
42. vào Hàng Mã
43. vào Hàng Điếu
44. vào Hàng Gà
45. vào ngõ Gạch
46. vào Hàng Bồ
47. vào Hàng Quạt
48. vào Thuốc Bắc
49. vào Hàng Vải
50. vào Cao Thắng
51. vào Lê Thạch
52. vào Đinh Lễ
53. vào Lê Lai
54. vào Lê Phụng Hiểu
55. vào Nguyễn Văn Tố
56. vào Hàng Hòm
57. vào ngõ Yên Thái
58. vào Hàng Da
59. vào ngõ Trạm
60. vào Hàng Giầy
61. vào Gia Ngư
62. vào Hàng Nón
63. vào Nguyễn Xí
64. vào ngõ Cầu Gỗ
65. vào ngõ Hội Vũ
66. vào Nguyễn Thiếp
67. vào Hàng Khoai
68. vào Ô Quan Chưởng
69. vào Hàng Chiếu
70. vào Chợ Gạo
71. vào Đông Thái
72. vào Cổ Tân
73. vào ngõ Đào Duy Từ
74. vào ngõ Huyện
75. vào Ấu Triệu
76. vào ngõ Thọ Xương
77. vào Hàng Muối
78. vào Hàng Đậu
79. vào Lê Thái Tổ
80. vào Phùng Hưng
81. vào Cầu Đông
82. vào Hàng Vôi
83. vào Hàng Tre
84. vào Hàng Chĩnh
85. vào Nguyễn Siêu
86. vào Thanh Hà
87. vào Trần Nhật Duật
88. vào Lương Ngọc Quyến
89. vào Ngô Quyền
90. vào Hàng Bông
91. vào Hàng Bút
92. vào Gầm Cầu
93. vào Hàng Cá
94. vào Lò Rèn
95. vào Hàng Đào
96. vào Đinh Liệt
97. vào ngõ Trung Yên
98. vào Hàng Bè
99. vào Hàng Đồng
100. vào Hàng Rươi
101. vào Hàng Chai
102. vào Báo Khánh
103. vào Tô Tịch
104. vào Nhà Thờ
105. vào Cửa Đông
106. vào ngõ Nguyễn Hữu Huân
107. vào Đinh Tiên Hoàng
108. vào Tạ Hiện
109. vào Quán Sứ
110. vào ngõ Phất Lộc
111. vào ngõ Hài Tượng
112. vào Cổng Đục
113. vào ngõ Phủ Doãn
114. vào ngõ hai mươi hai Hàng Vôi
115. vào ngõ Đồng Xuân
116. vào ngõ Hàng Khoai một
117. vào ngõ Hàng Khoai hai
118. vào ngõ Hàng Đậu
119. vào ngõ Tạm Thương
120. vào Thợ Nhuộm
121. vào Bát Đàn
122. vào Phủ Doãn
123. vào Hàng Giấy
124. vào ngõ Hàng Hành
125. vào Hàng Bạc
126. vào Quang Trung
127. vào phố Hồ Hoàn Kiếm
128. vào Hồng Phúc
129. vào ngõ mười bốn Lê Phụng Hiểu
130. vào Hàng Thùng
131. vào Cầu Gỗ
132. vào vòng xoay Đường Thành
133. vào Phạm Ngũ Lão
