import QtQuick

import Logos.ChatBackend
import ChatUiScenes

import "../../src/qml"

// The same group while a member is asked to bring this installation back in.
Item {
    id: stage
    width: 1280
    height: 800

    readonly property DesignTeamLogos logos: DesignTeamLogos {}

    ChatView {
        anchors.fill: parent
    }

    Shot {
        name: "view-group-rejoin-waiting"
        target: stage
        setup: () => {
            const b = stage.logos.backend;
            b.currentIsGroup = true;
            b.currentDisplayName = "Design Team";
            b.currentAvatarInitials = "c2";
            b.currentAvatarRamp = 3;
            b.memberCount = 3;
            b.currentProtocol = "GroupV3";
            b.currentStatus = ChatBackend.StatusNeedsRepair;
            b.currentRejoin = ChatBackend.RejoinWaiting;
            b.selectConversation("c2");
        }
    }
}
