"""Autism Support — eğitici videoları üretir.

Her video sakin pastel sahnelerden oluşur: büyük emoji resimler, altta büyük
altyazı, yavaş ve yumuşak anlatım (macOS sesi). Her video iki dilde üretilir. Ani
geçiş, müzik veya yanıp sönen öğe yoktur; sahneler yumuşakça solarak değişir.

Gerekenler: macOS (`say`), ffmpeg, Python Pillow.
Kullanım (proje kökünden):
    python3 tools/videos/generate_videos.py            # hepsi
    python3 tools/videos/generate_videos.py en         # yalnızca bir dil
    python3 tools/videos/generate_videos.py en nefes   # yalnızca biri
Çıktı: assets/videos/<dil>/<id>.mp4 ve <id>.jpg
"""

import json
import os
import subprocess
import sys
import tempfile
from dataclasses import dataclass

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "assets", "videos")

W, H = 1280, 720
EMOJI_FONT = "/System/Library/Fonts/Apple Color Emoji.ttc"
TEXT_FONT = "/System/Library/Fonts/SFNSRounded.ttf"
TEXT_COLOR = (52, 64, 79)
SOFT_TEXT = (110, 120, 135)

# Kelime/dakika: varsayılan ~180; çocuklar için yavaş ve sakin.
RATE = 135


@dataclass
class Scene:
    emojis: str
    caption: str
    # Anlatım altyazıdan farklıysa (ör. sessizlik komutları); yoksa altyazı okunur.
    narration: str = ""


@dataclass
class Video:
    id: str
    title: str
    top: tuple
    bottom: tuple
    scenes: list


def pause(ms: int) -> str:
    """`say` için sessizlik komutu."""
    return f" [[slnc {ms}]] "


TURKISH = [
    Video("el_yikama", "Ellerimizi Yıkayalım", (214, 236, 250), (240, 248, 255), [
        Scene("👋🙂", "Merhaba! Bugün birlikte ellerimizi yıkayacağız."),
        Scene("🚰💧", "Önce musluğu açalım ve ellerimizi ıslatalım."),
        Scene("🧼", "Sonra sabunu alalım."),
        Scene("🙌✨", "Ellerimizi yavaşça ovalım. Bir, iki, üç, dört, beş.",
              "Ellerimizi yavaşça ovalım." + pause(500) + "Bir," + pause(400) + "iki,"
              + pause(400) + "üç," + pause(400) + "dört," + pause(400) + "beş."),
        Scene("💧🙌", "Şimdi sabunu suyla durulayalım."),
        Scene("🚰✋", "Musluğu kapatalım."),
        Scene("🧻", "Ellerimizi havluyla kurulayalım."),
        Scene("🌟😊", "Harika! Ellerimiz tertemiz oldu."),
    ]),
    Video("dis_fircalama", "Dişlerimizi Fırçalayalım", (220, 240, 230), (246, 252, 248), [
        Scene("🪥😊", "Hadi dişlerimizi fırçalayalım."),
        Scene("🪥💧", "Diş fırçamızı biraz ıslatalım."),
        Scene("🧴", "Üzerine biraz diş macunu sürelim. Bezelye kadar yeterli."),
        Scene("😁", "Önce ön dişlerimizi yavaşça fırçalayalım."),
        Scene("🦷", "Sonra arka dişlerimizi fırçalayalım."),
        Scene("🥛", "Ağzımızı suyla çalkalayalım."),
        Scene("✨😁", "Harika! Dişlerimiz pırıl pırıl oldu."),
    ]),
    Video("duygular", "Duygularımızı Tanıyalım", (250, 236, 200), (255, 250, 240), [
        Scene("🙂", "Herkesin duyguları vardır. Hadi duyguları tanıyalım."),
        Scene("😊", "Bu yüz mutlu. Mutluyken gülümseriz."),
        Scene("😢", "Bu yüz üzgün. Üzgünken ağlayabiliriz. Bu normaldir."),
        Scene("😠", "Bu yüz kızgın. Kızgınken yavaşça nefes almak iyi gelir."),
        Scene("😨", "Bu yüz korkmuş. Korkunca bir büyüğümüze söyleyebiliriz."),
        Scene("😌", "Bu yüz sakin. Sakinken rahat hissederiz."),
        Scene("💛", "Bütün duygular normaldir. Nasıl hissettiğini söylemek çok güzel."),
    ]),
    Video("nefes", "Birlikte Nefes Alalım", (212, 238, 234), (244, 251, 250), [
        Scene("🫧", "Şimdi birlikte nefes alalım. Rahatça otur."),
        Scene("👃🌸", "Burnundan yavaşça nefes al. Bir… iki… üç…",
              "Burnundan yavaşça nefes al." + pause(600) + "Bir." + pause(900)
              + "İki." + pause(900) + "Üç." + pause(900)),
        Scene("🌬️", "Şimdi ağzından yavaşça ver. Bir… iki… üç…",
              "Şimdi ağzından yavaşça ver." + pause(600) + "Bir." + pause(900)
              + "İki." + pause(900) + "Üç." + pause(900)),
        Scene("👃🌸", "Bir kez daha. Burnundan yavaşça al.",
              "Bir kez daha." + pause(500) + "Burnundan yavaşça al." + pause(2500)),
        Scene("🌬️", "Ve ağzından yavaşça ver.",
              "Ve ağzından yavaşça ver." + pause(3000)),
        Scene("😌", "Çok güzel. Şimdi daha sakin hissediyorsun."),
    ]),
    Video("merhaba", "Merhaba Demek", (236, 228, 250), (250, 247, 255), [
        Scene("🧒🧑", "Biriyle karşılaştığımızda selam verebiliriz."),
        Scene("🙂", "Kişinin yüzüne bakabiliriz. Gözlerine bakmak zorunda değiliz."),
        Scene("👋", "Elimizi sallarız ve merhaba deriz."),
        Scene("😊👋", "Karşımızdaki de bize merhaba diyebilir."),
        Scene("🌟", "Selam vermek arkadaş edinmenin güzel bir yoludur."),
    ]),
]

