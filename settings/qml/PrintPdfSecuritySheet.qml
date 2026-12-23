import QtQuick
import Ambrosia

// Print Dialog PDF Security Options sheet (PMSavePDFAccessory, 421x325).
// Pixel-matched against macOS 27.3 PrintingPrivate.framework (PMSavePDFAccessory.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 421
    implicitHeight: 325
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool requireOpenPassword: false
    property string openPassword: ""
    property string openVerify: ""
    property bool requireCopyPassword: false
    property bool requirePrintPassword: false
    property string ownerPassword: ""
    property string ownerVerify: ""

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color checkText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    component CheckRow: Item {
        id: cr
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 20
        width: 381
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: cr.checked ? root.checkOnFill : root.checkOffFill

            Canvas {
                id: tick
                visible: cr.checked
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset();
                    ctx.strokeStyle = root.checkGlyph; ctx.lineWidth = 1.8;
                    ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.4); ctx.lineTo(6.7, 11.2); ctx.lineTo(11.8, 4.7);
                    ctx.stroke();
                }
                Connections { target: root; function onDarkChanged() { tick.requestPaint(); } }
                Connections { target: cr; function onCheckedChanged() { tick.requestPaint(); } }
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: cr.label
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.checkText
        }
        MouseArea { anchors.fill: parent; onClicked: cr.toggled() }
    }

    component SecField: Rectangle {
        id: sf
        property string value: ""
        property bool editable: true
        signal edited(string v)
        x: 121
        width: 197
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            enabled: sf.editable
            text: sf.value
            onTextEdited: sf.edited(text)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    CheckRow { y: 20; checked: root.requireOpenPassword; label: "Require password to open document"; onToggled: root.requireOpenPassword = !root.requireOpenPassword }

    Text { x: 50; y: 48; width: 66; horizontalAlignment: Text.AlignRight; text: "Password:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    SecField { y: 43; editable: root.requireOpenPassword; value: root.openPassword; onEdited: function(v) { root.openPassword = v; } }

    Text { x: 50; y: 82; width: 66; horizontalAlignment: Text.AlignRight; text: "Verify:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    SecField { y: 77; editable: root.requireOpenPassword; value: root.openVerify; onEdited: function(v) { root.openVerify = v; } }

    CheckRow { y: 135; checked: root.requireCopyPassword; label: "Require password to copy text, images and other content"; onToggled: root.requireCopyPassword = !root.requireCopyPassword }
    CheckRow { y: 157; checked: root.requirePrintPassword; label: "Require password to print document"; onToggled: root.requirePrintPassword = !root.requirePrintPassword }

    Text { x: 50; y: 185; width: 66; horizontalAlignment: Text.AlignRight; text: "Password:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    SecField { y: 180; editable: root.requireCopyPassword || root.requirePrintPassword; value: root.ownerPassword; onEdited: function(v) { root.ownerPassword = v; } }

    Text { x: 50; y: 219; width: 66; horizontalAlignment: Text.AlignRight; text: "Verify:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    SecField { y: 214; editable: root.requireCopyPassword || root.requirePrintPassword; value: root.ownerVerify; onEdited: function(v) { root.ownerVerify = v; } }

    Rectangle {
        x: 257; y: 281; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 335; y: 281; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.accepted() }
    }
}
