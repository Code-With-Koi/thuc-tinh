# Plan 003 - Cốt truyện chương 1
Trạng thái: Đã duyệt
Phụ thuộc: 001, 002.

## Dữ liệu
- `content/stories.json` (hoặc bảng `stories`):
  - `segment`: integer (1 đến 5)
  - `required_level`: integer (1 đến 5)
  - `title`: text
  - `intro_warrior`: text
  - `intro_scholar`: text
  - `intro_merchant`: text
  - `body`: text

## API / RPC
- `rpc get_unlocked_stories()` -> Trả về danh sách các phân đoạn truyện Chương 1. Mỗi đoạn bao gồm trạng thái `unlocked` (dựa trên `profile.level >= required_level`), lời mở đầu theo chức nghiệp (`warrior`, `scholar`, `merchant`) và nội dung cốt truyện (AC1, AC2, AC3).

## Màn hình (Mobile App)
- Màn hình Cốt truyện Chương 1 (`StoriesScreen`):
  - Danh sách 5 phân đoạn tương ứng với mốc Cấp 1 đến Cấp 5.
  - Phân đoạn đã đạt cấp: Hiển thị trạng thái Mở, cho phép bấm đọc chi tiết (AC1, AC2).
  - Phân đoạn chưa đạt cấp: Hiển thị biểu tượng Khóa kèm thông báo cấp độ yêu cầu, ẩn hoặc không cho xem nội dung bí mật (AC3).
