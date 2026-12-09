import QtQuick

import Logos.ChatBackend
import Logos.Theme
import ChatUiScenes

import "../../src/qml"

// At a phone's width: the group's details and roster, a page over its
// thread.
Item {
    id: stage
    width: 390
    height: 844

    // The host tells the theme how wide the view is.
    Component.onCompleted: Theme.viewWidth = stage.width
    Component.onDestruction: Theme.viewWidth = 0

    readonly property DesignTeamLogos logos: DesignTeamLogos {}

    ChatView {
        id: view
        anchors.fill: parent
    }

    Shot {
        name: "view-phone-details"
        target: stage
        setup: () => {
            const b = stage.logos.backend;
            b.currentIsGroup = true;
            b.currentDisplayName = "Design Team";
            b.currentDescription = "Design reviews and theme work, with a description long enough to be clamped to one line in the header";
            b.currentAvatarInitials = "c2";
            b.currentAvatarRamp = 3;
            b.memberCount = 3;
            b.pendingMemberCount = 1;
            b.currentProtocol = "GroupV3";
            b.selectConversation("c2");
            view.detailsShown = true;
        }
    }
}
