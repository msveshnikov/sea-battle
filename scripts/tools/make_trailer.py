"""~45 s gameplay trailer cut from three Movie Maker recordings, plus the end card.

Record first (see README, "Trailer"):
    godot --path . --fixed-fps 30 --quit-after 40000 --write-movie renders/video/raw_<mood>.avi \
        -- --autotest --trailer --arcade --quality=high --mood=<mood> --lang=en      (mood: day, night, sunset)
Then:
    python scripts/tools/make_trailer.py     -> store/itch/trailer_en.mp4, store/itch/end_card.png

The clip times below belong to the takes recorded on 2026-12-14 (log: renders/video/<mood>.log);
new takes need new times. Sound: one battle track (CC0) under the whole cut, because the takes'
own music would jump at every cut.
"""
import os
import subprocess
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
VID = os.path.join(ROOT, "renders", "video")
OUT = os.path.join(ROOT, "store", "itch")
FONT_REL = "assets/fonts/RussoOne-Regular.ttf"  # relative: ffmpeg filter paths choke on "C:"
FPS = 30

# (take, start s, length s, caption)
CLIPS = [
    ("day", 0.3, 1.9, ""),
    ("day", 4.6, 3.0, "Deploy your fleet"),
    ("day", 32.0, 3.0, "Watch every shell land"),
    ("night", 14.5, 3.0, "Radar"),
    ("night", 41.8, 3.3, "Torpedo"),
    ("sunset", 65.5, 3.0, "Airstrike"),
    ("sunset", 62.6, 2.0, ""),
    ("night", 196.3, 3.5, "Day, sunset and night"),
    ("night", 205.5, 2.5, ""),
    ("day", 185.3, 3.5, "Sink them all"),
    ("sunset", 221.5, 3.0, ""),
    ("sunset", 283.5, 4.0, "3 AI admirals or a friend online"),
    ("night", 423.5, 2.5, ""),
    ("night", 427.0, 4.0, ""),
]
END_LEN = 4.5
MUSIC = os.path.join(ROOT, "assets", "music", "battle_theme_a.mp3")


def end_card(path):
    src = Image.open(os.path.join(ROOT, "concept", "scenes", "battle_day.png")).convert("RGB")
    w, h = 1920, 1080
    sw, sh = src.size
    ch = int(sw * h / w)
    top = max(0, (sh - ch) // 2)
    img = src.crop((0, top, sw, top + ch)).resize((w, h), Image.LANCZOS)
    img = Image.blend(img, Image.new("RGB", (w, h), (2, 10, 20)), 0.45)
    d = ImageDraw.Draw(img)
    lines = [("SEA BATTLE 3D", 150, 300, (255, 158, 51), 12),
             ("Fleet vs fleet  •  AI admirals  •  online duels", 52, 500, (90, 240, 255), 6),
             ("Play free in your browser", 64, 680, (255, 255, 255), 6),
             ("itch.io  •  Windows  •  Android (Google Play)", 46, 790, (220, 230, 240), 5)]
    for text, size, y, col, stroke in lines:
        f = ImageFont.truetype(os.path.join(ROOT, FONT_REL), size)
        d.text(((w - d.textlength(text, font=f)) / 2, y), text, font=f, fill=col,
               stroke_width=stroke, stroke_fill=(6, 14, 26))
    img.save(path)


def main():
    os.makedirs(OUT, exist_ok=True)
    card = os.path.join(OUT, "end_card.png")
    end_card(card)
    args = ["ffmpeg", "-y", "-v", "error"]
    for take, start, length, _ in CLIPS:
        args += ["-ss", str(start), "-t", str(length), "-i", os.path.join(VID, "raw_%s.avi" % take)]
    args += ["-loop", "1", "-t", str(END_LEN), "-i", card, "-i", MUSIC]
    parts = []
    for i, (_, _, length, cap) in enumerate(CLIPS):
        f = "[%d:v]fps=%d,scale=1920:1080,setsar=1,format=yuv420p" % (i, FPS)
        if cap:
            f += (",drawtext=fontfile=%s:text='%s':fontsize=64:fontcolor=white:borderw=6:bordercolor=0x06101a"
                  ":x=(w-text_w)/2:y=h*0.74:alpha='min(1,t/0.25)'" % (FONT_REL, cap.replace("'", "")))
        parts.append(f + "[v%d]" % i)
    n = len(CLIPS)
    parts.append("[%d:v]fps=%d,scale=1920:1080,setsar=1,format=yuv420p,fade=t=in:d=0.5[v%d]" % (n, FPS, n))
    total = sum(c[2] for c in CLIPS) + END_LEN
    parts.append("".join("[v%d]" % i for i in range(n + 1)) + "concat=n=%d:v=1:a=0,fade=t=in:d=0.4,"
                 "fade=t=out:st=%.2f:d=0.8[vout]" % (n + 1, total - 0.8))
    parts.append("[%d:a]atrim=0:%.2f,afade=t=in:d=0.3,afade=t=out:st=%.2f:d=2,loudnorm=I=-14:TP=-1.5[aout]"
                 % (n + 1, total, total - 2))
    args += ["-filter_complex", ";".join(parts), "-map", "[vout]", "-map", "[aout]",
             "-c:v", "libx264", "-preset", "slow", "-crf", "19", "-c:a", "aac", "-b:a", "192k",
             "-ar", "48000", "-movflags", "+faststart", os.path.join(OUT, "trailer_en.mp4")]
    subprocess.run(args, cwd=ROOT, check=True)
    print("trailer %.1f s -> %s" % (total, os.path.join(OUT, "trailer_en.mp4")))


if __name__ == "__main__":
    main()
