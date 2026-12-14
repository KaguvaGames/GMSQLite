/* GMSQLite for HTML5: the C++ of the native platforms compiled to WebAssembly, plus this glue.
 * Made by tools/web/make_web.py: edit tools/web/bridge.js or the C++ sources, not GMSQLite.js.
 *
 * GameMaker's functions pass numbers, strings, and ArrayBuffers (buffer_get_address). Numbers go straight in. Arguments
 * packed by extgen are copied into WebAssembly's memory, results out of it. For the game's own buffers the C++ says which
 * bytes it reads and writes (gmsq_reading, gmsq_written).
 *
 * The databases are in WebAssembly's memory. `store` keeps a copy in IndexedDB, `remote` runs long queries in a Web Worker.
 * docs/HTML5.md explains both.
 *
 * Contains SQLite 3.55.0, https://sqlite.org, which is in the public domain.
 */
var GMSQLite_wasm = (function () {
    'use strict';
    var RET = 1024; // bytes copied back for a returned struct: more than the largest one
    var E = null, u8 = null, dv = null, error = '';
    var events = 0, eventsSize = 0;
    var args = 0, argsSize = 0, ret = 0, texts = [];
    var compiled = null, postponed = []; // calls that came before WebAssembly was ready
    var pool = [], queued = 0; // [address, capacity, ArrayBuffer, size] for each buffer of the coming call
    var enc = new TextEncoder(), dec = new TextDecoder('utf-8');

    function mem() {
        if (u8 === null || u8.buffer !== E.memory.buffer) { u8 = new Uint8Array(E.memory.buffer); dv = new DataView(E.memory.buffer); }
        return u8;
    }
    // Part of a queued buffer, inside its limits. size -1 = to the end
    function part(p, from, size) {
        for (var i = 0; i < queued; i++) if (pool[i][0] === p) {
            var n = pool[i][3];
            from = from > 0 ? Math.min(from, n) : 0;
            size = size >= 0 ? Math.min(size, n - from) : n - from;
            return size > 0 ? { ab: pool[i][2], from: from, size: size } : null;
        }
        return null;
    }
    // Memory of a large buffer isn't kept for the small ones that follow
    function wasteful(has, needs) { return has > 1048576 && needs < has / 4; }
    function string(p) {
        var m = mem(), e = p;
        while (m[e] !== 0) e++;
        return e === p ? '' : dec.decode(m.subarray(p, e));
    }
    // What the module needs from JavaScript
    function runtime(memory, hooks) {
        var dec = new TextDecoder('utf-8');
        function clock() { return typeof performance !== 'undefined' ? performance.now() : Date.now(); }
        var known = {
            emscripten_get_now: clock,
            clock_time_get: function (id, precision, out) { new DataView(memory()).setBigUint64(out, BigInt(Math.round((id === 0 ? Date.now() : clock()) * 1e6)), true); return 0; },
            random_get: function (p, n) { for (var i = 0; i < n; i += 65536) crypto.getRandomValues(new Uint8Array(memory(), p + i, Math.min(65536, n - i))); return 0; },
            gmsq_zone: function (s) { return -60 * new Date(s * 1000).getTimezoneOffset(); },
            fd_write: function (fd, iov, n, out) {
                var m = memory(), dv = new DataView(m), s = '', total = 0;
                for (var i = 0; i < n; i++) { var p = dv.getUint32(iov + i * 8, true), l = dv.getUint32(iov + i * 8 + 4, true); s += dec.decode(new Uint8Array(m, p, l)); total += l; }
                dv.setUint32(out, total, true); if (s.trim() !== '') console.log('GMSQLite: ' + s); return 0;
            },
            proc_exit: function (c) { throw new Error('GMSQLite: the WebAssembly module stopped with code ' + c); }
        };
        for (var k in hooks) known[k] = hooks[k];
        // Everything else the C library names (files, environment...) is never used: 52 is "not supported"
        return function (module) {
            var o = {};
            WebAssembly.Module.imports(module).forEach(function (i) {
                if (!o[i.module]) o[i.module] = {};
                if (i.kind === 'function') o[i.module][i.name] = known[i.name] || function () { return 52; };
            });
            return o;
        };
    }
    var imports = runtime(function () { return E.memory.buffer; }, {
        gmsq_reading: function (p, from, size) { var r = part(p, from, size); if (r) mem().set(new Uint8Array(r.ab, r.from, r.size), p + r.from); },
        gmsq_written: function (p, from, size) { var r = part(p, from, size); if (r) new Uint8Array(r.ab, r.from, r.size).set(mem().subarray(p + r.from, p + r.from + r.size)); },
        gmsq_later: function (ms) {
            if (ms > 0) setTimeout(pump, ms);
            else if (channel) channel.port2.postMessage(0);
            else setTimeout(pump, 0);
        },
        gmsq_store_changed: function (file) { store.changed(file); },
        gmsq_store_start: function (game) { store.start(string(game)); },
        gmsq_store_delete: function (name) { store.remove(string(name)); },
        gmsq_remote: function (job, file, version, data, size, request, bytes) { return remote.add(job, file + ':' + version, data, size, request, bytes); },
        gmsq_remote_cancel: function (job) { remote.cancel(job); },
        emscripten_notify_memory_growth: function () { u8 = null; }
    });
    function start(instance, module) {
        E = instance.exports; compiled = module;
        if (E._initialize) E._initialize();
        ret = E.malloc(8192);
        while (postponed.length) postponed.shift()();
    }

    // After the code that runs now. MessageChannel also works while the page is in the background, where timers sleep
    var channel = typeof MessageChannel !== 'undefined' ? new MessageChannel() : null;
    function pump() { if (E !== null) E.gmsq_pump(); }
    if (channel) channel.port1.onmessage = pump;

    // --- IndexedDB: 'files' has { size, stamp } for each name, 'parts' the bytes under [name, number] -----------------------
    var store = (function () {
        var db = null, game = null, loaded = null, state = 1, wanted = false, stamps = {}, dirty = {}, planned = false;
        function every(name) { return IDBKeyRange.bound([name], [name, []]); }
        // Nothing here may wait for ever: without an answer the game starts with empty databases that aren't saved
        function open(name) {
            game = name; loaded = null; state = 1; stamps = {};
            var mine = name, timer = null, over = false, tries = 0;
            function refused(why) {
                if (over || mine !== game) return;
                over = true; clearTimeout(timer); state = 3; loaded = [];
                console.warn('GMSQLite: the browser does not store anything here (' + why + '): databases are gone with the page');
                deliver();
            }
            // Right after a crash of the browser the first answer can be an error, or late. Giving up then would show the player an empty save
            function again(why) {
                if (over || mine !== game) return;
                if (++tries > 6 || (why && /^(SecurityError|InvalidStateError|NotAllowedError)$/.test(why.name))) { refused(why); return; }
                setTimeout(attempt, 100 << tries);
            }
            timer = setTimeout(function () { refused('no answer'); }, 30000);
            function attempt() {
                if (over || mine !== game) return;
                var r;
                try { r = indexedDB.open('gmsqlite_' + name, 1); } catch (e) { again(e); return; }
                r.onupgradeneeded = function () { r.result.createObjectStore('files'); r.result.createObjectStore('parts'); };
                r.onerror = function (e) { e.preventDefault(); again(r.error); };
                r.onsuccess = function () {
                    var base = r.result;
                    if (over || mine !== game) { base.close(); return; }
                    base.onversionchange = function () { base.close(); };
                    var files = [], t;
                    try { t = base.transaction(['files', 'parts'], 'readonly'); } catch (e) { base.close(); again(e); return; }
                    t.objectStore('files').openCursor().onsuccess = function () {
                        var c = this.result;
                        if (!c) return;
                        var f = { name: c.key, size: c.value.size, stamp: c.value.stamp, parts: null, keys: null };
                        files.push(f);
                        t.objectStore('parts').getAll(every(f.name)).onsuccess = function () { f.parts = this.result; };
                        t.objectStore('parts').getAllKeys(every(f.name)).onsuccess = function () { f.keys = this.result; };
                        c.continue();
                    };
                    t.onabort = function () { base.close(); again(t.error); };
                    t.oncomplete = function () {
                        if (over || mine !== game) { base.close(); return; }
                        over = true; clearTimeout(timer); db = base; state = 2; loaded = files;
                        deliver();
                    };
                };
            }
            setTimeout(attempt, 0); // an error must not call back before this returns
        }
        // Both sides are there: the C++ has asked and the browser has answered
        function deliver() {
            if (!wanted || loaded === null || E === null) return;
            var files = loaded; loaded = null; wanted = false;
            files.forEach(function (f) {
                stamps[f.name] = f.stamp;
                var n = enc.encode(f.name), p = E.malloc(n.length + 1);
                mem().set(n, p); mem()[p + n.length] = 0;
                var at = E.gmsq_file_new(p, f.size);
                E.free(p);
                if (at) f.parts.forEach(function (b, i) {
                    var from = f.keys[i][1] * 16384;
                    if (from < f.size) mem().set(new Uint8Array(b, 0, Math.min(b.byteLength, f.size - from)), at + from);
                });
                else console.error('GMSQLite: not enough memory for ' + f.name);
            });
            E.gmsq_store_ready(state);
        }
        // One transaction for each file: the browser keeps all of it or nothing
        function save(id) {
            var p = E.gmsq_file_take(id);
            if (p === 0) return;
            mem();
            var name = string(dv.getUint32(p, true)), data = dv.getUint32(p + 4, true), size = dv.getUint32(p + 8, true), unit = dv.getUint32(p + 12, true);
            var strict = dv.getUint32(p + 16, true) !== 0, n = dv.getUint32(p + 20, true), before = stamps[name] || 0, stamp = Math.random() + 1, code = 0, t;
            function end() {
                if (code !== 0 && stamps[name] === stamp) stamps[name] = before;
                E.gmsq_file_done(id, code);
            }
            function why(e) { return e && e.name === 'QuotaExceededError' ? -13 : -10; }
            try {
                t = db.transaction(['files', 'parts'], 'readwrite', { durability: strict ? 'strict' : 'relaxed' });
                var parts = [];
                for (var i = 0; i < n; i++) {
                    var k = dv.getUint32(p + 24 + i * 4, true), from = k * unit;
                    if (from < size) parts.push([k, E.memory.buffer.slice(data + from, data + Math.min(from + unit, size))]);
                }
                stamps[name] = stamp;
                t.objectStore('files').get(name).onsuccess = function () {
                    // Another tab saved meanwhile: mixing both would damage the file
                    if ((this.result ? this.result.stamp : 0) !== before) { code = -108; t.abort(); return; }
                    var s = t.objectStore('parts');
                    parts.forEach(function (x) { s.put(x[1], [name, x[0]]); });
                    s.delete(IDBKeyRange.bound([name, Math.ceil(size / unit)], [name, []]));
                    t.objectStore('files').put({ size: size, stamp: stamp }, name);
                };
                t.oncomplete = end;
                t.onabort = function () { if (code === 0) code = why(t.error); end(); };
            } catch (e) { code = why(e); console.error('GMSQLite: ' + e); setTimeout(end, 0); }
        }
        function flush() {
            planned = false;
            if (state !== 2 || E === null) return;
            var ids = Object.keys(dirty); dirty = {};
            ids.forEach(function (id) { save(Number(id)); });
        }
        var wake = typeof MessageChannel !== 'undefined' ? new MessageChannel() : null;
        if (wake) wake.port1.onmessage = flush;
        if (typeof window !== 'undefined') {
            window.addEventListener('pagehide', flush);
            document.addEventListener('visibilitychange', function () { if (document.hidden) flush(); });
        }
        return {
            open: open,
            start: function (name) { wanted = true; if (name !== game) { if (db) { db.close(); db = null; } open(name); } deliver(); },
            changed: function (id) {
                if (state !== 2) return;
                dirty[id] = true;
                if (planned) return;
                planned = true; // all commits of one step of the game together
                if (wake) wake.port2.postMessage(0); else setTimeout(flush, 0);
            },
            remove: function (name) {
                if (state !== 2) return;
                stamps[name] = 0;
                try {
                    var t = db.transaction(['files', 'parts'], 'readwrite');
                    t.objectStore('files').delete(name); t.objectStore('parts').delete(every(name));
                } catch (e) { console.error('GMSQLite: ' + e); }
            }
        };
    })();

    // --- a Web Worker with a WebAssembly of its own, which gets copies of databases and only reads them ---------------------
    var remote = (function () {
        var worker = null, broken = typeof Worker === 'undefined', jobs = [], has = '';
        // This runs inside the worker
        function inside(runtime) {
            var E = null;
            self.onmessage = function (e) {
                var m = e.data;
                if (m.module) {
                    E = new WebAssembly.Instance(m.module, runtime(function () { return E.memory.buffer; }, {})(m.module)).exports;
                    if (E._initialize) E._initialize();
                    return;
                }
                function give(b) { var p = E.malloc(b.byteLength || 1); if (p) new Uint8Array(E.memory.buffer).set(new Uint8Array(b), p); return p; }
                var data = m.data ? give(m.data) : 0, request = give(m.request);
                if ((m.data && !data) || !request) { self.postMessage({ job: m.job, answer: null }); return; }
                var r = E.gmsq_worker_run(data, m.data ? m.data.byteLength : 0, m.data ? 1 : 0, request, m.request.byteLength);
                E.free(request);
                var d = new DataView(E.memory.buffer), p = d.getUint32(r, true), answer = E.memory.buffer.slice(p, p + d.getUint32(r + 4, true));
                self.postMessage({ job: m.job, answer: answer }, [answer]);
            };
        }
        function tell(job, answer) {
            var p = 0, n = 0;
            if (answer && (p = E.malloc(answer.byteLength || 1)) !== 0) { n = answer.byteLength; mem().set(new Uint8Array(answer), p); }
            E.gmsq_remote_done(job, p, n);
            if (p) E.free(p);
        }
        // The worker is gone: what it had to do is done here
        function drop() {
            if (worker) worker.terminate();
            worker = null; has = '';
            var left = jobs; jobs = [];
            left.forEach(function (j) { tell(j, null); });
        }
        function make() {
            try {
                var url = URL.createObjectURL(new Blob(['"use strict";(' + inside + ')(' + runtime + ');'], { type: 'text/javascript' }));
                worker = new Worker(url);
                URL.revokeObjectURL(url);
                worker.onmessage = function (e) {
                    var i = jobs.indexOf(e.data.job);
                    if (i < 0) return;
                    jobs.splice(i, 1);
                    tell(e.data.job, e.data.answer);
                };
                worker.onerror = worker.onmessageerror = function (e) { e.preventDefault(); broken = true; drop(); };
                worker.postMessage({ module: compiled });
            } catch (e) { broken = true; worker = null; }
            return worker !== null;
        }
        return {
            add: function (job, version, data, size, request, bytes) {
                if (broken || (worker === null && !make())) return 0;
                var b = E.memory.buffer, copy = null, r = b.slice(request, request + bytes);
                try { if (has !== version) copy = b.slice(data, data + size); } catch (e) { return 0; } // no memory for it
                has = version;
                jobs.push(job);
                worker.postMessage({ job: job, data: copy, request: r }, copy ? [copy, r] : [r]);
                return 1;
            },
            cancel: function (job) {
                var i = jobs.indexOf(job);
                if (i < 0) return;
                jobs.splice(i, 1);
                // Only the first one runs. A call of WebAssembly can't be interrupted, but a worker can be ended
                if (i === 0) setTimeout(drop, 0); // not inside the C++ that asks for it
            }
        };
    })();
    function bytes(b64) {
        var s = atob(b64), b = new Uint8Array(s.length);
        for (var i = 0; i < s.length; i++) b[i] = s.charCodeAt(i);
        return b;
    }
    // Raw deflate (RFC 1951). The browser's own DecompressionStream can't be waited for, and the game starts right away
    function inflate(src, size) {
        var out = new Uint8Array(size), o = 0, i = 0, hold = 0, have = 0;
        function bits(n) {
            while (have < n) { hold |= src[i++] << have; have += 8; }
            var v = hold & ((1 << n) - 1);
            hold >>>= n; have -= n;
            return v;
        }
        function tree(lengths) {
            var count = new Uint16Array(16), next = new Uint16Array(16), symbols = new Uint16Array(lengths.length), k;
            for (k = 0; k < lengths.length; k++) count[lengths[k]]++;
            count[0] = 0;
            for (k = 1; k < 16; k++) next[k] = next[k - 1] + count[k - 1];
            for (k = 0; k < lengths.length; k++) if (lengths[k]) symbols[next[lengths[k]]++] = k;
            return { count: count, symbols: symbols };
        }
        function symbol(t) {
            var code = 0, first = 0, index = 0;
            for (var n = 1; n < 16; n++) {
                if (have === 0) { hold = src[i++]; have = 8; }
                code |= hold & 1; hold >>>= 1; have--;
                var c = t.count[n];
                if (code - c < first) return t.symbols[index + code - first];
                index += c; first = (first + c) << 1; code <<= 1;
            }
            throw new Error('damaged data');
        }
        var lenBase = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258];
        var lenBits = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0];
        var order = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15];
        var last, type, lit, dist, k;
        do {
            last = bits(1); type = bits(2);
            if (type === 0) {
                hold = have = 0;
                var n = src[i] | src[i + 1] << 8; i += 4;
                out.set(src.subarray(i, i + n), o); o += n; i += n;
                continue;
            }
            if (type === 1) {
                var f = new Uint8Array(288);
                f.fill(8, 0, 144); f.fill(9, 144, 256); f.fill(7, 256, 280); f.fill(8, 280, 288);
                lit = tree(f); dist = tree(new Uint8Array(30).fill(5));
            } else {
                var nl = bits(5) + 257, nd = bits(5) + 1, nc = bits(4) + 4, cl = new Uint8Array(19), all = new Uint8Array(nl + nd);
                for (k = 0; k < nc; k++) cl[order[k]] = bits(3);
                var ct = tree(cl);
                for (k = 0; k < nl + nd;) {
                    var s = symbol(ct);
                    if (s < 16) all[k++] = s;
                    else { var v = s === 16 ? all[k - 1] : 0, r = s === 16 ? 3 + bits(2) : s === 17 ? 3 + bits(3) : 11 + bits(7); while (r--) all[k++] = v; }
                }
                lit = tree(all.subarray(0, nl)); dist = tree(all.subarray(nl));
            }
            for (;;) {
                var y = symbol(lit);
                if (y < 256) { out[o++] = y; continue; }
                if (y === 256) break;
                var len = lenBase[y - 257] + bits(lenBits[y - 257]), d = symbol(dist);
                var eb = d < 4 ? 0 : (d >> 1) - 1, back = d < 4 ? d + 1 : ((2 + (d & 1)) << eb) + 1 + bits(eb);
                while (len--) { out[o] = out[o - back]; o++; }
            }
        } while (!last);
        if (o !== size) throw new Error('damaged data');
        return out;
    }
    function failed(e) { error = String(e); console.error('GMSQLite: WebAssembly did not start (' + error + '). It needs a browser of 2023 or later.'); }
    function load(b64, size) {
        if (typeof WebAssembly === 'undefined') { failed('no WebAssembly'); return; }
        var code;
        try { code = inflate(bytes(b64), size); } catch (e) { failed(e); return; }
        try {
            var m = new WebAssembly.Module(code);
            start(new WebAssembly.Instance(m, imports(m)), m);
        } catch (e) {
            // Some browsers refuse to compile on the main thread: sqlite_is_ready() turns true a moment later
            WebAssembly.compile(code).then(function (m) { return WebAssembly.instantiate(m, imports(m)).then(function (i) { start(i, m); }); }).catch(failed);
        }
    }

    return {
        load: load,
        // The folder of the game's script says its name before GML does: reading can begin while the rest of the game loads
        early: function () {
            try {
                var all = document.getElementsByTagName('script');
                for (var i = 0; i < all.length; i++) {
                    var m = /html5game\/([^\/?]+)\.js(\?|$)/.exec(all[i].getAttribute('src') || '');
                    if (m && !/^(tph_|uph_)/.test(m[1])) { store.open(decodeURIComponent(m[1])); return; }
                }
            } catch (e) { }
        },
        postpone: function (f) { postponed.push(f); return 0; },
        // GameMaker's numbers; an instance id or another reference is an object here: { type, value }
        num: function (v) { return typeof v === 'number' ? v : v !== null && typeof v === 'object' && typeof v.value === 'number' ? v.value : Number(v); },
        ready: function () { return E !== null; },
        exports: function () { return E; },
        queue: function (ab, size) {
            if (E === null) return 0;
            size = Math.min(size, ab.byteLength);
            var r = pool[queued];
            if (!r) r = pool[queued] = [0, 0, null, 0];
            if (r[1] < size || r[0] === 0 || wasteful(r[1], size)) {
                if (r[0]) E.free(r[0]);
                r[1] = Math.max(size + (size >> 1), 4096);
                r[0] = E.malloc(r[1]);
                if (!r[0]) { console.error('GMSQLite: not enough memory for a buffer of ' + size + ' bytes'); r[1] = size = 0; }
            }
            r[2] = ab; r[3] = size;
            queued++;
            E.__EXT_NATIVE__GMSQLite_queue_buffer(r[0], size);
            return 1;
        },
        // f(args, length[, result, length]): a packed call
        packed: function (f, ab, n, rab, rn) {
            if (argsSize < n || args === 0) { if (args) E.free(args); argsSize = Math.max(n * 2, 4096); args = E.malloc(argsSize); }
            mem().set(new Uint8Array(ab, 0, n), args);
            try {
                var v = rab ? f(args, n, ret, rn) : f(args, n);
                if (rab) this.result(rab, rn);
                return v;
            } finally {
                while (queued > 0) pool[--queued][2] = null;
            }
        },
        // the callbacks that wait: n bytes, or less than 0 when they need a larger buffer
        events: function (ab, size) {
            if (E === null) return 0;
            if (size > eventsSize) { if (events) E.free(events); eventsSize = size; events = E.malloc(size); }
            var n = E.__EXT_NATIVE__GMSQLite_invocation_handler(events, size);
            if (n > 0) new Uint8Array(ab, 0, n).set(mem().subarray(events, events + n));
            return n;
        },
        ret: function () { return ret; },
        result: function (ab, n) { n = Math.min(n, RET, ab.byteLength); new Uint8Array(ab, 0, n).set(mem().subarray(ret, ret + n)); },
        string: string,
        // k: which argument it is. Each has memory of its own, so one call can take several texts
        text: function (s, k) {
            var x = texts[k] || (texts[k] = { p: 0, size: 0, last: null });
            if (x.last !== null && x.last === s) return x.p; // loops give the same SQL again and again
            var b = enc.encode(s === undefined || s === null ? '' : String(s));
            if (x.size <= b.length || wasteful(x.size, b.length)) {
                if (x.p) E.free(x.p);
                x.size = b.length + 256; x.p = E.malloc(x.size); x.last = null;
                if (!x.p) { console.error('GMSQLite: not enough memory for a text of ' + b.length + ' bytes'); x.size = 0; return this.text('', k); }
            }
            var m = mem(); m.set(b, x.p); m[x.p + b.length] = 0;
            x.last = typeof s === 'string' && s.length < 1024 ? s : null;
            return x.p;
        }
    };
})();
GMSQLite_wasm.early();
