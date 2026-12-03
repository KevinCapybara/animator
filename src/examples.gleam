//// The drawings that a browser with no saved library starts with: each one's
//// name and source.

pub const all = [
  #(
    "stages",
    "fn draw(shape_slider: Int) -> List(Path) {
  triangle()
}

fn morph_stages() -> List(List(Path)) {
  [triangle(), square(), house(), star()]
}

fn triangle() -> List(Path) {
  [
    Path(Line(Point(-200, 100), Point(200, 100)), 0, 0, 4),
    Path(Line(Point(200, 100), Point(0, -180)), 0, 0, 4),
    Path(Line(Point(0, -180), Point(-200, 100)), 0, 0, 4),
  ]
}

fn square() -> List(Path) {
  [
    Path(Line(Point(-200, -200), Point(200, -200)), 0, 0, 4),
    Path(Line(Point(200, -200), Point(200, 200)), 0, 0, 4),
    Path(Line(Point(200, 200), Point(-200, 200)), 0, 0, 4),
    Path(Line(Point(-200, 200), Point(-200, -200)), 0, 0, 4),
  ]
}

fn house() -> List(Path) {
  [
    Path(Line(Point(-200, 140), Point(200, 140)), 0, 0, 4),
    Path(Line(Point(200, 140), Point(200, -20)), 0, 0, 4),
    Path(Line(Point(200, -20), Point(0, -180)), 0, 0, 4),
    Path(Line(Point(0, -180), Point(-200, -20)), 0, 0, 4),
    Path(Line(Point(-200, -20), Point(-200, 140)), 0, 0, 4),
  ]
}

fn star() -> List(Path) {
  [
    Path(Line(Point(-240, 0), Point(240, 0)), 0, 0, 4),
    Path(Line(Point(0, -240), Point(0, 240)), 0, 0, 4),
    Path(Line(Point(-170, -170), Point(170, 170)), 0, 0, 4),
    Path(Line(Point(170, -170), Point(-170, 170)), 0, 0, 4),
  ]
}
",
  ),
  #(
    "faces",
    "fn draw(shape_slider: Int) -> List(Path) {
  calm()
}

fn morph_stages() -> List(List(Path)) {
  [calm(), surprised(), grumpy(), sleepy(), joyful()]
}

fn chain(pts: List(Point)) -> List(Path) {
  case pts {
    [a, b, ..rest] -> [Path(Line(a, b), 0, 0, 4), ..chain([b, ..rest])]
    _ -> []
  }
}

fn face(
  head: List(Point),
  hair: List(Point),
  left_ear: List(Point),
  right_ear: List(Point),
  left_brow: List(Point),
  right_brow: List(Point),
  left_eye: List(Point),
  right_eye: List(Point),
  left_pupil: List(Point),
  right_pupil: List(Point),
  nose: List(Point),
  mouth: List(Point),
  left_cheek: List(Point),
  right_cheek: List(Point),
  shoulders: List(Point),
) -> List(Path) {
  list.flatten([
    chain(head),
    chain(hair),
    chain(left_ear),
    chain(right_ear),
    chain(left_brow),
    chain(right_brow),
    chain(left_eye),
    chain(right_eye),
    chain(left_pupil),
    chain(right_pupil),
    chain(nose),
    chain(mouth),
    chain(left_cheek),
    chain(right_cheek),
    chain(shoulders),
  ])
}

