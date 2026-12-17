#!/usr/bin/env python3
"""make_stickbomb.py: the quick toss throws a stick grenade (owner 2026-12-17: "use for bwolf, just plug the gap for now").
Source: tools/src_models/stickbomb.glb, "Stickbomb" by henskelion (CC-BY 4.0, sketchfab.com/3d-models/
stickbomb-2f78289407cc46dc863aec27e5e81aac): warhead, stick, cap and pull string (its loose fragmentation jacket left out).
The toss's own animation is BD's frag grenade (models/rs_bw/bd/Grenade/nade.md3, 27 frames, BWGrenadeX in
MODELDEF.quickmoves): the stick grenade is laid where the frag sits in its largest frame, the hand on the handle, warhead
forward, at a real M24's 36.5 cm (the frag is 16 units for 10 cm), and in every frame it follows the frag body's own move
(an affine fit of that surface, as tools/cubetwin.py does for animated twins). Writes models/rs_bw/bd/Grenade/stick.md3
and stick.png.    python3 -I tools/make_stickbomb.py"""
import os, sys, struct, math
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
sys.path.insert(0, '/home/claude/presidentkoopa/rsq_brutaldoom_reloaded/tools/rsm_nades')
from glbload import load
import md3io
import cubetwin
import io

SRC = os.path.join(HERE, 'src_models', 'stickbomb.glb')
OUT = os.path.join(HERE, '..', 'pk3', 'models', 'rs_bw', 'bd', 'Grenade')
LEN_CM = 36.5			# Model 24 Stielhandgranate
CM_PER_UNIT = 10.0 / 16.0	# BD's frag: 16 units for a 10 cm grenade
KEEP = ('warhead', 'stick', 'cap', 'pullstring')


def main():
    j, ms, imgs = load(SRC)
    parts = [m for m in ms if any(m['name'].startswith(k) for k in KEEP)]
    parts.sort(key=lambda m: [m['name'].startswith(k) for k in KEEP].index(True))	# warhead, stick, cap, pull string
    # the texture
    mt = j['materials'][0]['pbrMetallicRoughness']['baseColorTexture']['index']
    im = Image.open(io.BytesIO(imgs[j['textures'][mt]['source']])).convert('RGB')
    if max(im.size) > 512: im = im.resize((512, 512))
    im.save(os.path.join(OUT, 'stick.png'))
    # source axes: z along the grenade (warhead low, cap high), y and x across
    P = np.concatenate([m['P'] for m in parts]); lo, hi = P.min(0), P.max(0)
    length = hi[2] - lo[2]; k = (LEN_CM / CM_PER_UNIT) / length
    warhead = parts[0]['P']; wtop = warhead[:, 2].max()
    grip_z = (wtop + hi[2]) / 2		# the middle of the handle
    axis_c = np.array([(lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2])
    # the frag: its body (surface 0), its largest frame, its own principal axis
    nade = md3io.read(os.path.join(OUT, 'nade.md3'))
    X = np.asarray(nade['surfs'][0]['xyz'], float)
    r = int(np.argmax([np.ptp(x, 0).max() for x in X]))
    c = (X[r].min(0) + X[r].max(0)) / 2
    # placed in the frag's rest frame: along +x (warhead forward), handle back, centred on the frag body
    def place(p):
        q = np.zeros_like(p)
        q[:, 0] = -(p[:, 2] - grip_z) * k		# z (cap up) -> back along -x; the warhead ends forward
        q[:, 1] = (p[:, 0] - axis_c[0]) * k
        q[:, 2] = (p[:, 1] - axis_c[1]) * k
        return q + c
    nF = len(nade['frames'])
    fits = [cubetwin.affine(X[r], X[f]) for f in range(nF)]
    surfs = []
    for pi, m in enumerate(parts):
        base = place(np.asarray(m['P'], float))
        N0 = np.asarray(m['N'], float) if m.get('N') is not None else np.zeros_like(base)
        N0 = np.c_[-N0[:, 2], N0[:, 0], N0[:, 1]]
        tris = np.asarray(m['F'], int).reshape(-1, 3)
        st = np.asarray(m['UV'], float) if m['UV'] is not None else np.zeros((len(base), 2))
        fx = []; fn = []
        for L, t in fits:
            fx.append(base @ L.T + t)
            try: N = N0 @ np.linalg.inv(L)
            except np.linalg.LinAlgError: N = N0 @ L.T
            fn.append([cubetwin.enc(v / (np.linalg.norm(v) or 1.0)) for v in N])
        surfs.append(dict(name=('stick%d' % pi).encode(), tris=tris, st=st, xyz=np.array(fx), nrm=np.array(fn, dtype='<i2'), shader=b'stick.png'))
    raw = open(os.path.join(OUT, 'nade.md3'), 'rb').read()
    nT, oT = struct.unpack_from('<i', raw, 80)[0], struct.unpack_from('<i', raw, 96)[0]
    orig = dict(nade, nT=nT, tagbytes=raw[oT:oT + nF * nT * 112])
    cubetwin.write_frames_md3(os.path.join(OUT, 'stick.md3'), orig, surfs)
    print('stick.md3: %d frames, %d surfaces, %.1f units long (%.1f cm)' % (nF, len(surfs), length * k, LEN_CM))


if __name__ == '__main__':
    main()
