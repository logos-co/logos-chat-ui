import QtQuick

import Logos.ChatBackend
import ChatUiScenes

import "../../src/qml"

// Sending needs the user to act: the notice carries the accent button, and the
// draft in the composer is kept.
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
        name: "view-sending-action-required"
        target: stage
        setup: () => {
            const b = stage.logos.backend;
            b.sending = {
                available: false,
                reason: "rate_limit_action_required"
            };
            b.receiving = {
                available: true
            };
            b.rateLimitManagerReady = true;
            b.currentDisplayName = "Saro";
            b.currentPeerLabel = "a1b2c3d4";
            b.currentAvatarInitials = "a1";
            b.currentAvatarRamp = 1;
            b.selectConversation("c1");
            shot.findChild(view, "composer").text = "The notes are ready";
        }
    }
}
