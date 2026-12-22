import QtQuick
import QtCore
import QtQuick.Layouts

import Logos.Theme
import Logos.Controls
import Logos.Layouts

import ChatUi

// Entry view (metadata.json "view"). Instantiates the store, which is the sole
// reader of the host `logos` context property, and composes the panes, wiring
// their signals to the store's actions. All UI lives in the ChatUi module; this
// file is composition only.
Rectangle {
    id: root
    objectName: "chatView"
    implicitWidth: 1000
    implicitHeight: 700
    color: Theme.palette.backgroundInset

    // The row the user just picked, carrying its own data so the sidebar and the
    // header move in the same frame as the click instead of waiting for the
    // backend. It stops applying as soon as the backend reports that
    // conversation loaded, from when on the store is the truth again.
    property var pendingSelection: null

    readonly property var optimisticSelection: root.pendingSelection && store.loadedConversationId !== root.pendingSelection.conversationId ? root.pendingSelection : null

    readonly property string selectedConversationId: root.optimisticSelection ? root.optimisticSelection.conversationId : store.currentConversationId
    readonly property string selectedDisplayName: root.optimisticSelection ? root.optimisticSelection.displayName : store.currentDisplayName
    readonly property string selectedDescription: root.optimisticSelection ? root.optimisticSelection.description : store.currentDescription
    readonly property bool selectedIsGroup: root.optimisticSelection ? root.optimisticSelection.isGroup : store.currentIsGroup
    readonly property string selectedAvatarInitials: root.optimisticSelection ? root.optimisticSelection.avatarInitials : store.currentAvatarInitials
    readonly property int selectedAvatarRamp: root.optimisticSelection ? root.optimisticSelection.avatarRamp : store.currentAvatarRamp
    readonly property string selectedPeerLabel: root.optimisticSelection ? root.optimisticSelection.peerLabel : store.currentPeerLabel
    readonly property bool selectedHistoryOnly: root.optimisticSelection ? root.optimisticSelection.historyOnly : store.currentHistoryOnly
    // How the loaded conversation is doing; nothing until it loads.
    readonly property bool selectedPaused: !root.optimisticSelection && store.currentPaused
    readonly property bool selectedNeedsRepair: !root.optimisticSelection && store.currentNeedsRepair
    readonly property bool selectedClosed: !root.optimisticSelection && store.currentClosed
    // The loaded group takes no membership change now.
    readonly property bool membershipPaused: root.selectedPaused || root.selectedNeedsRepair || root.selectedClosed
    readonly property bool selectedRejoined: !root.optimisticSelection && store.currentRejoined
    readonly property bool selectedRepairing: !root.optimisticSelection && store.currentRepairing
    // Whether the models hold the selected conversation's data.
    readonly property bool selectionLoaded: store.loadedConversationId === root.selectedConversationId
    // A group's roster, which a conversation from a previous session does not
    // have.
    readonly property bool rosterShown: root.selectedIsGroup && !root.selectedHistoryOnly

    // Whether the conversation's details panel is showing, toggled from the
    // thread header and left as the user last set it.
    property bool detailsShown: false

    // The column of details and roster: beside the thread whenever it has
    // something to show, and on a phone, where it is a page, only for the
    // details.
    readonly property bool sidePanelWanted: root.selectedConversationId !== "" && (root.detailsShown || (root.rosterShown && conversationSide.beside))
    onSidePanelWantedChanged: root.syncSidePanel()
    Component.onCompleted: root.syncSidePanel()

    function syncSidePanel() {
        conversationSide.panelOpen = root.sidePanelWanted;
    }

    // Where the details are a page, a conversation opens on its thread.
    function openConversation() {
        if (!conversationSide.beside)
            root.detailsShown = false;
        conversations.detailOpen = true;
    }

    // The newest failure, and how many nobody has looked at yet, which the
    // account card's icon carries. The count stands until the Errors tab is on
    // screen, which is what marks them seen; the failures themselves are
    // retained by the backend either way.
    property string lastError: ""
    property int unseenErrorCount: 0

    // Whether the developer tools are docked open, and how tall.
    property bool devtoolsOpen: false
    property real devtoolsHeight: devToolsPanel.implicitHeight
    readonly property bool errorsOnScreen: root.devtoolsOpen && devToolsPanel.currentTab === 0
    // The log files rotate and get pruned while the app runs, so the list is
    // read each time it comes on screen.
    readonly property bool logsOnScreen: root.devtoolsOpen && devToolsPanel.currentTab === 1

    onErrorsOnScreenChanged: {
        if (root.errorsOnScreen)
            root.unseenErrorCount = 0;
    }
    onLogsOnScreenChanged: {
        if (root.logsOnScreen)
            store.refreshLogRuns();
    }

    ChatStore {
        id: store
        debugDataShown: root.devtoolsOpen && devToolsPanel.conversationTab
        deliveryShown: root.devtoolsOpen && devToolsPanel.currentTab === 2
    }

    Shortcut {
        sequence: "F12"
        onActivated: root.toggleDevtools()
    }

    Connections {
        target: store
        function onErrorOccurred(message) {
            root.lastError = message;
            if (!root.errorsOnScreen)
                root.unseenErrorCount += 1;
        }
        function onSendFailed(conversationId, content) {
            threadPane.restoreFailedSend(conversationId, content);
        }
        function onMyAccountNameSaved() {
            accountCard.editingName = false;
        }
        // The backend switched somewhere else (a new conversation opening, the
        // selected one going away), which retires the pending row.
        function onCurrentConversationIdChanged() {
            // The user's own pick opened at the click, and they may have gone
            // back since: only a switch the backend made opens or closes.
            if (root.pendingSelection && store.currentConversationId === root.pendingSelection.conversationId)
                return;
            root.pendingSelection = null;
            if (store.currentConversationId !== "")
                root.openConversation();
            else
                conversations.detailOpen = false;
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacing.medium
        spacing: Theme.spacing.medium

        AvailabilityNotice {
            objectName: "availabilityNotice"
            Layout.fillWidth: true
            running: store.running
            sending: store.sending
            receiving: store.receiving
            resumesAt: store.sendingResumesAt
            managerReady: store.managerReady
            managerWaiting: store.managerWaiting
            managerNotOpened: store.managerNotOpened
            managerNotAnswered: store.managerNotAnswered
            onManagerRequested: store.openRateLimitManager()
        }

        // Closing the notice replaces this binding, so the close lasts for this
        // run and is not remembered: a later run on a node Chat did not start
        // says so again.
        DeliveryNotice {
            Layout.fillWidth: true
            shown: store.deliveryAdopted
        }

        // The conversations beside the open one. On a phone the list is the
        // page, and a conversation opens in its place, with ‹ back to it.
        LogosListDetail {
            id: conversations
            objectName: "conversations"
            Layout.fillWidth: true
            Layout.fillHeight: true
            listWidth: 320
            // Basecamp 0.4.0's design system has neither: there the cards touch
            // rather than the view failing to load.
            Component.onCompleted: {
                if ("divider" in conversations) {
                    conversations.spacing = Theme.spacing.medium;
                    conversations.divider = false;
                }
            }

            // Cards on the view's own background.
            list: Rectangle {
                color: root.color

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.spacing.medium

                    ConversationsPane {
                        id: conversationsPane
                        objectName: "conversationsPane"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        conversationModel: store.conversationModel
                        currentConversationId: root.selectedConversationId
                        running: store.running
                        canSend: store.canSend
                        onConversationSelected: function (conversation) {
                            root.pendingSelection = conversation;
                            root.openConversation();
                            store.selectConversation(conversation.conversationId);
                        }
                        onNewConversationRequested: newConvDialog.open()
                        onNewGroupRequested: newGroupDialog.open()
                    }

                    AccountCard {
                        id: accountCard
                        objectName: "accountCard"
                        Layout.fillWidth: true
                        address: store.myAddress
                        label: store.myLabel
                        initials: store.myInitials
                        accountName: store.myAccountName
                        accountNameSaving: store.myAccountNameSaving
                        accountNameProblem: store.myAccountNameProblem
                        online: store.online
                        statusLabel: store.statusLabel
                        deliveryAdopted: store.deliveryAdopted
                        deliveryPreset: store.deliveryPreset
                        devtoolsOpen: root.devtoolsOpen
                        unseenErrors: root.unseenErrorCount
                        newestError: root.lastError
                        onUnknownNetworkRequested: unknownNetworkDialog.open()
                        onDevtoolsRequested: root.toggleDevtools()
                        onAccountNameSubmitted: name => store.saveMyAccountName(name)
                    }
                }
            }

            // The thread, with the conversation's details and roster beside
            // it. On a phone they are a page over the thread, named for the
            // conversation, and open only when asked for.
            detail: LogosSidePanel {
                id: conversationSide
                objectName: "conversationSide"
                panelWidth: 280
                spacing: Theme.spacing.medium
                divider: false
                title: conversationSide.showingPanel ? root.selectedDisplayName : ""
                onPanelOpenChanged: {
                    if (!conversationSide.panelOpen && root.sidePanelWanted) {
                        root.detailsShown = false;
                        root.syncSidePanel();
                    }
                }

                content: MessageThreadPane {
                    id: threadPane
                    // Esc closes the details here, so the side panel does not
                    // take the composer's focus; with only the roster beside,
                    // there is nothing to close.
                    Keys.onEscapePressed: function (event) {
                        if (root.detailsShown) {
                            root.detailsShown = false;
                            event.accepted = true;
                        } else {
                            event.accepted = conversationSide.panelOpen;
                        }
                    }
                    messageModel: store.messageModel
                    currentIsGroup: root.selectedIsGroup
                    title: root.selectedDisplayName
                    titleLabel: root.selectedPeerLabel
                    description: root.selectedDescription
                    avatarInitials: root.selectedAvatarInitials
                    avatarRamp: root.selectedAvatarRamp
                    conversationId: root.selectedConversationId
                    memberModel: store.memberModel
                    memberCount: store.memberCount
                    detailsShown: root.detailsShown
                    hasConversation: root.selectedConversationId !== ""
                    hasConversations: conversationsPane.count > 0
                    running: store.running
                    canSend: store.canSend
                    ready: root.selectionLoaded
                    historyOnly: root.selectedHistoryOnly
                    tracksDelivery: store.currentTracksDelivery
                    syncing: root.selectedPaused
                    needsRepair: root.selectedNeedsRepair
                    closed: root.selectedClosed
                    rejoined: root.selectedRejoined
                    repairing: root.selectedRepairing
                    onRejoinRequested: store.repairConversation(root.selectedConversationId)
                    onRejoinDismissed: store.dismissRejoined(root.selectedConversationId)
                    canGoBack: conversations.showingDetail
                    onBackRequested: conversations.detailOpen = false
                    onMessageSubmitted: function (text) {
                        store.sendMessage(root.selectedConversationId, text);
                    }
                    onDetailsRequested: root.detailsShown = !root.detailsShown
                }

                panel: Rectangle {
                    color: root.color

                    // With room, the roster takes the height the details
                    // leave; with less than its own, as under the developer
                    // tools, the column scrolls.
                    LogosScrollView {
                        id: sideScroll
                        objectName: "sideScroll"
                        // The side panel sizes it; its content's height would
                        // size the panel in turn, a loop.
                        implicitHeight: 0
                        anchors.fill: parent
                        // Clear of the page bar, as a page of its own.
                        anchors.topMargin: conversationSide.showingPanel ? Theme.spacing.medium : 0
                        contentHeight: sideColumn.height

                        ColumnLayout {
                            id: sideColumn
                            width: sideScroll.availableWidth
                            height: Math.max(sideScroll.availableHeight, implicitHeight)
                            spacing: Theme.spacing.medium

                            DetailsPanel {
                                id: detailsPanel
                                visible: root.detailsShown
                                Layout.fillWidth: true
                                isGroup: root.selectedIsGroup
                                description: root.selectedDescription
                                conversationId: root.selectedConversationId
                                peerAddress: store.currentPeerAddress
                                memberCount: store.memberCount
                                pendingMemberCount: store.pendingMemberCount
                                historyOnly: root.selectedHistoryOnly
                                protocol: store.currentProtocol
                                closable: !conversationSide.showingPanel
                                onCloseRequested: root.detailsShown = false
                            }

                            MembersPane {
                                id: membersPane
                                visible: root.rosterShown
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                // Squeezed to this before the column scrolls.
                                Layout.preferredHeight: membersPane.compactHeight
                                memberModel: store.memberModel
                                memberCount: store.memberCount
                                running: store.running
                                canSend: store.canSend
                                ready: root.selectionLoaded
                                membershipPaused: root.membershipPaused
                                onAddMemberRequested: chatPrefs.memberAddExplained ? addMemberDialog.open() : memberAddInfoDialog.open()
                            }

                            // A column with nothing filling it centres what it holds, so
                            // this takes the slack when no roster follows the details.
                            Item {
                                visible: !membersPane.visible
                                Layout.fillHeight: true
                            }
                        }
                    }
                }
            }
        }

        // The grip fills the gap above the developer tools, and dragging it
        // resizes them: from the height their pages are laid out for, up to
        // half the view, so the chat stays the larger part.
        Item {
            objectName: "devtoolsGrip"
            visible: root.devtoolsOpen
            Layout.fillWidth: true
            Layout.topMargin: -Theme.spacing.medium
            Layout.bottomMargin: -Theme.spacing.medium
            implicitHeight: Theme.spacing.medium

            Rectangle {
                anchors.centerIn: parent
                width: 40
                height: 4
                radius: Theme.spacing.radiusPill
                color: gripHover.hovered || gripDrag.active ? Theme.palette.textTertiary : Theme.palette.borderStrong
            }

            HoverHandler {
                id: gripHover
                cursorShape: Qt.SizeVerCursor
            }

            DragHandler {
                id: gripDrag
                property real startHeight: 0
                target: null
                xAxis.enabled: false
                onActiveChanged: {
                    if (active)
                        startHeight = root.devtoolsHeight;
                }
                onActiveTranslationChanged: root.devtoolsHeight = Math.max(devToolsPanel.implicitHeight, Math.min(root.height / 2, startHeight - activeTranslation.y))
            }
        }

        DevToolsPanel {
            id: devToolsPanel
            visible: root.devtoolsOpen
            Layout.fillWidth: true
            Layout.preferredHeight: root.devtoolsHeight
            errors: store.errors
            runs: store.logRuns
            logDir: store.logDir
            connection: store.statusLabel
            sending: store.sending
            receiving: store.receiving
            conversationName: root.selectedConversationId !== "" ? root.selectedDisplayName : ""
            historyOnly: root.selectedHistoryOnly
            debugData: store.debugData
            onRefreshRequested: store.refreshDebugData()
            onCloseRequested: root.devtoolsOpen = false
        }
    }

    // Opening lands on Errors while a failure is unseen, which marks it seen,
    // and otherwise where the tools were left.
    function toggleDevtools() {
        if (!root.devtoolsOpen && root.unseenErrorCount > 0)
            devToolsPanel.currentTab = 0;
        root.devtoolsOpen = !root.devtoolsOpen;
    }

    UnknownNetworkDialog {
        id: unknownNetworkDialog
    }

    NewConversationDialog {
        id: newConvDialog
        canSubmit: store.canSend
        onAddressEntered: function (address) {
            store.createConversation(address);
        }
    }

    NewGroupDialog {
        id: newGroupDialog
        canSubmit: store.canSend
        onGroupDetailsEntered: function (name, description) {
            store.createGroup(name, description);
        }
    }

    AddMemberDialog {
        id: addMemberDialog
        canSubmit: store.canSend
        onAddressesEntered: function (addresses) {
            if (!root.membershipPaused)
                store.addMembers(root.selectedConversationId, addresses);
        }
    }

    MemberAddInfoDialog {
        id: memberAddInfoDialog
        onConfirmed: function (dontShowAgain) {
            if (dontShowAgain)
                chatPrefs.memberAddExplained = true;
            if (!root.membershipPaused)
                addMemberDialog.open();
        }
    }

    onMembershipPausedChanged: if (root.membershipPaused) {
        addMemberDialog.close();
        memberAddInfoDialog.close();
    }

    // Persisted UI preferences.
    Settings {
        id: chatPrefs
        category: "chat_ui"
        property bool memberAddExplained: false
    }
}
