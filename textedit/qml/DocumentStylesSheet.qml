import QtQuick
import Ambrosia

// AppKit Document & Favorite Styles Browser Sheet (AppKit.framework/NSFontOptionsPanel.nib, 450x225).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 450
    implicitHeight: 225
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false

    property int selectedTab: 0 // 0 = Document Styles, 1 = Favorite Styles
    property string selectedStyleName: "Default"

    property string previewSample: "Preview"
    property string previewDescription: "Helvetica Regular 12.0"

    signal removeFavoriteClicked()
    signal selectClicked()
    signal applyClicked()
    signal doneClicked()
    signal stylePopupClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color segSelected: dk ? "#4f4d4d" : "#cdcdcd"
    readonly property color navRim: dk ? "#2f2d2d" : "#f2f2f2"
    readonly property color navGlyph: dk ? "#908f8f" : "#969696"
    readonly property color chevronColor: dk ? "#d6d6d6" : "#2b2b2b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Segmented mode switch: Document Styles | Favorite Styles (115.5, 20, 219x20)
    Rectangle {
        x: 115.5
        y: 20
        width: 219
        height: 20
        radius: 5
        color: root.ctrlFill

        Rectangle {
            x: root.selectedTab === 0 ? 0 : 109.5
            y: 0
            width: 109.5
            height: 20
            radius: 5
            color: root.segSelected
        }

        Text {
            x: 0
            y: 0
            width: 109.5
            height: 20
            text: "Document Styles"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selectedTab = 0
            }
        }

        Text {
            x: 109.5
            y: 0
            width: 109.5
            height: 20
            text: "Favorite Styles"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selectedTab = 1
            }
        }
    }

    // White style preview paper card (20, 48, 410x95)
    Rectangle {
        x: 20
        y: 48
        width: 410
        height: 95
        radius: 5
        color: (root.dk && !root.matchNib) ? "#1e1e1e" : "#ffffff"

        Text {
            x: 19
            y: 26.5
            width: 372
            height: 14
            text: root.previewSample
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.dk ? "#ffffff" : "#050505"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        Text {
            x: 19
            y: 72
            width: 372
            height: 14
            text: root.previewDescription
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.dk ? "#ffffff" : "#050505"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
    }

    // 5 Style navigation square buttons (x=82 + i*28, y=153.5, 25x16)
    Repeater {
        model: 5
        Rectangle {
            x: 82 + index * 28
            y: 153.5
            width: 25
            height: 16
            radius: 4
            color: root.bgColor
            border.width: 1
            border.color: root.navRim

            Canvas {
                property int idx: index
                property color ink: root.navGlyph
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.fillStyle = ink
                    ctx.lineWidth = 1.2
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    var cx = width / 2, cy = height / 2
                    if (idx === 0) {
                        // |<-
                        ctx.beginPath()
                        ctx.moveTo(cx - 4.5, cy - 3.0); ctx.lineTo(cx - 4.5, cy + 3.0)
                        ctx.moveTo(cx + 4.0, cy); ctx.lineTo(cx - 2.5, cy)
                        ctx.moveTo(cx + 0.2, cy - 2.6); ctx.lineTo(cx - 2.5, cy); ctx.lineTo(cx + 0.2, cy + 2.6)
                        ctx.stroke()
                    } else if (idx === 1) {
                        // <-
                        ctx.beginPath()
                        ctx.moveTo(cx + 3.5, cy); ctx.lineTo(cx - 3.5, cy)
                        ctx.moveTo(cx - 0.5, cy - 2.8); ctx.lineTo(cx - 3.5, cy); ctx.lineTo(cx - 0.5, cy + 2.8)
                        ctx.stroke()
                    } else if (idx === 2) {
                        // center dot/square
                        ctx.fillRect(cx - 1.5, cy - 1.5, 3, 3)
                    } else if (idx === 3) {
                        // ->
                        ctx.beginPath()
                        ctx.moveTo(cx - 3.5, cy); ctx.lineTo(cx + 3.5, cy)
                        ctx.moveTo(cx + 0.5, cy - 2.8); ctx.lineTo(cx + 3.5, cy); ctx.lineTo(cx + 0.5, cy + 2.8)
                        ctx.stroke()
                    } else {
                        // ->|
                        ctx.beginPath()
                        ctx.moveTo(cx + 4.5, cy - 3.0); ctx.lineTo(cx + 4.5, cy + 3.0)
                        ctx.moveTo(cx - 4.0, cy); ctx.lineTo(cx + 2.5, cy)
                        ctx.moveTo(cx - 0.2, cy - 2.6); ctx.lineTo(cx + 2.5, cy); ctx.lineTo(cx - 0.2, cy + 2.6)
                        ctx.stroke()
                    }
                }
            }
        }
    }

    // Favorite style popup (229, 152, 140x20)
    Rectangle {
        x: 229
        y: 152
        width: 140
        height: 20
        radius: 5
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 9
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedStyleName
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 10
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 3.8)
                ctx.lineTo(4.5, 1.5)
                ctx.lineTo(7.0, 3.8)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 6.2)
                ctx.lineTo(4.5, 8.5)
                ctx.lineTo(7.0, 6.2)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.stylePopupClicked()
        }
    }

    component FooterButton: Rectangle {
        property string label: ""
        signal triggered()
        y: 189
        height: 20
        radius: 5
        color: ma.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }

    FooterButton { x: 20; width: 140; label: "Remove from Favorites"; onTriggered: root.removeFavoriteClicked() }
    FooterButton { x: 198; width: 72; label: "Select"; onTriggered: root.selectClicked() }
    FooterButton { x: 278; width: 72; label: "Apply"; onTriggered: root.applyClicked() }
    FooterButton { x: 358; width: 72; label: "Done"; onTriggered: root.doneClicked() }
}
