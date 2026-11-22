import re, math
def doc():
    s=open('/mnt/user-data/outputs/NhaKhu1.luau',encoding='utf-8').read()
    body=s[s.index('Nha.nha = {'):s.index('Nha.bien')]
    nha=[]
    for m in re.finditer(r'\{([-\d.]+),([-\d.]+),([-\d.]+),([-\d.]+),([-\d.]+),([-\d.]+),(\d+),"([^"]*)",(\d+),(\d+),(\d+)\}',body):
        g=m.groups()
        nha.append(dict(x=float(g[0]),z=float(g[1]),rong=float(g[2]),sau=float(g[3]),goc=float(g[4]),cao=float(g[5]),loai=int(g[6]),so=g[7],pho=int(g[8]),mat=int(g[9]),ma=int(g[10])))
    b=open('/mnt/user-data/outputs/BanDoKhu1.luau',encoding='utf-8').read()
    i=b.index('ten = {') if 'ten = {' in b else b.index('.ten')
    seg=b[i:b.index('}',i)]
    ten=re.findall(r'"([^"]*)"',seg)
    return nha,ten
