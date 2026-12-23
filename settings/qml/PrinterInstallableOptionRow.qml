import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate PMPrinterInfo.bundle/InstallableOptions.nib (386x20).
Item {
    id: root
    implicitWidth: 386
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string labelText: "Label"
    property string selectedChoice: "Choices"
    signal popupClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: smallChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0; y: 3; width: 294; height: 14
        text: root.labelText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 304; y: 0; width: 82; height: 20; radius: 5
        color: root.btnFill

        Text {
            x: 9; y: 0; width: 52; height: 20
            text: root.selectedChoice
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: smallChev
            x: 64; y: 3; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.btnInk.toString(); ctx.lineWidth = 1.25
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.2, 5.4); ctx.lineTo(6.8, 2.8); ctx.lineTo(9.4, 5.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.2, 8.6); ctx.lineTo(6.8, 11.2); ctx.lineTo(9.4, 8.6); ctx.stroke()
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.popupClicked() }
    }
}
