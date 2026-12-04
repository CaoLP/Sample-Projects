"""Phân tích chuỗi ô nhiễm không khí -> nước (câu hỏi nghiên cứu chính).

Đầu vào: 1 file CSV gộp theo giờ, các cột: time (ISO), rain_mm (vũ lượng kế), pm10 (trụ không khí), turb (độ đục trụ nước, NTU).
Sự kiện = giai đoạn khô >= DRY_H giờ (mưa < 0,2 mm/giờ) rồi một trận mưa >= RAIN_MM trong 6 giờ.
Với mỗi sự kiện: D = tổng PM10 trong giai đoạn khô (µg/m³·giờ) ; dT = độ đục cao nhất trong 6 giờ đầu mưa - độ đục nền trước mưa.
Giả thuyết: D càng lớn thì dT càng lớn (tương quan dương). Cần >= 8 sự kiện để kết luận.

Chạy: python3 analyze_chain.py du_lieu.csv     |     python3 analyze_chain.py --selftest
"""
import csv, sys, math, random
from datetime import datetime, timedelta

DRY_H, RAIN_MM, WIN_H = 72, 5.0, 6


def events(rows):
    out, dry = [], 0
    i = 0
    while i < len(rows):
        r = rows[i]
        if r['rain_mm'] < 0.2:
            dry += 1; i += 1; continue
        win = rows[i:i + WIN_H]
        if dry >= DRY_H and sum(x['rain_mm'] for x in win) >= RAIN_MM:
            pre = rows[i - dry:i]
            D = sum(x['pm10'] for x in pre)
            base = sum(x['turb'] for x in pre[-6:]) / len(pre[-6:])
            dT = max(x['turb'] for x in win) - base
            out.append({'start': r['time'], 'dry_h': dry, 'D': D, 'dT': dT})
            i += WIN_H
        else:
            i += 1
        dry = 0
    return out


def pearson(a, b):
    n = len(a); ma, mb = sum(a) / n, sum(b) / n
    cov = sum((x - ma) * (y - mb) for x, y in zip(a, b))
    sa = math.sqrt(sum((x - ma) ** 2 for x in a)); sb = math.sqrt(sum((y - mb) ** 2 for y in b))
    return cov / (sa * sb) if sa and sb else float('nan')


def report(ev):
    for e in ev:
        print(f"{e['start']}  khô {e['dry_h']:>4} h  D = {e['D']:>8.0f}  dT = {e['dT']:>6.1f} NTU")
    if len(ev) >= 3:
        r = pearson([e['D'] for e in ev], [e['dT'] for e in ev])
        print(f"\n{len(ev)} sự kiện, hệ số tương quan Pearson r = {r:.2f}" + ("" if len(ev) >= 8 else "  (chưa đủ 8 sự kiện, chỉ tham khảo)"))
    else:
        print(f"\nMới có {len(ev)} sự kiện, chưa tính tương quan.")


def load(path):
    with open(path, encoding='utf-8') as f:
        return [{'time': r['time'], 'rain_mm': float(r['rain_mm']), 'pm10': float(r['pm10']), 'turb': float(r['turb'])}
                for r in csv.DictReader(f)]


def selftest():
    # Dữ liệu giả: bụi càng nhiều thì độ đục đầu mưa càng cao -> r phải dương rõ.
    random.seed(1); rows, t = [], datetime(2026, 1, 1)
    for k in range(10):
        dust = random.uniform(20, 120)
        for _ in range(DRY_H + 24): rows.append({'time': t.isoformat(), 'rain_mm': 0, 'pm10': dust, 'turb': 5}); t += timedelta(hours=1)
        for h in range(WIN_H): rows.append({'time': t.isoformat(), 'rain_mm': 3, 'pm10': 10, 'turb': 5 + dust * 0.5 * (h == 1)}); t += timedelta(hours=1)
    ev = events(rows)
    assert len(ev) == 10, len(ev)
    assert pearson([e['D'] for e in ev], [e['dT'] for e in ev]) > 0.9
    print('selftest OK')


if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == '--selftest': selftest()
    elif len(sys.argv) > 1: report(events(load(sys.argv[1])))
    else: print(__doc__)
