import QtQuick
import Ambrosia 1.0

// AVB Configuration PTP port interval settings sheet matched to macOS 27.3
// AVB Configuration.app/AACManagementPTPPortIntervalWindowController.nib (382x222).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string descriptionText: "Configure gPTP log intervals for the selected port."
    property string announceInterval: "placeholder"
    property string syncInterval: "placeholder"
    property string pDelayInterval: "placeholder"
    property string gptpCapableInterval: "placeholder"
    property bool applyAnnounce: true
    property bool applySync: true
    property bool applyPDelay: true
    property bool applyGptpCapable: true

    signal cancelled()
    signal accepted()

    implicitWidth: 382
    implicitHeight: 222
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 20
        y: 20
        width: 342
        height: 16
        text: root.matchNib ? "Placeholder description" : root.descriptionText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    component IntervalRow: Item {
        property string rowLabel: ""
        property string fieldText: ""
        property bool applyChecked: true
        signal textChangedByUser(string val)
        signal applyToggled()

        x: 0
        width: root.width
        height: 26

        Text {
            x: 18
            y: 5
            width: 177
            height: 16
            text: parent.rowLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 198
            y: 0
            width: 102
            height: 26
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                text: parent.parent.fieldText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.primaryInk
                clip: true
                onTextEdited: parent.parent.textChangedByUser(text)
            }
        }

        Item {
            x: 305
            y: 5
            width: 58
            height: 16

            Rectangle {
                x: 0
                y: 0.5
                width: 15
                height: 15
                radius: 4
                color: parent.parent.applyChecked ? root.chkOnBg : root.chkOffBg

                Canvas {
                    anchors.fill: parent
                    visible: parent.parent.parent.applyChecked
                    property color strokeInk: root.chkInk
                    onStrokeInkChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = strokeInk
                        ctx.lineWidth = 1.85
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(3.8, 8.0)
                        ctx.lineTo(6.4, 10.8)
                        ctx.lineTo(11.3, 4.3)
                        ctx.stroke()
                    }
                }
            }

            Text {
                x: 22
                y: 0
                height: 16
                text: "Apply"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.primaryInk
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: parent.parent.applyToggled()
            }
        }
    }

    IntervalRow {
        y: 43
        rowLabel: "Log Announce Interval:"
        fieldText: root.announceInterval
        applyChecked: root.applyAnnounce
        onTextChangedByUser: function(v) { root.announceInterval = v }
        onApplyToggled: root.applyAnnounce = !root.applyAnnounce
    }

    IntervalRow {
        y: 73
        rowLabel: "Log Sync Interval:"
        fieldText: root.syncInterval
        applyChecked: root.applySync
        onTextChangedByUser: function(v) { root.syncInterval = v }
        onApplyToggled: root.applySync = !root.applySync
    }

    IntervalRow {
        y: 103
        rowLabel: "Log pDelay Request Interval:"
        fieldText: root.pDelayInterval
        applyChecked: root.applyPDelay
        onTextChangedByUser: function(v) { root.pDelayInterval = v }
        onApplyToggled: root.applyPDelay = !root.applyPDelay
    }

    IntervalRow {
        y: 133
        rowLabel: "Log gPTP Capable Interval:"
        fieldText: root.gptpCapableInterval
        applyChecked: root.applyGptpCapable
        onTextChangedByUser: function(v) { root.gptpCapableInterval = v }
        onApplyToggled: root.applyGptpCapable = !root.applyGptpCapable
    }

    Rectangle {
        x: 243
        y: 178
        width: 66
        height: 24
        radius: 6
        color: cancelMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 321
        y: 178
        width: 41
        height: 24
        radius: 6
        color: okMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Ok"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