fn calm() -> List(Path) {
  face(
    [Point(0, -170), Point(75, -144), Point(130, -75), Point(150, 20), Point(130, 115), Point(75, 184), Point(0, 210), Point(-75, 184), Point(-130, 115), Point(-150, 20), Point(-130, -75), Point(-75, -144), Point(0, -170)],
    [Point(-120, -100), Point(-90, -200), Point(-60, -120), Point(-30, -210), Point(0, -140), Point(30, -210), Point(60, -120), Point(90, -200), Point(120, -100)],
    [Point(-155, -10), Point(-210, -90), Point(-140, -70), Point(-155, -10)],
    [Point(155, -10), Point(210, -90), Point(140, -70), Point(155, -10)],
    [Point(-95, -55), Point(-55, -78), Point(-15, -55)],
    [Point(15, -55), Point(55, -78), Point(95, -55)],
    [Point(-95, -15), Point(-55, -38), Point(-15, -15), Point(-55, 8), Point(-95, -15)],
    [Point(15, -15), Point(55, -38), Point(95, -15), Point(55, 8), Point(15, -15)],
    [Point(-64, -15), Point(-55, -24), Point(-46, -15), Point(-55, -6), Point(-64, -15)],
    [Point(46, -15), Point(55, -24), Point(64, -15), Point(55, -6), Point(46, -15)],
    [Point(0, -8), Point(0, 42), Point(-16, 58), Point(16, 58)],
    [Point(-70, 78), Point(-46, 100), Point(-22, 112), Point(0, 116), Point(22, 112), Point(46, 100), Point(70, 78)],
    [Point(-112, 48), Point(-96, 64), Point(-80, 48)],
    [Point(80, 48), Point(96, 64), Point(112, 48)],
    [Point(-210, 330), Point(-90, 280), Point(-42, 214), Point(0, 206), Point(42, 214), Point(90, 280), Point(210, 330)],
  )
}

fn surprised() -> List(Path) {
  face(
    [Point(0, -175), Point(85, -151), Point(147, -88), Point(170, 0), Point(147, 88), Point(85, 151), Point(0, 175), Point(-85, 151), Point(-147, 88), Point(-170, 0), Point(-147, -88), Point(-85, -151), Point(0, -175)],
    [Point(-140, -90), Point(-100, -270), Point(-65, -110), Point(-32, -290), Point(0, -120), Point(32, -290), Point(65, -110), Point(100, -270), Point(140, -90)],
    [Point(-168, -50), Point(-240, -160), Point(-148, -120), Point(-168, -50)],
    [Point(168, -50), Point(240, -160), Point(148, -120), Point(168, -50)],
    [Point(-105, -118), Point(-55, -124), Point(-8, -118)],
    [Point(8, -118), Point(55, -124), Point(105, -118)],
    [Point(-92, -48), Point(-55, -86), Point(-18, -48), Point(-55, -10), Point(-92, -48)],
    [Point(18, -48), Point(55, -86), Point(92, -48), Point(55, -10), Point(18, -48)],
    [Point(-70, -48), Point(-55, -66), Point(-40, -48), Point(-55, -30), Point(-70, -48)],
    [Point(40, -48), Point(55, -66), Point(70, -48), Point(55, -30), Point(40, -48)],
    [Point(0, -28), Point(0, 18), Point(-14, 32), Point(14, 32)],
    [Point(-40, 72), Point(-18, 52), Point(18, 52), Point(40, 72), Point(18, 112), Point(-18, 112), Point(-40, 72)],
    [Point(-118, 8), Point(-100, 28), Point(-82, 8)],
    [Point(82, 8), Point(100, 28), Point(118, 8)],
    [Point(-170, 290), Point(-72, 240), Point(-36, 180), Point(0, 172), Point(36, 180), Point(72, 240), Point(170, 290)],
  )
}

fn grumpy() -> List(Path) {
  face(
    [Point(0, -80), Point(93, -63), Point(160, -15), Point(185, 50), Point(160, 115), Point(93, 163), Point(0, 180), Point(-93, 163), Point(-160, 115), Point(-185, 50), Point(-160, -15), Point(-93, -63), Point(0, -80)],
    [Point(-130, -70), Point(-95, -165), Point(-65, -90), Point(-32, -175), Point(0, -100), Point(32, -175), Point(65, -90), Point(95, -165), Point(130, -70)],
    [Point(-180, 30), Point(-250, 55), Point(-175, 85), Point(-180, 30)],
    [Point(180, 30), Point(250, 55), Point(175, 85), Point(180, 30)],
    [Point(-108, -28), Point(-58, -8), Point(-12, 12)],
    [Point(12, 12), Point(58, -8), Point(108, -28)],
    [Point(-96, 8), Point(-55, -2), Point(-14, 8), Point(-55, 22), Point(-96, 8)],
    [Point(14, 8), Point(55, -2), Point(96, 8), Point(55, 22), Point(14, 8)],
    [Point(-62, 12), Point(-55, 6), Point(-48, 12), Point(-55, 18), Point(-62, 12)],
    [Point(48, 12), Point(55, 6), Point(62, 12), Point(55, 18), Point(48, 12)],
    [Point(0, 20), Point(8, 78), Point(-20, 92), Point(24, 88)],
    [Point(-68, 124), Point(-44, 108), Point(-20, 100), Point(0, 98), Point(20, 100), Point(44, 108), Point(68, 124)],
    [Point(-125, 78), Point(-108, 96), Point(-90, 78)],
    [Point(90, 78), Point(108, 96), Point(125, 78)],
    [Point(-250, 380), Point(-110, 330), Point(-55, 230), Point(0, 214), Point(55, 230), Point(110, 330), Point(250, 380)],
  )
}

