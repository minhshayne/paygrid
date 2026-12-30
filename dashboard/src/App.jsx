import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { createRoot } from 'react-dom/client';
import { Theme } from '@astryxdesign/core/theme';
import { InternationalizationProvider } from '@astryxdesign/core/i18n';
import viVN from '@astryxdesign/core/locales/vi-VN.generated.js';
import { neutralTheme } from '@astryxdesign/theme-neutral/built';
import { Avatar } from '@astryxdesign/core/Avatar';
import { Badge } from '@astryxdesign/core/Badge';
import { Banner } from '@astryxdesign/core/Banner';
import { Button } from '@astryxdesign/core/Button';
import { Card } from '@astryxdesign/core/Card';
import { ChatMessage, ChatMessageBubble, ChatMessageList, ChatMessageMetadata, ChatSystemMessage } from '@astryxdesign/core/Chat';
import { Collapsible } from '@astryxdesign/core/Collapsible';
import { EmptyState } from '@astryxdesign/core/EmptyState';
import { Grid } from '@astryxdesign/core/Grid';
import { Heading } from '@astryxdesign/core/Heading';
import { HStack } from '@astryxdesign/core/HStack';
import { Link } from '@astryxdesign/core/Link';
import { List, ListItem } from '@astryxdesign/core/List';
import { Markdown } from '@astryxdesign/core/Markdown';
import { ProgressBar } from '@astryxdesign/core/ProgressBar';
import { SegmentedControl, SegmentedControlItem } from '@astryxdesign/core/SegmentedControl';
import { Selector } from '@astryxdesign/core/Selector';
import { StatusDot } from '@astryxdesign/core/StatusDot';
import { Tab, TabList } from '@astryxdesign/core/TabList';
import { Table, pixel } from '@astryxdesign/core/Table';
import { Text } from '@astryxdesign/core/Text';
import { VStack } from '@astryxdesign/core/VStack';
import { BieuDo } from './BieuDo.jsx';
import { KET_QUA, NHAN_VIEN, TRANG_THAI, chuoi, docChat, docSo, dong_, gio, gop, homNay, napFile, ngayCua, ngayVN, quy, tenNghe, tenNguoi, tong } from './kho.js';

const CHU_KY_DOC = 15000;

// Nạp lại một file theo chu kỳ, chỉ đổi state khi có dòng mới (file chỉ ghi nối thêm)
function useFile(ten) {
  const [kq, setKq] = useState({ ten: null, dong: undefined, hong: false });
  const loi = useRef(0);
  const doc = useCallback(async () => {
    if (!ten) return;
    const dong = await napFile(ten);
    // 'hong' một hai lần là bình thường: có thể đọc đúng lúc file đang được ghi
    loi.current = dong === 'hong' ? loi.current + 1 : 0;
    setKq((cu) => {
      if (dong === 'hong') return { ...cu, ten, dong: cu.ten === ten ? cu.dong : undefined, hong: loi.current >= 3 };
      if (cu.ten === ten && !cu.hong && cu.dong !== undefined && cu.dong?.length === dong?.length) return cu;
      return { ten, dong, hong: false };
    });
  }, [ten]);
  useEffect(() => {
    loi.current = 0;
    doc();
    const hen = setInterval(() => document.visibilityState === 'visible' && doc(), CHU_KY_DOC);
    const hien = () => document.visibilityState === 'visible' && doc();
    document.addEventListener('visibilitychange', hien);
    return () => {
      clearInterval(hen);
      document.removeEventListener('visibilitychange', hien);
    };
  }, [doc]);
  return kq.ten === ten ? kq : { ten, dong: undefined, hong: false };
}

// Đếm phút để "hôm nay" và trạng thái hoạt động không bị cũ khi mở trang cả ngày
function useBayGio() {
  const [t, setT] = useState(() => new Date());
  useEffect(() => {
    const hen = setInterval(() => setT(new Date()), 60000);
    return () => clearInterval(hen);
  }, []);
  return t;
}

