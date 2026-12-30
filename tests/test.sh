#!/usr/bin/env bash
# Kiểm tra sổ sách và hook. Chạy: bash tests/test.sh   (cần node để đọc lại dữ liệu như trình duyệt)
# Đổi bash để thử phiên bản khác: MMO_BASH=/duong/dan/bash bash tests/test.sh
B=${MMO_BASH:-bash}
goc=$(cd "$(dirname "$0")/.." && pwd)
P=$goc/plugins/mmo
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
cd "$T" || exit 1
hong=0 so=0

dung() { # dung "tên" lệnh... : phải thành công
  so=$((so + 1)); local ten=$1; shift
  if ! kq=$("$@" 2>&1); then hong=$((hong + 1)); printf 'HỎNG: %s\n   %s\n' "$ten" "$kq"; fi
}
sai() { # sai "tên" "chữ phải có trong lỗi" lệnh... : phải bị từ chối, đúng lý do
  so=$((so + 1)); local ten=$1 chu=$2; shift 2
  if kq=$("$@" 2>&1); then hong=$((hong + 1)); printf 'HỎNG (đáng lẽ bị từ chối): %s\n   %s\n' "$ten" "$kq"
  elif [[ $kq != *"$chu"* ]]; then hong=$((hong + 1)); printf 'HỎNG (sai lý do): %s\n   %s\n' "$ten" "$kq"; fi
}
bang() { # bang "tên" mong_đợi thực_tế
  so=$((so + 1)); [ "$2" = "$3" ] || { hong=$((hong + 1)); printf 'HỎNG: %s\n   mong đợi: %s\n   thực tế:  %s\n' "$1" "$2" "$3"; }
}
mmo() { "$B" mmo.sh "$@"; }
noi_dung() { local s=$1; shift; printf '%s' "$s" | mmo "$@"; }
doc() { # chạy các file dữ liệu như trình duyệt, D là mảng dòng
  node -e 'const D=[];globalThis.mmo=d=>D.push(d);const fs=require("fs");for(const f of fs.readdirSync("mmo-data").filter(f=>f.endsWith(".js")).sort())(0,eval)(fs.readFileSync("mmo-data/"+f,"utf8"));console.log('"$1"')'
}

sai 'chưa cài thì không ghi' '/mmo:setup' "$B" "$P/scripts/mmo.sh" tinh-hinh
dung 'cài đặt' "$B" "$P/scripts/mmo.sh" khoi-tao --ten 'Tiệm "số" \ của Lan' --ngan-sach 200000 --muc-tieu 5000000 --chu-ky 30
for f in BAO-CAO.html mmo.sh CHAY-247.command CHAY-247.bat .claude/settings.json mmo-data/luat-choi.md; do dung "có $f" test -f "$f"; done
bang 'chu kỳ trong launcher' 'GIAY=1800' "$(grep '^GIAY=' CHAY-247.command)"

khung=$'dòng 1 "nháy"\n\tdòng 2 \\ gạch chéo $HOME `x` ${A} & </script> 100% \x01ếổữ'
dung 'nói' noi_dung "$khung" noi --tu ceo --toi sale
bang 'nội dung giữ nguyên' "$(printf '%s' "$khung" | tr -d '\001')" "$(doc 'D.find(d=>d.t=="noi").nd')"
sai 'nội dung trống' 'trống' noi_dung '  ' noi --tu ceo --toi sale

sai 'thu cho dự án chưa có' 'chưa có dự án' mmo thu --so-tien 1000 --du-an abc --noi-dung x --bang-chung y
dung 'dự án' mmo du-an --id abc --ten 'Mẫu CV' --trang-thai dang-lam
sai 'trạng thái lạ' 'trang-thai' mmo du-an --id abc --ten x --trang-thai xong-roi
sai 'thu không bằng chứng' 'bang-chung' mmo thu --so-tien 1000 --du-an abc --noi-dung x
sai 'số tiền có dấu chấm' 'số nguyên' mmo thu --so-tien 1.000 --du-an abc --noi-dung x --bang-chung y
sai 'số tiền âm' 'số nguyên' mmo thu --so-tien -5 --du-an abc --noi-dung x --bang-chung y
sai 'ngày tương lai' 'tương lai' mmo thu --so-tien 1000 --du-an abc --noi-dung x --bang-chung y --ngay 2999-01-01
dung 'thu' mmo thu --so-tien 312000 --du-an abc --noi-dung 'Bán CV "so_tien":999' --bang-chung 'GD 123' --goc '12.5 USD'

