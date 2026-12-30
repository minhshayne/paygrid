#!/usr/bin/env bash
# Hook của Claude Code: ghi nguyên văn việc CEO giao và báo cáo của nhân viên AI.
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

khoa
ghi_chat "{\"t\":\"hook\",\"ts\":\"$(now)\",\"raw\":$raw}" 2>/dev/null
mo_khoa
exit 0
