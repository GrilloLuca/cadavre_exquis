# /// script
# requires-python = ">=3.10"
# dependencies = ["fonttools==4.68.0", "skia-pathops==0.9.2"]
# ///
"""Builds the Cadavre Exquis fonts from the logo's letter skeletons.

    uv run tool/font/build_font.py

Writes to assets/fonts/:
  CadavreExquis-Color.ttf  ink + cream/sage fills (COLR v0), as in the logo
  CadavreExquis-Line.ttf   the same drawing in one colour, transparent inside

Every glyph is a centreline in the coordinates of images/cadavre.svg: caps run
from y=0 down to y=130, x starts at 0. The line is stroked at 38 (ink), then 28
(fill), then stitched with a 2.5 dashed line. Skeletons marked "logo" are copied
from the SVG unchanged; the others follow the same rules.
"""
import math
from pathlib import Path

import pathops
from fontTools.colorLib.builder import buildCOLR, buildCPAL
from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path

OUT = Path(__file__).resolve().parents[2] / "assets" / "fonts"
VERSION = "1.000"
UPM, SCALE, BASELINE = 1000, 4, 149  # svg y=149 is the outer bottom of a cap
ASCENT, DESCENT = 950, -250
SIDE = 25  # logo letters advance by centreline width + 50

INK, CREAM, SAGE = 0, 1, 2
PALETTE = ["#2E2E28", "#FBF6E4", "#D5E2C8"]

# (outer, inner) stroke widths.
BOLD, LIGHT, FINE = (38, 28), (30, 21), (24, 16)

STAR = ("M{0},{1} l4.7,13.5 l14.3,0.3 l-11.4,8.7 l4.2,13.7 l-11.8,-8.2 "
        "l-11.8,8.2 l4.2,-13.7 l-11.4,-8.7 l14.3,-0.3 Z")

# name: (skeleton, centreline width)
LETTERS = {
    "A": ("M0,130 L48,0 L96,130 M22,86 L74,86", 96),  # logo
    "B": ("M0,130 L0,0 L36,0 C80,0 80,62 36,62 L0,62 M36,62 C92,62 92,130 36,130 L0,130", 78),
    "C": ("M86,24 C70,2 40,0 22,16 C2,34 2,96 22,114 C40,130 70,128 86,106", 88),  # logo
    "D": ("M0,130 L0,0 L32,0 C94,0 94,130 32,130 Z", 84),  # logo
    "E": ("M70,0 L0,0 L0,130 L70,130 M0,65 L56,65", 70),  # logo
    "F": ("M70,0 L0,0 L0,130 M0,65 L56,65", 70),
    "G": ("M86,24 C70,2 40,0 22,16 C2,34 2,96 22,114 C42,132 88,128 88,96 L88,74 L58,74", 88),
    "H": ("M0,0 L0,130 M88,0 L88,130 M0,65 L88,65", 88),
    "I": ("M0,0 L0,130", 0),
    "J": ("M62,0 L62,84 C62,142 6,142 0,102", 62),
    "K": ("M0,0 L0,130 M80,0 L0,78 M30,49 L84,130", 84),
    "L": ("M0,0 L0,130 L68,130", 68),
    "M": ("M0,130 L0,0 L56,84 L112,0 L112,130", 112),
    "N": ("M0,130 L0,0 L86,130 L86,0", 86),
    "O": ("M50,0 C-17,0 -17,130 50,130 C117,130 117,0 50,0 Z", 100),
    "P": ("M0,130 L0,0 L38,0 C88,0 88,72 38,72 L0,72", 76),
    "Q": ("M50,0 C-17,0 -17,130 50,130 C117,130 117,0 50,0 Z M64,100 L102,140", 100),  # logo
    "R": ("M0,130 L0,0 L38,0 C84,0 84,66 38,66 L0,66 M38,66 L80,130", 80),  # logo
    "S": ("M72,20 C58,0 8,-2 6,32 C4,62 72,62 72,98 C72,134 14,134 2,108", 76),  # logo
    "T": ("M0,0 L88,0 M44,0 L44,130", 88),
    "U": ("M0,0 L0,80 C0,142 84,142 84,80 L84,0", 84),  # logo
    "V": ("M0,0 L48,130 L96,0", 96),  # logo
    "W": ("M0,0 L36,130 L74,22 L112,130 L148,0", 148),
    "X": ("M0,0 L90,130 M90,0 L0,130", 90),  # logo
    "Y": ("M0,0 L46,66 L92,0 M46,66 L46,130", 92),
    "Z": ("M0,0 L84,0 L0,130 L84,130", 84),
    "AE": ("M0,130 L58,0 L134,0 M68,0 L68,130 L134,130 M68,65 L122,65 M24,86 L68,86", 134),
    "OE": ("M138,0 L50,0 C-17,0 -17,130 50,130 L138,130 M74,0 L74,130 M74,65 L126,65", 138),
}

