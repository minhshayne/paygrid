---
description: Bật CEO MMO chạy liên tục - CEO tự làm việc kiếm tiền theo vòng lặp cho tới khi được bảo dừng. Lần đầu sẽ tự cài đặt. Dùng khi người dùng gõ /paygrid:run, hoặc nói "bắt đầu chạy đi", "cho CEO làm việc liên tục".
argument-hint: "[số phút giữa hai lượt, bỏ trống = theo cấu hình] | dừng"
allowed-tools: Skill(loop), CronCreate, CronList, CronDelete
---

# Bật vòng lặp CEO

Người dùng gõ: /paygrid:run $ARGUMENTS

Đang ở đúng thư mục làm việc: không `cd`, mỗi lần gọi Bash chỉ một lệnh `bash mmo.sh ...`, kiểm tra file bằng Glob hoặc Read.

1. **Bảo dừng** ("dừng", "stop", "nghỉ"): dùng CronList tìm vòng lặp có `/paygrid:luot`, xóa bằng CronDelete, báo một câu rồi thôi.
2. **Chưa cài đặt** (không có `mmo-data/so-cai.js`): làm theo skill `paygrid:setup` trước, xong thì tiếp bước 3 luôn, không bắt chủ gõ lại lệnh.
3. **Nhịp làm việc**: số phút chủ đưa, nếu không thì chạy `bash mmo.sh nhip` để lấy số phút trong cấu hình.
4. Dùng CronList xem đã có vòng lặp `/paygrid:luot` chưa. Có rồi thì không tạo thêm, báo là đang chạy và nhịp bao lâu.
5. Gọi skill `loop` với tham số `<số phút>m /paygrid:luot`. Skill đó đặt lịch và chạy ngay lượt đầu tiên. Nếu không có skill `loop`: tạo lịch bằng CronCreate với nội dung `/paygrid:luot`, rồi tự chạy skill `paygrid:luot` một lượt.
6. Báo cho chủ, ngắn gọn:
   - CEO đã chạy, nhịp bao lâu, xem ở `BAO-CAO.html`.
   - Giữ máy bật, không cho ngủ, để cửa sổ Claude này mở. Đóng cửa sổ là dừng, gõ lại `/paygrid:run` để chạy tiếp. Vòng lặp tự hết hạn sau 30 ngày.
   - Muốn chạy không cần để mở Claude: bấm đúp `CHAY-247.command` (Mac) hoặc `CHAY-247.bat` (Windows). Chỉ dùng một trong hai cách, đừng chạy song song.
   - Nói chuyện với CEO bằng `/paygrid:ceo`, dừng bằng `/paygrid:run dừng`.
