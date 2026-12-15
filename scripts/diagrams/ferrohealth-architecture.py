#!/usr/bin/env python3
# SPDX-FileCopyrightText: Cadasto B.V.
# SPDX-License-Identifier: Apache-2.0
#
# ferrohealth-architecture.py: draw assets/diagrams/ferrohealth-architecture.svg.
#
#   scripts/diagrams/ferrohealth-architecture.py OUT.svg
#
# The diagram is declared below as boxes and edges and drawn from those
# declarations, because a picture of the products and their calls is where
# a hand-placed label drifts onto a line. Before the script writes, it asserts
# what a reader would otherwise have to catch: no two boxes overlap, every
# product sits inside the frame and every outside party outside it, every edge
# starts and ends on the perimeter of its own box and passes through no other,
# no two edges cross, no label touches a box, a line or another label, and
# every text fits its box. scripts/checks/diagram-generated.sh keeps the
# committed SVG equal to this script's output. Standard library only.
#
# What the picture says is in assets/diagrams/README.md. In short: left to
# right is the order data moves, the four servers in the top row are the data
# path, and the three services below them frame it. An arrowhead points at what is
# called or written to. A dashed outline is a server not running yet, and a dashed
# edge a call into one. Where a line has to cross another it hops over it with
# a small arc, and a crossing is allowed only where a hop is declared. The
# shared libraries sit in their own band under the frame, with no edges: they
# are compiled into the products and never run, so they are never drawn as a
# server inside the instance.

import sys
from dataclasses import dataclass, field
from typing import Optional

W, H = 1200, 804
Y = 36  # everything below the frame's label line moves down this much

# The frame: what is FerroHEALTH and what is the outside world. One instance
# serves one tenant: every product is single-tenant, and an organisation that
# serves several runs several instances.
FRAME = (176, 8, 720, 612)  # x, y, w, h
FRAME_LABEL = "ONE FERROHEALTH INSTANCE · ONE TENANT"
INSIDE = {"term", "forms", "ehr", "bridge", "pix", "fed", "task", "smart"}
STEEL = ("#3f6070", "#8fb6c4")

# The library band: the crates every product is built from. Under the frame
# and outside it, because a library is part of each product that uses it and
# runs nowhere on its own; no edge reaches it, because every product would
# carry one and a line would read as a call over the network.
LIB_FRAME = (176, 636, 720, 128)  # x, y, w, h
LIB_LABEL = "SHARED LIBRARIES · BUILT INTO THE PRODUCTS, NEVER RUN ON THEIR OWN"
LIBRARIES = {"audit", "ui", "sys"}

# assets/brand/tokens.css, as literal values: a standalone SVG cannot read the
# page's custom properties. Light is written as presentation attributes, dark
# as the one <style> block, so a renderer that drops <style> still gets a
# legible light drawing.
HUES = {
    "ehr": ("#b7431b", "#d97742"),
    "term": ("#0d9488", "#2dd4bf"),
    "bridge": ("#4f46e5", "#a5b4fc"),
    "pix": ("#6b21a8", "#c084fc"),
    "fed": ("#0369a1", "#7dd3fc"),
    "task": ("#065f46", "#34d399"),
    "smart": ("#78350f", "#fbbf24"),
}
GROUND = ("#f5f7fa", "#131a26")
BOX_FILL = ("#ffffff", "#0b1020")
BOX_STROKE = ("#dde3eb", "#243044")
INK = ("#0f172a", "#eef2f7")
MUTED = ("#58616e", "#a4aebc")
# A paused product keeps its place and loses its hue: a grey fill, a grey
# outline and grey text, so it reads as present and not in use.
PAUSED_FILL = ("#eef1f5", "#1b2232")
PAUSED_STROKE = ("#a9b2bf", "#4b5668")

SANS = "system-ui, -apple-system, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif"
MONO = "ui-monospace, SFMono-Regular, Menlo, Consolas, monospace"

HEAD = 12  # the line stops this far short of the tip, leaving room for the head
HOP = 7  # radius of the arc a line draws over another where it has to cross
LINE = 13  # line pitch of a two-line edge label


@dataclass
class Box:
    key: str
    x: float
    y: float
    w: float
    h: float
    title: str
    subs: list = field(default_factory=list)
    hue: Optional[str] = None
    planned: bool = False
    paused: bool = False
    title_size: float = 15
    why: str = ""

    @property
    def right(self):
        return self.x + self.w

    @property
    def bottom(self):
        return self.y + self.h

    @property
    def cx(self):
        return self.x + self.w / 2


