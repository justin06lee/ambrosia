// AvbChangeRequestUnsatisfiableSheet.qml — macOS 27.3 AVB Unsatisfiable Change Request dialog
// Nib: AVB Configuration.app/AACChangeRequestUnsatisfiableWindowController.nib (480x148)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 148
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string headingText: ""
    property string detailText: ""
    property bool ignoreUnsatisfiable: true
    signal ignoreRequestClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color checkLabelInk: dark ? "#dedddd" : "#272727"
    readonly property color checkMarkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"

    // Left icon bezel (74x74 at x: 18, y: 18)
    Canvas {
        id: avbBezel
        x: 18; y: 18; width: 74; height: 74
        property bool dk: root.dark
        onDkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var rim = dk ? "#6a6969" : "#ffffff"
            var capFill = dk ? "#2d2b2b" : "#f5f5f5"

            ctx.fillStyle = capFill
            ctx.beginPath()
            ctx.moveTo(2, 8.5); ctx.lineTo(2, 5); ctx.quadraticCurveTo(2, 2, 5, 2)
            ctx.lineTo(69, 2); ctx.quadraticCurveTo(72, 2, 72, 5); ctx.lineTo(72, 8.5)
            ctx.closePath(); ctx.fill()

            ctx.beginPath()
            ctx.moveTo(2, 65.5); ctx.lineTo(2, 69); ctx.quadraticCurveTo(2, 72, 5, 72)
            ctx.lineTo(69, 72); ctx.quadraticCurveTo(72, 72, 72, 69); ctx.lineTo(72, 65.5)
            ctx.closePath(); ctx.fill()

            ctx.strokeStyle = rim
            ctx.lineWidth = 2.0; ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(1, 7.5); ctx.lineTo(1, 5.5); ctx.quadraticCurveTo(1, 1, 5.5, 1)
            ctx.lineTo(68.5, 1); ctx.quadraticCurveTo(73, 1, 73, 5.5); ctx.lineTo(73, 7.5)
            ctx.stroke()

            ctx.beginPath()
            ctx.moveTo(1, 66.5); ctx.lineTo(1, 68.5); ctx.quadraticCurveTo(1, 73, 5.5, 73)
            ctx.lineTo(68.5, 73); ctx.quadraticCurveTo(73, 73, 73, 68.5); ctx.lineTo(73, 66.5)
            ctx.stroke()
        }
    }

    Text {
        x: 96; y: 20; width: 366; height: 16
        text: root.headingText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelInk
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 96; y: 44; width: 366; height: 16
        text: root.detailText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 98; y: 68; width: 16; height: 16; radius: 4.5
        color: root.ignoreUnsatisfiable ? root.cbOnFill : root.cbOffFill
        Canvas {
            id: ignChk
            anchors.fill: parent
            visible: root.ignoreUnsatisfiable
            property bool dk: root.dark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.checkMarkInk
                ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
        }
    }
    Text {
        x: 120; y: 68; height: 16
        text: "Ignore unsatisfiable requests"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.checkLabelInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 96; y: 66; width: 230; height: 20
        onClicked: { root.ignoreUnsatisfiable = !root.ignoreUnsatisfiable; ignChk.requestPaint() }
    }

    Rectangle {
        x: 347.5; y: 104; width: 112.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Ignore request"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.ignoreRequestClicked() }
    }
}
