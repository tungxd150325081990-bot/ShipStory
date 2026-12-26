# xe_lib v2 — bộ dựng xe low-poly cho ShipStory (bước 5.4). Đơn vị: stud. x = phải, y = ĐẦU XE, z = lên.
# Mỗi mặt được gán UV vào 1 "vùng" của ảnh màu dùng chung (chung_512.png) hoặc ảnh phủ sơn riêng (than_512.png).
import bpy, bmesh, math
from mathutils import Vector as V, Euler
CO = 512
# vùng: (x, y, rộng, cao) px, y từ trên xuống; dai=True: dải lặp theo chiều ngang
VUNG = {
 'lop':(0,0,512,64), 'vanh':(0,64,512,24), 'crom':(0,88,512,32), 'nhom':(0,120,512,32), 'yen':(0,152,512,80), 'nhua':(0,232,512,32),
 'canh':(0,264,512,32), 'xich':(0,296,512,32),
 'napmay':(0,328,96,96), 'dum':(96,328,96,96), 'den':(192,328,96,96), 'hau':(288,328,96,96), 'guong':(384,328,96,96),
 'dongho':(0,424,88,88), 'xinhan':(88,424,88,88), 'may':(176,424,88,88), 'nhiet':(264,424,88,88), 'lungbien':(352,424,88,88), 'caosu':(440,424,72,88),
}
DAI = {'lop','vanh','crom','nhom','yen','nhua','canh'}
def uv(vung, u, v):
    x, y, w, h = VUNG[vung]; m = .75
    px = u*512 if vung in DAI else x+m+min(max(u,0),1)*(w-2*m)
    py = y+m+min(max(v,0),1)*(h-2*m); return (px/CO, 1-py/CO)

class Khoi:
    def __init__(s, ten): s.ten, s.v, s.f, s.uv = ten, [], [], []
    def them(s, vs, fs, uvs, vung, guong=1, chieu=None):
        """uvs: danh sách theo mặt [(u,v)...]; vung: tên vùng hoặc hàm (điểm)->(u,v) đã tính theo ảnh phủ sơn"""
        n = len(s.v); vs = [(p[0]*guong, p[1], p[2]) for p in vs]; s.v += vs
        for f, q in zip(fs, uvs):
            s.f.append(tuple(n+i for i in f))
            s.uv.append([vung(V(vs[i])) if callable(vung) else uv(vung, *t) for i, t in zip(f, q)])
    def tao(s, vl, goc_net=40):
        me = bpy.data.meshes.new(s.ten); me.from_pydata(s.v, [], s.f); l = me.uv_layers.new(name='UVMap')
        i = 0
        for q in s.uv:
            for t in q: l.data[i].uv = t; i += 1
        me.materials.append(vl); o = bpy.data.objects.new(s.ten, me); bpy.context.scene.collection.objects.link(o)
        b = bmesh.new(); b.from_mesh(me); bmesh.ops.remove_doubles(b, verts=b.verts, dist=.002)
        bmesh.ops.dissolve_degenerate(b, edges=b.edges, dist=.0005); bmesh.ops.recalc_face_normals(b, faces=b.faces)
        bmesh.ops.triangulate(b, faces=b.faces); b.to_mesh(me); b.free()
        me.shade_smooth(); me.set_sharp_from_angle(angle=math.radians(goc_net)); return o

def lat_cat(y, z, rong, cao, n=10, mu=2.6, nghieng=0, x=0, bet=0):
    r = []
    for i in range(n):
        a = 2*math.pi*(i+.5)/n; c, s = math.cos(a), math.sin(a)
        px = math.copysign(abs(c)**(2/mu), c)*rong/2; pz = math.copysign(abs(s)**(2/mu), s)*cao/2
        px *= 1 - bet*(pz/(cao/2))*.5; t = math.radians(nghieng); r.append((x+px, y-pz*math.sin(t), z+pz*math.cos(t)))
    return r

