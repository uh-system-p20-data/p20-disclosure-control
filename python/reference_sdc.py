"""REFERENCE ONLY: synthetic additive integer count-table disclosure checks.

NOT a production suppression solver.  Does not handle rates, overlapping historical
releases, confidential bounds by source, rounding or arbitrary linear non-additive
constraints.  Deliberately denies public release.  This reference implements a
primary flag, exact-value reconstruction audit and a small-set greedy complement.

Requires scipy and numpy.  Run: python -m unittest discover -s tests -v
"""
import json
from itertools import combinations
from pathlib import Path
import numpy as np
from scipy.optimize import milp, Bounds, LinearConstraint


def primary_ids(cells, threshold=5):
    if not isinstance(threshold,int) or threshold<=0: raise ValueError('invalid threshold')
    return {c['id'] for c in cells if 0 < c['value'] < threshold}


def feasible_range(cells, equations, hidden, target):
    """Find exact integer min/max feasible values under displayed counts and additive equalities.
    Bounded by public nonnegative and grand maximum; NOT a complete real-world attacker model.
    """
    ids=[c['id'] for c in cells]; loc={name:i for i,name in enumerate(ids)}
    n=len(ids)
    if target not in loc: raise ValueError('unknown target')
    upper=max(c['value'] for c in cells) if cells else 0
    bounds=Bounds(np.zeros(n), np.full(n,float(upper)))
    eqs=[]; rhs=[]
    for eq in equations:
        row=np.zeros(n)
        for k,v in eq.items(): row[loc[k]]=float(v)
        eqs.append(row);rhs.append(0.)
    for cell in cells:
        if cell['id'] not in hidden:
            row=np.zeros(n);row[loc[cell['id']]]=1
            eqs.append(row);rhs.append(float(cell['value']))
    A=np.vstack(eqs) if eqs else np.zeros((0,n)); b=np.array(rhs)
    constraint=LinearConstraint(A,b,b)
    objective=np.zeros(n); objective[loc[target]]=1
    lower=milp(c=objective,integrality=np.ones(n),bounds=bounds,constraints=constraint)
    upper_res=milp(c=-objective,integrality=np.ones(n),bounds=bounds,constraints=constraint)
    if not lower.success or not upper_res.success:
        raise RuntimeError('cannot certify feasible range; block release')
    return (round(float(lower.fun)), round(float(-upper_res.fun)))


def audit(cells,equations,hidden,primary,min_width=4):
    risks=[]
    for x in sorted(primary):
        lo,hi=feasible_range(cells,equations,hidden,x)
        if hi-lo < min_width: risks.append({'cell':x,'min':lo,'max':hi,'width':hi-lo})
    return risks


def demo_selection(cells,equations,threshold=5,min_width=4):
    """Exact subset search for tiny synthetic examples only (<= 12 candidates).

    This shows why a one-cell greedy addition can stall when complementary
    suppression requires a MULTI-cell change. Not scalable or production safe.
    """
    primary=primary_ids(cells,threshold)
    candidates=[c for c in cells if c['id'] not in primary]
    if len(candidates)>12:
        raise RuntimeError('Reference enumeration too large — BLOCK release')
    options=[]
    for length in range(len(candidates)+1):
        for subset in combinations(candidates,length):
            hidden=primary|{c['id'] for c in subset}
            if not audit(cells,equations,hidden,primary,min_width):
                cost=sum(c.get('cost',100) for c in subset)
                options.append((cost,len(subset),sorted(c['id'] for c in subset)))
    if not options: raise RuntimeError('Unresolved reconstruction risk — BLOCK release')
    _,_,steps=min(options)
    hidden=primary|set(steps)
    return {'primary':sorted(primary),'complementary':steps,'hidden':sorted(hidden),
            'audit_risks':audit(cells,equations,hidden,primary,min_width),
            'public_release_authorized':False, 'state':'REFERENCE_ONLY_NOT_VALIDATED'}

if __name__=='__main__':
    example=json.loads((Path(__file__).resolve().parents[1]/'config'/'synthetic_counts.json').read_text())
    print(json.dumps(demo_selection(**example),indent=2))
