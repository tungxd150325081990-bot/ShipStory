# -*- coding: utf-8 -*-
"""Tạo giọng Đài Giao thông Phố + tiếng rao (bước 5.7) bằng giọng máy Piper vi_VN-vais1000-medium (như #89).
Đài: nhạc hiệu 4 nốt (tự tổng hợp) + câu mở đầu / kết / trời mưa / giờ cao điểm + phần trước / sau tên phố của 7 loại sự cố
     + tên phố (cùng thứ tự Shared/GiongDocDoan.TEN_PHO) cắt ra từ câu mồi. Rao: 7 câu đọc chậm.
Ra: Giong_dai.ogg, Giong_rao.ogg, vi_tri.json (vị trí từng mẩu → chép vào Shared/AmThanhChung).
Chạy: python tao_dai_rao.py <thư mục mẫu giọng> <thư mục ra>
Mẫu giọng: k2-fsa/sherpa-onnx release "tts-models" → vits-piper-vi_VN-vais1000-medium (CC BY 4.0, ghi công trong Credits)."""
import os, sys, json
import numpy as np
GD = os.path.dirname(os.path.abspath(__file__)); MAU = sys.argv[1]; RA = sys.argv[2]
sys.path.insert(0, GD)
from piper import PiperVoice, SynthesisConfig
import danh_sach as D
import cat_giong as C
import tao_giong_may as T

os.makedirs(RA, exist_ok=True)
giong = PiperVoice.load(os.path.join(MAU, "vi_VN-vais1000-medium.onnx"), include_alignments=True)

def doc(cau, cfg=None):
    am, sr = [], 22050
    for ch in giong.synthesize(cau, syn_config=cfg or T.CFG):
        sr = ch.sample_rate
        am.append(ch.audio_int16_array.astype(np.float32) / 32768)
    return T._doi_44k(np.concatenate(am), sr)

# ---- câu cố định (khớp Shared/CauThoai.DAI) ----
CO_DINH = [
    ("MoDau1", "Đài Giao thông Phố xin chào các bạn shipper, và cả các bạn đang lạc trong ngõ!"),
    ("MoDau2", "Đài Giao thông Phố đây! Tin đường nóng hổi, nóng hơn cả nồi phở lúc sáu giờ sáng."),
    ("TroiMua1", "Trời đang mưa, mặt đường trơn. Các bạn shipper đi chậm, và nhớ mặc áo mưa đúng chiều."),
    ("GioCaoDiem1", "Đã vào giờ cao điểm, các ngã tư lớn đông như hội. Lúc này ngõ nhỏ chính là bạn thân của shipper."),
    ("KetThuc1", "Chúc các bạn chạy đơn thuận lợi, khách nào cũng ở tầng một!"),
    ("KetThuc2", "Hết bản tin. Ai đang nghe mà vẫn đứng yên ở đèn xanh thì mời đi tiếp ạ!"),
]
SU_CO = {
    "OtoChetMay": "Có ô tô chết máy chắn làn trên %s, đường tắc, nên đi vòng.",
    "BaGac": "Xe ba gác đổ hàng ra đường trên %s, đang tắc, đi chậm nhé.",
    "ThungLop": "Có xe thủng lốp đang sửa bên lề %s, chú ý.",
    "DaoDuong": "Đào đường, cấm đi %s. Mời đi đường khác.",
    "CayDo": "Cây đổ chắn ngang %s, cấm đi. Mời đi đường khác.",
    "Ngap": "Mưa to, đường ngập ở %s. Đi chậm, cẩn thận.",
    "ChoHop": "Chợ họp %s, đường tắc, nên đi vòng.",
}
MAU_PHO = "Hàng Bạc"
clip, ten_clip = [], []
# nhạc hiệu 3 nốt kiểu đài phát thanh (tự tổng hợp, không cần tài nguyên ngoài)
def not_nhac(f, dai):
    t = np.arange(int(dai * C.SR)) / C.SR
    y = (np.sin(2*np.pi*f*t) + 0.35*np.sin(2*np.pi*2*f*t) + 0.12*np.sin(2*np.pi*3*f*t)) * np.exp(-t*3.2)
    return (y * np.minimum(1, t/0.008)).astype(np.float32)
nh = np.zeros(int(1.6 * C.SR), np.float32)
for i, (f, bd) in enumerate([(523.25, 0.0), (659.25, 0.22), (783.99, 0.44), (1046.5, 0.70)]):
    n = not_nhac(f, 1.6 - bd); a = int(bd * C.SR); nh[a:a+len(n)] += n[:len(nh)-a] * (0.8 if i < 3 else 1)
clip.append(nh); ten_clip.append("NhacHieu")
for ma, cau in CO_DINH:
    clip.append(doc(cau)); ten_clip.append(ma)
for loai, mau in SU_CO.items():
    truoc, sau = mau.split("%s")
    cau = mau % MAU_PHO
    clip.append(T.doc_cat(giong, cau, truoc.strip())); ten_clip.append(loai + "_Truoc")
    clip.append(T.doc_cat(giong, cau, sau.strip(" "))); ten_clip.append(loai + "_Sau")

# ---- tên phố: cùng thứ tự Shared/GiongDocDoan (danh_sach_pho) để dùng lại bảng TEN_PHO ----
def ten_doc(c):
    for dau in ("vào ", "theo "):
        if c.startswith(dau):
            return c[len(dau):]
    return c
pho = D.danh_sach_pho()
for i, (c, _) in enumerate(pho):
    t = ten_doc(c)
    moi = "Có ô tô chết máy chắn làn trên " + t + ", đường tắc, nên đi vòng."
    try:
        clip.append(T.doc_cat(giong, moi, t))
    except Exception as e:
        print("lỗi tên phố", t, e); clip.append(doc(t))
    ten_clip.append("Pho%d" % (i + 1))

tong, vt = C.ghep(clip)
C.ghi_ogg(tong, os.path.join(RA, "Giong_dai.ogg"))
print("dai: %d mẩu, %.1fs" % (len(vt), len(tong) / C.SR))

# ---- tiếng rao: đọc chậm hơn, nhấn hơn ----
RAO = [
    "Bánh mì nóng giòn đây! Bánh mì đây!",
    "Xôi nóng đây! Xôi xéo, xôi lạc đây!",
    "Ai đồng nát sắt vụn bán không?",
    "Bánh bao nóng đây! Bánh bao nhân thịt đây!",
    "Ai chổi lông gà, chổi quét nhà không?",
    "Bỏng ngô đây! Bỏng ngô nóng giòn đây!",
    "Hoa quả tươi đây! Cam, xoài, ổi đây!",
]
cfg_rao = SynthesisConfig(length_scale=1.5, noise_scale=0.62, noise_w_scale=0.8)
clip_rao = [doc(c, cfg_rao) for c in RAO]
tong_r, vt_r = C.ghep(clip_rao)
C.ghi_ogg(tong_r, os.path.join(RA, "Giong_rao.ogg"))
print("rao: %d câu, %.1fs" % (len(vt_r), len(tong_r) / C.SR))
json.dump({"dai": dict(zip(ten_clip, vt)), "rao": vt_r, "rao_chu": RAO, "so_pho": len(pho)},
          open(os.path.join(RA, "vi_tri.json"), "w", encoding="utf-8"), ensure_ascii=False)
