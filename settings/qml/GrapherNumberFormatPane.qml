import QtQuick
import Ambrosia

// Grapher Number Format inspector pane (NumberFormat-win-302x486, 302x486).
// Pixel-matched against macOS 27.3 Grapher.app (NumberFormat.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 302
    implicitHeight: 486
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int decimals: 10
    property bool removeTrailingZeros: false
    property int notationIndex: 0
    property int useNotationIndex: 0
    property int exponentLimit: 10
    property bool superscriptExponent: false
    property bool displayAsPower: false
    property string sampleValue: "3.1415926"

    readonly property var notationOptions: ["Scientific", "Engineering"]
    readonly property var useOptions: ["Never", "From:", "Always"]

    readonly property color labelText: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color ctrlText: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color popText: dark ? "#e6e6e6" : "#2f2f2f"
    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color popFill: dark ? "#424141" : "#e9e9e9"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#474646" : "#dbdbdb"
    readonly property color chkOffFill: dark ? "#484747" : "#e5e5e5"
    readonly property color chkOnFill: dark ? "#525151" : "#dddddd"
    readonly property color chkGlyph: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color stepFill: dark ? "#424141" : "#e9e9e9"
    readonly property color stepDiv: dark ? "#636262" : "#cfcfcf"
    readonly property color stepChev: dark ? "#b2b2b2" : "#858585"

    component SmallCheck: Item {
        id: sc
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 14; width: 170
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: sc.checked ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: scChk
                anchors.fill: parent; visible: sc.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.5, 4.2); ctx.stroke();
                }
            }
        }
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: sc.label; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: sc.toggled() }
    }

    component SmallPopUp: Rectangle {
        id: sp
        property string text: ""
        signal cycled()
        height: 20; radius: 5; color: root.popFill
        Text {
            x: 10; width: parent.width - 26; anchors.verticalCenter: parent.verticalCenter
            text: sp.text; font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText
            elide: Text.ElideRight
        }
        Canvas {
            id: spChev
            x: parent.width - 16; y: 4; width: 10; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(2.5, 4.5); ctx.lineTo(5.0, 2.0); ctx.lineTo(7.5, 4.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(2.5, 7.5); ctx.lineTo(5.0, 10.0); ctx.lineTo(7.5, 7.5); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: sp.cycled() }
    }

    // --- Digits ---
    Text { x: 22; y: 2; text: "Digits"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle { x: 13; y: 16; width: 276; height: 67; radius: 10; color: root.cardFill }

    Text { x: 26; y: 30; text: "Number of Decimals:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle {
        x: 147; y: 26; width: 34; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; horizontalAlignment: TextInput.AlignRight
            text: String(root.decimals)
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: { var v = parseInt(text); if (!isNaN(v)) root.decimals = Math.max(0, Math.min(20, v)); }
        }
    }
    Rectangle {
        x: 185; y: 25.5; width: 19.5; height: 24; radius: 6; color: root.stepFill
        Rectangle { x: 2.5; y: 11.5; width: parent.width - 5; height: 1; color: root.stepDiv }
        Canvas {
            id: decStepCv
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.stepChev.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(6.2, 8.2); ctx.lineTo(9.75, 4.7); ctx.lineTo(13.3, 8.2); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(6.2, 15.8); ctx.lineTo(9.75, 19.3); ctx.lineTo(13.3, 15.8); ctx.stroke();
            }
        }
        MouseArea {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; height: 12
            onClicked: root.decimals = Math.min(20, root.decimals + 1)
        }
        MouseArea {
            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 12
            onClicked: root.decimals = Math.max(0, root.decimals - 1)
        }
    }
    SmallCheck { x: 29; y: 55; label: "Remove Trailing Zeros"; checked: root.removeTrailingZeros; onToggled: root.removeTrailingZeros = !root.removeTrailingZeros }

    // --- Notation ---
    Text { x: 22; y: 94; text: "Notation"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle { x: 13; y: 108; width: 276; height: 76; radius: 10; color: root.cardFill }

    Text { x: 24; y: 120; text: "Notation:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    SmallPopUp {
        x: 79.5; y: 119; width: 128; text: root.notationOptions[root.notationIndex]
        onCycled: root.notationIndex = (root.notationIndex + 1) % root.notationOptions.length
    }
    Text { x: 24; y: 153; text: "Use:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    SmallPopUp {
        x: 79.5; y: 149.5; width: 128; text: root.useOptions[root.useNotationIndex]
        onCycled: root.useNotationIndex = (root.useNotationIndex + 1) % root.useOptions.length
    }
    Text { x: 215.5; y: 152; text: "10"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Text { x: 232.5; y: 143; text: "\u00b1"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle {
        x: 240.5; y: 139; width: 24; height: 20; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 3; anchors.rightMargin: 4
            verticalAlignment: TextInput.AlignVCenter; horizontalAlignment: TextInput.AlignRight
            text: String(root.exponentLimit)
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: { var v = parseInt(text); if (!isNaN(v)) root.exponentLimit = Math.max(0, Math.min(99, v)); }
        }
    }

    // --- Exponent ---
    Text { x: 22; y: 195; text: "Exponent"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle { x: 13; y: 209; width: 276; height: 59; radius: 10; color: root.cardFill }

    SmallCheck { x: 29; y: 216; label: "Superscript Exponent"; checked: root.superscriptExponent; onToggled: root.superscriptExponent = !root.superscriptExponent }
    SmallCheck { x: 29; y: 238; label: "Display Number as Power"; checked: root.displayAsPower; onToggled: root.displayAsPower = !root.displayAsPower }

    // --- Sample ---
    Text { x: 22; y: 279; text: "Sample"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle { x: 13; y: 293; width: 276; height: 126; radius: 10; color: root.cardFill }

    Text { x: 26; y: 309; text: "Value:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle {
        x: 64.5; y: 302; width: 211.5; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.sampleValue
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: root.sampleValue = text
        }
    }
}
