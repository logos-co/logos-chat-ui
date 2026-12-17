# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`chat_ui`: the Logos Chat UI, a Logos Core UI module. It is a QML view plus a C++ backend that runs as its own core module (`chat_ui_backend`, `"backend": "module"` in `metadata.json`). The backend talks to `chat_module` (Logos Chat), which uses `delivery_module` (Logos Delivery), which in turn needs `rln_module`. Everything is built with Nix through `logos-module-builder`'s `mkLogosQmlModule`.

## Binary caches

Without the Logos binary caches a build compiles about 700 derivations (rustc, the openmls crates, the Nim delivery tree); with them a branch that only touches this repo rebuilds about 5. In `~/.config/nix/nix.conf`:

```
extra-substituters = https://cache.nix.logos.co/ci https://cache.nix.logos.co/public https://logos-co.cachix.org
extra-trusted-public-keys = ci:X+0FRwBzGnCKlopUJn2PR6xfiP2hnFAW90ruKaLumng= public:zaDAOkd+E3cQyFm9J7qejQYd9HoLJc1SJvnk68hNWeI= logos-co.cachix.org-1:12K8609ho1pCt0erUQrOrs/KmOuhWq/EhVwhzQRb35E=
```

The Attic keys rotate; the live ones are at `https://cache.nix.logos.co/_api/v1/cache-config/{ci,public}`. A stale key fails nothing: the build logs `ignoring substitute ... not signed by any of the keys` and compiles from source. `nix build --dry-run` shows how much will build but does not check signatures.

## Commands

Launch any Qt window with software rendering, because the display is X11-forwarded and has no usable GLX:

```bash
QT_QUICK_BACKEND=software QT_XCB_GL_INTEGRATION=none nix run .                      # standalone app
QT_QUICK_BACKEND=software QT_XCB_GL_INTEGRATION=none nix run . -- --user-dir <dir>  # separate account/session
```

Icons tinted through `MultiEffect` render blank under the software backend. That is expected, not a bug.

```bash
nix build -L          # what CI builds (Linux x86/arm, macOS)
nix build .#lgx       # distributable package
nix run .#scenes -- out/   # render tests/scenes to out/<scene>.png (Linux, Xvfb + llvmpipe)
nix run .#ui-tests    # tests/*.mjs: drive the real app through logos-qt-mcp
nix run .#exchange    # real two-party DM round-trip (needs network)
nix run .#group       # real three-party group (needs network)
```

The unit tests and QML checks run inside `nix develop .#tests`. That shell exports `LOGOS_DESIGN_SYSTEM_QML` and `QT_QML_DIR`, which the commands below need because nixpkgs' Qt tools are unwrapped:

```bash
# C++ unit tests (built against Qt alone; tests/cpp/fakes stand in for the Logos SDK)
cmake -S tests/cpp -B build/tests -GNinja && cmake --build build/tests
ctest --test-dir build/tests --output-on-failure
ctest --test-dir build/tests -R chatbackend --output-on-failure   # single test

# qmllint (zero warnings allowed)
qmllint --max-warnings 0 -I src/qml -I "$LOGOS_DESIGN_SYSTEM_QML" -I "$QT_QML_DIR" $(find src/qml -name '*.qml' | sort)

# qmlformat: CI fails if any file in src/qml or tests differs from `qmlformat <file>`
for f in $(find src/qml tests -name '*.qml'); do qmlformat "$f" | diff -u "$f" -; done

# Qt Quick tests (tests/qml)
QT_QPA_PLATFORM=offscreen qmltestrunner -input tests/qml -import src/qml -import tests/scenes/mocks \
  -import "$LOGOS_DESIGN_SYSTEM_QML" -import "$QT_QML_DIR"
```

To run one Qt Quick test file, pass that file to `-input` instead of the directory.

Check gotchas:

