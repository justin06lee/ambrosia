import QtQuick
import Ambrosia

// Quartz Filters Monochrome Image Sampling pane (ComponentImageMonoSampling-view-520x152, 520x161).
// Pixel-matched against macOS 27.3 QuartzFilters.framework (ComponentImageMonoSampling.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 520
    implicitHeight: 161
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int qualityIndex: 0
    property bool setScale: true
    property string scalePercent: ""
    property bool setResolution: true
    property string resolutionPpi: ""
    property bool constrainSize: true
    property string minPixels: ""
    property string maxPixels: ""

    readonly property var qualityOptions: ["Low", "Medium", "High"]

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#fbfbfb" : "#050505"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    component CheckRow: Item {
        id: chk
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 16; width: 120
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: chk.checked ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: chkCv
                anchors.fill: parent; visible: chk.checked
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
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: chk.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: chk.toggled() }
    }

    Text { x: 178.5; y: 14; width: 48.5; horizontalAlignment: Text.AlignRight; text: "Quality:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 235; y: 10; width: 96; height: 24; radius: 6; color: root.popFill
        Text {
            x: 12; width: parent.width - 30; anchors.verticalCenter: parent.verticalCenter
            text: root.qualityOptions[root.qualityIndex]
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.popText
        }
        Canvas {
            id: qChev
            x: parent.width - 19; y: 5; width: 12; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.qualityIndex = (root.qualityIndex + 1) % root.qualityOptions.length }
    }

    CheckRow { x: 148; y: 50; width: 82; label: "Set Scale"; checked: root.setScale; onToggled: root.setScale = !root.setScale }
    Rectangle {
        x: 234; y: 45; width: 52; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.scalePercent; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
            onTextEdited: root.scalePercent = text
        }
    }
    Text { x: 293; y: 50; text: "%"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }

    CheckRow { x: 117.5; y: 84; width: 112; label: "Set Resolution"; checked: root.setResolution; onToggled: root.setResolution = !root.setResolution }
    Rectangle {
        x: 234; y: 79; width: 52; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.resolutionPpi; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
            onTextEdited: root.resolutionPpi = text
        }
    }
    Text { x: 293; y: 84; text: "Pixels / Inch"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }

    CheckRow { x: 117.5; y: 116; width: 112; label: "Constrain Size"; checked: root.constrainSize; onToggled: root.constrainSize = !root.constrainSize }
    Rectangle {
        x: 234; y: 111; width: 52; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.minPixels; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
            onTextEdited: root.minPixels = text
        }
    }
    Text { x: 250; y: 140; width: 20; horizontalAlignment: Text.AlignHCenter; text: "Min"; font.family: Theme.uiFont; font.pixelSize: 9; color: root.labelText }

    Rectangle {
        x: 292; y: 111; width: 52; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.maxPixels; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
            onTextEdited: root.maxPixels = text
        }
    }
    Text { x: 307; y: 140; width: 22.5; horizontalAlignment: Text.AlignHCenter; text: "Max"; font.family: Theme.uiFont; font.pixelSize: 9; color: root.labelText }
    Text { x: 351; y: 116; text: "Pixels"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
}
