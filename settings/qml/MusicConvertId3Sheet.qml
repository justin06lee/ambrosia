// macOS 27.3 Golden Gate Music Convert ID3 Tags dialog (ConvertID3.nib, 380x285).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 380
    implicitHeight: 285

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool setVersion: false
    property var tagVersions: ["None", "v1.0", "v1.1", "v2.2", "v2.3", "v2.4"]
    property int tagVersionIndex: 0
    property bool translateChars: false
    property int translateMode: -1
    signal cancelled()
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    component CheckBoxItem: Rectangle {
        property bool checked: false
        signal toggled()
        width: 16; height: 16; radius: 4
        color: checked
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#343434" : "#dedede")

        Canvas {
            id: chkCanvas
            anchors.fill: parent
            visible: parent.checked
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e3e2e2" : "#212121"
                ctx.lineWidth = 1.75
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    component RadioOption: Item {
        property string title: ""
        property string subtitle: ""
        property bool selected: false
        signal picked()
        x: 36; width: 325; height: 50

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.selected
                ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                : (root.dark ? "#343434" : "#dedede")

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.isDark ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 22.5; y: 0.5
            text: parent.title
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Text {
            x: 19; y: 19.5; width: 305
            wrapMode: Text.WordWrap
            text: parent.subtitle
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.picked()
        }
    }

    // Row 1: ID3 tag version
    CheckBoxItem {
        x: 20; y: 24
        checked: root.setVersion
        onToggled: root.setVersion = !root.setVersion
    }

    Text {
        x: 42.5; y: 24.5
        text: "ID3 tag version:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#e0e0e0" : "#242424"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 145.5; y: 20; width: 214.5; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            x: 12; width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.tagVersions[root.tagVersionIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: verChev
            x: parent.width - 19; y: 4; width: 13; height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e0e0e0" : "#242424"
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
            onClicked: root.tagVersionIndex = (root.tagVersionIndex + 1) % root.tagVersions.length
        }
    }

    // Row 2: Translate text characters
    CheckBoxItem {
        x: 20; y: 52
        checked: root.translateChars
        onToggled: root.translateChars = !root.translateChars
    }

    Text {
        x: 42.5; y: 52.5
        text: "Translate text characters"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#e0e0e0" : "#242424"
        renderType: Text.NativeRendering
    }

    // Three radio options
    RadioOption {
        y: 76
        title: "ASCII to ISO Latin-1"
        subtitle: "Translates song information from other MP3 applications\nthat do not support ISO Latin-1 characters."
        selected: root.translateMode === 0
        onPicked: root.translateMode = 0
    }

    RadioOption {
        y: 131
        title: "ISO Latin-1 to ASCII"
        subtitle: "Translates song information for use with other MP3\napplications that do not support ISO Latin-1 characters."
        selected: root.translateMode === 1
        onPicked: root.translateMode = 1
    }

    RadioOption {
        y: 186
        title: "Reverse Unicode"
        subtitle: "Correct song information that may have been stored as\nUnicode in an incorrect format."
        selected: root.translateMode === 2
        onPicked: root.translateMode = 2
    }

    // Cancel & OK
    Rectangle {
        x: 208; y: 241; width: 70; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 290; y: 241; width: 70; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
