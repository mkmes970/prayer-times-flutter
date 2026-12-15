import json
rows = json.load(open('/tmp/mulla_taha.json'))
MONTHS = ['كانون الثاني (1)','شباط (2)','آذار (3)','نيسان (4)','أيار (5)','حزيران (6)','تموز (7)','آب (8)','أيلول (9)','تشرين الأول (10)','تشرين الثاني (11)','كانون الأول (12)']
# (month, day, column index in printed cells 0..5) -> suggestion
FLAGS = {
 (1,12,2): '12:14',
 (2,27,1): '6:38', (2,28,1): '6:37', (2,29,1): '6:36',
 (8,23,0): '4:18',
 (8,31,5): 'مكتوب باليد',
 (9,13,1): '5:47', (9,14,1): '5:47', (9,15,1): '5:48',
 (11,1,5): '6:26', (11,2,5): '6:25', (11,3,5): '6:24',
 (11,12,5): '6:16',
}
def minus15(t):
    if t.startswith('18:'): return '؟'
    h, m = map(int, t.split(':')); x = h*60+m-15
    return f'{x//60}:{x%60:02d}'
out = ['<!doctype html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>مواقيت ملا طه</title><style>',
'body{font-family:system-ui,"Noto Naskh Arabic",sans-serif;margin:12px;background:#f7f5ef;color:#1f3a2c}h1{font-size:20px}h2{margin:22px 0 6px;font-size:17px;color:#0f5132}',
'table{border-collapse:collapse;width:100%;max-width:720px;background:#fff;font-variant-numeric:tabular-nums}th,td{border:1px solid #b9c7bd;padding:4px 6px;text-align:center;font-size:14px}th{background:#e3ece5}',
'td.f1{color:#666}td.bad{background:#ffe1e1;color:#a40000;font-weight:700}td.bad small{display:block;font-weight:400;color:#7a4a00}.note{background:#fff8e1;border:1px solid #e6c766;padding:8px 10px;max-width:720px}</style></head><body>',
'<h1>مواقيت ملا طه — بالأرقام الإنكليزية</h1>',
'<p class="note">الفجر الثاني = الفجر المطبوع في الجدول. الفجر الأول = الفجر الثاني ناقص 15 دقيقة.<br>الخانات الحمراء أرقام مشكوك فيها؛ الرقم الكبير هو المطبوع في الورقة، والصغير تحته هو الاقتراح. لم يُغيَّر أي رقم بعد.</p>']
for mo in range(1,13):
    out.append(f'<h2>{MONTHS[mo-1]}</h2><table><tr><th>اليوم</th><th>الفجر الأول</th><th>الفجر الثاني</th><th>الشروق</th><th>الظهر</th><th>العصر</th><th>المغرب</th><th>العشاء</th></tr>')
    for r in rows:
        if r[0] != mo: continue
        d, c = r[1], r[2:]
        cells = [f'<td>{d}</td>', f'<td class="f1">{minus15(c[0])}</td>']
        for i, v in enumerate(c):
            s = FLAGS.get((mo, d, i))
            cells.append(f'<td class="bad">{v}<small>{"اقتراح: "+s if ":" in s else s}</small></td>' if s else f'<td>{v}</td>')
        out.append('<tr>' + ''.join(cells) + '</tr>')
    out.append('</table>')
out.append('</body></html>')
open('/home/runner/workspace/exports/mulla-taha-prayer-times.html','w').write('\n'.join(out))
print('ok')