function saoChep(chu) {
  // navigator.clipboard không có trên file:// ở một số trình duyệt
  const o = document.createElement('textarea');
  o.value = chu;
  o.style.position = 'fixed';
  o.style.opacity = '0';
  document.body.append(o);
  o.select();
  const ok = document.execCommand('copy');
  o.remove();
  if (!ok) navigator.clipboard?.writeText(chu);
}

function NutChep({ label, chu, variant }) {
  const [xong, setXong] = useState(false);
  return (
    <Button
      size="sm"
      variant={variant}
      label={xong ? 'Đã sao chép' : label}
      onClick={() => {
        saoChep(chu);
        setXong(true);
        setTimeout(() => setXong(false), 2000);
      }}
    />
  );
}

// Ảnh trong nội dung do AI lấy từ web: không tự tải để tránh bị theo dõi, chỉ để lại đường dẫn
const THANH_PHAN = { image: ({ src, alt }) => <Link href={src} target="_blank">{alt || 'Hình ảnh'}</Link> };

function VanBan({ children }) {
  return (
    <Markdown density="compact" headingLevelStart={4} components={THANH_PHAN}>
      {children}
    </Markdown>
  );
}

function VanBanGon({ children }) {
  const dai = children.length > 700;
  const [mo, setMo] = useState(false);
  return (
    <>
      <div className={dai && !mo ? 'cat-ngan' : undefined}>
        <VanBan>{children}</VanBan>
      </div>
      {dai && <Button variant="ghost" size="sm" label={mo ? 'Thu gọn' : 'Xem thêm'} aria-expanded={mo} onClick={() => setMo(!mo)} />}
    </>
  );
}

function The({ nhan, so, phu, children }) {
  return (
    <Card>
      <VStack gap={1}>
        <Text type="supporting" color="secondary">{nhan}</Text>
        <Text type="display-3" as="div" display="block">{so}</Text>
        {phu && <Text type="supporting" color="secondary">{phu}</Text>}
        {children}
      </VStack>
    </Card>
  );
}

function BieuDoDoanhThu({ so, nay }) {
  const [kieu, setKieu] = useState('ngay');
  const khoaNay = homNay(nay);
  const cot = useMemo(() => chuoi(so.tien, kieu, nay), [so, kieu, khoaNay]);
  const tongThu = cot.reduce((s, c) => s + c.thu, 0);
  const ky = kieu === 'ngay' ? '30 ngày gần nhất' : '12 tháng gần nhất';
  return (
    <Card>
      <VStack gap={4}>
        <HStack justify="between" align="center" gap={3} wrap="wrap">
          <VStack gap={0.5}>
            <Heading level={2}>Doanh thu {ky}</Heading>
            <Text color="secondary">
              {tongThu > 0 ? `Tổng ${dong_(tongThu)}, chỉ tính tiền đã về` : 'Chưa có tiền về trong khoảng này'}
            </Text>
          </VStack>
          <SegmentedControl value={kieu} onChange={setKieu} label="Xem theo">
            <SegmentedControlItem value="ngay" label="Theo ngày" />
            <SegmentedControlItem value="thang" label="Theo tháng" />
          </SegmentedControl>
        </HStack>
        <BieuDo cot={cot} nhan={`Biểu đồ doanh thu ${ky}`} />
        <Collapsible trigger={<Text>Xem dạng bảng</Text>} defaultIsOpen={false}>
          <Table
            data={[...cot].reverse()}
            idKey="k"
            density="compact"
            columns={[
              { key: 'dayDu', header: kieu === 'ngay' ? 'Ngày' : 'Tháng' },
              { key: 'thu', header: 'Doanh thu', align: 'end', renderCell: (c) => dong_(c.thu) },
              { key: 'chi', header: 'Chi phí', align: 'end', renderCell: (c) => dong_(c.chi) },
              { key: 'lai', header: 'Lãi', align: 'end', renderCell: (c) => dong_(c.thu - c.chi) },
            ]}
          />
        </Collapsible>
      </VStack>
    </Card>
  );
}