# Hand-sewn details of the capitals; lowercase keys get the same letter plain.
DETAILS = {
    "A": "M30,30 L18,26 M24,46 L12,42 M18,62 L6,58",  # logo
    "D": "M50,-14 L44,144",  # logo
    "E": "M-26,30 L26,10 M-18,22 L-10,38 M-4,14 L4,30 M10,8 L18,24",  # logo
    "Q": "M50,-16 L50,16 M42,-6 L58,-6 M42,6 L58,6 "
         "M-14,65 L16,65 M-4,57 L-4,73 M6,57 L6,73",  # logo
    "B": "M-13,96 L13,96 M-6,88 L-6,104 M6,88 L6,104",
    "G": "M14,44 L-4,38 M11,60 L-8,57 M11,76 L-8,78",
    "H": "M30,49 L36,81 M44,49 L44,81 M58,49 L52,81",
    "K": "M-13,24 L13,14 M-13,38 L13,28",
    "L": "M24,117 L30,143 M36,117 L42,143 M48,117 L54,143",
    "M": "M56,66 L56,102 M48,78 L64,78 M48,90 L64,90",
    "N": "M-13,66 L13,54 M-13,80 L13,68 M-13,94 L13,82",
    "O": "M84,65 L114,65 M94,57 L94,73 M104,57 L104,73",
    "P": "M-15,92 L15,116 M15,92 L-15,116",
    "T": "M47,-16 L41,146",
    "W": "M4,52 L23,44 M8,66 L27,58",
    "Y": "M31,96 L59,90 M31,110 L59,104",
    "Z": "M30,62 L52,84 M40,52 L62,72",
}

FIGURES = {
    "zero": ("M42,0 C-14,0 -14,130 42,130 C98,130 98,0 42,0 Z", 84),
    "one": ("M0,28 L36,0 L36,130", 44),
    "two": ("M4,30 C12,-10 76,-12 76,36 C76,66 34,88 4,130 L80,130", 80),
    "three": ("M4,20 C18,-8 70,-6 70,32 C70,56 50,62 34,62 C56,62 76,72 76,98 C76,138 18,138 2,108", 76),
    "four": ("M62,130 L62,0 L0,90 L86,90", 86),
    "five": ("M72,0 L12,0 L6,58 C32,40 78,48 78,88 C78,140 18,140 2,110", 78),
    "six": ("M66,6 C30,10 2,48 2,88 C2,144 82,144 82,88 C82,42 18,38 4,78", 82),
    "seven": ("M0,0 L80,0 L30,130", 80),
    "eight": ("M40,0 C-6,0 -6,62 40,62 C86,62 86,0 40,0 Z "
              "M40,62 C-14,62 -14,130 40,130 C94,130 94,62 40,62 Z", 80),
    "nine": ("M16,124 C52,120 80,82 80,42 C80,-14 0,-14 0,42 C0,88 64,92 78,52", 82),
}


def dot(x, y):
    """A round button with a sewn cross."""
    return f"M{x},{y} l0.01,0", f"M{x-5},{y-5} l10,10 M{x+5},{y-5} l-10,10"


def punct(width, *parts, dots=()):
    """parts: (path, weight); dots: (x, y) buttons."""
    details = []
    parts = [(p, w, True) for p, w in parts]
    for x, y in dots:
        path, cross = dot(x, y)
        parts.append((path, BOLD, False))
        details.append(cross)
    return parts, width, " ".join(details)


