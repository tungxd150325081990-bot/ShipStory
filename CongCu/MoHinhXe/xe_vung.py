# Vị trí các vùng trên ảnh màu (px, ảnh 512). P_*: vùng chiếu của lớp phủ sơn: a,b = toạ độ thật (stud), k = px/stud
import re, os
_s = open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'xe_lib.py')).read(); VUNG = eval(re.search(r"VUNG = (\{.*?\n\})", _s, re.S).group(1))
P_HONG = dict(x=2,y=2,w=508,h=226,a0=-2.80,b1=2.75,k=112)   # nhìn ngang: a = y, b = z
P_YEM  = dict(x=2,y=236,w=100,h=200,a0=.05,b1=2.55,k=112)    # nhìn trước: a = |x|, b = z
P_BUN  = dict(x=108,y=236,w=400,h=64)                         # chắn bùn: u theo cung, v theo bề ngang
P_DAU  = dict(x=108,y=308,w=170,h=126,a0=1.30,b1=3.15,k=170) # chụp đèn, nhìn ngang
P_MAT  = dict(x=290,y=308,w=80,h=190,a0=-.27,b1=2.80,k=130)  # mặt nạ cổ xe, nhìn trước
