import QtQml

// Stand-in for the replica type the host registers from src/ChatBackend.rep:
// its enum, properties, slots and signals as plain QML a scene sets, and a
// selection that loads at once. tests/cpp's tst_scenemock fails when the two
// surfaces differ.
QtObject {
    enum ChatStatus {
        Stopped,
        Initialising,
        Online,
        Error,
        Offline
    }
    enum ConvoStatus {
        StatusUnknown,
        StatusHealthy,
        StatusPaused,
        StatusNeedsRepair,
        StatusClosed
    }
    enum ManagerRequest {
        ManagerIdle,
        ManagerWaiting,
        ManagerNotOpened,
        ManagerNotAnswered
    }

    property int chatStatus: ChatBackend.Stopped
    property var sending: ({})
    property var receiving: ({})
    property string sendingResumesAt: ""
    property bool deliveryShown: false
    property bool rateLimitManagerReady: false
    property int rateLimitManagerRequest: ChatBackend.ManagerIdle
    property bool deliveryAdopted: false
    property string deliveryPreset: "logos.test"
    property string myAddress: ""
    property string myLabel: ""
    property string myInitials: ""
    property string myAccountName: ""
    property bool myAccountNameSaving: false
    property string myAccountNameProblem: ""
    property string currentConversationId: ""
    property string loadedConversationId: ""
    property bool currentIsGroup: false
    property string currentDisplayName: ""
    property string currentDescription: ""
    property string currentAvatarInitials: ""
    property int currentAvatarRamp: 0
    property int memberCount: 0
    property int pendingMemberCount: 0
    property string currentPeerAddress: ""
    property string currentPeerLabel: ""
    property bool currentHistoryOnly: false
    property string currentProtocol: ""
    property string logDir: ""
    property var logRuns: []
    property var errors: []
    property var debugData: ({})
    property bool debugDataShown: false
    property int currentStatus: ChatBackend.StatusUnknown
    property bool currentRejoined: false
    property bool currentRepairing: false

    signal sendFailed(string conversationId, string content)
    signal error(string message)
    signal myAccountNameSaved

    function createConversation(peerAddress: string) {
    }
    function createGroupConversation(name: string, description: string) {
    }
    function addGroupMembers(conversationId: string, peerAddresses: list<string>) {
    }
    function sendMessage(conversationId: string, content: string) {
    }
    function selectConversation(conversationId: string) {
        currentConversationId = conversationId;
        loadedConversationId = conversationId;
    }
    function saveMyAccountName(name: string) {
    }
    function refreshMembers() {
    }
    function refreshSessionLogs() {
    }
    function refreshDebugData() {
    }
    function openRateLimitManager() {
    }
    function repairConversation(conversationId: string) {
    }
    function dismissRejoined(conversationId: string) {
    }
}
