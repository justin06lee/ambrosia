import QtQuick
import Ambrosia

// Wireless Diagnostics runner view (WDDiagnostics-win-624x407, 624x407pt).
// Measured against macOS 27.3 Wireless Diagnostics WDDiagnostics in Dark and Light modes.
Item {
    id: root
    implicitWidth: 624
    implicitHeight: 407
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var checks: []
    property string statusText: ""

    signal runDiagnosticsRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color wellFill: dark ? "#1f1f1f" : "#ffffff"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#454343" : "#dcdcdc"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 21
        y: 21
        width: 582
        height: 321
        color: root.wellFill

        Text {
            visible: root.statusText.length > 0
            x: 17
            y: 126.5
            width: 548
            horizontalAlignment: Text.AlignHCenter
            text: root.statusText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }

        ListView {
            anchors.fill: parent
            clip: true
            model: root.checks
            delegate: Item {
                width: ListView.view.width
                height: 28
                Text {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.primaryText
                }
            }
        }
    }

    Rectangle {
        x: 470.5
        y: 363
        width: 133.5
        height: 24
        radius: 6
        color: runMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Run Diagnostics..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: runMa
            anchors.fill: parent
            onClicked: root.runDiagnosticsRequested()
        }
    }
}