@dataclass
class Edge:
    src: str
    dst: str
    points: list  # perimeter to perimeter; the last point is the arrow tip
    label: str = ""
    label_at: Optional[tuple] = None  # (x, y, anchor)
    both: bool = False
    planned: bool = False
    hops: list = field(default_factory=list)  # x positions where this line arcs over another
    branch_of: Optional[tuple] = None  # (src, dst) of the edge this one forks from
    around: bool = False  # goes past its target and comes back, on purpose
    why: str = ""


@dataclass
class Label:
    x: float
    y: float
    text: str
    anchor: str
    size: float
    mono: bool = False
    owner: Optional[str] = None  # the box whose text this is, exempt from the box test

    def bbox(self):
        per_char = 0.62 if self.mono else 0.54
        lines = self.text.split("\n")
        w = max(len(t) for t in lines) * self.size * per_char
        if self.anchor == "middle":
            x0 = self.x - w / 2
        elif self.anchor == "end":
            x0 = self.x - w
        else:
            x0 = self.x
        return (x0, self.y - self.size * 0.75, x0 + w, self.y + self.size * 0.25 + LINE * (len(lines) - 1))


# --- the declarations ---------------------------------------------------------

BOXES = [
    Box("term", 206, 12, 660, 76, "FerroTERM", hue="term",
        subs=["SNOMED CT, LOINC, ICD-10, ICD-11, RxNorm, UCUM · the FHIR terminology API"],
        why="FerroTERM spans the three servers that call it, because all three reach a\n"
            "terminology server over the same FHIR API and none of them is a more\n"
            "important caller than the others. Drawn as a band rather than a peer box, so\n"
            "the shared seam is the shape of the thing. It names code systems and no FHIR\n"
            "release: which releases it serves is a fact its own site renders."),
    Box("clinicians", 8, 174, 128, 60, "Clinicians", subs=["doctors and nurses"],
        why="The person the whole family exists for."),
    Box("forms", 206, 160, 160, 88, "FerroFORMS", paused=True,
        subs=["templates to forms", "paused"],
        why="Paused, and still drawn, in grey: it is a client of the CDR and of the\n"
            "terminology server like any other, and the owner keeps it listed."),
    Box("ehr", 452, 160, 160, 88, "FerroEHR", hue="ehr",
        subs=["openEHR CDR, AQL", "PostgreSQL"]),
    Box("bridge", 698, 160, 168, 88, "FerroBRIDGE", hue="bridge",
        subs=["FHIRconnect, OMOCL", "mapping-driven"]),
    Box("apps", 8, 260, 128, 60, "Applications", title_size=14,
        subs=["any ITS-REST client"],
        why="Anything else that speaks the API. On the outside with the clinician, on\n"
            "its own lane, so it never reads as something FerroFORMS sits in front of."),
    Box("fhir", 1000, 116, 190, 56, "HL7 FHIR", subs=["a facade, stores nothing"]),
    Box("omop", 1000, 224, 190, 56, "OMOP CDM", subs=["a batch load, for research"]),
    Box("v2", 1000, 332, 190, 56, "HL7 Version 2", title_size=14, subs=["clinical message senders"],
        why="Clinical HL7 Version 2 messages come into the bridge over MLLP and are mapped\n"
            "through HL7's Version 2 to FHIR guide into the CDR. Identity feeds go to FerroPIX."),
    Box("pix", 452, 440, 168, 88, "FerroPIX", hue="pix",
        subs=["Master Patient Index", "IHE PIX, PDQ, PMIR"],
        why="Under the CDR whose records it locates, a released server drawn solid.\n"
            "Identity and the IHE profiles are its job alone: the gateway asks it\n"
            "where a record is, the CDR is to look an EHR's subject up there as a client,\n"
            "an application that opens a record asks it the same way, and FerroFORMS\n"
            "receives the EHR it is launched with and asks nobody."),
    Box("fed", 698, 440, 168, 88, "FerroFED", hue="fed",
        subs=["federation gateway", "one query, every node"],
        why="Under FerroBRIDGE, on the side where data leaves, and level with the other\n"
            "organisations it talks to. The federation tier of the openEHR federation\n"
            "proposal: a transparent ITS-REST intermediary that asks FerroPIX who the\n"
            "patient is, then dispatches ordinary AQL to each node's own EHR id."),
    Box("task", 206, 440, 168, 88, "FerroTASK", hue="task",
        subs=["work plans", "decision modules"],
        why="FerroHEALTH's Task Planning and CDS drafts both read the patient's data by\n"
            "archetype path, so FerroTASK is a client of the CDR and keeps no record of its\n"
            "own: it reads what has happened and commits each result. It sits in the row of\n"
            "the other services around the data path, at the same size as FerroPIX and\n"
            "FerroFED."),
    Box("others", 1000, 456, 190, 56, "Other organisations",
        subs=["federation nodes"],
        why="Level with the gateway, because FerroFED is the only path to them."),
    Box("smart", 664, 264, 166, 88, "FerroSMART", hue="smart",
        subs=["SMART App Launch 2.x", "authorization server"],
        why="The SMART authorization server: it issues the access tokens\n"
            "with the launch context, behind the deployment's own sign-in. Every server\n"
            "checks the tokens it is handed through FerroSMART's ferrohealth-smart crate,\n"
            "against FerroSMART or any other authorization server the deployment names,\n"
            "so no edge is drawn to it: every server would carry one. It sits between\n"
            "the CDR's two callers on the right, clear of every line."),
    Box("audit", 206, 640, 150, 76, "FerroAUDIT", subs=["ihe-atna", "ehds-logging"],
        why="The whole IHE ATNA and BALP audit trail (sending, forwarding, retrieving)\n"
            "and the EHDS access record."),
    Box("ui", 376, 640, 150, 76, "FerroUI", subs=["ferrohealth-ui", "every console"],
        why="The component library each product's operator console is built with;\n"
            "every console is server-rendered."),
    Box("sys", 546, 640, 150, 76, "FerroSYS", subs=["system plumbing", "ferrohealth-* crates"],
        why="Secrets and redaction, configuration, logging and OpenTelemetry, health,\n"
            "the HTTP stack and drain, and the usage report, as ferrohealth-* crates.\n"
            "Shared crates like the others, never a control plane or a central service."),
]

