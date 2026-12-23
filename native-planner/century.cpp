// Separate macro-scale daily screening model. Not the Godot production engine.
// Inputs are aggregated from a real save; no days skipped. C++17, no dependencies.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <random>
#include <string>
#include <vector>
using namespace std;
constexpr int N=8;
constexpr double target=8e9;
struct R{
 double p,housing,demand,grid,intertie,storage,battery,solar,wind,firm,nuclear,water,reuse,pipe,tank,reserve,freight,land,disposal,sorting,ash,organic,electronics;
 double backlog,tailings,solid,organic_stock,e_stock; int spare;
 array<double,4> food;
 double power=1,water_ratio=1,food_ratio=1,waste=0,wear=1;
 int hazard=0;
};
struct Link {int a,b;};
const vector<Link> edges={{0,1},{0,6},{1,2},{1,4},{2,3},{3,4},{3,5},{4,5},{4,7},{5,6},{6,7}};
vector<int> path(int a,int b){array<int,N> prev;prev.fill(-1);prev[a]=a;vector<int> q{a};for(size_t k=0;k<q.size();k++){int i=q[k];if(i==b)break;for(auto e:edges){int j=e.a==i?e.b:e.b==i?e.a:-1;if(j>=0&&prev[j]<0){prev[j]=i;q.push_back(j);}}}vector<int> p;if(prev[b]<0)return p;for(int j=b;;j=prev[j]){p.push_back(j);if(j==a)break;}reverse(p.begin(),p.end());return p;}
using A=array<double,N>;
void share(A &stock,const A&need,A &cap,double loss){
 for(int j=0;j<N;j++)for(int i=0;i<N&&stock[j]<need[j];i++){if(i==j||stock[i]<=need[i])continue;auto p=path(i,j);double c=1e300;for(int k:p)c=min(c,cap[k]);double efficiency=pow(1-loss,static_cast<int>(p.size())-1);double n=min({stock[i]-need[i],c,(need[j]-stock[j])/efficiency});if(n<=0)continue;stock[i]-=n;stock[j]+=n*efficiency;for(int k:p)cap[k]-=n;}
}
int main(int argc,char**argv){
 if(argc!=5){cerr<<"usage: century input years seed csv\n";return 2;}
 ifstream f(argv[1]);int years=stoi(argv[2]);uint64_t seed=stoull(argv[3]);ofstream out(argv[4]);array<R,N> r{};
 double uranium,cash,aggregate,iron,copper;array<double,4> quota{};
 f>>uranium>>cash>>aggregate>>iron>>copper;
 for(double &x:quota)f>>x;
 for(auto &x:r){f>>x.p>>x.housing>>x.demand>>x.grid>>x.intertie>>x.storage>>x.battery>>x.solar>>x.wind>>x.firm>>x.nuclear>>x.water>>x.reuse>>x.pipe>>x.tank>>x.reserve>>x.freight>>x.land>>x.disposal>>x.sorting>>x.ash>>x.organic>>x.electronics>>x.backlog>>x.tailings>>x.solid>>x.organic_stock>>x.e_stock>>x.spare;for(double&v:x.food)f>>v;}if(!f){cerr<<"invalid input\n";return 3;}
 const auto initial=r;mt19937_64 rng(seed);uniform_real_distribution<double> rand(0,1);long long streak=0,best=0,legacy=0,bestlegacy=0,hazards=0,fail_days=0;int repos=0,retrofits=0,transmission=0,batteries=0;double min_pop=1e99,min_food=1,min_water=1,min_power=1,max_waste=0,peak=0;
 out<<"year,day,population,food,water,power,waste_pressure,uranium_t,cash_m,landfill_remaining_t,legacy_streak,extended_streak,hazards,repository_orders,renewable_orders,transmission_orders,battery_orders,aggregate_t,iron_t,copper_t\n";out<<setprecision(13);
 for(int day=1;day<=years*365;day++){
  A energy{},load{},grid{},water{},water_need{},pipes{},cargo{},excess{};
  double totalpop=0;for(auto &x:r)totalpop+=x.p;
  // Daily weather and damage; repairs cost money; no instantaneous reserve refill.
  for(int i=0;i<N;i++){auto &x=r[i];if(rand(rng)<.004){x.hazard=7+int(rand(rng)*21);x.wear=max(.75,x.wear-.06-rand(rng)*.06);hazards++;}if(x.hazard>0)x.hazard--;
   x.wear=max(.70,x.wear-.00007);
   double repair=min(1-x.wear,.0012);double fee=repair*max(1.0,x.demand)*.025;
   if(cash>=fee){cash-=fee;x.wear+=repair;}
   double weather=x.hazard>0?.73:1;double season=sin(day*6.283185307/365+i*.35);
   load[i]=x.demand*(x.p/max(1.0,initial[i].p))*(1+.04*min(1.0,day/73000.0));
   double renewable=(x.firm+x.wind*(.92+.12*sin(day*.13+i)-.04*season)+x.solar*(.90+.12*sin(day*.13+i)+.06*season))*weather*x.wear;
   double nuclear=min(x.nuclear*weather*x.wear,max(0.0,load[i]*1.18-renewable));
   double needfuel=nuclear*.035/(4400*.91);double consumed=min(uranium,needfuel);uranium-=consumed;if(needfuel>0)nuclear*=consumed/needfuel;
   energy[i]=min(x.grid,renewable+nuclear);grid[i]=min(x.intertie,x.grid);cargo[i]=x.freight*x.wear;
  }
  share(energy,load,grid,.025);
  for(int i=0;i<N;i++){auto&x=r[i];double served=0;for(double shape:{.8,1.,1.2,1.}){double d=load[i]*shape,direct=min({d,energy[i],x.grid});double b=min({max(0.,d-direct),x.battery/6,max(0.,x.grid-direct)});x.battery=max(0.,x.battery-b*6);x.battery=min(x.storage,x.battery+max(0.,energy[i]-direct)*6*.88);served+=(direct+b)*6;}x.power=clamp(served/max(1.,load[i]*24),0.,1.);
   double weather=x.hazard>0?.73:1;water_need[i]=x.p*.15;water[i]=x.reserve+(x.water+x.reuse*x.water_ratio)*x.power*weather*x.wear;pipes[i]=x.pipe*x.power*weather;
  }
  share(water,water_need,pipes,.02);A tank_need{};for(int i=0;i<N;i++)tank_need[i]=min(r[i].tank,water_need[i]*8);share(water,tank_need,pipes,.02);
  // Four distinct food classes and finite daily external quotas, shared by population.
  for(int i=0;i<N;i++){auto&x=r[i];double used=min(water[i],water_need[i]);x.water_ratio=used/max(1.,water_need[i]);x.reserve=min(x.tank,max(0.,water[i]-used));double total=0,minimum=1;
   int j=0;for(double per:{.00045,.00030,.00012,.000035}){double need=x.p*per,ship=min({quota[j]*x.p/max(1.,totalpop),cargo[i],max(0.,need*2-x.food[j])});x.food[j]+=ship;cargo[i]-=ship;double ate=min(need,x.food[j]);x.food[j]-=ate;double cov=ate/max(.001,need);total+=cov*.25;minimum=min(minimum,cov);j++;}x.food_ratio=total*.65+minimum*.35;
   // Physical waste groups. Recovery leaves tracked residue/tailings; no stock deletion.
   x.solid+=x.p*.0011;x.organic_stock+=x.p*.00024;x.e_stock+=x.p*.000015;
   double sorted=min(x.solid,x.sorting*x.power*x.wear);x.solid-=sorted;x.backlog+=sorted*.2222;
   double compost=min(x.organic_stock,x.organic*x.power*x.wear);x.organic_stock-=compost;x.backlog+=compost*.166;
   double e=min(x.e_stock,x.electronics*x.power*x.wear);x.e_stock-=e;x.backlog+=e*.51;
   double ash=min(x.backlog,x.ash*x.power*x.wear);x.backlog-=ash;x.tailings+=ash/6;
   double intake=min(x.disposal*x.power*x.wear,x.land);for(double *g:{&x.tailings,&x.backlog,&x.solid,&x.organic_stock,&x.e_stock}){double n=min(intake,*g);*g-=n;intake-=n;x.land-=n;}excess[i]=intake;
  }
  // Move waste via actual remaining freight and finite recipient disposal slots.
  for(int i=0;i<N;i++)for(int j=0;j<N;j++){if(i==j||excess[j]<=0)continue;auto&x=r[i];auto&y=r[j];auto p=path(i,j);double cap=1e300;for(int k:p)cap=min(cap,cargo[k]);for(double *g:{&x.tailings,&x.backlog,&x.solid,&x.organic_stock,&x.e_stock}){double n=min({*g,excess[j],cap,y.land,max(0.,cash)*1e6/20});*g-=n;excess[j]-=n;cap-=n;y.land-=n;for(int k:p)cargo[k]-=n;cash-=n*20/1e6;}}
  // Annual planning orders compete for finite parcels/materials and public capital.
  if(day%365==0){
   double green=0,worldload=0;
   for(int i=0;i<N;i++){green+=r[i].firm+(r[i].solar+r[i].wind)*.85;worldload+=load[i];}
   for(int i=0;i<N;i++){auto&x=r[i];if(x.spare>0&&x.land<x.p*.00012*365*8&&cash>18000&&aggregate>6e6&&iron>1e6){x.land+=1.2e10;x.disposal+=2.4e6;x.spare--;cash-=18000;aggregate-=6e6;iron-=1e6;repos++;}
   if(x.spare>4&&green<worldload*1.45&&cash>42000&&aggregate>9e6&&iron>5e6&&copper>8e5){x.firm+=20400;x.grid+=23000;x.intertie+=23000;green+=20400;x.spare--;cash-=42000;aggregate-=9e6;iron-=5e6;copper-=8e5;retrofits++;}
   if(x.intertie<load[i]*1.15&&cash>6000&&aggregate>5e5&&iron>3e5&&copper>9e4){x.intertie+=30000;x.grid+=35000;cash-=6000;aggregate-=5e5;iron-=3e5;copper-=9e4;transmission++;}
   // Integrated storage expansion paid from finite capital and materials; no instant recharge.
   if(x.storage<load[i]*8&&cash>10000&&aggregate>4e5&&iron>5e5&&copper>1e5){x.storage+=load[i]*.75;x.grid=max(x.grid,load[i]*1.45);cash-=10000;aggregate-=4e5;iron-=5e5;copper-=1e5;batteries++;}
   // Periodic infrastructure replacements incur finite material inputs; simplified amortization.
   double a=x.p*.0008,fe=x.p*.00006,cu=x.p*.000003;double fraction=min({1.0,aggregate/max(1.,a),iron/max(1.,fe),copper/max(1.,cu)});
   aggregate-=a*fraction;iron-=fe*fraction;copper-=cu*fraction;if(fraction<.999)x.wear=max(.65,x.wear-.06);
  }}
  double pop=0,fg=0,wg=0,pg=0,wp=0,land=0;
  for(auto&x:r){double service=min({x.food_ratio,x.water_ratio,x.power});double disease=.01+(1-service)*.15;double births=x.p*.000026*(.5+.5*x.food_ratio);double deaths=x.p*(.000022+disease*.00028+(1-x.food_ratio)*.00050+(1-x.water_ratio)*.00080);
   x.p=max(0.,min(x.housing,x.p+births-deaths));double pressure=clamp((x.backlog+x.tailings+x.solid+x.organic_stock+x.e_stock)/max(1.,x.p*.00134*30),0.,1.);x.waste=pressure;
   cash+=x.p*(17*service-2.5)/1e6;pop+=x.p;fg+=x.p*x.food_ratio;wg+=x.p*x.water_ratio;pg+=x.p*x.power;wp+=x.p*pressure;land+=x.land;
  }
  fg/=max(1.,pop);wg/=max(1.,pop);pg/=max(1.,pop);wp/=max(1.,pop);min_pop=min(min_pop,pop);peak=max(peak,pop);min_food=min(min_food,fg);min_water=min(min_water,wg);min_power=min(min_power,pg);max_waste=max(max_waste,wp);
  bool ok=pop>=target&&min({fg,wg,pg})>=.999;if(ok)legacy++;else{legacy=0;fail_days++;}bestlegacy=max(bestlegacy,legacy);
  if(ok&&wp<.10)streak++;else streak=0;best=max(best,streak);
  if(day%365==0||day==years*365)out<<double(day)/365<<','<<day<<','<<pop<<','<<fg<<','<<wg<<','<<pg<<','<<wp<<','<<uranium<<','<<cash<<','<<land<<','<<legacy<<','<<streak<<','<<hazards<<','<<repos<<','<<retrofits<<','<<transmission<<','<<batteries<<','<<aggregate<<','<<iron<<','<<copper<<'\n';
 }
 cout<<setprecision(12)<<"days="<<years*365<<" min_population="<<min_pop<<" peak="<<peak<<" min_food="<<min_food<<" min_water="<<min_water<<" min_power="<<min_power<<" max_waste="<<max_waste<<" best_legacy_days="<<bestlegacy<<" best_extended_days="<<best<<" missed_essential_days="<<fail_days<<" remaining_uranium="<<uranium<<" hazards="<<hazards<<" repositories="<<repos<<" renewable_orders="<<retrofits<<" transmission_orders="<<transmission<<" battery_orders="<<batteries<<'\n';
}
