# LƯU Ý KỸ THUẬT & CÔNG CỤ ROBLOX — BẢN 2 (cập nhật 20/11/2026)

> Bản này thay cho file gốc "LƯU Ý QUAN TRỌNG ROBLOX.docx" và gộp phần sửa lỗi của bảng "WEDPLUGIN ROBLOX.xlsx". File xlsx là file tải lên nên Claude không sửa trực tiếp được; bản đúng nằm ở mục 4 dưới đây.
>
> **Cập nhật 20/11:**
> - Mục 2 viết lại: công cụ AI làm mô hình đã kiểm chứng năm 2026 và quy trình làm xe / món hàng.
> - Thêm mục 5b: **ngân sách hiệu năng bắt buộc** khi làm mô hình, để không giật lag trên điện thoại.

---

## 1. Kết nối AI với Roblox Studio qua MCP (✅ đã kiểm chứng)
- Roblox Studio có **MCP server tích hợp sẵn**, không cần cài thêm.
- **Cách bật:**
  1. Mở **Assistant**, bấm **…** rồi chọn **Manage MCP Servers**.
  2. Bật **Enable Studio as MCP server**.
  3. Ở mục Quick connect, chọn client (Claude Desktop / Claude Code / Cursor).
  4. Khởi động lại client.
- **Lợi ích:** AI đọc được cây Explorer, đọc / sửa script, chạy Luau, bấm Play/Stop để thử, chụp màn hình. Không phải copy-paste thủ công vào Command Bar.
- Texture Generator cũng gọi được qua MCP (mục 2).
- **Lưu ý an toàn:** luôn xem lại thay đổi AI làm trước khi Publish. Giữ bản sao lưu bằng Script Sync + GitHub (mục 6).

## 2. ✅ Công cụ làm xe & món hàng (kiểm tra ngày 20/11/2026)

### 2.0. ✅ CÁCH LÀM ĐÃ CHỐT (20/11/2026)

Làm tất cả trong **app Claude Desktop**. Anh và e chia việc như sau:

