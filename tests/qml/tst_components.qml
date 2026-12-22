pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtTest

import Logos.Theme
import ChatUi

// Standalone-instantiability + behaviour tests for the ChatUi components. Run
// headless with qmltestrunner, giving it src/qml on the import path (so `import
// ChatUi` resolves) and the design system's lib dir (so Logos.* resolves):
//   qmltestrunner -input tests/qml -import src/qml -import <app>/lib -platform offscreen
// Every component must instantiate with mock data and no host `logos` context —
// that is the house-rule-2 proof; a broken import or a misused Logos API surfaces
// here as a null object.
Item {
    id: testRoot
    width: 400
    height: 400

    // ── mock data ────────────────────────────────────────────────────────
    ListModel {
        id: conversationsMock
        ListElement {
            conversationId: "c1"
            displayName: "Alice"
            isGroup: false
            avatarInitials: "c1"
            avatarRamp: 0
            unreadCount: 0
            lastActivityDisplay: "12:34"
            preview: "See you tomorrow"
            description: ""
            historyOnly: false
            peerLabel: "0b2c3d4e"
        }
        ListElement {
            conversationId: "c2"
            displayName: "Team"
            isGroup: true
            avatarInitials: "c2"
            avatarRamp: 3
            unreadCount: 42
            lastActivityDisplay: "12:34"
            preview: "Alice: shipping the new theme"
            description: "Shipping the new theme"
            historyOnly: false
            peerLabel: ""
        }
    }
    // This session's conversations, then two kept from a previous session.
    ListModel {
        id: historyConversationsMock
        ListElement {
            conversationId: "c1"
            displayName: "Raya"
            isGroup: false
            avatarInitials: "c1"
            avatarRamp: 1
            unreadCount: 0
            lastActivityDisplay: "14:02"
            preview: "Here's my new address"
            description: ""
            historyOnly: false
            peerLabel: "0b2c3d4e"
        }
        ListElement {
            conversationId: "c2"
            displayName: "Saro"
            isGroup: false
            avatarInitials: "c2"
            avatarRamp: 0
            unreadCount: 0
            lastActivityDisplay: "Mon"
            preview: "Sounds good, talk soon"
            description: ""
            historyOnly: true
            peerLabel: "4be1c07a"
        }
        ListElement {
            conversationId: "c3"
            displayName: "Release crew"
            isGroup: true
            avatarInitials: "c3"
            avatarRamp: 2
            unreadCount: 0
            lastActivityDisplay: "12 Sep"
            preview: "Pax: notes are up for review"
            description: ""
            historyOnly: true
            peerLabel: ""
        }
    }
    ListModel {
        id: messagesMock
        ListElement {
            sender: "Alice"
            senderName: ""
            avatarInitials: "al"
            avatarRamp: 0
            content: "Hi there"
            timeDisplay: "12:34"
            isMe: false
            sameSenderAsPrevious: false
            showDaySeparator: true
            dayLabel: "Today"
            delivered: false
        }
    }
    ListModel {
        id: emptyMessagesMock
    }
    // Filled by the test that needs more messages than the thread shows at once.
    ListModel {
        id: longThreadMock
    }
    ListModel {
        id: emptyMembersMock
    }
    ListModel {
        id: membersMock
        ListElement {
            address: "0xabc"
            label: "Alice"
            accountName: ""
            avatarInitials: "0x"
            avatarRamp: 1
            isSelf: false
            pending: false
        }
    }

    // ── components under test ────────────────────────────────────────────
    Component {
        id: conversationsPaneC
        ConversationsPane {
            conversationModel: conversationsMock
            currentConversationId: "c1"
            running: true
        }
    }
    Component {
        id: messageThreadPaneC
        MessageThreadPane {
            messageModel: messagesMock
            currentIsGroup: false
            title: "Alice"
            conversationId: "c1"
            hasConversation: true
            running: true
            ready: true
        }
    }
    Component {
        id: longThreadPaneC
        MessageThreadPane {
            messageModel: longThreadMock
            currentIsGroup: false
            title: "Raya"
            conversationId: "c1"
            hasConversation: true
            running: true
            ready: true
        }
    }
    Component {
        id: emptyMembersPaneC
        MembersPane {
            memberModel: emptyMembersMock
            running: true
            ready: true
        }
    }
    Component {
        id: emptyThreadPaneC
        MessageThreadPane {
            messageModel: emptyMessagesMock
            currentIsGroup: false
            title: "Alice"
            conversationId: "c1"
            hasConversation: true
            running: true
            ready: true
        }
    }
    Component {
        id: membersPaneC
        MembersPane {
            memberModel: membersMock
            running: true
            ready: true
        }
    }
    Component {
        id: accountCardC
        AccountCard {
            address: "0xdeadbeef0123456789abcdef"
            label: "0xdeadbe"
            initials: "0x"
            online: true
            statusLabel: "Online"
            deliveryAdopted: false
            deliveryPreset: "logos.test"
        }
    }
    Component {
        id: avatarC
        Avatar {
            initials: "0x"
            ramp: 1
        }
    }
    Component {
        id: chatIconButtonC
        ChatIconButton {
            iconSource: Qt.resolvedUrl("../../src/qml/ChatUi/icons/copy.png")
        }
    }
    Component {
        id: chatMenuItemC
        ChatMenuItem {
            text: "Direct message"
            description: "One person, by address"
        }
    }
    Component {
        id: dayChipC
        DayChip {
            text: "Today"
        }
    }
    Component {
        id: facepileC
        Facepile {
            memberModel: membersMock
            memberCount: 5
        }
    }
    Component {
        id: panelHeaderC
        PanelHeader {
            title: "Members"
            count: 3
        }
    }
    Component {
        id: detailRowC
        DetailRow {
            key: "Conversation"
            value: "0xconversationid"
            mono: true
            copyable: true
        }
    }
    Component {
        id: threadHeaderC
        ThreadHeader {
            title: "Design Team"
            description: "A description long enough that the header has to elide it rather than wrap"
            isGroup: true
            avatarInitials: "c2"
            avatarRamp: 3
            memberModel: membersMock
            memberCount: 3
        }
    }
    Component {
        id: emptyStateC
        EmptyState {
            text: "Nothing here"
        }
    }
    Component {
        id: messageComposerC
        MessageComposer {
            placeholder: "Type a message..."
            submitEnabled: true
        }
    }
    Component {
        id: clipboardProxyC
        ClipboardProxy {}
    }
    Component {
        id: sessionLogsViewC
        SessionLogsView {
            width: 620
            height: 320
            logDir: "/data/module_data/chat_module/74fe12d2b288"
            // Two writers in one directory, which is what the tabs divide, plus
            // one run of this view's that rotated.
            runs: [
                {
                    writer: "chat_ui",
                    label: "2026-07-28 10:00:00",
                    sizeLabel: "96 KB",
                    fileCount: 1,
                    path: "/data/module_data/chat_module/74fe12d2b288/chat_ui_20260728_100000.log",
                    paths: "/data/module_data/chat_module/74fe12d2b288/chat_ui_20260728_100000.log",
                    stamp: "20260728_100000",
                    current: true
                },
                {
                    writer: "chat_module",
                    label: "2026-07-28 10:00:00",
                    sizeLabel: "1.2 MB",
                    fileCount: 2,
                    path: "/data/module_data/chat_module/74fe12d2b288/chat_module_20260728_100000.log",
                    paths: "/data/module_data/chat_module/74fe12d2b288/chat_module_20260728_100000.001.log\n/data/module_data/chat_module/74fe12d2b288/chat_module_20260728_100000.log",
                    stamp: "20260728_100000",
                    current: true
                },
                {
                    writer: "chat_module",
                    label: "2026-07-27 09:00:00",
                    sizeLabel: "300 KB",
                    fileCount: 1,
                    path: "/data/module_data/chat_module/74fe12d2b288/chat_module_20260727_090000.log",
                    paths: "/data/module_data/chat_module/74fe12d2b288/chat_module_20260727_090000.log",
                    stamp: "20260727_090000",
                    current: false
                }
            ]
            errors: [
                {
                    when: "14:32:07",
                    message: "Failed to add member: no key package for peer",
                    count: 1
                },
                {
                    when: "14:29:02",
                    message: "Delivery error: connection refused",
                    count: 3
                }
            ]
        }
    }
    // A GroupV3 group's debug data as the backend publishes it: this account
    // first, a member behind it, and one not heard from yet.
    Component {
        id: devToolsPanelC
        DevToolsPanel {
            width: 720
            height: 320
            conversationName: "Book Club"
            debugData: ({
                    epoch: 4,
                    epochFingerprint: "a2434d2747f3f5",
                    members: [
                        {
                            label: "4be1c07a",
                            signer: "1233c4d1f0e2a9b8c7d6e5f4a3b2c1d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4",
                            sync: "synced",
                            epoch: 4,
                            epochFingerprint: "a2434d2747f3f5",
                            isSelf: true
                        },
                        {
                            label: "757f1dbb",
                            signer: "52c9e1f0d2c3b4a5968778695a4b3c2d1e0f9a8b7c6d5e4f3a2b1c0d9e8f7a6b",
                            sync: "behind",
                            epoch: 3,
                            epochFingerprint: "5e81c09b2a7d44",
                            isSelf: false
                        },
                        {
                            label: "unknown_account",
                            signer: "34e8a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e",
                            sync: "unconfirmed",
                            epoch: -1,
                            epochFingerprint: "",
                            isSelf: false
                        }
                    ],
                    counts: [
                        {
                            sync: "synced",
                            count: 1
                        },
                        {
                            sync: "behind",
                            count: 1
                        },
                        {
                            sync: "unconfirmed",
                            count: 1
                        }
                    ],
                    json: "{\n    \"epoch\": 4\n}\n",
                    readAt: "12:41:07"
                })
        }
    }
    Component {
        id: newConvDialogC
        NewConversationDialog {}
    }
    Component {
        id: availabilityNoticeC
        AvailabilityNotice {}
    }
    Component {
        id: deliveryNoticeC
        DeliveryNotice {}
    }
    Component {
        id: unknownNetworkDialogC
        UnknownNetworkDialog {}
    }
    Component {
        id: newGroupDialogC
        NewGroupDialog {}
    }
    Component {
        id: memberAddInfoDialogC
        MemberAddInfoDialog {}
    }
    Component {
        id: addMemberDialogC
        AddMemberDialog {}
    }
    Component {
        id: detailsPanelC
        DetailsPanel {
            isGroup: true
            description: "Design reviews and theme work"
            conversationId: "0xconversationid"
            memberCount: 3
        }
    }
    Component {
        id: conversationDelegateC
        ConversationDelegate {
            conversationId: "c1"
            displayName: "Alice"
            isGroup: true
            avatarInitials: "c1"
            avatarRamp: 2
            unreadCount: 3
            lastActivityDisplay: "12:34"
            preview: "See you tomorrow"
            description: "Ship it"
            historyOnly: false
            peerLabel: ""
            currentConversationId: "c1"
        }
    }
    Component {
        id: messageDelegateC
        MessageDelegate {
            content: "<b>not bold</b>"
            isMe: false
            timeDisplay: "12:34"
            sender: "Alice"
            senderName: ""
            avatarInitials: "al"
            avatarRamp: 2
            groupContext: true
            sameSenderAsPrevious: false
            showDaySeparator: true
            dayLabel: "Today"
            delivered: false
        }
    }
    Component {
        id: messageSkeletonC
        MessageSkeleton {}
    }
    Component {
        id: memberDelegateC
        MemberDelegate {
            label: "Carol"
            accountName: ""
            address: "0xcarol"
            avatarInitials: "0x"
            avatarRamp: 4
            isSelf: false
            pending: true
        }
    }

    SignalSpy {
        id: submitSpy
        signalName: "submitted"
    }
    SignalSpy {
        id: nameSubmittedSpy
        signalName: "accountNameSubmitted"
    }
    SignalSpy {
        id: addressSpy
        signalName: "addressEntered"
    }
    SignalSpy {
        id: addressesSpy
        signalName: "addressesEntered"
    }
    SignalSpy {
        id: confirmedSpy
        signalName: "confirmed"
    }
    SignalSpy {
        id: groupDetailsSpy
        signalName: "groupDetailsEntered"
    }
    SignalSpy {
        id: detailsSpy
        signalName: "detailsRequested"
    }
    SignalSpy {
        id: addMemberReqSpy
        signalName: "addMemberRequested"
    }
    SignalSpy {
        id: managerRequestedSpy
        signalName: "managerRequested"
    }
    SignalSpy {
        id: rejoinRequestedSpy
        signalName: "rejoinRequested"
    }
    SignalSpy {
        id: rejoinDismissedSpy
        signalName: "rejoinDismissed"
    }
    SignalSpy {
        id: conversationSelectedSpy
        signalName: "conversationSelected"
    }
    SignalSpy {
        id: newConversationSpy
        signalName: "newConversationRequested"
    }
    SignalSpy {
        id: newGroupSpy
        signalName: "newGroupRequested"
    }
    SignalSpy {
        id: copyDetailSpy
        signalName: "copyRequested"
    }
    SignalSpy {
        id: detailsToggledSpy
        signalName: "detailsToggled"
    }
    SignalSpy {
        id: contextMenuRequestedSpy
        signalName: "contextMenuRequested"
    }
    SignalSpy {
        id: contextMenuSpy
        signalName: "contextMenuRequested"
    }
    SignalSpy {
        id: devtoolsRequestedSpy
        signalName: "devtoolsRequested"
    }
    SignalSpy {
        id: refreshRequestedSpy
        signalName: "refreshRequested"
    }
    SignalSpy {
        id: closeRequestedSpy
        signalName: "closeRequested"
    }
    SignalSpy {
        id: unknownNetworkSpy
        signalName: "unknownNetworkRequested"
    }

    TestCase {
        name: "ChatUiComponents"
        when: windowShown

        function instantiate(comp) {
            const obj = createTemporaryObject(comp, this);
            verify(obj, "component failed to instantiate standalone");
            return obj;
        }

        // Find a named field anywhere under an item, descending the visual
        // children, a Control/ScrollView contentItem, and the non-visual data, so
        // a field inside a LogosScrollView or an entry inside a menu popup is
        // still reachable.
        function findField(obj, objectName) {
            if (!obj)
                return null;
            if (obj.objectName === objectName)
                return obj;
            const pools = [obj.children, obj.contentItem ? [obj.contentItem] : [], obj.contentData || [], obj.data || []];
            for (let p = 0; p < pools.length; ++p) {
                const pool = pools[p];
                for (let i = 0; pool && i < pool.length; ++i) {
                    const found = findField(pool[i], objectName);
                    if (found)
                        return found;
                }
            }
            return null;
        }

        // Every named field under an item, for the repeated rows a list draws.
        function collectFields(obj, objectName, found) {
            if (!obj)
                return found;
            // `data` repeats `children`, so a row is reachable twice.
            if (obj.objectName === objectName && found.indexOf(obj) === -1)
                found.push(obj);
            const pools = [obj.children, obj.contentItem ? [obj.contentItem] : [], obj.contentData || [], obj.data || []];
            for (let p = 0; p < pools.length; ++p) {
                const pool = pools[p];
                for (let i = 0; pool && i < pool.length; ++i)
                    collectFields(pool[i], objectName, found);
            }
            return found;
        }

        // A row of longThreadMock.
        function threadRow(content, isMe) {
            return {
                sender: "Raya",
                senderName: "",
                avatarInitials: "ra",
                avatarRamp: 1,
                content: content,
                timeDisplay: "12:34",
                isMe: isMe,
                sameSenderAsPrevious: false,
                showDaySeparator: false,
                dayLabel: "Today",
                delivered: false
            };
        }

        function test_panesInstantiate() {
            instantiate(conversationsPaneC);
            instantiate(messageThreadPaneC);
            instantiate(membersPaneC);
            instantiate(accountCardC);
        }

        function test_leafComponentsInstantiate() {
            instantiate(avatarC);
            instantiate(detailsPanelC);
            instantiate(chatIconButtonC);
            instantiate(dayChipC);
            instantiate(facepileC);
            instantiate(panelHeaderC);
            instantiate(detailRowC);
            instantiate(threadHeaderC);
            instantiate(messageSkeletonC);
            instantiate(emptyStateC);
            instantiate(clipboardProxyC);
            instantiate(sessionLogsViewC);
            instantiate(devToolsPanelC);
        }

        // copy() writes without throwing; an empty string is a no-op.
        function test_clipboardProxyCopies() {
            const clip = instantiate(clipboardProxyC);
            clip.copy("");
            clip.copy("0xdeadbeef");
        }

        function test_dialogsInstantiate() {
            instantiate(newConvDialogC);
            instantiate(newGroupDialogC);
            instantiate(memberAddInfoDialogC);
            instantiate(deliveryNoticeC);
            instantiate(unknownNetworkDialogC);
        }

        // The outermost visible items under `item` whose right edge passes
        // `edge`, in `overlay`'s coordinates.
        function pastTheRightEdge(item, overlay, edge) {
            const out = [];
            function walk(it) {
                if (!it || !it.visible || it.width <= 0)
                    return;
                const right = it.mapToItem(overlay, 0, 0).x + it.width;
                if (right > edge + 1) {
                    out.push(String(it).replace(/\(0x.*$/, "") + " to " + Math.round(right));
                    return;
                }
                for (let i = 0; i < it.children.length; ++i)
                    walk(it.children[i]);
            }
            walk(item);
            return out;
        }

        // In a phone-wide window each dialog is a sheet inside it. The dialogs
        // centre themselves on their window's overlay, so on a phone they go by
        // its width (LogosDialog): that is what is narrowed here.
        function test_dialogsAreSheetsInAPhoneWideWindow() {
            const overlay = Overlay.overlay;
            const full = overlay.width;
            overlay.width = 360;
            try {
                const dialogs = [newConvDialogC, newGroupDialogC, unknownNetworkDialogC, memberAddInfoDialogC, addMemberDialogC];
                for (let i = 0; i < dialogs.length; ++i) {
                    const dialog = instantiate(dialogs[i]);
                    dialog.open();
                    tryVerify(() => dialog.opened, 2000, "the dialog open");
                    verify(dialog.sheet, "a sheet");
                    const left = dialog.background.mapToItem(overlay, 0, 0).x;
                    verify(left >= 0 && left + dialog.background.width <= 360.5, `inside the window: ${left} + ${dialog.background.width}`);
                    compare(pastTheRightEdge(dialog.background.parent, overlay, 360), []);
                    dialog.close();
                    tryVerify(() => !dialog.visible, 2000, "the dialog closed");
                }
            } finally {
                overlay.width = full;
            }
        }

        // A direct conversation's details name the peer once their address is
        // known, and carry the conversation id either way.
        function test_detailsPanelAddressRow() {
            const panel = createTemporaryObject(detailsPanelC, testRoot);
            verify(panel, "the details panel must instantiate");
            const addressRow = findField(panel, "peerAddressRow");
            const idRow = findField(panel, "conversationIdRow");
            verify(addressRow && idRow, "both rows must be reachable");
            verify(idRow.visible, "the conversation id shows for a group");
            verify(!addressRow.visible, "a group has no single peer to name");

            panel.isGroup = false;
            verify(!addressRow.visible, "no address row while the peer is unknown");
            panel.peerAddress = "0xpeer";
            verify(addressRow.visible, "the address row appears once known");
        }

        // Details is offered for every conversation, a direct one included, and
        // requests the panel. Parented into the shown root and sized so
        // effective visibility is meaningful.
        function test_threadPaneDetailsButton() {
            const pane = createTemporaryObject(messageThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            pane.width = 400;
            pane.height = 300;
            const details = findField(pane, "detailsButton");
            verify(details, "the details button must be reachable");
            verify(details.visible, "Details shows for a direct conversation");

            pane.currentIsGroup = true;
            verify(details.visible, "Details shows for a group too");

            detailsSpy.target = pane;
            detailsSpy.clear();
            details.clicked();
            compare(detailsSpy.count, 1, "clicking Details asks for the details");
        }

        // A conversation whose messages have not arrived yet shows neither the
        // rows left behind by the previous one nor a premature empty state; the
        // skeleton waits out the grace interval, and the row count keeps
        // reporting the model.
        function test_threadPaneGatesUnloadedConversation() {
            const pane = createTemporaryObject(messageThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            pane.width = 400;
            pane.height = 300;
            const list = findField(pane, "threadList");
            const skeleton = findField(pane, "threadSkeleton");
            const empty = findField(pane, "threadEmptyState");
            verify(list && skeleton && empty, "the thread parts must be reachable");
            verify(list.visible, "a loaded thread shows its rows");
            verify(!skeleton.visible, "a loaded thread shows no skeleton");

            pane.conversationId = "c2";
            pane.ready = false;
            verify(!pane.threadReady, "a conversation still loading is not ready");
            verify(!list.visible, "rows of the previous conversation stay hidden");
            verify(!empty.visible, "no empty state while the thread is loading");
            verify(!skeleton.visible, "no skeleton within the grace interval");
            compare(pane.messageCount, 1, "the row count still reports the model");
            tryCompare(skeleton, "visible", true, 3000, "a longer wait shows the skeleton");

            pane.ready = true;
            verify(list.visible, "the thread shows once its messages are loaded");
            verify(!skeleton.visible, "the skeleton goes with the wait");

            // A refetch under the same conversation is a wait like any other.
            pane.ready = false;
            verify(!skeleton.visible, "a reload gets the grace interval too");
            tryCompare(skeleton, "visible", true, 3000, "and the skeleton after it");
        }

        // An actually empty thread says so, but only after the model has had a
        // moment to fill: the messages arrive on their own replica, a beat after
        // the conversation counts as loaded.
        function test_threadPaneEmptyStateSettles() {
            const pane = createTemporaryObject(emptyThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            pane.width = 400;
            pane.height = 300;
            const empty = findField(pane, "threadEmptyState");
            verify(empty, "the empty state must be reachable");

            pane.conversationId = "c2";
            verify(!empty.visible, "an empty model right after a switch says nothing");
            tryCompare(empty, "visible", true, 3000, "a thread that stays empty says so");
        }

        // A roster that has just loaded does not claim to be empty until the
        // model has had a moment to fill, for the same reason the thread waits.
        function test_membersPaneEmptyStateSettles() {
            const pane = createTemporaryObject(emptyMembersPaneC, testRoot);
            verify(pane, "the members pane must instantiate");
            pane.width = 220;
            pane.height = 300;
            const empty = findField(pane, "memberEmptyState");
            verify(empty, "the empty state must be reachable");

            pane.ready = false;
            pane.ready = true;
            verify(!empty.visible, "an empty model right after a switch says nothing");
            tryCompare(empty, "visible", true, 3000, "a roster that stays empty says so");
        }

        // The roster is gated the same way: a switch never shows the previous
        // conversation's members, nor claims the new one has none.
        function test_membersPaneGatesUnloadedRoster() {
            const pane = createTemporaryObject(membersPaneC, testRoot);
            verify(pane, "the members pane must instantiate");
            pane.width = 220;
            pane.height = 300;
            const list = findField(pane, "memberList");
            const empty = findField(pane, "memberEmptyState");
            verify(list && empty, "the roster parts must be reachable");
            verify(list.visible, "a loaded roster shows its rows");

            pane.ready = false;
            verify(!list.visible, "rows of the previous conversation stay hidden");
            verify(!empty.visible, "no empty state while the roster is loading");
        }

        // Selecting a row carries the row's own data, which is what lets a view
        // render the selection before the backend has switched to it.
        function test_conversationsPaneSelectionCarriesTheRow() {
            const pane = createTemporaryObject(conversationsPaneC, testRoot);
            verify(pane, "the sidebar must instantiate");
            pane.width = 260;
            pane.height = 400;

            conversationSelectedSpy.target = pane;
            conversationSelectedSpy.clear();

            const list = findField(pane, "conversationList");
            verify(list, "the conversation list must be reachable");
            tryVerify(() => list.itemAtIndex(1) !== null, 2000, "the second row must be realised");
            list.itemAtIndex(1).clicked();

            compare(conversationSelectedSpy.count, 1, "clicking a row selects it once");
            const conversation = conversationSelectedSpy.signalArguments[0][0];
            compare(conversation.conversationId, "c2", "the conversation id");
            compare(conversation.displayName, "Team", "its display name");
            compare(conversation.isGroup, true, "whether it is a group");
            compare(conversation.description, "Shipping the new theme", "its description");
            compare(conversation.avatarInitials, "c2", "and the avatar identity the header needs");
            compare(conversation.avatarRamp, 3, "with its colour");
            compare(conversation.historyOnly, false, "and whether it takes replies");
            compare(conversation.peerLabel, "", "and, for a group, no peer");

            list.itemAtIndex(0).clicked();
            compare(conversationSelectedSpy.signalArguments[1][0].peerLabel, "0b2c3d4e", "a direct conversation carries its peer");
        }

        // The conversations kept from a previous session sit under one heading,
        // and this session's under none.
        function test_conversationsPaneHeadsPreviousSessions() {
            const pane = createTemporaryObject(conversationsPaneC, testRoot, {
                conversationModel: historyConversationsMock
            });
            verify(pane, "the sidebar must instantiate");
            pane.width = 260;
            pane.height = 400;

            const list = findField(pane, "conversationList");
            verify(list, "the conversation list must be reachable");
            tryVerify(() => list.itemAtIndex(2) !== null, 2000, "every row must be realised");
            const headings = collectFields(list, "previousSessionsHeading", []).filter(h => h.visible);
            compare(headings.length, 1, "one heading for both kept rows");
            const top = headings[0].mapToItem(list.contentItem, 0, 0).y;
            verify(top > list.itemAtIndex(0).y, "below this session's row");
            verify(top < list.itemAtIndex(1).y, "above the kept ones");
        }

        // A closed composer names why it is closed, so a connected app with
        // nothing selected does not claim to be offline.
        function test_threadPaneDisabledPlaceholder() {
            const pane = createTemporaryObject(messageThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            const composer = findField(pane, "composer");
            verify(composer, "the composer must be reachable");

            pane.hasConversation = false;
            compare(composer.disabledPlaceholder, "Select a conversation to start chatting", "running with nothing selected");

            pane.running = false;
            compare(composer.disabledPlaceholder, "Chat not connected", "not running");
        }

        // A conversation kept from a previous session reads back but takes no
        // reply: a notice stands where the composer was.
        function test_threadPaneHistoryOnly() {
            const pane = createTemporaryObject(messageThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            pane.width = 400;
            pane.height = 300;
            const composer = findField(pane, "composer");
            const notice = findField(pane, "historyNotice");
            verify(composer && notice, "the composer and the notice must be reachable");
            verify(composer.visible, "a live conversation has its composer");
            verify(!notice.visible, "and no notice");

            pane.historyOnly = true;
            verify(!composer.visible, "a kept conversation has no composer");
            verify(notice.visible, "the notice says why");
            verify(findField(pane, "threadList").visible, "its messages still show");
        }

        // Out of sync with a conversation, a bar pinned over the messages
        // offers the rejoin; once back in, a note stays there.
        function test_threadPaneRejoin() {
            const pane = createTemporaryObject(messageThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            pane.width = 400;
            pane.height = 300;
            const composer = findField(pane, "composer");
            const bar = findField(pane, "rejoinBar");
            const button = findField(pane, "rejoinButton");
            verify(composer && bar && button, "the composer, the bar and its button must be reachable");
            verify(!bar.visible, "a group in step shows no bar");

            pane.currentIsGroup = true;
            pane.needsRepair = true;
            verify(composer.visible, "out of sync, the composer stays");
            verify(bar.visible, "and the bar is pinned over the messages");
            const list = findField(pane, "threadList");
            compare(bar.y, list.y + Theme.spacing.small, "at their top");
            verify(list.footerItem.height >= bar.y + bar.height, "and the oldest message scrolls clear of it");
            compare(findField(pane, "rejoinTitle").text, "You're out of sync with this group");
            rejoinRequestedSpy.target = pane;
            rejoinRequestedSpy.clear();
            button.clicked();
            compare(rejoinRequestedSpy.count, 1, "the button asks to rejoin");
            compare(button.labelItem.color, Theme.palette.backgroundBlack, "dark text on the accent");

            pane.repairing = true;
            verify(!button.enabled, "nothing more to ask while it is under way");
            compare(button.text, "Waiting…");
            compare(findField(pane, "rejoinTitle").text, "Asked a member to bring you back in");
            verify(findField(pane, "rejoinSpinner").visible, "a spinner shows it is under way");
            pane.repairing = false;

            pane.needsRepair = false;
            pane.rejoined = true;
            verify(bar.visible, "back in, a note stays over the messages");
            compare(findField(pane, "rejoinDot").color, Theme.palette.success, "marked as good news");
            verify(!button.visible, "and nothing to rejoin");
            rejoinDismissedSpy.target = pane;
            rejoinDismissedSpy.clear();
            findField(pane, "rejoinDismissButton").clicked();
            compare(rejoinDismissedSpy.count, 1, "the note can be dismissed");

            pane.rejoined = false;
            verify(!bar.visible, "a group in step again shows no bar");

            pane.currentIsGroup = false;
            pane.needsRepair = true;
            compare(findField(pane, "rejoinTitle").text, "You're out of sync with this chat");
            compare(button.text, "Rejoin chat", "a direct chat is named as a chat");
        }

        // An ended conversation reads back, with a notice in place of the composer.
        function test_threadPaneClosed() {
            const pane = createTemporaryObject(messageThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            pane.width = 400;
            pane.height = 300;
            const composer = findField(pane, "composer");
            const notice = findField(pane, "closedNotice");
            verify(composer && notice, "the composer and the notice must be reachable");
            verify(!notice.visible, "an open conversation has no notice");
            pane.closed = true;
            verify(!composer.visible, "an ended one has no composer");
            verify(!composer.submitEnabled, "nor can a hidden one send");
            verify(notice.visible, "and the notice says why");
        }

        // Syncing is noted beside the name only once it has lasted a while.
        function test_threadHeaderSyncing() {
            const header = createTemporaryObject(threadHeaderC, testRoot);
            verify(header, "the header must instantiate");
            const chip = findField(header, "syncingChip");
            verify(chip, "the chip must be reachable");
            verify(!chip.visible, "a group in step has no chip");
            header.syncing = true;
            verify(!chip.visible, "a short sync shows nothing");
            tryVerify(() => chip.visible, 5000, "a lasting one shows the chip");
            header.syncing = false;
            verify(!chip.visible, "synced, the chip goes");
        }

        // A sent message comes into view from wherever the thread had been
        // scrolled to.
        function test_threadPaneShowsAnOwnSend() {
            longThreadMock.clear();
            for (let i = 0; i < 40; ++i)
                longThreadMock.append(threadRow("message " + i, false));
            const pane = createTemporaryObject(longThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            pane.width = 400;
            pane.height = 300;
            const list = findField(pane, "threadList");
            const composer = findField(pane, "composer");
            const send = findField(pane, "sendButton");
            verify(list && composer && send, "the thread parts must be reachable");
            waitForItemPolished(list);
            verify(list.atYEnd, "the thread opens at its newest message");
            list.positionViewAtIndex(30, ListView.Center);
            verify(!list.atYEnd, "the user scrolls back into history");

            composer.text = "on its way";
            send.clicked();
            longThreadMock.insert(0, threadRow("on its way", true));
            tryVerify(() => list.atYEnd, 1000, "the sent message is in view");
        }

        // The newest message stays in view when the thread gets shorter, as it
        // does a line at a time while the composer grows.
        function test_threadPaneKeepsTheNewestInViewWhenShorter() {
            longThreadMock.clear();
            for (let i = 0; i < 40; ++i)
                longThreadMock.append(threadRow("message " + i, false));
            const pane = createTemporaryObject(longThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            pane.width = 400;
            pane.height = 300;
            const list = findField(pane, "threadList");
            verify(list, "the thread list must be reachable");
            waitForItemPolished(list);
            verify(list.atYEnd, "the thread opens at its newest message");

            for (const step of [10, 17, 15]) {
                pane.height -= step;
                waitForItemPolished(list);
                verify(list.atYEnd, `the newest message is in view at height ${pane.height}`);
            }
        }

        // Dragging the scroll bar moves the thread, through rows of uneven
        // height, whose estimate changes as the drag reaches them.
        function test_threadScrollBarDragsTheThread() {
            failOnWarning(/Binding loop/);
            longThreadMock.clear();
            for (let i = 0; i < 40; ++i)
                longThreadMock.append(threadRow(i % 3 === 0 ? "a message long enough to wrap over more than one line of the bubble, message " + i : "message " + i, i % 2 === 0));
            const pane = createTemporaryObject(longThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            pane.width = 400;
            pane.height = 300;
            const list = findField(pane, "threadList");
            const bar = findField(pane, "threadScrollBar");
            verify(list && bar, "the thread list and its scroll bar must be reachable");
            waitForItemPolished(list);

            const handleY = (bar.position + bar.size / 2) * bar.height;
            mousePress(bar, bar.width / 2, handleY);
            for (let i = 1; i <= 10; ++i)
                mouseMove(bar, bar.width / 2, handleY - i * 15);
            mouseRelease(bar, bar.width / 2, handleY - 150);
            verify(!list.atYEnd, "the drag moved the thread back into history");
            tryCompare(bar, "position", list.visibleArea.yPosition, 1000, "the bar sits where the thread is");
        }

        // A refused message comes back to the composer, and a composer the user
        // has already typed into is left alone.
        function test_threadPaneRestoresFailedSend() {
            const pane = createTemporaryObject(messageThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            const composer = findField(pane, "composer");
            verify(composer, "the composer must be reachable");

            pane.restoreFailedSend("c1", "lost message");
            compare(composer.text, "lost message", "the refused text comes back");

            composer.text = "already typing";
            pane.restoreFailedSend("c1", "lost message");
            compare(composer.text, "already typing", "a composer in use is left alone");

            composer.text = "";
            pane.restoreFailedSend("other", "not mine");
            compare(composer.text, "", "a refusal from another conversation stays out");
        }

        // One identity, one colour: the ramp a model hands out has to land
        // inside the table the avatar draws from.
        function test_avatarRampsCoverEveryIndex() {
            compare(ChatTheme.avatarRamps.length, 5, "the ramp table matches Identity::kAvatarRampCount");
            const avatar = createTemporaryObject(avatarC, testRoot);
            verify(avatar, "the avatar must instantiate");
            for (let ramp = 0; ramp < ChatTheme.avatarRamps.length; ++ramp) {
                avatar.ramp = ramp;
                verify(avatar.gradient, "ramp %1 must resolve to a gradient".arg(ramp));
            }
        }

        // A pile can only show so many faces, so the rest become a count
        // rather than an ever-narrower row of tiles.
        function test_facepileCountsWhoDoesNotFit() {
            const pile = createTemporaryObject(facepileC, testRoot);
            verify(pile, "the facepile must instantiate");
            compare(pile.overflow, 2, "two of the five members are over the limit");

            pile.memberCount = 3;
            compare(pile.overflow, 0, "a roster that fits leaves no remainder");
        }

        // The heading counts what the card holds, and says nothing where there
        // is nothing to count.
        function test_panelHeaderCount() {
            const header = createTemporaryObject(panelHeaderC, testRoot);
            verify(header, "the panel header must instantiate");
            const pill = findField(header, "panelCount");
            verify(pill, "the count pill must be reachable");
            verify(pill.visible, "a card with rows says how many");

            header.count = -1;
            verify(!pill.visible, "a card with nothing to count says nothing");
        }

        // A detail row's copy carries the value beside it, not the row's key.
        function test_detailRowCopiesItsValue() {
            const row = createTemporaryObject(detailRowC, testRoot);
            verify(row, "the detail row must instantiate");
            const btn = findField(row, "copyDetailButton");
            verify(btn, "the copy button must be reachable");
            verify(btn.visible, "a copyable row offers it");

            copyDetailSpy.target = row;
            copyDetailSpy.clear();
            btn.clicked();
            compare(copyDetailSpy.count, 1, "the button requests the copy");
            compare(copyDetailSpy.signalArguments[0][0], "0xconversationid", "with the row's value");

            row.copyable = false;
            verify(!btn.visible, "a row with nothing to take offers no copy");
        }

        // The header keeps a long description to one line, whatever its length,
        // so the thread below it never loses room.
        function test_threadHeaderClampsItsDescription() {
            const header = createTemporaryObject(threadHeaderC, testRoot);
            verify(header, "the thread header must instantiate");
            header.width = 400;
            const description = findField(header, "threadDescription");
            verify(description, "the description must be reachable");
            tryVerify(() => description.truncated, 2000, "a long description elides");
            compare(header.implicitHeight, 76, "and the header stays its own height");
            header.description = "Written over\ntwo lines";
            verify(waitForPolish(description), "the description lays out again");
            compare(description.lineCount, 1, "a line break does not start a second line");
            verify(description.truncated, "the rest elides");

            detailsToggledSpy.target = header;
            detailsToggledSpy.clear();
            findField(header, "detailsButton").clicked();
            compare(detailsToggledSpy.count, 1, "the toggle asks for the details");
        }

        // A group is a place, not a person, so it carries a glyph and the
        // squarer tile rather than someone's initials.
        function test_avatarMarksAGroup() {
            const avatar = createTemporaryObject(avatarC, testRoot);
            verify(avatar, "the avatar must instantiate");
            compare(avatar.radius, avatar.size / 2, "a person is round");

            avatar.isGroup = true;
            compare(avatar.radius, Math.round(avatar.size * 0.34), "a group is squared off");
        }

        // The address is what a peer needs, so the card shows it in full and
        // confirms the copy where the value is.
        function test_accountCardCopiesTheAddress() {
            const card = instantiate(accountCardC);
            const btn = findField(card, "copyMyAddressButton");
            verify(btn, "the copy button must be reachable");

            const address = findField(card, "myAddressText");
            verify(address, "the address must be reachable");
            compare(address.text, card.address, "the field carries the address");

            btn.clicked();
            verify(card.copiedFlashing, "the copy is confirmed");
            compare(address.text, "Copied to clipboard", "and the confirmation lands on the value");
        }

        // A name the account set heads the card, its short address after it.
        function test_accountCardShowsTheName() {
            const card = createTemporaryObject(accountCardC, testRoot);
            verify(card, "the card must instantiate");
            const name = findField(card, "myNameText");
            const label = findField(card, "myLabelText");
            verify(name && label, "the identity must be reachable");
            verify(!name.visible && label.visible, "an account that set no name is its short address");
            card.accountName = "Saro";
            verify(name.visible && label.visible, "a named account shows both");
            compare(name.text, "Saro");
            compare(label.color, Theme.palette.textTertiary, "and the short address steps back");
        }

        // An unnamed account is offered a name where the name would be, and the
        // short address leads the row while it is typed.
        function test_accountCardOffersToAddAName() {
            const card = createTemporaryObject(accountCardC, testRoot);
            verify(card, "the card must instantiate");
            const add = findField(card, "addNameLink");
            const edit = findField(card, "editNameButton");
            const field = findField(card, "nameField");
            const label = findField(card, "myLabelText");
            verify(add && edit && field && label, "the name controls must be reachable");
            verify(add.visible && !edit.visible, "an unnamed account is offered a name, not a change");
            verify(!field.visible, "and no editor until asked");

            add.activated("");
            verify(card.editingName, "the link opens the editor");
            // The field hands its focus on to the input inside it.
            tryVerify(() => field.visible && field.textInput.activeFocus, 2000, "with the field focused");
            compare(field.text, "", "and empty");
            verify(!add.visible, "the link gives way to the editor");
            compare(label.color, Theme.palette.text, "and the short address leads the row");
        }

        // A change opens on the current name, saves only a different one,
        // trimmed, and holds still while it is published.
        function test_accountCardChangesTheName() {
            const card = createTemporaryObject(accountCardC, testRoot, {
                accountName: "Saro"
            });
            verify(card, "the card must instantiate");
            nameSubmittedSpy.target = card;
            nameSubmittedSpy.clear();
            const edit = findField(card, "editNameButton");
            const field = findField(card, "nameField");
            const save = findField(card, "saveNameButton");
            const cancel = findField(card, "cancelNameButton");
            verify(edit && field && save && cancel, "the editor must be reachable");
            verify(edit.visible, "a named account is offered a change");

            edit.clicked();
            tryVerify(() => field.visible, 2000, "the button opens the editor");
            compare(field.text, "Saro", "on the current name");
            verify(!save.enabled, "which there is nothing to save");
            field.text = "   ";
            verify(!save.enabled, "nor in blanks");

            field.text = " Raya ";
            verify(save.enabled, "a different name can be saved");
            save.clicked();
            compare(nameSubmittedSpy.count, 1);
            compare(nameSubmittedSpy.signalArguments[0][0], "Raya", "trimmed");

            card.accountNameSaving = true;
            compare(save.text, "Saving...");
            verify(!save.enabled && !cancel.enabled && field.readOnly, "the editor holds still while saving");
            verify(card.editingName, "and stays open until the view closes it");
        }

        // Escape cancels as the button does, so not while a name is saving.
        function test_accountCardCancelsWithEscape() {
            const card = createTemporaryObject(accountCardC, testRoot, {
                accountName: "Saro"
            });
            verify(card, "the card must instantiate");
            const field = findField(card, "nameField");
            card.editingName = true;
            tryVerify(() => field.textInput.activeFocus, 2000, "the editor takes the focus");
            card.accountNameSaving = true;
            keyClick(Qt.Key_Escape);
            verify(card.editingName, "Escape waits for the save");
            card.accountNameSaving = false;
            keyClick(Qt.Key_Escape);
            verify(!card.editingName, "and then closes it");
            tryVerify(() => !field.visible, 2000);
        }

        // A refused name says why where the hint was, in the warning colour,
        // until the editor is given up on.
        function test_accountCardShowsWhyANameWasRefused() {
            const card = createTemporaryObject(accountCardC, testRoot);
            verify(card, "the card must instantiate");
            card.editingName = true;
            const hint = findField(card, "nameHint");
            const field = findField(card, "nameField");
            const save = findField(card, "saveNameButton");
            const cancel = findField(card, "cancelNameButton");
            verify(hint && field && save && cancel, "the editor must be reachable");
            compare(hint.text, "Anyone with your address can see this name.");

            // As the backend does: saving, then the refusal once it ends.
            field.text = "x".repeat(66);
            save.clicked();
            card.accountNameSaving = true;
            card.accountNameSaving = false;
            card.accountNameProblem = "a display name is limited to 64 bytes of UTF-8, and this one is 66";
            compare(hint.text, card.accountNameProblem);
            compare(hint.color, Theme.palette.warning);

            cancel.clicked();
            card.editingName = true;
            compare(hint.text, "Anyone with your address can see this name.", "the next opening starts over");
            compare(hint.color, Theme.palette.textTertiary);
            field.text = "Raya";
            save.clicked();
            compare(hint.text, "Anyone with your address can see this name.", "nor on the next Save, before the backend clears the old reason");
        }

        // Before init there is no address to show, and a card showing an empty
        // field would read as a failure rather than a wait.
        function test_accountCardHidesAnUnknownAddress() {
            const card = createTemporaryObject(accountCardC, testRoot);
            verify(card, "the card must instantiate");
            const label = findField(card, "myLabelText");
            const address = findField(card, "myAddressText");
            verify(label && address, "the identity and the address must be reachable");
            verify(label.visible && address.visible, "a known account shows both");

            card.address = "";
            card.label = "";
            verify(!label.visible, "an unknown identity leaves no empty line");
            tryVerify(() => !address.visible, 2000, "and no empty address field");
        }

        // Once online the card names Chat's own network after the status, and
        // for a node Chat did not start says the network is unknown instead.
        function test_accountCardNamesTheNetwork() {
            const card = createTemporaryObject(accountCardC, testRoot);
            verify(card, "the card must instantiate");
            const name = findField(card, "deliveryNetworkName");
            const link = findField(card, "deliveryNetworkLink");
            verify(name && link, "the network must be reachable");
            verify(name.visible && !link.visible, "an online card names its network");
            compare(name.text, "logos.test", "Chat's own node is on Chat's network");

            card.deliveryAdopted = true;
            verify(!name.visible && link.visible, "another module's node is not named");
            compare(link.text, "network unknown", "its network is unknown");

            unknownNetworkSpy.target = card;
            unknownNetworkSpy.clear();
            link.activate();
            compare(unknownNetworkSpy.count, 1, "the link opens what that means");

            card.online = false;
            verify(!name.visible && !link.visible, "before online there is no network to name");
        }

        // Hovering Chat's own network says what it means.
        function test_accountCardExplainsChatsNetwork() {
            const card = createTemporaryObject(accountCardC, testRoot);
            const name = findField(card, "deliveryNetworkName");
            const hint = findField(card, "deliveryNetworkHint");
            verify(name && hint, "the network and its hint must be reachable");
            tryVerify(() => name.width > 0, 1000, "the card lays out");
            verify(!hint.opened, "the hint waits for the pointer");

            mouseMove(name);
            tryVerify(() => hint.opened, 2000, "hovering the network shows the hint");
            verify(hint.text.indexOf("logos.test") !== -1, "the hint names Chat's network");
        }

        // The link is a click target, so the card's blank space beside it must
        // not be one.
        function test_accountCardNetworkIsOnlyItsText() {
            const card = createTemporaryObject(accountCardC, testRoot, {
                width: 320,
                deliveryAdopted: true
            });
            const link = findField(card, "deliveryNetworkLink");
            tryVerify(() => link.width > 0, 1000, "the card lays out");
            verify(link.width <= link.implicitWidth + 0.5, "the link spans its text, not the row: " + link.width + " > " + link.implicitWidth);
        }

        // The roster line counts who is in and names invitations that have not
        // landed yet, since an invited member is not one until they join.
        function test_detailsPanelMemberSummary() {
            const panel = instantiate(detailsPanelC);
            panel.memberCount = 1;
            panel.pendingMemberCount = 0;
            compare(panel.memberSummary, "1 joined", "a single member");
            panel.memberCount = 3;
            compare(panel.memberSummary, "3 joined", "several members");
            panel.pendingMemberCount = 1;
            compare(panel.memberSummary, "3 joined, 1 invited", "an outstanding invitation");
            panel.pendingMemberCount = 2;
            compare(panel.memberSummary, "3 joined, 2 invited", "several outstanding invitations");
        }

        // A kept group's details name the session it is from, and count no
        // roster, since it keeps none.
        function test_detailsPanelHistoryOnly() {
            const panel = createTemporaryObject(detailsPanelC, testRoot);
            verify(panel, "the details panel must instantiate");
            const session = findField(panel, "sessionRow");
            const members = findField(panel, "membersRow");
            verify(session && members, "both rows must be reachable");
            verify(!session.visible, "a live group names no session");
            verify(members.visible, "and counts its members");

            panel.historyOnly = true;
            verify(session.visible, "a kept group names its session");
            verify(!members.visible, "and counts no members");
        }

        // A conversation's type is the protocol it runs once known.
        function test_detailsPanelProtocol() {
            const panel = createTemporaryObject(detailsPanelC, testRoot);
            verify(panel, "the details panel must instantiate");
            const type = findField(panel, "typeRow");
            verify(type, "the type row must be reachable");
            compare(type.value, "Group", "a group of unknown protocol");

            panel.protocol = "GroupV3";
            compare(type.value, "GroupV3", "the protocol names the type");
        }

        // The header's New menu offers both kinds of conversation, and picking
        // one requests it.
        function test_conversationsPaneNewMenu() {
            const pane = createTemporaryObject(conversationsPaneC, testRoot);
            verify(pane, "the sidebar must instantiate");
            pane.width = 260;
            pane.height = 400;

            const button = findField(pane, "newMenuButton");
            verify(button, "the New button must be reachable");
            const menu = findField(pane, "newMenu");
            verify(menu && !menu.opened, "the menu starts closed");
            button.clicked();
            tryVerify(() => menu.opened, 2000, "clicking New opens the menu");
            menu.close();

            const dm = findField(pane, "newDmMenuItem");
            const group = findField(pane, "newGroupMenuItem");
            verify(dm && group, "both menu entries must be reachable");

            newConversationSpy.target = pane;
            newConversationSpy.clear();
            newGroupSpy.target = pane;
            newGroupSpy.clear();

            dm.triggered();
            compare(newConversationSpy.count, 1, "the DM entry requests a direct message");
            group.triggered();
            compare(newGroupSpy.count, 1, "the group entry requests a group");
        }

        // A roster row offers a copy button, hidden until the row is hovered so a
        // resting roster stays clean; using it flashes the same confirmation a
        // row click does.
        // The roster rests clean: a row is nothing but identity, and its actions
        // come from a right-click that carries the address they act on.
        function test_memberDelegateOffersItsActions() {
            const pane = createTemporaryObject(membersPaneC, testRoot);
            verify(pane, "the members pane must instantiate");
            pane.width = 280;
            pane.height = 300;
            const menu = findField(pane, "memberMenu");
            const copy = findField(pane, "copyMemberAddressMenuItem");
            verify(menu && copy, "the roster menu and its copy entry must be reachable");

            const list = findField(pane, "memberList");
            tryVerify(() => list.itemAtIndex(0) !== null, 2000, "the first row must be realised");
            const row = list.itemAtIndex(0);
            contextMenuRequestedSpy.target = row;
            contextMenuRequestedSpy.clear();
            row.contextMenuRequested(row.address);
            compare(contextMenuRequestedSpy.count, 1, "a row asks for its actions");
            compare(contextMenuRequestedSpy.signalArguments[0][0], "0xabc", "carrying its own address");

            menu.row = row;
            copy.triggered();
            verify(row.copiedFlashing, "the copy confirms on the row it came from");
        }

        // A right-click asks for the message actions, offering the selection
        // when the user made one and the whole message otherwise.
        function test_messageDelegateContextMenu() {
            const bubble = createTemporaryObject(messageDelegateC, testRoot);
            verify(bubble, "the bubble must instantiate");
            bubble.width = 300;
            const body = findField(bubble, "messageText");
            const box = findField(bubble, "bubble");
            verify(body && box, "the message text and its background must be reachable");

            compare(bubble.copyText, "<b>not bold</b>", "a message with no selection copies whole");
            body.select(0, 3);
            compare(bubble.copyText, "<b>", "a selection copies just that");
            body.deselect();

            contextMenuSpy.target = bubble;
            contextMenuSpy.clear();
            mouseClick(box, box.width / 2, box.height / 2, Qt.RightButton);
            compare(contextMenuSpy.count, 1, "a right-click asks for the menu");
            compare(contextMenuSpy.signalArguments[0][0], "<b>not bold</b>", "carrying what to copy");
        }

        // A row's right-click hands the thread's shared menu that row's text.
        function test_threadPaneMessageMenu() {
            const pane = createTemporaryObject(messageThreadPaneC, testRoot);
            verify(pane, "the thread pane must instantiate");
            pane.width = 400;
            pane.height = 300;
            const entry = findField(pane, "copyMessageMenuItem");
            const menu = findField(pane, "messageMenu");
            const list = findField(pane, "threadList");
            verify(entry && menu && list, "the menu, its copy entry and the thread must be reachable");
            compare(menu.copyText, "", "nothing to copy before a row asks");

            tryVerify(() => list.itemAtIndex(0) !== null, 2000, "the message row must be realised");
            list.itemAtIndex(0).contextMenuRequested("Hi there");
            compare(menu.copyText, "Hi there", "the row hands the menu its text");
            entry.triggered();
        }

        // A conversation nobody has written in yet says so, rather than leaving
        // the row's second line blank.
        function test_conversationDelegatePreviewPlaceholder() {
            const del = instantiate(conversationDelegateC);
            const preview = findField(del, "previewLabel");
            verify(preview, "the preview line must be reachable");
            compare(preview.text, "See you tomorrow", "a conversation with messages previews the last one");

            del.preview = "";
            compare(preview.text, "No messages yet", "an untouched conversation says so");
        }

        function test_delegatesInstantiate() {
            instantiate(conversationDelegateC);
            instantiate(messageDelegateC);
            instantiate(memberDelegateC);
        }

        // The sender label shows on the first message of a run in a group, is
        // suppressed on continuations, and never shows on own messages.
        function test_messageDelegateGrouping() {
            const bubble = instantiate(messageDelegateC);
            verify(bubble.showSender, "first message of a run in a group shows the sender");
            bubble.sameSenderAsPrevious = true;
            verify(!bubble.showSender, "a continuation hides the sender label");
            bubble.sameSenderAsPrevious = false;
            bubble.isMe = true;
            verify(!bubble.showSender, "own messages never show a sender label");
        }

        // The body is read-only selectable text, and a selection yields the raw
        // string, so markup in a message stays literal.
        function test_messageDelegateTextSelectable() {
            const bubble = instantiate(messageDelegateC);
            const body = findField(bubble, "messageText");
            verify(body, "the message text must be reachable");
            verify(body.readOnly, "the body must not be editable");
            verify(body.selectByMouse, "the body must be selectable with the mouse");

            body.selectAll();
            compare(body.selectedText, "<b>not bold</b>", "the selection is the literal plain text");
        }

        // The bubble hugs a short message and caps a long one at 70% of the row.
        // Guards the sizing formula, which reads the body's implicit size.
        function test_messageDelegateSizing() {
            const shortBubble = createTemporaryObject(messageDelegateC, testRoot);
            const longBubble = createTemporaryObject(messageDelegateC, testRoot);
            verify(shortBubble && longBubble, "both bubbles must instantiate");
            shortBubble.width = 400;
            shortBubble.content = "Hi";
            longBubble.width = 400;
            longBubble.content = "A message long enough to need wrapping. ".repeat(10);

            const shortBox = findField(shortBubble, "bubble");
            const longBox = findField(longBubble, "bubble");
            verify(shortBox && longBox, "both bubble backgrounds must be reachable");
            verify(shortBox.width > 0, "a short bubble must still have a width");
            verify(shortBox.width < longBox.width, "a short message makes a narrower bubble");
            compare(longBox.width, 280, "a long message caps at 70% of the row");
            verify(longBox.height > shortBox.height, "wrapped content makes a taller bubble");
        }

        // Only this account's messages in a thread that reports deliveries carry
        // ticks: one once sent, two once another member has received the
        // message, with the bubble wide enough for them.
        function test_messageDelegateTicks() {
            const bubble = createTemporaryObject(messageDelegateC, testRoot);
            verify(bubble, "the delegate must instantiate");
            bubble.width = 400;
            bubble.content = "Hi";
            const ticks = findField(bubble, "deliveryTicks");
            const second = findField(bubble, "secondTick");
            const tip = findField(bubble, "deliveredTip");
            verify(ticks && second && tip, "the ticks must be reachable");
            verify(!ticks.visible, "a received message carries no ticks");

            bubble.isMe = true;
            verify(!ticks.visible, "nor a sent one where the thread reports no deliveries");
            const plainWidth = findField(bubble, "bubble").width;

            bubble.tracksDelivery = true;
            verify(ticks.visible, "a sent message in a GroupV3 thread is ticked");
            verify(!second.visible, "once, while no other member has received it");
            verify(findField(bubble, "bubble").width > plainWidth, "the bubble makes room for the ticks");

            bubble.delivered = true;
            verify(second.visible, "twice once another member has received it");
            compare(tip.text, "At least one member has received it");
        }

        // A sender's name takes the first colour of the ramp their avatar is
        // drawn in, through a binding that sees the ramp change. A sender who
        // set no name is their short address, in the same colour.
        function test_messageDelegateSenderColour() {
            failOnWarning(/depends on non-bindable properties/);
            const row = createTemporaryObject(messageDelegateC, testRoot);
            verify(row, "the delegate must instantiate");
            const name = findField(row, "senderNameText");
            const address = findField(row, "senderAddressText");
            verify(name && address, "the sender label must be reachable");
            verify(!name.visible, "a sender who set no name has none shown");
            compare(address.color, ChatTheme.avatarRamps[2].stops[0].color, "the short address wears its ramp's first colour");
            row.senderName = "Raya";
            verify(name.visible && address.visible, "a named sender shows the name and the short address");
            compare(name.color, ChatTheme.avatarRamps[2].stops[0].color, "the name wears its ramp's first colour");
            compare(address.color, Theme.palette.textTertiary, "and the short address steps back");
            row.avatarRamp = 4;
            compare(name.color, ChatTheme.avatarRamps[4].stops[0].color, "and follows a change of ramp");
        }

        // However long the name an account picks, the address it cannot pick
        // stays whole beside it.
        function test_messageDelegateKeepsTheAddressBesideALongName() {
            const row = createTemporaryObject(messageDelegateC, testRoot, {
                width: 360,
                sender: "0b2c3d4e",
                senderName: "Raya Kowalska-Nowakowska from the Design Team at Logos"
            });
            verify(row, "the delegate must instantiate");
            const name = findField(row, "senderNameText");
            const address = findField(row, "senderAddressText");
            waitForRendering(row);
            verify(name.truncated, "the name elides");
            verify(address.width >= address.implicitWidth, "the address keeps its width (" + address.width + " of " + address.implicitWidth + ")");
            const right = address.mapToItem(row, address.width, 0).x;
            verify(right <= row.width, "and stays inside the row (right edge " + right + ", row " + row.width + ")");
        }

        // A direct conversation's header shows its peer's short address after
        // the title, unless the title already is that address.
        function test_threadHeaderShowsThePeer() {
            const header = createTemporaryObject(threadHeaderC, testRoot, {
                isGroup: false,
                title: "Raya",
                titleLabel: "0b2c3d4e"
            });
            verify(header, "the header must instantiate");
            const label = findField(header, "threadTitleLabel");
            verify(label, "the peer's short address must be reachable");
            verify(label.visible, "a named peer shows their short address too");
            compare(label.text, "0b2c3d4e");
            header.title = "0b2c3d4e";
            verify(!label.visible, "a peer who set no name is not named twice");
            header.titleLabel = "";
            verify(!label.visible, "and a group has none");
        }

        // With only the title to show, as for a group without a description,
        // the title keeps its place after the avatar and the toggle its edge.
        function test_threadHeaderKeepsItsLayoutWithOnlyATitle() {
            const header = createTemporaryObject(threadHeaderC, testRoot, {
                width: 600
            });
            verify(header, "the header must instantiate");
            const title = findField(header, "threadTitle");
            const toggle = findField(header, "detailsButton");
            waitForRendering(header);
            const titleX = title.mapToItem(header, 0, 0).x;
            const toggleX = toggle.mapToItem(header, 0, 0).x;
            header.description = "";
            waitForRendering(header);
            compare(title.mapToItem(header, 0, 0).x, titleX, "the title stays after the avatar");
            compare(toggle.mapToItem(header, 0, 0).x, toggleX, "the toggle stays at the edge");
        }

        // A name that arrives after the first layout shows whole, though the
        // layout hands out whole pixels and the text's own width has a fraction.
        function test_aLateNameShowsWhole_data() {
            return [
                {
                    tag: "card",
                    component: accountCardC,
                    field: "myNameText",
                    property: "accountName",
                    value: "Carol"
                },
                {
                    tag: "header",
                    component: threadHeaderC,
                    field: "threadTitle",
                    property: "title",
                    value: "Book Club"
                },
                {
                    tag: "member",
                    component: memberDelegateC,
                    field: "memberNameText",
                    property: "accountName",
                    value: "Carol"
                },
                {
                    tag: "message",
                    component: messageDelegateC,
                    field: "senderNameText",
                    property: "senderName",
                    value: "Carol"
                }
            ];
        }

        function test_aLateNameShowsWhole(data) {
            const item = createTemporaryObject(data.component, testRoot, {
                width: 340
            });
            verify(item, "the component must instantiate");
            item[data.property] = "";
            waitForRendering(item);
            item[data.property] = data.value;
            waitForRendering(item);
            const text = findField(item, data.field);
            compare(text.text, data.value);
            verify(!text.truncated, data.value + " shows whole (" + text.width + " of " + text.implicitWidth + ")");
        }

        // A reused row changes sides whenever the list hands it a message from
        // the other sender, and its bubble has to follow at its own width.
        function test_messageDelegateKeepsItsSide() {
            const row = createTemporaryObject(messageDelegateC, testRoot);
            verify(row, "the delegate must instantiate");
            row.width = 400;
            row.content = "Hi";
            const box = findField(row, "bubble");
            verify(box, "the bubble must be reachable");
            const width = box.width;

            for (const isMe of [true, false, true, false]) {
                row.isMe = isMe;
                compare(box.width, width, "the bubble keeps the width its content asks for");
                if (isMe)
                    compare(box.x + box.width, row.width - Theme.spacing.xlarge, "an own bubble sits against the right edge");
                else
                    compare(box.x, Theme.spacing.xlarge + row.gutter, "a peer's bubble sits against the left edge");
            }
        }

        // The current conversation highlights; a different one does not.
        function test_conversationDelegateHighlight() {
            const del = instantiate(conversationDelegateC);
            verify(del.highlighted, "the current conversation should be highlighted");
            del.currentConversationId = "other";
            verify(!del.highlighted, "a non-current conversation should not be highlighted");
        }

        // The composer trims, emits, and clears; a blank entry and a gated-off
        // composer are both no-ops. The Enter/Shift+Enter handling is declarative
        // in the field's key handlers and not key-simulated here.
        function test_messageComposerSubmits() {
            const composer = instantiate(messageComposerC);
            const send = findField(composer, "sendButton");
            verify(send, "the send button must be reachable");
            submitSpy.target = composer;
            submitSpy.clear();

            composer.text = "   ";
            send.clicked();
            compare(submitSpy.count, 0, "a blank message must not submit");

            composer.text = "  hello  ";
            send.clicked();
            compare(submitSpy.count, 1, "a non-blank message submits once");
            compare(submitSpy.signalArguments[0][0], "hello", "the submitted text is trimmed");
            compare(composer.text, "", "the field clears after submit");

            composer.submitEnabled = false;
            composer.text = "blocked";
            send.clicked();
            compare(submitSpy.count, 1, "a gated-off composer does not submit");
        }

        // The dialog only enables Create once there is non-blank input, and emits
        // the trimmed address.
        function test_newConversationDialogValidation() {
            const dlg = createTemporaryObject(newConvDialogC, this);
            verify(dlg);
            addressSpy.target = dlg;
            addressSpy.clear();
            dlg.open();
            dlg.rightActions[0].clicked();
            compare(addressSpy.count, 0, "an empty address must not be accepted");
            dlg.close();
        }

        // The group dialog gates on a non-blank name: an empty name is a no-op,
        // a filled name emits once with the trimmed name, and an unentered
        // description comes through empty.
        function test_newGroupDialogValidation() {
            const dlg = createTemporaryObject(newGroupDialogC, this);
            verify(dlg);
            groupDetailsSpy.target = dlg;
            groupDetailsSpy.clear();
            dlg.open();

            dlg.rightActions[0].clicked();
            compare(groupDetailsSpy.count, 0, "an empty name must not be accepted");

            let nameField = null;
            const kids = dlg.contentItem.children;
            for (let i = 0; i < kids.length; ++i) {
                if (kids[i].objectName === "groupNameField") {
                    nameField = kids[i];
                    break;
                }
            }
            verify(nameField, "the group name field must be reachable");
            nameField.text = "  Book Club  ";
            dlg.rightActions[0].clicked();
            compare(groupDetailsSpy.count, 1, "a non-blank name must be accepted once");
            compare(groupDetailsSpy.signalArguments[0][0], "Book Club", "the name must be trimmed");
            compare(groupDetailsSpy.signalArguments[0][1], "", "an unentered description is empty");
        }

        // A dismissed group dialog keeps its draft; only a successful accept
        // clears it. Create is gated on both length limits, and the accept
        // guard refuses over-limit input regardless.
        function test_newGroupDialogDraftAndLimits() {
            const dlg = createTemporaryObject(newGroupDialogC, this);
            verify(dlg);
            groupDetailsSpy.target = dlg;
            groupDetailsSpy.clear();

            const nameField = findField(dlg.contentItem, "groupNameField");
            const descField = findField(dlg.contentItem, "groupDescriptionField");
            verify(nameField && descField, "both fields must be reachable");
            const create = dlg.rightActions[0];

            dlg.open();
            nameField.text = "Draft name";
            descField.text = "Draft description";
            dlg.close();
            compare(nameField.text, "Draft name", "closing keeps the name draft");
            compare(descField.text, "Draft description", "closing keeps the description draft");

            dlg.open();
            nameField.text = "x".repeat(dlg.nameLimit + 1);
            verify(!create.enabled, "Create is disabled over the name limit");
            create.clicked();
            compare(groupDetailsSpy.count, 0, "an over-limit name must not be accepted");

            nameField.text = "Valid";
            descField.text = "y".repeat(dlg.descriptionLimit + 1);
            verify(!create.enabled, "Create is disabled over the description limit");

            descField.text = "ok";
            create.clicked();
            compare(groupDetailsSpy.count, 1, "valid input accepts once");
            compare(nameField.text, "", "accept clears the name");
            compare(descField.text, "", "accept clears the description");
        }

        // A dismissed conversation dialog keeps its draft; a successful accept
        // clears it.
        function test_newConversationDialogDraft() {
            const dlg = createTemporaryObject(newConvDialogC, this);
            verify(dlg);
            addressSpy.target = dlg;
            addressSpy.clear();
            const field = findField(dlg.contentItem, "convAddressField");
            verify(field, "the address field must be reachable");

            dlg.open();
            field.text = "0xdraft";
            dlg.close();
            compare(field.text, "0xdraft", "closing keeps the address draft");

            dlg.open();
            dlg.rightActions[0].clicked();
            compare(addressSpy.count, 1, "a non-blank draft accepts");
            compare(field.text, "", "accept clears the address");
        }

        // The add-member dialog lists each typed address once, keeps the field and
        // the list across a close, and invites the list with the typed address in
        // one go, then starts over.
        function test_addMemberDialog() {
            const dlg = createTemporaryObject(addMemberDialogC, this);
            verify(dlg);
            addressesSpy.target = dlg;
            addressesSpy.clear();
            const field = findField(dlg.contentItem, "addMemberField");
            const invitees = findField(dlg.contentItem, "inviteeList");
            const listButton = findField(dlg.contentItem, "listAddressButton");
            const listedHint = findField(dlg.contentItem, "alreadyListedHint");
            verify(field && invitees && listButton && listedHint, "the dialog's parts must be reachable");
            const add = dlg.rightActions[0];

            dlg.open();
            verify(!add.enabled, "Add waits for someone to invite");
            add.clicked();
            compare(addressesSpy.count, 0, "nothing is invited without an address");

            field.text = "raya";
            field.textInput.accepted();
            compare(invitees.count, 1, "Return lists the typed address");
            compare(field.text, "", "listing clears the field");

            field.text = " raya ";
            verify(listedHint.visible, "an address already listed is pointed out");
            verify(!listButton.enabled, "and cannot be listed again");
            field.textInput.accepted();
            compare(invitees.count, 1, "nor by Return");
            compare(add.text, "Add", "nor counted twice");

            field.text = "pax";
            listButton.clicked();
            compare(invitees.count, 2, "+ lists the typed address");

            field.text = "saro";
            dlg.close();
            compare(field.text, "saro", "closing keeps the typed address");
            compare(invitees.count, 2, "and the list");

            dlg.open();
            compare(add.text, "Add 3 members", "Add counts the typed address with the list");
            add.clicked();
            compare(addressesSpy.count, 1, "the addresses are invited in one go");
            compare(Array.from(addressesSpy.signalArguments[0][0]), ["raya", "pax", "saro"], "every address, in the order listed");
            compare(invitees.count, 0, "inviting empties the list");
            compare(field.text, "", "and the field");
        }

        // + and × hand focus back to the field, so the next paste lands there.
        function test_addMemberDialogKeepsTheFieldFocused() {
            const dlg = createTemporaryObject(addMemberDialogC, testRoot);
            const field = findField(dlg.contentItem, "addMemberField");
            const listButton = findField(dlg.contentItem, "listAddressButton");
            const invitees = findField(dlg.contentItem, "inviteeList");
            dlg.open();
            tryVerify(() => dlg.opened);

            field.text = "raya";
            mouseClick(listButton);
            compare(invitees.count, 1);
            verify(field.textInput.activeFocus, "+ leaves the field focused");

            invitees.forceLayout();
            // A real click needs the grown dialog and the new row laid out first.
            waitForItemPolished(dlg.contentItem);
            waitForItemPolished(invitees.itemAtIndex(0));
            mouseClick(findField(invitees.itemAtIndex(0), "dropAddressButton"));
            compare(invitees.count, 0);
            verify(field.textInput.activeFocus, "× leaves the field focused");
        }

        // × takes an address off the list, and Add invites the rest.
        function test_addMemberDialogDropsAnAddress() {
            const dlg = createTemporaryObject(addMemberDialogC, this);
            verify(dlg);
            addressesSpy.target = dlg;
            addressesSpy.clear();
            const field = findField(dlg.contentItem, "addMemberField");
            const invitees = findField(dlg.contentItem, "inviteeList");

            dlg.open();
            for (const address of ["raya", "pax"]) {
                field.text = address;
                field.textInput.accepted();
            }
            compare(invitees.count, 2);
            invitees.forceLayout();
            compare(findField(invitees.itemAtIndex(0), "inviteeAddress").text, "raya", "a row shows its address");
            compare(findField(invitees.itemAtIndex(1), "inviteeAddress").text, "pax");
            findField(invitees.itemAtIndex(0), "dropAddressButton").clicked();
            compare(invitees.count, 1, "× drops the address");
            invitees.forceLayout();
            compare(findField(invitees.itemAtIndex(0), "inviteeAddress").text, "pax", "the other one stays");

            dlg.rightActions[0].clicked();
            compare(Array.from(addressesSpy.signalArguments[0][0]), ["pax"], "the rest is invited");
        }

        // The Add member button follows the running node and requests a member add.
        function test_membersPaneAddButton() {
            const pane = instantiate(membersPaneC);
            const btn = findField(pane, "addMemberButton");
            verify(btn, "the add-member button must be reachable");
            verify(btn.enabled, "enabled while running");
            pane.running = false;
            verify(!btn.enabled, "disabled while not running");
            pane.running = true;
            pane.membershipPaused = true;
            verify(!btn.enabled, "disabled while the group takes no membership change");
            pane.membershipPaused = false;

            addMemberReqSpy.target = pane;
            addMemberReqSpy.clear();
            btn.clicked();
            compare(addMemberReqSpy.count, 1, "clicking requests adding a member");
        }

        // A copy flashes a brief confirmation on the row that then clears.
        function test_memberDelegateCopiedFlash() {
            const del = instantiate(memberDelegateC);
            del.pending = false;
            verify(!del.copiedFlashing, "not flashing at rest");
            del.flashCopied();
            verify(del.copiedFlashing, "flashing right after a copy");
            tryCompare(del, "copiedFlashing", false, 3000, "the flash clears");
        }

        // A member who set a name shows it before their short address; the
        // copy confirmation stands in for both.
        function test_memberDelegateNamesTheAccount() {
            const del = createTemporaryObject(memberDelegateC, testRoot);
            verify(del, "the row must instantiate");
            const name = findField(del, "memberNameText");
            const label = findField(del, "memberLabelText");
            verify(name && label, "the row's identity must be reachable");
            verify(!name.visible && label.visible, "an account that set no name is its short address");
            del.accountName = "Raya";
            verify(name.visible && label.visible, "a named account shows both");
            compare(name.text, "Raya");
            del.flashCopied();
            compare(name.text, "Copied to clipboard", "the confirmation replaces the name");
            verify(!label.visible, "and the short address");
        }

        // Confirming the explainer emits confirmed() so the caller can go on to
        // the add dialog and persist the "don't show again" choice.
        function test_memberAddInfoDialogConfirms() {
            const dlg = instantiate(memberAddInfoDialogC);
            confirmedSpy.target = dlg;
            confirmedSpy.clear();
            dlg.open();
            dlg.rightActions[0].clicked();
            compare(confirmedSpy.count, 1, "confirming must emit confirmed() once");
        }

        // The icon badges what nobody has looked at, so a run with nothing to
        // report carries no mark at all, and on hover names the newest failure
        // in its place.
        function test_accountCardBadgesTheUnseen() {
            const card = createTemporaryObject(accountCardC, testRoot);
            const badge = findField(card, "unseenErrorBadge");
            const hint = findField(card, "devtoolsHint");
            verify(badge && hint, "the badge and the hint must be reachable");
            verify(!badge.visible, "nothing unseen, no badge");
            compare(hint.text, "Developer tools (F12)");

            card.unseenErrors = 3;
            card.newestError = "Delivery error: connection refused";
            verify(badge.visible, "an unseen failure earns a badge");
            compare(hint.text, "Delivery error: connection refused");

            card.unseenErrors = 0;
            verify(!badge.visible, "seeing the failures quiets the icon");
            compare(hint.text, "Developer tools (F12)");
        }

        // The icon is the way in, failures or not: the tools hold the log files
        // and the debug data as much as the failures.
        function test_accountCardAsksForTheDevtools() {
            const card = createTemporaryObject(accountCardC, testRoot);
            const button = findField(card, "devtoolsButton");
            verify(button, "the icon must be reachable");
            waitForRendering(card);

            devtoolsRequestedSpy.target = card;
            devtoolsRequestedSpy.clear();
            mouseClick(button);
            compare(devtoolsRequestedSpy.count, 1, "the icon asks for the tools once");

            card.devtoolsOpen = true;
            verify(button.lit, "the icon stays lit while the tools are open");
        }

        // A tab lists its own writer's runs and no one else's, which is what
        // lets two writers share one directory.
        function test_sessionLogsViewListsOneWritersRuns() {
            const logs = createTemporaryObject(sessionLogsViewC, testRoot);
            logs.page = 1;

            compare(logs.currentWriter, 0, "the view's own log is the first tab");
            let rows = [];
            collectFields(logs, "sessionLogRun", rows);
            compare(rows.length, 1, "chat-ui kept one run of the three listed");

            logs.currentWriter = 1;
            rows = [];
            collectFields(logs, "sessionLogRun", rows);
            compare(rows.length, 2, "the chat module kept the other two");
        }

        // A panel too short for what heads the runs scrolls, so the folder and
        // the runs can still be reached.
        function test_sessionLogsViewScrollsWhenShort() {
            const logs = createTemporaryObject(sessionLogsViewC, testRoot, {
                height: 120
            });
            logs.page = 1;
            logs.caveatExpanded = true;
            waitForRendering(logs);
            const dir = findField(logs, "logDirRow");
            let scroller = null;
            for (let it = dir.parent; it && !scroller; it = it.parent) {
                if (it.contentY !== undefined)
                    scroller = it;
            }
            verify(scroller, "the page scrolls");
            scroller.contentY = Math.min(dir.mapToItem(scroller.contentItem, 0, 0).y, scroller.contentHeight - scroller.height);
            waitForRendering(logs);
            const y = dir.mapToItem(logs, 0, 0).y;
            verify(y >= 0 && y + dir.height <= logs.height + 1, "the folder comes into view, at " + y);
        }

        // A writer with no file of its own says why rather than being absent.
        function test_sessionLogsViewExplainsTheWriterWithNoFile() {
            const logs = createTemporaryObject(sessionLogsViewC, testRoot);
            logs.page = 1;
            logs.currentWriter = 2;
            waitForRendering(logs);

            const pending = findField(logs, "writerPending");
            verify(pending && pending.visible, "the tab must say why it holds nothing");
            const rows = [];
            collectFields(logs, "sessionLogRun", rows);
            compare(rows.length, 0, "and list nothing");
        }

        // Every failure is listed, a repeat counts against its row rather than
        // adding one, and the count the tab states is of occurrences.
        function test_sessionLogsViewListsEveryFailure() {
            const logs = createTemporaryObject(sessionLogsViewC, testRoot);
            waitForRendering(logs);

            compare(logs.failureCount, 4, "three deliveries and one add");
            const rows = [];
            collectFields(logs, "errorRow", rows);
            compare(rows.length, 2, "the repeat is one row, not three");

            const repeated = findField(rows[1], "errorMessage");
            verify(repeated, "a row's message must be reachable");
            verify(repeated.text.indexOf("×3") !== -1, "and must say how often it arrived");
        }

        // The caveat is one line until asked, because the tab that needs
        // explaining must not also be the tab with three fewer rows.
        function test_sessionLogsViewKeepsTheCaveatShort() {
            const logs = createTemporaryObject(sessionLogsViewC, testRoot);
            logs.page = 1;
            waitForRendering(logs);

            const caveat = findField(logs, "caveatText");
            const toggle = findField(logs, "caveatToggle");
            verify(caveat && toggle, "the caveat and its toggle must be reachable");
            const oneLine = caveat.text;
            verify(toggle.visible, "the rest is offered");

            logs.caveatExpanded = true;
            verify(caveat.text.length > oneLine.length, "asking spells it out");
            verify(!toggle.visible, "and the offer goes away");
        }

        // Copy JSON never sits over the JSON: beside its widest line where it
        // fits, otherwise above it.
        function test_devToolsPanelKeepsCopyJsonClearOfTheJson_data() {
            return [
                {
                    tag: "wide",
                    width: 1000
                },
                {
                    tag: "phone",
                    width: 360
                }
            ];
        }

        function test_devToolsPanelKeepsCopyJsonClearOfTheJson(data) {
            const panel = createTemporaryObject(devToolsPanelC, testRoot, {
                width: data.width,
                debugData: {
                    readAt: "12:41:07",
                    json: "{\n  \"epoch_fingerprint\": \"a2434d2747f3f5c1a2434d2747f3f5c1\"\n}\n"
                }
            });
            panel.currentTab = 4;
            waitForRendering(panel);
            const json = findField(panel, "debugJson");
            const copy = findField(panel, "copyJsonButton");
            const j = json.mapToItem(panel, 0, 0), c = copy.mapToItem(panel, 0, 0);
            const beside = j.x + json.implicitWidth <= c.x;
            const below = j.y >= c.y + copy.height;
            verify(beside || below, "the JSON at " + JSON.stringify(j) + " clear of the button at " + JSON.stringify(c));
        }

        // A long name gives way at 240 px rather than pushing the read time
        // and Refresh onto a line of their own.
        function test_devToolsPanelCapsALongConversationName() {
            const panel = createTemporaryObject(devToolsPanelC, testRoot, {
                width: 1000,
                conversationName: "A group whose name is far too long to sit beside the tabs whole"
            });
            panel.currentTab = 3;
            waitForRendering(panel);
            const name = findField(panel, "debugConversationName");
            verify(name.width <= 240, "the name at most 240 px, not " + name.width);
            verify(name.truncated, "and elided");
        }

        // The conversation's name, the read time and Refresh are about the open
        // conversation, so they show on State and Raw and not beside the run's
        // failures and files.
        function test_devToolsPanelNamesTheConversationOnItsTabsOnly() {
            const panel = createTemporaryObject(devToolsPanelC, testRoot);
            const name = findField(panel, "debugConversationName");
            const readAt = findField(panel, "debugReadAt");
            const refresh = findField(panel, "debugRefreshButton");
            verify(name && readAt && refresh, "the header's fields must be reachable");

            for (const tab of [0, 1, 2]) {
                panel.currentTab = tab;
                verify(!name.visible && !readAt.visible && !refresh.visible, "tab " + tab + " is about the run");
            }
            for (const tab of [3, 4]) {
                panel.currentTab = tab;
                verify(name.visible && readAt.visible && refresh.visible, "tab " + tab + " is about the conversation");
            }
            compare(name.text, "Book Club");
            compare(readAt.text, "read 12:41:07");
        }

        // State lays a group out: its epoch, a count per state, and a row per
        // member with this account's marked.
        function test_devToolsPanelListsEveryMember() {
            const panel = createTemporaryObject(devToolsPanelC, testRoot);
            panel.currentTab = 3;
            waitForRendering(panel);

            compare(findField(panel, "debugEpoch").text, "4");
            const counts = [];
            collectFields(panel, "debugSyncCount", counts);
            compare(counts.length, 3, "one count per state present");
            verify(!findField(panel, "stateEmpty").visible, "a group with members has a table");

            const selfMarks = [];
            collectFields(panel, "debugSelfMark", selfMarks);
            compare(selfMarks.length, 3, "a row per member");
            compare(selfMarks.filter(mark => mark.visible).length, 1, "and one of them this account");
        }

        // With nothing to lay out, State and Raw say why in place of an empty
        // table, and Raw offers nothing to copy.
        function test_devToolsPanelSaysWhyItShowsNothing() {
            const panel = createTemporaryObject(devToolsPanelC, testRoot);
            panel.currentTab = 3;
            const empty = findField(panel, "stateEmpty");
            const copy = findField(panel, "copyJsonButton");
            const refresh = findField(panel, "debugRefreshButton");

            panel.debugData = {};
            verify(empty.visible, "nothing read, nothing to lay out");
            compare(empty.text, "Nothing read yet. A read that failed is under Errors.");
            verify(refresh.enabled, "but a read to try");

            panel.historyOnly = true;
            compare(empty.text, "A conversation from a previous session has no state to read.");
            verify(!refresh.enabled, "with no group to ask");

            panel.historyOnly = false;
            panel.conversationName = "";
            compare(empty.text, "No conversation is open.");

            // A direct conversation reports an empty map.
            panel.conversationName = "Saro";
            panel.debugData = {
                json: "{\n}\n",
                readAt: "12:41:07"
            };
            compare(empty.text, "This conversation reports no group state.");
            panel.currentTab = 4;
            verify(copy.visible, "Raw still offers what it reported");
            panel.debugData = {};
            verify(!copy.visible, "and nothing to copy before a read");
        }

        // Delivery lists every value it was given under its own name, with a
        // dash for the rest.
        function test_devToolsPanelListsWhatDeliveryReports() {
            const panel = createTemporaryObject(devToolsPanelC, testRoot, {
                width: 1000,
                connection: "Online",
                sending: {
                    available: false,
                    reason: "rate_limit_exhausted",
                    detail: "budget used",
                    budget: {
                        limit: 100,
                        remaining: 0,
                        resetsAt: 1798036200
                    }
                },
                receiving: {
                    available: true
                }
            });
            panel.currentTab = 2;
            const shown = name => findField(panel, name).text;
            compare(shown("connection"), "Online");
            compare(shown("sending.available"), "false");
            compare(shown("sending.reason"), "rate_limit_exhausted");
            compare(shown("sending.detail"), "budget used");
            compare(shown("budget.limit"), "100");
            compare(shown("budget.remaining"), "0", "zero is a value");
            compare(shown("budget.resetsAt"), "2026-12-23T14:30:00Z");
            compare(shown("receiving.available"), "true");
            compare(shown("receiving.reason"), "–");

            panel.sending = {};
            compare(shown("sending.available"), "–");
            compare(shown("budget.resetsAt"), "–");
        }

        // Each reason has its own words, and only rate limiting offers its
        // manager.
        function test_availabilityNoticeSaysWhy_data() {
            const off = reason => ({
                        available: false,
                        reason: reason
                    });
            const on = {
                available: true
            };
            return [
                {
                    tag: "pending",
                    sending: off("rate_limit_pending"),
                    receiving: on,
                    title: "Getting ready to send messages",
                    detail: "This can take a while.",
                    button: true
                },
                {
                    tag: "action required",
                    sending: off("rate_limit_action_required"),
                    receiving: on,
                    title: "Action needed to send messages",
                    detail: "Open the rate limit manager to continue.",
                    button: true
                },
                {
                    tag: "exhausted",
                    sending: off("rate_limit_exhausted"),
                    receiving: on,
                    resumesAt: "14:30",
                    title: "Message limit reached",
                    detail: "Sending resumes at 14:30.",
                    button: true
                },
                {
                    tag: "exhausted, no reset time",
                    sending: off("rate_limit_exhausted"),
                    receiving: on,
                    title: "Message limit reached",
                    detail: "Sending resumes automatically.",
                    button: true
                },
                {
                    tag: "failed",
                    sending: off("rate_limit_failed"),
                    receiving: on,
                    title: "Can't send messages",
                    detail: "Something went wrong with rate limiting.",
                    button: true
                },
                {
                    tag: "failed, not receiving",
                    sending: off("rate_limit_failed"),
                    receiving: off("rate_limit_failed"),
                    title: "Can't send or receive messages",
                    detail: "Something went wrong with rate limiting.",
                    button: true
                },
                {
                    tag: "other",
                    sending: off("disk_full"),
                    receiving: on,
                    title: "Can't send messages",
                    detail: "Something went wrong.",
                    button: false
                },
                {
                    tag: "other, not receiving",
                    sending: off("disk_full"),
                    receiving: off("disk_full"),
                    title: "Can't send or receive messages",
                    detail: "Something went wrong.",
                    button: false
                },
                {
                    tag: "receiving only",
                    sending: on,
                    receiving: off("disk_full"),
                    title: "Can't receive messages",
                    detail: "You can still send messages.",
                    button: false
                },
                {
                    tag: "offline",
                    sending: off("no_peers"),
                    receiving: off("no_peers"),
                    title: "You're offline",
                    detail: "You can't send or receive messages.",
                    button: false
                }
            ];
        }

        function test_availabilityNoticeSaysWhy(data) {
            const notice = createTemporaryObject(availabilityNoticeC, testRoot, {
                sending: data.sending,
                receiving: data.receiving,
                resumesAt: data.resumesAt ?? ""
            });
            verify(notice.visible);
            compare(findField(notice, "availabilityTitle").text, data.title);
            compare(findField(notice, "availabilityDetail").text, data.detail);
            compare(findField(notice, "openRateLimitManagerButton").visible, data.button);
            verify(!findField(notice, "availabilityDismissButton").visible, "it cannot be closed");
        }

        // Nothing to say before delivery reports or while its node is down;
        // once sending works again, that until closed.
        function test_availabilityNoticeComesAndGoes() {
            const notice = createTemporaryObject(availabilityNoticeC, testRoot);
            verify(!notice.visible, "nothing reported, nothing said");
            notice.sending = {
                available: true
            };
            verify(!notice.visible, "sending works, as it did before");

            notice.running = false;
            notice.sending = {
                available: false,
                reason: "no_peers"
            };
            verify(!notice.visible, "not while the node is starting");
            notice.running = true;
            verify(notice.visible);

            notice.sending = {
                available: true
            };
            compare(findField(notice, "availabilityTitle").text, "You can send messages again");
            findField(notice, "availabilityDismissButton").clicked();
            verify(!notice.visible, "closed for good");
        }

        // The request for the manager shows on the button and the second line,
        // and the title stays the reason.
        function test_availabilityNoticeFollowsTheRequest() {
            const notice = createTemporaryObject(availabilityNoticeC, testRoot, {
                sending: {
                    available: false,
                    reason: "rate_limit_action_required"
                }
            });
            const button = findField(notice, "openRateLimitManagerButton");
            const detail = findField(notice, "availabilityDetail");
            verify(!button.enabled, "nothing to open it for yet");
            notice.managerReady = true;
            verify(button.enabled);
            managerRequestedSpy.target = notice;
            managerRequestedSpy.clear();
            button.clicked();
            compare(managerRequestedSpy.count, 1);

            notice.managerWaiting = true;
            verify(!button.enabled, "asked once at a time");
            compare(button.text, "Waiting…");
            compare(detail.text, "Continue in the rate limit manager.");

            notice.managerWaiting = false;
            notice.managerNotOpened = true;
            verify(button.enabled, "to try again");
            compare(detail.text, "Couldn't open the rate limit manager. Check that it's installed and allowed.");
            compare(detail.color, Theme.palette.warning);

            notice.managerNotOpened = false;
            notice.managerNotAnswered = true;
            compare(detail.text, "The rate limit manager didn't respond. Try again.");
            compare(findField(notice, "availabilityTitle").text, "Action needed to send messages");
        }

        // While nothing can be sent the composer takes a draft and says it is
        // kept, and neither Enter nor the button sends it.
        function test_threadPaneKeepsADraftWhileSendingIsOff() {
            const pane = createTemporaryObject(messageThreadPaneC, testRoot, {
                width: 400,
                height: 300,
                canSend: false
            });
            const composer = findField(pane, "composer");
            const button = findField(pane, "sendButton");
            const hint = findField(pane, "draftHint");
            verify(!hint.visible, "no draft, no hint");
            composer.takeFocus();
            keyClick(Qt.Key_H);
            compare(composer.text, "h", "the field takes text");
            verify(hint.visible);
            verify(!button.enabled);
            keyClick(Qt.Key_Return);
            compare(composer.text, "h", "Enter sends nothing");

            pane.canSend = true;
            verify(!hint.visible);
            verify(button.enabled, "the draft can go");
        }

        // Without sending, no conversation starts, grows or is rejoined, and
        // each place says so.
        function test_panesWhileSendingIsOff() {
            const list = createTemporaryObject(conversationsPaneC, testRoot, {
                conversationModel: emptyMessagesMock,
                canSend: false
            });
            verify(!findField(list, "newMenuButton").enabled);
            compare(findField(list, "conversationsEmptyState").text, "No conversations yet. Share your address so someone can reach you. You can start your own chats once you can send messages.");

            const members = createTemporaryObject(membersPaneC, testRoot, {
                canSend: false
            });
            verify(!findField(members, "addMemberButton").enabled);

            const pane = createTemporaryObject(messageThreadPaneC, testRoot, {
                currentIsGroup: true,
                needsRepair: true,
                canSend: false
            });
            verify(!findField(pane, "rejoinButton").enabled);
            compare(findField(pane, "rejoinDetail").text, "You can rejoin once you can send messages.");
        }

        // A dialog open when sending stops keeps what was typed, and submits
        // nothing until sending is back.
        function test_dialogKeepsItsInputWhileSendingIsOff() {
            const dialog = createTemporaryObject(newConvDialogC, testRoot);
            dialog.open();
            tryCompare(dialog, "opened", true);
            const field = findField(dialog.contentItem, "convAddressField");
            field.text = "0xabc";
            dialog.canSubmit = false;
            keyClick(Qt.Key_Return);
            verify(dialog.opened, "Return submits nothing");
            compare(field.text, "0xabc");
            dialog.canSubmit = true;
            keyClick(Qt.Key_Return);
            tryCompare(dialog, "opened", false);
        }

        // The panel asks for a read and for closing; ChatView owns both.
        function test_devToolsPanelAsksToRefreshAndClose() {
            const panel = createTemporaryObject(devToolsPanelC, testRoot);
            panel.currentTab = 4;
            waitForRendering(panel);
            refreshRequestedSpy.target = panel;
            refreshRequestedSpy.clear();
            closeRequestedSpy.target = panel;
            closeRequestedSpy.clear();

            mouseClick(findField(panel, "debugRefreshButton"));
            compare(refreshRequestedSpy.count, 1, "Refresh asks for one read");
            mouseClick(findField(panel, "devtoolsCloseButton"));
            compare(closeRequestedSpy.count, 1, "the close button asks once");
        }
    }
}
