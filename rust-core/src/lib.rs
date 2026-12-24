//! Native, dependency-free kernels. Quantities must be finite and nonnegative.
//! The Godot prototype delegates world summaries to this executable if configured.
//! This library also defines dispatch, material allocation and ledger primitives for future integration.

#[derive(Debug, Copy, Clone, PartialEq)]
pub struct RegionSnapshot {
    pub population: f64,
    pub coverage: [f64; 7], // food, water, power, healthcare, poverty, employment, sanitation
    pub housing: f64,
    pub jobs: f64,
}

pub fn summarize(regions: &[RegionSnapshot]) -> Result<[f64; 10], &'static str> {
    let mut sums = [0.0; 10];
    for r in regions {
        if !r.population.is_finite() || r.population < 0.0
            || !r.housing.is_finite() || r.housing < 0.0
            || !r.jobs.is_finite() || r.jobs < 0.0
            || r.coverage.iter().any(|x| !x.is_finite() || !(0.0..=1.0).contains(x))
        {
            return Err("invalid region snapshot");
        }
        sums[0] += r.population;
        for (i, coverage) in r.coverage.iter().enumerate() {
            sums[i + 1] += r.population * coverage;
        }
        sums[8] += r.housing;
        sums[9] += r.jobs;
    }
    let pop = sums[0].max(1.0);
    for v in &mut sums[1..8] {
        *v /= pop;
    }
    if sums.iter().any(|x| !x.is_finite()) {
        return Err("aggregate overflow");
    }
    Ok(sums)
}

/// Determine feasible production fraction without consuming any material.
/// Consumption must occur only after every limiting resource has been checked.
pub fn production_fraction(needs_and_stocks: &[(f64, f64)]) -> Result<f64, &'static str> {
    let mut fraction: f64 = 1.0;
    for &(needed, stock) in needs_and_stocks {
        if !needed.is_finite() || !stock.is_finite() || needed < 0.0 || stock < 0.0 {
            return Err("invalid requirement");
        }
        if needed > 0.0 {
            fraction = fraction.min(stock / needed);
        }
    }
    Ok(fraction.clamp(0.0, 1.0))
}

/// Capacity-constrained bulk shipment. Returns shipment quantity and resulting stocks.
pub fn shipment(source: f64, destination: f64, origin_capacity: f64,
                destination_capacity: f64, request: f64) -> Result<(f64, f64, f64), &'static str> {
    let values = [source, destination, origin_capacity, destination_capacity, request];
    if values.iter().any(|x| !x.is_finite() || *x < 0.0) {
        return Err("invalid shipment");
    }
    let amount = source.min(origin_capacity).min(destination_capacity).min(request);
    let new_destination = destination + amount;
    if !new_destination.is_finite() { return Err("stock overflow"); }
    Ok((amount, source - amount, new_destination))
}

#[derive(Debug, PartialEq)]
pub struct Dispatch {
    pub delivered_mw: f64,
    pub remaining_mwh: f64,
    pub coverage: f64,
}

/// Daily average power with a 24-hour energy stock and 88% charging efficiency.
pub fn dispatch(generation_mw: f64, demand_mw: f64, grid_mw: f64,
                storage_mwh: f64, battery_limit_mwh: f64) -> Result<Dispatch, &'static str> {
    if [generation_mw, demand_mw, grid_mw, storage_mwh, battery_limit_mwh]
        .iter().any(|x| !x.is_finite() || *x < 0.0) {
        return Err("invalid dispatch values");
    }
    let usable = generation_mw.min(grid_mw);
    let reserve = storage_mwh.min(battery_limit_mwh);
    let battery_mw = (reserve / 24.0).min((demand_mw - usable).max(0.0))
        .min((grid_mw - usable).max(0.0));
    let delivered_mw = demand_mw.min(usable + battery_mw);
    let surplus = (usable - demand_mw).max(0.0);
    let remaining_mwh = (reserve - battery_mw * 24.0 + surplus * 24.0 * 0.88)
        .clamp(0.0, battery_limit_mwh);
    let coverage = if demand_mw == 0.0 { 1.0 } else { delivered_mw / demand_mw };
    Ok(Dispatch { delivered_mw, remaining_mwh, coverage })
}

