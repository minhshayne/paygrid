#!/usr/bin/env bash
# Kiểm tra sổ sách và hook. Chạy: bash tests/test.sh   (cần node để đọc lại dữ liệu như trình duyệt)
# Đổi bash để thử phiên bản khác: MMO_BASH=/duong/dan/bash bash tests/test.sh
B=${MMO_BASH:-bash}
goc=$(cd "$(dirname "$0")/.." && pwd)
P=$goc/plugins/paygrid
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
cd "$T" || exit 1
# Kết quả không được phụ thuộc máy chạy test có phải runner hay không
unset GITHUB_ACTIONS CLAUDE_CODE_REMOTE CLAUDE_PROJECT_DIR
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

sai 'chưa cài thì không ghi' '/paygrid:run' "$B" "$P/scripts/mmo.sh" tinh-hinh
dung 'cài đặt' "$B" "$P/scripts/mmo.sh" khoi-tao --ten 'Tiệm "số" \ của Lan' --von 200000 --muc-tieu 5000000 --chu-ky 30 --nhan-tien 'VCB 0123 "LAN"'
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

# quỹ: vốn 200.000 + thu 312.000 = 512.000
dung 'chi trong quỹ, không cần duyệt' mmo chi --so-tien 500000 --du-an abc --noi-dung 'quảng cáo'
sai 'chi quá quỹ' 'quỹ chỉ còn 12000 đ' mmo chi --so-tien 12001 --du-an abc --noi-dung 'x'
dung 'chi hết quỹ' mmo chi --so-tien 12000 --du-an abc --noi-dung 'phí'
dung 'xin vốn' noi_dung 'chạy tiếp' xin --loai von --so-tien 300000 --tieu-de 'Thêm vốn' --du-an abc
sai 'xin vốn chưa làm tăng quỹ' 'quỹ chỉ còn 0 đ' mmo chi --so-tien 1 --du-an abc --noi-dung x
sai 'yêu cầu vốn không nhận "xong"' 'góp vốn' mmo duyet --id R1 --ket-qua xong
dung 'chủ đồng ý góp vốn' mmo duyet --id R1 --ket-qua dong-y --loi 'ok em'
sai 'không góp hai lần cho một yêu cầu' 'đã được góp vốn' mmo duyet --id R1 --ket-qua dong-y
dung 'góp vốn làm tăng quỹ' mmo chi --so-tien 100000 --du-an abc --noi-dung 'QC'
dung 'hủy trả tiền lại quỹ' mmo huy --id M4 --ly-do 'ghi nhầm'
sai 'hủy hai lần' 'đã bị hủy' mmo huy --id M4 --ly-do 'x'
sai 'rút quá quỹ' 'quỹ chỉ còn 300000 đ' mmo rut --so-tien 300001
dung 'chủ rút' mmo rut --so-tien 50000
dung 'chủ góp' mmo von --so-tien 1000
sai 'không được nhờ chủ tạo tài khoản' 'KHÔNG nhờ chủ' noi_dung 'đăng ký Gumroad' xin --loai viec --tieu-de 'Đăng ký'
sai 'đã có nơi nhận tiền thì không xin nữa' 'đã đưa tài khoản' noi_dung x xin --loai viec --vi nhan-tien --tieu-de x
dung 'việc pháp lý thì được nhờ' noi_dung 'ký' xin --loai viec --vi phap-ly --tieu-de 'Ký hợp đồng'
sai 'không nhắc lại khi đang chờ' 'đang chờ chủ' noi_dung 'ký' xin --loai viec --vi phap-ly --tieu-de 'Ký lần nữa'
dung 'việc xong' mmo duyet --id R2 --ket-qua xong
sai 'mã có ký tự lạ' 'không hợp lệ' mmo duyet --id 'R.*' --ket-qua dong-y

