#!/usr/bin/env bash
# Sổ sách của CEO MMO. Mọi con số và quyết định trong báo cáo đều đi qua file này.
# Chạy trong thư mục làm việc:  bash mmo.sh <lệnh> [--tham-số giá-trị ...]
# Nội dung dài đưa qua stdin:    bash mmo.sh noi --tu ceo --toi user <<'HET' ... HET

here=$(cd "$(dirname "$0")" && pwd)
if [ -f "$here/lib.sh" ]; then . "$here/lib.sh"; else . "$here/mmo-data/lib.sh"; fi

loi() { printf 'LỖI: %s\n' "$*" >&2; exit 1; }

huong_dan() {
  cat <<'H'
Lệnh (chạy trong thư mục làm việc):
  tinh-hinh                                   Tóm tắt tiền, dự án, việc đang chờ chủ
  noi --tu AI --toi AI  <<nội dung            Ghi một câu trao đổi (AI: ceo, user, y-tuong, ...)
  quyet-dinh --tieu-de T [--du-an ID] <<lý do Ghi một quyết định
  du-an --id ID --ten T --trang-thai TT [--ghi-chu G]
        TT: y-tuong | dang-lam | dang-ban | tam-dung | dung
  keo-khach --du-an ID --kenh K --link URL <<đã làm gì, đo bằng gì
        Ghi một việc ĐÃ LÀM để người lạ biết tới sản phẩm. URL là nơi việc đó đã ra ngoài; bản nháp không tính.
  dang-web --du-an ID                         Đăng thư mục du-an/ID/web/ lên mạng, không cần tài khoản. Chạy lại để cập nhật
  go-web --du-an ID                           Gỡ trang đó xuống
  luot-xem --du-an ID                         Xem số người vào trang đã đăng (7 ngày gần nhất)
  xin --loai viec --vi nhan-tien|phap-ly --tieu-de T [--du-an ID] <<hướng dẫn
        Nhờ chủ một việc. Chỉ hai loại này: nơi nhận tiền, hoặc việc pháp luật bắt chính chủ làm.
  xin --loai von --so-tien N --tieu-de T [--du-an ID] <<lý do    Xin chủ góp thêm vốn vào quỹ
  bai-hoc --cho NGHỀ --bang-chung BC <<bài học
        Dạy cho nhân viên về sau. NGHỀ: chung (mọi người), ceo, y-tuong, marketing, sale, ...
  thu --so-tien N --du-an ID --noi-dung ND --bang-chung BC [--goc "12.5 USD"] [--ngay YYYY-MM-DD]
  chi --so-tien N --du-an ID --noi-dung ND [--ngay YYYY-MM-DD]
        CEO toàn quyền chi trong quỹ. Ghi TRƯỚC khi trả tiền; bị từ chối nếu quỹ không đủ.
  huy --id M1 --ly-do L                       Hủy một dòng thu/chi ghi nhầm
  nghi --ly-do L                              Kết thúc lượt. Chỉ được khi lượt này đã có người làm việc và có việc kéo khách mới (đã có nơi nhận tiền thì thêm: 2 dự án đang bán)
  dong-bo                                     Lưu sổ vào repository của chủ và nhận phần mới từ nơi khác
  xuat                                        Báo cáo thành một file mang theo dữ liệu
Chỉ chủ mới được quyết định (Claude sẽ hỏi lại trước khi chạy):
  duyet --id R1 --ket-qua dong-y|tu-choi|xong [--loi "nguyên văn lời chủ"]
  von --so-tien N                             Chủ góp thêm vốn vào quỹ
  rut --so-tien N                             Chủ rút tiền khỏi quỹ
  cau-hinh [--ten T] [--muc-tieu N] [--chu-ky PHÚT] [--nhan-tien "VCB 0123456789 NGUYEN VAN A"]
Mọi số tiền là VND, chỉ gồm chữ số.
H
}

# ---------- đọc tham số ----------
lenh=${1:-huong-dan}
[ $# -gt 0 ] && shift
tu= toi= tieu_de= du_an= id= ten= trang_thai= ghi_chu= loai= so_tien= noi_dung= bang_chung=
kenh= link= vi= goc= ngay= ly_do= ket_qua= loi_chu= muc_tieu= chu_ky= cho= von= nhan_tien=
while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || loi "thiếu giá trị cho $1"
  case $1 in
    --tu) tu=$2 ;; --toi) toi=$2 ;; --tieu-de) tieu_de=$2 ;; --du-an) du_an=$2 ;; --id) id=$2 ;;
    --ten) ten=$2 ;; --trang-thai) trang_thai=$2 ;; --ghi-chu) ghi_chu=$2 ;; --loai) loai=$2 ;;
    --so-tien) so_tien=$2 ;; --noi-dung) noi_dung=$2 ;; --bang-chung) bang_chung=$2 ;;
    --kenh) kenh=$2 ;; --link) link=$2 ;; --vi) vi=$2 ;; --goc) goc=$2 ;; --ngay) ngay=$2 ;; --cho) cho=$2 ;; --von) von=$2 ;; --ly-do) ly_do=$2 ;;
    --ket-qua) ket_qua=$2 ;; --loi) loi_chu=$2 ;; --nhan-tien) nhan_tien=$2 ;;
    --muc-tieu) muc_tieu=$2 ;; --chu-ky) chu_ky=$2 ;;
    *) loi "không hiểu tham số $1 (xem: bash mmo.sh huong-dan)" ;;
  esac
  shift 2
done

# ---------- tiện ích ----------
can() { # can <tên tham số> <giá trị>
  [ -n "$2" ] || loi "thiếu --$1"
}

