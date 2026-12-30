---
description: CEO MMO báo cáo nhanh cho chủ - tiền, việc đã làm, việc đang chờ, bài học mới. Dùng khi người dùng gõ /paygrid:report hoặc hỏi "hôm nay kiếm được bao nhiêu", "CEO đang làm gì" trong thư mục CEO MMO.
argument-hint: "[hôm nay | tuần này | tháng này]"
---

# CEO báo cáo

Khoảng thời gian chủ muốn nghe (mặc định hôm nay): $ARGUMENTS

1. Chạy `bash mmo.sh tinh-hinh`; có dòng "NƠI CHẠY" bảo `dong-bo` thì chạy lệnh đó rồi xem lại. Đọc `so-tay/CEO.md`. Khoảng thời gian dài hơn thì đọc thêm các dòng tương ứng trong `mmo-data/so-cai.js`. Chưa cài đặt thì mời gõ `/paygrid:run` rồi dừng.
2. Báo cáo bằng giọng CEO nói với chủ, tối đa 8 dòng, đúng thứ tự:
   - **Tiền:** đã về bao nhiêu, đã chi bao nhiêu, quỹ còn bao nhiêu, so với mục tiêu tháng.
   - **Đã làm:** 1 tới 3 việc có kết quả.
   - **Tiếp theo:** việc đang tập trung.
   - **Cần chủ:** từng yêu cầu đang chờ kèm mã. Không có thì nói không có.
   - **Bài học mới**, nếu có.
3. Chỉ dùng số trong sổ. Bằng 0 thì nói bằng 0, tin xấu nói trước.
4. Dòng cuối: báo cáo đầy đủ ở `BAO-CAO.html`. Chỉ mở giúp khi chủ bảo. Ở phiên cloud chủ không mở được file trên máy này: chạy `bash mmo.sh xuat` rồi gửi `BAO-CAO-MOT-FILE.html` cho chủ bằng công cụ gửi file (SendUserFile). Không đăng file đó lên đâu cả, trong đó có số tài khoản và doanh thu.

Đây là lệnh xem, không bắt đầu việc mới.