- Run the checks one at a time or read each tool's output: a chained `bash -c` exits with the last command's status only.
- `qmlformat --check` is not a real flag on Qt 6.9.2 and fails every file; diff as above, and fix with `qmlformat -i <file>`.
- A syntax error looks unformatted: on an unbalanced brace `qmlformat` prints nothing, so the diff shows the whole file removed.
- A comment line starting with `// qmllint` is parsed as a lint directive.
- `qmltestrunner` filters by the TestCase `name`; an unknown name prints nothing and exits 1.
- Two QSettings init warnings and `Unsupported image format` for SVG icons are expected noise.
- Build `tests/cpp` with the dev shell's compiler; the system gcc fails at load time with `GLIBC_ABI_GNU2_TLS not found`.
- A focused `LogosTextField` reads `activeFocus` false; the inner `field.textInput.activeFocus` is true.

Instead of the software backend, the mesa in the app's closure renders icons too on a non-NixOS host:

```bash
MESA="$(nix-store -qR "$APP_BIN" | grep -- '-mesa-[0-9]' | head -1)"
__GLX_VENDOR_LIBRARY_NAME=mesa LD_LIBRARY_PATH="$MESA/lib" LIBGL_DRIVERS_PATH="$MESA/lib/dri" "$APP_BIN"
```

`APP_BIN` is the `run-logos-standalone-ui` path exported at the top of a built `bin/chat-ui-exchange`. Without a terminal, Qt logs go to the journal: set `QT_FORCE_STDERR_LOGGING=1`.

To build against a local `logos-chat-module`, commit there first (`git+file` builds committed work only, and `path:` can serve a stale copy):

```bash
nix build 'git+file:///abs/logos-chat-ui?ref=<branch>#exchange' \
  --override-input chat_module 'git+file:///abs/logos-chat-module?ref=<branch>'
```

That is a Rust build of 10 to 40 minutes. Stop running instances first: each takes about 1 GB, and rustc is killed (exit 137, no compiler error) while `result` still points at the old build.

## Architecture

- **`src/ChatBackend.rep` is the C++/QML contract.** It declares the `ChatStatus` enum, properties, slots and signals. `mkLogosQmlModule` generates the plugin entry point and the Qt Remote Objects source/replica glue from `metadata.json#codegen`, so neither is in the repo. When you change the `.rep`, update the following in the same change:
  - `ChatBackend.h/.cpp`, the source implementation. It derives from `ChatBackendSimpleSource` and `LogosModuleContext`, and subscribes to `chat_module` events in `onContextReady()`.
  - `tests/scenes/mocks/Logos/ChatBackend/ChatBackend.qml`, the QML stand-in used by the scenes and Qt Quick tests. `tst_scenemock` fails if its surface diverges from the `.rep`.
  - `ChatStore.qml`, if the view needs the new property.
- **Models**: `ConversationListModel`, `MessageListModel` and `MemberListModel` are exposed to QML as `logos.model("chat_ui", "<name>Model")`.
  - Names come only from `NameBook`.
  - Avatar initials and colour come only from `Identity`.
  - Times and day labels are formatted only by `TimeFormat`.
- **QML layering**:
  - `src/qml/ChatView.qml` (`metadata.json#view`) only composes the panes.
  - All UI lives in the pure-QML `ChatUi` module (`src/qml/ChatUi`, with a hand-written `qmldir`). It is built on the Logos design system (`Logos.Theme`, `Logos.Controls`).
  - `ChatStore.qml` is the only reader of the host-injected `logos` context. It resolves the backend and models and wraps actions. Other components take what they need from the store, which lets tests inject `MockLogos`.
  - `ChatView` applies a selection optimistically (`pendingSelection`) until the backend reports `loadedConversationId`.
