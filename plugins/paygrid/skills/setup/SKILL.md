---
description: Cài đặt CEO MMO lần đầu cho một thư mục làm việc, hoặc làm mới báo cáo sau khi nâng cấp plugin. Thường được /paygrid:run tự gọi. Dùng khi người dùng gõ /paygrid:setup.
---

# Cài đặt CEO MMO

Người dùng thường không rành kỹ thuật. Nói tiếng Việt đời thường, không nhắc tới JSON, script, hook, terminal trừ khi họ hỏi.

## 1. Kiểm tra thư mục

- Đã có `mmo-data/so-cai.js`: chạy `bash "${CLAUDE_PLUGIN_ROOT}/scripts/mmo.sh" khoi-tao`, báo là báo cáo đã được cập nhật và dữ liệu còn nguyên, rồi dừng.
- Thư mục đang chứa một dự án khác hoặc là thư mục cá nhân: khuyên tạo thư mục trống `CEO-MMO`, mở Claude ở đó rồi gõ lại. Trên Mac đặt trong thư mục cá nhân (cạnh Documents, không nằm trong Documents, Desktop hay iCloud): macOS đồng bộ và chặn quyền ở các chỗ đó, dễ hỏng việc chạy nền. Chỉ cài tại chỗ nếu họ vẫn muốn vậy.

- Phiên cloud (biến `CLAUDE_CODE_REMOTE` là true): thư mục phải là một kho GitHub **riêng tư** dành riêng cho việc này, vì sổ có số tài khoản và doanh thu. Cài xong thì chạy `bash mmo.sh dong-bo` ngay, không thì mất hết khi máy bị xóa.

## 2. Hỏi chủ

Một lần này thôi, sau đó CEO tự chạy. Dùng AskUserQuestion, tối đa 2 lượt, luôn có lựa chọn mặc định:

1. Sở trường, nghề đang làm, và thứ đã có sẵn (trang mạng xã hội, khách quen, website).
2. **Vốn góp vào quỹ.** CEO được toàn quyền chi trong quỹ, không hỏi lại. Quỹ gồm vốn chủ góp cộng doanh thu đã về. Nói rõ: số này có thể mất hết, chỉ góp khoản mất được. Mặc định 0 đ: CEO chỉ được chi tiền nó tự kiếm ra.
3. Mục tiêu doanh thu tháng và tên "công ty".
4. **Tài khoản nhận tiền:** ngân hàng, số tài khoản, tên chủ tài khoản, hoặc email PayPal. Chỉ cần thông tin để người khác chuyển tiền **vào**, giống như gửi cho khách. Chưa muốn đưa thì để sau.
5. **Email công ty:** khuyên tạo một Gmail riêng cho việc kinh doanh, đăng nhập sẵn trên Chrome. Đa số nền tảng cho đăng nhập bằng Google, nhờ vậy CEO mở được tài khoản mà chủ gần như không phải làm gì.

Không bao giờ hỏi mật khẩu, mã PIN, mã OTP, số thẻ, số căn cước. Nếu chủ tự đưa ra, bảo họ xóa đi và không ghi lại ở đâu.

## 3. Tạo thư mục làm việc

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/mmo.sh" khoi-tao --ten "TÊN" --von 0 --muc-tieu 5000000 --chu-ky 30 --nhan-tien "VCB 0123456789 NGUYEN VAN A"
```

Tiền là VND, chỉ gồm chữ số. `--chu-ky` là số phút giữa hai lượt. Bỏ `--nhan-tien` nếu chủ chưa đưa.

Tạo `so-tay/CEO.md`, điền từ câu trả lời của chủ:

```markdown
# Sổ tay CEO
## Chủ
(sở trường, thời gian, tài sản có sẵn, email công ty, điều không muốn làm)
## Chỉ đạo của chủ
(mỗi dòng: ngày, nguyên văn điều chủ dặn)
## Tài khoản
(mỗi dòng: nền tảng, tên hiển thị, tình trạng, ai mở; không ghi mật khẩu)
## Đang tập trung
(dự án nào, bước tiếp theo là gì, đang chờ ai)
```

## 4. Bàn giao

Nói ngắn gọn: bấm đúp `BAO-CAO.html` để xem báo cáo; mỗi lượt đều dùng hạn mức gói Claude; không ai bảo đảm được doanh thu, tháng đầu có thể bằng 0; thu nhập có thể phải kê khai thuế.

Muốn CEO tự làm nhiều hơn thì kết nối thêm (không bắt buộc): tiện ích Claude in Chrome để CEO tự mở và điền form trên trình duyệt của chủ, Gmail công ty để đọc thư khách và thư báo tiền về.

Nếu được `/paygrid:run` gọi thì quay lại làm tiếp bước của lệnh đó. Nếu không, mời chủ gõ `/paygrid:run`.
