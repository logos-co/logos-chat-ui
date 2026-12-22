pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import Logos.Theme
import Logos.Controls

// What delivery reports about sending and receiving, value by value under the
// names it uses. A dash is a value it did not report. Standalone.
LogosScrollView {
    id: root

    property string connection: ""
    // As the backend publishes them: `available`, `reason`, `detail`, and for
    // sending `budget`.
    property var sending: ({})
    property var receiving: ({})

    readonly property bool narrow: root.availableWidth < 600
    readonly property var budget: root.sending.budget ?? ({})

    function shown(value) {
        return value === undefined || value === null || value === "" ? "–" : String(value);
    }
    // Unix seconds as an ISO 8601 time in UTC.
    function shownTime(seconds) {
        return seconds ? new Date(seconds * 1000).toISOString().replace(".000Z", "Z") : root.shown();
    }

    component Entry: RowLayout {
        id: entry

        required property string name
        required property string value

        Layout.fillWidth: true
        spacing: Theme.spacing.large

        LogosText {
            Layout.preferredWidth: root.narrow ? 146 : 190
            Layout.alignment: Qt.AlignTop
            text: entry.name
            font.family: Theme.typography.mono
            font.pixelSize: Theme.typography.secondaryText
            color: Theme.palette.textTertiary
        }
        LogosText {
            objectName: entry.name
            Layout.fillWidth: true
            text: entry.value
            textFormat: Text.PlainText
            font.family: Theme.typography.mono
            font.pixelSize: Theme.typography.secondaryText
            color: entry.value === root.shown() ? Theme.palette.textTertiary : Theme.palette.text
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
        }
    }

    // Two columns with the detail under both; narrow, one column with the
    // detail after the reason it explains.
    GridLayout {
        width: root.availableWidth
        columns: root.narrow ? 1 : 2
        uniformCellWidths: true
        columnSpacing: Theme.spacing.large
        rowSpacing: Theme.spacing.small

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: Theme.spacing.small

            Entry {
                name: "connection"
                value: root.shown(root.connection)
            }
            Entry {
                name: "sending.available"
                value: root.shown(root.sending.available)
            }
            Entry {
                name: "sending.reason"
                value: root.shown(root.sending.reason)
            }
        }

        ColumnLayout {
            Layout.row: root.narrow ? 2 : 0
            Layout.column: root.narrow ? 0 : 1
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: Theme.spacing.small

            Entry {
                name: "budget.limit"
                value: root.shown(root.budget.limit)
            }
            Entry {
                name: "budget.remaining"
                value: root.shown(root.budget.remaining)
            }
            Entry {
                name: "budget.resetsAt"
                value: root.shownTime(root.budget.resetsAt)
            }
            Entry {
                name: "receiving.available"
                value: root.shown(root.receiving.available)
            }
            Entry {
                name: "receiving.reason"
                value: root.shown(root.receiving.reason)
            }
        }

        Entry {
            Layout.row: 1
            Layout.column: 0
            Layout.columnSpan: root.narrow ? 1 : 2
            name: "sending.detail"
            value: root.shown(root.sending.detail)
        }
    }
}
