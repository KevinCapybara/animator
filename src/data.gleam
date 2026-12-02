//// The library of saved drawings. A drawing is a name and the source of its draw
//// function.
////
//// The whole library lives in one localStorage entry. Each name and each source
//// is written with a grapheme count in front of the text itself, so the code is
//// stored exactly as typed — quotes, backslashes, line breaks, and non-English
//// letters are not escaped.

import gleam/int
import gleam/list
import gleam/result
import gleam/string

/// Every saved drawing, and which one is open.
pub type Library {
  Library(selected: String, drawings: List(#(String, String)))
}

// One key for the whole library. The value starts with this version line.
const storage_key = "drawings"

const version = "v1"

// ── localStorage (data_ffi.mjs) ───────────────────────────────────────────────

/// The string stored in localStorage under key, or an Error if there isn't one.
@external(javascript, "./data_ffi.mjs", "storageGet")
pub fn storage_get(key: String) -> Result(String, Nil)

/// Store value in localStorage under key, replacing anything already there. If that
/// isn't possible, this logs the reason to the browser console.
@external(javascript, "./data_ffi.mjs", "storageSet")
pub fn storage_set(key: String, value: String) -> Nil

// ── The new-drawing prompt (data_ffi.mjs) ─────────────────────────────────────

/// Prompt the user to name a new drawing; "" (empty string) means they
/// cancelled or left it blank.
@external(javascript, "./data_ffi.mjs", "promptDrawingName")
pub fn prompt_drawing_name() -> String

// ── The library ───────────────────────────────────────────────────────────────

/// The library last saved in this browser, or an Error if nothing usable is there.
pub fn load_library() -> Result(Library, Nil) {
  use raw <- result.try(storage_get(storage_key))
  use #(selected, drawings) <- result.try(decode(raw))
  normalize(selected, drawings)
}

/// Replace the saved library. The source of each drawing is copied in unchanged.
pub fn save_library(library: Library) -> Nil {
  storage_set(storage_key, encode(library))
}

fn encode(library: Library) -> String {
  version
  <> "\n"
  <> chunk(library.selected)
  <> int.to_string(list.length(library.drawings))
  <> "\n"
  <> list.fold(library.drawings, "", fn(acc, drawing) {
    let #(name, source) = drawing
    acc <> chunk(name) <> chunk(source)
  })
}

// A counted copy of text: the count, a newline, then text with nothing escaped.
fn chunk(text: String) -> String {
  int.to_string(string.length(text)) <> "\n" <> text
}

fn decode(raw: String) -> Result(#(String, List(#(String, String))), Nil) {
  use raw <- result.try(drop_version(raw))
  use #(selected, raw) <- result.try(take_chunk(raw))
  use #(count_text, raw) <- result.try(string.split_once(raw, "\n"))
  use count <- result.try(int.parse(count_text))
  use #(drawings, rest) <- result.try(take_drawings(count, raw, []))
  case rest {
    "" -> Ok(#(selected, drawings))
    _ -> Error(Nil)
  }
}

fn drop_version(raw: String) -> Result(String, Nil) {
  let prefix = version <> "\n"
  let prefix_len = string.length(prefix)
  case string.starts_with(raw, prefix) {
    // Slice by grapheme, not by byte. drop_start measures the prefix in bytes
    // and then skips UTF-16 units, so it eats into the next drawing after a
    // character such as 你.
    True -> Ok(string.slice(raw, prefix_len, string.length(raw) - prefix_len))
    False -> Error(Nil)
  }
}

fn take_chunk(raw: String) -> Result(#(String, String), Nil) {
  use #(count_text, rest) <- result.try(string.split_once(raw, "\n"))
  use count <- result.try(int.parse(count_text))
  let total = string.length(rest)
  case count >= 0 && total >= count {
    True ->
      Ok(#(
        string.slice(rest, 0, count),
        string.slice(rest, count, total - count),
      ))
    False -> Error(Nil)
  }
}

fn take_drawings(
  count: Int,
  raw: String,
  acc: List(#(String, String)),
) -> Result(#(List(#(String, String)), String), Nil) {
  case count {
    0 -> Ok(#(list.reverse(acc), raw))
    n if n > 0 -> {
      use #(name, raw) <- result.try(take_chunk(raw))
      use #(source, raw) <- result.try(take_chunk(raw))
      take_drawings(n - 1, raw, [#(name, source), ..acc])
    }
    _ -> Error(Nil)
  }
}

// An empty library, or a selected name that isn't one of the drawings, is not
// something the app can open. A missing selection falls back to the first drawing
// so the saved code is still kept.
fn normalize(
  selected: String,
  drawings: List(#(String, String)),
) -> Result(Library, Nil) {
  case drawings {
    [] -> Error(Nil)
    [#(first, _), ..] -> {
      let selected = case list.key_find(drawings, selected) {
        Ok(_) -> selected
        Error(_) -> first
      }
      Ok(Library(selected: selected, drawings: drawings))
    }
  }
}
