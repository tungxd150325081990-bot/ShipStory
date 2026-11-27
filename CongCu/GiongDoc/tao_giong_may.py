# -*- coding: utf-8 -*-
"""Tạo giọng chỉ đường bằng máy (không cần thu âm) — bước 3.5, #89.
Giọng: Piper "vi_VN-vais1000-medium" (giọng nữ miền Bắc; dữ liệu VAIS-1000, giấy phép CC BY 4.0 → ghi công trong Credits).
Mẫu giọng lấy từ bản sao trên GitHub của sherpa-onnx (k2-fsa/sherpa-onnx, release "tts-models").

Giọng máy đọc lẻ 1 mẩu ngắn ("rẽ trái") thì kém rõ, nên mỗi mẩu được đọc TRONG CẢ CÂU MỒI (danh_sach.py) rồi cắt ra
đúng chỗ các chữ cần lấy (theo vị trí từng âm giọng máy trả về) → chỉnh âm lượng đều → ghép thành GiongCau.ogg + GiongPho.ogg, sinh Shared/GiongDocDoan.
Có máy nghe tiếng Việt (zipformer-vi, asr.py) thì nghe lại từng mẩu, chấm điểm giống chữ (bao_cao.txt).
Chạy: python tao_giong_may.py <thư mục mẫu giọng> <thư mục ra> [asr.py]"""
import os, sys, wave, io, re, unicodedata
import numpy as np
from piper import PiperVoice, SynthesisConfig
import danh_sach as D
from chung import sinh_luau
import cat_giong as C

CFG = SynthesisConfig(length_scale=1.0, noise_scale=0.4, noise_w_scale=0.6)  # đo thử 27/11: rõ nhất


def _doi_44k(x: np.ndarray, sr: int) -> np.ndarray:
    t_cu = np.arange(len(x)) / sr
    t_moi = np.arange(int(len(x) * C.SR / sr)) / C.SR
    return np.interp(t_moi, t_cu, x).astype(np.float32)


def doc_cat(giong, moi: str, lay: str) -> np.ndarray:
    """Đọc cả câu mồi, rồi cắt đúng các chữ của `lay` theo vị trí từng âm (alignment) giọng máy trả về.
    `lay` bắt đầu bằng ", " → lấy cả chỗ ngắt dấu phẩy phía trước; kết thúc bằng "." / "," → lấy cả chỗ ngắt phía sau."""
    am, tu = [], []  # tu: [đầu, cuối, ngắt trước (mẫu), ngắt sau (mẫu)] theo từng chữ
    vt, sr = 0, 22050
    dang = None
    ngat_cho = 0
    for ch in giong.synthesize(moi, syn_config=CFG, include_alignments=True):
        sr = ch.sample_rate
        am.append(ch.audio_int16_array.astype(np.float32) / 32768)
        for a in ch.phoneme_alignments or []:
            n = int(a.num_samples)
            if a.phoneme in (" ", "^", "$", "_"):
                if dang is not None:
                    tu.append(dang)
                    dang = None
            elif a.phoneme in (",", ".", "!", "?", ";", ":"):
                if dang is not None:
                    dang[3] += n
                elif tu:
                    tu[-1][3] += n
                ngat_cho = n
            else:
                if dang is None:
                    dang = [vt, vt + n, ngat_cho, 0]
                    ngat_cho = 0
                else:
                    dang[1] = vt + n
            vt += n
    if dang is not None:
        tu.append(dang)
    x = np.concatenate(am)
    chu_moi = re.findall(r"\w+", moi)
    chu_lay = re.findall(r"\w+", lay)
    if len(tu) != len(chu_moi):
        raise ValueError(f"'{moi}': giọng máy chia {len(tu)} chữ, câu có {len(chu_moi)} chữ")
    k = next(i for i in range(len(chu_moi)) if [c.lower() for c in chu_moi[i:i + len(chu_lay)]] == [c.lower() for c in chu_lay])
    w0, w1 = tu[k], tu[k + len(chu_lay) - 1]
    dau = w0[0] - (w0[2] if lay.lstrip().startswith(",") or lay.startswith(",") else 0) - int(0.02 * sr)
    cuoi = w1[1] + (w1[3] if lay.rstrip()[-1:] in ".,!?" else 0) + int(0.06 * sr)
    return _doi_44k(x[max(0, dau): min(len(x), cuoi)], sr)


