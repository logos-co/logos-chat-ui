import QtQuick

import Logos.ChatBackend
import ChatUiScenes

import "../../src/qml"

// Sending works again after a notice said it did not.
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
        name: "view-sending-back"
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
            b.currentDisplayName = "Saro";
            b.currentPeerLabel = "a1b2c3d4";
            b.currentAvatarInitials = "a1";
            b.currentAvatarRamp = 1;
            b.selectConversation("c1");
            b.sending = {
                available: true
            };
        }
    }
}