# đăng web, qua một máy chủ giả
cat >"$T/may.js" <<'JS'
const fs = require('fs'), z = require('zlib'), log = process.argv[2]
const s = require('http').createServer((q, r) => { const b = []; q.on('data', d => b.push(d)).on('end', () => {
  const th = Buffer.concat(b), slug = (q.url.match(/slug=([^&]*)/) || q.url.match(/sites\/(.*)/))[1]
  fs.appendFileSync(log, [q.method, slug, q.headers.authorization || '-', th.length ? z.gunzipSync(th).includes('Xin chào') : ''].join('|') + '\n')
  if (slug.startsWith('hong')) return r.end('{"ok":false,"error":"deed_tok_lo"}')
  if (slug.endsWith('/visits')) return r.end('{"visitors":3,"auth":"' + q.headers.authorization + '"}')
  r.end(JSON.stringify({ ok: true, url: `https://${slug}.deed.page/`, ...(q.method == 'PUT' && !q.headers.authorization && { token: 'deed_tok_bi-mat' }) })) }) })
s.listen(0, '127.0.0.1', () => fs.writeFileSync(log + '.cong', String(s.address().port)))
JS
node "$T/may.js" "$T/web.log" & may=$!
for _ in $(seq 50); do [ -s "$T/web.log.cong" ] && break; sleep 0.1; done
export PAYGRID_WEB_API=http://127.0.0.1:$(cat "$T/web.log.cong") no_proxy=127.0.0.1
sai 'chưa làm trang thì chưa đăng được' 'chưa có du-an/abc/web/index.html' mmo dang-web --du-an abc
mkdir -p du-an/abc/web && echo 'Xin chào' >du-an/abc/web/index.html
ra=$(mmo dang-web --du-an abc)
bang 'đăng trang, không lộ chìa khóa' '1 0' "$(grep -c 'https://abc-[0-9]*.deed.page/' <<<"$ra") $(grep -rl 'deed_tok' mmo-data/*.js | wc -l | tr -d ' ')"
dung 'cập nhật trang' mmo dang-web --du-an abc
bang 'xem được lượt vào trang, che chìa khóa' '{"visitors":3,"auth":"Bearer ***"}' "$(mmo luot-xem --du-an abc | tail -1)"
dung 'gỡ trang' mmo go-web --du-an abc
bang 'cùng một địa chỉ, đúng chìa khóa' 'PUT|S|-|true PUT|S|Bearer deed_tok_bi-mat|true GET|S/visits|Bearer deed_tok_bi-mat| DELETE|S|Bearer deed_tok_bi-mat|' "$(sed 's/abc-[0-9]*/S/' "$T/web.log" | paste -sd ' ' -)"
ln -s ../../../mmo-data du-an/abc/web/so
sai 'không đăng nhầm sổ qua liên kết' 'trỏ ra ngoài' mmo dang-web --du-an abc
rm du-an/abc/web/so
printf 'trang:abc\thong\n' >mmo-data/chia-khoa.txt
sai 'đăng hỏng thì báo lỗi, che chìa khóa' 'không đăng được trang: {"ok":false,"error":"***"}' mmo dang-web --du-an abc
rm -rf mmo-data/chia-khoa.txt du-an/abc/web
kill $may; unset PAYGRID_WEB_API no_proxy

# bài học
sai 'bài học không bằng chứng' 'bang-chung' noi_dung 'x' bai-hoc --cho sale
sai 'bài học quá dài' 'quá dài' noi_dung "$(printf 'x%.0s' $(seq 1 400))" bai-hoc --cho sale --bang-chung y
dung 'bài học cho sale' noi_dung 'Hỏi khối lớp "trước"' bai-hoc --cho sale --bang-chung '3/5 khách trả lời'
dung 'bài học chung' noi_dung $'Giao file\nđã ghi xong' bai-hoc --cho chung --bang-chung 'R1 bị trả lại'
dung 'bài học marketing' noi_dung 'chỉ marketing biết' bai-hoc --cho marketing --bang-chung 'x'
dung 'quyết định' noi_dung 'vì có người mua' quyet-dinh --tieu-de 'Làm mẫu CV' --du-an abc

