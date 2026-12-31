# scripts

Utility scripts. Most are PowerShell (`*.ps1`) and are meant to be run from Git Bash by
name, without the `.ps1` extension (e.g. `zs-fix`, `ssms-owex`).

## One-time setup: PowerShell scripts as bash commands

Git Bash needs the block below in `~/.bash_profile` (Git Bash login shells read this;
there is no `~/.bashrc` on this machine). If it is missing, add it and open a new terminal.
It defines a function for every `*.ps1` in this folder, so new scripts are picked up
automatically with no wrapper files.

```bash
# >>> utility ps1 commands >>>
# Expose every c:/utility/scripts/*.ps1 as a command (name without ".ps1").
for f in /c/utility/scripts/*.ps1; do
  n=$(basename "$f" .ps1)
  eval "$n() { powershell -ExecutionPolicy Bypass -File '$f' \"\$@\"; }"
done
unset f n
# <<< utility ps1 commands <<<
```

Notes:
- Arguments are passed through as-is and the script's exit code is preserved.
- These are shell functions, so they only exist in interactive Git Bash sessions that
  loaded the profile. From PowerShell, put this folder on `PATH` and run `name` directly.
- Scripts are run with `-ExecutionPolicy Bypass` and your PowerShell profile loaded (the profile holds the conda init that `conda activate` needs).

## Scripts

| Script | Purpose |
| --- | --- |
| `ssms-owex.ps1` | Launch SSMS with network-only credentials for `owex.corp`. Reads the password from the `OWEX_PASSWORD` user environment variable (the script prints the command to set it). |
