#!/usr/bin/env bash
# vim:tw=0:ts=2:sw=2:et:norl:ft=sh
# Author: Landon Bouma (landonb &#x40; retrosoft &#x2E; com)
# Project: https://github.com/landonb/home-fries#🍟
# License: MIT

# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ #

# Show grep differences in colour.
# REFER:
#   egrep → grep -E, --extended-regexp
#   fgrep → grep -F, --fixed-strings
#   rgrep → grep -r, --recursive
home_fries_aliases_wire_grep() {
  local force=false
  test "$(type -t "grep")" != "file" || force=true
  claim_alias_or_warn "grep" "grep --color=auto" ${force}
  test "$(type -t "fgrep")" != "file" || force=true
  claim_alias_or_warn "fgrep" "fgrep --color=auto" ${force}
  test "$(type -t "egrep")" != "file" || force=true
  claim_alias_or_warn "egrep" "egrep --color=auto" ${force}
}

# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ #

# ISOFF: No such dotfile (at least not in Home-fries, DepoXy, or
# author's private DepoXy Client's dotfiles).
# - SAVVY: Instead of running or piping to *grep,
#   Homefries/DepoXy/Author urge you to use `rg`.
#
# Include preferred egrep switches and excludes.
#   -n, --line-number
#   -R, --dereference-recursive
#   -i, --ignore-case
home_fries_aliases_wire_egrep() {
  if [ -e "$HOME/.grepignore" ]; then
    claim_alias_or_warn "eg" 'egrep -n -R -i --color --exclude-from="$HOME/.grepignore"'
    claim_alias_or_warn "egi" 'egrep -n -R --color --exclude-from="$HOME/.grepignore"'
  fi
}

# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ #

home_fries_aliases_wire_grep_egrep() {
  home_fries_aliases_wire_grep
  home_fries_aliases_wire_egrep
}

# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ #

unset_f_alias_grep_egrep() {
  unset -f home_fries_aliases_wire_grep_egrep
  unset -f home_fries_aliases_wire_grep
  unset -f home_fries_aliases_wire_egrep
  # So meta.
  unset -f unset_f_alias_grep_egrep
}

# @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@ #

if [ "$0" = "${BASH_SOURCE[0]}" ]; then
  >&2 echo "ERROR: Trying sourcing the file instead: . $0" && exit 1
fi
