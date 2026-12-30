import { useEffect, useRef, useState } from 'react';
import { dong_, dongGon } from './kho.js';

const CAO = 220;
const LE = { tren: 24, phai: 8, duoi: 24, trai: 48 };

function buocTron(max) {
  const tho = max / 4;
  const mu = 10 ** Math.floor(Math.log10(tho));
  return [1, 2, 2.5, 5, 10].map((x) => x * mu).find((x) => x >= tho);
}

export function BieuDo({ cot, nhan }) {
  const khung = useRef(null);
  const [rong, setRong] = useState(720);
  const [chon, setChon] = useState(null);

  useEffect(() => {
    const ro = new ResizeObserver(([e]) => setRong(Math.max(260, e.contentRect.width)));
    ro.observe(khung.current);
    return () => ro.disconnect();
  }, []);

  const max = Math.max(...cot.map((c) => c.thu));
  const buoc = max > 0 ? buocTron(max) : 0;
  const dinh = buoc ? Math.ceil(max / buoc) * buoc : 1;
  const vach = buoc ? Array.from({ length: Math.round(dinh / buoc) + 1 }, (_, i) => i * buoc) : [0];

  const w = rong - LE.trai - LE.phai;
  const h = CAO - LE.tren - LE.duoi;
  const day = LE.tren + h;
  const o = w / cot.length;
  const be = Math.min(24, Math.max(3, o - 2));
  const x = (i) => LE.trai + o * i + (o - be) / 2;
  const y = (v) => day - (v / dinh) * h;
  // Đủ chỗ cho nhãn trục ngang, luôn giữ cột mới nhất
  const cach = Math.ceil(44 / o);
  const iMax = max > 0 ? cot.findIndex((c) => c.thu === max) : -1;

  const phim = (e) => {
    const n = cot.length - 1;
    const i = chon ?? n;
    const den = { ArrowLeft: Math.max(0, i - 1), ArrowRight: Math.min(n, i + 1), Home: 0, End: n }[e.key];
    if (den === undefined) return;
    e.preventDefault();
    setChon(den);
  };

  const c = chon === null ? null : cot[chon];
  return (
    <div className="bieu-do" ref={khung}>
      <svg
        width={rong}
        height={CAO}
        role="img"
        aria-label={`${nhan}. Dùng phím mũi tên trái, phải để xem từng cột.`}
        tabIndex={0}
        onKeyDown={phim}
        onFocus={() => setChon((s) => s ?? cot.length - 1)}
        onBlur={() => setChon(null)}
        onPointerLeave={() => setChon(null)}>
        {vach.map((v) => (
          <g key={v}>
            <line className={v === 0 ? 'truc' : 'luoi'} x1={LE.trai} x2={rong - LE.phai} y1={y(v)} y2={y(v)} />
            <text className="nhan-truc" x={LE.trai - 8} y={y(v)} dy="0.32em" textAnchor="end">
              {dongGon(v)}
            </text>
          </g>
        ))}
        {cot.map((d, i) => {
          const cao = d.thu > 0 ? Math.max(2, day - y(d.thu)) : 0;
          const r = Math.min(4, cao, be / 2);
          return (
            <g key={d.k}>
              {cao > 0 && (
                <path
                  className="cot"
                  data-chon={chon === i || undefined}
                  d={`M${x(i)},${day}v${-(cao - r)}q0,${-r} ${r},${-r}h${be - 2 * r}q${r},0 ${r},${r}v${cao - r}z`}
                />
              )}
              {i === iMax && (
                <text className="nhan-dinh" x={Math.min(Math.max(x(i) + be / 2, LE.trai + 20), rong - LE.phai - 20)} y={y(d.thu) - 8} textAnchor="middle">
                  {dongGon(d.thu)}
                </text>
              )}
              {(cot.length - 1 - i) % cach === 0 && (
                <text className="nhan-truc" x={Math.min(x(i) + be / 2, rong - 18)} y={CAO - 6} textAnchor="middle">
                  {d.nhan}
                </text>
              )}
              <rect x={LE.trai + o * i} y={LE.tren} width={o} height={h} fill="transparent" onPointerMove={() => setChon(i)} />
            </g>
          );
        })}
      </svg>
      {c && (
        <div
          className="chu-giai"
          role="status"
          style={{
            left: Math.min(Math.max(x(chon) + be / 2, 90), rong - 90),
            top: Math.max(0, y(c.thu) - 16),
          }}>
          <strong>{dong_(c.thu)}</strong>
          <span>{c.dayDu}</span>
          <span>Chi {dong_(c.chi)}</span>
          <span>Lãi {dong_(c.thu - c.chi)}</span>
        </div>
      )}
    </div>
  );
}
