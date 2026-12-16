"""gen_tips.py: the options menu's tooltip panel, from the series' own tools (rsq_ubqseries/tools/rsmenu).
Writes pk3/zscript/rsqbw/rsmenu.zs (rsmenu_template.zs stamped with the prefix RSQBW, as gen_rsmenu.sh stamps it) and
pk3/language.rstips (rstips.py: one entry per "// tip:" comment in pk3/MENUDEF.rsqbw). Fails if a row has no tip.
Needs the RSQ_UBQSeries repo beside this one, or RSQ_UBQ=<its folder>.  usage: python3 tools/gen_tips.py"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); PK3 = os.path.normpath(os.path.join(HERE, '..', 'pk3'))
HUB = os.environ.get('RSQ_UBQ') or os.path.normpath(os.path.join(HERE, '..', '..', 'rsq_ubqseries'))
RSM = os.path.join(HUB, 'tools', 'rsmenu'); sys.path.insert(0, RSM)
import menutool, rstips
open(os.path.join(PK3, 'zscript', 'rsqbw', 'rsmenu.zs'), 'w').write(open(os.path.join(RSM, 'rsmenu_template.zs')).read().replace('@P@', 'RSQBW'))
missing = rstips.build(PK3, menutool)[4]
if missing: raise SystemExit('rows without a "// tip:" line: ' + ', '.join(missing))
rstips.run(PK3, menutool)
