#!/usr/bin/env python3
"""Generate original Controller Lab diagrams, indexed ROMs and their contract.

Copyright (c) 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
No photographs, traced bitmap artwork or vendor logos are embedded. Each body
is an original, deliberately simplified technical illustration of a family.
Artwork is independent of the evidence used to map incoming controller bits.
Only the latter may authorize a live highlight in the renderer.
"""
from __future__ import annotations

import argparse
import hashlib
import io
import json
import struct
import sys
import zlib
from pathlib import Path

from PIL import Image, ImageDraw, __version__ as PILLOW_VERSION

ROOT = Path(__file__).resolve().parents[1]
WIDTH, HEIGHT, ART_COUNT = 160, 64, 88
REQUIRED_PILLOW = '13.0.0'
UNBOUND = 32


def pixel_mif(values):
    """Equivalent Quartus initialization without per-texel HDL initializers."""
    if len(values) != ART_COUNT * WIDTH * HEIGHT or any(v >= 32 for v in values):
        raise ValueError('Invalid five-bit atlas values')
    lines = ['WIDTH = 5;', f'DEPTH = {len(values)};',
             'ADDRESS_RADIX = HEX;', 'DATA_RADIX = BIN;', 'CONTENT BEGIN']
    first = 0
    while first < len(values):
        end = first + 1
        while end < len(values) and values[end] == values[first]:
            end += 1
        address = f'{first:05X}' if end == first + 1 else f'[{first:05X}..{end-1:05X}]'
        lines.append(f'    {address} : {values[first]:05b};')
        first = end
    lines.append('END;')
    return ('\n'.join(lines) + '\n').encode('ascii')


MIT = """Copyright (c) 2026 Ricardo Saraiva

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
"""

# Original 3x5 lettering. No host fonts: output is the same on CI and locally.
GLYPHS = {
    ' ': (0,0,0,0,0), 'A': (2,5,7,5,5), 'B': (6,5,6,5,6),
    'C': (3,4,4,4,3), 'D': (6,5,5,5,6), 'E': (7,4,6,4,7),
    'F': (7,4,6,4,4), 'G': (3,4,5,5,3), 'H': (5,5,7,5,5),
    'I': (7,2,2,2,7), 'J': (1,1,1,5,2), 'K': (5,5,6,5,5),
    'L': (4,4,4,4,7), 'M': (5,7,7,5,5), 'N': (5,7,7,7,5),
    'O': (2,5,5,5,2), 'P': (6,5,6,4,4), 'Q': (2,5,5,3,1),
    'R': (6,5,6,5,5), 'S': (3,4,2,1,6), 'T': (7,2,2,2,2),
    'U': (5,5,5,5,7), 'V': (5,5,5,5,2), 'W': (5,5,7,7,5),
    'X': (5,5,2,5,5), 'Y': (5,5,2,2,2), 'Z': (7,1,2,4,7),
    '0': (7,5,5,5,7), '1': (2,6,2,2,7), '2': (6,1,2,4,7),
    '3': (6,1,2,1,6), '4': (5,5,7,1,1), '5': (7,4,6,1,6),
    '6': (3,4,6,5,2), '7': (7,1,2,2,2), '8': (2,5,2,5,2),
    '9': (2,5,3,1,6), '-': (0,0,7,0,0), '+': (0,2,7,2,0),
    '/': (1,1,2,4,4), ':': (0,2,0,2,0), '.': (0,0,0,0,2),
    '*': (0,5,2,5,0), '#': (5,7,5,7,5), '?': (6,1,2,0,2),
    '=': (0,7,0,7,0), '_': (0,0,0,0,7), '(': (1,2,2,2,1),
    ')': (4,2,2,2,4), ',': (0,0,0,2,4), '<': (1,2,4,2,1),
    '>': (4,2,1,2,4), '[': (3,2,2,2,3), ']': (6,2,2,2,6),
}


def lettering(image, xy, text, color, scale=1):
    draw = ImageDraw.Draw(image)
    x, y = xy
    for ch in str(text).upper():
        for row, bits in enumerate(GLYPHS.get(ch, GLYPHS['?'])):
            for col in range(3):
                if bits & (4 >> col):
                    draw.rectangle((x+col*scale, y+row*scale,
                                    x+(col+1)*scale-1, y+(row+1)*scale-1), fill=color)
        x += 4*scale


PALETTES = {
    'grey': ['000000','26303C','C1C7CD','8994A1','F4F2E9','FAF9F1','C95C68','3D4856'],
    'black': ['000000','20252D','454B56','343A45','687281','E9ECEF','C96365','17222C'],
    'cream': ['000000','625F59','DFD9BE','B8AF93','F6F0D8','353B41','A34443','67665C'],
    'white': ['000000','7A8490','E2E5E5','B6C0C7','FAFAEF','283642','389698','45545E'],
    'purple': ['000000','202637','655583','423959','A398B2','EEEDE3','6CB38A','273443'],
    'red': ['000000','542B30','A14147','792F35','D9B769','F0E7CB','C9B26C','3E3540'],
    'orange': ['000000','4C3430','CF6D40','98482E','F1C295','222B34','E1A04D','4B3B33'],
    'blue': ['000000','162735','52778E','304B60','A2BEC9','F1F4EE','CB7793','213544'],
    'wood': ['000000','45392E','9D7956','6E543D','C5A883','E9DFCA','CD5C38','302F2B'],
}