ITS_REST_AQL = "ITS-REST, AQL"
EDGES = [
    Edge("clinicians", "forms", [(136, 204), (206, 204)]),
    Edge("forms", "term", [(286, 160), (286, 88)], "$expand", (278, 130, "end"),
         why="FerroFORMS expands the value set behind a coded field, so the form can\n"
             "offer exactly the codes the template admits."),
    Edge("forms", "ehr", [(366, 204), (452, 204)], "ITS-REST", (409, 195, "middle")),
    Edge("ehr", "term", [(532, 160), (532, 88)], "$validate-code", (524, 130, "end"),
         why="FerroEHR validates a coded value at commit time."),
    Edge("apps", "ehr", [(136, 290), (430, 290), (430, 236), (452, 236)], "ITS-REST", (380, 281, "middle"),
         why="Any client on the outside reaches the CDR on its own lane, under FerroFORMS,\n"
             "so it never reads as something FerroFORMS sits in front of."),
    Edge("bridge", "ehr", [(698, 204), (612, 204)], "ITS-REST", (655, 195, "middle"),
         why="The bridge reads the CDR and commits what it maps in, so the arrow points\n"
             "at the CDR."),
    Edge("bridge", "term", [(782, 160), (782, 88)], "$lookup, $translate", (774, 130, "end"),
         why="The bridge resolves and translates codes for the FHIR side."),
    Edge("bridge", "fhir", [(866, 186), (980, 186), (980, 144), (1000, 144)], "FHIR facade",
         (938, 174, "middle"), both=True,
         why="FHIR is an exchange, so this edge carries a head at both ends."),
    Edge("v2", "bridge", [(1000, 360), (840, 360), (840, 248)], "MLLP", (906, 351, "start"),
         why="Clinical HL7 Version 2 messages, received on the bridge's MLLP listener and mapped\n"
             "through HL7's Version 2 to FHIR guide."),
    Edge("bridge", "omop", [(866, 226), (980, 226), (980, 252), (1000, 252)], "SQL rows",
         (938, 214, "middle"),
         why="OMOP is a database schema, so this edge names no wire specification."),
    Edge("fed", "ehr", [(698, 460), (650, 460), (650, 236), (612, 236)], ITS_REST_AQL,
         (658, 412, "start"),
         why="The gateway queries the local record like any client, below the bridge's\n"
             "own read of it and into the CDR's right side, so the two never meet."),
    Edge("ehr", "pix", [(560, 248), (560, 440)], "PIXm, PDQm", (568, 344, "start"),
         why="The CDR is to look the subject of an EHR up at the index as a client\n"
             "(PIXm ITI-83, PDQm ITI-78), so its EHR_STATUS can carry the pseudonym the\n"
             "index mints. It implements no IHE profile and runs no identity of its own."),
    Edge("fed", "pix", [(698, 504), (620, 504)], "PIXm", (655, 495, "middle"),
         why="Where is the record: the gateway asks the index before it fans out."),
    Edge("task", "ehr", [(320, 440), (320, 380), (500, 380), (500, 248)], ITS_REST_AQL,
         (410, 369, "middle"),
         why="A work plan and a decision module read the record and commit back to it, over\n"
             "the same API any client uses. The line climbs from the services' row into\n"
             "the CDR's lower edge, left of the index's lookup and clear of every other line."),
    Edge("fed", "others", [(866, 484), (1000, 484)], ITS_REST_AQL, (946, 473, "middle"),
         why="A remote CDR is a node like the local one: the gateway sends it standard\n"
             "AQL scoped to that node's own EHR id and merges what comes back, with the\n"
             "node named in the result."),
    Edge("apps", "fed", [(72, 320), (72, 562), (782, 562), (782, 528)], ITS_REST_AQL,
         (600, 551, "middle"), around=True,
         why="The application tier: a client sends the gateway an ordinary AQL query and\n"
             "never learns it was federated. The line runs under the lower row, the one\n"
             "corridor where it crosses nothing."),
    Edge("apps", "task", [(100, 320), (100, 484), (206, 484)], "CDS Hooks", (136, 475, "middle"),
         why="An EPD asks the decision service at decision time over CDS Hooks, and a\n"
             "worklist calls FerroTASK's REST API on the ITS-REST binding. The line drops\n"
             "inside the federation call's corridor and meets nothing."),
]

