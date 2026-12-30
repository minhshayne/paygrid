# CEO MMO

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
   /plugin install mmo@paygrid
   ```

3. Gõ `/mmo:setup` và trả lời vài câu hỏi.

## Dùng hằng ngày

| Gõ | Để làm gì |
|---|---|
| `/mmo:start` | CEO làm một lượt việc |
| `/mmo:duyet R1 đồng ý` | Trả lời yêu cầu của CEO. Cũng dùng để từ chối, báo đã làm xong, hoặc nhắn chỉ đạo |
| `/mmo:thu-chi vừa nhận 200k từ khách A` | Ghi tiền đã về hoặc đã chi |
| `/mmo:bao-cao` | Tóm tắt nhanh và mở báo cáo |

Báo cáo là file `BAO-CAO.html` trong thư mục. Bấm đúp để mở, trang tự cập nhật khi đang mở.

## Chạy 24/7

Chọn một cách:

- **Bấm đúp** `CHAY-247.command` (Mac) hoặc `CHAY-247.bat` (Windows). Cần có bản dòng lệnh của Claude Code. Đóng cửa sổ để dừng.
- **Trong ứng dụng Claude**, tab Code: nhờ Claude "tạo tác vụ chạy trên máy này, mỗi 30 phút gõ /mmo:start trong thư mục này", và bật *Keep computer awake* trong phần cài đặt.
- **Trong phiên đang mở**: `/loop 30m /mmo:start`. Vòng lặp tự hết hạn sau 30 ngày.

Máy phải bật và không ngủ. Mỗi lượt dùng hạn mức gói Claude của bạn. Hết hạn mức thì file chạy 24/7 tự nghỉ rồi thử lại. Muốn đỡ tốn, nhắn `/mmo:duyet làm việc mỗi 2 tiếng một lần`.

Khi chạy một mình, CEO chỉ được tìm kiếm web, làm file trong thư mục này và ghi sổ. Việc cần nhiều quyền hơn (gửi email, đăng bài qua kết nối của bạn) sẽ thành yêu cầu ở tab **Cần bạn**, trừ khi bạn đã cho phép công cụ đó.

## Ai làm gì

CEO tự chọn việc, giao cho: Ý tưởng, Tài khoản, Sản xuất, Tester, Marketing, Sale, Tài chính, Kiểm duyệt, và thuê thêm thời vụ khi cần.

Bạn làm những việc chỉ người thật được làm: đăng ký tài khoản, nhập mật khẩu và mã OTP, xác minh danh tính, trả tiền, nhận tiền. Nhân viên soạn sẵn để bạn chỉ việc chép và bấm.

Các chốt an toàn, không phụ thuộc vào việc AI có nghe lời hay không:

- CEO không ghi được khoản chi vượt ngân sách tháng nếu bạn chưa duyệt. Ngân sách ban đầu là 0 đ.
- CEO không tự duyệt thay bạn: Claude luôn hỏi bạn trước khi ghi nhận, và chặn hẳn khi đang chạy một mình.
- Doanh thu phải kèm bằng chứng. Sổ chỉ ghi thêm, khoản ghi nhầm bị gạch ngang chứ không biến mất.

Lưu ý: sổ chỉ chặn việc *ghi* khoản chi. Đừng đưa thẻ hay tài khoản ngân hàng cho AI. Luật chơi đầy đủ: [luat-choi.md](plugins/mmo/assets/luat-choi.md).

## Dữ liệu của bạn

Báo cáo và sổ sách nằm trong thư mục trên máy bạn, plugin không gửi đi đâu. Nội dung trao đổi vẫn đi qua Claude như mọi cuộc trò chuyện khác. Sao lưu bằng cách chép cả thư mục.

Sau khi cập nhật plugin, gõ lại `/mmo:setup` để làm mới báo cáo. Dữ liệu được giữ nguyên.

## Dành cho người phát triển

```
plugins/mmo/        plugin: skills (lệnh), agents (nhân viên), hooks (tự ghi trao đổi), scripts (sổ sách), assets
dashboard/          mã nguồn báo cáo: React + Astryx Design System, đóng gói thành một file HTML
tests/test.sh       kiểm tra sổ sách, hook và file chạy 24/7
```

```bash
bash tests/test.sh
```

```bash
cd dashboard && npm ci && npm run build
```

Bản đóng gói `plugins/mmo/assets/BAO-CAO.html` phải được commit cùng mã nguồn. Plugin không được có thư mục `bin/`: Claude Desktop và Cowork từ chối cài plugin loại đó.

Người dùng Windows: file `CHAY-247.bat` chưa được chạy thử trên máy Windows thật.

Báo cáo dùng [Astryx](https://github.com/meta/astryx) (MIT) và phông [Be Vietnam Pro](https://github.com/bettergui/BeVietnamPro) (OFL).
