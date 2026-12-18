import QtQuick

import Logos.ChatBackend
import ChatUiScenes

import "../../src/qml"

// A group that has ended: it reads back, and a notice stands in for the composer.
Item {
    id: stage
    width: 1280
    height: 800

    readonly property DesignTeamLogos logos: DesignTeamLogos {}

    ChatView {
        anchors.fill: parent
    }

    Shot {
        name: "view-group-closed"
        target: stage
        setup: () => {
            const b = stage.logos.backend;
            b.currentIsGroup = true;
            b.currentDisplayName = "Design Team";
            b.currentAvatarInitials = "c2";
            b.currentAvatarRamp = 3;
            b.memberCount = 3;
            b.currentProtocol = "GroupV3";
            b.currentStatus = ChatBackend.StatusClosed;
            b.currentRejoin = ChatBackend.RejoinNone;
            b.selectConversation("c2");
        }
    }
}
