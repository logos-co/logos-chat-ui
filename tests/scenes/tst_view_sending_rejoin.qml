import QtQuick

import Logos.ChatBackend
import ChatUiScenes

import "../../src/qml"

// Out of sync with a group while sending gets ready: rejoining waits for it.
Item {
    id: stage
    width: 1280
    height: 800

    readonly property MockLogos logos: DesignTeamLogos {}

    ChatView {
        id: view
        anchors.fill: parent
    }

    Shot {
        id: shot
        name: "view-sending-rejoin"
        target: stage
        setup: () => {
            const b = stage.logos.backend;
            b.sending = {
                available: false,
                reason: "rate_limit_pending"
            };
            b.receiving = {
                available: true
            };
            b.rateLimitManagerReady = true;
            b.currentIsGroup = true;
            b.currentDisplayName = "Design Team";
            b.currentAvatarInitials = "c2";
            b.currentAvatarRamp = 3;
            b.memberCount = 3;
            b.currentProtocol = "GroupV3";
            b.currentStatus = ChatBackend.StatusNeedsRepair;
            b.selectConversation("c2");
        }
    }
}
