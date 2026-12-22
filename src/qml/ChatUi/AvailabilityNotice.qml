import QtQuick
import QtQuick.Layouts

import Logos.Theme
import Logos.Controls
import Logos.Icons

// Says at the top of the view why this installation cannot send or receive, and
// offers the rate limit manager when rate limiting is why. It stands while that
// lasts; once sending works again it says so until closed. Data in via
// properties, intent out via signals; standalone.
Rectangle {
    id: root

    // Delivery's node runs, so what it reports about sending is current.
    property bool running: true
    // Whether this installation can send and receive, and why not, as the
    // backend publishes them: `available` and `reason`.
    property var sending: ({})
    property var receiving: ({})
    // When a spent message limit is renewed, as a clock time; empty while
    // unknown.
    property string resumesAt: ""

    // The rate limit manager can be asked for.
    property bool managerReady: false
    // What became of the last request for it: still open, never opened, or
    // opened without an answer.
    property bool managerWaiting: false
    property bool managerNotOpened: false
    property bool managerNotAnswered: false

    signal managerRequested

    readonly property bool sendingOff: root.running && root.sending.available === false
    readonly property bool receivingOff: root.running && root.receiving.available === false
    readonly property string reason: root.sending.reason ?? ""
    readonly property bool rateLimited: root.sendingOff && root.reason.startsWith("rate_limit_")

    // Which notice shows: "offline", "pending", "action", "exhausted", "failed"
    // or "available"; empty for none.
    readonly property string kind: {
        if (root.sendingOff)
            return ({
                    no_peers: "offline",
                    rate_limit_pending: "pending",
                    rate_limit_action_required: "action",
                    rate_limit_exhausted: "exhausted"
                })[root.reason] ?? "failed";
        if (root.receivingOff)
            return root.receiving.reason === "no_peers" ? "offline" : "failed";
        return root.running && d.sendingWasOff ? "available" : "";
    }

    readonly property string title: {
        switch (root.kind) {
        case "offline":
            return qsTr("You're offline");
        case "pending":
            return qsTr("Getting ready to send messages");
        case "action":
            return qsTr("Action needed to send messages");
        case "exhausted":
            return qsTr("Message limit reached");
        case "available":
            return qsTr("You can send messages again");
        case "failed":
            if (!root.sendingOff)
                return qsTr("Can't receive messages");
            return root.receivingOff ? qsTr("Can't send or receive messages") : qsTr("Can't send messages");
        default:
            return "";
        }
    }

    readonly property string detail: {
        if (root.rateLimited && root.managerWaiting)
            return qsTr("Continue in the rate limit manager.");
        if (root.rateLimited && root.managerNotOpened)
            return qsTr("Couldn't open the rate limit manager. Check that it's installed and allowed.");
        if (root.rateLimited && root.managerNotAnswered)
            return qsTr("The rate limit manager didn't respond. Try again.");
        switch (root.kind) {
        case "offline":
            return qsTr("You can't send or receive messages.");
        case "pending":
            return qsTr("This can take a while.");
        case "action":
            return qsTr("Open the rate limit manager to continue.");
        case "exhausted":
            //: %1 is a clock time, as 14:30
            return root.resumesAt !== "" ? qsTr("Sending resumes at %1.").arg(root.resumesAt) : qsTr("Sending resumes automatically.");
        case "failed":
            if (!root.sendingOff)
                return qsTr("You can still send messages.");
            return root.rateLimited ? qsTr("Something went wrong with rate limiting.") : qsTr("Something went wrong.");
        default:
            return "";
        }
    }

    onSendingOffChanged: d.noteSendingOff()
    Component.onCompleted: d.noteSendingOff()

    QtObject {
        id: d

        // Sending was off since the user last closed the notice.
        property bool sendingWasOff: false
        readonly property bool phone: Theme.viewClass === "phone"

        // The kind's colour; a neutral notice has none.
        readonly property bool neutral: !["action", "failed", "available"].includes(root.kind)
        readonly property color accent: root.kind === "failed" ? Theme.palette.error : root.kind === "available" ? Theme.palette.success : Theme.palette.warning
        readonly property color iconColor: d.neutral ? Theme.palette.textSecondary : root.kind === "failed" ? ChatTheme.errorSoft : d.accent
        readonly property url icon: {
            switch (root.kind) {
            case "offline":
                return Qt.resolvedUrl("icons/offline.png");
            case "action":
                return Qt.resolvedUrl("icons/warning.png");
            case "exhausted":
                return Qt.resolvedUrl("icons/clock.png");
            case "failed":
                return Qt.resolvedUrl("icons/failed.png");
            case "available":
                return Qt.resolvedUrl("icons/check.png");
            default:
                return "";
            }
        }

        function noteSendingOff() {
            if (root.sendingOff)
                d.sendingWasOff = true;
        }
    }

    visible: root.kind !== ""
    implicitWidth: 400
    implicitHeight: layout.implicitHeight + 2 * 10
    radius: Theme.spacing.radiusLarge
    color: d.neutral ? Theme.palette.backgroundSecondary : Qt.tint(Theme.palette.backgroundTertiary, Theme.colors.getColor(d.accent, 0.10))
    border.width: 1
    border.color: d.neutral ? Theme.palette.borderHairline : Theme.colors.getColor(d.accent, root.kind === "failed" ? 0.45 : 0.35)

    Accessible.role: Accessible.AlertMessage
    Accessible.name: root.title
    Accessible.description: root.detail

    // One line, with the button at its end; on a phone the button takes a line
    // of its own.
    GridLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Theme.spacing.medium
        anchors.rightMargin: Theme.spacing.medium
        columns: d.phone ? 2 : 4
        columnSpacing: 10
        rowSpacing: 10

        Item {
            Layout.alignment: d.phone ? Qt.AlignTop : Qt.AlignVCenter
            implicitWidth: 16
            implicitHeight: 16

            LogosIcon {
                objectName: "availabilityIcon"
                anchors.fill: parent
                visible: root.kind !== "pending"
                source: d.icon
                color: d.iconColor
            }
            LogosSpinner {
                objectName: "availabilitySpinner"
                anchors.centerIn: parent
                width: 14
                height: 14
                visible: root.kind === "pending"
                running: visible
                thickness: 1
                dotSize: 4
                ringColor: Theme.palette.textSecondary
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            LogosText {
                objectName: "availabilityTitle"
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: 13
                font.weight: Theme.typography.weightMedium
                wrapMode: Text.WordWrap
            }
            LogosText {
                objectName: "availabilityDetail"
                Layout.fillWidth: true
                visible: text !== ""
                text: root.detail
                color: root.managerNotOpened || root.managerNotAnswered ? Theme.palette.warning : Theme.palette.textSecondary
                font.pixelSize: Theme.typography.secondaryText
                wrapMode: Text.WordWrap
            }
        }

        LogosButton {
            id: managerButton
            objectName: "openRateLimitManagerButton"
            Layout.columnSpan: d.phone ? 2 : 1
            Layout.fillWidth: d.phone
            visible: root.rateLimited
            enabled: root.managerReady && !root.managerWaiting
            compact: true
            variant: root.kind === "action" ? LogosButton.Variant.Primary : LogosButton.Variant.Secondary
            //: Button that opens the app managing how many messages may be sent; "Waiting…" while that app is open
            text: root.managerWaiting ? qsTr("Waiting…") : qsTr("Open rate limit manager")
            radius: Theme.spacing.radiusLarge
            font.pixelSize: 13
            // Room for the spinner beside the label.
            leftPadding: 14 + (root.managerWaiting ? managerSpinner.width + Theme.spacing.small : 0)
            rightPadding: 14
            onClicked: root.managerRequested()

            // The design system's label is white whatever the fill, and its
            // secondary fill is the neutral notice's own.
            Binding {
                target: managerButton.labelItem
                property: "color"
                value: !managerButton.enabled ? Theme.palette.textSecondary : root.kind === "action" ? Theme.palette.backgroundBlack : Theme.palette.text
            }
            Binding {
                target: managerButton.backgroundItem
                property: "color"
                when: managerButton.enabled && root.kind !== "action"
                value: managerButton.isActive ? Theme.palette.surfaceInteractiveHover : Theme.palette.surface
            }
            Binding {
                target: managerButton.backgroundItem
                property: "border.color"
                value: "transparent"
            }

            LogosSpinner {
                id: managerSpinner
                objectName: "managerSpinner"
                anchors.verticalCenter: parent.verticalCenter
                x: managerButton.leftPadding + (managerButton.availableWidth - managerButton.labelItem.contentWidth) / 2 - width - Theme.spacing.small
                width: 14
                height: 14
                visible: root.managerWaiting
                running: visible
                thickness: 1
                dotSize: 4
                ringColor: Theme.palette.textSecondary
            }
        }

        LogosIconButton {
            objectName: "availabilityDismissButton"
            visible: root.kind === "available"
            flat: true
            size: 28
            iconSize: 12
            iconSource: LogosIcons.close
            iconColor: Theme.palette.textSecondary
            Accessible.role: Accessible.Button
            //: Button that closes the note that messages can be sent again
            Accessible.name: qsTr("Dismiss")
            onClicked: d.sendingWasOff = false
        }
    }
}
