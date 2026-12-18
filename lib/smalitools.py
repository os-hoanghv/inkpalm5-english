"""Smali helpers: translate const-string literals, replace whole methods, deodex/assemble with baksmali/smali."""
import os, re, json, shutil, subprocess, zipfile

LIT = re.compile(r'(const-string(?:/jumbo)? [vp]\d+, )"((?:[^"\\]|\\.)*)"')


def dec(s):
    if '\\' not in s:
        return s
    r = s.encode('latin1', 'backslashreplace').decode('unicode_escape')
    return r.encode('utf-16-le', 'surrogatepass').decode('utf-16-le', 'replace')


def enc(s):
    out = []
    for ch in s:
        o = ord(ch)
        if ch == '"': out.append('\\"')
        elif ch == '\\': out.append('\\\\')
        elif ch == '\n': out.append('\\n')
        elif ch == '\r': out.append('\\r')
        elif ch == '\t': out.append('\\t')
        elif ch == "'": out.append("\\'")
        elif o < 0x20 or o > 0x7e: out.append('\\u%04x' % o)
        else: out.append(ch)
    return ''.join(out)


def smali_files(dirs):
    for d in dirs:
        for dp, dn, fn in os.walk(d):
            for f in fn:
                if f.endswith('.smali'):
                    yield os.path.join(dp, f)


def translate(dirs, mapping):
    """Replace const-string literals whose decoded value is a key of mapping. Returns (count, unused keys)."""
    used, n = set(), 0
    for p in smali_files(dirs):
        t = open(p, encoding='utf-8').read()

        def rep(m):
            nonlocal n
            s = dec(m.group(2))
            if s in mapping:
                used.add(s); n += 1
                return m.group(1) + '"' + enc(mapping[s]) + '"'
            return m.group(0)
        t2 = LIT.sub(rep, t)
        if t2 != t:
            open(p, 'w', encoding='utf-8', newline='\n').write(t2)
    return n, [k for k in mapping if k not in used]


def replace_method(path, header, body):
    t = open(path, encoding='utf-8').read()
    pat = re.compile(r'^' + re.escape(header) + r'\n.*?^\.end method\n', re.M | re.S)
    if len(pat.findall(t)) != 1:
        raise ValueError(f'{os.path.basename(path)}: expected exactly one method "{header}"')
    t = pat.sub(lambda m: header + '\n' + body.strip('\n') + '\n.end method\n', t)
    open(path, 'w', encoding='utf-8', newline='\n').write(t)


def java(env):
    return env['JAVA']


def deodex(env, jar, cwd, odex_rel, boot_dir_rel, out_dir):
    """Deodex every dex of an odexed APK. cwd-relative paths (baksmali splits class path on ':').
    Returns list of smali dirs in dex order and number of instructions baksmali replaced."""
    r = subprocess.run([java(env), '-jar', jar, 'list', 'dex', odex_rel], cwd=cwd,
                       capture_output=True, text=True)
    entries = [l.strip() for l in r.stdout.splitlines() if l.strip()]
    if not entries:
        raise RuntimeError('baksmali list dex: ' + r.stdout + r.stderr)
    dirs, replaced = [], 0
    for i, e in enumerate(entries):
        d = os.path.join(out_dir, f'smali{i + 1}')
        shutil.rmtree(d, ignore_errors=True)
        r = subprocess.run([java(env), '-jar', jar, 'deodex', '-b', 'boot.oat', '-d', boot_dir_rel,
                            odex_rel.replace('\\', '/') + e, '-o', os.path.relpath(d, cwd)], cwd=cwd,
                           capture_output=True, text=True)
        if not os.path.isdir(d):
            raise RuntimeError(f'deodex of {e} failed:\n' + r.stdout[-2000:] + r.stderr[-2000:])
        for p in smali_files([d]):
            replaced += open(p, encoding='utf-8').read().count('Replaced unresolvable odex instruction')
        dirs.append(d)
    leftover = [p for p in smali_files(dirs)
                if re.search(r'^\s+(invoke-virtual-quick|iget[a-z-]*-quick|iput[a-z-]*-quick|execute-inline)',
                             open(p, encoding='utf-8').read(), re.M)]
    if leftover:
        raise RuntimeError('unresolved odex instructions left in ' + leftover[0])
    return dirs, replaced


def assemble(env, jar, smali_dir, out_dex):
    r = subprocess.run([java(env), '-Xmx3g', '-jar', jar, 'a', '-a', '27', smali_dir, '-o', out_dex],
                       capture_output=True, text=True)
    if r.returncode != 0 or not os.path.exists(out_dex):
        raise RuntimeError('smali failed: ' + r.stdout[-3000:] + r.stderr[-3000:])


