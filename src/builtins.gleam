//// The built-in functions of the draw mini-language: random, the type
//// constructors, universal equality, the integer operators/comparisons, the
//// boolean operators, and a curated subset of gleam/list.
////
//// global_frame() produces a global frame that binds the built-ins, to which
//// parser.parse_program adds a program's functions. The split runs one direction —
//// this module builds on the evaluator's Values and calls its apply, while
//// the evaluator knows nothing about which built-ins exist — so the interpreter
//// itself can be read in evaluator.gleam alone.

import errors.{type EvalError, TypeError}
import evaluator.{
  type Bindings, type GlobalFrame, type Value, Builtin, VBool, VData, VFunc,
  VInt, VList, apply,
}
import gleam/dict
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import glyphs
import limits
import mutable_dict

/// A new global frame that binds the built-ins, ready for
/// parser.parse_program to add a program's functions.
pub fn global_frame() -> GlobalFrame {
  let frame = mutable_dict.new()
  let bind = fn(name, value) { mutable_dict.insert(frame, name, value) }
  dict.each(builtins(), bind)
  frame
}

// The built-in bindings of the global frame, shared by every draw function.
fn builtins() -> Bindings {
  dict.from_list([
    builtin("random", 2, builtin_random),
    builtin("abs", 1, builtin_abs),
    builtin("==", 2, builtin_eq),
    builtin("!=", 2, builtin_not_eq),
    // The parser only calls these once it has evaluated the left side to decide
    // that the right side is needed (see parser.convert_short_circuit).
    bool_op("&&", fn(x, y) { x && y }),
    bool_op("||", fn(x, y) { x || y }),
    int_op("+", fn(x, y) { x + y }),
    int_op("-", fn(x, y) { x - y }),
    int_op("*", fn(x, y) { x * y }),
    // Gleam's integer division truncates toward zero and yields 0 when
    // dividing by zero, so arithmetic can never crash the interpreter.
    int_op("/", fn(x, y) { x / y }),
    // Likewise, % is the remainder of that division, taking the sign of x,
    // and yields 0 when dividing by zero.
    int_op("%", fn(x, y) { x % y }),
    int_cmp("<", fn(x, y) { x < y }),
    int_cmp(">", fn(x, y) { x > y }),
    int_cmp("<=", fn(x, y) { x <= y }),
    int_cmp(">=", fn(x, y) { x >= y }),
    ..list.append(
      constructors(),
      list.append(list_builtins(), drawing_builtins()),
    )
  ])
}

// Every record type's constructor, taking one argument per field. The field
// names come from the evaluator's constructors table, which also tells
// field access how to read them back. A constructor accepts any values, so it
// never errors.
fn constructors() -> List(#(String, Value)) {
  list.map(evaluator.constructors, fn(entry: evaluator.Constructor) {
    let #(tag, fields) = entry
    builtin(tag, list.length(fields), fn(args) { Ok(VData(tag, args)) })
  })
}

// An entry in the global environment: a named built-in function value.
fn builtin(
  name: String,
  num_args: Int,
  run: fn(List(Value)) -> Result(Value, EvalError),
) -> #(String, Value) {
  #(name, VFunc(Builtin(name, num_args, run)))
}

// ── gleam/list built-ins ────────────────────────────────────────────────────
//
// A curated subset of gleam/list, under its real names (list.map) and with
// gleam/list's own argument order and semantics, so what a user learns here
// is just Gleam. Much of the rest of gleam/list names types this language
// does not have (tuples, Result, Order, Dict).
//
// Every entry has the same shape — builtin(name, num_args, run) — and every run
// function pattern-matches its arguments, answering expects(name, "…") to anything
// of the wrong type. An argument that should be a function is simply handed to
// apply, which reports a non-function itself.

