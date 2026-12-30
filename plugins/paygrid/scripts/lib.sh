# Hàm dùng chung cho mmo.sh và hook.sh.
# Chỉ dùng bash 3.2 + công cụ có sẵn trên macOS, Linux và Git Bash: người dùng không phải cài gì.

SO_CAI=mmo-data/so-cai.js

# sed, awk, tr của macOS báo lỗi khi gặp byte lạ trong chế độ UTF-8: xử lý theo byte cho giống nhau ở mọi máy
export LC_ALL=C

# Runner chạy giờ UTC, "hôm nay" của chủ thì không: mặc định giờ Việt Nam, đổi bằng biến PAYGRID_TZ
noi_chay=may
[ "$GITHUB_ACTIONS" = true ] && noi_chay=github
[ "$CLAUDE_CODE_REMOTE" = true ] && noi_chay=cloud
[ $noi_chay != may ] && export TZ="${PAYGRID_TZ:-ICT-7}"

# Số ký tự (không phải số byte) của một chuỗi UTF-8
dai() { printf '%s' "$1" | tr -d '\200-\277' | wc -c | tr -d ' '; }

now() {
  local t
  t=$(date +%Y-%m-%dT%H:%M:%S%z)
  # +0700 -> +07:00 để mọi trình duyệt đọc được
  printf '%s:%s' "${t%??}" "${t#"${t%??}"}"
}

# Mã hóa chữ để đặt trong chuỗi JSON
esc() {
  local s
  s=$(printf '%s' "$1" | LC_ALL=C tr -d '\000-\010\013-\037\177')
  s=${s//\\/\\\\}
  s=${s//\"/\\\"}
  s=${s//$'\t'/\\t}
  s=${s//$'\n'/\\n}
  printf '%s' "$s"
}

# Mỗi lần chỉ một tiến trình được ghi: nhiều nhân viên AI có thể ghi cùng lúc.
# Trong khóa có tên người giữ. Chỉ phá khóa khi cùng một người giữ quá lâu và tiến trình đó đã chết
# (máy tắt đột ngột...), không phá chỉ vì mình phải xếp hàng lâu.
KHOA=mmo-data/.khoa
ten_khoa="$$.$RANDOM$RANDOM"

khoa() {
  local i=0 giu truoc= gioi_han=${KHOA_CHO:-100}
  while ! mkdir $KHOA 2>/dev/null; do
    giu=
    read -r giu 2>/dev/null <$KHOA/ai
    [ "$giu" = "$truoc" ] || i=0
    truoc=$giu
    i=$((i + 1))
    if [ $i -ge "$gioi_han" ]; then
      # Chưa thấy tên người giữ thường là họ vừa lấy khóa, chưa kịp ghi tên: coi như còn sống.
      # Quá hơn một phút thì phá cả khi còn sống: số tiến trình có thể đã được máy cấp cho chương trình khác.
      if [ $i -ge $((gioi_han * 6 + 600)) ] || { [ -n "$giu" ] && ! kill -0 "${giu%%.*}" 2>/dev/null; }; then
        [ $i -ge $((gioi_han * 6 + 600)) ] && rmdir $KHOA-don 2>/dev/null
        if mkdir $KHOA-don 2>/dev/null; then
          giu=
          read -r giu 2>/dev/null <$KHOA/ai
          [ "$giu" = "$truoc" ] && rm -rf $KHOA
          rmdir $KHOA-don 2>/dev/null
        fi
      fi
    fi
    sleep 0.1
  done
  echo "$ten_khoa" >$KHOA/ai
  trap mo_khoa EXIT
}

mo_khoa() {
  local giu=
  read -r giu 2>/dev/null <$KHOA/ai
  [ "$giu" = "$ten_khoa" ] && rm -rf $KHOA
  trap - EXIT
}

# Các hàm ghi dưới đây phải được gọi khi đang giữ khóa.
ghi_so() { printf 'mmo(%s);\n' "$1" >>"$SO_CAI"; }

ghi_chat() {
  local ngay
  ngay=$(date +%Y-%m-%d)
  if [ ! -f "mmo-data/chat-$ngay.js" ]; then
    ghi_so "{\"t\":\"ngay\",\"d\":\"$ngay\"}"
  fi
  printf 'mmo(%s);\n' "$1" >>"mmo-data/chat-$ngay.js"
}

BAI_HOC_TOI_DA=12

doc_bai_hoc() { # doc_bai_hoc <nghề>... : các bài học mới nhất, mỗi bài một dòng
  local n
  for n in "$@"; do
    [ -f "so-tay/bai-hoc/$n.md" ] && grep '^- ' "so-tay/bai-hoc/$n.md" | tail -n $BAI_HOC_TOI_DA
  done
  return 0
}
