# -*- coding: utf-8 -*-
# LƯU Ý (#90): công cụ này thuộc cách cũ (người thu âm, 2 file cau / pho); cấu trúc giọng hiện tại là 5 file
# (cau + 4 file theo hướng) do tao_giong_may.py tạo. Muốn dùng lại cho giọng người thật thì phải sửa theo danh_sach.py mới.
"""Cắt, chỉnh âm lượng và ghép lại giọng chỉ đường do chủ dự án thu (bước 3.5, #88).

Đầu vào (thư mục ThuAm): các file bắt đầu bằng "cau" (File 1) và "pho" (File 2), đuôi m4a/mp3/wav/ogg/aac/amr/flac/3gp.
  Thu nhiều file cho 1 phần cũng được (cau_1, cau_2…), ghép theo thứ tự tên file.
Cách nhận câu: mỗi câu là 1 khúc có tiếng; nghỉ ≥ 0,6 giây là sang câu mới.
  Đọc sai thì IM ≥ 3 GIÂY rồi đọc lại đúng câu đó → công cụ tự bỏ câu đọc sai ngay trước khoảng im dài.
Đầu ra (thư mục Ra):
  GiongCau.ogg, GiongPho.ogg  — 2 file để Import vào Studio (mỗi câu cách nhau 0,25 giây, âm lượng đều nhau)
  GiongDocDoan.luau            — thay vào Shared/GiongDocDoan
  bao_cao.txt                  — độ dài từng câu, câu nghi bị lệch
Chạy: python cat_giong.py <ThuAm> <Ra>"""
import os, sys, glob, subprocess
import numpy as np
from scipy.io import wavfile
import danh_sach as D
from chung import sinh_luau

SR = 44100
KHUNG = 0.02  # 20 ms
NGHI_CAU = 0.6  # khoảng im ngắn hơn coi là cùng câu (dấu phẩy)
IM_DOC_LAI = 2.8  # khoảng im dài hơn = câu trước đọc sai
NGAN_NHAT = 0.18  # khúc ngắn hơn = tiếng lạch cạch, bỏ
DEM_TRUOC, DEM_SAU = 0.05, 0.10
CACH = 0.15
RMS_DICH = -19.0  # dBFS
DUOI = (".m4a", ".mp3", ".wav", ".ogg", ".aac", ".amr", ".flac", ".3gp", ".opus", ".webm")


def doc_am(duong: str) -> np.ndarray:
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", duong, "-ac", "1", "-ar", str(SR),
                          "-af", "highpass=f=70", "-f", "f32le", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.float32).copy()


def tim_khuc(x: np.ndarray):
    n = int(SR * KHUNG)
    so = len(x) // n
    if so == 0:
        return []
    fr = x[: so * n].reshape(so, n)
    db = 20 * np.log10(np.sqrt((fr ** 2).mean(axis=1)) + 1e-9)
    p10, p99 = np.percentile(db, 10), np.percentile(db, 99)
    nguong = p10 + max(8.0, 0.3 * (p99 - p10))
    co = db > nguong
    khuc = []  # [đầu, cuối] theo khung
    i = 0
    while i < so:
        if co[i]:
            j = i
            while j < so and co[j]:
                j += 1
            khuc.append([i, j])
            i = j
        else:
            i += 1
    gop = []
    for k in khuc:
        if gop and (k[0] - gop[-1][1]) * KHUNG < NGHI_CAU:
            gop[-1][1] = k[1]
        else:
            gop.append(k)
    ket = [(a * KHUNG, b * KHUNG) for a, b in gop if (b - a) * KHUNG >= NGAN_NHAT]
    # đọc sai: khoảng im ≥ IM_DOC_LAI trước 1 khúc → bỏ khúc ngay trước đó
    sach = []
    for k in ket:
        if sach and k[0] - sach[-1][1] >= IM_DOC_LAI:
            sach.pop()
        sach.append(k)
    return sach


def lay_cau(files):
    cau = []
    for f in files:
        x = doc_am(f)
        for a, b in tim_khuc(x):
            a2, b2 = max(0, int((a - DEM_TRUOC) * SR)), min(len(x), int((b + DEM_SAU) * SR))
            cau.append((os.path.basename(f), a, x[a2:b2].copy()))
    return cau


