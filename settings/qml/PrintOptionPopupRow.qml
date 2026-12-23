import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate PrintingUI.bundle/PMOptionPopupItemView.nib (478x32).
Item {
    id: root
    implicitWidth: 478
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string optionName: "<option name>"
    property string selectedValue: ""
    signal popupClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: popupChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12; y: 8; width: 380; height: 16
        text: root.optionName
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 408.5; y: 4; width: 57.5; height: 24; radius: 6
        color: root.btnFill

        Text {
            x: 10; y: 0; width: 28; height: 24
            visible: root.selectedValue.length > 0
            text: root.selectedValue
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: popupChev
            x: 36; y: 4; width: 16; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.btnInk.toString(); ctx.lineWidth = 1.4
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(5.0, 6.2); ctx.lineTo(8.0, 3.3); ctx.lineTo(11.0, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(5.0, 9.8); ctx.lineTo(8.0, 12.7); ctx.lineTo(11.0, 9.8); ctx.stroke()
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.popupClicked() }
    }
}
