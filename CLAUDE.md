# CLAUDE.md

A Roblox game kept in Git and synced into Studio by Rojo. Game code is the files under `src/`.
pesde installs packages from `pesde.toml` into `roblox_packages/` (`ReplicatedStorage.Packages`)
and Jest from `test_packages/pesde.toml` into `ServerScriptService.Tests.Packages`. The Module
Loader runs every system: the two `Start` scripts turn on its tag discovery and start it, the
`LOAD_MODULE` tag on `Modules/Systems` marks what it loads, and `ExampleSystem` shows the layout a
system follows.

The `roblox-dev` plugin's skills hold this project's conventions: Luau style, comments,
architecture, Rojo, testing, performance, and UI. Load the matching skill before the first edit.

## Commands

Run everything from the repo root.

- `rokit install` after `rokit.toml` changes, and `pesde install` after either `pesde.toml` changes.
- `rojo serve` syncs `src/` into Studio. Connect from the Rojo plugin in your own dev place.
- Specs run in Studio against the dev place, once Rojo has synced the files.

A change is done when these all pass:

```
rojo build default.project.json -o game.rbxl
rojo sourcemap default.project.json -o sourcemap.json
luau-lsp analyze --platform=roblox --sourcemap=sourcemap.json --definitions:@roblox=globalTypes.None.d.luau --ignore="**/roblox_packages/**" --ignore="**/roblox_server_packages/**" src
selene src tools
stylua --check src tools
```

Run each one as its own command, with nothing chained before or after it (no `; echo $?`). The
project's settings let these five run without asking only in exactly this form.

`luau-lsp analyze` reads Roblox's types from `globalTypes.None.d.luau`. Download it once, and again
to pick up new engine APIs:
`curl -L -o globalTypes.None.d.luau https://luau-lsp.pages.dev/type-definitions/globalTypes.None.d.luau`

## CI

`.github/workflows` runs the checks above and every spec (through Open Cloud, in a CI place) on each
pull request. **Merging to `main` publishes to the staging place**, and publishing a GitHub release
publishes to production. `tools/ci/README.md` covers the setup and what each failure means.

## Project specifics

- Rojo is pinned in `rokit.toml` (7.7.1) and in the `rojo` dev dependency in `pesde.toml` (7.7.0,
  the newest on pesde's registry). Change both together.
- Rojo 7.7.x can crash `rojo serve` when a folder is deleted or a folder module becomes a file
  module. Check that `rojo serve` is still running after those changes, and restart it if not.
- Write `IconTint` in a `.meta.json` with its type, `"IconTint": { "Color3": [1, 0, 0] }`. Every
  Rojo version accepts that form; 7.6.1 rejects the short one.
- `Workspace` mounts no folder and sets `$ignoreUnknownInstances`, so Rojo leaves the place's
  Workspace alone. The world is built at runtime: PlotSystem clones each player's plot from its
  `PlotTemplate.model.json`. Things built in Studio stay out of Git until they're saved as files.
- `src/ServerScriptService/Tests/Packages/default.project.json` mounts
  `test_packages/roblox_packages` at `Tests.Packages`. Keep it in place.
- Cmdr's Wally manifest says shared, so pesde installs it under ReplicatedStorage, where its server
  library warns. `default.project.json` also mounts the installed folder at
  `ServerScriptService.ServerPackages.Cmdr`, and game code requires that copy. The mount's path
  names the version (`evaera_cmdr@1.13.1`): change it together with the version in `pesde.toml`.
