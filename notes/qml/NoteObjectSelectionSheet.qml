import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 559
    implicitHeight: 359
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "Do not localize" : "Select a Note"
    property var items: []
    property int selectedIndex: -1

    signal cancelClicked()
    signal selectClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 18
        y: 20
        width: 523
        height: 16
        text: root.headingText
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: root.primaryText
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Bordered alternating-stripe outline well (20, 44, 519, 251)
    Rectangle {
        x: 20
        y: 44
        width: 519
        height: 251
        color: root.wellBorder

        Item {
            x: 1
            y: 1
            width: 517
            height: 249
            clip: true

            Repeater {
                model: 10
                delegate: Rectangle {
                    required property int index
                    x: 0
                    y: index * 26
                    width: 517
                    height: 26
                    color: (index === root.selectedIndex) ? Theme.accent.bg : (index % 2 === 0 ? root.rowEven : root.rowOdd)

                    Text {
                        visible: index < root.items.length
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.items.length ? root.items[index] : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        color: index === root.selectedIndex ? "#ffffff" : root.primaryText
                        renderType: Text.NativeRendering
                        font.variableAxes: ({ "opsz": 13 })
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: index < root.items.length
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }

    Rectangle {
        x: 395
        y: 315
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 473
        y: 315
        width: 66
        height: 24
        radius: 6
        color: selMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Select"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            id: selMa
            anchors.fill: parent
            onClicked: root.selectClicked()
        }
    }
}
