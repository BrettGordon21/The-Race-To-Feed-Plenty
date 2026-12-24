"""Validate the 18 worlds and optionally archive a complete matrix."""
import os, subprocess, gzip, hashlib, json, math, pathlib, re, sys
from matrix_v015 import worlds
P=pathlib.Path
if not __debug__:
    sys.exit("Run with Python assertions enabled")
archive=P('docs/endurance_v015')
source=P(sys.argv[1]) if len(sys.argv)>1 else None
if source:
    summary=json.loads((source/'summary.json').read_bytes())
    revision=(source/'revision.txt').read_text().strip()
else:
    meta=json.loads((archive/'matrix.json').read_bytes())
    summary, revision=meta['results'],meta['revision']
assert set(summary)==set(worlds)
assert hashlib.sha256(P('game/data/actual_v014_checkpoint.json').read_bytes()).hexdigest()=='3b19e0d390fafb861d0dab289d8cb0b452d14355a1487eabf014bd127f308a35'
total=0
def save_path(name,file):
    if name=='continuation':
        return {'report':archive/'SEGMENT_01.json','report.save.json':P('game/data/actual_v015_checkpoint.json'),'engine.log':archive/'SEGMENT_01.log'}[file]
    return archive/name/(file+'.gz')
def cents(pair):
    assert len(pair)==2 and all(int(n)==n for n in pair) and 0<=pair[1]<100000000
    return int(pair[0])*100000000+int(pair[1])
files={}
for name in worlds:
    info=summary[name]
    years=1000 if name in worlds[:2] else 500
    mode=name
    start=0 if name=='fresh' else 2640580
    end=start+years*365
    blobs={}
    for file in ['report','report.save.json','engine.log']:
        path=save_path(name,file)
        if source:
            raw=(source/name/file).read_bytes()
            files[path]=gzip.compress(raw,mtime=0) if path.suffix=='.gz' else raw
        else:
            raw=path.read_bytes()
            if path.suffix=='.gz':raw=gzip.decompress(raw)
        assert hashlib.sha256(raw).hexdigest()==info['hashes'][file]
        blobs[file]=raw
    state=json.loads(blobs['report.save.json'])
    marker=blobs['report.save.json'].rfind(b',"exact_state":')
    assert marker>0 and hashlib.sha256(blobs['report.save.json'][:marker]+b'}').hexdigest()==state['projection_sha256']
    log=blobs['engine.log'].decode()
    report=json.loads(blobs['report'])
    assert info['years']==years and state['day']==report['end_day']==end and report['start_day']==start
    assert f'ACTUAL ENGINE START day={start} target={end} daily steps={years*365}' in log
    assert 'ERROR' not in log and f'FINAL {years*365} days;' in log
    assert re.findall(r'^YEAR .*? DAY (\d+) .*? FLAGS (.*)$',log,re.M)==[(str(d),'[]') for d in range(start+365,end+1,365)]
    assert not report['invariant_issues'] and len(state['regions'])==8
    assert state['outlook']['civic']['stress']==mode and report['difficulty']=='Standard'
    assert sum(cents(pair) for pair in state['fixed_ledger']['balances'].values())==0
    assert all(math.isfinite(x) and x>=-.001 for r in state['regions'] for x in r['inventory'].values())
    assert math.isclose(info['population'],sum(r['pop'] for r in state['regions']))
    civic=state['outlook']['civic']
    sec=civic['security']
    assert report['security'].keys()==sec.keys()
    assert all(math.isclose(report['security'][k],v,rel_tol=1e-14,abs_tol=1e-9) for k,v in sec.items())
    counts=[report['initial_population'],sec['births'],sec['arrivals'],sec['deaths'],sec['displaced'],info['population']]
    assert all(math.isfinite(v) and v>=0 for v in counts)
    residual=counts[-1]-(counts[0]+counts[1]+counts[2]-counts[3]-counts[4])
    assert abs(residual)<1,(name,residual)
    if os.getenv('RACE_FEED_RUST'):
        native=subprocess.check_output([os.environ['RACE_FEED_RUST'],'population',','.join(map(str,counts))],text=True)
        assert abs(float(native)-residual)<1e-6
    assert len(civic['history'])==years+(1000 if start else 0)
    extra=dict(research=sum(civic['levels']),shipments=sec['shipments'],harvest=sec['harvest'],skipped=sec['skipped'],arrivals=sec['arrivals'],low_kcal=sec['lowest_kcal'],farm_districts=sum(r.get('farm_count',0) for r in state['regions']),lost=state['elections_held']-state['elections_won'])
    assert all(info[k]==v for k,v in extra.items())
    if name=='closed':assert not sec['arrivals']
    if name in ('trade_ban','food_ban'):assert abs(report['imports_t']-json.loads(P('game/data/actual_v014_checkpoint.json').read_bytes())['outlook']['civic']['total_imports'])<.1
    for key in info.keys()-{'years','hashes','population'}-extra.keys():
        assert info[key]==report[key],(name,key)
    total+=end-start
    print(name,years,'years',int(info['population']),'residents',info['threshold_failure_days'],'nonqualifying days')
assert total==3650000
if source:
    for path,raw in files.items():
        path.parent.mkdir(parents=True,exist_ok=True)
        path.write_bytes(raw)
    (archive/'matrix.json').write_text(json.dumps(dict(revision=revision,results=summary),indent=2)+'\n')
print(revision,total,'daily steps verified')
