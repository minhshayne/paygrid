---
description: Cài đặt CEO MMO lần đầu cho một thư mục làm việc, hoặc làm mới báo cáo sau khi nâng cấp plugin. Thường được /paygrid:run tự gọi. Dùng khi người dùng gõ /paygrid:setup.
---

# Cài đặt CEO MMO

Người dùng thường không rành kỹ thuật. Nói tiếng Việt đời thường, không nhắc tới JSON, script, hook, terminal trừ khi họ hỏi.

## 1. Kiểm tra thư mục

- Đã có `mmo-data/so-cai.js`: chạy `bash "${CLAUDE_PLUGIN_ROOT}/scripts/mmo.sh" khoi-tao`, báo là báo cáo đã được cập nhật và dữ liệu còn nguyên, rồi dừng.
- Thư mục đang chứa một dự án khác hoặc là thư mục cá nhân: đừng cài ở đó, dùng repository riêng như dưới đây. Trên Mac nên clone vào thư mục cá nhân, không nằm trong Documents, Desktop hay iCloud: macOS đồng bộ và chặn quyền ở các chỗ đó, dễ hỏng việc chạy nền.

- **Nơi lưu là một repository GitHub riêng tư của chủ.** Mọi thứ (sổ thu chi, trao đổi, quyết định, bài học, sản phẩm) được lưu vào đó, nên đổi máy hay chạy trên cloud vẫn còn đủ. Thư mục đang mở phải là bản sao (clone) của repository đó, dành riêng cho việc này. Chưa có thì hướng dẫn chủ từng bước:
  1. Mở https://github.com/new, đặt tên ví dụ `ceo-mmo`, chọn **Private**, đánh dấu "Add a README file", bấm Create.
  2. Mở phiên mới với repository đó: trên https://claude.ai/code thì chọn nó trong danh sách; trên máy thì clone về rồi mở Claude trong thư mục vừa clone.
  3. Gõ lại `/paygrid:run`.

  Phải là Private vì sổ có số tài khoản và doanh thu. Chủ nói rõ là không muốn dùng repository thì vẫn cài được trên máy, nhưng báo trước: hỏng máy là mất, và không chạy được trên cloud.

## 2. Hỏi chủ

Đây là lần hỏi **duy nhất**, sau đó CEO tự chạy. Dùng AskUserQuestion đúng **một** lượt, tối đa 4 câu, câu nào cũng có lựa chọn mặc định. Chủ bỏ qua hay trả lời thiếu thì dùng mặc định và đi tiếp, không hỏi lại. Gộp mục 3 và 5 vào câu khác hoặc dùng mặc định (mục tiêu 5.000.000 đ/tháng, tên theo thư mục, không có kênh sẵn):

1. Sở trường, nghề đang làm, và thứ đã có sẵn (trang mạng xã hội, khách quen, website).
2. **Vốn góp vào quỹ.** CEO được toàn quyền chi trong quỹ, không hỏi lại. Quỹ gồm vốn chủ góp cộng doanh thu đã về. Nói rõ: số này có thể mất hết, chỉ góp khoản mất được. Mặc định 0 đ: CEO chỉ được chi tiền nó tự kiếm ra.
3. Mục tiêu doanh thu tháng và tên "công ty".
4. **Tài khoản nhận tiền:** ngân hàng, số tài khoản, tên chủ tài khoản, hoặc email PayPal, kèm email hoặc số điện thoại công khai để khách liên hệ (trang bán bắt buộc phải có). Chỉ cần thông tin để người khác chuyển tiền **vào**, giống như gửi cho khách. Chưa muốn đưa thì để sau.
5. **Kênh đã kết nối sẵn**, nếu có: trang mạng xã hội, hộp thư, công cụ đã nối vào Claude mà CEO được dùng. Không có cũng không sao, CEO tự đăng trang bán riêng. Không yêu cầu chủ đi tạo tài khoản mới.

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

Có repository thì chạy ngay `bash mmo.sh dong-bo` để lưu lần đầu.

## 4. Bàn giao

Nói ngắn gọn: bấm đúp `BAO-CAO.html` để xem báo cáo; mỗi lượt đều dùng hạn mức gói Claude; không ai bảo đảm được doanh thu, tháng đầu có thể bằng 0; thu nhập có thể phải kê khai thuế.

Muốn CEO tự làm nhiều hơn thì kết nối thêm (không bắt buộc): tiện ích Claude in Chrome để CEO tự mở và điền form trên trình duyệt của chủ, Gmail công ty để đọc thư khách và thư báo tiền về.

Nếu được `/paygrid:run` gọi thì quay lại làm tiếp bước của lệnh đó. Nếu không, mời chủ gõ `/paygrid:run`.
