#!/usr/bin/env bash
# Hook của Claude Code: ghi nguyên văn việc CEO giao và báo cáo của nhân viên AI,
# và đưa bài học đã đúc kết cho nhân viên khi họ bắt đầu việc.
# Dữ liệu hook gửi vào vốn đã là JSON nên được bọc lại nguyên trạng; báo cáo tự đọc các trường cần thiết.
# Hook không bao giờ được làm hỏng phiên làm việc: có lỗi gì cũng thoát 0 và im lặng.

here=$(cd "$(dirname "$0")" && pwd)
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
[ -f mmo-data/so-cai.js ] || exit 0
. "$here/lib.sh"

raw=$(tr -d '\r\n')
case $raw in
  '{'*'}') ;;
  *) exit 0 ;;
esac
# Tác vụ nội bộ của Claude Code, không phải nhân viên AI
case $raw in
  *'"agent_type":""'*) exit 0 ;;
esac

phien=$(printf '%s' "$raw" | sed -n 's/^{"session_id":"\([^"]*\)".*/\1/p')
case $raw in
  # Đánh dấu phiên nào đang do vòng lặp điều khiển, phiên nào có chủ ngồi trước máy
  *'"hook_event_name":"UserPromptSubmit"'*)
    case $raw in
      *'"prompt":"'*'/paygrid:luot'* | *'"prompt":"/paygrid:run'*) printf '%s' "$phien" >mmo-data/.mot-minh ;;
      *'<task-notification>'*) ;; # nhân viên chạy nền báo về, không phải chủ gõ
      *) [ "$(cat mmo-data/.mot-minh 2>/dev/null)" = "$phien" ] && rm -f mmo-data/.mot-minh ;;
    esac
    exit 0
    ;;
  # Không có ai bấm hộp hỏi quyền: từ chối ngay kèm chỉ dẫn, thay vì để vòng lặp đứng chờ cả đêm
  *'"hook_event_name":"PermissionRequest"'*)
    if [ -n "$phien" ] && [ "$(cat mmo-data/.mot-minh 2>/dev/null)" = "$phien" ]; then
      loi_nhan="CEO đang chạy một mình, không có chủ để bấm cho phép. Bash chỉ chạy được từng lệnh bash mmo.sh riêng lẻ (không cd, không nối lệnh, không python). Sửa file trong so-tay/ và du-an/ bằng công cụ Edit hoặc Write. Việc chỉ chủ được làm hoặc cần quyền khác: ghi yêu cầu bằng bash mmo.sh xin --loai viec, rồi làm việc khác."
      printf '{"hookSpecificOutput":{"hookEventName":"PermissionRequest","decision":{"behavior":"deny","message":"%s"}}}\n' "$(esc "$loi_nhan")"
    fi
    exit 0
    ;;
esac

# Nhân viên bắt đầu việc: nạp bài học của những lần trước vào đầu họ
case $raw in
  *'"hook_event_name":"SubagentStart"'*)
    nghe=$(printf '%s' "$raw" | sed -n 's/.*"agent_type":"\([^"]*\)".*/\1/p')
    nghe=${nghe##*:}
    case $nghe in '' | *[!A-Za-z0-9-]*) exit 0 ;; esac
    bai=$(doc_bai_hoc chung "$nghe")
    loi_dan="Bạn đang làm cho công ty của CEO MMO. Nếu việc này cho ra một bài học có bằng chứng thật (con số, phản hồi của khách, thứ đã thử mà hỏng), thêm một dòng cuối báo cáo: BÀI HỌC: <bài học>; bằng chứng: <bằng chứng>. Không có thì bỏ qua, đừng nặn ra."
    [ -n "$bai" ] && loi_dan="Bài học từ những lần làm trước của công ty. Áp dụng khi hợp hoàn cảnh; thấy bài nào không còn đúng thì nói rõ trong báo cáo:
$bai

$loi_dan"
    printf '{"hookSpecificOutput":{"hookEventName":"SubagentStart","additionalContext":"%s"}}\n' "$(esc "$loi_dan")"
    exit 0
    ;;
esac

khoa
ghi_chat "{\"t\":\"hook\",\"ts\":\"$(now)\",\"raw\":$raw}" 2>/dev/null
mo_khoa
exit 0