def loft(k, lat, vung, guong=1, bit=(True, True), lap=None, bat=0., nap=None):
    """lap = số stud ứng với 1 lần lặp của dải (512 px)"""
    if isinstance(bit, bool): bit = (bit, bit)
    n = len(lat[0]); m = len(lat); vs = [p for l in lat for p in l]; fs, us = [], []
    tam = [sum((V(p) for p in l), V())/n for l in lat]; dl = [0]
    for i in range(1, m): dl.append(dl[-1]+(tam[i]-tam[i-1]).length)
    if lap is None: lap = 3.0
    for i in range(m-1):
        u0, u1 = bat+dl[i]/lap, bat+dl[i+1]/lap
        if not callable(vung) and vung not in DAI: u0, u1 = dl[i]/dl[-1], dl[i+1]/dl[-1]
        for j in range(n):
            a, b = i*n+j, i*n+(j+1) % n; v0, v1 = j/n, (j+1)/n
            fs.append((a, b, b+n, a+n)); us.append([(u0,v0),(u0,v1),(u1,v1),(u1,v0)])
    nv = nap or vung
    for c, on in enumerate(bit):
        if on:
            g = 0 if c == 0 else (m-1)*n
            k.them([vs[g+j] for j in range(n)], [tuple(range(n))], [[(.5+.45*math.cos(2*math.pi*(j+.5)/n), .5-.45*math.sin(2*math.pi*(j+.5)/n)) for j in range(n)]], nv, guong)
    k.them(vs, fs, us, vung, guong)

def ong(k, diem, r, vung, n=6, guong=1, bit=False, lap=3.0, nap=None):
    P = [V(p) for p in diem]; R = r if isinstance(r, (list, tuple)) else [r]*len(P); lat = []
    for i, p in enumerate(P):
        d = ((P[i]-P[i-1]).normalized() if i else V()) + ((P[i+1]-P[i]).normalized() if i < len(P)-1 else V()); d.normalize()
        tr = V((0,0,1)) if abs(d.z) < .93 else V((0,-1,0))      # v=0,25 luôn là mặt trên (vệt sáng crom)
        w = (tr-d*tr.dot(d)).normalized(); u = V((1,0,0)); u = (u-d*u.dot(d)-w*u.dot(w)); u = u.normalized() if u.length > .05 else d.cross(w)
        lat.append([p+u*math.cos(2*math.pi*(j+.5)/n)*R[i]+w*math.sin(2*math.pi*(j+.5)/n)*R[i] for j in range(n)])
    loft(k, lat, vung, guong, bit, lap, nap=nap)

def cong(p, m=4):
    P = [V(q) for q in p]; P = [2*P[0]-P[1]]+P+[2*P[-1]-P[-2]]; r = []
    for i in range(1, len(P)-2):
        a, b, c, d = P[i-1:i+3]
        for j in range(m):
            t = j/m; r.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return r+[P[-2]]

def xoay(k, tam, ho_so, vung, n=16, truc=(1,0,0), guong=1, cung=None, kin=False, lap=4, dia=None):
    """xoay hồ sơ [(dọc trục, bán kính)]; dia = bán kính lớn nhất -> UV kiểu mặt đĩa (nắp máy, đùm, đèn)"""
    T = V(tam); d = V(truc).normalized(); u = V((0,1,0)) if abs(d.y) < .9 else V((1,0,0)); u = (u-d*u.dot(d)).normalized(); w = d.cross(u)
    if w.z < 0: w = -w
    L = n+1 if cung else n
    g = [math.radians(cung[0]+(cung[1]-cung[0])*i/n) for i in range(n+1)] if cung else [2*math.pi*i/n for i in range(n)]
    vs = [T+d*h+(u*math.cos(a)+w*math.sin(a))*r for a in g for h, r in ho_so]; m = len(ho_so); fs, us = [], []
    dv = [0]
    for j in range(1, m): dv.append(dv[-1]+math.hypot(ho_so[j][0]-ho_so[j-1][0], ho_so[j][1]-ho_so[j-1][1]))
    tv = dv[-1]+(math.hypot(ho_so[0][0]-ho_so[-1][0], ho_so[0][1]-ho_so[-1][1]) if kin else 0); dv.append(tv)
    def dd(i, j):
        r = ho_so[j % m][1]/dia*.49; a = 2*math.pi*i/n; return (.5+r*math.cos(a), .5-r*math.sin(a))
    for i in range(n if not cung else n):
        for j in range(m if kin else m-1):
            i2 = (i+1) % L; a, b, c, e = i*m+j, i*m+(j+1) % m, i2*m+(j+1) % m, i2*m+j; fs.append((a, b, c, e))
            if dia: us.append([dd(i,j), dd(i,j+1), dd(i+1,j+1), dd(i+1,j)])
            else: us.append([(i/n*lap,dv[j]/tv),(i/n*lap,dv[j+1]/tv),((i+1)/n*lap,dv[j+1]/tv),((i+1)/n*lap,dv[j]/tv)])
    k.them(vs, fs, us, vung, guong)
    if cung and kin:
        for q in (0, (L-1)*m): k.them(vs[q:q+m], [tuple(range(m))], [[(.5,.5)]*m], vung, guong)

