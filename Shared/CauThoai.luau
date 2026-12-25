--!strict
-- CauThoai (ModuleScript, ReplicatedStorage/Shared) — bước 5.1, dùng chung client + server
-- MỌI CÂU THOẠI của nhân vật nằm ở đây: muốn sửa lời thoại chỉ sửa file này (giống CauHinhDon cho con số).
-- Tài liệu nhân vật: BanGiao_5.1.md (BẢN NHÁP, chờ Anh duyệt — "E viết → Anh duyệt").
--
-- Quy ước:
--   • Câu mang từ code cũ sang giữ NGUYÊN CHỮ, kể cả chỗ trống "%s" cho string.format, để lối chơi không đổi.
--   • Câu mới viết ở 5.1 dùng chỗ trống dạng {ten}, {tien}, {pho}, {cap}… → điền bằng CauThoai.Dien / CauThoai.Noi.
--     Tiền truyền vào {tien} phải định dạng sẵn bằng DonVi.DinhDangTien (vd "20.000đ").
--   • Câu đánh dấu "-- mới 5.1" là câu mới, chờ Anh duyệt. Nhóm ghi "(chưa nối)" là chưa có script nào đọc,
--     để sẵn cho 5.3 / 5.7.
--   • 5.2: các nhóm ANH_MUOI.NgayDau… đã nối vào ServerModules/NgayDauService (hướng dẫn "Ngày đầu đi ship").
--     Câu đánh dấu "-- mới 5.2" là câu mới viết thêm cho phần hướng dẫn, chờ Anh duyệt.
--     NgayDauService lấy câu THEO SỐ THỨ TỰ ở một số nhóm (ghi ở từng nhóm): sửa lời thì giữ thứ tự, đừng xóa bớt câu.
--   • Nhãn Mild: không đồ uống có cồn, thuốc lá, thuốc men, cờ bạc, yêu đương, thương hiệu thật, link ngoài;
--     không quân phục / phù hiệu thật; không "báo chốt"; không chửi bới, chê bai; không nói về người thật.
--     Tin đồn ở quán trà đá chỉ nói chuyện đường xá, KHÔNG BAO GIỜ nói về CSGT (#30). CSGT luôn lịch sự,
--     không nhắc điều luật hay mức phạt thật.
--   • Không dùng các từ "nhậu", "bia", "say", "rượu" trong thoại (LỘ TRÌNH). Cụng ly là cụng cốc trà đá.
--   • Emoji tối đa Emoji 12, không emoji ghép (#104): sửa xong chạy CongCu/KiemTra/kt_emoji.py.

local M = {}

-- ===================== DANH SÁCH NHÂN VẬT (tên hiện trên khung thoại) =====================
M.NHAN_VAT = {
	ANH_MUOI = { ten = "Anh Mười", icon = "🛵" },
	ANH_BAY = { ten = "Anh Bảy", icon = "🔧" },
	BA_CHU_QUAN = { ten = "Cô chủ quán", icon = "🍵" },
	CHU_TU = { ten = "Chú Tư", icon = "🧔" },
	KHACH = { ten = "Khách", icon = "🙂" },
	CHU_QUAN = { ten = "Chủ quán", icon = "🏪" },
	BAO_VE = { ten = "Bác bảo vệ", icon = "🧢" }, -- 5.6 Phần 5b: trông bãi gửi xe chợ Đồng Xuân
	CHU_SAP = { ten = "Chủ sạp", icon = "🧺" }, -- 5.6 Phần 5b: người bán trong chợ (nói với khách đi chợ)
	CSGT = { ten = "CSGT", icon = "🚦" },
	DAI = { ten = "Đài Giao thông Phố", icon = "📻" },
} :: { [string]: { ten: string, icon: string } }

-- ===================== ANH MƯỜI — shipper lâu năm, người dắt mình vào nghề (anh – em) =====================
-- Giọng: hay tự trêu mình, kể chuyện nghề bằng chuyện "hồi anh mới lên".
M.ANH_MUOI = {
	-- 5.2 "Ngày đầu đi ship": Anh Mười vừa đón mình ở bến xe về tới sân nhà trọ. Bước 1 hiện câu 1 rồi câu 2.
	NgayDauChao = {
		"Lên tới nơi rồi à? Trông em ngơ ngác y hệt anh hồi mới lên, chỉ thiếu mỗi cái bao tải! Anh là Mười, từ nay anh dắt em đi ship.", -- mới 5.1
		"Chào mừng em tới phố cổ: ba mươi sáu phố phường, còn ngõ thì… anh đếm mười năm chưa hết.", -- mới 5.1
		"Ngõ phố cổ nhiều như mắt lưới. Nhưng yên tâm, có anh đây thì hai anh em mình lạc… cùng nhau!", -- mới 5.1
	},
	-- 5.2: dúi tiền ăn sáng (#81). {tien} = DonVi.DinhDangTien(TIEN_KHOI_DAU) → "20.000đ"
	NgayDauDuiTien = {
		"Cầm lấy {tien} ăn sáng. Không phải trả, sau này nổi tiếng thì nhớ kể tên anh là được!", -- mới 5.1
		"Đây, {tien} tiền ăn sáng. Ăn no vào, shipper đói thì đi qua phố Hàng Bánh cũng thấy chóng mặt.", -- mới 5.1
	},
	-- 5.2: dạy lên xe (bước 3)
	NgayDauLenXe = {
		"Xe của em đây: Chiến Mã Của Bố. Không tốn xăng, chỉ tốn cơm. Bấm nút 🛵 ở góc trên bên phải để dắt xe ra, rồi lên xe nào!", -- mới 5.2
	},
	-- 5.2: rủ ra cây xăng gần nhất (bước 4)
	NgayDauDiCayXang = {
		"Shipper phải thuộc chỗ đổ xăng trước khi thuộc đường. Anh ra cây xăng trước, em cứ nhìn cái tên của anh trên màn hình mà đạp theo.", -- mới 5.2
	},
	-- 5.2: tới cây xăng (bước 5, hiện câu 1 rồi câu 2 của NgayDauDoXang). Người mới đi xe đạp nên chỉ dạy cách làm, chưa đổ thật.
	NgayDauCayXang = {
		"Xe đạp thì chưa phải đổ, nhưng mai kia lên xe máy là cần ngay. Chạy vào làn vạch vàng, dừng hẳn, giữ nút ⛽ Đổ đầy là xong, khỏi phải xuống xe.", -- mới 5.2
	},
	-- 5.2: dạy nhận đơn trong app Ship Phố. Bước 6 hiện câu 1 rồi câu 2; bước 7 (đang chạy đơn) hiện câu 3.
	NgayDauNhanDon = {
		"Mở app Ship Phố lên. Đơn kêu \"ting\" một cái là bấm nhận ngay, chần chừ là đơn chạy mất đấy.", -- mới 5.1
		"Đơn đầu cứ chọn đơn gần. Tiền ít, nhưng ít ra mình còn tìm được đường về.", -- mới 5.1
		"Nhớ: ghé quán lấy hàng trước rồi mới tới nhà khách. Anh từng tới nhà khách tay không, hai bên đứng nhìn nhau ngượng chín cả mặt.", -- mới 5.1
	},
	-- 5.2: dạy đổ xăng. Câu 1 dành cho lúc người chơi có xe máy (chưa nối); bước 5 dùng câu 2.
	NgayDauDoXang = {
		"Kim xăng chạm vạch đỏ rồi kìa. Xe cũng phải ăn sáng, mà nó không ăn bánh mì đâu, đổ xăng cho nó.", -- mới 5.1
		"Hết xăng giữa đường là thành \"shipper dắt bộ\" ngay. Tập thể dục thì tốt, nhưng khách không chờ đâu.", -- mới 5.1
	},
	-- 5.2: giao xong đơn đầu (bước 8, câu 1) + rủ ra quán trà đá gần nhất (câu của NgayDauRuTraDa, {quan} = tên quán)
	NgayDauGiaoXong = {
		"Đơn đầu tiên xong xuôi! Tiền công vào ví ngay, muốn xem lại thì mở tab 💰 Thu nhập trong app.", -- mới 5.2
	},
	NgayDauRuTraDa = {
		"Chạy cả buổi rồi, ra {quan} nghỉ chân đã. Anh ngồi chờ sẵn, tới nơi thì xuống xe rồi ngồi vào ghế nhựa nhé.", -- mới 5.2
	},
	-- 5.2: Anh Mười mời 1 cốc trà đá (bước 9, câu 1; game cộng năng lượng như 1 cốc trà đá, không trừ tiền)
	NgayDauMoiTraDa = {
		"Cốc này anh mời, coi như mừng em vào nghề. Uống đi cho lại sức!", -- mới 5.2
	},
	-- 5.2: ngồi quán trà đá (bước 9, chọn ngẫu nhiên 1 câu)
	NgayDauTraDa = {
		"Ngồi đi. Quán trà đá là trung tâm tin tức lớn nhất phố cổ, tin nào cũng có, chỉ thiếu mỗi tin chính xác.", -- mới 5.1
		"Một cốc trà đá, hai câu chém gió, ba đơn chạy tiếp. Bí kíp thành công của anh đấy!", -- mới 5.1
		"Nào, cụng cốc trà đá nào! 1, 2, 3, Dô!", -- mới 5.1
	},
	-- 5.2: kết thúc phần hướng dẫn (bước 10, chọn ngẫu nhiên 1 câu, rồi câu 1 của LoiKhuyen)
	NgayDauTamBiet = {
		"Hôm nay thế là ổn. Từ mai em tự chạy, lạc thì gọi anh, anh lạc thì… gọi cô chủ quán.", -- mới 5.1
		"Chính thức thành shipper rồi! Giờ chỉ còn tập quen với câu \"em ơi tới đâu rồi\" nữa thôi.", -- mới 5.1
	},
	-- lời khuyên dùng lại về sau: ở quán trà đá, màn hình chờ, Sổ tay (5.3). 5.2 dùng câu 1 ở bước tạm biệt.
	LoiKhuyen = {
		"Lên xe là đội mũ, cài quai. Đội mũ mà không cài quai thì cũng như nồi cơm quên cắm điện.", -- mới 5.1
		"Đèn đỏ thì dừng. Nhanh hơn ba giây cũng chẳng ai trao huy chương đâu em.", -- mới 5.1
		"Hàng dễ vỡ thì phanh nhẹ. Trứng mà vỡ là khách được món trứng đánh tan miễn phí, còn em thì mất tiền.", -- mới 5.1
		"Ngõ phố cổ có cái thông, có cái cụt. Mà cái cụt nào cũng thích hiện ra đúng lúc em đang vội.", -- mới 5.1
		"Mệt thì nghỉ, đói thì ăn. Shipper chạy bằng cơm, không chạy bằng lời khen đâu.", -- mới 5.1
	},
	-- khen lên cấp shipper (chưa nối). {cap} = số cấp
	KhenLenCap = {
		"Lên cấp {cap} rồi à? Cứ đà này anh phải gọi em là sư phụ mất.", -- mới 5.1
		"Cấp {cap} rồi cơ á! Đi qua quán trà đá cô chủ phải rót cho cốc to.", -- mới 5.1
		"Cấp {cap}! Anh mất mười năm, em mất có mấy hôm. Thôi, anh đi uống cốc trà đá cho đỡ tủi.", -- mới 5.1
	},
	-- an ủi khi vừa bị bom hàng, gặp ở quán trà đá (#103, chưa nối)
	AnUiBom = {
		"Bị bom hàng à? Anh bị nhiều đến mức thuộc lòng câu \"em có đặt gì đâu ạ\" rồi.", -- mới 5.1
		"Khách không nhận thì thôi, app vẫn bù một ít. Coi như hôm nay mình đi tham quan phố cổ có lương.", -- mới 5.1
	},
}

-- ===================== ANH BẢY — thợ tiệm sửa xe số 4 Trần Quang Khải (anh – em) =====================
-- (VAI TRÒ NÀY LÀ E ĐOÁN, tài liệu chưa ghi Anh Bảy làm gì — chờ Anh duyệt. Toàn bộ nhóm này chưa nối.)
-- Giọng: ít nói, nói câu nào là trúng câu đấy; coi xe như người ốm.
M.ANH_BAY = {
	ChaoKhach = {
		"Vào đi em. Xe kêu \"lạch cạch\" hay \"cành cạch\"? Mỗi tiếng là một bệnh đấy.", -- mới 5.1
		"Lại em à? Anh bắt đầu nghĩ xe em thích anh hơn thích em rồi đấy.", -- mới 5.1
	},
	DangSua = {
		"Ngồi chờ tí. Anh sửa nhanh lắm, chỉ có nói chuyện là chậm thôi.", -- mới 5.1
		"Xe cũng như người, phải chăm. Người thì ăn sáng, xe thì thay dầu.", -- mới 5.1
	},
	SuaXong = {
		"Xong rồi! Giờ xe chạy êm đến mức em nghe rõ cả tiếng bụng mình kêu.", -- mới 5.1
		"Anh siết hết ốc rồi. Chạy thử một vòng, có tiếng lạ thì quay lại, không có thì… cứ ghé chơi.", -- mới 5.1
	},
	XeConTot = {
		"Xe còn ngon lắm, chưa cần sửa. Cầm tiền đi ăn sáng, anh không sửa xe \"cho vui\" đâu.", -- mới 5.1
		"Xe này còn khỏe hơn cả anh. Em về đi, đừng làm anh tủi thân.", -- mới 5.1
	},
	XeYeu = {
		"Xe yếu rồi em ạ, nghe máy cứ như đang ho. Ghé anh sớm thì đỡ tốn hơn ghé muộn.", -- mới 5.1
		"Nghe tiếng máy này là biết nó đang thì thầm \"cứu tôi với\" đấy.", -- mới 5.1
	},
	VaXam = {
		"Thủng xăm à? Đinh phố cổ có vẻ quý em lắm. Vá cái là xong.", -- mới 5.1
		"Vá xong rồi. Lần sau thấy cái gì lấp lánh trên đường thì đừng tưởng là tiền nhé.", -- mới 5.1
	},
}

-- ===================== CÔ CHỦ QUÁN TRÀ ĐÁ — biết hết chuyện đường phố (cô – cháu) =====================
-- Giọng: nhanh nhảu, "biết tuốt", hay khoe mình biết tin trước cả Đài.
M.BA_CHU_QUAN = {
	-- tin đồn theo loại điểm nghẽn (chuyển nguyên từ ServerModules/NangLuong — CAU_DON). "%s" = tên phố.
	-- Chỉ nói chuyện giao thông, không bao giờ nói về CSGT (#30).
	TinDon = {
		DaoDuong = { "Đang đào đường ở %s đấy, cấm đi luôn. Đi lối khác mà đi!", "Thằng em vừa phải quay đầu ở %s, đào đường chắn hết rồi." },
		CayDo = { "Vừa nãy cây đổ chắn ngang %s, đừng đi đường ấy.", "Cây to đổ ở %s, công nhân đang cưa, cấm đi đấy." },
		Ngap = { "Mưa xong %s ngập lút bánh, xe đạp lội khổ lắm.", "%s đang ngập đấy, chạy chậm kẻo tóe nước người ta." },
		ChoHop = { "Sáng nay chợ họp kín %s, chạy chậm thôi.", "Chợ họp %s đông lắm, đi lối khác cho nhanh." },
		OtoChetMay = { "Có cái ô tô chết máy ở %s, dồn xe một đoạn dài.", "Ô tô chết máy giữa %s, tránh ra đường khác đi." },
		BaGac = { "Ba gác đổ hàng ở %s, đang nhặt mãi chưa xong.", "Đi qua %s thấy ba gác đổ hàng, dồn xe lắm." },
		XeTai = { "Xe tải đỗ bốc hàng ở %s, chiều ấy hơi tắc.", "%s có xe tải đang bốc hàng, chỉ còn một làn." },
		CaoDiem = { "Ngã tư %s đang giờ cao điểm, tắc dài lắm.", "Giờ này %s tắc cứng, đi ngõ cho nhanh." },
		TanTruong = { "Trường %s đang tan học, phụ huynh đỗ kín cổng.", "Qua %s chạy chậm thôi, giờ tan trường đông lắm." },
	} :: { [string]: { string } },
	-- câu chung khi không có tin gì (chuyển nguyên từ NangLuong — CAU_CHUNG)
	ChuyenChung = {
		"Giờ này phố cổ thông thoáng, chạy cho mát!",
		"Trà đá hôm nay mát lắm, uống thêm cốc nữa không?",
		"Ship thì cứ đi đúng luật, đội mũ đàng hoàng là yên tâm.",
		"Đơn nào nhiều đồ dễ vỡ thì phanh nhẹ thôi, hỏng là mất tiền.",
		"Mấy ngõ cụt phố cổ đi một lần là nhớ cả đời đấy!",
	},
	-- câu theo giờ trong ngày (chuyển nguyên từ NangLuong — hàm tinDon)
	SapTrua = { "Sắp trưa rồi, mấy ngã tư lớn bắt đầu tắc đấy. Đi sớm đi!" },
	SapChieu = { "Sắp 5 giờ chiều, đường lớn sắp tắc rồi, tranh thủ mà chạy." },
	SapTanTruong = { "Sắp tan trường đấy, qua cổng trường nhớ đi chậm." },
	-- chuyện vui chém gió (chưa nối). Muốn hiện trong game ngay thì chép thêm vào ChuyenChung ở trên.
	ChuyenVui = {
		"Hôm qua có cậu shipper đi vòng quanh hồ ba lần vẫn hỏi cô hồ ở đâu. Cô chịu!", -- mới 5.1
		"Cô bán trà ở đây hơn hai chục năm, chưa thấy cái ngõ cụt nào tự thông ra cả. Cháu đừng chờ.", -- mới 5.1
		"Có cái ngõ đi vào thì dễ, đi ra phải hỏi đường con mèo nhà bên.", -- mới 5.1
		"Tin gì ở phố này cô cũng biết trước Đài Giao thông Phố năm phút. Đài phải sang đây hỏi cô đấy!", -- mới 5.1
	},
	-- mời ngồi khi người chơi tới quán (chưa nối)
	MoiNgoi = {
		"Ngồi đi cháu! Trà đá mát lạnh, tin đường nóng hổi, còn ghế nhựa thì… hơi lùn.", -- mới 5.1
		"Mặt lạ thế, mới chạy ship à? Ngồi đây cô kể cho, chuyện phố này cô thuộc hơn thuộc bài.", -- mới 5.1
		"Lại đây, lại đây! Ghế còn một cái, cô để dành cho người chịu nghe cô kể chuyện.", -- mới 5.1
	},
	-- an ủi khi vừa bị bom hàng (#103: làm ở Giai đoạn 5, chưa nối)
	AnUiBom = {
		"Bị bom hàng à? Uống cốc trà đá cho mát ruột. Khách bom thì bom, trà đá của cô chưa bom ai bao giờ.", -- mới 5.1
		"Gặp khách thế thì chịu. Hồi trước có người gọi mười cốc trà rồi đi mất, cô ngồi uống một mình đến trưa đấy!", -- mới 5.1
	},
	-- chào khi người chơi đứng dậy đi (chưa nối)
	TamBiet = {
		"Đi cẩn thận nhé, có tin gì mới thì mang về đây đổi trà!", -- mới 5.1
		"Chạy chậm thôi cháu. Đi nhanh quá cô chưa kịp kể hết chuyện.", -- mới 5.1
	},
}

-- ===================== CHÚ TƯ — buôn xe cũ ở chợ xe cũ (chú – cháu) =====================
-- Giọng: sang sảng, khéo miệng, xe nào cũng có một câu chuyện.
M.CHU_TU = {
	-- chuyển nguyên từ ServerModules/ChoXeCu (CAU_MAC_CA): câu khi mặc cả thành công
	MacCa = {
		"Thôi được, chú thêm cho cháu tí tiền xăng!",
		"Cháu chạy ship chăm thế này, chú bớt lời một tí.",
		"Gớm, mặc cả khéo thế! Chú lên giá cho đấy.",
	},
	-- chào khi mở bảng chợ xe cũ (chưa nối)
	Chao = {
		"Vào xem xe đi cháu! Xe nào chú cũng chạy thử rồi, xe nào cũng đang nháy mắt với cháu đấy.", -- mới 5.1
		"Xe cũ nhưng máy khỏe lắm. Cũ là cũ cái vỏ, còn cái tâm thì mới tinh!", -- mới 5.1
	},
	-- hay kể chuyện xe (chưa nối)
	KeChuyen = {
		"Cái xe này ngày xưa chở cả gánh hàng rong đi khắp phố, giờ chở cháu thì nó nhẹ tênh.", -- mới 5.1
		"Chú buôn xe mấy chục năm, nghe tiếng máy là biết xe khỏe hay yếu, nghe tiếng thở dài là biết cháu sắp mặc cả.", -- mới 5.1
		"Xe này chủ cũ quý lắm, tuần nào cũng lau. Có điều lau nhiều hơn chạy.", -- mới 5.1
	},
}

-- ===================== KHÁCH NPC =====================
-- Giọng: người phố cổ, lịch sự, chê cũng nhẹ nhàng, hay đùa một câu.
M.KHACH = {
	-- nhận xét theo số sao (chuyển nguyên từ CauHinhDon — NHAN_XET, #102). [1] = hàng hỏng.
	NhanXet = {
		[5] = { "Nhanh quá, cảm ơn em nhé!", "Hàng còn nguyên, giao chuẩn luôn!", "Shipper có tâm, 5 sao!", "Vừa đói đã có, tuyệt vời!",
			"Nhanh thế! Chị vừa bấm đặt, quay ra đã thấy em đứng cửa." }, -- câu cuối: mới 5.1
		[4] = { "Đúng giờ, cảm ơn em.", "Ổn áp, lần sau lại đặt.", "Giao cẩn thận, cảm ơn nhé.",
			"Đúng giờ, chuẩn như đồng hồ báo thức nhà chị." }, -- câu cuối: mới 5.1
		[3] = { "Hơi lâu một chút, nhưng không sao.", "Lần sau nhanh hơn chút nhé em.", "Chờ hơi lâu nhưng vẫn ổn.",
			"Hơi lâu, nhưng thấy em mồ hôi nhễ nhại thế thì chị thông cảm." }, -- câu cuối: mới 5.1
		[2] = { "Đợi lâu quá em ơi…", "Trễ nhiều quá, lần sau cố gắng nhé.", "Đói meo rồi mới tới…",
			"Chờ lâu đến mức chị đọc xong nửa tờ báo rồi em ạ…" }, -- câu cuối: mới 5.1
		[1] = { "Hàng bị hỏng mất rồi em ạ.", "Đổ hết rồi, buồn ghê.",
			"Ôi, cái hộp móp như vừa đi tập võ về…" }, -- câu cuối: mới 5.1
	} :: { [number]: { string } },
	-- bom hàng: 5 tình huống (chuyển nguyên từ CauHinhDon — TINH_HUONG_BOM, #103). Tên khóa phải khớp
	-- CauHinhDon.TI_LE_TINH_HUONG. cuu = true: người chơi còn gọi lại được.
	TinhHuongBom = {
		KhongNghe = { cau = "Tút… tút… tút… Khách không nghe máy.", cuu = true },
		DangXuong = { cau = "“Anh chờ em một tí, em đang xuống!”", cuu = true },
		DoiY = { cau = "“Thôi anh ơi, em không lấy nữa…”", cuu = false },
		VangNha = { cau = "“Em đi vắng rồi, mai anh giao lại nhé!”", cuu = false },
		KhongDat = { cau = "“Ơ, em có đặt gì đâu ạ?”", cuu = false },
	} :: { [string]: { cau: string, cuu: boolean } },
	-- câu bom hàng hài để thay phiên với câu trên (chưa nối). Cùng tên khóa với TinhHuongBom.
	-- Nối được bằng cách cho OrderService chọn 1 câu trong đây thay cho info.cau (cờ cuu vẫn lấy ở TinhHuongBom).
	TinhHuongBomThem = {
		KhongNghe = { "Tút… tút… Khách đang để máy ở chế độ ngủ trưa." }, -- mới 5.1
		DangXuong = { "“Em xuống ngay! Nhà em tầng năm, không có thang máy, anh chờ em tí nhé!”" }, -- mới 5.1
		DoiY = { "“Thôi anh ơi, em vừa nấu mì xong rồi, em không lấy nữa ạ…”" }, -- mới 5.1
		VangNha = { "“Em đi Hải Phòng chơi rồi anh ơi, mai anh giao nhé!”" }, -- mới 5.1
		KhongDat = { "“Ơ, em có đặt gì đâu ạ? Hay con mèo nhà em bấm nhầm…”" }, -- mới 5.1
	} :: { [string]: { string } },
	-- gọi lại được, khách ra nhận (chuyển nguyên từ CauHinhDon — CAU_CUU_DON)
	CuuDon = { "“Alo, em xuống ngay đây ạ!”", "“Xin lỗi anh, em vừa tắm xong, em ra đây!”", "“Em đây em đây, chờ em xíu!”" },
	-- khách ra cửa nhận hàng (chuyển nguyên từ Client/GiaoTanCua — CAU_KHACH)
	RaCua = { "Cảm ơn em nhé!", "Ôi nhanh thế, cảm ơn em!", "Cảm ơn shipper nhiều!", "Đúng món rồi, cảm ơn em!" },
	-- đơn 3 vai (#60): người nhận khác người đặt (chưa nối). {nguoiGui} = tên người gửi, vd "Cô Lan"
	NguoiNhanHo = {
		"Đồ {nguoiGui} gửi à? Chắc lại rau, tuần nào cũng gửi rau. Cảm ơn em nhé!", -- mới 5.1
		"Của {nguoiGui} gửi đúng không? Để chú nhận cho, em đứng thở tí đã.", -- mới 5.1
	},
	-- đơn 3 vai (#60): người gửi đưa hàng cho shipper (chưa nối). {nguoiNhan} = tên người nhận
	NguoiGuiDanDo = {
		"Gửi giúp cô cho {nguoiNhan} nhé. Cẩn thận kẻo vỡ, vỡ là cô nghe kể cả tuần đấy!", -- mới 5.1
		"Đồ này cho {nguoiNhan}, em đưa tận tay giúp chị. Đưa nhầm người là chị lại phải gửi thêm đơn nữa đấy!", -- mới 5.1
	},
	-- khách gọi hỏi khi đơn sắp trễ (chưa nối)
	GoiHoi = {
		"Em ơi tới đâu rồi? Chị nghe tiếng xe máy nào đi qua cũng tưởng là em.", -- mới 5.1
		"Alo, sắp tới chưa em? Chị đứng ở cửa lâu đến mức hàng xóm tưởng chị mở hàng.", -- mới 5.1
		"Không vội đâu em, cứ đi cẩn thận. Chỉ có cái bụng chị là hơi vội thôi.", -- mới 5.1
	},
}

-- ===================== CHỦ QUÁN (chỗ lấy hàng) =====================
M.CHU_QUAN = {
	-- đưa hàng cho shipper (chuyển nguyên từ Client/GiaoTanCua — CAU_QUAN)
	DuaHang = { "Hàng của em đây, đi cẩn thận nhé!", "Có rồi đây em ơi!", "Đây em, giao nhanh giúp chị nhé!" },
	-- nhận lại hàng bị bom mang trả về quán (chưa nối)
	NhanTraHang = {
		"Khách bom à? Thôi để đây chị nhận lại. Hộp này chắc thành bữa trưa của chị rồi.", -- mới 5.1
		"Mang trả tận nơi thế này thì quý quá. Cả phố có mỗi em là shipper chạy hai chiều!", -- mới 5.1
	},
	-- 5.6 Phần 4b (#151): chào khi bước vào quán vào được, theo kiểu quán (MauNha/MauNoiThat). Client/NangLuong đọc.
	MoiVao = {
		QuanAn = {
			"Vào đây em, còn bàn trống đấy, ngồi đi rồi gọi món!", -- mới 5.6
			"Mời vào! Nồi nước dùng chị ninh từ sáng, thơm cả phố.", -- mới 5.6
			"Shipper vào ăn đi em, chạy cả buổi đói lắm rồi.", -- mới 5.6
		},
		CaPhe = {
			"Vào ngồi cho mát em ơi, uống gì chị pha cho!", -- mới 5.6
			"Mời vào! Ngồi nghỉ chân một lát rồi hãy chạy tiếp.", -- mới 5.6
		},
		TapHoa = {
			"Cần gì em? Thiếu gì cứ hỏi chị nhé.", -- mới 5.6
			"Vào xem đi em, thiếu gì chị lấy cho.", -- mới 5.6
		},
		SieuThi = {
			"Chào em! Khăn lạnh, nước tăng lực ở quầy thu ngân nhé.", -- mới 5.6
			"Mời vào! Hàng mới về, em cứ xem thoải mái.", -- mới 5.6
		},
		PhoNghe = {
			"Vào xem hàng đi em, đồ làm tay cả đấy!", -- mới 5.6
			"Phố này bán nghề này mấy đời rồi, em cứ ngắm thoải mái.", -- mới 5.6
		},
		DichVu = {
			"Chào em! Cần xem gì thì cứ hỏi chị nhé.", -- mới 5.6
			"Mời vào, máy mới về đủ màu, em cứ xem.", -- mới 5.6
		},
		-- 5.6 Phần 5b (#154): sạp chợ Đồng Xuân bán được cho người chơi
		ChoAnVat = {
			"Bánh rán nóng đây em ơi, ăn một cái cho chắc bụng!", -- mới 5.6
			"Ăn gì không em? Đứng đây chị làm cho, nhanh lắm.", -- mới 5.6
		},
		ChoTapHoa = {
			"Khăn lạnh, nước tăng lực chị có đủ cả, em cần gì?", -- mới 5.6
			"Vào xem đi em, đồ mang theo đi đường chị có hết.", -- mới 5.6
		},
		ChoDoShipper = {
			"Shipper hả em? Mũ, túi giữ nhiệt, áo mưa ở đây đủ cả!", -- mới 5.6
			"Đồ đi ship chị bán đúng giá như ngoài phố, em cứ xem.", -- mới 5.6
		},
		-- 25/12 (#160): dãy quán trước Nhà thờ Lớn
		SanNhaTho = {
			"Trà chanh, hướng dương, xôi cốm đủ cả, em ngồi ghế nào cũng được!", -- mới 5.10
			"Ngồi đây ngắm phố cho mát em ơi, chị pha cốc trà chanh nhé?", -- mới 5.10
			"Shipper nghỉ chân đi em, xôi cốm chị vừa gói lá sen xong.", -- mới 5.10
		},
	} :: { [string]: { string } },
	-- 5.6 Phần 5b: người chơi vừa mua / ăn ở sạp chợ
	BanCho = {
		"Của em đây, lần sau lại ghé chị nhé!", -- mới 5.6
		"Cầm lấy em, chị gói cẩn thận rồi đấy.", -- mới 5.6
		"Đây em ơi, chạy đơn vui vẻ nhé!", -- mới 5.6
	},
	-- 5.6 Phần 4b: vừa ngồi xuống ghế trong quán
	MoiNgoi = {
		"Em ngồi đi, xem thực đơn rồi gọi chị nhé!", -- mới 5.6
		"Ngồi đây cho mát, ăn gì em?", -- mới 5.6
	},
	-- 5.6 Phần 4b: vừa gọi món. {mon} = tên món
	GoiMon = {
		"Một {mon}, có ngay!", -- mới 5.6
		"{mon} hả em? Đợi chị tí nhé!", -- mới 5.6
	},
	-- 5.6 Phần 4b: mang món ra bàn. {mon} = tên món
	MangRa = {
		"{mon} của em đây, ăn nóng nhé!", -- mới 5.6
		"Đây em ơi, {mon} đây. Ngon thì lần sau lại ghé!", -- mới 5.6
	},
	-- 25/12 (#160): mang đĩa hướng dương ra bàn. {mon} = tên món
	MangRaHat = {
		"{mon} của em đây, cắn từ từ, chuyện còn dài!", -- mới 5.10
		"{mon} đây em, vỏ bỏ gọn vào đĩa giúp chị nhé!", -- mới 5.10
	},
	-- 5.6 Phần 4b: mang đồ uống / kem ra bàn. {mon} = tên món
	MangRaCoc = {
		"{mon} của em đây, uống cho mát!", -- mới 5.6
		"Đây em, {mon} đây. Ngồi nghỉ cho khỏe rồi hãy chạy!", -- mới 5.6
	},
}

-- ===================== HÀNG RONG (5.8, #157) — Client/HangRong đọc, chị – em =====================
M.HANG_RONG = {
	TEN = {
		BanhMi = "🥖 Chị bán bánh mì", Xoi = "🍚 Chị bán xôi", BanhBao = "🥟 Chị bán bánh bao", BongNgo = "🍿 Chị bán bỏng ngô",
		HoaQua = "🥭 Chị bán hoa quả", DongNat = "🚲 Chị đồng nát", Choi = "🧹 Chị bán chổi", NuocMia = "🥤 Chị bán nước mía",
	},
	-- đi bộ lại gần thì mời
	Moi = {
		BanhMi = { "Bánh mì nóng giòn đây, làm một cái cho chắc bụng em ơi!", "Shipper hả em? Bánh mì chị vừa ra lò đấy!" }, -- mới 5.8
		Xoi = { "Xôi xéo nóng hổi đây em, chị rắc nhiều hành phi cho!", "Ăn gói xôi rồi hãy chạy tiếp em ơi." }, -- mới 5.8
		BanhBao = { "Bánh bao nóng đây em, cầm ấm cả tay luôn!", "Một cái bánh bao nhé em? Nhân đầy lắm." }, -- mới 5.8
		BongNgo = { "Bỏng ngô giòn tan đây em, vừa đi vừa nhấm!", "Mua gói bỏng ngô cho vui miệng em ơi!" }, -- mới 5.8
		HoaQua = { "Hoa quả dầm mát lạnh đây em, đủ cam, xoài, ổi!", "Nắng thế này làm cốc hoa quả dầm là nhất em nhỉ!" }, -- mới 5.8
		DongNat = { "Nhà ai có giấy vụn, chai lọ thì gọi chị nhé em!", "Đi từ sáng được đầy hai bao rồi đấy em." }, -- mới 5.8
		Choi = { "Chổi chị tự bó đấy em, quét sạch bong!", "Nhà trọ bụi thì nhớ chị nhé, chổi chị bền lắm." }, -- mới 5.8
	} :: { [string]: { string } },
	-- vừa mua xong
	CamOn = {
		"Của em đây, ăn ngon nhé!", -- mới 5.8
		"Chị cảm ơn em, chạy xe cẩn thận nhé!", -- mới 5.8
		"Đây em, mai lại ghé chị nhé!", -- mới 5.8
	},
	-- người bán nước cạnh dòng xe tắc: mời khi xe mình đứng gần
	TacMoi = {
		"Tắc thế này còn lâu, làm cốc nước mía cho mát em ơi!", -- mới 5.8
		"Nước mía mát lạnh đây, khỏi phải xuống xe đâu em!", -- mới 5.8
		"Kẹt xe thì cứ thong thả, uống cốc nước mía đã em!", -- mới 5.8
	},
	-- vừa bấm mua: người bán mang cốc tới (sửa 25/12, #158)
	TacCoNgay = {
		"Có ngay đây em, đứng yên chị mang tới!", -- mới 5.8
		"Chờ chị một tí, chị mang ra tận xe cho!", -- mới 5.8
	},
	-- chưa kịp đưa thì xe đã đi mất (chưa trừ tiền)
	TacHut = {
		"Ơ, thông đường rồi à? Thôi lần sau nhé em!", -- mới 5.8
		"Đi rồi à em? Chị giữ cốc này cho lần sau vậy!", -- mới 5.8
	},
	TacCamOn = {
		"Của em đây, cầm chắc tay nhé!", -- mới 5.8
		"Uống cho mát rồi từ từ mà đi em nhé!", -- mới 5.8
	},
}

-- ===================== CSGT — tuần tra lưu động (tôi – bạn), luôn lịch sự =====================
-- Các câu đang chạy trong Client/CSGT và Shared/CSGTLuatChung (LOI_NHAC) GIỮ NGUYÊN chỗ cũ ở 5.1,
-- vì luồng dừng xe đã căn giờ kỹ. Nhóm dưới đây là câu mới, chưa nối. Vui vẻ nhưng đứng đắn.
M.CSGT = {
	ChaoHoi = {
		"Chào bạn, bạn tấp vào lề giúp tôi một chút nhé. Kiểm tra nhanh thôi, chưa kịp tan đá trong cốc trà đâu.", -- mới 5.1
		"Chào bạn! Bạn đừng lo, tôi chỉ xem giấy tờ thôi, không kiểm tra bài cũ đâu.", -- mới 5.1
	},
	KhenTuanThu = {
		"Mũ cài quai chuẩn thế này thì đáng làm ảnh mẫu đấy! Mời bạn đi tiếp.", -- mới 5.1
		"Giấy tờ đầy đủ, đi đúng làn. Bạn đúng là shipper gương mẫu!", -- mới 5.1
	},
	NhacTroiMua = {
		"Trời mưa đường trơn, bạn đi chậm thôi, kẻo hàng biến thành canh mất.", -- mới 5.1
	},
	ChucDiTiep = {
		"Chúc bạn giao hàng suôn sẻ, khách nào cũng cho năm sao!", -- mới 5.1
		"Đi đường bình an nhé!", -- mới 5.1
	},
}

-- ===================== 📻 ĐÀI GIAO THÔNG PHỐ — giọng phát thanh viên =====================
M.DAI = {
	-- sự cố (chuyển nguyên từ Client/GiaoThong — CAU_DAI, 4.3 #126). "%s" = tên phố.
	-- CHÚ Ý: Đài chỉ báo loại sự cố có trong bảng này → thêm/bớt khóa là đổi cái Đài báo.
	SuCo = {
		OtoChetMay = "Có ô tô chết máy chắn làn trên %s, đường tắc, nên đi vòng.",
		BaGac = "Xe ba gác đổ hàng ra đường trên %s, đang tắc, đi chậm nhé.",
		ThungLop = "Có xe thủng lốp đang sửa bên lề %s, chú ý.",
		DaoDuong = "Đào đường, cấm đi %s. Mời đi đường khác.",
		CayDo = "Cây đổ chắn ngang %s, cấm đi. Mời đi đường khác.",
		Ngap = "Mưa to, đường ngập ở %s. Đi chậm, cẩn thận.",
		ChoHop = "Chợ họp %s, đường tắc, nên đi vòng.",
	} :: { [string]: string },
	-- mở đầu / kết bản tin (chưa nối, dùng khi có giọng đọc ở 5.7). Giọng phát thanh, thỉnh thoảng đùa một câu.
	MoDau = {
		"Đài Giao thông Phố xin chào các bạn shipper, và cả các bạn đang lạc trong ngõ!", -- mới 5.1
		"Đài Giao thông Phố đây! Tin đường nóng hổi, nóng hơn cả nồi phở lúc sáu giờ sáng.", -- mới 5.1
	},
	TroiMua = {
		"Trời đang mưa, mặt đường trơn. Các bạn shipper đi chậm, và nhớ mặc áo mưa đúng chiều.", -- mới 5.1
	},
	GioCaoDiem = {
		"Đã vào giờ cao điểm, các ngã tư lớn đông như hội. Lúc này ngõ nhỏ chính là bạn thân của shipper.", -- mới 5.1
	},
	KetThuc = {
		"Chúc các bạn chạy đơn thuận lợi, khách nào cũng ở tầng một!", -- mới 5.1
		"Hết bản tin. Ai đang nghe mà vẫn đứng yên ở đèn xanh thì mời đi tiếp ạ!", -- mới 5.1
	},
}

-- ===================== 5.6 Phần 5b (#154): CHỢ ĐỒNG XUÂN =====================
-- 🧢 Bác bảo vệ trông bãi gửi xe (bác – cháu). {tien} = giá gửi xe đã định dạng. ServerModules/GuiXeCho chọn câu,
-- Client/NguoiCho vẽ bong bóng trên đầu bác.
M.BAO_VE = {
	ChaoKhach = {
		"Gửi xe không cháu? Vào chợ thì để xe đây bác trông cho.", -- mới 5.6
		"Bãi xe đây cháu ơi, {tien} một lượt!", -- mới 5.6
	},
	GuiXe = {
		"Gửi xe {tien} cháu nhé. Vé của cháu đây, giữ cẩn thận!", -- mới 5.6
		"Cứ để xe đấy bác trông. {tien} cháu ơi, vé đây!", -- mới 5.6
	},
	GuiXeMienPhi = {
		"Vào lấy hàng à? Cứ để xe đấy, bác trông cho, không lấy tiền!", -- mới 5.6
		"Shipper vào lấy đơn thì bác không lấy tiền, đi nhanh rồi ra nhé!", -- mới 5.6
	},
	KhongDuTien = {
		"Không đủ tiền à? Thôi lần này bác trông hộ, lần sau nhớ gửi nhé!", -- mới 5.6
	},
	TraXe = {
		"Xe cháu đây, đi cẩn thận nhé!", -- mới 5.6
		"Vé đây rồi, xe của cháu đây. Thượng lộ bình an!", -- mới 5.6
	},
	CamDiXe = {
		"Ấy ấy, trong chợ không đi xe được cháu ơi! Gửi xe ở cổng rồi đi bộ vào nhé.", -- mới 5.6
	},
}

-- 🛍️ Khách đi chợ ↔ 🧺 chủ sạp (người khối thô do Client/NguoiCho vẽ, chỉ máy mình thấy). Một lượt mua:
-- Hoi → BaoGia → TraGia → (DongY → MuaLuon → CamOn → ChaoLai) hoặc (KhongBot → BoDi).
-- Chỗ trống: {mon} món (theo loại sạp, MON_SAP), {gia} giá chủ sạp nói, {gia2} giá khách trả (nghìn đồng),
-- {toi} khách tự xưng, {xung} khách gọi chủ sạp, {ban} chủ sạp tự xưng, {goi} chủ sạp gọi khách. Không nói "mở hàng", lộc, may.
M.CHO_DONG_XUAN = {
	XUNG_HO = { -- mỗi lượt chọn 1 kiểu xưng hô
		{ toi = "em", xung = "chị", ban = "chị", goi = "em" },
		{ toi = "cháu", xung = "cô", ban = "cô", goi = "cháu" },
		{ toi = "em", xung = "anh", ban = "anh", goi = "em" },
	},
	Hoi = {
		"Cho {toi} hỏi, {mon} bao nhiêu thế {xung}?", -- mới 5.6
		"{mon} bán thế nào hả {xung}?", -- mới 5.6
		"Bao nhiêu tiền {mon} hả {xung}?", -- mới 5.6
	},
	BaoGia = {
		"{gia} nghìn {goi} ạ, hàng mới về đấy!", -- mới 5.6
		"{gia} nghìn thôi {goi}, cả chợ không đâu rẻ hơn đâu.", -- mới 5.6
		"{goi} lấy thì {ban} để {gia} nghìn.", -- mới 5.6
	},
	TraGia = {
		"Bớt cho {toi} chút đi, {gia2} nghìn nhé?", -- mới 5.6
		"{gia2} nghìn được không {xung}?", -- mới 5.6
		"Đắt thế, {gia2} nghìn thôi {xung} ơi!", -- mới 5.6
	},
	DongY = {
		"Thôi được, {ban} bớt cho {goi} đấy!", -- mới 5.6
		"Ừ, lấy đi {goi}, lần sau lại ủng hộ {ban} nhé.", -- mới 5.6
		"Lấy đi, coi như {ban} lấy công làm lãi.", -- mới 5.6
	},
	KhongBot = {
		"Không được đâu {goi}, giá gốc rồi.", -- mới 5.6
		"Bán thế {ban} lỗ mất {goi} ơi!", -- mới 5.6
	},
	MuaLuon = {
		"Vâng, gói cho {toi} nhé.", -- mới 5.6
		"Thế {toi} lấy một cái.", -- mới 5.6
	},
	BoDi = {
		"Thế thôi {toi} xem chỗ khác đã.", -- mới 5.6
		"Để {toi} đi một vòng rồi quay lại nhé.", -- mới 5.6
	},
	CamOn = {
		"{toi} cảm ơn {xung} nhé!", -- mới 5.6
		"Cảm ơn {xung}, lần sau {toi} lại ghé!", -- mới 5.6
	},
	ChaoLai = {
		"Ừ, đi cẩn thận nhé {goi}!", -- mới 5.6
		"Cảm ơn {goi} nhiều nhé!", -- mới 5.6
	},
	-- món theo loại sạp (Attribute Loai của chỗ người bán, ServerModules/ChoDongXuan) · giá {gia} trong khoảng (nghìn đồng)
	MON_SAP = {
		TapHoa = { { "gói mì này", "chai nước mắm này", "gói bột canh này", "hộp bánh quy này" }, 8, 45 },
		DoKho = { { "cân miến này", "gói măng khô này", "túi nấm hương này", "gói mộc nhĩ này" }, 30, 150 },
		DoChoi = { { "con gấu bông này", "chiếc ô tô đồ chơi này", "bộ xếp hình này" }, 40, 180 },
		GiayDep = { { "đôi dép này", "đôi giày này", "đôi dép tổ ong này" }, 50, 250 },
		Vai = { { "tấm vải này", "mét lụa này", "xấp vải hoa này" }, 60, 300 },
		QuanAo = { { "cái áo này", "chiếc quần này", "cái váy này", "bộ đồ này" }, 80, 280 },
		DienThoai = { { "cái ốp lưng này", "sợi cáp sạc này", "cái tai nghe này", "miếng dán màn hình này" }, 20, 150 },
		TraHat = { { "lạng chè này", "gói hạt điều này", "túi hạt tiêu này", "gói hạt dưa này" }, 30, 200 },
		BanhKeo = { { "túi kẹo lạc này", "hộp ô mai này", "gói bánh cốm này", "túi kẹo dừa này" }, 25, 120 },
		HoaQua = { { "cân cam này", "nải chuối này", "túi táo này", "quả bưởi này" }, 20, 80 },
		MuNon = { { "cái nón lá này", "cái mũ lưỡi trai này", "cái mũ len này" }, 40, 150 },
		GiaDung = { { "cái nồi này", "bộ bát này", "cái chổi này", "cái chậu này" }, 30, 250 },
		AnVat = { { "cái bánh rán này", "cốc nước mía này", "bắp ngô này" }, 8, 15 },
		DoShipper = { { "cái túi giữ nhiệt này", "bộ áo mưa này", "sợi dây chằng này" }, 20, 120 },
	} :: { [string]: { any } },
}

-- ===================== HÀM TIỆN ÍCH =====================
local ngauNhien = Random.new()
-- nhớ câu vừa chọn của từng danh sách để lần sau không lặp lại liền (khóa yếu: không giữ bảng trong bộ nhớ)
local lanTruoc: { [any]: number } = setmetatable({}, { __mode = "k" }) :: any

-- Chọn ngẫu nhiên 1 câu, tránh trùng câu vừa chọn lần trước của cùng danh sách. Danh sách rỗng → "".
function M.Chon(ds: { string }): string
	local n = #ds
	if n == 0 then
		return ""
	elseif n == 1 then
		return ds[1]
	end
	local cu = lanTruoc[ds]
	local i: number
	if cu == nil then
		i = ngauNhien:NextInteger(1, n)
	else
		i = ngauNhien:NextInteger(1, n - 1)
		if i >= cu then
			i += 1
		end
	end
	lanTruoc[ds] = i
	return ds[i]
end

-- Điền chỗ trống {khoa} bằng giá trị trong bảng thayThe. Khóa không có trong bảng thì để nguyên "{khoa}".
-- Không đụng tới "%s" (câu cũ vẫn dùng string.format như trước).
function M.Dien(cau: string, thayThe: { [string]: any }?): string
	if thayThe == nil then
		return cau
	end
	local bang = thayThe
	local ketQua = string.gsub(cau, "{(%w+)}", function(khoa: string): string
		local v = bang[khoa]
		if v == nil then
			return "{" .. khoa .. "}"
		end
		return tostring(v)
	end)
	return ketQua
end

-- Lấy danh sách câu của 1 nhân vật theo tình huống, vd CauThoai.Lay("ANH_MUOI", "NgayDauChao"). Không có → nil.
function M.Lay(nhanVat: string, tinhHuong: string): { string }?
	local nhom = (M :: any)[nhanVat]
	if type(nhom) ~= "table" then
		return nil
	end
	local ds = nhom[tinhHuong]
	if type(ds) ~= "table" or type(ds[1]) ~= "string" then
		return nil
	end
	return ds :: { string }
end

-- Chọn 1 câu + điền chỗ trống: CauThoai.Noi("ANH_MUOI", "NgayDauDuiTien", { tien = DonVi.DinhDangTien(20000) })
-- Không có tình huống đó → "" (và cảnh báo trong Output để dễ thấy lúc thử trong Studio).
function M.Noi(nhanVat: string, tinhHuong: string, thayThe: { [string]: any }?): string
	local ds = M.Lay(nhanVat, tinhHuong)
	if ds == nil then
		warn(string.format("[CauThoai] Không có câu cho %s.%s", nhanVat, tinhHuong))
		return ""
	end
	return M.Dien(M.Chon(ds), thayThe)
end

-- Tên hiển thị kèm biểu tượng, vd "🛵 Anh Mười"
function M.Ten(nhanVat: string): string
	local nv = M.NHAN_VAT[nhanVat]
	if nv == nil then
		return nhanVat
	end
	return nv.icon .. " " .. nv.ten
end

return M
