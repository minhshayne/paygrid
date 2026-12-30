// Mở báo cáo bằng Safari thật (chỉ chạy trên macOS): node tests/safari.mjs <thư mục đã cài>
import { spawn } from 'node:child_process';
import { appendFileSync, writeFileSync } from 'node:fs';
const thuMuc = process.argv[2];
const goc = 'http://127.0.0.1:4455';
const may = spawn('safaridriver', ['-p', '4455'], { stdio: 'inherit' });
const cho = (ms) => new Promise((x) => setTimeout(x, ms));
const goi = async (cach, duong, than) => {
  const tl = await fetch(goc + duong, { method: cach, body: than && JSON.stringify(than), signal: AbortSignal.timeout(30000) }).catch((e) => {
    throw new Error(`${cach} ${duong}: ${e.cause?.code ?? e.message}`);
  });
  const { value } = await tl.json();
  if (!tl.ok) throw new Error(JSON.stringify(value));
  return value;
};
let phien;
let hong = 0;
try {
  for (let i = 0; i < 20; i++) if (await goi('GET', '/status').then((v) => v.ready, () => false)) break; else await cho(500);
  phien = `/session/${(await goi('POST', '/session', { capabilities: { alwaysMatch: { browserName: 'safari' } } })).sessionId}`;
  const chu = () => goi('POST', `${phien}/execute/sync`, { script: 'return document.body.innerText', args: [] });
  const doi = async (ten, mau, giay) => {
    let c = '';
    for (let i = 0; i < giay * 2; i++) if ((c = await chu()).includes(mau)) return console.log(`đạt: ${ten}`); else await cho(500);
    hong++;
    console.log(`HỎNG: ${ten}. Trang đang hiện:\n${c.slice(0, 600)}`);
  };
  for (const f of ['BAO-CAO.html', 'BAO-CAO-MOT-FILE.html']) {
    await goi('POST', `${phien}/url`, { url: `file://${thuMuc}/${f}` });
    await doi(`Safari mở ${f} và đọc được sổ`, '123.000', 10);
    if (process.env.ANH) writeFileSync(`${process.env.ANH}/${f}.png`, Buffer.from(await goi('GET', `${phien}/screenshot`), 'base64'));
  }
  await goi('POST', `${phien}/url`, { url: `file://${thuMuc}/BAO-CAO.html` });
  await doi('mở lại', '123.000', 10);
  appendFileSync(`${thuMuc}/mmo-data/so-cai.js`, 'mmo({"t":"cauhinh","ts":"2026-01-01T00:00:00+07:00","muc_tieu":0,"chu_ky":30,"nhan_tien":"","ten":"Ten vua doi"});\n');
  await doi('trang đang mở tự cập nhật', 'Ten vua doi', 25);
} catch (e) {
  hong++;
  console.log(`HỎNG: ${e.message}`);
} finally {
  if (phien) await goi('DELETE', phien).catch(() => {});
  may.kill();
}
process.exit(hong ? 1 : 0);
