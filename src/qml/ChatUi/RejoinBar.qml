import QtQuick
import QtQuick.Layouts

import Logos.Theme
import Logos.Controls
import Logos.Icons

// Where the composer stands while this installation is out of sync with a
// group, and above it once it is back in: what happened, and the one action
// that brings it back. Data in via properties, intent out via signals.
Rectangle {
    id: root

    // Out of sync with the group's other members.
    property bool forked: false
    // Where bringing it back in stands: "" (not asked), "waiting",
    // "unanswered", "noOneToAsk" or "backIn".
    property string rejoin: ""

    signal rejoinRequested
    signal dismissed

    readonly property bool waiting: root.forked && root.rejoin === "waiting"
    readonly property bool backIn: !root.forked && root.rejoin === "backIn"

    visible: root.forked || root.backIn
    implicitHeight: row.implicitHeight + 2 * Theme.spacing.small
    radius: Theme.spacing.radiusLarge
    color: root.waiting ? Theme.palette.backgroundSecondary : Theme.colors.getColor(Theme.palette.warning, 0.08)
    border.width: 1
    border.color: root.waiting ? Theme.palette.borderHairline : Theme.palette.warningBorder

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.leftMargin: Theme.spacing.medium
        anchors.rightMargin: Theme.spacing.medium
        spacing: Theme.spacing.small

        Rectangle {
            visible: root.forked && !root.waiting
            implicitWidth: 8
            implicitHeight: 8
            radius: 4
            color: Theme.palette.warning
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
                        //: Title of the bar in a group this installation was brought back into
                        return qsTr("You're back in this group");
                    switch (root.rejoin) {
                    case "waiting":
                        //: Title of the bar while a member is asked to bring this installation back into a group
                        return qsTr("Asked a member to bring you back in");
                    case "unanswered":
                        return qsTr("No one answered");
                    case "noOneToAsk":
                        return qsTr("No one can bring you back in yet");
                    default:
                        //: Title of the bar standing in for the composer in a group this installation is out of sync with
                        return qsTr("You're out of sync with this group");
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
                    case "noOneToAsk":
                        return qsTr("Try again in a moment.");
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
            visible: root.forked
            compact: true
            enabled: !root.waiting
            variant: root.waiting ? LogosButton.Variant.Secondary : LogosButton.Variant.Primary
            //: Button that asks a group's members to bring this installation back in; "Waiting…" while they are asked
            text: root.waiting ? qsTr("Waiting…") : qsTr("Rejoin group")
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
            //: Button that dismisses the note that this installation is back in a group
            Accessible.name: qsTr("Dismiss")
            onClicked: root.dismissed()
        }
    }
}
