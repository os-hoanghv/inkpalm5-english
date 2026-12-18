#!/usr/bin/env python3
"""
inkpalm5-english: English UI, local reading statistics and Chinese bloatware removal for the
Moaan InkPalm 5 (EPD105) e-reader. No root needed: only ADB (USB debugging).

    python inkpalm5.py install    pull the stock apps from the device, patch, sign, install
    python inkpalm5.py build      same, but only write the patched APKs to out/
    python inkpalm5.py revert     undo everything (stock launcher / file manager, apps back)

Nothing from Moaan is shipped with this tool: the stock apps are pulled from YOUR device and patched
locally. Java, apksigner, smali/baksmali, ADB, the public AOSP test key and Simple Keyboard are
downloaded from their official sources on first run (into tools/).

Every patch checks what it replaces; if a firmware differs, the tool stops with a clear message
instead of producing a broken app.
"""
import argparse, base64, hashlib, json, os, platform, re, shutil, stat, struct, subprocess, sys
import tarfile, time, urllib.request, zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.path.join(HERE, 'tools')
WORK = os.path.join(HERE, 'work')
OUT = os.path.join(HERE, 'out')
PATCHES = os.path.join(HERE, 'patches')
sys.path.insert(0, os.path.join(HERE, 'lib'))
import respool, smalitools  # noqa: E402

MODEL = 'EPD105'
LAUNCHER_PKG, FM_PKG = 'com.moan.launcher', 'com.moan.sdmanage'
KEYBOARD_PKG = 'rkr.simplekeyboard.inputmethod'
KEYBOARD_IME = KEYBOARD_PKG + '/.latin.LatinIME'
SOGOU_PKG, SOGOU_IME = 'com.sohu.inputmethod.sogou.oem', 'com.sohu.inputmethod.sogou.oem/.SogouIME'
BLOATWARE = {  # package: name
    'com.duokan.einkreader': 'Duokan',
    'com.zhangyue.read.iReader.eink': 'iReader',
    'com.moan.appstore': 'Moaan Market',
    'cn.wps.moffice_eng.lite': 'WPS Office',
}
WIN = os.name == 'nt'
EXE = '.exe' if WIN else ''


def log(*a):
    print(*a, flush=True)


def die(msg):
    print('\nERROR: ' + msg, flush=True)
    sys.exit(1)


def run(cmd, env=None, check=True, cwd=None):
    r = subprocess.run(cmd, capture_output=True, text=True, env=env, cwd=cwd, encoding='utf-8', errors='replace')
    if check and r.returncode != 0:
        die('command failed: ' + ' '.join(cmd) + '\n' + r.stdout + r.stderr)
    return r.stdout


# ------------------------------------------------------------------------------------------------
# Tools (downloaded on first run)
# ------------------------------------------------------------------------------------------------
def download(url, dst):
    log(f'  downloading {url}')
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    req = urllib.request.Request(url, headers={'User-Agent': 'inkpalm5-english'})
    with urllib.request.urlopen(req, timeout=600) as r, open(dst + '.part', 'wb') as f:
        shutil.copyfileobj(r, f)
    os.replace(dst + '.part', dst)


def find_file(root, name):
    for dp, dn, fn in os.walk(root):
        if name in fn:
            return os.path.join(dp, name)
    return None


def extract(archive, dst):
    if archive.endswith('.zip'):
        with zipfile.ZipFile(archive) as z:
            z.extractall(dst)
    else:
        with tarfile.open(archive) as t:
            t.extractall(dst)
    os.remove(archive)


def os_arch():
    s = platform.system()
    o = {'Windows': 'windows', 'Linux': 'linux', 'Darwin': 'mac'}.get(s)
    m = platform.machine().lower()
    a = 'aarch64' if m in ('arm64', 'aarch64') else 'x64'
    if not o:
        die(f'unsupported OS: {s}')
    return o, a


def ensure_java():
    j = shutil.which('java')
    if j and subprocess.run([j, '-version'], capture_output=True).returncode == 0:
        return j
    jre = os.path.join(TOOLS, 'jre')
    j = find_file(jre, 'java' + EXE)
    if not j:
        o, a = os_arch()
        arc = os.path.join(TOOLS, 'jre.zip' if WIN else 'jre.tar.gz')
        download(f'https://api.adoptium.net/v3/binary/latest/17/ga/{o}/{a}/jre/hotspot/normal/eclipse', arc)
        extract(arc, jre)
        j = find_file(jre, 'java' + EXE)
    if not WIN:
        os.chmod(j, os.stat(j).st_mode | stat.S_IEXEC)
    return j


