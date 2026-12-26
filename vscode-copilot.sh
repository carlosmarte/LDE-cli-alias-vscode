# VS Code (code) and Copilot Chat shell shortcuts (zsh / bash). Source this file from ~/.zshrc or ~/.bashrc.

# ------------------------------------------------------------------------------
# VS Code — Base Variables (set before sourcing to override)
# ------------------------------------------------------------------------------
if [ -z "${VSC_BIN:-}" ]; then
  VSC_BIN="code"
  _vsc_app="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
  if ! command -v code >/dev/null 2>&1 && [ -x "$_vsc_app" ]; then
    VSC_BIN="$_vsc_app"   # `code` is not on PATH, use the macOS app bundle
  fi
  unset _vsc_app
fi
VSC_MODE="${VSC_MODE:-autonomous}"   # custom agent used by vsca / vscan

# Aliases below are single-quoted so the variables expand when the alias runs.
# That keeps argument boundaries intact, including paths that contain spaces.
# Nothing here redefines `code` itself, so scripts and `code <subcommand>` keep working.

# ------------------------------------------------------------------------------
# Editor Shortcuts (vs + the flag's own letter)
#   n = -n / --new-window      a = -a / --add      d = -d / --diff
#   r = -r / --reuse-window    g = -g / --goto     m = -m / --merge
#   w = -w / --wait            p = --profile       x = extensions
# ------------------------------------------------------------------------------
alias vs='"$VSC_BIN"'   # open files or folders
alias vsn='"$VSC_BIN" -n'   # open in a new window
alias vsr='"$VSC_BIN" -r'   # open in the last active window
alias vsa='"$VSC_BIN" -a'   # add folders to the last active window
alias vsrm='"$VSC_BIN" --remove'   # remove folders from the last active window
alias vsg='"$VSC_BIN" -g'   # go to file:line[:character]
alias vsd='"$VSC_BIN" -d'   # diff two files
alias vsm='"$VSC_BIN" -m'   # three-way merge: path1 path2 base result
alias vsw='"$VSC_BIN" -w'   # wait until the files are closed
alias vsp='"$VSC_BIN" --profile'   # open with a profile (created if missing)

# ------------------------------------------------------------------------------
# Copilot Chat (always opens in a VS Code window, never prints to stdout)
# ------------------------------------------------------------------------------
alias vsc='"$VSC_BIN" chat -r --maximize'   # agent mode, last active window
alias vscn='"$VSC_BIN" chat -n --maximize'   # agent mode, new empty window
alias vsc-ask='"$VSC_BIN" chat -r -m ask'   # ask mode, answers only
alias vsc-edit='"$VSC_BIN" chat -r -m edit'   # edit mode
alias vsca='"$VSC_BIN" chat -r --maximize -m "$VSC_MODE"'   # custom agent, last active window
alias vscan='"$VSC_BIN" chat -n --maximize -m "$VSC_MODE"'   # custom agent, new empty window
alias vsc-scope='"$VSC_BIN" chat -r -a'   # attach one file, then prompt (repeat -a for more)
alias vsc-auto='"$VSC_BIN" chat -r --maximize --profile copilot-auto'   # your auto-approve profile
alias vsc-strict='"$VSC_BIN" chat -r --profile copilot-strict'   # your locked-down profile
alias vscr='"$VSC_BIN" -r .'   # open the current folder in the last active window

# ------------------------------------------------------------------------------
# Agents Window & Agent Host
# ------------------------------------------------------------------------------
alias vsagents='"$VSC_BIN" --agents'   # open the agents window, optionally for a folder
alias vsh='"$VSC_BIN" agent'   # agent host: vsh host | stop | logs | kill
alias vshps='"$VSC_BIN" agent ps'   # list active agent host sessions

# ------------------------------------------------------------------------------
# Extensions & MCP
# ------------------------------------------------------------------------------
alias vsx='"$VSC_BIN" --list-extensions --show-versions'   # list installed extensions
alias vsxi='"$VSC_BIN" --install-extension'   # install by id or .vsix path
alias vsxrm='"$VSC_BIN" --uninstall-extension'   # uninstall by id
alias vsc-ext-update='"$VSC_BIN" --update-extensions'   # update all extensions
alias vsmcp='"$VSC_BIN" --add-mcp'   # add an MCP server from a JSON string

