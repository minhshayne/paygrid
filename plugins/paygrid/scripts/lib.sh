# Hàm dùng chung cho mmo.sh và hook.sh.
# Chỉ dùng bash 3.2 + công cụ có sẵn trên macOS, Linux và Git Bash: người dùng không phải cài gì.

SO_CAI=mmo-data/so-cai.js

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
khoa() {
  local i=0
  while ! mkdir mmo-data/.khoa 2>/dev/null; do
    i=$((i + 1))
    if [ $i -ge 100 ]; then
      # Khóa bị bỏ lại từ tiến trình đã chết (máy tắt đột ngột...)
      rmdir mmo-data/.khoa 2>/dev/null
      i=0
    fi
    sleep 0.1
  done
  trap 'rmdir mmo-data/.khoa 2>/dev/null' EXIT
}

mo_khoa() {
  rmdir mmo-data/.khoa 2>/dev/null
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