def ensure_adb():
    p = os.path.join(TOOLS, 'platform-tools', 'adb' + EXE)
    if os.path.exists(p):
        return p
    a = shutil.which('adb')
    if a:
        return a
    o = {'windows': 'windows', 'linux': 'linux', 'mac': 'darwin'}[os_arch()[0]]
    z = os.path.join(TOOLS, 'platform-tools.zip')
    download(f'https://dl.google.com/android/repository/platform-tools-latest-{o}.zip', z)
    extract(z, TOOLS)
    if not WIN:
        os.chmod(p, os.stat(p).st_mode | stat.S_IEXEC)
    return p


def ensure_build_tools():
    t = {}
    os.makedirs(TOOLS, exist_ok=True)
    t['java'] = ensure_java()
    t['env'] = dict(os.environ, JAVA=t['java'])
    signer = os.path.join(TOOLS, 'apksigner.jar')
    if not os.path.exists(signer):
        # apksigner is pure Java: take the jar from the (any-OS) build-tools package
        z = os.path.join(TOOLS, 'build-tools.zip')
        download('https://dl.google.com/android/repository/build-tools_r34-windows.zip', z)
        with zipfile.ZipFile(z) as zf:
            name = next(n for n in zf.namelist() if n.endswith('lib/apksigner.jar'))
            with open(signer, 'wb') as f:
                f.write(zf.read(name))
        os.remove(z)
    t['apksigner'] = signer
    for f in ('baksmali-2.5.2.jar', 'smali-2.5.2.jar'):
        p = os.path.join(TOOLS, f)
        if not os.path.exists(p):
            download('https://bitbucket.org/JesusFreke/smali/downloads/' + f, p)
        t[f.split('-')[0]] = p
    base = 'https://android.googlesource.com/platform/build/+/refs/heads/main/target/product/security/'
    for f in ('platform.pk8', 'platform.x509.pem'):
        p = os.path.join(TOOLS, f)
        if not os.path.exists(p):
            download(base + f + '?format=TEXT', p + '.b64')
            with open(p + '.b64') as fi, open(p, 'wb') as fo:
                fo.write(base64.b64decode(fi.read()))
            os.remove(p + '.b64')
    t['key'], t['cert'] = os.path.join(TOOLS, 'platform.pk8'), os.path.join(TOOLS, 'platform.x509.pem')
    pem = open(t['cert']).read()
    der = base64.b64decode(''.join(l for l in pem.splitlines() if l and not l.startswith('-----')))
    t['cert_sha256'] = hashlib.sha256(der).hexdigest()
    return t


def apksigner(t, *args, check=True):
    return run([t['java'], '-jar', t['apksigner'], *args], env=t['env'], check=check)


def cert_sha256(t, apk):
    out = apksigner(t, 'verify', '--print-certs', apk, check=False)
    m = re.search(r'Signer #1 certificate SHA-256 digest: ([0-9a-f]+)', out)
    return m.group(1) if m else None


def zipalign(src, dst, align=4):
    """Align uncompressed entries to 4 bytes (what zipalign -p 4 does for APKs without native libs)."""
    with zipfile.ZipFile(src) as zin, open(dst, 'wb') as f, zipfile.ZipFile(f, 'w') as zout:
        for info in zin.infolist():
            data = zin.read(info.filename)
            zi = zipfile.ZipInfo(info.filename, date_time=info.date_time)
            zi.compress_type = info.compress_type
            zi.external_attr = info.external_attr
            if info.compress_type == zipfile.ZIP_STORED:
                start = f.tell() + 30 + len(info.filename.encode('utf-8')) + 6
                pad = (align - start % align) % align
                zi.extra = struct.pack('<HHH', 0xD935, 2 + pad, align) + b'\0' * pad
            zout.writestr(zi, data)


def sign(t, unsigned, out):
    aligned = unsigned[:-4] + '-aligned.apk'
    zipalign(unsigned, aligned)
    apksigner(t, 'sign', '--key', t['key'], '--cert', t['cert'], '--min-sdk-version', '24',
              '--v1-signing-enabled', 'true', '--v2-signing-enabled', 'true', '--v3-signing-enabled', 'false',
              '--v1-signer-name', 'PLATFORM', '--out', out, aligned)
    apksigner(t, 'verify', out)
    os.remove(aligned)


# ------------------------------------------------------------------------------------------------
# Device
# ------------------------------------------------------------------------------------------------
ADB = None


