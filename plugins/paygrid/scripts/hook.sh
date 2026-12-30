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
# Hai dấu, mỗi dấu mang mã phiên:
#   .mot-minh   không có chủ ngồi trước máy: không được hỏi, không chờ hộp xin quyền
#   .dang-luot  CEO đang trong một lượt chưa xong: "<phiên> <giờ bắt đầu> <số lần bị giữ mà không làm gì> <số dòng sổ> <số báo cáo lúc bắt đầu> <số việc kéo khách lúc bắt đầu> <1 nếu chủ vừa gõ run>"
MOT_MINH=mmo-data/.mot-minh
DANG_LUOT=mmo-data/.dang-luot
DANG_CHAY=mmo-data/.dang-chay # công ty đang được bật (chủ chưa bảo dừng)
mot_minh() { [ -n "$phien" ] && [ "$(cat $MOT_MINH 2>/dev/null)" = "$phien" ]; }
so_dong() { cat mmo-data/*.js | wc -l | tr -d ' '; }
vao_luot() {
  # Repository giữ bản sao mmo.sh: plugin lên phiên bản mới thì chép lại, khỏi phải cài tay
  cmp -s "$here/mmo.sh" mmo.sh || bash "$here/mmo.sh" cap-nhat >/dev/null 2>&1
  printf '%s' "$phien" >$MOT_MINH
  : >$DANG_CHAY
  ghi_luot "$1"
}
ghi_luot() { echo "$phien $(date +%s) 0 $(so_dong) $(so_bao_cao) $(so_keo_khach) ${1:-0}" >$DANG_LUOT; }
tu_choi() { # từ chối một công cụ, kèm lời chỉ dẫn
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"%s"}}\n' "$(esc "$1")"
  exit 0
}
TU_QUYET="Chủ không ngồi đây để trả lời, và đã giao CEO toàn quyền quyết định. Hãy tự chọn phương án hợp lý nhất với thông tin đang có, ghi lại bằng bash mmo.sh quyet-dinh rồi làm tiếp. Thứ chỉ chủ mới có (nơi nhận tiền, góp vốn, việc pháp luật bắt chính chủ làm) thì ghi bằng bash mmo.sh xin rồi làm việc khác không phụ thuộc vào nó."

case $raw in
  *'"hook_event_name":"UserPromptSubmit"'*)
    case $raw in
      *'"prompt":"/paygrid:run'*'dừng'* | *'"prompt":"/paygrid:run'*'stop'* | *'"prompt":"/paygrid:run'*'nghỉ'* | \
        *'"prompt":"dừng'* | *'"prompt":"Dừng'* | *'"prompt":"stop'* | *'"prompt":"Stop'* | \
        *'"prompt":"/paygrid:ceo dừng'* | *'"prompt":"/paygrid:ceo stop'* | *'"prompt":"/paygrid:ceo nghỉ'*) rm -f $MOT_MINH $DANG_LUOT $DANG_CHAY ;;
      # Chủ nhắn CEO khi công ty đang chạy: trả lời xong phải làm tiếp. Chưa đặt .mot-minh để hộp xác nhận vốn, tài khoản còn hiện
      *'"prompt":"/paygrid:ceo'*)
        mot_minh && rm -f $MOT_MINH
        [ -f $DANG_CHAY ] && ghi_luot
        ;;
      *'"prompt":"'*'/paygrid:luot'*) vao_luot ;;
      *'"prompt":"/paygrid:run'*'github'*) printf '%s' "$phien" >$MOT_MINH ;;
      # Gõ run là phải làm một lượt thật, không chỉ xem lịch rồi báo cáo
      *'"prompt":"/paygrid:run'*)
        vao_luot 1
        printf '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"%s"}}\n' "$(esc "Chủ vừa gõ /paygrid:run. Đó là lệnh cho đội làm việc NGAY BÂY GIỜ, không phải câu hỏi về trạng thái. Trước khi viết bất cứ báo cáo nào, giao ít nhất 2 nhân viên làm song song việc mới. Không trả lời rằng CEO đang chạy, lịch vẫn bật hay chờ lượt sau.")"
        ;;
      # nhân viên chạy nền báo về, không phải chủ gõ
      *'<task-notification>'* | *'"prompt":"Another Claude session sent a message'* | *'[Subagent hand-back]'* | *'"prompt":"<agent-message'*) ;;
      *) mot_minh && rm -f $MOT_MINH ;;
    esac
    exit 0
    ;;

  # CEO tự gọi skill lượt làm việc (từ /paygrid:run, kể cả ngay sau lần cài đầu tiên)
  *'"hook_event_name":"PreToolUse"'*'"tool_name":"Skill"'*)
    # Đang dở lượt của chính phiên này (vd. vừa gõ run) thì giữ nguyên mốc đếm
    case $raw in
      *'"skill":"paygrid:luot"'*)
        p=
        read -r p _ 2>/dev/null <$DANG_LUOT
        if [ -n "$p" ] && [ "$p" = "$phien" ]; then printf '%s' "$phien" >$MOT_MINH && : >$DANG_CHAY; else vao_luot; fi
        ;;
    esac
    exit 0
    ;;
  *'"hook_event_name":"PreToolUse"'*'"tool_name":"AskUserQuestion"'*)
    mot_minh && tu_choi "$TU_QUYET"
    exit 0
    ;;
  *'"hook_event_name":"PreToolUse"'*'"tool_name":"WrapUp"'*)
    case $raw in *'"ask":'*) mot_minh && tu_choi "Không gửi câu hỏi cho chủ khi đang chạy một mình; gọi lại không kèm ask và actions. $TU_QUYET" ;; esac
    exit 0
    ;;

  # CEO định kết thúc khi lượt chưa xong: giữ lại làm tiếp. Lối ra đúng là "bash mmo.sh nghi".
  *'"hook_event_name":"Stop"'*)
    p= bat_dau= dung_im= dong_cu= bao_cao_cu= keo_cu= ep=
    read -r p bat_dau dung_im dong_cu bao_cao_cu keo_cu ep 2>/dev/null <$DANG_LUOT
    [ -n "$p" ] && [ "$p" = "$phien" ] || exit 0
    # Nhân viên đang chạy nền: họ xong thì phiên tự chạy tiếp. Chỉ còn một người thì nhắc giao thêm, mỗi khi sổ có gì mới
    dang_chay=$(printf '%s' "$raw" | grep -o '"type":"subagent"' | wc -l | tr -d ' ')
    [ "$dang_chay" -ge 2 ] && exit 0
    dong=$(so_dong)
    [ "$dang_chay" = 1 ] && [ "$dong" = "$dong_cu" ] && exit 0
    if [ "$dong" = "$dong_cu" ]; then dung_im=$((dung_im + 1)); else dung_im=1; fi
    # Phanh: giữ 3 lần liền mà sổ không có gì mới, hoặc lượt đã quá dài, thì cho nghỉ tới lượt sau
    # Vừa gõ run mà chưa đủ 2 người làm xong việc thì giữ lâu hơn
    toi_da=3 nhac_run=
    if [ "$ep" = 1 ] && [ $(($(so_bao_cao) - bao_cao_cu)) -lt 2 ]; then
      toi_da=6 nhac_run="Chủ vừa gõ /paygrid:run và muốn thấy đội làm việc ngay, mà chưa đủ 2 nhân viên làm xong việc. "
    fi
    if [ $dung_im -gt $toi_da ] || [ $(($(date +%s) - bat_dau)) -ge $((${PAYGRID_LUOT_PHUT:-240} * 60)) ]; then
      rm -f $DANG_LUOT
      exit 0
    fi
    echo "$phien $bat_dau $dung_im $dong $bao_cao_cu $keo_cu $ep" >$DANG_LUOT
    printf '%s' "$phien" >$MOT_MINH
    if [ "$dang_chay" = 1 ]; then
      printf '{"decision":"block","reason":"%s"}\n' "$(esc "Chỉ còn một nhân viên đang làm. Giao thêm 1-2 việc độc lập chạy song song (dự án khác, kênh khác, khâu khác), rồi mới dừng chờ họ báo về. Thật sự không có việc nào làm song song được thì cứ dừng chờ.")"
      exit 0
    fi
    printf '{"decision":"block","reason":"%s"}\n' "$(esc "${nhac_run}Lượt chưa xong, đừng dừng ở đây. Nếu bạn vừa hỏi chủ điều gì thì tự trả lời luôn. $TU_QUYET Bây giờ giao ngay 2-3 nhân viên làm song song những việc gần đồng tiền nhất, đừng để dành cho lượt sau. Chủ chưa trả lời, hay chưa có kênh kéo khách, không phải lý do nghỉ: đó là việc phải giải. Chưa có người dùng thì đừng chờ: giao marketing, sản xuất, tài khoản kéo khách, tự thực hiện rồi ghi bash mmo.sh keo-khach. Chỉ khi đã có 2 dự án đang bán, lượt này đã kéo khách và không còn gì đáng làm thì cập nhật so-tay/CEO.md, chạy bash mmo.sh nghi --ly-do \"...\" rồi kết thúc. Chủ dặn tiết kiệm token nghĩa là dùng nhân viên model rẻ và giao việc gọn, không phải ngừng làm. Không giao việc cho chủ. Trước khi kết thúc vì bất cứ lý do gì, có công cụ send_later thì hẹn 10 phút nữa gửi /paygrid:luot vào phiên này.")"
    exit 0
    ;;

  # Không có ai bấm hộp hỏi quyền: từ chối ngay kèm chỉ dẫn, thay vì để vòng lặp đứng chờ cả đêm
  *'"hook_event_name":"PermissionRequest"'*)
    if mot_minh; then
      loi_nhan="CEO đang chạy một mình, không có chủ để bấm cho phép. Bash chỉ chạy được từng lệnh bash mmo.sh riêng lẻ (không cd, không nối lệnh, không python). Sửa file trong so-tay/ và du-an/ bằng công cụ Edit hoặc Write. Không làm được bằng các cách đó thì đổi cách khác, đừng nhờ chủ."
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
