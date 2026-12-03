//// Animator -- an application for program-generated drawings.

import builtins
import data
import drawing
import editor
import errors
import evaluator.{type GlobalFrame}
import examples
import gleam/float
import gleam/int
import gleam/list
import gleam/string
import lustre
import lustre/attribute as attr
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/element/keyed
import lustre/event
import parser
import render
import shape.{type Path}

/// Your app's public address, once you've deployed it in Problem 13, such as
/// "https://your-username.github.io/animator/".
pub const public_url = "https://kevincapybara.github.io/animator/"

/// Set to True if you would like your app's URL included in the course gallery.
pub const include_app_in_gallery = False

/// A link to your video from Problem 14, which anyone with the link can watch.
pub const video_url = "https://drive.google.com/file/d/1zcc4p8dQssiGcndI3R4CDRNX_TLHnaUB/view?usp=sharing"

/// Set to True if you would like your video included in the course gallery.
pub const include_video_in_gallery = True

const default_code = "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n"

// Stroke colour for every path. The canvas background is near-black, so this
// matches the rest of the UI's light text.
const stroke_color = "#e8d8b0"

// shape_slider is an Int in [0, 100]. Speed is a multiple of normal: 1 plays
// forward, 0 pauses, and a negative rate plays the drawing backward.
const shape_min = 0

const shape_max = 100

const speed_min = -2.0

const speed_max = 2.0

// ── Model ──────────────────────────────────────────────────────────────────────