fn sleepy() -> List(Path) {
  face(
    [Point(0, -140), Point(80, -110), Point(140, -40), Point(155, 40), Point(140, 120), Point(80, 175), Point(0, 195), Point(-80, 175), Point(-140, 120), Point(-155, 40), Point(-140, -40), Point(-80, -110), Point(0, -140)],
    [Point(-125, -95), Point(-95, -180), Point(-60, -105), Point(-30, -190), Point(0, -115), Point(30, -190), Point(60, -105), Point(95, -180), Point(125, -95)],
    [Point(-160, 15), Point(-205, 30), Point(-150, 50), Point(-160, 15)],
    [Point(160, 15), Point(205, 30), Point(150, 50), Point(160, 15)],
    [Point(-95, -18), Point(-55, -30), Point(-15, -18)],
    [Point(15, -18), Point(55, -30), Point(95, -18)],
    [Point(-90, 12), Point(-55, 6), Point(-20, 12), Point(-55, 18), Point(-90, 12)],
    [Point(20, 12), Point(55, 6), Point(90, 12), Point(55, 18), Point(20, 12)],
    [Point(-60, 12), Point(-55, 8), Point(-50, 12), Point(-55, 16), Point(-60, 12)],
    [Point(50, 12), Point(55, 8), Point(60, 12), Point(55, 16), Point(50, 12)],
    [Point(0, 22), Point(0, 58), Point(-12, 68), Point(12, 68)],
    [Point(-40, 96), Point(-25, 106), Point(-10, 112), Point(0, 114), Point(10, 112), Point(25, 106), Point(40, 96)],
    [Point(-100, 72), Point(-88, 84), Point(-76, 72)],
    [Point(76, 72), Point(88, 84), Point(100, 72)],
    [Point(-230, 360), Point(-100, 310), Point(-48, 230), Point(0, 220), Point(48, 230), Point(100, 310), Point(230, 360)],
  )
}

fn joyful() -> List(Path) {
  face(
    [Point(0, -185), Point(85, -155), Point(145, -70), Point(160, 15), Point(140, 110), Point(80, 175), Point(0, 200), Point(-80, 175), Point(-140, 110), Point(-160, 15), Point(-145, -70), Point(-85, -155), Point(0, -185)],
    [Point(-130, -125), Point(-95, -240), Point(-60, -145), Point(-30, -255), Point(0, -155), Point(30, -255), Point(60, -145), Point(95, -240), Point(130, -125)],
    [Point(-160, -30), Point(-215, -115), Point(-145, -80), Point(-160, -30)],
    [Point(160, -30), Point(215, -115), Point(145, -80), Point(160, -30)],
    [Point(-100, -72), Point(-55, -102), Point(-12, -72)],
    [Point(12, -72), Point(55, -102), Point(100, -72)],
    [Point(-95, -8), Point(-55, -32), Point(-15, -8), Point(-55, -14), Point(-95, -8)],
    [Point(15, -8), Point(55, -32), Point(95, -8), Point(55, -14), Point(15, -8)],
    [Point(-62, -18), Point(-55, -26), Point(-48, -18), Point(-55, -12), Point(-62, -18)],
    [Point(48, -18), Point(55, -26), Point(62, -18), Point(55, -12), Point(48, -18)],
    [Point(0, -12), Point(0, 36), Point(-14, 50), Point(14, 50)],
    [Point(-95, 68), Point(-60, 118), Point(-28, 142), Point(0, 150), Point(28, 142), Point(60, 118), Point(95, 68)],
    [Point(-122, 32), Point(-102, 58), Point(-82, 32)],
    [Point(82, 32), Point(102, 58), Point(122, 32)],
    [Point(-190, 300), Point(-80, 248), Point(-38, 188), Point(0, 180), Point(38, 188), Point(80, 248), Point(190, 300)],
  )
}
",
  ),
  #(
    "christmas_tree",
    "fn draw(shape_slider: Int) -> List(Path) {
  phase(1)
}