fn list_builtins() -> List(#(String, Value)) {
  [
    builtin("list.map", 2, fn(args) {
      case args {
        [VList(xs), f] ->
          result.map(list.try_map(xs, fn(x) { apply(f, [x]) }), VList)
        _ -> expects("list.map", "a list and a function")
      }
    }),
    builtin("list.filter", 2, fn(args) {
      case args {
        [VList(xs), keep] -> {
          use kept <- result.map(
            list.try_fold(xs, [], fn(acc, x) {
              case apply(keep, [x]) {
                Ok(VBool(True)) -> Ok([x, ..acc])
                Ok(VBool(False)) -> Ok(acc)
                Ok(_) ->
                  Error(TypeError(
                    "list.filter's function must return True or False",
                  ))
                Error(e) -> Error(e)
              }
            }),
          )
          VList(list.reverse(kept))
        }
        _ -> expects("list.filter", "a list and a function")
      }
    }),
    builtin("list.append", 2, fn(args) {
      case args {
        // Appending copies xs, one new cell per element (ys is shared), so
        // charge that many steps. Counting the copy is what keeps repeated
        // appends honest: doubling a list over and over soon asks a single
        // append for more cells than the whole allowance, so it trips
        // StepLimit instead of hanging or exhausting memory.
        [VList(xs), VList(ys)] -> {
          limits.charge(list.length(xs))
          Ok(VList(list.append(xs, ys)))
        }
        _ -> expects("list.append", "two lists")
      }
    }),
    builtin("list.length", 1, fn(args) {
      case args {
        // Counting walks the whole list, so charge that many steps.
        [VList(xs)] -> {
          let length = list.length(xs)
          limits.charge(length)
          Ok(VInt(length))
        }
        _ -> expects("list.length", "a list")
      }
    }),
    builtin("list.flatten", 1, fn(args) {
      case args {
        [VList(xss)] -> {
          use lists <- result.try(
            list.try_map(xss, fn(xs) {
              case xs {
                VList(elements) -> Ok(elements)
                _ -> expects("list.flatten", "a list")
              }
            }),
          )
          // The concatenation can dwarf every input (many sublists, possibly
          // shared), so charge for walking every sublist and copying every
          // element before building it — a huge result trips StepLimit
          // without ever being materialized.
          let total = list.fold(lists, 0, fn(n, l) { n + list.length(l) })
          limits.charge(list.length(lists) + total)
          Ok(VList(list.flatten(lists)))
        }
        _ -> expects("list.flatten", "a list of lists")
      }
    }),
  ]
}

// The type error a built-in reports for arguments of the wrong shape.
fn expects(name: String, what: String) -> Result(a, EvalError) {
  Error(TypeError(name <> " expects " <> what))
}

// ── The rest of the built-ins ─────────────────────────────────────────────────

fn int_op(name: String, op: fn(Int, Int) -> Int) -> #(String, Value) {
  builtin(name, 2, fn(args) {
    case args {
      [VInt(x), VInt(y)] -> Ok(VInt(op(x, y)))
      _ -> expects(name, "two ints")
    }
  })
}

fn int_cmp(name: String, op: fn(Int, Int) -> Bool) -> #(String, Value) {
  builtin(name, 2, fn(args) {
    case args {
      [VInt(x), VInt(y)] -> Ok(VBool(op(x, y)))
      _ -> expects(name, "two ints")
    }
  })
}

fn bool_op(name: String, op: fn(Bool, Bool) -> Bool) -> #(String, Value) {
  builtin(name, 2, fn(args) {
    case args {
      [VBool(x), VBool(y)] -> Ok(VBool(op(x, y)))
      _ -> expects(name, "two Bools")
    }
  })
}

// A random integer in [min, max). If max <= min the range is empty, so we
// just return min rather than crash.
fn builtin_random(args: List(Value)) -> Result(Value, EvalError) {
  case args {
    [VInt(min), VInt(max)] ->
      case max <= min {
        True -> Ok(VInt(min))
        False ->
          Ok(VInt(
            min + float.truncate(float.random() *. int.to_float(max - min)),
          ))
      }
    _ -> expects("random", "two ints")
  }
}

