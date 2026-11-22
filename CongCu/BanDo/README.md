# Công cụ dựng bản đồ Khu 1 (ShipStory)

Bộ script Python sinh hình học đường / vỉa hè / bó vỉa / nền lót / nhà / biển số cho Khu 1,
xuất ra các ModuleScript Luau để `DungKhu1` dựng trong Studio.

**Không chỉnh tay mặt đường trong Studio** — mỗi lần dựng lại sẽ sinh mới từ các script này.
Lỗi mặt đường phải sửa trong script rồi xuất lại.

## Cách dùng lại trong phiên Claude mới
1. Chép cả thư mục này vào `/home/claude/map` của phiên (đường dẫn trong script là tuyệt đối).
2. Cần Python 3 + numpy, scipy, matplotlib, Pillow.
3. Chạy `python3 xuat_duong.py` → ghi `/mnt/user-data/outputs/HinhDuongKhu1.luau`.
4. Đưa file đó vào `ShipStory/ServerModules/HinhDuongKhu1.luau` (Studio phải ở chế độ Edit, không Play),
   đợi Script Sync, rồi trong Studio chạy `require(DungKhu1:Clone())` → `Dung()`, `DungNha()`, `DungDiem()`.

## Các file chính
| File | Vai trò |
|---|---|
| `khu1.osm` | Bản đồ OSM gốc của khu vực (dữ liệu đầu vào) |
| `load.py`, `draw.py`, `graph.py` | Đọc OSM, dựng đồ thị đường (nút, đoạn, bề rộng, vỉa hè), nối đầu cụt |
| `duong.py` | Hình học mặt đường: gộp đoạn qua nút bậc 2, làm thẳng khúc sát nút (dây cung ≤ 40 stud), bo cong chỗ gãy ≥ 10°, góc ngã giao (`tron` bo tròn / `loi` / `vat` / `thang` / `lom`), vỉa hè chắn đầu cụt, dốc ngõ |
| `xuat_duong.py` | Cắt vỉa hè đè đường, lọc mảnh vụn, vá khe, hạ đất dưới đường, tấm nền lót + lót nhựa thấp, nới mảnh, gọi `hau_ky.py`, xuất Luau |
| `hau_ky.py` | Hậu kỳ trên ảnh raster 0,25 stud: lấp khe miệng ngõ / đảo bằng vỉa hè, bỏ mảnh vụn giữa đường, thêm bó vỉa chỗ vỉa hè chạm thẳng đường |
| `ho_le.json`, `ho_vong.json` | Các điểm lún đất đo trực tiếp trong Studio (được lót thêm nền) |
| `bien.py`, `nha.py`, `ho.py`, `export.py` | Nhà, biển số / biển tên phố, hồ |
| `kiemtra/` | Công cụ kiểm tra: `kiemtra.py` (thống kê lỗi toàn map), `ve.py` / `luoi.py` (vẽ ảnh kiểm tra một vùng), `doan.py` / `nut.py` (tra đoạn đường / nút gần một toạ độ) |

## Mã lớp mảnh (lop)
1–3 lòng đường (nhựa) · 4–5 ngõ (bê tông) · 6 vỉa hè · 7 bó vỉa · 8 nền lót · 9 nền lót đá (gần hồ) · 10 lót nhựa thấp (3,52, nằm dưới lòng đường)

## Độ cao (stud)
nền 4 · đất hạ 2 · đường 3,55 · vỉa hè 4,05 · bó vỉa 4,07 · ngõ 4,08 · nền lót 4,02 · lót nhựa 3,52 · mặt nước 0