function TongQuan({ so, nay, cho, sangTab }) {
  const ngay = homNay(nay);
  const thang = ngay.slice(0, 7);
  const thuThang = tong(so.tien, 'thu', thang);
  const chiThang = tong(so.tien, 'chi', thang);
  const mucTieu = so.cauHinh.muc_tieu || 0;
  const thuTu = ['dang-ban', 'dang-lam', 'y-tuong', 'tam-dung', 'dung'];
  const duAn = [...so.duAn.values()].sort((a, b) => thuTu.indexOf(a.trang_thai) - thuTu.indexOf(b.trang_thai));
  return (
    <VStack gap={5}>
      {cho.length > 0 && (
        <Banner
          status="warning"
          title={`CEO đang chờ bạn ${cho.length} việc`}
          description={cho[0].tieu_de}
          endContent={<Button size="sm" label="Xem" onClick={() => sangTab('can-ban')} />}
        />
      )}
      <Grid columns={{ minWidth: 200, max: 4 }} gap={3}>
        <The nhan="Doanh thu hôm nay" so={dong_(tong(so.tien, 'thu', ngay))} phu={`Chi ${dong_(tong(so.tien, 'chi', ngay))}`} />
        <The nhan="Doanh thu tháng này" so={dong_(thuThang)} phu={mucTieu ? `Mục tiêu ${dong_(mucTieu)}` : undefined}>
          {mucTieu > 0 && <ProgressBar label="Tiến độ mục tiêu tháng" isLabelHidden value={Math.min(thuThang, mucTieu)} max={mucTieu} />}
        </The>
        <The nhan="Lãi tháng này" so={dong_(thuThang - chiThang)} phu={`Chi ${dong_(chiThang)}`} />
        <The nhan="Quỹ CEO đang có" so={dong_(quy(so))} phu={`Bạn góp ${dong_(gop(so))}, lãi từ đầu ${dong_(tong(so.tien, 'thu') - tong(so.tien, 'chi'))}`} />
      </Grid>
      <BieuDoDoanhThu so={so} nay={nay} />
      <div className="hai-cot">
        <VStack gap={2}>
          <Heading level={2}>Dự án</Heading>
          {duAn.length === 0 ? (
            <EmptyState isCompact title="Chưa có dự án" description="CEO sẽ mở dự án sau khi chọn được ý tưởng." />
          ) : (
            <Table
              data={duAn}
              idKey="id"
              verticalAlign="top"
              columns={[
                {
                  key: 'ten',
                  header: 'Tên',
                  renderCell: (d) => (
                    <VStack gap={0.5}>
                      <Text weight="medium">{d.ten}</Text>
                      {d.ghi_chu && <Text type="supporting" color="secondary">{d.ghi_chu}</Text>}
                      <HStack gap={1.5} align="center">
                        <StatusDot variant={TRANG_THAI[d.trang_thai][1]} label={TRANG_THAI[d.trang_thai][0]} />
                        <Text type="supporting">{TRANG_THAI[d.trang_thai][0]}</Text>
                      </HStack>
                    </VStack>
                  ),
                },
                { key: 'thu', header: 'Đã thu', align: 'end', renderCell: (d) => dong_(tong(so.tien.filter((m) => m.du_an === d.id), 'thu')) },
              ]}
            />
          )}
        </VStack>
        <VStack gap={2}>
          <HStack justify="between" align="center">
            <Heading level={2}>Quyết định mới</Heading>
            {so.quyetDinh.length > 5 && <Button variant="ghost" size="sm" label="Xem tất cả" onClick={() => sangTab('quyet-dinh')} />}
          </HStack>
          {so.quyetDinh.length === 0 ? (
            <EmptyState isCompact title="Chưa có quyết định" description="Mỗi quyết định của CEO kèm lý do sẽ hiện ở đây." />
          ) : (
            <List hasDividers edge="flush">
              {so.quyetDinh.slice(-5).reverse().map((q) => (
                <ListItem key={q.id} label={q.tieu_de} description={`${gio(q.ts)}, ${ngayVN(ngayCua(q.ts))}`} />
              ))}
            </List>
          )}
        </VStack>
      </div>
    </VStack>
  );
}

