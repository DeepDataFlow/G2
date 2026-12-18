#!/usr/bin/env python3
# truth.py <impl/<block> dir> <ver>... > truth.json
# The answer key: per stage, the values the flow itself extracted (G2 .vars.tcl).
# Without G2, write truth.json by hand in the same form:
#   {"v03f/genus": {"wns,setup": "-12.381", "inst_count": "1059705", ...}, ...}
import re,json,sys,os
blk=sys.argv[1]; vers=sys.argv[2:]
keys=['wns,setup','tns','wns,hold','drc,count','power_total','inst_count','cell_area','runlog,errors','qa,status']
stages=['genus']+['innovus/'+s for s in 'init fplan place cts postcts route postroute finish'.split()]
out={}
for v in vers:
    for st in stages:
        p=os.path.join(blk,v,st,'.vars.tcl')
        if not os.path.exists(p): continue
        s=open(p).read(); d={}
        for k in keys:
            m=re.search(r'^set vars\('+re.escape(k)+r'\)\s+"([^"]*)"',s,re.M)
            if m and m.group(1) not in ('','NA'): d[k]=m.group(1)
        out[f'{v}/{st}']=d
print(json.dumps(out,indent=1))
