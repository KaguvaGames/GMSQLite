"""Makes the demo's included database: python tools/make_items_db.py. Its name has capital letters on purpose: Linux builds change them."""
import json, pathlib, random, sqlite3

out = pathlib.Path(__file__).resolve().parents[1] / 'source/GMSQLite_gml/datafiles/gmsqlite/Items.db'
out.parent.mkdir(parents=True, exist_ok=True)
out.unlink(missing_ok=True)
r = random.Random(7)
made = {'weapon': ['sword', 'axe', 'bow', 'dagger', 'spear', 'hammer', 'staff', 'crossbow'], 'armour': ['shield', 'helmet', 'boots', 'gloves', 'cloak', 'chestplate'],
        'potion': ['potion', 'elixir', 'tonic', 'flask'], 'food': ['bread', 'cheese', 'apple', 'stew', 'fish'], 'tool': ['lantern', 'rope', 'pickaxe', 'shovel', 'map', 'key']}
kinds = {'weapon': ['Iron', 'Steel', 'Frost', 'Flame', 'Ancient', 'Silver', 'Elven', 'Cursed', 'Thunder', 'Bone'], 'potion': ['Red', 'Blue', 'Green', 'Golden', 'Bitter', 'Glowing', 'Forest', 'Ghost'],
         'food': ['Fresh', 'Smoked', 'Spicy', 'Salted', 'Sweet', 'Jalapeño'], 'tool': ['Old', 'Sturdy', 'Brass', 'Dwarven', 'Tiny', 'Rusty']}
kinds['armour'] = kinds['weapon']
tails = ['It smells of the sea.', 'A blacksmith in the north made it.', 'Wolves keep away from it.', 'It glows at night.', 'Found under an old bridge.', 'Nobody knows who lost it.', 'It is lighter than it looks.', 'Traders pay well for it.']
deals = {'weapon': 'Deals {} damage.', 'armour': 'Protects from {} damage.', 'potion': 'Heals {} points.', 'food': 'Heals {} points, slowly.', 'tool': 'Can be used {} times.'}
db = sqlite3.connect(out)
db.executescript('''PRAGMA page_size = 4096; PRAGMA journal_mode = DELETE;
CREATE TABLE items(id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE, kind TEXT NOT NULL, price INTEGER NOT NULL, weight REAL NOT NULL, about TEXT NOT NULL, stats TEXT NOT NULL);
CREATE INDEX items_kind ON items(kind, price);
CREATE VIRTUAL TABLE search USING fts5(name, about, content = 'items', content_rowid = 'id', tokenize = 'unicode61 remove_diacritics 2');''')
for kind in made:
    for a in kinds[kind]:
        for b in made[kind]:
            power = r.randint(1, 40)
            db.execute('INSERT INTO items(name, kind, price, weight, about, stats) VALUES(?, ?, ?, ?, ?, ?)',
                       (f'{a} {b}', kind, power * r.randint(3, 9), r.randint(1, 60) / 4, deals[kind].format(power) + ' ' + r.choice(tails), json.dumps({'power': power, 'tags': r.sample(['rare', 'fragile', 'magic', 'heavy', 'old'], 2)})))
db.execute("INSERT INTO search(search) VALUES('rebuild')")
db.execute("INSERT INTO search(search) VALUES('optimize')")
db.execute('PRAGMA user_version = 3')
db.commit()
db.execute('VACUUM')
print(db.execute('SELECT count(*), sum(price) FROM items').fetchone(), db.execute("SELECT count(*) FROM search WHERE search MATCH 'smith OR wolves'").fetchone(), out.stat().st_size, sqlite3.sqlite_version)
db.close()
