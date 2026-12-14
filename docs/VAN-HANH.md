# Vận hành ANSER trên GitHub

Việc ai làm gì, đang kẹt ở đâu và chờ ai quyết đều nằm trên GitHub.

Trạng thái các điều dưới đây: **[ĐỀ XUẤT]** cho tới khi chủ dự án xác nhận.

## 1. Mỗi thứ nằm ở đâu

| Cần | Nơi |
|:--|:--|
| Một việc, một lỗi, một câu hỏi cần quyết | Issue, dùng mẫu của org (`Việc`, `Lỗi`, `Cần quyết`) |
| Toàn cảnh Brain | [Brain — Giao viec](https://github.com/orgs/ANSER-Logistics/projects/6) |
| Toàn cảnh Body | [Team Body - Danh sách công việc](https://github.com/orgs/ANSER-Logistics/projects/2) |
| Ai có trách nhiệm với phần nào của mã | `CODEOWNERS` trong từng repo, theo team `brain` và `body` |
| "Ai đang chờ ai" | Bài [Discussions](https://github.com/ANSER-Logistics/.github/discussions/categories/announcements) "Nhịp tuần" trong repo này, tự đăng sáng thứ Hai |

## 2. Nhánh nào là nhánh nào

- **Brain** (`ANSER_AI_Logistics`): PR vào nhánh tích hợp `feat/workflow-format-and-deterministic-core`. `main` là bản đang chạy cho khách, chỉ nhận từ nhánh tích hợp qua đợt phát hành.
- **Body** (`ANSER-logistics-body`): nhánh mặc định `master`.

Mẫu issue và PR mặc định của org chỉ có hiệu lực từ **nhánh mặc định** của repo, vì vậy Brain dùng mẫu của repo `.github` này cho tới khi nhánh tích hợp được phát hành lên `main`.

## 3. Một việc đi qua các cột

Bảng Brain: `Todo` → `In Progress` → `Cho quyet` (khi chờ chủ dự án) → `Done`.
Bảng Body: `Todo` → `Đang làm` → `Đã xong`, kèm cỡ việc nhẹ, vừa hoặc nặng.

1. Issue có *Mục tiêu* và *Xong khi*; ghi bị chặn bởi gì nếu có.
2. Người nhận việc tự chuyển sang đang làm. Mỗi người nên giữ không quá 2 việc cùng lúc.
3. Mở **PR nháp sớm**; PR nhỏ để người duyệt đọc hết trong một lượt.
4. Người duyệt trả lời trong **24 giờ làm việc**. Người gộp không phải người viết PR.
5. PR đã duyệt, không xung đột, check xanh thì gộp ngay, đừng để nằm chờ: mục `[1]` của nhịp tuần liệt kê đúng những PR này.

## 4. Nhịp tuần

Thứ Hai 08:00 (giờ Việt Nam), workflow `Nhịp tuần` đăng một bài Discussions (danh mục Announcements). Mục đầu `[0]` gom việc theo từng người, mỗi người một dòng: tác giả gỡ xung đột, sửa check hoặc sửa theo review; người đã yêu cầu sửa thì duyệt lại; người được giao duyệt thì duyệt (PR chưa giao ai nằm ở dòng `(chua giao nguoi duyet)`); PR sẵn sàng nằm ở dòng `(nguoi gop)`. Các mục sau giữ chi tiết từng PR: PR sẵn sàng gộp, PR đã duyệt nhưng không gộp được, PR bị yêu cầu sửa lâu mà tác giả chưa sửa, PR tác giả đã sửa và đang chờ duyệt lại, PR chưa ai duyệt, PR nháp quá 7 ngày, và tải theo người (kèm số issue chưa có người nhận hoặc chưa có nhãn). Dùng nó làm nền cho buổi chia việc đầu tuần. Mốc ngày là [ĐỀ XUẤT], sửa ở `scripts/nhip-tuan.sh`.

## 5. Quy tắc an toàn (repo công khai)

- Khoá, token, URL endpoint cơ sở dữ liệu, dữ liệu khách: **không** dán vào issue, PR hay commit.
- Việc nhạy cảm báo trực tiếp cho chủ dự án hoặc ghi ở repo riêng tư `anser-brain-docs`.

## 6. Cấu hình cần bấm tay một lần (GitHub không cho đặt qua API)

Trong từng bảng công việc: **⋯ → Workflows**, bật *Item added to project* (Status = `Todo`), *Item closed* (Status = `Done` hoặc `Đã xong`), *Pull request merged* (như trên) và *Auto-add to project* cho repo tương ứng. Khi đó cột trạng thái tự chạy, không ai phải kéo thẻ bằng tay.

## 7. Nhân sự theo dõi của chủ dự án

`hoanglongabudhabi-dotcom` theo dõi tiến độ thay chủ dự án: được `@` trên các việc đang mở, báo lại chủ dự án khi có thay đổi, kẹt hoặc trễ hạn, và có quyền đọc bảng công việc. Không quyết thay chủ dự án, không gộp PR. **[ĐỀ XUẤT]** cho tới khi chủ dự án xác nhận.
