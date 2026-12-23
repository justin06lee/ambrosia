// ContactsPrintStylePane.qml — Contacts Print panel style selector accessory pane
// Nib: macOS 27.3 Contacts.app/ABPrintPanel.nib (400×350 pt)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 400
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int styleIndex: 0

    readonly property var styles: ["Mailing Labels", "Envelopes", "Lists"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color popupBg: dark ? "#353333" : "#ebebeb"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 20; y: 10
        text: "Style:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }

    Item {
        x: 59.5; y: 6; width: 320.5; height: 24
        Rectangle { anchors.fill: parent; radius: 6; color: root.popupBg }
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.styles[root.styleIndex]
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlText
        }
        Canvas {
            id: abpChev
            width: 12; height: 16
            anchors.right: parent.right; anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            Connections { target: root; function onDarkChanged() { abpChev.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.2); ctx.lineTo(6.0, 3.0); ctx.lineTo(9.2, 6.2)
                ctx.moveTo(2.8, 9.8); ctx.lineTo(6.0, 13.0); ctx.lineTo(9.2, 9.8)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.styleIndex = (root.styleIndex + 1) % root.styles.length
        }
    }
}
