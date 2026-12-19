// macOS 26 AppKit Local Save Panel accessory & footer bar (NSLocalSavePanel-view-856x367).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 856
    implicitHeight: 367

    property bool isDark: Theme.dark
    property var formats: ["", "Rich Text Document (RTF)", "Plain Text", "PDF"]
    property int formatIndex: 0
    property bool keepChangesInOriginal: true
    signal newFolderRequested()
    signal newDocumentRequested()
    signal optionsRequested()
    signal dontSaveRequested()
    signal cancelRequested()
    signal saveRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 0; y: 0; width: parent.width; height: 0.5
        color: root.isDark ? "#393939" : "#dddddd"
    }

    Text {
        x: 225; y: 15.5; width: 70
        horizontalAlignment: Text.AlignRight
        text: "File Format:"
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.isDark ? "#dfdfdf" : "#232323"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 303; y: 11; width: 250; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            x: 11; width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.formats[root.formatIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: fmtChev
            x: parent.width - 19; y: 4; width: 13; height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#d8d8d8" : "#232323"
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
            onClicked: root.formatIndex = (root.formatIndex + 1) % root.formats.length
        }
    }

    // Footer divider
    Rectangle {
        x: 0; y: 289.5; width: parent.width; height: 1
        color: root.isDark ? "#393939" : "#dddddd"
    }

    // Keep changes checkbox
    Item {
        x: 311; y: 299; width: 240; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.keepChangesInOriginal
                   ? (root.isDark ? "#3e3e3e" : "#d4d4d4")
                   : (root.isDark ? "#343434" : "#dedede")

            Canvas {
                id: keepChk
                anchors.fill: parent
                visible: root.keepChangesInOriginal
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#e1e1e1" : "#202020"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 5.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5; anchors.verticalCenter: parent.verticalCenter
            text: "Keep changes in original document"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.keepChangesInOriginal = !root.keepChangesInOriginal
        }
    }

    component SaveBtn: Rectangle {
        property string label: ""
        signal triggered()
        y: 333
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }

    SaveBtn { x: 10;  width: 93;  label: "New Folder";   onTriggered: root.newFolderRequested() }
    SaveBtn { x: 111; width: 117; label: "New Document"; onTriggered: root.newDocumentRequested() }
    SaveBtn { x: 236; width: 79;  label: "Options";      onTriggered: root.optionsRequested() }
    SaveBtn { x: 323; width: 90;  label: "Don\u2019t Save"; onTriggered: root.dontSaveRequested() }
    SaveBtn { x: 680; width: 79;  label: "Cancel";       onTriggered: root.cancelRequested() }
    SaveBtn { x: 767; width: 79;  label: "Save";         onTriggered: root.saveRequested() }
}