# codepoint: (parts, width, details)
QUOTE_R, QUOTE_L = "M{0},0 l-8,26", "M{0},0 l8,26"
PUNCT = {
    ".": punct(0, dots=[(0, 130)]),
    ",": punct(6, ("M5,128 L-3,152", BOLD)),
    ":": punct(0, dots=[(0, 130), (0, 64)]),
    ";": punct(6, ("M3,128 L-5,152", BOLD), dots=[(2, 64)]),
    "…": punct(96, dots=[(0, 130), (48, 130), (96, 130)]),
    "·": punct(0, dots=[(0, 65)]),
    "•": punct(0, dots=[(0, 65)]),
    "!": punct(0, ("M0,0 L0,78", BOLD), dots=[(0, 130)]),
    "¡": punct(0, ("M0,52 L0,130", BOLD), dots=[(0, 0)]),
    "?": punct(76, ("M2,28 C10,-12 76,-14 76,32 C76,58 40,56 40,80", BOLD), dots=[(40, 130)]),
    "¿": punct(76, ("M74,102 C66,142 0,144 0,98 C0,72 36,74 36,50", BOLD), dots=[(36, 0)]),
    "'": punct(0, ("M0,0 L0,28", LIGHT)),
    '"': punct(38, ("M0,0 L0,28 M38,0 L38,28", LIGHT)),
    "’": punct(8, (QUOTE_R.format(8), LIGHT)),
    "‘": punct(8, (QUOTE_L.format(0), LIGHT)),
    "”": punct(46, (QUOTE_R.format(8) + " " + QUOTE_R.format(46), LIGHT)),
    "“": punct(46, (QUOTE_L.format(0) + " " + QUOTE_L.format(38), LIGHT)),
    "‚": punct(8, ("M8,126 l-8,26", LIGHT)),
    "„": punct(46, ("M8,126 l-8,26 M46,126 l-8,26", LIGHT)),
    "‹": punct(26, ("M26,42 L0,70 L26,98", LIGHT)),
    "›": punct(26, ("M0,42 L26,70 L0,98", LIGHT)),
    "«": punct(76, ("M26,42 L0,70 L26,98 M76,42 L50,70 L76,98", LIGHT)),
    "»": punct(76, ("M0,42 L26,70 L0,98 M50,42 L76,70 L50,98", LIGHT)),
    "-": punct(40, ("M0,70 L40,70", BOLD)),
    "–": punct(70, ("M0,70 L70,70", BOLD)),
    "—": punct(120, ("M0,70 L120,70", BOLD)),
    "_": punct(80, ("M0,150 L80,150", LIGHT)),
    "+": punct(70, ("M0,70 L70,70 M35,35 L35,105", LIGHT)),
    "−": punct(70, ("M0,70 L70,70", LIGHT)),
    "×": punct(56, ("M0,42 L56,98 M56,42 L0,98", LIGHT)),
    "=": punct(70, ("M0,50 L70,50 M0,90 L70,90", LIGHT)),
    "<": punct(64, ("M64,30 L0,70 L64,110", LIGHT)),
    ">": punct(64, ("M0,30 L64,70 L0,110", LIGHT)),
    "~": punct(80, ("M0,80 C10,50 30,56 40,70 C50,84 70,90 80,60", LIGHT)),
    "^": punct(60, ("M0,36 L30,0 L60,36", LIGHT)),
    "`": punct(20, ("M0,0 L20,22", LIGHT)),
    "/": punct(60, ("M60,-6 L0,136", LIGHT)),
    "\\": punct(60, ("M0,-6 L60,136", LIGHT)),
    "|": punct(0, ("M0,-10 L0,140", LIGHT)),
    "(": punct(28, ("M28,-6 C-10,32 -10,98 28,136", BOLD)),
    ")": punct(28, ("M0,-6 C38,32 38,98 0,136", BOLD)),
    "[": punct(32, ("M32,-4 L0,-4 L0,134 L32,134", LIGHT)),
    "]": punct(32, ("M0,-4 L32,-4 L32,134 L0,134", LIGHT)),
    "{": punct(42, ("M42,-4 C2,-4 36,56 0,65 C36,74 2,134 42,134", LIGHT)),
    "}": punct(42, ("M0,-4 C40,-4 6,56 42,65 C6,74 40,134 0,134", LIGHT)),
    "*": punct(62, ("M31,0 L31,60 M4,14 L58,46 M58,14 L4,46", FINE)),
    "°": punct(40, ("M20,0 C-7,0 -7,40 20,40 C47,40 47,0 20,0 Z", FINE)),
    "#": punct(100, ("M36,0 L24,130 M78,0 L66,130 M2,42 L100,42 M0,88 L98,88", FINE)),
    "%": punct(112, ("M88,0 L24,130", FINE),
               ("M20,0 C-7,0 -7,50 20,50 C47,50 47,0 20,0 Z", FINE),
               ("M92,80 C65,80 65,130 92,130 C119,130 119,80 92,80 Z", FINE)),
    "&": punct(92, ("M90,130 L22,42 C-2,6 62,-18 60,24 C59,56 0,56 2,96 C4,144 78,138 88,78", BOLD)),
    "@": punct(124, ("M104,108 C76,140 0,136 0,66 C0,-20 124,-20 124,58 C124,100 88,100 88,74 L88,38 "
                     "M88,66 C88,28 38,28 38,66 C38,104 88,104 88,66", FINE)),
    "$": punct(76, ("M72,20 C58,0 8,-2 6,32 C4,62 72,62 72,98 C72,134 14,134 2,108", BOLD),
               ("M39,-26 L39,-8 M39,138 L39,156", FINE)),
    "€": punct(96, ("M96,20 C70,-8 34,0 24,40 L24,90 C34,130 70,138 96,110", LIGHT),
               ("M0,50 L64,50 M0,80 L64,80", FINE)),
}