def adb(*args, check=True):
    return run([ADB, *args], check=check)


def sh(cmd, check=False):
    return adb('shell', cmd, check=check).strip()


def connect():
    global ADB
    ADB = ensure_adb()
    log('Waiting for the device (connect USB, enable USB debugging, tap "Allow" on the device)...')
    adb('wait-for-device')
    model = sh('getprop ro.product.model')
    fw = sh('getprop ro.project.sw.version') or sh('getprop ro.build.display.id')
    log(f'  device: {model}, firmware: {fw}')
    if model != MODEL:
        die(f'this device is "{model}", not an InkPalm 5 ({MODEL}).')
    return fw


def packages():
    return set(l.split(':', 1)[1].strip() for l in sh('pm list packages').splitlines() if ':' in l)


def is_our_build(apk):
    return any(n.upper().startswith('META-INF/PLATFORM.') for n in zipfile.ZipFile(apk).namelist())


def pull_stock():
    stock = os.path.join(WORK, 'stock')
    shutil.rmtree(stock, ignore_errors=True)
    os.makedirs(stock)
    isa = 'arm64' if sh('ls /system/framework/arm64/boot.oat') == '/system/framework/arm64/boot.oat' else 'arm'
    log(f'  pulling stock apps and framework ({isa})')
    adb('pull', f'/system/framework/{isa}', os.path.join(stock, 'framework'))
    apps = {}
    for name in ('MasLauncher', 'MoanFileManager'):
        if sh(f'ls /system/app/{name}/{name}.apk') != f'/system/app/{name}/{name}.apk':
            log(f'  {name} not found on this firmware, skipped')
            continue
        adb('pull', f'/system/app/{name}', stock)
        apk = os.path.join(stock, name, name + '.apk')
        if is_our_build(apk):
            die(f'/system/app/{name} is already a patched build (a Magisk module that does the same is active).\n'
                '       Disable that module first.')
        odex = os.path.join(stock, name, 'oat', isa, name + '.odex')
        if not os.path.exists(odex):
            die(f'{name}: no {isa} odex found; this firmware layout is not supported.')
        apps[name] = (apk, odex)
    if 'MasLauncher' not in apps:
        die('the stock launcher (MasLauncher) is not on this device.')
    return stock, os.path.join(stock, 'framework'), apps


# ------------------------------------------------------------------------------------------------
# Patching
# ------------------------------------------------------------------------------------------------
def load_map(name):
    return json.load(open(os.path.join(PATCHES, name), encoding='utf-8'))


def patch_reading_stats(smali_dirs):
    """Stock launcher: replace the Moaan-cloud reading card with local reading statistics."""
    home = [d for d in smali_dirs if os.path.exists(os.path.join(d, 'com', 'moan', 'launcher', 'MainActivity.smali'))]
    if len(home) != 1:
        raise RuntimeError('launcher MainActivity not found')
    L = os.path.join(home[0], 'com', 'moan', 'launcher')
    for f in os.listdir(os.path.join(PATCHES, 'readstats')):
        if f.endswith('.smali'):
            shutil.copy(os.path.join(PATCHES, 'readstats', f), L)
    ma = os.path.join(L, 'MainActivity.smali')
    # the card was filled from the Moaan server: compute it locally instead
    smalitools.replace_method(ma, '.method private getMainViewReadTime()V', '''
    .registers 1
    invoke-static {p0}, Lcom/moan/launcher/LocalReadStats;->refresh(Lcom/moan/launcher/MainActivity;)V
    return-void
''')
    src = open(ma, encoding='utf-8').read()
    if 'access$300(Lcom/moan/launcher/MainActivity;Lcom/moan/launcher/response/MainViewReadTimeBean;)V' not in src:
        raise RuntimeError('MainActivity.access$300(bean) (setReadTimeView) not found')
    # refresh every time the home screen is shown (new day, just finished reading...)
    sup = '    invoke-super {p0}, Lcom/moan/launcher/BaseActivity;->onResume()V\n'
    i = src.find('.method protected onResume()V')
    j = src.find(sup, i)
    if i < 0 or j < 0 or j > src.find('.end method', i):
        raise RuntimeError('MainActivity.onResume has an unexpected shape')
    j += len(sup)
    src = src[:j] + '\n    invoke-static {p0}, Lcom/moan/launcher/LocalReadStats;->refresh(Lcom/moan/launcher/MainActivity;)V\n' + src[j:]
    open(ma, 'w', encoding='utf-8', newline='\n').write(src)
    # tapping the card opened a Moaan web page (account needed): show local statistics instead
    m6 = os.path.join(L, 'MainActivity$6.smali')
    smalitools.replace_method(m6, '.method public onTouch(Landroid/view/View;Landroid/view/MotionEvent;)Z', '''
    .registers 5
    invoke-virtual {p2}, Landroid/view/MotionEvent;->getAction()I
    move-result v0
    const/4 v1, 0x1
    if-ne v0, v1, :cond_end
    iget-object v0, p0, Lcom/moan/launcher/MainActivity$6;->this$0:Lcom/moan/launcher/MainActivity;
    invoke-static {v0}, Lcom/moan/launcher/LocalReadStats;->showDialog(Lcom/moan/launcher/MainActivity;)V
    :cond_end
    return v1
''')
    if 'ReadTimeDetailActivity' in open(m6, encoding='utf-8').read():
        raise RuntimeError('MainActivity$6 is not the reading card listener')
    log('    local reading statistics added')


