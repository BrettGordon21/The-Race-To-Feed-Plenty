#!/usr/bin/env python3
"""Optional Matplotlib view of actual sampled engine history. Install matplotlib to rerender."""
from pathlib import Path
import csv,json
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.ticker import PercentFormatter
root=Path(__file__).resolve().parents[1]; d=root/'docs'
m=json.loads((d/'ACTUAL_V012_MANIFEST.json').read_text())
with (d/'ACTUAL_V012_TIMELINE.csv').open() as f:
 rows=list(csv.DictReader(f))
years=[float(x['additional_year']) for x in rows]
pop=[float(x['population'])/1e9 for x in rows]
waste=[float(x['waste_pressure'] or 'nan') for x in rows]
poverty=[float(x['poverty']) for x in rows]
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False})
fig,axs=plt.subplots(2,1,figsize=(11,7),height_ratios=[1.2,1],sharex=True)
fig.patch.set_facecolor('#f5f6f3')
for ax in axs:
 ax.set_facecolor('#ffffff');ax.grid(axis='y',alpha=.2);ax.set_xlim(0,1000)
axs[0].plot(years,pop,color='#27665e',lw=2,label='Actual sampled population')
axs[0].axhline(8,color='#a66d3a',linestyle='--',label='8 billion target')
axs[0].set_ylabel('Residents (billions)')
axs[0].set_ylim(7.8,max(pop)*1.025)
axs[0].legend(loc='upper left',frameon=False)
axs[0].annotate(f'{pop[-1]:.3f}B',xy=(years[-1],pop[-1]),xytext=(-30,12),textcoords='offset points',fontweight='bold',color='#27665e')
axs[1].plot(years,waste,color='#b5783e',lw=1.6,label='Modeled waste pressure')
axs[1].plot(years,poverty,color='#527a96',lw=1.6,label='Modeled poverty')
axs[1].axhline(.10,color='#b5783e',ls='--',alpha=.5,label='Waste threshold (10%)')
axs[1].axhline(.03,color='#527a96',ls='--',alpha=.5,label='Poverty threshold (3%)')
axs[1].yaxis.set_major_formatter(PercentFormatter(1))
axs[1].set_ylim(0,.112);axs[1].set_ylabel('Modeled proportion');axs[1].set_xlabel('Additional simulated years')
axs[1].legend(loc='upper left',ncol=2,frameon=False,fontsize=9)
for ax in axs:
 for seg in m['segments'][1:]:
  ax.axvline((seg['start_day']-m['start'])/365,color='#8c9490',lw=.65,alpha=.45)
 if not m['complete']:
  ax.axvspan(years[-1],1000,color='#e5e7e3',alpha=.65)
fig.suptitle('The Race to Feed the World · v0.12.0 endurance history',fontsize=17,fontweight='bold',x=.10,ha='left',y=.97)
fig.text(.10,.915,f"{m['ticks']:,} actual daily ticks · {m['ticks']/365:.2f} / 1,000 years · final day {m['end']:,}",fontsize=11,color='#4b5752')
fig.text(.10,.02,'Quarterly samples and matched snapshots; no extrapolation. Vertical rules mark revision boundaries. Daily minima are documented in the audit.',fontsize=9,color='#4b5752')
fig.tight_layout(rect=(.06,.05,.98,.89),h_pad=1.3)
fig.savefig(d/'ACTUAL_V012_TIMELINE.png',dpi=160)
plt.close(fig)