def hop(k, tam, kt, vung, xoay_=(0,0,0), guong=1, bo=0, mat=None):
    """mat = {chỉ số mặt: vùng khác}; mặt: 0 -x, 1 +x, 2 -y, 3 +y, 4 -z, 5 +z"""
    M = Euler([math.radians(a) for a in xoay_]).to_matrix(); a, b, c = [q/2 for q in kt]
    vs = [V(tam)+M@V((x*a,y*b*(1-bo*(z>0)),z*c)) for x in (-1,1) for y in (-1,1) for z in (-1,1)]
    F = [(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]; q = [(0,1),(0,0),(1,0),(1,1)]; q2 = [(0,1),(1,1),(1,0),(0,0)]
    for i, f in enumerate(F): k.them([vs[t] for t in f], [(0,1,2,3)], [q if i in (0,3) else q2], (mat or {}).get(i, vung), guong)

def tam_cong(k, luoi, day, vung, guong=1, vien=None):
    a, b = len(luoi), len(luoi[0]); L = [[V(p) for p in h] for h in luoi]; N = []
    for i in range(a):
        for j in range(b):
            du = L[min(i+1,a-1)][j]-L[max(i-1,0)][j]; dv = L[i][min(j+1,b-1)]-L[i][max(j-1,0)]; N.append(du.cross(dv).normalized())
    vs = [L[i][j] for i in range(a) for j in range(b)]; vs += [vs[t]+N[t]*day for t in range(a*b)]; q = a*b; fs = []
    for i in range(a-1):
        for j in range(b-1): p = i*b+j; fs += [(p,p+1,p+b+1,p+b), (q+p,q+p+b,q+p+b+1,q+p+1)]
    e = [j for j in range(b)]+[i*b+b-1 for i in range(1,a)]+[(a-1)*b+j for j in range(b-2,-1,-1)]+[i*b for i in range(a-2,0,-1)]
    fs += [(e[t], q+e[t], q+e[(t+1)%len(e)], e[(t+1)%len(e)]) for t in range(len(e))]
    k.them(vs, fs, [[(.5,.5)]*4]*len(fs), vung, guong)

def banh_cam(ten, y, z, R, rong, vl, n=20, n_cam=10, r_dum=.25):
    k = Khoi(ten); w = rong/2; T = (0,y,z); r1 = R*.80
    xoay(k, T, [(-w*.75,r1),(-w,R*.90),(-w*.5,R*.99),(w*.5,R*.99),(w,R*.90),(w*.75,r1)], 'lop', n, lap=4)
    xoay(k, T, [(-w*.75,r1),(-w*.62,R*.73),(w*.62,R*.73),(w*.75,r1)], 'vanh', n, lap=4)
    for g in (1,-1): xoay(k, (g*w*.62,y,z), [(0,r_dum),(.03*g,r_dum*.45),(.03*g,0)], 'dum', 9, dia=r_dum)
    xoay(k, T, [(-w*.62,r_dum),(w*.62,r_dum)], 'nhom', 9, lap=1)
    for i in range(n_cam):
        a = 2*math.pi*i/n_cam; b = a+(.30 if i % 2 else -.30); s = w*.5*(1 if i % 4 < 2 else -1)
        ong(k, [(s, y+math.cos(b)*r_dum*.9, z+math.sin(b)*r_dum*.9), (0, y+math.cos(a)*R*.75, z+math.sin(a)*R*.75)], .014, 'crom', 3)
    return k.tao(vl, 35)

def tam_giac(o): return sum(len(p.vertices)-2 for p in o.data.polygons)

def vat_lieu_anh(ten, tep, son=None, nham=.45, kl=0):
    m = bpy.data.materials.new(ten); n, l = m.node_tree.nodes, m.node_tree.links; b = next(x for x in n if x.type == 'BSDF_PRINCIPLED'); b.inputs['Roughness'].default_value = nham; b.inputs['Metallic'].default_value = kl
    t = n.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(tep); ra = t.outputs[0]
    if son is not None:   # giống Roblox: chỗ trong suốt của ảnh lộ màu sơn của khối
        x = n.new('ShaderNodeMix'); x.data_type = 'RGBA'; x.name = 'SON'; x.inputs[6].default_value = son; l.new(t.outputs[1], x.inputs[0]); l.new(ra, x.inputs[7]); ra = x.outputs[2]
    a = n.new('ShaderNodeVertexColor'); a.layer_name = 'Col'; g = n.new('ShaderNodeMix'); g.data_type = 'RGBA'; g.blend_type = 'MULTIPLY'; g.inputs[0].default_value = 1
    l.new(ra, g.inputs[6]); l.new(a.outputs[0], g.inputs[7]); l.new(g.outputs[2], b.inputs['Base Color']); return m
def lin(rgb): return [((v/255)/12.92 if v/255 <= .04045 else ((v/255+.055)/1.055)**2.4) for v in rgb]+[1]
def vat_lieu_mau(ten, rgb, sang=0):
    m = bpy.data.materials.new(ten); b = next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = lin(rgb); b.inputs['Roughness'].default_value = .4
    if sang: b.inputs['Emission Color'].default_value = lin(rgb); b.inputs['Emission Strength'].default_value = sang
    return m

def bong_goc(obs, manh=.75, xa=.7):
    """bóng ở khe (AO) ghi vào màu đỉnh: rẻ, không tốn thêm ảnh"""
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 48; sc.world = sc.world or bpy.data.worlds.new('w'); sc.world.light_settings.distance = xa
    for o in obs: o.data.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER'); o.data.attributes.active_color = o.data.color_attributes['Col']
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]; bpy.ops.object.bake(type='AO', target='VERTEX_COLORS')
    for o in obs:
        for c in o.data.color_attributes['Col'].data: a = 1-manh*(1-min(1, c.color[0]*1.15)); c.color = (a,a,a,1)

