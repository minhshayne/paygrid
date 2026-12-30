// Đọc sổ sách từ các file mmo-data/*.js nằm cạnh BAO-CAO.html.
// Mở bằng double-click (file://) thì trình duyệt cấm fetch, nhưng vẫn cho nạp thẻ <script>:
// mỗi file dữ liệu là các dòng  mmo({...});  và hàm mmo() dưới đây gom chúng lại.

// Bản "một file" (mmo.sh xuat) mang sẵn dữ liệu trong window.MMO_KEM
window.mmo = (dong) => {
  const the = document.currentScript;
  if (the) (the.dong ??= []).push(dong);
};

// -> mảng dòng | null (không có file) | 'hong' (file lỗi cú pháp, hoặc đang được ghi dở)
export function napFile(ten) {
  if (window.MMO_KEM) return Promise.resolve(window.MMO_KEM[ten] ?? null);
  return new Promise((xong) => {
    const the = document.createElement('script');
    the.src = `mmo-data/${ten}.js?v=${Date.now()}`;
    the.onload = () => {
      the.remove();
      xong(the.dong ?? 'hong');
    };
    the.onerror = () => {
      the.remove();
      xong(null);
    };
    document.head.append(the);
  });
}

export const NHAN_VIEN = {
  ceo: 'CEO',
  user: 'Bạn',
  'y-tuong': 'Ý tưởng',
  'kiem-duyet': 'Kiểm duyệt',
  'tai-khoan': 'Tài khoản',
  'san-xuat': 'Sản xuất',
  tester: 'Tester',
  marketing: 'Marketing',
  sale: 'Sale',
  'tai-chinh': 'Tài chính',
};

export const tenNguoi = (ma) => NHAN_VIEN[ma] ?? (ma === 'general-purpose' || ma === 'claude' ? 'Thời vụ' : ma);

export const tenNghe = (ma) => (ma === 'chung' ? 'mọi người' : tenNguoi(ma));

const maNhanVien = (loai) => (loai || 'general-purpose').replace(/^[^:]+:/, '');

export const ngayCua = (ts) => ts.slice(0, 10);

