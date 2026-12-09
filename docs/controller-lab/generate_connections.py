#!/usr/bin/env python3
"""Generate seven exact, localized Controller Lab connection overviews.

Outputs new assets/connections-<locale>.png and editable SVG counterparts.
No website content, tutorial JSON, or shared asset index is modified.
"""

from __future__ import annotations

import hashlib
import json
import math
import re
from html import escape
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parent
ASSETS = ROOT / "assets"
WIDTH, HEIGHT, SCALE = 1600, 900, 2
SOURCE_REVISION = "28bf50853a9aae0611c938edeebf9d6e17409bf6"
SOURCE_BASE = "https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/" + SOURCE_REVISION + "/Utilities/LLAPI-Tool/"

COPY = {
    "en": {
        "title": "Controller Lab · Connection overview",
        "subtitle": "Follow the route for your controller and adapter.",
        "usb_source": "USB controller\nor USB adapter",
        "usb_port": "Normal USB port or hub",
        "native_heading": "Shared USER I/O — choose one native setup",
        "controllers": "Controller(s)", "controller": "Controller",
        "blisster_sub": "2 native players", "gpa_sub": "1 native player",
        "level": "LLAPI level shifter\n(required)",
        "snac": "Compatible SNAC adapter",
        "snac_sub": "Native player count depends on the adapter",
        "user_mode": "LLAPI or SNAC",
        "usb_note_title": "USB is independent",
        "usb_note": "Choose USB for P1, P2, or both.",
        "p2_note_title": "Native P2 depends on hardware",
        "p2_note": "If unavailable, P2 can still use USB (MiSTer).",
        "footer": "Logical connections only — not a wiring or pinout guide.",
        "user_footer": "USER I/O is a dedicated native interface, not a normal USB port.",
        "alt": "Controller Lab connection overview. USB controllers or USB adapters use a normal MiSTer USB port or hub. For the shared USER I/O interface, choose either BlisSTer with two native LLAPI players, GPA Advanced with a required LLAPI level shifter and one native player, or a compatible SNAC adapter. LLAPI and SNAC are alternatives. USB remains independent for P1 and P2; a native P2 that is unavailable can instead use USB.",
        "caption": "Logical connection overview: USB uses MiSTer USB; LLAPI or SNAC uses the shared USER I/O interface. Follow the hardware guide for the exact adapter, cables and power connections.",
    },
    "pt": {
        "title": "Controller Lab · Ligações",
        "subtitle": "Segue o percurso correspondente ao teu comando e adaptador.",
        "usb_source": "Comando USB\nou adaptador USB",
        "usb_port": "Porta USB normal ou hub",
        "native_heading": "USER I/O partilhado — escolhe uma configuração nativa",
        "controllers": "Comando(s)", "controller": "Comando",
        "blisster_sub": "2 jogadores nativos", "gpa_sub": "1 jogador nativo",
        "level": "Level shifter LLAPI\n(obrigatório)",
        "snac": "Adaptador SNAC compatível",
        "snac_sub": "O número de jogadores nativos depende do adaptador",
        "user_mode": "LLAPI ou SNAC",
        "usb_note_title": "USB é independente",
        "usb_note": "Escolhe USB para P1, P2 ou ambos.",
        "p2_note_title": "P2 nativo depende do hardware",
        "p2_note": "Se não estiver disponível, P2 pode usar USB (MiSTer).",
        "footer": "Apenas ligações lógicas — não é um guia de cablagem ou pinagem.",
        "user_footer": "USER I/O é uma interface nativa dedicada, não uma porta USB normal.",
        "alt": "Diagrama de ligações do Controller Lab. Comandos ou adaptadores USB ligam-se a uma porta USB normal ou hub do MiSTer. Na interface USER I/O partilhada, escolhe BlisSTer com dois jogadores LLAPI nativos, GPA Advanced com um level shifter LLAPI obrigatório e um jogador nativo, ou um adaptador SNAC compatível. LLAPI e SNAC são alternativas. USB mantém-se independente para P1 e P2; se P2 nativo não estiver disponível, pode usar USB.",
        "caption": "Esquema lógico das ligações: USB usa as portas USB do MiSTer; LLAPI ou SNAC usa a interface USER I/O partilhada. Segue o guia do hardware para o adaptador, os cabos e as ligações de alimentação exatos.",
    },
    "es": {
        "title": "Controller Lab · Conexiones",
        "subtitle": "Sigue la ruta correspondiente a tu mando y adaptador.",
        "usb_source": "Mando USB\no adaptador USB",
        "usb_port": "Puerto USB normal o hub",
        "native_heading": "USER I/O compartido — elige una configuración nativa",
        "controllers": "Mando(s)", "controller": "Mando",
        "blisster_sub": "2 jugadores nativos", "gpa_sub": "1 jugador nativo",
        "level": "Conversor de nivel\nLLAPI (necesario)",
        "snac": "Adaptador SNAC compatible",
        "snac_sub": "El número de jugadores nativos depende del adaptador",
        "user_mode": "LLAPI o SNAC",
        "usb_note_title": "USB es independiente",
        "usb_note": "Elige USB para P1, P2 o ambos.",
        "p2_note_title": "P2 nativo depende del hardware",
        "p2_note": "Si no está disponible, P2 puede usar USB (MiSTer).",
        "footer": "Solo conexiones lógicas: no es una guía de cableado ni de pines.",
        "user_footer": "USER I/O es una interfaz nativa dedicada, no un puerto USB normal.",
        "alt": "Diagrama de conexiones de Controller Lab. Los mandos o adaptadores USB utilizan un puerto USB normal o hub de MiSTer. Para la interfaz USER I/O compartida, elige BlisSTer con dos jugadores LLAPI nativos, GPA Advanced con un conversor de nivel LLAPI obligatorio y un jugador nativo, o un adaptador SNAC compatible. LLAPI y SNAC son alternativas. USB sigue siendo independiente para P1 y P2; si P2 nativo no está disponible, puede utilizar USB.",
        "caption": "Esquema lógico de conexiones: USB utiliza los puertos USB de MiSTer; LLAPI o SNAC utiliza la interfaz USER I/O compartida. Sigue la guía del hardware para el adaptador, los cables y las conexiones de alimentación concretos.",
    },
    "fr": {
        "title": "Controller Lab · Vue des connexions",
        "subtitle": "Suivez le parcours correspondant à votre manette et à votre adaptateur.",
        "usb_source": "Manette USB\nou adaptateur USB",
        "usb_port": "Port USB standard ou hub",
        "native_heading": "USER I/O partagé — choisissez une configuration native",
        "controllers": "Manette(s)", "controller": "Manette",
        "blisster_sub": "2 joueurs natifs", "gpa_sub": "1 joueur natif",
        "level": "Convertisseur de niveaux\nLLAPI (obligatoire)",
        "snac": "Adaptateur SNAC compatible",
        "snac_sub": "Le nombre de joueurs natifs dépend de l’adaptateur",
        "user_mode": "LLAPI ou SNAC",
        "usb_note_title": "USB reste indépendant",
        "usb_note": "Choisissez USB pour P1, P2 ou les deux.",
        "p2_note_title": "P2 natif dépend du matériel",
        "p2_note": "S’il est indisponible, P2 peut utiliser USB (MiSTer).",
        "footer": "Connexions logiques uniquement ; ce n’est pas un guide de câblage ou de brochage.",
        "user_footer": "USER I/O est une interface native dédiée, pas un port USB standard.",
        "alt": "Schéma des connexions de Controller Lab. Les manettes ou adaptateurs USB utilisent un port USB standard ou un hub MiSTer. Pour l’interface USER I/O partagée, choisissez BlisSTer avec deux joueurs LLAPI natifs, GPA Advanced avec le convertisseur de niveaux LLAPI obligatoire et un joueur natif, ou un adaptateur SNAC compatible. LLAPI et SNAC sont des alternatives. USB reste indépendant pour P1 et P2 ; un P2 natif indisponible peut utiliser USB.",
        "caption": "Vue logique des connexions : USB utilise les ports USB MiSTer ; LLAPI ou SNAC utilise l’interface USER I/O partagée. Suivez le guide matériel pour l’adaptateur, les câbles et les connexions d’alimentation exacts.",
    },
    "de": {
        "title": "Controller Lab · Anschlussübersicht",
        "subtitle": "Folge dem Anschlussweg für deinen Controller und Adapter.",
        "usb_source": "USB-Controller\noder USB-Adapter",
        "usb_port": "Normaler USB-Port oder Hub",
        "native_heading": "Gemeinsames USER I/O — eine native Konfiguration wählen",
        "controllers": "Controller", "controller": "Controller",
        "blisster_sub": "2 native Spieler", "gpa_sub": "1 nativer Spieler",
        "level": "LLAPI-Pegelwandler\n(erforderlich)",
        "snac": "Kompatibler SNAC-Adapter",
        "snac_sub": "Native Spielerzahl abhängig vom Adapter",
        "user_mode": "LLAPI oder SNAC",
        "usb_note_title": "USB bleibt unabhängig",
        "usb_note": "Wähle USB für P1, P2 oder beide.",
        "p2_note_title": "Nativer P2 hängt von der Hardware ab",
        "p2_note": "Ist er nicht verfügbar, kann P2 USB (MiSTer) nutzen.",
        "footer": "Nur logische Verbindungen — keine Verdrahtungs- oder Pinbelegungsanleitung.",
        "user_footer": "USER I/O ist eine eigene native Schnittstelle, kein normaler USB-Port.",
        "alt": "Anschlussübersicht für Controller Lab. USB-Controller oder USB-Adapter verwenden einen normalen MiSTer-USB-Port oder Hub. Für das gemeinsame USER I/O wählst du BlisSTer mit zwei nativen LLAPI-Spielern, GPA Advanced mit dem erforderlichen LLAPI-Pegelwandler und einem nativen Spieler oder einen kompatiblen SNAC-Adapter. LLAPI und SNAC sind Alternativen. USB bleibt für P1 und P2 unabhängig; ein nicht verfügbarer nativer P2 kann stattdessen USB nutzen.",
        "caption": "Logische Anschlussübersicht: USB verwendet MiSTer USB; LLAPI oder SNAC verwendet das gemeinsame USER I/O. Beachte die Hardware-Anleitung für den genauen Adapter sowie die Kabel- und Stromanschlüsse.",
    },
    "it": {
        "title": "Controller Lab · Collegamenti",
        "subtitle": "Segui il percorso adatto al tuo controller e adattatore.",
        "usb_source": "Controller USB\no adattatore USB",
        "usb_port": "Porta USB normale o hub",
        "native_heading": "USER I/O condiviso — scegli una configurazione nativa",
        "controllers": "Controller", "controller": "Controller",
        "blisster_sub": "2 giocatori nativi", "gpa_sub": "1 giocatore nativo",
        "level": "Convertitore di livello\nLLAPI (necessario)",
        "snac": "Adattatore SNAC compatibile",
        "snac_sub": "Il numero di giocatori nativi dipende dall’adattatore",
        "user_mode": "LLAPI o SNAC",
        "usb_note_title": "USB resta indipendente",
        "usb_note": "Scegli USB per P1, P2 o entrambi.",
        "p2_note_title": "P2 nativo dipende dall’hardware",
        "p2_note": "Se non è disponibile, P2 può usare USB (MiSTer).",
        "footer": "Solo collegamenti logici: non è una guida al cablaggio o alla piedinatura.",
        "user_footer": "USER I/O è un’interfaccia nativa dedicata, non una normale porta USB.",
        "alt": "Schema dei collegamenti di Controller Lab. I controller o adattatori USB utilizzano una normale porta USB o un hub MiSTer. Per l’interfaccia USER I/O condivisa, scegli BlisSTer con due giocatori LLAPI nativi, GPA Advanced con il convertitore di livello LLAPI obbligatorio e un giocatore nativo oppure un adattatore SNAC compatibile. LLAPI e SNAC sono alternative. USB resta indipendente per P1 e P2; se P2 nativo non è disponibile, può usare USB.",
        "caption": "Schema logico dei collegamenti: USB usa le porte USB di MiSTer; LLAPI o SNAC usa l’interfaccia USER I/O condivisa. Segui la guida hardware per l’adattatore, i cavi e i collegamenti di alimentazione specifici.",
    },
    "ja": {
        "title": "Controller Lab · 接続の全体像",
        "subtitle": "コントローラーとアダプターに合った接続経路を選びます。",
        "usb_source": "USBコントローラー\nまたはUSBアダプター",
        "usb_port": "通常のUSBポート／ハブ",
        "native_heading": "共有USER I/O — ネイティブ接続は以下のいずれか1つ",
        "controllers": "コントローラー", "controller": "コントローラー",
        "blisster_sub": "ネイティブ入力：2人", "gpa_sub": "ネイティブ入力：1人",
        "level": "LLAPIレベルシフター\n（必須）",
        "snac": "対応するSNACアダプター",
        "snac_sub": "ネイティブ入力の人数はアダプターによって異なります",
        "user_mode": "LLAPI または SNAC",
        "usb_note_title": "USBは独立して選択可能",
        "usb_note": "P1、P2、または両方にUSBを選択できます。",
        "p2_note_title": "ネイティブP2の有無はハードウェア次第",
        "p2_note": "利用できない場合も、P2はUSB (MiSTer)を選択できます。",
        "footer": "論理的な接続の概要です。配線図やピン配置図ではありません。",
        "user_footer": "USER I/Oは専用のネイティブ入力端子で、通常のUSBポートではありません。",
        "alt": "Controller Labの接続概要。USBコントローラーやUSBアダプターはMiSTerの通常のUSBポートまたはハブに接続します。共有USER I/Oでは、2人分のネイティブLLAPI入力に対応するBlisSTer、必須のLLAPIレベルシフターを使う1人用GPA Advanced、または対応するSNACアダプターのいずれかを選びます。LLAPIとSNACは同時に使えません。USBはP1とP2で独立して選択でき、ネイティブP2が利用できなくてもP2にUSBを使用できます。",
        "caption": "論理的な接続概要：USBはMiSTerのUSB端子を、LLAPIまたはSNACは共有USER I/Oを使用します。具体的なアダプター、ケーブル、電源の接続についてはハードウェアのガイドを確認してください。",
    },
}

