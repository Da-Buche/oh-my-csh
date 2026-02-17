#!/bin/tcsh -f  
## ===============================================================================================================
## Overkill csh wrapper for oh-my-bash
## 
## A. Buchet - January 2026
## ===============================================================================================================

## =======================================================
## Check required variables
## =======================================================

if( ! $?OH_MY_CSH_ROOT ) then
  echo '$OH_MY_CSH_ROOT is not defined.' >/dev/stderr
  echo 'The current file should not be sourced directly.' >/dev/stderr
  echo 'Instead, do: `setenv OH_MY_CSH_ROOT <path> ; source $OH_MY_CSH_ROOT/oh-my.csh`' >/dev/stderr
  exit 1
endif

if( ! -d $OH_MY_CSH_ROOT ) then
  echo '$OH_MY_CSH_ROOT is not a valid directory: '"$OH_MY_CSH_ROOT" >/dev/stderr
  exit 1
endif

if( ! $?OH_MY_BASH_ROOT ) then
  if( ! $?OSH ) then 
    echo '$OH_MY_BASH_ROOT (or $OSH) is not defined.' >/dev/stderr
    exit 1
  else
    setenv OH_MY_BASH_ROOT "$OSH"
  endif
endif

if( ! -d $OH_MY_BASH_ROOT ) then
  echo '$OH_MY_BASH_ROOT is not a valid directory: '"$OH_MY_BASH_ROOT" >/dev/stderr
  exit 1
endif

## =======================================================
## Define completion commands
## =======================================================

foreach file ( $OH_MY_BASH_ROOT/completions/*.completion.{sh,bash} )
  set __cmd__ = `basename $file | sed 's/.completion.\(ba\)\?sh$//g'`
  ## Bash is run interactively so oh-my-bash can be sourced
  complete $__cmd__ 'C:./:f:' 'C:/:f:' 'C:$*/:f:'  'p:*:`bash --rcfile "'"$OH_MY_CSH_ROOT/bash/oh_my_csh_complete.bash"'" -i`: :'
  unset __cmd__
end