/// Integer minor-unit ledger posting. Returns balanced signed amounts.
/// The game uses floating million-dollar accounts; this is a migration primitive.
pub fn posting(amount_minor_units: i128) -> Result<(i128, i128), &'static str> {
    if amount_minor_units < 0 { return Err("negative amount"); }
    Ok((amount_minor_units, -amount_minor_units))
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test] fn weighted_coverage() {
        let a = RegionSnapshot { population: 100.0, coverage: [1.0; 7], housing: 300.0, jobs: 40.0 };
        let b = RegionSnapshot { population: 300.0, coverage: [0.0; 7], housing: 500.0, jobs: 60.0 };
        let result = summarize(&[a,b]).unwrap();
        assert_eq!(result[0],400.0);
        assert_eq!(result[1],0.25);
        assert_eq!(result[8],800.0);
        assert_eq!(result[9],100.0);
    }
    #[test] fn empty_world() { assert_eq!(summarize(&[]).unwrap(),[0.0;10]); }
    #[test] fn limiting_input() { assert_eq!(production_fraction(&[(100.0,50.0),(2.0,10.0)]).unwrap(),0.5); }
    #[test] fn reject_nonfinite() { assert!(production_fraction(&[(f64::NAN,1.0)]).is_err()); }
    #[test] fn freight_conserves_stock() {
        let (n,a,b) = shipment(100.0,25.0,40.0,15.0,70.0).unwrap();
        assert_eq!((n,a,b),(15.0,85.0,40.0)); assert_eq!(a+b,125.0);
    }
    #[test] fn battery_conserves_energy() {
        let d = dispatch(70.0,100.0,100.0,240.0,300.0).unwrap();
        assert_eq!(d.delivered_mw,80.0); assert_eq!(d.remaining_mwh,0.0);
    }
    #[test] fn double_entry() { let (a,b)=posting(12_345).unwrap(); assert_eq!(a+b,0); }
}

/// Four six-hour load blocks with finite energy storage and per-block grid capacity.
/// Reference implementation for a future native dispatch core.
pub fn dispatch_day(
    available_mw: f64, average_load_mw: f64, grid_mw: f64,
    storage_mwh: f64, capacity_mwh: f64,
) -> Result<(f64,f64), &'static str> {
    let args=[available_mw,average_load_mw,grid_mw,storage_mwh,capacity_mwh];
    if args.iter().any(|x| !x.is_finite() || *x<0.0) {return Err("invalid dispatch input");}
    let mut stored=storage_mwh.min(capacity_mwh);
    let mut served=0.0;
    for shape in [0.8,1.0,1.2,1.0] {
        let load=average_load_mw*shape;
        let direct=load.min(available_mw.min(grid_mw));
        let discharge=(load-direct).max(0.0).min((stored/6.0).min((grid_mw-direct).max(0.0)));
        stored=(stored-discharge*6.0).max(0.0);
        stored=(stored+(available_mw-direct-discharge).max(0.0)*6.0*0.88).min(capacity_mwh);
        served+=(direct+discharge)*6.0;
    }
    Ok(((served/(average_load_mw*24.0).max(1.0)).clamp(0.0,1.0),stored))
}

#[cfg(test)]
mod dispatch_day_tests {
    use super::*;
    #[test] fn supplies_peak_with_stored_energy() {
        let (ratio,left)=dispatch_day(100.0,100.0,140.0,20.0,300.0).unwrap();
        assert!(ratio>0.99);assert!(left>=0.0 && left<=300.0);
    }
    #[test] fn insufficient_grid_is_visible() {
        let (ratio,_)=dispatch_day(100.0,100.0,60.0,0.0,0.0).unwrap();
        assert!((ratio-0.60).abs()<1e-8);
    }
}