class Art:
    def __init__(self, number, theme='grey'):
        self.number = number
        self.palette = PALETTES[theme].copy()
        self.image = Image.new('L', (WIDTH, HEIGHT), 0)
        self.draw = ImageDraw.Draw(self.image)
        self.controls = []
        self.axes = []
        self.zone_idle_palette = [7] * 24
        self.shell_snapshot = None
        self.legends = []

    def theme(self, name):
        self.palette = PALETTES[name].copy()

    def rect(self, box, fill=2, outline=None, radius=0):
        if not self.controls and fill == 2 and outline == 1:
            outline = 3
        if radius:
            self.draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline)
        else:
            self.draw.rectangle(box, fill=fill, outline=outline)

    def ellipse(self, box, fill=2, outline=1):
        if not self.controls and fill == 2 and outline == 1:
            outline = 3
        self.draw.ellipse(box, fill=fill, outline=outline)

    def poly(self, points, fill=2, outline=1):
        # Round casing geometry while it is still separate from input zones.
        # D-pads, legends, cutouts and the deliberately rectangular families
        # retain their own geometry and are never filtered as indexed pixels.
        if not self.controls and fill == 2 and outline == 1 and len(points) >= 6:
            self.shell(points, fill=fill, outline=3)
            return
        self.draw.polygon(points, fill=fill, outline=outline)

    def path(self, commands, fill=2, outline=3):
        """Rasterize source-defined curves directly into the native atlas.

        Curve evaluation uses fixed integer subdivisions, not a resampled
        RGB image. Every output pixel is still an exact material/zone index.
        The FPGA reads the same 160 x 64 x 5-bit ROM layout as before.
        """
        points = []
        current = origin = None
        steps = 24
        for command in commands:
            operation, *values = command
            if any(type(value) is not int for value in values):
                raise ValueError('Controller paths require integer control points')
            if operation == 'M':
                if points:
                    raise ValueError('Only one closed contour per controller path')
                current = origin = tuple(values)
                points.append(current)
            elif operation == 'L' and current is not None:
                current = tuple(values)
                points.append(current)
            elif operation in ('C', 'Q') and current is not None:
                controls = [current] + [tuple(values[i:i+2]) for i in range(0, len(values), 2)]
                order = 3 if operation == 'C' else 2
                if len(controls) != order + 1:
                    raise ValueError('Invalid controller curve')
                denominator = steps ** order
                for step in range(1, steps + 1):
                    left = steps - step
                    weights = ((left ** 3, 3 * left * left * step,
                                3 * left * step * step, step ** 3) if order == 3 else
                               (left * left, 2 * left * step, step * step))
                    points.append(tuple((sum(weight * point[axis] for weight, point in
                                             zip(weights, controls)) + denominator // 2) // denominator
                                        for axis in (0, 1)))
                current = controls[-1]
            elif operation == 'Z' and origin is not None:
                points.append(origin)
                current = origin
            else:
                raise ValueError(f'Unsupported controller path command: {command}')
        if len(points) < 3:
            raise ValueError('A controller path needs a closed contour')
        self.draw.polygon(points, fill=fill, outline=outline)

    def shell(self, points, fill=2, outline=3):
        """Smooth casing transitions without changing any input geometry."""
        if len(points) < 5:
            self.draw.polygon(points, fill=fill, outline=outline)
            return
        entries = [tuple((62 * point[axis] + 38 * points[i-1][axis] + 50) // 100
                         for axis in (0, 1)) for i, point in enumerate(points)]
        exits = [tuple((62 * point[axis] + 38 * points[(i+1) % len(points)][axis] + 50) // 100
                       for axis in (0, 1)) for i, point in enumerate(points)]
        commands = [('M', *entries[0])]
        for i, point in enumerate(points):
            commands += [('L', *entries[i]), ('Q', *point, *exits[i])]
        self.path(commands + [('Z',)], fill=fill, outline=outline)

    def line(self, points, fill=1, width=1):
        self.draw.line(points, fill=fill, width=width)

    def text(self, x, y, value, color=5):
        lettering(self.image, (x, y), value, color)

    def cable(self, x=80, bottom=8):
        # Family illustrations focus on the casing and active controls. The
        # connection type is already identified by the surrounding dashboard.
        pass

    def zone(self, control):
        if control is None or control == UNBOUND:
            return 7
        if not 0 <= control < 32:
            raise ValueError(f'Art {self.number}: invalid canonical control {control}')
        if control not in self.controls:
            if len(self.controls) == 24:
                raise ValueError(f'Art {self.number}: exceeds 24 control zones')
            self.controls.append(control)
            if self.shell_snapshot is None:
                # This is geometry captured before the first live input zone,
                # not an imported/processed preview PNG.
                self.shell_snapshot = self.image.copy()
        return 8+self.controls.index(control)

    def static_stroke(self, operation, *args, **kwargs):
        """Shade existing static geometry without repainting a live zone."""
        layer = Image.new('L', (WIDTH, HEIGHT), 0)
        getattr(ImageDraw.Draw(layer), operation)(*args, **kwargs)
        bounds = layer.getbbox()
        if bounds is None:
            return
        dst, src = self.image.load(), layer.load()
        for y in range(bounds[1], bounds[3]):
            for x in range(bounds[0], bounds[2]):
                if src[x, y] and 0 < dst[x, y] < 8:
                    dst[x, y] = src[x, y]

    def rim(self, box):
        # A short, single-pixel lip keeps circular controls legible without
        # the heavy full-ring bevels used by the earlier artwork.
        self.static_stroke('arc', box, 205, 250, fill=3, width=1)

    def button(self, x, y, r, control=None, label='', ring=1):
        self.ellipse((x-r-1,y-r-1,x+r+1,y+r+1), ring, ring)
        self.ellipse((x-r,y-r,x+r,y+r), self.zone(control), ring)
        self.rim((x-r-1,y-r-1,x+r+1,y+r+1))
        if label:
            xy = (x-(len(label)*4-1)//2, y-2)
            self.text(*xy, label)
            self.legends.append((xy, label, control))

    def pill(self, x, y, w, h, control=None, label=''):
        self.rect((x,y,x+w-1,y+h-1), self.zone(control), 1, min(3,h//2))
        self.static_stroke('line', [(x+1,y),(x+w-2,y)], fill=4)
        self.static_stroke('line', [(x+1,y+h-1),(x+w-2,y+h-1)], fill=3)
        if label and w >= len(label)*4+1 and h >= 7:
            xy=(x+(w-len(label)*4+1)//2,y+(h-5)//2)
            self.text(*xy,label)
            self.legends.append((xy,label,control))

    def dpad(self, x, y, r=10, arm=3, roles=(0,1,2,3)):
        self.poly([(x-arm-1,y-r-1),(x+arm+1,y-r-1),(x+arm+1,y-arm-1),
                   (x+r+1,y-arm-1),(x+r+1,y+arm+1),(x+arm+1,y+arm+1),
                   (x+arm+1,y+r+1),(x-arm-1,y+r+1),(x-arm-1,y+arm+1),
                   (x-r-1,y+arm+1),(x-r-1,y-arm-1),(x-arm-1,y-arm-1)], 1)
        self.rect((x+arm,y-arm,x+r,y+arm),self.zone(roles[0]))
        self.rect((x-r,y-arm,x-arm,y+arm),self.zone(roles[1]))
        self.rect((x-arm,y+arm,x+arm,y+r),self.zone(roles[2]))
        self.rect((x-arm,y-r,x+arm,y-arm),self.zone(roles[3]))
        self.rect((x-arm+1,y-arm+1,x+arm-1,y+arm-1),3)
        self.static_stroke('line', [(x-arm,y-r-1),(x+arm,y-r-1)], fill=4)
        self.static_stroke('line', [(x-r-1,y-arm),(x-r-1,y+arm)], fill=4)
        self.static_stroke('line', [(x-arm,y+r+1),(x+arm,y+r+1)], fill=3)

    def disc(self, x, y, r=9, roles=(0,1,2,3)):
        self.ellipse((x-r-1,y-r-1,x+r+1,y+r+1),3,1)
        for start,end,role in ((-40,40,roles[0]),(140,220,roles[1]),
                               (50,130,roles[2]),(230,310,roles[3])):
            self.draw.pieslice((x-r,y-r,x+r,y+r),start,end,fill=self.zone(role))
        self.ellipse((x-3,y-3,x+3,y+3),3,1)
        self.rim((x-r-1,y-r-1,x+r+1,y+r+1))

    def axis(self, x, y, radius=7, x_axis=0, y_axis=1, click=None, ring=True):
        if len(self.axes) == 2:
            raise ValueError(f'Art {self.number}: exceeds two axis markers')
        if ring:
            self.ellipse((x-radius-2,y-radius-2,x+radius+2,y+radius+2),3,1)
            self.ellipse((x-radius,y-radius,x+radius,y+radius),self.zone(click),1)
            self.ellipse((x-2,y-2,x+2,y+2),4,4)
            self.rim((x-radius-2,y-radius-2,x+radius+2,y+radius+2))
        self.axes.append(dict(x=x,y=y,radius=radius,x_axis=x_axis,y_axis=y_axis,click=click))

    def keypad(self, x, y, w=37, h=28):
        cw,ch=w//3,h//4
        for index,label in enumerate('123456789*0#'):
            bx,by=x+(index%3)*cw,y+(index//3)*ch
            self.pill(bx,by,cw-1,ch-1,20+index)
            if ch >= 7:
                self.text(bx+(cw-4)//2,by+(ch-6)//2,label)

    def faces(self, x, y, gap=9, r=5, labels=('B','A','Y','X'), roles=(4,5,6,7)):
        for dx,dy,control,label in zip((0,gap,-gap,0),(gap,0,0,-gap),roles,labels):
            self.button(x+dx,y+dy,r,control,label)

    def six(self, x=98, y=37, dx=15, dy=-3, lower=('A','B','C'),upper=('X','Y','Z'), three=False):
        for i,control in enumerate((4,5,16)):
            self.button(x+dx*i,y+dy*i,5,control,lower[i])
        if not three:
            for i,control in enumerate((6,7,17)):
                self.button(x+dx*i,y-15+dy*i,4,control,upper[i])

    def shoulders(self, left=28, right=115, top=5, triggers=False):
        self.pill(left,top,20,5,8)
        self.pill(right,top,20,5,9)
        if triggers:
            self.pill(left,top-5,20,4,14)
            self.pill(right,top-5,20,4,15)

    def finish(self):
        """Use a quiet one-pixel casing edge and preserve every live zone."""
        shell = self.shell_snapshot if self.shell_snapshot is not None else self.image.copy()
        before = self.image.tobytes()
        src, dst = shell.load(), self.image.load()
        bounds = shell.getbbox()
        if bounds:
            def inside(x, y):
                return 0 <= x < WIDTH and 0 <= y < HEIGHT and src[x, y] != 0
            for y in range(bounds[1], bounds[3]):
                for x in range(bounds[0], bounds[2]):
                    # Preserve controls, printed legends and later geometry.
                    if dst[x, y] not in (2, 3) or dst[x, y] != src[x, y]:
                        continue
                    if not inside(x, y-1):
                        dst[x, y] = 4
                    elif not inside(x, y+1):
                        dst[x, y] = 3

        # A separate idle palette selector leaves all 24 canonical zone masks
        # intact while allowing physically distinct button materials.
        colored = self.number in (3, 4, 10, 11, 12, 16, 26, 29, 57, 68, 83)
        if colored:
            psx_family = self.number in (10, 11, 57, 83)
            self.palette = ['F4F2E9','26323F','D4D5D6','A5A9B0',
                            'D65A63','4BAA78','497BC4',
                            'B77FA7' if psx_family else 'E7C35C']
            if self.number == 11:
                self.palette[1:4] = ['15212D','4C5B6B','2B3D4E']
            elif self.number in (16,26):
                self.palette[1:4] = ['151F2B','455361','293542']
            elif self.number in (29,68):
                # The grey Start cap shares this entry with the casing.
                self.palette[3] = '8794A0'
            static_map = {0:0, 1:1, 2:2, 3:3, 4:2, 5:2, 6:4, 7:1}
            if self.number in (29,68):
                static_map[5] = 1  # Dark ink on a light Dreamcast casing.
            for y in range(HEIGHT):
                for x in range(WIDTH):
                    if dst[x, y] < 8:
                        dst[x, y] = static_map[dst[x, y]]
            idle = {control:1 for control in self.controls}
            if self.number in (3, 4):
                idle.update({4:7, 5:4, 6:5, 7:6})  # B/A/Y/X
            elif self.number == 12:
                idle.update({11:4, 4:5, 5:6, 16:7, 6:7, 7:7, 17:7})
            elif self.number == 16:
                idle.update({4:4, 5:7, 6:5, 7:6})  # Neo Geo A/B/C/D.
            elif self.number == 26:
                idle.update({4:4, 5:6, 6:5, 7:7})  # CD32 red/blue/green/yellow.
            elif self.number in (29,68):
                idle.update({4:5, 5:4, 6:6, 7:7, 11:3})  # Dreamcast A/B/X/Y.
            for slot, control in enumerate(self.controls):
                self.zone_idle_palette[slot] = idle[control]
            # Repaint only the exact existing legend pixels. No input zone is
            # shrunk, shifted or replaced by a decorative mark.
            for xy, label, control in self.legends:
                ink = ({4:6, 5:4, 6:7, 7:5}.get(control,2) if psx_family else
                       1 if idle.get(control) in (5,7) else 2)
                layer = Image.new('L',(WIDTH,HEIGHT),0)
                lettering(layer,xy,label,ink)
                mark=layer.load()
                for y in range(max(0,xy[1]), min(HEIGHT,xy[1]+5)):
                    for x in range(max(0,xy[0]), min(WIDTH,xy[0]+len(label)*4)):
                        if mark[x,y] and before[y*WIDTH+x] < 8:
                            dst[x,y]=mark[x,y]
            if psx_family:
                # The triangle uses the same original outline geometry.
                self.static_stroke('polygon', [(124,16),(121,21),(127,21)],
                                   fill=None, outline=5)
        elif self.number == 13:
            # One purple material and its light/shadow planes leave room for
            # the large green A, small red B, grey caps and yellow C stick.
            self.palette = ['EEEDE3','202637','655583','A398B2',
                            '6CB38A','C95C65','DDC35D','A8AFC0']
            static_map = {0:0, 1:1, 2:2, 3:1, 4:3, 5:7, 6:4, 7:7}
            for y in range(HEIGHT):
                for x in range(WIDTH):
                    if dst[x,y] < 8:
                        old = dst[x,y]
                        # The second existing axis cap is static geometry;
                        # its live position marker still comes from the RTL.
                        in_c_cap = (x-101)**2+(y-46)**2 <= 7**2
                        dst[x,y] = 6 if old == 7 and in_c_cap else static_map[old]
            idle = {control:1 for control in self.controls}
            idle.update({0:7, 1:7, 2:7, 3:7, 5:4, 4:5, 6:7, 7:7,
                         8:7, 9:7, 11:7, 17:3})
            for slot, control in enumerate(self.controls):
                self.zone_idle_palette[slot] = idle[control]
            # Keep the existing C and face legends legible on bright caps.
            legends=[((100,44),'C',1)]+[(xy,label,1 if idle.get(control) in (4,7) else 7)
                                        for xy,label,control in self.legends]
            for xy,label,ink in legends:
                layer = Image.new('L',(WIDTH,HEIGHT),0)
                lettering(layer,xy,label,ink)
                mark=layer.load()
                for y in range(max(0,xy[1]),min(HEIGHT,xy[1]+5)):
                    for x in range(max(0,xy[0]),min(WIDTH,xy[0]+len(label)*4)):
                        if mark[x,y] and before[y*WIDTH+x] < 8:
                            dst[x,y] = ink
        else:
            # Two-color families need no palette remap. These are existing
            # physical face/fire zones, never inferred device bindings.
            accent_roles = {
                2:{4:6,5:6}, 22:{4:6,5:6}, 24:{4:6},
                32:{4:6,5:6}, 66:{4:3,5:3}, 73:{4:6,5:6},
            }.get(self.number,{})
            for slot,control in enumerate(self.controls):
                if control in accent_roles:
                    self.zone_idle_palette[slot] = accent_roles[control]
        after = self.image.tobytes()
        if any((old if old >= 8 else 0) != (new if new >= 8 else 0)
               for old,new in zip(before,after)):
            raise ValueError(f'Art {self.number}: static styling changed a control zone')


def psx(a, digital=False, alternate=False):
    a.theme('black' if a.number==11 else 'grey')
    a.cable(80,13)
    a.rect((24,2,50,18),2,3,6); a.rect((110,2,136,18),2,3,6)
    # Soft round shoulders and tapered grips, with separate thumbstick pods.
    # The casing changes independently of every original input-zone pixel.
    a.path([('M',38,10),('C',22,8,16,17,14,30),('L',10,47),
            ('C',8,56,14,61,23,61),('C',31,61,36,52,43,43),
            ('C',47,37,52,39,58,40),('L',102,40),
            ('C',108,39,113,37,117,43),('C',124,52,129,61,137,61),
            ('C',146,61,152,56,150,47),('L',146,30),
            ('C',144,17,138,8,122,10),('C',114,10,109,13,104,16),
            ('L',56,16),('C',51,13,46,10,38,10),('Z',)])
    a.ellipse((16,12,60,48),2,3); a.ellipse((100,12,144,48),2,3)
    if not digital:
        a.ellipse((51,34,73,56),2,3); a.ellipse((87,34,109,56),2,3)
    a.shoulders(26,114,7,True)
    a.dpad(37,30,10,3)
    a.faces(124,29,10,5,('X','O','[]',''))
    # Triangle is drawn directly; the miniature font has no branded glyphs.
    a.shell([(124,16),(121,21),(127,21)],None,5)
    a.pill(65,24,12,5,10); a.pill(84,23,11,7,11,'>')
    if not digital:
        a.axis(62,45,7,0,1,12); a.axis(98,45,7,3,4,13)
        a.pill(75,35,10,5,18)
        if alternate:
            a.ellipse((58,41,66,49),3,4); a.ellipse((94,41,102,49),3,4)
    else:
        a.text(65,34,'DIGITAL',3)


def nes(a, famicom=False):
    a.theme('red' if famicom else 'grey'); a.cable(80,13)
    a.rect((12,12,147,53),2,1,4 if famicom else 1)
    a.rect((17,17,142,48),4 if famicom else 1)
    a.rect((19,19,58,46),3)
    a.dpad(37,33,10)
    a.rect((61,17,95,48),2)
    for y in (18,23,28): a.rect((63,y,93,y+2),3)
    a.pill(63,38,13,6,10); a.pill(81,38,13,6,11)
    a.button(111,38,7,4,'B',6); a.button(131,38,7,5,'A',6)
    a.text(101,20,'I' if famicom else 'NES',6)


def snes(a, ntt=False):
    a.theme('grey'); a.cable(80,11)
    if ntt:
        a.path([('M',32,7),('L',128,7),('C',143,7,152,16,152,28),
                ('C',152,39,144,46,132,46),('C',122,46,114,42,110,43),
                ('L',109,54),('Q',109,62,101,62),('L',59,62),
                ('Q',51,62,51,54),('L',50,43),('C',46,42,38,46,28,46),
                ('C',16,46,8,39,8,28),('C',8,16,17,7,32,7),('Z',)])
        a.dpad(31,26,10); a.faces(130,26,9,5)
        a.pill(62,16,13,5,10); a.pill(83,16,13,5,11)
        a.keypad(58,29,45,32)
        a.shoulders(26,116,3)
    else:
        # A continuous capsule with a shallow lower waist avoids the hard
        # rectangle-to-ellipse joins while retaining the fixed control layout.
        a.path([('M',40,10),('L',120,10),('C',137,10,149,21,149,36),
                ('C',149,51,139,61,125,61),('C',116,61,107,55,98,53),
                ('C',87,51,72,51,61,53),('C',52,55,44,61,35,61),
                ('C',21,61,11,51,11,36),('C',11,21,23,10,40,10),('Z',)])
        a.ellipse((103,15,144,50),3,3)
        a.dpad(39,34,10); a.faces(123,32,10,5)
        a.pill(63,35,13,5,10); a.pill(82,35,13,5,11)
        a.shoulders(28,114,8)
        # Static casing legend above Select/Start, clear of every live zone.
        a.text(72,22,'SNES',1)


def megadrive(a, six=False):
    a.theme('black'); a.cable(80,14)
    if six:
        a.path([('M',44,8),('C',58,8,67,13,80,13),
                ('C',93,13,104,8,117,8),('C',133,8,146,19,150,32),
                ('C',154,45,145,58,133,58),('C',120,58,109,49,98,46),
                ('C',88,42,72,42,62,46),('C',51,49,40,58,27,58),
                ('C',15,58,6,45,10,32),('C',14,19,28,8,44,8),('Z',)])
    else:
        a.path([('M',41,7),('C',58,7,65,17,80,17),
                ('C',95,17,102,7,119,7),('C',137,7,151,18,154,32),
                ('C',157,46,148,59,134,59),('C',119,59,107,48,94,46),
                ('C',85,44,75,44,66,46),('C',53,48,41,59,26,59),
                ('C',12,59,3,46,6,32),('C',9,18,23,7,41,7),('Z',)])
    a.ellipse((20,18,57,51),3,3); a.disc(38,34,11)
    a.pill(72,29,15,6,11)
    a.six(98,40,16,-3,three=not six)
    if six: a.pill(123,8,13,4,18)


def saturn(a, analog=False):
    a.theme('black'); a.cable(80,12)
    if analog:
        # A fuller, rounded housing distinguishes the 3D family from the
        # compact digital pad. All input anchors and zone masks stay fixed.
        a.path([('M',42,5),('C',60,3,69,10,81,10),
                ('C',94,10,106,5,121,7),('C',137,9,147,21,148,35),
                ('C',150,49,138,61,122,62),('C',109,63,101,58,92,58),
                ('C',85,58,79,58,73,60),('C',65,62,56,63,47,62),
                ('C',29,62,14,52,12,37),('C',10,22,22,7,42,5),('Z',)])
        # These concentric static surfaces clarify the large thumb control;
        # its live marker remains at (40,27), radius 10, axes 0/1, no click.
        a.ellipse((24,11,56,43),3,1)
        a.ellipse((26,13,54,41),2,3)
        a.axis(40,27,10,0,1); a.dpad(61,46,7,2)
        a.six(101,43,15,-3)
        a.pill(76,29,13,6,11)
        a.static_stroke('arc',(24,11,56,43),190,305,fill=4)
        a.static_stroke('arc',(28,15,52,39),200,300,fill=4)
        a.text(75,18,'3D',4)
    else:
        # Shorter end lobes and a shallow lower curve form one compact body
        # instead of the long, separated grips of the Mega Drive silhouette.
        a.path([('M',43,9),('C',56,8,66,12,80,12),
                ('C',94,12,105,8,118,10),('C',134,12,145,24,146,38),
                ('C',147,49,139,57,128,57),('C',116,57,106,52,96,50),
                ('C',86,48,74,48,64,50),('C',52,53,43,58,31,57),
                ('C',20,57,13,49,14,38),('C',15,24,27,11,43,9),('Z',)])
        a.ellipse((21,17,55,51),3,3)
        a.ellipse((23,19,53,49),2,3)
        a.disc(38,34,10)
        a.six(96,42,16,-3)
        a.pill(72,31,14,5,11)
        a.static_stroke('arc',(21,17,55,51),190,300,fill=4)
        a.text(66,20,'SATURN',4)
    # Keep the existing 5/4-pixel face-button radii and printed legends. A
    # light upper lip separates each cap without repainting a live texel.
    x,y,dx=(101,43,15) if analog else (96,42,16)
    for row,radius in ((0,6),(-15,5)):
        for column in range(3):
            bx,by=x+dx*column,y-3*column+row
            a.static_stroke('arc',(bx-radius,by-radius,bx+radius,by+radius),
                            200,290,fill=4)
    a.shoulders(27,116,7)


def n64(a):
    a.theme('grey'); a.cable(80,17)
    # Keep the taller three-prong silhouette inside the fixed atlas slot,
    # instead of stretching it across the full width of a two-grip pad.
    # The high rounded cutouts leave three separate, tapered handles.
    a.path([('M',48,7),('C',56,7,60,10,66,10),
            ('C',70,5,75,3,80,3),('C',85,3,90,5,94,10),
            ('C',100,10,104,7,112,7),('C',123,7,132,16,132,27),
            ('C',132,36,128,45,124,49),('C',121,53,116,53,114,49),
            ('C',111,44,113,39,108,35),('C',104,32,99,32,96,37),
            ('C',92,43,93,53,89,59),('C',87,63,73,63,71,59),
            ('C',67,53,68,43,64,37),('C',61,32,56,32,52,35),
            ('C',47,39,49,44,46,49),('C',44,53,39,53,36,49),
            ('C',32,45,28,36,28,27),('C',28,16,37,7,48,7),('Z',)])
    # Quiet shadow planes on the outside of the grips, no runtime shading.
    a.path([('M',30,27),('C',30,36,34,45,38,49),('Q',40,51,43,49),
            ('C',38,44,35,35,35,29),('Z',)],fill=3,outline=3)
    a.path([('M',130,27),('C',130,36,126,45,122,49),('Q',120,51,117,49),
            ('C',122,44,125,35,125,29),('Z',)],fill=3,outline=3)
    a.shoulders(40,100,5)
    a.dpad(48,22,7,2)
    # A shallow octagonal stick gate and a small grey cap distinguish the
    # analogue assembly from a large black face button. The live marker
    # still uses the original ST-X/ST-Y axes, with no invented stick click.
    a.poly([(76,29),(84,29),(89,34),(89,42),(84,47),(76,47),(71,42),(71,34)],3,1)
    a.poly([(77,31),(83,31),(87,35),(87,41),(83,45),(77,45),(73,41),(73,35)],1,3)
    a.ellipse((76,34,84,42),3,1)
    a.ellipse((77,35,83,41),2,3)
    a.axis(80,38,6,0,1,ring=False)
    a.button(80,21,3,11,'S',6)
    a.button(98,18,3,4,'B'); a.button(104,28,4,5,'A')
    for x,y,c in ((118,13,16),(110,21,6),(118,29,7),(126,21,17)):
        a.button(x,y,3,c)
    # A small Z test indicator represents the rear trigger on the central
    # grip, as in the other diagnostic family diagrams; no extra face button.
    a.pill(76,53,9,7,14,'Z')


def gamecube(a):
    a.theme('purple'); a.cable(80,13)
    a.path([('M',36,9),('C',51,7,62,17,79,17),
            ('C',96,17,108,8,124,9),('C',140,10,148,21,150,35),
            ('C',153,47,151,58,141,61),('C',131,64,123,54,117,47),
            ('C',114,43,111,41,106,43),('C',110,49,108,57,101,58),
            ('C',94,59,88,52,82,49),('C',74,47,70,50,65,53),
            ('C',59,58,50,57,46,51),('C',44,48,42,46,40,48),
            ('C',36,50,34,57,29,60),('C',20,65,10,59,9,48),
            ('C',7,36,10,23,15,17),('C',21,12,27,10,36,9),('Z',)])
    a.shoulders(26,115,5)
    a.axis(35,26,9,0,1); a.dpad(57,44,7,2)
    a.axis(101,46,7,3,4)
    a.text(100,44,'C',6)
    a.button(120,28,8,5,'A',6); a.button(108,40,4,4,'B')
    a.pill(132,20,11,9,7,'X'); a.pill(115,13,12,8,6,'Y')
    a.pill(135,9,12,5,17)
    a.button(80,30,3,11)


def usb(a):
    a.theme('blue')
    a.shell([(26,10),(53,12),(69,17),(91,17),(107,12),(134,10),
            (149,44),(144,59),(130,60),(110,43),(50,43),(30,60),(16,59),(11,44)])
    a.shoulders(26,114,8,True)
    a.dpad(36,29,10); a.faces(124,28,10,5,('S','E','W','N'))
    a.axis(62,46,7,0,1,12); a.axis(98,46,7,3,4,13)
    a.pill(67,25,10,6,10); a.pill(84,25,10,6,11)
    a.button(80,17,3,19)



def modern_usb(a, style):
    # Original family silhouettes; all button zones follow MiSTer logical
    # positions, never USB VID/PID or assumed manufacturer HID offsets.
    a.theme('white' if style == 'ps5' else 'black')
    if style == 'ps5':
        a.palette[5] = 'EDF3F7'
        a.palette[7] = '27313D'
        a.path([('M',35,8),('C',20,8,17,15,14,26),('L',7,49),
                ('C',5,59,12,63,22,63),('C',31,63,35,55,42,45),
                ('L',118,45),('C',125,55,129,63,138,63),
                ('C',148,63,155,59,153,49),('L',146,26),
                ('C',143,15,140,8,125,8),('L',35,8),('Z',)])
        a.path([('M',57,27),('L',103,27),('L',120,46),
                ('Q',104,53,80,48),('Q',56,53,40,46),('Z',)],3,1)
    elif style == 'ps4':
        a.path([('M',36,9),('C',20,9,16,19,14,31),('L',9,47),
                ('C',8,60,19,63,28,58),('L',44,43),
                ('Q',55,40,64,43),('L',96,43),('Q',105,40,116,43),
                ('L',132,58),('C',141,63,152,60,151,47),
                ('L',146,31),('C',144,19,140,9,124,9),('L',36,9),('Z',)])
    elif style == 'xbox':
        a.path([('M',36,7),('Q',56,7,67,13),('L',93,13),
                ('Q',104,7,124,7),('C',141,7,146,23,149,39),
                ('C',154,57,144,63,133,61),('Q',123,60,113,48),
                ('L',47,48),('Q',37,60,27,61),
                ('C',16,63,6,57,11,39),('C',14,23,19,7,36,7),('Z',)])
    else:
        a.path([('M',31,8),('L',129,8),('C',142,8,148,18,150,33),
                ('C',153,48,150,60,139,61),('Q',130,63,121,52),
                ('Q',115,46,105,46),('L',55,46),('Q',45,46,39,52),
                ('Q',30,63,21,61),('C',10,60,7,48,10,33),
                ('C',12,18,18,8,31,8),('Z',)])
    a.shoulders(26,114,7,True)
    if style in ('ps4','ps5'):
        a.rect((61,13,99,30),7,1,3)
        a.pill(50,14,8,6,10); a.pill(102,14,8,6,11)
        a.dpad(36,28,10,3); a.faces(124,28,10,5,('X','O','[]','T'))
        a.axis(60,45,7,0,1,12); a.axis(100,45,7,3,4,13)
    else:
        a.axis(36,26,8,0,1,12)
        a.dpad(58,45,8,3)
        a.axis(102,45,8,3,4,13)
        a.faces(124,27,10,5,('A','B','X','Y') if style=='xbox' else ('B','A','Y','X'))
        a.pill(65,24,10,6,10); a.pill(85,24,10,6,11)
    # Main's J1 interface exposes only the documented logical buttons. The
    # PS/Home/Guide button is decorative, not a fictional live logical role.
    a.ellipse((77,32,83,38),3,1)


def pce(a, six=False, pcfx=False):
    a.theme('white' if pcfx else 'cream'); a.cable(80,12)
    if pcfx:
        a.poly([(20,13),(48,8),(112,8),(140,13),(149,29),(139,53),
                (120,57),(104,48),(56,48),(40,57),(21,53),(11,29)])
    elif six:
        a.poly([(19,14),(35,9),(125,9),(141,14),(146,44),(135,55),
                (116,53),(44,53),(25,55),(14,44)])
    else:
        a.rect((17,12,143,53),2,1,8)
    a.rect((23,17,137,47),3,radius=5)
    a.dpad(39,33,10)
    a.pill(65,38,13,6,10); a.pill(81,38,13,6,11)
    if six or pcfx:
        a.six(99,39,15,-2,('I','II','III'),('IV','V','VI'))
    else:
        a.button(110,36,7,4,'II'); a.button(130,36,7,5,'I')
        a.pill(106,20,8,4); a.pill(126,20,8,4)
    a.text(64,22,'PC FX' if pcfx else 'PCE',4)


def jaguar(a):
    a.theme('black'); a.cable(80,5)
    # Rounded shoulders flow into the Jaguar's broad central keypad.
    a.path([('M',19,6),('L',141,6),('C',151,6,155,15,152,24),
            ('C',150,34,136,39,113,41),('Q',109,42,109,48),
            ('L',108,57),('Q',108,62,102,62),('L',58,62),
            ('Q',52,62,52,57),('L',51,48),('Q',51,42,47,41),
            ('C',24,39,10,34,8,24),('C',5,15,9,6,19,6),('Z',)])
    a.dpad(34,24,10)
    a.button(105,20,5,6,'A'); a.button(121,24,5,5,'B'); a.button(137,28,5,4,'C')
    a.pill(63,13,13,7,10,'O'); a.pill(83,13,13,7,11,'P')
    a.rect((53,26,107,61),3,1,3)
    a.keypad(57,29,48,32)


def sms(a):
    a.theme('black'); a.cable(80,10)
    a.shell([(25,10),(135,10),(142,17),(142,49),(135,55),(25,55),(18,49),(18,17)])
    a.rect((22,15,138,50),3,radius=3)
    for y in (17,20,23): a.line([(69,y),(134,y)],4)
    a.rect((25,18,63,47),2,1,2); a.dpad(44,33,10)
    a.button(105,37,8,4,'1'); a.button(127,37,8,5,'2')
    a.text(70,36,'SMS',4)


def neo_geo(a):
    a.theme('black'); a.cable(80,12)
    a.poly([(17,13),(143,13),(151,51),(143,60),(17,60),(9,51)])
    a.rect((20,17,140,51),3,1)
    a.disc(42,34,11); a.ellipse((37,28,47,38),7,1)
    for x,y,c,label in ((81,41,4,'A'),(100,35,5,'B'),(119,32,6,'C'),(138,34,7,'D')):
        a.button(x,y,6,c,label)
    a.pill(69,19,14,5,10); a.pill(91,19,14,5,11)
    a.text(48,54,'ARCADE',4)


def coleco(a, flashback=False):
    a.theme('black'); a.cable(80,5)
    a.rect((57,4,103,62),2,1,5)
    a.rect((61,7,99,59),3,1,2)
    a.disc(80,20,10)
    a.ellipse((75,15,85,25),7,1)
    a.pill(53,14,5,19,4); a.pill(103,14,5,19,5)
    a.keypad(63,32,36,28)
    if flashback: a.line([(62,8),(98,8)],6,2)


def coleco_sac(a):
    a.theme('black'); a.cable(82,5)
    a.poly([(63,5),(100,4),(118,11),(124,25),(117,45),(104,59),
            (81,62),(68,53),(61,35)])
    # A hand guard and side finger buttons distinguish Super Action.
    a.ellipse((103,16,139,56),3,1); a.ellipse((112,23,133,48),0,1)
    a.rect((67,8,103,37),3,1,2); a.keypad(70,10,33,28)
    a.disc(84,48,10)
    for y,c in ((16,4),(27,5),(38,6),(49,7)):
        a.pill(57,y,7,8,c)
    a.axis(112,12,4,6,None)


def intellivision(a):
    a.theme('cream'); a.cable(80,4)
    a.rect((58,3,102,62),2,1,3)
    a.rect((62,7,98,36),3,1); a.keypad(64,9,33,28)
    a.disc(80,49,10)
    a.ellipse((75,44,85,54),4,3)
    a.pill(54,14,5,10,4); a.pill(54,29,5,10,6)
    a.pill(102,14,5,10,5); a.pill(102,29,5,10,7)


def atari5200(a):
    a.theme('black'); a.cable(80,5)
    a.poly([(58,4),(102,4),(106,12),(104,60),(56,60),(54,12)])
    a.rect((60,7,100,57),3,1,2)
    a.axis(80,18,8,0,1)
    a.pill(51,11,5,17,4); a.pill(104,11,5,17,5)
    a.pill(61,29,10,6,11); a.pill(75,29,10,6,18); a.pill(89,29,10,6)
    a.keypad(62,37,36,24)


def atari_keypad(a):
    a.theme('black'); a.cable(80,5)
    a.poly([(59,4),(101,4),(105,10),(102,61),(58,61),(55,10)])
    a.rect((62,10,98,56),3,1,1)
    a.text(66,13,'KEYPAD',4)
    a.keypad(64,23,33,32)


def atari_stick(a, proline=False, flashback=False):
    a.theme('black'); a.cable(80,15)
    if proline and not flashback:
        a.poly([(64,8),(96,8),(105,17),(100,54),(90,62),(70,62),(60,54),(55,17)])
        a.rect((65,11,95,57),3,radius=3)
        a.line([(80,19),(80,38)],1,5); a.ellipse((74,14,86,26),7,1)
        a.disc(80,41,9)
        a.pill(56,27,7,21,4); a.pill(97,27,7,21,5)
        a.line([(68,53),(92,53)],6,2)
    elif flashback:
        a.poly([(24,15),(136,15),(144,24),(140,49),(126,55),(34,55),(20,49),(16,24)])
        a.rect((28,20,132,49),3,radius=5)
        a.dpad(47,34,10)
        a.button(105,35,7,4,'1',6); a.button(124,35,7,5,'2',6)
    else:
        a.poly([(52,29),(108,29),(119,58),(112,62),(48,62),(41,58)])
        a.rect((51,35,109,58),3,1)
        a.button(58,43,5,4,'',6)
        a.disc(82,28,12)
        a.line([(82,20),(82,46)],1,6)
        a.ellipse((75,10,89,25),7,1)
        a.line([(54,57),(106,57)],6,1)


def gx4000(a):
    a.theme('white'); a.cable(80,13)
    a.poly([(20,15),(40,11),(120,11),(140,15),(146,32),(137,51),
            (114,54),(95,46),(65,46),(46,54),(23,51),(14,32)])
    a.ellipse((24,20,58,47),3,3); a.dpad(41,33,10)
    a.button(108,34,8,4,'1',6); a.button(130,34,8,5,'2',6)
    a.text(65,24,'GX',3); a.text(61,33,'4000',3)


def cd32(a):
    a.theme('black'); a.cable(80,11)
    # Continuous boomerang casing, with two distinct rounded grips.
    a.path([('M',10,29),('C',16,18,37,10,57,10),
            ('C',69,10,91,10,103,10),('C',123,10,144,18,150,29),
            ('C',153,39,147,50,139,54),('C',131,59,114,49,102,46),
            ('Q',80,40,58,46),('C',46,49,29,59,21,54),
            ('C',13,50,7,39,10,29),('Z',)])
    a.ellipse((21,21,57,51),3,3); a.disc(39,35,10)
    a.faces(122,32,10,5,('R','B','G','Y'))
    a.pill(73,29,14,6,11); a.text(68,18,'CD32',4)
    a.shoulders(26,115,8)


def three_do(a):
    a.theme('black'); a.cable(80,10)
    a.poly([(25,10),(48,8),(69,14),(91,14),(112,8),(136,10),
            (150,28),(141,49),(121,57),(104,49),(56,49),(39,57),(19,49),(10,28)])
    a.rect((52,18,103,42),3,radius=7)
    a.disc(37,33,11)
    a.six(101,39,16,-5,three=True)
    a.pill(64,27,11,7,6,'X'); a.pill(83,27,11,7,11,'P')
    a.shoulders(26,115,6)
    a.text(74,16,'3DO',4)


def dreamcast(a, wireless=False, ascii_pad=False):
    a.theme('black' if ascii_pad else 'white'); a.cable(80,4)
    if ascii_pad:
        a.shell([(20,13),(46,8),(69,14),(91,14),(114,8),(140,13),
                (150,28),(140,53),(119,58),(99,48),(61,48),(41,58),(20,53),(10,28)])
        a.disc(39,34,11); a.six(99,41,16,-3)
        a.pill(74,31,13,6,11); a.text(65,19,'ASCII',4)
    else:
        # Rounded Dreamcast lobes, central VMU bridge and swept grips.
        a.path([('M',24,7),('L',53,7),('Q',61,7,64,4),('L',96,4),
                ('Q',99,7,107,7),('L',136,7),('C',147,8,151,20,149,32),
                ('C',147,44,142,58,133,61),('C',124,65,112,58,103,53),
                ('Q',80,50,57,53),('C',48,58,36,65,27,61),
                ('C',18,58,13,44,11,32),('C',9,20,13,8,24,7),('Z',)])
        a.rect((62,7,98,30),3,1,2); a.rect((67,11,93,26),7,1)
        a.text(72,17,'VMU',4)
        a.axis(34,24,9,0,1); a.dpad(55,43,8,2)
        a.faces(123,29,10,5,('A','B','X','Y'))
        a.pill(74,35,13,8,11,'>')
        a.shoulders(25,115,3)
        if wireless:
            a.line([(80,3),(80,0)],6,2); a.ellipse((74,1,86,7),3,1)


def wii_classic(a):
    a.theme('white'); a.cable(80,9)
    a.ellipse((14,8,146,58),2,1)
    a.rect((46,12,114,52),2)
    a.shoulders(26,114,7,True)
    a.dpad(37,29,10); a.faces(124,27,9,5)
    a.axis(62,45,7,0,1); a.axis(98,45,7,3,4)
    a.pill(65,26,10,5,10); a.pill(85,26,10,5,11)
    a.button(80,27,3,19)


def negcon(a):
    a.theme('white'); a.cable(80,15)
    a.poly([(23,13),(53,10),(75,17),(75,44),(52,50),(24,55),(12,44),(10,26)])
    a.poly([(85,17),(107,10),(137,13),(150,26),(148,44),(136,55),(108,50),(85,44)])
    a.rect((76,19,84,42),3,1); a.line([(80,21),(80,40)],4,2)
    a.dpad(39,33,10)
    a.button(113,21,4,5,'A'); a.button(130,21,4,4,'B')
    # I/II are proportional plungers; their raw analog values remain in HUD.
    a.button(111,39,7,None,'II',6); a.button(133,39,7,None,'I',6)
    a.pill(62,28,9,7,11,'S')
    a.pill(27,8,20,4,8)


def virtual_boy(a):
    a.theme('black'); a.cable(80,17)
    a.poly([(25,9),(48,11),(66,20),(94,20),(112,11),(135,9),
            (151,29),(142,58),(127,61),(111,40),(49,40),(33,61),(18,58),(9,29)])
    a.dpad(36,28,10); a.dpad(124,28,10,3,(17,6,7,16))
    a.pill(65,27,12,5,10); a.pill(84,27,12,5,11)
    a.button(96,44,5,4,'B',6); a.button(110,48,5,5,'A',6)
    a.shoulders(26,114,5)


def vectrex(a):
    a.theme('black'); a.cable(80,12)
    a.poly([(20,13),(140,13),(147,24),(143,55),(17,55),(13,24)])
    a.rect((22,19,138,50),3,1)
    a.axis(43,34,10,0,1)
    for i,c in enumerate((4,5,6,7)):
        a.button(80+i*18,38,6,c,str(i+1))
    a.text(68,23,'VECTREX',4)


def pippin(a):
    a.theme('white'); a.cable(80,10)
    a.poly([(13,27),(22,13),(47,9),(72,16),(88,16),(113,9),(138,13),
            (147,27),(139,51),(121,58),(103,49),(57,49),(39,58),(21,51)])
    a.disc(37,32,10); a.faces(124,30,9,5,('R','B','G','P'))
    a.axis(80,36,9,0,1)
    a.pill(64,17,11,7,10,'O'); a.pill(85,17,11,7,11,'>')
    a.shoulders(26,114,6)
    a.pill(75,51,10,5,19)


def flight_stick(a, style='gameport'):
    a.theme('black' if style!='3do' else 'grey'); a.cable(80,25)
    if style=='psx':
        a.poly([(16,31),(144,31),(151,58),(9,58)])
        for x,xa,ya in ((48,0,1),(112,3,4)):
            a.ellipse((x-17,37,x+17,56),3,1)
            a.line([(x,19),(x,46)],1,6)
            a.rect((x-6,9,x+6,30),3,1,4)
            a.axis(x,24,7,xa,ya,ring=False)
        a.pill(71,43,8,5,10); a.pill(83,43,8,5,11)
        a.button(48,13,4,4); a.button(112,13,4,5)
    elif style=='3do':
        a.poly([(30,26),(130,26),(142,59),(18,59)])
        a.rect((32,32,128,55),3,1)
        a.line([(60,14),(63,45)],1,6)
        a.poly([(55,7),(66,7),(73,20),(69,31),(57,27),(50,15)],3,1)
        a.button(60,12,3,4); a.axis(62,25,7,0,1,ring=False)
        a.button(102,42,5,5,'B'); a.button(119,42,5,16,'C')
        a.pill(83,34,10,6,11)
    else:
        a.poly([(47,34),(113,34),(124,59),(36,59)])
        a.rect((47,39,112,55),3,1,3)
        a.poly([(70,8),(84,7),(95,16),(91,27),(83,27),(80,44),(68,44),(69,28),(62,22)],2,1)
        a.button(79,12,4,4,'',6); a.pill(90,17,5,11,5)
        a.axis(76,29,8,0,1,ring=False)
        a.button(103,46,5,6); a.pill(50,45,11,6,7)


def nunchuk(a):
    a.theme('white'); a.cable(80,4)
    a.poly([(70,4),(90,4),(99,16),(97,33),(92,58),(85,62),(75,62),(68,58),(63,33),(61,16)])
    a.axis(80,18,9,0,1)
    a.line([(74,34),(72,52)],3,2); a.line([(87,34),(90,52)],3,2)
    # A small rear inset makes C/Z visible without inventing front controls.
    a.text(112,18,'BACK',3)
    a.rect((113,27,134,55),2,1,5)
    a.pill(118,30,11,8,16,'C'); a.pill(117,42,13,9,17,'Z')


def paddles(a, style='atari'):
    a.theme('black' if style!='sms' else 'white')
    if style=='atari':
        for x,control,axis in ((48,4,6),(112,5,7)):
            a.line([(x,0),(x,12)],3,2)
            a.rect((x-19,12,x+19,58),2,1,6)
            a.axis(x,31,12,axis,None)
            a.pill(x-22,27,5,17,control)
            a.text(x-11,49,'PADDLE',4)
    elif style=='gemini':
        a.cable(80,22)
        a.poly([(45,24),(111,24),(121,57),(39,57)])
        a.rect((47,29,111,53),3,1)
        a.disc(66,27,10); a.line([(66,15),(66,37)],1,5)
        a.ellipse((60,9,72,21),7,1)
        a.axis(98,41,9,6,None)
        a.button(51,43,5,4); a.pill(82,27,10,6,5)
    elif style=='sms':
        a.cable(80,7); a.rect((55,7,105,59),2,1,6)
        a.axis(80,29,14,6,None)
        a.pill(66,48,28,8,4,'FIRE')
    elif style=='driving':
        a.cable(80,15)
        a.poly([(54,17),(106,17),(117,59),(43,59)])
        a.rect((54,23,106,55),3,1)
        a.axis(80,35,14,6,None)
        a.button(57,50,5,4,'',6)
    else:
        a.theme('red' if style=='famicom' else 'black')
        a.cable(80,11); a.rect((40,10,120,56),2,1,3)
        a.rect((44,14,116,52),3,1)
        a.axis(69,32,13,6,None); a.button(101,39,7,4)
        a.text(92,20,'VAUS',4)


def astrocade(a):
    a.theme('wood'); a.cable(80,7)
    a.poly([(62,9),(96,9),(102,21),(91,32),(89,58),(79,63),(68,58),(66,31),(57,22)])
    a.disc(79,20,12)
    a.axis(79,20,9,6,None,ring=False)
    a.pill(90,32,8,17,4)
    a.line([(73,38),(72,55)],3,2)


def xe1(a):
    a.theme('black'); a.palette[6]='D8BB46'; a.cable(80,12)
    a.poly([(17,13),(143,13),(151,29),(145,53),(131,58),(107,51),(53,51),(29,58),(15,53),(9,29)])
    a.rect((22,18,137,45),3,radius=4)
    a.axis(39,32,11,0,1); a.axis(124,31,9,3,4)
    a.button(65,35,5,4,'A',6); a.button(81,35,5,5,'B',6)
    a.button(98,35,5,16,'C',6)
    a.pill(61,20,12,6,10); a.pill(86,20,12,6,11)
    a.shoulders(27,115,9)
    a.text(65,45,'XE-1 AP',4)


def fm_towns(a):
    a.theme('grey'); a.cable(80,12)
    a.poly([(24,12),(136,12),(147,24),(139,51),(121,56),(102,47),(58,47),(39,56),(21,51),(13,24)])
    a.rect((29,18,131,45),3,radius=5)
    a.dpad(43,33,10)
    a.button(107,35,7,4,'A'); a.button(127,35,7,5,'B')
    a.pill(66,35,12,6,10); a.pill(84,35,12,6,11)
    a.text(62,22,'TOWNS',4)


def cdi(a):
    a.theme('black'); a.cable(80,11)
    a.poly([(19,17),(39,10),(63,17),(84,16),(126,10),(143,20),
            (146,34),(131,51),(104,46),(77,39),(52,46),(30,54),(15,41)])
    a.disc(40,31,10)
    a.button(113,29,7,4,'1'); a.button(133,36,7,5,'2')
    a.text(67,25,'CD-I',4)


def maracas(a):
    a.theme('orange')
    for x,lean,control,xa,ya in ((47,-10,4,0,1),(113,10,5,3,4)):
        a.line([(x,60),(x+lean,37)],3,9)
        a.line([(x,60),(x+lean,37)],2,6)
        a.ellipse((x+lean-16,7,x+lean+16,40),2,1)
        a.draw.arc((x+lean-15,13,x+lean+15,38),0,180,fill=6,width=3)
        a.button(x+lean,22,6,control)
        a.axis(x+lean,22,10,xa,ya,ring=False)
    a.line([(48,62),(80,62),(112,62)],3)


def twin_stick(a):
    a.theme('grey'); a.cable(80,24)
    a.poly([(16,25),(144,25),(153,57),(7,57)])
    a.rect((22,30,138,52),3,1)
    for x,roles,trigger,aux in ((43,(0,1,2,3),4,8),(117,(17,6,7,16),5,9)):
        a.disc(x,36,11,roles)
        a.rect((x-5,10,x+5,37),2,1,3)
        a.button(x,13,4,aux)
        a.pill(x+4,20,5,10,trigger)
    a.pill(73,39,14,7,11,'S')


def fishing(a):
    a.theme('white')
    a.poly([(71,10),(84,9),(89,31),(94,55),(85,62),(73,58),(67,32)])
    a.line([(78,10),(69,0)],3,3)
    a.rect((72,18,85,42),3,radius=2)
    a.ellipse((80,27,105,51),3,1)
    a.line([(93,40),(116,42),(118,51)],1,3)
    a.ellipse((112,46,124,56),2,1)
    a.button(78,22,4,4,'A'); a.button(79,35,3,5,'B')
    a.axis(93,39,8,6,None,ring=False)
    a.pill(73,47,10,6,11)


def wheel(a, coleco=False):
    a.theme('black'); a.cable(80,4)
    a.poly([(44,40),(114,40),(126,61),(32,61)])
    a.ellipse((49,3,111,58),2,1)
    a.ellipse((57,10,103,50),0,1)
    a.poly([(75,9),(85,9),(86,27),(104,40),(100,46),(83,34),(77,34),(60,46),(56,40),(74,27)],3,1)
    a.ellipse((69,24,91,43),2,1)
    a.axis(80,32,14,6,None,ring=False)
    if not coleco:
        a.button(62,23,4,4); a.button(98,23,4,5)
        a.pill(75,45,11,6,11)
    else:
        a.rect((128,42,151,62),2,1,2)
        a.poly([(132,39),(146,39),(148,57),(130,57)],3,1)
        for y in (43,47,51): a.line([(134,y),(144,y)],1)
        a.line([(128,58),(118,58)],3)


def jogcon(a):
    a.theme('black'); a.cable(80,12)
    a.poly([(24,12),(50,10),(67,16),(93,16),(110,10),(136,12),
            (150,45),(142,60),(127,60),(111,44),(49,44),(33,60),(18,60),(10,45)])
    a.dpad(36,29,10); a.faces(124,29,10,5,('X','O','[]',''))
    a.shoulders(26,114,6)
    a.axis(80,40,13,6,None)
    a.pill(65,19,12,5,10); a.pill(84,19,12,5,11)


def gun(a, style='nes'):
    themes={'nes':'orange','scope':'grey','saturn':'blue','sms':'black','dc':'white'}
    a.theme(themes[style])
    if style=='scope':
        a.poly([(15,15),(117,15),(137,20),(137,37),(113,42),(83,42),(70,53),
                (50,53),(54,41),(17,37)])
        a.rect((21,10,97,17),3,1,3)
        a.rect((35,4,85,12),2,1,2); a.ellipse((33,4,45,12),4,1)
        a.rect((19,20,44,32),7,1)
        a.rect((123,20,142,36),3,1)
        a.pill(60,12,12,5,4); a.pill(76,12,12,5,5)
        a.text(61,26,'SCOPE',4)
    elif style=='nes':
        a.poly([(23,13),(125,13),(137,20),(134,31),(77,31),(69,60),(48,60),(54,32),(23,29)])
        a.rect((27,17,125,23),3)
        a.poly([(63,31),(83,31),(83,43),(72,45),(68,41)],3,1)
        a.poly([(71,33),(80,33),(80,40),(74,41)],0,1)
        a.pill(68,32,5,10,4)
        a.rect((123,11,130,17),1)
        a.line([(52,48),(64,50)],3,2)
    elif style=='saturn':
        a.poly([(27,12),(129,12),(139,22),(134,34),(88,35),(78,59),(58,59),(61,35),(27,31)])
        a.rect((33,17,130,24),3)
        a.poly([(79,35),(96,35),(94,46),(82,48),(75,43)],3,1)
        a.poly([(83,36),(92,36),(90,43),(83,44)],0,1)
        a.pill(78,34,5,11,4); a.button(63,28,3,11)
        a.line([(63,49),(75,50)],6,2)
    elif style=='sms':
        a.poly([(24,10),(131,14),(140,22),(128,34),(83,31),(72,59),(51,56),(59,30),(25,28)])
        a.line([(32,15),(127,18)],6,2)
        a.poly([(75,31),(94,31),(89,43),(78,45),(71,40)],3,1)
        a.poly([(80,33),(90,33),(86,39),(80,40)],0,1)
        a.pill(74,31,5,10,4)
        a.rect((124,12,132,22),1)
    else:
        a.poly([(25,15),(120,11),(137,19),(137,31),(95,35),(84,58),
                (63,61),(58,52),(65,33),(25,31)])
        a.rect((30,18,126,25),3)
        a.poly([(82,33),(101,34),(97,46),(86,47),(77,40)],3,1)
        a.poly([(87,35),(97,36),(93,42),(87,42)],0,1)
        a.pill(81,33,5,10,4)
        a.dpad(65,24,6,2)
        a.pill(112,27,11,6,11)


def mat(a, trainer=False):
    a.theme('cream' if trainer else 'white')
    a.poly([(30,4),(130,4),(148,61),(12,61)])
    a.line([(32,9),(127,9)],6)
    for row in range(3):
        for col in range(4):
            index=row*4+col
            x,y=42+col*26,18+row*16
            a.button(x,y,7,20+index,str(index+1))
    a.line([(80,4),(80,0)],3,2)


def guitar(a, playstation=False):
    a.theme('black' if playstation else 'white')
    # A horizontal neck gives useful native resolution without stretching.
    a.poly([(100,18),(112,12),(125,15),(130,23),(145,27),(151,40),(147,53),
            (132,61),(114,56),(108,46),(95,45),(89,36),(93,25)])
    a.rect((27,24,108,36),3,1)
    a.poly([(8,20),(32,20),(36,25),(27,37),(11,34)],2,1)
    for i,c in enumerate((4,5,6,7,16)):
        a.pill(34+i*12,25,9,10,c)
    a.rect((116,28,123,45),1)
    a.pill(117,29,5,8,3); a.pill(117,38,5,7,2)
    a.line([(130,39),(141,48)],6,2)
    a.pill(131,27,9,6,11); a.pill(135,36,8,6,10)


def drums(a):
    a.theme('black')
    a.line([(40,37),(36,62)],3,3); a.line([(120,37),(124,62)],3,3)
    a.line([(38,49),(122,49)],3,3)
    for x,y,r,c in ((31,19,13,4),(63,31,13,5),(97,31,13,6),(129,19,13,7)):
        a.button(x,y,r,c)
    a.ellipse((52,3,75,13),6,1); a.ellipse((84,3,107,13),6,1)
    a.pill(60,6,7,5,16); a.pill(92,6,7,5,17)
    a.rect((73,51,87,63),3,1); a.rect((75,49,85,60),7,1)
    a.pill(76,52,9,7,14)


def dj(a):
    a.theme('black'); a.cable(80,10)
    a.rect((15,12,145,57),2,1,5)
    a.ellipse((22,14,103,55),3,1); a.ellipse((32,19,92,50),7,1)
    a.ellipse((53,27,73,43),3,1)
    for x,y,c in ((39,27,4),(62,22,5),(84,28,6)):
        a.button(x,y,5,c)
    a.axis(62,35,12,6,None,ring=False)
    a.line([(111,44),(134,44)],1,3); a.rect((121,40,126,48),6,1)
    a.axis(122,26,6,7,None)
    a.pill(109,16,8,5,10); a.pill(129,16,8,5,11)


def udraw(a):
    a.theme('white'); a.cable(80,7)
    a.rect((13,7,145,58),2,1,7)
    a.rect((50,14,135,51),3,1,2); a.rect((55,18,131,47),7,1)
    a.rect((20,14,41,49),3,1,3)
    a.dpad(30,26,6,2); a.button(30,42,3,4)
    a.line([(137,50),(151,20)],1,3)
    a.line([(138,50),(152,20)],4)
    a.axis(93,32,14,0,1,ring=False)


def pc_pad(a, style):
    a.theme('black')
    a.cable(80,10)
    if style=='gravis':
        a.palette[6]='8F71AA'
        a.poly([(18,15),(44,7),(70,15),(89,14),(121,7),(145,18),
                (153,34),(140,58),(122,62),(103,43),(58,46),(39,61),(18,54),(8,31)])
        a.axis(38,23,9,0,1); a.dpad(61,43,8,2)
        a.six(101,39,16,-3)
        a.pill(75,22,12,5,11); a.shoulders(25,118,5)
        a.line([(74,35),(88,35)],4,2)
    elif style=='sidewinder':
        a.palette[2]='384956'; a.palette[3]='26323D'; a.palette[6]='5C8BA0'
        a.poly([(15,20),(36,10),(59,13),(81,20),(102,12),(130,9),(146,20),
                (153,35),(136,59),(117,55),(98,43),(61,47),(39,59),(19,49),(8,33)])
        a.disc(37,32,11)
        a.six(100,41,15,-3)
        a.pill(72,29,12,6,11); a.pill(68,40,10,5,10)
        a.shoulders(24,118,6)
    else:
        a.poly([(19,12),(52,10),(67,16),(93,16),(108,10),(141,12),
                (153,25),(146,50),(132,61),(112,47),(98,45),(62,45),(48,47),(28,61),(14,50),(7,25)])
        a.dpad(33,27,10)
        a.six(106,33,14,-2)
        a.axis(61,46,7,0,1,12); a.axis(96,46,7,3,4,13)
        a.pill(64,22,11,5,10); a.pill(83,22,11,5,11)
        a.shoulders(23,118,5)


def zx(a):
    a.theme('black'); a.cable(80,34)
    a.poly([(51,34),(109,34),(119,60),(41,60)])
    a.rect((50,40,109,57),3,1)
    a.poly([(67,7),(83,6),(94,19),(84,25),(82,47),(68,47),(70,24),(62,17)],2,1)
    a.button(77,12,5,4,'',6)
    a.disc(77,34,9)
    a.pill(53,45,13,8,5)


def trackball(a, atari5200=False):
    a.theme('black'); a.palette[6]='D5B851'; a.cable(80,6)
    a.poly([(25,7),(135,7),(148,55),(139,61),(21,61),(12,55)])
    a.rect((26,13,134,52),3,1,2)
    a.ellipse((63,23,97,52),6,1)
    a.axis(80,38,12,0,1,ring=False)
    if atari5200:
        a.keypad(29,14,27,24); a.keypad(106,14,27,24)
        a.pill(61,12,11,6,11); a.pill(75,12,11,6,18); a.pill(89,12,11,6)
        a.button(35,47,5,4); a.button(50,47,5,5)
        a.button(110,47,5,4); a.button(125,47,5,5)
    else:
        a.button(39,37,8,4); a.button(121,37,8,5)
        a.text(55,14,'TRAK BALL',4)


def arcade(a):
    a.theme('black'); a.cable(80,11)
    a.poly([(18,12),(142,12),(153,58),(7,58)])
    a.rect((22,18,139,52),3,1)
    a.disc(42,35,11); a.ellipse((37,27,47,37),6,1)
    a.six(95,40,17,-2)
    a.pill(65,21,10,5,10); a.pill(65,31,10,5,11)


def famicom_ntt(a):
    a.theme('black'); a.cable(80,6)
    a.rect((10,6,150,60),2,1,3)
    a.rect((16,12,144,54),3,1)
    a.dpad(32,32,10)
    a.keypad(60,26,39,32)
    a.button(118,39,6,4,'B'); a.button(137,39,6,5,'A')
    a.pill(109,22,12,5,10); a.pill(128,22,12,5,11)
    for x in (61,73,85): a.pill(x,15,10,6)
    a.text(19,48,'NTT',4)


def fairchild(a):
    a.theme('wood'); a.cable(80,5)
    a.poly([(69,4),(91,4),(96,15),(90,24),(88,58),(81,63),(72,58),(70,24),(64,15)])
    a.ellipse((66,5,94,23),2,1)
    a.disc(80,14,10)
    a.ellipse((73,9,87,19),6,1)
    a.pill(74,32,12,8,4)
    a.axis(80,14,7,6,None,ring=False)


def motionplus(a):
    a.theme('white')
    # This identity denotes an accessory, not an asserted Wii Remote model.
    a.rect((64,12,96,55),2,1,5)
    a.rect((69,5,91,15),3,1,2)
    a.rect((72,8,88,12),7,1)
    a.rect((72,50,88,58),3,1)
    a.pill(70,38,20,5)
    a.text(70,23,'M+',3)
    a.text(58,59,'MOTIONPLUS',3)


EXTRA = {
    57:('PlayStation Digital',[65]), 58:('Wii MotionPlus',[32]),
    59:('3DO Analog Joystick',[37]), 60:('Gravis Xterminator',[38]),
    61:('Microsoft SideWinder',[39]), 62:('Interact Hammerhead FX',[40]),
    63:('ZX Spectrum Joystick',[44]), 64:('ColecoVision Flashback',[48]),
    65:('Atari 5200 Trak-Ball',[50]), 66:('Famicom Controller',[52]),
    67:('Arcade Stick',[56]), 68:('Dreamcast Wireless Pad',[62]),
    69:('Atari Trak-Ball',[64,70]), 70:('Famicom NTT Data',[71]),
    71:('Fairchild Channel F',[72]), 72:('PlayStation Guitar',[75]),
    73:('Atari 7800 Flashback',[77]), 74:('ColecoVision Wheel',[79]),
    75:('PlayStation Flight Stick',[83]), 76:('Dreamcast ASCII Pad',[15]),
    77:('Famicom Arkanoid',[53]), 78:('Super Scope',[57]),
    79:('Saturn Virtua Gun',[58]), 80:('SMS Light Phaser',[59]),
    81:('Dreamcast Light Gun',[60]), 82:('Family Trainer',[63]),
    83:('PlayStation Alternate Analog',[119]),
    84:('USB PS4-style (manual)',[]), 85:('USB PS5-style (manual)',[]),
    86:('USB Xbox-style (manual)',[]), 87:('USB Switch Pro-style (manual)',[]),
}


def render(number):
    a=Art(number)
    if number==0: return a
    functions={
        1:lambda:usb(a), 2:lambda:nes(a), 3:lambda:snes(a),
        4:lambda:snes(a,True), 5:lambda:megadrive(a), 6:lambda:megadrive(a,True),
        7:lambda:sms(a), 8:lambda:saturn(a), 9:lambda:saturn(a,True),
        10:lambda:psx(a), 11:lambda:psx(a), 12:lambda:n64(a),
        13:lambda:gamecube(a), 14:lambda:pce(a), 15:lambda:pce(a,True),
        16:lambda:neo_geo(a), 17:lambda:jaguar(a), 18:lambda:coleco(a),
        19:lambda:coleco_sac(a), 20:lambda:intellivision(a), 21:lambda:atari5200(a),
        22:lambda:atari_stick(a,True), 23:lambda:atari_keypad(a), 24:lambda:atari_stick(a),
        25:lambda:gx4000(a), 26:lambda:cd32(a), 27:lambda:three_do(a),
        28:lambda:pce(a,True,True), 29:lambda:dreamcast(a), 30:lambda:wii_classic(a),
        31:lambda:negcon(a), 32:lambda:virtual_boy(a), 33:lambda:vectrex(a),
        34:lambda:pippin(a), 35:lambda:flight_stick(a), 36:lambda:nunchuk(a),
        37:lambda:paddles(a), 38:lambda:paddles(a,'gemini'), 39:lambda:paddles(a,'sms'),
        40:lambda:paddles(a,'arkanoid'), 41:lambda:astrocade(a), 42:lambda:xe1(a),
        43:lambda:fm_towns(a), 44:lambda:cdi(a), 45:lambda:maracas(a),
        46:lambda:twin_stick(a), 47:lambda:fishing(a), 48:lambda:wheel(a),
        49:lambda:jogcon(a), 50:lambda:gun(a), 51:lambda:mat(a),
        52:lambda:guitar(a), 53:lambda:drums(a), 54:lambda:dj(a),
        55:lambda:udraw(a), 56:lambda:paddles(a,'driving'),
        57:lambda:psx(a,True), 58:lambda:motionplus(a), 59:lambda:flight_stick(a,'3do'),
        60:lambda:pc_pad(a,'gravis'), 61:lambda:pc_pad(a,'sidewinder'),
        62:lambda:pc_pad(a,'hammerhead'), 63:lambda:zx(a), 64:lambda:coleco(a,True),
        65:lambda:trackball(a,True), 66:lambda:nes(a,True), 67:lambda:arcade(a),
        68:lambda:dreamcast(a,True), 69:lambda:trackball(a), 70:lambda:famicom_ntt(a),
        71:lambda:fairchild(a), 72:lambda:guitar(a,True), 73:lambda:atari_stick(a,True,True),
        74:lambda:wheel(a,True), 75:lambda:flight_stick(a,'psx'),
        76:lambda:dreamcast(a,False,True), 77:lambda:paddles(a,'famicom'),
        78:lambda:gun(a,'scope'), 79:lambda:gun(a,'saturn'),
        80:lambda:gun(a,'sms'), 81:lambda:gun(a,'dc'), 82:lambda:mat(a,True),
        83:lambda:psx(a,False,True),
        84:lambda:modern_usb(a,"ps4"),85:lambda:modern_usb(a,"ps5"),
        86:lambda:modern_usb(a,"xbox"),87:lambda:modern_usb(a,"switch"),
    }
    functions[number]()
    a.finish()
    return a


def encoded_axis(axis=None):
    if axis is None:
        return (15<<18)|(15<<22)|(63<<26)
    return (axis['x']|(axis['y']<<8)|(axis['radius']<<14)|
            ((15 if axis['x_axis'] is None else axis['x_axis'])<<18)|
            ((15 if axis['y_axis'] is None else axis['y_axis'])<<22)|
            ((63 if axis['click'] is None else axis['click'])<<26))


def metadata_words(art):
    value=sum(int(color,16)<<(24*i) for i,color in enumerate(art['palette']))
    value|=sum(control<<(192+6*i) for i,control in enumerate(art['controls']))
    for i in range(2):
        value|=encoded_axis(art['axes'][i] if len(art['axes'])>i else None)<<(336+32*i)
    value|=sum(index<<(400+3*i) for i,index in enumerate(art['zone_idle_palette']))
    value|=1<<472  # Explicit extension flag; old zero padding remains legacy.
    return [((value>>(16*i))&0xffff) for i in range(32)]


def png_bytes(image):
    """Fixed RGB PNG encoding; no timestamps, font metadata or platform encoder."""
    image=image.convert('RGB')
    w,h=image.size
    raw=image.tobytes()
    scan=b''.join(b'\x00'+raw[y*w*3:(y+1)*w*3] for y in range(h))
    def chunk(kind,data):
        return struct.pack('>I',len(data))+kind+data+struct.pack('>I',zlib.crc32(kind+data)&0xffffffff)
    return (b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,2,0,0,0))+
            chunk(b'IDAT',zlib.compress(scan,9))+chunk(b'IEND',b''))


def rgb_art(art,texture,pressed=False):
    rgb=Image.new('RGB',(WIDTH,HEIGHT),(16,25,35))
    palette=[tuple(bytes.fromhex(c)) for c in art['palette']]
    pixels=[]
    for value in texture.tobytes():
        if value==0: pixels.append((16,25,35))
        elif value<8: pixels.append(palette[value])
        else: pixels.append((89,216,219) if pressed else palette[art['zone_idle_palette'][value-8]])
    rgb.putdata(pixels)
    return rgb


def gallery(catalog,textures):
    columns,cellw,cellh=4,340,164
    rows=(ART_COUNT+columns-1)//columns
    image=Image.new('RGB',(columns*cellw+24,rows*cellh+76),(10,16,24))
    lettering(image,(16,13),'CONTROLLER LAB / ORIGINAL CONTROLLER ART',(223,233,238),2)
    lettering(image,(16,32),'160 X 64 NATIVE PIXELS / BODY SEPARATE FROM VERIFIED BUTTON MAPPING',(143,163,180))
    lettering(image,(16,44),'ILLUSTRATIONS OF FAMILIES. NO DEVICE BRAND OR PHYSICAL SUPPORT IS INFERRED.',(143,163,180))
    draw=ImageDraw.Draw(image)
    for art,texture in zip(catalog['arts'],textures):
        i=art['art_id']; x=12+(i%columns)*cellw; y=66+(i//columns)*cellh
        draw.rectangle((x,y,x+cellw-9,y+cellh-9),fill=(22,32,43),outline=(52,68,82))
        lettering(image,(x+7,y+6),f'{i:02} {art["name"][:38]}',(215,227,234))
        rgb=rgb_art(art,texture).resize((WIDTH*2,HEIGHT*2),Image.Resampling.NEAREST)
        image.paste(rgb,(x+6,y+17))
        manual=','.join(str(v) for v in art['manual_profiles']) or '-'
        auto=','.join(str(v) for v in art['auto_ids']) or '-'
        lettering(image,(x+7,y+148),f'GUIDE {manual} / ID {auto}'[:78],(118,162,183))
    return image


def review_board(catalog,textures,pressed=False,chosen=(3,6,10,8,12,13)):
    """Native indexed-ROM artwork at an exact integer zoom, not a mockup."""
    cellw,cellh=496,238
    height=58+((len(chosen)+1)//2)*cellh+16
    image=Image.new('RGB',(1016,height),(10,16,24))
    lettering(image,(16,13),'CONTROLLER LAB / VISUAL DEVELOPMENT',(223,233,238),2)
    lettering(image,(16,34),'160 X 64 ROM PIXELS SHOWN AT 3X / '+
              ('ALL MAPPED BUTTONS PRESSED' if pressed else 'BUTTONS RELEASED'),(143,163,180))
    draw=ImageDraw.Draw(image)
    for pos,aid in enumerate(chosen):
        x=12+(pos%2)*cellw; y=58+(pos//2)*cellh
        draw.rectangle((x,y,x+cellw-9,y+cellh-9),fill=(22,32,43),outline=(52,68,82))
        lettering(image,(x+7,y+8),catalog['arts'][aid]['name'][:38],(215,227,234),2)
        # This is the project's indexed texture renderer, with integer zoom
        # only to inspect the actual native pixels. No old PNG is transformed.
        tile=rgb_art(catalog['arts'][aid],textures[aid],pressed).resize(
            (WIDTH*3,HEIGHT*3),Image.Resampling.NEAREST)
        image.paste(tile,(x+4,y+29))
    lettering(image,(16,height-13),'DRAFT FROM SOURCE ROM / NOT A MISTER CAPTURE / FPGA QUALIFICATION PENDING',(143,163,180))
    return image


def generate():
    if PILLOW_VERSION != REQUIRED_PILLOW:
        raise RuntimeError(f'Pillow {REQUIRED_PILLOW} is required; found {PILLOW_VERSION}. '
                           f'Install {ROOT / "requirements-art.txt"} in a virtual environment.')
    profiles=json.loads((ROOT/'profiles.json').read_text())
    manual={entry['selection']:entry for entry in profiles['manual_profiles']}
    overridden={identity for name,ids in EXTRA.values() for identity in ids}
    arts=[]; textures=[]
    for number in range(ART_COUNT):
        drawing=render(number)
        if number==0: name,ids,guides='RAW / NO ART',[45],[]
        elif number==1: name,ids,guides='USB GENERIC PAD',[],[]
        elif number<57:
            name=manual[number]['profile_name']; guides=[number]
            ids=[p['id'] for p in profiles['auto_ids'] if p['known_id'] and
                 p['effective_profile']==number and p['id'] not in overridden]
        else:
            name,ids=EXTRA[number]; guides=[]
        controls=drawing.controls+[UNBOUND]*(24-len(drawing.controls))
        art=dict(art_id=number,name=name,auto_ids=ids,manual_profiles=guides,
                 palette=drawing.palette,controls=controls,axes=drawing.axes,
                 zone_idle_palette=drawing.zone_idle_palette)
        arts.append(art); textures.append(drawing.image)
    palette_contract={'0':'transparent','1..7':'per-art palette index','8..31':'button zone slots 0..23'}
    catalog=dict(schema_version=2,license='MIT',copyright='Copyright (c) 2026 Ricardo Saraiva',
        license_text=MIT,purpose='Original family illustrations. Artwork follows identity or an explicit guide; live highlights require a separately verified mapping.',
        sprite_width=WIDTH,sprite_height=HEIGHT,pixel_bits=5,art_count=ART_COUNT,zone_idle_palette=7,
        rasterizer=dict(library='Pillow',version=REQUIRED_PILLOW),
        pixel_contract=palette_contract,
        metadata_contract=dict(words_per_art=32,word_bits=16,word_order='least-significant word first',
            palette='bits 0..191, eight RGB24 entries, palette[0] least significant',
            controls='bits 192..335, twenty-four unsigned 6-bit canonical indices; 32 unbound',
            axis0='bits 336..367',axis1='bits 368..399',
            axis_fields='x[7:0], y[13:8], radius[17:14], x_axis[21:18], y_axis[25:22], click[31:26]; axis15/click63 none; absent radius0',
            zone_idle_palette='bits 400..471, twenty-four unsigned 3-bit palette indices; same zone slot order as controls',
            zone_idle_palette_enable='bit 472; 1 selects per-zone idle indices, 0 retains legacy palette[7] for every zone',
            padding='bits 473..511 zero'),
        exceptions=[dict(auto_id=45,art_id=0,reason='SPEEK is an undocumented vendor label; no physical form is asserted.')],
        notes=['All illustrations and geometric primitives are original; no source image pixels or vendor logos are copied.',
            'An illustration represents the named controller family, not the exact manufacturer or revision attached.',
            'Generic family IDs (GamePort, arcade, ZX, 3DO analog, wireless and light-gun variants) cannot identify an exact third-party shell.',
            'Button zones are canonical display roles, never wire bit assignments. Unknown mappings keep the body and RAW input visible without guessed highlights.',
            'The palette is static except for declared zones; printed labels remain legible when zones light.',
            'Source-defined casing curves and subtle edges use the existing five-bit ROM texels; there is no runtime curve or lighting calculation.',
            'Idle zone colors use the reserved metadata extension. Legacy zero padding selects palette[7].',
            'Only two stick/dial markers are stored. Other transported axes, including proportional triggers, remain available in the dashboard.',
            'The illustration does not establish support for rumble, accessories, firmware or native SNAC protocols.'],
        arts=arts)
    validate(catalog,textures,profiles)
    # Exact-width binary words avoid a Quartus width-truncation warning for
    # every two-digit HEX token while retaining a five-bit physical ROM.
    pixel_values=b''.join(texture.tobytes() for texture in textures)
    pixel_bytes=''.join(f'{pixel:05b}\n' for pixel in pixel_values).encode()
    meta_bytes=''.join(f'{word:04x}\n' for art in arts for word in metadata_words(art)).encode()
    header=(f'// Original Controller Lab art. Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT\n'
            f'// Generated by tools/generate_controller_art.py; do not edit.\n'
            f'`ifndef LLAPI_CONTROLLER_ART_CATALOG_SVH\n`define LLAPI_CONTROLLER_ART_CATALOG_SVH\n'
            f'`define LLAPI_CONTROLLER_ART_COUNT {ART_COUNT}\n'
            f'`define LLAPI_CONTROLLER_ART_WIDTH {WIDTH}\n`define LLAPI_CONTROLLER_ART_HEIGHT {HEIGHT}\n'
            f'`endif\n').encode()
    files={'rtl/controller_art_pixels.mem':pixel_bytes,
           'rtl/controller_art_pixels.mif':pixel_mif(pixel_values),
           'rtl/controller_art_metadata.hex':meta_bytes,
           'rtl/llapi_controller_art_catalog.svh':header}
    catalog['generated_files']={path:dict(sha256=hashlib.sha256(data).hexdigest()) for path,data in files.items()}
    catalog['generated_files']['rtl/controller_art_pixels.mem'].update(words=ART_COUNT*WIDTH*HEIGHT,word_bits=5)
    catalog['generated_files']['rtl/controller_art_pixels.mif'].update(words=ART_COUNT*WIDTH*HEIGHT,word_bits=5)
    catalog['generated_files']['rtl/controller_art_metadata.hex'].update(words=ART_COUNT*32,word_bits=16)
    catalog['coverage']=dict(manual_profiles=list(range(2,57)),
        known_auto_ids=sorted(p['id'] for p in profiles['auto_ids'] if p['known_id']),
        illustrated_auto_ids=sorted(identity for art in arts[1:] for identity in art['auto_ids']),
        explicit_raw_auto_ids=[45],maximum_zones=max(len(set(a['controls'])-{UNBOUND}) for a in arts),
        pixel_words=ART_COUNT*WIDTH*HEIGHT,metadata_words=ART_COUNT*32)
    files['controller_art.json']=(json.dumps(catalog,indent=2)+'\n').encode()
    return catalog,textures,files


def validate(catalog,textures,profiles):
    arts=catalog['arts']
    assert len(arts)==ART_COUNT and [a['art_id'] for a in arts]==list(range(ART_COUNT))
    assert ART_COUNT<=96 and textures[0].getbbox() is None
    manual=[p for art in arts for p in art['manual_profiles']]
    auto=[p for art in arts for p in art['auto_ids']]
    assert sorted(manual)==list(range(2,57)) and len(set(manual))==len(manual)
    assert len(set(auto))==len(auto)
    assert set(auto)=={p['id'] for p in profiles['auto_ids'] if p['known_id']}
    assert not ({0,12,66,76,255}&set(auto))
    for art,texture in zip(arts,textures):
        assert texture.size==(WIDTH,HEIGHT)
        assert len(art['palette'])==8 and all(len(v)==6 for v in art['palette'])
        assert len(art['controls'])==24 and all(0<=v<=UNBOUND for v in art['controls'])
        assert len(art['zone_idle_palette'])==24 and all(type(v) is int and 0<=v<8 for v in art['zone_idle_palette'])
        assert len(art['axes'])<=2
        used=set(texture.tobytes())
        assert max(used)<=31
        if art['art_id']:
            assert texture.getbbox() is not None, f'Empty art {art["art_id"]}'
        for slot,control in enumerate(art['controls']):
            if control!=UNBOUND:
                assert 8+slot in used, f'Art {art["art_id"]}: hidden control {control}'
        for axis in art['axes']:
            assert 0<axis['radius']<16
            assert axis['radius']<=axis['x']<WIDTH-axis['radius']
            assert axis['radius']<=axis['y']<HEIGHT-axis['radius']
            assert all(v is None or 0<=v<8 for v in (axis['x_axis'],axis['y_axis']))
            assert axis['click'] is None or axis['click'] in art['controls']
        words=metadata_words(art)
        value=sum(w<<(16*i) for i,w in enumerate(words))
        assert value>>473==0 and (value>>472)&1==1
        assert [(value>>(192+6*i))&63 for i in range(24)]==art['controls']
        assert [(value>>(400+3*i))&7 for i in range(24)]==art['zone_idle_palette']


def main(argv=None):
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check',action='store_true',help='Regenerate in memory and verify committed outputs without writing')
    parser.add_argument('--no-gallery',action='store_true',help='Skip the optional documentation gallery (for staged builds)')
    parser.add_argument('--review-board',action='store_true',help='Render native artwork boards for visual development review')
    args=parser.parse_args(argv)
    if PILLOW_VERSION != REQUIRED_PILLOW:
        print(f'Controller art requires Pillow {REQUIRED_PILLOW}; found {PILLOW_VERSION}.\n'
              'Create a virtual environment: python3 -m venv .venv-art\n'
              f'Install the pinned renderer: .venv-art/bin/python -m pip install -r {ROOT / "requirements-art.txt"}\n'
              'Run this generator with .venv-art/bin/python.',file=sys.stderr)
        return 2
    catalog,textures,files=generate()
    gallery_path=ROOT/'docs/controller-art-gallery.png'
    if not args.no_gallery and (not args.check or gallery_path.exists()):
        files['docs/controller-art-gallery.png']=png_bytes(gallery(catalog,textures))
    if args.review_board:
        files['docs/controller-art-visual-draft.png']=png_bytes(review_board(catalog,textures))
        files['docs/controller-art-visual-draft-pressed.png']=png_bytes(review_board(catalog,textures,True))
        more=(2,7,13,29,16,14,24,26)
        files['docs/controller-art-visual-draft-more.png']=png_bytes(review_board(catalog,textures,chosen=more))
        files['docs/controller-art-visual-draft-more-pressed.png']=png_bytes(review_board(catalog,textures,True,more))
        files['docs/controller-art-saturn.png']=png_bytes(review_board(catalog,textures,chosen=(8,9)))
        files['docs/controller-art-saturn-pressed.png']=png_bytes(review_board(catalog,textures,True,(8,9)))
        files['docs/controller-art-n64.png']=png_bytes(review_board(catalog,textures,chosen=(12,8)))
        files['docs/controller-art-n64-pressed.png']=png_bytes(review_board(catalog,textures,True,(12,8)))
    mismatches=[]
    for name,data in files.items():
        path=ROOT/name
        if args.check:
            same=path.exists() and path.read_bytes()==data
            if not same and path.exists() and name.endswith('.png'):
                # PNG compression versions do not change the art. Compare RGB
                # pixels if only the file encoding differs across CI images.
                expected=Image.open(io.BytesIO(data)).convert('RGB')
                actual=Image.open(path).convert('RGB')
                same=actual.size==expected.size and actual.tobytes()==expected.tobytes()
            if not same:
                mismatches.append(name)
        else:
            if not path.exists() or path.read_bytes()!=data:
                path.parent.mkdir(parents=True,exist_ok=True)
                path.write_bytes(data)
    if mismatches:
        print('Controller art is stale: '+', '.join(mismatches),file=sys.stderr)
        return 1
    report=catalog['coverage']
    print(('PASS controller art --check' if args.check else 'Generated controller art')+
          f': {ART_COUNT} slots, {ART_COUNT-1} original illustrations, '
          f'{len(report["manual_profiles"])} manual profiles, '
          f'{len(report["illustrated_auto_ids"])} illustrated Auto IDs; '
          f'ID45 explicitly RAW; max {report["maximum_zones"]}/24 zones; '
          f'{report["pixel_words"]} pixel words, {report["metadata_words"]} metadata words.')
    return 0


if __name__=='__main__':
    raise SystemExit(main())

