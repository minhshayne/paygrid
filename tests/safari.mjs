// Mở báo cáo bằng Safari như khi bấm đúp, rồi đọc chữ trên trang (chỉ chạy trên macOS).
// Không dùng safaridriver vì chế độ đó cấm mở file trên máy.   node tests/safari.mjs <thư mục đã cài>
import { execFileSync } from 'node:child_process';
import { appendFileSync, writeFileSync } from 'node:fs';
const thuMuc = process.argv[2];
const lenh = (ten, ...ts) => {
  try {
    return execFileSync(ten, ts, { encoding: 'utf8', timeout: 20000 });
  } catch (e) {
    return `[${ten} lỗi] ${e.stderr || e.message}`;
  }
};
const chu = () => lenh('osascript', '-e', 'tell application "Safari" to get text of front document');
const cho = (ms) => new Promise((x) => setTimeout(x, ms));
let hong = 0;
async function doi(ten, mau, giay) {
  let c = '';
  const han = Date.now() + giay * 1000;
  while (Date.now() < han) {
    if ((c = chu()).includes(mau)) return console.log(`đạt: ${ten}`);
    await cho(500);
  }
  hong++;
  const o = lenh('osascript', '-e', 'tell application "Safari" to get {count of documents, URL of front document, name of front document, length of (source of front document)}');
  console.log(`HỎNG: ${ten}. Safari: ${o.trim()}. Trang đang hiện:\n${c.slice(0, 600)}`);
  if (process.env.ANH) console.log(lenh('screencapture', '-x', `${process.env.ANH}/${hong}.png`));
}
// Trang đối chứng: nếu trang này cũng hỏng thì lỗi ở cách đo, không phải ở báo cáo
writeFileSync(`${thuMuc}/mmo-data/thu.js`, 'document.body.append("script ben canh da chay")');
writeFileSync(`${thuMuc}/thu.html`, '<!doctype html><meta charset=utf-8><body><p>trang doi chung</p><script src="mmo-data/thu.js"></script></body>');
lenh('open', '-a', 'Safari', `${thuMuc}/thu.html`);
await doi('đối chứng: Safari mở file', 'trang doi chung', 20);
await doi('đối chứng: script nằm cạnh file', 'script ben canh da chay', 5);
lenh('open', '-a', 'Safari', `${thuMuc}/BAO-CAO.html`);
await doi('Safari mở BAO-CAO.html và đọc được sổ', '123.000', 30);
appendFileSync(`${thuMuc}/mmo-data/so-cai.js`, 'mmo({"t":"cauhinh","ts":"2026-01-01T00:00:00+07:00","muc_tieu":0,"chu_ky":30,"nhan_tien":"","ten":"Ten vua doi"});\n');
await doi('trang đang mở tự cập nhật', 'Ten vua doi', 25);
lenh('open', '-a', 'Safari', `${thuMuc}/BAO-CAO-MOT-FILE.html`);
await doi('Safari mở bản một file', 'Xưởng số', 20);
process.exit(hong ? 1 : 0);
