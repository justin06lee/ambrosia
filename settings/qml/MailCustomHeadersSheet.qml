import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 346
    implicitHeight: 246
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property var headers: []
    property int selectedIndex: -1
    signal addRequested()
    signal removeRequested(int index)
    signal canceled()
    signal accepted()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#242424"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#414040" : "#eaeaea"
    readonly property color hdrRule: dark ? "#393939" : "#e5e5e5"
    readonly property color hdrSep: dark ? "#414141" : "#e5e5e5"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color pillDiv: dark ? "#717070" : "#c1c1c1"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 25
        width: 306
        text: "The headers in the list below will be displayed when you\nview messages."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.QtRendering
    }

    // Table box (20, 60, 306x132)
    Rectangle {
        x: 20
        y: 60
        width: 306
        height: 132
        color: root.boxBg
        border.width: 1
        border.color: root.boxBorder
        clip: true

        // Header row (height 28)
        Text {
            x: 11
            y: 9
            text: "Header"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        Rectangle {
            x: 260
            y: 7
            width: 1
            height: 16
            color: root.hdrSep
        }

        // Bottom rule (y=28, h=1) + right NSTableCornerView rule/edge (x=288..304)
        Rectangle {
            x: 1; y: 28; width: 287; height: 1
            color: root.hdrRule
        }
        Rectangle {
            x: 288; y: 28; width: 17; height: 1
            color: root.dark ? "#3d3d3d" : "#eaeaea"
        }
        Rectangle {
            x: 304; y: 1; width: 1; height: 27
            color: root.dark ? "#484848" : "#eaeaea"
        }

        ListView {
            x: 1; y: 29; width: 304; height: 102
            model: root.headers
            delegate: Rectangle {
                width: ListView.view.width
                height: 20
                color: index === root.selectedIndex ? Theme.accent : "transparent"
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: index === root.selectedIndex ? "#ffffff" : root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    renderType: Text.QtRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // + | - segmented pill (18, 202, 48x24, r=6)
    Rectangle {
        x: 18
        y: 202
        width: 48
        height: 24
        radius: 6
        color: root.btnBg

        Rectangle {
            x: 24
            y: 5
            width: 1
            height: 14
            color: root.pillDiv
        }

        Canvas {
            id: pmCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ink
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                // +
                ctx.beginPath()
                ctx.moveTo(7.5, 12.0); ctx.lineTo(16.5, 12.0)
                ctx.moveTo(12.0, 7.5); ctx.lineTo(12.0, 16.5)
                ctx.stroke()
                // -
                ctx.beginPath()
                ctx.moveTo(31.5, 12.0); ctx.lineTo(40.5, 12.0)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0; y: 0; width: 24; height: 24
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addRequested()
        }
        MouseArea {
            x: 24; y: 0; width: 24; height: 24
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removeRequested(root.selectedIndex)
        }
    }

    // Cancel (182, 202, 66x24)
    Rectangle {
        x: 182; y: 202; width: 66; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.canceled()
        }
    }

    // OK (260, 202, 66x24)
    Rectangle {
        x: 260; y: 202; width: 66; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }

    onDarkChanged: pmCanvas.requestPaint()
}
