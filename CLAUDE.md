# IVY Weapon Loadouts

GTA VI script mod (VISE, Luau): saves and loads sets of guns. It is also the IVY menu that the other mods show up in.

## Backup rules (set by the user, always follow them)

- **Every change:** commit it and push it to GitHub right away, with a short message in plain words. Do not wait to be asked.
- **Every finished version:** update the version number in the code and in `README.txt`, commit, tag it (`v1.2`), push the tag, and make a GitHub release with an installable `.zip` attached. A version that is not tested or not finished is released as a pre-release.
- **Never upload** passwords, keys, tokens or sign-in files, or original game files. Look through `git status` and `git diff --staged` before every commit. If something like that shows up, stop and tell the user.
- The repository is **public** (set by the user on 2026-12-31): every commit, push and release is visible to anyone, so keep personal data out too. Never change that, never force-push and never delete tags or releases unless the user asks for it.
- To go back to an older version, never rewrite history: bring the old files back with `git restore --source=<tag> -- scripts` and commit that as a new change.
- Keep `README.txt` correct: what it is, how to install it, how to use it.

## Working on it

- The game folder is `Desktop\LarpMoreBetter-0.9.1`. The files in `scripts/` here are the source; copy them there to install, with the game closed.
- Ask before loading a test script into the running game. Never use `vise.timecycle` (it froze the game once).
- `my-save/` is a copy of the user's own settings. Refresh it with each release. Never put it in a release zip.
- `weapon_loadouts.luau` must keep its name: VISE names the save file after it.
- The same `weapon_loadouts*.luau` files are in the `clothes` project next to this one. After a change, copy them there and commit and push both.