def chuan(s: str) -> list:
    """Chuẩn hóa để so chữ máy nghe được: thường, bỏ dấu câu, gộp các âm giọng Hà Nội đọc giống nhau."""
    s = unicodedata.normalize("NFC", s.lower())
    s = re.sub(r"[^\w\s]", " ", s)
    ra = []
    for t in s.split():
        t = re.sub(r"^tr", "ch", t)
        t = re.sub(r"^(gi|r)", "d", t)
        t = re.sub(r"^s", "x", t)
        ra.append(t)
    return ra


def diem(a: list, b: list) -> float:
    m, n = len(a), len(b)
    d = [[0] * (n + 1) for _ in range(m + 1)]
    for i in range(m + 1):
        d[i][0] = i
    for j in range(n + 1):
        d[0][j] = j
    for i in range(1, m + 1):
        for j in range(1, n + 1):
            d[i][j] = min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + (a[i - 1] != b[j - 1]))
    return 1 - d[m][n] / max(1, m)


def main():
    mau, ra = sys.argv[1], sys.argv[2]
    nghe = None
    if len(sys.argv) > 3:
        sys.path.insert(0, os.path.dirname(sys.argv[3]))
        import asr  # type: ignore
        nghe = asr.nghe
    os.makedirs(ra, exist_ok=True)
    onnx = [f for f in os.listdir(mau) if f.endswith(".onnx")][0]
    giong = PiperVoice.load(os.path.join(mau, onnx), include_alignments=True)
    pho = D.danh_sach_pho()
    phan = {"cau": [(chu, moi, lay) for _, chu, (moi, lay) in D.CAU]}
    for ma_hd, hd in D.HUONG:
        phan[ma_hd] = [(c, c, c) for c in (D.MAU_RE.format(D._hoa(hd), chu) for chu, _ in pho)]
    bc, vi_tri, tong_diem = [], {}, []
    from scipy.io import wavfile
    for ten, ds in phan.items():
        clip = [doc_cat(giong, moi, lay) for _, moi, lay in ds]
        tong, vt = C.ghep(clip)
        C.ghi_ogg(tong, os.path.join(ra, "Giong_" + ten + ".ogg"))
        vi_tri[ten] = vt
        bc.append(f"== {ten}: {len(vt)} câu, dài {len(tong) / C.SR:.1f}s ==")
        for i, (chu, _, _) in enumerate(ds):
            dong = f"{i + 1:3}. {vt[i][1]:4.2f}s  {chu}"
            if nghe and (ten == "cau" or i % 7 == 0):  # nghe lại cả file câu + 1/7 số câu tên phố cho nhanh
                tam = os.path.join(ra, "_tam.wav")
                wavfile.write(tam, C.SR, (np.clip(clip[i], -1, 1) * 32767).astype(np.int16))
                nghe_duoc = nghe(tam).lower()
                os.remove(tam)
                dd = diem(chuan(chu), chuan(nghe_duoc))
                tong_diem.append(dd)
                dong += f"  → máy nghe: {nghe_duoc}  [{dd:.0%}]" + ("  ⚠" if dd < 0.75 else "")
            bc.append(dong)
    if tong_diem:
        bc.insert(0, f"Điểm nghe trung bình {np.mean(tong_diem):.0%} ({len(tong_diem)} câu nghe lại)\n")
    doan_cau = {D.CAU[i][0]: vi_tri["cau"][i] for i in range(len(D.CAU))}
    doan_re = {ma: vi_tri[ma] for ma, _ in D.HUONG}
    with open(os.path.join(ra, "GiongDocDoan.luau"), "w", encoding="utf-8") as f:
        f.write(sinh_luau(doan_cau, doan_re, "giọng máy Piper vi_VN-vais1000-medium (CC BY 4.0), bản 2 (#90)"))
    with open(os.path.join(ra, "bao_cao.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(bc) + "\n")
    print("\n".join(bc[:3]))


if __name__ == "__main__":
    main()
