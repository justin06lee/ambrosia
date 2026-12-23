import QtQuick
import Ambrosia

// Grapher Parameter Incrementor tool pane, pixel-matched to macOS 27.3
// Grapher Incrementor.nib (343×225 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 343
    implicitHeight: 225
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string exponent: "0"
    onExponentChanged: if (exponentInput.text !== exponent) exponentInput.text = exponent

    signal stepApplied(real delta)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color matBorder: dark ? "#5b5959" : "#afafaf"
    readonly property color matDiv: dark ? "#848383" : "#afafaf"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    // Parameter canvas table (white in both Dark & Light, 10,10 323×164)
    Rectangle {
        x: 10; y: 10; width: 323; height: 164
        color: "#ffffff"
        border.width: 1; border.color: root.tableBorder
    }

    // Negative step matrix: -10 | -1 | -0.1 (10,190 121×25)
    Rectangle {
        x: 10; y: 190; width: 121; height: 25
        border.width: 1; border.color: root.matBorder
        gradient: Gradient {
            GradientStop { position: 0.0;  color: root.dark ? "#3b3939" : "#e3e3e3" }
            GradientStop { position: 0.25; color: root.dark ? "#3d3b3b" : "#eaeaea" }
            GradientStop { position: 0.50; color: root.dark ? "#3f3e3e" : "#f0f0f0" }
            GradientStop { position: 0.75; color: root.dark ? "#424040" : "#f4f4f4" }
            GradientStop { position: 1.0;  color: root.dark ? "#454343" : "#f7f7f7" }
        }
        Rectangle { x: 40; y: 1; width: 1; height: 23; color: root.matDiv }
        Rectangle { x: 80; y: 1; width: 1; height: 23; color: root.matDiv }
        Repeater {
            model: ["-10", "-1", "-0.1"]
            Item {
                x: index * 40; y: 0; width: 40; height: 25
                Text {
                    anchors.centerIn: parent; text: modelData
                    color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: root.stepApplied(parseFloat(modelData))
                }
            }
        }
    }

    // Positive step matrix: +0.1 | +1 | +10 (139,190 121×25)
    Rectangle {
        x: 139; y: 190; width: 121; height: 25
        border.width: 1; border.color: root.matBorder
        gradient: Gradient {
            GradientStop { position: 0.0;  color: root.dark ? "#3b3939" : "#e3e3e3" }
            GradientStop { position: 0.25; color: root.dark ? "#3d3b3b" : "#eaeaea" }
            GradientStop { position: 0.50; color: root.dark ? "#3f3e3e" : "#f0f0f0" }
            GradientStop { position: 0.75; color: root.dark ? "#424040" : "#f4f4f4" }
            GradientStop { position: 1.0;  color: root.dark ? "#454343" : "#f7f7f7" }
        }
        Rectangle { x: 40; y: 1; width: 1; height: 23; color: root.matDiv }
        Rectangle { x: 80; y: 1; width: 1; height: 23; color: root.matDiv }
        Repeater {
            model: ["+0.1", "+1", "+10"]
            Item {
                x: index * 40; y: 0; width: 40; height: 25
                Text {
                    anchors.centerIn: parent; text: modelData
                    color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: root.stepApplied(parseFloat(modelData))
                }
            }
        }
    }

    // × 10 label (264,194.5)
    Text {
        x: 266; y: 194.5; width: 35; height: 16
        text: "× 10"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    // Small exponent field (outer border 1pt outside 303,184 30×22 -> 302,183 32×24, radius 5)
    Rectangle {
        x: 302; y: 183; width: 32; height: 24; radius: 5
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            id: exponentInput
            x: 5; y: 0; width: parent.width - 10; height: parent.height
            text: root.exponent; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.exponent = text
        }
    }
}