function TroChuyen({ so, nay }) {
  const ngayCo = so.ngay;
  const homNay_ = homNay(nay);
  const [chon, setChon] = useState(null);
  const [ai, setAi] = useState('tat-ca');
  const ngay = chon ?? ngayCo[ngayCo.length - 1];
  const { dong, hong } = useFile(ngay ? `chat-${ngay}` : null);
  const tin = useMemo(() => (Array.isArray(dong) ? docChat(dong, so, ngay) : []), [dong, so, ngay]);
  const nguoi = useMemo(() => {
    const co = new Set(tin.flatMap((t) => (t.suKien ? [] : [t.tu, t.toi])));
    co.delete('ceo');
    return [...co].sort((a, b) => Object.keys(NHAN_VIEN).indexOf(a) - Object.keys(NHAN_VIEN).indexOf(b));
  }, [tin]);
  const loc = nguoi.includes(ai) ? ai : 'tat-ca';
  const hien = loc === 'tat-ca' ? tin : tin.filter((t) => t.tu === loc || t.toi === loc);

  // Mở tab là thấy tin mới nhất; sau đó chỉ cuộn theo nếu người đọc đang ở cuối trang
  const daCuon = useRef(null);
  useEffect(() => {
    if (!hien.length) return;
    const goc = document.documentElement;
    const oCuoi = goc.scrollHeight - goc.scrollTop - goc.clientHeight < 400;
    if (daCuon.current !== ngay || oCuoi) goc.scrollTop = goc.scrollHeight;
    daCuon.current = ngay;
  }, [hien.length, ngay]);

  if (!ngay) return <EmptyState title="Chưa có cuộc trao đổi nào" description="Mở Claude trong thư mục này và gõ /paygrid:run để CEO bắt đầu." />;
  return (
    <VStack gap={4}>
      <HStack gap={3} wrap="wrap" className="thanh-loc">
        <Selector
          label="Ngày"
          value={ngay}
          onChange={setChon}
          options={[...ngayCo].reverse().map((d) => ({ value: d, label: d === homNay_ ? `Hôm nay, ${ngayVN(d)}` : ngayVN(d) }))}
        />
        <Selector
          label="Trao đổi với"
          value={loc}
          onChange={setAi}
          options={[{ value: 'tat-ca', label: 'Tất cả' }, ...nguoi.map((n) => ({ value: n, label: tenNguoi(n) }))]}
        />
      </HStack>
      {(hong || dong === null) && (
        <Banner status="error" title="Không đọc được trao đổi của ngày này" description={`File mmo-data/chat-${ngay}.js bị thiếu hoặc bị hỏng. Các ngày khác và sổ thu chi không bị ảnh hưởng.`} />
      )}
      <ChatMessageList align="top" gap={4}>
        {hien.map((t, i) =>
          t.suKien ? (
            <ChatSystemMessage key={i}>{gio(t.ts)} · {t.suKien}</ChatSystemMessage>
          ) : (
            <ChatMessage
              key={i}
              sender={t.tu === 'ceo' ? 'user' : 'assistant'}
              avatar={<Avatar name={tenNguoi(t.tu)} size="md" />}>
              <ChatMessageBubble
                className={t.tu === 'ceo' ? 'tin-ceo' : undefined}
                name={`${tenNguoi(t.tu)} gửi ${tenNguoi(t.toi)}`}
                metadata={<ChatMessageMetadata timestamp={gio(t.ts)} />}>
                <VanBanGon>{t.nd}</VanBanGon>
              </ChatMessageBubble>
            </ChatMessage>
          ),
        )}
      </ChatMessageList>
    </VStack>
  );
}

