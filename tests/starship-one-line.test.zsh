#!/usr/bin/env zsh -f
# Tests for config/starship/one-line.zsh and the pill markers in
# config/starship.toml. Run with `node --run test` from the repo root.

emulate -L zsh
setopt no_unset pipe_fail

ROOT=${0:A:h:h}
source "$ROOT/config/starship/one-line.zsh"

typeset -i passed=0 failed=0

pass() { (( ++passed )); }
fail() { (( ++failed )); print -r -- "FAIL: $1"; [[ -n ${2-} ]] && print -r -- "$2"; return 0; }

assert_eq() { # name expected actual
  if [[ $2 == "$3" ]]; then pass; else fail "$1" "  expected: |$2|
    actual: |$3|"; fi
}

# Visible width the way the terminal sees it.
visible_width() {
  local plain="${(S)1//\%\{*\%\}/}"
  plain="${plain//\%\%/%}"
  REPLY=${(m)#plain}
}

# Fit one pill line at a given width. Synthetic input goes through `print`,
# standing in for `starship prompt`.
fit() { # columns line
  local COLUMNS=$1
  _starship_one_line print -rn -- "$2"
}

S=$'\x1f' H=$'\x1e'

# ── Synthetic pills (ASCII, so widths are exact) ─────────────────────
# A: one-tone           "[dir] "                           6
# B: two-tone  full     "[git | abc] "  collapsed "[git ] "    12 / 7
# C: two-tone  full     "[time | 5s] "  collapsed "[time ] "   12 / 8
# D: one-tone           "[st] "                            5
# All full = 35, all collapsed = 26.
A='[dir] '
B="[git ${H}] ${H}| abc] "
C="[time ${H}] ${H}| 5s] "
D='[st] '
B_FULL='[git | abc] ' B_COLL='[git ] '
C_FULL='[time | 5s] ' C_COLL='[time ] '
LINE="$A$S$B$S$C$S$D"

# ── Forms ────────────────────────────────────────────────────────────
assert_eq "wide line shows every pill in full form" \
  "$A$B_FULL$C_FULL$D" "$(fit 200 "$LINE")"
assert_eq "exact fit shows every pill in full form" \
  "$A$B_FULL$C_FULL$D" "$(fit 35 "$LINE")"

# Regression: the collapsed cap leaked into the full form (LEFT+CAP+RIGHT).
out=$(fit 200 "$LINE")
[[ $out != *'] | '* ]] && pass || fail "full form must not contain the collapsed cap" "  got: |$out|"
[[ $out != *$H* && $out != *$S* ]] && pass || fail "markers must not reach the output" "  got: |${(V)out}|"

# ── Collapse before drop, from the right ─────────────────────────────
assert_eq "one column short: rightmost two-tone pill collapses first" \
  "$A$B_FULL$C_COLL$D" "$(fit 34 "$LINE")"
assert_eq "still short: next two-tone pill collapses, nothing dropped" \
  "$A$B_COLL$C_COLL$D" "$(fit 30 "$LINE")"
assert_eq "fully collapsed exact fit keeps every pill" \
  "$A$B_COLL$C_COLL$D" "$(fit 26 "$LINE")"

# ── Drop whole pills from the right ──────────────────────────────────
assert_eq "collapsed line overflows: rightmost pill drops" \
  "$A$B_COLL$C_COLL" "$(fit 25 "$LINE")"
assert_eq "space freed by dropped pills is given back as right halves" \
  "$A$B_FULL" "$(fit 20 "$LINE")"
assert_eq "only the first pill fits" "$A" "$(fit 6 "$LINE")"
assert_eq "first pill drops when it alone is too wide" "" "$(fit 5 "$LINE")"

# ── Invariants over a width sweep ────────────────────────────────────
typeset -i c prev=0 overflow=0 shrink=0 lines=0
for c in {0..60}; do
  out=$(fit $c "$LINE")
  visible_width "$out"
  (( REPLY > c )) && overflow=1
  (( REPLY < prev )) && shrink=1
  [[ $out == *$'\n'* ]] && lines=1
  prev=$REPLY
done
(( !overflow )) && pass || fail "sweep: line never wider than COLUMNS"
(( !shrink )) && pass || fail "sweep: wider terminal never shows less"
(( !lines )) && pass || fail "sweep: one pill line in, one line out"

# ── Input handling ───────────────────────────────────────────────────
assert_eq "empty and whitespace-only pills are skipped" \
  "$A$D" "$(fit 200 "$S$A$S$S   $S$D$S")"
assert_eq "zsh %{...%} escapes take no width" \
  "%{x%}$A" "$(fit 6 "%{x%}$A${S}$D")"
assert_eq "%% counts as one column" \
  "[%%] " "$(fit 4 "[%%] ${S}$D")"
assert_eq "lines without pill markers pass through" \
  $'top\n'"$A"$'\n> ' "$(fit 6 $'top\n'"$A$S$D"$'\n> ')"

# The fitter runs inside the user's interactive shell, with their setopts.
for opt in err_return err_exit ksh_arrays no_unset sh_word_split extended_glob; do
  assert_eq "works with setopt $opt" \
    "$A$B_FULL$C_COLL$D" "$( setopt $opt; fit 34 "$LINE" )"
done

# ── Reload: an open shell picks up edits to one-line.zsh ─────────────
# Regression: shells opened before an edit kept the old fitter and drew the
# collapsed cap inside the full form of the new theme's pills.
reload_result=$(
  copy_dir=$(mktemp -d)
  copy=$copy_dir/one-line.zsh
  cp "$ROOT/config/starship/one-line.zsh" $copy
  source $copy
  _starship_one_line print -rn -- x >/dev/null
  print -r -- '_starship_one_line_reloaded=1' >> $copy
  touch -t 203001010000 $copy   # a different mtime, even within one second
  COLUMNS=200 _starship_one_line print -rn -- "$A$S$D" >/dev/null
  print -r -- "${_starship_one_line_reloaded-0}"
  rm -rf $copy_dir
)
assert_eq "fitter re-sources one-line.zsh when the file changes" "1" "$reload_result"

# ── Real theme: config/starship.toml ─────────────────────────────────
if (( $+commands[starship] )); then
  export STARSHIP_CONFIG=$ROOT/config/starship.toml
  tmp=$(mktemp -d)
  # A git repo with a commit, so the git pill (two-tone) is drawn.
  git -C $tmp init -q && git -C $tmp -c user.name=t -c user.email=t@t \
    commit -q --allow-empty -m init
  real=$(cd $tmp && starship prompt --cmd-duration=1234 --status=1)

  # Every pill has no half marker or exactly two (LEFT, CAP, RIGHT).
  local bad='' p
  for p in "${(@ps:\x1f:)${${(@f)real}[1]}}"; do
    local -i n=${#${p//[^$H]/}}
    (( n == 0 || n == 2 )) || bad+=" $n"
  done
  [[ -z $bad ]] && pass || fail "theme: each pill has 0 or 2 half markers" "  counts:$bad"

  typeset -i halves=${#${real//[^$H]/}}
  (( halves == 4 )) && pass || fail "theme: git and time pills are two-tone" "  markers: $halves"

  prev=0 overflow=0 shrink=0 lines=0
  for c in {0..120}; do
    out=$(cd $tmp && COLUMNS=$c _starship_one_line print -rn -- "$real")
    first="${${(@f)out}[1]}"   # (@f) in quotes keeps an empty pill line
    visible_width "$first"
    (( REPLY > c )) && overflow=1
    (( REPLY < prev )) && shrink=1
    [[ $first == *[$S$H]* ]] && lines=1
    prev=$REPLY
  done
  (( !overflow )) && pass || fail "theme sweep: line never wider than COLUMNS"
  (( !shrink )) && pass || fail "theme sweep: wider terminal never shows less"
  (( !lines )) && pass || fail "theme sweep: no markers in the output"

  rm -rf $tmp
else
  print -r -- "SKIP: starship not installed, theme tests not run"
fi

print -r -- "$passed passed, $failed failed"
(( failed == 0 ))
