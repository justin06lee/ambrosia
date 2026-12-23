// AppKit Text Ruler Accessory Bar (macOS 27.3 Golden Gate NSTextRulerAccessory-view-570x30)
// 570x30 pt formatting accessory strip: Styles popup, 4-way alignment segments,
// Spacing popup, Lists popup, and trailing accessory capsule.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 570
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string selectedStyle: "Styles"
    property int alignmentIndex: -1 // 0=left, 1=center, 2=right, 3=justify, -1=unselected
    property string selectedSpacing: "Spacing"
    property string selectedList: "Lists"
    property bool trailingEnabled: false

    signal styleMenuRequested()
    signal alignmentSelected(int index)
    signal spacingMenuRequested()
    signal listMenuRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color pillColor: dark ? "#353333" : "#ebebeb"
    readonly property color disabledPillColor: dark ? "#2b2929" : "#f7f7f7"
    readonly property color fgColor: dark ? "#e5e5e5" : "#303030"
    readonly property color dividerColor: dark ? "#696767" : "#b4b4b4"

    onDarkChanged: {
        alignCanvas.requestPaint()
        chevStyles.requestPaint()
        chevSpacing.requestPaint()
        chevLists.requestPaint()
    }
    onAlignmentIndexChanged: alignCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 1. Styles popup pill (x=8, y=5, w=72, h=20, r=5)
    Rectangle {
        x: 8; y: 5; width: 72; height: 20; radius: 5
        color: root.pillColor

        Text {
            x: 10.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.selectedStyle
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
        }

        Canvas {
            id: chevStyles
            x: 56; y: 7; width: 9; height: 6
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.fgColor
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.75, 1.5)
                ctx.lineTo(4.5, 4.25)
                ctx.lineTo(7.25, 1.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.styleMenuRequested()
        }
    }

    // 2. 4-segment alignment control (x=88, y=5, w=128, h=20, r=5)
    Rectangle {
        id: alignSeg
        x: 88; y: 5; width: 128; height: 20; radius: 5
        color: root.pillColor

        // Vertical segment dividers at local x = 32, 64, 96 (y = 4..16 -> global 9..21)
        Repeater {
            model: [32, 64, 96]
            Rectangle {
                required property int modelData
                x: modelData; y: 4; width: 1; height: 12
                color: root.dividerColor
            }
        }

        Canvas {
            id: alignCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var ys = [6.0, 8.75, 11.5, 14.25]
                ctx.strokeStyle = root.fgColor
                ctx.lineWidth = 1.0
                ctx.lineCap = "butt"

                // 4 alignment icons at local x offsets: 10.5, 42.5, 74.5, 106.5
                var modes = [
                    [[0, 11], [0, 7],   [0, 11], [0, 7]],   // Left
                    [[0, 11], [2, 9],   [0, 11], [2, 9]],   // Center
                    [[0, 11], [4, 11],  [0, 11], [4, 11]],  // Right
                    [[0, 11], [0, 11],  [0, 11], [0, 11]]   // Justify
                ]
                for (var s = 0; s < 4; s++) {
                    var ox = 10.5 + s * 32
                    for (var r = 0; r < 4; r++) {
                        ctx.beginPath()
                        ctx.moveTo(ox + modes[s][r][0], ys[r])
                        ctx.lineTo(ox + modes[s][r][1], ys[r])
                        ctx.stroke()
                    }
                }
            }
        }

        Row {
            anchors.fill: parent
            Repeater {
                model: 4
                MouseArea {
                    required property int index
                    width: 32; height: 20
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.alignmentIndex = index
                        root.alignmentSelected(index)
                    }
                }
            }
        }
    }

    // 3. Spacing popup pill (x=224, y=5, w=82, h=20, r=5)
    Rectangle {
        x: 224; y: 5; width: 82; height: 20; radius: 5
        color: root.pillColor

        Text {
            x: 10.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.selectedSpacing
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
        }

        Canvas {
            id: chevSpacing
            x: 66; y: 7; width: 9; height: 6
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.fgColor
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.75, 1.5)
                ctx.lineTo(4.5, 4.25)
                ctx.lineTo(7.25, 1.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.spacingMenuRequested()
        }
    }

    // 4. Lists popup pill (x=314, y=5, w=64.5, h=20, r=5)
    Rectangle {
        x: 314; y: 5; width: 64.5; height: 20; radius: 5
        color: root.pillColor

        Text {
            x: 10.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.selectedList
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
        }

        Canvas {
            id: chevLists
            x: 48.5; y: 7; width: 9; height: 6
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.fgColor
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.75, 1.5)
                ctx.lineTo(4.5, 4.25)
                ctx.lineTo(7.25, 1.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.listMenuRequested()
        }
    }

    // 5. Trailing disabled capsule pill (x=474, y=7, w=88, h=16, r=8)
    Rectangle {
        x: 474; y: 7; width: 88; height: 16; radius: 8
        color: root.trailingEnabled ? root.pillColor : root.disabledPillColor
    }
}
