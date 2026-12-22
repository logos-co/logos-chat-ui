import QtQuick

import Logos.ChatBackend
import ChatUiScenes

import "../../src/qml"

// The developer tools on Delivery, with rate limiting broken and a long account
// of it.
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
        name: "view-devtools-delivery"
        target: stage
        setup: () => {
            const b = stage.logos.backend;
            b.sending = {
                available: false,
                reason: "rate_limit_failed",
                detail: "request failed: upstream returned an unexpected response (execution error: code 4182207, state not available); retry 3/10 scheduled; attempt_index=0 limit=100 window_sec=600; previous error: timeout waiting for response after 120s",
                budget: {
                    limit: 100,
                    remaining: 37
                }
            };
            b.receiving = {
                available: false,
                reason: "rate_limit_failed"
            };
            b.rateLimitManagerReady = true;
            b.currentDisplayName = "Saro";
            b.currentPeerLabel = "a1b2c3d4";
            b.currentAvatarInitials = "a1";
            b.currentAvatarRamp = 1;
            b.selectConversation("c1");
            shot.findChild(view, "devtoolsTabBar").currentIndex = 2;
            view.toggleDevtools();
        }
    }
}
