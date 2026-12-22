import QtQuick

import Logos.ChatBackend
import Logos.Theme
import ChatUiScenes

import "../../src/qml"

// At a phone's width: no peers.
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
        name: "view-phone-offline"
        target: stage
        setup: () => {
            const b = stage.logos.backend;
            b.chatStatus = ChatBackend.Offline;
            b.sending = {
                available: false,
                reason: "no_peers"
            };
            b.receiving = {
                available: false,
                reason: "no_peers"
            };
        }
    }
}