pub type Model {
  Model(
    // The code in the editor.
    source: String,
    // Whether the code editor is shown.
    code_open: Bool,
    output: String,
    // The shape slider's thumb. For an ordinary drawing this is the Int passed
    // to draw, in [0, 100]. For a morph_stages drawing it is the stage the
    // thumb is on, counting from 1.
    shape_slider: Int,
    // The stage currently drawn, counting from 1. A morph plays from here to
    // shape_slider when the slider is released.
    shown_stage: Int,
    // True when the open drawing defines morph_stages. The shape slider then
    // offers one number per stage instead of 0..100.
    staged: Bool,
    // How many stages the shape slider offers while staged. 0 otherwise.
    stage_count: Int,
    // Animation rate passed to render.set_speed. Negative plays backward.
    speed: Float,
    // Named drawings, starting with the built-in examples. Each is a name and
    // the source currently saved for it.
    drawings: List(#(String, String)),
    // The name of the drawing open in the editor.
    selected: String,
    // Whether the "name this drawing" box is open. Cursor's built-in browser
    // never shows window.prompt, so the name is typed here instead.
    naming: Bool,
    draft_name: String,
    // Bumped when naming starts, so the menu is rebuilt on the open drawing
    // instead of staying stuck on "New drawing…".
    menu_epoch: Int,
    // Whether the "delete this drawing?" row is open.
    deleting: Bool,
  )
}

pub type Msg {
  SetCode(String)
  SetShape(String)
  // The shape slider was released. A morph_stages drawing morphs from the
  // stage that was showing to this number.
  CommitShape(String)
  SetSpeed(String)
  // A choice from the drawing menu, including the "new drawing" entry.
  SelectDrawing(String)
  // A name for a new drawing. "" means the box was left blank.
  CreateDrawing(String)
  SetDraftName(String)
  // Open the confirm row for the drawing that is open.
  AskDelete
  CancelDelete
  ConfirmDelete

  // Layout controls
  ToggleCode
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  let library = case data.load_library() {
    Ok(library) -> {
      let drawings = include_examples(without_retired(library.drawings))
      let selected = case list.key_find(drawings, library.selected) {
        Ok(_) -> library.selected
        Error(_) ->
          case drawings {
            [#(name, _), ..] -> name
            [] -> "drawing"
          }
      }
      let library = data.Library(selected: selected, drawings: drawings)
      // A library saved before these drawings were removed still has them.
      data.save_library(library)
      library
    }
    // Nothing saved yet (or the saved text isn't a library): the built-in examples.
    Error(_) -> example_library()
  }
  let source = case list.key_find(library.drawings, library.selected) {
    Ok(source) -> source
    Error(_) -> default_code
  }
  #(
    Model(
      source: "",
      code_open: True,
      output: "",
      shape_slider: 0,
      shown_stage: 1,
      staged: False,
      stage_count: 0,
      speed: 1.0,
      drawings: library.drawings,
      selected: library.selected,
      naming: False,
      draft_name: "",
      menu_epoch: 0,
      deleting: False,
    ),
    // Mounting the editor does not run the code, so SetCode evaluates it.
    // A drawing that doesn't parse shows its code and error, and draws nothing.
    open_editor(source),
  )
}

// Built-in drawings that are no longer part of the starter library.
const retired_drawings = [
  "fan",
  "square_spiral",
  "string_art",
  "tree",
  "morph",
  "house",
  "comet",
  "hello",
  "collapse",
]

fn without_retired(
  drawings: List(#(String, String)),
) -> List(#(String, String)) {
  list.filter(drawings, fn(drawing) {
    !list.contains(retired_drawings, drawing.0)
  })
}

// Keep every built-in example in a library that was saved before it existed.
// A drawing the user already has, including one they edited, is left as it is.
fn include_examples(
  drawings: List(#(String, String)),
) -> List(#(String, String)) {
  list.fold(examples.all, drawings, fn(drawings, example) {
    let #(name, source) = example
    case list.key_find(drawings, name) {
      // faces gained expressions after it was first saved. A copy that does
      // not have them yet is still the built-in, so bring it up to date.
      Ok(saved) ->
        case name == "faces" && !string.contains(saved, "fn sleepy()") {
          True -> remember(drawings, name, source)
          False ->
            // stages used to run square, diamond, cross. A saved copy that
            // still has the diamond is that built-in, so replace it.
            case name == "stages" && string.contains(saved, "fn diamond()") {
              True -> remember(drawings, name, source)
              False -> drawings
            }
        }
      Error(_) -> list.append(drawings, [#(name, source)])
    }
  })
}

fn example_library() -> data.Library {
  let drawings = examples.all
  let selected = case drawings {
    [#(name, _), ..] -> name
    [] -> "drawing"
  }
  let drawings = case drawings {
    [] -> [#("drawing", default_code)]
    _ -> drawings
  }
  data.Library(selected: selected, drawings: drawings)
}

// Parse a drawing. Evaluation errors are reported by the caller, which chooses
// whether to show one stage or morph between two.
fn parse_source(source: String) -> Result(GlobalFrame, String) {
  parser.parse_program(source, builtins.global_frame())
}

// ── Update ─────────────────────────────────────────────────────────────────────

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    ToggleCode -> #(Model(..model, code_open: !model.code_open), effect.none())

    // Every edit from the code editor, including one that produces the same
    // drawing or no paths at all, is sent to the canvas and played from the start.
    // Keep the open drawing's saved source in step with the editor, then draw it.
    SetCode(text) -> {
      let model =
        Model(..model, drawings: remember(model.drawings, model.selected, text))
      save(model)
      apply_code(model, text, True)
    }

    // "" is the "New drawing…" option, not a drawing. Every other value is a name.
    SelectDrawing(choice) ->
      case choice {
        "" -> #(
          Model(
            ..model,
            naming: True,
            deleting: False,
            draft_name: "",
            menu_epoch: model.menu_epoch + 1,
          ),
          effect.none(),
        )
        _ ->
          case list.key_find(model.drawings, choice) {
            Ok(source) -> load_drawing(model, choice, source)
            Error(_) -> #(model, effect.none())
          }
      }

    SetDraftName(text) -> #(Model(..model, draft_name: text), effect.none())

    AskDelete -> #(
      Model(..model, deleting: True, naming: False, draft_name: ""),
      effect.none(),
    )

    CancelDelete -> #(Model(..model, deleting: False), effect.none())

    ConfirmDelete -> delete_selected(model)

    CreateDrawing(name) -> {
      let name = string.trim(name)
      let model =
        Model(..model, naming: False, deleting: False, draft_name: "")
      case name {
        "" -> #(Model(..model, naming: True), effect.none())
        _ ->
          case list.key_find(model.drawings, name) {
            Ok(source) -> load_drawing(model, name, source)
            Error(_) -> {
              let model =
                Model(
                  ..model,
                  drawings: list.append(model.drawings, [
                    #(name, default_code),
                  ]),
                )
              load_drawing(model, name, default_code)
            }
          }
      }
    }

    // An ordinary drawing is redrawn as the thumb moves, and the canvas keeps
    // its clock. A morph_stages drawing waits until the slider is released, so
    // a drag from 3 to 1 is one morph rather than a stop on 2.
    SetShape(text) ->
      case int.parse(text) {
        Ok(n) ->
          case model.staged {
            True -> #(
              Model(..model, shape_slider: clamp_stage(n, model.stage_count)),
              effect.none(),
            )
            False ->
              apply_code(Model(..model, shape_slider: n), model.source, False)
          }
        Error(_) -> #(model, effect.none())
      }

    CommitShape(text) ->
      case int.parse(text) {
        Ok(n) -> commit_shape(model, n)
        Error(_) -> #(model, effect.none())
      }

    SetSpeed(text) ->
      case parse_rate(text) {
        Ok(rate) -> #(
          Model(..model, speed: rate),
          effect.from(fn(_) { render.set_speed(rate) }),
        )
        Error(_) -> #(model, effect.none())
      }
  }
}

// Evaluate text at the model's shape_slider. restart is True for a code edit,
// which plays the result from the beginning. A morph_stages drawing shows the
// stage the slider is on, without playing a morph.
fn apply_code(
  model: Model,
  text: String,
  restart: Bool,
) -> #(Model, Effect(Msg)) {
  case parse_source(text) {
    Error(message) -> show_failure(model, text, message, restart)
    Ok(program) ->
      case drawing.try_picture(model.shape_slider, program) {
        Error(err) ->
          show_failure(model, text, errors.error_message(err), restart)
        Ok(drawing.Drawn(paths)) -> #(
          Model(
            ..model,
            output: "",
            source: text,
            staged: False,
            stage_count: 0,
          ),
          show_drawing(paths, restart),
        )
        Ok(drawing.AtStage(count, stage, paths)) -> #(
          Model(
            ..model,
            output: "",
            source: text,
            staged: True,
            stage_count: count,
            shape_slider: stage,
            shown_stage: stage,
          ),
          show_drawing(paths, restart),
        )
      }
  }
}

