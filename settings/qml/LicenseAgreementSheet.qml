// macOS 27.3 Golden Gate Software License Agreement sheet (CKLicenseAgreementSheet-win-640x500).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 640
    implicitHeight: 500
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string licenseText: ""
    signal disagreed()
    signal agreed()

    // Scrollable license text container: x=20..620 (w=600), y=17..437 (h=420)
    Rectangle {
        x: 20
        y: 17
        width: 600
        height: 420
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3939" : "#e5e5e5"
        clip: true

        Flickable {
            anchors.fill: parent
            anchors.margins: 10
            contentWidth: width
            contentHeight: bodyText.implicitHeight
            clip: true

            Text {
                id: bodyText
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.licenseText
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.variableAxes: ({ opsz: 12 })
                color: root.dark ? "#fbfbfb" : "#050505"
                renderType: Text.NativeRendering
            }
        }
    }

    component SheetBtn: Rectangle {
        property string label: ""
        signal clicked()
        y: 457
        width: 84
        height: 24
        radius: 6
        color: btnMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#3b3a3a" : "#efefef")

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
            id: btnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    SheetBtn { x: 440; label: "Disagree"; onClicked: root.disagreed() }
    SheetBtn { x: 536; label: "Agree";    onClicked: root.agreed() }
}