def canh_chup(co=(1000,700), mau=32):
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = mau; sc.cycles.use_denoising = True
    sc.render.resolution_x, sc.render.resolution_y = co; sc.view_settings.view_transform = 'Standard'
    w = sc.world or bpy.data.worlds.new('w'); sc.world = w; b = next(x for x in w.node_tree.nodes if x.type == 'BACKGROUND'); b.inputs[0].default_value = (.72,.80,.92,1); b.inputs[1].default_value = .85
    d = bpy.data.lights.new('s','SUN'); d.energy = 2.9; d.angle = .12; o = bpy.data.objects.new('s',d); o.rotation_euler = (.75,.25,.6); sc.collection.objects.link(o)
    me = bpy.data.meshes.new('San'); me.from_pydata([(-40,-40,0),(40,-40,0),(40,40,0),(-40,40,0)],[],[(0,1,2,3)]); me.materials.append(vat_lieu_mau('San',(172,178,184))); sc.collection.objects.link(bpy.data.objects.new('San',me))
    c = bpy.data.cameras.new('c'); co_ = bpy.data.objects.new('c',c); sc.collection.objects.link(co_); sc.camera = co_; return co_
def chup(cam, tu, nhin, tep, lens=60):
    cam.location = tu; cam.data.lens = lens; cam.rotation_euler = (V(nhin)-V(tu)).to_track_quat('-Z','Y').to_euler(); bpy.context.scene.render.filepath = tep; bpy.ops.render.render(write_still=True)
