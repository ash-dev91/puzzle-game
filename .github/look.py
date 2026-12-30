"""Looks at the game on a virtual phone, upright and on its side."""
import re, subprocess, sys, time, os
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

def shot(name, wait=1.5):
    time.sleep(wait)
    png = adb('exec-out', 'screencap', '-p', raw=True)
    open(f'{out}/{name}.png', 'wb').write(png)
    asked = re.findall(r'mLastOrientation=\S+|requestedOrientation=\S+|mOrientationRequest\S*', sh('dumpsys activity activities'))
    say(name, sorted(set(asked))[:4], sh("dumpsys window displays | grep -m1 -o 'cur=[0-9x]*'").strip())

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

def tap(words, must=True):
    for _ in range(8):
        seen = nodes()
        for w, b, _c in [n for n in seen if n[0] == words] + seen:
            if w.startswith(words):
                sh(f'input tap {(b[0]+b[2])//2} {(b[1]+b[3])//2}')
                time.sleep(1.5)
                return True
        time.sleep(1.5)
    say('NOT FOUND', words, [n[0] for n in nodes() if n[0]][:30])
    if must: shot('missing_' + words.replace(' ', '_'), 0)
    return False

def turn(way):
    sh('settings put system accelerometer_rotation 0')
    sh(f'settings put system user_rotation {way}')
    time.sleep(3)

say(sh('getprop ro.build.version.release'), sh('wm size'), sh('wm density'))
say(adb('install', '-r', apk))
sh('settings put global window_animation_scale 0')
turn(0)
# Started with the phone held on its side.
turn(1)
sh(f'am start -W -n {APP}/.MainActivity')
for i in range(6): shot(f'00_start_on_its_side_{i}', 0.2)
shot('01_welcome_on_its_side', 8)
turn(0)
shot('02_welcome')
tap('Skip')
shot('03_name')
for w, b, c in nodes():
    if c and c.endswith('EditText'):
        sh(f'input tap {(b[0]+b[2])//2} {(b[1]+b[3])//2}')
        shot('04_name_keyboard', 3)
        sh('input keyevent BACK')
        time.sleep(1)
        break
tap('Go on without a name')
shot('05_home')
turn(1); shot('06_home_on_its_side'); turn(0)
tap('Settings'); shot('07_settings')
turn(1); shot('08_settings_on_its_side'); turn(0)
sh('input keyevent BACK'); time.sleep(2)
say('back to home:', any(n[0].startswith('Start today') for n in nodes()))
tap('Start today'); shot('09_test_intro')
tap('Go'); shot('10_puzzle', 2)
turn(1); shot('11_puzzle_on_its_side', 1)
tap('Stop'); shot('12_stop_on_its_side', 2)
turn(0); shot('13_stop', 1)
tap('Stop'); time.sleep(2)
shot('14_after_stop')
if kind == 'phone11':
    sh('cmd overlay enable com.android.internal.systemui.navbar.gestural')
    time.sleep(6)
    sh(f'am start -n {APP}/.MainActivity'); time.sleep(2)
    shot('20_gestures', 2)
    tap('Settings', must=False); shot('21_gestures_settings', 2)
    sh('input keyevent BACK')
if kind == 'tablet':
    # Smaller windows: a phone, half a screen, and an unfolded phone.
    for name, size, dens in [('folded', '1080x2424', 420), ('unfolded', '2076x2152', 390), ('half', '1080x1200', 420)]:
        sh(f'wm size {size}'); sh(f'wm density {dens}'); time.sleep(5)
        sh(f'am start -n {APP}/.MainActivity'); time.sleep(3)
        shot(f'30_{name}')
        turn(1); shot(f'31_{name}_on_its_side'); turn(0)
    sh('wm size reset'); sh('wm density reset'); time.sleep(4)
    sh(f'am start -n {APP}/.MainActivity'); shot('32_back', 3)
sh('input keyevent BACK'); time.sleep(1); sh('input keyevent BACK'); time.sleep(2)
say('in front after back:', sh("dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity'").strip())
say('still runs:', sh(f'pidof {APP}').strip())
say(sh(f"logcat -d | grep -E 'FATAL|AndroidRuntime|E/flutter|E flutter' | head -20"))
