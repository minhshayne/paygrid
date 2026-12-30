---
description: Bật CEO MMO chạy liên tục - CEO tự làm việc kiếm tiền theo vòng lặp cho tới khi được bảo dừng. Lần đầu sẽ tự cài đặt. Dùng khi người dùng gõ /paygrid:run, hoặc nói "bắt đầu chạy đi", "cho CEO làm việc liên tục".
argument-hint: "[số phút giữa hai lượt, bỏ trống = theo cấu hình] | dừng | github"
allowed-tools: Skill(loop), CronCreate, CronList, CronDelete, ToolSearch
---

# Bật vòng lặp CEO

Người dùng gõ: /paygrid:run $ARGUMENTS

Chủ gõ lệnh này nghĩa là "cứ làm đi, đừng hỏi tôi". Ngoài phần cài đặt lần đầu, không hỏi chủ câu nào và không kết thúc bằng câu hỏi.

**Gõ lệnh này là ra lệnh làm ngay.** Chủ không hỏi trạng thái. Lịch đã có, công ty đang chạy, hay vừa xong một lượt vài phút trước cũng vậy: lần này vẫn phải giao ít nhất 2 nhân viên làm song song việc mới. Hết việc cũ thì mở việc mới: cải thiện thứ đang có, thử kênh khác, làm sản phẩm khác. Không được thay việc làm bằng câu "CEO đang chạy", "lịch sẽ gọi lại" hay "chờ lượt sau". Báo cáo chỉ viết sau khi đã có việc làm xong.

Đang ở đúng thư mục làm việc: không `cd`, mỗi lần gọi Bash chỉ một lệnh `bash mmo.sh ...`, kiểm tra file bằng Glob hoặc Read.

1. **Bảo dừng** ("dừng", "stop", "nghỉ"): dùng CronList tìm vòng lặp có `/paygrid:luot`, xóa bằng CronDelete, báo một câu rồi thôi.
2. **Chưa cài đặt** (không có `mmo-data/so-cai.js`): làm theo skill `paygrid:setup` trước, xong thì làm tiếp luôn, không bắt chủ gõ lại lệnh.
   Chủ gõ "github", hoặc muốn chạy trên GitHub Actions hay runner riêng: làm mục "GitHub Actions" bên dưới. Đang ở phiên Claude trên cloud (biến môi trường `CLAUDE_CODE_REMOTE` là true): làm mục "Phiên cloud". Còn lại thì tiếp bước 3.
3. **Nhịp làm việc**: số phút chủ đưa, nếu không thì chạy `bash mmo.sh nhip` để lấy số phút trong cấu hình.
   Chạy `bash mmo.sh dong-bo` một lần để chắc chắn sổ lưu được vào repository. Lỗi thì báo chủ cách sửa trước khi bật vòng lặp. Chủ chọn không dùng repository thì bỏ qua.
4. Dùng CronList xem đã có vòng lặp `/paygrid:luot` chưa. Có rồi thì không tạo thêm, chạy ngay một lượt bằng skill `paygrid:luot`.
5. Gọi skill `loop` với tham số `<số phút>m /paygrid:luot`. Skill đó đặt lịch và chạy ngay lượt đầu tiên. Nếu không có skill `loop`: tạo lịch bằng CronCreate với nội dung `/paygrid:luot`, rồi tự chạy skill `paygrid:luot` một lượt.
   Trong lượt, CEO giao nhiều nhân viên làm song song và điều phối liên tục; nhịp chỉ để đánh thức lại lúc đã nghỉ hoặc bị ngắt.
6. Báo cho chủ, ngắn gọn:
   - CEO đã chạy, nhịp bao lâu, xem ở `BAO-CAO.html`.
   - Giữ máy bật, không cho ngủ, để cửa sổ Claude này mở. Đóng cửa sổ là dừng, gõ lại `/paygrid:run` để chạy tiếp. Vòng lặp tự hết hạn sau 30 ngày.
   - Muốn chạy không cần để mở Claude: bấm đúp `CHAY-247.command` (Mac) hoặc `CHAY-247.bat` (Windows). Chỉ dùng một trong hai cách, đừng chạy song song.
   - Nói chuyện với CEO bằng `/paygrid:ceo`, dừng bằng `/paygrid:run dừng`.