# ------------------------------------------------------------------------------
# Remote & Browser
# ------------------------------------------------------------------------------
alias vsweb='"$VSC_BIN" serve-web'   # serve the editor UI to local browsers
alias vst='"$VSC_BIN" tunnel'   # make this machine reachable through a secure tunnel
alias vstst='"$VSC_BIN" tunnel status'   # show whether a tunnel is running
alias vstkill='"$VSC_BIN" tunnel kill'   # stop the running tunnel

# ------------------------------------------------------------------------------
# Troubleshooting
# ------------------------------------------------------------------------------
alias vsstat='"$VSC_BIN" --status'   # process usage and diagnostics
alias vssafe='"$VSC_BIN" -n --disable-extensions'   # new window, extensions disabled
alias vstmp='"$VSC_BIN" --transient'   # temporary data and extension directories
alias vslog='"$VSC_BIN" --verbose --log trace'   # verbose output with trace logging

# ------------------------------------------------------------------------------
# Smart Functions (Handle edge cases aliases cannot)
# ------------------------------------------------------------------------------
# Drop same-named aliases from other alias files, or the definitions below fail to parse.
unalias vscp vscd vscf vscw vsc-review vsc-copilot-status 2>/dev/null

# Pipe anything into a chat as context: cat error.log | vscp "Summarize these errors"
vscp() {
  "$VSC_BIN" chat -r "$@" -
}

# Send all uncommitted changes to tracked files to an edit-mode chat: vscd "Tidy this up"
vscd() {
  if git diff --quiet HEAD --; then
    echo "vscd: no uncommitted changes to tracked files" >&2
    return 1
  fi
  git diff HEAD | "$VSC_BIN" chat -r -m edit "$@" -
}

# Attach files, then prompt with the last argument: vscf a.ts b.ts "How do these interact?"
vscf() {
  if [ $# -lt 2 ]; then
    echo 'Usage: vscf <file>... "<prompt>"' >&2
    return 2
  fi
  local args
  args=()
  while [ $# -gt 1 ]; do
    args+=(-a "$1")
    shift
  done
  "$VSC_BIN" chat -r "${args[@]}" "$1"
}

# New git worktree beside the repository, opened with a chat: vscw [branch] ["prompt"]
vscw() {
  local root branch dir
  root=$(git rev-parse --show-toplevel) || return
  branch="${1:-copilot/$(date +%Y%m%d-%H%M%S)}"
  [ $# -gt 0 ] && shift
  dir="$(dirname "$root")/$(basename "$root")-$(printf '%s' "$branch" | tr '/' '-')"
  git worktree add -b "$branch" "$dir" && "$VSC_BIN" -n "$dir" \
    && (cd "$dir" && "$VSC_BIN" chat --maximize "$@")
}

# Review the current branch against a base branch (default: main) in ask mode
vsc-review() {
  local base
  base="${1:-main}"
  git rev-parse --verify --quiet "$base^{commit}" >/dev/null || {
    echo "vsc-review: unknown base: $base" >&2
    return 1
  }
  if git diff --quiet "$base...HEAD" --; then
    echo "vsc-review: no changes between $base and HEAD" >&2
    return 1
  fi
  git diff "$base...HEAD" -- | "$VSC_BIN" chat -r --maximize -m ask \
    "Review this diff for bugs, risks, and missing tests. Reference files and lines." -
}

# Copilot versions: the copy bundled with VS Code, plus any installed from the Marketplace
vsc-copilot-status() {
  local app pkg
  app=$("$VSC_BIN" --locate-shell-integration-path bash 2>/dev/null)
  pkg="${app%%/out/*}/extensions/copilot/package.json"
  if [ -r "$pkg" ]; then
    echo "bundled: $(grep -oE '"version": *"[^"]+"' "$pkg" | head -n 1 | cut -d '"' -f 4)"
  else
    echo "bundled: not found"
  fi
  "$VSC_BIN" --list-extensions --show-versions | grep -i copilot || echo "marketplace: none"
}
