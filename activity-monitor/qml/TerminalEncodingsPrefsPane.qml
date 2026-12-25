import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Preferences -> Encodings pane
// (TTAppPreferences.nib -> Encodings tab, 667x511).
Item {
    id: root
    implicitWidth: 667
    implicitHeight: 511

    property bool dark: Theme.dark
    signal enableAllClicked()
    signal disableAllClicked()
    signal revertDefaultsClicked()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20; y: 20; width: 627; height: 16
        text: "Select the encodings you want to appear in text encoding menus."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Alternating zebra table well (627x386, rowHeight=16)
    Rectangle {
        x: 20; y: 47; width: 627; height: 386
        color: root.tableBorder
        Item {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            clip: true
            Repeater {
                model: 24
                Rectangle {
                    x: 0; y: index * 16; width: parent.width; height: 16
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                }
            }
        }
    }

    component SmallPushButton: Rectangle {
        property string label: ""
        signal clicked()
        height: 20
        radius: 5
        color: ma.pressed ? root.btnPressed : root.btnBg
        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    SmallPushButton {
        x: 20; y: 441; width: 72
        label: "Enable All"
        onClicked: root.enableAllClicked()
    }

    SmallPushButton {
        x: 100; y: 441; width: 75.5
        label: "Disable All"
        onClicked: root.disableAllClicked()
    }

    SmallPushButton {
        x: 532.5; y: 441; width: 114.5
        label: "Revert to Defaults"
        onClicked: root.revertDefaultsClicked()
    }

    // Help (?) circular button
    Rectangle {
        x: 623; y: 467; width: 24; height: 24; radius: 12
        color: helpMa.pressed ? root.btnPressed : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }
}
