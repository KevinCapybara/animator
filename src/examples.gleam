//// The drawings that a browser with no saved library starts with: each one's
//// name and source.

pub const all = [
  #(
    "fan",
    "fn draw(shape_slider: Int) -> List(Path) {
  fan(30, Point(-200, -200))
}

fn fan(n: Int, start: Point) -> List(Path) {
  case n > 0 {
    True -> [Path(Line(start, Point(n * 10, 200)), 0, 30, 3), ..fan(n - 1, start)]
    False -> []
  }
}
",
  ),
  #(
    "square_spiral",
    "fn draw(shape_slider: Int) -> List(Path) {
  let turns = 20 + shape_slider / 4
  spiral(Point(0, 0), Point(1, 0), 0, turns)
}

fn spiral(p: Point, d: Point, i: Int, n: Int) -> List(Path) {
  case i == n {
    True -> []
    False -> {
      let len = { i / 2 + 1 } * 24
      let q = Point(p.x + d.x * len, p.y + d.y * len)
      [
        Path(Line(p, q), i * 3, i * 3 + 3, 3),
        ..spiral(q, Point(0 - d.y, d.x), i + 1, n)
      ]
    }
  }
}
",
  ),
  #(
    "string_art",
    "fn draw(shape_slider: Int) -> List(Path) {
  let n = 8 + shape_slider / 10
  list.flatten([
    quadrant(1, 1, n, 0),
    quadrant(-1, 1, n, n + 1),
    quadrant(-1, -1, n, { n + 1 } * 2),
    quadrant(1, -1, n, { n + 1 } * 3),
  ])
}

fn quadrant(sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {
  strings(0, sx, sy, n, base)
}

fn strings(i: Int, sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {
  case i > n {
    True -> []
    False -> {
      let a = Point(sx * 420 * i / n, 0)
      let b = Point(0, sy * 420 * { n - i } / n)
      let t = { base + i } * 2
      [Path(Line(a, b), t, t + 8, 2), ..strings(i + 1, sx, sy, n, base)]
    }
  }
}
",
  ),
  #(
    "tree",
    "fn draw(shape_slider: Int) -> List(Path) {
  let depth = 4 + shape_slider / 20
  branch(Point(0, 420), Point(0, -220), 0, depth)
}

fn branch(p: Point, d: Point, level: Int, depth: Int) -> List(Path) {
  case level == depth {
    True -> []
    False -> {
      let q = Point(p.x + d.x, p.y + d.y)
      let left = Point({ d.x - d.y } / 2, { d.y + d.x } / 2)
      let right = Point({ d.x + d.y } / 2, { d.y - d.x } / 2)
      [
        Path(Line(p, q), level * 4, level * 4 + 4, depth - level),
        ..list.append(
          branch(q, left, level + 1, depth),
          branch(q, right, level + 1, depth),
        )
      ]
    }
  }
}
",
  ),
  #(
    "morph",
    "fn draw(shape_slider: Int) -> List(Path) {
  list.append(
    text(Point(-300, -420), 100, [72, 73], 0),
    morph(square(), diamond(), 30, 70),
  )
}

fn square() -> List(Path) {
  [
    Path(Line(Point(-200, -200), Point(200, -200)), 0, 0, 4),
    Path(Line(Point(200, -200), Point(200, 200)), 0, 0, 4),
    Path(Line(Point(200, 200), Point(-200, 200)), 0, 0, 4),
    Path(Line(Point(-200, 200), Point(-200, -200)), 0, 0, 4),
  ]
}

fn diamond() -> List(Path) {
  [
    Path(Line(Point(0, -280), Point(280, 0)), 0, 0, 4),
    Path(Line(Point(280, 0), Point(0, 280)), 0, 0, 4),
    Path(Line(Point(0, 280), Point(-280, 0)), 0, 0, 4),
    Path(Line(Point(-280, 0), Point(0, -280)), 0, 0, 4),
  ]
}
",
  ),
  #(
    "hello",
    "fn draw(shape_slider: Int) -> List(Path) {
  let height = 70 + shape_slider
  let x = 0 - { 19 * height / 10 }
  list.append(
    text(Point(x, -30), height, [72, 69, 76, 76, 79], 0),
    text(Point(x, height + 20), height, [87, 79, 82, 76, 68], 32),
  )
}
",
  ),
  #(
    "house",
    "fn draw(shape_slider: Int) -> List(Path) {
  morph(triangle(), house(), 8, 48 + shape_slider / 2)
}

fn triangle() -> List(Path) {
  [
    Path(Line(Point(-200, 100), Point(200, 100)), 0, 0, 5),
    Path(Line(Point(200, 100), Point(0, -180)), 0, 0, 5),
    Path(Line(Point(0, -180), Point(-200, 100)), 0, 0, 5),
  ]
}

fn house() -> List(Path) {
  [
    Path(Line(Point(-200, 140), Point(200, 140)), 0, 0, 5),
    Path(Line(Point(200, 140), Point(200, -20)), 0, 0, 5),
    Path(Line(Point(200, -20), Point(0, -180)), 0, 0, 5),
    Path(Line(Point(0, -180), Point(-200, -20)), 0, 0, 5),
    Path(Line(Point(-200, -20), Point(-200, 140)), 0, 0, 5),
  ]
}
",
  ),
  #(
    "collapse",
    "fn draw(shape_slider: Int) -> List(Path) {
  let ground = 220
  let n = 7 + shape_slider / 15
  list.flatten([
    text(Point(-150, -300), 90, [70, 65, 76, 76], 0),
    [Path(Line(Point(-450, ground), Point(450, ground)), 0, 6, 3)],
    fall(towers(0, n), ground, 40),
  ])
}

fn towers(i: Int, n: Int) -> List(Path) {
  case i == n {
    True -> []
    False -> {
      let x = -360 + { 720 * i / n }
      let top = -260 + { i * 47 % 180 }
      [
        Path(Line(Point(x, 20), Point(x, top)), i * 2, i * 2, 8),
        ..towers(i + 1, n)
      ]
    }
  }
}
",
  ),
  #(
    "comet",
    "fn draw(shape_slider: Int) -> List(Path) {
  let n = 14 + shape_slider / 10
  list.append(star(), trail(0, n))
}

fn star() -> List(Path) {
  [
    Path(Line(Point(300, 120), Point(440, 240)), 0, 8, 3),
    Path(Line(Point(440, 120), Point(300, 240)), 8, 16, 3),
    Path(Line(Point(370, 100), Point(370, 260)), 16, 24, 3),
    Path(Line(Point(280, 180), Point(460, 180)), 24, 32, 3),
  ]
}

fn trail(i: Int, n: Int) -> List(Path) {
  case i == n {
    True -> []
    False -> {
      let x = -440 + { 760 * i / n }
      let y = -240 + { 400 * i / n }
      let t = i * 2
      [
        Path(LiveLine(Point(x, y), Point(x + 120, y + 64)), t, t + 6, 6),
        ..trail(i + 1, n)
      ]
    }
  }
}
",
  ),
]
