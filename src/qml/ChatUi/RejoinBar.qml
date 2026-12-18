import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import Logos.Theme
import Logos.Controls
import Logos.Icons

// Pinned over the top of the messages while this installation is out of sync
// with a conversation, and once it is back in: what happened, and the one
// action that brings it back. Data in via properties, intent out via signals.
Rectangle {
    id: root

    // Out of sync with the conversation's other members.
    property bool needsRepair: false
    // A group, not a direct conversation; names which one in the copy.
    property bool isGroup: true
    // Brought back in since it last needed repair.
    property bool rejoined: false

    signal rejoinRequested
    signal dismissed

    readonly property bool backIn: !root.needsRepair && root.rejoined
    readonly property color accent: root.backIn ? Theme.palette.success : Theme.palette.warning

    visible: root.needsRepair || root.backIn
    implicitHeight: row.implicitHeight + 2 * Theme.spacing.small
    radius: Theme.spacing.radiusLarge
    color: Qt.tint(Theme.palette.background, Theme.colors.getColor(root.accent, 0.10))
    border.width: 1
    border.color: Theme.colors.getColor(root.accent, 0.35)

    RectangularShadow {
        objectName: "rejoinShadow"
        anchors.fill: parent
        z: -1
        offset: Qt.vector2d(0, 4)
        blur: 16
        radius: root.radius
        color: Qt.rgba(0, 0, 0, 0.45)
    }

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.leftMargin: Theme.spacing.medium
        anchors.rightMargin: Theme.spacing.medium
        spacing: Theme.spacing.small

        Rectangle {
            objectName: "rejoinDot"
            implicitWidth: 8
            implicitHeight: 8
            radius: 4
            color: root.accent
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            LogosText {
                objectName: "rejoinTitle"
                Layout.fillWidth: true
                text: {
                    if (root.backIn)
                        //: Title of the bar in a conversation this installation was brought back into
                        return root.isGroup ? qsTr("You're back in this group") : qsTr("You're back in this chat");
                    //: Title of the bar over the messages of a conversation this installation is out of sync with
                    return root.isGroup ? qsTr("You're out of sync with this group") : qsTr("You're out of sync with this chat");
                }
                color: Theme.palette.text
                font.pixelSize: Theme.typography.secondaryText
                wrapMode: Text.WordWrap
            }

            LogosText {
                objectName: "rejoinDetail"
                Layout.fillWidth: true
                text: root.backIn ? qsTr("Messages sent while you were out of sync may be missing.") : qsTr("You and some members can't see each other's messages.")
                color: Theme.palette.textSecondary
                font.pixelSize: Theme.typography.secondaryText
                wrapMode: Text.WordWrap
            }
        }

        LogosButton {
            id: rejoinButton
            objectName: "rejoinButton"
            visible: root.needsRepair
            compact: true
            variant: LogosButton.Variant.Primary
            //: Button that asks to bring this installation back into a conversation it is out of sync with
            text: root.isGroup ? qsTr("Rejoin group") : qsTr("Rejoin chat")
            radius: Theme.spacing.radiusLarge
            onClicked: root.rejoinRequested()

            Binding {
                target: rejoinButton.labelItem
                property: "color"
                value: Theme.palette.backgroundBlack
            }
        }

        LogosIconButton {
            objectName: "rejoinDismissButton"
            visible: root.backIn
            flat: true
            iconSource: LogosIcons.close
            iconColor: Theme.palette.textSecondary
            Accessible.role: Accessible.Button
            //: Button that dismisses the note that this installation is back in a conversation
            Accessible.name: qsTr("Dismiss")
            onClicked: root.dismissed()
        }
    }
}
