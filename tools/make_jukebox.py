#!/usr/bin/env python3
"""Er jukebox's songs (Sfizi.lua): each one louder (about -10.5 LUFS, as Er Paolo's calls: compressed, raised,
the peaks held by a limiter), mono, at the seven speeds of er karaoke (the pitch goes with the speed), in
Media/jukebox/<id>_<speed>.ogg (a ding clip's id "d:nia" is the file "d_nia").

  python3 tools/make_jukebox.py            all of them
  python3 tools/make_jukebox.py d:nia      only those named

A new ding clip (News.DING_CLIPS) goes in SONGS below too; without its files the jukebox plays the clip's own
sound at 1x."""
import json, os, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MEDIA = os.path.join(ROOT, 'Media')
OUT = os.path.join(MEDIA, 'jukebox')
SPEEDS = [50, 70, 85, 100, 115, 130, 150]
SONGS = {
    'corona': 'faccioni/corona20.ogg', 'pupo': 'pupo/fili.ogg', 'dipiu': 'duello/dipiu.ogg', 'vinto': 'duello/vinto.ogg',
    'k1': 'karaoke/k1_100.ogg', 'k2': 'karaoke/k2_100.ogg', 'k3': 'karaoke/k3_100.ogg', 'k4': 'karaoke/k4_100.ogg',
    'ding': 'livello/ding.ogg', 'cerbero': 'giampy/cerbero.ogg',
}
for clip in ['becchino', 'cortello', 'ghiacciolino', 'giapponese', 'giapponesebis', 'gnomo', 'martellone', 'matto',
             'mutanda', 'nia', 'piromane', 'puma', 'pumaprimo']:
    SONGS['d:' + clip] = 'livello/%s.ogg' % clip
CHAIN = 'acompressor=threshold=-26dB:ratio=4:attack=4:release=60:makeup=1'
TARGET = -10.5


def lufs(path):
    out = subprocess.run(['ffmpeg', '-hide_banner', '-i', path, '-af', 'loudnorm=print_format=json', '-f', 'null', '-'],
                         capture_output=True, text=True).stderr
    j = json.loads(out[out.rindex('{'):out.rindex('}') + 1])
    return float(j['input_i'])


def make(song_id, src):
    tmp = tempfile.mkdtemp()
    comp, loud = os.path.join(tmp, 'c.wav'), os.path.join(tmp, 'l.wav')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', src, '-af', CHAIN, '-ar', '44100', '-ac', '1', comp], check=True)
    gain = TARGET - lufs(comp)
    for _ in range(6):
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', comp, '-af',
                        'volume=%.2fdB,alimiter=limit=0.84:attack=2:release=40:level=false' % gain, loud], check=True)
        got = lufs(loud)
        if got >= TARGET - 0.8:
            break
        gain += TARGET - got
    name = song_id.replace(':', '_')
    for sp in SPEEDS:
        f = sp / 100.0
        af = 'asetrate=%d,aresample=44100' % round(44100 * f) if sp != 100 else 'anull'
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', loud, '-af', af, '-ac', '1', '-c:a', 'libvorbis', '-q:a', '4',
                        os.path.join(OUT, '%s_%03d.ogg' % (name, sp))], check=True)
    return got


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    want = sys.argv[1:] or list(SONGS)
    for sid in want:
        got = make(sid, os.path.join(MEDIA, SONGS[sid]))
        print('%-18s %.1f LUFS' % (sid, got))
