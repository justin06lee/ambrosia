import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: AMPDesktopUI.framework LayoutToolsController.nib (474x745).
// Full Auto Layout ambiguity & constraint inspector window with warning banner, collapsible
// Layout Metadata form, sizing priorities, autoresizing/pinned/AppKit-driven flags, constraint
// scope bar, 19pt zebra table, call site readout, search capsule, and ownership legend.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property int axisIndex: -1

    signal exerciseAmbiguityClicked()
    signal linkToHostClicked()

    implicitWidth: 474
    implicitHeight: 745
    clip: true

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color panelTint: dark ? "#2b2929" : "#f7f7f7"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"
    readonly property color disabledInk: dark ? "#666565" : "#afafaf"
    readonly property color placeholderInk: dark ? "#9c9b9b" : "#8c8c8c"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkOnTick: dark ? "#e3e2e2" : "#212121"
    readonly property color chkDisBg: dark ? "#343232" : "#ececec"
    readonly property color chkDisTick: dark ? "#666565" : "#afafaf"
    readonly property color radOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color sepSoft: dark ? "#2b2b2b" : "#f0f0f0"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tblEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color linkBlue: dark ? "#419cff" : "#0068da"
    readonly property color superGreen: dark ? "#30d158" : "#34c759"
    readonly property color selfYellow: dark ? "#ffd600" : "#ffcc00"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Top ambiguity warning banner (y=0..96)
    Canvas {
        x: 35
        y: 8
        width: 32
        height: 32
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var g = ctx.createLinearGradient(0, 3, 0, 29)
            g.addColorStop(0, "#ffe042")
            g.addColorStop(1, "#e5a900")
            ctx.fillStyle = g
            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 1.6
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(16, 4)
            ctx.lineTo(29, 27)
            ctx.lineTo(3, 27)
            ctx.closePath()
            ctx.fill()
            ctx.stroke()
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.roundedRect(14.7, 11.5, 2.6, 8.5, 1.3, 1.3)
            ctx.fill()
            ctx.beginPath()
            ctx.arc(16, 23.2, 1.5, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    Text {
        x: 75
        y: 16
        width: 368
        height: 16
        text: "This view has the following ambiguous layout attributes:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 83
        y: 40
        width: 360
        height: 16
        text: "Width"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 167.5
        y: 64
        width: 139.5
        height: 24
        radius: 6
        color: exMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            anchors.centerIn: parent
            text: "Exercise Ambiguity"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            id: exMa
            anchors.fill: parent
            onClicked: root.exerciseAmbiguityClicked()
        }
    }

    // Collapsible header bar: Layout Metadata (y=96..112)
    Rectangle {
        x: 0
        y: 96
        width: root.width
        height: 16
        radius: 8
        color: root.panelTint
    }
    Canvas {
        x: 171.5
        y: 97.5
        width: 13
        height: 13
        property color ink: root.dark ? "#9c9b9b" : "#8c8c8c"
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
            ctx.moveTo(3.2, 5.0)
            ctx.lineTo(6.5, 8.3)
            ctx.lineTo(9.8, 5.0)
            ctx.stroke()
        }
    }
    Text {
        x: 186.5
        y: 96
        width: 120
        height: 16
        text: "Layout Metadata"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Left collapse sidebar strip (x=0..40, y=112..406)
    Rectangle {
        x: 0
        y: 112
        width: 40
        height: 294
        radius: 8
        color: root.panelTint
    }
    Canvas {
        x: 14
        y: 253
        width: 12
        height: 12
        property color ink: root.dark ? "#9c9b9b" : "#8c8c8c"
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
            ctx.moveTo(2.7, 4.5)
            ctx.lineTo(6.0, 7.8)
            ctx.lineTo(9.3, 4.5)
            ctx.stroke()
        }
    }

    // Metadata labels & values (11pt)
    Repeater {
        model: [
            { lx: 70, ly: 112, lw: 163, txt: "Current Alignment/Real Frame:", bold: false, al: Text.AlignRight },
            { lx: 241, ly: 112, lw: 225, txt: "{ 0, 0 }", bold: false, al: Text.AlignLeft },
            { lx: 70, ly: 134, lw: 163, txt: "Intrinsic Content Size:", bold: false, al: Text.AlignRight },
            { lx: 241, ly: 134, lw: 225, txt: "{ 0, 0 }", bold: false, al: Text.AlignLeft },
            { lx: 239, ly: 156, lw: 77, txt: "Compression", bold: false, al: Text.AlignHCenter },
            { lx: 320, ly: 156, lw: 77, txt: "Hugging", bold: false, al: Text.AlignHCenter },
            { lx: 70, ly: 189, lw: 97.5, txt: "Sizing Priorities:", bold: true, al: Text.AlignRight },
            { lx: 173.5, ly: 178, lw: 59.5, txt: "Horizontal:", bold: false, al: Text.AlignRight },
            { lx: 173.5, ly: 204, lw: 59.5, txt: "Vertical:", bold: false, al: Text.AlignRight },
            { lx: 70, ly: 243, lw: 163, txt: "Autoresizing Mask:", bold: true, al: Text.AlignRight },
            { lx: 147, ly: 296, lw: 86, txt: "Pinned:", bold: true, al: Text.AlignRight },
            { lx: 147, ly: 318, lw: 86, txt: "AppKit-Driven:", bold: true, al: Text.AlignRight },
            { lx: 70, ly: 340, lw: 163, txt: "First Baseline (from top):", bold: false, al: Text.AlignRight },
            { lx: 241, ly: 340, lw: 225, txt: "0", bold: false, al: Text.AlignLeft },
            { lx: 70, ly: 362, lw: 163, txt: "Last Baseline (from bottom):", bold: false, al: Text.AlignRight },
            { lx: 241, ly: 362, lw: 225, txt: "0", bold: false, al: Text.AlignLeft },
            { lx: 70, ly: 384, lw: 163, txt: "Layout Engine:", bold: false, al: Text.AlignRight },
            { lx: 241, ly: 384, lw: 11, txt: "0", bold: false, al: Text.AlignLeft },
            { lx: 316, ly: 384, lw: 20, txt: ")", bold: false, al: Text.AlignLeft }
        ]
        Text {
            x: modelData.lx
            y: modelData.ly
            width: modelData.lw
            height: 14
            text: modelData.txt
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: modelData.bold ? Font.Bold : Font.Normal
            horizontalAlignment: modelData.al
            verticalAlignment: Text.AlignVCenter
        }
    }

    // Link to Host button
    Text {
        x: 250
        y: 384
        width: 66
        height: 14
        text: "Link to Host"
        color: root.linkBlue
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        MouseArea {
            anchors.fill: parent
            onClicked: root.linkToHostClicked()
        }
    }

    // 4 Sizing priority text fields (241/322, 174/200, 73x22)
    Repeater {
        model: [
            { fx: 241, fy: 174 }, { fx: 322, fy: 174 },
            { fx: 241, fy: 200 }, { fx: 322, fy: 200 }
        ]
        Rectangle {
            x: modelData.fx - 1
            y: modelData.fy - 1
            width: 75
            height: 24
            radius: 6
            color: root.fieldBorder
            Rectangle {
                x: 1
                y: 1
                width: 73
                height: 22
                radius: 5
                color: root.fieldBg
            }
        }
    }

    // Autoresizing Mask (enabled) & Pinned/AppKit-Driven (disabled) small checkboxes
    Repeater {
        model: [
            { cx: 241, cy: 230, lbl: "MinX", en: true },
            { cx: 293.5, cy: 230, lbl: "Width", en: true },
            { cx: 354.5, cy: 230, lbl: "MaxX", en: true },
            { cx: 241, cy: 252, lbl: "MinY", en: true },
            { cx: 293.5, cy: 252, lbl: "Height", en: true },
            { cx: 354.5, cy: 252, lbl: "MaxY", en: true },
            { cx: 241, cy: 274, lbl: "translatesAutoresizingMaskIntoConstraints (tAMIC)", en: true },
            { cx: 241, cy: 296, lbl: "Origin", en: false },
            { cx: 299, cy: 296, lbl: "Width", en: false },
            { cx: 356, cy: 299, lbl: "Height", en: false },
            { cx: 241, cy: 318, lbl: "Origin", en: false },
            { cx: 299, cy: 318, lbl: "Size", en: false }
        ]
        Item {
            x: modelData.cx
            y: modelData.cy
            width: 240
            height: 14
            Rectangle {
                x: 0
                y: 0
                width: 14
                height: 14
                radius: 3.5
                color: modelData.en ? root.chkOnBg : root.chkDisBg
                Canvas {
                    anchors.fill: parent
                    property color ink: modelData.en ? root.chkOnTick : root.chkDisTick
                    onInkChanged: requestPaint()
                    Component.onCompleted: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.reset()
                        ctx.strokeStyle = ink
                        ctx.lineWidth = 1.6
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(3.4, 7.3)
                        ctx.lineTo(5.9, 9.8)
                        ctx.lineTo(10.6, 4.3)
                        ctx.stroke()
                    }
                }
            }
            Text {
                x: 18
                y: 0
                width: 230
                height: 14
                text: modelData.lbl
                color: modelData.en ? root.primaryInk : root.disabledInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Horizontal divider y=405.5
    Rectangle {
        x: 0
        y: 405.5
        width: root.width
        height: 1
        color: root.sepColor
    }

    // Constraints filter strip (y=407..437)
    Text {
        x: 35
        y: 415
        width: 105
        height: 14
        text: "Show Constraints:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 148
        y: 412
        width: 122.5
        height: 20
        radius: 5
        color: root.ctrlBg
        Text {
            x: 10
            y: 3
            width: parent.width - 26
            height: 14
            text: "Direct"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: parent.width - 15
            y: 5
            width: 9
            height: 10
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 3.6)
                ctx.lineTo(4.5, 1.3)
                ctx.lineTo(7.0, 3.6)
                ctx.moveTo(2.0, 6.4)
                ctx.lineTo(4.5, 8.7)
                ctx.lineTo(7.0, 6.4)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 276.5
        y: 415
        width: 42
        height: 14
        text: "Axes:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Repeater {
        model: [
            { rx: 326.5, lbl: "H" },
            { rx: 361.0, lbl: "V" },
            { rx: 394.5, lbl: "Both" }
        ]
        Item {
            x: modelData.rx
            y: 415
            width: 46
            height: 14
            Rectangle {
                x: 0
                y: 0
                width: 14
                height: 14
                radius: 7
                color: root.axisIndex === index ? root.chkOnBg : root.radOffBg
                Rectangle {
                    visible: root.axisIndex === index
                    anchors.centerIn: parent
                    width: 5
                    height: 5
                    radius: 2.5
                    color: root.chkOnTick
                }
            }
            Text {
                x: 18
                y: 0
                height: 14
                text: modelData.lbl
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.axisIndex = index
            }
        }
    }

    // Upper collapsed scroll well (y=437..455) masking top of Multiline Label (y=443..459)
    Item {
        x: 4
        y: 455
        width: 466
        height: 5
        clip: true
        Text {
            x: 0
            y: -12
            width: 466
            height: 16
            text: "Multiline Label"
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
    }
    Rectangle {
        x: 0
        y: 437
        width: root.width
        height: 18
        color: root.dark ? "#363636" : "#e4e4e4"
        Rectangle {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 1
            color: root.tblEven
        }
    }

    // Constraint table well (x=4, y=463, w=466, h=202, 19pt stripes to y=647 + 17pt bottom margin)
    Rectangle {
        x: 4
        y: 463
        width: 466
        height: 202
        color: root.tblBorder
        Rectangle {
            x: 1
            y: 1
            width: 464
            height: 200
            color: root.tblEven
            Item {
                x: 0
                y: 0
                width: 464
                height: 183
                clip: true
                Repeater {
                    model: 10
                    Rectangle {
                        x: 0
                        y: index * 19
                        width: 464
                        height: 19
                        color: (index % 2 === 0) ? root.tblEven : root.tblOdd
                    }
                }
            }
        }
    }

    // Selected constraint description & Call Site (y=669..709)
    Text {
        x: 4
        y: 669
        width: 466
        height: 16
        text: "Multiline Label"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 4
        y: 693
        width: 62
        height: 16
        text: "Call Site:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 66
        y: 693
        width: 404
        height: 16
        text: "Multiline Label"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Bottom filter search capsule (x=4, y=717, w=330.5, h=24, r=12)
    Rectangle {
        x: 3
        y: 716
        width: 332.5
        height: 26
        radius: 13
        color: root.fieldBorder
        Rectangle {
            x: 1
            y: 1
            width: 330.5
            height: 24
            radius: 12
            color: root.fieldBg
            Canvas {
                x: 8
                y: 5.5
                width: 13
                height: 13
                property color ink: root.placeholderInk
                onInkChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.arc(5.5, 5.5, 4.0, 0, Math.PI * 2)
                    ctx.moveTo(8.5, 8.5)
                    ctx.lineTo(11.6, 11.6)
                    ctx.stroke()
                }
            }
            Text {
                x: 24
                y: 4
                width: parent.width - 34
                height: 16
                text: "Filter Constraints"
                color: root.placeholderInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Bottom legend: ? Super Self Other (11pt, y=722)
    Text {
        x: 342.5
        y: 722
        width: 10
        height: 14
        text: "?"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 354.5
        y: 722
        width: 34
        height: 14
        text: "Super"
        color: root.superGreen
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 391.5
        y: 722
        width: 24
        height: 14
        text: "Self"
        color: root.selfYellow
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 416
        y: 722
        width: 36
        height: 14
        text: "Other"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
}
