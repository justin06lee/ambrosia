import QtQuick
import Ambrosia

// System Settings Privacy & Security -> Apple Advertising pane (AdvertisingViewController-view-382x363, 382x363pt).
// Measured against macOS 27.3 Golden Gate AdvertisingExtension AdvertisingViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 382
    implicitHeight: 363
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool activeControls: false
    property bool personalizedAds: true

    signal aboutPrivacyRequested()
    signal viewAdTargetingRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#e5e5e5" : "#262626"
    readonly property color checkChecked: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#434141" : "#dbdbdb")
    readonly property color checkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color checkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color checkText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#4a4949" : "#dcdcdc"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 342
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Apple Delivered Advertising"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Text {
        x: 20
        y: 44
        width: 342
        text: "The Apple advertising platform does not track you. It is designed\nto protect your privacy and does not follow you across apps and\nwebsites owned by other companies. You have control over how\nApple uses your information."
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.primaryText
    }

    Rectangle {
        x: 120
        y: 108
        width: 242
        height: 24
        radius: 7
        color: aboutMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "About Apple Advertising & Privacy..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: aboutMa
            anchors.fill: parent
            onClicked: root.aboutPrivacyRequested()
        }
    }

    Text {
        x: 20
        y: 158
        width: 342
        text: "Ad targeting information is used by Apple to personalize your ad\nexperience."
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.primaryText
    }

    Rectangle {
        x: 144.5
        y: 194
        width: 217.5
        height: 24
        radius: 7
        color: viewMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "View Ad Targeting Information..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: viewMa
            anchors.fill: parent
            onClicked: root.viewAdTargetingRequested()
        }
    }

    Rectangle {
        x: 20
        y: 244
        width: 16
        height: 16
        radius: 4.5
        color: root.personalizedAds ? root.checkChecked : root.checkUnchecked

        Canvas {
            id: advChk
            anchors.fill: parent
            visible: root.personalizedAds
            property color glyphColor: root.checkGlyph
            onGlyphColorChanged: requestPaint()
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = glyphColor;
                ctx.lineWidth = 1.8;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.6, 8.2);
                ctx.lineTo(6.6, 11.4);
                ctx.lineTo(12.2, 4.6);
                ctx.stroke();
            }
        }
    }

    Text {
        x: 42
        y: 244
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Personalized Ads"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.checkText
    }

    MouseArea {
        x: 20; y: 242; width: 170; height: 20
        onClicked: root.personalizedAds = !root.personalizedAds
    }

    Text {
        x: 40
        y: 268
        width: 322
        text: "Turning off personalized ads will limit Apple's ability to\ndeliver relevant ads to you but will not reduce the number of\nads you receive."
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.primaryText
    }
}