def home_priority_patch(d):
    # The stock launcher declares HOME priority -1, so any installed launcher (priority 0) always wins
    # and it can never be chosen as default. Use 0 so the user's choice counts.
    d, old = smalitools.set_home_priority(d, 0)
    log(f'    HOME priority {old} -> 0')
    return d


def rebuild(t, name, apk, odex, framework, code_map, res_map, extra=None, manifest_patch=None):
    w = os.path.join(WORK, name)
    shutil.rmtree(w, ignore_errors=True)
    os.makedirs(w)
    # baksmali splits its class path on ':', so pass paths relative to WORK (no drive letters)
    dirs, replaced = smalitools.deodex(t['env'], t['baksmali'], WORK, os.path.relpath(odex, WORK),
                                       os.path.relpath(framework, WORK), w)
    log(f'    rebuilt {len(dirs)} dex file(s) from odex'
        + (f' ({replaced} instruction(s) on always-null registers became throw, same behaviour)' if replaced else ''))
    n, unused = smalitools.translate(dirs, load_map(code_map))
    log(f'    translated {n} string(s) in code' + (f'; {len(unused)} not present in this firmware' if unused else ''))
    if extra:
        extra(dirs)
    dex = []
    for i, d in enumerate(dirs):
        out = os.path.join(w, f'classes{i + 1}.dex')
        smalitools.assemble(t['env'], t['smali'], d, out)
        dex.append(out)
    u = os.path.join(WORK, name + '-unsigned.apk')
    n, unused = smalitools.build_apk(apk, u, dex, load_map(res_map), respool, manifest_patch=manifest_patch)
    log(f'    translated {n} resource string(s)' + (f'; {len(unused)} not present' if unused else ''))
    os.makedirs(OUT, exist_ok=True)
    s = os.path.join(OUT, name + '.apk')
    sign(t, u, s)
    return s


def build(t):
    stock, framework, apps = pull_stock()
    log('Checking signatures')
    for name, (apk, _) in apps.items():
        c = cert_sha256(t, apk)
        if c != t['cert_sha256']:
            die(f'{name} is not signed with the public AOSP test key ({c}).\n'
                '       This firmware cannot be patched without root this way.')
    log('  stock apps are signed with the public AOSP test key: OK')
    out = {}
    log('Stock launcher: English + local reading statistics')
    try:
        a, o = apps['MasLauncher']
        out['MasLauncher'] = rebuild(t, 'MasLauncher', a, o, framework, 'mas_code.json', 'mas_res.json',
                                     patch_reading_stats, home_priority_patch)
    except Exception as e:
        die(f'stock launcher: {e}')
    if 'MoanFileManager' in apps:
        log('File Manager: English')
        try:
            a, o = apps['MoanFileManager']
            out['MoanFileManager'] = rebuild(t, 'MoanFileManager', a, o, framework, 'fm_code.json', 'fm_res.json')
        except Exception as e:
            die(f'file manager: {e}')
    return out


def keyboard_apk():
    p = os.path.join(TOOLS, 'SimpleKeyboard.apk')
    if not os.path.exists(p):
        req = urllib.request.Request(f'https://f-droid.org/api/v1/packages/{KEYBOARD_PKG}',
                                     headers={'User-Agent': 'inkpalm5-english'})
        code = json.load(urllib.request.urlopen(req, timeout=60))['suggestedVersionCode']
        download(f'https://f-droid.org/repo/{KEYBOARD_PKG}_{code}.apk', p)
    return p


def install_apk(path, what):
    log(f'  installing {what}')
    out = adb('install', '-r', path, check=False)
    if 'Success' not in out:
        die(f'could not install {what}:\n{out}')


