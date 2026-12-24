"""Run independent 365-day years. Every world has its own matched report/save."""
import concurrent.futures, hashlib, json, os, pathlib, subprocess, sys
P=pathlib.Path
os.chdir(P(__file__).resolve().parents[1])
out=P(sys.argv[1] if len(sys.argv)>1 else 'dist/matrix_v015').resolve()
worlds=['continuation','fresh','food_ban','trade_ban','independence','renewable','water','climate','hazards','depression','debt','growth12','growth15','containment','aging','closed','logistics','combined']
def run(name):
    years=1000 if name in worlds[:2] else 500
    start=0 if name=='fresh' else 2640580
    folder=out/name
    folder.mkdir()
    path=folder/'report'
    env=dict(os.environ,AUTOPLAY_START='' if start==0 else 'res://data/actual_v014_checkpoint.json',
        AUTOPLAY_OUTPUT=str(path),AUTOPLAY_TARGET_DAY=str(start+years*365),AUTOPLAY_ELECTIONS='1',
        AUTOPLAY_CHECKPOINT_YEARS='10',AUTOPLAY_STRATEGY='Balanced',V015_TRIAL=name,V014_STRESS='',
        XDG_DATA_HOME=str(folder/'data'))
    log=folder/'engine.log'
    with log.open('w') as stream:
        status=subprocess.call([env.get('GODOT_BIN','godot'),'--headless','--path','game','--script','res://tests/long_test.gd'],env=env,stdout=stream,stderr=subprocess.STDOUT)
    lines=log.read_text().splitlines()
    report=json.loads(path.read_text())
    save=folder/'report.save.json'
    state=json.loads(save.read_text())
    assert state['day']==report['end_day']==start+365*years and report['start_day']==start
    assert state['outlook']['civic']['stress']==name
    assert report['difficulty']=='Standard' and len(state['outlook']['civic']['history'])==years+(1000 if start else 0)
    assert sum(report['blocked_reasons'].values())==report['blocked']
    assert sum(report['built_by_type'].values())==report['constructed']
    assert sum('FINAL '+str(years*365)+' days;' in x for x in lines)==1
    assert [int(x.split()[3]) for x in lines if x.startswith('YEAR ')]==list(range(start+365,state['day']+1,365))
    assert not status and not report['invariant_issues'] and not any('ERROR' in x for x in lines)
    result={k:report[k] for k in ['start_day','end_day','threshold_failure_days','minimum_population','peak_population','min_food','min_water','min_power','imports_t','food_output_t','blocked','constructed','upgrade_orders','invariant_issues']}
    office=state['outlook']['civic']
    sec=office['security']
    assert sec['arrivals']==0 or name!='closed'
    if name in ('trade_ban','food_ban'):assert abs(report['imports_t']-json.loads(P('game/data/actual_v014_checkpoint.json').read_bytes())['outlook']['civic']['total_imports'])<.1
    result.update(research=sum(office['levels']),shipments=sec['shipments'],harvest=sec['harvest'],skipped=sec['skipped'],arrivals=sec['arrivals'],low_kcal=sec['lowest_kcal'],farm_districts=sum(r.get('farm_count',0) for r in state['regions']),lost=state['elections_held']-state['elections_won'])
    result.update(years=years,population=sum(r['pop'] for r in state['regions']),hashes={f.name:hashlib.sha256(f.read_bytes()).hexdigest() for f in (log,path,save)})
    (folder/'verified.json').write_text(json.dumps(result,indent=2))
    print(name,years,'verified',flush=True)
    return result
if __name__=='__main__':
    out.mkdir(parents=True,exist_ok=True)
    (out/'revision.txt').write_text(subprocess.check_output(['git','rev-parse','HEAD'],text=True))
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        futures={name:pool.submit(run,name) for name in worlds}
        results={name:f.result() for name,f in futures.items()}
    assert sum(d["years"] for d in results.values())==10000
    (out/'summary.json').write_text(json.dumps(results,indent=2))
