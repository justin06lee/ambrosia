import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 ConfigurationProfilesUI.framework CloudConfigWelcomeController.nib (450x270).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string organizationName: "<DNL> Organzation Name (New)"
    property string descriptionText: "Device management is required and will allow this organization to set up email and network accounts, install and configure apps, and manage the settings of this Mac."
    property string learnMoreText: "Learn more about device management"
    property string statusText: "<DNL> Our status field"
    property bool busy: true

    signal learnMoreClicked()

    implicitWidth: 450
    implicitHeight: 270

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color linkInk: dark ? "#d2d2d2" : "#3f3f3f"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 20; y: 0; width: 410; height: 16
        text: root.organizationName
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 34; width: 410
        text: root.descriptionText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ink
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
    }

    Text {
        x: 20; y: 100; width: 410; height: 16
        text: root.learnMoreText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.linkInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.learnMoreClicked() }
    }

    Text {
        x: 20; y: 134; width: 410; height: 16
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Canvas {
        id: spinCanvas
        visible: root.busy
        x: 217; y: 158; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            var shades = root.dark
                ? ["#605f5f", "#585757", "#525050", "#494747", "#424040", "#3a3838", "#333131", "#2b2929"]
                : ["#b9b9b9", "#c2c2c2", "#cacaca", "#d3d3d3", "#dcdcdc", "#e5e5e5", "#eeeeee", "#f7f7f7"];
            ctx.lineWidth = 1.6; ctx.lineCap = "round";
            for (var i = 0; i < 8; i++) {
                var ang = -Math.PI / 2 - i * (Math.PI / 4);
                ctx.strokeStyle = shades[i];
                ctx.beginPath();
                ctx.moveTo(8 + Math.cos(ang) * 3.4, 8 + Math.sin(ang) * 3.4);
                ctx.lineTo(8 + Math.cos(ang) * 6.8, 8 + Math.sin(ang) * 6.8);
                ctx.stroke();
            }
        }
        Connections { target: root; function onDarkChanged() { spinCanvas.requestPaint(); } }
    }
}
