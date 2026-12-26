# Lì Đòn (mã LiDon) — xe số cổ điển, dáng tự vẽ, không theo mặt nạ đèn / tem / phối màu của hãng nào.
import sys, os, math, json
TM = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, TM)
import bpy; bpy.ops.wm.read_factory_settings(use_empty=True)
from xe_lib import *
from xe_vung import *
from mathutils import Matrix
def p_uv(P, a, b): return ((P['x']+min(max((a-P['a0'])*P['k'],0),P['w']))/512, 1-(P['y']+min(max((P['b1']-b)*P['k'],0),P['h']))/512)
hong = lambda p: p_uv(P_HONG,p.y,p.z)
yem = lambda p: p_uv(P_YEM,abs(p.x),p.z)
dau = lambda p: p_uv(P_DAU,p.y,p.z)
mat = lambda p: p_uv(P_MAT,p.x,p.z)
T, S = (2.3,1.05), (-2.2,1.05)
def bun(p):
    a = math.degrees(math.atan2(p.z-T[1],p.y-T[0])); u = (a-14)/150; return ((P_BUN['x']+min(max(u,0),1)*P_BUN['w'])/512, 1-(P_BUN['y']+min(max(p.x/.52+.5,0),1)*P_BUN['h'])/512)
SON = (200,60,50)
vc = vat_lieu_anh('ChungXe', TM+'/chung_512.png'); vs_ = vat_lieu_anh('SonXe', TM+'/than_512.png', lin(SON), .28)
bt = banh_cam('BanhTruoc', *T, 1.05, .40, vc); bs = banh_cam('BanhSau', *S, 1.05, .46, vc)
# ================= THÂN SƠN =================
th = Khoi('Than'); L = lat_cat
loft(th, [L(1.58,2.42,.38,.44,10,2.4,50), L(1.25,2.00,.42,.44,10,2.6,44), L(.88,1.68,.46,.42,10,2.6,28), L(.45,1.55,.50,.44,10,2.6,4), L(-.02,1.62,.52,.58,10,2.6,-16)], hong, bit=(True,False))
loft(th, [L(.50,1.64,.42,.40,10,2.6,-24), L(.20,1.83,.62,.68,10,2.7,-22,bet=.1), L(-.25,1.91,.82,.80,10,2.8,-10,bet=.15), L(-.9,1.99,.93,.71,10,2.8,0,bet=.15),
          L(-1.6,2.13,.84,.56,10,2.8,6,bet=.1), L(-2.2,2.25,.66,.40,10,2.6,10), L(-2.62,2.31,.44,.24,10,2.4,12)], hong)
for g in (1,-1):
    LL = []
    for z, y, r0, r1, om in ((2.46,1.53,.10,.42,.05),(2.16,1.54,.13,.66,.09),(1.76,1.44,.15,.78,.15),(1.36,1.24,.16,.76,.17),(1.04,1.02,.17,.62,.14),(.86,.88,.18,.38,.06)):
        LL.append([(r0+(r1-r0)*t, y-om*t**1.8*1.5+.10*(1-t), z-.05*t) for t in (0,.36,.72,1)])
    tam_cong(th, LL, .05, yem, g)
loft(th, [L(1.62,2.58,.40,.24,10,2.6,62), L(1.74,2.2,.40,.24,10,2.6,68), L(1.68,1.78,.34,.2,10,2.6,78), L(1.52,1.45,.2,.12,10,2.6,80)], mat)
loft(th, [L(1.38,2.89,.46,.24,12,2.6,0), L(1.60,2.87,.70,.46,12,2.6,0), L(1.90,2.79,.76,.60,12,2.5,0), L(2.17,2.71,.58,.48,12,2.2,-4)], dau)
xoay(th, (0,)+T, [(-.25,1.09),(-.22,1.17),(-.09,1.21),(.09,1.21),(.22,1.17),(.25,1.09),(0,1.16)], bun, 9, cung=(16,162), kin=True)
than = th.tao(vs_, 52)
# ================= KHUNG, MÁY, YÊN =================
k = Khoi('Khung')
loft(k, [L(.46,2.13,.40,.14,8,2.8,32), L(.26,2.27,.66,.28,8,3,20), L(-.3,2.36,.86,.30,8,3.2,2), L(-.95,2.39,.88,.30,8,3.2,-3), L(-1.15,2.48,.88,.33,8,3.2,-4),
         L(-1.75,2.53,.80,.29,8,3.2,0), L(-2.10,2.50,.58,.17,8,2.8,10)], 'yen', lap=3.4)
