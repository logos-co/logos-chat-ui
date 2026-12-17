import QtQuick
import QtQuick.Layouts

import Logos.Theme
import Logos.Controls

// One message in a thread: a bubble on the right for this account, on the left
// for everyone else, headed by the sender's avatar and name where a run of
// theirs begins, and by the date where the day changes. Roles bind by name.
Item {
    id: root

    required property string content
    required property bool isMe
    // Clock time for the bubble, formatted by the model.
    required property string timeDisplay
    required property string sender
    // The name the sender's account set; empty when it set none.
    required property string senderName
    // Avatar identity for the sender, computed by the model.
    required property string avatarInitials
    required property int avatarRamp
    // Whether the thread is a group; drives the sender label on incoming messages.
    property bool groupContext: false
    // A Fileverse join line's id (test build), empty for any other message.
    readonly property string fileverseJoinId: {
        const i = root.content.indexOf("fileverse-doc:");
        return i < 0 ? "" : root.content.substring(i + 14).trim().split(/\s/)[0];
    }
    // The document's title, from a join line "📄 <title> — open in Fileverse: …".
    readonly property string fileverseTitle: {
        const m = root.content.match(/^📄 (.*) — open in Fileverse:/);
        return m ? m[1] : "";
    }
    signal fileverseJoinRequested(string joinId, string title)
    // Neighbour-derived roles: suppress a repeated sender label within a run of
    // messages, and head a new calendar day with a separator above the bubble.
    required property bool sameSenderAsPrevious
    required property bool showDaySeparator
    required property string dayLabel
    // Another member received this message, which this account sent.
    required property bool delivered
    // Whether the thread reports deliveries, as only GroupV3 does; ticks this
    // account's messages when it does.
    property bool tracksDelivery: false

    // Where a run of someone else's messages begins: the one row in it that
    // carries their face and name.
    readonly property bool startsRun: !root.isMe && !root.sameSenderAsPrevious
    readonly property bool showSender: root.groupContext && root.startsRun
    // What a copy of this message takes: the selection when the user made one,
    // else the whole message.
    readonly property string copyText: contentText.selectedText !== "" ? contentText.selectedText : root.content

    // The gutter an incoming bubble is inset by, whether or not this row is the
    // one carrying the avatar.
    readonly property int gutter: 28 + Theme.spacing.small

    // Emitted on a right-click, so the thread can offer its message actions.
    signal contextMenuRequested(string text)

    implicitWidth: 200
    implicitHeight: bubble.y + bubble.height

    Accessible.role: Accessible.StaticText
    Accessible.name: root.content
    Accessible.description: qsTr("%1, %2").arg(root.senderName !== "" ? root.senderName + " " + root.sender : root.sender).arg(timeText.text)

    Item {
        id: daySeparator
        y: 0
        width: root.width
        visible: root.showDaySeparator
        height: root.showDaySeparator ? dayChip.implicitHeight + 2 * Theme.spacing.small : 0

        DayChip {
            id: dayChip
            anchors.centerIn: parent
            text: root.dayLabel
        }
    }

    // A long name elides before the address it sits beside: an account picks
    // its name, not its address.
    RowLayout {
        id: senderLabel
        objectName: "senderLabel"
        y: daySeparator.height
        visible: root.showSender
        anchors.left: parent.left
        anchors.leftMargin: Theme.spacing.xlarge + root.gutter
        anchors.right: parent.right
        anchors.rightMargin: Theme.spacing.xlarge
        spacing: Theme.spacing.tiny

        LogosText {
            objectName: "senderNameText"
            visible: root.senderName !== ""
            text: root.senderName
            textFormat: Text.PlainText
            // The sender's own colour, taken from the ramp their avatar is drawn
            // in, so a name and a face read as the same person.
            color: ChatTheme.avatarRampLeads[root.avatarRamp]
            font.pixelSize: Theme.typography.secondaryText
            font.weight: Theme.typography.weightMedium
            elide: Text.ElideRight
            Layout.fillWidth: true
            // Rounded up: the layout hands out whole pixels, and a text a fraction short elides.
            Layout.maximumWidth: Math.ceil(implicitWidth)
        }

        LogosText {
            objectName: "senderAddressText"
            text: root.sender
            textFormat: Text.PlainText
            color: root.senderName !== "" ? Theme.palette.textTertiary : ChatTheme.avatarRampLeads[root.avatarRamp]
            font.family: Theme.typography.mono
            font.pixelSize: Theme.typography.secondaryText
            font.weight: root.senderName !== "" ? Theme.typography.weightRegular : Theme.typography.weightMedium
            Layout.alignment: Qt.AlignBaseline
            Layout.minimumWidth: implicitWidth
            Layout.fillWidth: true
        }
    }

    Avatar {
        // Bottom-aligned with the bubble, so a run reads as hanging off one face.
        y: bubble.y + bubble.height - height
        anchors.left: parent.left
        anchors.leftMargin: Theme.spacing.xlarge
        visible: root.startsRun
        size: 28
        initials: root.avatarInitials
        ramp: root.avatarRamp
    }

    Rectangle {
        id: bubble
        objectName: "bubble"
        y: root.showSender ? senderLabel.y + senderLabel.height + Theme.spacing.tiny : daySeparator.height
        // Placed by x, not anchors: a row reused for the other sender flips
        // isMe, and anchors swapped by a binding leave the bubble stretched.
        x: root.isMe ? root.width - width - Theme.spacing.xlarge : Theme.spacing.xlarge + root.gutter

        // Grow to the wider of the content and the timestamp (a short message
        // must not leave the time outside the bubble), capped at 70% of the row.
        width: Math.min(Math.max(contentText.implicitWidth, timeText.implicitWidth + (ticks.visible ? ticks.implicitWidth + Theme.spacing.tiny : 0)) + 2 * Theme.spacing.medium, root.width * 0.7)
        height: contentText.implicitHeight + timeText.implicitHeight + 2 * Theme.spacing.small + Theme.spacing.tiny
        radius: Theme.spacing.radiusXlarge
        // The corner nearest its sender is squared off, so a bubble points at
        // the side it came from, and a run's later bubbles square off at the top
        // to read as one block.
        bottomLeftRadius: root.isMe ? radius : Theme.spacing.radiusSmall
        bottomRightRadius: root.isMe ? Theme.spacing.radiusSmall : radius
        topLeftRadius: !root.isMe && !root.startsRun ? Theme.spacing.radiusSmall : radius
        color: root.isMe ? ChatTheme.bubbleOwn : ChatTheme.bubblePeer
        border.width: root.isMe ? 0 : 1
        border.color: Theme.palette.borderSubtle

        TapHandler {
            acceptedButtons: Qt.RightButton
            onTapped: root.contextMenuRequested(root.copyText)
        }

        Column {
            anchors.fill: parent
            anchors.leftMargin: Theme.spacing.medium
            anchors.rightMargin: Theme.spacing.medium
            anchors.topMargin: Theme.spacing.small
            anchors.bottomMargin: Theme.spacing.small
            spacing: Theme.spacing.tiny

            SelectableText {
                id: contentText
                objectName: "messageText"
                width: parent.width
                text: root.content
                color: root.isMe ? ChatTheme.bubbleOwnText : ChatTheme.bubblePeerText
                selectionColor: root.isMe ? ChatTheme.bubbleOwnSelection : ChatTheme.bubblePeerSelection
                selectedTextColor: root.isMe ? ChatTheme.bubbleOwnSelectedText : ChatTheme.bubblePeerSelectedText
                font.pixelSize: Theme.typography.primaryText
            }

            LogosButton {
                objectName: "messageOpenInFileverse"
                visible: root.fileverseJoinId !== ""
                implicitHeight: 30
                text: qsTr("Open in Fileverse")
                onClicked: root.fileverseJoinRequested(root.fileverseJoinId, root.fileverseTitle)
            }

            RowLayout {
                width: parent.width
                spacing: Theme.spacing.tiny

                LogosText {
                    id: timeText
                    text: root.timeDisplay
                    color: root.isMe ? Theme.colors.getColor(ChatTheme.bubbleOwnText, 0.5) : Theme.palette.textTertiary
                    font.family: Theme.typography.mono
                    font.pixelSize: Theme.typography.secondaryText
                    horizontalAlignment: root.isMe ? Text.AlignRight : Text.AlignLeft
                    Layout.fillWidth: true
                }

                DeliveryTicks {
                    id: ticks
                    objectName: "deliveryTicks"
                    visible: root.isMe && root.tracksDelivery
                    delivered: root.delivered
                    color: timeText.color
                    Layout.alignment: Qt.AlignVCenter
                }
            }
        }
    }
}