# Accents are centred on x=0 above a cap.
MARKS = {
    "grave": "M-12,-62 L10,-44",
    "acute": "M12,-62 L-10,-44",
    "circumflex": "M-20,-44 L0,-62 L20,-44",
    "dieresis": "M-20,-52 l0.01,0 M20,-52 l0.01,0",
    "tilde": "M-24,-46 C-14,-70 -6,-58 0,-54 C6,-48 14,-36 24,-60",
    "ring": "M0,-72 C-20,-72 -20,-42 0,-42 C20,-42 20,-72 0,-72 Z",
    "caron": "M-20,-62 L0,-44 L20,-62",
}
COMBINING = dict(zip(MARKS, "̀́̂̈̃̊̌"))
ACCENTED = {
    "À": "A grave", "Á": "A acute", "Â": "A circumflex", "Ã": "A tilde", "Ä": "A dieresis",
    "Å": "A ring", "È": "E grave", "É": "E acute", "Ê": "E circumflex", "Ë": "E dieresis",
    "Ì": "I grave", "Í": "I acute", "Î": "I circumflex", "Ï": "I dieresis", "Ñ": "N tilde",
    "Ò": "O grave", "Ó": "O acute", "Ô": "O circumflex", "Õ": "O tilde", "Ö": "O dieresis",
    "Ù": "U grave", "Ú": "U acute", "Û": "U circumflex", "Ü": "U dieresis", "Ý": "Y acute",
    "Š": "S caron", "Ž": "Z caron", "Č": "C caron",
}
ACCENT_X = {"C": 52, "Y": 46, "S": 38}

KERN = """
    @A = [A A.sage a a.sage]; @L = [L L.sage l l.sage]; @T = [T T.sage t t.sage];
    @Y = [Y Y.sage y y.sage]; @F = [F F.sage f f.sage]; @P = [P P.sage p p.sage];
    @V = [V V.sage v v.sage]; @J = [J J.sage j j.sage]; @O = [O O.sage o o.sage];
    @DOT = [period comma ellipsis];
    pos @L @T -110; pos @L @Y -100; pos @L @V -80;
    pos @A @T -60; pos @T @A -60; pos @A @Y -50; pos @Y @A -50;
    pos @F @A -60; pos @P @A -60; pos @T @J -60; pos @F @J -60; pos @P @J -60;
    pos @T @DOT -120; pos @Y @DOT -110; pos @V @DOT -110; pos @F @DOT -110; pos @P @DOT -110;
"""

