import QtQuick
import Ambrosia

// PDF Encryption & Permissions editor, pixel-matched to macOS 27.3
// PDFKit.framework PDFEncryptionOptionsEditor.nib (339×487 pt).
Rectangle {
    id: root

    implicitWidth: 339
    implicitHeight: 487
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool requireOpenPassword: true
    property string openPassword: ""
    property string openVerify: ""
    property bool allowPrinting: true
    property bool allowCopying: true
    property bool allowPageChanges: true
    property bool allowAnnotations: true
    property bool allowFormFields: true
    property string ownerPassword: ""
    property string ownerVerify: ""
    property bool canApply: true

    signal resetClicked()
    signal cancelClicked()
    signal applyClicked()

    readonly property color labelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color cbOff: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dark ? "#434141" : "#dbdbdb"
    readonly property color cbMark: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color disFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disInk: dark ? "#6d6d6d" : "#b8b8b8"

    component PermCheck: Item {
        id: pc
        property bool checked: true
        property string label: ""
        signal toggled()
        x: 20; width: 299; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: pc.checked ? root.cbOn : root.cbOff
            Canvas {
                visible: pc.checked; anchors.fill: parent
                property color ink: root.cbMark; onInkChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height)
                    c.strokeStyle = ink; c.lineWidth = 1.8; c.lineCap = "round"; c.lineJoin = "round"
                    c.beginPath(); c.moveTo(4.0, 8.2); c.lineTo(6.8, 11.2); c.lineTo(12.2, 4.8); c.stroke()
                }
            }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: pc.label; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pc.toggled() }
    }

    // Require Password To Open Document (20,20 299×16)
    PermCheck { y: 20; checked: root.requireOpenPassword; label: "Require Password To Open Document"; onToggled: root.requireOpenPassword = !root.requireOpenPassword }

    // Open Password / Verify fields
    Text { x: 18; y: 48; width: 66; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 43; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle { x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg }
    }
    Text { x: 41; y: 80; width: 43; height: 16; text: "Verify:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 75; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle { x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg }
    }

    // Separator 1 (12,122.5 315×1)
    Rectangle { x: 12; y: 122.5; width: 315; height: 1; color: root.sepColor }

    // Permissions section
    Text { x: 18; y: 136; width: 120; height: 16; text: "Permissions"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text {
        x: 18; y: 160; width: 303; height: 32
        text: "Allow the following changes to be made without entering the owner password."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; wrapMode: Text.WordWrap
    }

    PermCheck { y: 200; checked: root.allowPrinting; label: "Printing"; onToggled: root.allowPrinting = !root.allowPrinting }
    PermCheck { y: 222; checked: root.allowCopying; label: "Copying Text or Graphics"; onToggled: root.allowCopying = !root.allowCopying }
    PermCheck { y: 244; checked: root.allowPageChanges; label: "Inserting, Deleting, or Rotating Pages"; onToggled: root.allowPageChanges = !root.allowPageChanges }
    PermCheck { y: 266; checked: root.allowAnnotations; label: "Adding Annotations or Signatures"; onToggled: root.allowAnnotations = !root.allowAnnotations }
    PermCheck { y: 288; checked: root.allowFormFields; label: "Filling Existing Form Fields"; onToggled: root.allowFormFields = !root.allowFormFields }

    // Separator 2 (12,315.5 315×1)
    Rectangle { x: 12; y: 315.5; width: 315; height: 1; color: root.sepColor }

    // Owner Password section
    Text { x: 18; y: 329; width: 140; height: 16; text: "Owner Password"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 18; y: 361; width: 66; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 356; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle { x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg }
    }
    Text { x: 41; y: 393; width: 43; height: 16; text: "Verify:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 388; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle { x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg }
    }

    // Bottom buttons: Reset (111.5,443 58.5×24), Cancel (182,443 66×24), Apply (260,443 59×24)
    Rectangle {
        x: 111.5; y: 443; width: 58.5; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Reset"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.resetClicked() }
    }
    Rectangle {
        x: 182; y: 443; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 260; y: 443; width: 59; height: 24; radius: 7
        color: root.canApply ? root.btnFill : root.disFill
        Text { anchors.centerIn: parent; text: "Apply"; color: root.canApply ? root.bodyInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { enabled: root.canApply; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.applyClicked() }
    }
}
