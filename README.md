# LDE-cli-alias-vscode

Shell aliases around the VS Code CLI (`code`) so common launches are a few keystrokes: windows,
diffs, profiles, extensions, tunnels, and Copilot Chat with a prompt, mode and context already
loaded. Everything lives in a single file, [`vscode-copilot.sh`](vscode-copilot.sh), and works in zsh
and bash.

It follows the same layout as
[LDE-cli-alias-antigravity](https://github.com/carlosmarte/LDE-cli-alias-antigravity),
[LDE-cli-alias-claude](https://github.com/carlosmarte/LDE-cli-alias-claude) and
[LDE-cli-alias-github-copilot](https://github.com/carlosmarte/LDE-cli-alias-github-copilot). The
chat shortcut names come from the
[VS Code + Copilot Chat CLI Aliases Guide](https://github.com/carlosmarte/LDE-agent-harness-cli-aliases/blob/main/vscode-copilot-cli-aliases.md).
Flags were checked against VS Code 1.151.1.

> [!NOTE]
> `code chat` always opens the Chat view in a VS Code window. It never prints a response to stdout.
> For headless answers, use `copp` or `copq` from
> [LDE-cli-alias-github-copilot](https://github.com/carlosmarte/LDE-cli-alias-github-copilot).

## Prerequisites

- The `code` command on your `PATH`. In VS Code, open the Command Palette and run "Shell Command:
  Install 'code' command in PATH". On macOS the aliases fall back to the copy inside
  `/Applications/Visual Studio Code.app`.
- For the chat shortcuts, a signed-in GitHub Copilot account. Copilot Chat is bundled with VS Code.

## Naming matrix

Editor shortcuts are `vs` plus the flag's own letter, and chat shortcuts start with `vsc`. Nothing
redefines `code` itself, so scripts and `code <subcommand>` keep working.

| Prefix | Area |
|---|---|
| `vs` + `n` `r` `a` `g` `d` `m` `w` | `code -n`, `-r`, `-a`, `-g`, `-d`, `-m`, `-w` |
| `vsp` | `--profile` |
| `vsc*` | Copilot Chat (`code chat`) |
| `vsh*` | Agent host (`code agent`) |
| `vsx*` | Extensions |
| `vst*` | Tunnels (`code tunnel`), except `vstmp` |

Two chat names look like exceptions: `vscr` opens the current folder rather than a chat, and
`vsc-ext-update` updates every extension.

## Aliases

`code` below stands for `$VSC_BIN`.

| Alias | Runs | What it does |
|---|---|---|
| `vs` | `code` | Open files or folders. |
| `vsn` | `code -n` | Open in a new window. |
| `vsr` | `code -r` | Open in the last active window. |
| `vsa` | `code -a` | Add folders to the last active window. |
| `vsrm` | `code --remove` | Remove folders from the last active window. |
| `vsg` | `code -g` | Go to file:line[:character]. |
| `vsd` | `code -d` | Diff two files. |
| `vsm` | `code -m` | Three-way merge: path1 path2 base result. |
| `vsw` | `code -w` | Wait until the files are closed. |
| `vsp` | `code --profile` | Open with a profile (created if missing). |
| `vsc` | `code chat -r --maximize` | Agent mode, last active window. |
| `vscn` | `code chat -n --maximize` | Agent mode, new empty window. |
| `vsc-ask` | `code chat -r -m ask` | Ask mode, answers only. |
| `vsc-edit` | `code chat -r -m edit` | Edit mode. |
| `vsca` | `code chat -r --maximize -m $VSC_MODE` | Custom agent, last active window. |
| `vscan` | `code chat -n --maximize -m $VSC_MODE` | Custom agent, new empty window. |
| `vsc-scope` | `code chat -r -a` | Attach one file, then prompt (repeat -a for more). |
| `vsc-auto` | `code chat -r --maximize --profile copilot-auto` | Your auto-approve profile. |
| `vsc-strict` | `code chat -r --profile copilot-strict` | Your locked-down profile. |
| `vscr` | `code -r .` | Open the current folder in the last active window. |
| `vsagents` | `code --agents` | Open the agents window, optionally for a folder. |
| `vsh` | `code agent` | Agent host: vsh host \| stop \| logs \| kill. |
| `vshps` | `code agent ps` | List active agent host sessions. |
| `vsx` | `code --list-extensions --show-versions` | List installed extensions. |
| `vsxi` | `code --install-extension` | Install by id or .vsix path. |
| `vsxrm` | `code --uninstall-extension` | Uninstall by id. |
| `vsc-ext-update` | `code --update-extensions` | Update all extensions. |
| `vsmcp` | `code --add-mcp` | Add an MCP server from a JSON string. |
| `vsweb` | `code serve-web` | Serve the editor UI to local browsers. |
| `vst` | `code tunnel` | Make this machine reachable through a secure tunnel. |
| `vstst` | `code tunnel status` | Show whether a tunnel is running. |
| `vstkill` | `code tunnel kill` | Stop the running tunnel. |
| `vsstat` | `code --status` | Process usage and diagnostics. |
| `vssafe` | `code -n --disable-extensions` | New window, extensions disabled. |
| `vstmp` | `code --transient` | Temporary data and extension directories. |
| `vslog` | `code --verbose --log trace` | Verbose output with trace logging. |

## Functions

| Function | What it does |
|---|---|
| `vscp "prompt"` | Pipes stdin into a chat as context: `cat error.log \| vscp "Summarize these errors"`. |
| `vscd "prompt"` | Sends all uncommitted changes to tracked files to an edit-mode chat. |
| `vscf <file>... "prompt"` | Attaches one or more files, then sends the prompt. |
| `vscw [branch] ["prompt"]` | Creates a git worktree beside the repository, opens it, and starts a chat there. |
| `vsc-review [base]` | Sends the diff between `base` (default `main`) and `HEAD` to an ask-mode chat for review. |
| `vsc-copilot-status` | Shows the bundled Copilot version and any Copilot extensions from the Marketplace. |

`vscd` and `vsc-review` stop with a message when there is nothing to send. `vscw` leaves the worktree
in place. Remove it with `git worktree remove <path>`.

`vsc-scope` attaches files as context. It does not stop the agent from reading or editing others.

## Custom agent

`vsca` and `vscan` need a custom agent, which this repo does not include. Create
`.github/agents/autonomous.agent.md` in a project, or set `VSC_MODE` to an agent you already have.
VS Code used to call these chat modes (`.github/chatmodes/*.chatmode.md`); that location is
deprecated.

## Profiles and auto-approval

`vsc-auto` and `vsc-strict` open the `copilot-auto` and `copilot-strict` profiles. If a profile does
not exist, VS Code creates an empty one, so **the names alone change nothing about approvals**. Set
them up once with "Profiles: New Profile" in the Command Palette, then edit each profile's settings:

| Profile | `chat.permissions.default` |
|---|---|
| `copilot-auto` | `"autoApprove"` (new chats skip approval prompts) |
| `copilot-strict` | `"default"` |

> [!WARNING]
> Do not use `chat.tools.global.autoApprove` for this. It is an application-wide setting, so it
> applies to every profile, including `copilot-strict`. `code chat --profile` also associates the
> profile with the workspace it opens.

`vst` makes this machine reachable from other computers until you stop it with `vstkill`. `vsweb`
listens on `localhost` only, unless you pass `--host`.

## Changes from the guide

- Copilot Chat is bundled with VS Code, so there is no `vsc-copilot-install`, and
  `vsc-copilot-status` is a function that reads the bundled version.
- The guide's `chat.tools.autoApprove` setting no longer exists. See the section above.
- Custom agents replace `.chatmode.md` files.
- `vscd` includes staged changes, and `vscw` starts its chat in the new worktree instead of the last
  active window.
- `vscr` opens the current folder in the last active window. It does not restore a closed window.

## Configuration

Set a variable before the file is sourced to override it.

| Variable | Default | Purpose |
|---|---|---|
| `VSC_BIN` | `code` from `PATH`, otherwise the macOS app bundle | The VS Code CLI. Use `code-insiders` for Insiders. |
| `VSC_MODE` | `autonomous` | The custom agent used by `vsca` and `vscan`. |

Paths containing spaces are supported.

## Install

The aliases are sourced from `~/.zshrc`. The recommended location for the file is
`/Users/Shared/LDE/cli-aliases/vscode-copilot.sh` so it is shared across users on the machine.
The loader below reads only that folder; to keep the file elsewhere, source it directly.

```sh
mkdir -p /Users/Shared/LDE/cli-aliases
curl -fsSL https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-vscode/main/vscode-copilot.sh \
  -o /Users/Shared/LDE/cli-aliases/vscode-copilot.sh

# add the shared loader to ~/.zshrc, unless it is already there
grep -qF '>>> LDE cli-aliases loader >>>' ~/.zshrc || cat >> ~/.zshrc <<'ZSH'

# >>> LDE cli-aliases loader >>>
# Sources every LDE-cli-alias-* file; (N) = no error when the folder is empty or missing
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh(N); do
  source "$_lde_alias_file"
done
unset _lde_alias_file
# <<< LDE cli-aliases loader <<<
ZSH

source ~/.zshrc
```

Or, if you have this repo cloned, source it straight from the checkout:

```sh
echo 'source /path/to/LDE-cli-alias-vscode/vscode-copilot.sh' >> ~/.zshrc
```

### The `~/.zshrc` loader

One loader block in `~/.zshrc` serves every `LDE-cli-alias-*` repo. It sources each `*.sh` file in
`/Users/Shared/LDE/cli-aliases/`, so adding another alias file needs no further `~/.zshrc` edit:

```zsh
# >>> LDE cli-aliases loader >>>
# Sources every LDE-cli-alias-* file; (N) = no error when the folder is empty or missing
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh(N); do
  source "$_lde_alias_file"
done
unset _lde_alias_file
# <<< LDE cli-aliases loader <<<
```

> [!WARNING]
> - **Add it once.** The block is shared by all `LDE-cli-alias-*` repos. Do not add one per repo.
> - **Remove older single-file lines.** If `~/.zshrc` still has a line such as
>   `[ -f /Users/Shared/LDE/cli-aliases/vscode-copilot.sh ] && source ...`, delete it, or the file loads twice.
> - **Every `*.sh` file in the folder runs in every new terminal.** Keep only files you trust there,
>   and do not make the folder writable by other users. Other file types are ignored.
> - **Name clashes: the last file wins.** Files load in alphabetical order, so if two define the
>   same name, the later filename takes effect.
> - **Keep the files fast.** A command that runs while a file loads, such as `$(brew --prefix)` or
>   `eval "$(tool init)"`, slows down every new terminal. Put it inside a function instead.
> - **zsh only.** `(N)` is a syntax error in bash. In `~/.bashrc`, use the version below.

```bash
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh; do
  if [ -f "$_lde_alias_file" ]; then source "$_lde_alias_file"; fi
done
unset _lde_alias_file
```

### Installing with an AI agent

[`AGENTS.md`](AGENTS.md) contains step-by-step instructions for a coding agent (Claude Code,
Codex, Cursor, etc.) to install `vscode-copilot.sh` into your `~/.zshrc`. The agent defaults to the shared
path above and asks for confirmation before downloading or editing anything.

## Update

Re-run the `curl` command above to overwrite the file with the latest version, then
`source ~/.zshrc` or open a new shell.

## Uninstall

Delete the file. Leave the loader in `~/.zshrc`, because other `LDE-cli-alias-*` files use it:

```sh
rm /Users/Shared/LDE/cli-aliases/vscode-copilot.sh
```

## Verify

```sh
alias | grep -E '^(alias )?vs'
vs --version
alias vsc          # shows the chat flags
vsc-copilot-status
```

## License

[MIT](LICENSE)
