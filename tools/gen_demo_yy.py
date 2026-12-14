"""Writes the demo's .yy files and GMSQLite.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMSQLite_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_sq_app')
write(os.path.join(d, 'obj_sq_app.yy'), object_yy('obj_sq_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_sq_demo", "scr_sq_tests", "scr_sq_bench"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_sq_demo', 'rm_sq_demo.yy'), room_yy('rm_sq_demo', ['obj_sq_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMSQLite", "extensions/GMSQLite/GMSQLite.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMSQLite_API", "GMSQLite_Tools"] + SCRIPTS]
res += [("obj_sq_app", "objects/obj_sq_app/obj_sq_app.yy"), ("rm_sq_demo", "rooms/rm_sq_demo/rm_sq_demo.yy")]
write(os.path.join(G, 'GMSQLite.yyp'), project_yy('GMSQLite', res, ['rm_sq_demo'], ['gmsqlite/' + f for f in sorted(os.listdir(os.path.join(G, 'datafiles', 'gmsqlite')))]))
print('ok', len(res), 'resources')
