import QtQuick
import Ambrosia

// Photos iCloud Photos onboarding setup screen, pixel-matched to macOS 27.3 Photos'
// IPXiCloudSetupViewController.nib (1052×672 pt).
Rectangle {
    id: root

    implicitWidth: 1052
    implicitHeight: 672
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string heading: "iCloud Photos"
    property string body: "With iCloud Photos, you can store your entire collection of photos and videos in iCloud and access them from your Mac, iPhone, or iPad, or any web browser on iCloud.com. Photos and videos you take with your iPhone or iPad automatically appear in Photos on all your devices. And all your albums, edits, and favorites are kept up to date everywhere."
    property string learnMoreLabel: "Learn more"
    property string primaryLabel: "Use iCloud Photos"
    property string secondaryLabel: "Not now"
    property string footerNote: "Uploads to and downloads from iCloud Photos will require an internet connection."

    signal learnMoreClicked()
    signal useICloudClicked()
    signal notNowClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color linkInk: dark ? "#d1d1d1" : "#3d3d3d"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    // 64×64 sky-blue folder emblem centered at (494, 133)
    Canvas {
        x: Math.round((root.width - 64) / 2); y: 133; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.reset();
            // Back folder tab
            ctx.fillStyle = "#56bce9";
            ctx.beginPath();
            ctx.roundedRect(3, 8, 25, 14, 4, 4);
            ctx.fill();
            // Upper folder body
            ctx.fillStyle = "#5ec8fa";
            ctx.beginPath();
            ctx.roundedRect(3, 12, 58, 18, 4, 4);
            ctx.fill();
            // Front folder face gradient
            var g = ctx.createLinearGradient(0, 17, 0, 56);
            g.addColorStop(0.0, "#7cd8fd");
            g.addColorStop(0.15, "#6ac8f2");
            g.addColorStop(0.7, "#59bdeb");
            g.addColorStop(1.0, "#47a8d6");
            ctx.fillStyle = g;
            ctx.beginPath();
            ctx.roundedRect(3, 17, 58, 39, 5, 5);
            ctx.fill();
            // Top specular highlight
            ctx.fillStyle = "#94e8ff";
            ctx.fillRect(6, 17.5, 52, 1.0);
        }
    }

    Text {
        x: Math.round((root.width - 534) / 2); y: 215; width: 534; height: 33
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.heading
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.weight: Font.Light
        font.variableAxes: ({ opsz: 28 })
        renderType: Text.NativeRendering
    }

    Text {
        x: Math.round((root.width - 426) / 2); y: 259.5; width: 426; height: 80
        horizontalAlignment: Text.AlignHCenter
        text: root.body
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    Text {
        x: Math.round((root.width - 100) / 2); y: 347.5; width: 100; height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.learnMoreLabel
        color: root.linkInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.learnMoreClicked() }
    }

    // Primary "Use iCloud Photos" button (x=392, y=468, w=268, h=24, r=7)
    Rectangle {
        x: Math.round((root.width - 268) / 2); y: 468; width: 268; height: 24; radius: 7
        color: root.activeControls ? "#017aff" : root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.primaryLabel
            color: root.activeControls ? "#ffffff" : root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.useICloudClicked() }
    }

    Text {
        x: Math.round((root.width - 80) / 2); y: 521.5; width: 80; height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.secondaryLabel
        color: root.linkInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.notNowClicked() }
    }

    Text {
        x: Math.round((root.width - 604) / 2); y: 621.5; width: 604; height: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.footerNote
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 9
        font.variableAxes: ({ opsz: 9 })
        renderType: Text.NativeRendering
    }
}
