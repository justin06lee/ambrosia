import QtQuick
import Ambrosia

// Keychain Access Certificate Preference editor, pixel-matched to macOS 26
// Keychain Access.app CertificatePrefEditor.nib (534×326 pt).
Rectangle {
    id: root

    implicitWidth: 534
    implicitHeight: 326
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string itemName: ""
    property string whereText: ""
    property string preferredCertificate: ""
    property bool canSave: false

    signal saveClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#5f5f5f" : "#a3a3a3"
    readonly property color boxBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: Theme.dark ? "#353535" : "#e5e5e5"

    Text { x: 112.5; y: 23; width: 38; height: 14; text: "Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 154.5; y: 18; width: 360.5; height: 24; radius: 6; color: root.fieldBorder
        Rectangle { x: 1; y: 1; width: 358.5; height: 22; radius: 5; color: root.fieldBg }
    }

    Text { x: 109; y: 50; width: 41.5; height: 14; text: "Where:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 154.5; y: 45; width: 360.5; height: 24; radius: 6; color: root.fieldBorder
        Rectangle { x: 1; y: 1; width: 358.5; height: 22; radius: 5; color: root.fieldBg }
    }

    Text { x: 35.5; y: 79; width: 115; height: 14; text: "Preferred Certificate:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 155.5; y: 76; width: 190; height: 20; radius: 5; color: root.ctrlFill
        Canvas {
            x: parent.width - 15; y: 4.5; width: 11; height: 11
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = Theme.dark ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(2.8, 4.2); ctx.lineTo(5.5, 1.5); ctx.lineTo(8.2, 4.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(2.8, 6.8); ctx.lineTo(5.5, 9.5); ctx.lineTo(8.2, 6.8); ctx.stroke()
            }
        }
    }

    // Certificate details box (20,105 494×174)
    Rectangle { x: 20; y: 105; width: 494; height: 174; color: root.boxBg; border.width: 1; border.color: root.boxBorder }

    // Save Changes small button (419.5,287 94.5×20)
    Rectangle {
        x: 419.5; y: 287; width: 94.5; height: 20; radius: 5
        color: root.canSave ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; text: "Save Changes"; color: root.canSave ? (Theme.dark ? "#dfdfdf" : "#232323") : root.disInk; font.family: Theme.uiFont; font.pixelSize: 11 }
        MouseArea { enabled: root.canSave; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saveClicked() }
    }
}
