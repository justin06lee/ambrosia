import QtQuick
import Ambrosia

// Automator Variables Editor Popover (Automator.framework/AMVariablesEditorWindow.nib, 385x116).
// Pixel-matched against macOS 27.3 Golden Gate Automator.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 385
    implicitHeight: 116
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string variableName: ""
    property string variableValue: ""

    signal cancelClicked()
    signal doneClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color frameBorder: dk ? "#2d2d2d" : "#858585"
    readonly property color labelInk: "#353c56"
    readonly property color nameFieldFill: dk ? "#1d1d1d" : "#fefeff"
    readonly property color valueFieldFill: dk ? "#1c1d1d" : "#fefeff"
    readonly property color fieldText: dk ? "#f2f2f2" : "#1d1d1d"
    readonly property color btnOverlay: dk ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.068)
    readonly property color btnPressedOverlay: dk ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.14)
    readonly property color btnText: dk ? "#f7fafd" : "#1d2125"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Ice-blue Automator variable card outer rim (0.5, 0.5, 384x115)
    Rectangle {
        x: 0.5
        y: 0.5
        width: 384
        height: 115
        radius: 6.5
        color: root.frameBorder

        Item {
            x: 0.5
            y: 0.5
            width: 383
            height: 114
            clip: true

            // Top bar cap (y=0..15 in card = 1..16 in root)
            Rectangle {
                x: 0
                y: 0
                width: parent.width
                height: 15
                radius: 6
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#dde7f8" }
                    GradientStop { position: 1.0; color: "#c2d9ed" }
                }
                Rectangle {
                    x: 0
                    y: 7
                    width: parent.width
                    height: 8
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#d0e0f3" }
                        GradientStop { position: 1.0; color: "#c2d9ed" }
                    }
                }
            }

            // Main card body (y=17..114 in card = 18..115 in root)
            Rectangle {
                x: 0
                y: 17
                width: parent.width
                height: 97
                radius: 6
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#dee7f8" }
                    GradientStop { position: 1.0; color: "#bfd8ec" }
                }

                // Square off top corners of body below header divider
                Rectangle {
                    x: 0
                    y: 0
                    width: parent.width
                    height: 8
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#dee7f8" }
                        GradientStop { position: 1.0; color: "#dce6f7" }
                    }
                }
            }

            // Top inner bevel highlight (y=0 in card = 1pt in root)
            Rectangle {
                x: 4
                y: 0
                width: parent.width - 8
                height: 1
                color: "#edfbff"
            }

            // Header divider rule + lower specular highlight (y=15..17 in card = 16..18pt in root)
            Rectangle {
                x: 0
                y: 15
                width: parent.width
                height: 1
                color: "#a4bdec"
            }
            Rectangle {
                x: 0
                y: 16
                width: parent.width
                height: 1
                color: "#edfbff"
            }

            // Bottom subtle bevel lip
            Rectangle {
                x: 4
                y: parent.height - 0.5
                width: parent.width - 8
                height: 0.5
                color: "#a4bdec"
            }
        }
    }

    // Name row (y=20..42)
    Text {
        x: 18
        y: 24
        width: 38
        height: 14
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 61
        y: 19
        width: 305
        height: 24
        radius: 6
        color: root.dk ? "transparent" : "#b9c5d4"

        Rectangle {
            x: 1
            y: 1
            width: 303
            height: 22
            radius: 5
            color: root.nameFieldFill

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                text: root.variableName
                onTextEdited: root.variableName = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.fieldText
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
            }
        }
    }

    // Value row (y=50..72)
    Text {
        x: 18
        y: 54
        width: 38
        height: 14
        text: "Value:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 61
        y: 49
        width: 305
        height: 24
        radius: 6
        color: root.dk ? "transparent" : "#b9c5d4"

        Rectangle {
            x: 1
            y: 1
            width: 303
            height: 22
            radius: 5
            color: root.valueFieldFill

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                text: root.variableValue
                onTextEdited: root.variableValue = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.fieldText
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
            }
        }
    }

    // Cancel (245, 88, 56x20)
    Rectangle {
        x: 245
        y: 88
        width: 56
        height: 20
        radius: 5
        color: cancelMa.pressed ? root.btnPressedOverlay : root.btnOverlay

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.btnText
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // Done (309, 88, 56x20)
    Rectangle {
        x: 309
        y: 88
        width: 56
        height: 20
        radius: 5
        color: doneMa.pressed ? root.btnPressedOverlay : root.btnOverlay

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.btnText
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked()
        }
    }
}