function QuyetDinh({ so }) {
  if (!so.quyetDinh.length) return <EmptyState title="Chưa có quyết định nào" description="Mỗi quyết định của CEO kèm lý do sẽ hiện ở đây." />;
  return (
    <List hasDividers edge="flush">
      {[...so.quyetDinh].reverse().map((q) => (
        <ListItem
          key={q.id}
          align="start"
          label={<Text weight="semibold">{q.tieu_de}</Text>}
          description={
            <VStack gap={1}>
              <Text type="supporting" color="secondary">
                {q.id}, {gio(q.ts)} ngày {ngayVN(ngayCua(q.ts))}
                {q.du_an && `, dự án ${so.duAn.get(q.du_an)?.ten ?? q.du_an}`}
              </Text>
              <VanBan>{q.ly_do}</VanBan>
            </VStack>
          }
        />
      ))}
    </List>
  );
}

function CanBan({ so, cho }) {
  const xong = so.yeuCau.filter((y) => y.duyet).reverse();
  return (
    <VStack gap={6}>
      {cho.length === 0 ? (
        <EmptyState title="Không có việc nào chờ bạn" description="Khi CEO cần bạn làm một việc hoặc góp thêm vốn, yêu cầu sẽ hiện ở đây." />
      ) : (
        <VStack gap={3}>
          <Text color="secondary">Để trả lời: bấm sao chép, mở Claude trong thư mục này rồi dán vào ô chat.</Text>
          {cho.map((y) => (
            <Card key={y.id}>
              <VStack gap={3}>
                <VStack gap={1}>
                  <HStack justify="between" align="start" gap={3}>
                    <Heading level={3}>{y.tieu_de}</Heading>
                    {y.loai === 'von' && <Heading level={3} className="khong-ngat">{dong_(y.so_tien)}</Heading>}
                  </HStack>
                  <Text type="supporting" color="secondary">
                    {y.id}, {y.loai === 'von' ? 'xin góp thêm vốn' : 'nhờ bạn làm'}, {gio(y.ts)} ngày {ngayVN(ngayCua(y.ts))}
                  </Text>
                </VStack>
                <VanBan>{y.ly_do}</VanBan>
                <HStack gap={2} wrap="wrap">
                  {y.loai === 'von' ? (
                    <NutChep variant="primary" label="Sao chép: đồng ý" chu={`/paygrid:ceo ${y.id} đồng ý`} />
                  ) : (
                    <NutChep variant="primary" label="Sao chép: đã làm xong" chu={`/paygrid:ceo ${y.id} xong`} />
                  )}
                  <NutChep label="Sao chép: từ chối" chu={`/paygrid:ceo ${y.id} từ chối`} />
                </HStack>
              </VStack>
            </Card>
          ))}
        </VStack>
      )}
      {xong.length > 0 && (
        <VStack gap={2}>
          <Heading level={2}>Đã trả lời</Heading>
          <Table
            data={xong}
            idKey="id"
            columns={[
              { key: 'tieu_de', header: 'Yêu cầu', renderCell: (y) => `${y.id}: ${y.tieu_de}` },
              { key: 'so_tien', header: 'Số tiền', align: 'end', renderCell: (y) => (y.loai === 'von' ? dong_(y.so_tien) : '') },
              { key: 'kq', header: 'Bạn trả lời', renderCell: (y) => KET_QUA[y.duyet.ket_qua] + (y.duyet.loi ? `: “${y.duyet.loi}”` : '') },
            ]}
          />
        </VStack>
      )}
    </VStack>
  );
}

