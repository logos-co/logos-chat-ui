// At a phone's width the conversations are the page, a conversation opens in
// their place and its details in its, and nothing on any of them, in a dialog
// or in the developer tools reaches past the view's right edge; widened
// again, the list, the thread and the roster are side by side. Every test file
// shares one window size, so this narrows the view itself and tells the theme
// so, as the host would. A selection the view shows before the backend has
// switched to it stands in for a conversation, so no peer is needed. Run with
// `nix run .#ui-tests`.
import { resolve } from "node:path";

const root = process.env.LOGOS_QT_MCP || new URL("../result-mcp", import.meta.url).pathname;
const { test, run } = await import(resolve(root, "test-framework/framework.mjs"));

// Evaluated in the context of the view's root, so the view's ids resolve. Each test file has its
// own copy: `nix run .#ui-tests` copies every test file into the store on its own, so one can't
// import a file beside it.
async function evalOn(app, expression) {
  const match = ((await app.findByProperty("objectName", "chatView")).matches ?? [])[0];
  if (!match) throw new Error("no chatView");
  const res = await app.inspector.send("evaluate", { objectId: match.id, expression });
  if (res.error) throw new Error(res.error);
  return res.result;
}

// A phone's width, less nothing: the view is the app's whole area.
const PHONE = 360;

// The outermost visible items whose right edge passes the view's, in the view
// and in a popup of its, whose items are under the window's overlay instead.
function pastTheEdge(popup) {
  return `(function () {
  var out = [];
  function walk(it, parentRight) {
    if (!it || !it.visible || it.width <= 0) return;
    var x = it.mapToItem(root, 0, 0).x, right = x + it.width;
    if (right > root.width + 1 && parentRight <= root.width + 1) {
      out.push((it.objectName ? it.objectName + " " : "") + String(it).replace(/\\(0x.*$/, "") + " " + Math.round(x) + " to " + Math.round(right));
      return;
    }
    for (var i = 0; i < it.children.length; i++)
      walk(it.children[i], right);
  }
  walk(root, 0);
  ${popup ? `walk(${popup}.background.parent, 0);` : ""}
  return JSON.stringify(out);
})()`;
}

// Laid out again after a change, then nothing past the edge.
async function nothingPastTheEdge(app, what, popup) {
  let past = [];
  await app.waitFor(async () => {
    past = JSON.parse(await evalOn(app, pastTheEdge(popup)));
    if (past.length) throw new Error(past.join(", "));
  }, { timeout: 5000, interval: 250, description: `${what} inside the view` });
}

async function waitUntil(app, expression, description) {
  await app.waitFor(async () => {
    if (await evalOn(app, expression) !== true) throw new Error(`not yet: ${expression}`);
  }, { timeout: 5000, interval: 250, description });
}

// A group the view shows as selected, with a description long enough to wrap.
const GROUP = `({ conversationId: "narrow-width-group", displayName: "A group whose name is longer than a phone",
                  description: "A description long enough to need more than one line on a phone's width",
                  isGroup: true, avatarInitials: "ng", avatarRamp: 2, peerLabel: "", historyOnly: false })`;

test("narrow width: the view comes up", async (app) => {
  await app.waitFor(async () => {
    if (await evalOn(app, "root.visible") !== true) throw new Error("not yet");
  }, { timeout: 60000, interval: 500, description: "the view" });
});

// The view's width and the theme's, as the host set them, put back at the end.
let original = null;

test("narrow width: at a phone's width the conversations are the page", async (app) => {
  original = JSON.parse(await evalOn(app, "JSON.stringify({ width: root.width, viewWidth: Theme.viewWidth })"));
  // The host tells the theme the view's width, which sets phone sizes.
  await evalOn(app, `(root.width = ${PHONE}, Theme.viewWidth = ${PHONE})`);
  await nothingPastTheEdge(app, "the conversations");
  await waitUntil(app, "!conversations.twoPane && !conversations.showingDetail", "the list alone");
});

// The dialogs centre themselves on their window's overlay, so on a phone they go by the window's
// width, not the view's (LogosDialog). In Basecamp the view is its window's root, so the two are
// one width; this test narrows only the view, so it narrows the overlay too, as a phone-wide window
// would.
const OVERLAY = `(function () {
  var items = root.Window.window.contentItem.children;
  for (var i = 0; i < items.length; i++)
    if (String(items[i]).indexOf("QQuickOverlay") === 0) return items[i];
  return null;
})()`;

test("narrow width: the dialogs fit a phone", async (app) => {
  const full = await evalOn(app, `${OVERLAY}.width`);
  await evalOn(app, `${OVERLAY}.width = ${PHONE}`);
  try {
    for (const dialog of ["newConvDialog", "newGroupDialog", "unknownNetworkDialog", "memberAddInfoDialog", "addMemberDialog"]) {
      await evalOn(app, `${dialog}.open()`);
      await waitUntil(app, `${dialog}.visible`, `${dialog} open`);
      await waitUntil(app, `${dialog}.sheet`, `${dialog} a sheet`);
      await nothingPastTheEdge(app, dialog, dialog);
      await evalOn(app, `${dialog}.close()`);
      await waitUntil(app, `!${dialog}.visible`, `${dialog} closed`);
    }
  } finally {
    await evalOn(app, `${OVERLAY}.width = ${full}`);
  }
});

test("narrow width: a conversation opens in the list's place, with a way back", async (app) => {
  await evalOn(app, `(root.pendingSelection = ${GROUP}, conversations.detailOpen = true)`);
  await nothingPastTheEdge(app, "the thread");
  await waitUntil(app, "conversations.showingDetail && threadPane.canGoBack", "the thread as the page");
  await waitUntil(app, "!conversationSide.panelOpen", "no roster over the thread");
});

test("narrow width: its details and roster are a page over the thread", async (app) => {
  await evalOn(app, "root.detailsShown = true");
  await nothingPastTheEdge(app, "the details");
  await waitUntil(app, "conversationSide.showingPanel && membersPane.visible", "the details as the page");
  // ‹ closes the details, and the thread is back.
  await evalOn(app, "conversationSide.panelOpen = false");
  await waitUntil(app, "!root.detailsShown && !conversationSide.showingPanel", "the thread again");
});

test("narrow width: the developer tools fit a phone", async (app) => {
  await evalOn(app, "root.devtoolsOpen = true");
  for (let tab = 0; tab < 4; ++tab) {
    await evalOn(app, `devToolsPanel.currentTab = ${tab}`);
    await nothingPastTheEdge(app, `developer tools tab ${tab}`);
  }
  await evalOn(app, "root.devtoolsOpen = false");
});

test("narrow width: back on the list, nothing past the edge", async (app) => {
  await evalOn(app, "threadPane.backRequested()");
  await waitUntil(app, "!conversations.showingDetail", "the list again");
  await nothingPastTheEdge(app, "the conversations");
});

test("narrow width: widened again, the list, the thread and the roster are side by side", async (app) => {
  await evalOn(app, "(root.width = 1100, Theme.viewWidth = 1100)");
  await waitUntil(app, "conversations.twoPane && conversationSide.beside && conversationSide.panelOpen && membersPane.visible",
                  "the list, the thread and the roster");
  await nothingPastTheEdge(app, "the conversations");
  await evalOn(app, `(root.pendingSelection = null, root.width = ${original.width}, Theme.viewWidth = ${original.viewWidth})`);
});

run();
