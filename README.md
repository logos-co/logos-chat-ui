# logos-chat-ui

A QML + C++ backend UI module for the [Logos](https://logos.co) platform that provides a private messaging interface built on top of [Logos Chat](https://github.com/logos-messaging/logos-chat).

The UI connects to [`logos-chat-module`](https://github.com/logos-co/logos-chat-module) via the Logos Core module system for all chat operations — identity, conversations, and message exchange happen over the Logos network.

Built with [`logos-module-builder`](https://github.com/logos-co/logos-module-builder) using the `mkLogosQmlModule` pattern (QML frontend + C++ backend with Qt Remote Objects).

## What It Does

![A direct conversation in the chat UI](docs/images/exchange/05-bob-roundtrip.png)

The application provides a dark-themed chat interface laid out as cards on an
inset background: a conversations card over your account card (left), the
message thread (center), and a right column that appears for a group or when
the conversation's details are open:

- **Conversations** (left) — active conversations with an avatar, a preview, a timestamp and an unread badge, under the **New chat** button, with your own account card beneath them
- **Message thread** (center) — a header naming the conversation and who is in it, the messages, and the composer; an incoming message carries its sender's avatar and name where a run of theirs begins
- **Right column** — the group's roster with **Add members** pinned to its foot, and the conversation's **Details** panel above it while the header's toggle is on

On a phone's width the same cards are pages: the conversations are the page, a
conversation opens in their place with ‹ back to them, and the header's
**Details** toggle opens its details and roster as a page over the thread. A
thread too narrow to share its width (under about 600 px of its own) keeps the
list beside it, and the details and roster are a page over the thread there
too.

Core functionality:

- **Identity** — Chat makes an account on its first start and keeps it in its session directory, so the address and the name stay across restarts; the account card at the foot of the sidebar shows the account's name, or a link to add one, its short form and its connection state
- **Addresses** — your own address sits on the account card with a copy button beside it; share it with others to let them start a conversation with you
- **Names** — a person shows as the name their account set, followed by the first eight characters of their address, which they cannot pick; someone who set no name shows as those characters alone. A direct conversation is titled by the other person. You name your own account on the account card, and anyone with your address can see the name
- **Direct messages** — paste another user's address into **New chat > Direct message** to open a private (1:1) conversation
- **Group conversations** — start a group with **New chat > Group**, then invite peers by address from the members panel (see below)
- **Messaging** — send and receive messages in real-time over the Logos network
- **Chat lifecycle** — auto-initializes and starts on launch; the connection state shows on the account card
- **Developer tools** — the icon on the account card, or F12, docks a panel under the cards: the run's failures and log files, and what the open conversation reports about itself for debugging (a GroupV3 group's epoch and each member's sync state), laid out and as raw JSON

Conversations and their messages are kept across restarts, but each launch starts a new identity with a new address. Conversations from an earlier launch stay readable under **Previous sessions** and cannot be sent to: share your new address to talk again, and a group comes back once a member invites it.

### Group conversations

- **New chat > Group** asks for a name and an optional description, neither of which can be changed later, then creates the group with you as its only member.
- Collect peers' addresses (each copies theirs from their account card), paste each into **Add members** at the foot of the members card, pressing Return after each, and confirm to invite them all in one add.
- Membership changes are asynchronous: your instance applies an add, and sends the peer its welcome, about two minutes after the invite, so a peer joins **minutes** after it, and another add of yours to the group fails until then: invite everyone in one add. A peer you invited sits on the roster as a dimmed row reading **Waiting to join** until your instance applies the add, and stays there across chat switches. The roster refreshes on selection, a message from a new member, or your own add.
- A right-click on a roster row offers **Copy address**, for passing a member's address on.
- **Details** names the group's protocol, GroupV3.
- A message you send to a group carries one tick once it is sent and two once another member has received it. The second tick comes with the first member who received it, not the last.
- Any member can add another, and the welcome comes from whoever added them.
- Each member applies a membership change on its own timer, a few seconds apart, and a message sent in those seconds can miss a member that has applied the change when its sender has not, or the other way round.

## How to Run

### Standalone (recommended for development)

```bash
# Run directly
nix run

# With local workspace overrides (if testing local changes)
nix run --override-input chat_module path:../logos-chat-module \
        --override-input logos-module-builder path:../logos-module-builder
```

The standalone app starts Logos Core, loads `capability_module` and `chat_module`, then launches the QML UI, whose backend runs as the core module `chat_ui_backend`.

### Running multiple instances on one machine

To try a real conversation or group locally, run two or more standalone apps
side by side on the same host. Each instance needs its own session directory;
the UI-to-backend QtRO socket name is randomized per instance and the delivery
node listens on ports it picks itself, so nothing else has to be set:

```bash
# window A
nix run . -- --user-dir ~/.local/share/chat_a
# window B
nix run . -- --user-dir ~/.local/share/chat_b
```

Add further windows the same way, giving each a fresh session directory
(`chat_c`, and so on).

The standalone app hands every module its own directory under
`<session dir>/module_data`, so `--user-dir` is what keeps two instances' chat
state apart; it defaults to the platform application data location. Chat keeps
its account there too, so a session directory is one account: started again on
the same `--user-dir`, a window has the same address and name.

| Variable | Purpose |
|---|---|
| `LOGOS_USER_DIR` | The standalone app's session directory, for when setting it by environment is easier than by flag. `--user-dir` wins over it. |
| `LOGOS_CHAT_DELIVERY_PRESET` | The delivery network Chat starts its node on, `logos.test` when unset. The doc-tests set `logos.dev`. |
| `LOGOS_CHAT_DELIVERY_CONFIG_PATH` | Path to a JSON file the chat module passes to `delivery_module`'s `createNode` instead of the preset's config, for example to join your own delivery nodes. It takes precedence over `LOGOS_CHAT_DELIVERY_PRESET`, although the account card still shows the preset. |
| `LOGOS_CHAT_CONTACT_REGISTRY_URL` | Contact registry the chat module publishes to and resolves accounts from, `https://devnet.chat-kc.logos.co` when unset. |
| `QML_INSPECTOR_PORT` | Only needed when attaching the [logos-qt-mcp](https://github.com/logos-co/logos-qt-mcp) inspector to drive an instance programmatically (default 3768); give each a distinct one then. Interactive use does not need it. |

Each node joins the `logos.test` Waku fleet and publishes its key package during
init, so this needs internet and ~5-20s per window to reach **Online**. Then
copy one window's address from its account card and paste it into another
(**New chat > Direct message** for a 1:1, or **New chat > Group** then the members
panel for a group). For
the full walkthrough with screenshots, and the scripted drivers that automate it
(`doctests/exchange/run-exchange.sh` for a two-party exchange,
`doctests/group/run-group.sh` for a three-party group), see
[Two-instance message exchange](docs/two-instance-exchange.md).

### Driving it from an AI agent (MCP)

The standalone app embeds the [logos-qt-mcp](https://github.com/logos-co/logos-qt-mcp)
QML inspector on port 3768. The repo's [`.mcp.json`](.mcp.json) registers its MCP
server as `qml-inspector`, so an MCP client started in this directory, such as
Claude Code, can read the view's object tree, click, type, evaluate QML and take
screenshots of a running instance:

```bash
# 1. start the app
nix run

# 2. in another terminal, from the repo root
claude    # approve the project's `qml-inspector` server when asked
```

The server is fetched and built by `nix run` the first time it starts; to keep
that out of the client's startup timeout, build it once beforehand with
`nix build github:logos-co/logos-qt-mcp/89d1d498d37700ccdc864fe93cd98ec840f95ffb#mcp-server --no-link`.
To drive another instance, start it with a distinct `QML_INSPECTOR_PORT` and
point the server's `QML_INSPECTOR_PORT` at it.

### In Basecamp

Build the `.lgx` package and install it:

```bash
# Build LGX
nix build .#lgx

# Install into Basecamp's plugin directory
lgpm --ui-plugins-dir ~/Library/Application\ Support/Logos/LogosBasecampDev/plugins \
     install --file result/*.lgx
```

Or from the workspace:

```bash
ws bundle logos-chat-ui --auto-local
```

### Build Targets

```bash
nix build            # default — combined plugin + QML output
nix build .#lgx      # .lgx package for distribution
nix build .#install  # lgpm-installed output (modules/ + plugins/)
nix run              # standalone app with chat_module
nix develop          # enter development shell
nix develop .#tests  # the Qt and tools the CI checks run on
nix run .#scenes -- out  # render the view's scene catalog to out/ (Linux)
```

The Windows package is cross-built on an x86_64 Linux builder (or a Linux
remote builder), then installed on Windows:

```bash
nix build .#packages.x86_64-windows.lgx-portable
```

Windows CI checks the plugin DLL and the portable `.lgx` payload. The
`chat_module` input is pinned to a Windows-capable revision; Windows support
arrived in [chat-module PR #66](https://github.com/logos-co/logos-chat-module/pull/66).
The package cross-builds but does not load on Windows: `delivery_module`
requires an RLN chain that has no Windows build.

## Documentation

- [Two-instance message exchange](docs/two-instance-exchange.md) — two windows
  exchanging encrypted messages end-to-end (with screenshots), plus how to run
  two instances locally.
- Doc-test tutorials — executable walkthroughs that CI runs and publishes as an
  HTML report under `https://logos-co.github.io/logos-chat-ui/master/`:
  [The Logos Chat UI](doctests/chat-ui.test.yaml) (connect + share your
  address),
  [Run the automated message-exchange test](doctests/chat-ui-exchange.test.yaml)
  (the real two-party round-trip, captured) and
  [Run the automated group-chat test](doctests/chat-ui-group.test.yaml)
  (a real three-party group, captured).
  Their pull-request runs join the local delivery fleet the chat module's own
  doc-tests use, through `LOGOS_CHAT_DELIVERY_CONFIG_PATH`, and a nightly run
  joins `logos.dev`.

  Enabling the report links is a one-time repo setup: Settings -> Pages ->
  "Deploy from a branch", branch `gh-pages` / `(root)` (the CI publish-report
  job creates the `gh-pages` branch on its first run).

## Module Structure

```
logos-chat-ui/
├── flake.nix                  # mkLogosQmlModule
├── metadata.json              # Module config (ui_qml, interface: universal)
├── CMakeLists.txt             # logos_module() macro
└── src/
    ├── ChatBackend.rep        # QtRO interface (ChatStatus enum, props, slots, signals)
    ├── ChatBackend.h/cpp      # Backend: chat lifecycle, conversations, messages
    ├── ConversationListModel.h/cpp  # QAbstractListModel for conversations
    ├── MessageListModel.h/cpp       # QAbstractListModel for messages
    ├── MemberListModel.h/cpp        # QAbstractListModel for a group's roster
    ├── NameBook.h/cpp               # The name each account set, by address
    ├── Identity.h/cpp               # Avatar initials + colour ramp for an address
    ├── TimeFormat.h/cpp             # Clock-time and day-label formatting
    ├── ErrorLog.h/cpp               # The run's failures, newest first, repeats collapsed
    ├── RunLog.h/cpp                 # This view's log file, rotated and pruned
    ├── ProcessLog.h/cpp             # Qt's messages into that file, buffered until it opens
    ├── SessionLogFiles.h/cpp        # A log directory grouped into runs, per writer
    └── qml/
        ├── ChatView.qml       # Top-level composition (thin)
        └── ChatUi/            # Pure-QML component module, built on Logos.Theme
            ├── ChatStore.qml          # Sole reader of the injected logos context
            ├── ConversationsPane.qml  # Conversations card + account card (left)
            ├── MessageThreadPane.qml  # Message thread + composer (center)
            ├── ThreadHeader.qml       # Conversation name, facepile, details toggle
            ├── DetailsPanel.qml       # The conversation's facts (right, on demand)
            ├── MembersPane.qml        # Group roster + add-member (right)
            ├── DevToolsPanel.qml      # Failures, logs and debug data, docked under the cards
            ├── ...                    # dialogs, delegates, leaf components
            └── qmldir
```

The plugin entry point and QtRO replica/source glue are generated by
`mkLogosQmlModule` from `metadata.json#codegen` (`rep` / `backend_class` /
`backend_header`); the repo carries the backend, the three models, and the QML
view module.

### Key Components

| File | Role |
|------|------|
| `ChatBackend.rep` | Defines the C++/QML boundary — `ChatStatus` enum, state props, lifecycle slots, signals |
| `ChatBackend` | Derives `ChatBackendSimpleSource` + `LogosModuleContext`; initialises the module and subscribes to `chat_module` events in `onContextReady()`; drives the three models |
| `ConversationListModel` | A row per conversation: its id, display name (a direct conversation's comes from its peer), kind, description, last activity and the label for it, message preview, unread count, avatar, the peer's short address |
| `MessageListModel` | A row per message: sender, content, timestamp and the label for it, whether it is yours, where a run of one sender and a new day begin, avatar, the sender's name |
| `MemberListModel` | A row per member: address, label, whether it is you, whether the invite is still uncommitted, avatar, the account's name |
| `NameBook` | The name each account set, by address, as chat_module reports it; every model reads its names here |
| `Identity` | Derives a row's initials and colour ramp from an address, in one place, so an account keeps its avatar across every list |
| `TimeFormat` | The single formatter for clock times and day labels, so no view formats its own |
| `ErrorLog` | Every failure the run reported, newest first, consecutive repeats collapsed to one row with a count |
| `RunLog` / `ProcessLog` | This view's own log: `ProcessLog` catches everything Qt logs above debug level and holds it until a directory is known, `RunLog` writes, rotates and prunes it |
| `SessionLogFiles` | Groups a log directory into runs by the stem of the announced file, which is what lets two writers share one directory |

## Logs

Two writers keep a log of this run, both in the chat module's instance
directory. The chat module was assigned that directory; this app's backend
borrows it, as it did when it ran in `ui-host`, which assigns no directory of its
own. As a core module the backend now has one (`instancePersistencePath()`),
but does not write there yet. The developer
tools' **Logs** tab lists both, one writer at a time, beside the **Errors** tab
with every failure the run reported. The icon that opens them counts the
failures nobody has looked at yet.

The **Delivery** tab shows what the delivery node reports about sending and
receiving: whether each is available, the reason it is not, and the budget of
the current rate-limit epoch.

Each writer's files are `<stem>_<stamp>.log` for the file being written and
`<stem>_<stamp>.NNN.log` for a rotation of it, ten runs kept. A list is grouped
by the stem of the file its own writer announced, so `chat_ui`'s runs and
`chat_module`'s never pick up each other's.

The Logs tab's Delivery page has no files yet: `delivery_module` writes to stderr and the
node embedded in it to stdout, both wherever the process was started from. The
page is there and says so.

## Requirements

> [!TIP]
> When using Nix, all requirements are acquired automatically.

### Dependencies

| Dependency | Purpose |
|---|---|
| Qt6 Core, RemoteObjects, Declarative | UI framework + IPC |
| [`logos-module-builder`](https://github.com/logos-co/logos-module-builder) | Build system (mkLogosQmlModule) |
| [`logos-chat-module`](https://github.com/logos-co/logos-chat-module) | Chat backend module |
| [`logos-delivery-module`](https://github.com/logos-co/logos-delivery-module) | Transport (Waku) — runtime dependency, pinned through `chat_module` |
| `rln_module`, which brings `rln_lez_module` and `membership_allocation_client_module` | RLN, a required dependency of `delivery_module`, bundled with it into the standalone app |
| [`logos-intents-module`](https://github.com/logos-co/logos-intents-module) | Opens the app that provides `rln.membership.ensure` when rate limiting stops sending. The host brings it, and Chat runs without it. |

## Related Repositories

| Repository | Role |
|---|---|
| [`logos-chat-module`](https://github.com/logos-co/logos-chat-module) | Chat backend — this UI's required dependency |
| [`logos-delivery-module`](https://github.com/logos-co/logos-delivery-module) | Transport (Waku) — runtime dependency, pinned through `chat_module` |
| [`logos-chat`](https://github.com/logos-messaging/logos-chat) | Chat engine (libchat) embedded by `chat_module` (E2EE, sessions) |
| [`logos-module-builder`](https://github.com/logos-co/logos-module-builder) | Module build system |
| [`logos-liblogos`](https://github.com/logos-co/logos-liblogos) | Logos Core platform |