dung 'chi trong ngân sách' mmo chi --so-tien 150000 --du-an abc --noi-dung 'tên miền'
sai 'chi vượt ngân sách' 'vượt ngân sách' mmo chi --so-tien 50001 --du-an abc --noi-dung 'quảng cáo'
sai 'chi bằng mã chưa có' 'chưa được chủ đồng ý' mmo chi --so-tien 10 --du-an abc --noi-dung x --duyet R9
dung 'xin chi' noi_dung 'chạy thử' xin --loai chi --so-tien 500000 --tieu-de 'Quảng cáo' --du-an abc
sai 'chi khi chưa duyệt' 'chưa được chủ đồng ý' mmo chi --so-tien 10 --du-an abc --noi-dung x --duyet R1
sai 'khoản chi không nhận "xong"' 'khoản chi' mmo duyet --id R1 --ket-qua xong
dung 'duyệt' mmo duyet --id R1 --ket-qua dong-y --loi 'ok em'
dung 'chi theo duyệt' mmo chi --so-tien 400000 --du-an abc --noi-dung 'QC đợt 1' --duyet R1
sai 'chi quá mức duyệt' 'vượt mức' mmo chi --so-tien 100001 --du-an abc --noi-dung 'QC đợt 2' --duyet R1
dung 'chi đã duyệt không trừ vào ngân sách' mmo chi --so-tien 50000 --du-an abc --noi-dung 'phí'
dung 'hủy' mmo huy --id M2 --ly-do 'ghi nhầm'
sai 'hủy hai lần' 'đã bị hủy' mmo huy --id M2 --ly-do 'x'
dung 'hủy trả lại ngân sách' mmo chi --so-tien 150000 --du-an abc --noi-dung 'tên miền'
dung 'nhờ việc' noi_dung 'đăng ký Gumroad' xin --loai viec --tieu-de 'Đăng ký'
dung 'việc xong' mmo duyet --id R2 --ket-qua xong
dung 'duyệt lại R1 thành từ chối' mmo duyet --id R1 --ket-qua tu-choi
sai 'rút duyệt thì hết quyền chi' 'chưa được chủ đồng ý' mmo chi --so-tien 10 --du-an abc --noi-dung x --duyet R1
sai 'mã có ký tự lạ' 'không hợp lệ' mmo duyet --id 'R.*' --ket-qua dong-y
dung 'quyết định' noi_dung 'vì có người mua' quyet-dinh --tieu-de 'Làm mẫu CV' --du-an abc

dung 'đổi cấu hình' mmo cau-hinh --chu-ky 60
bang 'giữ tên và ngân sách' 'Tiệm "số" \ của Lan|200000|60' "$(doc '(c=>[c.ten,c.ngan_sach,c.chu_ky].join("|"))(D.filter(d=>d.t=="cauhinh").pop())')"
bang 'launcher đổi theo' 'GIAY=3600' "$(grep '^GIAY=' CHAY-247.command)"
bang 'launcher Windows đổi theo, giữ CRLF' $'set GIAY=3600\r' "$(grep '^set GIAY=' CHAY-247.bat)"

th=$(mmo tinh-hinh)
so=$((so + 1)); [[ $th == *"tháng này 312000 đ"* && $th == *"còn lại 0 đ"* && $th == *"(không có)"* ]] || { hong=$((hong + 1)); printf 'HỎNG: tinh-hinh\n%s\n' "$th"; }

# hook
gui() { printf '%s' "$1" | CLAUDE_PROJECT_DIR=$2 "$B" "$P/scripts/hook.sh"; }
gui '{"hook_event_name":"SubagentStop","agent_id":"a1","agent_type":"mmo:sale","last_assistant_message":"xong \"rồi\"\n</script>"}' "$T"
bang 'hook ghi báo cáo' $'xong "rồi"\n</script>' "$(doc 'D.filter(d=>d.t=="hook").pop().raw.last_assistant_message')"
n=$(doc 'D.length')
gui '{"hook_event_name":"SubagentStop","agent_type":"","last_assistant_message":"nội bộ"}' "$T"
gui 'không phải json' "$T"
bang 'hook bỏ qua dữ liệu rác và tác vụ nội bộ' "$n" "$(doc 'D.length')"
mkdir "$T/khac"
gui '{"hook_event_name":"SubagentStop","agent_type":"x","last_assistant_message":"y"}' "$T/khac"
bang 'hook không đụng thư mục khác' '' "$(ls "$T/khac")"

# nhiều nhân viên ghi cùng lúc, tin dài
dai=$(printf 'x%.0s' $(seq 1 20000))
for i in $(seq 1 20); do noi_dung "$i $dai" noi --tu sale --toi ceo & done
for i in $(seq 1 10); do noi_dung "l $i" quyet-dinh --tieu-de "song song $i" >/dev/null & done
wait
bang 'ghi song song không mất tin' 20 "$(doc 'D.filter(d=>d.t=="noi"&&d.nd.length>20000).length')"
bang 'mã quyết định không trùng' 11 "$(doc 'new Set(D.filter(d=>d.t=="quyetdinh").map(d=>d.id)).size')"

# launcher, với lệnh claude giả
mkdir -p "$T/nha/.local/bin"
gia() { printf '#!/bin/sh\n%s\n' "$1" >"$T/nha/.local/bin/claude"; chmod +x "$T/nha/.local/bin/claude"; }
chay() { HOME=$T/nha MMO_THUC=1 timeout 3 "$B" ./CHAY-247.command </dev/null 2>&1; }
gia 'echo "this workspace has not been trusted" >&2'
bang 'launcher dừng khi chưa tin cậy thư mục' 1 "$(chay | grep -c 'chưa được tin cậy')"
gia 'echo "goi: $*"'
kq=$(chay)
bang 'launcher chạy một lượt rồi nghỉ' 'goi: -p /mmo:start|Nghỉ 60 phút' "$(printf '%s' "$kq" | grep -o 'goi: .*')|$(printf '%s' "$kq" | grep -o 'Nghỉ [0-9]* phút')"
gia 'exit 1'
bang 'launcher lỗi thì thử lại sau' 1 "$(chay | grep -c 'không chạy được')"

truoc=$(cat mmo-data/*.js | wc -c)
dung 'cài lại' "$B" "$P/scripts/mmo.sh" khoi-tao --ten khác --ngan-sach 999999999
bang 'cài lại giữ nguyên dữ liệu' "$truoc" "$(cat mmo-data/*.js | wc -c)"

echo "$((so - hong))/$so đạt"
[ $hong -eq 0 ]
