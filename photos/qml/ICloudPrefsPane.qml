import QtQuick
import Ambrosia

// Photos Settings iCloud preference pane, pixel-matched to macOS 27.3
// Photos' IPXiCloudPreferences.nib (474×186 pt).
Rectangle {
    id: root

    implicitWidth: 474
    implicitHeight: 186
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: false
    property bool iCloudEnabled: true
    property bool optimizeStorage: true

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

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
                    if (!ctx) return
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
            x: 22; y: 0.5; height: 16
            text: "iCloud Photos"
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.iCloudEnabled = !root.iCloudEnabled }
    }

    Text {
        x: 22; y: 24.5; width: root.dark ? 452 : 444; height: 28
        text: "Automatically upload and store your entire library in iCloud to access photos and videos from all your Apple devices or on the web."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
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
                width: 6; height: 6; radius: 3
                color: root.checkOnTick
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: "Download Originals to this Mac"
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.optimizeStorage = false }
    }

    Text {
        x: 44; y: 84.5; width: root.dark ? 430 : 424; height: 28
        text: "Store original photos and videos on this Mac. Choose this option if you want to access full-resolution versions of your entire library, even when offline."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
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
                width: 6; height: 6; radius: 3
                color: root.checkOnTick
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: "Optimize Mac Storage"
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.optimizeStorage = true }
    }

    Text {
        x: 44; y: 144.5; width: root.dark ? 412 : 396; height: 42
        text: "If your Mac is low on space, full-resolution photos and videos are automatically replaced with smaller, device-sized versions. Full-resolution versions can be downloaded from iCloud anytime."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        wrapMode: Text.Wrap
    }
}