LEGEND = (206, 752, "A grey box is a product whose development is paused.")


for _b in BOXES:
    _b.y += Y
for _e in EDGES:
    _e.points = [(x, y + Y) for x, y in _e.points]
    if _e.label_at:
        _e.label_at = (_e.label_at[0], _e.label_at[1] + Y, _e.label_at[2])
LEGEND = (LEGEND[0], LEGEND[1] + Y, LEGEND[2])


# --- geometry assertions ------------------------------------------------------

def rect_overlap(a, b, pad=0):
    return not (a[2] + pad <= b[0] or b[2] + pad <= a[0] or a[3] + pad <= b[1] or b[3] + pad <= a[1])


def box_rect(b):
    return (b.x, b.y, b.right, b.bottom)


def seg_hits_rect(p, q, r):
    """Does the closed segment p-q enter the open rectangle r."""
    (x1, y1), (x2, y2) = p, q
    x0, y0, x3, y3 = r
    if x1 == x2:
        return x0 < x1 < x3 and min(y1, y2) < y3 and max(y1, y2) > y0
    if y1 == y2:
        return y0 < y1 < y3 and min(x1, x2) < x3 and max(x1, x2) > x0
    raise AssertionError(f"edge segment {p}-{q} is not orthogonal")


def segs_cross(a, b):
    """Do two orthogonal segments share a point."""
    (ax1, ay1), (ax2, ay2) = a
    (bx1, by1), (bx2, by2) = b
    ax_lo, ax_hi = sorted((ax1, ax2))
    ay_lo, ay_hi = sorted((ay1, ay2))
    bx_lo, bx_hi = sorted((bx1, bx2))
    by_lo, by_hi = sorted((by1, by2))
    return ax_lo <= bx_hi and bx_lo <= ax_hi and ay_lo <= by_hi and by_lo <= ay_hi


def on_perimeter(pt, b):
    x, y = pt
    on_vertical = x in (b.x, b.right) and b.y <= y <= b.bottom
    on_horizontal = y in (b.y, b.bottom) and b.x <= x <= b.right
    return on_vertical or on_horizontal


def box_labels(b):
    """The text a box carries, as labels, so it is checked like any other."""
    out = []
    n = len(b.subs)
    if n == 0:
        ty = b.y + b.h / 2 + 5
    elif n == 1:
        ty = b.y + b.h / 2 - 3
    else:
        ty = b.y + 30
    out.append(Label(b.cx, ty, b.title, "middle", b.title_size, owner=b.key))
    for i, s in enumerate(b.subs):
        out.append(Label(b.cx, ty + 22 + 18 * i, s, "middle", 11.5, owner=b.key))
    return out


def check_boxes(boxes, edges):
    problems = []
    for i, a in enumerate(boxes):
        for b in boxes[i + 1:]:
            if rect_overlap(box_rect(a), box_rect(b), pad=8):
                problems.append(f"boxes {a.key} and {b.key} overlap or sit closer than 8px")
        if a.right > W or a.bottom > H or a.x < 0 or a.y < 0:
            problems.append(f"box {a.key} leaves the canvas")

    fx, fy, fw, fh = FRAME
    frame = (fx, fy, fx + fw, fy + fh)
    lx, ly, lw, lh = LIB_FRAME
    for b in boxes:
        r = box_rect(b)
        inside = r[0] >= frame[0] and r[1] >= frame[1] and r[2] <= frame[2] and r[3] <= frame[3]
        outside = not rect_overlap(r, frame, pad=8)
        if b.key in INSIDE and not inside:
            problems.append(f"box {b.key} is not wholly inside the frame")
        if b.key not in INSIDE and not outside:
            problems.append(f"box {b.key} is not wholly outside the frame")
        in_band = r[0] >= lx and r[1] >= ly and r[2] <= lx + lw and r[3] <= ly + lh
        if (b.key in LIBRARIES) != in_band:
            problems.append(f"box {b.key} is {'outside' if b.key in LIBRARIES else 'inside'} the library band")
        if b.key in LIBRARIES and (b.hue or b.planned):
            problems.append(f"library {b.key} carries a product hue or a planned outline")
    if any(e.src in LIBRARIES or e.dst in LIBRARIES for e in edges):
        problems.append("an edge reaches a library, which nothing calls over the network")
    if rect_overlap(frame, (lx, ly, lx + lw, ly + lh), pad=8):
        problems.append("the library band touches the instance frame")

    by_key = {b.key: b for b in boxes}
    for lab in (l for b in boxes for l in box_labels(b)):
        b = by_key[lab.owner]
        x0, y0, x1, y1 = lab.bbox()
        if x0 < b.x + 4 or x1 > b.right - 4 or y0 < b.y or y1 > b.bottom:
            problems.append(f"text '{lab.text}' does not fit box {lab.owner}")
    return problems


