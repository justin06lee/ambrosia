import QtQuick
import Ambrosia

// Mail Settings Rules preference pane, pixel-matched to macOS 27.3 Mail's
// RulesPreferences.nib (550×432 pt).
Rectangle {
    id: root

    implicitWidth: 550
    implicitHeight: 432
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var rules: []
    property int selectedIndex: -1

    signal addRuleClicked()
    signal editRuleClicked()
    signal duplicateRuleClicked()
    signal removeRuleClicked()
    signal helpClicked()

    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerShadow: dark ? "#323232" : "#e8e8e8"
    readonly property color colDivider: dark ? "#444444" : "#e5e5e5"
    readonly property color headerInk: dark ? "#e5e5e5" : "#262626"
    readonly property color bodyInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    component RuleButton: Rectangle {
        property string label: ""
        signal clicked()
        x: 433; width: 101; height: 24; radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: parent.label
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    // Rules table (x=16, y=16, w=409, h=400)
    Rectangle {
        x: 16; y: 16; width: 409; height: 400
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1; y: 1; width: 407; height: 27

            Text {
                x: 14.5; y: 6.5; width: 42; height: 15
                text: "Active"
                color: root.headerInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                x: 57; y: 6; width: 1; height: 16
                color: root.colDivider
            }

            Text {
                x: 63; y: 6.5; width: 330; height: 15
                text: "Description"
                color: root.headerInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }
        }

        Rectangle { x: 1; y: 28; width: 407; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 407; height: 0.5; color: root.headerShadow }

        ListView {
            x: 1; y: 30; width: 407; height: 369
            clip: true
            model: root.rules
            delegate: Item {
                width: 407; height: 22
                Text {
                    x: 63; y: 3; width: 335; height: 16
                    text: modelData.description || ""
                    color: root.bodyInk
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ opsz: 12 })
                    renderType: Text.NativeRendering
                    elide: Text.ElideRight
                }
            }
        }
    }

    RuleButton { y: 18; label: "Add Rule"; onClicked: root.addRuleClicked() }
    RuleButton { y: 54; label: "Edit"; onClicked: root.editRuleClicked() }
    RuleButton { y: 90; label: "Duplicate"; onClicked: root.duplicateRuleClicked() }
    RuleButton { y: 126; label: "Remove"; onClicked: root.removeRuleClicked() }

    // Help button (x=510, y=392, 24×24, r=12)
    Rectangle {
        x: 510; y: 392; width: 24; height: 24; radius: 12
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 15 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}
