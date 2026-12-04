import QtQuick
import QtTest

import Logos.ChatBackend
import Logos.Theme

import "../../src/qml"

// The view's own navigation: what Esc, a pick, ‹ and a switch the backend
// makes do to the list, the thread and the details. Its backend switches only
// when a test says so, as one busy in a module call would.
Item {
    id: stage
    width: 1280
    height: 800

    // The conversation the view last asked the backend for.
    property string asked: ""

    readonly property QtObject logos: QtObject {
        readonly property ChatBackend backend: ChatBackend {
            chatStatus: ChatBackend.Online
            function selectConversation(conversationId: string) {
                stage.asked = conversationId;
            }
        }
        property ListModel conversations: ListModel {}
        property ListModel messages: ListModel {}
        property ListModel members: ListModel {}

        function module(name) {
            return name === "chat_ui" ? backend : null;
        }
        function model(module, prop) {
            return module === "chat_ui" ? ({
                    conversationModel: conversations,
                    messageModel: messages,
                    memberModel: members
                })[prop] ?? null : null;
        }
    }

    ChatView {
        id: view
        anchors.fill: parent
    }

    TestCase {
        name: "ChatView"
        when: windowShown

        function conversation(id, isGroup) {
            return {
                conversationId: id,
                displayName: id,
                description: "",
                isGroup: isGroup,
                avatarInitials: "c1",
                avatarRamp: 1,
                peerLabel: "",
                historyOnly: false
            };
        }

        function pick(id, isGroup) {
            findChild(view, "conversationsPane").conversationSelected(conversation(id, isGroup));
        }

        // Whether the keyboard focus is in the item or one of its children.
        function focusIn(item) {
            for (let it = view.Window.activeFocusItem; it; it = it.parent) {
                if (it === item)
                    return true;
            }
            return false;
        }

        // The nearest ancestor that scrolls, or null.
        function scrollerOf(item) {
            for (let it = item.parent; it; it = it.parent) {
                if (it.contentY !== undefined)
                    return it;
            }
            return null;
        }

        function cleanup() {
            view.devtoolsOpen = false;
            view.detailsShown = false;
            view.pendingSelection = null;
            stage.logos.backend.currentConversationId = "";
            findChild(view, "conversations").detailOpen = false;
            stage.width = 1280;
            stage.height = 800;
        }

        // The cards keep their space where the design system has one.
        function test_cardsKeepTheirSpace() {
            const conversations = findChild(view, "conversations");
            compare(conversations.spacing, Theme.spacing.medium);
            verify(!conversations.divider);
        }

        // With the roster beside the thread there is nothing for Esc to close,
        // and the composer keeps the keys.
        function test_escapeKeepsTheComposerBesideTheRoster() {
            pick("group", true);
            const side = findChild(view, "conversationSide");
            tryVerify(() => side.panelOpen, 1000, "the roster beside the thread");
            const composer = findChild(view, "composer");
            composer.takeFocus();
            tryVerify(() => focusIn(composer), 1000, "the composer has the keys");
            keyClick(Qt.Key_Escape);
            verify(side.panelOpen, "the roster stays");
            verify(focusIn(composer), "the composer keeps the keys");
        }

        // Esc closes the details, and the composer keeps the keys.
        function test_escapeClosesTheDetails() {
            pick("direct", false);
            view.detailsShown = true;
            const side = findChild(view, "conversationSide");
            tryVerify(() => side.panelOpen, 1000, "the details beside the thread");
            const composer = findChild(view, "composer");
            composer.takeFocus();
            tryVerify(() => focusIn(composer), 1000, "the composer has the keys");
            keyClick(Qt.Key_Escape);
            verify(!view.detailsShown, "the details closed");
            verify(focusIn(composer), "the composer keeps the keys");
        }

        // On a phone, a switch to the user's own pick that arrives after they
        // went back to the list leaves them there; one the backend made itself,
        // as for a conversation just created, opens it.
        function test_aLateSwitchLeavesTheListShown() {
            stage.width = 390;
            const conversations = findChild(view, "conversations");
            pick("late", false);
            verify(conversations.showingDetail, "the pick opens at once");
            compare(stage.asked, "late");
            findChild(view, "threadBackButton").clicked();
            verify(!conversations.showingDetail, "back on the list");
            stage.logos.backend.currentConversationId = "late";
            verify(!conversations.showingDetail, "the late switch leaves the list shown");
            stage.logos.backend.currentConversationId = "created";
            verify(conversations.showingDetail, "a conversation the backend opened shows");
        }

        // Under the developer tools the roster gives way first, keeping Add
        // members in view.
        function test_theRosterKeepsAddMembersInViewUnderTheTools() {
            view.devtoolsOpen = true;
            pick("group", true);
            view.detailsShown = true;
            const side = findChild(view, "conversationSide");
            tryVerify(() => side.panelOpen, 1000, "the details and the roster beside the thread");
            waitForRendering(view);
            const add = findChild(view, "addMemberButton");
            const y = add.mapToItem(side.panelFrameItem, 0, 0).y;
            verify(y >= 0 && y + add.height <= side.panelFrameItem.height + 1, "Add members in view without scrolling, at " + y);
        }

        // Shorter still, the details and the roster do not fit: the column
        // scrolls down to Add members.
        function test_theDetailsColumnScrollsWhenShort() {
            stage.height = 600;
            view.devtoolsOpen = true;
            pick("group", true);
            view.detailsShown = true;
            const side = findChild(view, "conversationSide");
            tryVerify(() => side.panelOpen, 1000, "the details and the roster beside the thread");
            waitForRendering(view);
            const add = findChild(view, "addMemberButton");
            const scroller = scrollerOf(add);
            verify(scroller, "the column scrolls");
            scroller.contentY = scroller.contentHeight - scroller.height;
            waitForRendering(view);
            const y = add.mapToItem(side.panelFrameItem, 0, 0).y;
            verify(y >= 0 && y + add.height <= side.panelFrameItem.height + 1, "Add members comes into view, at " + y);
        }

        // On a phone, a conversation opens on its thread, even after the
        // details of another were open.
        function test_aPickOpensItsThreadOnAPhone() {
            stage.width = 390;
            const conversations = findChild(view, "conversations");
            const side = findChild(view, "conversationSide");
            pick("first", false);
            view.detailsShown = true;
            verify(side.showingPanel, "the details are the page");
            conversations.detailOpen = false;
            pick("second", false);
            verify(conversations.showingDetail, "the thread is the page");
            verify(!side.showingPanel, "not the details");
        }
    }
}