// Release of the shape slider. Ordinary drawings already redrew while the
// thumb moved. A morph_stages drawing morphs from the stage that was on the
// canvas to the number under the thumb, including a move to a lower number.
fn commit_shape(model: Model, n: Int) -> #(Model, Effect(Msg)) {
  case model.staged {
    False -> #(model, effect.none())
    True -> {
      let n = clamp_stage(n, model.stage_count)
      case n == model.shown_stage {
        True -> #(Model(..model, shape_slider: n), effect.none())
        False ->
          case parse_source(model.source) {
            Error(message) -> show_failure(model, model.source, message, True)
            Ok(program) ->
              case drawing.try_morph(model.shown_stage, n, program) {
                Error(err) ->
                  show_failure(model, model.source, errors.error_message(err), True)
                Ok(drawing.AtStage(count, stage, paths)) -> #(
                  Model(
                    ..model,
                    output: "",
                    staged: True,
                    stage_count: count,
                    shape_slider: stage,
                    shown_stage: stage,
                  ),
                  show_drawing(paths, True),
                )
                Ok(drawing.Drawn(paths)) -> #(
                  Model(
                    ..model,
                    output: "",
                    staged: False,
                    stage_count: 0,
                    shape_slider: n,
                  ),
                  show_drawing(paths, True),
                )
              }
          }
      }
    }
  }
}

