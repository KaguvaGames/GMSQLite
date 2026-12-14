"""Makes extensions/GMSQLite/GMSQLite.js: the WebAssembly module (deflated, base64), tools/web/bridge.js and one function per export.

    python tools/web/make_web.py <GMSQLite.wasm>   writes GMSQLite.js (tools/web/build_wasm.sh calls it)
    python tools/web/make_web.py --yy              puts GMSQLite.js and the libraries back into GMSQLite.yy (extgen leaves them out)
"""
import base64, gzip, pathlib, re, sys, zlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
EXT = ROOT / 'source/GMSQLite_gml/extensions/GMSQLite'


def exports():
    text = (EXT / 'source/code_gen/native/GMSQLiteInternal_exports.h').read_text(encoding='utf-8')
    for ret, name, params in re.findall(r'^GMEXPORT (double|char\*) (__EXT_NATIVE__\w+)\((.*?)\);', text, re.M):
        params = [p.strip().rsplit(' ', 1) for p in params.split(',') if p.strip()]
        yield ret, name, [(t, n) for t, n in params]


def function(ret, name, params):
    if name.endswith('_queue_buffer'):
        return f'function {name}(b, n) {{ return GMSQLite_wasm.queue(b, n); }}'
    if name.endswith('_invocation_handler'):
        return f'function {name}(b, n) {{ return GMSQLite_wasm.events(b, n); }}'
    names = [n for _, n in params]
    none = "''" if ret == 'char*' else '0'
    if names[:1] == ['__arg_buffer']:
        sig = 'b, n, r, m' if '__ret_buffer' in names else 'b, n'
        assert ret == 'double'
        if name.endswith('sqlite_on_ready'): # may be called before WebAssembly is there
            return f'function {name}(b, n) {{ if (!GMSQLite_wasm.ready()) {{ var c = b.slice(0, n); return GMSQLite_wasm.postpone(function () {{ {name}(c, n); }}); }} return GMSQLite_wasm.packed(GMSQLite_wasm.exports().{name}, b, n); }}'
        return f'function {name}({sig}) {{ var e = GMSQLite_wasm.exports(); return e === null ? 0 : GMSQLite_wasm.packed(e.{name}, {sig}); }}'
    has_ret = '__ret_buffer' in names
    js, call = [], []
    for i, (t, n) in enumerate(params):
        v = chr(97 + i)
        js.append(v)
        call.append('GMSQLite_wasm.ret()' if n == '__ret_buffer' else f'GMSQLite_wasm.text({v}, {i})' if t == 'char*' else v if n.startswith('__ret') else f'GMSQLite_wasm.num({v})')
    expr = f'GMSQLite_wasm.exports().{name}({", ".join(call)})'
    if ret == 'char*':
        expr = f'GMSQLite_wasm.string({expr})'
    if has_ret:
        body = f'var v = {expr}; GMSQLite_wasm.result({js[-2]}, {js[-1]}); return v;'
    else:
        body = f'return {expr};'
    if name.endswith('set_folders'):
        none = f'GMSQLite_wasm.postpone(function () {{ {name}({", ".join(js)}); }})'
    return f'function {name}({", ".join(js)}) {{ if (!GMSQLite_wasm.ready()) return {none}; {body} }}'


def make(wasm):
    data = pathlib.Path(wasm).read_bytes()
    out = (ROOT / 'tools/web/bridge.js').read_text(encoding='utf-8')
    out += '\n'.join(function(*e) for e in exports())
    packer = zlib.compressobj(9, zlib.DEFLATED, -15)
    packed = packer.compress(data) + packer.flush()
    out += "\n\nGMSQLite_wasm.load('" + base64.b64encode(packed).decode() + f"', {len(data)});\n"
    (EXT / 'GMSQLite.js').write_text(out, encoding='utf-8', newline='\n')
    print(f'GMSQLite.js: {len(out) / 1024:.0f} KB, {len(gzip.compress(out.encode(), 9)) / 1024:.0f} KB gzipped '
          f'(wasm alone {len(data) / 1024:.0f} KB, {len(gzip.compress(data, 9)) / 1024:.0f} KB gzipped)')


def yy():
    """extgen writes GMSQLite.yy without the libraries of each platform"""
    path = EXT / 'GMSQLite.yy'
    text = path.read_text(encoding='utf-8')
    assert '"ProxyFiles": [' in text
    for name, mask in (('libGMSQLite.so', 7), ('libGMSQLite.dylib', 1), ('GMSQLite.dll', 6), ('GMSQLite.js', 5)):
        if f'"{name}"' in text:
            continue
        entry = f'''
        {{
          "$GMProxyFile": "",
          "%Name": "{name}",
          "name": "{name}",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": {mask}
        }},'''
        text = text.replace('"ProxyFiles": [', '"ProxyFiles": [' + entry, 1)
        print(name, 'added to GMSQLite.yy')
    path.write_text(text, encoding='utf-8', newline='\n')


if __name__ == '__main__':
    yy() if sys.argv[1:] == ['--yy'] else make(sys.argv[1])
