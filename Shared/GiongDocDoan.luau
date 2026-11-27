--!strict
-- GiongDocDoan (ModuleScript, ReplicatedStorage/Shared) — TỰ SINH, KHÔNG SỬA TAY
-- Sinh bởi CongCu/GiongDoc/tao_giong_may.py từ danh_sach.py. Vị trí từng câu trong các file giọng chỉ đường
-- (mã file ở Shared/MaTaiNguyen.GIONG_DOC). Mỗi câu = { bắt đầu (giây), dài (giây) }; {0, 0} = chưa có.
-- Trạng thái: giọng máy Piper vi_VN-vais1000-medium (CC BY 4.0), bản 2 (#90)

local M = {}

-- File "cau": các mẩu câu
M.CAU = {
	["bat_dau"] = { 0.100, 0.844 }, -- Bắt đầu chỉ đường.
	["sau_50"] = { 1.094, 1.195 }, -- Còn năm mươi mét nữa,
	["sau_100"] = { 2.439, 1.148 }, -- Còn một trăm mét nữa,
	["sau_200"] = { 3.737, 1.160 }, -- Còn hai trăm mét nữa,
	["re_trai"] = { 5.047, 0.473 }, -- Rẽ trái.
	["re_phai"] = { 5.670, 0.415 }, -- Rẽ phải.
	["cheo_trai"] = { 6.234, 0.937 }, -- Rẽ nhẹ sang trái.
	["cheo_phai"] = { 7.321, 0.798 }, -- Rẽ nhẹ sang phải.
	["quay_dau"] = { 8.269, 0.577 }, -- Quay đầu xe.
	["sau_do"] = { 8.997, 0.579 }, -- Sau đó,
	["sau_50.quan_trai"] = { 9.726, 2.168 }, -- Còn năm mươi mét nữa, quán ở bên trái.
	["sau_50.quan_phai"] = { 12.044, 2.145 }, -- Còn năm mươi mét nữa, quán ở bên phải.
	["sau_50.nha_trai"] = { 14.338, 2.342 }, -- Còn năm mươi mét nữa, nơi giao ở bên trái.
	["sau_50.nha_phai"] = { 16.830, 2.332 }, -- Còn năm mươi mét nữa, nơi giao ở bên phải.
	["sau_100.quan_trai"] = { 19.313, 2.098 }, -- Còn một trăm mét nữa, quán ở bên trái.
	["sau_100.quan_phai"] = { 21.561, 1.982 }, -- Còn một trăm mét nữa, quán ở bên phải.
	["sau_100.nha_trai"] = { 23.693, 2.226 }, -- Còn một trăm mét nữa, nơi giao ở bên trái.
	["sau_100.nha_phai"] = { 26.069, 2.296 }, -- Còn một trăm mét nữa, nơi giao ở bên phải.
	["quay_dau_ngay"] = { 28.514, 0.775 }, -- Hãy quay đầu xe.
	["tim_lai"] = { 29.439, 0.786 }, -- Đang tìm đường khác.
	["toi_quan"] = { 30.375, 1.936 }, -- Đã đến quán, dừng xe lấy hàng nhé.
	["toi_nha"] = { 32.461, 1.970 }, -- Đã đến nơi giao, dừng xe giao hàng nhé.
	["toi_noi"] = { 34.581, 0.775 }, -- Bạn đã đến nơi.
} :: { [string]: { number } }

-- File theo hướng ("re_trai"…): câu liền "<Hướng> vào <tên phố>.", theo số thứ tự tên phố
M.RE = {
	re_trai = {
		{ 0.100, 1.111 }, -- 1. Rẽ trái vào Mã Mây.
		{ 1.361, 1.053 }, -- 2. Rẽ trái vào Hàng Cót.
		{ 2.565, 1.181 }, -- 3. Rẽ trái vào Tràng Tiền.
		{ 3.896, 1.135 }, -- 4. Rẽ trái vào Hàng Mắm.
		{ 5.180, 1.146 }, -- 5. Rẽ trái vào Lãn Ông.
		{ 6.476, 1.123 }, -- 6. Rẽ trái vào Hàng Thiếc.
		{ 7.749, 1.100 }, -- 7. Rẽ trái vào Nhà Hỏa.
		{ 8.999, 1.088 }, -- 8. Rẽ trái vào Hàng Ngang.
		{ 10.237, 1.146 }, -- 9. Rẽ trái vào Hàng Đường.
		{ 11.533, 1.831 }, -- 10. Rẽ trái vào vòng xoay cầu Chương Dương.
		{ 13.514, 1.402 }, -- 11. Rẽ trái vào Trần Quang Khải.
		{ 15.066, 1.669 }, -- 12. Rẽ trái theo hướng cầu Chương Dương.
		{ 16.885, 1.053 }, -- 13. Rẽ trái vào Hà Trung.
		{ 18.088, 1.332 }, -- 14. Rẽ trái vào Trần Nguyên Hãn.
		{ 19.570, 1.018 }, -- 15. Rẽ trái vào Tông Đản.
		{ 20.738, 1.297 }, -- 16. Rẽ trái vào Lý Đạo Thành.
		{ 22.185, 1.077 }, -- 17. Rẽ trái vào Nhà Chung.
		{ 23.412, 1.123 }, -- 18. Rẽ trái vào Chân Cầm.
		{ 24.685, 1.193 }, -- 19. Rẽ trái vào Đường Thành.
		{ 26.028, 1.251 }, -- 20. Rẽ trái vào Nguyễn Quang Bích.
		{ 27.428, 1.204 }, -- 21. Rẽ trái vào Lương Văn Can.
		{ 28.782, 1.344 }, -- 22. Rẽ trái vào Lý Thái Tổ.
		{ 30.276, 1.053 }, -- 23. Rẽ trái vào Lò Sũ.
		{ 31.479, 1.100 }, -- 24. Rẽ trái vào Tràng Thi.
		{ 32.729, 1.216 }, -- 25. Rẽ trái vào Nguyễn Thiện Thuật.
		{ 34.095, 1.332 }, -- 26. Rẽ trái vào Đào Duy Từ.
		{ 35.577, 1.158 }, -- 27. Rẽ trái vào Bát Sứ.
		{ 36.884, 1.111 }, -- 28. Rẽ trái vào Hàng Phèn.
		{ 38.146, 1.135 }, -- 29. Rẽ trái vào Hàng Khay.
		{ 39.430, 1.216 }, -- 30. Rẽ trái vào Hàng Trống.
		{ 40.796, 1.285 }, -- 31. Rẽ trái vào Lý Quốc Sư.
		{ 42.232, 1.146 }, -- 32. Rẽ trái vào Hàng Mành.
		{ 43.528, 1.135 }, -- 33. Rẽ trái vào Hàng Gai.
		{ 44.812, 1.193 }, -- 34. Rẽ trái vào Hàng Dầu.
		{ 46.155, 1.355 }, -- 35. Rẽ trái vào Nguyễn Hữu Huân.
		{ 47.660, 1.111 }, -- 36. Rẽ trái vào Hàng Buồm.
		{ 48.921, 1.100 }, -- 37. Rẽ trái vào Đồng Xuân.
		{ 50.171, 1.100 }, -- 38. Rẽ trái vào Hàng Than.
		{ 51.421, 1.088 }, -- 39. Rẽ trái vào Hàng Cân.
		{ 52.659, 1.251 }, -- 40. Rẽ trái vào Chả Cá.
		{ 54.060, 1.077 }, -- 41. Rẽ trái vào Hàng Lược.
		{ 55.286, 1.088 }, -- 42. Rẽ trái vào Hàng Mã.
		{ 56.524, 1.135 }, -- 43. Rẽ trái vào Hàng Điếu.
		{ 57.809, 1.135 }, -- 44. Rẽ trái vào Hàng Gà.
		{ 59.093, 1.053 }, -- 45. Rẽ trái vào ngõ Gạch.
		{ 60.297, 1.065 }, -- 46. Rẽ trái vào Hàng Bồ.
		{ 61.512, 1.042 }, -- 47. Rẽ trái vào Hàng Quạt.
		{ 62.703, 1.065 }, -- 48. Rẽ trái vào Thuốc Bắc.
		{ 63.918, 1.088 }, -- 49. Rẽ trái vào Hàng Vải.
		{ 65.156, 1.204 }, -- 50. Rẽ trái vào Cao Thắng.
		{ 66.511, 0.972 }, -- 51. Rẽ trái vào Lê Thạch.
		{ 67.633, 1.053 }, -- 52. Rẽ trái vào Đinh Lễ.
		{ 68.836, 1.030 }, -- 53. Rẽ trái vào Lê Lai.
		{ 70.016, 1.262 }, -- 54. Rẽ trái vào Lê Phụng Hiểu.
		{ 71.428, 1.274 }, -- 55. Rẽ trái vào Nguyễn Văn Tố.
		{ 72.852, 1.146 }, -- 56. Rẽ trái vào Hàng Hòm.
		{ 74.148, 1.274 }, -- 57. Rẽ trái vào ngõ Yên Thái.
		{ 75.572, 1.100 }, -- 58. Rẽ trái vào Hàng Da.
		{ 76.822, 1.077 }, -- 59. Rẽ trái vào ngõ Trạm.
		{ 78.048, 1.169 }, -- 60. Rẽ trái vào Hàng Giầy.
		{ 79.368, 0.995 }, -- 61. Rẽ trái vào Gia Ngư.
		{ 80.513, 1.146 }, -- 62. Rẽ trái vào Hàng Nón.
		{ 81.809, 1.169 }, -- 63. Rẽ trái vào Nguyễn Xí.
		{ 83.129, 1.425 }, -- 64. Rẽ trái vào ngõ Cầu Gỗ.
		{ 84.703, 1.297 }, -- 65. Rẽ trái vào ngõ Hội Vũ.
		{ 86.150, 1.042 }, -- 66. Rẽ trái vào Nguyễn Thiếp.
		{ 87.342, 1.135 }, -- 67. Rẽ trái vào Hàng Khoai.
		{ 88.627, 1.239 }, -- 68. Rẽ trái vào Ô Quan Chưởng.
		{ 90.016, 1.239 }, -- 69. Rẽ trái vào Hàng Chiếu.
		{ 91.405, 1.100 }, -- 70. Rẽ trái vào Chợ Gạo.
		{ 92.655, 1.111 }, -- 71. Rẽ trái vào Đông Thái.
		{ 93.916, 1.077 }, -- 72. Rẽ trái vào Cổ Tân.
		{ 95.142, 1.611 }, -- 73. Rẽ trái vào ngõ Đào Duy Từ.
		{ 96.903, 1.042 }, -- 74. Rẽ trái vào ngõ Huyện.
		{ 98.095, 1.088 }, -- 75. Rẽ trái vào Ấu Triệu.
		{ 99.333, 1.448 }, -- 76. Rẽ trái vào ngõ Thọ Xương.
		{ 100.931, 1.146 }, -- 77. Rẽ trái vào Hàng Muối.
		{ 102.227, 1.018 }, -- 78. Rẽ trái vào Hàng Đậu.
		{ 103.395, 1.274 }, -- 79. Rẽ trái vào Lê Thái Tổ.
		{ 104.819, 1.100 }, -- 80. Rẽ trái vào Phùng Hưng.
		{ 106.069, 1.146 }, -- 81. Rẽ trái vào Cầu Đông.
		{ 107.365, 1.135 }, -- 82. Rẽ trái vào Hàng Vôi.
		{ 108.650, 0.984 }, -- 83. Rẽ trái vào Hàng Tre.
		{ 109.783, 1.227 }, -- 84. Rẽ trái vào Hàng Chĩnh.
		{ 111.161, 1.146 }, -- 85. Rẽ trái vào Nguyễn Siêu.
		{ 112.457, 1.135 }, -- 86. Rẽ trái vào Thanh Hà.
		{ 113.741, 1.251 }, -- 87. Rẽ trái vào Trần Nhật Duật.
		{ 115.142, 1.355 }, -- 88. Rẽ trái vào Lương Ngọc Quyến.
		{ 116.647, 0.937 }, -- 89. Rẽ trái vào Ngô Quyền.
		{ 117.734, 1.100 }, -- 90. Rẽ trái vào Hàng Bông.
		{ 118.984, 1.077 }, -- 91. Rẽ trái vào Hàng Bút.
		{ 120.211, 1.262 }, -- 92. Rẽ trái vào Gầm Cầu.
		{ 121.623, 1.216 }, -- 93. Rẽ trái vào Hàng Cá.
		{ 122.989, 1.100 }, -- 94. Rẽ trái vào Lò Rèn.
		{ 124.239, 1.042 }, -- 95. Rẽ trái vào Hàng Đào.
		{ 125.430, 0.984 }, -- 96. Rẽ trái vào Đinh Liệt.
		{ 126.564, 1.332 }, -- 97. Rẽ trái vào ngõ Trung Yên.
		{ 128.046, 1.018 }, -- 98. Rẽ trái vào Hàng Bè.
		{ 129.214, 1.158 }, -- 99. Rẽ trái vào Hàng Đồng.
		{ 130.522, 1.158 }, -- 100. Rẽ trái vào Hàng Rươi.
		{ 131.830, 1.100 }, -- 101. Rẽ trái vào Hàng Chai.
		{ 133.080, 1.204 }, -- 102. Rẽ trái vào Báo Khánh.
		{ 134.434, 0.949 }, -- 103. Rẽ trái vào Tô Tịch.
		{ 135.533, 1.146 }, -- 104. Rẽ trái vào Nhà Thờ.
		{ 136.829, 1.181 }, -- 105. Rẽ trái vào Cửa Đông.
		{ 138.160, 1.564 }, -- 106. Rẽ trái vào ngõ Nguyễn Hữu Huân.
		{ 139.874, 1.413 }, -- 107. Rẽ trái vào Đinh Tiên Hoàng.
		{ 141.437, 1.030 }, -- 108. Rẽ trái vào Tạ Hiện.
		{ 142.617, 1.181 }, -- 109. Rẽ trái vào Quán Sứ.
		{ 143.948, 1.309 }, -- 110. Rẽ trái vào ngõ Phất Lộc.
		{ 145.407, 1.344 }, -- 111. Rẽ trái vào ngõ Hài Tượng.
		{ 146.900, 1.100 }, -- 112. Rẽ trái vào Cổng Đục.
		{ 148.150, 1.436 }, -- 113. Rẽ trái vào ngõ Phủ Doãn.
		{ 149.736, 1.657 }, -- 114. Rẽ trái vào ngõ hai mươi hai Hàng Vôi.
		{ 151.543, 1.297 }, -- 115. Rẽ trái vào ngõ Đồng Xuân.
		{ 152.991, 1.483 }, -- 116. Rẽ trái vào ngõ Hàng Khoai một.
		{ 154.623, 1.564 }, -- 117. Rẽ trái vào ngõ Hàng Khoai hai.
		{ 156.338, 1.285 }, -- 118. Rẽ trái vào ngõ Hàng Đậu.
		{ 157.773, 1.320 }, -- 119. Rẽ trái vào ngõ Tạm Thương.
		{ 159.243, 1.111 }, -- 120. Rẽ trái vào Thợ Nhuộm.
		{ 160.505, 1.146 }, -- 121. Rẽ trái vào Bát Đàn.
		{ 161.801, 1.158 }, -- 122. Rẽ trái vào Phủ Doãn.
		{ 163.109, 1.216 }, -- 123. Rẽ trái vào Hàng Giấy.
		{ 164.474, 1.390 }, -- 124. Rẽ trái vào ngõ Hàng Hành.
		{ 166.014, 0.995 }, -- 125. Rẽ trái vào Hàng Bạc.
		{ 167.160, 1.169 }, -- 126. Rẽ trái vào Quang Trung.
		{ 168.479, 1.587 }, -- 127. Rẽ trái vào phố Hồ Hoàn Kiếm.
		{ 170.216, 1.077 }, -- 128. Rẽ trái vào Hồng Phúc.
		{ 171.443, 1.982 }, -- 129. Rẽ trái vào ngõ mười bốn Lê Phụng Hiểu.
		{ 173.575, 1.146 }, -- 130. Rẽ trái vào Hàng Thùng.
		{ 174.871, 1.111 }, -- 131. Rẽ trái vào Cầu Gỗ.
		{ 176.133, 1.529 }, -- 132. Rẽ trái vào vòng xoay Đường Thành.
		{ 177.812, 1.355 }, -- 133. Rẽ trái vào Phạm Ngũ Lão.
	},
	re_phai = {
		{ 0.100, 1.007 }, -- 1. Rẽ phải vào Mã Mây.
		{ 1.257, 0.995 }, -- 2. Rẽ phải vào Hàng Cót.
		{ 2.402, 1.053 }, -- 3. Rẽ phải vào Tràng Tiền.
		{ 3.605, 1.053 }, -- 4. Rẽ phải vào Hàng Mắm.
		{ 4.809, 1.007 }, -- 5. Rẽ phải vào Lãn Ông.
		{ 5.966, 0.960 }, -- 6. Rẽ phải vào Hàng Thiếc.
		{ 7.076, 0.960 }, -- 7. Rẽ phải vào Nhà Hỏa.
		{ 8.186, 0.972 }, -- 8. Rẽ phải vào Hàng Ngang.
		{ 9.308, 1.053 }, -- 9. Rẽ phải vào Hàng Đường.
		{ 10.512, 1.703 }, -- 10. Rẽ phải vào vòng xoay cầu Chương Dương.
		{ 12.365, 1.227 }, -- 11. Rẽ phải vào Trần Quang Khải.
		{ 13.743, 1.634 }, -- 12. Rẽ phải theo hướng cầu Chương Dương.
		{ 15.526, 0.984 }, -- 13. Rẽ phải vào Hà Trung.
		{ 16.660, 1.227 }, -- 14. Rẽ phải vào Trần Nguyên Hãn.
		{ 18.037, 0.902 }, -- 15. Rẽ phải vào Tông Đản.
		{ 19.090, 1.158 }, -- 16. Rẽ phải vào Lý Đạo Thành.
		{ 20.398, 0.937 }, -- 17. Rẽ phải vào Nhà Chung.
		{ 21.485, 1.007 }, -- 18. Rẽ phải vào Chân Cầm.
		{ 22.642, 1.042 }, -- 19. Rẽ phải vào Đường Thành.
		{ 23.833, 1.135 }, -- 20. Rẽ phải vào Nguyễn Quang Bích.
		{ 25.118, 1.193 }, -- 21. Rẽ phải vào Lương Văn Can.
		{ 26.460, 1.239 }, -- 22. Rẽ phải vào Lý Thái Tổ.
		{ 27.849, 0.960 }, -- 23. Rẽ phải vào Lò Sũ.
		{ 28.960, 0.995 }, -- 24. Rẽ phải vào Tràng Thi.
		{ 30.105, 1.158 }, -- 25. Rẽ phải vào Nguyễn Thiện Thuật.
		{ 31.413, 1.111 }, -- 26. Rẽ phải vào Đào Duy Từ.
		{ 32.674, 1.018 }, -- 27. Rẽ phải vào Bát Sứ.
		{ 33.843, 1.007 }, -- 28. Rẽ phải vào Hàng Phèn.
		{ 35.000, 1.007 }, -- 29. Rẽ phải vào Hàng Khay.
		{ 36.156, 1.123 }, -- 30. Rẽ phải vào Hàng Trống.
		{ 37.429, 1.100 }, -- 31. Rẽ phải vào Lý Quốc Sư.
		{ 38.679, 0.937 }, -- 32. Rẽ phải vào Hàng Mành.
		{ 39.766, 0.960 }, -- 33. Rẽ phải vào Hàng Gai.
		{ 40.877, 1.065 }, -- 34. Rẽ phải vào Hàng Dầu.
		{ 42.092, 1.262 }, -- 35. Rẽ phải vào Nguyễn Hữu Huân.
		{ 43.504, 0.972 }, -- 36. Rẽ phải vào Hàng Buồm.
		{ 44.626, 0.995 }, -- 37. Rẽ phải vào Đồng Xuân.
		{ 45.771, 1.007 }, -- 38. Rẽ phải vào Hàng Than.
		{ 46.928, 0.972 }, -- 39. Rẽ phải vào Hàng Cân.
		{ 48.050, 1.100 }, -- 40. Rẽ phải vào Chả Cá.
		{ 49.300, 0.972 }, -- 41. Rẽ phải vào Hàng Lược.
		{ 50.422, 1.007 }, -- 42. Rẽ phải vào Hàng Mã.
		{ 51.579, 1.065 }, -- 43. Rẽ phải vào Hàng Điếu.
		{ 52.793, 0.995 }, -- 44. Rẽ phải vào Hàng Gà.
		{ 53.939, 0.960 }, -- 45. Rẽ phải vào ngõ Gạch.
		{ 55.049, 0.926 }, -- 46. Rẽ phải vào Hàng Bồ.
		{ 56.125, 0.984 }, -- 47. Rẽ phải vào Hàng Quạt.
		{ 57.258, 0.914 }, -- 48. Rẽ phải vào Thuốc Bắc.
		{ 58.322, 0.984 }, -- 49. Rẽ phải vào Hàng Vải.
		{ 59.456, 1.042 }, -- 50. Rẽ phải vào Cao Thắng.
		{ 60.648, 0.891 }, -- 51. Rẽ phải vào Lê Thạch.
		{ 61.688, 0.949 }, -- 52. Rẽ phải vào Đinh Lễ.
		{ 62.787, 0.914 }, -- 53. Rẽ phải vào Lê Lai.
		{ 63.851, 1.111 }, -- 54. Rẽ phải vào Lê Phụng Hiểu.
		{ 65.112, 1.193 }, -- 55. Rẽ phải vào Nguyễn Văn Tố.
		{ 66.455, 0.995 }, -- 56. Rẽ phải vào Hàng Hòm.
		{ 67.600, 1.239 }, -- 57. Rẽ phải vào ngõ Yên Thái.
		{ 68.989, 0.995 }, -- 58. Rẽ phải vào Hàng Da.
		{ 70.135, 0.995 }, -- 59. Rẽ phải vào ngõ Trạm.
		{ 71.280, 1.007 }, -- 60. Rẽ phải vào Hàng Giầy.
		{ 72.437, 0.868 }, -- 61. Rẽ phải vào Gia Ngư.
		{ 73.454, 1.065 }, -- 62. Rẽ phải vào Hàng Nón.
		{ 74.669, 1.030 }, -- 63. Rẽ phải vào Nguyễn Xí.
		{ 75.849, 1.274 }, -- 64. Rẽ phải vào ngõ Cầu Gỗ.
		{ 77.273, 1.158 }, -- 65. Rẽ phải vào ngõ Hội Vũ.
		{ 78.581, 0.960 }, -- 66. Rẽ phải vào Nguyễn Thiếp.
		{ 79.691, 1.007 }, -- 67. Rẽ phải vào Hàng Khoai.
		{ 80.848, 1.158 }, -- 68. Rẽ phải vào Ô Quan Chưởng.
		{ 82.156, 1.088 }, -- 69. Rẽ phải vào Hàng Chiếu.
		{ 83.394, 0.949 }, -- 70. Rẽ phải vào Chợ Gạo.
		{ 84.493, 1.007 }, -- 71. Rẽ phải vào Đông Thái.
		{ 85.650, 1.007 }, -- 72. Rẽ phải vào Cổ Tân.
		{ 86.806, 1.297 }, -- 73. Rẽ phải vào ngõ Đào Duy Từ.
		{ 88.253, 0.972 }, -- 74. Rẽ phải vào ngõ Huyện.
		{ 89.376, 0.972 }, -- 75. Rẽ phải vào Ấu Triệu.
		{ 90.498, 1.239 }, -- 76. Rẽ phải vào ngõ Thọ Xương.
		{ 91.887, 0.984 }, -- 77. Rẽ phải vào Hàng Muối.
		{ 93.020, 0.914 }, -- 78. Rẽ phải vào Hàng Đậu.
		{ 94.084, 1.251 }, -- 79. Rẽ phải vào Lê Thái Tổ.
		{ 95.485, 0.937 }, -- 80. Rẽ phải vào Phùng Hưng.
		{ 96.572, 1.042 }, -- 81. Rẽ phải vào Cầu Đông.
		{ 97.764, 0.926 }, -- 82. Rẽ phải vào Hàng Vôi.
		{ 98.839, 0.984 }, -- 83. Rẽ phải vào Hàng Tre.
		{ 99.973, 1.065 }, -- 84. Rẽ phải vào Hàng Chĩnh.
		{ 101.188, 0.995 }, -- 85. Rẽ phải vào Nguyễn Siêu.
		{ 102.333, 0.972 }, -- 86. Rẽ phải vào Thanh Hà.
		{ 103.455, 1.169 }, -- 87. Rẽ phải vào Trần Nhật Duật.
		{ 104.774, 1.204 }, -- 88. Rẽ phải vào Lương Ngọc Quyến.
		{ 106.129, 0.891 }, -- 89. Rẽ phải vào Ngô Quyền.
		{ 107.169, 0.937 }, -- 90. Rẽ phải vào Hàng Bông.
		{ 108.257, 0.960 }, -- 91. Rẽ phải vào Hàng Bút.
		{ 109.367, 0.995 }, -- 92. Rẽ phải vào Gầm Cầu.
		{ 110.512, 1.146 }, -- 93. Rẽ phải vào Hàng Cá.
		{ 111.808, 0.937 }, -- 94. Rẽ phải vào Lò Rèn.
		{ 112.896, 0.949 }, -- 95. Rẽ phải vào Hàng Đào.
		{ 113.994, 0.844 }, -- 96. Rẽ phải vào Đinh Liệt.
		{ 114.989, 1.204 }, -- 97. Rẽ phải vào ngõ Trung Yên.
		{ 116.343, 1.030 }, -- 98. Rẽ phải vào Hàng Bè.
		{ 117.523, 1.007 }, -- 99. Rẽ phải vào Hàng Đồng.
		{ 118.680, 1.053 }, -- 100. Rẽ phải vào Hàng Rươi.
		{ 119.883, 1.018 }, -- 101. Rẽ phải vào Hàng Chai.
		{ 121.052, 1.053 }, -- 102. Rẽ phải vào Báo Khánh.
		{ 122.255, 0.951 }, -- 103. Rẽ phải vào Tô Tịch.
		{ 123.356, 1.018 }, -- 104. Rẽ phải vào Nhà Thờ.
		{ 124.524, 1.042 }, -- 105. Rẽ phải vào Cửa Đông.
		{ 125.716, 1.460 }, -- 106. Rẽ phải vào ngõ Nguyễn Hữu Huân.
		{ 127.325, 1.181 }, -- 107. Rẽ phải vào Đinh Tiên Hoàng.
		{ 128.656, 0.926 }, -- 108. Rẽ phải vào Tạ Hiện.
		{ 129.732, 1.088 }, -- 109. Rẽ phải vào Quán Sứ.
		{ 130.970, 1.181 }, -- 110. Rẽ phải vào ngõ Phất Lộc.
		{ 132.301, 1.158 }, -- 111. Rẽ phải vào ngõ Hài Tượng.
		{ 133.609, 0.937 }, -- 112. Rẽ phải vào Cổng Đục.
		{ 134.696, 1.262 }, -- 113. Rẽ phải vào ngõ Phủ Doãn.
		{ 136.108, 1.692 }, -- 114. Rẽ phải vào ngõ hai mươi hai Hàng Vôi.
		{ 137.950, 1.181 }, -- 115. Rẽ phải vào ngõ Đồng Xuân.
		{ 139.281, 1.320 }, -- 116. Rẽ phải vào ngõ Hàng Khoai một.
		{ 140.751, 1.390 }, -- 117. Rẽ phải vào ngõ Hàng Khoai hai.
		{ 142.291, 1.181 }, -- 118. Rẽ phải vào ngõ Hàng Đậu.
		{ 143.622, 1.262 }, -- 119. Rẽ phải vào ngõ Tạm Thương.
		{ 145.035, 0.995 }, -- 120. Rẽ phải vào Thợ Nhuộm.
		{ 146.180, 0.960 }, -- 121. Rẽ phải vào Bát Đàn.
		{ 147.290, 1.018 }, -- 122. Rẽ phải vào Phủ Doãn.
		{ 148.459, 1.030 }, -- 123. Rẽ phải vào Hàng Giấy.
		{ 149.639, 1.216 }, -- 124. Rẽ phải vào ngõ Hàng Hành.
		{ 151.005, 0.914 }, -- 125. Rẽ phải vào Hàng Bạc.
		{ 152.069, 1.030 }, -- 126. Rẽ phải vào Quang Trung.
		{ 153.249, 1.425 }, -- 127. Rẽ phải vào phố Hồ Hoàn Kiếm.
		{ 154.824, 0.879 }, -- 128. Rẽ phải vào Hồng Phúc.
		{ 155.853, 1.820 }, -- 129. Rẽ phải vào ngõ mười bốn Lê Phụng Hiểu.
		{ 157.822, 0.972 }, -- 130. Rẽ phải vào Hàng Thùng.
		{ 158.944, 0.972 }, -- 131. Rẽ phải vào Cầu Gỗ.
		{ 160.066, 1.402 }, -- 132. Rẽ phải vào vòng xoay Đường Thành.
		{ 161.618, 1.181 }, -- 133. Rẽ phải vào Phạm Ngũ Lão.
	},
	cheo_trai = {
		{ 0.100, 1.576 }, -- 1. Rẽ nhẹ sang trái vào Mã Mây.
		{ 1.826, 1.611 }, -- 2. Rẽ nhẹ sang trái vào Hàng Cót.
		{ 3.586, 1.599 }, -- 3. Rẽ nhẹ sang trái vào Tràng Tiền.
		{ 5.335, 1.634 }, -- 4. Rẽ nhẹ sang trái vào Hàng Mắm.
		{ 7.119, 1.634 }, -- 5. Rẽ nhẹ sang trái vào Lãn Ông.
		{ 8.903, 1.634 }, -- 6. Rẽ nhẹ sang trái vào Hàng Thiếc.
		{ 10.687, 1.680 }, -- 7. Rẽ nhẹ sang trái vào Nhà Hỏa.
		{ 12.517, 1.483 }, -- 8. Rẽ nhẹ sang trái vào Hàng Ngang.
		{ 14.150, 1.611 }, -- 9. Rẽ nhẹ sang trái vào Hàng Đường.
		{ 15.910, 2.342 }, -- 10. Rẽ nhẹ sang trái vào vòng xoay cầu Chương Dương.
		{ 18.402, 1.831 }, -- 11. Rẽ nhẹ sang trái vào Trần Quang Khải.
		{ 20.383, 2.226 }, -- 12. Rẽ nhẹ sang trái theo hướng cầu Chương Dương.
		{ 22.759, 1.622 }, -- 13. Rẽ nhẹ sang trái vào Hà Trung.
		{ 24.531, 1.901 }, -- 14. Rẽ nhẹ sang trái vào Trần Nguyên Hãn.
		{ 26.582, 1.460 }, -- 15. Rẽ nhẹ sang trái vào Tông Đản.
		{ 28.192, 1.831 }, -- 16. Rẽ nhẹ sang trái vào Lý Đạo Thành.
		{ 30.173, 1.576 }, -- 17. Rẽ nhẹ sang trái vào Nhà Chung.
		{ 31.899, 1.634 }, -- 18. Rẽ nhẹ sang trái vào Chân Cầm.
		{ 33.683, 1.692 }, -- 19. Rẽ nhẹ sang trái vào Đường Thành.
		{ 35.524, 1.727 }, -- 20. Rẽ nhẹ sang trái vào Nguyễn Quang Bích.
		{ 37.401, 1.750 }, -- 21. Rẽ nhẹ sang trái vào Lương Văn Can.
		{ 39.301, 1.843 }, -- 22. Rẽ nhẹ sang trái vào Lý Thái Tổ.
		{ 41.294, 1.553 }, -- 23. Rẽ nhẹ sang trái vào Lò Sũ.
		{ 42.996, 1.622 }, -- 24. Rẽ nhẹ sang trái vào Tràng Thi.
		{ 44.768, 1.669 }, -- 25. Rẽ nhẹ sang trái vào Nguyễn Thiện Thuật.
		{ 46.587, 1.831 }, -- 26. Rẽ nhẹ sang trái vào Đào Duy Từ.
		{ 48.568, 1.599 }, -- 27. Rẽ nhẹ sang trái vào Bát Sứ.
		{ 50.317, 1.576 }, -- 28. Rẽ nhẹ sang trái vào Hàng Phèn.
		{ 52.043, 1.634 }, -- 29. Rẽ nhẹ sang trái vào Hàng Khay.
		{ 53.827, 1.703 }, -- 30. Rẽ nhẹ sang trái vào Hàng Trống.
		{ 55.680, 1.750 }, -- 31. Rẽ nhẹ sang trái vào Lý Quốc Sư.
		{ 57.580, 1.564 }, -- 32. Rẽ nhẹ sang trái vào Hàng Mành.
		{ 59.294, 1.645 }, -- 33. Rẽ nhẹ sang trái vào Hàng Gai.
		{ 61.090, 1.680 }, -- 34. Rẽ nhẹ sang trái vào Hàng Dầu.
		{ 62.920, 1.924 }, -- 35. Rẽ nhẹ sang trái vào Nguyễn Hữu Huân.
		{ 64.994, 1.680 }, -- 36. Rẽ nhẹ sang trái vào Hàng Buồm.
		{ 66.824, 1.599 }, -- 37. Rẽ nhẹ sang trái vào Đồng Xuân.
		{ 68.573, 1.564 }, -- 38. Rẽ nhẹ sang trái vào Hàng Than.
		{ 70.287, 1.553 }, -- 39. Rẽ nhẹ sang trái vào Hàng Cân.
		{ 71.990, 1.669 }, -- 40. Rẽ nhẹ sang trái vào Chả Cá.
		{ 73.808, 1.599 }, -- 41. Rẽ nhẹ sang trái vào Hàng Lược.
		{ 75.557, 1.576 }, -- 42. Rẽ nhẹ sang trái vào Hàng Mã.
		{ 77.283, 1.669 }, -- 43. Rẽ nhẹ sang trái vào Hàng Điếu.
		{ 79.102, 1.634 }, -- 44. Rẽ nhẹ sang trái vào Hàng Gà.
		{ 80.885, 1.576 }, -- 45. Rẽ nhẹ sang trái vào ngõ Gạch.
		{ 82.611, 1.622 }, -- 46. Rẽ nhẹ sang trái vào Hàng Bồ.
		{ 84.383, 1.506 }, -- 47. Rẽ nhẹ sang trái vào Hàng Quạt.
		{ 86.039, 1.529 }, -- 48. Rẽ nhẹ sang trái vào Thuốc Bắc.
		{ 87.719, 1.564 }, -- 49. Rẽ nhẹ sang trái vào Hàng Vải.
		{ 89.433, 1.727 }, -- 50. Rẽ nhẹ sang trái vào Cao Thắng.
		{ 91.309, 1.448 }, -- 51. Rẽ nhẹ sang trái vào Lê Thạch.
		{ 92.908, 1.576 }, -- 52. Rẽ nhẹ sang trái vào Đinh Lễ.
		{ 94.633, 1.576 }, -- 53. Rẽ nhẹ sang trái vào Lê Lai.
		{ 96.359, 1.843 }, -- 54. Rẽ nhẹ sang trái vào Lê Phụng Hiểu.
		{ 98.352, 1.785 }, -- 55. Rẽ nhẹ sang trái vào Nguyễn Văn Tố.
		{ 100.286, 1.553 }, -- 56. Rẽ nhẹ sang trái vào Hàng Hòm.
		{ 101.989, 1.680 }, -- 57. Rẽ nhẹ sang trái vào ngõ Yên Thái.
		{ 103.819, 1.611 }, -- 58. Rẽ nhẹ sang trái vào Hàng Da.
		{ 105.580, 1.529 }, -- 59. Rẽ nhẹ sang trái vào ngõ Trạm.
		{ 107.259, 1.622 }, -- 60. Rẽ nhẹ sang trái vào Hàng Giầy.
		{ 109.031, 1.553 }, -- 61. Rẽ nhẹ sang trái vào Gia Ngư.
		{ 110.734, 1.541 }, -- 62. Rẽ nhẹ sang trái vào Hàng Nón.
		{ 112.425, 1.634 }, -- 63. Rẽ nhẹ sang trái vào Nguyễn Xí.
		{ 114.208, 1.936 }, -- 64. Rẽ nhẹ sang trái vào ngõ Cầu Gỗ.
		{ 116.294, 1.761 }, -- 65. Rẽ nhẹ sang trái vào ngõ Hội Vũ.
		{ 118.206, 1.634 }, -- 66. Rẽ nhẹ sang trái vào Nguyễn Thiếp.
		{ 119.989, 1.541 }, -- 67. Rẽ nhẹ sang trái vào Hàng Khoai.
		{ 121.680, 1.692 }, -- 68. Rẽ nhẹ sang trái vào Ô Quan Chưởng.
		{ 123.522, 1.738 }, -- 69. Rẽ nhẹ sang trái vào Hàng Chiếu.
		{ 125.410, 1.518 }, -- 70. Rẽ nhẹ sang trái vào Chợ Gạo.
		{ 127.078, 1.587 }, -- 71. Rẽ nhẹ sang trái vào Đông Thái.
		{ 128.815, 1.576 }, -- 72. Rẽ nhẹ sang trái vào Cổ Tân.
		{ 130.541, 2.029 }, -- 73. Rẽ nhẹ sang trái vào ngõ Đào Duy Từ.
		{ 132.720, 1.599 }, -- 74. Rẽ nhẹ sang trái vào ngõ Huyện.
		{ 134.469, 1.692 }, -- 75. Rẽ nhẹ sang trái vào Ấu Triệu.
		{ 136.310, 1.820 }, -- 76. Rẽ nhẹ sang trái vào ngõ Thọ Xương.
		{ 138.280, 1.669 }, -- 77. Rẽ nhẹ sang trái vào Hàng Muối.
		{ 140.099, 1.460 }, -- 78. Rẽ nhẹ sang trái vào Hàng Đậu.
		{ 141.708, 1.820 }, -- 79. Rẽ nhẹ sang trái vào Lê Thái Tổ.
		{ 143.678, 1.634 }, -- 80. Rẽ nhẹ sang trái vào Phùng Hưng.
		{ 145.462, 1.645 }, -- 81. Rẽ nhẹ sang trái vào Cầu Đông.
		{ 147.257, 1.553 }, -- 82. Rẽ nhẹ sang trái vào Hàng Vôi.
		{ 148.960, 1.518 }, -- 83. Rẽ nhẹ sang trái vào Hàng Tre.
		{ 150.627, 1.727 }, -- 84. Rẽ nhẹ sang trái vào Hàng Chĩnh.
		{ 152.504, 1.715 }, -- 85. Rẽ nhẹ sang trái vào Nguyễn Siêu.
		{ 154.369, 1.599 }, -- 86. Rẽ nhẹ sang trái vào Thanh Hà.
		{ 156.118, 1.773 }, -- 87. Rẽ nhẹ sang trái vào Trần Nhật Duật.
		{ 158.041, 1.831 }, -- 88. Rẽ nhẹ sang trái vào Lương Ngọc Quyến.
		{ 160.022, 1.506 }, -- 89. Rẽ nhẹ sang trái vào Ngô Quyền.
		{ 161.678, 1.599 }, -- 90. Rẽ nhẹ sang trái vào Hàng Bông.
		{ 163.427, 1.669 }, -- 91. Rẽ nhẹ sang trái vào Hàng Bút.
		{ 165.246, 1.727 }, -- 92. Rẽ nhẹ sang trái vào Gầm Cầu.
		{ 167.122, 1.669 }, -- 93. Rẽ nhẹ sang trái vào Hàng Cá.
		{ 168.941, 1.553 }, -- 94. Rẽ nhẹ sang trái vào Lò Rèn.
		{ 170.644, 1.541 }, -- 95. Rẽ nhẹ sang trái vào Hàng Đào.
		{ 172.335, 1.483 }, -- 96. Rẽ nhẹ sang trái vào Đinh Liệt.
		{ 173.967, 1.785 }, -- 97. Rẽ nhẹ sang trái vào ngõ Trung Yên.
		{ 175.902, 1.564 }, -- 98. Rẽ nhẹ sang trái vào Hàng Bè.
		{ 177.616, 1.553 }, -- 99. Rẽ nhẹ sang trái vào Hàng Đồng.
		{ 179.319, 1.622 }, -- 100. Rẽ nhẹ sang trái vào Hàng Rươi.
		{ 181.091, 1.587 }, -- 101. Rẽ nhẹ sang trái vào Hàng Chai.
		{ 182.828, 1.727 }, -- 102. Rẽ nhẹ sang trái vào Báo Khánh.
		{ 184.705, 1.436 }, -- 103. Rẽ nhẹ sang trái vào Tô Tịch.
		{ 186.291, 1.634 }, -- 104. Rẽ nhẹ sang trái vào Nhà Thờ.
		{ 188.075, 1.599 }, -- 105. Rẽ nhẹ sang trái vào Cửa Đông.
		{ 189.824, 2.156 }, -- 106. Rẽ nhẹ sang trái vào ngõ Nguyễn Hữu Huân.
		{ 192.130, 1.820 }, -- 107. Rẽ nhẹ sang trái vào Đinh Tiên Hoàng.
		{ 194.100, 1.529 }, -- 108. Rẽ nhẹ sang trái vào Tạ Hiện.
		{ 195.779, 1.738 }, -- 109. Rẽ nhẹ sang trái vào Quán Sứ.
		{ 197.667, 1.820 }, -- 110. Rẽ nhẹ sang trái vào ngõ Phất Lộc.
		{ 199.637, 1.820 }, -- 111. Rẽ nhẹ sang trái vào ngõ Hài Tượng.
		{ 201.607, 1.553 }, -- 112. Rẽ nhẹ sang trái vào Cổng Đục.
		{ 203.309, 1.959 }, -- 113. Rẽ nhẹ sang trái vào ngõ Phủ Doãn.
		{ 205.418, 2.214 }, -- 114. Rẽ nhẹ sang trái vào ngõ hai mươi hai Hàng Vôi.
		{ 207.782, 1.808 }, -- 115. Rẽ nhẹ sang trái vào ngõ Đồng Xuân.
		{ 209.740, 1.924 }, -- 116. Rẽ nhẹ sang trái vào ngõ Hàng Khoai một.
		{ 211.814, 2.017 }, -- 117. Rẽ nhẹ sang trái vào ngõ Hàng Khoai hai.
		{ 213.981, 1.785 }, -- 118. Rẽ nhẹ sang trái vào ngõ Hàng Đậu.
		{ 215.916, 1.901 }, -- 119. Rẽ nhẹ sang trái vào ngõ Tạm Thương.
		{ 217.967, 1.622 }, -- 120. Rẽ nhẹ sang trái vào Thợ Nhuộm.
		{ 219.739, 1.599 }, -- 121. Rẽ nhẹ sang trái vào Bát Đàn.
		{ 221.488, 1.692 }, -- 122. Rẽ nhẹ sang trái vào Phủ Doãn.
		{ 223.330, 1.611 }, -- 123. Rẽ nhẹ sang trái vào Hàng Giấy.
		{ 225.090, 1.889 }, -- 124. Rẽ nhẹ sang trái vào ngõ Hàng Hành.
		{ 227.129, 1.529 }, -- 125. Rẽ nhẹ sang trái vào Hàng Bạc.
		{ 228.809, 1.611 }, -- 126. Rẽ nhẹ sang trái vào Quang Trung.
		{ 230.569, 2.052 }, -- 127. Rẽ nhẹ sang trái vào phố Hồ Hoàn Kiếm.
		{ 232.771, 1.518 }, -- 128. Rẽ nhẹ sang trái vào Hồng Phúc.
		{ 234.439, 2.516 }, -- 129. Rẽ nhẹ sang trái vào ngõ mười bốn Lê Phụng Hiểu.
		{ 237.105, 1.657 }, -- 130. Rẽ nhẹ sang trái vào Hàng Thùng.
		{ 238.912, 1.657 }, -- 131. Rẽ nhẹ sang trái vào Cầu Gỗ.
		{ 240.719, 2.017 }, -- 132. Rẽ nhẹ sang trái vào vòng xoay Đường Thành.
		{ 242.886, 1.796 }, -- 133. Rẽ nhẹ sang trái vào Phạm Ngũ Lão.
	},
	cheo_phai = {
		{ 0.100, 1.425 }, -- 1. Rẽ nhẹ sang phải vào Mã Mây.
		{ 1.675, 1.402 }, -- 2. Rẽ nhẹ sang phải vào Hàng Cót.
		{ 3.226, 1.471 }, -- 3. Rẽ nhẹ sang phải vào Tràng Tiền.
		{ 4.848, 1.402 }, -- 4. Rẽ nhẹ sang phải vào Hàng Mắm.
		{ 6.399, 1.448 }, -- 5. Rẽ nhẹ sang phải vào Lãn Ông.
		{ 7.997, 1.413 }, -- 6. Rẽ nhẹ sang phải vào Hàng Thiếc.
		{ 9.560, 1.436 }, -- 7. Rẽ nhẹ sang phải vào Nhà Hỏa.
		{ 11.147, 1.425 }, -- 8. Rẽ nhẹ sang phải vào Hàng Ngang.
		{ 12.722, 1.413 }, -- 9. Rẽ nhẹ sang phải vào Hàng Đường.
		{ 14.285, 2.272 }, -- 10. Rẽ nhẹ sang phải vào vòng xoay cầu Chương Dương.
		{ 16.707, 1.634 }, -- 11. Rẽ nhẹ sang phải vào Trần Quang Khải.
		{ 18.491, 2.179 }, -- 12. Rẽ nhẹ sang phải theo hướng cầu Chương Dương.
		{ 20.820, 1.448 }, -- 13. Rẽ nhẹ sang phải vào Hà Trung.
		{ 22.418, 1.657 }, -- 14. Rẽ nhẹ sang phải vào Trần Nguyên Hãn.
		{ 24.225, 1.355 }, -- 15. Rẽ nhẹ sang phải vào Tông Đản.
		{ 25.731, 1.657 }, -- 16. Rẽ nhẹ sang phải vào Lý Đạo Thành.
		{ 27.538, 1.402 }, -- 17. Rẽ nhẹ sang phải vào Nhà Chung.
		{ 29.089, 1.460 }, -- 18. Rẽ nhẹ sang phải vào Chân Cầm.
		{ 30.699, 1.506 }, -- 19. Rẽ nhẹ sang phải vào Đường Thành.
		{ 32.355, 1.634 }, -- 20. Rẽ nhẹ sang phải vào Nguyễn Quang Bích.
		{ 34.139, 1.634 }, -- 21. Rẽ nhẹ sang phải vào Lương Văn Can.
		{ 35.923, 1.680 }, -- 22. Rẽ nhẹ sang phải vào Lý Thái Tổ.
		{ 37.753, 1.436 }, -- 23. Rẽ nhẹ sang phải vào Lò Sũ.
		{ 39.339, 1.436 }, -- 24. Rẽ nhẹ sang phải vào Tràng Thi.
		{ 40.926, 1.599 }, -- 25. Rẽ nhẹ sang phải vào Nguyễn Thiện Thuật.
		{ 42.675, 1.541 }, -- 26. Rẽ nhẹ sang phải vào Đào Duy Từ.
		{ 44.365, 1.471 }, -- 27. Rẽ nhẹ sang phải vào Bát Sứ.
		{ 45.987, 1.448 }, -- 28. Rẽ nhẹ sang phải vào Hàng Phèn.
		{ 47.585, 1.402 }, -- 29. Rẽ nhẹ sang phải vào Hàng Khay.
		{ 49.136, 1.518 }, -- 30. Rẽ nhẹ sang phải vào Hàng Trống.
		{ 50.804, 1.553 }, -- 31. Rẽ nhẹ sang phải vào Lý Quốc Sư.
		{ 52.507, 1.378 }, -- 32. Rẽ nhẹ sang phải vào Hàng Mành.
		{ 54.035, 1.367 }, -- 33. Rẽ nhẹ sang phải vào Hàng Gai.
		{ 55.552, 1.518 }, -- 34. Rẽ nhẹ sang phải vào Hàng Dầu.
		{ 57.219, 1.692 }, -- 35. Rẽ nhẹ sang phải vào Nguyễn Hữu Huân.
		{ 59.061, 1.506 }, -- 36. Rẽ nhẹ sang phải vào Hàng Buồm.
		{ 60.717, 1.471 }, -- 37. Rẽ nhẹ sang phải vào Đồng Xuân.
		{ 62.338, 1.402 }, -- 38. Rẽ nhẹ sang phải vào Hàng Than.
		{ 63.890, 1.425 }, -- 39. Rẽ nhẹ sang phải vào Hàng Cân.
		{ 65.465, 1.553 }, -- 40. Rẽ nhẹ sang phải vào Chả Cá.
		{ 67.167, 1.425 }, -- 41. Rẽ nhẹ sang phải vào Hàng Lược.
		{ 68.742, 1.390 }, -- 42. Rẽ nhẹ sang phải vào Hàng Mã.
		{ 70.282, 1.460 }, -- 43. Rẽ nhẹ sang phải vào Hàng Điếu.
		{ 71.892, 1.436 }, -- 44. Rẽ nhẹ sang phải vào Hàng Gà.
		{ 73.478, 1.436 }, -- 45. Rẽ nhẹ sang phải vào ngõ Gạch.
		{ 75.065, 1.367 }, -- 46. Rẽ nhẹ sang phải vào Hàng Bồ.
		{ 76.581, 1.390 }, -- 47. Rẽ nhẹ sang phải vào Hàng Quạt.
		{ 78.121, 1.367 }, -- 48. Rẽ nhẹ sang phải vào Thuốc Bắc.
		{ 79.638, 1.378 }, -- 49. Rẽ nhẹ sang phải vào Hàng Vải.
		{ 81.167, 1.483 }, -- 50. Rẽ nhẹ sang phải vào Cao Thắng.
		{ 82.799, 1.309 }, -- 51. Rẽ nhẹ sang phải vào Lê Thạch.
		{ 84.258, 1.355 }, -- 52. Rẽ nhẹ sang phải vào Đinh Lễ.
		{ 85.763, 1.309 }, -- 53. Rẽ nhẹ sang phải vào Lê Lai.
		{ 87.222, 1.587 }, -- 54. Rẽ nhẹ sang phải vào Lê Phụng Hiểu.
		{ 88.959, 1.692 }, -- 55. Rẽ nhẹ sang phải vào Nguyễn Văn Tố.
		{ 90.801, 1.402 }, -- 56. Rẽ nhẹ sang phải vào Hàng Hòm.
		{ 92.353, 1.622 }, -- 57. Rẽ nhẹ sang phải vào ngõ Yên Thái.
		{ 94.125, 1.425 }, -- 58. Rẽ nhẹ sang phải vào Hàng Da.
		{ 95.700, 1.471 }, -- 59. Rẽ nhẹ sang phải vào ngõ Trạm.
		{ 97.321, 1.483 }, -- 60. Rẽ nhẹ sang phải vào Hàng Giầy.
		{ 98.954, 1.285 }, -- 61. Rẽ nhẹ sang phải vào Gia Ngư.
		{ 100.389, 1.494 }, -- 62. Rẽ nhẹ sang phải vào Hàng Nón.
		{ 102.034, 1.483 }, -- 63. Rẽ nhẹ sang phải vào Nguyễn Xí.
		{ 103.667, 1.680 }, -- 64. Rẽ nhẹ sang phải vào ngõ Cầu Gỗ.
		{ 105.497, 1.599 }, -- 65. Rẽ nhẹ sang phải vào ngõ Hội Vũ.
		{ 107.246, 1.460 }, -- 66. Rẽ nhẹ sang phải vào Nguyễn Thiếp.
		{ 108.855, 1.344 }, -- 67. Rẽ nhẹ sang phải vào Hàng Khoai.
		{ 110.349, 1.564 }, -- 68. Rẽ nhẹ sang phải vào Ô Quan Chưởng.
		{ 112.063, 1.564 }, -- 69. Rẽ nhẹ sang phải vào Hàng Chiếu.
		{ 113.777, 1.355 }, -- 70. Rẽ nhẹ sang phải vào Chợ Gạo.
		{ 115.282, 1.448 }, -- 71. Rẽ nhẹ sang phải vào Đông Thái.
		{ 116.880, 1.425 }, -- 72. Rẽ nhẹ sang phải vào Cổ Tân.
		{ 118.455, 1.854 }, -- 73. Rẽ nhẹ sang phải vào ngõ Đào Duy Từ.
		{ 120.460, 1.425 }, -- 74. Rẽ nhẹ sang phải vào ngõ Huyện.
		{ 122.034, 1.471 }, -- 75. Rẽ nhẹ sang phải vào Ấu Triệu.
		{ 123.656, 1.657 }, -- 76. Rẽ nhẹ sang phải vào ngõ Thọ Xương.
		{ 125.463, 1.553 }, -- 77. Rẽ nhẹ sang phải vào Hàng Muối.
		{ 127.165, 1.355 }, -- 78. Rẽ nhẹ sang phải vào Hàng Đậu.
		{ 128.670, 1.587 }, -- 79. Rẽ nhẹ sang phải vào Lê Thái Tổ.
		{ 130.408, 1.425 }, -- 80. Rẽ nhẹ sang phải vào Phùng Hưng.
		{ 131.982, 1.506 }, -- 81. Rẽ nhẹ sang phải vào Cầu Đông.
		{ 133.639, 1.378 }, -- 82. Rẽ nhẹ sang phải vào Hàng Vôi.
		{ 135.167, 1.367 }, -- 83. Rẽ nhẹ sang phải vào Hàng Tre.
		{ 136.684, 1.460 }, -- 84. Rẽ nhẹ sang phải vào Hàng Chĩnh.
		{ 138.293, 1.460 }, -- 85. Rẽ nhẹ sang phải vào Nguyễn Siêu.
		{ 139.903, 1.355 }, -- 86. Rẽ nhẹ sang phải vào Thanh Hà.
		{ 141.408, 1.611 }, -- 87. Rẽ nhẹ sang phải vào Trần Nhật Duật.
		{ 143.169, 1.715 }, -- 88. Rẽ nhẹ sang phải vào Lương Ngọc Quyến.
		{ 145.034, 1.309 }, -- 89. Rẽ nhẹ sang phải vào Ngô Quyền.
		{ 146.492, 1.402 }, -- 90. Rẽ nhẹ sang phải vào Hàng Bông.
		{ 148.044, 1.518 }, -- 91. Rẽ nhẹ sang phải vào Hàng Bút.
		{ 149.712, 1.518 }, -- 92. Rẽ nhẹ sang phải vào Gầm Cầu.
		{ 151.379, 1.506 }, -- 93. Rẽ nhẹ sang phải vào Hàng Cá.
		{ 153.035, 1.448 }, -- 94. Rẽ nhẹ sang phải vào Lò Rèn.
		{ 154.633, 1.355 }, -- 95. Rẽ nhẹ sang phải vào Hàng Đào.
		{ 156.139, 1.320 }, -- 96. Rẽ nhẹ sang phải vào Đinh Liệt.
		{ 157.609, 1.645 }, -- 97. Rẽ nhẹ sang phải vào ngõ Trung Yên.
		{ 159.404, 1.425 }, -- 98. Rẽ nhẹ sang phải vào Hàng Bè.
		{ 160.979, 1.390 }, -- 99. Rẽ nhẹ sang phải vào Hàng Đồng.
		{ 162.519, 1.483 }, -- 100. Rẽ nhẹ sang phải vào Hàng Rươi.
		{ 164.152, 1.390 }, -- 101. Rẽ nhẹ sang phải vào Hàng Chai.
		{ 165.692, 1.541 }, -- 102. Rẽ nhẹ sang phải vào Báo Khánh.
		{ 167.383, 1.309 }, -- 103. Rẽ nhẹ sang phải vào Tô Tịch.
		{ 168.842, 1.436 }, -- 104. Rẽ nhẹ sang phải vào Nhà Thờ.
		{ 170.428, 1.448 }, -- 105. Rẽ nhẹ sang phải vào Cửa Đông.
		{ 172.026, 1.994 }, -- 106. Rẽ nhẹ sang phải vào ngõ Nguyễn Hữu Huân.
		{ 174.170, 1.634 }, -- 107. Rẽ nhẹ sang phải vào Đinh Tiên Hoàng.
		{ 175.953, 1.320 }, -- 108. Rẽ nhẹ sang phải vào Tạ Hiện.
		{ 177.424, 1.553 }, -- 109. Rẽ nhẹ sang phải vào Quán Sứ.
		{ 179.126, 1.645 }, -- 110. Rẽ nhẹ sang phải vào ngõ Phất Lộc.
		{ 180.922, 1.587 }, -- 111. Rẽ nhẹ sang phải vào ngõ Hài Tượng.
		{ 182.659, 1.425 }, -- 112. Rẽ nhẹ sang phải vào Cổng Đục.
		{ 184.234, 1.622 }, -- 113. Rẽ nhẹ sang phải vào ngõ Phủ Doãn.
		{ 186.006, 2.121 }, -- 114. Rẽ nhẹ sang phải vào ngõ hai mươi hai Hàng Vôi.
		{ 188.277, 1.692 }, -- 115. Rẽ nhẹ sang phải vào ngõ Đồng Xuân.
		{ 190.119, 1.785 }, -- 116. Rẽ nhẹ sang phải vào ngõ Hàng Khoai một.
		{ 192.054, 1.715 }, -- 117. Rẽ nhẹ sang phải vào ngõ Hàng Khoai hai.
		{ 193.919, 1.587 }, -- 118. Rẽ nhẹ sang phải vào ngõ Hàng Đậu.
		{ 195.656, 1.680 }, -- 119. Rẽ nhẹ sang phải vào ngõ Tạm Thương.
		{ 197.487, 1.413 }, -- 120. Rẽ nhẹ sang phải vào Thợ Nhuộm.
		{ 199.050, 1.436 }, -- 121. Rẽ nhẹ sang phải vào Bát Đàn.
		{ 200.636, 1.378 }, -- 122. Rẽ nhẹ sang phải vào Phủ Doãn.
		{ 202.165, 1.518 }, -- 123. Rẽ nhẹ sang phải vào Hàng Giấy.
		{ 203.832, 1.657 }, -- 124. Rẽ nhẹ sang phải vào ngõ Hàng Hành.
		{ 205.639, 1.320 }, -- 125. Rẽ nhẹ sang phải vào Hàng Bạc.
		{ 207.110, 1.448 }, -- 126. Rẽ nhẹ sang phải vào Quang Trung.
		{ 208.708, 1.796 }, -- 127. Rẽ nhẹ sang phải vào phố Hồ Hoàn Kiếm.
		{ 210.654, 1.344 }, -- 128. Rẽ nhẹ sang phải vào Hồng Phúc.
		{ 212.148, 2.296 }, -- 129. Rẽ nhẹ sang phải vào ngõ mười bốn Lê Phụng Hiểu.
		{ 214.593, 1.425 }, -- 130. Rẽ nhẹ sang phải vào Hàng Thùng.
		{ 216.168, 1.460 }, -- 131. Rẽ nhẹ sang phải vào Cầu Gỗ.
		{ 217.778, 1.912 }, -- 132. Rẽ nhẹ sang phải vào vòng xoay Đường Thành.
		{ 219.840, 1.587 }, -- 133. Rẽ nhẹ sang phải vào Phạm Ngũ Lão.
	},
} :: { [string]: { { number } } }

-- Tên đường trong bản đồ (Shared/BanDoKhu1.ten) → số thứ tự tên phố. Không có = không đọc tên.
M.TEN_PHO = {
	["Mã Mây"] = 1,
	["Hàng Cót"] = 2,
	["Tràng Tiền"] = 3,
	["Hàng Mắm"] = 4,
	["Lãn Ông"] = 5,
	["Hàng Thiếc"] = 6,
	["Nhà Hoả"] = 7,
	["Hàng Ngang"] = 8,
	["Hàng Đường"] = 9,
	["Vòng xoay Cầu Chương Dương"] = 10,
	["Hướng đi Trần Quang Khải"] = 11,
	["Trần Quang Khải"] = 11,
	["Hướng đi cầu Chương Dương"] = 12,
	["Hà Trung"] = 13,
	["Trần Nguyên Hãn"] = 14,
	["Tông Đản"] = 15,
	["Lý Đạo Thành"] = 16,
	["Nhà Chung"] = 17,
	["Chân Cầm"] = 18,
	["Đường Thành"] = 19,
	["Nguyễn Quang Bích"] = 20,
	["Lương Văn Can"] = 21,
	["Lý Thái Tổ"] = 22,
	["Lò Sũ"] = 23,
	["Tràng Thi"] = 24,
	["Nguyễn Thiện Thuật"] = 25,
	["Đào Duy Từ"] = 26,
	["Bát Sứ"] = 27,
	["Hàng Phèn"] = 28,
	["Hàng Khay"] = 29,
	["Hàng Trống"] = 30,
	["Lý Quốc Sư"] = 31,
	["Hàng Mành"] = 32,
	["Hàng Gai"] = 33,
	["Hàng Dầu"] = 34,
	["Nguyễn Hữu Huân"] = 35,
	["Hàng Buồm"] = 36,
	["Đồng Xuân"] = 37,
	["Hàng Than"] = 38,
	["Hàng Cân"] = 39,
	["Chả Cá"] = 40,
	["Hàng Lược"] = 41,
	["Hàng Mã"] = 42,
	["Hàng Điếu"] = 43,
	["Hàng Gà"] = 44,
	["Ngõ Gạch"] = 45,
	["Hàng Bồ"] = 46,
	["Hàng Quạt"] = 47,
	["Thuốc Bắc"] = 48,
	["Hàng Vải"] = 49,
	["Cao Thắng"] = 50,
	["Lê Thạch"] = 51,
	["Đinh Lễ"] = 52,
	["Lê Lai"] = 53,
	["Lê Phụng Hiểu"] = 54,
	["Nguyễn Văn Tố"] = 55,
	["Hàng Hòm"] = 56,
	["Ngõ Yên Thái"] = 57,
	["Hàng Da"] = 58,
	["Ngõ Trạm"] = 59,
	["Hàng Giầy"] = 60,
	["Gia Ngư"] = 61,
	["Hàng Nón"] = 62,
	["Nguyễn Xí"] = 63,
	["Ngõ Cầu Gỗ"] = 64,
	["Ngõ Hội Vũ"] = 65,
	["Nguyễn Thiếp"] = 66,
	["Hàng Khoai"] = 67,
	["Ô Quan Chưởng"] = 68,
	["Hàng Chiếu"] = 69,
	["Chợ Gạo"] = 70,
	["Đông Thái"] = 71,
	["Cổ Tân"] = 72,
	["Ngõ Đào Duy Từ"] = 73,
	["Ngõ Huyện"] = 74,
	["Ấu Triệu"] = 75,
	["Ngõ Thọ Xương"] = 76,
	["Hàng Muối"] = 77,
	["Hàng Muối (Mặt Sau)"] = 77,
	["Hàng Đậu"] = 78,
	["Lê Thái Tổ"] = 79,
	["Phùng Hưng"] = 80,
	["Cầu Đông"] = 81,
	["Hàng Vôi"] = 82,
	["Hàng Tre"] = 83,
	["Hàng Chĩnh"] = 84,
	["Nguyễn Siêu"] = 85,
	["Thanh Hà"] = 86,
	["Trần Nhật Duật"] = 87,
	["Lương Ngọc Quyến"] = 88,
	["Ngô Quyền"] = 89,
	["Hàng Bông"] = 90,
	["Hàng Bút"] = 91,
	["Gầm Cầu"] = 92,
	["Hàng Cá"] = 93,
	["Lò Rèn"] = 94,
	["Hàng Đào"] = 95,
	["Đinh Liệt"] = 96,
	["Ngõ Trung Yên"] = 97,
	["Hàng Bè"] = 98,
	["Hàng Đồng"] = 99,
	["Hàng Rươi"] = 100,
	["Hàng Chai"] = 101,
	["Báo Khánh"] = 102,
	["Tô Tịch"] = 103,
	["Nhà Thờ"] = 104,
	["Cửa Đông"] = 105,
	["Ngõ Nguyễn Hữu Huân"] = 106,
	["Đinh Tiên Hoàng"] = 107,
	["Tạ Hiện"] = 108,
	["Quán Sứ"] = 109,
	["Ngõ Phất Lộc"] = 110,
	["Ngõ Hài Tượng"] = 111,
	["Cổng Đục"] = 112,
	["Ngõ Phủ Doãn"] = 113,
	["Ngõ 22 Phố Hàng Vôi"] = 114,
	["Ngõ Đồng Xuân"] = 115,
	["Ngõ Hàng Khoai 1"] = 116,
	["Ngõ Hàng Khoai 2"] = 117,
	["Ngõ Hàng Đậu"] = 118,
	["Ngõ Tạm Thương"] = 119,
	["Thợ Nhuộm"] = 120,
	["Bát Đàn"] = 121,
	["Phủ Doãn"] = 122,
	["Hàng Giấy"] = 123,
	["Ngõ Hàng Hành"] = 124,
	["Hàng Bạc"] = 125,
	["Quang Trung"] = 126,
	["Hồ Hoàn Kiếm"] = 127,
	["Hồng Phúc"] = 128,
	["Ngõ 14 Lê Phụng Hiểu"] = 129,
	["Hàng Thùng"] = 130,
	["Cầu Gỗ"] = 131,
	["Vòng xoay Đường Thành - Hàng Da"] = 132,
	["Phạm Ngũ Lão"] = 133,
} :: { [string]: number }

return M
