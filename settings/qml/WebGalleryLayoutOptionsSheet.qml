import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 360
    implicitHeight: 177
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property color backgroundColor: "#515151"
    property color imageNamesColor: "#cbcbcb"
    property string smallImageSize: "200"
    property string largeImageSize: "800"
    property bool showImageNames: true
    signal pickBackgroundColor()
    signal pickImageNamesColor()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#dedddd" : "#272727"
    readonly property color divCol: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color wellOuter: dark ? "#393838" : "#e6e6e6"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color cbOff: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dark ? "#434141" : "#dbdbdb"
    readonly property color cbTick: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Left column: Page colors
    Text {
        x: 20; y: 21
        text: "Page colors"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Background color well (32.5, 44, 39x30, r=15)
    Rectangle {
        x: 32.5; y: 44; width: 39; height: 30; radius: 15
        color: root.wellOuter
        Rectangle {
            x: 3; y: 3; width: 33; height: 24; radius: 12
            color: root.backgroundColor
            border.width: 1
            border.color: root.dark ? "#727272" : "#2c2c2c"
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.pickBackgroundColor()
        }
    }
    Text {
        x: 80; y: 52
        text: "Background"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Image names color well (32.5, 82, 39x30, r=15)
    Rectangle {
        x: 32.5; y: 82; width: 39; height: 30; radius: 15
        color: root.wellOuter
        Rectangle {
            x: 3; y: 3; width: 33; height: 24; radius: 12
            color: root.imageNamesColor
            border.width: 1
            border.color: root.dark ? "#e7e7e7" : "#aeaeae"
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.pickImageNamesColor()
        }
    }
    Text {
        x: 80; y: 90
        text: "Image names"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Vertical divider (181, 20, 1x96)
    Rectangle {
        x: 181; y: 20; width: 1; height: 96
        color: root.divCol
    }

    // Right column: Image sizes
    Text {
        x: 202; y: 21
        text: "Image sizes"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // 200 Small image
    Rectangle {
        x: 212.5; y: 46; width: 42; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.smallImageSize; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.smallImageSize = text
        }
    }
    Text {
        x: 262; y: 52
        text: "Small image"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // 800 Large image
    Rectangle {
        x: 212.5; y: 84; width: 42; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.largeImageSize; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.largeImageSize = text
        }
    }
    Text {
        x: 262; y: 90
        text: "Large image"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Checkbox: Show image names (20, 141)
    Item {
        x: 20; y: 141; width: 150; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.showImageNames ? root.cbOn : root.cbOff
            Canvas {
                id: showNamesTick; anchors.fill: parent; visible: root.showImageNames
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbTick; ctx.lineWidth = 1.75; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.2, 8.3); ctx.lineTo(6.9, 11.1); ctx.lineTo(11.9, 5.0); ctx.stroke()
                }
            }
        }
        Text {
            x: 22.5; y: 0; height: 16; verticalAlignment: Text.AlignVCenter
            text: "Show image names"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.showImageNames = !root.showImageNames; showNamesTick.requestPaint() }
        }
    }

    onDarkChanged: showNamesTick.requestPaint()
}
