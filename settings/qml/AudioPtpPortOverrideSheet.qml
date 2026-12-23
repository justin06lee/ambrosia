// AudioPtpPortOverrideSheet.qml — PTP port behavior override configuration sheet
// Reference: macOS 27 AACManagementPTPPortOverrideWindowController-win-461x206 (565x296)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 565
    implicitHeight: 296
    width: implicitWidth
    height: implicitHeight

    property var fieldValues: ["", "", "", ""]
    property string desiredState: ""
    property var desiredStateOptions: ["Master", "Slave", "Passive", "Disabled"]
    property bool computeMeanLinkDelay: false
    property bool computeNeighborRateRatio: false
    property var overrides: [false, false, false, false, false, false, false]
    property var applies: [false, false, false, false, false, false, false]
    property bool okEnabled: false

    signal cancelled()
    signal accepted()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color controlBg: dark ? "#353333" : "#ebebeb"
    readonly property color controlPressedBg: dark ? "#484747" : "#dfdfdf"
    readonly property color controlText: dark ? "#e0e0e0" : "#242424"
    readonly property color disabledBtnBg: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disabledBtnText: dark ? "#616060" : "#b6b6b6"
    readonly property color chkBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkCheckedBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTickColor: dark ? "#e3e2e2" : "#212121"
    readonly property color chkLabelColor: dark ? "#dedddd" : "#272727"
    readonly property color chevronColor: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: desiredChevron.requestPaint()

    function toggleFlag(arrName, idx) {
        var next = (arrName === "overrides" ? root.overrides : root.applies).slice()
        next[idx] = !next[idx]
        if (arrName === "overrides") root.overrides = next
        else root.applies = next
        root.okEnabled = true
    }

    component CheckBoxCell: Rectangle {
        id: box
        property bool checked: false
        signal toggled()
        width: 16
        height: 16
        radius: 4
        color: box.checked ? root.chkCheckedBg : root.chkBg

        Canvas {
            id: tick
            anchors.fill: parent
            visible: box.checked
            property bool dk: root.dark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chkTickColor
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.0); ctx.lineTo(12.2, 5.0)
                ctx.stroke()
            }
        }

        Connections {
            target: box
            function onCheckedChanged() { tick.requestPaint() }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: box.toggled()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        text: "Set behavior overrides of the PTP Port"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    // Rows 0..3: TextField rows
    Repeater {
        model: [
            { label: "Log Announce Interval:", y: 43, cy: 48 },
            { label: "Log Sync Interval:", y: 73, cy: 78 },
            { label: "Log pDelay Request Interval:", y: 103, cy: 108 },
            { label: "Log gPTP Capable Interval:", y: 133, cy: 138 }
        ]
        delegate: Item {
            required property var modelData
            required property int index
            width: root.width
            height: 26
            y: modelData.y

            Text {
                x: 0
                y: 5
                width: 192
                horizontalAlignment: Text.AlignRight
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.textColor
            }

            Rectangle {
                x: 198
                y: 0
                width: 204.5
                height: 26
                radius: 6
                color: root.fieldBg
                border.width: 1
                border.color: root.fieldBorder

                TextInput {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.fieldValues[index] || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.textColor
                    clip: true
                    onTextEdited: {
                        var copy = root.fieldValues.slice()
                        copy[index] = text
                        root.fieldValues = copy
                        root.okEnabled = true
                    }
                }
            }

            CheckBoxCell {
                x: 407.5
                y: 5
                checked: root.overrides[index]
                onToggled: root.toggleFlag("overrides", index)
            }

            Text {
                x: 429
                y: 5
                text: "Override"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.chkLabelColor
            }

            CheckBoxCell {
                x: 488
                y: 5
                checked: root.applies[index]
                onToggled: root.toggleFlag("applies", index)
            }

            Text {
                x: 510
                y: 5
                text: "Apply"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.chkLabelColor
            }
        }
    }

    // Row 4: Desired State popup
    Text {
        x: 0
        y: 168
        width: 192
        horizontalAlignment: Text.AlignRight
        text: "Desired State:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    Rectangle {
        x: 199
        y: 164
        width: 202.5
        height: 24
        radius: 6
        color: desiredArea.pressed ? root.controlPressedBg : root.controlBg

        Text {
            x: 10
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: root.desiredState
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: desiredChevron
            x: parent.width - 18
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5); ctx.lineTo(5.0, 1.5); ctx.lineTo(8.0, 4.5)
                ctx.moveTo(2.0, 7.5); ctx.lineTo(5.0, 10.5); ctx.lineTo(8.0, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            id: desiredArea
            anchors.fill: parent
            onClicked: {
                var idx = root.desiredStateOptions.indexOf(root.desiredState)
                root.desiredState = root.desiredStateOptions[(idx + 1) % root.desiredStateOptions.length]
                root.okEnabled = true
            }
        }
    }

    CheckBoxCell { x: 407.5; y: 168; checked: root.overrides[4]; onToggled: root.toggleFlag("overrides", 4) }
    Text { x: 429; y: 168; text: "Override"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }
    CheckBoxCell { x: 488; y: 168; checked: root.applies[4]; onToggled: root.toggleFlag("applies", 4) }
    Text { x: 510; y: 168; text: "Apply"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }

    // Row 5: Compute Mean Link Delay
    CheckBoxCell {
        x: 199
        y: 194
        checked: root.computeMeanLinkDelay
        onToggled: { root.computeMeanLinkDelay = !root.computeMeanLinkDelay; root.okEnabled = true }
    }
    Text { x: 221; y: 194; text: "Compute Mean Link Delay"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }
    CheckBoxCell { x: 407.5; y: 194; checked: root.overrides[5]; onToggled: root.toggleFlag("overrides", 5) }
    Text { x: 429; y: 194; text: "Override"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }
    CheckBoxCell { x: 488; y: 194; checked: root.applies[5]; onToggled: root.toggleFlag("applies", 5) }
    Text { x: 510; y: 194; text: "Apply"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }

    // Row 6: Compute Neighbor Rate Ratio
    CheckBoxCell {
        x: 199
        y: 216
        checked: root.computeNeighborRateRatio
        onToggled: { root.computeNeighborRateRatio = !root.computeNeighborRateRatio; root.okEnabled = true }
    }
    Text { x: 221; y: 216; text: "Compute Neighbor Rate Ratio"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }
    CheckBoxCell { x: 407.5; y: 216; checked: root.overrides[6]; onToggled: root.toggleFlag("overrides", 6) }
    Text { x: 429; y: 216; text: "Override"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }
    CheckBoxCell { x: 488; y: 216; checked: root.applies[6]; onToggled: root.toggleFlag("applies", 6) }
    Text { x: 510; y: 216; text: "Apply"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }

    // Footer buttons: Cancel & Ok
    Rectangle {
        x: 426
        y: 252
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed ? root.controlPressedBg : root.controlBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 504
        y: 252
        width: 41
        height: 24
        radius: 6
        color: root.okEnabled ? (okArea.pressed ? root.controlPressedBg : root.controlBg) : root.disabledBtnBg

        Text {
            anchors.centerIn: parent
            text: "Ok"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.okEnabled ? root.controlText : root.disabledBtnText
        }

        MouseArea {
            id: okArea
            anchors.fill: parent
            enabled: root.okEnabled
            onClicked: root.accepted()
        }
    }
}