ENGLISH = [
    Video("el_yikama", "Let's Wash Our Hands", (214, 236, 250), (240, 248, 255), [
        Scene("👋🙂", "Hello! Today we will wash our hands together."),
        Scene("🚰💧", "First, let's turn on the tap and wet our hands."),
        Scene("🧼", "Then let's take the soap."),
        Scene("🙌✨", "Let's rub our hands slowly. One, two, three, four, five.",
              "Let's rub our hands slowly." + pause(500) + "One," + pause(400) + "two,"
              + pause(400) + "three," + pause(400) + "four," + pause(400) + "five."),
        Scene("💧🙌", "Now let's rinse the soap off with water."),
        Scene("🚰✋", "Let's turn off the tap."),
        Scene("🧻", "Let's dry our hands with a towel."),
        Scene("🌟😊", "Great! Our hands are nice and clean."),
    ]),
    Video("dis_fircalama", "Let's Brush Our Teeth", (220, 240, 230), (246, 252, 248), [
        Scene("🪥😊", "Let's brush our teeth."),
        Scene("🪥💧", "Let's wet our toothbrush a little."),
        Scene("🧴", "Let's put on some toothpaste. The size of a pea is enough."),
        Scene("😁", "First, let's brush our front teeth slowly."),
        Scene("🦷", "Then let's brush our back teeth."),
        Scene("🥛", "Let's rinse our mouth with water."),
        Scene("✨😁", "Great! Our teeth are sparkling clean."),
    ]),
    Video("duygular", "Let's Learn About Feelings", (250, 236, 200), (255, 250, 240), [
        Scene("🙂", "Everyone has feelings. Let's get to know them."),
        Scene("😊", "This face is happy. We smile when we are happy."),
        Scene("😢", "This face is sad. We may cry when we are sad. That is okay."),
        Scene("😠", "This face is angry. Breathing slowly helps when we are angry."),
        Scene("😨", "This face is scared. We can tell a grown-up when we are scared."),
        Scene("😌", "This face is calm. We feel comfortable when we are calm."),
        Scene("💛", "All feelings are okay. It is good to say how you feel."),
    ]),
    Video("nefes", "Let's Breathe Together", (212, 238, 234), (244, 251, 250), [
        Scene("🫧", "Now let's breathe together. Sit comfortably."),
        Scene("👃🌸", "Breathe in slowly through your nose. One… two… three…",
              "Breathe in slowly through your nose." + pause(600) + "One." + pause(900)
              + "Two." + pause(900) + "Three." + pause(900)),
        Scene("🌬️", "Now breathe out slowly through your mouth. One… two… three…",
              "Now breathe out slowly through your mouth." + pause(600) + "One." + pause(900)
              + "Two." + pause(900) + "Three." + pause(900)),
        Scene("👃🌸", "Once more. Breathe in slowly through your nose.",
              "Once more." + pause(500) + "Breathe in slowly through your nose." + pause(2500)),
        Scene("🌬️", "And breathe out slowly through your mouth.",
              "And breathe out slowly through your mouth." + pause(3000)),
        Scene("😌", "Very good. You can sit quietly for a while."),
    ]),
    Video("merhaba", "Saying Hello", (236, 228, 250), (250, 247, 255), [
        Scene("🧒🧑", "When we meet someone, we can say hello."),
        Scene("🙂", "We can look at their face. We do not have to look at their eyes."),
        Scene("👋", "We wave our hand and say hello."),
        Scene("😊👋", "The other person may say hello to us too."),
        Scene("🌟", "Saying hello is a nice way to make friends."),
    ]),
]

