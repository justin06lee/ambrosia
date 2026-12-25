// macOS 27.3 Golden Gate VoiceOver Utility Web Navigation tab pane (Web-NavigationTab, 546x370).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 546
    implicitHeight: 370

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property int navMode: -1
    property bool groupTableItems: false
    property bool speakColumnRowNumbers: true
    property var imageModes: ["Never", "With Descriptions", "Always"]
    property int imageModeIndex: 0
    property bool enableWebAnnouncements: true
    property bool allowKeyboardCommands: false
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component CheckControl: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        width: 360; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: parent.checked
                ? (root.dark ? "#484848" : "#e2e2e2")
                : (root.dark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: chk
                anchors.fill: parent
                visible: parent.parent.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    component RadioControl: Item {
        property string label: ""
        property bool selected: false
        signal picked()
        width: 220; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.selected
                ? (root.dark ? "#484848" : "#e2e2e2")
                : (root.dark ? "#3d3d3d" : "#ebebeb")

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.dark ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.picked()
        }
    }

    // Navigate webpages by:
    Text {
        x: 20; y: 50; width: 226.5
        horizontalAlignment: Text.AlignRight
        text: "Navigate webpages by:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    RadioControl {
        x: 255; y: 50; label: "DOM order"
        selected: root.navMode === 0
        onPicked: { root.navMode = 0; root.settingsEdited() }
    }

    RadioControl {
        x: 255; y: 72; label: "Grouping items"
        selected: root.navMode === 1
        onPicked: { root.navMode = 1; root.settingsEdited() }
    }

    // When navigating web tables:
    Text {
        x: 20; y: 120; width: 226.5
        horizontalAlignment: Text.AlignRight
        text: "When navigating web tables:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    CheckControl {
        x: 255; y: 120; label: "Group items within"
        checked: root.groupTableItems
        onToggled: { root.groupTableItems = !root.groupTableItems; root.settingsEdited() }
    }

    CheckControl {
        x: 255; y: 142; label: "Speak column and row numbers"
        checked: root.speakColumnRowNumbers
        onToggled: { root.speakColumnRowNumbers = !root.speakColumnRowNumbers; root.settingsEdited() }
    }

    // Navigate Images:
    Text {
        x: 20; y: 197; width: 226.5
        horizontalAlignment: Text.AlignRight
        text: "Navigate Images:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 255; y: 193; width: 156; height: 24; radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            x: 12; width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.imageModes[root.imageModeIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e4e4e4" : "#303030"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: imgChev
            x: parent.width - 19; y: 4; width: 13; height: 16
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.imageModeIndex = (root.imageModeIndex + 1) % root.imageModes.length
                root.settingsEdited()
            }
        }
    }

    // Bottom checkboxes
    CheckControl {
        x: 95; y: 258; label: "Enable Web Announcements"
        checked: root.enableWebAnnouncements
        onToggled: { root.enableWebAnnouncements = !root.enableWebAnnouncements; root.settingsEdited() }
    }

    CheckControl {
        x: 95; y: 280; label: "Always allow keyboard commands to navigate websites"
        checked: root.allowKeyboardCommands
        onToggled: { root.allowKeyboardCommands = !root.allowKeyboardCommands; root.settingsEdited() }
    }
}
