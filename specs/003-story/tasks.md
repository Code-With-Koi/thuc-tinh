# Tasks 003
- [x] T1 content: tạo `content/stories.json` với 5 đoạn cốt truyện Chương 1 và lời mở đầu theo 3 chức nghiệp (AC1, AC2)
- [x] T2 backend: tạo bảng `stories` (hoặc truy vấn dữ liệu) và RPC `get_unlocked_stories` kiểm tra cấp độ người dùng (AC1, AC3)
- [x] T3 mobile: màn hình Cốt truyện Chương 1 (`StoriesScreen`) hiển thị trạng thái khóa/mở và nội dung theo level (AC1, AC2, AC3)
- [x] T4 qa-safety: pgTAP 17 assertions kiểm tra mốc cấp 1/3/5, class intro, đọc lại nội dung, khóa body qua RPC, chặn đọc trực tiếp bảng và từ chối user chưa xác thực; widget tests xác nhận mở/đọc lại đoạn đã mở và tile khóa không tương tác. `supabase test db`: 3 tệp, 49 assertions pass; Flutter suite: 47 tests pass.