# viền crom đèn pha
def bau(y, r, c, n=14): return [(math.cos(2*math.pi*(i+.5)/n)*r/2, y+.03*math.sin(2*math.pi*(i+.5)/n), 2.70+math.sin(2*math.pi*(i+.5)/n)*c/2) for i in range(n)]
loft(k, [bau(2.15,.60,.50), bau(2.24,.62,.52), bau(2.25,.50,.41)], 'crom', bit=False, lap=9)
for g in (1,-1):
    ong(k, [(.23,1.62,2.62),(.25,1.98,1.75)], .085, 'nhua', 6, g); ong(k, [(.25,1.95,1.82),(.25,2.3,1.02)], .062, 'crom', 5, g); hop(k, (.25,2.31,1.03), (.10,.16,.16), 'nhom', (-24,0,0), g)
    ong(k, [(.15,1.66,2.99),(.55,1.68,3.05),(.82,1.57,3.05)], .045, 'crom', 5, g)
    ong(k, [(.72,1.615,3.05),(1.14,1.475,3.04)], .072, 'caosu', 7, g, (True,True), nap='lungbien')
    ong(k, [(.66,1.76,3.05),(1.08,1.66,3.01)], .022, 'crom', 3, g)
    ong(k, [(.62,1.64,3.08),(.76,1.60,3.38),(.86,1.61,3.46)], .022, 'crom', 4, g)
    hop(k, (.92,1.60,3.51), (.38,.07,.23), 'lungbien', (0,0,8), g, mat={2:'guong'})
    ong(k, cong([(.58,1.70,3.03),(.42,1.99,2.90),(.33,2.08,2.35),(.29,2.13,1.6),(.27,2.24,1.12)],2), .020, 'nhua', 3, g)          # dây phanh, dây công-tơ-mét
    loft(k, [L(1.82,2.44,.17,.13,6,2,0,.37), L(1.99,2.43,.14,.11,6,2,0,.39)], 'xinhan', g); loft(k, [L(-2.40,2.12,.14,.11,6,2,0,.40), L(-2.57,2.12,.15,.12,6,2,0,.40)], 'xinhan', g)
    ong(k, [(.41,-1.74,2.02),(.41,-2.0,1.55)], .105, 'canh', 8, g, lap=2.2); ong(k, [(.41,-1.96,1.62),(.41,-2.14,1.10)], .055, 'crom', 5, g)
    ong(k, [(.34,-.25,1.12),(.36,-2.28,1.05)], .07, 'nhua', 5, g, (False,True))
    ong(k, [(.22,.50,.60),(.88,.50,.60)], .065, 'caosu', 6, g, (False,True), nap='lungbien'); ong(k, [(.34,-1.05,.95),(.68,-1.15,.98)], .05, 'caosu', 5, g, (False,True), nap='lungbien')
    ong(k, cong([(.46,-1.25,2.44),(.50,-1.9,2.52),(.38,-2.42,2.57),(.0,-2.54,2.58)],2), .035, 'crom', 4, g)
    r = .30 if g < 0 else .27; xoay(k, (.27*g,-.05,1.0), [(0,r),(.13*g,r*.94),(.17*g,r*.5),(.17*g,0)], 'napmay', 12, dia=r)