- **Logs**: `ProcessLog` buffers Qt messages until a directory is known. `RunLog` writes, rotates and prunes the view's log files in the chat module's instance directory. `SessionLogFiles` groups the files into runs per writer stem. `ErrorLog` backs the dev-tools Errors tab (F12).
- **`CMakeLists.txt`** lists the backend sources for the `logos_module()` macro, so add new `.cpp/.h` files there. Also add them to the relevant targets in `tests/cpp/CMakeLists.txt`. New `ChatUi` QML files go in `src/qml/ChatUi/qmldir`, and in the `CHAT_UI_QML_DEVTOOLS` file list if they should be linted as a Qt module.
- **Scenes** (`tests/scenes/tst_view_*.qml`): each scene renders the view in one state against `MockLogos`. CI renders the PR's head and base and publishes a visual diff (`tests/scenes/compare.mjs`). When you add a UI state, add a scene for it. A new scene file renders only once it is `git add`ed, because the flake sees tracked files only. Hover and tooltips cannot be captured in a scene; test them in `tests/qml`. A few anti-aliased pixels can shift in unrelated scenes; that is noise.
- **Doc-tests** (`doctests/*.test.yaml`) are executable tutorials that CI runs with `logos-doctest`. The `exchange/` and `group/` drivers launch several app instances, each with its own `--user-dir` and `QML_INSPECTOR_PORT`, and drive them over the inspector protocol.
  - The specs assert exact UI strings (`New chat`, `Online`, `Copied to clipboard`, `Members`). Renaming one means updating the specs, the README and `docs/images/exchange/*` in the same change.
  - The drivers read model roles by number (`CONV_ID_ROLE = 257`), so append new roles and never reorder them.

## Host and QML rules

- **The host supplies the design system.** `Logos.Theme`, `Logos.Controls` and `Logos.Icons` come from the host's statically linked copy, with no version negotiation. A control newer than the one Basecamp ships breaks the whole view there (for example `LogosNotice is not a type` on Basecamp 0.2.3), even though the pinned design system builds and passes the checks.
- **Basecamp sandboxes the plugin**: no network, and the `ChatUi` qmldir must not declare a native plugin.
- **Replica properties are read-only in QML**, with or without `READONLY` in the `.rep`. Change state through a `SLOT`, which cannot be named `setX` for a `PROP(x)` (repc generates that), so name it apart (`selectConversation` for `currentConversationId`).
- **A failed module read returns an empty list** unless a `logos::CallError*` is passed. Where empty would be shown as fact, pass the error and treat a failure as unknown.
- **Module calls are synchronous and re-enter**: while one waits, the main thread keeps handling input. A read that ends by writing view state must check that it is still the latest read, and that its conversation is still current, before applying.
- Two `ENUM`s in one `.rep` share one QML namespace, so prefix the second one's values.
- Use `LogosToolTip { text: ...; visible: x.hovered }`, never the attached `ToolTip.text`, which trips the sandbox and draws an unstyled box.
- A `ListView` section delegate's `visible` is overwritten by the list; bind `visible` on a child.

## Releasing

- Version bumps are release actions; do not bump per feature. `chat_module` is released first, then this repo.
- Dispatching a module's release workflow in `logos-co/logos-modules-release` publishes the `.lgx` to the catalog. There is no dry run, so never run it to test.

## Dependencies and versions

- **Lockstep with `chat_module`**: `chat_module` is pinned to a release tag in `flake.nix`. `logos-delivery-module` follows `chat_module`'s pin, so both build against the same delivery module. `metadata.json` `version` tracks the chat module release.
- **Design system**: `logos-design-system` is pinned separately, and the scenes and QML checks use that pin.
- **Windows**: the Windows `.lgx` cross-builds but does not load at runtime, because the RLN chain has no Windows build.

## Driving a running instance

The standalone app embeds the logos-qt-mcp inspector on port 3768 (override it with `QML_INSPECTOR_PORT`). `.mcp.json` registers it as the `qml-inspector` MCP server. `qml_send_keys` sends keystrokes to the main window, not the focused field. To fill a text field, find it (for example by `objectName`, such as `convAddressField`) and set its `text` property with `qml_set_property`. Evaluating on `store` is the most robust way to act, for example `store.createGroup(...)` once `store.online`. A click is a real left click with no cursor motion, so it shows no hover or tooltip and cannot right-click; for those, run under Xvfb and use `xdotool`.

Runtime environment variables (`LOGOS_USER_DIR`, `LOGOS_CHAT_DELIVERY_PRESET`, `LOGOS_CHAT_DELIVERY_CONFIG_PATH`, `LOGOS_CHAT_CONTACT_REGISTRY_URL`) are documented in the README.