fn morph_stages() -> List(List(Path)) {
  [
    phase(1),
    phase(2),
    phase(3),
    phase(4),
    phase(5),
    phase(6),
    phase(7),
    phase(8),
    phase(9),
    phase(10),
  ]
}

fn phase(n: Int) -> List(Path) {
  list.flatten([
    trunk(n),
    foliage(n),
    case n >= 4 {
      True -> star()
      False -> []
    },
    case n >= 5 {
      True -> boughs()
      False -> []
    },
    case n >= 6 {
      True -> garland()
      False -> []
    },
    case n >= 7 {
      True -> baubles()
      False -> []
    },
    case n >= 8 {
      True -> list.flatten([more_baubles(), pot()])
      False -> []
    },
    case n >= 9 {
      True -> list.flatten([lights(), skirt()])
      False -> []
    },
    case n >= 10 {
      True -> finale()
      False -> []
    },
  ])
}

fn edge(a: Point, b: Point, w: Int) -> Path {
  Path(Line(a, b), 0, 0, w)
}

fn chain(pts: List(Point), w: Int) -> List(Path) {
  case pts {
    [a, b, ..rest] -> [edge(a, b, w), ..chain([b, ..rest], w)]
    _ -> []
  }
}

fn tri(a: Point, b: Point, c: Point) -> List(Path) {
  [edge(a, b, 5), edge(b, c, 5), edge(c, a, 5)]
}

fn diamond(x: Int, y: Int, r: Int) -> List(Path) {
  [
    edge(Point(x, y - r), Point(x + r, y), 4),
    edge(Point(x + r, y), Point(x, y + r), 4),
    edge(Point(x, y + r), Point(x - r, y), 4),
    edge(Point(x - r, y), Point(x, y - r), 4),
  ]
}

fn spark(x: Int, y: Int, r: Int) -> List(Path) {
  [
    edge(Point(x - r, y - r), Point(x + r, y + r), 2),
    edge(Point(x - r, y + r), Point(x + r, y - r), 2),
  ]
}

fn flake(x: Int, y: Int, r: Int) -> List(Path) {
  let h = r / 2
  [
    edge(Point(x, y - r), Point(x, y + r), 2),
    edge(Point(x - r, y - h), Point(x + r, y + h), 2),
    edge(Point(x - r, y + h), Point(x + r, y - h), 2),
  ]
}

fn trunk(n: Int) -> List(Path) {
  case n {
    1 -> [
      edge(Point(-14, 50), Point(-20, 250), 8),
      edge(Point(-20, 250), Point(20, 250), 8),
      edge(Point(20, 250), Point(14, 50), 8),
    ]
    2 -> [
      edge(Point(-16, 95), Point(-24, 315), 8),
      edge(Point(-24, 315), Point(24, 315), 8),
      edge(Point(24, 315), Point(16, 95), 8),
    ]
    _ -> [
      edge(Point(-18, 130), Point(-28, 345), 8),
      edge(Point(-28, 345), Point(28, 345), 8),
      edge(Point(28, 345), Point(18, 130), 8),
    ]
  }
}

fn foliage(n: Int) -> List(Path) {
  case n {
    1 -> bottom(1)
    2 -> list.append(bottom(2), mid(2))
    _ -> list.flatten([bottom(3), mid(3), top()])
  }
}

fn bottom(n: Int) -> List(Path) {
  case n {
    1 -> tri(Point(0, -160), Point(-150, 90), Point(150, 90))
    2 -> tri(Point(0, -40), Point(-210, 160), Point(210, 160))
    _ -> tri(Point(0, -15), Point(-250, 195), Point(250, 195))
  }
}

fn mid(n: Int) -> List(Path) {
  case n {
    2 -> tri(Point(0, -250), Point(-120, -10), Point(120, -10))
    _ -> tri(Point(0, -155), Point(-175, 35), Point(175, 35))
  }
}