# --- geometry ---------------------------------------------------------------

ROUND_CAP, ROUND_JOIN = pathops.LineCap.ROUND_CAP, pathops.LineJoin.ROUND_JOIN


def path(d, dx=0):
    """Parses an SVG path into font units (y up), shifted right by dx."""
    p = pathops.Path()
    pen = TransformPen(p.getPen(glyphSet=None),
                       (SCALE, 0, 0, -SCALE, (dx + SIDE) * SCALE, BASELINE * SCALE))
    parse_path(d, pen)
    return p


def stroked(d, width, dash=None, dx=0):
    p = path(d, dx)
    args = [width * SCALE, ROUND_CAP, ROUND_JOIN, 4]
    if dash:
        p.stroke(*args, [v * SCALE for v in dash], 0)
    else:
        p.stroke(*args)
    p.convertConicsToQuads()
    p.simplify(fix_winding=True)
    return p


def combine(op, first, *others):
    result = first
    for other in others:
        result = pathops.op(result, other, op, fix_winding=True)
    return result


def union(*ps):
    return combine(pathops.PathOp.UNION, pathops.Path(), *ps)


def minus(a, b):
    return pathops.op(a, b, pathops.PathOp.DIFFERENCE, fix_winding=True)


def tt(p):
    """pathops path -> TrueType glyph (outer contours clockwise)."""
    p = pathops.Path(p)
    p.convertConicsToQuads()
    p.simplify(fix_winding=True, clockwise=True)
    pen = TTGlyphPen(None)
    p.draw(Cu2QuPen(pen, max_err=0.5))
    return pen.glyph()


class Drawing:
    """Layers of one glyph, painted in order: (path, role).

    Roles: "ink", "fill" (the letter's colour) and "other" (the opposite one).
    """

    def __init__(self, parts, details="", star=None, patch=False, dx=0):
        outer = union(*[stroked(d, w[0], dx=dx) for d, w, _ in parts])
        inner = union(*[stroked(d, w[1], dx=dx) for d, w, _ in parts])
        stitches = [stroked(d, 2.5, (9, 8), dx) for d, _, sewn in parts if sewn]
        if details:
            stitches.append(stroked(details, 3.5, dx=dx))
        thread = union(*stitches)
        self.layers = []
        line = union(minus(outer, inner), thread)
        if patch:
            area, ink = patch_paths(dx)
            self.layers += [(area, "other"), (ink, "ink")]
            line = union(line, minus(ink, outer))
        self.layers += [(outer, "ink"), (inner, "fill"), (thread, "ink")]
        if star:
            d = STAR.format(*star)
            shape, ring = path(d, dx), stroked(d, 3.5, dx=dx)
            self.layers += [(shape, "other"), (ring, "ink")]
            line = union(line, ring)
        self.line = line


def patch_paths(dx):
    """The cloth square behind the logo's first E."""
    c, s = math.cos(math.radians(-6)), math.sin(math.radians(-6))

    def turn(points):
        return [f"{c*x - s*y - 6:.3f},{s*x + c*y - 22:.3f}" for x, y in points]

    def rect(x, y, w, h):
        return "M" + " L".join(turn([(x, y), (x+w, y), (x+w, y+h), (x, y+h)])) + " Z"

    outline, seam = rect(0, 0, 96, 132), rect(8, 8, 80, 116)
    ticks = " ".join("M" + " L".join(turn([(-8, y), (8, y)])) for y in (30, 60, 90, 120))
    return path(outline, dx), union(stroked(outline, 3.5, dx=dx),
                                    stroked(seam, 2, (6, 6), dx), stroked(ticks, 3, dx=dx))


# --- glyph set --------------------------------------------------------------

GLYPH_NAMES = {
    ".": "period", ",": "comma", ":": "colon", ";": "semicolon", "…": "ellipsis",
}


