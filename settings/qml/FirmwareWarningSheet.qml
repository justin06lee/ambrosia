import QtQuick
import Ambrosia

// macOS 27.3 CommerceKit.framework CKFirmwareWarningSheet.nib (640x305):
// Firmware update warning sheet with scrollable notice well, Cancel, and Continue.
Item {
    id: root
    implicitWidth: 640
    implicitHeight: 305

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "Label" : "Firmware Update Information"
    property string warningBody: ""

    signal cancelClicked()
    signal continueClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color scrollBorder: dark ? "#3a3939" : "#e5e5e5"
    readonly property color wellBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color scrollerBg: dark ? "#242222" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 19
        y: 20
        width: 602
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    // Bordered text ScrollView well (x=19, y=44, w=601, h=197)
    Rectangle {
        x: 19
        y: 44
        width: 601
        height: 197
        color: root.wellBg
        border.width: 1
        border.color: root.scrollBorder

        Rectangle {
            x: 583
            y: 1
            width: 17
            height: 195
            color: root.scrollerBg
        }

        Text {
            visible: root.warningBody.length > 0
            x: 8
            y: 6
            width: 568
            height: 184
            clip: true
            text: root.warningBody
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }

    // Cancel button (x=463.5, y=261, w=66, h=24)
    Rectangle {
        x: 463.5
        y: 261
        width: 66
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // Continue button (x=541.5, y=261, w=78.5, h=24)
    Rectangle {
        x: 541.5
        y: 261
        width: 78.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Continue"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.continueClicked()
        }
    }
}
