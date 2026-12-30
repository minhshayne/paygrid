// Mở báo cáo bằng trình duyệt như khi bấm đúp rồi kiểm tra chữ hiện trên trang.
//   node tests/safari.mjs <thư mục đã cài> [lệnh mở, mặc định: open -a Safari]
// Mở một bản sao có gắn thêm đoạn gửi chữ đang hiện về cổng nội bộ, vì macOS chặn điều khiển Safari từ ngoài.
import { spawn } from 'node:child_process';
import { appendFileSync, readFileSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';
const [thuMuc, ...lenhMo] = process.argv.slice(2);
const mo = lenhMo.length ? lenhMo : ['open', '-a', 'Safari'];
const chu = {};
const may = createServer((yc, tl) => {
  let than = '';
  yc.on('data', (d) => (than += d)).on('end', () => {
    chu[yc.url.slice(1)] = than;
    tl.end();
  });
}).listen(0, '127.0.0.1');
await new Promise((x) => may.once('listening', x));
const moBan = (ten) => {
  const gui = `<script>setInterval(()=>fetch('http://127.0.0.1:${may.address().port}/${ten}',{method:'POST',mode:'no-cors',body:document.body.innerText}),500)</script></body>`;
  const html = readFileSync(`${thuMuc}/${ten}.html`, 'utf8');
  const cho = html.lastIndexOf('</body>');
  writeFileSync(`${thuMuc}/thu-${ten}.html`, html.slice(0, cho) + gui + html.slice(cho + 7));
  spawn(mo[0], [...mo.slice(1), `${thuMuc}/thu-${ten}.html`], { stdio: 'inherit' }).unref();
};
let hong = 0;
async function doi(ten, trang, mau, giay) {
  for (let i = 0; i < giay * 4; i++) {
    if (chu[trang]?.includes(mau)) return console.log(`đạt: ${ten}`);
    await new Promise((x) => setTimeout(x, 250));
  }
  hong++;
  console.log(`HỎNG: ${ten}. Trang đang hiện: ${chu[trang]?.slice(0, 600) ?? '(trang không chạy)'}`);
}
moBan('BAO-CAO');
await doi('mở BAO-CAO.html và đọc được sổ nằm cạnh', 'BAO-CAO', '123.000', 40);
appendFileSync(`${thuMuc}/mmo-data/so-cai.js`, 'mmo({"t":"cauhinh","ts":"2026-01-01T00:00:00+07:00","muc_tieu":0,"chu_ky":30,"nhan_tien":"","ten":"Ten vua doi"});\n');
await doi('trang đang mở tự cập nhật', 'BAO-CAO', 'Ten vua doi', 25);
moBan('BAO-CAO-MOT-FILE');
await doi('mở bản một file', 'BAO-CAO-MOT-FILE', '123.000', 20);
process.exit(hong ? 1 : 0);