// Absolute value of an integer.
fn builtin_abs(args: List(Value)) -> Result(Value, EvalError) {
  case args {
    [VInt(n)] -> Ok(VInt(int.absolute_value(n)))
    _ -> expects("abs", "one int")
  }
}

// Universal equality: any two values of the same shape. Integers compare
// exactly (no round-off to absorb), so equality is always reliable.
fn builtin_eq(args: List(Value)) -> Result(Value, EvalError) {
  case args {
    [a, b] -> result.map(value_equal(a, b), VBool)
    _ -> expects("==", "two values")
  }
}

// The opposite of ==, for any two values.
fn builtin_not_eq(args: List(Value)) -> Result(Value, EvalError) {
  case args {
    [a, b] -> result.map(value_equal(a, b), fn(equal) { VBool(!equal) })
    _ -> expects("!=", "two values")
  }
}

// Comparison walks both structures, so each pair of nodes visited costs a step.
// Shared substructure makes a value's walk far larger than any list's length:
// nesting a pair of references k times deep yields 2^k leaves from k cheap builds,
// so without this charge one == could hang the page.
fn value_equal(a: Value, b: Value) -> Result(Bool, EvalError) {
  limits.charge(1)
  case a, b {
    VInt(x), VInt(y) -> Ok(x == y)
    VBool(x), VBool(y) -> Ok(x == y)
    VList(xs), VList(ys) -> value_equal_lists(xs, ys)
    VData(t1, xs), VData(t2, ys) ->
      case t1 == t2 {
        True -> value_equal_lists(xs, ys)
        False -> Ok(False)
      }
    _, _ -> Ok(False)
  }
}

fn value_equal_lists(
  xs: List(Value),
  ys: List(Value),
) -> Result(Bool, EvalError) {
  case xs, ys {
    [], [] -> Ok(True)
    [x, ..rx], [y, ..ry] ->
      case value_equal(x, y) {
        Ok(True) -> value_equal_lists(rx, ry)
        other -> other
      }
    _, _ -> Ok(False)
  }
}

// ── Drawing built-ins: text, morph, and fall ──────────────────────────────────
//
// Each returns a List of Paths, so it combines with the rest of a drawing using
// list.append. Times are in tenths of a second, as in Path. A shape that should
// stay is a Line. A shape that should show only for a while is a LiveLine (see
// shape.gleam), which is how morph and fall make motion.

// The thickness of every stroke the drawing built-ins make.
const stroke_width = 3

// How long each stroke of a word takes to be written, in tenths of a second.
const letter_time = 2

// How many frames morph makes from one drawing to the other.
const morph_steps = 12

// How many frames a falling path makes, and how long each frame lasts.
const fall_steps = 8

const fall_step_time = 3

// A segment's geometry and times, as the built-ins work on it before building
// the Path value. start and end are the path's own times, not a reveal.
type Stroke {
  Stroke(
    x1: Int,
    y1: Int,
    x2: Int,
    y2: Int,
    start: Int,
    end: Int,
    thickness: Int,
  )
}

fn drawing_builtins() -> List(#(String, Value)) {
  [
    builtin("text", 4, builtin_text),
    builtin("morph", 4, builtin_morph),
    builtin("fall", 3, builtin_fall),
  ]
}