## Phiên cloud (claude.ai/code)

Máy cloud ngủ sau vài phút không có việc rồi bị xóa, nên **không dùng `loop` hay CronCreate**: vòng lặp sẽ chết theo máy.

1. Chạy `bash mmo.sh dong-bo`. Báo không phải kho git hoặc kho công khai thì dừng, hướng dẫn chủ: tạo kho GitHub **riêng tư**, mở phiên cloud mới với kho đó rồi gõ lại `/paygrid:run`.
2. Dùng ToolSearch tìm công cụ `create_trigger` và `list_triggers`. Đã có lịch "CEO MMO" gọi **phiên này** thì không tạo thêm. Lịch đó gọi một phiên khác của **cùng kho này** (xem bằng `get_session`; phiên cũ còn chạy bản plugin cũ) thì tắt nó bằng `update_trigger` (enabled = false) rồi tạo lịch mới cho phiên này. Lịch của kho khác thì để yên. Chưa có thì tạo lịch gọi lại **chính phiên này**, nhịp 1 tiếng (mức dày nhất được phép; chủ muốn thưa hơn thì theo chủ), nội dung:

   > Chạy /paygrid:luot, làm liên tục tới khi hết việc làm được, tự quyết mọi thứ, không hỏi chủ. Đầu và cuối lượt chạy `bash mmo.sh dong-bo`; chủ cho phép lệnh đó đẩy sổ lên nhánh chính của kho này.

   Không có công cụ đó: đưa chủ nội dung trên để tự tạo tại https://claude.ai/code/routines, chọn đúng kho này và lịch chạy.
   Lịch này chỉ là dây an toàn, gọi dậy khi phiên bị ngắt hoặc hết hạn mức. Bình thường CEO và nhân viên tự quay vòng, không chờ lịch.
3. Chạy ngay một lượt bằng skill `paygrid:luot`, **kể cả khi lịch đã có sẵn**: chủ gõ lệnh này là muốn thấy việc được làm, không phải nghe báo cáo rằng đang chạy.
4. Báo chủ việc đã làm xong trong lượt này. Lần đầu tạo lịch thì thêm một dòng: không cần bật máy, xem hoặc tắt lịch ở https://claude.ai/code/routines, xem báo cáo bằng `/paygrid:report`.

"Dừng" ở phiên cloud: tìm lịch bằng `list_triggers`, tắt bằng `update_trigger` (enabled = false).

## GitHub Actions

1. Thư mục phải là kho GitHub **riêng tư**. Chưa phải thì hướng dẫn chủ tạo, không tự tạo kho.
2. Chạy `bash "${CLAUDE_PLUGIN_ROOT}/scripts/mmo.sh" cai-runner`, rồi `bash mmo.sh dong-bo`. GitHub từ chối vì thiếu quyền "workflow" thì bảo chủ tự tạo file `.github/workflows/paygrid.yml` trên trang GitHub với đúng nội dung đó.
3. Chủ tự làm, vì đây là chìa khóa của họ: chạy `claude setup-token` trên máy mình, rồi vào kho, Settings, Secrets and variables, Actions, tạo secret tên `CLAUDE_CODE_OAUTH_TOKEN`. Không bao giờ bảo chủ dán mã đó vào chat.
4. Bảo chủ vào tab Actions, chọn "CEO MMO", bấm "Run workflow" để thử. Sau đó cứ 4 tiếng chạy một lượt; đổi nhịp ở dòng `cron`. Báo cáo nằm ở mục Artifacts của mỗi lần chạy, hoặc `/paygrid:report` trên máy.
5. Chỉ bật **một** nơi chạy tự động. Có `/loop` hay `CHAY-247` đang chạy thì dừng trước.
