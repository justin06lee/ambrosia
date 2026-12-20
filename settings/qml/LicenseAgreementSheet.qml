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
        border.color: root.dark ? "#414040" : "#eaeaea"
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
                color: root.dark ? "#e5e5e5" : "#242424"
                renderType: Text.QtRendering
            }
        }

        // Right NSScroller gutter (17 pt inside border, transparent over window ground)
        Rectangle {
            visible: root.dark
            x: 582; y: 1; width: 17; height: 418
            color: "#242222"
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
            ? (root.dark ? "#474646" : "#e2e2e2")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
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
