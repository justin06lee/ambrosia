import QtQuick
import Ambrosia

// Music Software License / Safety Info Report sheet (600x400 pt, measured
// offscreen from macOS 27.3 Music.app Report.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    property string headerLabel: "Safety Info:"
    property string headerValue: "Label"
    property string bodyText: ""

    signal saveRequested()
    signal declined()
    signal agreed()

    implicitWidth: 600
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxRim: dark ? "#353535" : "#e5e5e5"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444343" : "#dcdcdc"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 20; y: 10
            text: root.headerLabel
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 700
            renderType: Text.NativeRendering
        }

        Text {
            x: 93; y: 10
            text: root.headerValue
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }

        // Scrollable license/report text view (20, 33, 560x303)
        Rectangle {
            x: 20; y: 33
            width: 560; height: 303
            color: root.boxBg
            border.width: 1
            border.color: root.boxRim

            Flickable {
                anchors.fill: parent
                anchors.margins: 8
                contentWidth: width
                contentHeight: bodyTxt.implicitHeight
                clip: true
                Text {
                    id: bodyTxt
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: root.bodyText
                    color: root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    renderType: Text.NativeRendering
                }
            }
        }

        Rectangle {
            x: 20; y: 356; width: 53.5; height: 24; radius: 6
            color: saveMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Save"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: saveMa; anchors.fill: parent; onClicked: root.saveRequested() }
        }

        Rectangle {
            x: 428; y: 356; width: 70; height: 24; radius: 6
            color: decMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Decline"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: decMa; anchors.fill: parent; onClicked: root.declined() }
        }

        Rectangle {
            x: 510; y: 356; width: 70; height: 24; radius: 6
            color: !root.activeControls
                ? (agrMa.pressed ? root.btnPressed : root.btnBg)
                : (agrMa.pressed ? "#0066d6" : "#017aff")
            Text {
                anchors.centerIn: parent
                text: "Agree"
                color: root.activeControls ? "#ffffff" : root.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: root.activeControls ? Font.Medium : Font.Normal
                renderType: Text.NativeRendering
            }
            MouseArea { id: agrMa; anchors.fill: parent; onClicked: root.agreed() }
        }
    }
}