export function homNay(d = new Date()) {
  const hai = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${hai(d.getMonth() + 1)}-${hai(d.getDate())}`;
}

export function docSo(dong) {
  const so = { cauHinh: {}, ngay: [], duAn: new Map(), quyetDinh: [], yeuCau: [], tien: [], von: [], baiHoc: [], cuoi: '' };
  const yc = new Map();
  const huy = new Map();
  for (const d of dong) {
    if (d.ts && d.ts > so.cuoi) so.cuoi = d.ts;
    if (d.t === 'cauhinh') so.cauHinh = d;
    else if (d.t === 'ngay') so.ngay.push(d.d);
    else if (d.t === 'duan') so.duAn.set(d.id, { ...d, tu: so.duAn.get(d.id)?.tu ?? d.ts });
    else if (d.t === 'quyetdinh') so.quyetDinh.push(d);
    else if (d.t === 'xin') {
      const y = { ...d };
      yc.set(d.id, y);
      so.yeuCau.push(y);
    } else if (d.t === 'duyet' && yc.has(d.id)) yc.get(d.id).duyet = d;
    else if (d.t === 'thu' || d.t === 'chi') so.tien.push({ ...d });
    else if (d.t === 'von' || d.t === 'rut') so.von.push(d);
    else if (d.t === 'baihoc') so.baiHoc.push(d);
    else if (d.t === 'huy') huy.set(d.id, d);
  }
  for (const m of so.tien) m.huy = huy.get(m.id);
  return so;
}

// Tin nhắn của một ngày: log tự động từ hook + câu CEO tự ghi + sự kiện trong sổ cái
export function docChat(dong, so, ngay) {
  const tin = [];
  const daNop = new Set();
  for (const d of dong) {
    if (d.t === 'noi') {
      tin.push({ ts: d.ts, tu: d.tu, toi: d.toi, nd: d.nd });
      continue;
    }
    if (d.t !== 'hook') continue;
    const r = d.raw;
    if (r.hook_event_name === 'PreToolUse' && r.tool_name === 'SubagentHandback') {
      daNop.add(r.agent_id);
      tin.push({ ts: d.ts, tu: maNhanVien(r.agent_type), toi: 'ceo', nd: r.tool_input?.message });
    } else if (r.hook_event_name === 'PreToolUse') {
      tin.push({
        ts: d.ts,
        tu: r.agent_type ? maNhanVien(r.agent_type) : 'ceo',
        toi: maNhanVien(r.tool_input?.subagent_type),
        nd: r.tool_input?.prompt,
      });
    } else if (r.hook_event_name === 'SubagentStop' && !daNop.has(r.agent_id)) {
      tin.push({ ts: d.ts, tu: maNhanVien(r.agent_type), toi: 'ceo', nd: r.last_assistant_message });
    }
  }
  const suKien = [
    ...so.quyetDinh.map((q) => ({ ts: q.ts, suKien: `Quyết định ${q.id}: ${q.tieu_de}` })),
    ...so.yeuCau.map((y) => ({ ts: y.ts, suKien: `Chờ bạn ${y.id}: ${y.tieu_de}` })),
    ...so.yeuCau.filter((y) => y.duyet).map((y) => ({ ts: y.duyet.ts, suKien: `Bạn trả lời ${y.id}: ${KET_QUA[y.duyet.ket_qua]}` })),
    ...so.tien.map((m) => ({ ts: m.ts, suKien: `${m.t === 'thu' ? 'Thu' : 'Chi'} ${dong_(m.so_tien)}: ${m.noi_dung}${m.huy ? ' (đã hủy)' : ''}` })),
    ...so.von.map((v) => ({ ts: v.ts, suKien: `Bạn ${v.t === 'von' ? 'góp vốn' : 'rút'} ${dong_(v.so_tien)}` })),
    ...so.baiHoc.map((b) => ({ ts: b.ts, suKien: `Bài học ${b.id} cho ${tenNghe(b.cho)}: ${b.nd}` })),
  ].filter((s) => ngayCua(s.ts) === ngay);
  // sort() ổn định nên các dòng cùng giây giữ nguyên thứ tự ghi
  return [...tin.filter((t) => typeof t.nd === 'string' && t.nd.trim()), ...suKien].sort((a, b) => (a.ts < b.ts ? -1 : a.ts > b.ts ? 1 : 0));
}

export const KET_QUA = { 'dong-y': 'Đồng ý', 'tu-choi': 'Từ chối', xong: 'Đã làm xong' };
export const TRANG_THAI = {
  'y-tuong': ['Ý tưởng', 'neutral'],
  'dang-lam': ['Đang làm', 'accent'],
  'dang-ban': ['Đang bán', 'success'],
  'tam-dung': ['Tạm dừng', 'warning'],
  dung: ['Đã dừng', 'neutral'],
};

const dinhDang = new Intl.NumberFormat('vi-VN');
const gon = new Intl.NumberFormat('vi-VN', { maximumFractionDigits: 1 });
export const dong_ = (n) => `${dinhDang.format(n)}\u00a0₫`;
export const dongGon = (n) =>
  n >= 1e9 ? `${gon.format(n / 1e9)} tỷ` : n >= 1e6 ? `${gon.format(n / 1e6)} tr` : n >= 1e3 ? `${gon.format(n / 1e3)}k` : gon.format(n);
export const ngayVN = (d) => d.split('-').reverse().join('/');
export const gio = (ts) => ts.slice(11, 16);

export function tong(tien, loai, dau = '') {
  let s = 0;
  for (const m of tien) if (m.t === loai && !m.huy && m.ngay.startsWith(dau)) s += m.so_tien;
  return s;
}

// Tiền CEO được toàn quyền dùng
export const quy = (so) => tong(so.tien, 'thu') - tong(so.tien, 'chi') + gop(so);
export const gop = (so) => so.von.reduce((s, v) => s + (v.t === 'von' ? v.so_tien : -v.so_tien), 0);

// Dãy cột cho biểu đồ: 30 ngày hoặc 12 tháng gần nhất
export function chuoi(tien, kieu, nay = new Date()) {
  const cot = [];
  if (kieu === 'ngay') {
    for (let i = 29; i >= 0; i--) {
      const k = homNay(new Date(nay.getFullYear(), nay.getMonth(), nay.getDate() - i));
      cot.push({ k, nhan: `${k.slice(8)}/${k.slice(5, 7)}`, dayDu: ngayVN(k) });
    }
  } else {
    for (let i = 11; i >= 0; i--) {
      const k = homNay(new Date(nay.getFullYear(), nay.getMonth() - i, 1)).slice(0, 7);
      cot.push({ k, nhan: `T${Number(k.slice(5))}`, dayDu: `Tháng ${Number(k.slice(5))}/${k.slice(0, 4)}` });
    }
  }
  for (const c of cot) {
    c.thu = tong(tien, 'thu', c.k);
    c.chi = tong(tien, 'chi', c.k);
  }
  return cot;
}