def build_apk(src, out, dex_files, res_mapping, respool, log=print, manifest_patch=None):
    """Copy src APK without signature/old dex, rewrite string pools with res_mapping, add new dex."""
    CJK = None
    zin = zipfile.ZipFile(src); used = set(); total = 0
    with zipfile.ZipFile(out, 'w') as zout:
        for info in zin.infolist():
            n = info.filename
            if n.startswith('META-INF/') and n.split('/')[-1].upper().endswith(('.SF', '.RSA', '.DSA', '.EC', '.MF')):
                continue
            if re.fullmatch(r'classes\d*\.dex', n):
                continue
            d = zin.read(n)
            if n == 'AndroidManifest.xml' and manifest_patch:
                d = manifest_patch(d)
            if res_mapping:
                if n == 'resources.arsc':
                    d, k = respool.replace_in_file(d, 12, res_mapping, used); total += k
                elif n.endswith('.xml') and n.startswith('res/') and d[:2] == b'\x03\x00':
                    d, k = respool.replace_in_file(d, 8, res_mapping, used); total += k
            zi = zipfile.ZipInfo(n, date_time=info.date_time)
            zi.compress_type = info.compress_type
            zi.external_attr = info.external_attr
            zout.writestr(zi, d)
        for i, p in enumerate(dex_files):
            zi = zipfile.ZipInfo('classes.dex' if i == 0 else f'classes{i + 1}.dex', date_time=(2026, 1, 1, 0, 0, 0))
            zi.compress_type = zipfile.ZIP_DEFLATED
            zout.writestr(zi, open(p, 'rb').read())
    return total, [k for k in (res_mapping or {}) if k not in used]


def set_home_priority(data, new=0):
    """Binary AndroidManifest: set android:priority of the intent-filter that has category HOME."""
    import struct
    PRIORITY = 0x0101001c
    pos = 8; strings = []; resmap = []
    while pos < len(data):
        ctype, hsize, csize = struct.unpack_from('<HHI', data, pos)
        if ctype == 0x0001:
            cnt, _, flags, sstart, _ = struct.unpack_from('<IIIII', data, pos + 8)
            utf8 = flags & 0x100
            for i in range(cnt):
                off = pos + sstart + struct.unpack_from('<I', data, pos + hsize + 4 * i)[0]
                if utf8:
                    n = data[off]; off += 2 if n & 0x80 else 1
                    m = data[off]
                    if m & 0x80: m = ((m & 0x7f) << 8) | data[off + 1]; off += 2
                    else: off += 1
                    strings.append(data[off:off + m].decode('utf-8', 'replace'))
                else:
                    n = struct.unpack_from('<H', data, off)[0]; off += 2
                    if n & 0x8000: n = ((n & 0x7fff) << 16) | struct.unpack_from('<H', data, off)[0]; off += 2
                    strings.append(data[off:off + 2 * n].decode('utf-16-le', 'replace'))
        elif ctype == 0x0180:
            resmap = list(struct.unpack_from('<%dI' % ((csize - hsize) // 4), data, pos + hsize))
        pos += csize
    # second pass: elements
    data = bytearray(data); pos = 8; stack = []; hits = []
    while pos < len(data):
        ctype, hsize, csize = struct.unpack_from('<HHI', data, pos)
        if ctype == 0x0102:
            name = strings[struct.unpack_from('<I', data, pos + 20)[0]]
            astart, asize, acount = struct.unpack_from('<HHH', data, pos + 24)
            prio = None; cats = []
            for i in range(acount):
                a = pos + 16 + astart + i * asize
                aname = struct.unpack_from('<I', data, a + 4)[0]
                rid = resmap[aname] if aname < len(resmap) else 0
                if rid == PRIORITY:
                    prio = a + 16
                raw = struct.unpack_from('<i', data, a + 8)[0]
                if rid == 0x01010003 and raw >= 0:
                    cats.append(strings[raw])
            stack.append([name, prio])
            if name == 'category' and 'android.intent.category.HOME' in cats and len(stack) > 1:
                parent = stack[-2]
                if parent[0] == 'intent-filter':
                    hits.append(parent[1])
        elif ctype == 0x0103:
            stack.pop()
        pos += csize
    hits = [h for h in hits if h is not None]
    if len(hits) != 1:
        raise RuntimeError('manifest: expected exactly one HOME intent-filter with a priority (found %d)' % len(hits))
    old = struct.unpack_from('<i', data, hits[0])[0]
    struct.pack_into('<i', data, hits[0], new)
    return bytes(data), old
