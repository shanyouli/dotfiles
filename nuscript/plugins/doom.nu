#!/usr/bin/env nu

def get-emacs-dir [] {
  let d = $env.HOME | path join ".emacs.d"
  if ($d | path exists) {
    $d
  } else {
    $env | get -o XDG_CONFIG_HOME
    | default ($env.HOME | path join ".config")
    | path join "emacs"
  }
}

def get_doom_bin [] {
  get-emacs-dir | path join "bin" "doom"
}

def is_direnv_p [] {
  (direnv status --json | from json | get -o state | get -o loadedRC | get -o allowed) == 0
}

def get_path [] {
  if (($env.PATH | describe) == "string")  {
    $env.PATH | split row (char esep)
    | path expand --no-symlink
    | where {|x| (not ($x | str starts-with "/nix/store"))}
    | str join (char esep)
  } else {
    $env.PATH | path expand --no-symlink
    | where {|x| (not ($x | str starts-with "/nix/store"))}
    | str join (char esep)
  }
}

def get_doom_env_files [] {
  [
(get-emacs-dir | path join ".local" "etc" "@" "init.d" "05-doom-env.load.el"),
(get-emacs-dir | path join ".local" "etc" "init.d" "05-doom-env.load.el")
  ]
}

# doom env wrapper commands.
export def --wrapped "main env" [...rest] {
  if (is_direnv_p) {
    log warning "环境已经被污染，请在非 direnv 环境下执行该命令"
    return 1
  }
  let bin = get_doom_bin
  with-env { PATH: (get_path) } {
    if ($rest | is-empty) {
      for i in (get_doom_env_files) {
        ^$bin env -d "emacsWithPackages_.*" -d "EMACS_PLUS_NO_PATH_INJECTION" -d "EMACSNATIVELOADPATH" -d "EMACSLOADPATH" $i
      }
    } else {
      ^$bin env ...$rest
    }
  }
}

# doom sync
export def --wrapped "main sync" [...rest] {
  let bin = get_doom_bin
  if ($rest | any {|x| $x in ["--help" "--no-env" ]}) {
    ^$bin sync ...$rest
  } else {
    ^$bin sync --no-env ...$rest
    main env
  }
  return 0
}


# custom doom wrapper commands.
export def --wrapped main [subcmd, ...rest] {
  let bin = get_doom_bin
  if ($subcmd | is-empty) {
    ^$bin help
    return 0
  }
  ^$bin $subcmd ...$rest
  if ($subcmd in ["install","upgrade"]) {
    main env
  }
}