COLORS = {
    "ink": "#20242E", "muted": "#515967", "line": "#CDD2D9", "white": "#FFFFFF",
    "usb": "#155F8B", "usb_bg": "#EDF6FC", "native": "#A41D59", "native_bg": "#FFF3F8",
    "snac": "#815311", "snac_bg": "#FFF6E7", "panel": "#F8F9FB", "arrow": "#5A6574",
}

FONT_FILES = {
    "latin": {False: "/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf", True: "/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf"},
    "ja": {False: "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc", True: "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc"},
}


class Canvas:
    def __init__(self, locale: str, words: dict[str, str]):
        self.locale, self.words = locale, words
        self.image = Image.new("RGB", (WIDTH*SCALE, HEIGHT*SCALE), COLORS["white"])
        self.draw = ImageDraw.Draw(self.image)
        self.svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{WIDTH}" height="{HEIGHT}" viewBox="0 0 {WIDTH} {HEIGHT}" role="img" aria-labelledby="title desc" xml:lang="{locale}">', f'<title id="title">{escape(words["title"])}</title>', f'<desc id="desc">{escape(words["alt"])}</desc>', '<rect width="1600" height="900" fill="#FFFFFF"/>']
        self.font_cache = {}
        self.text_boxes = []

    def font(self, size: int, bold=False):
        key = (size, bold)
        if key not in self.font_cache:
            path = FONT_FILES["ja" if self.locale == "ja" else "latin"][bold]
            self.font_cache[key] = ImageFont.truetype(path, size*SCALE, index=0)
        return self.font_cache[key]

    def rect(self, bounds, fill, stroke=None, radius=12, stroke_width=2):
        x,y,w,h = bounds
        self.draw.rounded_rectangle((x*SCALE,y*SCALE,(x+w)*SCALE,(y+h)*SCALE), radius=radius*SCALE, fill=fill, outline=stroke, width=stroke_width*SCALE)
        self.svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{radius}" fill="{fill}" stroke="{stroke or "none"}" stroke-width="{stroke_width}"/>')

    def line(self, points, color, width=3, arrow=False):
        self.draw.line([(x*SCALE,y*SCALE) for x,y in points], fill=color, width=width*SCALE, joint="curve")
        ps = " ".join(f"{x},{y}" for x,y in points)
        self.svg.append(f'<polyline points="{ps}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linejoin="round" stroke-linecap="round"/>')
        if arrow:
            (x0,y0),(x1,y1) = points[-2:]
            ang=math.atan2(y1-y0,x1-x0)
            length=11;half=5.5
            coords=[(x1,y1),(x1-length*math.cos(ang)+half*math.sin(ang),y1-length*math.sin(ang)-half*math.cos(ang)),(x1-length*math.cos(ang)-half*math.sin(ang),y1-length*math.sin(ang)+half*math.cos(ang))]
            self.draw.polygon([(x*SCALE,y*SCALE) for x,y in coords],fill=color)
            self.svg.append(f'<polygon points="{" ".join(f"{x:.2f},{y:.2f}" for x,y in coords)}" fill="{color}"/>')

    def wrapped(self, value, font, max_width):
        lines=[]
        for paragraph in value.split("\n"):
            tokens=list(paragraph) if self.locale=="ja" else paragraph.split(" ")
            current=""
            for token in tokens:
                candidate=current + ("" if self.locale=="ja" or not current else " ") + token
                if self.draw.textlength(candidate,font=font) > max_width*SCALE and current:
                    lines.append(current);current=token
                else:
                    current=candidate
            lines.append(current)
        return lines

    def text(self, value, bounds, size=26, bold=False, color=None, align="center", max_lines=2, min_size=18):
        x,y,w,h=bounds;color=color or COLORS["ink"]
        for actual_size in range(size,min_size-1,-1):
            font=self.font(actual_size,bold)
            lines=self.wrapped(value,font,w)
            line_h=actual_size*1.35
            if len(lines)<=max_lines and len(lines)*line_h<=h+1:
                break
        else:
            raise ValueError(f"Text cannot fit {self.locale}: {value!r} in {bounds}")
        ascent,_=font.getmetrics()
        # Pillow's baseline anchor and SVG baseline share the same position.
        block_h=len(lines)*line_h
        top=y+(h-block_h)/2
        family="Noto Sans CJK JP" if self.locale=="ja" else "Noto Sans"
        max_measured=0
        for i,line in enumerate(lines):
            width=self.draw.textlength(line,font=font)/SCALE
            max_measured=max(max_measured,width)
            tx=x+(w-width)/2 if align=="center" else x
            baseline=top+i*line_h+actual_size*1.05
            self.draw.text((round(tx*SCALE),round(baseline*SCALE)),line,font=font,fill=color,anchor="ls")
            self.svg.append(f'<text x="{tx:.2f}" y="{baseline:.2f}" font-family="{family}, sans-serif" font-size="{actual_size}" font-weight="{700 if bold else 400}" fill="{color}">{escape(line)}</text>')
        assert max_measured<=w+0.5,(self.locale,value,max_measured,w)
        self.text_boxes.append({"text":value,"bounds":bounds,"font_size":actual_size,"lines":len(lines),"max_width":round(max_measured,2)})

    def badge(self,label,x,y,color,bg):
        self.rect((x,y,112,37),bg,color,radius=18,stroke_width=2)
        self.text(label,(x+8,y+1,96,34),size=22,bold=True,color=color,max_lines=1)

    def node(self, bounds, label, sub=None, border=None, fill=None, title_size=27):
        x,y,w,h=bounds
        self.rect(bounds,fill or COLORS["white"],border or COLORS["line"],radius=10)
        if sub:
            self.text(label,(x+14,y+7,w-28,34),size=title_size,bold=True,max_lines=1,min_size=20)
            self.text(sub,(x+12,y+42,w-24,h-47),size=21,color=COLORS["muted"],max_lines=1,min_size=17)
        else:
            self.text(label,(x+14,y+7,w-28,h-14),size=title_size,bold=True,max_lines=2,min_size=20)

    def save(self):
        png=ASSETS/f"connections-{self.locale}.png"
        svg=ASSETS/f"connections-{self.locale}.svg"
        self.image.resize((WIDTH,HEIGHT),Image.Resampling.LANCZOS).save(png,optimize=True,dpi=(144,144))
        self.svg.append("</svg>")
        svg.write_text("\n".join(self.svg)+"\n",encoding="utf-8")
        return {"locale":self.locale,"png":png.name,"svg":svg.name,"width":WIDTH,"height":HEIGHT,"alt":self.words["alt"],"caption":self.words["caption"],"png_sha256":hashlib.sha256(png.read_bytes()).hexdigest(),"png_bytes":png.stat().st_size,"svg_sha256":hashlib.sha256(svg.read_bytes()).hexdigest(),"minimum_font_size":min(t["font_size"] for t in self.text_boxes),"text_layout":self.text_boxes}


