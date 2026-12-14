import VersoManual

open Lean Elab
open Verso Doc Elab Genre.Manual
open Verso.Output

namespace Book

-- A block whose contents are emitted verbatim into the HTML output.
block_extension Block.rawHtml (html : String) where
  data := Json.str html
  extraCss := [
    r#"
.plot { margin: 1em 0; text-align: center; }
.plot svg { max-width: 100%; height: auto; }
"#
  ]
  traverse _ _ _ := pure none
  toHtml :=
    open Verso.Output.Html in
    some <| fun _ _ _ data _ => do
      let .str html := data
        | reportError "Expected a string for raw HTML" *> pure .empty
      pure html%{<div class="plot">{Html.raw html}</div>}
  toTeX := some <| fun _ _ _ _ _ => pure .empty

/-- Drops any XML prolog or doctype so that an SVG file can be inlined into HTML. -/
def stripSvgProlog (svg : String) : String :=
  match svg.splitOn "<svg" with
  | _ :: rest@(_ :: _) => "<svg" ++ "<svg".intercalate rest
  | _ => svg

/--
Inlines an SVG file into the document. The code block contains the path of the file,
relative to the package root.

````
```svgFile
static/plot.svg
```
````
-/
@[code_block]
def svgFile : CodeBlockExpanderOf Unit
  | (), str => do
    let path := str.getVersoCodeBlock.trimAscii.copy
    let svg ← IO.FS.readFile path
    ``(Verso.Doc.Block.other (Block.rawHtml $(quote (stripSvgProlog svg))) #[])

/--
Shows the contents of a file as a code block. The code block contains the path of the file,
relative to the package root.
-/
@[code_block]
def showFile : CodeBlockExpanderOf Unit
  | (), str => do
    let contents ← IO.FS.readFile str.getVersoCodeBlock.trimAscii.copy
    ``(Verso.Doc.Block.code $(quote contents))

/--
Runs a JavaScript file in the page, at the position of the code block. The code block contains
the path of the file, relative to the package root.

The file is loaded with `<script src>` rather than inlined, because Verso's Content Security
Policy blocks inline scripts. It must be in a directory that is copied to the output with the
`extraFiles` option in `Main.lean`.
-/
@[code_block]
def scriptFile : CodeBlockExpanderOf Unit
  | (), str => do
    let path := str.getVersoCodeBlock.trimAscii.copy
    unless ← System.FilePath.pathExists path do
      throwErrorAt str s!"File not found: {path}"
    ``(Verso.Doc.Block.other (Block.rawHtml $(quote s!"<script src=\"{path}\"></script>")) #[])

unsafe def evalStringTermImpl (stx : Syntax) : TermElabM String :=
  Term.evalTerm String (mkConst ``String) stx

@[implemented_by evalStringTermImpl]
opaque evalStringTerm (stx : Syntax) : TermElabM String

/-- Parses the contents of a code block as a Lean term of type `String` and evaluates it. -/
def evalStringBlock (str : VersoCodeBlock) : DocElabM String := do
  match Parser.runParserCategory (← getEnv) `term str.getVersoCodeBlock with
  | .ok stx => evalStringTerm stx
  | .error e => throwErrorAt str e

/--
Evaluates the contents of the code block as a Lean term of type `String`, and embeds the
resulting string as HTML. Definitions from earlier `lean` code blocks may be used.
-/
@[code_block]
def leanHtml : CodeBlockExpanderOf Unit
  | (), str => do
    let html ← evalStringBlock str
    ``(Verso.Doc.Block.other (Block.rawHtml $(quote html)) #[])

/-- Escapes a string for use in a double-quoted HTML attribute. -/
def escapeAttr (s : String) : String :=
  s.replace "&" "&amp;" |>.replace "\"" "&quot;" |>.replace "<" "&lt;" |>.replace ">" "&gt;"

/--
Evaluates the contents of the code block as a Lean term of type `String` containing a Vega-Lite
specification in JSON, and renders it as a chart in the browser.

The Vega libraries are loaded from `static/vega`, and `static/vega_render.js` draws the chart.
-/
@[code_block]
def vegaLite : CodeBlockExpanderOf Unit
  | (), str => do
    let spec ← evalStringBlock str
    let html :=
      s!"<div class=\"vega-lite\" data-spec=\"{escapeAttr spec}\"></div>" ++
      "<script src=\"static/vega/vega.min.js\"></script>" ++
      "<script src=\"static/vega/vega-lite.min.js\"></script>" ++
      "<script src=\"static/vega/vega-embed.min.js\"></script>" ++
      "<script src=\"static/vega_render.js\"></script>"
    ``(Verso.Doc.Block.other (Block.rawHtml $(quote html)) #[])

/-- The script that a `pythonPlot` or `jsPlot` block hands its data to. -/
structure ScriptConfig where
  script : String

instance : ArgParse.FromArgs ScriptConfig DocElabM where
  fromArgs := ScriptConfig.mk <$> .positional' `script

/--
Evaluates the contents of the code block as a Lean term of type `String` (typically JSON data),
and passes it to a Python script that prints an SVG image to standard output. The image is
embedded in the document.

````
```pythonPlot "scripts/plot.py"
(myData 1.0).compress
```
````

The script is called as `python <script> <data file>`. The Python executable can be changed with
the `PYTHON` environment variable.
-/
@[code_block]
def pythonPlot : CodeBlockExpanderOf ScriptConfig
  | cfg, str => do
    let data ← evalStringBlock str
    let dataFile : System.FilePath := s!".lake/plot-data-{hash data}.json"
    IO.FS.writeFile dataFile data
    let python := (← IO.getEnv "PYTHON").getD "python"
    let out ← IO.Process.output { cmd := python, args := #[cfg.script, dataFile.toString] }
    IO.FS.removeFile dataFile
    unless out.exitCode == 0 do
      throwErrorAt str s!"'{python} {cfg.script}' failed:\n{out.stderr}"
    ``(Verso.Doc.Block.other (Block.rawHtml $(quote (stripSvgProlog out.stdout))) #[])

/--
Evaluates the contents of the code block as a Lean term of type `String` (typically JSON data),
and runs a JavaScript file in the page that draws it. The data are stored in the `data-json`
attribute of the element just before the script, which the script can find with
`document.currentScript.previousElementSibling`.

````
```jsPlot "static/plot.js"
(myData 1.0).compress
```
````
-/
@[code_block]
def jsPlot : CodeBlockExpanderOf ScriptConfig
  | cfg, str => do
    let data ← evalStringBlock str
    unless ← System.FilePath.pathExists cfg.script do
      throwErrorAt str s!"File not found: {cfg.script}"
    let html :=
      s!"<div class=\"lean-data\" data-json=\"{escapeAttr data}\"></div>" ++
      s!"<script src=\"{cfg.script}\"></script>"
    ``(Verso.Doc.Block.other (Block.rawHtml $(quote html)) #[])

end Book
