![ANSER Logistics](https://raw.githubusercontent.com/ANSER-Logistics/.github/main/profile/freight.svg)

**Sổ sách, kho và báo giá vận tải cho doanh nghiệp nhỏ ở Việt Nam.** Đội phát triển hai phần: Body là ứng dụng dùng hằng ngày, Brain là dịch vụ AI mà Body gọi khi cần đọc hóa đơn hoặc giải thích số liệu.

<sub>Bookkeeping, inventory and freight quotes for Vietnamese small businesses.</sub>

## Mã nguồn

### [Body · Ứng dụng quản lý](https://github.com/ANSER-Logistics/ANSER-logistics-body)

Nhập đơn bán hàng, kiểm tra tồn kho, theo dõi công nợ và lập báo giá trên cùng một ứng dụng.

![Next.js](https://img.shields.io/badge/Next.js_16-202d36?logo=nextdotjs&logoColor=white) ![TypeScript](https://img.shields.io/badge/TypeScript-245784?logo=typescript&logoColor=white) ![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-155568?logo=tailwindcss&logoColor=white) ![Neon Postgres](https://img.shields.io/badge/Neon_Postgres-174a47?logo=neon&logoColor=white)

### [Brain · Trợ lý nghiệp vụ](https://github.com/ANSER-Logistics/ANSER_AI_Logistics)

Brain đọc hóa đơn, hỗ trợ soát sổ và trả lời câu hỏi về giá cước. Đội chạy Qwen trên máy chủ riêng để dữ liệu khách hàng ở lại trong hệ thống.

![Python](https://img.shields.io/badge/Python_3.10+-245784?logo=python&logoColor=white) ![FastAPI](https://img.shields.io/badge/FastAPI-17574e?logo=fastapi&logoColor=white) ![Qwen3 on vLLM](https://img.shields.io/badge/Qwen3-vLLM-554781) ![n8n](https://img.shields.io/badge/n8n-783748?logo=n8n&logoColor=white)

**Máy tính tiền, AI chỉ giải thích.** Mã đã có kiểm thử tính thuế, công nợ, lãi lỗ và giá cước. Thiếu dữ liệu thì trợ lý báo thiếu, không tự điền số 0.

## Hoạt động phát triển

| | Body | Brain |
|:--|:--|:--|
| CI | [![CI](https://github.com/ANSER-Logistics/ANSER-logistics-body/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/ANSER-Logistics/ANSER-logistics-body/actions/workflows/ci.yml) | [![CI](https://github.com/ANSER-Logistics/ANSER_AI_Logistics/actions/workflows/ci.yml/badge.svg?branch=feat%2Fworkflow-format-and-deterministic-core)](https://github.com/ANSER-Logistics/ANSER_AI_Logistics/actions/workflows/ci.yml) |
| Commit gần nhất | [![Commit gần nhất](https://img.shields.io/github/last-commit/ANSER-Logistics/ANSER-logistics-body?style=flat-square&label=commit&color=6A1B9A)](https://github.com/ANSER-Logistics/ANSER-logistics-body/commits) | [![Commit gần nhất](https://img.shields.io/github/last-commit/ANSER-Logistics/ANSER_AI_Logistics/feat%2Fworkflow-format-and-deterministic-core?style=flat-square&label=commit&color=6A1B9A)](https://github.com/ANSER-Logistics/ANSER_AI_Logistics/commits/feat/workflow-format-and-deterministic-core) |
| Commit trong tuần | [![Commit mỗi tuần](https://img.shields.io/github/commit-activity/w/ANSER-Logistics/ANSER-logistics-body?style=flat-square&label=tu%E1%BA%A7n&color=2E7D32)](https://github.com/ANSER-Logistics/ANSER-logistics-body/pulse) | [![Commit mỗi tuần](https://img.shields.io/github/commit-activity/w/ANSER-Logistics/ANSER_AI_Logistics/feat%2Fworkflow-format-and-deterministic-core?style=flat-square&label=tu%E1%BA%A7n&color=2E7D32)](https://github.com/ANSER-Logistics/ANSER_AI_Logistics/pulse) |
| Commit trong tháng | [![Commit mỗi tháng](https://img.shields.io/github/commit-activity/m/ANSER-Logistics/ANSER-logistics-body?style=flat-square&label=th%C3%A1ng&color=2E7D32)](https://github.com/ANSER-Logistics/ANSER-logistics-body/pulse/monthly) | [![Commit mỗi tháng](https://img.shields.io/github/commit-activity/m/ANSER-Logistics/ANSER_AI_Logistics/feat%2Fworkflow-format-and-deterministic-core?style=flat-square&label=th%C3%A1ng&color=2E7D32)](https://github.com/ANSER-Logistics/ANSER_AI_Logistics/pulse/monthly) |
| Tổng commit | [![Tổng commit](https://img.shields.io/github/commit-activity/t/ANSER-Logistics/ANSER-logistics-body?style=flat-square&label=t%E1%BB%95ng&color=555555)](https://github.com/ANSER-Logistics/ANSER-logistics-body/commits) | [![Tổng commit](https://img.shields.io/github/commit-activity/t/ANSER-Logistics/ANSER_AI_Logistics/feat%2Fworkflow-format-and-deterministic-core?style=flat-square&label=t%E1%BB%95ng&color=555555)](https://github.com/ANSER-Logistics/ANSER_AI_Logistics/commits/feat/workflow-format-and-deterministic-core) |
| Issue đang mở | [![Issue đang mở](https://img.shields.io/github/issues/ANSER-Logistics/ANSER-logistics-body?style=flat-square&label=issue&color=E65100)](https://github.com/ANSER-Logistics/ANSER-logistics-body/issues) | [![Issue đang mở](https://img.shields.io/github/issues/ANSER-Logistics/ANSER_AI_Logistics?style=flat-square&label=issue&color=E65100)](https://github.com/ANSER-Logistics/ANSER_AI_Logistics/issues) |
| Pull request đang mở | [![PR đang mở](https://img.shields.io/github/issues-pr/ANSER-Logistics/ANSER-logistics-body?style=flat-square&label=PR&color=1565C0)](https://github.com/ANSER-Logistics/ANSER-logistics-body/pulls) | [![PR đang mở](https://img.shields.io/github/issues-pr/ANSER-Logistics/ANSER_AI_Logistics?style=flat-square&label=PR&color=1565C0)](https://github.com/ANSER-Logistics/ANSER_AI_Logistics/pulls) |

Body theo dõi nhánh `master`. Số liệu commit và CI của Brain theo nhánh [`feat/workflow-format-and-deterministic-core`](https://github.com/ANSER-Logistics/ANSER_AI_Logistics/tree/feat/workflow-format-and-deterministic-core).

## Làm việc cùng đội

Thành viên nhận việc trên [bảng công việc ANSER](https://github.com/orgs/ANSER-Logistics/projects/6). Khi sửa Brain, đọc [hướng dẫn trong AGENTS.md](https://github.com/ANSER-Logistics/ANSER_AI_Logistics/blob/feat/workflow-format-and-deterministic-core/AGENTS.md) rồi mở pull request vào nhánh tính năng. Nhánh `main` của Brain là bản đang chạy cho khách.

Kiến trúc, đặc tả yêu cầu (SRS) và sổ tay người mới nằm trong kho nội bộ `anser-brain-docs`.
