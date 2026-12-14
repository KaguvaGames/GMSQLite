// The browser cases that the autotest can't make itself, with the HTML5 export of the demo in headless Edge:
//   node tools/web/saves_test.mjs <folder with the export> <output folder> [rounds]
// 1. the browser is killed while the game writes; the next start must find whole commits, and everything that was "stored"
// 2. the autotest in a frame of another site, as portals show games
// 3. the autotest in a frame that may not store anything: databases work, sqlite_get_storage() says MemoryOnly
import { spawn, spawnSync } from "node:child_process";
import fs from "node:fs";
import http from "node:http";
import path from "node:path";

const [site, out, rounds = "5"] = process.argv.slice(2);
fs.mkdirSync(out, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const types = { ".html": "text/html", ".js": "text/javascript", ".wasm": "application/wasm", ".json": "application/json", ".png": "image/png" };
const server = http.createServer((q, a) => {
  const u = new URL(q.url, "http://x"), name = decodeURIComponent(u.pathname);
  if (name === "/frame") {
    a.writeHead(200, { "Content-Type": "text/html" });
    return a.end(`<body style="margin:0"><iframe width=1270 height=710 ${u.searchParams.get("sandbox") ? 'sandbox="allow-scripts"' : ""} src="http://127.0.0.1:${server.address().port}/index.html?autotest=1"></iframe>`);
  }
  const file = path.join(site, name === "/" ? "index.html" : name);
  if (!path.resolve(file).startsWith(path.resolve(site)) || !fs.existsSync(file)) { a.writeHead(404); return a.end(); }
  // a frame without an origin of its own needs the permission for everything it loads
  a.writeHead(200, { "Content-Type": types[path.extname(file)] || "application/octet-stream", "Cache-Control": "no-store", "Access-Control-Allow-Origin": "*" });
  a.end(fs.readFileSync(file));
});
await new Promise((r) => server.listen(0, "127.0.0.1", r));
const port = server.address().port;
// "localhost" is another site than "127.0.0.1"; it must reach this server whatever it stands for
const second = http.createServer((q, a) => server.emit("request", q, a));
await new Promise((r) => second.listen(0, "localhost", r));

let edge;
const kill = () => { if (edge) spawnSync("taskkill", ["/PID", String(edge.pid), "/T", "/F"], { stdio: "ignore" }); edge = undefined; };
process.on("exit", kill);

/// Opens url; gives the console lines, from frames too
async function open(url, profile, before) {
  let target;
  for (let start = 0; start < 5 && !target; start++) { // now and then Edge ends at once with a new profile
    kill();
    fs.rmSync(path.join(profile, "DevToolsActivePort"), { force: true });
    edge = spawn("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe", ["--headless=new", "--remote-debugging-port=0", `--user-data-dir=${profile}`, "--no-first-run",
      "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--mute-audio", "--window-size=1280,720", "about:blank"], { stdio: "ignore" });
    for (let i = 0; i < 200 && !target; i++) {
      await sleep(200);
      try { const p = fs.readFileSync(path.join(profile, "DevToolsActivePort"), "utf8").split("\n")[0]; target = (await (await fetch(`http://127.0.0.1:${p}/json`)).json()).find((t) => t.type === "page" && t.url === "about:blank"); } catch {}
    }
  }
  if (!target) throw new Error("Edge did not start");
  const ws = new WebSocket(target.webSocketDebuggerUrl), lines = [];
  await new Promise((r) => ws.addEventListener("open", r));
  let id = 0;
  const send = (method, params = {}, sessionId) => ws.send(JSON.stringify({ id: ++id, method, params, sessionId }));
  const start = (s) => { send("Runtime.enable", {}, s); send("Target.setAutoAttach", { autoAttach: true, waitForDebuggerOnStart: true, flatten: true }, s); send("Runtime.runIfWaitingForDebugger", {}, s); };
  ws.addEventListener("message", (m) => {
    const d = JSON.parse(m.data);
    if (d.method === "Target.attachedToTarget") start(d.params.sessionId);
    if (d.method === "Runtime.consoleAPICalled") lines.push(d.params.args.map((a) => a.value ?? a.description ?? "").join(" "));
    if (d.method === "Runtime.exceptionThrown") lines.push("[exception] " + (d.params.exceptionDetails.exception?.description || d.params.exceptionDetails.text));
  });
  start();
  send("Page.enable");
  if (before) send("Page.addScriptToEvaluateOnNewDocument", { source: before });
  send("Page.navigate", { url });
  return lines;
}
async function until(lines, text, ms) {
  for (let i = 0; i < ms / 100; i++) { const l = lines.find((x) => x.includes(text)); if (l) return l; await sleep(100); }
}

let failed = 0;
const tell = (good, text) => { if (!good) failed++; console.log((good ? "ok      " : "FAILED  ") + text); };

const profile = path.join(out, "profile_kill");
fs.rmSync(profile, { recursive: true, force: true });
for (let i = 0; i < Number(rounds); i++) {
  const w = await open(`http://127.0.0.1:${port}/index.html?kill=write`, profile);
  const first = await until(w, "SQ: stored", 120000);
  await sleep(1500 + Math.random() * 2500);
  kill();
  const stored = w.filter((l) => /SQ: stored \d+ 0/.test(l)).map((l) => Number(l.match(/stored (\d+)/)[1])).pop() ?? 0;
  await sleep(1500);
  const c = await open(`http://127.0.0.1:${port}/index.html?kill=check`, profile);
  const line = await until(c, "kill check:", 120000), has = Number(line?.match(/has (-?\d+)/)?.[1] ?? -1);
  tell(first && line?.includes("RESULT=PASS") && has >= stored, `killed browser ${i + 1}: told "stored" for ${stored}. ${line}`);
  for (const l of c) if (/GMSQLite: |exception/.test(l)) console.log("          " + l.slice(0, 300));
  kill();
  await sleep(1500);
}
// Storage that fails at first, or is slow: the save must still be found
const wrap = (body) => `{ const real = IDBFactory.prototype.open; let calls = 0; IDBFactory.prototype.open = function (...a) { calls++; ${body} return real.apply(this, a); }; }`;
const later = "const q = {}; const go = () => { const r = real.apply(this, a); for (const n of ['result', 'error']) Object.defineProperty(q, n, { get: () => r[n] }); for (const n of ['onupgradeneeded', 'onsuccess', 'onerror']) r[n] = (e) => q[n] && q[n](e); };";
for (const [name, body] of [
  ["storage that throws twice", "if (calls < 3) throw new DOMException('not now', 'UnknownError');"],
  ["storage that answers twice with an error", "if (calls < 3) { const q = { error: new DOMException('not now', 'UnknownError') }; setTimeout(() => q.onerror({ preventDefault() {} }), 50); return q; }"],
  ["storage that needs 15 seconds", later + " setTimeout(go, 15000); return q;"]]) {
  const c = await open(`http://127.0.0.1:${port}/index.html?kill=check`, profile, wrap(body));
  const line = await until(c, "kill check:", 120000);
  tell(line?.includes("RESULT=PASS"), `${name}: ${line}`);
  for (const l of c) if (/GMSQLite: |exception/.test(l)) console.log("          " + l.slice(0, 300));
  kill();
  await sleep(1500);
}
for (const [name, query] of [["frame of another site", ""], ["frame without storage", "?sandbox=1"]]) {
  const p = path.join(out, "profile_" + (query ? "sandbox" : "frame"));
  const l = await open(`http://localhost:${second.address().port}/frame${query}`, p);
  const line = await until(l, "passed, ", 300000);
  const storage = l.find((x) => x.includes("SQ: storage"));
  tell(line?.includes("RESULT=PASS") && storage?.includes(query ? "storage 3" : "storage 2"), `${name}: ${storage} ${line}`);
  fs.writeFileSync(path.join(out, (query ? "sandbox" : "frame") + ".txt"), l.join("\n"));
  kill();
  await sleep(1500);
}
for (const d of ["kill", "frame", "sandbox"]) try { fs.rmSync(path.join(out, "profile_" + d), { recursive: true, force: true, maxRetries: 5, retryDelay: 300 }); } catch {}
console.log(failed ? `RESULT=FAIL (${failed})` : "RESULT=PASS");
process.exit(failed ? 1 : 0);
