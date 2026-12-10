#!/bin/sh
node_version=$(node --version 2>/dev/null)
if [ -f pnpm-lock.yaml ]; then
  pkg_manager="pnpm $(pnpm --version 2>/dev/null)"
elif [ -f yarn.lock ]; then
  pkg_manager="yarn $(yarn --version 2>/dev/null)"
elif [ -f package-lock.json ]; then
  pkg_manager="npm $(npm --version 2>/dev/null)"
fi
[ -z "$node_version" ] && [ -z "$pkg_manager" ] && exit 1

# Colors
node_border="\033[38;2;224;175;104m"                # fg:#e0af68
node_bg="\033[38;2;26;27;38;48;2;224;175;104m"      # fg:#1a1b26 bg:#e0af68
separator="\033[38;2;224;175;104;48;2;184;140;58m"  # fg:#e0af68 bg:#b88c3a
pkg_bg="\033[38;2;26;27;38;48;2;184;140;58m"        # fg:#1a1b26 bg:#b88c3a
pkg_border="\033[38;2;184;140;58;49m"               # fg:#b88c3a bg:default
reset="\033[0m"

# Glyphs
left_cap=$(printf '\xee\x82\xb6')    # U+E0B6 left rounded cap
right_cap=$(printf '\xee\x82\xb4')   # U+E0B4 right rounded cap
node_icon=$(printf '\xee\x9c\x98')   # U+E718 nodejs
pkg_icon=$(printf '\xef\x92\x87')    # U+F487 box/package

if [ -n "$node_version" ] && [ -n "$pkg_manager" ]; then
  printf "${node_border}${left_cap}${node_bg} ${node_icon} ${node_version} ${separator}${right_cap}${pkg_bg} ${pkg_icon} ${pkg_manager} ${pkg_border}${right_cap}${reset}"
elif [ -n "$node_version" ]; then
  printf "${node_border}${left_cap}${node_bg} ${node_icon} ${node_version} ${node_border}${right_cap}${reset}"
else
  printf "${pkg_border}${left_cap}${pkg_bg} ${pkg_icon} ${pkg_manager} ${pkg_border}${right_cap}${reset}"
fi
