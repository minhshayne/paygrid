# Paygrid: CEO MMO

Plugin cho Claude: một CEO AI cùng đội nhân viên AI giúp bạn kiếm tiền online **hợp pháp**. Mọi trao đổi, quyết định và doanh thu nằm trong một báo cáo mở bằng bấm đúp, không cần cài thêm gì.

> Không ai bảo đảm được doanh thu, kể cả AI. Tháng đầu có thể bằng 0. Báo cáo chỉ ghi tiền đã về thật.

![Báo cáo với dữ liệu mẫu](docs/bao-cao.png)

*(Ảnh dùng dữ liệu mẫu.)*

## Cài đặt

**Bước 1. Tạo repository riêng tư.** Mở [github.com/new](https://github.com/new), đặt tên ví dụ `ceo-mmo`, chọn **Private**, đánh dấu **Add a README file**, bấm **Create repository**. CEO lưu mọi thứ vào đây. Bắt buộc là Private vì sổ có số tài khoản và doanh thu; gặp repository công khai, plugin từ chối lưu.

**Bước 2. Chọn nơi chạy.**

*Trên cloud, không cần bật máy, không cài gì:*

1. Vào [claude.ai/customize/plugins](https://claude.ai/customize/plugins), thêm marketplace `minhshayne/paygrid` rồi thêm plugin **paygrid**.
2. Mở phiên mới ở [claude.ai/code](https://claude.ai/code), chọn repository vừa tạo.

*Trên máy của bạn (Mac, Windows, Linux):* cần Claude Code (ứng dụng Claude, tab **Code**, hoặc bản dòng lệnh) và Git ([bản cho Windows](https://git-scm.com/downloads/win)). Đăng nhập GitHub trên máy, dễ nhất là cài [GitHub CLI](https://cli.github.com) rồi chạy `gh auth login`.

1. Clone repository vừa tạo về máy, mở Claude Code trong thư mục đó. Khi được hỏi, chọn tin cậy thư mục.
2. Gõ lần lượt:

   ```
   /plugin marketplace add minhshayne/paygrid
   ```
   ```
   /plugin install paygrid@paygrid
   ```

**Bước 3.** Gõ `/paygrid:run`. Lần đầu CEO hỏi vài câu, sau đó tự làm việc.

## Ba lệnh cần nhớ

| Gõ | Để làm gì |
|---|---|
| `/paygrid:run` | Bật CEO làm việc liên tục. `/paygrid:run dừng` để dừng |
| `/paygrid:report` | CEO báo cáo nhanh: tiền, việc đã làm, việc cần bạn |
| `/paygrid:ceo ...` | Nói chuyện với CEO: giao yêu cầu mới, trả lời `R1`, báo tiền về, góp vốn, rút vốn |

Báo cáo đầy đủ: trên máy, bấm đúp `BAO-CAO.html` trong thư mục, trang tự cập nhật khi đang mở. Trên cloud, gõ `/paygrid:report`, CEO gửi bạn một file báo cáo để mở.

## CEO tự quyết, không dừng lại hỏi

Sau lần hỏi duy nhất lúc cài đặt, công ty chạy như một guồng máy:

1. CEO giao 2 tới 3 nhân viên AI làm **song song**.
2. Ai xong thì báo về, CEO kiểm tra, ghi sổ và giao ngay việc tiếp theo.
3. Cứ thế quay vòng. Chưa có người dùng thì CEO phải đi kéo khách (trang nhắm câu người ta hay tìm, báo cho công cụ tìm kiếm, nút chia sẻ...), không ngồi chờ. CEO chỉ được nghỉ khi đã có 2 dự án đang bán và lượt đó đã làm một việc kéo khách mới, rồi khoảng 10 phút sau tự quay lại (trên cloud).

Gõ `/paygrid:run` lúc nào cũng được: đó là lệnh cho cả đội làm việc ngay, không chờ lịch.

Lịch mỗi giờ trên cloud chỉ là dây an toàn, để gọi dậy khi phiên bị ngắt hoặc hết hạn mức.

- Thứ chỉ bạn mới có (nơi nhận tiền, góp vốn, việc pháp luật bắt chính chủ làm) được ghi ở tab **Cần bạn**. CEO không đứng chờ, rảnh lúc nào bạn làm lúc đó, rồi báo bằng `/paygrid:ceo`.
- Việc này được chặn bằng hệ thống chứ không chỉ dặn bằng lời: trong lượt làm việc, CEO không mở được hộp câu hỏi, và định dừng giữa chừng thì bị gọi làm tiếp.
- Có phanh chống chạy lãng phí: ba lần liền không làm được gì mới, hoặc một lượt quá 4 tiếng, thì nghỉ tới nhịp sau.
- Làm liên tục thì **tốn hạn mức gói Claude nhanh hơn**. Hết hạn mức thì CEO ngừng, nhịp sau khi có lại hạn mức sẽ tự làm tiếp. Muốn dừng hẳn: `/paygrid:run dừng`.

## Cập nhật plugin, không cần gỡ

- **Phiên cloud:** vào [claude.ai/customize/plugins](https://claude.ai/customize/plugins), mở menu cạnh marketplace **paygrid**, bật **Sync automatically**. Từ đó có bản mới là tự nhận. Muốn có ngay thì bấm **Check for updates**. Bản mới có hiệu lực từ phiên mở sau đó.
- **Trên máy:** gõ `/plugin`, tab **Marketplaces**, chọn **paygrid**, bật **auto-update**. Từ đó tự cập nhật. Muốn có ngay thì chọn **Update marketplace** rồi gõ `/reload-plugins`.

Cập nhật xong, gõ `/paygrid:setup` một lần để làm mới file trong repository. Sổ sách giữ nguyên.

## Chạy 24/7 trên máy của bạn

Máy phải bật và không ngủ. Chọn **một** cách:

- `/paygrid:run`, rồi để cửa sổ Claude mở. Vòng lặp tự hết hạn sau 30 ngày, gõ lại để chạy tiếp.
- Bấm đúp `CHAY-247.command` (Mac) hoặc `CHAY-247.bat` (Windows). Cần có bản dòng lệnh của Claude Code. Đóng cửa sổ để dừng.

### Riêng cho máy Mac

- Clone repository vào thư mục cá nhân, **không** đặt trong Documents, Desktop hay iCloud Drive.
- File `CHAY-247.command` cần Claude Code bản dòng lệnh. Mở Terminal, dán dòng này, xong gõ `claude` để đăng nhập một lần:

  ```bash
  curl -fsSL https://claude.ai/install.sh | bash
  ```

- macOS báo không mở được file: vào System Settings, Privacy & Security, bấm **Open Anyway**.
- File này tự giữ máy không ngủ, nhưng **gập nắp MacBook thì máy vẫn ngủ**. Hãy để mở nắp và cắm sạc.

## Chạy trên runner, không cần bật máy

Chọn **một** cách:

**Phiên Claude trên cloud.** Cài như bước 2 ở trên, gõ `/paygrid:run`. CEO tạo lịch tự gọi lại, dày nhất 1 tiếng một lượt. Xem và tắt lịch tại [claude.ai/code/routines](https://claude.ai/code/routines).

**GitHub Actions**, kể cả runner riêng của bạn:

1. Mở Claude Code trên máy, trong thư mục đã clone, gõ `/paygrid:run github`.
2. Chạy `claude setup-token`, rồi lưu mã nhận được vào Settings, Secrets and variables, Actions của kho với tên `CLAUDE_CODE_OAUTH_TOKEN`. Đừng dán mã này vào chat.
3. Vào tab **Actions**, chọn **CEO MMO**, bấm **Run workflow** để chạy thử. Sau đó cứ 4 tiếng một lượt, mỗi lượt khoảng 10 phút để đỡ tốn phút Actions miễn phí. Muốn lâu hơn, tạo biến `PAYGRID_LUOT_PHUT`.

Dùng runner riêng (Linux hoặc Mac): tạo biến `PAYGRID_RUNNER` với giá trị là nhãn của runner, ví dụ `self-hosted`. Không ở Việt Nam: tạo biến `PAYGRID_TZ`, ví dụ `Asia/Tokyo`.

## Tiền

CEO **toàn quyền** quyết định chi bao nhiêu, cho việc gì, trong **quỹ**:

> quỹ = vốn bạn góp + doanh thu đã về − đã chi − bạn đã rút

- Vốn ban đầu là 0 đ, tức CEO chỉ được tiêu tiền nó tự kiếm ra. Góp thêm bằng `/paygrid:ceo góp 500k`. **Chỉ góp khoản bạn mất được.**
- Bạn đưa số tài khoản ngân hàng hoặc email PayPal **để nhận tiền**. CEO dùng nó cho mã QR, báo giá và cài đặt rút tiền của các sàn.
- CEO không đăng nhập ngân hàng và không tự chuyển tiền ra khỏi đó. **Đừng đưa mật khẩu, OTP, số thẻ cho AI.** Để CEO có tiền chi, hãy nạp sẵn vào nơi cần chi (số dư quảng cáo, thẻ trả trước lưu ở nền tảng).
- Sổ chặn việc *ghi* khoản chi vượt quỹ, không chặn được thẻ của bạn. Mức trần thật là số tiền bạn nạp vào thẻ trả trước.

## Tài khoản

**Bạn không phải tạo tài khoản nào cả**, trừ nơi nhận tiền. Hệ thống chặn luôn việc CEO nhờ bạn tạo tài khoản, đăng bài hay chạy thử hộ.

- **Trang bán hàng:** CEO tự đăng lên mạng qua [deed.page](https://deed.page), nơi cho AI đăng trang không cần tài khoản. Miễn phí 25 trang, cuối trang có dòng nhỏ "Published with deed.page".
- **Nền tảng cho phép công cụ tự động đăng ký:** CEO tự mở.
- **Kênh bạn đã kết nối sẵn** với Claude (nếu có): CEO dùng luôn.
- **Facebook, TikTok, Zalo, Shopee... đòi số điện thoại, CAPTCHA hoặc cấm mở tự động:** CEO bỏ qua và bán ở kênh khác. Lách qua thì tài khoản bị khóa, có khi mất cả tiền trong đó. Nếu bạn muốn bán ở đó, tự nối tài khoản sẵn có của bạn; đây là lựa chọn, không phải việc phải làm.

Chìa khóa để sửa các trang đã đăng nằm trong `mmo-data/chia-khoa.txt` của repository, thêm một lý do repository phải là Private.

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

Mọi thông tin được lưu trong **repository riêng tư của bạn** trên GitHub, ở đầu và cuối mỗi lượt làm việc:

| Thư mục | Có gì |
|---|---|
| `mmo-data/` | sổ thu chi, quyết định, trao đổi giữa CEO và nhân viên |
| `so-tay/` | sổ tay của CEO, bài học |
| `du-an/` | sản phẩm, bài đăng, tài liệu từng dự án |

- Đổi máy, hay chuyển giữa máy và cloud: mở lại đúng repository đó là làm tiếp, không mất gì. Bản trên máy chỉ là bản sao.
- Plugin không có máy chủ riêng, tác giả plugin không thấy dữ liệu của bạn. Nội dung trao đổi vẫn đi qua Claude như mọi cuộc trò chuyện khác.
- Đừng chuyển repository sang Public và đừng mời người lạ vào. Lịch sử git giữ cả những gì đã xóa.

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
