# -*- coding: utf-8 -*-
"""Tổng hợp gói âm thanh xe + app (bước 5.7): tự tạo bằng công thức, không lấy file của ai → không vướng giấy phép.
Ra: AmXeApp.ogg + vi_tri_am.json (vị trí từng âm, giây). Âm "lặp" có độ dài đúng số chu kỳ → lặp liền không vấp.
Chạy: python tao_am_xe_app.py <thư mục ra>"""
import os, sys, json, subprocess
import numpy as np
from scipy.io import wavfile
from scipy.signal import lfilter, butter

SR = 44100
rng = np.random.default_rng(57)
RA = sys.argv[1]
os.makedirs(RA, exist_ok=True)

def loc(y, f, kieu="low", bac=2):
    b, a = butter(bac, f / (SR / 2), kieu)
    return lfilter(b, a, y)

def loc_vong(y, f, kieu="low", bac=2, lap=3):
    """Lọc trên bản lặp 3 lần rồi lấy đoạn giữa → hai đầu khớp nhau khi lặp."""
    z = loc(np.tile(y, lap), f, kieu, bac)
    n = len(y)
    return z[n:2 * n]

def chuan(y, dinh=0.85):
    return (y / (np.abs(y).max() + 1e-9) * dinh).astype(np.float32)

def may_no(tan_so_no, giay, cong_huong, do_duc, nhieu, ten):
    """Tiếng máy nổ: mỗi lần nổ = xung khí xả (tiếng ồn + cộng hưởng ống pô), tắt nhanh."""
    so_no = int(round(tan_so_no * giay))
    giay = so_no / tan_so_no
    n = int(round(giay * SR))
    y = np.zeros(n)
    chu_ky = n / so_no
    for k in range(so_no):
        a = int(round(k * chu_ky))
        L = int(chu_ky * 1.6)
        t = np.arange(L) / SR
        bao = np.exp(-t * do_duc) * (0.75 + 0.5 * rng.random())
        xung = (rng.standard_normal(L) * nhieu + np.sin(2 * np.pi * cong_huong * t) + 0.5 * np.sin(2 * np.pi * cong_huong * 2.03 * t)) * bao
        idx = (a + np.arange(L)) % n  # quấn vòng → lặp liền
        np.add.at(y, idx, xung)
    y = loc_vong(y, 1400)
    y = y - loc_vong(y, 40)  # bỏ tiếng ù quá trầm
    return chuan(y, 0.8), ten

def am_vong(cac_tan_so, giay, ten, nhieu=0.0, loc_cao=None):
    t = np.arange(int(giay * SR)) / SR
    y = sum(a * np.sin(2 * np.pi * f * t) for f, a in cac_tan_so)
    if nhieu:
        r = rng.standard_normal(len(t)) * nhieu
        if loc_cao:
            r = loc_vong(r, loc_cao, "high")
        y = y + r
    return chuan(y, 0.6), ten

def tach_xich(giay, so_tach, ten):
    n = int(giay * SR)
    y = np.zeros(n)
    for k in range(so_tach):
        a = int(k * n / so_tach)
        L = int(0.012 * SR)
        t = np.arange(L) / SR
        c = (rng.standard_normal(L) * 0.6 + np.sin(2 * np.pi * 4200 * t)) * np.exp(-t * 520)
        y[a:a + L] += c[: n - a]
    y = loc_vong(y, 1800, "high")
    return chuan(y, 0.55), ten

def chuong(not_nhac, ten, dai=0.5, tat=6.0, am_luong=1.0):
    """Chuỗi tiếng chuông: [(tần số, lúc bắt đầu)]."""
    tong = max(b for _, b in not_nhac) + dai
    n = int(tong * SR)
    y = np.zeros(n)
    for f, b in not_nhac:
        t = np.arange(int(dai * SR)) / SR
        c = (np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * f * 2.76 * t) * np.exp(-t * 14) + 0.15 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-t * 25)) * np.exp(-t * tat)
        c *= np.minimum(1, t / 0.003)
        a = int(b * SR)
        y[a:a + len(c)] += c[: n - a]
    return chuan(y, 0.8 * am_luong), ten

def tut(tan_so, bat, tat_, lan, ten):
    phan = []
    for _ in range(lan):
        t = np.arange(int(bat * SR)) / SR
        c = np.sin(2 * np.pi * tan_so * t)
        m = int(0.008 * SR)
        c[:m] *= np.linspace(0, 1, m); c[-m:] *= np.linspace(1, 0, m)
        phan += [c, np.zeros(int(tat_ * SR))]
    return chuan(np.concatenate(phan), 0.5), ten

DS = [
    # xe số: máy 4 kỳ 1 xi-lanh, tiếng "bành bạch" đều; cao độ đổi theo tốc độ trong game (PlaybackSpeed)
    may_no(24, 2.0, 105, 55, 0.9, "XeSo"),
    # xe ga: nổ nhanh, êm hơn + tiếng rít dây curoa
    None,
    am_vong([(180, 0.5), (360, 0.25), (1260, 0.06)], 1.0, "XeDien", nhieu=0.08, loc_cao=3000),
    tach_xich(1.0, 14, "XeDap"),
    chuong([(1318.5, 0.0), (1318.5, 0.16), (1760.0, 0.32)], "DonMoi", dai=0.7, tat=7),
    chuong([(2093.0, 0.0), (3136.0, 0.08), (2637.0, 0.2), (4186.0, 0.28)], "TienVe", dai=0.6, tat=9, am_luong=0.9),
    chuong([(659.3, 0.0), (784.0, 0.14), (987.8, 0.28), (784.0, 0.42), (659.3, 0.7), (784.0, 0.84), (987.8, 0.98), (784.0, 1.12)], "ChuongGoi", dai=0.45, tat=8),
    tut(425, 0.35, 0.35, 3, "Tut"),
]
xe_ga, _ = may_no(34, 2.0, 140, 80, 0.6, "XeGa")
t = np.arange(len(xe_ga)) / SR
xe_ga = chuan(xe_ga + 0.12 * np.sin(2 * np.pi * 420 * t) + 0.05 * np.sin(2 * np.pi * 840 * t), 0.8)
DS[1] = (xe_ga, "XeGa")

phan, vt, cur = [np.zeros(int(0.1 * SR), np.float32)], {}, 0.1
for y, ten in DS:
    vt[ten] = [round(cur, 4), round(len(y) / SR, 4)]
    phan += [y, np.zeros(int(0.4 * SR), np.float32)]
    cur += len(y) / SR + 0.4
tong = np.concatenate(phan)
tam = os.path.join(RA, "_tam.wav")
wavfile.write(tam, SR, (np.clip(tong, -1, 1) * 32767).astype(np.int16))
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tam, "-c:a", "libvorbis", "-q:a", "6", os.path.join(RA, "AmXeApp.ogg")], check=True)
os.remove(tam)
json.dump(vt, open(os.path.join(RA, "vi_tri_am.json"), "w"), indent=1)
print(vt, "%.1fs" % (len(tong) / SR))