def build_drawings():
    """name -> (Drawing, advance, codepoints, alternates colour?)."""
    glyphs = {}

    def add(name, drawing, width, codes=(), swaps=False):
        glyphs[name] = (drawing, round((width + 2 * SIDE) * SCALE), list(codes), swaps)

    for name, (d, w) in LETTERS.items():
        parts = [(d, BOLD, True)]
        low = name.lower()
        caps = {"AE": "Æ", "OE": "Œ"}.get(name, name)
        if name == "I":
            # logo: a short stem under a star
            add("I", Drawing([("M0,44 L0,130", BOLD, True)], star=(0, -16)), w, [ord("I")], True)
        else:
            add(name, Drawing(parts, DETAILS.get(name, "")), w, [ord(caps)], True)
        add(low, Drawing(parts), w, [ord(caps.lower())], True)
        if name == "E":
            add("E.patch", Drawing(parts, patch=True), w, [], True)
    ced = ("M50,141 C66,146 62,166 42,160", FINE, False)
    for ch, spec in ACCENTED.items():
        base, mark = spec.split()
        d, w = LETTERS[base]
        x = ACCENT_X.get(base, w / 2)
        # room for the accent on a thin I
        extra = 0 if base != "I" else 10 if mark in ("grave", "acute") else 24
        weight = (18, 10) if mark == "ring" else LIGHT
        parts = [(d, BOLD, True), (shift(MARKS[mark], x), weight, False)]
        for code, details in ((ch, DETAILS.get(base, "")), (ch.lower(), "")):
            add(f"uni{ord(code):04X}", Drawing(parts, details, dx=extra), w + 2 * extra, [ord(code)], True)
    for ch in "Çç":
        d, w = LETTERS["C"]
        add(f"uni{ord(ch):04X}", Drawing([(d, BOLD, True), ced]), w, [ord(ch)], True)
    for ch in "Øø":
        d, w = LETTERS["O"]
        add(f"uni{ord(ch):04X}", Drawing([(d, BOLD, True), ("M14,136 L86,-6", FINE, True)]), w, [ord(ch)], True)
    for ch, name in (("ı", "i"),):
        glyphs[name][2].append(ord(ch))
    for i, (name, (d, w)) in enumerate(FIGURES.items()):
        add(name, Drawing([(d, BOLD, True)]), w, [ord("0") + i], True)
    for ch, (parts, w, details) in PUNCT.items():
        add(GLYPH_NAMES.get(ch, f"uni{ord(ch):04X}"), Drawing(parts, details), w, [ord(ch)])
    return glyphs


def shift(d, x):
    """Translates an absolute/relative path made of M, L, C and l commands."""
    out, relative = [], False
    for token in d.replace("M", " M").replace("L", " L").replace("C", " C").replace("l", " l").split():
        head = token[0] if token[0].isalpha() else ""
        if head:
            relative = head.islower()
        body = token[len(head):]
        if not body:
            out.append(head)
            continue
        px, py = map(float, body.split(","))
        out.append(f"{head}{px if relative else px + x},{py}")
    return " ".join(out)


# --- fonts ------------------------------------------------------------------

def empty():
    return TTGlyphPen(None).glyph()


def reference(name):
    pen = TTGlyphPen({name: None})
    pen.addComponent(name, (1, 0, 0, 1, 0, 0))
    return pen.glyph()


def new_font(family, order, cmap, glyf, advances):
    fb = FontBuilder(UPM, isTTF=True)
    fb.setupGlyphOrder(order)
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyf)
    table = fb.font["glyf"]
    fb.setupHorizontalMetrics({g: (advances.get(g, 0), getattr(table[g], "xMin", 0) or 0) for g in order})
    fb.setupHorizontalHeader(ascent=ASCENT, descent=DESCENT, lineGap=0)
    fb.setupNameTable({
        "familyName": family, "styleName": "Regular",
        "uniqueFontIdentifier": f"{family} {VERSION}", "fullName": family,
        "psName": family.replace(" ", "") + "-Regular", "version": f"Version {VERSION}",
    })
    cap = (BASELINE + 19) * SCALE
    fb.setupOS2(sTypoAscender=ASCENT, sTypoDescender=DESCENT, sTypoLineGap=0,
                usWinAscent=1000, usWinDescent=-DESCENT, sCapHeight=cap, sxHeight=cap,
                usWeightClass=400, version=4, fsSelection=0x40 | 0x80, fsType=0)
    fb.setupPost(underlinePosition=-120, underlineThickness=20)
    # Fixed dates keep rebuilds byte-identical.
    fb.font.recalcTimestamp = False
    fb.font["head"].created = fb.font["head"].modified = 3850000000
    fb.font["head"].fontRevision = float(VERSION)
    return fb


