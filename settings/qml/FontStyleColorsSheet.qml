// FontStyleColorsSheet.qml — AppKit Font Panel text color wells and outline thickness sheet
// Nib: AppKit.framework/NSFontOptionsPanel.nib "Color Options" (402×138)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 402
    implicitHeight: 138
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property color textColor: "#1537ff"
    property color backgroundColor: "#1537ff"
    property color outlineColor: "#1537ff"
    property color underlineColor: "#1537ff"
    property color strikethroughColor: "#1537ff"
    property int strokeMode: 0
    property real outlineWidth: 0.5

    signal okClicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color wellOuter: dark ? "#393838" : "#e6e6e6"
    readonly property color wellRim: dark ? "#455cff" : "#000be3"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackBg: dark ? "#393838" : "#e6e6e6"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color labelText: dark ? "#e0e0e0" : "#242424"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // 5 pill color wells + captions
    Repeater {
        model: [
            { x: 31.0, lx: 45.0, lbl: "Text", col: root.textColor },
            { x: 103.5, lx: 97.0, lbl: "Background", col: root.backgroundColor },
            { x: 176.0, lx: 182.0, lbl: "Outline", col: root.outlineColor },
            { x: 248.5, lx: 248.0, lbl: "Underline", col: root.underlineColor },
            { x: 321.0, lx: 310.0, lbl: "Strikethrough", col: root.strikethroughColor }
        ]
        delegate: Item {
            required property var modelData
            Rectangle {
                x: modelData.x; y: 20; width: 50; height: 25; radius: 12.5
                color: root.wellOuter
                Rectangle {
                    x: 3; y: 3; width: 44; height: 19; radius: 9.5
                    color: modelData.col
                    border.width: 1; border.color: root.wellRim
                }
            }
            Text {
                x: modelData.lx; y: 46
                text: modelData.lbl
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.labelText
            }
        }
    }

    // 3 horizontal small radios: Fill Interior / Stroke Outline / Both
    Repeater {
        model: [
            { x: 20, lbl: "Fill Interior", idx: 0 },
            { x: 119, lbl: "Stroke Outline", idx: 1 },
            { x: 218, lbl: "Both", idx: 2 }
        ]
        delegate: Item {
            required property var modelData
            x: modelData.x; y: 72; width: 96; height: 14
            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 7
                color: root.strokeMode === modelData.idx ? root.cbOnBg : root.cbOffBg
                Rectangle {
                    anchors.centerIn: parent; width: 5; height: 5; radius: 2.5
                    visible: root.strokeMode === modelData.idx
                    color: root.checkInk
                }
            }
            Text {
                x: 19; y: 0
                text: modelData.lbl
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.labelText
            }
            MouseArea { anchors.fill: parent; onClicked: root.strokeMode = modelData.idx }
        }
    }

    // Outline width slider
    Item {
        x: 20; y: 105; width: 125; height: 14
        Rectangle {
            x: 0; y: 5; width: 125; height: 4; radius: 2
            color: root.trackBg
            Rectangle {
                x: 0; y: 0; width: Math.max(4, Math.min(125, root.outlineWidth * 125))
                height: 4; radius: 2
                color: root.trackFill
            }
        }
        Rectangle {
            x: Math.round(root.outlineWidth * (125 - 18))
            y: 1; width: 18; height: 12; radius: 6
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#d4d4d4"
        }
        MouseArea {
            anchors.fill: parent
            onPressed: (m) => { root.outlineWidth = Math.max(0, Math.min(1, m.x / width)) }
            onPositionChanged: (m) => { if (pressed) root.outlineWidth = Math.max(0, Math.min(1, m.x / width)) }
        }
    }

    // OK button
    Rectangle {
        x: 310; y: 102; width: 72; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
