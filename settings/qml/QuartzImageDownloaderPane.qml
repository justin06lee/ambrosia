import QtQuick
import Ambrosia

// Quartz Composer Image Downloader Inspector pane (QCImageDownloaderUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework (QCImageDownloaderUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool synchronousDownload: false
    property string maxCacheMb: ""
    property bool disableColorCorrection: false

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#fbfbfb" : "#050505"
    readonly property color noteText: "#515151"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color divColor: dark ? "#454343" : "#dedede"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color chkOffFill: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOnFill: dark ? "#4a4848" : "#d3d3d3"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

    component CardCheck: Item {
        id: cc
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 14; width: 215
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: cc.checked ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: ccChk
                anchors.fill: parent; visible: cc.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.5, 4.2); ctx.stroke();
                }
            }
        }
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: cc.label; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: cc.toggled() }
    }

    // Download Options
    Text { x: 26; y: 6; text: "Download Options"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle { x: 17; y: 18; width: 266; height: 123; radius: 10; color: root.cardFill }

    CardCheck { x: 34; y: 29; label: "Synchronous Download"; checked: root.synchronousDownload; onToggled: root.synchronousDownload = !root.synchronousDownload }

    Text { x: 51; y: 64; width: 129; horizontalAlignment: Text.AlignRight; text: "Maximum Cache Size:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle {
        x: 186; y: 60; width: 38; height: 21; radius: 5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.maxCacheMb; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: root.maxCacheMb = text
        }
    }
    Text { x: 230; y: 64; text: "Mb"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }

    Rectangle { x: 29; y: 87.5; width: 238; height: 1; color: root.divColor }

    Text {
        x: 36; y: 97; width: 228
        wrapMode: Text.WordWrap
        text: "Set cache size to 0 to disable\ncompletely caching."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.noteText
    }

    // Image Options
    Text { x: 26; y: 155; text: "Image Options"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle { x: 17; y: 167; width: 266; height: 41; radius: 10; color: root.cardFill }

    CardCheck { x: 30; y: 178; label: "Disable Color Correction"; checked: root.disableColorCorrection; onToggled: root.disableColorCorrection = !root.disableColorCorrection }
}
