"""Writes third_party/gmsqlite_names.h: every public name of SQLite gets a prefix. Run it after an update of third_party/sqlite.

iOS links all extensions and SDKs into one program. Another one there may have a SQLite of its own, built with other options."""
import pathlib, re

T = pathlib.Path(__file__).resolve().parents[1] / 'source/GMSQLite_gml/extensions/GMSQLite/source/third_party'
code = (T / 'sqlite/sqlite3.c').read_text(encoding='utf-8', errors='replace')
names = set()
for m in re.finditer(r'^SQLITE_API\b([^;{]*?)[;{]', code, re.M | re.S):
    text = re.sub(r'/\*.*?\*/', '', m.group(1), flags=re.S)
    n = re.search(r'\b(sqlite3\w*)\s*(?:\(|\[|=|$)', text.strip())
    if n:
        names.add(n.group(1))
names |= {'sqlite3_version'}
lines = [f'#define {n} gmsqlite_{n}' for n in sorted(names)]
(T / 'gmsqlite_names.h').write_text('/* Made by tools/make_sqlite_names.py */\n#pragma once\n' + '\n'.join(lines) + '\n', encoding='utf-8', newline='\n')
print(len(names), 'names')
