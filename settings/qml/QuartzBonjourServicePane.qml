import QtQuick
import Ambrosia

// Quartz Composer Bonjour Service Type Inspector pane (QCBonjourServicesUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework (QCBonjourServicesUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string serviceType: "_afpovertcp._tcp."
    property var presets: ["_afpovertcp._tcp.", "_http._tcp.", "_ssh._tcp.", "_ipp._tcp."]

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#fbfbfb" : "#050505"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color comboBtnFill: dark ? "#323232" : "#ececec"
    readonly property color comboChev: dark ? "#e6e6e6" : "#222222"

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
            x: 203.5; y: 4; width: 19.5; height: 13.5; radius: 3.5
            color: root.comboBtnFill
            Canvas {
                id: bjChev
                anchors.fill: parent
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.comboChev.toString();
                    ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(6.2, 4.8); ctx.lineTo(9.7, 8.3); ctx.lineTo(13.2, 4.8); ctx.stroke();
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