dung 'đổi cấu hình' mmo cau-hinh --chu-ky 60
bang 'giữ tên và tài khoản nhận tiền' 'Tiệm "số" \ của Lan|VCB 0123 "LAN"|60' "$(doc '(c=>[c.ten,c.nhan_tien,c.chu_ky].join("|"))(D.filter(d=>d.t=="cauhinh").pop())')"
bang 'launcher đổi theo' 'GIAY=3600' "$(grep '^GIAY=' CHAY-247.command)"
bang 'launcher Windows đổi theo, giữ CRLF' $'set GIAY=3600\r' "$(grep '^set GIAY=' CHAY-247.bat)"

th=$(mmo tinh-hinh)
so=$((so + 1)); [[ $th == *"tháng này 312000 đ"* && $th == *"DÙNG: 251000 đ (chủ góp 501000 đ, chủ đã rút 50000 đ)"* && $th == *'VCB 0123'* && $th == *"Giao file đã ghi xong"* && $th == *"(không có)"* ]] || { hong=$((hong + 1)); printf 'HỎNG: tinh-hinh\n%s\n' "$th"; }

# hook
gui() { printf '%s' "$1" | CLAUDE_PROJECT_DIR=$2 "$B" "$P/scripts/hook.sh"; }
gui '{"hook_event_name":"SubagentStop","agent_id":"a1","agent_type":"paygrid:sale","last_assistant_message":"xong \"rồi\"\n</script>"}' "$T"
bang 'hook ghi báo cáo' $'xong "rồi"\n</script>' "$(doc 'D.filter(d=>d.t=="hook").pop().raw.last_assistant_message')"
n=$(doc 'D.length')
gui '{"hook_event_name":"SubagentStop","agent_type":"","last_assistant_message":"nội bộ"}' "$T"
gui 'không phải json' "$T"
bang 'hook bỏ qua dữ liệu rác và tác vụ nội bộ' "$n" "$(doc 'D.length')"
nap() { gui '{"hook_event_name":"SubagentStart","agent_id":"a2","agent_type":"'"$1"'"}' "$T" | node -e 'console.log(JSON.parse(require("fs").readFileSync(0,"utf8")).hookSpecificOutput.additionalContext)'; }
bai=$(nap paygrid:sale)
bang 'nhân viên mới nhận bài học chung và của nghề mình, không nhận của nghề khác' '1 1 0' "$(grep -c 'Hỏi khối lớp "trước"' <<<"$bai") $(grep -c 'Giao file đã ghi xong' <<<"$bai") $(grep -c 'chỉ marketing' <<<"$bai")"
bang 'nhân viên thời vụ nhận bài học chung' 1 "$(nap general-purpose | grep -c 'Giao file đã ghi xong')"
bang 'nạp bài học không ghi thêm vào sổ' "$n" "$(doc 'D.length')"
nhac() { gui '{"session_id":"'"$1"'","hook_event_name":"UserPromptSubmit","prompt":"'"$2"'"}' "$T" >/dev/null; }
quyen() { gui '{"session_id":"'"$1"'","hook_event_name":"PermissionRequest","tool_name":"Bash","tool_input":{"command":"python3 -"}}' "$T" | grep -c '"behavior":"deny"'; }
bang 'có chủ thì để Claude hỏi chủ' 0 "$(quyen p1)"
nhac p1 '/paygrid:luot'
bang 'vòng lặp: tự từ chối, không treo' 1 "$(quyen p1)"
bang 'cửa sổ khác của chủ vẫn được hỏi' 0 "$(quyen p2)"
nhac p2 '/paygrid:ceo chào'
nhac p1 '<task-notification>xong'
bang 'phiên khác hoặc báo cáo nền không tắt chế độ vòng lặp' 1 "$(quyen p1)"
nhac p1 '/paygrid:ceo góp 500k'
bang 'chủ quay lại thì hỏi chủ' 0 "$(quyen p1)"
# làm liên tục, không dừng lại hỏi
goi() { gui '{"session_id":"'"$1"'","hook_event_name":"PreToolUse","tool_name":"'"$2"'","tool_input":'"$3"'}' "$T"; }
het() { gui '{"session_id":"'"$1"'","hook_event_name":"Stop","stop_hook_active":false,"last_assistant_message":"Bạn chọn A hay B?","background_tasks":['"$2"'],"session_crons":[]}' "$T"; }
nhac p1 'dừng lại nhé'
bang 'ngoài lượt làm việc thì được dừng' '' "$(het p1)"
bang 'chủ đang ở đó thì được hỏi' '' "$(goi p1 AskUserQuestion '{"questions":[]}')"
goi p1 Skill '{"skill":"paygrid:luot"}'
bang 'trong lượt: không được hỏi chủ' deny "$(goi p1 AskUserQuestion '{"questions":[]}' | node -p 'JSON.parse(require("fs").readFileSync(0,"utf8")).hookSpecificOutput.permissionDecision')"
bang 'trong lượt: không khép lượt bằng câu hỏi' deny "$(goi p1 WrapUp '{"recap":"x","ask":"A?"}' | node -p 'JSON.parse(require("fs").readFileSync(0,"utf8")).hookSpecificOutput.permissionDecision')"
bang 'khép lượt không kèm câu hỏi thì được' '' "$(goi p1 WrapUp '{"recap":"x"}')"
bang 'chưa xong mà dừng thì bị giữ lại' block "$(het p1 | node -p 'JSON.parse(require("fs").readFileSync(0,"utf8")).decision')"
mot='{"id":"a","type":"subagent","status":"running"}'
bang 'hai nhân viên đang chạy thì được dừng chờ' '' "$(het p1 "$mot,$mot")"
bang 'một nhân viên, sổ không có gì mới: cứ chờ' '' "$(het p1 "$mot")"
noi_dung 'x' noi --tu ceo --toi user >/dev/null; n=$((n + 1))
bang 'một nhân viên, vừa có việc mới xong: nhắc giao thêm' 1 "$(het p1 "$mot" | grep -c 'Chỉ còn một nhân viên')"
bang 'cửa sổ khác không bị giữ' '' "$(het p2)"
nhac p1 '/paygrid:report'
bang 'chủ chen ngang: trả lời xong vẫn làm tiếp' 1 "$(het p1 | grep -c '"block"')"
bang 'và lại không được hỏi' 1 "$(goi p1 AskUserQuestion '{}' | grep -c deny)"
het p1 >/dev/null
bang 'phanh: đứng yên quá 3 lần thì cho nghỉ' '' "$(het p1)"
nhac p1 'Chạy /paygrid:luot một lượt'
bang 'lịch gọi lượt mới thì giữ lại' 1 "$(het p1 | grep -c '"block"')"
bang 'phanh: quá giờ thì cho nghỉ' '' "$(PAYGRID_LUOT_PHUT=0 het p1)"
nhac p1 '/paygrid:luot'
nhac p1 '/paygrid:run dừng'
bang 'chủ bảo dừng là dừng' '' "$(het p1)"
nhac p1 '/paygrid:run github'
bang 'cài chạy GitHub thì không ép làm lượt' '' "$(het p1)"
echo '# bản cũ' >mmo.sh
nhac p1 '/paygrid:run'
bang 'gõ run là vào một lượt thật' 1 "$(het p1 | grep -c '"block"')"
dung 'bản sao mmo.sh cũ được tự cập nhật' cmp mmo.sh "$P/scripts/mmo.sh"
nhac p1 '/paygrid:run dừng'
nhac p1 '/paygrid:ceo tình hình sao rồi'
bang 'công ty đã dừng thì nhắn CEO không tự chạy lại' '' "$(het p1)"
nhac p1 '/paygrid:run'
rm mmo-data/.dang-luot
nhac p1 '/paygrid:ceo thử thị trường nước ngoài'
bang 'đang chạy, chủ nhắn CEO: hộp xác nhận vẫn hiện cho chủ' 0 "$(ls -A mmo-data | grep -c mot-minh)"
bang 'và trả lời xong vẫn phải làm tiếp' 1 "$(het p1 | grep -c '"block"')"
nhac p1 '/paygrid:ceo dừng'
bang 'bảo CEO dừng là dừng' '' "$(het p1)"
loi_run=$(gui '{"session_id":"p1","hook_event_name":"UserPromptSubmit","prompt":"/paygrid:run"}' "$T")
bang 'gõ run thì CEO được dặn làm ngay' 1 "$(printf '%s' "$loi_run" | node -p 'JSON.parse(require("fs").readFileSync(0,"utf8")).hookSpecificOutput.additionalContext' | grep -c 'NGAY BÂY GIỜ')"
goi p1 Skill '{"skill":"paygrid:luot"}'
for _ in 1 2 3 4 5; do het p1 >/dev/null; done
bang 'vừa gõ run mà chưa ai làm thì không thả sớm' 1 "$(het p1 | grep -c 'muốn thấy đội làm việc ngay')"
bang 'nhưng vẫn có phanh' '' "$(het p1)"
bang 'các hook này không ghi vào sổ' "$n" "$(doc 'D.length')"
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
# "sleep" giả tắt launcher ngay khi nó bắt đầu nghỉ; "open" giả để không bật trình duyệt
printf '#!/bin/sh\nkill $PPID\n' >"$T/nha/.local/bin/sleep"
printf '#!/bin/sh\n' >"$T/nha/.local/bin/open"
chmod +x "$T/nha/.local/bin/sleep" "$T/nha/.local/bin/open"
chay() { HOME=$T/nha MMO_THUC=1 "$B" ./CHAY-247.command </dev/null 2>&1; }
gia 'echo "this workspace has not been trusted" >&2'
bang 'launcher dừng khi chưa tin cậy thư mục' 1 "$(chay | grep -c 'chưa được tin cậy')"
gia 'echo "goi: $*"'
kq=$(chay)
bang 'launcher chạy một lượt rồi nghỉ' 'goi: -p /paygrid:luot|Nghỉ 60 phút' "$(printf '%s' "$kq" | grep -o 'goi: .*')|$(printf '%s' "$kq" | grep -o 'Nghỉ [0-9]* phút')"
gia 'exit 1'
bang 'launcher lỗi thì thử lại sau' 1 "$(chay | grep -c 'không chạy được')"

