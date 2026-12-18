#!/usr/bin/env python3
# summary.py < score.txt: per model and arm, the mean tokens / wall / turns,
# the cost range (min-max) and every run's score
import sys,collections
g=collections.defaultdict(list)
for l in sys.stdin:
    f=l.split()
    if len(f)<8: continue
    g[(f[1],f[0])].append((int(f[3]),float(f[4]),int(f[5]),int(f[6]),f[7]))
print('model arm runs tokens cost_min-max wall_s turns found')
for (m,a),v in sorted(g.items()):
    n=len(v)
    print(m,a,n,f'{sum(x[0] for x in v)/n/1e6:.2f}M',f'{min(x[1] for x in v):.2f}-{max(x[1] for x in v):.2f}',
          round(sum(x[2] for x in v)/n),round(sum(x[3] for x in v)/n),' / '.join(x[4] for x in v))
