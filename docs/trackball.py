# SPDX-License-Identifier: GPL-3.0-only
"""Original vector study of a right-handed thumb trackball.

Use draw_trackball(canvas) in a 300 × 360 pt coordinate space. Surrounding
paper is transparent. Anchor coordinates use PDF's bottom-left origin.
"""
from reportlab.lib.colors import HexColor

ANCHORS = {"front": (91, 317), "back": (107, 277), "wheel": (172, 301)}


def draw_trackball(c):
    """Draw the device and its three callout rings, preserving the PDF state."""
    def color(hex_value):
        return HexColor("#" + hex_value)

    def path(*segments):
        p = c.beginPath()
        p.moveTo(*segments[0])
        for segment in segments[1:]:
            if segment == "Z":
                p.close()
            elif len(segment) == 2:
                p.lineTo(*segment)
            else:
                p.curveTo(*segment)
        return p

    def oval(x, y, rx, ry):
        p = c.beginPath()
        p.ellipse(x - rx, y - ry, rx * 2, ry * 2)
        return p

    def paint(p, ink, opacity=1):
        c.saveState()
        c.setFillColor(color(ink))
        c.setFillAlpha(opacity)
        c.drawPath(p, stroke=0, fill=1)
        c.restoreState()

    def line(p, ink, width, opacity=1):
        c.saveState()
        c.setStrokeColor(color(ink))
        c.setStrokeAlpha(opacity)
        c.setLineWidth(width)
        c.drawPath(p, stroke=1, fill=0)
        c.restoreState()

    def shade(p, geometry, palette, positions=None, opacity=1):
        c.saveState()
        c.clipPath(p, stroke=0, fill=0)
        c.setFillAlpha(opacity)
        gradient = c.radialGradient if len(geometry) == 3 else c.linearGradient
        gradient(*geometry, [color(v) for v in palette.split()], positions=positions)
        c.restoreState()

    def soft_edge(p, ink, width, weight):
        for i in range(8):
            line(p, ink, width * (1 - i / 8), weight / 8)

    c.saveState()
    c.translate(0, 360)
    c.scale(1, -1)
    c.setLineJoin(1)
    c.setLineCap(1)

    # Sculpted palm rest and graphite lower rim.
    shell = path((80, 38), (88, 12, 110, 7, 133, 9),
                 (170, 10, 212, 42, 241, 86),
                 (264, 120, 277, 163, 275, 200),
                 (273, 253, 238, 303, 187, 331),
                 (154, 350, 119, 354, 94, 333),
                 (72, 316, 62, 285, 55, 249),
                 (51, 229, 42, 215, 33, 198),
                 (17, 165, 24, 136, 46, 105),
                 (64, 80, 71, 68, 80, 38), "Z")
    c.saveState()
    c.translate(0, 3)
    soft_edge(shell, "010b16", 13, .36)
    paint(shell, "283746")
    c.restoreState()
    shade(shell, (121, 112, 234), "ffffff f8fafc e7edf2 d7e0e6 a7b3bd 687989",
          [0, .46, .75, .85, .95, 1])
    c.saveState()
    c.clipPath(shell, stroke=0, fill=0)
    # Soft silver side profile and a narrow grazing highlight.
    shade(shell, (77, 251, 256, 306), "9aa7af ffffff f9fcfe c7ced7 93a5b8",
          [0, .19, .54, .83, 1], .45)
    side = path((232, 72), (289, 182, 254, 287, 153, 346),
                (270, 332, 322, 174, 250, 68), "Z")
    shade(side, (268, 201, 238, 176), "567089 99a7b4 f3f6fa", opacity=.23)
    soft_edge(shell, "667b8c", 14, .20)
    line(shell, "ffffff", 2.5, .7)
    line(shell, "657683", .9, .75)
    c.restoreState()

    # Individual button plates. The centre rail follows the angle of the hand.
    left_plate = path((72, 63), (82, 22, 89, 9, 125, 9),
                      (133, 9, 139, 10, 144, 11), (185, 101),
                      (161, 99, 143, 96, 127, 105),
                      (115, 111, 112, 117, 103, 114),
                      (93, 109, 89, 93, 73, 91), (64, 89), "Z")
    right_plate = path((145, 11.5), (179, 14, 226, 49, 249, 102),
                       (255, 118, 251, 123, 241, 118),
                       (226, 110, 202, 103, 185, 101),
                       (145, 11.5), "Z")
    for p in (left_plate, right_plate):
        soft_edge(p, "506171", 3.4, .20)
        line(p, "768391", 1.1)
    shade(left_plate, (80, 63, 162, 30), "b5bec7 e6ebef ffffff f3f5f8 dce1e6")
    shade(right_plate, (172, 54, 230, 18), "e5e9ed f7f9fc edeef2 c3ccd6 a3b0bb")
    line(path((144.5, 11), (185, 101)), "778391", .65)
    line(path((146, 13), (186.6, 100)), "ffffff", 1, .82)
    line(path((153, 97), (173, 98, 212, 103, 242, 116)), "ffffff", 1.15, .6)

    # Glossy inset for the wheel, rubber tyre, and narrow tactile grooves.
    c.saveState()
    c.translate(170.5, 59)
    c.rotate(-18)
    wheel_socket = c.beginPath()
    wheel_socket.roundRect(-12.5, -24.5, 25, 54, 11)
    soft_edge(wheel_socket, "687785", 5, .38)
    shade(wheel_socket, (-11, -15, 9, 10), "202c38 677482 b3bdc3 53606b 152431")
    line(wheel_socket, "364657", 1)
    tyre = c.beginPath()
    tyre.roundRect(-11, -21, 22, 49.5, 9)
    shade(tyre, (-11, 0, 11, 0), "798693 c5cfd4 f4f6f7 e7ebee a4b0ba 71808e",
          [0, .12, .37, .61, .90, 1])
    shade(tyre, (0, -21, 0, 29), "334554 e3e9ed ffffff b1bac1 5b6876",
          [0, .24, .52, .85, 1], .52)
    c.saveState()
    c.clipPath(tyre, stroke=0, fill=0)
    for i in range(24):
        y = -20 + i * 2
        line(path((-10.5, y), (-6, y - 1.6, 6, y - 1.6, 10.5, y)), "56687b", .43, .32)
        line(path((-10.5, y + .65), (-6, y - .95, 6, y - .95, 10.5, y + .65)),
             "ffffff", .5, .77)
    c.restoreState()
    line(tyre, "edf3f7", .65, .75)
    c.restoreState()

    # Raised forward and back switches with shallow, separate key wells.
    c.saveState()
    c.translate(99, 63)
    c.rotate(-21.8)
    rail = c.beginPath()
    rail.roundRect(-11, -34, 22, 69, 8)
    soft_edge(rail, "525e6a", 7, .34)
    shade(rail, (-11, 0, 11, 0), "9eabb5 67727e 293543 67737f")
    for y in (-18, 17):
        key = c.beginPath()
        key.roundRect(-10.2, y - 15.3, 19.5, 30.5, 4.5)
        c.saveState()
        c.translate(1.1, 1.8)
        paint(key, "42505b")
        c.restoreState()
        shade(key, (-10, y, 9, y), "b6c1c8 eff2f5 ffffff e9edf1 a5afb6",
              [0, .12, .42, .84, 1])
        line(key, "e9eef3", .56)
        line(path((-7, y - 12), (0, y - 14, 3, y - 14, 6, y - 12)), "ffffff", .9)
    c.restoreState()

    # Asymmetric thumb well and reflective ball.
    well = path((36, 164), (38, 136, 63, 109, 93, 103),
                (111, 99, 117, 107, 119, 126),
                (121, 151, 113, 179, 98, 193),
                (77, 212, 32, 197, 36, 164), "Z")
    soft_edge(well, "748394", 6, .25)
    shade(well, (60, 111, 84, 199), "99a7b4 f8fafb ffffff d5dce2 97a6b1")
    line(well, "fafbfc", .8)
    inner = path((38, 165), (41, 135, 71, 112, 92, 110),
                 (111, 108, 116, 127, 115, 145),
                 (115, 167, 108, 187, 91, 195),
                 (72, 203, 36, 193, 38, 165), "Z")
    shade(inner, (42, 141, 105, 182), "485f70 8395a3 2c4155 071928")
    c.saveState()
    c.clipPath(inner, stroke=0, fill=0)
    ball = oval(75, 155, 40.5, 42.4)
    shade(ball, (57, 129, 70), "e6f9ff a8dfe6 6aa8c6 447494 214a68 102d46 518ca6",
          [0, .23, .48, .67, .85, .94, 1])
    # Cool reflected fill and the broad studio light above the thumb.
    c.saveState()
    c.clipPath(ball, stroke=0, fill=0)
    rim = path((37, 166), (64, 197, 98, 192, 112, 161),
               (105, 217, 43, 209, 37, 166), "Z")
    shade(rim, (64, 181, 82, 196), "a9e8ed 5d879b 193d58", opacity=.37)
    shine = path((43, 151), (42, 140, 56, 119, 71, 119),
                 (77, 119, 78, 126, 73, 128),
                 (64, 131, 55, 141, 52, 151),
                 (50, 157, 43, 156, 43, 151), "Z")
    shade(shine, (56, 125, 64, 153), "ffffff dff6fd a6cfe4", opacity=.87)
    line(path((46, 148), (48, 139, 58, 127, 66, 124)), "ffffff", 1.1, .64)
    line(ball, "ebffff", 1.1, .46)
    c.restoreState()
    c.restoreState()
    line(inner, "496174", .45, .65)

    for x, y in ANCHORS.values():
        p = oval(x, 360 - y, 5.5, 5.5)
        line(p, "114653", 2.9, .8)
        line(p, "00e6d1", 1.8)
    c.restoreState()
