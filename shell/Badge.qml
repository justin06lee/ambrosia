import QtQuick
import QtQuick.Effects
import Ambrosia

// An app's count on its icon, matched to live macOS 27.2.1: vivid Apple red
// (#EF3E30 -> #F1463C) with a soft drop shadow, a circle for 1-2 digits and a
// capsule past that, overhanging the icon's top right corner (+22% right,
// +27% top). Nothing shows for a count of 0.
//
// Uses only QtQuick + QtQuick.Effects, so KWin's switcher can use it too.
Item {
    id: badge

    property int count: 0
    // The side of the visible icon tile it sits on.
    property real icon: Theme.size.dock.icon
    // Badge diameter as a share of icon size (macOS 27.2.1: 0.48 on both Dock and ⌘Tab).
    property real ratio: 0.48

    readonly property real tall: Math.round(icon * ratio)

    visible: count > 0
    x: Math.round(icon - width + tall * 0.22)
    y: Math.round(-tall * 0.27)
    width: count < 100 ? tall : Math.max(tall, Math.ceil(label.implicitWidth + tall * 0.40))
    height: tall

    RectangularShadow {
        x: 0
        y: Math.max(1, badge.tall * 0.04)
        width: badge.width
        height: badge.height
        radius: badge.tall / 2
        blur: Math.max(4, badge.tall * 0.16)
        spread: 0
        color: Qt.rgba(0, 0, 0, 0.22)
    }

    Rectangle {
        anchors.fill: parent
        radius: badge.tall / 2
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.dark ? "#f33932" : "#fa3f35" }
            GradientStop { position: 1.0; color: "#f9473d" }
        }

        Label {
            id: label
            anchors.centerIn: parent
            // Past 9999 a Mac says no number.
            text: badge.count > 9999 ? "••••" : String(badge.count)
            font.pixelSize: Math.max(9, Math.round(badge.tall * 0.49))
            font.weight: Font.Medium
            color: "#ffffff"
        }
    }
}
