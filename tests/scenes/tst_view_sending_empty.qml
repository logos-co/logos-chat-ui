import QtQuick

import Logos.ChatBackend
import ChatUiScenes

import "../../src/qml"

// No conversations and the message limit reached, while the rate limit manager is
// open.
Item {
    id: stage
    width: 1024
    height: 768

    readonly property MockLogos logos: MockLogos {
        backend.chatStatus: ChatBackend.Online
        backend.myAddress: "0fa3867b89b7e34d40123456789abcdef0123456789abcd77013cb70f90dc3cb"
        backend.myLabel: "0fa3867b"
        backend.myInitials: "0f"
    }

    ChatView {
        id: view
        anchors.fill: parent
    }

    Shot {
        id: shot
        name: "view-sending-empty"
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
            b.rateLimitManagerRequest = ChatBackend.ManagerWaiting;
        }
    }
}
