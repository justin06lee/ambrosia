// SafariDefaultBrowserCard.qml — macOS 27.3 Safari Start Page Browse with Safari feature card
// Nib: Safari.framework/StartPageFeatureAvailabilityBrowseInSafariCollectionViewItem (760x414)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 760
    implicitHeight: 414
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    signal makeDefaultClicked()

    readonly property color cardFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#dad9d9" : "#515151"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#343434" : "#eeeeee"
    readonly property color blueInk: dark ? "#007aff" : "#0170f5"

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: root.cardFill
    }

    Text {
        x: 0; y: 48; width: 760; height: 30
        text: "Browse with Safari"
        font.family: Theme.uiFont
        font.pixelSize: 26
        font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Top-left feature
    Text {
        x: 120; y: 114; width: 240; height: 14
        text: "Intelligent Tracking Prevention"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelInk
    }
    Text {
        x: 120; y: 128; width: 242; height: 60
        text: "Safari identifies and protects against advertisers and others who track your online behavior and IP address, so your browsing stays your business."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.bodyInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
        font.letterSpacing: -0.2
    }

    // Top-right Profiles blue glyph (30x30)
    Canvas {
        id: profilesIcon
        x: 397; y: 114; width: 30; height: 30
        property color ink: root.blueInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.fillStyle = ink
            ctx.lineWidth = 2.6
            // Rounded square border
            var r = 6, x = 1.5, y = 1.5, w = 27, h = 27
            ctx.beginPath()
            ctx.moveTo(x + r, y)
            ctx.lineTo(x + w - r, y); ctx.quadraticCurveTo(x + w, y, x + w, y + r)
            ctx.lineTo(x + w, y + h - r); ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h)
            ctx.lineTo(x + r, y + h); ctx.quadraticCurveTo(x, y + h, x, y + h - r)
            ctx.lineTo(x, y + r); ctx.quadraticCurveTo(x, y, x + r, y)
            ctx.closePath(); ctx.stroke()
            // Person head
            ctx.beginPath()
            ctx.arc(15, 11.2, 4.4, 0, Math.PI * 2)
            ctx.fill()
            // Person shoulders
            ctx.beginPath()
            ctx.arc(15, 27.5, 9.2, Math.PI * 1.13, Math.PI * 1.87)
            ctx.closePath(); ctx.fill()
        }
    }

    // Top-right feature
    Text {
        x: 444; y: 114; width: 240; height: 14
        text: "Profiles"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelInk
    }
    Text {
        x: 444; y: 128; width: 242; height: 60
        text: "Keep your browsing separate between topics like Work and Personal. Profiles sync across devices so you can continue your browsing from anywhere."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.bodyInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
        font.letterSpacing: -0.2
    }

    // Bottom-left feature
    Text {
        x: 120; y: 208; width: 240; height: 14
        text: "Personalize Your Experience"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelInk
    }
    Text {
        x: 120; y: 224; width: 244; height: 60
        text: "Customize your start page with a background, add your Reading List, Shared with You links, and more. Install extensions to extend your Safari experience even further."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.bodyInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
        font.letterSpacing: -0.2
    }

    // Bottom-right feature
    Text {
        x: 444; y: 208; width: 250; height: 14
        text: "Seamless Password Management"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelInk
    }
    Text {
        x: 444; y: 224; width: 252; height: 60
        text: "Sign in with Apple and iCloud Keychain keep your accounts and passwords up-to-date on all of your Apple devices so you can easily sign in to your favorite websites and apps."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.bodyInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
        font.letterSpacing: -0.2
    }

    // Footnote
    Text {
        x: 0; y: 312; width: 760; height: 15
        text: "You will be able to import your bookmarks, history, and passwords in the next step."
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.bodyInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Large pill CTA button
    Rectangle {
        x: 266.5; y: 338; width: 227.5; height: 28; radius: 14
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Make Safari your default browser"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.makeDefaultClicked() }
    }
}