/// Conservation primitives for circular material processing. Unrecovered mass
/// remains as tailings; invalid fractions and negative stocks are rejected.
pub fn recover_material(stock: f64, throughput: f64, recovery: f64)
    -> Result<(f64,f64,f64), &'static str> {
    if !stock.is_finite() || !throughput.is_finite() || !recovery.is_finite()
        || stock < 0.0 || throughput < 0.0 || !(0.0..=1.0).contains(&recovery) {
        return Err("invalid recovery input");
    }
    let processed=stock.min(throughput);
    Ok((stock-processed, processed*recovery, processed*(1.0-recovery)))
}

/// Dispatch a modeled closed-cycle reactor from a finite fresh-feed reserve.
/// Units are scenario tonnes and MW; this is not a reactor engineering design.
pub fn finite_fuel_dispatch(requested_mw: f64, capacity_mw: f64, available_t: f64,
    tonnes_per_mw_day: f64) -> Result<(f64,f64), &'static str> {
    let inputs=[requested_mw,capacity_mw,available_t,tonnes_per_mw_day];
    if inputs.iter().any(|v| !v.is_finite() || *v<0.0) || tonnes_per_mw_day==0.0 {
        return Err("invalid fuel input");
    }
    let output=requested_mw.min(capacity_mw).min(available_t/tonnes_per_mw_day);
    Ok((output,(available_t-output*tonnes_per_mw_day).max(0.0)))
}

/// Finite-edge path, BFS on a district adjacency list.
pub fn route_path(graph: &[Vec<usize>], source: usize, target: usize) -> Option<Vec<usize>> {
    use std::collections::VecDeque;
    if source>=graph.len() || target>=graph.len() {return None;}
    let mut parent=vec![usize::MAX;graph.len()];
    let mut queue=VecDeque::new();parent[source]=source;queue.push_back(source);
    while let Some(node)=queue.pop_front() {
        if node==target {
            let mut out=vec![node];let mut k=node;
            while k!=source {k=parent[k];out.push(k);}
            out.reverse();return Some(out);
        }
        for &neighbor in &graph[node] {
            if neighbor<graph.len() && parent[neighbor]==usize::MAX {
                parent[neighbor]=node;queue.push_back(neighbor);
            }
        }
    }
    None
}
#[cfg(test)]
mod long_horizon_tests {
    use super::*;
    #[test] fn recovery_mass_balance() {
        let (remaining,product,tailings)=recover_material(100.,40.,0.75).unwrap();
        assert!((remaining+product+tailings-100.).abs()<1e-9);
        assert_eq!(product,30.);
    }
    #[test] fn finite_fuel_runs_out() {
        let (output,reserve)=finite_fuel_dispatch(100.,100.,0.5,0.01).unwrap();
        assert_eq!(output,50.);assert_eq!(reserve,0.);
    }
    #[test] fn shortest_connected_route() {
        assert_eq!(route_path(&[vec![1],vec![0,2],vec![1],vec![]],0,2),Some(vec![0,1,2]));
        assert_eq!(route_path(&[vec![1],vec![0],vec![]],0,2),None);
    }
}

/// One region's local passenger allocation: bounded by sidewalk, metro,
/// bus supply and shared road slots. Ordering matches the Godot reference.
/// Returns [walk, metro, bus, car, served, remaining_road].
pub fn local_passengers(demand: f64, walk_cap: f64, metro_cap: f64,
                        bus_cap: f64, road_cap: f64) -> Result<[f64;6], &'static str> {
    if [demand,walk_cap,metro_cap,bus_cap,road_cap].iter().any(|v| !v.is_finite() || *v < 0.0) {
        return Err("invalid passenger capacity");
    }
    let walk = demand.min(walk_cap.min(demand * 0.12));
    let mut pending = demand - walk;
    let bus = pending.min((demand * 0.18).min(bus_cap.min(road_cap * 8.0)));
    pending -= bus;
    let mut road = road_cap - bus / 8.0;
    let mut car = pending.min((demand * 0.08).min(road * 0.35));
    pending -= car; road -= car;
    let metro = pending.min(metro_cap);
    pending -= metro;
    let extra = pending.min(road);
    car += extra; pending -= extra; road -= extra;
    Ok([walk,metro,bus,car,demand-pending,road])
}

