---
description: Chủ trả lời CEO MMO - đồng ý, từ chối, báo đã làm xong một yêu cầu (R1, R2...), hoặc nhắn chỉ đạo mới. Chỉ chủ gọi được lệnh này.
argument-hint: "R1 đồng ý | R1 từ chối, lý do | R2 xong | lời nhắn cho CEO"
disable-model-invocation: true
---

# Chủ trả lời CEO

Chủ vừa nói: $ARGUMENTS

1. Bỏ trống thì chạy `bash mmo.sh tinh-hinh`, kể các yêu cầu đang chờ bằng lời dễ hiểu (mã, việc gì, bao nhiêu tiền), hỏi chủ muốn trả lời ra sao, rồi dừng.
2. Có mã yêu cầu và ý rõ ràng: chạy cho từng mã

   ```bash
   bash mmo.sh duyet --id R1 --ket-qua dong-y --loi "nguyên văn lời chủ"
   ```

   Kết quả là `dong-y`, `tu-choi`, hoặc `xong` (chỉ cho việc nhờ chủ làm). Claude sẽ hỏi chủ xác nhận, đó là chủ ý để không ai duyệt thay chủ. Ý không rõ, mã không có, hoặc "ok hết" trong khi có khoản chi: hỏi lại trước, không đoán.
3. Có thêm chỉ đạo ("tuần này ưu tiên...", "đừng làm về..."): thêm một dòng nguyên văn kèm ngày vào mục "Chỉ đạo của chủ" trong `so-tay/CEO.md`, rồi ghi vào phần trò chuyện:

   ```bash
   bash mmo.sh noi --tu user --toi ceo <<'HET'
   nguyên văn lời chủ
   HET
   ```

4. Chủ muốn đổi ngân sách, mục tiêu hoặc nhịp làm việc: `bash mmo.sh cau-hinh --ngan-sach N --muc-tieu N --chu-ky PHÚT` (chỉ đưa mục cần đổi).
5. Báo lại một câu. Không bắt đầu lượt làm việc mới trừ khi chủ bảo.
