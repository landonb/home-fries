#!/usr/bin/env bash
# vim:tw=0:ts=2:sw=2:et:norl:ft=bash
# Author: Landon Bouma <https://tallybark.com/>
# Project: https://github.com/landonb/home-fries#🍟
# License: MIT

# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ #

# *** pushd/popd/cd wrappers.

home_fries_aliases_wire_cd_pushd_popd() {
  # HINT: `dirs -c` to clear pushd/popd directory stack.

  function cd() {
    if [ $# -gt 0 ]; then
      # E.g., user called `cd foo`, or `cd -- foo`, etc.

      # Altly:
      #   command cd "$@"
      builtin cd "$@"

      return
    fi

    # Only on bare `cd`.
    pushd -- "${HOME}" &>/dev/null
  }

  # IDEA/MAYBE: Enhance completions on cdd (limit to directories).
  function cdd() {
    local target="$1"
    if [ "${target}" == '--' ] && [ $# -ge 2 ]; then
      shift

      target="$1"
    fi

    if [ $# -gt 1 ]; then
      >&2 echo "ERROR: Too many args. to 'cdd'"

      return 1
    fi

    # Cleanse the argument: remove "file://" prefix.
    # - Use case: If you open caja (file browser), click a file,
    #   press Ctrl-c or copy, it copies the file path with said
    #   prefix.
    # - Use case: Copy-pasting browser location for local file.
    target="$(echo "${target}" | sed 's#^file://##')"
    # Because pushd below use quotes, resolve the tilde.
    target="$(echo "${target}" | sed "s*^\~*${HOME}*")"

    if [ -n "${target}" ]; then
      local retcode=0
      pushd "${target}" &>/dev/null
      retcode=$?
      # Same as:
      #  pushd -n "${target}" &> /dev/null
      #  cd "${target}"
      if [ ${retcode} -ne 0 ]; then
        # Maybe the stupid user provided a path to a file.
        local pdir="$(dirname -- "${target}")"
        if [ -n "${pdir}" ] && [ '.' != "${pdir}" ]; then
          pushd "${pdir}" &>/dev/null
          retcode=$?
          if [ ${retcode} -ne 0 ]; then
            >&2 echo "Not a directory: ${pdir}"
          else
            # >&2 echo "FYI: We popped you to a file's homedir, home skillet."
            >&2 echo "FYI: You're in a parent directory of the requested path"
          fi
        else
          >&2 echo "Not a path: ${target}"
        fi

        return ${retcode}
      fi
    else
      pushd "${HOME}" &>/dev/null
    fi
  }

  claim_alias_or_warn "cdc" "popd > /dev/null"

  # 2017-05-03: How is `cd -` doing a flip-between-last-dir news to me?!
  claim_alias_or_warn "cddc" "cd -"

  # 2020-12-04: Clear remembered directories stack.
  # 2020-12-16: Inbox zero, meet Bash directory history stack zero.
  claim_alias_or_warn "popdocd" "popd && dirs -c"

  # Move to the parent directory.
  claim_alias_or_warn ".." "cd .."
}

# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ #

# THANX:
# https://github.com/lukas-reineke/dotfiles/blob/02064d6dccb2e/bash/functions.sh

# CALSO: Colors and Text Attributes:
#   local RED='\e[0;31m'
#   local GRN='\e[0;32m'
#   local YEL='\e[33m'
#   local CYN='\e[36m'
#   local BLU='\e[34m'
#   local LGR='\e[37m'
#   local DGR='\e[90m'
#   local WHT='\e[97m'
#   local MGT='\e[35m'
#   local UNDERLINE='\e[4m'
#   local BOLD='\e[1m'
#   local NC='\e[0m' # No Color

# "mkdir and enter"
mkcd() {
  _hf_mkcd_parse_args() {
    eoargs=false
    verbose=true
    target=""

    while [ $# -gt 0 ]; do
      if ! ${eoargs}; then
        case $1 in
        -p | --parents)
          verbose=false
          shift
          ;;
        -v | --verbose)
          verbose=true
          shift
          ;;
        --)
          eoargs=true
          shift
          ;;
        -* | --*)
          shift
          ;;
        *)
          if test -n "${target}"; then
            >&2 echo "error: too many cooks"

            return 1
          fi
          target="$1"
          shift
          ;;
        esac
      elif test -n "${target}"; then
        >&2 echo "error: too many cooks"

        return 1
      else
        target="$1"
        shift
      fi
    done

    if test -z "${target}"; then
      >&2 echo "error: where?"

      return 1
    fi
  }

  # ***

  local GRN='\e[0;32m'
  local NC='\e[0m' # No Color

  if [ $# -eq 0 ]; then
    >&2 echo "USAGE: mkcd [mkdir OPTIONs]... DIRECTORY"

    return 1
  fi

  local okus=true # OKay statUS

  local eoargs=false
  local verbose=true
  local target=""
  if _hf_mkcd_parse_args "$@"; then
    if [ -d "${target}" ]; then
      if ${verbose}; then
        echo -e "${GRN}${target} already exists${NC}"
      fi

      cd -- "${target}"
    else
      # echo "eval \"command mkdir -p $@\""
      if eval "command mkdir -p $@"; then
        cd -- "${target}"
      else
        okus=false
      fi
    fi
  else
    okus=false
  fi

  unset -f _hf_mkcd_parse_args

  ${okus}
}

# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ #

unset_f_alias_cd_pushd_popd() {
  unset -f home_fries_aliases_wire_cd_pushd_popd
  # So meta.
  unset -f unset_f_alias_cd_pushd_popd
}

# @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@ #

if [ "$0" = "${BASH_SOURCE[0]}" ]; then
  >&2 echo "ERROR: Trying sourcing the file instead: . $0" && exit 1
fi
