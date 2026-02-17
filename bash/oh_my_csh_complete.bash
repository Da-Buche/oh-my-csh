#!/bin/bash
## ===============================================================================================================
## Wrap bash completion inside csh mechanism.
##
## In csh, $COMMAND_LINE contains what is currently typed and completions should be space separated values printed
## to stdout. In bash, it relies on COMP_... variables and output is stored as an array in $COMPREPLY.
## 
## 
## A. Buchet - January 2026
## ===============================================================================================================

case $- in
  *i*) ;;
    *) >&2 echo "$0 should be run interactively" ; exit 1;;
esac

## Find current command
CMD=${COMMAND_LINE%% *}

## =======================================================
## Load Oh-My-Bash
## =======================================================

OSH=$OH_MY_BASH_ROOT

case "$CMD" in
  gh) completions=(git $CMD) ; source $OSH/oh-my-bash.sh ; eval "$(gh completion -s bash)" ;;
  *)  completions=($CMD)     ; source $OSH/oh-my-bash.sh ;;
esac

## =======================================================
## Find completion function
## =======================================================

comp_fun=$(complete -p "$CMD" | grep -Eo -- '-F +[^ ]+')
comp_fun="${comp_fun#-F*[[:space:]]}"

## =======================================================
## Call completion function
## =======================================================

## Translate COMMAND_LINE into requried bash completion variables
COMP_LINE=$COMMAND_LINE
COMP_POINT=${#COMP_LINE}
read -ra COMP_WORDS <<<"$COMP_LINE"

## Decrement current word index if command line does not end with whitespace
if [[ "$COMMAND_LINE" =~ \ $ ]]; then
  COMP_CWORD=$((${#COMP_WORDS[@]}))
else
  COMP_CWORD=$((${#COMP_WORDS[@]} -1))
fi

## =======================================================
## Missing dependencies
## =======================================================

_get_cword() { echo "${COMP_WORDS[COMP_CWORD]}"; }

## Clear previous replies
COMPREPLY=()

## Call the completion function directly
if [ -n "${comp_fun//[[:space:]]/}" ]; then
  $comp_fun $COMMAND_LINE
fi

## Sort and remove duplicates from COMPREPLY
COMPREPLY=($(printf "%s\n" "${COMPREPLY[@]}" | sort -u))

## Print all first words of each element of COMPREPLY array
for item in "${COMPREPLY[@]}"; do
  first_word=$(echo "$item" | awk '{print $1}')
  echo -n "$first_word "
done
echo

exit 0