function BaiHoc({ so }) {
  if (!so.baiHoc.length)
    return <EmptyState title="Chưa có bài học nào" description="Khi có kết quả thật, CEO đúc kết thành bài học ở đây. Nhân viên AI tự động đọc trước khi làm việc." />;
  return (
    <VStack gap={3}>
      <Text color="secondary">Nhân viên AI được đọc các bài học của nghề mình trước mỗi việc. Đây là toàn bộ lịch sử, kể cả bài CEO đã sửa hoặc gộp về sau.</Text>
      <List hasDividers edge="flush">
        {[...so.baiHoc].reverse().map((b) => (
          <ListItem
            key={b.id}
            align="start"
            label={<Text weight="semibold">{b.nd}</Text>}
            description={
              <Text type="supporting" color="secondary">
                Dành cho {tenNghe(b.cho)}, {ngayVN(ngayCua(b.ts))}. Bằng chứng: {b.bang_chung}
              </Text>
            }
          />
        ))}
      </List>
    </VStack>
  );
}

function ThuChi({ so }) {
  const nhan = so.cauHinh.nhan_tien;
  return (
    <VStack gap={4}>
      <Text color="secondary">{nhan ? `Tiền bán hàng về tài khoản: ${nhan}` : 'Chưa có tài khoản nhận tiền. Báo cho CEO bằng lệnh /paygrid:ceo.'}</Text>
      <BangThuChi so={so} />
    </VStack>
  );
}

function BangThuChi({ so }) {
  if (!so.tien.length)
    return <EmptyState title="Chưa có khoản thu chi nào" description="Khi có tiền về, hãy báo cho CEO bằng lệnh /paygrid:ceo, ví dụ: /paygrid:ceo vừa nhận 200k từ khách A." />;
  const dong = [...so.tien].sort((a, b) => (a.ngay + a.ts < b.ngay + b.ts ? 1 : -1));
  return (
    <Table
      data={dong}
      idKey="id"
      verticalAlign="top"
      columns={[
        { key: 'ngay', header: 'Ngày', width: pixel(120), renderCell: (m) => ngayVN(m.ngay) },
        {
          key: 'noi_dung',
          header: 'Nội dung',
          renderCell: (m) => (
            <VStack gap={0.5}>
              <Text hasStrikethrough={!!m.huy}>{m.noi_dung}</Text>
              <Text type="supporting" color="secondary">
                {[
                  m.id,
                  so.duAn.get(m.du_an)?.ten,
                  m.goc && `gốc ${m.goc}`,
                  m.bang_chung && `bằng chứng: ${m.bang_chung}`,
                  m.huy && `đã hủy: ${m.huy.ly_do}`,
                ].filter(Boolean).join(', ')}
              </Text>
            </VStack>
          ),
        },
        {
          key: 'so_tien',
          header: 'Số tiền',
          align: 'end',
          width: pixel(150),
          renderCell: (m) => (
            <Text hasTabularNumbers hasStrikethrough={!!m.huy} className="khong-ngat">
              {m.t === 'thu' ? '+' : '−'}{dong_(m.so_tien)}
            </Text>
          ),
        },
      ]}
    />
  );
}

function HoatDong({ so, nay }) {
  // Trao đổi trong ngày thường mới hơn sổ cái, nên lấy mốc mới nhất của cả hai
  const { dong } = useFile(so.ngay.length ? `chat-${so.ngay[so.ngay.length - 1]}` : null);
  const cuoiChat = Array.isArray(dong) ? dong[dong.length - 1].ts : '';
  const cuoi = cuoiChat > so.cuoi ? cuoiChat : so.cuoi;
  if (!cuoi) return null;
  const phut = Math.max(0, Math.floor((nay - new Date(cuoi)) / 60000));
  const chuKy = so.cauHinh.chu_ky || 30;
  const luc = ngayCua(cuoi) === homNay(nay) ? `lúc ${gio(cuoi)}` : `${gio(cuoi)} ngày ${ngayVN(ngayCua(cuoi))}`;
  const [kieu, chu] =
    phut < 10 ? ['success', 'Đang làm việc'] : phut <= chuKy * 3 ? ['accent', `Đang nghỉ, làm lần cuối ${luc}`] : ['neutral', `Đã dừng, làm lần cuối ${luc}`];
  return (
    <HStack gap={2} align="center">
      <StatusDot variant={kieu} label={chu} isPulsing={phut < 10} />
      <Text color="secondary">{chu}</Text>
    </HStack>
  );
}

