# Keep the starship pill line on one terminal line, with the same fit as
# agent-statusline (src/claude-statusline.ts, "Render: fit segments").
#
# starship.toml puts a \x1f between pills, in priority order (highest first),
# and splits a two-tone pill as LEFT\x1eCAP\x1eRIGHT:
#   full form      = LEFT + RIGHT
#   collapsed form = LEFT + CAP  (the left half, closed with its own cap)
# A pill without \x1e has one form.
#
# When the line is wider than $COLUMNS, right halves go before whole pills:
#   1. Choose which pills are shown: the longest prefix that fits with every
#      pill collapsed. Whole pills drop, from the right, only if even the fully
#      collapsed line overflows. Unlike agent-statusline, the first pill drops
#      too when it alone is too wide, so the line never wraps.
#   2. Give right halves back in priority order while they fit, stopping at
#      the first that doesn't. So the rightmost pill loses its right half
#      first, and space freed by a dropped pill is reused.
#
# This wraps the PROMPT that `starship init zsh` sets, so source it after that
# eval.
#
# starship reads starship.toml on every prompt, but zsh reads this file once
# per shell. So that an open shell never pairs a new theme with an old fitter,
# the fitter re-sources this file when its mtime changes.

zmodload -F zsh/stat b:zstat 2>/dev/null
# typeset -g: this file is also sourced from inside _starship_one_line.
typeset -g _starship_one_line_file=${${(%):-%x}:A}
typeset -ga _starship_one_line_mtime
zstat -A _starship_one_line_mtime +mtime -- $_starship_one_line_file 2>/dev/null

# Visible width of a prompt string, in REPLY: drop zsh %{...%} escape spans,
# unescape %%, and count display columns.
_starship_one_line_width() {
  emulate -L zsh
  local plain="${(S)1//\%\{*\%\}/}"
  plain="${plain//\%\%/%}"
  if [[ -z ${plain//[[:space:]]/} ]]; then
    REPLY=0
  else
    REPLY=${(m)#plain}
  fi
}

_starship_one_line() {
  # Runs inside every prompt: use stock zsh options, so the user's setopts
  # (err_return, ksh_arrays, no_unset, ...) can't break it.
  emulate -L zsh
  local out sep=$'\x1f' half=$'\x1e' line pill full collapsed REPLY
  local -i n used shown expanded extra
  local -a lines parts fulls collapseds full_widths collapsed_widths result shown_pills mtime

  if zstat -A mtime +mtime -- $_starship_one_line_file 2>/dev/null &&
     [[ ${mtime[1]} != ${_starship_one_line_mtime[1]-} ]]; then
    # Record the mtime first, so a file that fails to load can't loop.
    _starship_one_line_mtime=("${mtime[@]}")
    source $_starship_one_line_file
    _starship_one_line "$@"
    return
  fi

  out="$("$@")"
  lines=("${(@f)out}")

  for line in "${lines[@]}"; do
    if [[ $line != *$sep* ]]; then
      result+=("$line")
      continue
    fi

    # Build each pill's two forms; skip pills with nothing visible.
    fulls=() collapseds=() full_widths=() collapsed_widths=()
    for pill in "${(@ps:\x1f:)line}"; do
      if [[ $pill == *$half*$half* ]]; then
        parts=("${(@ps:\x1e:)pill}")
        full="${parts[1]}${parts[3]}"
        collapsed="${parts[1]}${parts[2]}"
      else
        full="${pill//$half/}"
        collapsed=$full
      fi
      _starship_one_line_width "$full"
      (( REPLY == 0 )) && continue
      fulls+=("$full")
      full_widths+=($REPLY)
      collapseds+=("$collapsed")
      _starship_one_line_width "$collapsed"
      collapsed_widths+=($REPLY)
    done

    n=${#fulls}
    if (( n == 0 )); then
      result+=('')
      continue
    fi

    # Each pill ends in its own space, so there is no separator to count.
    # Step 1: which pills are shown, measured fully collapsed.
    used=0
    shown=0
    while (( shown < n && used + collapsed_widths[shown + 1] <= COLUMNS )); do
      (( used += collapsed_widths[shown + 1] ))
      (( shown++ ))
    done

    # Step 2: give right halves back in priority order while they fit.
    expanded=0
    while (( expanded < shown )); do
      (( extra = full_widths[expanded + 1] - collapsed_widths[expanded + 1] ))
      (( used + extra > COLUMNS )) && break
      (( used += extra ))
      (( expanded++ ))
    done

    shown_pills=("${(@)fulls[1,expanded]}" "${(@)collapseds[expanded + 1,shown]}")
    result+=("${(j::)shown_pills}")
  done

  print -rn -- "${(pj:\n:)result}"
}

if [[ $PROMPT != *_starship_one_line* ]]; then
  PROMPT="${PROMPT/\$\(/\$(_starship_one_line }"
fi