fn show_failure(
  model: Model,
  text: String,
  message: String,
  restart: Bool,
) -> #(Model, Effect(Msg)) {
  #(
    Model(..model, output: message, source: text),
    show_drawing([], restart),
  )
}

fn clamp_stage(stage: Int, count: Int) -> Int {
  let count = case count < 1 {
    True -> 1
    False -> count
  }
  case stage < 1 {
    True -> 1
    False ->
      case stage > count {
        True -> count
        False -> stage
      }
  }
}

// ── View ──────────────────────────────────────────────────────────────────
//
// Two side-by-side panes: the code editor on the left and its rendered output on
// the right. The code column can be hidden to expand the right pane.

pub fn view(model: Model) -> Element(Msg) {
  let app_class = case model.code_open {
    True -> "app"
    False -> "app code-hidden"
  }
  // The code column still exists even when hidden (CSS collapses it) so the
  // mounted CodeMirror editor keeps its state across show/hide.
  html.div([attr.class(app_class)], [
    html.div([attr.class("code-col")], [
      view_drawing_select(model),
      editor.view_panel(ToggleCode),
    ]),
    view_anim(model),
  ])
}

// Replace the editor text. The mount itself does not evaluate the code.
fn open_editor(source: String) -> Effect(Msg) {
  effect.batch([
    editor.mount(source, SetCode),
    effect.from(fn(dispatch) { dispatch(SetCode(source)) }),
  ])
}

fn load_drawing(
  model: Model,
  name: String,
  source: String,
) -> #(Model, Effect(Msg)) {
  let model =
    Model(
      ..model,
      selected: name,
      naming: False,
      draft_name: "",
      deleting: False,
    )
  save(model)
  #(model, open_editor(source))
}

// Remove the open drawing and open the one after it, or the one before it
// when it was last. The last remaining drawing is replaced by a blank one, so
// the editor always has something open.
fn delete_selected(model: Model) -> #(Model, Effect(Msg)) {
  let removed = model.selected
  let rest = list.filter(model.drawings, fn(drawing) { drawing.0 != removed })
  let #(name, source) = drawing_after(model.drawings, removed)
  let drawings = case rest {
    [] -> [#(name, source)]
    _ -> rest
  }
  let model =
    Model(..model, drawings: drawings, menu_epoch: model.menu_epoch + 1)
  load_drawing(model, name, source)
}

