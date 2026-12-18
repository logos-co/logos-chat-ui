import QtQuick

import Logos.ChatBackend
import ChatUiScenes

import "../../src/qml"

// A group this installation is syncing with: the header notes it, and no one can be added meanwhile.
Item {
    id: stage
    width: 1280
    height: 800

    readonly property DesignTeamLogos logos: DesignTeamLogos {}

    ChatView {
        anchors.fill: parent
    }

    Shot {
        name: "view-group-syncing"
        target: stage
        setup: () => {
            const b = stage.logos.backend;
            b.currentIsGroup = true;
            b.currentDisplayName = "Design Team";
            b.currentAvatarInitials = "c2";
            b.currentAvatarRamp = 3;
            b.memberCount = 3;
            b.currentProtocol = "GroupV3";
            b.currentStatus = ChatBackend.StatusPaused;
            b.currentRejoin = ChatBackend.RejoinNone;
            b.selectConversation("c2");
        }
    }
}