fn top() -> List(Path) {
  tri(Point(0, -315), Point(-100, -95), Point(100, -95))
}

fn star() -> List(Path) {
  [
    edge(Point(0, -412), Point(31, -318), 4),
    edge(Point(31, -318), Point(-50, -376), 4),
    edge(Point(-50, -376), Point(50, -376), 4),
    edge(Point(50, -376), Point(-31, -318), 4),
    edge(Point(-31, -318), Point(0, -412), 4),
  ]
}

fn boughs() -> List(Path) {
  list.flatten([
    [
      edge(Point(0, -230), Point(-62, -140), 2),
      edge(Point(0, -230), Point(62, -140), 2),
      edge(Point(0, -175), Point(-82, -112), 2),
      edge(Point(0, -175), Point(82, -112), 2),
      edge(Point(0, -80), Point(-115, -5), 2),
      edge(Point(0, -80), Point(115, -5), 2),
      edge(Point(0, -25), Point(-150, 22), 2),
      edge(Point(0, -25), Point(150, 22), 2),
      edge(Point(0, 40), Point(-165, 145), 2),
      edge(Point(0, 40), Point(165, 145), 2),
      edge(Point(0, 95), Point(-205, 175), 2),
      edge(Point(0, 95), Point(205, 175), 2),
      edge(Point(0, 145), Point(-130, 190), 2),
      edge(Point(0, 145), Point(130, 190), 2),
    ],
    [
      edge(Point(-45, -216), Point(-78, -198), 3),
      edge(Point(45, -216), Point(78, -198), 3),
      edge(Point(-75, -150), Point(-112, -132), 3),
      edge(Point(75, -150), Point(112, -132), 3),
      edge(Point(-70, -79), Point(-112, -58), 3),
      edge(Point(70, -79), Point(112, -58), 3),
      edge(Point(-123, -22), Point(-168, -2), 3),
      edge(Point(123, -22), Point(168, -2), 3),
      edge(Point(-158, 16), Point(-198, 30), 3),
      edge(Point(158, 16), Point(198, 30), 3),
      edge(Point(-88, 55), Point(-128, 68), 3),
      edge(Point(88, 55), Point(128, 68), 3),
      edge(Point(-138, 100), Point(-182, 112), 3),
      edge(Point(138, 100), Point(182, 112), 3),
      edge(Point(-200, 153), Point(-242, 164), 3),
      edge(Point(200, 153), Point(242, 164), 3),
    ],
  ])
}

fn garland() -> List(Path) {
  list.flatten([
    chain(
      [
        Point(-72, -205),
        Point(-32, -162),
        Point(0, -198),
        Point(32, -162),
        Point(72, -205),
      ],
      3,
    ),
    chain(
      [
        Point(-148, -45),
        Point(-80, 8),
        Point(-15, -32),
        Point(45, 12),
        Point(110, -22),
        Point(158, 8),
      ],
      3,
    ),
    chain(
      [
        Point(-215, 45),
        Point(-145, 112),
        Point(-70, 55),
        Point(0, 120),
        Point(75, 52),
        Point(145, 115),
        Point(215, 42),
      ],
      3,
    ),
    chain(
      [
        Point(-185, 135),
        Point(-105, 178),
        Point(-25, 140),
        Point(55, 182),
        Point(135, 138),
        Point(205, 175),
      ],
      3,
    ),
  ])
}

fn baubles() -> List(Path) {
  list.flatten([
    diamond(0, -220, 13),
    diamond(-78, -28, 14),
    diamond(72, 2, 14),
    diamond(-145, 108, 16),
    diamond(48, 142, 16),
    diamond(175, 88, 13),
    diamond(-35, 68, 12),
  ])
}

fn more_baubles() -> List(Path) {
  list.flatten([
    diamond(-36, -155, 10),
    diamond(42, -175, 11),
    diamond(-18, -88, 11),
    diamond(128, -18, 12),
    diamond(-142, 12, 11),
    diamond(-200, 152, 12),
    diamond(102, 172, 13),
    diamond(-88, 168, 11),
    diamond(198, 148, 11),
    diamond(8, 178, 14),
  ])
}