# Dil kodu: (macOS sesi, videolar)
LANGUAGES = {"tr": ("Yelda", TURKISH), "en": ("Samantha", ENGLISH)}


def text_font(size: int) -> ImageFont.FreeTypeFont:
    font = ImageFont.truetype(TEXT_FONT, size)
    try:
        font.set_variation_by_name("Bold")
    except Exception:  # Değişken yazı tipi değilse olduğu gibi kullan.
        pass
    return font


def render_emoji(emoji: str, target: int) -> Image.Image:
    # Apple Color Emoji yalnızca belirli boyutlarda çizilir; 160'ta çizip ölçekliyoruz.
    font = ImageFont.truetype(EMOJI_FONT, 160)
    canvas = Image.new("RGBA", (240, 240), (0, 0, 0, 0))
    ImageDraw.Draw(canvas).text((40, 40), emoji, font=font, embedded_color=True)
    bbox = canvas.getbbox() or (0, 0, 240, 240)
    glyph = canvas.crop(bbox)
    scale = target / max(glyph.width, glyph.height)
    return glyph.resize((int(glyph.width * scale), int(glyph.height * scale)), Image.LANCZOS)


def split_emojis(text: str) -> list:
    """Emoji dizisini tek tek resimlere ayırır (değiştirici karakterleri korur)."""
    parts, current = [], ""
    for ch in text:
        if current and ord(ch) not in (0xFE0F, 0x200D) and current[-1] != "‍":
            parts.append(current)
            current = ch
        else:
            current += ch
    if current:
        parts.append(current)
    return parts


def wrap(draw, text, font, max_width):
    """Sığarsa tek satır; sığmazsa iki satıra dengeli böler (tek kelime kalmasın)."""
    if draw.textlength(text, font=font) <= max_width:
        return [text]
    words = text.split()
    best = None
    for i in range(1, len(words)):
        lines = [" ".join(words[:i]), " ".join(words[i:])]
        widest = max(draw.textlength(line, font=font) for line in lines)
        if widest <= max_width and (best is None or widest < best[0]):
            best = (widest, lines)
    return best[1] if best else [text]


def gradient(top, bottom) -> Image.Image:
    img = Image.new("RGB", (W, H))
    px = img.load()
    for y in range(H):
        t = y / (H - 1)
        color = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(W):
            px[x, y] = color
    return img


