import QtQuick

import Logos.ChatBackend
import Logos.Theme
import ChatUiScenes

import "../../src/qml"

// At a phone's width: the message limit reached, with the button on a line of its
// own.
Item {
    id: stage
    width: 390
    height: 844

    // The host tells the theme how wide the view is.
    Component.onCompleted: Theme.viewWidth = stage.width
    Component.onDestruction: Theme.viewWidth = 0

    readonly property MockLogos logos: DesignTeamLogos {}

    ChatView {
        id: view
        anchors.fill: parent
    }

    Shot {
        id: shot
        name: "view-phone-sending-exhausted"
        target: stage
        setup: () => {
            const b = stage.logos.backend;
            b.sending = {
                available: false,
                reason: "rate_limit_exhausted"
            };
            b.receiving = {
                available: true
            };
            b.rateLimitManagerReady = true;
            b.sendingResumesAt = "14:30";
            b.currentDisplayName = "Saro";
            b.currentPeerLabel = "a1b2c3d4";
            b.currentAvatarInitials = "a1";
            b.currentAvatarRamp = 1;
            b.selectConversation("c1");
            shot.findChild(view, "composer").text = "The notes are ready";
        }
    }
}