fn pot() -> List(Path) {
  [
    edge(Point(-100, 322), Point(100, 322), 6),
    edge(Point(-82, 332), Point(-50, 428), 6),
    edge(Point(-50, 428), Point(50, 428), 6),
    edge(Point(50, 428), Point(82, 332), 6),
    edge(Point(82, 332), Point(-82, 332), 6),
  ]
}

fn lights() -> List(Path) {
  list.flatten([
    spark(-30, -249, 8),
    spark(30, -249, 8),
    spark(-60, -183, 8),
    spark(60, -183, 8),
    spark(-85, -128, 8),
    spark(85, -128, 8),
    spark(-61, -89, 8),
    spark(61, -89, 8),
    spark(-114, -32, 8),
    spark(114, -32, 8),
    spark(-158, 16, 8),
    spark(158, 16, 8),
    spark(-75, 48, 8),
    spark(75, 48, 8),
    spark(-138, 100, 8),
    spark(138, 100, 8),
    spark(-200, 153, 8),
    spark(200, 153, 8),
    spark(0, -250, 7),
    spark(0, -60, 7),
    spark(0, 80, 7),
    spark(-40, 155, 7),
    spark(95, 70, 7),
  ])
}

fn skirt() -> List(Path) {
  chain(
    [
      Point(-150, 248),
      Point(-80, 226),
      Point(0, 218),
      Point(80, 226),
      Point(150, 248),
      Point(105, 286),
      Point(40, 304),
      Point(-40, 304),
      Point(-105, 286),
      Point(-150, 248),
    ],
    4,
  )
}

fn finale() -> List(Path) {
  list.flatten([
    icicles(),
    present(-255, 328, -108, 438, -181),
    present(112, 342, 258, 438, 185),
    bow(-181, 328),
    bow(185, 342),
    cane(),
    snow(),
  ])
}

fn icicles() -> List(Path) {
  [
    edge(Point(-70, -95), Point(-70, -58), 2),
    edge(Point(-22, -95), Point(-22, -46), 2),
    edge(Point(28, -95), Point(28, -60), 2),
    edge(Point(68, -95), Point(68, -68), 2),
    edge(Point(-140, 35), Point(-140, 78), 2),
    edge(Point(-55, 35), Point(-55, 88), 2),
    edge(Point(18, 35), Point(18, 72), 2),
    edge(Point(95, 35), Point(95, 92), 2),
    edge(Point(152, 35), Point(152, 68), 2),
    edge(Point(-185, 195), Point(-185, 238), 2),
    edge(Point(-55, 195), Point(-55, 248), 2),
    edge(Point(48, 195), Point(48, 232), 2),
    edge(Point(165, 195), Point(165, 252), 2),
  ]
}

fn present(x1: Int, y1: Int, x2: Int, y2: Int, mx: Int) -> List(Path) {
  let my = { y1 + y2 } / 2
  [
    edge(Point(x1, y1), Point(x2, y1), 4),
    edge(Point(x2, y1), Point(x2, y2), 4),
    edge(Point(x2, y2), Point(x1, y2), 4),
    edge(Point(x1, y2), Point(x1, y1), 4),
    edge(Point(mx, y1), Point(mx, y2), 3),
    edge(Point(x1, my), Point(x2, my), 3),
  ]
}

fn bow(x: Int, y: Int) -> List(Path) {
  [
    edge(Point(x - 24, y), Point(x - 8, y - 30), 3),
    edge(Point(x - 8, y - 30), Point(x, y - 4), 3),
    edge(Point(x, y - 4), Point(x + 8, y - 30), 3),
    edge(Point(x + 8, y - 30), Point(x + 24, y), 3),
  ]
}

fn cane() -> List(Path) {
  list.append(
    chain(
      [
        Point(292, 438),
        Point(292, 300),
        Point(308, 268),
        Point(338, 262),
        Point(360, 286),
        Point(354, 328),
      ],
      6,
    ),
    [
      edge(Point(280, 410), Point(304, 410), 2),
      edge(Point(280, 378), Point(304, 378), 2),
      edge(Point(280, 346), Point(304, 346), 2),
      edge(Point(280, 314), Point(304, 314), 2),
    ],
  )
}

