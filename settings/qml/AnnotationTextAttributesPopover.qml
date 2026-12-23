import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: AnnotationKit.framework AKTextAttributesViewController_old.nib (236x112).
// Markup text attributes popover with font family popup, capsule color well, numeric size field
// + stepper, 3-segment style selector, and 4-segment paragraph alignment bar.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string fontFamilyLabel: matchNib ? "Item 1" : "Helvetica"
    property color textColor: "#000000"
    property string fontSizeText: matchNib ? "" : "18"
    property int styleSegment: 1
    property int alignmentSegment: 1

    implicitWidth: 236
    implicitHeight: 112

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color segSelected: dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color segDivider: dark ? "#646363" : "#b4b4b4"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color stepperMid: dark ? "#484646" : "#d5d5d5"
    readonly property color wellRim: dark ? "#3b3a3a" : "#000000"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Row 1: Font family popup (12, 11, 165x24)
    Rectangle {
        x: 12
        y: 11
        width: 165
        height: 24
        radius: 6
        color: fontMa.pressed ? root.ctrlPressed : root.ctrlBg

        Text {
            x: 12
            y: 4
            width: parent.width - 32
            height: 16
            text: root.fontFamilyLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19
            y: 6
            width: 10
            height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.2)
                ctx.lineTo(5, 1.4)
                ctx.lineTo(8, 4.2)
                ctx.moveTo(2, 7.8)
                ctx.lineTo(5, 10.6)
                ctx.lineTo(8, 7.8)
                ctx.stroke()
            }
        }

        MouseArea { id: fontMa; anchors.fill: parent }
    }

    // Row 1: Capsule color well (191, 12.5, 34x22)
    Rectangle {
        x: 191
        y: 12.5
        width: 34
        height: 22
        radius: 11
        color: root.textColor
    }

    // Row 2: Size text field (12, 44.5, 57x24) with outer 1pt border
    Rectangle {
        x: 11
        y: 43.5
        width: 59
        height: 26
        radius: 7
        color: root.fieldBorder
        Rectangle {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            radius: 6
            color: root.fieldBg
            Text {
                anchors.fill: parent
                text: root.fontSizeText
                color: root.ctrlInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Row 2: Numeric stepper (74, 43.5, 20x24) — top enabled, bottom dimmed at minimum
    Item {
        x: 74
        y: 43.5
        width: 20
        height: 24
        Canvas {
            anchors.fill: parent
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                // Top half clip
                ctx.save()
                ctx.beginPath()
                ctx.rect(0, 0, width, 12)
                ctx.clip()
                ctx.fillStyle = isDark ? "#353333" : "#ebebeb"
                ctx.beginPath()
                ctx.roundedRect(0, 0, width, height, 6, 6)
                ctx.fill()
                ctx.restore()
                // Bottom half clip (at minimum)
                ctx.save()
                ctx.beginPath()
                ctx.rect(0, 12, width, 12)
                ctx.clip()
                ctx.fillStyle = isDark ? "#2d2b2b" : "#f5f5f5"
                ctx.beginPath()
                ctx.roundedRect(0, 0, width, height, 6, 6)
                ctx.fill()
                ctx.restore()
                // Mid seam
                ctx.fillStyle = isDark ? "#413f3f" : "#dddddd"
                ctx.fillRect(3, 11.5, width - 6, 1)
                // Up & down chevrons
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.strokeStyle = isDark ? "#b2b2b2" : "#555555"
                ctx.beginPath()
                ctx.moveTo(6.5, 8.2)
                ctx.lineTo(10.0, 4.7)
                ctx.lineTo(13.5, 8.2)
                ctx.stroke()
                ctx.strokeStyle = isDark ? "#8e8d8d" : "#808080"
                ctx.beginPath()
                ctx.moveTo(6.5, 15.8)
                ctx.lineTo(10.0, 19.3)
                ctx.lineTo(13.5, 15.8)
                ctx.stroke()
            }
        }
    }

    // Row 2: 3-segment style selector (105, 44, 120x24)
    Rectangle {
        x: 105
        y: 44
        width: 120
        height: 24
        radius: 6
        color: root.ctrlBg

        Rectangle {
            x: root.styleSegment * 40
            y: 0
            width: 40
            height: 24
            radius: 6
            color: root.segSelected
        }

        Row {
            anchors.fill: parent
            Repeater {
                model: 3
                Item {
                    width: 40
                    height: 24
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.styleSegment = index
                    }
                }
            }
        }
    }

    // Row 3: 4-segment alignment selector (12, 77, 212x24)
    Rectangle {
        x: 12
        y: 77
        width: 212
        height: 24
        radius: 6
        color: root.ctrlBg

        Rectangle {
            x: root.alignmentSegment * 53
            y: 0
            width: 53
            height: 24
            radius: 6
            color: root.segSelected
        }

        // Divider between unselected segments
        Repeater {
            model: [1, 2, 3]
            Rectangle {
                visible: root.alignmentSegment !== modelData && root.alignmentSegment !== (modelData - 1)
                x: modelData * 53
                y: 5
                width: 1
                height: 14
                color: root.segDivider
            }
        }

        // 4 alignment icons drawn via Canvas
        Canvas {
            anchors.fill: parent
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = ink
                var widths = [
                    [13, 8, 13, 8],   // left
                    [13, 8, 13, 8],   // center
                    [13, 8, 13, 8],   // right
                    [13, 13, 13, 13]  // justify
                ]
                var ys = [6.5, 9.5, 12.5, 15.5]
                for (var s = 0; s < 4; s++) {
                    var cx = s * 53 + 26.5
                    for (var l = 0; l < 4; l++) {
                        var lw = widths[s][l]
                        var lx = cx - 6.5
                        if (s === 1) lx = cx - lw / 2.0
                        else if (s === 2) lx = cx + 6.5 - lw
                        ctx.fillRect(lx, ys[l], lw, 1.2)
                    }
                }
            }
        }

        Row {
            anchors.fill: parent
            Repeater {
                model: 4
                Item {
                    width: 53
                    height: 24
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.alignmentSegment = index
                    }
                }
            }
        }
    }
}
