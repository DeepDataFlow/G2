#!/usr/bin/env python3
# score.py <truth.json> <runs dir> [prefix]: one line per run
#   arm model tag tokens cost_usd wall_s turns found/total
# tokens = input + output + cache writes + cache reads (from Claude Code's result).
# found = answer-key values that appear in out.html, in any common spelling
# (1,059,705 / 1.06M, Unicode minus). It cannot catch extra wrong numbers:
# read a few reports yourself. qa,status is not scored (free text).
import json,re,os,glob,html,sys
tr=json.load(open(sys.argv[1])); runs=sys.argv[2]; pre=sys.argv[3] if len(sys.argv)>3 else ''
def forms(k,v):
    f={v}
    if re.fullmatch(r'-?\d+(\.\d+)?',v):
        x=float(v)
        if k in ('inst_count','cell_area'):
            f|={f'{int(round(x)):,}',str(int(round(x)))}
            if x>1e6: f|={f'{x/1e6:.3f}M',f'{x/1e6:.2f}M',f'{x/1e6:.2f}'}
        else:
            f|={v.rstrip('0').rstrip('.') if '.' in v else v, f'{x:,.1f}', f'{x:.2f}', f'{x:.1f}'}
    return f
for R in sorted(glob.glob(os.path.join(runs,'*-*-'+pre+'*'))):
    arm,model,tag=os.path.basename(R).split('-',2)
    try: j=json.load(open(R+'/result.json'))
    except Exception: print(arm,model,tag,'NO-RESULT'); continue
    u=j['usage']; tok=sum(u.get(k,0) or 0 for k in ['input_tokens','output_tokens','cache_creation_input_tokens','cache_read_input_tokens'])
    try: t=html.unescape(re.sub(r'<[^>]+>',' ',open(R+'/work/out.html').read())).replace('−','-')
    except Exception: t=''
    hit=tot=0
    for st,d in tr.items():
        for k,v in d.items():
            if k=='qa,status': continue
            tot+=1; hit+=any(x in t for x in forms(k,v))
    w=open(R+'/wall.txt').read().split()[-1]
    print(arm,model,tag,tok,round(j.get('total_cost_usd',0),2),w,j.get('num_turns'),f'{hit}/{tot}')
