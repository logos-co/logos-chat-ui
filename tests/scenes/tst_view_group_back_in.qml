import QtQuick

import Logos.ChatBackend
import ChatUiScenes

import "../../src/qml"

// The same group once a member brought this installation back in: a note pinned over the messages.
Item {
    id: stage
    width: 1280
    height: 800

    readonly property DesignTeamLogos logos: DesignTeamLogos {}

    ChatView {
        anchors.fill: parent
    }

    Shot {
        name: "view-group-back-in"
        target: stage
        setup: () => {
            const b = stage.logos.backend;
            b.currentIsGroup = true;
            b.currentDisplayName = "Design Team";
            b.currentAvatarInitials = "c2";
            b.currentAvatarRamp = 3;
            b.memberCount = 3;
            b.currentProtocol = "GroupV3";
            b.currentStatus = ChatBackend.StatusHealthy;
            b.currentRejoin = ChatBackend.RejoinBackIn;
            b.selectConversation("c2");
        }
    }
}
