"""Separate official records for the 14,600-year program and the continuous campaign."""
from pathlib import Path
import concurrent.futures, hashlib, json, os, re, subprocess, sys, time
from matrix_v015 import worlds

def cases():
    yield 'eternal',10000,'resilience_39','combined',None,'Balanced'
    yield 'lineage',1000,'v015','continuation',None,'Balanced'
    for i,trial in enumerate(worlds):
        yield 'repeat_'+trial,1000 if i<2 else 500,'fresh' if trial=='fresh' else 'v014',trial,None,'Balanced'
    for trial in 'continuation food_ban trade_ban depression climate containment growth12 growth15 aging closed logistics combined'.split():
        for seed in (1601,1602,1603):
            for policy in ('Balanced','Resilience'):
                yield f'{trial}_{seed}_{policy}',50,'v014',trial,seed,policy

def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def verify(folder,case):
    name,years,source,trial,seed,policy=case
    start={'v014':2640580,'v015':3005580,'fresh':0,'resilience_39':450580}[source]
    end=start+365*years
    log,report,save=[folder/n for n in ['engine.log','report','report.save.json']]
    text=log.read_text()
    r=json.loads(report.read_bytes())
    s=json.loads(save.read_bytes())
    assert r['start_day']==start and r['end_day']==s['day']==end
    assert 'ERROR' not in text and not r['invariant_issues']
    assert f'ACTUAL ENGINE START day={start} target={end} daily steps={end-start}' in text
    assert f'FINAL {end-start} days;' in text
    assert re.findall(r'^YEAR .*? DAY (\d+) .*? FLAGS (.*)$',text,re.M)==[(str(d),'[]') for d in range(start+365,end+1,365)]
    assert s['outlook']['civic']['stress']==trial and r['strategy']==policy
    assert sum(a*100000000+b for a,b in s['fixed_ledger']['balances'].values())==0
    assert all(v>=-.001 for region in s['regions'] for v in region['inventory'].values())
    if name=='eternal':
        assert r['scenario']==source and s['scenario_until']==end and r['scenario_result'] in ('SUCCESS','OBJECTIVE MISSED')
    if trial=='closed':assert not r['security']['arrivals']
    review=r['review']
    assert review['days']==years*365 and review['missed']==r['threshold_failure_days']
    return dict(years=years,start=start,end=end,trial=trial,policy=policy,seed=seed,result=r['scenario_result'],missed=review['missed'],reasons=review['counts'],population=sum(x['pop'] for x in s['regions']),hashes={p.name:digest(p) for p in (log,report,save)})

def run(base,case):
    name,years,source,trial,seed,policy=case
    folder=base/name
    folder.mkdir(exist_ok=True)
    if (folder/'verified.json').exists():return verify(folder,case)
    if (folder/'engine.log').exists():
        raise RuntimeError('Existing incomplete run preserved at '+str(folder))
    env={k:v for k,v in os.environ.items() if not k.startswith(('AUTOPLAY_','V016_','V015_','V014_','RACE_FEED_RUST'))}
    env.update(AUTOPLAY_OUTPUT=str(folder/'report'),AUTOPLAY_ELECTIONS='1',AUTOPLAY_DAYS=str(years*365),AUTOPLAY_STRATEGY=policy,AUTOPLAY_CHECKPOINT_YEARS='10',XDG_DATA_HOME=str(folder/'data'))
    if name=='eternal':env['V016_ETERNAL']='1'
    else:
        env['V015_TRIAL']=trial
        if source!='fresh':env['AUTOPLAY_START']=f'res://data/actual_{source}_checkpoint.json'
    if seed:env['V016_SEED']=str(seed)
    with (folder/'engine.log').open('x') as stream:
        subprocess.run([env.get('GODOT_BIN','godot'),'--headless','--path','game','--script','res://tests/long_test.gd'],env=env,stdout=stream,stderr=subprocess.STDOUT,check=True)
    summary=verify(folder,case)
    (folder/'verified.json').write_text(json.dumps(summary,indent=2))
    print(name,years,'verified',flush=True)
    return summary

def main(base):
    if not __debug__:raise RuntimeError("Enable assertions")
    base.mkdir(parents=True,exist_ok=True)
    jobs=list(cases())
    assert len(jobs)==92 and sum(j[1] for j in jobs[1:])==14600
    config=base/'plan.json'
    if '--audit' in sys.argv:
        results={job[0]:verify(base/job[0],job) for job in jobs}
    else:
        with config.open('x') as f:
            json.dump(dict(revision=subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip(),jobs=jobs),f,indent=2)
        results={}
        with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
            futures={pool.submit(run,base,j):j[0] for j in jobs}
            for f in concurrent.futures.as_completed(futures):
                try:results[futures[f]]=f.result()
                except Exception as exc:print('FAILED',futures[f],repr(exc),flush=True)
    assert len(results)==92 and sum(d['end']-d['start'] for d in results.values())==8979000
    (base/'summary.json').write_text(json.dumps(results,indent=2,sort_keys=True))
    print('Verified 14600 program years plus 10000 continuous years')

if __name__=='__main__':main(Path(sys.argv[1]).resolve())
