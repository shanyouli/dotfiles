#!/usr/bin/env nu

use std/log

use utils.nu [is-exist-brew]

# install brew
export def main [--mirror(-m)] {
  if is-exist-brew {
   log debug "brew is installed."
  } else {
    if ((uname | get operating-system | str lowercase) != "darwin") {
      log warning  "Current support Macos."
      exit 1
    }
    if (not $mirror) {
      with-env {
        HOMEBREW_BREW_GIT_REMOTE: "https://mirrors.ustc.edu.cn/brew.git",
        HOMEBREW_CORE_GIT_REMOTE: "https://mirrors.ustc.edu.cn/homebrew-core.git",
        HOMEBREW_BOTTLE_DOMAIN: "https://mirrors.ustc.edu.cn/homebrew-bottles",
        HOMEBREW_API_DOMAIN: "https://mirrors.ustc.edu.cn/homebrew-bottles/api",
      } {
        http https://mirrors.ustc.edu.cn/misc/brew-install.sh | decode utf-8 | ^bash -c $in
      }
    } else {
        http https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh | decode utf-8 | ^bash -c $in
    }
  }
}
