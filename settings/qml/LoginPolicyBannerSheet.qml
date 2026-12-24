// macOS 27.3 Golden Gate Login Policy Banner sheet (PolicyBanner-win-510x557).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 510
    implicitHeight: 557
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string bannerText: ""
    property bool accepted: false
    signal acceptClicked()

    // Scrollable policy document box: x=20..490 (w=470), y=20..496 (h=476), 1pt crisp border
    Rectangle {
        id: docBox
        x: 20
        y: 20
        width: 470
        height: 476
        radius: 0
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#dddddd"

        Flickable {
            anchors.fill: parent
            anchors.margins: 8
            contentWidth: width
            contentHeight: bannerEdit.implicitHeight
            clip: true

            TextEdit {
                id: bannerEdit
                width: parent.width
                readOnly: true
                wrapMode: TextEdit.Wrap
                text: root.bannerText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#fbfbfb" : "#050505"
                selectByMouse: true
                renderType: Text.NativeRendering
            }
        }
    }

    // Centered Accept push button: x=214..297 (w=83), y=516..540 (h=24), r=6
    Rectangle {
        id: acceptBtn
        x: 214
        y: 516
        width: 83
        height: 24
        radius: 6
        color: acceptMa.pressed
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Accept"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: acceptMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.accepted = true
                root.acceptClicked()
            }
        }
    }
}
