"""Looks at the game on a virtual phone, upright and on its side."""
import io, re, subprocess, sys, time, os
from PIL import Image
import xml.etree.ElementTree as ET

out = sys.argv[1]
apk = sys.argv[2]
kind = sys.argv[3]
APP = 'com.braincrown.brain_crown'
os.makedirs(out, exist_ok=True)
log = open(f'{out}/look.log', 'a')

def say(*w):
    print(*w, flush=True); print(*w, file=log, flush=True)

def adb(*a, raw=False, check=False):
    r = subprocess.run(['adb', *a], capture_output=True, timeout=120)
    if check and r.returncode: raise SystemExit(f'{a} {r.stderr}')
    return r.stdout if raw else (r.stdout + r.stderr).decode(errors='replace')

def sh(c): return adb('shell', c)

wrong = []
def must(ok, words):
    say('ok   ' if ok else 'WRONG', words)
    if not ok and words not in wrong: wrong.append(words)

def frames(words):
    """The places of the windows whose title holds these words."""
    found = []
    for part in re.split(r'\n\s*Window #\d+ ', sh('dumpsys window windows'))[1:]:
        title = part.split('\n', 1)[0]
        f = re.search(r'\b[mM]?[fF]rame=\[(-?\d+),(-?\d+)\]\[(-?\d+),(-?\d+)\]', part)
        if words in title and f and 'isOnScreen=true' in part: found.append(tuple(map(int, f.groups())))
    return found

def light(c):
    v = [x / 255 for x in c[:3]]
    v = [x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in v]
    return .2126 * v[0] + .7152 * v[1] + .0722 * v[2]

