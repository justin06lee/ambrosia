// QuartzQuadricPane.qml — Quartz Composer Cylinder / Quadric subdivisions inspector pane
// Nib: QuartzComposer.framework/QCQuadricUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string slices: ""
    property string stacks: ""

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color cardBg: dark ? "#252525" : "#eeeeee"
    readonly property color winFieldBg: dark ? "#161616" : "#ffffff"
    readonly property color winFieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color labelBold: dark ? "#fafafa" : "#060606"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 17; y: 23; width: 106
        horizontalAlignment: Text.AlignRight
        text: "Number of Slices:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 127; y: 19; width: 32; height: 21; radius: 5
        color: root.winFieldBg
        border.width: 1; border.color: root.winFieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.slices
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelBold
            onTextEdited: root.slices = text
        }
    }

    Text {
        x: 17; y: 48; width: 106
        horizontalAlignment: Text.AlignRight
        text: "Number of Stacks:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 127; y: 44; width: 32; height: 21; radius: 5
        color: root.winFieldBg
        border.width: 1; border.color: root.winFieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.stacks
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelBold
            onTextEdited: root.stacks = text
        }
    }

    Rectangle {
        x: 17; y: 80; width: 266; height: 66; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 17; width: 232
            text: "High values for subdivisions might affect performances."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }
}
