# -*- coding: utf-8 -*-
# Sinh Shared/MonHang.luau từ danh sách 40 món đã duyệt (#93)
MON = [
 # so, icon, ten, loai, dacTinh, giaTri, hiem, gio, lay, giao, tt, dacSan, ghiChu
 (1,"🍜","Phở bò tái chín","A","nong,do",60000,"T",[(5,10),(18,23)],[1],"nha","ca",None,"Nước dùng để riêng nha anh"),
 (2,"🥖","Bánh mì pate trứng","A","nong",25000,"T",[(0,24)],[2],"nha","ca",None,"Nhiều pate, ít tương ớt"),
 (3,"🍚","Xôi xéo hành phi","A","nong",20000,"T",[(5,11)],[3],"nha","ca",None,"Nhiều hành phi giúp em nha"),
 (5,"🥢","Bún chả que tre","A","nong",50000,"T",[(10,15)],[4,56],"nha","ca","Hàng Quạt","Chả viên nhiều hơn chả miếng"),
 (6,"🍢","Bún đậu mắm tôm","A","mui",55000,"T",[(10,21)],[5,57],"nha","ca","Hàng Khay","MẮM TÔM, KHÔNG PHẢI NƯỚC MẮM!"),
 (12,"🧋","Trà sữa 100% đường","A","do",45000,"T",[(8,23)],[8],"nha","ca",None,"Ít đá, nhiều trân châu, 100% đường. Em đang ăn kiêng ạ"),
 (13,"☕","Cà phê trứng","A","nong,do",35000,"T",[(6,22)],[9,10],"nha","ca",None,"Đổ là mất cả lớp kem trứng đấy"),
 (15,"🧊","1 cốc trà đá ship 1 km","A","do",3000,"H",[(6,23)],[37,38,39],"nha","ca",None,"Khát quá không đi nổi"),
 (16,"🍦","Kem que phố cổ (10 que)","A","lanh",80000,"T",[(8,23)],[11,52],"nha","ca",None,"Tan là em không nhận đâu nha"),
 (18,"🥭","Hoa quả dầm","A","lanh",35000,"T",[(9,22)],[49],"nha","ca","Tô Tịch","Sữa chua để riêng"),
 (20,"🍗","Gà rán 1 xô","A","nong",150000,"T",[(10,23)],[13],"nha","ca",None,"Xô to cho cả phòng trọ"),
 (23,"🎂","Bánh sinh nhật 2 tầng","A","vo",300000,"T",[(8,21)],[12],"nha","ca",None,"Phanh gấp là thành bánh 1 tầng"),
 (27,"🍜","Mì tôm trứng lúc 2 giờ sáng","A","nong",20000,"D",[(23,5)],[7],"nha","ca",None,"Anh ơi cứu em, em đang ôn thi"),
 (101,"🥗","Nộm bò khô","A","do",35000,"T",[(13,21)],[45],"nha","ca","Phố Hồ Hoàn Kiếm","Nước chấm để riêng, đổ ra là thành nộm khô thật"),
 (102,"🍢","Nem chua nướng (10 que)","A","nong",50000,"T",[(15,23)],[46],"nha","ca","Ấu Triệu","Xém cạnh, nhiều tương ớt nha"),
 (103,"🍟","Nem chua rán + khoai chiên","A","nong",60000,"T",[(15,23)],[47],"nha","ca","Ngõ Tạm Thương","Thêm củ đậu chấm muối nha anh"),
 (104,"🍧","Chè Hàng Cân theo mùa","A","mua",30000,"T",[(9,23)],[53],"nha","ca","Hàng Cân","Nhiều thạch, ít đá nha"),
 (105,"🍗","Chân gà, mề gà nướng mật ong","A","nong",60000,"T",[(17,23)],[48],"nha","ca","Ngõ Gạch","Nướng xém cạnh giúp em nha"),
 (106,"🍜","Bún thang","A","nong,do",50000,"T",[(5,10)],[54],"nha","ca","Cầu Gỗ","Nước dùng trong, đổ là hết thanh tao"),
 (108,"🥩","Bò nướng than hoa","A","nong",120000,"T",[(17,23)],[55],"nha","ca","Mã Mây","Nhớ mang thêm rau sống với nước chấm"),
 (117,"🍱","Hộp cơm mẹ nấu, con quên mang","A","nong",0,"I",[(10,11.5)],"nha","truong","tra",None,"Mẹ nhờ mang cơm cho con, đưa bác bảo vệ giúp cô nhé"),
 (31,"🧻","Giấy vệ sinh 1 lốc","B","ck",90000,"I",[(0,24)],[14,15,75,76,77,78,79,80,81,82,83,84],"nha","ca",None,"NHANH LÊN ANH ƠI!!!"),
 (32,"💧","Bình nước 20 lít","B","nang",60000,"T",[(6,21)],[16],"nha","ca",None,"Nhà em ở tầng 5 nha anh"),
 (35,"🥚","Khay 30 trứng gà","B","vo",90000,"T",[(6,21)],[14,15,17],"nha","ca",None,"Kẻ thù số 1: ổ gà. Đi êm nha"),
 (36,"🛒","Đi chợ hộ mẹ (rau, thịt, cá)","B","do",200000,"T",[(5,18)],[17],"nha","ca",None,"Mẹ dặn: mớ rau muống phải non"),
 (37,"🐟","Cá rô đồng còn sống (túi nước)","B","song,do",120000,"I",[(5,18)],[17],"nha","ca",None,"Cá quẫy mạnh lắm, đi êm thôi"),
 (49,"🪑","Chồng 10 ghế nhựa đỏ","B","ck",400000,"T",[(6,21)],[14,15],"nha","ca",None,"Mai nhà có cỗ, cần gấp 10 ghế"),
 (110,"🛏️","Bộ chăn ga gối","B","ck",500000,"T",[(8,21)],[59],"nha","ca","Hàng Bông","Che gần nửa người lái, đi cẩn thận"),
 (111,"🫖","Ấm, nồi gò thiếc + đồ chơi sắt tây","B","ck",250000,"T",[(8,21)],[60],"nha","ca","Hàng Thiếc","Qua ổ gà là kêu leng keng cả phố"),
 (112,"🍽️","Mâm đồng","B","nang",600000,"T",[(8,21)],[61],"nha","ca","Hàng Đồng","Mâm nặng lắm, cẩn thận nha"),
 (120,"🛏️","Đồ dùng cho người nhà trông bệnh","B","ck",250000,"T",[(7,22)],[75,76,77,78,79],"benhvien","ca",None,"Giao ở cổng cho người nhà giúp em nhé"),
 (122,"🧺","Đơn siêu thị cả tuần (2 túi to)","B","nang,ck",600000,"T",[(7,22)],[75,76,77,78,79],"nha","ca",None,"Đơn cả tuần, 2 túi to nha anh"),
 (123,"🌙","Đồ ăn đêm cửa hàng 24h","B","ck",120000,"D",[(23,5)],[80,81,82,83,84],"nha","ca",None,"Cả phòng đang ôn thi, cứu tụi em!"),
 (56,"📱","Điện thoại màn hình gập","C","vo",25000000,"I",[(8,22)],[20],"nha","ca",None,"Gập sẵn rồi, rơi là gập đôi lần nữa"),
 (57,"🎧","Tai nghe không dây","C","",3000000,"T",[(8,22)],[20],"nha","ca",None,"Hộp còn nguyên seal nha anh"),
 (61,"⌚","Đồng hồ thông minh","C","",5000000,"T",[(8,22)],[20],"nha","ca",None,"Để đếm bước chân"),
 (63,"👟","Giày thể thao bản giới hạn","C","",6000000,"I",[(8,22)],[21],"nha","ca",None,"Săn 3 tháng mới được, hộp móp là em khóc"),
 (71,"💻","Laptop sửa xong trả khách","C","vo",15000000,"T",[(8,21)],[22],"nha","ca",None,"Đồ án tốt nghiệp ở trong đó anh ơi!!!"),
 (114,"📿","Vòng, lắc bạc thủ công","C","",1500000,"T",[(8,21)],[63],"nha","tra","Hàng Bạc","Hàng thủ công, cẩn thận giúp em"),
 (115,"👘","Áo dài lụa","C","do",1800000,"T",[(8,21)],[64],"nha","tra","Hàng Gai","Gấp cẩn thận, nhăn là em không nhận"),
]
assert len(MON)==40
def q(s): return '"'+s.replace('"','\\"')+'"'
L=["--!strict","-- MonHang (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server. TỰ SINH từ CongCu/DonHang/gen_mon.py",
"-- 40 món của Bản 1.0 (#93, tài liệu \"DANH SÁCH 40 MÓN BẢN 1.0.md\"). Sửa món: sửa gen_mon.py rồi sinh lại.",
"-- so: số món trong bảng 126 món · loai: A đồ ăn / B tạp hóa / C hàng giá trị · dacTinh: nong 🔥 lanh 🧊 vo 💥 do 💧 song 🐔 ck 📦 nang ⚖️ mui 👃",
"--   (\"mua\" = đổi theo mùa: hè 🧊💧, đông 🔥💧) · hiem: T thường / I ít gặp / H hiếm / D theo giờ",
"-- gio: các khung giờ bán theo GIỜ GAME {từ, đến} (đến < từ = qua nửa đêm) · lay: số điểm trong Shared/DiemKhu1, \"nha\" = nhà khách gửi",
"-- giao: nha (nhà ống) / truong (cổng trường) / benhvien (cổng bệnh viện) · tt: ca = 💳 hoặc 💵 / tra = luôn 💳 · dacSan: tên phố (📍)",
"","export type Mon = {","\tso: number, icon: string, ten: string, loai: string, dacTinh: { string }, giaTri: number, hiem: string,",
"\tgio: { { number } }, lay: { number } | string, giao: string, tt: string, dacSan: string?, ghiChu: string,","}","",
"local MonHang = {}","","MonHang.DS = {"]
for so,ic,ten,loai,dt,gt,hiem,gio,lay,giao,tt,ds,gc in MON:
    dts="{ "+", ".join(q(x) for x in dt.split(",") if x)+" }" if dt else "{}"
    gios="{ "+", ".join("{ %s, %s }"%(a,b) for a,b in gio)+" }"
    lays=q(lay) if isinstance(lay,str) else "{ "+", ".join(str(x) for x in lay)+" }"
    L.append(f"\t{{ so = {so}, icon = {q(ic)}, ten = {q(ten)}, loai = {q(loai)}, dacTinh = {dts}, giaTri = {gt}, hiem = {q(hiem)},")
    L.append(f"\t\tgio = {gios}, lay = {lays}, giao = {q(giao)}, tt = {q(tt)}, dacSan = {q(ds) if ds else 'nil'}, ghiChu = {q(gc)} }},")
