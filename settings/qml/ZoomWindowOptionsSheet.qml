import QtQuick
import Ambrosia

// Accessibility Zoom Window Options sheet (ZoomWindowOptionsWindow, 424x268).
// Pixel-matched against macOS 27.3 UniversalAccess.framework (ZoomWindowOptionsWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 424
    implicitHeight: 268
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int windowPosition: 0  // 0=Stationary, 1=Follow mouse pointer, 2=Tiled along edge
    property int pointerStyle: 0    // 0=System pointer, 1=Crosshair
    property bool invertColors: false
    property bool toggleZoomShortcut: false
    property bool detachZoomShortcut: false

    signal adjustSizeClicked()
    signal doneClicked()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#dedddd" : "#272727"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    component RadioRow: Item {
        id: rr
        property bool checked: false
        property string label: ""
        signal clicked()
        x: 192; height: 16; width: 170
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: rr.checked ? root.radioOnFill : root.radioOffFill
            Rectangle {
                visible: rr.checked
                anchors.centerIn: parent
                width: 5; height: 5; radius: 2.5
                color: root.radioDot
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: rr.label
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
        }
        MouseArea { anchors.fill: parent; onClicked: rr.clicked() }
    }

    component CheckRow: Item {
        id: cr
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 20; height: 16; width: 380
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: cr.checked ? root.radioOnFill : root.radioOffFill
            Canvas {
                id: crCanvas
                anchors.fill: parent; visible: cr.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.radioDot.toString();
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: cr.label
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
        }
        MouseArea { anchors.fill: parent; onClicked: cr.toggled() }
    }

    Text {
        x: 76; y: 20; width: 108
        horizontalAlignment: Text.AlignRight
        text: "Window position:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    RadioRow { y: 20; label: "Stationary"; checked: root.windowPosition === 0; onClicked: root.windowPosition = 0 }
    RadioRow { y: 38; label: "Follow mouse pointer"; checked: root.windowPosition === 1; onClicked: root.windowPosition = 1 }
    RadioRow { y: 56; label: "Tiled along edge"; checked: root.windowPosition === 2; onClicked: root.windowPosition = 2 }

    Text {
        x: 76; y: 80; width: 108
        horizontalAlignment: Text.AlignRight
        text: "Pointer style:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    RadioRow { y: 80; label: "System pointer"; checked: root.pointerStyle === 0; onClicked: root.pointerStyle = 0 }
    RadioRow { y: 98; label: "Crosshair"; checked: root.pointerStyle === 1; onClicked: root.pointerStyle = 1 }

    Rectangle {
        x: 12; y: 133.5; width: 400; height: 1
        color: root.sepColor
    }

    CheckRow { y: 143; label: "Invert colors"; checked: root.invertColors; onToggled: root.invertColors = !root.invertColors }
    CheckRow { y: 165; label: "Hold ⌃⌥ to temporarily toggle zoom"; checked: root.toggleZoomShortcut; onToggled: root.toggleZoomShortcut = !root.toggleZoomShortcut }
    CheckRow { y: 188; label: "Hold ⌃⌘ to temporarily detach zoom view from pointer"; checked: root.detachZoomShortcut; onToggled: root.detachZoomShortcut = !root.detachZoomShortcut }

    Rectangle {
        x: 20; y: 224; width: 173; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Adjust Size and Location"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.adjustSizeClicked() }
    }

    Rectangle {
        x: 348; y: 224; width: 56; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Done"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
