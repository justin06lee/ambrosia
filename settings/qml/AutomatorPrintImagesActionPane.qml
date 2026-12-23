import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool centerImage: false
    property bool scaleToFit: false
    property bool autoRotate: false
    property int orientation: 0
    property string copiesText: "1"

    implicitWidth: 356
    implicitHeight: 139
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color cbOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e2e1e1" : "#212121"
    readonly property color tileSelFill: root.dark ? "#878686" : "#c6c6c6"
    readonly property color tileSelBdr: root.dark ? "#878686" : "#afafaf"
    readonly property color tileOffFill: root.dark ? "#3c3a3a" : "#e6e6e6"
    readonly property color tileOffBdr: root.dark ? "#5b5959" : "#afafaf"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component Label11: Text {
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    component SmallCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.cbOnFill : root.cbOffFill
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 7.3); ctx.lineTo(6.1, 9.7); ctx.lineTo(10.3, 4.4)
                    ctx.stroke()
                }
            }
        }
        Label11 {
            x: 19; y: 0; height: 14
            verticalAlignment: Text.AlignVCenter
            text: parent.label
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    component OrientationTile: Rectangle {
        property int modeIndex: 0
        property bool selected: root.orientation === modeIndex
        width: 37; height: 36
        gradient: Gradient {
            GradientStop { position: 0.0; color: selected ? (root.dark ? "#878686" : "#c5c5c5") : (root.dark ? "#3b3939" : "#e5e5e5") }
            GradientStop { position: 1.0; color: selected ? (root.dark ? "#878686" : "#dadada") : (root.dark ? "#444242" : "#f7f7f7") }
        }
        border.width: 1
        border.color: selected ? root.tileSelBdr : root.tileOffBdr

        // Original Ambrosia paper-feed orientation glyph (arrow + folded page + figure)
        Canvas {
            anchors.fill: parent
            property bool isDark: root.dark
            property int m: parent.modeIndex
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                // Feed direction arrow on left
                var arrGrad = ctx.createLinearGradient(0, 7, 0, 29)
                arrGrad.addColorStop(0.0, isDark ? "#ffffff" : "#111111")
                arrGrad.addColorStop(1.0, isDark ? "rgba(255,255,255,0.2)" : "rgba(17,17,17,0.18)")
                ctx.fillStyle = arrGrad
                ctx.fillRect(8.5, 11.5, 2.5, 18.0)
                ctx.fillStyle = isDark ? "#ffffff" : "#111111"
                ctx.beginPath()
                ctx.moveTo(9.75, 6.5); ctx.lineTo(5.8, 12.0); ctx.lineTo(13.7, 12.0)
                ctx.closePath(); ctx.fill()

                // Folded white page on right
                ctx.fillStyle = "#ffffff"
                ctx.beginPath()
                ctx.moveTo(14.5, 7.5)
                ctx.lineTo(26.0, 7.5)
                ctx.lineTo(31.0, 12.5)
                ctx.lineTo(31.0, 29.5)
                ctx.lineTo(14.5, 29.5)
                ctx.closePath()
                ctx.fill()
                ctx.strokeStyle = "#444444"
                ctx.lineWidth = 0.8
                ctx.stroke()

                // Dog-ear fold
                ctx.fillStyle = "#c8c8c8"
                ctx.beginPath()
                ctx.moveTo(26.0, 7.5); ctx.lineTo(26.0, 12.5); ctx.lineTo(31.0, 12.5)
                ctx.closePath(); ctx.fill()

                // Oriented figure inside page
                ctx.save()
                ctx.translate(22.5, 19.5)
                if (m === 1) ctx.rotate(Math.PI / 2)
                else if (m === 2) ctx.rotate(-Math.PI / 2)
                ctx.fillStyle = "#111111"
                ctx.beginPath(); ctx.arc(0, -5.2, 1.8, 0, Math.PI * 2); ctx.fill()
                ctx.fillRect(-3.6, -2.5, 7.2, 1.7)
                ctx.fillRect(-1.6, -2.0, 3.2, 4.8)
                ctx.fillRect(-1.8, 2.5, 1.3, 4.2)
                ctx.fillRect(0.5, 2.5, 1.3, 4.2)
                ctx.restore()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.orientation = parent.modeIndex }
    }

    // Row 1: Options
    Label11 { x: 8; y: 10; width: 64; height: 14; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Options:" }
    SmallCheck { x: 80; y: 10; width: 58; checked: root.centerImage; label: "Center"; onToggled: root.centerImage = !root.centerImage }
    SmallCheck { x: 140.5; y: 10; width: 82; checked: root.scaleToFit; label: "Scale to Fit"; onToggled: root.scaleToFit = !root.scaleToFit }

    // Row 2: Orientation
    Label11 { x: 8; y: 32; width: 64; height: 14; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Orientation:" }
    OrientationTile { x: 80; y: 33; modeIndex: 0 }
    OrientationTile { x: 129; y: 33; modeIndex: 1 }
    OrientationTile { x: 178; y: 33; modeIndex: 2 }
    SmallCheck { x: 223; y: 32.5; width: 82; checked: root.autoRotate; label: "Auto rotate"; onToggled: root.autoRotate = !root.autoRotate }

    // Row 3: Copies
    Label11 { x: 8; y: 82; width: 64; height: 14; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Copies:" }
    Rectangle {
        x: 79; y: 77; width: 38; height: 24; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 6; y: 4; width: 26; height: 16
            text: root.copiesText
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
            onTextEdited: root.copiesText = text
        }
    }

    // Row 4: Printer
    Label11 { x: 8; y: 113; width: 64; height: 14; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Printer:" }
    Rectangle {
        x: 80; y: 110; width: 221; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: "Default Printer"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 9; height: 12
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.5); ctx.lineTo(4.5, 2.2); ctx.lineTo(6.8, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.5); ctx.lineTo(4.5, 9.8); ctx.lineTo(6.8, 7.5)
                ctx.stroke()
            }
        }
    }
}
