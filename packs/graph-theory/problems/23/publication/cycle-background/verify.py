"""Portable exact replay and statement binding for the published cycle theorem.
Uses only the Python standard library. Explicit checks remain active under -O.
Lean kernel checking, not this script, proves the final real quantified theorem.
"""
from fractions import Fraction as Q
from pathlib import Path
from copy import deepcopy
import argparse,json,re,hashlib
HERE=Path(__file__).resolve().parent
CYCLE={0,1,3,7,15}

def require(ok,msg):
    if not ok:raise ValueError(msg)

def frac(x):
    require(type(x) is str,'Rationals must be explicit strings')
    y=Q(x);require(str(y)==x,'Canonical rational spelling');return y

def graph_data():
    # Independent adjacency via four-bit vectors and the five generators.
    bits=[tuple((v>>i)&1 for i in range(4)) for v in range(16)]
    generators={(1,0,0,0),(0,1,0,0),(0,0,1,0),(0,0,0,1),(1,1,1,1)}
    edges=[(u,v) for u in range(16) for v in range(u+1,16)
           if tuple(x^y for x,y in zip(bits[u],bits[v])) in generators]
    adj=[{v if u==x else u for u,v in edges if x in (u,v)} for x in range(16)]
    rows=[]
    for mask in (7,11,13,14,15):
        c=tuple(sum(bits[v][i] for i in range(4) if (mask>>i)&1)%2 for v in range(16))
        rows.extend([c,tuple(1-x for x in c)])
    for r in range(16):
        c=tuple(int(v in adj[r]) for v in range(16));rows.extend([c,tuple(1-x for x in c)])
    rows.append((0,)*16)
    lifted=edges+[(u,16+v) for u,v in edges]+[(v,16+u) for u,v in edges]+[(16+v,32) for v in range(16)]
    require(len(edges)==40 and len(lifted)==136 and len(rows)==43,'Graph inventory')
    require(all(not (adj[u]&adj[v]) for u,v in edges),'Triangle free graph')
    return edges,adj,rows,lifted

EDGES,ADJ,ROWS,LIFTED=graph_data()

def dot(x, y):
    return sum((a * b for a, b in zip(x, y)), Q())

def background(data):
    require(data['schema'] == 'p23.edge_cycle_background.v1', 'Background schema')
    cells = data['cells']
    require(len(cells) == 5, 'Exactly five cones')
    rays = [[(1, 0, 0), (0, 1, 0), (1, 0, 3)],
            [(0, 1, 0), (1, 0, 3), (2, 3, 12)],
            [(0, 0, 1), (1, 0, 3), (2, 3, 12)],
            [(0, 1, 0), (2, 3, 12), (0, 1, 2)],
            [(0, 0, 1), (2, 3, 12), (0, 1, 2)]]
    # Inverse coordinates. Their signs follow from the five closed-region
    # inequalities, whose exhaustive case split is proved in Lean.
    inverses = [
        [[1, 0, -Q(1, 3)], [0, 1, 0], [0, 0, Q(1, 3)]],
        [[Q(3, 2), 1, -Q(1, 2)], [2, 0, -Q(1, 3)], [-Q(1, 2), 0, Q(1, 6)]],
        [[-3, -2, 1], [1, -Q(2, 3), 0], [0, Q(1, 3), 0]],
        [[Q(3, 2), 1, -Q(1, 2)], [Q(1, 2), 0, 0], [-3, 0, Q(1, 2)]],
        [[-3, -2, 1], [Q(1, 2), 0, 0], [-Q(3, 2), 1, 0]]]
    kcoeff = [(1, Q(2, 5), Q(1, 2)), (Q(8, 5), Q(2, 5), Q(3, 10)),
              (Q(5, 2), 1, 0), (Q(11, 5), Q(2, 5), Q(1, 5)), (Q(14, 5), Q(4, 5), 0)]
    for c, cell in enumerate(cells):
        require(cell['rays'] == [list(r) for r in rays[c]], 'Exact ray binding')
        mu = list(map(frac, cell['mu']))
        expected = [Q(1, 10) if c < 3 else Q(int(j in (1, 2, 5, 6, 8)), 5) for j in range(10)]
        require(mu == expected and sum(mu) == 1 and min(mu) >= 0, 'Cone probabilities')
        K = list(map(frac, cell['K']))
        require(K == [dot(kcoeff[c], r) for r in rays[c]], 'Cone price formula')
        choices = cell['choice']
        require(len(choices) == 10 and all(len(row) == 16 for row in choices), 'Branch dimensions')
        require(all(type(x) is int and x in (0, 1) for row in choices for x in row), 'Ordinary branches')
        originals = [[Q(r + h * int(v in CYCLE)) for v in range(16)] for r, h, z in rays[c]]
        T = [sum(a) + r[2] for a, r in zip(originals, rays[c])]
        for i in range(3):
            for v in range(16):
                val = sum(mu[j] * (sum(originals[i][u] for u in ADJ[v]
                                      if ROWS[j][u] == choices[j][v]) +
                                    (rays[c][i][2] if choices[j][v] == 0 else 0)) for j in range(10))
                require(val <= K[i], 'Ordinary branch bounds on every ray and column')
            for k in range(3):
                P = sum(mu[j] * sum((originals[i][u] * originals[k][v] +
                                    originals[i][v] * originals[k][u]) / 2
                                   for u, v in EDGES if ROWS[j][u] == ROWS[j][v]) for j in range(10))
                require(P == frac(cell['P'][i][k]), 'Actual parent bilinear coefficient')
                N = (T[i] * K[k] + T[k] * K[i]) / 2 - P - Q(25, 4) * K[i] * K[k]
                require(N == frac(cell['N'][i][k]) and N >= 0, 'Nonnegative quadratic identity')
                require(sum(rays[c][j][i] * inverses[c][j][k] for j in range(3)) == int(i == k),
                        'Exact parameter reconstruction identity')
    return {'continuousCones': 5, 'ordinaryColumnRayBounds': 240,
            'parentCoefficients': 45, 'nonnegativeRemainderCoefficients': 45,
            'reconstructionCoefficients': 45}

