import QtQuick
import Ambrosia

// Quartz Composer Bonjour Service Type Inspector pane (QCBonjourServicesUI-view-300x400, 300x400).
// Pixel-matched against macOS 26 QuartzComposer.framework (QCBonjourServicesUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string serviceType: "_afpovertcp._tcp."
    property var presets: ["_afpovertcp._tcp.", "_http._tcp.", "_ssh._tcp.", "_ipp._tcp."]

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color ctrlText: dark ? "#dddddd" : "#262626"
    readonly property color cardFill: dark ? "#252525" : "#eeeeee"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#393939" : "#cacaca"
    readonly property color comboBtnFill: dark ? "#2b2b2b" : "#e8e8e8"
    readonly property color comboChev: dark ? "#dfdfdf" : "#232323"

    Text { x: 26; y: 6; text: "Bonjour Service Type"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle { x: 17; y: 18; width: 266; height: 64; radius: 10; color: root.cardFill }

    Rectangle {
        x: 36; y: 37; width: 227; height: 22; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder

        TextInput {
            x: 6; y: 0; width: 194; height: 22
            verticalAlignment: TextInput.AlignVCenter
            text: root.serviceType
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.ctrlText
            onTextEdited: root.serviceType = text
        }

        Rectangle {
            x: 203.5; y: 3; width: 20; height: 16; radius: 4
            color: root.comboBtnFill
            Canvas {
                id: bjChev
                anchors.fill: parent
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.comboChev.toString();
                    ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(6.5, 6.2); ctx.lineTo(10.0, 9.8); ctx.lineTo(13.5, 6.2); ctx.stroke();
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    var idx = root.presets.indexOf(root.serviceType);
                    root.serviceType = root.presets[(idx + 1) % root.presets.length];
                }
            }
        }
    }
}
