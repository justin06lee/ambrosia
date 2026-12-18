// macOS 26 Safari Add Bookmark with Description sheet (NewBookmarkWithDescription-win-462x223).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 462
    implicitHeight: 195
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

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
            ? (root.dark ? "#424242" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            visible: root.folderName.length > 0
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.folderName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chevCanvas
            x: 404
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#dfdfdf" : "#232323"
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
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        Text {
            visible: inp.text.length === 0
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: parent.placeholder
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#9e9e9e" : "#767676"
            renderType: Text.QtRendering
        }

        TextInput {
            id: inp
            x: 8
            width: parent.width - 16
            anchors.verticalCenter: parent.verticalCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fafafa" : "#060606"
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
            ? (root.dark ? "#424242" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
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
