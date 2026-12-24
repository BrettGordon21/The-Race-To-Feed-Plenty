use race_feed_core::{summarize, local_passengers, competition, RegionSnapshot};
use std::{env, process};

fn run() -> Result<(), String> {
    let mut args = env::args().skip(1);
    match args.next().as_deref() {
        Some("population") => {
            let mut checked = 0;
            for arg in args {
                let values: Vec<f64> = arg.split(',').map(str::parse).collect::<Result<_,_>>()
                    .map_err(|e: std::num::ParseFloatError| e.to_string())?;
                let counts = values.try_into().map_err(|_| "expected six counts")?;
                println!("{:.9}", race_feed_core::population_residual(counts)?);
                checked += 1;
            }
            if checked == 0 { return Err("missing population counts".into()); }
            Ok(())
        }
        Some("summary") => {
            let mut regions = Vec::new();
            for arg in args {
                let v: Vec<f64> = arg.split(',').map(str::parse::<f64>)
                    .collect::<Result<Vec<_>,_>>().map_err(|e| e.to_string())?;
                if v.len() != 10 { return Err("expected 10 values per region".into()); }
                regions.push(RegionSnapshot {
                    population:v[0], coverage:[v[1],v[2],v[3],v[4],v[5],v[6],v[7]],
                    housing:v[8], jobs:v[9],
                });
            }
            let output=summarize(&regions).map_err(str::to_owned)?;
            let formatted:Vec<String>=output.iter().map(|v| format!("{v:.12}")).collect();
            println!("{}",formatted.join(","));
            Ok(())
        }
        Some("transport") => {
            // Batch all regions in one process invocation. One output line per region.
            for arg in args {
                let v: Vec<f64> = arg.split(',').map(str::parse::<f64>)
                    .collect::<Result<Vec<_>,_>>().map_err(|e| e.to_string())?;
                if v.len()!=5 { return Err("expected demand,walk,metro,bus,road".into()); }
                let row=local_passengers(v[0],v[1],v[2],v[3],v[4]).map_err(str::to_owned)?;
                let formatted: Vec<String> = row.iter().map(|x| format!("{x:.12}")).collect();
                println!("{}",formatted.join(","));
            }
            Ok(())
        }
        Some("competition") => {
            for arg in args {
                let v: Vec<f64> = arg.split(',').map(str::parse::<f64>)
                    .collect::<Result<Vec<_>,_>>().map_err(|e| e.to_string())?;
                if v.len()!=13 { return Err("expected scarcity and 3 four-value firm rows".into()); }
                let mut firms=[[0.0;4];3];
                for i in 0..3 { firms[i].copy_from_slice(&v[1+i*4..5+i*4]); }
                let result=competition(v[0],&firms).map_err(str::to_owned)?;
                let formatted:Vec<String>=result.iter().map(|x|format!("{x:.12}")).collect();
                println!("{}",formatted.join(","));
            }
            Ok(())
        }
        Some("version") => { println!("race-feed-core 0.3.0"); Ok(()) }
        _ => Err("Usage: race-feed-core population INITIAL,BIRTHS,ARRIVALS,DEATHS,DISPLACED,FINAL | summary POP,FOOD,WATER,POWER,HEALTH,POVERTY,EMPLOYMENT,SANITATION,HOUSING,JOBS [region...] | transport DEMAND,WALK,METRO,BUS,ROAD [region...] | competition SCARCITY,QUOTE,QUALITY,SHARE,INACTIVE,...".into())
    }
}

fn main() {
    if let Err(e)=run() { eprintln!("{e}"); process::exit(2); }
}
