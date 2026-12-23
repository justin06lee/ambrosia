import QtQuick
import Ambrosia

// Traditional Chinese Sucheng Input Source preferences pane (TCIMSuchengPreferencesModule, 400x202).
// Pixel-matched against macOS 27.3 CoreChineseEngine.framework (TCIMSuchengPreferencesModule.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 400
    implicitHeight: 202
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var orientations: ["Horizontal", "Vertical"]
    property int orientationIndex: 0
    property var fontSizes: ["14", "16", "18", "24", "36"]
    property int fontSizeIndex: 4
    property bool predictiveCompletions: true
    property bool showCandidatesWhileTyping: true
    property bool adjustWordFrequency: false

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#dedddd" : "#272727"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

    component CheckRow: Item {
        id: cr
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 53; height: 16; width: 280
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: cr.checked ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: crCanvas
                anchors.fill: parent; visible: cr.checked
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
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: cr.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: cr.toggled() }
    }

    component PopupBtn: Rectangle {
        id: pb
        property string currentText: ""
        signal clicked()
        height: 24; radius: 6; color: root.btnFill
        Text { x: 12; width: parent.width - 32; anchors.verticalCenter: parent.verticalCenter; text: pb.currentText; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText; elide: Text.ElideRight }
        Canvas {
            id: pbChev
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
        MouseArea { anchors.fill: parent; onClicked: pb.clicked() }
    }

    Text { x: 53; y: 20; width: 130; text: "Candidate window:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Text { x: 65; y: 48; width: 75.5; text: "Orientation:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    PopupBtn {
        x: 144.5; y: 44; width: 109.5
        currentText: root.orientations[root.orientationIndex] || "Horizontal"
        onClicked: root.orientationIndex = (root.orientationIndex + 1) % root.orientations.length
    }

    Text { x: 65; y: 82; width: 62.5; text: "Font size:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    PopupBtn {
        x: 144.5; y: 78; width: 109.5
        currentText: root.fontSizeIndex >= 0 ? (root.fontSizes[root.fontSizeIndex] || "") : ""
        onClicked: root.fontSizeIndex = (root.fontSizeIndex + 1) % root.fontSizes.length
    }

    CheckRow { y: 114; label: "Show predictive completions"; checked: root.predictiveCompletions; onToggled: root.predictiveCompletions = !root.predictiveCompletions }
    CheckRow { y: 140; label: "Show candidates while typing"; checked: root.showCandidatesWhileTyping; onToggled: root.showCandidatesWhileTyping = !root.showCandidatesWhileTyping }
    CheckRow { y: 166; label: "Adjust word frequency"; checked: root.adjustWordFrequency; onToggled: root.adjustWordFrequency = !root.adjustWordFrequency }
}
