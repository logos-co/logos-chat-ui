import QtQuick

// ChatBackend is host-registered at runtime and `logos` is host-injected; static
// analysis sees neither, so those import/unqualified warnings are disabled here.
// qmllint disable import unqualified
import Logos.ChatBackend 1.0

// The sole reader of the host `logos` context: resolves the backend and its
// models, exposes the view state as bindings, and wraps the actions. Everything
// else reads from here and stays standalone; tests pass a mock with this surface.
QtObject {
    id: root

    readonly property var backend: typeof logos !== "undefined" && logos ? logos.module("chat_ui_persist") : null
    readonly property var conversationModel: typeof logos !== "undefined" && logos ? logos.model("chat_ui_persist", "conversationModel") : null
    readonly property var messageModel: typeof logos !== "undefined" && logos ? logos.model("chat_ui_persist", "messageModel") : null
    readonly property var memberModel: typeof logos !== "undefined" && logos ? logos.model("chat_ui_persist", "memberModel") : null

    readonly property bool online: backend ? backend.chatStatus === ChatBackend.Online : false
    // Delivery's node runs, online or offline, so the actions work.
    readonly property bool running: online || (backend ? backend.chatStatus === ChatBackend.Offline : false)
    readonly property bool hasError: backend ? backend.chatStatus === ChatBackend.Error : false
    // The delivery node: whether it was already running when Chat opened, and
    // the network Chat asks for when it starts the node itself.
    readonly property bool deliveryAdopted: backend ? backend.deliveryAdopted : false
    readonly property string deliveryPreset: backend ? backend.deliveryPreset : ""
    readonly property string currentConversationId: backend ? backend.currentConversationId : ""
    readonly property string loadedConversationId: backend ? backend.loadedConversationId : ""
    readonly property bool currentIsGroup: backend ? backend.currentIsGroup : false
    readonly property string currentDisplayName: backend ? backend.currentDisplayName : ""
    readonly property string currentDescription: backend ? backend.currentDescription : ""
    readonly property string currentAvatarInitials: backend ? backend.currentAvatarInitials : ""
    readonly property int currentAvatarRamp: backend ? backend.currentAvatarRamp : 0
    readonly property int memberCount: backend ? backend.memberCount : 0
    readonly property int pendingMemberCount: backend ? backend.pendingMemberCount : 0
    readonly property string currentPeerAddress: backend ? backend.currentPeerAddress : ""
    readonly property string currentPeerLabel: backend ? backend.currentPeerLabel : ""
    // The current conversation is from a previous session, kept for its
    // history only.
    readonly property bool currentHistoryOnly: backend ? backend.currentHistoryOnly : false
    // The protocol the current conversation runs ("GroupV3").
    readonly property string currentProtocol: backend ? backend.currentProtocol : ""
    // Only GroupV3 reports when another member received a message.
    readonly property bool currentTracksDelivery: currentProtocol === "GroupV3"
    // This account's own address, empty until the module has initialised, and
    // its short form.
    readonly property string myAddress: backend ? backend.myAddress : ""
    readonly property string myLabel: backend ? backend.myLabel : ""
    readonly property string myInitials: backend ? backend.myInitials : ""
    // The name this account set; empty when it set none.
    readonly property string myAccountName: backend ? backend.myAccountName : ""
    readonly property bool myAccountNameSaving: backend ? backend.myAccountNameSaving : false
    readonly property string myAccountNameProblem: backend ? backend.myAccountNameProblem : ""

    // The run's logs: every failure it reported, every run each writer kept, and
    // the directory they share.
    readonly property var errors: backend ? backend.errors : []
    readonly property var logRuns: backend ? backend.logRuns : []
    readonly property string logDir: backend ? backend.logDir : ""

    // What the current conversation reports about itself for debugging, kept
    // current by the backend while debugDataShown is set.
    readonly property var debugData: backend ? backend.debugData : ({})
    property bool debugDataShown: false

    // Short connectivity label for the account card.
    readonly property string statusLabel: {
        if (!backend)
            return qsTr("No backend");
        switch (backend.chatStatus) {
        case ChatBackend.Stopped:
            return qsTr("Stopped");
        case ChatBackend.Initialising:
            return qsTr("Initialising...");
        case ChatBackend.Online:
            return qsTr("Online");
        case ChatBackend.Offline:
            return qsTr("Offline");
        case ChatBackend.Error:
            return qsTr("Error");
        default:
            return "";
        }
    }

    // Backend one-shot signals, relayed so the view never touches the backend
    // object directly.
    signal errorOccurred(string message)
    signal sendFailed(string conversationId, string content)
    // The name saveMyAccountName sent was published.
    signal myAccountNameSaved

    // Actions. Discrete effects, so imperative here is appropriate.
    function selectConversation(conversationId) {
        if (backend)
            backend.selectConversation(conversationId);
    }
    // Hand a group to another app (test build): the chat.group.open intent. The shell
    // lists the installed apps that provide it, the user picks one, and that app opens
    // a document (or whatever it makes of a group) with this chat beside it. Chat
    // depends on none of them. What the last hand-off is doing, for one line under the
    // thread header.
    property string handoffNotice: ""
    readonly property string chatModuleName: "chat_module_persist"
    function _handoff(params, done) {
        if (typeof logos === "undefined" || !logos || typeof logos.request !== "function") {
            root.handoffNotice = qsTr("This Basecamp can't hand chats to other apps.");
            return;
        }
        logos.request("chat.group.open", params, function (res) {
            let r = res;
            if (typeof r === "string") {
                try { r = JSON.parse(r); } catch (e) { r = null; }
            }
            if (r && r.ok) { done(r.data || {}); return; }
            const e = r ? String(r.error || "failed") : "failed";
            root.handoffNotice = e === "unavailable" ? qsTr("No installed app can open a group chat yet. Fileverse can: install it in Basecamp, then try again.")
                : e === "cancelled" ? ""
                : e === "timeout" ? qsTr("The other app didn't answer in time. Try again.")
                : qsTr("The other app couldn't open this chat (%1).").arg(e);
        });
    }
    function openInApp(conversationId, title) {
        if (conversationId === "")
            return;
        const t = String(title || "").trim() || qsTr("Group notes");
        root.handoffNotice = qsTr("Choose the app to open this chat in…");
        _handoff({ convo_id: conversationId, chat_module: root.chatModuleName, title: t }, function (d) {
            const joinId = String(d.joinId || "");
            if (joinId !== "")
                root.sendMessage(conversationId, "Shared document “" + t + "”: chat-doc:" + joinId);
            root.handoffNotice = joinId !== "" ? qsTr("“%1” is open, with this chat beside it. The others can open it from the message in the chat.").arg(t)
                                               : qsTr("“%1” is open, with this chat beside it.").arg(t);
        });
    }
    function joinDoc(conversationId, joinId, title) {
        if (conversationId === "" || joinId === "")
            return;
        root.handoffNotice = qsTr("Choose the app to open the document in…");
        _handoff({ convo_id: conversationId, chat_module: root.chatModuleName, title: String(title || ""), join_id: joinId }, function (d) {
            root.handoffNotice = qsTr("The document is open, with this chat beside it.");
        });
    }
    onCurrentConversationIdChanged: root.handoffNotice = ""
    function sendMessage(conversationId, text) {
        if (backend && conversationId !== "")
            backend.sendMessage(conversationId, text);
    }
    function createConversation(address) {
        if (backend)
            backend.createConversation(address);
    }
    function createGroup(name, description) {
        if (backend)
            backend.createGroupConversation(name, description);
    }
    function addMembers(conversationId, addresses) {
        if (backend && conversationId !== "")
            backend.addGroupMembers(conversationId, addresses);
    }
    function saveMyAccountName(name) {
        if (backend)
            backend.saveMyAccountName(name);
    }
    function refreshLogRuns() {
        if (backend)
            backend.refreshSessionLogs();
    }
    function refreshDebugData() {
        if (backend)
            backend.refreshDebugData();
    }

    property Binding _debugDataShown: Binding {
        target: root.backend
        property: "debugDataShown"
        value: root.debugDataShown
        when: root.backend !== null
    }

    property Connections _backendSignals: Connections {
        target: root.backend
        function onError(message) {
            root.errorOccurred(message);
        }
        function onSendFailed(conversationId, content) {
            root.sendFailed(conversationId, content);
        }
        function onMyAccountNameSaved() {
            root.myAccountNameSaved();
        }
    }
}