// text(origin: Point, height: Int, codes: List(Int), time: Int) -> List(Path)
// Writes character codes left to right from time. Each letter is `height` tall,
// with its baseline on the origin's y, and letters are spaced 4/5 of `height`
// apart. Each stroke takes letter_time, one after another, so the word is written.
fn builtin_text(args: List(Value)) -> Result(Value, EvalError) {
  case args {
    [origin, VInt(height), VList(values), VInt(time)] -> {
      use #(ox, oy) <- result.try(read_point(origin))
      use codes <- result.try(list.try_map(values, read_code))
      let segments =
        codes
        |> list.index_map(fn(code, letter) {
          list.map(glyphs.strokes(code), fn(seg) { #(letter, seg) })
        })
        |> list.flatten
      let paths =
        list.index_map(segments, fn(entry, n) {
          let #(letter, #(gx1, gy1, gx2, gy2)) = entry
          let left = ox + letter * height * 4 / 5
          path_value(
            "Line",
            Stroke(
              x1: left + gx1 * height / 100,
              y1: oy + { gy1 - 100 } * height / 100,
              x2: left + gx2 * height / 100,
              y2: oy + { gy2 - 100 } * height / 100,
              start: time + n * letter_time,
              end: time + { n + 1 } * letter_time,
              thickness: stroke_width,
            ),
          )
        })
      Ok(VList(paths))
    }
    _ ->
      expects("text", "a Point, an Int, a list of character codes, and an Int")
  }
}

fn read_code(v: Value) -> Result(Int, EvalError) {
  case v {
    VInt(code) -> Ok(code)
    _ -> Error(TypeError("text expects a list of character codes"))
  }
}

// morph(before: List(Path), after: List(Path), start: Int, end: Int)
//   -> List(Path)
// Turns the drawing `before` into `after` between start and end. Paths pair up by
// position: each pair's endpoints move in steps to the other line's. A `before`
// path with no partner shrinks to its midpoint and vanishes. An `after` path
// with no partner grows out of its midpoint. Every path holds still until start
// and ends as its `after` line.
fn builtin_morph(args: List(Value)) -> Result(Value, EvalError) {
  case args {
    [VList(before), VList(after), VInt(start), VInt(end)] -> {
      use befores <- result.try(list.try_map(before, read_stroke))
      use afters <- result.try(list.try_map(after, read_stroke))
      let paired =
        list.zip(befores, afters)
        |> list.flat_map(fn(pair) {
          let #(from, to) = pair
          list.flatten([
            hold(from, start),
            morph_frames(from, to, start, end),
            [settle(to, end)],
          ])
        })
      let vanishing =
        list.drop(befores, list.length(afters))
        |> list.flat_map(fn(from) {
          list.append(
            hold(from, start),
            morph_frames(from, midpoint(from), start, end),
          )
        })
      let growing =
        list.drop(afters, list.length(befores))
        |> list.flat_map(fn(to) {
          list.append(
            morph_frames(midpoint(to), to, start, end),
            [settle(to, end)],
          )
        })
      Ok(VList(list.flatten([paired, vanishing, growing])))
    }
    _ -> expects("morph", "two lists of Paths and two Ints")
  }
}

// The frames of one line moving to another between start and end: one LiveLine
// per step, drawn from that step's time to the next step's time.
fn morph_frames(from: Stroke, to: Stroke, start: Int, end: Int) -> List(Value) {
  list.map(upto(morph_steps), fn(k) {
    path_value(
      "LiveLine",
      Stroke(
        x1: blend(from.x1, to.x1, k, morph_steps),
        y1: blend(from.y1, to.y1, k, morph_steps),
        x2: blend(from.x2, to.x2, k, morph_steps),
        y2: blend(from.y2, to.y2, k, morph_steps),
        start: start + { end - start } * k / morph_steps,
        end: start + { end - start } * { k + 1 } / morph_steps,
        thickness: from.thickness,
      ),
    )
  })
}

// The value `k` steps of `steps` of the way from `from` to `to`.
fn blend(from: Int, to: Int, k: Int, steps: Int) -> Int {
  let sum = from * { steps - k } + to * k
  sum / steps
}

// fall(paths: List(Path), ground: Int, start: Int) -> List(Path)
// Each path holds still until start, or until it has finished drawing if that is
// later. Then it drops straight down, speeding up, until its lowest end rests on
// ground. The falling frames are LiveLines, and the path ends as a Line at rest.
fn builtin_fall(args: List(Value)) -> Result(Value, EvalError) {
  case args {
    [VList(values), VInt(ground), VInt(start)] -> {
      use strokes <- result.try(list.try_map(values, read_stroke))
      Ok(VList(list.flat_map(strokes, fn(s) { fall_frames(s, ground, start) })))
    }
    _ -> expects("fall", "a list of Paths and two Ints")
  }
}

fn fall_frames(s: Stroke, ground: Int, start: Int) -> List(Value) {
  let drop_at = int.max(start, int.max(s.start, s.end))
  let distance = int.max(ground - int.max(s.y1, s.y2), 0)
  let frames =
    list.map(upto(fall_steps), fn(k) {
      // The drop grows with the square of the step, so it speeds up.
      let offset = distance * k * k / { fall_steps * fall_steps }
      path_value(
        "LiveLine",
        Stroke(
          x1: s.x1,
          y1: s.y1 + offset,
          x2: s.x2,
          y2: s.y2 + offset,
          start: drop_at + k * fall_step_time,
          end: drop_at + { k + 1 } * fall_step_time,
          thickness: s.thickness,
        ),
      )
    })
  let rest = drop_at + fall_steps * fall_step_time
  let landed =
    Stroke(..s, y1: s.y1 + distance, y2: s.y2 + distance)
  list.flatten([hold(s, drop_at), frames, [settle(landed, rest)]])
}

// The path as it stands until `until`: drawn in full from its own start, if that
// comes before `until`. Nothing if it has not begun by then.
fn hold(s: Stroke, until: Int) -> List(Value) {
  case s.start < until {
    True -> [path_value("LiveLine", Stroke(..s, end: until))]
    False -> []
  }
}

// The line as it stands from time `at` on: a Line that is complete at once, so
// it stays on the canvas.
fn settle(s: Stroke, at: Int) -> Value {
  path_value("Line", Stroke(..s, start: at, end: at))
}

// A zero-length stroke at the middle of s, keeping its thickness and times.
fn midpoint(s: Stroke) -> Stroke {
  let x = { s.x1 + s.x2 } / 2
  let y = { s.y1 + s.y2 } / 2
  Stroke(..s, x1: x, y1: y, x2: x, y2: y)
}

// Reads a Path value. Its shape must be a Line: morph and fall reshape static
// drawings, and a LiveLine is already a timed piece of motion.
fn read_stroke(v: Value) -> Result(Stroke, EvalError) {
  case v {
    VData("Path", [shape, VInt(start), VInt(end), VInt(thickness)]) -> {
      use #(x1, y1, x2, y2) <- result.try(read_segment(shape))
      Ok(Stroke(
        x1: x1,
        y1: y1,
        x2: x2,
        y2: y2,
        start: start,
        end: end,
        thickness: thickness,
      ))
    }
    _ -> Error(TypeError("expected a list of Paths"))
  }
}

fn read_segment(v: Value) -> Result(#(Int, Int, Int, Int), EvalError) {
  case v {
    VData("Line", [a, b]) -> segment_ends(a, b)
    _ -> Error(TypeError("expected a Line, not a LiveLine"))
  }
}

fn segment_ends(a: Value, b: Value) -> Result(#(Int, Int, Int, Int), EvalError) {
  use #(x1, y1) <- result.try(read_point(a))
  use #(x2, y2) <- result.try(read_point(b))
  Ok(#(x1, y1, x2, y2))
}

fn read_point(v: Value) -> Result(#(Int, Int), EvalError) {
  case v {
    VData("Point", [VInt(x), VInt(y)]) -> Ok(#(x, y))
    _ -> Error(TypeError("expected a Point"))
  }
}

fn point_value(x: Int, y: Int) -> Value {
  VData("Point", [VInt(x), VInt(y)])
}

// The Path value for a stroke drawn as the given shape ("Line" or "LiveLine").
fn path_value(shape_tag: String, s: Stroke) -> Value {
  VData("Path", [
    VData(shape_tag, [point_value(s.x1, s.y1), point_value(s.x2, s.y2)]),
    VInt(s.start),
    VInt(s.end),
    VInt(s.thickness),
  ])
}

// The integers from 0 up to, not including, n.
fn upto(n: Int) -> List(Int) {
  upto_from(n - 1, [])
}

fn upto_from(i: Int, acc: List(Int)) -> List(Int) {
  case i < 0 {
    True -> acc
    False -> upto_from(i - 1, [i, ..acc])
  }
}
