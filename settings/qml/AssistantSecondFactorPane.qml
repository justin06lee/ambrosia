import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AuthKitUI.framework/AKInAssistantSecondFactorCodeEntry.nib (550x222).
Item {
    id: root
    implicitWidth: 550
    implicitHeight: 222
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string headerText: "Enter the verification code sent to your other devices."
    property string helpLinkText: "Didn't get a verification code?"
    property string errorText: "CODE ERROR - DNL"
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkHeader: dark ? "#98989d" : "#8e8e93"
    readonly property color inkMuted: dark ? "#d2d2d2" : "#3f3f3f"
    readonly property color inkError: "#ff2600"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0; y: 0; width: 550; height: 16
        text: root.headerText
        color: root.inkHeader
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 0; y: 93.5; width: 170; height: 14
        Text {
            anchors.fill: parent
            text: root.helpLinkText
            color: root.inkMuted
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Text {
        x: 0; y: 117; width: 534; height: 14
        text: root.errorText
        color: root.inkError
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
}