def on_segment(pt, p, q):
    return min(p[0], q[0]) <= pt[0] <= max(p[0], q[0]) and min(p[1], q[1]) <= pt[1] <= max(p[1], q[1])


def check_ends(e, by_key, by_pair):
    pts = e.points
    problems = []
    if e.branch_of:
        trunk = by_pair[e.branch_of]
        if not any(on_segment(pts[0], p, q) for p, q in zip(trunk.points, trunk.points[1:])):
            problems.append(f"edge {e.src}->{e.dst} forks off nothing")
    elif not on_perimeter(pts[0], by_key[e.src]):
        problems.append(f"edge {e.src}->{e.dst} starts off {e.src}")
    if not on_perimeter(pts[-1], by_key[e.dst]):
        problems.append(f"edge {e.src}->{e.dst} ends off {e.dst}")
    return problems


def check_course(e, boxes):
    pts = e.points
    problems = []
    for p, q in zip(pts, pts[1:]):
        if p == q:
            problems.append(f"edge {e.src}->{e.dst} has a zero-length segment")
        problems += [f"edge {e.src}->{e.dst} passes through {b.key}"
                     for b in boxes if seg_hits_rect(p, q, box_rect(b))]
    # No waypoint doubles back: each axis moves in one direction only,
    # unless the edge says it goes around something on purpose.
    if not e.around:
        for axis in (0, 1):
            series = [p[axis] for p in pts]
            steps = [b - a for a, b in zip(series, series[1:]) if b != a]
            if any(s > 0 for s in steps) and any(s < 0 for s in steps):
                problems.append(f"edge {e.src}->{e.dst} doubles back along {'xy'[axis]}")
    return problems


def check_edges(boxes, edges):
    by_key = {b.key: b for b in boxes}
    by_pair = {(e.src, e.dst): e for e in edges}
    problems = []
    for e in edges:
        problems += check_ends(e, by_key, by_pair)
        problems += check_course(e, boxes)
    return problems


def edge_segments(edges):
    return [(e, p, q) for e in edges for p, q in zip(e.points, e.points[1:])]


def related(ea, eb):
    return ea is eb or (ea.src, ea.dst) == eb.branch_of or (eb.src, eb.dst) == ea.branch_of


def take_hop(ea, pa, qa, eb, pb, qb, hops_used):
    # A crossing is allowed where the horizontal line declares a hop at
    # the vertical line's x, and each hop covers exactly one crossing.
    for horiz, hp, hq, vp in ((ea, pa, qa, pb), (eb, pb, qb, pa)):
        if hp[1] == hq[1] and vp[0] in horiz.hops and (id(horiz), vp[0]) not in hops_used:
            hops_used.add((id(horiz), vp[0]))
            return True
    return False


def check_crossings(edges):
    segments = edge_segments(edges)
    problems = []
    hops_used = set()
    for i, (ea, pa, qa) in enumerate(segments):
        for eb, pb, qb in segments[i + 1:]:
            if related(ea, eb) or not segs_cross((pa, qa), (pb, qb)):
                continue
            if not take_hop(ea, pa, qa, eb, pb, qb, hops_used):
                problems.append(f"edges {ea.src}->{ea.dst} and {eb.src}->{eb.dst} cross")
    problems += [f"edge {e.src}->{e.dst} hops at x={x} over nothing"
                 for e in edges for x in e.hops if (id(e), x) not in hops_used]
    return problems


def outline(rect):
    rx, ry, rw, rh = rect
    corners = [(rx, ry), (rx + rw, ry), (rx + rw, ry + rh), (rx, ry + rh), (rx, ry)]
    return list(zip(corners, corners[1:]))


