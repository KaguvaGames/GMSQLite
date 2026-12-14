// Speed of a GMSQLite.wasm in Node: node tests/web_speed.mjs <file.wasm> ...  (how the compiler's -Oz, -Os and -O2 were chosen)
import fs from 'fs';
for (const file of process.argv.slice(2)) {
  const m = new WebAssembly.Module(fs.readFileSync(file)); let E;
  const known = { random_get: (p, n) => { crypto.getRandomValues(new Uint8Array(E.memory.buffer, p, n)); return 0; }, gmsq_zone: () => 0,
    clock_time_get: (i, x, o) => { new DataView(E.memory.buffer).setBigUint64(o, BigInt(Math.round(performance.now() * 1e6)), true); return 0; } };
  const im = {}; for (const i of WebAssembly.Module.imports(m)) (im[i.module] ||= {})[i.name] = known[i.name] || (() => 0);
  E = new WebAssembly.Instance(m, im).exports; E._initialize?.();
  const text = s => { const b = new TextEncoder().encode(s + '\0'), p = E.malloc(b.length); new Uint8Array(E.memory.buffer).set(b, p); return p; };
  E.__EXT_NATIVE____sqlite_set_folders(text(''), text(''), text('speed')); E.gmsq_store_ready(3);
  const db = E.__EXT_NATIVE__sqlite_open_memory();
  const run = s => { const p = text(s), t = performance.now(), r = E.__EXT_NATIVE____sqlite_script(db, p); E.free(p); if (r < 0) throw new Error(s + ' ' + r); return performance.now() - t; };
  run('CREATE TABLE t(a INTEGER PRIMARY KEY, b, c); CREATE VIRTUAL TABLE f USING fts5(x)');
  const n = 'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 100000) ', med = f => [f(), f(), f(), f(), f()].sort((a, b) => a - b)[2].toFixed(0);
  console.log(file.padEnd(26), 'insert', run(n + "INSERT INTO t SELECT i, i * 7 % 1000, 'text ' || i FROM n").toFixed(0), 'index', run('CREATE INDEX x ON t(b)').toFixed(0),
    'scan', med(() => run("SELECT sum(a), max(c) FROM t WHERE c LIKE '%99%'")), 'sort', med(() => run('SELECT * FROM t ORDER BY c LIMIT 10')),
    'fts', run("INSERT INTO f SELECT c || ' sword of fire' FROM t LIMIT 20000").toFixed(0), 'update', run('UPDATE t SET b = b + 1').toFixed(0), 'ms');
}
