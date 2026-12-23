// AudioPtpPortSettingsSheet.qml — PTP port timing and threshold configuration sheet
// Reference: macOS 27 AACManagementPTPPortInfoWindowController-win-382x206 (596x408)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 596
    implicitHeight: 408
    width: implicitWidth
    height: implicitHeight

    property bool portEnabled: false
    property var timeoutValues: ["", "", "", "", ""]
    property string delayMechanism: ""
    property var delayMechanismOptions: ["P2P", "E2E", "Disabled"]
    property bool initialComputeMeanLinkDelay: false
    property bool initialComputeNeighborRateRatio: false
    property string meanLinkDelayThreshold: ""
    property string delayAsymmetry: ""
    property var applies: [false, false, false, false, false, false, false, false, false, false, false]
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

    onDarkChanged: delayChevron.requestPaint()

    function toggleApply(idx) {
        var next = root.applies.slice()
        next[idx] = !next[idx]
        root.applies = next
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
        text: "Update the settings of the PTP Port"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    // Row 0: Port Enabled
    CheckBoxCell {
        x: 275
        y: 44
        checked: root.portEnabled
        onToggled: { root.portEnabled = !root.portEnabled; root.okEnabled = true }
    }
    Text { x: 297; y: 44; text: "Port Enabled"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }
    CheckBoxCell { x: 519; y: 44; checked: root.applies[0]; onToggled: root.toggleApply(0) }
    Text { x: 541; y: 44; text: "Apply"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }

    // Rows 1..5: Timeout/Fault TextField rows
    Repeater {
        model: [
            { label: "Announce Receipt Timeout:", y: 65, idx: 1 },
            { label: "Sync Receipt Timeout:", y: 95, idx: 2 },
            { label: "gPTP Capable Receipt Timeout:", y: 125, idx: 3 },
            { label: "Allowed pDelay Request Lost Responses:", y: 155, idx: 4 },
            { label: "Allowed Faults:", y: 185, idx: 5 }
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
                width: 268
                horizontalAlignment: Text.AlignRight
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.textColor
            }

            Rectangle {
                x: 274
                y: 0
                width: 240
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
                    text: root.timeoutValues[index] || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.textColor
                    clip: true
                    onTextEdited: {
                        var copy = root.timeoutValues.slice()
                        copy[index] = text
                        root.timeoutValues = copy
                        root.okEnabled = true
                    }
                }
            }

            CheckBoxCell { x: 519; y: 5; checked: root.applies[modelData.idx]; onToggled: root.toggleApply(modelData.idx) }
            Text { x: 541; y: 5; text: "Apply"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }
        }
    }

    // Row 6: Delay Mechanism popup
    Text {
        x: 0
        y: 220
        width: 268
        horizontalAlignment: Text.AlignRight
        text: "Delay Mechanism:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    Rectangle {
        x: 275
        y: 216
        width: 238
        height: 24
        radius: 6
        color: delayArea.pressed ? root.controlPressedBg : root.controlBg

        Text {
            x: 10
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: root.delayMechanism
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: delayChevron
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
            id: delayArea
            anchors.fill: parent
            onClicked: {
                var idx = root.delayMechanismOptions.indexOf(root.delayMechanism)
                root.delayMechanism = root.delayMechanismOptions[(idx + 1) % root.delayMechanismOptions.length]
                root.okEnabled = true
            }
        }
    }

    CheckBoxCell { x: 519; y: 220; checked: root.applies[6]; onToggled: root.toggleApply(6) }
    Text { x: 541; y: 220; text: "Apply"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }

    // Row 7: Initial Compute Mean Link Delay
    CheckBoxCell {
        x: 275
        y: 246
        checked: root.initialComputeMeanLinkDelay
        onToggled: { root.initialComputeMeanLinkDelay = !root.initialComputeMeanLinkDelay; root.okEnabled = true }
    }
    Text { x: 297; y: 246; text: "Initial Compute Mean Link Delay"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }
    CheckBoxCell { x: 519; y: 246; checked: root.applies[7]; onToggled: root.toggleApply(7) }
    Text { x: 541; y: 246; text: "Apply"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }

    // Row 8: Initial Compute Neighbor Rate Ratio
    CheckBoxCell {
        x: 275
        y: 268
        checked: root.initialComputeNeighborRateRatio
        onToggled: { root.initialComputeNeighborRateRatio = !root.initialComputeNeighborRateRatio; root.okEnabled = true }
    }
    Text { x: 297; y: 268; text: "Initial Compute Neighbor Rate Ratio"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }
    CheckBoxCell { x: 519; y: 268; checked: root.applies[8]; onToggled: root.toggleApply(8) }
    Text { x: 541; y: 268; text: "Apply"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }

    // Row 9: Mean Link Delay Threshold
    Text { x: 0; y: 294; width: 268; horizontalAlignment: Text.AlignRight; text: "Mean Link Delay Threshold:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.textColor }
    Rectangle {
        x: 274; y: 289; width: 240; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; verticalAlignment: TextInput.AlignVCenter
            text: root.meanLinkDelayThreshold; font.family: Theme.uiFont; font.pixelSize: 13; color: root.textColor; clip: true
            onTextEdited: { root.meanLinkDelayThreshold = text; root.okEnabled = true }
        }
    }
    CheckBoxCell { x: 519; y: 294; checked: root.applies[9]; onToggled: root.toggleApply(9) }
    Text { x: 541; y: 294; text: "Apply"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }

    // Row 10: Delay Asymmetry
    Text { x: 0; y: 324; width: 268; horizontalAlignment: Text.AlignRight; text: "Delay Asymmetry:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.textColor }
    Rectangle {
        x: 274; y: 319; width: 240; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; verticalAlignment: TextInput.AlignVCenter
            text: root.delayAsymmetry; font.family: Theme.uiFont; font.pixelSize: 13; color: root.textColor; clip: true
            onTextEdited: { root.delayAsymmetry = text; root.okEnabled = true }
        }
    }
    CheckBoxCell { x: 519; y: 324; checked: root.applies[10]; onToggled: root.toggleApply(10) }
    Text { x: 541; y: 324; text: "Apply"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.chkLabelColor }

    // Footer buttons: Cancel & Ok
    Rectangle {
        x: 457
        y: 364
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed ? root.controlPressedBg : root.controlBg

        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.controlText }
        MouseArea { id: cancelArea; anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 535
        y: 364
        width: 41
        height: 24
        radius: 6
        color: root.okEnabled ? (okArea.pressed ? root.controlPressedBg : root.controlBg) : root.disabledBtnBg

        Text { anchors.centerIn: parent; text: "Ok"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.okEnabled ? root.controlText : root.disabledBtnText }
        MouseArea { id: okArea; anchors.fill: parent; enabled: root.okEnabled; onClicked: root.accepted() }
    }
}
