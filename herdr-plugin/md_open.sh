#!/bin/sh
# Opens a Markdown file in glowed, in a new pane on the right of the pane it was asked from. Needs jq.
#   a Ctrl+click on a file://...md hyperlink (link handler "md-file"; Claude's file links are OSC 8 hyperlinks)
#   the action "Bhote: open Markdown": the selected text (double-click a path to select it); a relative path counts from the pane's folder
# herdr only knows OSC 8 links and http(s) URLs as links, a bare path in the output is no link: that is what the selection is for.
# BHOTE_DRY=1 only prints what would be done.
herdr=${HERDR_BIN_PATH:-herdr}
command -v jq >/dev/null 2>&1 || exit 0
ctx=${HERDR_PLUGIN_CONTEXT_JSON:-{\}}
url=${HERDR_PLUGIN_CLICKED_URL:-$(printf '%s' "$ctx" | jq -r '.clicked_url // empty')}
sel=$(printf '%s' "$ctx" | jq -r '.selected_text // empty' | head -n 1)
cwd=$(printf '%s' "$ctx" | jq -r '.focused_pane_cwd // empty')
pane=$(printf '%s' "$ctx" | jq -r '.focused_pane_id // empty')
[ -n "$cwd" ] || cwd=$PWD
say() { if [ -n "${BHOTE_DRY:-}" ]; then echo "notify: $1"; else "$herdr" notification show "$1" --body "$2" >/dev/null 2>&1; fi; }

if [ -n "$url" ]; then
    p=${url#file://}; p=${p#localhost}   # file:///home/x.md -> /home/x.md
    p=$(printf '%s' "$p" | sed 's/[#?].*$//; s/%\([0-9A-Fa-f][0-9A-Fa-f]\)/\\x\1/g'); p=$(printf '%b' "$p")
else
    # the first word of the selection that ends in .md or .markdown (also behind a line number, in quotes or in a link (path))
    p=$(printf '%s' "$sel" | sed 's/[()<>`"'"'"']/ /g' | tr ' ' '\n' | sed 's/:[0-9][0-9]*\(:[0-9][0-9]*\)\{0,1\}$//; s/[,.;]*$//' | grep -i -m1 -E '\.(md|markdown)$')
fi
[ -n "$p" ] || { say "No Markdown file" "Select a path that ends in .md and run the action again"; exit 0; }
case "$p" in "~/"*) p="$HOME/${p#"~/"}" ;; /*) ;; *) p="$cwd/$p" ;; esac
[ -f "$p" ] || { say "File not found" "$p"; exit 0; }

viewer=glowed; command -v glowed >/dev/null 2>&1 || viewer="glow -p"
command -v ${viewer%% *} >/dev/null 2>&1 || { say "glowed is not installed" "brew install glow (or the glowed package)"; exit 0; }
q=$(printf '%s' "$p" | sed "s/'/'\\\\''/g")
run="exec $viewer '$q'"
[ -n "$pane" ] || pane=$("$herdr" pane current 2>/dev/null | jq -r '.result.pane.pane_id // empty')
if [ -n "${BHOTE_DRY:-}" ]; then echo "herdr pane split --pane $pane --direction right --ratio 0.5"; echo "herdr pane run <new> $run"; exit 0; fi
new=$("$herdr" pane split --pane "$pane" --direction right --ratio 0.5 2>/dev/null | jq -r '.result.pane.pane_id // empty')
[ -n "$new" ] || { say "Could not open a pane" "$p"; exit 0; }
"$herdr" pane run "$new" "$run" >/dev/null 2>&1