def middle(colors):
    return tuple(sorted(c[i] for c in colors)[len(colors) // 2] for i in range(3))

def bars(name, img):
    """The page goes on behind the bars, and the signs on them can be read."""
    w, h = img.size
    found = [('status bar', f) for f in frames('StatusBar') if f[3] - f[1] < h / 6]
    found += [('navigation bar', f) for f in frames('NavigationBar') if f[3] - f[1] < h / 6 and f[2] - f[0] > w / 2]
    must(any(k == 'status bar' for k, _ in found), f'{name}: found the status bar')
    if kind.startswith('phone'):
        must(any(k == 'navigation bar' for k, _ in found), f'{name}: found the navigation bar')
    for k, (l, t, r, b) in found:
        edge = b if k == 'status bar' else t
        if not 8 < edge < h - 8: continue
        over = middle([img.getpixel((x, edge - 4)) for x in range(l + 2, r - 2, 3)])
        under = middle([img.getpixel((x, edge + 4)) for x in range(l + 2, r - 2, 3)])
        far = max(abs(x - y) for x, y in zip(over, under))
        must(far < 24, f'{name}: the page goes on behind the {k} (step {far}, {over} {under})')
        px = [img.getpixel((x, y)) for y in range(t, b, 2) for x in range(l, r, 2)]
        back = light(middle(px))
        seen = sorted(((max(light(p), back) + .05) / (min(light(p), back) + .05) for p in px), reverse=True)
        ranked = sorted(px, key=lambda p: -(max(light(p), back) + .05) / (min(light(p), back) + .05))
        say('sign', ranked[40], 'on', middle(px))
        must(seen[40] >= 3, f'{name}: signs on the {k} can be read ({seen[40]:.1f} to 1)')

def shot(name, wait=1.5, way=None, page=True, full=True):
    """way: 'upright', or 'as held' with the size of the screen before."""
    time.sleep(wait)
    png = adb('exec-out', 'screencap', '-p', raw=True)
    open(f'{out}/{name}.png', 'wb').write(png)
    img = Image.open(io.BytesIO(png)).convert('RGB')
    w, h = img.size
    game = [b for _, b, c in nodes() if c == 'android.view.View']
    if not game: must(False, f'{name}: the game is on the screen'); return img.size
    g = max(game, key=lambda b: (b[2] - b[0]) * (b[3] - b[1]))
    # Android 11 leaves the bars out of these numbers, so there only the
    # colours behind the bars count.
    if full and kind != 'phone11': must(g == [0, 0, w, h], f'{name}: the game fills the screen ({g} of {w}x{h})')
    if way: must((g[3] - g[1] > g[2] - g[0]) == (way == 'upright'), f'{name}: the game is {way} ({g})')
    if page: bars(name, img)
    return img.size

def nodes():
    for _ in range(6):
        sh('uiautomator dump /sdcard/w.xml')
        x = adb('exec-out', 'cat', '/sdcard/w.xml', raw=True)
        try: tree = ET.fromstring(x)
        except ET.ParseError: time.sleep(1); continue
        found = []
        for n in tree.iter('node'):
            words = (n.get('content-desc') or '') + (n.get('text') or '') + (n.get('hint') or '')
            b = list(map(int, re.findall(r'-?\d+', n.get('bounds'))))
            found.append((words, b, n.get('class')))
        return found
    return []

def tap(words):
    for _ in range(8):
        seen = nodes()
        for w, b, _c in [n for n in seen if n[0] == words] + seen:
            if w.startswith(words):
                hidden = [f for f in frames('StatusBar') + frames('NavigationBar') + frames('Taskbar')
                          if f[3] - f[1] < 400 and b[1] < f[3] and f[1] < b[3] and b[0] < f[2] and f[0] < b[2]]
                must(not hidden, f'"{words}" is clear of the bars ({b} {hidden})')
                sh(f'input tap {(b[0]+b[2])//2} {(b[1]+b[3])//2}')
                time.sleep(1.5)
                return True
        time.sleep(1.5)
    must(False, f'"{words}" is on the screen, not only {[n[0] for n in nodes() if n[0]][:12]}')
    return False

def turn(way):
    sh('settings put system accelerometer_rotation 0')
    sh(f'settings put system user_rotation {way}')
    time.sleep(3)

phone = kind.startswith('phone')
say(sh('getprop ro.build.version.release'), sh('wm size'), sh('wm density'))
say(adb('install', '-r', apk))
sh('settings put global window_animation_scale 0')
# Which way is up differs: a tablet's own way is on its side.
turn(0)
cur = re.search(r'cur=(\d+)x(\d+)', sh('dumpsys window displays'))
tall = int(cur[2]) > int(cur[1])
UP, SIDE = (0, 1) if tall else (1, 0)
side = 'upright' if phone else 'on its side'
turn(SIDE)
sh(f'am start -W -n {APP}/.MainActivity')
shot('01_welcome_on_its_side', 10, side)
turn(UP); shot('02_welcome', 1.5, 'upright')
tap('Skip'); shot('03_name', 1.5, 'upright')
for w, b, c in nodes():
    if c and c.endswith('EditText'):
        sh(f'input tap {(b[0]+b[2])//2} {(b[1]+b[3])//2}'); time.sleep(3)
        field = [n[1] for n in nodes() if n[2] and n[2].endswith('EditText')]
        keys = frames('InputMethod')
        say('field', field, 'keyboard', keys)
        must(bool(field), 'the name can be typed with the keyboard open')
        shot('04_name_keyboard', 0, page=False, full=False)
        sh('input keyevent BACK'); time.sleep(1)
        break
else: must(False, 'the name page has a field')
tap('Go on without a name'); shot('05_home', 1.5, 'upright')
turn(SIDE); shot('06_home_on_its_side', 1.5, side); turn(UP)
tap('Settings'); shot('07_settings', 1.5, 'upright')
turn(SIDE); shot('08_settings_on_its_side', 1.5, side); turn(UP)
sh('input keyevent BACK'); time.sleep(2)
must(any(n[0].startswith('Start today') for n in nodes()), 'Back goes from the settings to the home page')
tap('Start today'); shot('09_test_intro', 1.5, 'upright')
tap('Go'); shot('10_puzzle', 2, 'upright')
turn(SIDE); shot('11_puzzle_on_its_side', 1, side)
tap('Stop'); shot('12_stop_on_its_side', 2, side, page=False)
turn(UP); shot('13_stop', 1, 'upright', page=False)
tap('Stop'); time.sleep(2); shot('14_after_stop', 1.5, 'upright')
if kind == 'phone11':
    sh('cmd overlay enable com.android.internal.systemui.navbar.gestural'); time.sleep(6)
    sh(f'am start -n {APP}/.MainActivity'); time.sleep(2)
    shot('20_gestures', 2, 'upright')
if not phone:
    # A phone that unfolds. Such phones put games that want to be upright in a
    # narrow window.
    say(sh('wm set-ignore-orientation-request true'), sh('wm get-ignore-orientation-request'))
    for name, size, dens in [('folded', '1080x2424', 420), ('unfolded', '2076x2152', 390), ('folded_again', '1080x2424', 420)]:
        sh(f'wm size {size}'); sh(f'wm density {dens}'); time.sleep(6)
        for way in (0, 1):
            turn(way)
            small = name != 'unfolded'
            shot(f'30_{name}_{way}', 1.5, 'upright' if small else None, page=False, full=not small)
    sh('wm size reset'); sh('wm density reset'); time.sleep(6)
    turn(SIDE); shot('32_back_on_its_side', 1.5, side)
    turn(UP); shot('33_back', 1.5, 'upright')
must(bool(sh(f'pidof {APP}').strip()), 'the game still runs')
sh('input keyevent BACK'); time.sleep(1); sh('input keyevent BACK'); time.sleep(2)
front = sh("dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity'").strip()
must(APP not in front, f'Back leaves the game from the home page ({front[-60:]})')
bad = sh("logcat -d | grep -E 'FATAL|E/flutter|E flutter' | grep -v 'EGL Error: Success' | head -5").strip()
must(not bad, f'nothing broke {bad[:300]}')
say(f'{len(wrong)} wrong')
if wrong:
    print('::error::' + '%0A'.join(w[:220] for w in wrong[:25]))
    sys.exit(1)