# ------------------------------------------------------------------------------------------------
# Commands
# ------------------------------------------------------------------------------------------------
def finish(a, what):
    # The launcher runs as the system user: Android does not restart it after an update and it cannot be
    # stopped without root, so the new version only loads after a reboot.
    if a.no_reboot:
        log(f'\nDone. Wait 15 seconds, then reboot the device (power menu) to load {what}.')
    else:
        # Android saves package state changes (removed / restored apps) about 10 s later and `adb reboot`
        # does not flush them (a clean shutdown needs a permission ADB does not have): wait first.
        log(f'\nWaiting for Android to save the changes, then rebooting to load {what}...')
        time.sleep(15)
        adb('reboot', check=False)
        log('Done.')


def cmd_build(a):
    connect()
    t = ensure_build_tools()
    out = build(t)
    log('\nDone. Patched APKs:')
    for p in out.values():
        log('  ' + p)


def cmd_install(a):
    connect()
    t = ensure_build_tools()
    out = build(t)

    log('Installing')
    have_kb = False
    if not a.keep_keyboard:
        install_apk(keyboard_apk(), 'Simple Keyboard')
        sh(f'ime enable {KEYBOARD_IME}')
        sh(f'ime set {KEYBOARD_IME}')
        have_kb = KEYBOARD_IME in sh('ime list -s')
    install_apk(out['MasLauncher'], 'stock launcher (English + reading statistics)')
    if 'MoanFileManager' in out:
        install_apk(out['MoanFileManager'], 'File Manager (English)')
        sh(f'pm enable {FM_PKG}')

    if not a.keep_apps:
        log('Removing Chinese apps')
        pk = packages()
        for p, n in BLOATWARE.items():
            if p in pk:
                log(f'  {n}: {sh(f"pm uninstall --user 0 {p}")}')
        if SOGOU_PKG in pk:
            if have_kb:
                log(f'  Sogou keyboard: {sh(f"pm uninstall --user 0 {SOGOU_PKG}")}')
            else:
                log('  Sogou keyboard kept (no other keyboard enabled)')

    if a.set_home:
        log('Making the stock launcher the default home screen')
        sh(f'cmd package set-home-activity {LAUNCHER_PKG}/.MainActivity')
        top = sh("cmd package resolve-activity --brief -a android.intent.action.MAIN "
                 "-c android.intent.category.HOME").splitlines()[-1:]
        if top and not top[0].startswith(LAUNCHER_PKG):
            log(f'  NOTE: Android still prefers {top[0]}. Uninstall that launcher to use the stock one.')
    log('To undo everything later: python inkpalm5.py revert')
    finish(a, 'the patched launcher')


def cmd_revert(a):
    connect()
    log('Reinstalling the removed apps (their old data was deleted when they were removed)')
    for p in [SOGOU_PKG, *BLOATWARE]:
        log(f'  {p}: {sh(f"cmd package install-existing {p}")}')
    if SOGOU_PKG in packages():
        sh(f'ime enable {SOGOU_IME}')
        sh(f'ime set {SOGOU_IME}')
    for p, n in ((LAUNCHER_PKG, 'stock launcher'), (FM_PKG, 'File Manager')):
        if '/data/app/' in sh(f'pm path {p}'):
            log(f'  {n} back to the firmware version: {adb("uninstall", p, check=False).strip()}')
        else:
            log(f'  {n} is already the firmware version')
    log('Simple Keyboard is still installed (remove it in Settings > Apps if you like).')
    finish(a, 'the stock launcher')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest='cmd', required=True)
    i = sub.add_parser('install', help='patch and install (default actions)')
    i.add_argument('--keep-apps', action='store_true', help='do not remove the Chinese apps')
    i.add_argument('--keep-keyboard', action='store_true', help='do not install Simple Keyboard / remove Sogou')
    i.add_argument('--set-home', action='store_true', help='make the stock launcher the default home screen')
    i.add_argument('--no-reboot', action='store_true', help='do not reboot the device at the end')
    sub.add_parser('build', help='only build the patched APKs into out/')
    rv = sub.add_parser('revert', help='undo everything')
    rv.add_argument('--no-reboot', action='store_true', help='do not reboot the device at the end')
    a = ap.parse_args()
    os.makedirs(WORK, exist_ok=True)
    {'install': cmd_install, 'build': cmd_build, 'revert': cmd_revert}[a.cmd](a)


if __name__ == '__main__':
    main()
