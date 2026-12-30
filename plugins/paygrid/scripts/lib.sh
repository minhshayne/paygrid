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
# Khóa là một file mang tên người giữ, tạo bằng chế độ không ghi đè của bash. Đừng đổi sang mkdir:
# mkdir của Ubuntu 26.04 (bản Rust) có lúc báo thành công cho hai tiến trình cùng tạo một thư mục.
# Chỉ phá khóa khi người giữ đã chết (máy tắt đột ngột...), không phá chỉ vì mình phải xếp hàng lâu.
KHOA=mmo-data/.khoa-ghi
ten_khoa="$$.$RANDOM$RANDOM"

gianh() { (set -C; echo "$ten_khoa" >"$1") 2>/dev/null; }
nguoi_giu() { giu=; read -r giu 2>/dev/null <$KHOA; }

khoa() {
  local i=0 giu truoc= gioi_han=${KHOA_CHO:-100} qua_lau
  while ! gianh $KHOA; do
    nguoi_giu
    [ "$giu" = "$truoc" ] || i=0
    truoc=$giu
    i=$((i + 1))
    # Quá hơn một phút thì phá cả khi có vẻ còn sống: số tiến trình có thể đã được máy cấp cho chương trình khác
    qua_lau=
    [ $i -ge $((gioi_han * 6 + 600)) ] && qua_lau=1
    if [ -n "$qua_lau" ] || { [ $i -ge "$gioi_han" ] && [ -n "$giu" ] && ! kill -0 "${giu%%.*}" 2>/dev/null; }; then
      [ -n "$qua_lau" ] && rm -f $KHOA-don
      if gianh $KHOA-don; then
        nguoi_giu
        [ "$giu" = "$truoc" ] && rm -f $KHOA
        rm -f $KHOA-don
      fi
    fi
    sleep 0.1
  done
  trap mo_khoa EXIT
}

mo_khoa() {
  local giu
  nguoi_giu
  [ "$giu" = "$ten_khoa" ] && rm -f $KHOA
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

so_bao_cao() { cat mmo-data/chat-*.js 2>/dev/null | grep -c '"hook_event_name":"SubagentStop"'; } # nhân viên đã báo cáo mấy lần

so_keo_khach() { grep -c '^mmo({"t":"keokhach"' mmo-data/so-cai.js; } # việc kéo khách đã làm

BAI_HOC_TOI_DA=12

doc_bai_hoc() { # doc_bai_hoc <nghề>... : các bài học mới nhất, mỗi bài một dòng
  local n
  for n in "$@"; do
    [ -f "so-tay/bai-hoc/$n.md" ] && grep '^- ' "so-tay/bai-hoc/$n.md" | tail -n $BAI_HOC_TOI_DA
  done
  return 0
}
