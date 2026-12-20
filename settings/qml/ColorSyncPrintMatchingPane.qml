// ColorSyncPrintMatchingPane.qml — ColorSync Print scaling and color matching PDE pane
// Nib: ColorSync Utility.app/FilterDocPDE-view-386x228 (386x228)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 386
    implicitHeight: 228
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool autoRotate: false
    property bool scaleToFit: false
    property int fitMode: 0
    property string scaleText: ""
    property int colorIndex: 0
    property bool intentEnabled: false
    property int intentIndex: 0
    property bool blackPointComp: false

    signal helpClicked()

    readonly property var colorModes: ["Prematch to printer profile", "Hand off to printer", "Print as color target"]
    readonly property var intents: ["Perceptual", "Relative Colorimetric", "Saturation", "Absolute Colorimetric"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color cbOffBg: dark ? "#403f3f" : "#ebebeb"
    readonly property color cbOnBg: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color cbDisBg: dark ? "#343232" : "#f5f5f5"
    readonly property color radioDisBg: dark ? "#323131" : "#f5f5f5"
    readonly property color popupBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color popupDisBg: dark ? "#302f2f" : "#f7f7f7"
    readonly property color checkInk: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlText: dark ? "#e5e5e5" : "#262626"
    readonly property color disText: dark ? "#6f6f6f" : "#a6a6a6"
    readonly property color colorPopText: dark ? "#6f6f6f" : "#a6a6a6"
    readonly property color intentPopText: dark ? "#6f6f6f" : "#a6a6a6"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Auto Rotate checkbox
    Item {
        x: 15; y: 7; width: 110; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.autoRotate ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: arChk
                anchors.fill: parent
                visible: root.autoRotate
                onVisibleChanged: requestPaint()
                Connections { target: root; function onDarkChanged() { arChk.requestPaint() } }
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.75; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 8.2); ctx.lineTo(6.7, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0
            text: "Auto Rotate"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        MouseArea { anchors.fill: parent; onClicked: root.autoRotate = !root.autoRotate }
    }

    // Scale radio + text field
    Item {
        x: 13; y: 40; width: 92; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: !root.scaleToFit ? root.cbOnBg : root.cbOffBg
            Rectangle {
                anchors.centerIn: parent; width: 6; height: 6; radius: 3
                visible: !root.scaleToFit
                color: root.checkInk
            }
        }
        Text {
            x: 22; y: 0
            text: "Scale:"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        MouseArea { anchors.fill: parent; onClicked: root.scaleToFit = false }
    }
    Rectangle {
        x: 110; y: 36; width: 71; height: 26; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.scaleText
            onTextEdited: root.scaleText = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Scale to Fit radio
    Item {
        x: 13; y: 62; width: 94; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.scaleToFit ? root.cbOnBg : root.cbOffBg
            Rectangle {
                anchors.centerIn: parent; width: 6; height: 6; radius: 3
                visible: root.scaleToFit
                color: root.checkInk
            }
        }
        Text {
            x: 22; y: 0
            text: "Scale to Fit:"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        MouseArea { anchors.fill: parent; onClicked: root.scaleToFit = true }
    }

    // Sub-radios (disabled unless scaleToFit)
    Item {
        x: 111; y: 66; width: 135; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.scaleToFit ? (root.fitMode === 0 ? root.cbOnBg : root.cbOffBg) : root.radioDisBg
            Rectangle {
                anchors.centerIn: parent; width: 6; height: 6; radius: 3
                visible: root.scaleToFit && root.fitMode === 0
                color: root.checkInk
            }
        }
        Text {
            x: 22; y: 0
            text: "Print Entire Image"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.scaleToFit ? root.labelText : root.disText
        }
        MouseArea { anchors.fill: parent; enabled: root.scaleToFit; onClicked: root.fitMode = 0 }
    }
    Item {
        x: 111; y: 84; width: 135; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.scaleToFit ? (root.fitMode === 1 ? root.cbOnBg : root.cbOffBg) : root.radioDisBg
            Rectangle {
                anchors.centerIn: parent; width: 6; height: 6; radius: 3
                visible: root.scaleToFit && root.fitMode === 1
                color: root.checkInk
            }
        }
        Text {
            x: 22; y: 0
            text: "Fill Entire Paper"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.scaleToFit ? root.labelText : root.disText
        }
        MouseArea { anchors.fill: parent; enabled: root.scaleToFit; onClicked: root.fitMode = 1 }
    }

    // Color popup
    Text {
        x: 17; y: 119
        text: "Color:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }
    Item {
        x: 66.5; y: 115; width: 216; height: 24
        Rectangle { anchors.fill: parent; radius: 6; color: root.popupBg }
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.colorModes[root.colorIndex]
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.colorPopText
        }
        Canvas {
            id: colChev
            width: 12; height: 16
            anchors.right: parent.right; anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            Connections { target: root; function onDarkChanged() { colChev.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.2); ctx.lineTo(6.0, 3.0); ctx.lineTo(9.2, 6.2)
                ctx.moveTo(2.8, 9.8); ctx.lineTo(6.0, 13.0); ctx.lineTo(9.2, 9.8)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.colorIndex = (root.colorIndex + 1) % root.colorModes.length
        }
    }

    // Intent popup (disabled by default)
    Text {
        x: 66.5; y: 151
        text: "Intent:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }
    Item {
        x: 126.5; y: 147; width: 195; height: 24
        Rectangle { anchors.fill: parent; radius: 6; color: root.intentEnabled ? root.popupBg : root.popupDisBg }
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.intents[root.intentIndex]
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.intentEnabled ? root.ctrlText : root.intentPopText
        }
        Canvas {
            id: intChev
            width: 12; height: 16
            anchors.right: parent.right; anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            Connections { target: root; function onDarkChanged() { intChev.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.intentEnabled ? root.ctrlText : root.intentPopText
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.2); ctx.lineTo(6.0, 3.0); ctx.lineTo(9.2, 6.2)
                ctx.moveTo(2.8, 9.8); ctx.lineTo(6.0, 13.0); ctx.lineTo(9.2, 9.8)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; enabled: root.intentEnabled
            onClicked: root.intentIndex = (root.intentIndex + 1) % root.intents.length
        }
    }

    // Use Black Point Compensation (disabled by default)
    Item {
        x: 66.5; y: 175; width: 220; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.intentEnabled ? (root.blackPointComp ? root.cbOnBg : root.cbOffBg) : root.cbDisBg
        }
        Text {
            x: 22; y: 0
            text: "Use Black Point Compensation"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.intentEnabled ? root.labelText : root.disText
        }
        MouseArea {
            anchors.fill: parent; enabled: root.intentEnabled
            onClicked: root.blackPointComp = !root.blackPointComp
        }
    }

    // Help button
    Rectangle {
        x: 356; y: 198; width: 24; height: 24; radius: 12
        color: root.popupBg
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlText
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }
}