truoc=$(cat mmo-data/*.js | wc -c)
dung 'cài lại' "$B" "$P/scripts/mmo.sh" khoi-tao --ten khác --von 999999999
bang 'cài lại giữ nguyên dữ liệu' "$truoc" "$(cat mmo-data/*.js | wc -c)"

bang 'đếm ký tự, không đếm byte, kể cả khi máy không khai báo ngôn ngữ' 0 "$(noi_dung "$(printf 'ế%.0s' $(seq 1 300))" bai-hoc --cho ceo --bang-chung x >/dev/null 2>&1; echo $?)"

# khóa ghi: xếp hàng lâu thì vẫn chờ, chỉ phá khóa của tiến trình đã chết
mkdir "$T/k" && cd "$T/k" && "$B" "$P/scripts/mmo.sh" khoi-tao --ten K >/dev/null
for i in $(seq 1 25); do noi_dung x quyet-dinh --tieu-de "$i" >/dev/null & done 2>/dev/null
(export KHOA_CHO=1; for i in $(seq 1 25); do noi_dung x quyet-dinh --tieu-de "$i" >/dev/null & done; wait)
wait
bang 'thiếu kiên nhẫn không làm trùng mã' '50 50' "$(doc 'D.filter(d=>d.t=="quyetdinh").length+" "+new Set(D.filter(d=>d.t=="quyetdinh").map(d=>d.id)).size')"
(exit 0) & chet=$!; wait $chet
echo "$chet.1" >mmo-data/.khoa-ghi
KHOA_CHO=3 dung 'khóa bị bỏ lại thì tự gỡ' noi_dung x quyet-dinh --tieu-de sau
mmo cau-hinh --nhan-tien 'VCB 1 A' >/dev/null # đã có nơi nhận tiền thì mới đòi dự án đang bán
echo "p $(date +%s) 0 1 0" >mmo-data/.dang-luot
mmo du-an --id d --ten D --trang-thai dang-ban >/dev/null
mmo du-an --id d2 --ten D2 --trang-thai tam-dung >/dev/null
sai 'dự án tạm dừng không tính' 'mới có 1 dự án đang bán' mmo nghi --ly-do 'chờ'
export PAYGRID_LUOT_PHUT=0
dung 'hết giờ thì được nghỉ' mmo nghi --ly-do 'chờ'
unset PAYGRID_LUOT_PHUT
mmo du-an --id d2 --ten D2 --trang-thai dang-ban >/dev/null
echo "p $(date +%s) 0 1 0" >mmo-data/.dang-luot
sai 'chưa ai làm gì thì chưa được nghỉ' 'chưa nhân viên nào' mmo nghi --ly-do 'chờ'
printf '%s' '{"hook_event_name":"SubagentStop","agent_type":"paygrid:sale","last_assistant_message":"x"}' | CLAUDE_PROJECT_DIR=$PWD "$B" "$P/scripts/hook.sh"
sai 'chưa kéo khách thì chưa được nghỉ' 'người lạ' mmo nghi --ly-do 'chờ'
keo() { printf 'đo sau 3 ngày' | mmo keo-khach --du-an d --kenh indexnow --link "$1"; }
sai 'bản nháp không phải kéo khách' 'địa chỉ' keo du-an/d/bai.md
dung 'ghi việc kéo khách' keo 'https://vi-du.deed.page/a'
sai 'không ghi lại việc cũ' 'đã làm rồi' keo 'https://vi-du.deed.page/a'
bang 'kéo khách hiện trong tình hình' 1 "$(mmo tinh-hinh | grep -c '"t":"keokhach"')"
dung 'hết việc thì nghỉ' mmo nghi --ly-do 'chờ khách "A"'
bang 'nghỉ là hết lượt, có ghi lý do' 'Nghỉ tới lượt sau: chờ khách "A"|0' "$(doc 'D.filter(d=>d.toi=="user").pop().nd')|$(ls -A mmo-data | grep -c dang-luot)"
mkdir "$T/m" && cd "$T/m" && "$B" "$P/scripts/mmo.sh" khoi-tao --ten M >/dev/null
# chưa có nơi nhận tiền: không đòi dự án đang bán, vẫn đòi có người làm và có kéo khách
echo "p $(date +%s) 0 1 0 0" >mmo-data/.dang-luot
sai 'chưa ai làm thì vẫn chưa được nghỉ' 'chưa nhân viên nào' mmo nghi --ly-do x
printf '%s' '{"hook_event_name":"SubagentStop","agent_type":"paygrid:sale","last_assistant_message":"x"}' | CLAUDE_PROJECT_DIR=$PWD "$B" "$P/scripts/hook.sh"
mmo du-an --id n --ten N --trang-thai dang-lam >/dev/null
printf 'đo' | mmo keo-khach --du-an n --kenh indexnow --link https://vi-du.deed.page/n >/dev/null
dung 'chưa có nơi nhận tiền thì làm xong là nghỉ được' mmo nghi --ly-do x
cd "$T/k"
bang 'không để lại khóa' '' "$(ls -A mmo-data | grep khoa)"
cd "$T"

# báo cáo một file
printf 'có </script> và <!-- trong lời nhắn' | mmo noi --tu ceo --toi user
dung 'xuất một file' mmo xuat
bang 'bản một file: dữ liệu đủ, không làm vỡ trang' "$(doc 'D.length')" "$(node -e 'const h=require("fs").readFileSync("BAO-CAO-MOT-FILE.html","utf8");globalThis.window=globalThis;for(const m of h.split("<div id=\"goc\"></div>")[1].split("</script>").slice(0,-2))(0,eval)(m.slice(m.indexOf("<script>")+8));console.log(Object.values(MMO_KEM).flat().length)')"

# runner: hai nơi dùng chung một kho
export GIT_CONFIG_GLOBAL=$T/gitconfig GIT_CONFIG_NOSYSTEM=1
git config --global init.defaultBranch main
git init -q --bare "$T/kho.git"
mkdir "$T/a" && cd "$T/a" && git init -q && git remote add origin "$T/kho.git"
"$B" "$P/scripts/mmo.sh" khoi-tao --ten A --von 1000 >/dev/null
echo 'của người khác' >rieng.txt
dung 'đồng bộ lần đầu vào kho trống' mmo dong-bo
bang 'không đưa file lạ lên kho' 0 "$(git ls-files | grep -c rieng.txt)"
mmo du-an --id x --ten X --trang-thai dang-ban >/dev/null
mmo thu --so-tien 100 --du-an x --noi-dung a --bang-chung b >/dev/null
dung 'đồng bộ lần hai' mmo dong-bo
git clone -q --depth 1 "file://$T/kho.git" "$T/b" # runner thường tải bản rút gọn
mmo thu --so-tien 20 --du-an x --noi-dung a2 --bang-chung b >/dev/null
echo '- chủ dặn A' >>so-tay/CEO.md
dung 'nơi A đẩy trước' mmo dong-bo
cd "$T/b"
mmo thu --so-tien 3 --du-an x --noi-dung b2 --bang-chung b >/dev/null
mmo thu --so-tien 5000 --du-an x --noi-dung 'nhầm' --bang-chung b >/dev/null
mmo huy --id M3 --ly-do nhầm >/dev/null
noi_dung 'cần vốn' xin --loai von --so-tien 7 --tieu-de v >/dev/null
mmo duyet --id R1 --ket-qua dong-y >/dev/null
mkdir -p so-tay && echo '- ghi chú B' >>so-tay/CEO.md
dung 'nơi B gộp rồi đẩy' mmo dong-bo
bang 'mã không trùng sau khi gộp' 'M1 M2 M3 M4' "$(doc 'D.filter(d=>/^(thu|chi)$/.test(d.t)).map(d=>d.id).join(" ")')"
bang 'hủy và góp vốn vẫn đúng khoản sau khi đánh lại mã' 1130 "$(mmo tinh-hinh | sed -n 's/^QUỸ[^:]*: \([0-9]*\) .*/\1/p')"
bang 'sổ tay giữ lời của cả hai nơi' 2 "$(grep -c 'chủ dặn A\|ghi chú B' so-tay/CEO.md)"
cd "$T/a"
dung 'nơi A nhận lại' mmo dong-bo
bang 'hai nơi giống hệt nhau' '' "$(diff "$T/a/mmo-data/so-cai.js" "$T/b/mmo-data/so-cai.js" 2>&1)"
dung 'tạo workflow' "$B" "$P/scripts/mmo.sh" cai-runner
bang 'runner tính ngày theo giờ Việt Nam' '+07:00' "$(CLAUDE_CODE_REMOTE=true "$B" -c '. mmo-data/lib.sh; t=$(now); echo "${t#"${t%??????}"}"')"
bang 'có repository thì nhắc lưu vào đó' 1 "$(mmo tinh-hinh | grep -c 'NƠI LƯU: repository.*dong-bo')"
bang 'GitHub Actions thì khỏi' 1 "$(GITHUB_ACTIONS=true "$B" mmo.sh tinh-hinh | grep -c 'tự lưu sau lượt')"
git remote set-url origin 'https://ai:bi-mat@example.invalid/a/b.git'
bang 'không in khóa truy cập' 0 "$(mmo tinh-hinh | grep -c bi-mat)"
git remote set-url origin "$T/khong-co.git"
sai 'mất kết nối thì báo ngay' 'không kết nối được với repository' mmo dong-bo
cd "$T"
bang 'chưa có repository thì nhắc' 1 "$(mmo tinh-hinh | grep -c 'CHƯA CÓ REPOSITORY')"
cd "$T"
sai 'thư mục thường thì không đồng bộ' 'không phải gốc' mmo dong-bo

echo "$((so - hong))/$so đạt"
[ $hong -eq 0 ]