def vector(xs):
    if isinstance(xs,list):return '!['+','.join(vector(x) for x in xs)+']'
    if isinstance(xs,bool):return str(xs).lower()
    return '('+str(xs)+')'

def lean_data_binding(data):
    cells=data['cells']
    tables={'vertices':[c['rays'] for c in cells],
      'numerator':[[int(10*Q(x)) for x in c['mu']] for c in cells],
      'priceNumerator':[[int(10*Q(x)) for x in c['K']] for c in cells],
      'choices':[[list(map(bool,row)) for row in c['choice']] for c in cells],
      'parentTable':[c['P'] for c in cells], 'remainder':[c['N'] for c in cells]}
    text=(HERE/'P23CycleBackgroundData.lean').read_text()
    for name,values in tables.items():
        line=next(x for x in text.splitlines() if x.startswith('def '+name+' :'))
        require(line.split(' := ',1)[1]==vector(values),'Lean table binding: '+name)

def normalized(s):return ''.join(s.split())
def statement_binding(upstream=None):
    public=(HERE/'P23CycleBackgroundStatement.lean').read_text()
    expected=(HERE/'upstream-definitions.lean.txt').read_text()
    require(public[public.index('/-- The Clebsch graph'):].strip()==(expected+'\nend Erdos23').strip(),'Public definitions binding')
    proof=(HERE/'P23CycleBackgroundSubmission.lean').read_text()
    goal=proof.split('theorem cycle_background_bound :',1)[1].split(' := by',1)[0]
    saved=(HERE/'PUBLIC_STATEMENT.txt').read_text()
    require(normalized(goal)==normalized(saved),'Exact public theorem signature')
    if upstream:
        s=upstream.read_text()
        require(expected in s,'Upstream uses identical public definitions')
        target=s.split('theorem erdos_23.variants.cycle_background :',1)[1].split(':= by sorry',1)[0]
        require(normalized(target)==normalized(saved),'Upstream statement matches the proved theorem')
    return True

def source_binding():
    provenance=json.loads((HERE/'PROVENANCE.json').read_text())
    for name,digest in provenance['sourceSha256'].items():
        require(hashlib.sha256((HERE/name).read_bytes()).hexdigest()==digest,'Preserved proof source: '+name)
    return len(provenance['sourceSha256'])

def main():
    p=argparse.ArgumentParser();p.add_argument('--upstream-file',type=Path);p.add_argument('--output',type=Path);args=p.parse_args()
    data=json.loads((HERE/'P23_EDGE_CYCLE_BACKGROUND_DATA.json').read_text())
    counts=background(data);lean_data_binding(data)
    for field,new in [('K','0'),('P','9'),('N','-1')]:
        bad=deepcopy(data)
        if field=='K':bad['cells'][0][field][0]=new
        else:bad['cells'][0][field][0][0]=new
        try:background(bad)
        except ValueError:pass
        else:raise ValueError('Mutation accepted: '+field)
    result={'status':'pass','exactCones':counts,'leanDataBound':True,'publicStatementBound':statement_binding(args.upstream_file),
      'preservedSourceFiles':source_binding(),'corruptionsRejected':3,'scope':'Complete real cycle/background family is proved by the Lean theorem; no full Problem23 claim.'}
    text=json.JSONEncoder(indent=2,sort_keys=True).encode(result)+'\n'
    if args.output:args.output.write_text(text)
    else:print(text,end='')
if __name__=='__main__':main()
