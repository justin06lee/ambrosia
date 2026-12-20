// macOS 27.3 Golden Gate Login Policy Banner sheet (PolicyBanner-win-510x557).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 510
    implicitHeight: 557
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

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
        border.color: root.dark ? "#414040" : "#eaeaea"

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
                color: root.dark ? "#e5e5e5" : "#242424"
                selectByMouse: true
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
            ? (root.dark ? "#474646" : "#e2e2e2")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Accept"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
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