def render_scene(video: Video, index: int, background: Image.Image) -> Image.Image:
    img = background.copy().convert("RGBA")
    draw = ImageDraw.Draw(img)
    scene = video.scenes[index]

    # Başlık (sol üst, sakin).
    draw.text((56, 40), video.title, font=text_font(30), fill=SOFT_TEXT)

    # Resim kartı.
    card = (W // 2 - 330, 104, W // 2 + 330, 444)
    shadow = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        (card[0], card[1] + 10, card[2], card[3] + 10), 48, fill=(52, 64, 79, 22))
    img = Image.alpha_composite(img, shadow)
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle(card, 48, fill=(255, 255, 255, 255))

    emojis = split_emojis(scene.emojis)
    size = 230 if len(emojis) == 1 else 190
    gap = 40
    rendered = [render_emoji(e, size) for e in emojis]
    total = sum(r.width for r in rendered) + gap * (len(rendered) - 1)
    x = (W - total) // 2
    for r in rendered:
        y = (card[1] + card[3]) // 2 - r.height // 2
        img.alpha_composite(r, (x, y))
        x += r.width + gap

    # Altyazı (iki satıra kadar, büyük).
    font = text_font(46)
    lines = wrap(draw, scene.caption, font, W - 200)
    y = 488 if len(lines) > 1 else 512
    for line in lines[:2]:
        width = draw.textlength(line, font=font)
        draw.text(((W - width) / 2, y), line, font=font, fill=TEXT_COLOR)
        y += 62

    # İlerleme noktaları: çocuk videonun nerede bittiğini görür.
    n = len(video.scenes)
    dot, spacing = 14, 30
    start = (W - (n - 1) * spacing) // 2
    for i in range(n):
        cx = start + i * spacing
        fill = TEXT_COLOR if i <= index else (210, 215, 222)
        draw.ellipse((cx - dot // 2, 672 - dot // 2, cx + dot // 2, 672 + dot // 2), fill=fill)

    return img.convert("RGB")


def run(cmd):
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def audio_seconds(path: str) -> float:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=noprint_wrappers=1:nokey=1", path],
        check=True, capture_output=True, text=True)
    return float(out.stdout.strip())


def build(video: Video, voice: str, out_dir: str, work: str) -> float:
    background = gradient(video.top, video.bottom)
    clips = []
    for i, scene in enumerate(video.scenes):
        png = os.path.join(work, f"{video.id}_{i}.png")
        aiff = os.path.join(work, f"{video.id}_{i}.aiff")
        clip = os.path.join(work, f"{video.id}_{i}.mp4")
        frame = render_scene(video, i, background)
        frame.save(png)
        if i == 0:
            frame.resize((640, 360), Image.LANCZOS).save(
                os.path.join(out_dir, f"{video.id}.jpg"), quality=82)

        run(["say", "-v", voice, "-r", str(RATE), "-o", aiff, scene.narration or scene.caption])
        lead, tail = 0.5, 1.2  # sahne başında ve sonunda nefes payı
        duration = lead + audio_seconds(aiff) + tail
        fade = 0.45
        run([
            "ffmpeg", "-y", "-loop", "1", "-i", png, "-i", aiff,
            "-filter_complex",
            f"[1:a]adelay={int(lead * 1000)}:all=1,apad,atrim=0:{duration:.3f},"
            f"afade=t=out:st={duration - 0.3:.3f}:d=0.3,aresample=44100[a];"
            f"[0:v]fade=t=in:st=0:d={fade},fade=t=out:st={duration - fade:.3f}:d={fade},"
            f"format=yuv420p[v]",
            "-map", "[v]", "-map", "[a]", "-t", f"{duration:.3f}", "-r", "24",
            "-c:v", "libx264", "-tune", "stillimage", "-preset", "medium", "-crf", "28",
            "-c:a", "aac", "-b:a", "64k", "-ac", "1", clip,
        ])
        clips.append(clip)

    concat = os.path.join(work, f"{video.id}.txt")
    with open(concat, "w") as f:
        for clip in clips:
            f.write(f"file '{clip}'\n")
    out = os.path.join(out_dir, f"{video.id}.mp4")
    run(["ffmpeg", "-y", "-f", "concat", "-safe", "0", "-i", concat,
         "-c", "copy", "-movflags", "+faststart", out])
    return audio_seconds(out)


def main():
    wanted = set(sys.argv[1:])
    languages = wanted & LANGUAGES.keys() or LANGUAGES.keys()
    ids = wanted - LANGUAGES.keys()
    durations = {}
    with tempfile.TemporaryDirectory() as work:
        for language in sorted(languages):
            voice, videos = LANGUAGES[language]
            out_dir = os.path.join(OUT, language)
            os.makedirs(out_dir, exist_ok=True)
            for video in videos:
                if ids and video.id not in ids:
                    continue
                seconds = round(build(video, voice, out_dir, work))
                durations.setdefault(language, {})[video.id] = seconds
                size_kb = os.path.getsize(os.path.join(out_dir, f"{video.id}.mp4")) // 1024
                print(f"✓ {language}/{video.id}: {seconds} sn, {size_kb} KB", flush=True)
    print(json.dumps(durations))


if __name__ == "__main__":
    main()
