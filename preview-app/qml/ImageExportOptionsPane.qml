import QtQuick
import Ambrosia 1.0

// Preview/ImageKit image export options accessory pane matched to macOS 27.3
// ImageKit.framework/IKSavePanel.nib (370x521).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string formatValue: "PNG"
    property string encoderValue: "ASTC"
    property string blockSizeValue: "4x4"
    property string quartzFilterValue: "None"
    property real qualityValue: 0.85
    property string depthValue: "8-bit"
    property string compressionValue: "None"
    property bool includeAlpha: true
    property bool rotateWithoutModifying: true
    property string resolutionText: ""
    property string resolutionUnit: "pixels/inch"
    property bool createPdfA: false
    property bool createLinearizedPdf: false
    property bool flattenAnnotations: false
    property bool embedText: false
    property bool optimizeForScreen: false
    property bool saveImagesAsJpeg: false
    property string fileSizeText: ""

    signal permissionsRequested()

    implicitWidth: 370
    implicitHeight: 521
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color controlBg: dark ? "#353333" : "#ebebeb"
    readonly property color controlHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color controlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color sliderLeft: dark ? "#565454" : "#c5c5c5"
    readonly property color sliderRight: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    component RowLabel: Text {
        x: 26.5
        width: 87.5
        height: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    component PopUpControl: Rectangle {
        property string label: ""
        width: 224
        height: 24
        radius: 6
        color: popMa.containsMouse ? root.controlHover : root.controlBg

        Text {
            x: 12
            width: parent.width - 32
            height: parent.height
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 18
            y: 6
            width: 10
            height: 12
            property color ink: root.controlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Up chevron
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(8.0, 4.5)
                ctx.stroke()
                // Down chevron
                ctx.beginPath()
                ctx.moveTo(2.0, 7.5)
                ctx.lineTo(5.0, 10.2)
                ctx.lineTo(8.0, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
        }
    }

    component OptionCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 118
        width: 230
        height: 16

        Rectangle {
            x: 0
            y: 0.5
            width: 15
            height: 15
            radius: 4
            color: parent.checked ? root.chkOnBg : root.chkOffBg

            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color strokeInk: root.chkInk
                onStrokeInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = strokeInk
                    ctx.lineWidth = 1.85
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 8.0)
                    ctx.lineTo(6.4, 10.8)
                    ctx.lineTo(11.3, 4.3)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    // Format
    RowLabel { y: 26; text: "Format:" }
    PopUpControl { x: 118; y: 22; label: root.matchNib ? "<<FileFormats>>" : root.formatValue }

    // Encoder
    RowLabel { y: 52; text: "Encoder:" }
    PopUpControl { x: 118; y: 48; label: root.encoderValue }

    // Block size
    RowLabel { y: 78; text: "Block size:" }
    PopUpControl { x: 118; y: 74; label: root.blockSizeValue }

    // Quartz Filter
    RowLabel { y: 104; text: "Quartz Filter:" }
    PopUpControl { x: 118; y: 100; label: root.matchNib ? "<<QuartzFilters>>" : root.quartzFilterValue }

    // Quality slider
    RowLabel { y: 128; text: "Quality:" }
    Item {
        x: 118
        y: 127
        width: 224
        height: 32

        Rectangle {
            x: 2
            y: 5.5
            width: 220
            height: 6
            radius: 3
            color: root.sliderRight

            Rectangle {
                x: 0
                y: 0
                width: Math.max(6, Math.min(parent.width, (parent.width - 20) * root.qualityValue + 10))
                height: parent.height
                radius: 3
                color: root.sliderLeft
            }
        }

        // Elongated Liquid Glass slider pill knob (20x16 r=8)
        Rectangle {
            id: knob
            x: 2 + (220 - 20) * root.qualityValue
            y: 0.5
            width: 20
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }

        MouseArea {
            x: 2
            y: 0
            width: 220
            height: 18
            cursorShape: Qt.PointingHandCursor
            onPressed: function(m) { root.qualityValue = Math.max(0, Math.min(1, (m.x - 10) / 200)) }
            onPositionChanged: function(m) { if (pressed) root.qualityValue = Math.max(0, Math.min(1, (m.x - 10) / 200)) }
        }

        Text {
            x: 2
            y: 18
            height: 14
            text: root.matchNib ? "Label" : "Least"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryInk
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 191.5
            y: 18
            width: 32.5
            height: 14
            text: root.matchNib ? "Label" : "Best"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryInk
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }
    }

    // Depth
    RowLabel { y: 167; text: "Depth:" }
    PopUpControl { x: 118; y: 163; label: root.matchNib ? "<<bits/channel>>" : root.depthValue }

    // Compression
    RowLabel { y: 193; text: "Compression:" }
    PopUpControl { x: 118; y: 189; label: root.compressionValue }

    // Alpha & Rotate checkboxes
    OptionCheck {
        y: 219
        checked: root.includeAlpha
        label: "Alpha"
        onToggled: root.includeAlpha = !root.includeAlpha
    }
    OptionCheck {
        y: 245
        checked: root.rotateWithoutModifying
        label: "Rotate without modifying content"
        onToggled: root.rotateWithoutModifying = !root.rotateWithoutModifying
    }

    // Resolution row
    RowLabel { y: 271; text: "Resolution:" }
    Rectangle {
        x: 117
        y: 268
        width: 52
        height: 22
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: Text.AlignVCenter
            text: root.resolutionText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            clip: true
            onTextEdited: root.resolutionText = text
        }
    }
    PopUpControl {
        x: 174
        y: 267
        width: 168
        label: root.resolutionUnit
    }

    // PDF options checkboxes
    OptionCheck {
        y: 297
        checked: root.createPdfA
        label: "Create PDF/A"
        onToggled: root.createPdfA = !root.createPdfA
    }
    OptionCheck {
        y: 323
        checked: root.createLinearizedPdf
        label: "Create Linearized PDF"
        onToggled: root.createLinearizedPdf = !root.createLinearizedPdf
    }
    OptionCheck {
        y: 349
        checked: root.flattenAnnotations
        label: "Flatten Annotations"
        onToggled: root.flattenAnnotations = !root.flattenAnnotations
    }
    OptionCheck {
        y: 375
        checked: root.embedText
        label: "Embed Text"
        onToggled: root.embedText = !root.embedText
    }
    OptionCheck {
        y: 401
        checked: root.optimizeForScreen
        label: "Optimize images for screen"
        onToggled: root.optimizeForScreen = !root.optimizeForScreen
    }
    OptionCheck {
        y: 427
        checked: root.saveImagesAsJpeg
        label: "Save images as JPEG"
        onToggled: root.saveImagesAsJpeg = !root.saveImagesAsJpeg
    }

    // Permissions… button
    Rectangle {
        x: 118
        y: 449
        width: 107.5
        height: 24
        radius: 6
        color: permMa.containsMouse ? root.controlHover : root.controlBg

        Text {
            anchors.centerIn: parent
            text: "Permissions…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        MouseArea {
            id: permMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.permissionsRequested()
        }
    }

    // File Size row
    Text {
        x: 26.5
        y: 480
        width: 87.5
        height: 14
        text: "File Size:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 118
        y: 480
        width: 224
        height: 14
        text: root.matchNib ? "" : root.fileSizeText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