def check_label(lab, boxes, segments):
    r = lab.bbox()
    margin = (r[0] - 5, r[1] - 5, r[2] + 5, r[3] + 5)
    problems = [f"label '{lab.text}' is within 8px of box {b.key}"
                for b in boxes if rect_overlap(r, box_rect(b), pad=8)]
    problems += [f"label '{lab.text}' touches edge {e.src}->{e.dst}"
                 for e, p, q in segments if seg_hits_rect(p, q, margin)]
    # The frame and the library band are lines too, and an edge label that
    # sits where an edge leaves the frame is the one most likely to land on it.
    for name, rect in (("the frame", FRAME), ("the library band", LIB_FRAME)):
        problems += [f"label '{lab.text}' touches the outline of {name}"
                     for p, q in outline(rect) if seg_hits_rect(p, q, margin)]
    return problems


def check_labels(boxes, edges):
    labels = [Label(e.label_at[0], e.label_at[1], e.label, e.label_at[2], 10.5, mono=True)
              for e in edges if e.label]
    labels.extend([
        Label(LEGEND[0] + 30, LEGEND[1] + 4, LEGEND[2], "start", 11),
        Label(FRAME[0] + 18, FRAME[1] + 24, FRAME_LABEL, "start", 11),
        Label(LIB_FRAME[0] + 18, LIB_FRAME[1] + 24, LIB_LABEL, "start", 11),
    ])
    segments = edge_segments(edges)
    problems = []
    for lab in labels:
        problems += check_label(lab, boxes, segments)
    for i, a in enumerate(labels):
        problems += [f"labels '{a.text}' and '{b.text}' overlap"
                     for b in labels[i + 1:] if rect_overlap(a.bbox(), b.bbox(), pad=8)]
    return problems


def check(boxes, edges):
    problems = (check_boxes(boxes, edges) + check_edges(boxes, edges)
                + check_crossings(edges) + check_labels(boxes, edges))
    if problems:
        sys.exit("ferrohealth-architecture: refusing to draw:\n  " + "\n  ".join(problems))


# --- drawing ------------------------------------------------------------------

def comment(text, indent="    "):
    lines = text.split("\n")
    assert len(lines) <= 8, f"comment over budget: {lines[0]}"
    if len(lines) == 1:
        return f"{indent}<!-- {lines[0]} -->\n"
    body = ("\n" + indent + "     ").join(lines)
    return f"{indent}<!-- {body} -->\n"


def head(tip, frm):
    """The arrowhead at tip, arriving from frm."""
    x, y = tip
    if frm[0] < x:
        return f"M{x} {y} l-9 -5.5 v11 z"
    if frm[0] > x:
        return f"M{x} {y} l9 -5.5 v11 z"
    if frm[1] > y:
        return f"M{x} {y} l-5.5 9 h11 z"
    return f"M{x} {y} l-5.5 -9 h11 z"


def shorten(p, q, by):
    """The point `by` before q on the segment p-q."""
    if p[0] == q[0]:
        return (q[0], q[1] - by if q[1] > p[1] else q[1] + by)
    return (q[0] - by if q[0] > p[0] else q[0] + by, q[1])


def fmt(v):
    return f"{v:g}"


def path_data(pts, hops):
    d = f"M{fmt(pts[0][0])} {fmt(pts[0][1])}"
    for (px, py), (qx, qy) in zip(pts, pts[1:]):
        if py != qy:
            d += f" V{fmt(qy)}"
            continue
        step = 1 if qx > px else -1
        for x in sorted((h for h in hops if min(px, qx) < h < max(px, qx)), reverse=step < 0):
            d += f" H{fmt(x - HOP * step)} A{HOP} {HOP} 0 0 1 {fmt(x + HOP * step)} {fmt(py)}"
        d += f" H{fmt(qx)}"
    return d


def edge_label(e):
    x, y, anchor = e.label_at
    lines = e.label.split("\n")
    body = e.label if len(lines) == 1 else "".join(
        f'<tspan x="{fmt(x)}" dy="{0 if i == 0 else LINE}">{t}</tspan>' for i, t in enumerate(lines))
    return (f'    <text class="edge-label" x="{fmt(x)}" y="{fmt(y)}" text-anchor="{anchor}" '
            f'font-family="{MONO}" font-size="10.5" fill="{MUTED[0]}">{body}</text>\n')


def draw_edge(e):
    pts = list(e.points)
    heads = [head(pts[-1], pts[-2])]
    pts[-1] = shorten(pts[-2], pts[-1], HEAD)
    if e.both:
        heads.append(head(pts[0], pts[1]))
        pts[0] = shorten(pts[1], pts[0], HEAD)
    d = path_data(pts, e.hops)
    dash = ' stroke-dasharray="5 4"' if e.planned else ""
    out = ""
    if e.why:
        out += comment(e.why)
    out += f'    <path class="edge" d="{d}" fill="none" stroke="{MUTED[0]}" stroke-width="1.6"{dash}/>\n'
    for hd in heads:
        out += f'    <path class="edge-head" d="{hd}" fill="{MUTED[0]}"/>\n'
    if e.label:
        out += edge_label(e)
    return out


