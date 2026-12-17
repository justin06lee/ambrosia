import QtQuick
import Ambrosia

// Photos Settings iCloud preference pane, pixel-matched to macOS 26
// Photos' IPXiCloudPreferences.nib (474×186 pt).
Rectangle {
    id: root

    implicitWidth: 474
    implicitHeight: 186
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool iCloudEnabled: true
    property bool optimizeStorage: true

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkOnTick: Theme.dark ? "#e1e1e1" : "#202020"

    // iCloud Photos checkbox
    Item {
        x: 0; y: 0; width: 140; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.iCloudEnabled ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.iCloudEnabled
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0; height: 16
            text: "iCloud Photos"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.iCloudEnabled = !root.iCloudEnabled }
    }

    Text {
        x: 22; y: 24; width: 430; height: 28
        text: "Automatically upload and store your entire library in iCloud to access photos and videos from all your Apple devices or on the web."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        wrapMode: Text.Wrap
    }

    // Download Originals radio
    Item {
        x: 22; y: 60; width: 220; height: 16

        Rectangle {
            width: 16; height: 16; radius: 8
            color: !root.optimizeStorage ? root.checkOnFill : root.checkOffFill
            Rectangle {
                visible: !root.optimizeStorage
                anchors.centerIn: parent
                width: 5.5; height: 5.5; radius: 2.75
                color: root.checkOnTick
            }
        }

        Text {
            x: 22; y: 0; height: 16
            text: "Download Originals to this Mac"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.optimizeStorage = false }
    }

    Text {
        x: 44; y: 84; width: 418; height: 28
        text: "Store original photos and videos on this Mac. Choose this option if you want to access full-resolution versions of your entire library, even when offline."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        wrapMode: Text.Wrap
    }

    // Optimize Mac Storage radio
    Item {
        x: 22; y: 120; width: 180; height: 16

        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.optimizeStorage ? root.checkOnFill : root.checkOffFill
            Rectangle {
                visible: root.optimizeStorage
                anchors.centerIn: parent
                width: 5.5; height: 5.5; radius: 2.75
                color: root.checkOnTick
            }
        }

        Text {
            x: 22; y: 0; height: 16
            text: "Optimize Mac Storage"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.optimizeStorage = true }
    }

    Text {
        x: 44; y: 144; width: 394.5; height: 42
        text: "If your Mac is low on space, full-resolution photos and videos are automatically replaced with smaller, device-sized versions. Full-resolution versions can be downloaded from iCloud anytime."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        wrapMode: Text.Wrap
    }
}