def build(locale, words):
    c=Canvas(locale,words)
    c.text(words["title"],(56,29,1488,57),size=42,bold=True,align="left",max_lines=1,min_size=34)
    c.text(words["subtitle"],(58,91,1480,39),size=25,color=COLORS["muted"],align="left",max_lines=1)

    # USB uses its own ordinary USB route, independently of native USER I/O.
    c.rect((56,158,1090,108),COLORS["usb_bg"],radius=15)
    c.badge("USB",81,193,COLORS["usb"],COLORS["white"])
    c.node((225,176,440,72),words["usb_source"],border=COLORS["usb"],title_size=25)
    c.line([(665,212),(1250,212)],COLORS["usb"],width=4,arrow=True)
    c.node((1250,158,294,108),"MiSTer USB",words["usb_port"],border=COLORS["usb"],fill=COLORS["usb_bg"],title_size=28)

    # All three native rows are choices, not simultaneously active connections.
    c.rect((56,296,1090,382),COLORS["panel"],COLORS["line"],radius=15)
    c.text(words["native_heading"],(80,309,1043,40),size=25,bold=True,align="left",max_lines=1,min_size=21)
    rows=[(362,"LLAPI",COLORS["native"],COLORS["native_bg"]),(468,"LLAPI",COLORS["native"],COLORS["native_bg"]),(574,"SNAC",COLORS["snac"],COLORS["snac_bg"])]
    for top,label,color,bg in rows:
        c.badge(label,81,top+19,color,bg)
        c.node((225,top,205,76),words["controllers"] if top==362 else words["controller"],title_size=25)
        c.line([(430,top+38),(480,top+38)],COLORS["arrow"],arrow=True)
    c.node((480,362,600,76),"BlisSTer",words["blisster_sub"],border=COLORS["native"],title_size=28)
    c.node((480,468,242,76),"GPA Advanced",words["gpa_sub"],border=COLORS["native"],title_size=25)
    c.line([(722,506),(780,506)],COLORS["arrow"],arrow=True)
    c.node((780,468,300,76),words["level"],border=COLORS["native"],title_size=24)
    c.node((480,574,600,76),words["snac"],words["snac_sub"],border=COLORS["snac"],title_size=27)

    # A common bus spine leads to the shared USER I/O endpoint. The heading,
    # endpoint and captions explicitly communicate exclusive alternatives.
    for cy in [400,506,612]:
        c.line([(1080,cy),(1192,cy)],COLORS["arrow"],width=3)
    c.line([(1192,400),(1192,612)],COLORS["arrow"],width=3)
    c.line([(1192,506),(1250,506)],COLORS["arrow"],width=4,arrow=True)
    c.node((1250,452,294,108),"MiSTer USER I/O",words["user_mode"],border=COLORS["native"],fill=COLORS["native_bg"],title_size=27)

    # Two plain-language notes complete the independent USB / native P2 model.
    c.rect((56,714,684,104),COLORS["usb_bg"],radius=12)
    c.text(words["usb_note_title"],(77,725,642,32),size=25,bold=True,color=COLORS["usb"],align="left",max_lines=1,min_size=22)
    c.text(words["usb_note"],(77,764,642,37),size=23,align="left",max_lines=1,min_size=20)
    c.rect((764,714,780,104),COLORS["native_bg"],radius=12)
    c.text(words["p2_note_title"],(785,725,738,32),size=25,bold=True,color=COLORS["native"],align="left",max_lines=1,min_size=21)
    c.text(words["p2_note"],(785,764,738,37),size=23,align="left",max_lines=1,min_size=20)
    c.text(words["footer"],(58,838,1480,25),size=20,color=COLORS["muted"],align="left",max_lines=1)
    c.text(words["user_footer"],(58,865,1480,25),size=20,color=COLORS["muted"],align="left",max_lines=1)
    return c.save()


