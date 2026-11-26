"""Builds a playable game from src/ plus a theme folder.

theme.json holds the names and settings that differ between games. Every {{KEY}} in the
source is replaced with its value; the build stops if any {{KEY}} is left without one.
"""
import json, os, re, shutil, subprocess, sys

theme_dir = sys.argv[1].rstrip('/')
name = os.path.basename(theme_dir)
T = json.load(open(os.path.join(theme_dir, 'theme.json')))
T = {k: v for k, v in T.items() if not k.startswith('_')}
T.setdefault('HUNT_NAME_UP', T.get('HUNT_NAME', '').upper())

subprocess.run([sys.executable, 'src/make_mobile.py'], check=True)
E = open('src/engine.js').read()
A = open('src/art.js').read()
S = open('src/sound.js').read()

out = os.path.join('dist', name)
os.makedirs(out, exist_ok=True)
for src, dst in [('src/ui.html', 'index.html'), ('src/ui_mobile.html', 'mobile.html')]:
    page = open(src).read().replace('/*ENGINE*/', E).replace('/*ART*/', A).replace('/*SOUND*/', S)
    page = re.sub(r'\{\{([A-Z_]+)\}\}', lambda m: str(T[m.group(1)]) if m.group(1) in T else m.group(0), page)
    left = sorted(set(re.findall(r'\{\{([A-Z_]+)\}\}', page)))
    if left:
        sys.exit(f'theme.json is missing: {", ".join(left)}')
    open(os.path.join(out, dst), 'w').write(page)
    print('built', os.path.join(out, dst), len(page), 'bytes')
for sub in ('img', 'audio'):
    if os.path.isdir(os.path.join(theme_dir, sub)):
        shutil.rmtree(os.path.join(out, sub), ignore_errors=True)
        shutil.copytree(os.path.join(theme_dir, sub), os.path.join(out, sub))
print('copied art and audio from', theme_dir)
