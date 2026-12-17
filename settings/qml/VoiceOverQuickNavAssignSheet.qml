import QtQuick
import Ambrosia

// VoiceOver Utility Quick Nav Single-Key Assignment sheet (Commanders-QuickNavTab, 760x435).
// Pixel-matched against macOS 26 VoiceOver Utility.app (Commanders-QuickNavTab.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 760
    implicitHeight: 435
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property int modeIndex: 0
    readonly property var modes: ["Arrows", "Single Keys"]
    property var assignments: []
    property int selectedIndex: -1

    signal addClicked()
    signal removeClicked()
    signal helpClicked()
    signal doneClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color stripeBg: dark ? "#292929" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerRule: dark ? "#383838" : "#e5e5e5"
    readonly property color headerTick: dark ? "#464646" : "#cbcbcb"
    readonly property color colRuleBase: dark ? "#393939" : "#e5e5e5"
    readonly property color colRuleStripe: dark ? "#434343" : "#dbdcdc"
    readonly property color headerText: dark ? "#ffffff" : "#272727"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color segDivider: dark ? "#646464" : "#adadad"

    // Header instruction
    Text {
        x: 19
        y: 13
        text: "Select Single Keys to assign a key to a command. Quick Nav arrow commands cannot be changed."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // Mode popup (622.5, 9, 117.5x24)
    Rectangle {
        x: 622.5
        y: 9
        width: 117.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.modes[root.modeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            x: 98.5
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.strokeStyle = root.btnText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint(); }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.modeIndex = (root.modeIndex + 1) % root.modes.length
        }
    }

    // Key / Command table box (20, 40, 720x311)
    Rectangle {
        x: 20
        y: 40
        width: 720
        height: 311
        color: root.tableBg
        border.width: 1
        border.color: root.tableBorder

        // Header bottom rule
        Rectangle {
            x: 1
            y: 28
            width: 718
            height: 1
            color: root.headerRule
        }
        Rectangle {
            visible: root.dark
            x: 1
            y: 29
            width: 718
            height: 0.5
            color: "#2e2e2e"
        }

        // Header vertical divider tick (box-local x=98)
        Rectangle {
            x: 98
            y: 7.5
            width: 1
            height: 15
            color: root.headerTick
        }

        Text {
            x: 10.5
            y: 8
            text: "Keyboard Key"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.headerText
        }
        Text {
            x: 104
            y: 8
            text: "Command"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.headerText
        }

        // Rows body (y=29..310)
        Item {
            x: 1
            y: 29
            width: 718
            height: 281
            clip: true

            Repeater {
                model: 15
                Item {
                    x: 0
                    y: index * 20
                    width: 718
                    height: 20

                    Rectangle {
                        visible: index % 2 === 1
                        anchors.fill: parent
                        color: root.stripeBg
                    }
                    // Vertical column gridline composited over base vs striped row (abs x=118)
                    Rectangle {
                        x: 97
                        y: 0
                        width: 1
                        height: 20
                        color: index % 2 === 1 ? root.colRuleStripe : root.colRuleBase
                    }
                }
            }

            ListView {
                anchors.fill: parent
                model: root.assignments
                delegate: Rectangle {
                    width: 718
                    height: 20
                    color: index === root.selectedIndex ? Theme.accent : "transparent"

                    Text {
                        x: 10
                        width: 85
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.key || ""
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: index === root.selectedIndex ? "#ffffff" : root.labelText
                    }
                    Text {
                        x: 104
                        width: 604
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.command || ""
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: index === root.selectedIndex ? "#ffffff" : root.labelText
                        elide: Text.ElideRight
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }

    // + | - segmented control (20, 359, 48x24)
    Rectangle {
        x: 20
        y: 359
        width: 48
        height: 24
        radius: 6
        color: root.btnFill

        Rectangle {
            x: 24
            y: 5
            width: 1
            height: 14
            color: root.segDivider
        }

        // + glyph
        Item {
            x: 0
            y: 0
            width: 24
            height: 24
            Rectangle { x: 7.5; y: 11.5; width: 9; height: 1.2; radius: 0.6; color: root.btnText }
            Rectangle { x: 11.4; y: 7.5; width: 1.2; height: 9; radius: 0.6; color: root.btnText }
            MouseArea { anchors.fill: parent; onClicked: root.addClicked() }
        }

        // - glyph
        Item {
            x: 24
            y: 0
            width: 24
            height: 24
            Rectangle { x: 7.5; y: 11.5; width: 9; height: 1.2; radius: 0.6; color: root.segDivider }
            MouseArea { anchors.fill: parent; onClicked: root.removeClicked() }
        }
    }

    // Help (?) circular button (20, 391, 24x24)
    Rectangle {
        x: 20
        y: 391
        width: 24
        height: 24
        radius: 12
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }

    // Done button (684, 391, 56x24)
    Rectangle {
        x: 684
        y: 391
        width: 56
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