def main():
    ASSETS.mkdir(exist_ok=True)
    records=[build(locale,words) for locale,words in COPY.items()]
    manifest={
        "artifact":"Controller Lab localized connection overviews",
        "kind":"exact logical diagram, not generated imagery or hardware pinout",
        "source_revision":SOURCE_REVISION,
        "sources":[SOURCE_BASE+"README.md",SOURCE_BASE+"docs/ADAPTERS.md",SOURCE_BASE+"docs/SNAC.md"],
        "fonts":{"latin":"Noto Sans Regular/Bold","japanese":"Noto Sans CJK JP Regular/Bold, TTC index 0"},
        "routing_contract":{
            "usb":"USB controller or USB adapter to normal MiSTer USB port/hub; independent per player",
            "blisster":"Controller(s) to BlisSTer to shared MiSTer USER I/O; two native LLAPI players",
            "gpa":"Controller to GPA Advanced to required LLAPI level shifter to shared USER I/O; one native player",
            "snac":"Controller to compatible SNAC adapter to shared USER I/O; native capacity depends on protocol and adapter",
            "native_exclusivity":"LLAPI and SNAC are alternative USER I/O owners; never simultaneously active",
            "p2":"Native availability depends on hardware; P2 can independently use MiSTer USB",
            "not_asserted":["automatic physical cable detection","ordinary USB protocol on USER I/O","power wiring","pin numbers","all adapters compatible","physical hardware qualification"]
        },
        "validation":{"locales":list(COPY),"text_fits_all_bounds":True,"explicit_native_alternatives":True,"separate_usb_endpoint":True,"no_physical_pinout_or_power_claims":True},
        "assets":records,
    }
    (ASSETS/"connections-manifest.json").write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(json.dumps({"created":[{"locale":r["locale"],"png":r["png"],"svg":r["svg"],"bytes":r["png_bytes"],"minimum_font":r["minimum_font_size"]} for r in records],"dimensions":[WIDTH,HEIGHT]},ensure_ascii=False))


if __name__=="__main__":
    main()
