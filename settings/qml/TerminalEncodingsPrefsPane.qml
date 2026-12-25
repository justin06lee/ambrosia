// macOS 27.3 Terminal Settings Encodings tab pane (TTAppPreferences-Encodings_t0i3-667x511).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 667
    implicitHeight: 511

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var encodings: []

    signal encodingToggled(int index, bool enabled)
    signal enableAllRequested()
    signal disableAllRequested()
    signal revertDefaultsRequested()
    signal helpRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 20
        y: 21
        text: "Select the encodings you want to appear in text encoding menus."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20
        y: 47
        width: 627
        height: 386
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            clip: true

            Repeater {
                model: 24
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 16
                    width: parent.width
                    height: 16
                    color: (index % 2 === 0)
                           ? (root.dark ? "#1e1e1e" : "#ffffff")
                           : (root.dark ? "#2d2d2d" : "#f4f5f5")
                }
            }

            ListView {
                anchors.fill: parent
                clip: true
                model: root.encodings
                delegate: Item {
                    required property int index
                    required property var modelData
                    width: ListView.view.width
                    height: 16

                    Text {
                        x: 24; width: parent.width - 30; anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: modelData.name || ""
                        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
                        color: root.dark ? "#fafafa" : "#060606"
                        renderType: Text.NativeRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.encodingToggled(index, !modelData.enabled)
                    }
                }
            }
        }
    }

    component SmallPush: Rectangle {
        id: sp
        property string label: ""
        signal triggered()
        height: 20
        radius: 5
        color: root.dark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: sp.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: sp.triggered()
        }
    }

    SmallPush { x: 20; y: 441; width: 72; label: "Enable All"; onTriggered: root.enableAllRequested() }
    SmallPush { x: 100; y: 441; width: 75.5; label: "Disable All"; onTriggered: root.disableAllRequested() }
    SmallPush { x: 532.5; y: 441; width: 114.5; label: "Revert to Defaults"; onTriggered: root.revertDefaultsRequested() }

    Rectangle {
        x: 623
        y: 467
        width: 24
        height: 24
        radius: 12
        color: root.dark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpRequested()
        }
    }
}
