import json, math, io, contextlib
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Circle
exec(open('/home/claude/map/csgt.py', encoding='utf-8').read().split('# ---------- 5)')[0])
fig, ax = plt.subplots(figsize=(16, 17), dpi=110)
mau = {1: '#c0392b', 2: '#e67e22', 3: '#f1c40f'}
for d in dd:
    xs = [p[0] for p in d['P']]; zs = [-p[1] for p in d['P']]
    if d['i'] in tuyen:
        ax.plot(xs, zs, color=mau[d['loai']], lw={1: 3.2, 2: 2.2, 3: 1.2}[d['loai']], zorder=2, solid_capstyle='round')
    else:
        ax.plot(xs, zs, color='#bbbbbb', lw=0.8, zorder=1)
for ten, x, z in vung:
    ax.add_patch(Circle((x, -z), R_AT, color='#27ae60', alpha=0.35, zorder=3))
    ax.text(x, -z + R_AT + 25, ten, fontsize=8, color='#1e8449', ha='center', zorder=6, weight='bold')
for n, c in enumerate(chot, 1):
    ax.plot([c['bx'], c['x']], [-c['bz'], -c['z']], color='#2c3e50', lw=1.2, zorder=4)
    ax.plot(c['bx'], -c['bz'], marker='^', color='#2c3e50', ms=6, zorder=5)
    ax.plot(c['x'], -c['z'], marker='o', color='#1f4fd1', ms=13, zorder=5, mec='white', mew=1.5)
    ax.text(c['x'], -c['z'], str(n), color='white', fontsize=7, ha='center', va='center', weight='bold', zorder=6)
for n, c in enumerate(chot_ngo, 1):
    ax.plot(c['x'], -c['z'], marker='s', color='#8e44ad', ms=12, zorder=5, mec='white', mew=1.5)
    ax.text(c['x'], -c['z'], 'N%d' % n, color='white', fontsize=6, ha='center', va='center', weight='bold', zorder=6)
ax.set_aspect('equal'); ax.axis('off')
ax.set_title('ShipStory · Khu 1 · Đề xuất bước 1.7: CSGT tuần tra lưu động', fontsize=16, weight='bold')
from matplotlib.lines import Line2D
leg = [Line2D([0], [0], color='#c0392b', lw=3.2, label='Tuyến tuần tra – đường lớn (đi nhiều nhất, trọng số 3)'),
       Line2D([0], [0], color='#e67e22', lw=2.2, label='Tuyến tuần tra – phố lớn (trọng số 2)'),
       Line2D([0], [0], color='#f1c40f', lw=1.2, label='Tuyến tuần tra – phố nhỏ (trọng số 1)'),
       Line2D([0], [0], color='#bbbbbb', lw=0.8, label='Ngõ: CSGT không đi'),
       Line2D([0], [0], marker='o', color='w', markerfacecolor='#1f4fd1', ms=12, label='Điểm được lập chốt tạm (%d chỗ, cách ngã tư ≈ 34 m)' % len(chot)),
       Line2D([0], [0], marker='^', color='#2c3e50', ms=7, lw=1.2, label='Chỗ bắn tốc độ (trước chốt ≈ 50 m)'),
       Line2D([0], [0], marker='s', color='w', markerfacecolor='#8e44ad', ms=11, label='Chốt đầu ngõ (%d chỗ, lùi vào ngõ ≈ 7 m, chỉ ngõ thông, lập ít hơn ≈ 1/3)' % len(chot_ngo)),
       Line2D([0], [0], marker='o', color='w', markerfacecolor='#27ae60', alpha=0.5, ms=14, label='Vùng an toàn không có CSGT (bán kính 30 m)')]
ax.legend(handles=leg, loc='lower left', fontsize=10, framealpha=0.95)
plt.tight_layout(); plt.savefig('/mnt/user-data/outputs/SoDo_CSGT_Khu1.png'); print('ok')
