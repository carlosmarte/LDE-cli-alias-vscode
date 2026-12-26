# AGENTS.md

Instructions for AI coding agents working in or with this repository.

## What this repo is

A single shell file, `vscode-copilot.sh`, that defines `vs*` aliases and six small functions around
the VS Code CLI (`code`), including Copilot Chat (`code chat`). There is no build, no tests, and no
dependencies. See `README.md` for what each shortcut does.

## Task: install `vscode-copilot.sh` into the user's `~/.zshrc`

When a user asks you to install, set up, or enable the VS Code aliases, follow this
procedure. **Do not download, write, or edit anything until the user has confirmed the plan in
step 2.**

### 1. Decide the install path

- **Default:** `/Users/Shared/LDE/cli-aliases/vscode-copilot.sh`
- Use the default unless the user names a different location.
- The default directory may not exist yet. Plan to create it with `mkdir -p`.

### 2. Ask and confirm before doing anything

Present the plan to the user in one short message and wait for an explicit yes. The plan must
state:

1. The source: `https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-vscode/main/vscode-copilot.sh`
   (or the local checkout path if the repo is already cloned on this machine).
2. The destination file (the default path above, or the user's override).
3. That the shared loader block (step 4) will be appended to `~/.zshrc`, unless it is already
   there. It sources every `*.sh` file in the directory, not only `vscode-copilot.sh`, so list any other
   `*.sh` files already present.
4. Whether the destination file already exists and will be overwritten.
5. Whether `~/.zshrc` already contains the loader (if so, you will not add a duplicate), or an
   older line that sources only `vscode-copilot.sh` (if so, ask whether to remove it).
6. Whether any other sourced file defines the same names. Check with
   `grep -nE '(alias )?vs[a-z-]*(=|\(\))' ~/.zshrc "$(dirname "$DEST")"/*.sh`. Whichever file is sourced
   last wins, so name each overlap and say which definition will take effect.
7. Whether any shortcut shadows an installed command. Check with
   `command -v vs vsc vsd vsh vst`, and say so if anything is found.

Offer the user the chance to change the destination path. If the user declines or does not
answer, stop. Do not proceed on an assumed yes.

### 3. Pull the file

Only after confirmation:

```sh
mkdir -p "$(dirname "$DEST")"
curl -fsSL https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-vscode/main/vscode-copilot.sh -o "$DEST"
```

If the repo is already cloned locally, copying `vscode-copilot.sh` from the checkout is acceptable instead
of `curl`. If `curl` fails, report the error and stop. Do not fall back to writing the aliases
from memory.

Sanity-check the download before installing it: the file should be plain text containing only
comments, the `VSC_BIN`, `VSC_MODE` and temporary `_vsc_app` assignments, `alias vs...` lines, one
`unalias` line, and the functions `vscp`, `vscd`, `vscf`, `vscw`, `vsc-review` and
`vsc-copilot-status`. If it contains anything else, stop and show it
to the user.

### 4. Wire it into `~/.zshrc`

All `LDE-cli-alias-*` repos share one loader block, which sources every `*.sh` file in
`/Users/Shared/LDE/cli-aliases/`. First check what is already there:

```sh
grep -nE 'vscode-copilot\.sh|cli-aliases' ~/.zshrc
```

- **The loader, or another loop over that directory, is present:** do not add it again.
- **A line sources only `vscode-copilot.sh`:** with the loader, the file would load twice. Ask the user
  whether to remove that line, and remove nothing else.
- **No loader:** append it:

```sh
grep -qF '>>> LDE cli-aliases loader >>>' ~/.zshrc || cat >> ~/.zshrc <<'ZSH'

# >>> LDE cli-aliases loader >>>
# Sources every LDE-cli-alias-* file; (N) = no error when the folder is empty or missing
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh(N); do
  source "$_lde_alias_file"
done
unset _lde_alias_file
# <<< LDE cli-aliases loader <<<
ZSH
```

**Warnings. Tell the user about any that apply:**

- **Add it once.** Never add a second loader or a per-repo `source` line for this directory.
- **Every `*.sh` file in the directory runs in every new terminal.** Name any file there that you
  did not install, and do not make the directory writable by other users.
- **Name clashes: the last file wins.** Files load in alphabetical order.
- **Keep the files fast.** Commands that run while a file loads slow down every new terminal.
- **zsh only.** `(N)` is a syntax error in bash. For `~/.bashrc`, use the bash version in
  `README.md`.

If the user chose a destination outside that directory, the loader will not find it. Append a
guarded line for that file instead: `[ -f "/their/path/vscode-copilot.sh" ] && source "/their/path/vscode-copilot.sh"`.

Append only, apart from an older line the user agreed to remove. Do not rewrite or reorder other
content in `~/.zshrc`, and do not touch `~/.zprofile`, `~/.bashrc`, or any other shell file unless
the user asks.

### 5. Check the prerequisites

```sh
command -v code || ls -l "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
ls .github/agents 2>/dev/null
```

- If VS Code is not installed, say so. The aliases are harmless but will not run. Do not install it
  unless the user asks.
- Tell the user that `vsca` and `vscan` need a custom agent, and that `vsc-auto` and `vsc-strict`
  need profiles set up as described in `README.md`. Do not create agents or profiles, or change
  approval settings, unless the user asks.

### 6. Verify

Load the file in a clean zsh so the user's current shell and other alias files are not involved:

```sh
zsh -fc 'source "$1" && alias | grep -cE "^vs" && whence -w vscp vscd vscf vscw vsc-review vsc-copilot-status' _ "$DEST"
```

Expect `36`, followed by six lines ending in `function`. Then tell the user to run
`source ~/.zshrc` or open a new terminal, and show them `vsc` and `vsr` as the two shortcuts to try
first.

To check the CLI itself, run only `code --version` or `code chat --help`. Do not run the other
shortcuts to verify the install. They open windows, start chats, install extensions, create
branches, or expose the machine through a tunnel or web server.

### Summary of guard rails

- Default destination: `/Users/Shared/LDE/cli-aliases/vscode-copilot.sh`.
- Always ask and confirm before pulling the file and before editing `~/.zshrc`.
- Never overwrite an existing destination file or `~/.zshrc` line without saying so first.
- Append to `~/.zshrc`; never rewrite it. Add the shared loader at most once.
- Never remove the shared loader when uninstalling a single alias file.
- Never delete or edit another alias file to resolve a name overlap without the user's say-so.

## Task: update an existing install

Re-run step 3 to the same destination (confirm first, since it overwrites), then step 6.
`~/.zshrc` does not need to change.

## Task: uninstall

Confirm first, then delete the destination file. Leave the loader in `~/.zshrc`, because other
`LDE-cli-alias-*` files use it. Remove only a line that sources `vscode-copilot.sh` by name, if there is one.

## Using the shortcuts as an agent

Shell aliases are not loaded in the non-interactive shells agents run commands in. If a user
asks you to run one, run the underlying `code` command from the README table instead. Chat replies
appear in VS Code, not in your terminal. Do not start a tunnel or web server, or use the
`copilot-auto` profile, unless the user asked for it.

## Editing `vscode-copilot.sh`

- Keep the naming matrix: `vs` plus the flag's letter for the editor, `vsc` for chat, `vsh` for the
  agent host, `vsx` for extensions, `vst` for tunnels.
- Never define an alias or function named `code`. It would shadow the binary.
- Keep each alias on one line, single-quoted, with a trailing `#` comment. Single quotes make
  `$VSC_BIN` expand when the alias runs, which keeps paths with spaces intact.
- Use a function only when an alias cannot do the job, and add its name to the `unalias` line.
- Keep flags that take the user's next argument (`-a`, `--profile`, `--add-mcp`) last. In functions
  that read stdin, `-` must be last.
- The file must keep working in both zsh and bash.
- Check every flag against `code --help` or `code <subcommand> --help` before adding it.
- Keep the README tables and the expected alias count in step 6 in sync with the file.
