#!/usr/bin/env bash
# Bấm đúp để CEO làm việc liên tục. Đóng cửa sổ này (hoặc Ctrl+C) để dừng.
GIAY=__GIAY__
cd "$(dirname "$0")" || exit 1
export PATH="$HOME/.local/bin:$HOME/.claude/local:/opt/homebrew/bin:/usr/local/bin:$PATH"

if ! command -v claude >/dev/null 2>&1; then
  echo "Chưa tìm thấy Claude Code bản dòng lệnh trên máy này. Mở Terminal, dán dòng sau rồi nhấn Enter:"
  echo
  echo "  curl -fsSL https://claude.ai/install.sh | bash"
  echo
  echo "Cài xong, gõ claude để đăng nhập một lần, rồi bấm đúp lại file này."
  read -r -p "Nhấn Enter để đóng..."
  exit 1
fi

# Giữ máy không ngủ trong lúc cửa sổ này mở (macOS / Linux có systemd)
if command -v caffeinate >/dev/null 2>&1; then
  caffeinate -i -w $$ &
elif command -v systemd-inhibit >/dev/null 2>&1 && [ -z "$MMO_THUC" ]; then
  if systemd-inhibit --what=idle true 2>/dev/null; then
    MMO_THUC=1 exec systemd-inhibit --what=idle --why="CEO MMO" "$0"
  fi
fi
command -v open >/dev/null 2>&1 && open BAO-CAO.html

while :; do
  echo "[$(date '+%d/%m %H:%M')] CEO bắt đầu một lượt làm việc..."
  if claude -p "/paygrid:luot" </dev/null 2>mmo-data/loi.txt; then
    cho=$GIAY
  else
    # Thường là hết hạn mức sử dụng hoặc mất mạng: nghỉ ít nhất 30 phút rồi thử lại
    cho=$((GIAY > 1800 ? GIAY : 1800))
    echo "Lượt này không chạy được (có thể hết hạn mức, mất mạng hoặc chưa đăng nhập)."
  fi
  cat mmo-data/loi.txt >&2
  # Lưu sổ vào repository, kể cả khi lượt vừa rồi dừng giữa chừng
  if git remote get-url origin >/dev/null 2>&1; then bash mmo.sh dong-bo; fi
  if grep -q "has not been trusted" mmo-data/loi.txt; then
    echo
    echo "Thư mục này chưa được tin cậy nên CEO không được phép làm gì."
    echo "Hãy mở Claude Code trong thư mục này một lần, chọn đồng ý tin cậy, rồi bấm đúp lại file này."
    read -r -p "Nhấn Enter để đóng..."
    exit 1
  fi
  echo "[$(date '+%d/%m %H:%M')] Nghỉ $((cho / 60)) phút. Đóng cửa sổ này để dừng hẳn."
  sleep "$cho"
done