fn snow() -> List(Path) {
  list.flatten([
    flake(-400, -360, 24),
    flake(-330, -190, 16),
    flake(-415, -10, 22),
    flake(-375, 190, 18),
    flake(-430, 350, 14),
    flake(365, -390, 22),
    flake(435, -190, 26),
    flake(395, 10, 16),
    flake(450, 210, 18),
    flake(300, -455, 12),
    flake(-250, -455, 14),
    spark(-300, -320, 5),
    spark(270, -300, 5),
    spark(-355, 90, 5),
    spark(330, 120, 5),
    spark(0, -470, 6),
  ])
}
",
  ),
  #(
    "fish",
    "fn draw(shape_slider: Int) -> List(Path) {
  goldfish()
}

fn morph_stages() -> List(List(Path)) {
  [goldfish(), trout(), sea_bass(), whale(), shark()]
}

fn edge(a: Point, b: Point, w: Int) -> Path {
  Path(Line(a, b), 0, 0, w)
}

fn chain(pts: List(Point), w: Int) -> List(Path) {
  case pts {
    [a, b, ..rest] -> [edge(a, b, w), ..chain([b, ..rest], w)]
    _ -> []
  }
}

fn eye(x: Int, y: Int, r: Int) -> List(Path) {
  chain(
    [
      Point(x - r, y),
      Point(x, y - r),
      Point(x + r, y),
      Point(x, y + r),
      Point(x - r, y),
    ],
    3,
  )
}

fn spot(x: Int, y: Int) -> List(Path) {
  [
    edge(Point(x - 6, y - 6), Point(x + 6, y + 6), 2),
    edge(Point(x - 6, y + 6), Point(x + 6, y - 6), 2),
  ]
}

fn goldfish() -> List(Path) {
  list.flatten([
    chain(
      [
        Point(70, 0),
        Point(50, -32),
        Point(0, -42),
        Point(-40, -26),
        Point(-62, 0),
        Point(-40, 26),
        Point(0, 42),
        Point(50, 32),
        Point(70, 0),
      ],
      5,
    ),
    chain(
      [
        Point(-62, 0),
        Point(-125, -40),
        Point(-105, 0),
        Point(-125, 40),
        Point(-62, 0),
      ],
      5,
    ),
    eye(38, -8, 7),
    chain([Point(66, 8), Point(50, 16)], 3),
  ])
}

fn trout() -> List(Path) {
  list.flatten([
    chain(
      [
        Point(200, 8),
        Point(160, -14),
        Point(90, -32),
        Point(10, -30),
        Point(-70, -16),
        Point(-135, -2),
        Point(-150, 14),
        Point(-85, 26),
        Point(5, 34),
        Point(95, 28),
        Point(160, 18),
        Point(200, 8),
      ],
      4,
    ),
    chain(
      [
        Point(-150, 4),
        Point(-240, -46),
        Point(-198, 4),
        Point(-240, 54),
        Point(-150, 18),
      ],
      4,
    ),
    chain(
      [Point(40, -30), Point(12, -78), Point(-18, -64), Point(-48, -24)],
      4,
    ),
    chain([Point(-78, -18), Point(-102, -44), Point(-122, -8)], 3),
    chain([Point(105, 12), Point(155, 55), Point(95, 30)], 3),
    chain([Point(12, 32), Point(0, 64), Point(-22, 30)], 3),
    chain([Point(-48, 28), Point(-82, 64), Point(-112, 20)], 3),
    eye(148, -2, 8),
    chain([Point(-120, 10), Point(170, 6)], 2),
    spot(30, -8),
    spot(-10, 6),
    spot(70, 4),
    spot(110, -6),
    spot(-40, 2),
    spot(50, 14),
    spot(-60, 12),
    spot(0, -16),
  ])
}

