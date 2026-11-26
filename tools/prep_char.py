# prep_char.py name...: trims each pose, scales the body to 600px tall and places it bottom-centred
# on one shared 560x620 frame, so swapping poses never makes Frostfang jump.
import sys, os, json
import numpy as np
from PIL import Image
W, H, BODY = 560, 620, 600
meta = {}
for name in sys.argv[1:]:
    src = Image.open(f'incoming/{name}.png'); im = src.convert('RGBA')
    a = np.asarray(im)[..., 3]; ys, xs = np.where(a > 12)
    bb = (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1); im = im.crop(bb)
    s = BODY / im.height
    if im.width * s > W: s = W / im.width
    im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
    c = Image.new('RGBA', (W, H), (0, 0, 0, 0)); ox, oy = (W - im.width) // 2, H - im.height - 6
    c.paste(im, (ox, oy), im); c.save(f'img/{name}.webp', quality=86, method=6)
    meta[name] = {'crop': bb, 'scale': s, 'offset': (ox, oy)}
    print(f'{name}: source {src.size}, kept {bb}, body {im.size} on {W}x{H}, {os.path.getsize(f"img/{name}.webp")//1024} KB')
json.dump(meta, open('char_meta.json', 'w'))
row = Image.new('RGB', (W * len(sys.argv[1:]), H), (27, 15, 61))
for i, n in enumerate(sys.argv[1:]):
    t = Image.open(f'img/{n}.webp').convert('RGBA'); bg = Image.new('RGBA', (W, H), (27, 15, 61, 255)); bg.alpha_composite(t); row.paste(bg.convert('RGB'), (W * i, 0))
row.save('char_check.png')
