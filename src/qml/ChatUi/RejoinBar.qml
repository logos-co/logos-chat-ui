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
    // Where bringing it back in stands: "" (not asked), "waiting",
    // "unanswered" or "backIn".
    property string rejoin: ""

    signal rejoinRequested
    signal dismissed

    readonly property bool waiting: root.needsRepair && root.rejoin === "waiting"
    readonly property bool backIn: !root.needsRepair && root.rejoin === "backIn"
    readonly property color accent: root.backIn ? Theme.palette.success : Theme.palette.warning

    visible: root.needsRepair || root.backIn
    implicitHeight: row.implicitHeight + 2 * Theme.spacing.small
    radius: Theme.spacing.radiusLarge
    color: root.waiting ? Theme.palette.backgroundSecondary : Qt.tint(Theme.palette.background, Theme.colors.getColor(root.accent, 0.10))
    border.width: 1
    border.color: root.waiting ? Theme.palette.borderHairline : Theme.colors.getColor(root.accent, 0.35)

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
            visible: !root.waiting
            implicitWidth: 8
            implicitHeight: 8
            radius: 4
            color: root.accent
        }

        LogosSpinner {
            visible: root.waiting
            running: root.waiting
            implicitWidth: 14
            implicitHeight: 14
            ringColor: Theme.palette.textSecondary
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
                    switch (root.rejoin) {
                    case "waiting":
                        //: Title of the bar while a member is asked to bring this installation back into a group
                        return qsTr("Asked a member to bring you back in");
                    case "unanswered":
                        return qsTr("No one answered");
                    default:
                        //: Title of the bar over the messages of a conversation this installation is out of sync with
                        return root.isGroup ? qsTr("You're out of sync with this group") : qsTr("You're out of sync with this chat");
                    }
                }
                color: Theme.palette.text
                font.pixelSize: Theme.typography.secondaryText
                wrapMode: Text.WordWrap
            }

            LogosText {
                objectName: "rejoinDetail"
                Layout.fillWidth: true
                text: {
                    if (root.backIn)
                        return qsTr("Messages sent while you were out of sync may be missing.");
                    switch (root.rejoin) {
                    case "waiting":
                        return qsTr("This can take up to 6 minutes.");
                    case "unanswered":
                        return qsTr("Rejoin again to ask another member.");
                    default:
                        return qsTr("You and some members can't see each other's messages.");
                    }
                }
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
            enabled: !root.waiting
            variant: root.waiting ? LogosButton.Variant.Secondary : LogosButton.Variant.Primary
            //: Button that asks a conversation's members to bring this installation back in; "Waiting…" while they are asked
            text: root.waiting ? qsTr("Waiting…") : root.isGroup ? qsTr("Rejoin group") : qsTr("Rejoin chat")
            radius: Theme.spacing.radiusLarge
            onClicked: root.rejoinRequested()

            Binding {
                target: rejoinButton.labelItem
                property: "color"
                when: !root.waiting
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
