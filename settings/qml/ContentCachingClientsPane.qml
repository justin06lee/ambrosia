// macOS 26 System Settings Content Caching Clients tab pane — pixel-matched to
// Sharing ContentCaching-Clients_t0i1-485x154 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 485
    implicitHeight: 154
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var ipRanges: []
    property int selectedIndex: -1
    property bool dnsConfigEnabled: false

    signal addRangeRequested()
    signal removeRangeRequested(int index)
    signal dnsConfigurationRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 139.5
        y: 3
        text: "The public IP address will be discovered automatically."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // IP ranges table
    Rectangle {
        x: 17
        y: 25
        width: 470
        height: 85
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3e3e3e" : "#eaeaea"
        clip: true

        // Header
        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27

            Text {
                x: 10.5
                y: 7
                text: "Start IP Address"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#e0e0e0" : "#252525"
                renderType: Text.QtRendering
            }

            Rectangle {
                x: 218
                y: 6
                width: 1
                height: 15
                color: root.dk ? "#414141" : "#e5e5e5"
            }

            Text {
                x: 224.5
                y: 7
                text: "End IP Address"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#e0e0e0" : "#252525"
                renderType: Text.QtRendering
            }
        }

        // Header separator
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.dk ? "#393939" : "#e5e5e5"
        }

        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.dk ? "#343434" : "#eaeaea"
        }

        ListView {
            x: 1
            y: 29.5
            width: parent.width - 2
            height: parent.height - 30.5
            clip: true
            model: root.ipRanges
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 20
                color: root.selectedIndex === index
                    ? Theme.accent
                    : (index % 2 === 1 ? (root.dk ? "#282828" : "#f5f5f5") : "transparent")
                Text {
                    x: 10.5
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.start || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                    renderType: Text.QtRendering
                }
                Text {
                    x: 224.5
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.end || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                    renderType: Text.QtRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // + | - segmented control
    Rectangle {
        x: 20
        y: 116.5
        width: 50
        height: 24
        radius: 6
        color: root.dk ? "#363636" : "#efefef"

        Rectangle {
            x: 25
            y: 5
            width: 1
            height: 14
            color: root.dk ? "#717171" : "#c1c1c1"
        }

        // Plus button
        Item {
            x: 0
            y: 0
            width: 25
            height: 24
            Rectangle {
                x: 8
                y: 11.25
                width: 9.5
                height: 1.5
                radius: 0.75
                color: root.dk ? "#e4e4e4" : "#303030"
            }
            Rectangle {
                x: 12
                y: 7.25
                width: 1.5
                height: 9.5
                radius: 0.75
                color: root.dk ? "#e4e4e4" : "#303030"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.addRangeRequested()
            }
        }

        // Minus button
        Item {
            x: 25
            y: 0
            width: 25
            height: 24
            Rectangle {
                x: 7.5
                y: 11.25
                width: 9.5
                height: 1.5
                radius: 0.75
                color: root.selectedIndex >= 0
                    ? (root.dk ? "#e4e4e4" : "#303030")
                    : (root.dk ? "#717171" : "#bcbcbc")
            }
            MouseArea {
                anchors.fill: parent
                enabled: root.selectedIndex >= 0
                onClicked: root.removeRangeRequested(root.selectedIndex)
            }
        }
    }

    // DNS Configuration... button
    Rectangle {
        x: 338.5
        y: 113
        width: 146.5
        height: 24
        radius: 6
        color: root.dnsConfigEnabled
            ? (dnsMa.pressed ? (root.dk ? "#464646" : "#e0e0e0") : (root.dk ? "#363636" : "#efefef"))
            : (root.dk ? "#2b2b2b" : "#f7f7f7")

        Text {
            anchors.centerIn: parent
            text: "DNS Configuration..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dnsConfigEnabled
                ? (root.dk ? "#dfdfdf" : "#232323")
                : (root.dk ? "#707070" : "#b5b5b5")
            renderType: Text.QtRendering
        }

        MouseArea {
            id: dnsMa
            anchors.fill: parent
            enabled: root.dnsConfigEnabled
            onClicked: root.dnsConfigurationRequested()
        }
    }
}
