#!/bin/bash
set -euo pipefail
shopt -s nullglob

PER_COL=4
COLS=2
PER_PAGE=$((PER_COL * COLS))

DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
[[ "$DIR" =~ ^[A-Za-z0-9._/@+\ -]+$ ]] || { echo "Unsafe folder path: $DIR" >&2; exit 1; }

if tmux has-session -t study 2>/dev/null; then
  exec tmux attach -t study
fi

all=()
for f in "$DIR"/*.md; do
  name="$(basename "$f" .md)"
  [[ "$name" =~ ^[A-Za-z0-9._\ -]+$ ]] || { echo "Skipping: $name" >&2; continue; }
  all+=("$f")
done
total=${#all[@]}

title() { tmux select-pane -t "$1" -T "$(basename "$2" .md)"; }

# build_page FIRST_PANE_ID note1 note2 ...
build_page() {
  local first="$1"; shift
  local notes=("$@")
  local m=${#notes[@]}
  local ncols=$(( (m + PER_COL - 1) / PER_COL ))
  local tops=("$first")
  local c k pct start cnt prev

  title "$first" "${notes[0]}"

  # create all column tops first
  for ((c=1; c<ncols; c++)); do
    pct=$(( 100 * (ncols-c) / (ncols-c+1) ))
    tops[c]=$(tmux split-window -h -l "${pct}%" -t "${tops[c-1]}" -P -F '#{pane_id}' "$DIR/view.sh" "${notes[c*PER_COL]}")
    title "${tops[c]}" "${notes[c*PER_COL]}"
  done

  # then fill each column downwards
  for ((c=0; c<ncols; c++)); do
    start=$((c * PER_COL)); cnt=$PER_COL
    (( start + cnt > m )) && cnt=$((m - start))
    prev="${tops[c]}"
    for ((k=1; k<cnt; k++)); do
      pct=$(( 100 * (cnt-k) / (cnt-k+1) ))
      prev=$(tmux split-window -v -l "${pct}%" -t "$prev" -P -F '#{pane_id}' "$DIR/view.sh" "${notes[start+k]}")
      title "$prev" "${notes[start+k]}"
    done
  done
}

tmux new-session -d -s study -n work -c "$HOME"
tmux set-option -g mouse on
tmux set-window-option -g pane-border-status top
work=$(tmux display-message -p -t study:work.0 '#{pane_id}')
tmux select-pane -t "$work" -T "WORK"

page=0
for ((i=0; i<total; i+=PER_PAGE)); do
  chunk=("${all[@]:i:PER_PAGE}")
  if (( page == 0 )); then
    width=45; (( ${#chunk[@]} > PER_COL )) && width=65
    first=$(tmux split-window -h -l "${width}%" -t "$work" -P -F '#{pane_id}' "$DIR/view.sh" "${chunk[0]}")
  else
    first=$(tmux new-window -d -t study: -n "notes$((page+1))" -P -F '#{pane_id}' "$DIR/view.sh" "${chunk[0]}")
  fi
  build_page "$first" "${chunk[@]}"
  page=$((page+1))
done

tmux select-window -t study:work
tmux select-pane -t "$work"
tmux attach -t study