def draw_box(b):
    out = ""
    if b.why:
        out += comment(b.why)
    cls = "box" + (f" box-{b.hue}" if b.hue else "") + (" box-paused" if b.paused else "")
    if b.paused:
        stroke, fill, tag = PAUSED_STROKE[0], MUTED[0], " tag-paused"
    elif b.hue:
        stroke, fill, tag = HUES[b.hue][0], HUES[b.hue][0], f" tag-{b.hue}"
    else:
        stroke, fill, tag = BOX_STROKE[0], INK[0], ""
    box_fill = PAUSED_FILL[0] if b.paused else BOX_FILL[0]
    dash = ' stroke-dasharray="6 4"' if b.planned else ""
    out += (f'    <rect class="{cls}" x="{fmt(b.x)}" y="{fmt(b.y)}" width="{fmt(b.w)}" height="{fmt(b.h)}" '
            f'rx="10" fill="{box_fill}" stroke="{stroke}" stroke-width="1.5"{dash}/>\n')
    labels = box_labels(b)
    title, subs = labels[0], labels[1:]
    out += (f'    <text class="label{tag}" x="{fmt(title.x)}" y="{fmt(title.y)}" text-anchor="middle" '
            f'font-size="{fmt(b.title_size)}" font-weight="700" fill="{fill}">{b.title}</text>\n')
    for s in subs:
        out += (f'    <text class="sub" x="{fmt(s.x)}" y="{fmt(s.y)}" text-anchor="middle" '
                f'font-size="11.5" font-weight="600" fill="{MUTED[0]}">{s.text}</text>\n')
    return out


def dark_style():
    rules = [
        f".ground {{ fill: {GROUND[1]} }}",
        f".box {{ fill: {BOX_FILL[1]}; stroke: {BOX_STROKE[1]} }}",
    ]
    rules += [f".box-{k} {{ stroke: {v[1]} }}" for k, v in HUES.items()]
    rules += [
        f".label {{ fill: {INK[1]} }}",
        f".sub, .edge-label, .legend {{ fill: {MUTED[1]} }}",
        f".edge {{ stroke: {MUTED[1]} }}",
        f".edge-head {{ fill: {MUTED[1]} }}",
        f".frame {{ stroke: {STEEL[1]} }}",
        f".frame-label {{ fill: {STEEL[1]} }}",
        f".lib-frame {{ stroke: {MUTED[1]} }}",
        f".lib-label {{ fill: {MUTED[1]} }}",
    ]
    rules += [f".tag-{k} {{ fill: {v[1]} }}" for k, v in HUES.items()]
    rules += [
        f".box-paused {{ fill: {PAUSED_FILL[1]}; stroke: {PAUSED_STROKE[1]} }}",
        f".tag-paused {{ fill: {MUTED[1]} }}",
    ]
    body = "\n".join(f"      {r}" for r in rules)
    return f"  <style>\n    @media (prefers-color-scheme: dark) {{\n{body}\n    }}\n  </style>\n"


TITLE = "What calls what across the FerroHEALTH family"
DESC = (
    "Seven products reach each other only over published protocols. FerroEHR, the openEHR CDR, is "
    "reached over the openEHR ITS-REST API and AQL, which any application can call directly, and it "
    "validates coded values against FerroTERM, the FHIR terminology server, as a client. FerroBRIDGE "
    "reads FerroEHR over ITS-REST, calls FerroTERM to look up and translate codes, exchanges "
    "resources with HL7 FHIR over its FHIR face in both directions, receives clinical HL7 Version 2 "
    "messages over MLLP, and writes typed rows into an OMOP Common Data Model database over SQL. "
    "FerroFORMS, the form builder, is paused and drawn in grey: a clinician uses it in a browser, and "
    "it expands value sets against FerroTERM and commits compositions to FerroEHR over ITS-REST. Three "
    "services frame the data path: FerroPIX, the Master Patient Index, owns identity and the IHE "
    "profiles, and FerroEHR is to look the subject of each EHR up there as a client over PIXm and "
    "PDQm; applications send FerroFED, the federation gateway, an ordinary AQL query, and it asks "
    "FerroPIX where the record is, then dispatches the query to FerroEHR and to other organisations' "
    "openEHR CDRs as federation nodes; and FerroTASK, the task planning and decision support "
    "server, answers applications over CDS Hooks, reads FerroEHR over ITS-REST and AQL, and commits "
    "the result of each plan and decision back to it. FerroSMART, the SMART App Launch authorization server, "
    "issues access tokens with the launch context behind the deployment's own sign-in, and each "
    "server checks the tokens it is handed through FerroSMART's ferrohealth-smart crate, against "
    "FerroSMART or any other authorization server the deployment names. A frame "
    "around the eight marks one FerroHEALTH instance serving one tenant; clinicians, applications, "
    "FHIR, HL7 Version 2 senders, OMOP and other organisations sit outside it. Under the frame, a band "
    "holds the three shared libraries the products are built from, which never run on their own: "
    "FerroAUDIT "
    "writes the audit trail and the EHDS access record, FerroUI holds the components of the operator "
    "consoles, every one of them server-rendered, and FerroSYS holds the system plumbing every product "
    "shares, from secrets and configuration to telemetry, health, the HTTP stack and the usage report."
)

