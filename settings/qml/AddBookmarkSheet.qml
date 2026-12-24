// macOS 27.3 Golden Gate Safari Add Bookmark with Description sheet (NewBookmarkWithDescription-win-462x195).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 462
    implicitHeight: 195
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string folderName: ""
    property string titleText: ""
    property string descriptionText: ""
    signal folderClicked()
    signal cancelled()
    signal added(string title, string description)

    // Folder popup pill: x=20..442 (w=422), y=44..68 (h=24), r=6
    Rectangle {
        x: 20
        y: 44
        width: 422
        height: 24
        radius: 6
        color: folderMa.pressed
            ? (root.dark ? "#4a4949" : "#dfdfdf")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            visible: root.folderName.length > 0
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.folderName
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevCanvas
            x: 404
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e5e5e5" : "#303030"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.6)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(8.0, 4.6)
                ctx.moveTo(2.0, 7.6)
                ctx.lineTo(5.0, 10.4)
                ctx.lineTo(8.0, 7.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chevCanvas.requestPaint() }
            }
        }

        MouseArea {
            id: folderMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.folderClicked()
        }
    }

    component FieldBox: Rectangle {
        property string placeholder: ""
        property alias text: inp.text
        x: 19
        width: 424
        height: 26
        radius: 7.5
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        Text {
            visible: inp.text.length === 0
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: parent.placeholder
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.dark ? "#adadad" : "#808080"
            renderType: Text.NativeRendering
        }

        TextInput {
            id: inp
            x: 8
            width: parent.width - 16
            anchors.verticalCenter: parent.verticalCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.dark ? "#fbfbfb" : "#050505"
            selectByMouse: true
        }
    }

    FieldBox {
        id: titleField
        y: 76
        placeholder: "Title"
        text: root.titleText
    }

    FieldBox {
        id: descField
        y: 109
        placeholder: "Description"
        text: root.descriptionText
    }

    component SheetBtn: Rectangle {
        property string label: ""
        signal clicked()
        y: 151
        width: 66
        height: 24
        radius: 6
        color: btnMa.pressed
            ? (root.dark ? "#4a4949" : "#dfdfdf")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: btnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    SheetBtn { x: 298; label: "Cancel"; onClicked: root.cancelled() }
    SheetBtn { x: 376; label: "Add";    onClicked: root.added(titleField.text, descField.text) }
}
