import QtQuick
import Ambrosia

// Notes "What's New in Notes" sheet (475x600 pt, measured offscreen from
// macOS 27.3 Notes.app ICMStartupWhatsNewViewController.nib).
Item {
    id: root

    property bool dark: Theme.dark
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

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color subInk: dark ? "#dadada" : "#515151"
    readonly property color ringGold: "#e4af09"
    readonly property color btnBg: "#e4af09"
    readonly property color btnPressed: "#c99907"
    readonly property color btnInk: dark ? "#000000" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 68; y: 68
            text: root.headingText
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 28
            font.variableAxes: ({ opsz: 28 })
            renderType: Text.NativeRendering
        }

        Repeater {
            model: root.features
            delegate: Item {
                required property var modelData
                required property int index
                x: 68
                y: 119 + index * 60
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
                    font.variableAxes: ({ opsz: 13 })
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
                    font.variableAxes: ({ opsz: 13 })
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
                anchors.verticalCenterOffset: 0.5
                text: "Continue"
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea { id: contMa; anchors.fill: parent; onClicked: root.continued() }
        }
    }
}
