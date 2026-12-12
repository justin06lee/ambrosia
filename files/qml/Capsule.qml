import QtQuick
import QtQuick.Effects
import Ambrosia

// One of the toolbar's glass capsules: a rounded group of buttons that
// floats on the window with a rim of light and a soft shadow.
Item {
    id: capsule

    default property alias content: row.data
    property real padding: 0

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Finder.control

    Rectangle {
        id: body
        anchors.fill: parent
        radius: height / 2
        color: Finder.capsule
        border.width: 0.5
        border.color: Finder.capsuleRim
        // macOS 27.2.1 Liquid Glass capsule top/bottom specular meniscus sheen.
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: height / 2
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, Theme.dark ? 0.16 : 0.45) }
                GradientStop { position: 0.25; color: Qt.rgba(1, 1, 1, 0.0) }
                GradientStop { position: 0.78; color: Qt.rgba(1, 1, 1, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, Theme.dark ? 0.10 : 0.25) }
            }
        }
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.26 : 0.08
            shadowBlur: 0.5
            shadowVerticalOffset: 1.5
            blurMax: 14
        }
    }
    Row {
        id: row
        x: capsule.padding
        height: parent.height
    }
}
