// macOS 27.3 AppKit Remote Save Panel footer bar (NSRemoteSavePanel-view-856x333).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 856
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool keepChangesInOriginal: true
    signal newFolderRequested()
    signal newDocumentRequested()
    signal optionsRequested()
    signal dontSaveRequested()
    signal cancelRequested()
    signal saveRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 0; y: 0; width: parent.width; height: 0.5
        color: root.dark ? "#3f3d3d" : "#e5e5e5"
    }

    Rectangle {
        x: 0; y: 235.5; width: parent.width; height: 1
        color: root.dark ? "#3f3d3d" : "#e5e5e5"
    }

    Item {
        x: 311; y: 245; width: 240; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.keepChangesInOriginal
                   ? (root.dark ? "#434141" : "#dbdbdb")
                   : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: keepChk
                anchors.fill: parent
                visible: root.keepChangesInOriginal
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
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
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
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
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }

    SaveBtn { x: 20;  width: 93;  label: "New Folder";      onTriggered: root.newFolderRequested() }
    SaveBtn { x: 121; width: 117; label: "New Document";    onTriggered: root.newDocumentRequested() }
    SaveBtn { x: 246; width: 79;  label: "Options";         onTriggered: root.optionsRequested() }
    SaveBtn { x: 333; width: 90;  label: "Don\u2019t Save"; onTriggered: root.dontSaveRequested() }
    SaveBtn { x: 670; width: 79;  label: "Cancel";          onTriggered: root.cancelRequested() }
    SaveBtn { x: 757; width: 79;  label: "Save";            onTriggered: root.saveRequested() }
}
