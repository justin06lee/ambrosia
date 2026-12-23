import QtQuick
import Ambrosia

// OpenCL kernel source & function selector editor pane (macOS 27.3 QCOpenCLUI, 500x400).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int activeTab: 0
    property string selectedFunction: "Item 1"

    implicitWidth: 500
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color tabFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color tabBorder: root.dark ? "#454343" : "#ececec"
    readonly property color segBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color segActiveBg: root.dark ? "#242222" : "#ffffff"
    readonly property color segInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color miniPopBg: root.dark ? "#3b3939" : "#e4e4e4"
    readonly property color wellBg: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#403f3f" : "#dedede"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // NSTabView box
    Canvas {
        x: 0
        y: 19
        width: 500
        height: 381
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.roundedRect(0.375, 0.375, width - 0.75, height - 0.75, 6, 6)
            ctx.fillStyle = root.tabFill
            ctx.fill()
            ctx.strokeStyle = root.tabBorder
            ctx.lineWidth = 0.75
            ctx.stroke()
        }
    }

    // Segmented tab bar (x=141, y=9.5, w=218.5, h=20)
    Item {
        id: segBar
        x: 141
        y: 9.5
        width: 218.5
        height: 20

        readonly property var segBounds: [
            { x: 2.0, w: 93.5, label: root.matchNib ? "" : "Kernel Source" },
            { x: 97.5, w: 119.0, label: "Advanced Options" }
        ]

        Rectangle {
            anchors.fill: parent
            radius: 5
            color: root.segBg
        }

        Rectangle {
            x: segBar.segBounds[root.activeTab].x
            y: 2
            width: segBar.segBounds[root.activeTab].w
            height: 16
            radius: 4
            color: root.segActiveBg
        }

        Repeater {
            model: segBar.segBounds.length
            delegate: Item {
                x: segBar.segBounds[index].x
                y: 0
                width: segBar.segBounds[index].w
                height: 20

                Text {
                    anchors.centerIn: parent
                    text: segBar.segBounds[index].label
                    color: root.segInk
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.activeTab = index
                }
            }
        }
    }

    // Function label & mini popup row
    Text {
        x: 13
        y: 45.5
        text: "Function"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 9
        font.weight: Font.Bold
    }

    Rectangle {
        x: 56.5
        y: 43
        width: 430.5
        height: 16
        radius: 4
        color: root.miniPopBg

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedFunction
            color: root.segInk
            font.family: Theme.uiFont
            font.pixelSize: 9
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 8
            height: 10
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.segInk
                ctx.lineWidth = 1.1
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.8, 3.8); ctx.lineTo(4.0, 1.8); ctx.lineTo(6.2, 3.8)
                ctx.moveTo(1.8, 6.2); ctx.lineTo(4.0, 8.2); ctx.lineTo(6.2, 6.2)
                ctx.stroke()
            }
        }
    }

    // Bordered OpenCL kernel source well (x=3, y=66, w=494, h=311)
    Rectangle {
        x: 3
        y: 66
        width: 494
        height: 311
        color: root.wellBg
        border.width: 1
        border.color: root.wellBorder

        Rectangle {
            x: 480
            y: 1
            width: 13
            height: 309
            color: root.tabFill
        }
    }
}