L+=["} :: { Mon }","",
"MonHang.TEN_LOAI = { A = \"Đồ ăn\", B = \"Tạp hóa\", C = \"Hàng giá trị\" } :: { [string]: string }",
"MonHang.ICON_LOAI = { A = \"🍜\", B = \"📦\", C = \"📱\" } :: { [string]: string }",
"MonHang.ICON_DAC_TINH = { nong = \"🔥\", lanh = \"🧊\", vo = \"💥\", ['do'] = \"💧\", song = \"🐔\", ck = \"📦\", nang = \"⚖️\", mui = \"👃\" } :: { [string]: string }",
"","-- đang trong giờ bán? (gio: giờ game 0–24)",
"function MonHang.DangBan(m: Mon, gio: number): boolean","\tfor _, k in m.gio do","\t\tlocal a, b = k[1], k[2]",
"\t\tif (a <= b and gio >= a and gio < b) or (a > b and (gio >= a or gio < b)) then","\t\t\treturn true","\t\tend","\tend","\treturn false","end","",
"-- đặc tính thật của món lúc này (món \"mua\" đổi theo mùa theo NGÀY THẬT giờ Việt Nam: tháng 5–8 là hè)",
"function MonHang.DacTinh(m: Mon, thangVN: number): { string }","\tif m.dacTinh[1] == \"mua\" then",
"\t\treturn if thangVN >= 5 and thangVN <= 8 then { \"lanh\", \"do\" } else { \"nong\", \"do\" }","\tend","\treturn m.dacTinh","end","",
"return MonHang"]
open('MonHang.luau','w',encoding='utf-8').write("\n".join(L)+"\n")
print("ok")
