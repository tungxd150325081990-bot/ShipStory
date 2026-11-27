# -*- coding: utf-8 -*-
"""Phần dùng chung: sinh module Luau Shared/GiongDocDoan từ danh_sach.py (+ vị trí từng câu trong các file âm thanh)."""
import danh_sach as D


def _luau_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def sinh_luau(doan_cau=None, doan_re=None, ghi_chu="chưa có giọng"):
    """doan_cau: {mã: (bắt đầu, dài)}; doan_re: {hướng: [(bắt đầu, dài)] theo thứ tự danh_sach_pho()}."""
    pho = D.danh_sach_pho()
    L = [
        "--!strict",
        "-- GiongDocDoan (ModuleScript, ReplicatedStorage/Shared) — TỰ SINH, KHÔNG SỬA TAY",
        "-- Sinh bởi CongCu/GiongDoc/tao_giong_may.py từ danh_sach.py. Vị trí từng câu trong các file giọng chỉ đường",
        "-- (mã file ở Shared/MaTaiNguyen.GIONG_DOC). Mỗi câu = { bắt đầu (giây), dài (giây) }; {0, 0} = chưa có.",
        "-- Trạng thái: " + ghi_chu,
        "",
        "local M = {}",
        "",
        "-- File \"cau\": các mẩu câu",
        "M.CAU = {",
    ]
    for ma, chu, _ in D.CAU:
        bd, dai = (doan_cau or {}).get(ma, (0, 0))
        L.append(f"\t[{_luau_str(ma)}] = {{ {bd:.3f}, {dai:.3f} }}, -- {chu}")
    L += ["} :: { [string]: { number } }", "",
          "-- File theo hướng (\"re_trai\"…): câu liền \"<Hướng> vào <tên phố>.\", theo số thứ tự tên phố", "M.RE = {"]
    for ma_hd, hd in D.HUONG:
        L.append(f"\t{ma_hd} = {{")
        ds = (doan_re or {}).get(ma_hd)
        for i, (chu, _) in enumerate(pho):
            bd, dai = ds[i] if ds else (0, 0)
            L.append(f"\t\t{{ {bd:.3f}, {dai:.3f} }}, -- {i + 1}. {D.MAU_RE.format(D._hoa(hd), chu)}")
        L.append("\t},")
    L += ["} :: { [string]: { { number } } }", "",
          "-- Tên đường trong bản đồ (Shared/BanDoKhu1.ten) → số thứ tự tên phố. Không có = không đọc tên.", "M.TEN_PHO = {"]
    for i, (_, ten_list) in enumerate(pho):
        for ten in ten_list:
            L.append(f"\t[{_luau_str(ten)}] = {i + 1},")
    L += ["} :: { [string]: number }", "", "return M"]
    return "\n".join(L) + "\n"
