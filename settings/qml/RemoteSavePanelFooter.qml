// macOS 26 AppKit Remote Save Panel footer bar (NSRemoteSavePanel-view-856x333).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 856
    implicitHeight: 333

    property bool isDark: Theme.dark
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

    Rectangle {
        x: 0; y: 235.5; width: parent.width; height: 1
        color: root.isDark ? "#393939" : "#dddddd"
    }

    Item {
        x: 311; y: 245; width: 240; height: 16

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
        y: 289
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

    SaveBtn { x: 21.5;  width: 90;  label: "New Folder";      onTriggered: root.newFolderRequested() }
    SaveBtn { x: 122.5; width: 114; label: "New Document";    onTriggered: root.newDocumentRequested() }
    SaveBtn { x: 247.5; width: 76;  label: "Options";         onTriggered: root.optionsRequested() }
    SaveBtn { x: 334.5; width: 87;  label: "Don\u2019t Save"; onTriggered: root.dontSaveRequested() }
    SaveBtn { x: 671.5; width: 76;  label: "Cancel";          onTriggered: root.cancelRequested() }
    SaveBtn { x: 758.5; width: 76;  label: "Save";            onTriggered: root.saveRequested() }
}
