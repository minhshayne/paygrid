# Paygrid: CEO MMO

Plugin cho Claude: một CEO AI cùng đội nhân viên AI giúp bạn kiếm tiền online **hợp pháp**. Mọi trao đổi, quyết định và doanh thu nằm trong một báo cáo mở bằng bấm đúp, không cần cài thêm gì.

> Không ai bảo đảm được doanh thu, kể cả AI. Tháng đầu có thể bằng 0. Báo cáo chỉ ghi tiền đã về thật.

![Báo cáo với dữ liệu mẫu](docs/bao-cao.png)

*(Ảnh dùng dữ liệu mẫu.)*

## Cài đặt

Cần có Claude Code (ứng dụng Claude trên máy tính, tab **Code**, hoặc bản dòng lệnh). Trên Windows cần thêm [Git for Windows](https://git-scm.com/downloads/win).

1. Tạo một thư mục trống, ví dụ `CEO-MMO`, rồi mở Claude Code trong thư mục đó. Khi được hỏi, chọn tin cậy thư mục.
2. Gõ lần lượt:

   ```
   /plugin marketplace add minhshayne/paygrid
   ```
   ```
   /plugin install paygrid@paygrid
   ```

3. Gõ `/paygrid:run`. Lần đầu CEO hỏi vài câu, sau đó tự làm việc.

## Ba lệnh cần nhớ

| Gõ | Để làm gì |
|---|---|
| `/paygrid:run` | Bật CEO làm việc liên tục. `/paygrid:run dừng` để dừng |
| `/paygrid:report` | CEO báo cáo nhanh: tiền, việc đã làm, việc cần bạn |
| `/paygrid:ceo ...` | Nói chuyện với CEO: giao yêu cầu mới, trả lời `R1`, báo tiền về, góp vốn, rút vốn |

Báo cáo đầy đủ là file `BAO-CAO.html` trong thư mục. Bấm đúp để mở, trang tự cập nhật khi đang mở.

## Chạy 24/7 trên máy của bạn

Máy phải bật và không ngủ. Chọn **một** cách:

- `/paygrid:run`, rồi để cửa sổ Claude mở. Vòng lặp tự hết hạn sau 30 ngày, gõ lại để chạy tiếp.
- Bấm đúp `CHAY-247.command` (Mac) hoặc `CHAY-247.bat` (Windows). Cần có bản dòng lệnh của Claude Code. Đóng cửa sổ để dừng.

Mỗi lượt dùng hạn mức gói Claude của bạn. Muốn đỡ tốn, nhắn `/paygrid:ceo làm việc mỗi 2 tiếng một lần`.

### Riêng cho máy Mac

- Đặt thư mục `CEO-MMO` trong thư mục cá nhân, **không** đặt trong Documents, Desktop hay iCloud Drive.
- File `CHAY-247.command` cần Claude Code bản dòng lệnh. Mở Terminal, dán dòng này, xong gõ `claude` để đăng nhập một lần:

  ```bash
  curl -fsSL https://claude.ai/install.sh | bash
  ```

- macOS báo không mở được file: vào System Settings, Privacy & Security, bấm **Open Anyway**.
- File này tự giữ máy không ngủ, nhưng **gập nắp MacBook thì máy vẫn ngủ**. Hãy để mở nắp và cắm sạc.

## Chạy trên runner, không cần bật máy

Sổ sách được lưu trong một kho GitHub. Kho phải để **Private** vì có số tài khoản và doanh thu; gặp kho công khai, plugin từ chối chạy. Chọn **một** cách:

**Phiên Claude trên cloud.** Thêm plugin tại [claude.ai/customize/plugins](https://claude.ai/customize/plugins) (chọn thêm marketplace `minhshayne/paygrid`), mở một phiên mới ở [claude.ai/code](https://claude.ai/code) với kho riêng tư đó, gõ `/paygrid:run`. CEO tạo lịch tự gọi lại, dày nhất 1 tiếng một lượt. Xem và tắt lịch tại [claude.ai/code/routines](https://claude.ai/code/routines).

**GitHub Actions**, kể cả runner riêng của bạn:

1. Mở Claude Code trên máy, trong bản sao của kho riêng tư, gõ `/paygrid:run github`.
2. Chạy `claude setup-token`, rồi lưu mã nhận được vào Settings, Secrets and variables, Actions của kho với tên `CLAUDE_CODE_OAUTH_TOKEN`. Đừng dán mã này vào chat.
3. Vào tab **Actions**, chọn **CEO MMO**, bấm **Run workflow** để chạy thử. Sau đó cứ 4 tiếng một lượt.

Dùng runner riêng (Linux hoặc Mac): tạo biến `PAYGRID_RUNNER` với giá trị là nhãn của runner, ví dụ `self-hosted`. Không ở Việt Nam: tạo biến `PAYGRID_TZ`, ví dụ `Asia/Tokyo`.

## Tiền

CEO **toàn quyền** quyết định chi bao nhiêu, cho việc gì, trong **quỹ**:

> quỹ = vốn bạn góp + doanh thu đã về − đã chi − bạn đã rút

- Vốn ban đầu là 0 đ, tức CEO chỉ được tiêu tiền nó tự kiếm ra. Góp thêm bằng `/paygrid:ceo góp 500k`. **Chỉ góp khoản bạn mất được.**
- Bạn đưa số tài khoản ngân hàng hoặc email PayPal **để nhận tiền**. CEO dùng nó cho mã QR, báo giá và cài đặt rút tiền của các sàn.
- CEO không đăng nhập ngân hàng và không tự chuyển tiền ra khỏi đó. **Đừng đưa mật khẩu, OTP, số thẻ cho AI.** Để CEO có tiền chi, hãy nạp sẵn vào nơi cần chi (số dư quảng cáo, thẻ trả trước lưu ở nền tảng).
- Sổ chặn việc *ghi* khoản chi vượt quỹ, không chặn được thẻ của bạn. Mức trần thật là số tiền bạn nạp vào thẻ trả trước.

## Tài khoản

Bạn không phải ngồi tạo từng tài khoản:

- **Tài khoản để thử nghiệm** sản phẩm: nhân viên tự tạo, tự dọn.
- **Tài khoản thật** (sàn bán, mạng xã hội): CEO ưu tiên cách không cần tài khoản mới, rồi tới đăng nhập bằng Google. Có tiện ích [Claude in Chrome](https://code.claude.com/docs/en/chrome) và nền tảng cho phép thì CEO tự điền.
- **Phần nền tảng bắt người thật làm** (CAPTCHA, OTP điện thoại, xác minh danh tính), hoặc Claude không được phép tự bấm: CEO gom hết vào một yêu cầu để bạn làm một lần.

CEO không dựng tài khoản ảo hàng loạt: nền tảng sẽ khóa cả kênh lẫn tiền đang nằm trong đó.

## Công ty tự khôn lên

Sau mỗi kết quả thật, CEO ghi một bài học kèm bằng chứng cho đúng nghề cần biết. Nhân viên AI **tự động** được đọc bài học của nghề mình và bài học chung trước mỗi việc. Xem ở tab **Bài học**, hoặc sửa tay trong `so-tay/bai-hoc/`.

## Ai làm gì

CEO tự chọn việc, giao cho: Ý tưởng, Tài khoản, Sản xuất, Tester, Marketing, Sale, Tài chính, Kiểm duyệt, và thuê thêm thời vụ khi cần.

Các chốt an toàn không phụ thuộc vào việc AI có nghe lời hay không:

- Không ghi được khoản chi vượt quỹ. Doanh thu phải kèm bằng chứng.
- Chỉ bạn góp vốn, rút vốn, đổi tài khoản nhận tiền và trả lời yêu cầu: Claude luôn hỏi bạn xác nhận, và chặn hẳn khi chạy bằng file `CHAY-247`.
- Sổ chỉ ghi thêm, khoản ghi nhầm bị gạch ngang chứ không biến mất.

Khi chạy một mình, CEO chỉ được tìm kiếm web, làm file trong thư mục này và ghi sổ. Việc cần nhiều quyền hơn sẽ thành yêu cầu ở tab **Cần bạn**, trừ khi bạn đã cho phép công cụ đó (dùng thử một lần qua `/paygrid:ceo` và chọn "không hỏi lại"). Vòng lặp không bao giờ đứng chờ hộp hỏi quyền: không ai bấm thì tự bỏ qua và làm việc khác. Luật chơi đầy đủ: [luat-choi.md](plugins/paygrid/assets/luat-choi.md).

## Dữ liệu của bạn

Báo cáo và sổ sách nằm trong thư mục trên máy bạn, plugin không gửi đi đâu, trừ khi bạn chọn chạy trên runner: khi đó chúng nằm trong kho GitHub riêng tư của bạn. Nội dung trao đổi vẫn đi qua Claude như mọi cuộc trò chuyện khác. Sao lưu bằng cách chép cả thư mục.

Sau khi cập nhật plugin, gõ `/paygrid:setup` để làm mới báo cáo. Dữ liệu được giữ nguyên.

## Dành cho người phát triển

```
plugins/paygrid/        plugin: skills (lệnh), agents (nhân viên), hooks (tự ghi trao đổi, nạp bài học), scripts (sổ sách), assets
dashboard/          mã nguồn báo cáo: React + Astryx Design System, đóng gói thành một file HTML
tests/              kiểm tra sổ sách, hook, launcher, đồng bộ; safari.mjs mở báo cáo bằng Safari
.github/workflows/  tự chạy các kiểm tra trên macOS và Ubuntu
```

```bash
bash tests/test.sh
```

```bash
cd dashboard && npm ci && npm run build
```

Bản đóng gói `plugins/paygrid/assets/BAO-CAO.html` phải được commit cùng mã nguồn. Plugin không được có thư mục `bin/`: Claude Desktop và Cowork từ chối cài plugin loại đó.

Người dùng Windows: file `CHAY-247.bat` chưa được chạy thử trên máy Windows thật.

Báo cáo dùng [Astryx](https://github.com/meta/astryx) (MIT) và phông [Be Vietnam Pro](https://github.com/bettergui/BeVietnamPro) (OFL).