def chinh(y: np.ndarray) -> np.ndarray:
    n = int(SR * KHUNG)
    fr = y[: (len(y) // n) * n].reshape(-1, n)
    rms = np.sqrt((fr ** 2).mean(axis=1))
    giong = rms[rms > rms.max() * 0.25] if len(rms) else np.array([1e-3])
    db = 20 * np.log10(np.sqrt((giong ** 2).mean()) + 1e-9)
    gain = 10 ** ((RMS_DICH - db) / 20)
    dinh = np.abs(y).max() + 1e-9
    gain = min(gain, 0.89 / dinh)  # đỉnh ≤ -1 dBFS
    y = y * gain
    m = int(0.01 * SR)
    if len(y) > 2 * m:
        y[:m] *= np.linspace(0, 1, m)
        y[-m:] *= np.linspace(1, 0, m)
    return y


def ghep(ds):
    phan, vt, t = [np.zeros(int(0.1 * SR), np.float32)], [], 0.1
    for y in ds:
        y = chinh(y)
        vt.append((round(t, 3), round(len(y) / SR, 3)))
        phan += [y.astype(np.float32), np.zeros(int(CACH * SR), np.float32)]
        t += len(y) / SR + int(CACH * SR) / SR
    return np.concatenate(phan), vt


def ghi_ogg(y: np.ndarray, duong: str):
    tam = duong + ".wav"
    wavfile.write(tam, SR, (np.clip(y, -1, 1) * 32767).astype(np.int16))
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tam, "-c:a", "libvorbis", "-q:a", "6", duong], check=True)
    os.remove(tam)


def kiem(ten_phan, chu_list, cau, bc):
    bc.append(f"== {ten_phan}: cần {len(chu_list)} câu, nhận ra {len(cau)} câu ==")
    nghi = []
    for i in range(max(len(chu_list), len(cau))):
        chu = chu_list[i] if i < len(chu_list) else "(thừa)"
        if i < len(cau):
            f, a, y = cau[i]
            dai = len(y) / SR
            so_tieng = max(1, len(chu.split()))
            tl = dai / so_tieng
            dau = "  ⚠" if (tl < 0.12 or tl > 0.75) else ""
            if dau:
                nghi.append(i + 1)
            bc.append(f"{i + 1:3}. {dai:5.2f}s  [{f} @{a:6.1f}s]  {chu}{dau}")
        else:
            bc.append(f"{i + 1:3}.  THIẾU  {chu}")
    return len(cau) == len(chu_list), nghi


def main():
    vao, ra = sys.argv[1], sys.argv[2]
    os.makedirs(ra, exist_ok=True)
    tat_ca = sorted(f for f in glob.glob(os.path.join(vao, "*")) if f.lower().endswith(DUOI))
    f_cau = [f for f in tat_ca if os.path.basename(f).lower().startswith("cau")]
    f_pho = [f for f in tat_ca if os.path.basename(f).lower().startswith("pho")]
    bc = [f"File 1: {[os.path.basename(f) for f in f_cau]}", f"File 2: {[os.path.basename(f) for f in f_pho]}", ""]
    pho = D.danh_sach_pho()
    doan_cau = doan_pho = None
    trang_thai = []
    if f_cau:
        cau = lay_cau(f_cau)
        dung, nghi = kiem("File 1 (cau)", [c[1] for c in D.CAU], cau, bc)
        if dung:
            y, vt = ghep([c[2] for c in cau])
            ghi_ogg(y, os.path.join(ra, "GiongCau.ogg"))
            doan_cau = {D.CAU[i][0]: vt[i] for i in range(len(vt))}
            trang_thai.append(f"File 1 {len(vt)} câu, dài {len(y) / SR:.1f}s")
        bc.append(f"→ {'ĐẠT' if dung else 'CHƯA ĐẠT (số câu không khớp)'}; câu nghi lệch: {nghi or 'không'}\n")
    if f_pho:
        cau = lay_cau(f_pho)
        dung, nghi = kiem("File 2 (pho)", [c for c, _ in pho], cau, bc)
        if dung:
            y, vt = ghep([c[2] for c in cau])
            ghi_ogg(y, os.path.join(ra, "GiongPho.ogg"))
            doan_pho = vt
            trang_thai.append(f"File 2 {len(vt)} câu, dài {len(y) / SR:.1f}s")
        bc.append(f"→ {'ĐẠT' if dung else 'CHƯA ĐẠT (số câu không khớp)'}; câu nghi lệch: {nghi or 'không'}\n")
    with open(os.path.join(ra, "GiongDocDoan.luau"), "w", encoding="utf-8") as f:
        f.write(sinh_luau(doan_cau, doan_pho, "; ".join(trang_thai) or "chưa có giọng thu"))
    with open(os.path.join(ra, "bao_cao.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(bc) + "\n")
    print("\n".join(bc))


if __name__ == "__main__":
    main()