// The drawing that should open once `name` is gone: the next one, the previous
// one if `name` was last, or a blank drawing if it was the only one.
fn drawing_after(
  drawings: List(#(String, String)),
  name: String,
) -> #(String, String) {
  case skip_until(drawings, name) {
    [_, next, ..] -> next
    _ ->
      case list.reverse(drawings) {
        [#(last, _), previous, ..] if last == name -> previous
        _ -> #("drawing", default_code)
      }
  }
}

fn skip_until(
  drawings: List(#(String, String)),
  name: String,
) -> List(#(String, String)) {
  case drawings {
    [] -> []
    [#(n, _), ..] as found if n == name -> found
    [_, ..rest] -> skip_until(rest, name)
  }
}

fn save(model: Model) -> Nil {
  data.save_library(
    data.Library(selected: model.selected, drawings: model.drawings),
  )
}

// Store source under name. A name that is not in the library is left unchanged.
fn option_attrs(name: String, selected: String) -> List(attr.Attribute(Msg)) {
  case name == selected {
    True -> [attr.value(name), attr.selected(True)]
    False -> [attr.value(name)]
  }
}

fn remember(
  drawings: List(#(String, String)),
  name: String,
  source: String,
) -> List(#(String, String)) {
  list.map(drawings, fn(drawing) {
    case drawing.0 == name {
      True -> #(name, source)
      False -> drawing
    }
  })
}

fn view_drawing_select(model: Model) -> Element(Msg) {
  let options =
    list.append(
      list.map(model.drawings, fn(drawing) {
        // `selected` has to be on the option. Setting <select value> before the
        // options exist leaves the browser on the first drawing.
        html.option(option_attrs(drawing.0, model.selected), drawing.0)
      }),
      // An empty value, so a test that picks any other option is picking a drawing.
      [html.option([attr.value("")], "New drawing…")],
    )
  // The key changes when "New drawing…" is chosen, which rebuilds the menu on
  // the drawing that is actually open.
  let menu =
    keyed.element(
      "div",
      [attr.class("drawing-menu")],
      [
        #(
          int.to_string(model.menu_epoch),
          html.select(
            [
              attr.class("drawing-select"),
              attr.attribute("data-test-id", "drawing-select"),
              attr.value(model.selected),
              event.on_change(SelectDrawing),
            ],
            options,
          ),
        ),
      ],
    )
  let delete_button = case model.deleting {
    True -> html.text("")
    False ->
      html.button(
        [attr.class("drawing-delete"), event.on_click(AskDelete)],
        [html.text("Delete")],
      )
  }
  html.div([], [
    html.div([attr.class("drawing-bar")], [menu, delete_button]),
    case model.naming {
      False -> html.text("")
      True ->
        html.form(
          [
            attr.class("drawing-name-row"),
            event.on_submit(fn(_) { CreateDrawing(model.draft_name) }),
          ],
          [
            html.input([
              attr.class("drawing-name"),
              attr.type_("text"),
              attr.placeholder("Name for the new drawing"),
              attr.value(model.draft_name),
              attr.autofocus(True),
              event.on_input(SetDraftName),
            ]),
            html.button([attr.type_("submit")], [html.text("Create")]),
          ],
        )
    },
    case model.deleting {
      False -> html.text("")
      True ->
        html.div([attr.class("drawing-name-row")], [
          html.span([attr.class("drawing-delete-prompt")], [
            html.text("Delete " <> model.selected <> "?"),
          ]),
          html.button(
            [attr.class("drawing-delete"), event.on_click(ConfirmDelete)],
            [html.text("Delete")],
          ),
          html.button(
            [attr.class("drawing-delete"), event.on_click(CancelDelete)],
            [html.text("Cancel")],
          ),
        ])
    },
  ])
}

// Replace the drawing. A code edit also restarts the clock; a shape-slider
// change leaves the clock where it is. Speed stays at whatever the speed
// slider last set.
fn show_drawing(paths: List(Path), restart: Bool) -> Effect(Msg) {
  effect.from(fn(_) {
    paths
    |> list.map(fn(path) { render.render_path(path, stroke_color) })
    |> render.set_drawing
    case restart {
      True -> render.reset_clock()
      False -> Nil
    }
  })
}

fn view_anim(model: Model) -> Element(Msg) {
  html.div([attr.class("canvas-area")], [
    view_reveal_code(model),
    html.canvas([attr.id("animation-canvas"), attr.class("canvas")]),
    view_controls(model),
    view_error(model),
  ])
}

fn view_controls(model: Model) -> Element(Msg) {
  html.div([attr.class("controls")], [
    view_slider(
      "Shape",
      int.to_string(model.shape_slider),
      int.to_string(shape_min_of(model)),
      int.to_string(shape_max_of(model)),
      "1",
      "shape-slider",
      SetShape,
      CommitShape,
    ),
    view_slider(
      "Speed",
      format_speed(model.speed),
      float.to_string(speed_min),
      float.to_string(speed_max),
      "0.1",
      "speed-slider",
      SetSpeed,
      SetSpeed,
    ),
  ])
}

// A morph_stages drawing offers stage numbers 1, 2, 3, ... The ordinary
// shape slider still runs from 0 to 100.
fn shape_min_of(model: Model) -> Int {
  case model.staged {
    True -> 1
    False -> shape_min
  }
}

fn shape_max_of(model: Model) -> Int {
  case model.staged && model.stage_count >= 1 {
    True -> model.stage_count
    False -> shape_max
  }
}

fn view_slider(
  label: String,
  value: String,
  min: String,
  max: String,
  step: String,
  test_id: String,
  on_input: fn(String) -> Msg,
  on_change: fn(String) -> Msg,
) -> Element(Msg) {
  html.label([attr.class("control")], [
    html.span([attr.class("control-label")], [html.text(label)]),
    html.input([
      attr.type_("range"),
      attr.min(min),
      attr.max(max),
      attr.step(step),
      attr.value(value),
      attr.attribute("data-test-id", test_id),
      event.on_input(on_input),
      event.on_change(on_change),
    ]),
    html.span([attr.class("control-value")], [html.text(value)]),
  ])
}

// A range input reports whole rates as "1" or "-2". float.parse only accepts
// a decimal point, so those fall through to int.parse.
fn parse_rate(text: String) -> Result(Float, Nil) {
  case float.parse(text) {
    Ok(rate) -> Ok(rate)
    Error(_) ->
      case int.parse(text) {
        Ok(n) -> Ok(int.to_float(n))
        Error(_) -> Error(Nil)
      }
  }
}

// One decimal place, keeping the sign of rates between -1 and 0.
fn format_speed(rate: Float) -> String {
  let tenths = int.absolute_value(float.round(rate *. 10.0))
  let sign = case rate <. 0.0 {
    True -> "-"
    False -> ""
  }
  sign
  <> int.to_string(tenths / 10)
  <> "."
  <> int.to_string(tenths % 10)
}

// A code error is common and fixed by editing, so this is not a modal alert.
// Apple's Human Interface Guidelines say to put that kind of message next to
// the problem, lead with a specific sentence (never just "Error"), and skip
// buttons that don't offer a real action. The popup leaves when the code runs.
fn view_error(model: Model) -> Element(Msg) {
  case model.output {
    "" -> element.none()
    message -> {
      html.div(
        [attr.class("error-alert"), attr.attribute("role", "alert")],
        [
          html.p([attr.class("error-alert-title")], [
            html.text(alert_title(message)),
          ]),
          html.p([attr.class("error-alert-detail")], [
            html.text(alert_detail(message)),
          ]),
        ],
      )
    }
  }
}

fn alert_title(message: String) -> String {
  let titles = [
    #("Unexpected end of input", "The code is incomplete."),
    #("Syntax error", "This code can’t be read."),
    #("Duplicate function name", "Two functions share a name."),
    #("Invalid integer", "A number isn’t valid."),
    #("unknown variable", "This name isn’t defined."),
    #("type error", "A value has the wrong type."),
    #("no case pattern", "No pattern matched this value."),
    #("no function", "This function doesn’t exist."),
    #("bad drawing", "This drawing isn’t valid."),
    #("recursion too deep", "This drawing recurses too deeply."),
    #("too many steps", "This drawing takes too many steps."),
    #("too many paths", "This drawing has too many paths."),
    #("not yet implemented", "This expression isn’t supported yet."),
  ]
  case list.find(titles, fn(pair) { string.starts_with(message, pair.0) }) {
    Ok(#(_, title)) -> title
    Error(_) -> "The drawing couldn’t be updated."
  }
}

// The interpreter's message, as a complete sentence under the title.
fn alert_detail(message: String) -> String {
  let capped = case string.pop_grapheme(message) {
    Ok(#(first, rest)) -> string.uppercase(first) <> rest
    Error(_) -> message
  }
  case string.ends_with(capped, ".") || string.ends_with(capped, "?") {
    True -> capped
    False -> capped <> "."
  }
}

// The button that brings the code column back, overlaid on the top-left of the
// right pane. Nothing is rendered while the column is already showing (its own
// header holds the button that hides it).
fn view_reveal_code(model: Model) -> Element(Msg) {
  case model.code_open {
    True -> element.none()
    False ->
      html.button(
        [
          attr.class("icon-btn reveal-code"),
          attr.attribute("title", "Show code"),
          event.on_click(ToggleCode),
        ],
        [html.text("⟩")],
      )
  }
}

// ── Main ───────────────────────────────────────────────────────────────────────

pub fn main() -> Nil {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}