la_so() { # số nguyên dương hoặc 0, tối đa 15 chữ số, không có số 0 ở đầu
  case $2 in
    '' | *[!0-9]*) loi "--$1 phải là số nguyên VND, chỉ gồm chữ số (ví dụ 150000), nhận được: '$2'" ;;
    0) ;;
    0*) loi "--$1 không được bắt đầu bằng số 0" ;;
  esac
  [ ${#2} -le 15 ] || loi "--$1 quá lớn"
}

la_id() {
  case $2 in
    '' | *[!a-z0-9-]*) loi "--$1 chỉ gồm chữ thường không dấu, số và dấu gạch ngang, nhận được: '$2'" ;;
  esac
}

la_ma() { # mã do sổ cấp: R1, M12...
  case $2 in
    [A-Z][0-9]*) case ${2#?} in *[!0-9]*) loi "--$1 không hợp lệ: '$2'" ;; esac ;;
    *) loi "--$1 không hợp lệ: '$2' (ví dụ đúng: R1)" ;;
  esac
}

la_ngay() {
  case $1 in
    [0-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]) ;;
    *) loi "--ngay phải có dạng YYYY-MM-DD" ;;
  esac
  [[ $1 > $(date +%Y-%m-%d) ]] && loi "--ngay không được ở tương lai"
  return 0
}

than_bai() { # nội dung từ stdin, bắt buộc
  [ -t 0 ] && loi "thiếu nội dung: đưa vào bằng <<'HET' ... HET"
  local s
  s=$(cat)
  [ -n "${s//[[:space:]]/}" ] || loi "nội dung trống"
  printf '%s' "$s"
}

# Lấy giá trị một trường ở dòng cuối cùng khớp mẫu. Trường chữ đã mã hóa nên không thể giả dạng "khóa":
so_cua() { # so_cua <khóa>  (đọc các dòng từ stdin)
  sed -n "s/.*\"$1\":\([0-9][0-9]*\).*/\1/p" | tail -n 1
}

cau_hinh_chu() { grep '^mmo({"t":"cauhinh"' "$SO_CAI" | tail -n 1; }
cau_hinh_so() { grep '^mmo({"t":"cauhinh"' "$SO_CAI" | so_cua "$1"; }

tong() { # tong thu|chi|von|rut [tiền tố ngày] : cộng các dòng chưa bị hủy
  awk -v loai="$1" -v ngay="$2" '
    function chu(k,  a) { if (match($0, "\"" k "\":\"[^\"]*\"")) { a = substr($0, RSTART, RLENGTH); sub("^\"" k "\":\"", "", a); sub("\"$", "", a); return a } return "" }
    NR == FNR { if (index($0, "mmo({\"t\":\"huy\"") == 1) bo[chu("id")] = 1; next }
    index($0, "mmo({\"t\":\"" loai "\"") == 1 && !(chu("id") in bo) {
      if (ngay != "" && index(chu("ngay"), ngay) != 1) next
      if (match($0, /"so_tien":[0-9]+/)) s += substr($0, RSTART + 10, RLENGTH - 10)
    }
    END { printf "%.0f\n", s }' "$SO_CAI" "$SO_CAI"
}

quy() { # tiền CEO đang được toàn quyền dùng: vốn chủ góp + doanh thu đã về - đã chi - chủ đã rút
  echo $(($(tong von) + $(tong thu) - $(tong chi) - $(tong rut)))
}

ghi_von() { # ghi_von von|rut <số tiền> <mã yêu cầu> (gọi khi giữ khóa)
  id=$(ma_moi V 'von|rut')
  ghi_so "{\"t\":\"$1\",\"id\":\"$id\",\"ts\":\"$(now)\",\"ngay\":\"$(date +%Y-%m-%d)\",\"so_tien\":$2,\"yeu_cau\":\"$3\"}"
}

ma_moi() { # ma_moi <chữ cái> <mẫu loại> : D1, D2... (gọi khi giữ khóa)
  local n
  n=$(grep -cE "^mmo\(\{\"t\":\"($2)\"" "$SO_CAI")
  printf '%s%s' "$1" $((n + 1))
}

co_du_an() {
  grep -q "^mmo({\"t\":\"duan\",\"id\":\"$1\"" "$SO_CAI" ||
    loi "chưa có dự án '$1'. Tạo trước bằng: bash mmo.sh du-an --id $1 --ten \"...\" --trang-thai y-tuong"
}

du_an_tuy_chon() {
  [ -z "$du_an" ] && return 0
  la_id du-an "$du_an"
  co_du_an "$du_an"
}

can_thu_muc() {
  [ -f "$SO_CAI" ] || loi "thư mục này chưa được cài đặt. Hãy chạy /paygrid:run trước."
}

chep_file() { # chép/cập nhật các file của plugin vào thư mục làm việc
  [ -f "$here/lib.sh" ] || loi "lệnh này phải chạy từ bản trong plugin"
  local phut
  phut=$(cau_hinh_so chu_ky)
  cp "$here/lib.sh" mmo-data/lib.sh &&
    cp "$here/mmo.sh" mmo.sh &&
    cp "$here/../assets/luat-choi.md" mmo-data/luat-choi.md &&
    cp "$here/../assets/BAO-CAO.html" BAO-CAO.html || loi "không chép được file vào thư mục này"
  sed "s/__GIAY__/$((${phut:-30} * 60))/" "$here/../assets/CHAY-247.command" >CHAY-247.command
  sed "s/__GIAY__/$((${phut:-30} * 60))/" "$here/../assets/CHAY-247.bat" >CHAY-247.bat
  chmod +x CHAY-247.command mmo.sh 2>/dev/null
  return 0
}

kho_git() { # thư mục làm việc phải là gốc của một kho git có origin
  command -v git >/dev/null 2>&1 && git remote get-url origin >/dev/null 2>&1 && [ -z "$(git rev-parse --show-prefix 2>/dev/null)" ]
}

chan_kho_cong_khai() { # sổ có số tài khoản và doanh thu của chủ
  local url ten_kho
  url=$(git remote get-url origin)
  case $url in *github.com* | *127.0.0.1* | *localhost*) ;; *) return 0 ;; esac
  ten_kho=$(printf '%s' "$url" | sed -n 's|.*[:/]\([^/:]*/[^/]*\)$|\1|p' | sed 's/\.git$//')
  curl -fsS -m 10 "https://api.github.com/repos/$ten_kho" 2>/dev/null | grep -q '"private": *false' &&
    loi "kho GitHub $ten_kho đang CÔNG KHAI, ai cũng xem được sổ sách và số tài khoản. Chủ cần chuyển kho sang Private rồi chạy lại."
  return 0
}

