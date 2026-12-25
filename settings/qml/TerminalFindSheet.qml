import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 483
    implicitHeight: 110
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string query: ""
    property bool ignoreCase: true
    property bool wrapAround: true
    signal findPrevious(string text)
    signal findNext(string text)
    signal historyRequested()

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color cbInk: dark ? "#dedddd" : "#272727"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color arrowBg: dark ? "#2c2c2c" : "#e3e3e3"
    readonly property color arrowInk: dark ? "#e0e0e0" : "#242424"
    readonly property color cbOff: dark ? "#343434" : "#dedede"
    readonly property color cbOn: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbTick: dark ? "#e3e2e2" : "#212121"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 22
        text: "Find:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Combobox (57, 17, 407x26, r=6)
    Rectangle {
        x: 57
        y: 17
        width: 407
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8
            y: 4
            width: 366
            height: 18
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.query = text
            onAccepted: root.findNext(root.query)
        }

        Rectangle {
            x: 378.5
            y: 4
            width: 23.5
            height: 17.5
            radius: 4
            color: root.arrowBg

            Canvas {
                id: dropArrow
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.arrowInk
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(8.0, 7.0)
                    ctx.lineTo(11.75, 10.8)
                    ctx.lineTo(15.5, 7.0)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.historyRequested()
            }
        }
    }

    // Checkbox 1: Ignore Case (58, 48)
    Item {
        x: 58; y: 48; width: 96; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.ignoreCase ? root.cbOn : root.cbOff
            Canvas {
                id: tick1; anchors.fill: parent; visible: root.ignoreCase
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbTick; ctx.lineWidth = 1.75; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.2, 8.3); ctx.lineTo(6.9, 11.1); ctx.lineTo(11.9, 5.0); ctx.stroke()
                }
            }
        }
        Text {
            x: 23; y: 0; height: 16; verticalAlignment: Text.AlignVCenter
            text: "Ignore Case"
            color: root.cbInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.ignoreCase = !root.ignoreCase; tick1.requestPaint() }
        }
    }

    // Checkbox 2: Wrap Around (160.5, 48)
    Item {
        x: 160.5; y: 48; width: 105; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.wrapAround ? root.cbOn : root.cbOff
            Canvas {
                id: tick2; anchors.fill: parent; visible: root.wrapAround
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbTick; ctx.lineWidth = 1.75; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.2, 8.3); ctx.lineTo(6.9, 11.1); ctx.lineTo(11.9, 5.0); ctx.stroke()
                }
            }
        }
        Text {
            x: 22.5; y: 0; height: 16; verticalAlignment: Text.AlignVCenter
            text: "Wrap Around"
            color: root.cbInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.wrapAround = !root.wrapAround; tick2.requestPaint() }
        }
    }

    // Previous (298, 68, 76.5x24)
    Rectangle {
        x: 298; y: 68; width: 76.5; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Previous"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.findPrevious(root.query)
        }
    }

    // Next (386.5, 68, 76.5x24)
    Rectangle {
        x: 386.5; y: 68; width: 76.5; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Next"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.findNext(root.query)
        }
    }

    onDarkChanged: {
        dropArrow.requestPaint()
        tick1.requestPaint()
        tick2.requestPaint()
    }
}
