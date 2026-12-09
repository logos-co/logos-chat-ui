import QtQuick

import Logos.ChatBackend
import Logos.Theme
import ChatUiScenes

import "../../src/qml"

// At a phone's width: the conversations are the page.
Item {
    id: stage
    width: 390
    height: 844

    // The host tells the theme how wide the view is.
    Component.onCompleted: Theme.viewWidth = stage.width
    Component.onDestruction: Theme.viewWidth = 0

    readonly property DesignTeamLogos logos: DesignTeamLogos {}

    ChatView {
        anchors.fill: parent
    }

    Shot {
        name: "view-phone-list"
        target: stage
    }
}
