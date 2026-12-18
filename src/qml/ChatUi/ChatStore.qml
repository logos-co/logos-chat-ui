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

    readonly property var backend: typeof logos !== "undefined" && logos ? logos.module("chat_ui") : null
    readonly property var conversationModel: typeof logos !== "undefined" && logos ? logos.model("chat_ui", "conversationModel") : null
    readonly property var messageModel: typeof logos !== "undefined" && logos ? logos.model("chat_ui", "messageModel") : null
    readonly property var memberModel: typeof logos !== "undefined" && logos ? logos.model("chat_ui", "memberModel") : null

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
    // How the current conversation is doing with its other members.
    readonly property bool currentPaused: backend ? backend.currentStatus === ChatBackend.StatusPaused : false
    readonly property bool currentNeedsRepair: backend ? backend.currentStatus === ChatBackend.StatusNeedsRepair : false
    readonly property bool currentClosed: backend ? backend.currentStatus === ChatBackend.StatusClosed : false
    // Where bringing this installation back into the current conversation
    // stands, as RejoinBar names it.
    readonly property string currentRejoin: {
        if (!backend)
            return "";
        switch (backend.currentRejoin) {
        case ChatBackend.RejoinWaiting:
            return "waiting";
        case ChatBackend.RejoinUnanswered:
            return "unanswered";
        case ChatBackend.RejoinNoOneToAsk:
            return "noOneToAsk";
        case ChatBackend.RejoinBackIn:
            return "backIn";
        default:
            return "";
        }
    }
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
    function rejoinGroup(conversationId) {
        if (backend && conversationId !== "")
            backend.rejoinGroup(conversationId);
    }
    function dismissRejoined(conversationId) {
        if (backend && conversationId !== "")
            backend.dismissRejoined(conversationId);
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
