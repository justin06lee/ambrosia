import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string heading: "Browse Faster and Longer"
    property string bodyText: "Testing conducted by Apple in June 2020 on production 1.4GHz quad-core Intel Core i5-based 13-inch MacBook Pro systems with 8GB RAM, 256GB SSD, and prerelease macOS Big Sur. Systems tested with WPA2 Wi-Fi network connection while running on battery power, with display brightness set to 12 clicks from bottom or 75%. Prerelease Safari 14 tested with HD 1080p content; Chrome v83.0.4103.97 and Firefox v77.0.1 tested with HD 720p content. Not all features are available on all devices. Performance will vary based on system configuration, application workload, and other factors."

    signal okClicked()

    implicitWidth: 325
    implicitHeight: 280
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 18; y: 20; width: 289; height: 15
        verticalAlignment: Text.AlignVCenter
        text: root.heading
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Text {
        x: 18; y: 40; width: 289; height: 180
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        text: root.bodyText
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 262.5; y: 236; width: 42.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            text: "OK"; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