| Loại đồ | Ai làm | Cách làm |
| --- | --- | --- |
| **Món hàng thường** (cốc, hộp, túi, thùng… là phần lớn trong 100 món) | **E** | Dựng bằng Part ngay trong Studio. Nhẹ nhất, không cần Tripo hay Blender |
| **Xe, con vật, đồ cần đẹp** (40 xe, gà, cá, cây quất…) | **Anh** tạo hình bằng Tripo → **e** sửa trong Blender | E giảm tam giác, tách bánh xe rồi đẩy lên Studio (Roblox Blender plugin) |
| **Icon, tem xe, biển hiệu** | **E** | Vẽ, không dùng logo thật |
| **Code** | **E** | Viết code qua Studio MCP, **Script Sync** tự lưu ra file trên máy, GitHub sao lưu (đổi 20/11, #50) |
| **Kiểm tra cuối** | **Anh** | Test trên giả lập điện thoại → bấm Publish |

Quy tắc: code đồng bộ 2 chiều bằng **Script Sync** (có sẵn trong Studio). Cuối mỗi buổi Commit + Push bằng GitHub Desktop. *(Thay cho Rojo theo quyết định #50.)*

### 2.1. AI có sẵn trong Roblox Studio (miễn phí, nên dùng đầu tiên)
| Công cụ | Làm được gì | Dùng cho ShipStory |
| --- | --- | --- |
| **Assistant – Mesh Generation** (lệnh `/generate`, dựa trên Roblox Cube) | Gõ mô tả bằng chữ là tạo ra mô hình 3D có sẵn màu, đặt thẳng vào scene | Làm nhanh **mô hình nháp** cho món hàng, đồ trang trí phố, đồ trong quán |
| **Texture Generator** (Model tab → Texture, lệnh `/generate_texture`, hoặc gọi qua MCP) | Tô màu / texture cho mesh có sẵn theo câu mô tả | Đổi màu nhanh cho 25 mô hình hàng dùng chung, các bộ sơn xe |
| **Material Generator** | Tạo vật liệu (gạch, gỗ, kim loại gỉ…) | Vỉa hè, tường nhà ống, mặt đường |
| **Avatar Auto Setup** | Tự gắn khung xương cho nhân vật | Giao diện nhân vật (nếu làm dạng avatar) |
| **CubePart** *(sắp có)* | Tạo mô hình **theo từng bộ phận** | Rất hợp làm xe (thân, bánh, đèn tách rời), chờ ra mắt rồi thử |

⚠️ Mô hình và texture do AI trong Studio tạo ra **chỉ nên dùng làm bản nháp**. Đồ quan trọng như xe và nhân vật vẫn cần chỉnh lại.

### 2.2. AI tạo mô hình 3D bên ngoài (để làm xe, con vật)
| Công cụ | Mạnh nhất ở | Giá tham khảo (thay đổi thường xuyên) |
| --- | --- | --- |
| **Tripo AI** | Nhanh, lưới gọn, có **chế độ low-poly tự động** và tự gắn xương → **hợp nhất cho đồ game điện thoại** | Có bản miễn phí; gói trả phí từ khoảng 12–20 USD/tháng |
| **Meshy** | Texture đẹp, chỉnh được số tam giác, có chế độ low-poly | Có bản miễn phí; khoảng 20 USD/tháng |
| **Rodin (Hyper3D)** | Chất lượng chi tiết cao nhất (cho mô hình quảng cáo, xe "Kịch Trần") | Khoảng 99 USD/tháng, đắt |
| **Hunyuan3D / TRELLIS** | Miễn phí, tự chạy trên máy | Miễn phí (cần máy mạnh) |

⚠️ **Trước khi dùng:**
- Đọc **điều khoản thương mại** của từng dịch vụ (nhiều gói miễn phí không cho dùng để kiếm tiền).
- **Không gõ tên hãng thật** vào câu mô tả (ví dụ không ghi "Honda Dream"). Chỉ mô tả kiểu dáng chung, ví dụ "xe máy số cổ điển".
- Kiểm tra mô hình xuất ra **không có logo**.

### 2.3. Phần mềm chỉnh sửa (bắt buộc)
| Phần mềm | Giá | Dùng để |
| --- | --- | --- |
| **Blender** | Miễn phí | **Bước không thể bỏ qua:** giảm tam giác, tách bánh xe khỏi thân, sửa UV, đặt tâm xoay, ghép khối, xuất FBX/OBJ |
| **Blockbench** | Miễn phí | Làm nhanh đồ low-poly kiểu khối vuông dễ thương (cốc trà đá, hộp cơm, ghế nhựa) |
| **Krita / GIMP** | Miễn phí | Vẽ tem xe, biển hiệu, icon món hàng |
| **ArmorPaint / Substance 3D Painter** | Miễn phí / trả phí | Vẽ texture trực tiếp lên xe |
| **Figma** | Miễn phí | Thiết kế UI điện thoại, thẻ đơn, cửa hàng |

### 2.4. Quy trình đề xuất cho từng loại đồ
| Loại | Quy trình |
| --- | --- |
| **25 mô hình hàng dùng chung** (hộp, túi, cốc, thùng…) | Studio `/generate` hoặc Blockbench → Blender giảm còn **≤ 500 tam giác** → Texture Generator đổi màu theo từng món |
| **7 món đặc biệt** (gà trống, cây quất, bể cá, mèo…) | Tripo (có thể tự gắn xương) → Blender giảm tam giác → Animation Editor làm hoạt ảnh đơn giản |
| **35 xe tiền game + xe Robux** | Vẽ ảnh mẫu → Tripo / Meshy tạo 3D từ ảnh → **Blender: tách bánh xe, giảm còn ≤ 3.000 tam giác, texture 512 px** → nhập vào Studio làm MeshPart → gắn vào **khung vật lý chung của từng cấp** |
| **Giao diện nhân vật** | Áo, mũ, phụ kiện làm bằng Blender (có thể dùng Meshy / Tripo để tạo nháp) → Avatar Auto Setup / Accessory Fitting trong Studio |
| **Tem, biển hiệu, icon** | Krita / GIMP hoặc AI vẽ ảnh → **xóa hết chữ hay logo thương hiệu thật** → Decal |

## 3. Nguồn tài nguyên & giấy phép
| Hạng mục | Nguồn | Định dạng | ⚠️ Giấy phép cần kiểm tra |
| --- | --- | --- | --- |
| Nhà ống, cột điện, xe máy kiểu Việt Nam | Sketchfab | .glb (< 15k tam giác) | Mỗi mẫu có giấy phép riêng. **CC-BY phải ghi công**. **NC không dùng cho game có kiếm tiền**. **Editorial không dùng được**. Xe mang thương hiệu thật thì không dùng |
| Cây, đèn đường, vật nhẹ low-poly | Poly Pizza / Kenney.nl | .glb / .fbx | Kenney: CC0 (dùng tự do). Poly Pizza: xem từng mẫu |
| Vân đường nhựa, gạch vỉa hè, tường cũ | Poly Haven / AmbientCG | .png / .jpg → SurfaceAppearance | CC0 |
| Mặt tiền, cửa sổ, biển hiệu | Textures.com | ảnh → Decal | Xem điều khoản. **Xóa chữ / logo thương hiệu thật** trên ảnh |
| Trạm xăng, nhà văn phòng, phương tiện | TurboSquid / CGTrader | .fbx | Giấy phép từng mẫu. Tránh mẫu mang thương hiệu |
| Biểu tượng (xăng, ví, túi giữ nhiệt…) | Flaticon / Icons8 | .png nền trong | Nhiều icon miễn phí **bắt buộc ghi công** |
| Khói, mưa, tia lửa, ngôi sao | Kenney Particle Pack | .png → ParticleEmitter | CC0 |
| Âm thanh (pô xe, còi, chuông đơn, tiền, mưa) | Pixabay Sound Effects / Freesound | .mp3 / .ogg | Freesound: mỗi file một giấy phép (CC0 / CC-BY / CC-BY-NC) |
| Mô hình / ảnh do AI tạo | Roblox Assistant, Tripo, Meshy, AI vẽ ảnh | .fbx / .glb / .png | Kiểm tra **điều khoản thương mại** của từng dịch vụ. Không tạo đồ giống thương hiệu, nhân vật có bản quyền |
| Gói đường modular, UI cửa hàng | BuiltByBit / Itch.io | .rbxm | ⚠️ **Quét backdoor** trước khi dùng (mục 7) |

→ Giữ một **bảng theo dõi Nguồn / Giấy phép / Ghi công** cho mọi tài nguyên tải về **và mọi tài nguyên do AI tạo**.

## 4. Plugin & công cụ (bản sửa của "WEDPLUGIN ROBLOX.xlsx")
| STT | Tên | Tác dụng | Ghi chú |
| --- | --- | --- | --- |
| 1 | Archimedes (Two / Three) | Uốn cong đường, cầu (cầu Thê Húc) | |
| 2 | Building Tools by F3X | Di chuyển, xoay, thu phóng, sao chép trực quan | |
| 3 | Brushtool 2.1 | "Quét cọ" rải cây, cột điện, ghế đá | |
| 4 | Moon Animator 2 / Animation Editor mặc định | Tạo động tác (dắt xe, bưng hàng, vẫy tay) | Kiểm tra giá hiện tại của Moon Animator |
| 5 | AutoScale Lite | Căn tỉ lệ UI cho PC & điện thoại | |
| 6 | **Script Sync** (có sẵn trong Studio) + **GitHub Desktop** | Đồng bộ code 2 chiều ra file trên máy, sao lưu lên GitHub private | **Dùng ngay từ Giai đoạn 0** (thay Rojo / Argon, #50) |
| 7 | Roblox Studio MCP (tích hợp sẵn) | Kết nối AI với Studio | Xem mục 1 |
| 8 | Playtest nhỏ (Friends Only, 3–5 người) | Tìm lỗi kẹt xe, biển chỉ dẫn khó nhìn, giá chưa hợp lý | Làm ngay khi có vòng lặp chơi cơ bản |

*Lỗi đã sửa so với file xlsx: số thứ tự bị đứt sau mục 4; "WED" → "WEB"; "Kenny" → "Kenney". Các nguồn tài nguyên đã chuyển sang mục 3.*

## 5. Tối ưu để bản đồ chi tiết mà không lag trên điện thoại
1. **StreamingEnabled = true** (trong Workspace). **Bật từ Giai đoạn 0.**
   - ⚠️ Khi bật, vật thể ở xa **chưa có trên client**, nên mọi LocalScript phải dùng `WaitForChild` hoặc kiểm tra vật thể có tồn tại không.
   - Xe người chơi và các điểm giao nhận quan trọng đặt `ModelStreamingMode = Persistent`.
   - Nhóm NPC (đội CSGT) đặt `Atomic`.
2. **Lighting → Technology = ShadowMap** thay vì Future (nhẹ hơn đáng kể trên điện thoại).
3. **CastShadow = false** cho vật nhỏ (dây điện, biển nhỏ, cốc trà đá, cỏ).
4. Dùng **Texture / Decal thay cho chi tiết 3D** (song sắt cửa, gạch tường).
5. **CanCollide = false** cho chi tiết trên cao (dây điện, biển quảng cáo, mái, tán cây).
6. **Anchored = true** cho mọi vật tĩnh. **CollisionFidelity = Box** cho mesh trang trí. **RenderFidelity = Automatic**.
7. **Đèn ban đêm:** bóng đèn dùng vật liệu **Neon**. Chỉ đặt **ít PointLight / SpotLight thật**, ở ngã tư và quán.
8. Lấy cảm hứng không khí từ *Night Shippers* là được, **không sao chép** tài nguyên, giao diện hay tên của game đó.

## 5b. ✅ Ngân sách hiệu năng BẮT BUỘC khi làm mô hình (chốt 20/11)
*Đây là mức gợi ý khởi điểm. Phải đo lại trên điện thoại thật.*

| Hạng mục | Giới hạn |
| --- | --- |
| Mỗi xe đạp | **≤ 1.500 tam giác** |
| Mỗi xe máy / PKL | **≤ 3.000 tam giác**, **≤ 10 khối (part)**, va chạm dạng hộp đơn giản |
| Mỗi món hàng gắn sau xe | **≤ 500 tam giác**, dùng chung mô hình (cùng MeshId), chỉ đổi màu |
| Con vật (gà, cá, chim, mèo) | ≤ 1.500 tam giác, hoạt ảnh đơn giản, chỉ chạy khi ở gần |
| Texture | **512 px** cho xe; 256 px cho món hàng và đồ nhỏ |
| Đèn xe, LED | **Vật liệu Neon**, **không gắn PointLight / SpotLight** lên từng xe |
| Hiệu ứng hạt (bong bóng trân châu, kim tuyến, hoa giấy, khói pô…) | **Tối đa 1 bộ mỗi xe**, chỉ bật khi xe **cách dưới 60 m**; điện thoại yếu thì tự giảm số hạt |
| Xe NPC trang trí | Khoảng 25 xe trên điện thoại, mỗi xe ≤ 800 tam giác, tạo ở client, không va chạm |
| UI cửa hàng (100 món, 40 xe, 20+ giao diện) | Ghép icon vào ảnh lớn; cuộn tới đâu tải ảnh tới đó |
| **Toàn cảnh trên màn hình** | Khoảng **< 300.000 tam giác** |
| **Bộ nhớ phía người chơi** | Khoảng **< 1 GB** |
| **FPS** | **≥ 30** lúc đông nhất: 20 người, giờ cao điểm, ban đêm, trời mưa |

**Cách đo:**
- **MicroProfiler** (Ctrl+F6).
- **Developer Console** (F9 → Memory, Network).
- Device Emulator.
- **Bắt buộc test trên ít nhất 1 điện thoại Android tầm trung thật.**

**Vì sao nhiều xe, nhiều món hàng vẫn nhẹ:**
- 100 món hàng chỉ là bảng dữ liệu; hình ảnh dùng khoảng 25 mô hình chung.
- Mỗi server chỉ có khoảng 20 xe người chơi cùng lúc, và StreamingEnabled chỉ tải xe ở gần.
- Mỗi cấp xe dùng chung 1 khung vật lý và 1 script lái.

## 6. Sao lưu & quản lý mã nguồn
- Dùng **Script Sync + GitHub Desktop (kho private)** từ Giai đoạn 0. Cuối mỗi buổi: Commit → Push.
- Đưa code đã làm (Anh Mười, Anh Bảy, hiệu ứng điếu cày cũ) vào kho trước khi sửa. ⚠️ Hiệu ứng điếu cày / thuốc lào (khói, tiếng rít) **phải bỏ hoặc thay bằng trà đá**, vì đồ hút thuốc vi phạm nhãn Mild.
- Mô hình gốc (file .blend, .fbx) cũng lưu vào kho hoặc ổ đám mây, kèm bảng nguồn / giấy phép.

## 7. Bảo mật
- **Tài khoản:** không lưu mật khẩu hay mã dự phòng 2FA trong tài liệu dự án. File ROBLOXCODE.txt chứa thông tin đăng nhập **đã được xóa** ngày 18/11; chủ dự án **đã đổi mật khẩu và hoàn tất bảo mật tài khoản** (20/11).
- **Free Model / .rbxm / plugin lạ:** trước khi dùng, quét script ẩn và các mẫu nguy hiểm `require(<số ID>)`, `getfenv`, `loadstring`, `setfenv`. Chỉ cài plugin từ nguồn tin cậy.
- **Code game:** mọi thứ liên quan đến tiền tệ, mua bán, phạt, lưu dữ liệu đều xử lý ở server (chi tiết ở "LỘ TRÌNH SHIPSTORY v2", mục E).
