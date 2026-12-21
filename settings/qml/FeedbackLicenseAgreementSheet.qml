import QtQuick
import Ambrosia

// Feedback Assistant License Agreement sheet (FBALegalController-win-734x497, 734x497pt).
// Measured against macOS 27.3 Feedback Assistant FBALegalController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 734
    implicitHeight: 497
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string licenseText: ""

    signal openInNewWindow()
    signal declined()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 20
        y: 20
        width: 694
        height: 401
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        Flickable {
            anchors.fill: parent
            anchors.margins: 10
            clip: true
            contentHeight: licText.implicitHeight
            Text {
                id: licText
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.licenseText
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: root.primaryText
            }
        }
    }

    Text {
        x: 20
        y: 429
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "You must accept the license agreement before using Feedback Assistant."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    component LegalBtn: Rectangle {
        id: lb
        property string label: ""
        signal clicked()
        y: 453
        height: 24
        radius: 6
        color: lbMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: lb.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            id: lbMa
            anchors.fill: parent
            onClicked: lb.clicked()
        }
    }

    LegalBtn { x: 20; width: 153.5; label: "Open in New Window"; onClicked: root.openInNewWindow() }
    LegalBtn { x: 530; width: 86; label: "Decline"; onClicked: root.declined() }
    LegalBtn { x: 628; width: 86; label: "Accept"; onClicked: root.accepted() }
}
