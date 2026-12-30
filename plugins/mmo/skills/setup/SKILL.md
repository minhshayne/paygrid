---
description: Cài đặt CEO MMO lần đầu cho một thư mục làm việc - hỏi chủ vài câu, tạo sổ sách, báo cáo và file chạy 24/7. Dùng khi người dùng gõ /mmo:setup, hoặc muốn bắt đầu kiếm tiền online với CEO MMO mà thư mục chưa có mmo-data. Chạy lại để cập nhật báo cáo sau khi nâng cấp plugin.
argument-hint: "(không cần tham số)"
---

# Cài đặt CEO MMO

Người dùng thường không rành kỹ thuật. Nói tiếng Việt đời thường, không nhắc tới JSON, script, hook, terminal trừ khi họ hỏi.

## 1. Kiểm tra thư mục

- Đã có `mmo-data/so-cai.js`: đây là lần chạy lại. Chạy `bash "${CLAUDE_PLUGIN_ROOT}/scripts/mmo.sh" khoi-tao`, báo là báo cáo đã được cập nhật và dữ liệu còn nguyên, rồi dừng.
- Thư mục đang chứa một dự án khác hoặc là thư mục cá nhân: khuyên tạo thư mục trống (ví dụ `CEO-MMO` trong Documents), mở Claude ở đó rồi gõ lại `/mmo:setup`. Chỉ cài tại chỗ nếu họ vẫn muốn vậy.

## 2. Hỏi chủ

Dùng AskUserQuestion, tối đa 2 lượt, mỗi lượt không quá 4 câu, luôn có lựa chọn mặc định:

1. Sở trường, sở thích hoặc nghề đang làm (chọn nhiều được).
2. Mỗi ngày bỏ ra được bao nhiêu phút để làm những việc chỉ người thật làm được (đăng ký tài khoản, bấm đăng bài, nhận tiền).
3. Mỗi tháng cho CEO **tự quyết** tối đa bao nhiêu tiền chi. Khuyên 0 đ lúc đầu: khi cần tiền CEO sẽ xin duyệt.
4. Đã có sẵn gì: trang mạng xã hội, tệp khách quen, website, cách nhận tiền.
5. Mục tiêu doanh thu mỗi tháng, và tên muốn đặt cho "công ty".

Không hỏi mật khẩu, số thẻ, số căn cước, mã OTP. Nếu chủ tự đưa ra, bảo họ xóa đi và không ghi lại ở đâu.

## 3. Tạo thư mục làm việc

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/mmo.sh" khoi-tao --ten "TÊN" --ngan-sach 0 --muc-tieu 5000000 --chu-ky 30
```

Tiền là VND, chỉ gồm chữ số. `--chu-ky` là số phút nghỉ giữa hai lượt làm việc khi chạy 24/7.

Sau đó tạo `so-tay/CEO.md` theo khung dưới, điền từ câu trả lời của chủ:

```markdown
# Sổ tay CEO
## Chủ
(sở trường, thời gian mỗi ngày, tài sản có sẵn, điều không muốn làm)
## Chỉ đạo của chủ
(mỗi dòng: ngày, nguyên văn điều chủ dặn)
## Đang tập trung
(dự án nào, bước tiếp theo là gì, đang chờ ai)
## Đã học được
(điều gì đã thử, kết quả đo được, ngày)
```

## 4. Bàn giao

Nói ngắn gọn cho chủ, theo thứ tự:

1. Mở `BAO-CAO.html` bằng cách bấm đúp để xem báo cáo. Trang tự cập nhật khi đang mở.
2. Gõ `/mmo:start` để CEO làm lượt đầu tiên. Nên ngồi xem lượt này.
3. Muốn chạy 24/7: bấm đúp `CHAY-247.command` (Mac) hoặc `CHAY-247.bat` (Windows), hoặc trong phiên đang mở gõ `/loop 30m /mmo:start`. Máy phải bật và không ngủ. Mỗi lượt đều dùng hạn mức gói Claude của họ.
4. Nói thẳng: không ai bảo đảm được doanh thu, tháng đầu có thể bằng 0. Tiền chỉ hiện trong báo cáo khi đã về thật. Thu nhập có thể phải kê khai thuế.

Hỏi chủ có muốn chạy `/mmo:start` ngay không.
