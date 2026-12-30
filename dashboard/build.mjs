// Đóng gói báo cáo thành MỘT file HTML duy nhất: người dùng chỉ cần bấm đúp để mở.
import { build } from 'esbuild';
import { readFile, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

const goc = fileURLToPath(new URL('.', import.meta.url));
const kq = await build({
  absWorkingDir: goc,
  entryPoints: { app: 'src/App.jsx', kieu: 'src/kieu.css' },
  bundle: true,
  minify: true,
  write: false,
  outdir: 'out',
  format: 'iife',
  jsx: 'automatic',
  target: ['chrome123', 'safari17.5', 'firefox121'],
  loader: { '.woff2': 'dataurl' },
  define: { 'process.env.NODE_ENV': '"production"' },
  legalComments: 'none',
  logLevel: 'warning',
});
const lay = (duoi) => kq.outputFiles.find((f) => f.path.endsWith(duoi)).text;
// Các chuỗi này trong JS sẽ làm trình duyệt hiểu sai chỗ kết thúc của thẻ <script>
const js = lay('app.js').replace(/<(?=!--|\/?script)/gi, '\\x3C');
const css = lay('kieu.css').replaceAll('</style', '<\\/style');

const html = `<!doctype html>
<html lang="vi">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Báo cáo CEO MMO</title>
<style>${css}</style>
</head>
<body>
<div id="goc"></div>
<!--DU-LIEU-->
<script>${js}</script>
</body>
</html>
`;
const dich = new URL('../plugins/paygrid/assets/BAO-CAO.html', import.meta.url);
await writeFile(dich, html);
console.log(`BAO-CAO.html: ${Math.round(Buffer.byteLength(html) / 1024)} KB`);

// Giấy phép của các thư viện nằm trong file đóng gói
const goi = ['react', 'react-dom', '@stylexjs/stylex', '@astryxdesign/core', '@astryxdesign/theme-neutral', '@fontsource/be-vietnam-pro'];
const giayPhep = [];
for (const ten of goi) {
  const doc = (f) => readFile(new URL(`node_modules/${ten}/${f}`, import.meta.url), 'utf8');
  const { version, license, homepage } = JSON.parse(await doc('package.json'));
  const chu = await doc('LICENSE').catch(() => `License: ${license}. ${homepage ? `See ${homepage}` : ""}\n`);
  giayPhep.push(`${ten} ${version}\n\n${chu.trim()}\n`);
}
await writeFile(new URL('../plugins/paygrid/assets/THIRD-PARTY.txt', import.meta.url), giayPhep.join(`\n${'='.repeat(72)}\n\n`));
