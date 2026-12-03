//// Drawing a program: call its draw function on the shape slider's value and
//// convert the list it returns into the Paths the animator renders.
////
//// A program may also define morph_stages(), returning one drawing per stage.
//// The shape slider then counts those drawings from 1, and releasing it on a
//// new number plays morph from the stage that was showing to that one.
////
//// The user's integers become the Float fields the geometry needs.

import builtins
import errors.{type EvalError, BadDrawing, PathLimit}
import evaluator.{
  type GlobalFrame, type Value, UserFn, VData, VFunc, VInt, VList,
}
import gleam/int
import gleam/list
import gleam/result
import limits
import mutable_dict
import shape.{type Path, type Point, type Shape, Line, LiveLine, Path, Point}

// How long a change of morph stage plays, in tenths of a second.
const stage_morph_time = 20

/// Call the program's draw function on shape_slider, returning its list of
/// paths or the evaluation error, so the app can show failures.
pub fn try_draw(
  shape_slider: Int,
  global: GlobalFrame,
) -> Result(List(Path), EvalError) {
  use items <- result.try(draw_items(shape_slider, global))
  paths_of(items)
}

/// What the shape slider is driving: draw(shape_slider) over 0..100, or one
/// frame of a morph_stages drawing. Stage numbers count from 1.
pub type Picture {
  Drawn(List(Path))
  AtStage(count: Int, stage: Int, paths: List(Path))
}

type StageLists {
  NoStages
  Stages(List(List(Value)))
}

/// The picture for the current shape-slider value. A morph_stages drawing
/// shows that stage and reports how many stages the slider should offer.
pub fn try_picture(
  shape_slider: Int,
  global: GlobalFrame,
) -> Result(Picture, EvalError) {
  case read_stages(global) {
    Error(err) -> Error(err)
    Ok(NoStages) -> {
      use paths <- result.try(try_draw(shape_slider, global))
      Ok(Drawn(paths))
    }
    Ok(Stages(drawings)) -> stage_picture(drawings, shape_slider)
  }
}

/// Morph from stage `from` to stage `to`, counting from 1. The same stage
/// shows that drawing unchanged.
pub fn try_morph(
  from: Int,
  to: Int,
  global: GlobalFrame,
) -> Result(Picture, EvalError) {
  case read_stages(global) {
    Error(err) -> Error(err)
    Ok(NoStages) -> Error(BadDrawing("this drawing has no morph stages"))
    Ok(Stages(drawings)) -> {
      let count = list.length(drawings)
      let from = clamp_stage(from, count)
      let to = clamp_stage(to, count)
      use paths <- result.try(transition_paths(drawings, from, to))
      Ok(AtStage(count, to, paths))
    }
  }
}

fn stage_picture(
  drawings: List(List(Value)),
  shape_slider: Int,
) -> Result(Picture, EvalError) {
  let count = list.length(drawings)
  let stage = clamp_stage(shape_slider, count)
  use paths <- result.try(paths_of(stage_values(drawings, stage)))
  Ok(AtStage(count, stage, paths))
}

// morph_stages() with no arguments, or NoStages when the drawing doesn't
// define one. draw(shape_slider) is left to drive the ordinary slider.
fn read_stages(global: GlobalFrame) -> Result(StageLists, EvalError) {
  case mutable_dict.get(global, "morph_stages") {
    Error(Nil) -> Ok(NoStages)
    Ok(VFunc(UserFn(_, params, _, _))) ->
      case params {
        [] -> eval_stages(global)
        _ -> Error(BadDrawing("morph_stages should take no arguments"))
      }
    Ok(_) -> Error(BadDrawing("morph_stages should be a function"))
  }
}

fn eval_stages(global: GlobalFrame) -> Result(StageLists, EvalError) {
  case evaluator.run("morph_stages", [], global) {
    Ok(VList(stages)) -> {
      use drawings <- result.try(list.try_map(stages, stage_items))
      case drawings {
        [] -> Error(BadDrawing("morph_stages returned no stages"))
        _ -> Ok(Stages(drawings))
      }
    }
    Ok(_) ->
      Error(BadDrawing("return value of morph_stages is not a list of drawings"))
    Error(err) -> Error(err)
  }
}

fn stage_items(v: Value) -> Result(List(Value), EvalError) {
  case v {
    VList(items) -> Ok(items)
    _ -> Error(BadDrawing("each morph stage should be a list of paths"))
  }
}

fn draw_items(
  shape_slider: Int,
  global: GlobalFrame,
) -> Result(List(Value), EvalError) {
  case evaluator.run("draw", [VInt(shape_slider)], global) {
    Ok(VList(items)) -> Ok(items)
    Ok(_) -> Error(BadDrawing("return value of draw is not a list"))
    Error(err) -> Error(err)
  }
}

fn transition_paths(
  stages: List(List(Value)),
  from: Int,
  to: Int,
) -> Result(List(Path), EvalError) {
  case from == to {
    True -> paths_of(stage_values(stages, to))
    False -> {
      use values <- result.try(builtins.morph_values(
        stage_values(stages, from),
        stage_values(stages, to),
        0,
        stage_morph_time,
      ))
      paths_of(values)
    }
  }
}

fn stage_values(stages: List(List(Value)), stage: Int) -> List(Value) {
  case list.drop(stages, stage - 1) {
    [values, ..] -> values
    [] -> []
  }
}

fn clamp_stage(stage: Int, count: Int) -> Int {
  case stage < 1 {
    True -> 1
    False ->
      case stage > count {
        True -> count
        False -> stage
      }
  }
}

fn paths_of(items: List(Value)) -> Result(List(Path), EvalError) {
  // The step allowance bounds what evaluation can build, but the
  // renderer redraws every path each frame, so a finished drawing is
  // also capped.
  case list.length(items) > limits.path_limit {
    True -> Error(PathLimit)
    False -> list.try_map(items, to_path)
  }
}

fn to_path(v: Value) -> Result(Path, EvalError) {
  case v {
    VData("Path", [shape, VInt(start), VInt(end), VInt(thickness)]) -> {
      use s <- result.try(to_shape(shape))
      Ok(Path(
        s,
        int.to_float(start),
        int.to_float(end),
        int.to_float(thickness),
      ))
    }
    _ -> Error(BadDrawing("some element is not a well-formed path"))
  }
}

fn to_shape(v: Value) -> Result(Shape, EvalError) {
  case v {
    VData("Line", [start, end]) -> {
      use a <- result.try(to_point(start))
      use b <- result.try(to_point(end))
      Ok(Line(a, b))
    }
    VData("LiveLine", [start, end]) -> {
      use a <- result.try(to_point(start))
      use b <- result.try(to_point(end))
      Ok(LiveLine(a, b))
    }
    _ -> Error(BadDrawing("a Path's shape must be a recognized shape"))
  }
}

fn to_point(v: Value) -> Result(Point, EvalError) {
  case v {
    VData("Point", [VInt(x), VInt(y)]) ->
      Ok(Point(int.to_float(x), int.to_float(y)))
    _ -> Error(BadDrawing("expected a Point"))
  }
}