HEADER = (
    "<!-- SPDX-FileCopyrightText: Cadasto B.V. -->\n"
    "<!-- SPDX-License-Identifier: LicenseRef-FerroHEALTH-Brand -->\n"
    "<!-- Drawn by scripts/diagrams/ferrohealth-architecture.py; edit that file, not\n"
    "     this one, and regenerate. Every colour is a presentation attribute, so a\n"
    "     renderer that drops the <style> element still draws the light palette; the\n"
    "     <style> holds only the dark override, because a CSS rule outranks a\n"
    "     presentation attribute. The ground is the page's surface colour, so the\n"
    "     file blends into the section it sits in. Left to right is the order data\n"
    "     moves, the four servers in the top row are the data path, and the\n"
    "     three services below them frame it. An arrowhead points at what is\n"
    "     called or written to. The band under the frame is the shared libraries. -->\n"
)


def render():
    check(BOXES, EDGES)
    out = HEADER
    out += (f'<svg xmlns="http://www.w3.org/2000/svg" width="{2 * W}" height="{2 * H}" '
            f'viewBox="0 0 {W} {H}" role="img" aria-labelledby="title desc">\n')
    out += f"  <title id=\"title\">{TITLE}</title>\n"
    out += f"  <desc id=\"desc\">{DESC}</desc>\n"
    out += dark_style()
    out += f'\n  <rect class="ground" width="{W}" height="{H}" rx="12" fill="{GROUND[0]}"/>\n\n'
    out += f'  <g font-family="{SANS}">\n\n'
    fx, fy, fw, fh = FRAME
    out += comment("The frame is one instance serving one tenant. Everything inside is\n"
                   "FerroHEALTH; everything outside is a caller, a target, or another\n"
                   "organisation. An organisation serving several tenants runs several.")
    out += (f'    <rect class="frame" x="{fmt(fx)}" y="{fmt(fy)}" width="{fmt(fw)}" height="{fmt(fh)}" rx="16" '
            f'fill="none" stroke="{STEEL[0]}" stroke-width="1.8"/>\n')
    out += (f'    <text class="frame-label" x="{fmt(fx + 18)}" y="{fmt(fy + 24)}" font-size="11" font-weight="700" '
            f'letter-spacing="0.06em" fill="{STEEL[0]}">{FRAME_LABEL}</text>\n\n')
    lx, ly, lw, lh = LIB_FRAME
    out += comment("The shared libraries: compiled into the products that use them, outside\n"
                   "the instance because none of them runs as a process of its own.")
    out += (f'    <rect class="lib-frame" x="{fmt(lx)}" y="{fmt(ly)}" width="{fmt(lw)}" height="{fmt(lh)}" rx="16" '
            f'fill="none" stroke="{MUTED[0]}" stroke-width="1.2"/>\n')
    out += (f'    <text class="lib-label" x="{fmt(lx + 18)}" y="{fmt(ly + 24)}" font-size="11" font-weight="700" '
            f'letter-spacing="0.06em" fill="{MUTED[0]}">{LIB_LABEL}</text>\n\n')
    for b in BOXES:
        out += draw_box(b) + "\n"
    for e in EDGES:
        out += draw_edge(e) + "\n"
    lx, ly, text = LEGEND
    out += ('    <rect class="box-paused" x="%s" y="%s" width="22" height="12" rx="3" '
            'fill="%s" stroke="%s" stroke-width="1.5"/>\n'
            % (fmt(lx), fmt(ly - 8), PAUSED_FILL[0], PAUSED_STROKE[0]))
    out += ('    <text class="legend" x="%s" y="%s" font-size="11" font-weight="600" fill="%s">%s</text>\n'
            % (fmt(lx + 30), fmt(ly + 4), MUTED[0], text))
    out += "\n  </g>\n</svg>\n"
    return out


def main(argv):
    if len(argv) != 2:
        sys.exit(f"usage: {argv[0]} OUT.svg")
    svg = render()
    with open(argv[1], "w", encoding="utf-8") as fh:
        fh.write(svg)


if __name__ == "__main__":
    main(sys.argv)
