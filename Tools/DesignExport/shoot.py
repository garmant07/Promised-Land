import json, sys, shutil, os
from playwright.sync_api import sync_playwright
src, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
shutil.copy('/home/claude/render/support.js', os.path.join(src, 'support.js'))
canvas = json.load(open(os.path.join(src, 'canvas.json')))
names = sys.argv[3:] or [k for k in canvas['boards']]
with sync_playwright() as p:
    b = p.chromium.launch(executable_path='/usr/bin/google-chrome', args=['--no-sandbox'])
    for n in names:
        bd = canvas['boards'][n]
        pg = b.new_page(viewport={'width': bd['w'], 'height': bd['h']}, device_scale_factor=2)
        pg.goto('file://' + os.path.abspath(os.path.join(src, n)))
        try: pg.wait_for_selector('body[data-ready]', timeout=5000)
        except Exception: print('not ready', n)
        pg.wait_for_timeout(250)
        pg.screenshot(path=os.path.join(out, n.replace('.dc.html', '.png')))
        pg.close()
    b.close()
os.remove(os.path.join(src, 'support.js'))
print('shot', len(names))
