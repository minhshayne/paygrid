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
  xin --loai viec --tieu-de T [--du-an ID] <<hướng dẫn           Nhờ chủ làm một việc
  xin --loai von --so-tien N --tieu-de T [--du-an ID] <<lý do    Xin chủ góp thêm vốn vào quỹ
  bai-hoc --cho NGHỀ --bang-chung BC <<bài học
        Dạy cho nhân viên về sau. NGHỀ: chung (mọi người), ceo, y-tuong, marketing, sale, ...
  thu --so-tien N --du-an ID --noi-dung ND --bang-chung BC [--goc "12.5 USD"] [--ngay YYYY-MM-DD]
  chi --so-tien N --du-an ID --noi-dung ND [--ngay YYYY-MM-DD]
        CEO toàn quyền chi trong quỹ. Ghi TRƯỚC khi trả tiền; bị từ chối nếu quỹ không đủ.
  huy --id M1 --ly-do L                       Hủy một dòng thu/chi ghi nhầm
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
goc= ngay= ly_do= ket_qua= loi_chu= muc_tieu= chu_ky= cho= von= nhan_tien=
while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || loi "thiếu giá trị cho $1"
  case $1 in
    --tu) tu=$2 ;; --toi) toi=$2 ;; --tieu-de) tieu_de=$2 ;; --du-an) du_an=$2 ;; --id) id=$2 ;;
    --ten) ten=$2 ;; --trang-thai) trang_thai=$2 ;; --ghi-chu) ghi_chu=$2 ;; --loai) loai=$2 ;;
    --so-tien) so_tien=$2 ;; --noi-dung) noi_dung=$2 ;; --bang-chung) bang_chung=$2 ;;
    --goc) goc=$2 ;; --ngay) ngay=$2 ;; --cho) cho=$2 ;; --von) von=$2 ;; --ly-do) ly_do=$2 ;;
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
      viec) so_tien=0 ;;
      *) loi "--loai phải là viec hoặc von" ;;
    esac
    nd=$(than_bai) || exit 1
    khoa
    id=$(ma_moi R xin)
    ghi_so "{\"t\":\"xin\",\"id\":\"$id\",\"ts\":\"$(now)\",\"loai\":\"$loai\",\"so_tien\":$so_tien,\"du_an\":\"$du_an\",\"tieu_de\":\"$(esc "$tieu_de")\",\"ly_do\":\"$(esc "$nd")\"}"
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
    [ $((${#nd} + ${#bang_chung})) -le 350 ] || loi "bài học quá dài: gói bài học và bằng chứng trong 350 ký tự để người sau đọc nhanh"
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
