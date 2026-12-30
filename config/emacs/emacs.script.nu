#!/usr/bin/env nu


export def --wrapped emacsclient [...rest] {
  let base_name =   if ((sys host | get name) == "Darwin") { "Emacs" } else { "emacs" }
  let sock_file = lsof -c Emacs | detect columns --guess | where NAME =~ 'server|/main' | get NAME | first
  if ($sock_file | is-empty) {
    ^emacsclient ...$rest
  } else {
    ^emacsclient -s $sock_file ...$rest
  }
}
export alias ec = emacsclient
export alias ecn = emacsclient -n -w
export alias ecc = emacsclient -n -c