const TAB = { 'tong-quan': 'Tổng quan', 'tro-chuyen': 'Trò chuyện', 'quyet-dinh': 'Quyết định', 'can-ban': 'Cần bạn', 'thu-chi': 'Thu chi', 'bai-hoc': 'Bài học' };

function App() {
  const nay = useBayGio();
  const { dong, hong } = useFile('so-cai');
  const so = useMemo(() => (Array.isArray(dong) ? docSo(dong) : null), [dong]);
  const [tab, setTab] = useState(() => (location.hash.slice(1) in TAB ? location.hash.slice(1) : 'tong-quan'));
  const sangTab = (t) => {
    setTab(t);
    history.replaceState(null, '', `#${t}`);
    document.documentElement.scrollTop = 0;
  };

  if (!so) {
    if (dong === undefined && !hong) return null;
    return (
      <div className="trang">
        {hong ? (
          <Banner status="error" title="File sổ sách bị hỏng" description="Mở Claude trong thư mục này và nhắn: “Kiểm tra giúp file mmo-data/so-cai.js”. Đừng xóa file, vì toàn bộ thu chi nằm trong đó." />
        ) : (
          <EmptyState title="Chưa có dữ liệu" description="File này cần nằm cạnh thư mục mmo-data. Nếu mới cài, hãy mở Claude trong thư mục này và gõ /paygrid:run." />
        )}
      </div>
    );
  }
  const cho = so.yeuCau.filter((y) => !y.duyet);
  return (
    <div className="trang">
      <VStack gap={5}>
        <HStack as="header" justify="between" align="center" gap={3} wrap="wrap">
          <Heading level={1}>{so.cauHinh.ten || 'CEO MMO'}</Heading>
          <HoatDong so={so} nay={nay} />
        </HStack>
        {hong && <Banner status="error" title="Dữ liệu mới nhất chưa đọc được" description="Số liệu bên dưới là lần đọc thành công gần nhất. Mở Claude trong thư mục này và nhờ kiểm tra file mmo-data/so-cai.js." />}
        <TabList value={tab} onChange={sangTab} hasDivider edge="outset">
          {Object.entries(TAB).map(([k, nhan]) => (
            <Tab key={k} value={k} label={nhan} endContent={k === 'can-ban' && cho.length > 0 ? <Badge variant="warning" label={cho.length} /> : undefined} />
          ))}
        </TabList>
        <main>
          {tab === 'tong-quan' && <TongQuan so={so} nay={nay} cho={cho} sangTab={sangTab} />}
          {tab === 'tro-chuyen' && <TroChuyen so={so} nay={nay} />}
          {tab === 'quyet-dinh' && <QuyetDinh so={so} />}
          {tab === 'can-ban' && <CanBan so={so} cho={cho} />}
          {tab === 'thu-chi' && <ThuChi so={so} />}
          {tab === 'bai-hoc' && <BaiHoc so={so} />}
        </main>
      </VStack>
    </div>
  );
}

createRoot(document.getElementById('goc')).render(
  <InternationalizationProvider locale="vi-VN" messages={{ 'vi-VN': viVN }}>
    <Theme theme={neutralTheme}>
      <App />
    </Theme>
  </InternationalizationProvider>,
);