#[cfg(test)]
mod passenger_tests {
    use super::*;
    #[test]
    fn modes_share_road_slots() {
        let a=local_passengers(1000.,50.,200.,160.,100.).unwrap();
        assert_eq!(a,[50.,200.,160.,80.,490.,0.]);
    }
    #[test]
    fn empty_and_invalid() {
        assert_eq!(local_passengers(0.,10.,20.,50.,30.).unwrap(),[0.,0.,0.,0.,0.,30.]);
        assert!(local_passengers(-1.,0.,0.,0.,0.).is_err());
        assert!(local_passengers(1.,f64::NAN,0.,0.,0.).is_err());
    }
    #[test]
    fn demand_not_exceeded() {
        let a=local_passengers(100.,100.,100.,100.,100.).unwrap();
        assert_eq!(a,[12.,62.,18.,8.,100.,89.75]);
    }
}

/// Three representative competing firms. Input quote, quality, market share,
/// and remaining inactive months; output updated quotes and normalized shares.
/// No balance is changed by this kernel; the simulation settles actual accounts.
pub fn competition(scarcity:f64, firms:&[[f64;4];3])->Result<[f64;6],&'static str>{
    if !scarcity.is_finite() || !(0.0..=1.0).contains(&scarcity) ||
       firms.iter().flatten().any(|v| !v.is_finite() || *v<0.0) {
        return Err("invalid competing market");
    }
    let mut result=[0.0;6];
    let mut total=0.0;
    for (i,e) in firms.iter().enumerate(){
        let target=(1.0+0.18*scarcity+0.12*(e[2]-1.0/3.0)).clamp(0.8,1.4);
        let quote=(e[0]+(target-e[0])*0.18).clamp(0.75,1.5);
        let activity=if e[3]>0.0 {0.12} else {1.0};
        let score=activity*e[1]/quote.powi(3);
        result[i]=quote;result[i+3]=score;total+=score;
    }
    for i in 3..6 {result[i]/=total.max(0.00001);}
    if result.iter().any(|v| !v.is_finite()){return Err("market overflow");}
    Ok(result)
}
#[cfg(test)]
mod competition_tests{
    use super::*;
    #[test] fn lower_quote_and_quality_influence_market(){
        let a=competition(0.0,&[[0.9,1.0,0.333,0.0],[1.1,1.0,0.333,0.0],[1.1,1.0,0.333,5.0]]).unwrap();
        assert!(a[3]>a[4] && a[4]>a[5]);
        assert!((a[3]+a[4]+a[5]-1.0).abs()<1e-12);
    }
    #[test] fn bad_input_is_rejected(){
        assert!(competition(f64::NAN,&[[1.0,1.0,0.3,0.0];3]).is_err());
    }
}

/// Reconcile the entire population over a trial. Interregional moves cancel.
/// Fractions of a person are retained until reporting.
pub fn population_residual(counts: [f64; 6]) -> Result<f64, &'static str> {
    if counts.iter().any(|n| !n.is_finite() || *n < 0.0) {
        return Err("invalid demographic count");
    }
    let [opening, births, arrivals, deaths, displaced, closing] = counts;
    let residual = closing - (opening + births + arrivals - deaths - displaced);
    if !residual.is_finite() || residual.abs() >= 1.0 {
        return Err("population discrepancy of one resident or more");
    }
    Ok(residual)
}

#[cfg(test)]
mod demographic_tests {
    use super::population_residual;
    #[test]
    fn reconciles_migration_and_natural_change() {
        assert_eq!(population_residual([200., 10., 15., 3., 11., 211.]), Ok(0.));
        assert!(population_residual([200., 10., 15., 3., 11., 212.]).is_err());
    }
    #[test]
    fn rejects_invalid_flows() {
        assert!(population_residual([0., 0., -1., 0., 0., 0.]).is_err());
        assert!(population_residual([f64::NAN; 6]).is_err());
        assert!(population_residual([f64::MAX; 6]).is_err());
    }
}
