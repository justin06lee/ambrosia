import QtQuick
import Ambrosia

// VoiceOver Add Pronunciation sheet (SCRUIAddPronunciation, 515x204).
// Pixel-matched against macOS 27.3 ScreenReaderUIServer (SCRUIAddPronunciation.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 515
    implicitHeight: 204
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string sourceText: ""
    property string substitutionText: ""
    property var applications: ["All Applications"]
    property int applicationIndex: 0
    property bool ignoreCase: true

    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#dedddd" : "#272727"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

    Text {
        x: 107; y: 18; width: 160
        text: "Add new Pronunciation:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Text {
        x: 103; y: 59; width: 81
        horizontalAlignment: Text.AlignRight
        text: "Text:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    Rectangle {
        x: 192; y: 54; width: 304; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter
            text: root.sourceText; onTextChanged: root.sourceText = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true
        }
    }

    Text {
        x: 103; y: 89; width: 81
        horizontalAlignment: Text.AlignRight
        text: "Substitution:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    Rectangle {
        x: 192; y: 84; width: 304; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter
            text: root.substitutionText; onTextChanged: root.substitutionText = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true
        }
    }

    Text {
        x: 103; y: 121; width: 81
        horizontalAlignment: Text.AlignRight
        text: "Use in:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 192; y: 117; width: 141; height: 24; radius: 6; color: root.btnFill
        Text {
            x: 12; width: parent.width - 32; anchors.verticalCenter: parent.verticalCenter
            text: root.applications[root.applicationIndex] || "All Applications"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText; elide: Text.ElideRight
        }
        Canvas {
            id: useInChev
            x: parent.width - 19; y: 5; width: 14; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.btnText.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(4, 5.5); ctx.lineTo(7, 2.5); ctx.lineTo(10, 5.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(4, 8.5); ctx.lineTo(7, 11.5); ctx.lineTo(10, 8.5); ctx.stroke();
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.applicationIndex = (root.applicationIndex + 1) % Math.max(1, root.applications.length)
        }
    }

    Item {
        x: 400.5; y: 122; width: 96; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.ignoreCase ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: ignChk
                anchors.fill: parent; visible: root.ignoreCase
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: "Ignore Case"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
        }
        MouseArea { anchors.fill: parent; onClicked: root.ignoreCase = !root.ignoreCase }
    }

    Rectangle {
        x: 20; y: 158; width: 24; height: 24; radius: 12; color: root.btnFill
        Text { anchors.centerIn: parent; text: "?"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 315; y: 158; width: 84; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 411; y: 158; width: 84; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
