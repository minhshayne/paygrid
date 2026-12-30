---
description: Ghi tiền đã về hoặc tiền đã chi vào sổ CEO MMO, hoặc hủy một dòng ghi nhầm. Dùng khi người dùng gõ /mmo:thu-chi hoặc nói những câu như "vừa nhận 200k", "khách A chuyển khoản rồi", "mới trả tiền tên miền", "dòng M3 ghi sai" trong thư mục CEO MMO.
argument-hint: "vừa nhận 200k từ khách A | trả 150k tên miền | hủy M3"
---

# Ghi thu chi

Chủ nói: $ARGUMENTS

1. Chạy `bash mmo.sh tinh-hinh` để biết các dự án đang có.
2. Xác định: thu hay chi, số tiền VND, dự án, nội dung, ngày (mặc định hôm nay). "200k" là 200000, "1tr2" là 1200000. Thiếu số tiền hoặc không rõ dự án thì hỏi, không đoán. Chưa có dự án phù hợp thì tạo bằng lệnh `du-an`.
3. Ngoại tệ: hỏi số VND thực nhận. Nếu chưa rút về, dùng tỷ giá tra được hôm nay, nói rõ với chủ là tạm tính. Ghi số gốc vào `--goc "12.5 USD"`.
4. Ghi:

   ```bash
   bash mmo.sh thu --so-tien 200000 --du-an mau-cv --noi-dung "Khách A mua 1 bộ" --bang-chung "Chủ xác nhận trong chat ngày 30/12"
   bash mmo.sh chi --so-tien 150000 --du-an mau-cv --noi-dung "Tên miền 1 năm"
   ```

   Tiền chưa về thì không ghi `thu`.
5. Khoản chi **chủ đã tự trả** mà bị từ chối vì vượt ngân sách: ghi yêu cầu `xin --loai chi` đúng số tiền, rồi chạy `duyet` với nguyên văn lời chủ (chủ sẽ bấm xác nhận), sau đó ghi lại `chi` kèm `--duyet`.
6. Ghi nhầm: `bash mmo.sh huy --id M3 --ly-do "..."` rồi ghi lại cho đúng. Sổ không xóa dòng nào, dòng hủy vẫn hiện gạch ngang trong báo cáo.
7. Báo lại một câu kèm tổng doanh thu tháng.
