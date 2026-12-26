# Vùng trên ảnh phủ sơn riêng của từng xe số (512 px). a, b = toạ độ thật (stud), k = px/stud
P_HONG = dict(x=2,y=2,w=508,h=236,a0=-2.95,b1=2.85,k=108)    # nhìn ngang: a = y, b = z
P_YEM  = dict(x=2,y=242,w=112,h=226,a0=0,b1=2.65,k=112)      # nhìn trước: a = |x|, b = z
P_BUN  = dict(x=118,y=242,w=392,h=64)                        # chắn bùn: dọc cung × bề ngang
P_DAU  = dict(x=118,y=312,w=190,h=130,a0=1.15,b1=3.20,k=130) # đầu xe, nhìn ngang
P_MAT  = dict(x=312,y=312,w=196,h=196,a0=-.75,b1=3.20,k=130) # đầu xe, nhìn trước
VUNG_VE = dict(H=P_HONG, Y=P_YEM, B=P_BUN, D=P_DAU, M=P_MAT)