def notdef():
    return Drawing([("M0,0 L70,0 L70,130 L0,130 Z", BOLD, True)]), (70 + 2 * SIDE) * SCALE


def main():
    glyphs = build_drawings()
    nd, nd_adv = notdef()
    glyphs = {".notdef": (nd, nd_adv, [], False), "space": (None, 80 * SCALE, [0x20, 0xA0], False), **glyphs}
    cmap = {c: n for n, (_, _, codes, _) in glyphs.items() for c in codes}
    letters = [n for n, g in glyphs.items() if g[3] and n not in FIGURES]
    swapping = [n for n, g in glyphs.items() if g[3]]
    OUT.mkdir(parents=True, exist_ok=True)
    patch_fea = f"""
    @Letter = [{' '.join(letters)}];
    lookup PATCH {{
        ignore sub @Letter E' @Letter;
        sub @Letter E' by E.patch;
    }} PATCH;
    """

    # Line
    order = list(glyphs)
    glyf = {n: tt(d.line) if d else empty() for n, (d, *_) in glyphs.items()}
    advances = {n: g[1] for n, g in glyphs.items()}
    fb = new_font("Cadavre Exquis Line", order, cmap, glyf, advances)
    kern = KERN
    for n in "ALTYFPVJO":
        kern = kern.replace(f" {n}.sage", "").replace(f" {n.lower()}.sage", "")
    addOpenTypeFeaturesFromString(fb.font, LANGS + "feature calt {" + patch_fea + "} calt;\nfeature kern {" + kern + "} kern;")
    fb.save(OUT / "CadavreExquis-Line.ttf")

    # Color: base glyphs keep the line drawing for renderers without COLR.
    sage = [n + ".sage" for n in swapping]
    advances |= {n + ".sage": advances[n] for n in swapping}
    layer_glyphs, color, shared = {}, {}, {}
    for n, (d, *_rest, swaps) in glyphs.items():
        if not d:
            continue
        names = []
        for i, (p, role) in enumerate(d.layers):
            shape = tt(p)
            key = (advances[n], shape.compile(None))
            if key not in shared:  # lowercase and accents reuse most layers
                shared[key] = f"layer{len(shared):03d}"
                layer_glyphs[shared[key]] = shape
                advances[shared[key]] = advances[n]
            names.append((shared[key], role))
        color[n] = [(g, {"ink": INK, "fill": CREAM, "other": SAGE}[r]) for g, r in names]
        if swaps:
            color[n + ".sage"] = [(g, {"ink": INK, "fill": SAGE, "other": CREAM}[r]) for g, r in names]
            glyf[n + ".sage"] = reference(n)
    glyf |= layer_glyphs
    fb = new_font("Cadavre Exquis", order + sage + list(layer_glyphs), cmap, glyf, advances)
    addOpenTypeFeaturesFromString(fb.font, LANGS + f"""
    feature calt {{{patch_fea}
        @Cream = [{' '.join(swapping)}];
        @Sage = [{' '.join(sage)}];
        lookup ALTERNATE {{
            sub @Cream @Cream' by @Sage;
        }} ALTERNATE;
    }} calt;
    feature kern {{{KERN}}} kern;
    """)
    fb.font["COLR"] = buildCOLR(color, version=0, glyphMap=fb.font.getReverseGlyphMap())
    fb.font["CPAL"] = buildCPAL([[tuple(int(h[i:i+2], 16) / 255 for i in (1, 3, 5)) + (1.0,) for h in PALETTE]])
    fb.save(OUT / "CadavreExquis-Color.ttf")
    print(f"{len(cmap)} characters, {len(order)} drawings")
    for f in sorted(OUT.glob("*.ttf")):
        print(f.name, f.stat().st_size)


LANGS = "languagesystem DFLT dflt;\nlanguagesystem latn dflt;\n"

if __name__ == "__main__":
    main()
