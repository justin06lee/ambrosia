import QtQuick
import Ambrosia

// PDF Encryption & Permissions editor, pixel-matched to macOS 27.3
// PDFKit.framework PDFEncryptionOptionsEditor.nib (339×487 pt).
Rectangle {
    id: root

    implicitWidth: 339
    implicitHeight: 471
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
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

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color cbInk: dark ? "#e3e3e3" : "#343434"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color cbOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color cbOn: activeControls ? Theme.accent.bg : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color cbMark: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color disFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color applyFill: canApply ? (activeControls ? "#017aff" : btnFill) : disFill
    readonly property color applyInk: canApply ? (activeControls ? "#ffffff" : bodyInk) : disInk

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
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: pc.label; color: root.cbInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pc.toggled() }
    }

    // Require Password To Open Document (20,4 299×16)
    PermCheck { y: 4; checked: root.requireOpenPassword; label: "Require Password To Open Document"; onToggled: root.requireOpenPassword = !root.requireOpenPassword }

    // Open Password / Verify fields
    Text { x: 16; y: 32.5; width: 66; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 27; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                echoMode: TextInput.Password; Accessible.passwordEdit: true
                text: root.openPassword; onTextEdited: root.openPassword = text
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering; verticalAlignment: TextInput.AlignVCenter; clip: true
            }
        }
    }
    Text { x: 39; y: 64.5; width: 43; height: 16; text: "Verify:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 59; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                echoMode: TextInput.Password; Accessible.passwordEdit: true
                text: root.openVerify; onTextEdited: root.openVerify = text
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering; verticalAlignment: TextInput.AlignVCenter; clip: true
            }
        }
    }

    // Separator 1 (12,106.5 315×1)
    Rectangle { x: 12; y: 106.5; width: 315; height: 1; color: root.sepColor }

    // Permissions section
    Text { x: 20; y: 120.5; width: 120; height: 16; text: "Permissions"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    Text {
        x: 20; y: 144.5; width: 299; height: 32
        text: "Allow the following changes to be made without entering the owner password."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeightMode: Text.FixedHeight; lineHeight: 16; wrapMode: Text.WordWrap
    }

    PermCheck { y: 184; checked: root.allowPrinting; label: "Printing"; onToggled: root.allowPrinting = !root.allowPrinting }
    PermCheck { y: 206; checked: root.allowCopying; label: "Copying Text or Graphics"; onToggled: root.allowCopying = !root.allowCopying }
    PermCheck { y: 228; checked: root.allowPageChanges; label: "Inserting, Deleting, or Rotating Pages"; onToggled: root.allowPageChanges = !root.allowPageChanges }
    PermCheck { y: 250; checked: root.allowAnnotations; label: "Adding Annotations or Signatures"; onToggled: root.allowAnnotations = !root.allowAnnotations }
    PermCheck { y: 272; checked: root.allowFormFields; label: "Filling Existing Form Fields"; onToggled: root.allowFormFields = !root.allowFormFields }

    // Separator 2 (12,299.5 315×1)
    Rectangle { x: 12; y: 299.5; width: 315; height: 1; color: root.sepColor }

    // Owner Password section
    Text { x: 20; y: 313.5; width: 140; height: 16; text: "Owner Password"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    Text { x: 16; y: 345.5; width: 66; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 340; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                echoMode: TextInput.Password; Accessible.passwordEdit: true
                text: root.ownerPassword; onTextEdited: root.ownerPassword = text
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering; verticalAlignment: TextInput.AlignVCenter; clip: true
            }
        }
    }
    Text { x: 39; y: 377.5; width: 43; height: 16; text: "Verify:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 372; width: 222; height: 26; radius: 7; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 220; height: 24; radius: 6; color: root.fieldBg
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                echoMode: TextInput.Password; Accessible.passwordEdit: true
                text: root.ownerVerify; onTextEdited: root.ownerVerify = text
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering; verticalAlignment: TextInput.AlignVCenter; clip: true
            }
        }
    }

    // Bottom buttons: Reset (111.5,427 58.5×24), Cancel (182,427 66×24), Apply (260,427 59×24)
    Rectangle {
        x: 111.5; y: 427; width: 58.5; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Reset"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.resetClicked() }
    }
    Rectangle {
        x: 182; y: 427; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 260; y: 427; width: 59; height: 24; radius: 7
        color: root.applyFill
        Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: -1; anchors.verticalCenterOffset: 0.5; text: "Apply"; color: root.applyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { enabled: root.canApply; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.applyClicked() }
    }
}
