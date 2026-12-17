import QtQuick
import Ambrosia

// Notes "What's New in Notes" sheet (475x600 pt, measured offscreen from
// macOS 26 Notes.app ICMStartupWhatsNewViewController.nib).
Item {
    id: root

    property bool dark: false
    property string headingText: "What\u2019s New in Notes"
    property var features: [
        { title: "Do not localize", detail: "Do not localize" },
        { title: "Do not localize", detail: "Do not localize" },
        { title: "Do not localize", detail: "Do not localize" },
        { title: "Do not localize", detail: "Do not localize" },
        { title: "Do not localize", detail: "Do not localize" }
    ]

    signal continued()

    implicitWidth: 475
    implicitHeight: 600

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color headingInk: dark ? "#ffffff" : "#000000"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color subInk: dark ? "#b0b0b0" : "#4d4d4d"
    readonly property color ringGold: "#e4af0a"
    readonly property color btnBg: dark ? "#303030" : "#dadada"
    readonly property color btnPressed: dark ? "#404040" : "#c8c8c8"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 68; y: 68
            text: root.headingText
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 28
            renderType: Text.NativeRendering
        }

        Repeater {
            model: root.features
            delegate: Item {
                required property var modelData
                required property int index
                x: 68
                y: 118.5 + index * 60
                width: 340; height: 53

                // Gold circular icon ring (centered in 40x53 slot)
                Rectangle {
                    x: 6.5; y: 12.5
                    width: 27; height: 27; radius: 13.5
                    color: "transparent"
                    border.width: 2
                    border.color: root.ringGold
                }

                Text {
                    x: 52; y: 8.5
                    width: 288
                    text: modelData.title || ""
                    color: root.headingInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 700
                    renderType: Text.NativeRendering
                }

                Text {
                    x: 52; y: 28.5
                    width: 288
                    wrapMode: Text.WordWrap
                    text: modelData.detail || ""
                    color: root.subInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }
            }
        }

        // Continue pill (327, 552, 128x28, r=14)
        Rectangle {
            x: 327; y: 552
            width: 128; height: 28
            radius: 14
            color: contMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: "Continue"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: contMa; anchors.fill: parent; onClicked: root.continued() }
        }
    }
}