fn sea_bass() -> List(Path) {
  list.flatten([
    chain(
      [
        Point(250, 28),
        Point(210, -42),
        Point(125, -112),
        Point(15, -132),
        Point(-85, -98),
        Point(-165, -32),
        Point(-190, 38),
        Point(-115, 112),
        Point(5, 148),
        Point(125, 122),
        Point(215, 72),
        Point(250, 28),
      ],
      5,
    ),
    chain(
      [
        Point(125, -112),
        Point(70, -210),
        Point(30, -150),
        Point(-15, -200),
        Point(-70, -140),
        Point(-85, -98),
      ],
      5,
    ),
    chain(
      [
        Point(-190, 12),
        Point(-335, -72),
        Point(-268, 18),
        Point(-335, 102),
        Point(-190, 52),
      ],
      5,
    ),
    chain([Point(218, 68), Point(248, 145), Point(160, 103)], 4),
    chain(
      [Point(-5, 140), Point(-55, 205), Point(-120, 168), Point(-155, 82)],
      4,
    ),
    chain(
      [Point(248, 34), Point(222, 54), Point(236, 46), Point(248, 34)],
      3,
    ),
    eye(180, -12, 16),
    chain([Point(-150, 20), Point(210, 8)], 2),
  ])
}

fn whale() -> List(Path) {
  list.flatten([
    chain(
      [
        Point(370, -25),
        Point(358, -95),
        Point(320, -140),
        Point(230, -172),
        Point(110, -188),
        Point(-10, -168),
        Point(-140, -105),
        Point(-230, -55),
        Point(-285, -12),
        Point(-295, 8),
        Point(-270, 28),
        Point(-200, 78),
        Point(-70, 140),
        Point(70, 185),
        Point(200, 170),
        Point(310, 105),
        Point(358, 35),
        Point(372, 0),
        Point(370, -25),
      ],
      5,
    ),
    chain(
      [
        Point(-288, -8),
        Point(-340, -48),
        Point(-395, -92),
        Point(-455, -48),
        Point(-390, -8),
        Point(-345, 2),
        Point(-400, 16),
        Point(-460, 58),
        Point(-400, 112),
        Point(-340, 52),
        Point(-282, 24),
      ],
      5,
    ),
    chain(
      [Point(248, -158), Point(240, -176), Point(266, -176), Point(258, -158)],
      3,
    ),
    chain([Point(253, -176), Point(205, -265)], 3),
    chain([Point(253, -176), Point(258, -285)], 3),
    chain([Point(253, -176), Point(308, -255)], 3),
    chain(
      [
        Point(210, 100),
        Point(95, 205),
        Point(30, 248),
        Point(75, 188),
        Point(165, 118),
      ],
      4,
    ),
    eye(330, -30, 8),
    chain([Point(368, -4), Point(300, 55), Point(215, 95)], 3),
    chain([Point(20, -172), Point(0, -208), Point(-24, -160)], 4),
    chain([Point(310, 62), Point(255, 125)], 3),
    chain([Point(332, 48), Point(278, 108)], 3),
    chain([Point(352, 32), Point(302, 92)], 3),
  ])
}

fn shark() -> List(Path) {
  list.flatten([
    chain(
      [
        Point(335, -20),
        Point(270, -48),
        Point(165, -62),
        Point(40, -50),
        Point(-80, -28),
        Point(-185, -4),
        Point(-220, 18),
        Point(-175, 36),
        Point(-55, 50),
        Point(70, 56),
        Point(175, 38),
        Point(230, 36),
        Point(305, 22),
        Point(255, 4),
        Point(300, -4),
        Point(335, -20),
      ],
      5,
    ),
    chain([Point(35, -52), Point(-8, -190), Point(-62, -36)], 5),
    chain(
      [
        Point(-215, 6),
        Point(-375, -125),
        Point(-312, -12),
        Point(-348, 68),
        Point(-208, 28),
      ],
      5,
    ),
    chain([Point(155, 16), Point(225, 128), Point(90, 48)], 4),
    chain([Point(-105, -22), Point(-122, -58), Point(-148, -10)], 3),
    chain([Point(-95, 42), Point(-128, 78), Point(-158, 28)], 3),
    chain([Point(155, -28), Point(150, 12)], 3),
    chain([Point(174, -26), Point(169, 14)], 3),
    chain([Point(193, -22), Point(188, 14)], 3),
    chain([Point(212, -18), Point(207, 12)], 3),
    chain([Point(231, -14), Point(226, 8)], 3),
    chain(
      [
        Point(296, -2),
        Point(288, 14),
        Point(280, -2),
        Point(272, 14),
        Point(264, -2),
        Point(256, 14),
      ],
      3,
    ),
    eye(278, -28, 7),
    chain([Point(258, -44), Point(305, -22)], 3),
  ])
}
",
  ),
]
