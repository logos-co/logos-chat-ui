import QtQuick
import QtQuick.Layouts

import Logos.Theme
import Logos.Controls
import Logos.Icons
import Logos.Layouts

// The open conversation's identity above its thread: its avatar, its name, one
// line of description, who is in it, and the toggle for the rest of its facts.
// Data in via properties, intent out via detailsToggled. Standalone.
Rectangle {
    id: root

    required property string title
    // The peer's short address, after the title; empty for a group.
    property string titleLabel: ""
    // One line under the title; empty for a conversation without one.
    property string description: ""
    required property bool isGroup
    required property string avatarInitials
    required property int avatarRamp
    // The roster behind the facepile; omitted for a conversation with no group.
    property var memberModel: null
    property int memberCount: 0
    // Whether the details panel this toggle opens is showing.
    property bool detailsShown: false
    // Whether ‹ shows, for a thread that is a page over the conversations.
    property bool canGoBack: false

    signal detailsToggled
    // Open this group in an app that adopts group chats (the chat.group.open intent; test build).
    signal openInAppRequested
    signal backRequested

    implicitWidth: 400
    implicitHeight: Math.max(76, layout.implicitHeight + 2 * Theme.spacing.medium)
    color: "transparent"
    clip: true

    LogosItemLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: root.canGoBack ? Theme.spacing.small : Theme.spacing.xlarge
        anchors.rightMargin: Theme.spacing.xlarge

        leading: [
            ChatIconButton {
                id: backButton
                objectName: "threadBackButton"
                visible: root.canGoBack
                flat: true
                iconSource: LogosIcons.back
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Back")
                onClicked: root.backRequested()
            },
            Avatar {
                initials: root.avatarInitials
                ramp: root.avatarRamp
                isGroup: root.isGroup
            }
        ]

        ColumnLayout {
            // With only the title showing, the column's own maximum would be the
            // title's width, and the line would spread the slack around it.
            Layout.maximumWidth: Number.POSITIVE_INFINITY
            spacing: 2

            RowLayout {
                spacing: Theme.spacing.small
                Layout.fillWidth: true

                LogosText {
                    objectName: "threadTitle"
                    text: root.title
                    textFormat: Text.PlainText
                    color: Theme.palette.text
                    font.pixelSize: Theme.typography.subtitleText
                    font.weight: Theme.typography.weightBold
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                    // Rounded up: the layout hands out whole pixels, and a text a fraction short elides.
                    Layout.maximumWidth: Math.ceil(implicitWidth)
                }

                LogosText {
                    objectName: "threadTitleLabel"
                    visible: root.titleLabel !== "" && root.titleLabel !== root.title
                    text: root.titleLabel
                    textFormat: Text.PlainText
                    color: Theme.palette.textTertiary
                    font.family: Theme.typography.mono
                    font.pixelSize: Theme.typography.secondaryText
                    Layout.alignment: Qt.AlignBaseline
                    Layout.fillWidth: true
                }
            }

            LogosText {
                id: descriptionText
                objectName: "threadDescription"
                visible: root.description !== ""
                // One line, whatever its length: the thread below is what the
                // window is for.
                text: root.description
                textFormat: Text.PlainText
                color: Theme.palette.textTertiary
                font.pixelSize: Theme.typography.secondaryText
                maximumLineCount: 1
                elide: Text.ElideRight
                Layout.fillWidth: true

                HoverHandler {
                    id: descriptionHover
                }
                // Only worth a tooltip when there is more of it to show.
                LogosToolTip {
                    text: root.description
                    placement: LogosToolTip.Bottom
                    visible: descriptionHover.hovered && descriptionText.truncated
                }
            }
        }

        meta: Facepile {
            visible: root.isGroup && root.memberCount > 0
            memberModel: root.memberModel
            memberCount: root.memberCount
            ringColor: Theme.palette.background
        }

        trailing: Row {
          spacing: Theme.spacing.small
          LogosButton {
            objectName: "openInAppButton"
            visible: root.isGroup
            implicitHeight: 32
            text: qsTr("Open in…")
            onClicked: root.openInAppRequested()
          }
          ChatIconButton {
            id: detailsButton
            objectName: "detailsButton"
            lit: root.detailsShown
            iconSource: Qt.resolvedUrl("icons/info.png")
            Accessible.role: Accessible.Button
            //: Button that shows the conversation's details
            Accessible.name: qsTr("Details")
            onClicked: root.detailsToggled()

            LogosToolTip {
                text: qsTr("Details")
                placement: LogosToolTip.Bottom
                visible: detailsButton.hovered
            }
          }
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.palette.borderSubtle
    }
}
