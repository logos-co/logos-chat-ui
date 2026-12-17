# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`chat_ui`: the Logos Chat UI, a Logos Core UI module. It is a QML view plus a C++ backend that runs as its own core module (`chat_ui_backend`, `"backend": "module"` in `metadata.json`). The backend talks to `chat_module` (Logos Chat), which uses `delivery_module` (Logos Delivery), which in turn needs `rln_module`. Everything is built with Nix through `logos-module-builder`'s `mkLogosQmlModule`.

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
- **Scenes** (`tests/scenes/tst_view_*.qml`): each scene renders the view in one state against `MockLogos`. CI renders the PR's head and base and publishes a visual diff (`tests/scenes/compare.mjs`). When you add a UI state, add a scene for it.
- **Doc-tests** (`doctests/*.test.yaml`) are executable tutorials that CI runs with `logos-doctest`. The `exchange/` and `group/` drivers launch several app instances, each with its own `--user-dir` and `QML_INSPECTOR_PORT`, and drive them over the inspector protocol.

## Dependencies and versions

- **Lockstep with `chat_module`**: `chat_module` is pinned to a release tag in `flake.nix`. `logos-delivery-module` follows `chat_module`'s pin, so both build against the same delivery module. `metadata.json` `version` tracks the chat module release.
- **Design system**: `logos-design-system` is pinned separately, and the scenes and QML checks use that pin.
- **Windows**: the Windows `.lgx` cross-builds but does not load at runtime, because the RLN chain has no Windows build.

## Driving a running instance

The standalone app embeds the logos-qt-mcp inspector on port 3768 (override it with `QML_INSPECTOR_PORT`). `.mcp.json` registers it as the `qml-inspector` MCP server. `qml_send_keys` sends keystrokes to the main window, not the focused field. To fill a text field, find it (for example by `objectName`, such as `convAddressField`) and set its `text` property with `qml_set_property`.

Runtime environment variables (`LOGOS_USER_DIR`, `LOGOS_CHAT_DELIVERY_PRESET`, `LOGOS_CHAT_DELIVERY_CONFIG_PATH`, `LOGOS_CHAT_CONTACT_REGISTRY_URL`) are documented in the README.
