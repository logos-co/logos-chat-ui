pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import Logos.Theme
import Logos.Controls

// The message thread: a header naming the conversation, the message list (newest
// at the bottom, natively bottom-anchored) and the composer, or a notice in its
// place for a conversation that cannot be sent into. Data in via properties,
// the composed message out via messageSubmitted.
Rectangle {
    id: root

    required property var messageModel
    required property bool currentIsGroup
    required property string title
    // A direct conversation's peer as its short address, drawn after the title.
    property string titleLabel: ""
    // Group description shown under the title; empty for direct conversations
    // and unnamed groups.
    property string description: ""
    required property string conversationId
    // The conversation's avatar identity, from the store.
    property string avatarInitials: ""
    property int avatarRamp: 0
    // The roster behind the header's facepile.
    property var memberModel: null
    property int memberCount: 0
    // Whether the details panel the header's toggle opens is showing.
    property bool detailsShown: false
    required property bool hasConversation
    // Whether any conversation exists at all. Optional so the pane stands alone;
    // drives the empty-thread guidance when nothing is selected.
    property bool hasConversations: true
    // Delivery's node runs, online or offline; enables the composer.
    required property bool running
    // Whether this installation can send now. While it cannot, the composer
    // keeps a draft.
    property bool canSend: root.running
    // Whether the message model already holds this conversation's messages. It
    // does not for as long as a selection is being loaded, and the rows standing
    // in the model meanwhile are the ones left behind by the previous
    // conversation.
    required property bool ready
    // From a previous session: it reads back, but nothing can be sent into it.
    property bool historyOnly: false
    // Whether the thread reports when another member received a message, as
    // only GroupV3 does.
    property bool tracksDelivery: false
    // A conversation this installation is syncing with, is out of sync with,
    // or that has ended, one it asked to rejoin, and one it was brought back
    // into (see RejoinBar).
    property bool syncing: false
    property bool needsRepair: false
    property bool closed: false
    property bool rejoined: false
    property bool repairing: false

    // Whether the thread is a page over the conversations, which ‹ goes back
    // to.
    property bool canGoBack: false

    signal messageSubmitted(string text)
    // Requests the conversation's details; emitted from the header's toggle.
    signal detailsRequested
    signal backRequested
    signal rejoinRequested
    signal rejoinDismissed

    // Whether the thread may render its rows.
    readonly property bool threadReady: root.hasConversation && root.ready

    // Per-conversation composer drafts, restored on switch so an unsent message
    // is never carried into (or sent to) a different conversation.
    property var _drafts: ({})
    onConversationIdChanged: {
        composer.text = root._drafts[root.conversationId] || "";
        // Opening a conversation is asking to write in it.
        if (root.conversationId !== "")
            composer.takeFocus();
    }
    // Any wait for the thread gets the grace before a placeholder, and any
    // arrival gets the settle window, whether it came from a switch or from the
    // models being refetched under the same conversation.
    onThreadReadyChanged: {
        if (root.threadReady)
            settleTimer.restart();
        else
            graceTimer.restart();
    }

    // Put a message the backend refused back in the composer, unless the user
    // has already started typing the next one.
    function restoreFailedSend(conversationId, content) {
        if (conversationId === root.conversationId && composer.text === "")
            composer.text = content;
    }

    // Exposed for the exchange doc-test's inspector hooks.
    property alias messageCount: threadList.count

    implicitWidth: 400
    radius: Theme.spacing.radiusXlarge
    color: Theme.palette.background
    border.width: 1
    border.color: Theme.palette.borderSubtle
    clip: true

    // A switch that resolves quickly should not flash a placeholder, so the
    // thread stays blank until this elapses.
    Timer {
        id: graceTimer
        interval: 150
    }

    // The message model is a separate replica from the properties carrying the
    // selection, so its rows can land a moment after the conversation counts as
    // loaded. Wait that out before calling a thread empty.
    Timer {
        id: settleTimer
        interval: 300
    }

    // One menu serves every row: a thread holds far more messages than the menu
    // has entries.
    LogosMenu {
        id: messageMenu
        objectName: "messageMenu"

        // What the Copy entry puts on the clipboard, set by the row that asked
        // for the menu.
        property string copyText: ""

        LogosMenuItem {
            objectName: "copyMessageMenuItem"
            //: Menu entry that copies a message
            text: qsTr("Copy")
            onTriggered: clipboard.copy(messageMenu.copyText)
        }
    }

    ClipboardProxy {
        id: clipboard
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        ThreadHeader {
            Layout.fillWidth: true
            visible: root.hasConversation
            title: root.title
            titleLabel: root.titleLabel
            description: root.description
            isGroup: root.currentIsGroup
            avatarInitials: root.avatarInitials
            avatarRamp: root.avatarRamp
            memberModel: root.memberModel
            memberCount: root.memberCount
            detailsShown: root.detailsShown
            canGoBack: root.canGoBack
            syncing: root.syncing
            onDetailsToggled: root.detailsRequested()
            onBackRequested: root.backRequested()
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: threadList
                objectName: "threadList"
                anchors.fill: parent
                clip: true
                reuseItems: true
                // No row is current. After a reset the list lands on its current
                // row, and each new message would move that one row further back.
                currentIndex: -1
                model: root.messageModel
                spacing: Theme.spacing.tiny
                verticalLayoutDirection: ListView.BottomToTop
                visible: root.threadReady

                header: Item {
                    height: Theme.spacing.medium
                }
                // The oldest end, kept clear of the bar pinned over it.
                footer: Item {
                    height: Theme.spacing.medium + (rejoinBar.visible ? rejoinBar.height + rejoinBar.anchors.topMargin : 0)
                }

                delegate: MessageDelegate {
                    width: ListView.view.width
                    groupContext: root.currentIsGroup
                    tracksDelivery: root.tracksDelivery
                    onContextMenuRequested: function (text) {
                        messageMenu.copyText = text;
                        messageMenu.popup();
                    }
                }
            }

            // Beside the list, not attached: the list keeps its newest message in
            // place when it gets shorter, and an attached bar moves it back,
            // measuring the list at its height from before.
            LogosScrollBar {
                id: threadScrollBar
                objectName: "threadScrollBar"
                anchors.top: threadList.top
                anchors.right: threadList.right
                anchors.bottom: threadList.bottom
                visible: threadList.visible
                orientation: Qt.Vertical
                size: threadList.visibleArea.heightRatio
                // Only a drag moves the list; otherwise the bar follows it.
                onPositionChanged: {
                    if (pressed)
                        threadList.contentY = threadList.originY + position * threadList.contentHeight;
                }
            }

            // Let go while dragged, or the list's answer to the drag would feed
            // back into the bar mid-move.
            Binding {
                target: threadScrollBar
                property: "position"
                value: threadList.visibleArea.yPosition
                when: !threadScrollBar.pressed
                restoreMode: Binding.RestoreNone
            }

            MessageSkeleton {
                objectName: "threadSkeleton"
                anchors.fill: parent
                visible: root.hasConversation && !root.ready && !graceTimer.running
            }

            EmptyState {
                objectName: "threadEmptyState"
                anchors.centerIn: parent
                width: parent.width - 2 * Theme.spacing.large
                visible: threadList.count === 0 && (!root.hasConversation || (root.threadReady && !settleTimer.running))
                text: {
                    if (root.hasConversation)
                        return qsTr("No messages yet");
                    if (root.hasConversations)
                        return qsTr("Select a conversation to start chatting");
                    if (root.running && !root.canSend)
                        return qsTr("No conversations yet.");
                    return qsTr("No conversations yet. Use New chat in the sidebar to start one.");
                }
            }

            RejoinBar {
                id: rejoinBar
                objectName: "rejoinBar"
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.topMargin: Theme.spacing.small
                anchors.leftMargin: Theme.spacing.xlarge
                anchors.rightMargin: Theme.spacing.xlarge
                needsRepair: root.needsRepair
                isGroup: root.currentIsGroup
                rejoined: root.rejoined
                repairing: root.repairing
                canSend: root.canSend
                onRejoinRequested: root.rejoinRequested()
                onDismissed: root.rejoinDismissed()
            }
        }

        LogosText {
            objectName: "draftHint"
            visible: composer.visible && composer.submitEnabled && !root.canSend && composer.hasDraft
            Layout.fillWidth: true
            // In line with the text in the composer's pill.
            Layout.leftMargin: Theme.spacing.xlarge + Theme.spacing.large
            Layout.rightMargin: Theme.spacing.xlarge
            Layout.topMargin: Theme.spacing.medium
            text: qsTr("Your draft is kept here until you can send.")
            color: Theme.palette.textSecondary
            font.pixelSize: Theme.typography.secondaryText
            wrapMode: Text.WordWrap
        }

        MessageComposer {
            id: composer
            objectName: "composer"
            visible: !root.historyOnly && !root.closed
            Layout.fillWidth: true
            Layout.leftMargin: Theme.spacing.xlarge
            Layout.rightMargin: Theme.spacing.xlarge
            Layout.topMargin: Theme.spacing.medium
            Layout.bottomMargin: Theme.spacing.large
            //: Placeholder in the composer, naming the conversation it sends to
            placeholder: root.title !== "" ? qsTr("Message %1").arg(root.title) : qsTr("Type a message...")
            // Name the reason the composer is closed: being connected with
            // nothing selected is not the same as having no connection.
            disabledPlaceholder: root.running ? qsTr("Select a conversation to start chatting") : qsTr("Chat not connected")
            submitEnabled: root.running && root.hasConversation && !root.closed
            canSend: root.canSend
            onSubmitted: function (text) {
                // From wherever the user had scrolled to: at the newest end, the
                // list keeps the sent message in view when it lands.
                threadList.positionViewAtBeginning();
                root.messageSubmitted(text);
            }
            // Persist the in-progress text (and clear it after a send, when the
            // field empties) against the current conversation.
            onTextChanged: if (root.conversationId !== "")
                root._drafts[root.conversationId] = composer.text
        }

        LogosNotice {
            objectName: "historyNotice"
            shown: root.historyOnly
            Layout.fillWidth: true
            Layout.leftMargin: Theme.spacing.xlarge
            Layout.rightMargin: Theme.spacing.xlarge
            Layout.topMargin: Theme.spacing.medium
            Layout.bottomMargin: Theme.spacing.large
            severity: LogosNotice.Info
            //: Title of the notice standing in for the composer in a conversation kept from a previous session
            title: qsTr("From a previous session")
            message: qsTr("Chat started as a new installation, so you can read this conversation but not reply. Restoring conversations is being worked on.")
        }

        LogosNotice {
            objectName: "closedNotice"
            shown: root.closed && !root.historyOnly
            Layout.fillWidth: true
            Layout.leftMargin: Theme.spacing.xlarge
            Layout.rightMargin: Theme.spacing.xlarge
            Layout.topMargin: Theme.spacing.medium
            Layout.bottomMargin: Theme.spacing.large
            severity: LogosNotice.Info
            //: Title of the notice standing in for the composer in a conversation that has ended
            title: qsTr("This chat has ended")
            message: qsTr("You can read it, but nothing more can be sent.")
        }
    }
}