# ---------- đăng web ----------
# deed.page: AI đăng thẳng, không cần tài khoản hay email. Lần đầu trả về một chìa khóa để sửa/gỡ trang sau này.
WEB_API=${PAYGRID_WEB_API:-https://deed.page}
CHIA_KHOA=mmo-data/chia-khoa.txt
lay_khoa() { awk -F '\t' -v k="$1" '$1 == k { print $2; exit }' $CHIA_KHOA 2>/dev/null; }
cat_khoa() { (umask 077; printf '%s\t%s\n' "$1" "$2" >>$CHIA_KHOA); }
goi_web() { # goi_web <tham số curl...> : chìa khóa đi qua stdin để không hiện trong danh sách tiến trình
  local k
  k=$(lay_khoa web)
  printf '%s' "${k:+header = \"Authorization: Bearer $k\"}" | curl -sS -m 90 -K - -H 'X-Client: paygrid' "$@" 2>&1
}
che_khoa() { sed 's/deed_tok_[A-Za-z0-9_-]*/***/g' | cut -c1-400; }
dang_cho() { # đã có yêu cầu cùng loại chưa được trả lời?
  awk -v v="\"vi\":\"$1\"" '
    function ma() { match($0, /"id":"[^"]*"/); return substr($0, RSTART + 6, RLENGTH - 7) }
    index($0, "mmo({\"t\":\"xin\"") == 1 && index($0, v) { c[ma()] = 1 }
    index($0, "mmo({\"t\":\"duyet\"") == 1 { delete c[ma()] }
    END { for (i in c) exit 0; exit 1 }' "$SO_CAI"
}

them_dong() { # them_dong <file> <dòng> : thêm nếu chưa có
  grep -qxF "$2" "$1" 2>/dev/null || printf '%s\n' "$2" >>"$1"
}

# Hai nơi cùng ghi: giữ sổ của kho chung, nối phần mới của mình vào sau và đánh lại mã để không trùng (M5 của hai bên)
noi_so() { # noi_so <sổ của kho> <các dòng mới của mình>
  awk '
    function chu(k,  a) { if (match($0, "\"" k "\":\"[^\"]*\"")) { a = substr($0, RSTART + length(k) + 4, RLENGTH - length(k) - 5); return a } return "" }
    function thay(k, moi) { match($0, "\"" k "\":\"[^\"]*\""); $0 = substr($0, 1, RSTART - 1) "\"" k "\":\"" moi "\"" substr($0, RSTART + RLENGTH) }
    BEGIN { nhom["quyetdinh"] = "D"; nhom["xin"] = "R"; nhom["thu"] = nhom["chi"] = "M"; nhom["von"] = nhom["rut"] = "V"; nhom["baihoc"] = "B" }
    { t = chu("t") }
    NR == FNR { if (t in nhom) n[nhom[t]]++; if (t == "ngay") co[$0] = 1; print; next }
    t == "ngay" && ($0 in co) { next }
    {
      if (t in nhom) {
        cu = chu("id"); moi = nhom[t] (++n[nhom[t]]); doi[cu] = moi
        if (cu != moi) { thay("id", moi); print "Đổi mã " cu " thành " moi " vì trùng với nơi khác; sửa lại nếu sổ tay có nhắc mã cũ." >"/dev/stderr" }
      } else if ((t == "huy" || t == "duyet") && (chu("id") in doi)) thay("id", doi[chu("id")])
      if (chu("yeu_cau") in doi) thay("yeu_cau", doi[chu("yeu_cau")])
      print
    }' "$1" "$2"
}

luu_lai() { # ghi nhận mọi thay đổi trong các file của CEO, không đụng file khác của kho
  local f
  set --
  for f in mmo-data so-tay du-an .claude/settings.json .github/workflows/paygrid.yml .gitignore .gitattributes mmo.sh BAO-CAO.html CHAY-247.command CHAY-247.bat; do
    [ -e "$f" ] && [ -n "$(git status --porcelain -- "$f")" ] && set -- "$@" "$f"
  done
  [ $# -eq 0 ] && return 0
  git add -A -- "$@" && git commit -q -m "Sổ CEO $(date '+%Y-%m-%d %H:%M')" -- "$@"
}

tron() { # trộn FETCH_HEAD vào nhánh hiện tại (gọi khi giữ khóa, sau luu_lai)
  local chung n f
  git merge-base --is-ancestor FETCH_HEAD HEAD && return 0
  git merge-base --is-ancestor HEAD FETCH_HEAD && { git merge -q --ff-only FETCH_HEAD; return; }
  chung=$(git merge-base HEAD FETCH_HEAD) || return 1
  n=$(git show "$chung:$SO_CAI" 2>/dev/null | wc -l | tr -d ' ')
  tail -n +$((n + 1)) "$SO_CAI" >mmo-data/.cua-minh
  git show "FETCH_HEAD:$SO_CAI" >mmo-data/.cua-kho 2>/dev/null
  git merge -q --no-commit --no-ff -X ours FETCH_HEAD >/dev/null 2>&1
  git rev-parse -q --verify MERGE_HEAD >/dev/null || return 1
  git diff --name-only --diff-filter=U | while IFS= read -r f; do git add -A -- "$f"; done
  if [ -s mmo-data/.cua-kho ]; then
    noi_so mmo-data/.cua-kho mmo-data/.cua-minh >mmo-data/.moi && cat mmo-data/.moi >"$SO_CAI"
  fi
  rm -f mmo-data/.cua-minh mmo-data/.cua-kho mmo-data/.moi
  git add -- "$SO_CAI" && git commit -q -m "Gộp sổ CEO từ hai nơi"
}

# ---------- lệnh ----------
case $lenh in
  huong-dan | -h | --help) huong_dan ;;

  khoi-tao)
    if [ -f "$SO_CAI" ]; then
      chep_file
      echo "Thư mục đã cài từ trước: đã cập nhật file báo cáo, giữ nguyên toàn bộ dữ liệu và cấu hình."
      exit 0
    fi
    [ "$PWD" = "$HOME" ] && loi "đừng cài thẳng vào thư mục cá nhân; hãy tạo một thư mục riêng"
    can ten "$ten"
    la_so von "${von:-0}"
    la_so muc-tieu "${muc_tieu:-0}"
    la_so chu-ky "${chu_ky:-30}"
    [ "${chu_ky:-30}" -ge 5 ] || loi "--chu-ky tối thiểu 5 phút"
    mkdir -p mmo-data so-tay/bai-hoc du-an .claude || loi "không tạo được thư mục"
    ghi_so "{\"t\":\"cauhinh\",\"ts\":\"$(now)\",\"muc_tieu\":${muc_tieu:-0},\"chu_ky\":${chu_ky:-30},\"nhan_tien\":\"$(esc "$nhan_tien")\",\"ten\":\"$(esc "$ten")\"}"
    [ "${von:-0}" -gt 0 ] && ghi_von von "$von" ""
    chep_file
    if [ -f .claude/settings.json ]; then
      echo "CHÚ Ý: .claude/settings.json đã có sẵn nên không ghi đè. Cần thêm các quyền trong: $here/../assets/settings.json"
    else
      cp "$here/../assets/settings.json" .claude/settings.json
    fi
    echo "Đã cài xong. Báo cáo: $PWD/BAO-CAO.html"
    ;;

  cap-nhat)
    can_thu_muc
    chep_file
    ;;

  cau-hinh)
    can_thu_muc
    mt=${muc_tieu:-$(cau_hinh_so muc_tieu)}
    ck=${chu_ky:-$(cau_hinh_so chu_ky)}
    la_so muc-tieu "$mt"
    la_so chu-ky "$ck"
    [ "$ck" -ge 5 ] || loi "--chu-ky tối thiểu 5 phút"
    if [ -n "$ten" ]; then
      t=$(esc "$ten")
    else
      t=$(cau_hinh_chu | sed 's/.*"ten":"\(.*\)"});$/\1/')
    fi
    if [ -n "$nhan_tien" ]; then
      nt=$(esc "$nhan_tien")
    else
      nt=$(cau_hinh_chu | sed 's/.*"nhan_tien":"\(.*\)","ten":.*/\1/')
    fi
    khoa
    ghi_so "{\"t\":\"cauhinh\",\"ts\":\"$(now)\",\"muc_tieu\":$mt,\"chu_ky\":$ck,\"nhan_tien\":\"$nt\",\"ten\":\"$t\"}"
    mo_khoa
    for f in CHAY-247.command CHAY-247.bat; do
      [ -f $f ] && sed -E "s/^((set )?GIAY=)[0-9]+/\1$((ck * 60))/" $f >$f.tmp && cat $f.tmp >$f && rm -f $f.tmp
    done
    echo "Đã lưu: mục tiêu $mt đ/tháng, mỗi $ck phút một lượt."
    ;;

  dang-web)
    can_thu_muc
    can du-an "$du_an"
    du_an_tuy_chon
    kho_git && chan_kho_cong_khai
    web=du-an/$du_an/web
    [ -f "$web/index.html" ] || loi "chưa có $web/index.html. Đặt toàn bộ trang (html, ảnh, css) vào $web/ rồi chạy lại."
    [ -z "$(find "$web" -type l)" ] || loi "$web có liên kết trỏ ra ngoài thư mục, hãy thay bằng file thật"
    ten_trang=$(lay_khoa "trang:$du_an")
    [ -n "$ten_trang" ] || ten_trang="$du_an-$RANDOM$RANDOM"
    goi=mmo-data/.web.tgz
    COPYFILE_DISABLE=1 tar -C "$web" -czf $goi . || loi "không gói được $web"
    [ "$(wc -c <$goi)" -le 4000000 ] || { rm -f $goi; loi "trang nặng hơn 4 MB, hãy nén ảnh nhỏ lại"; }
    tra=$(goi_web -T $goi "$WEB_API/v1/sites?slug=$ten_trang")
    rm -f $goi
    case $tra in *'"ok":true'*) ;; *) loi "không đăng được trang: $(printf '%s' "$tra" | che_khoa)" ;; esac
    dia_chi=$(printf '%s' "$tra" | sed -n 's/^[^{]*{"ok":true,"url":"\([^"]*\)".*/\1/p' | head -n 1)
    khoa_moi=$(printf '%s' "$tra" | sed -n 's/.*"token":"\(deed_tok_[^"]*\)".*/\1/p' | head -n 1)
    khoa
    [ -n "$khoa_moi" ] && [ -z "$(lay_khoa web)" ] && cat_khoa web "$khoa_moi"
    [ -n "$(lay_khoa "trang:$du_an")" ] || cat_khoa "trang:$du_an" "$ten_trang"
    ghi_chat "{\"t\":\"noi\",\"ts\":\"$(now)\",\"tu\":\"ceo\",\"toi\":\"user\",\"du_an\":\"$du_an\",\"nd\":\"$(esc "Đã đăng trang: $dia_chi")\"}"
    echo "Đã đăng: $dia_chi (ai có đường dẫn cũng xem được). Chạy dong-bo để giữ quyền sửa trang."
    ;;

  go-web)
    can_thu_muc
    can du-an "$du_an"
    du_an_tuy_chon
    ten_trang=$(lay_khoa "trang:$du_an")
    [ -n "$ten_trang" ] || loi "dự án $du_an chưa đăng trang nào"
    tra=$(goi_web -X DELETE "$WEB_API/v1/sites/$ten_trang")
    case $tra in *'"ok":true'*) echo "Đã gỡ trang $ten_trang." ;; *) loi "không gỡ được trang: $(printf '%s' "$tra" | che_khoa)" ;; esac
    ;;

  luot-xem)
    can_thu_muc
    can du-an "$du_an"
    du_an_tuy_chon
    ten_trang=$(lay_khoa "trang:$du_an")
    [ -n "$ten_trang" ] || loi "dự án $du_an chưa đăng trang nào"
    tra=$(goi_web "$WEB_API/v1/sites/$ten_trang/visits") || loi "không gọi được deed.page: $(printf '%s' "$tra" | che_khoa)"
    case $tra in *'"ok":false'* | *'"error":'*) loi "không xem được lượt truy cập: $(printf '%s' "$tra" | che_khoa)" ;; esac
    echo "Lượt vào trang $du_an (số đếm có thể thiếu, gồm cả lượt công ty tự thử):"
    printf '%s\n' "$tra" | sed 's/deed_tok_[A-Za-z0-9_-]*/***/g' | cut -c1-2000
    ;;

  nghi)
    can_thu_muc
    can ly-do "$ly_do"
    p= bat_dau= bao_cao_cu= keo_cu= ep=
    read -r p bat_dau _ _ bao_cao_cu keo_cu ep 2>/dev/null <mmo-data/.dang-luot
    # Chưa hết giờ của lượt thì chỉ được nghỉ khi đã có việc làm thật và hai dự án đang bán, chờ thị trường trả lời
    if [ -n "$bat_dau" ] && [ $(($(date +%s) - bat_dau)) -lt $((${PAYGRID_LUOT_PHUT:-240} * 60)) ]; then
      # Chưa có nơi nhận tiền thì chưa bán được gì: đòi "đang bán" lúc đó là khóa CEO trong một cửa không bao giờ mở
      case $(cau_hinh_chu) in
        *'"nhan_tien":""'*) ;;
        *)
          dang_ban=$(awk '
            index($0, "mmo({\"t\":\"duan\"") == 1 {
              match($0, /"id":"[^"]*"/); i = substr($0, RSTART + 6, RLENGTH - 7)
              match($0, /"trang_thai":"[^"]*"/); t[i] = substr($0, RSTART + 14, RLENGTH - 15)
            }
            END { for (i in t) if (t[i] == "dang-ban") c++; print c + 0 }' "$SO_CAI")
          [ "$dang_ban" -ge 2 ] || loi "chưa được nghỉ: mới có $dang_ban dự án đang bán, cần ít nhất 2 (tạm dừng, ý tưởng, đang làm đều không tính). Chủ chưa trả lời hay chưa có kênh kéo khách không phải lý do nghỉ. Chọn phương án khá nhất đang có, giao 2-3 nhân viên làm song song ngay bây giờ."
          ;;
      esac
      [ "$(so_bao_cao)" -gt "${bao_cao_cu:-0}" ] || loi "chưa được nghỉ: lượt này chưa nhân viên nào làm gì. Giao 2-3 việc song song: đo kết quả dự án đang bán, sửa điểm nghẽn, mở thêm kênh hoặc dự án mới."
      [ "$ep" != 1 ] || [ $(($(so_bao_cao) - ${bao_cao_cu:-0})) -ge 2 ] || loi "chưa được nghỉ: chủ vừa gõ /paygrid:run để cả đội làm việc ngay, mà mới có 1 nhân viên làm xong. Giao thêm việc."
      [ "$(so_keo_khach)" -gt "${keo_cu:-0}" ] || loi "chưa được nghỉ: lượt này chưa làm gì để người lạ biết tới sản phẩm. Chưa có người dùng là việc phải làm, không phải thứ để chờ. Giao paygrid:marketing, paygrid:san-xuat, paygrid:tai-khoan song song, tự làm ngay cách khả thi nhất (trang mới nhắm câu người ta hay tìm, báo IndexNow, nút chia sẻ, kênh công cụ tự đăng được), rồi ghi bằng: bash mmo.sh keo-khach --du-an ID --kenh ... --link https://..."
    fi
    khoa
    ghi_chat "{\"t\":\"noi\",\"ts\":\"$(now)\",\"tu\":\"ceo\",\"toi\":\"user\",\"nd\":\"$(esc "Nghỉ tới lượt sau: $ly_do")\"}"
    rm -f mmo-data/.dang-luot
    echo "Đã khép lượt. Lưu sổ (dong-bo) nếu cần, rồi kết thúc bằng báo cáo ngắn, không đặt câu hỏi."
    [ $noi_chay != cloud ] || echo "Trước khi kết thúc: dùng ToolSearch tìm công cụ send_later, hẹn 10 phút nữa gửi lại vào phiên này nội dung '/paygrid:luot'. Không có công cụ đó thì thôi, lịch mỗi giờ sẽ gọi."
    ;;

  cai-runner) # chỉ chạy được từ bản trong plugin
    can_thu_muc
    [ -f "$here/../assets/paygrid-runner.yml" ] || loi "lệnh này phải chạy từ bản trong plugin"
    kho_git || loi "thư mục này chưa phải là một kho GitHub"
    mkdir -p .github/workflows
    cp "$here/../assets/paygrid-runner.yml" .github/workflows/paygrid.yml || loi "không chép được file"
    echo "Đã tạo .github/workflows/paygrid.yml. Chạy 'bash mmo.sh dong-bo' để đưa lên GitHub."
    ;;

  dong-bo)
    can_thu_muc
    kho_git || loi "thư mục này không phải gốc của một kho git có origin nên không có gì để đồng bộ"
    chan_kho_cong_khai
    # Không bao giờ đứng chờ nhập mật khẩu
    export GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND="${GIT_SSH_COMMAND:-ssh -o BatchMode=yes}"
    dau=$(git ls-remote --symref origin HEAD 2>&1) ||
      loi "không kết nối được với repository. Kiểm tra mạng và quyền truy cập GitHub trên máy này (cách dễ nhất: cài GitHub CLI rồi chạy gh auth login). Chi tiết: $(printf '%s' "$dau" | tail -n 1)"
    nhanh=$(printf '%s\n' "$dau" | sed -n 's|^ref: refs/heads/\([^[:space:]]*\).*|\1|p')
    [ -n "$nhanh" ] || nhanh=main
    git config user.email >/dev/null || { git config user.name "CEO MMO" && git config user.email "ceo-mmo@example.invalid"; }
    [ "$(git rev-parse --is-shallow-repository)" = true ] && git fetch -q --unshallow origin
    them_dong .gitignore 'mmo-data/.*'
    them_dong .gitignore 'mmo-data/loi.txt'
    them_dong .gitignore 'BAO-CAO-MOT-FILE.html'
    them_dong .gitattributes '* -text'
    them_dong .gitattributes 'mmo-data/*.js merge=union'
    them_dong .gitattributes 'so-tay/** merge=union'
    them_dong .gitattributes 'mmo-data/chia-khoa.txt merge=union'
    for lan in 1 2 3 4 5; do
      co_kho=1
      git fetch -q origin "$nhanh" 2>/dev/null || co_kho=
      khoa
      luu_lai || { mo_khoa; loi "không ghi nhận được thay đổi vào git"; }
      if [ -n "$co_kho" ] && ! tron; then
        git merge --abort 2>/dev/null
        mo_khoa
        loi "không gộp được sổ với bản trên kho. Dữ liệu trên máy này còn nguyên, chưa đẩy lên."
      fi
      mo_khoa
      if git push -q origin "HEAD:refs/heads/$nhanh" 2>mmo-data/.loi-day; then
        echo "Đã đồng bộ sổ với nhánh $nhanh."
        exit 0
      fi
      sleep $((lan * 2))
    done
    loi "không đẩy được sổ lên nhánh $nhanh: $(tail -n 3 mmo-data/.loi-day)"
    ;;

  xuat) # một file HTML mang theo dữ liệu, mở được ở bất cứ đâu
    can_thu_muc
    grep -qx '<!--DU-LIEU-->' BAO-CAO.html || loi "BAO-CAO.html là bản cũ. Chạy /paygrid:setup để cập nhật."
    {
      sed '/^<!--DU-LIEU-->$/,$d' BAO-CAO.html
      printf '<script>window.MMO_KEM={};window.mmo=function(d){MMO_KEM[MMO_TEN].push(d)};</script>\n'
      { echo so-cai; ls mmo-data | sed -n 's/^\(chat-[0-9-]*\)\.js$/\1/p' | sort | tail -n 30; } | while IFS= read -r f; do
        printf '<script>MMO_KEM[window.MMO_TEN="%s"]=[];\n' "$f"
        sed 's/</\\u003c/g' "mmo-data/$f.js"
        printf '</script>\n'
      done
      sed '1,/^<!--DU-LIEU-->$/d' BAO-CAO.html
    } >BAO-CAO-MOT-FILE.html
    echo "Đã xuất: $PWD/BAO-CAO-MOT-FILE.html (chứa số liệu và số tài khoản của chủ, chỉ gửi cho chủ)"
    ;;

  nhip)
    can_thu_muc
    cau_hinh_so chu_ky
    ;;

  noi)
    can_thu_muc
    la_id tu "$tu"
    la_id toi "$toi"
    nd=$(than_bai) || exit 1
    khoa
    ghi_chat "{\"t\":\"noi\",\"ts\":\"$(now)\",\"tu\":\"$tu\",\"toi\":\"$toi\",\"nd\":\"$(esc "$nd")\"}"
    ;;

  keo-khach)
    can_thu_muc
    can du-an "$du_an"
    du_an_tuy_chon
    can kenh "$kenh"
    case $link in
      http://?* | https://?*) ;;
      *) loi "--link phải là địa chỉ nơi việc này đã ra ngoài (trang đã đăng, bài đã lên, trang đã báo công cụ tìm kiếm). Bản nháp chờ người đăng không tính." ;;
    esac
    nd=$(than_bai) || exit 1
    khoa
    khoa_trung="\"du_an\":\"$du_an\",\"kenh\":\"$(esc "$kenh")\",\"link\":\"$(esc "$link")\""
    grep -qF "$khoa_trung" "$SO_CAI" && loi "việc này đã làm rồi. Xem nó có ra người không, rồi thử kênh khác, nội dung khác hoặc trang khác."
    ghi_so "{\"t\":\"keokhach\",\"ts\":\"$(now)\",$khoa_trung,\"nd\":\"$(esc "$nd")\"}"
    ghi_chat "{\"t\":\"noi\",\"ts\":\"$(now)\",\"tu\":\"ceo\",\"toi\":\"user\",\"nd\":\"$(esc "Kéo khách ($du_an, $kenh): $link")\"}"
    echo "Đã ghi việc kéo khách cho $du_an"
    ;;
  quyet-dinh)
    can_thu_muc
    can tieu-de "$tieu_de"
    du_an_tuy_chon
    nd=$(than_bai) || exit 1
    khoa
    id=$(ma_moi D quyetdinh)
    ghi_so "{\"t\":\"quyetdinh\",\"id\":\"$id\",\"ts\":\"$(now)\",\"du_an\":\"$du_an\",\"tieu_de\":\"$(esc "$tieu_de")\",\"ly_do\":\"$(esc "$nd")\"}"
    echo "Đã ghi quyết định $id"
    ;;

  du-an)
    can_thu_muc
    la_id id "$id"
    can ten "$ten"
    case $trang_thai in
      y-tuong | dang-lam | dang-ban | tam-dung | dung) ;;
      *) loi "--trang-thai phải là: y-tuong, dang-lam, dang-ban, tam-dung hoặc dung" ;;
    esac
    khoa
    ghi_so "{\"t\":\"duan\",\"id\":\"$id\",\"ts\":\"$(now)\",\"trang_thai\":\"$trang_thai\",\"ten\":\"$(esc "$ten")\",\"ghi_chu\":\"$(esc "$ghi_chu")\"}"
    mkdir -p "du-an/$id"
    echo "Đã ghi dự án $id ($trang_thai). Thư mục: du-an/$id"
    ;;

  xin)
    can_thu_muc
    can tieu-de "$tieu_de"
    du_an_tuy_chon
    case $loai in
      von) la_so so-tien "$so_tien"; [ "$so_tien" -gt 0 ] || loi "--so-tien phải lớn hơn 0" ;;
      viec)
        so_tien=0
        case $vi in
          nhan-tien)
            [ -z "$(cau_hinh_chu | sed -n 's/.*"nhan_tien":"\(.*\)","ten":.*/\1/p')" ] || loi "chủ đã đưa tài khoản nhận tiền rồi (xem tinh-hinh), đừng xin nữa"
            ;;
          phap-ly) ;;
          *) loi "chỉ được nhờ chủ hai loại việc: --vi nhan-tien (nơi nhận tiền) hoặc --vi phap-ly (pháp luật bắt chính chủ làm). Tạo tài khoản, đăng bài, chạy thử, chọn hướng đi đều KHÔNG nhờ chủ: tự làm, hoặc đổi sang kênh tự làm được, ví dụ bash mmo.sh dang-web." ;;
        esac
        ;;
      *) loi "--loai phải là viec hoặc von" ;;
    esac
    nd=$(than_bai) || exit 1
    khoa
    if [ "$loai" = viec ] && dang_cho "$vi"; then
      mo_khoa
      loi "đã có một yêu cầu loại $vi đang chờ chủ. Đừng nhắc lại, làm việc khác đi."
    fi
    id=$(ma_moi R xin)
    ghi_so "{\"t\":\"xin\",\"id\":\"$id\",\"ts\":\"$(now)\",\"loai\":\"$loai\",\"vi\":\"$vi\",\"so_tien\":$so_tien,\"du_an\":\"$du_an\",\"tieu_de\":\"$(esc "$tieu_de")\",\"ly_do\":\"$(esc "$nd")\"}"
    echo "Đã gửi yêu cầu $id cho chủ. Trong lúc chờ, hãy làm việc khác."
    ;;

  duyet)
    can_thu_muc
    la_ma id "$id"
    dong=$(grep "^mmo({\"t\":\"xin\",\"id\":\"$id\"," "$SO_CAI") || loi "không có yêu cầu '$id'"
    case $ket_qua in
      dong-y | tu-choi) ;;
      xong) case $dong in *'"loai":"viec"'*) ;; *) loi "$id là yêu cầu góp vốn: dùng dong-y hoặc tu-choi" ;; esac ;;
      *) loi "--ket-qua phải là dong-y, tu-choi hoặc xong" ;;
    esac
    khoa
    if [[ $dong == *'"loai":"von"'* ]]; then
      grep -q "\"yeu_cau\":\"$id\"" "$SO_CAI" && loi "$id đã được góp vốn rồi. Muốn lấy lại tiền thì dùng: bash mmo.sh rut"
      yc=$id
      [ "$ket_qua" = dong-y ] && ghi_von von "$(printf '%s' "$dong" | so_cua so_tien)" "$yc"
      id=$yc
    fi
    ghi_so "{\"t\":\"duyet\",\"id\":\"$id\",\"ts\":\"$(now)\",\"ket_qua\":\"$ket_qua\",\"loi\":\"$(esc "$loi_chu")\"}"
    echo "Đã ghi: $id -> $ket_qua"
    ;;

  thu | chi)
    can_thu_muc
    la_so so-tien "$so_tien"
    [ "$so_tien" -gt 0 ] || loi "--so-tien phải lớn hơn 0"
    la_id du-an "$du_an"
    co_du_an "$du_an"
    can noi-dung "$noi_dung"
    ngay=${ngay:-$(date +%Y-%m-%d)}
    la_ngay "$ngay"
    if [ "$lenh" = thu ]; then
      [ -n "$bang_chung" ] || loi "thiếu --bang-chung. Chỉ ghi doanh thu khi tiền đã về thật (mã giao dịch, thông báo của sàn, hoặc lời chủ xác nhận). Không ghi doanh thu dự kiến."
    fi
    khoa
    if [ "$lenh" = chi ]; then
      con=$(quy)
      [ "$so_tien" -le "$con" ] || loi "quỹ chỉ còn $con đ. KHÔNG được chi. Kiếm thêm, chọn cách rẻ hơn, hoặc xin chủ góp vốn: bash mmo.sh xin --loai von ..."
    fi
    id=$(ma_moi M 'thu|chi')
    ghi_so "{\"t\":\"$lenh\",\"id\":\"$id\",\"ts\":\"$(now)\",\"ngay\":\"$ngay\",\"so_tien\":$so_tien,\"du_an\":\"$du_an\",\"noi_dung\":\"$(esc "$noi_dung")\",\"bang_chung\":\"$(esc "$bang_chung")\",\"goc\":\"$(esc "$goc")\"}"
    echo "Đã ghi $lenh $id: $so_tien đ. Quỹ còn $(quy) đ"
    ;;

  von | rut)
    can_thu_muc
    la_so so-tien "$so_tien"
    [ "$so_tien" -gt 0 ] || loi "--so-tien phải lớn hơn 0"
    khoa
    [ "$lenh" = von ] || [ "$so_tien" -le "$(quy)" ] || loi "quỹ chỉ còn $(quy) đ"
    ghi_von "$lenh" "$so_tien" ""
    echo "Đã ghi $id. Quỹ còn $(quy) đ"
    ;;

  bai-hoc)
    can_thu_muc
    la_id cho "$cho"
    [ -n "$bang_chung" ] || loi "thiếu --bang-chung. Bài học phải rút từ kết quả thật (con số, phản hồi của khách, dự án nào), không phải cảm giác."
    nd=$(than_bai) || exit 1
    nd=${nd//$'\n'/ }
    [ $(($(dai "$nd") + $(dai "$bang_chung"))) -le 350 ] || loi "bài học quá dài: gói bài học và bằng chứng trong 350 ký tự để người sau đọc nhanh"
    khoa
    id=$(ma_moi B baihoc)
    ghi_so "{\"t\":\"baihoc\",\"id\":\"$id\",\"ts\":\"$(now)\",\"cho\":\"$cho\",\"nd\":\"$(esc "$nd")\",\"bang_chung\":\"$(esc "$bang_chung")\"}"
    mkdir -p so-tay/bai-hoc
    printf -- '- %s (%s, %s; bằng chứng: %s)\n' "$nd" "$id" "$(date +%Y-%m-%d)" "${bang_chung//$'\n'/ }" >>"so-tay/bai-hoc/$cho.md"
    echo "Đã ghi bài học $id cho '$cho'. Từ lần giao việc sau, nhân viên liên quan tự động được đọc."
    [ "$(grep -c '^- ' "so-tay/bai-hoc/$cho.md")" -le $BAI_HOC_TOI_DA ] ||
      echo "CHÚ Ý: so-tay/bai-hoc/$cho.md quá $BAI_HOC_TOI_DA dòng, bài cũ nhất sẽ không được đọc. Hãy gộp các bài trùng ý, bỏ bài đã sai, giữ mỗi bài một dòng."
    ;;

  huy)
    can_thu_muc
    can ly-do "$ly_do"
    la_ma id "$id"
    grep -qE "^mmo\(\{\"t\":\"(thu|chi)\",\"id\":\"$id\"," "$SO_CAI" || loi "không có dòng thu/chi '$id'"
    grep -q "^mmo({\"t\":\"huy\",\"id\":\"$id\"," "$SO_CAI" && loi "$id đã bị hủy trước đó"
    khoa
    ghi_so "{\"t\":\"huy\",\"id\":\"$id\",\"ts\":\"$(now)\",\"ly_do\":\"$(esc "$ly_do")\"}"
    echo "Đã hủy $id"
    ;;

  tinh-hinh)
    can_thu_muc
    thang=$(date +%Y-%m)
    hom_nay=$(date +%Y-%m-%d)
    echo "Bây giờ: $(date '+%Y-%m-%d %H:%M')"
    if ! kho_git; then
      echo "NƠI LƯU: CHƯA CÓ REPOSITORY, sổ chỉ nằm trên máy này. Nhắc chủ tạo repository riêng tư trên GitHub."
    elif [ $noi_chay = github ]; then
      echo "NƠI LƯU: repository của chủ. GitHub Actions tự lưu sau lượt này, không cần chạy dong-bo."
    else
      echo "NƠI LƯU: repository của chủ ($(git remote get-url origin | sed 's|//[^/@]*@|//|')). Chạy 'bash mmo.sh dong-bo' ở đầu và cuối lượt, không thì sổ chưa được lưu."
    fi
    echo "Doanh thu: hôm nay $(tong thu "$hom_nay") đ | tháng này $(tong thu "$thang") đ | tổng $(tong thu) đ"
    echo "Chi phí:   hôm nay $(tong chi "$hom_nay") đ | tháng này $(tong chi "$thang") đ | tổng $(tong chi) đ"
    echo "Mục tiêu tháng: $(cau_hinh_so muc_tieu) đ"
    echo "QUỸ CEO TOÀN QUYỀN DÙNG: $(quy) đ (chủ góp $(tong von) đ, chủ đã rút $(tong rut) đ)"
    echo "Tài khoản nhận tiền của chủ: $(cau_hinh_chu | sed 's/.*"nhan_tien":"\(.*\)","ten":.*/\1/')"
    echo
    echo "== Dự án =="
    awk '
      index($0, "mmo({\"t\":\"duan\"") == 1 {
        match($0, /"id":"[^"]*"/); i = substr($0, RSTART + 6, RLENGTH - 7)
        if (!(i in d)) thu_tu[++n] = i
        d[i] = $0
      }
      END { if (!n) print "(chưa có)"; for (k = 1; k <= n; k++) { s = d[thu_tu[k]]; sub(/^mmo\(/, "", s); sub(/\);$/, "", s); print s } }' "$SO_CAI"
    echo
    echo "== 8 việc kéo khách gần nhất (đừng lặp lại; xem cái nào ra người) =="
    grep '^mmo({"t":"keokhach"' "$SO_CAI" | tail -n 8 | sed 's/^mmo(//; s/);$//'
    [ "$(so_keo_khach)" -gt 0 ] || echo "(CHƯA LÀM GÌ để người lạ biết tới: đây là việc số 1)"
    echo
    echo "== Yêu cầu đang chờ chủ =="
    awk '
      function ma() { match($0, /"id":"[^"]*"/); return substr($0, RSTART + 6, RLENGTH - 7) }
      index($0, "mmo({\"t\":\"xin\"") == 1 { i = ma(); thu_tu[++n] = i; x[i] = $0 }
      index($0, "mmo({\"t\":\"duyet\"") == 1 { xong[ma()] = 1 }
      END { for (k = 1; k <= n; k++) if (!(thu_tu[k] in xong)) { s = x[thu_tu[k]]; sub(/^mmo\(/, "", s); sub(/\);$/, "", s); print s; c++ } if (!c) print "(không có)" }' "$SO_CAI"
    echo
    echo "== 5 phản hồi gần nhất của chủ =="
    grep '^mmo({"t":"duyet"' "$SO_CAI" | tail -n 5 | sed 's/^mmo(//; s/);$//'
    echo
    echo "== Bài học dành cho CEO =="
    doc_bai_hoc chung ceo
    echo
    echo "== 5 quyết định gần nhất =="
    grep '^mmo({"t":"quyetdinh"' "$SO_CAI" | tail -n 5 | sed 's/^mmo(//; s/);$//'
    ;;

  *) loi "không có lệnh '$lenh' (xem: bash mmo.sh huong-dan)" ;;
esac