hop(k, (0,.05,1.00), (.58,.95,.62), 'may', mat={2:'nhom',3:'nhom',4:'nhom',5:'nhom'})
loft(k, [L(.45,1.04,.40,.44,8,4), L(1.02,1.09,.48,.50,8,4), L(1.16,1.10,.34,.34,8,3)], 'canh', lap=1.6, nap='napmay')
hop(k, (.0,.62,1.42), (.20,.34,.26), 'nhom', (20,0,0))      # chế hoà khí
hop(k, (-.40,-1.15,1.02), (.10,2.2,.34), 'xich', (-1,0,0))
ong(k, cong([(.10,1.05,.92),(.30,.95,.62),(.40,.4,.52),(.44,-.5,.60)],2), .052, 'crom', 5)
ong(k, [(.44,-.45,.60),(.46,-.75,.66),(.50,-1.6,.82),(.52,-2.45,.98),(.52,-2.60,1.01)], [.06,.125,.145,.13,.085], 'crom', 8, bit=(False,True), nap='lungbien')
hop(k, (.635,-1.35,.82), (.03,.95,.13), 'nhiet', (-10.5,0,0)); 
xoay(k, (0,)+S, [(-.28,1.13),(-.22,1.22),(.22,1.22),(.28,1.13),(0,1.17)], 'nhua', 5, cung=(66,130), kin=True, lap=1)
hop(k, (0,-3.115,1.85), (1.0,.03,.60), 'lungbien')
hop(k, (0,1.52,3.025), (.36,.26,.05), 'lungbien', (18,0,0), mat={5:'dongho'})
khung = k.tao(vc, 42)
k = Khoi('ChanChong'); ong(k, [(-.30,.05,.75),(-.64,-.35,.10)], .04, 'nhom', 4); hop(k, (-.66,-.36,.07), (.16,.12,.03), 'nhom'); chong = k.tao(vc, 42)   # khối riêng: xe chạy thì game bỏ đi
# ================= ĐÈN (khối riêng: game đổi sang Neon ban đêm) =================
d = Khoi('DenPha'); loft(d, [bau(2.235,.50,.41,12), bau(2.285,.40,.32,12), bau(2.30,.16,.12,12)], 'den', bit=(False,True)); pha = d.tao(vat_lieu_mau('Pha',(255,244,205),.5), 60)
d = Khoi('DenHau'); loft(d, [L(-2.58,2.30,.45,.25,10,2.6,12), L(-2.70,2.30,.37,.2,10,2.6,12)], 'hau', bit=(False,True)); hau = d.tao(vat_lieu_mau('Hau',(214,30,30),.25), 60)
obs = [than, khung, bt, bs, chong, pha, hau]
dem = {o.name: tam_giac(o) for o in obs}; print('TG', dem, sum(dem.values()))
bong_goc(obs[:5])
def xuat():
    for o in obs[5:]:
        if 'Col' not in o.data.color_attributes:
            c = o.data.color_attributes.new('Col','BYTE_COLOR','CORNER')
            for q in c.data: q.color = (1,1,1,1)
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    # Roblox xoay mô hình glTF 180° khi nhập (mặt trước glTF là +Z) → xoay ngược trước khi xuất để khối trong Studio có góc 0, đầu xe về -Z
    quay = Matrix.Rotation(math.pi, 4, 'Z')
    for o in obs: o.data.transform(quay)
    bpy.ops.export_scene.gltf(filepath=TM+'/LiDon.glb', use_selection=True, export_yup=True, export_materials='NONE', export_vertex_color='ACTIVE', export_active_vertex_color_when_no_material=True, export_all_vertex_colors=False)
    for o in obs: o.data.transform(quay)
    # bản dữ liệu thô (đỉnh, pháp tuyến, UV, màu) để dựng EditableMesh trong Studio khi cần
    kq = {}
    for o in obs:
        me = o.data; me.calc_loop_triangles(); uvl = me.uv_layers[0].data; cl = me.color_attributes['Col'].data; ma = {}; ds = []; tri = []
        for t in me.loop_triangles:
            q = []
            for li in t.loops:
                p = me.vertices[me.loops[li].vertex_index].co; n = me.corner_normals[li].vector; u = uvl[li].uv
                key = (round(p.x,3),round(p.z,3),round(-p.y,3),round(n.x,2),round(n.z,2),round(-n.y,2),round(u[0],4),round(1-u[1],4),round(cl[li].color_srgb[0],2))
                if key not in ma: ma[key] = len(ds); ds.append(key)
                q.append(ma[key])
            tri.append(q)
        kq[o.name] = {'v':ds,'t':tri}
    json.dump(kq, open(TM+'/LiDon.json','w'), separators=(',',':')); print('DINH', {a:len(b['v']) for a,b in kq.items()})
if __name__ == '__main__':
    xuat()
    if 'chup' not in sys.argv: sys.exit()
    cam = canh_chup(mau=24)
    me = bpy.data.meshes.new('Bien'); me.from_pydata([(-.475,-3.135,1.575),(.475,-3.135,1.575),(.475,-3.135,2.125),(-.475,-3.135,2.125)],[],[(0,1,2,3)]); me.materials.append(vat_lieu_mau('B',(245,245,242))); bpy.context.scene.collection.objects.link(bpy.data.objects.new('Bien',me))
    chup(cam,(8.2,9.8,3.9),(0,0,1.75),TM+'/r_b.png',60); chup(cam,(13.5,.6,2.6),(0,-.35,1.75),TM+'/r_a.png',58)
    chup(cam,(-7.8,-10.2,4.6),(0,-.2,1.7),TM+'/r_c.png',62); chup(cam,(8.5,-3.2,3.6),(0,-.75,1.75),TM+'/r_z.png',95)
