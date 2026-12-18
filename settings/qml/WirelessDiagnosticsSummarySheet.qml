// WirelessDiagnosticsSummarySheet.qml — macOS 26 Wireless Diagnostics summary detail sheet
// Nib: Wireless Diagnostics.app/WDSummaryItemView-win-584x392 (584x392)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 584
    implicitHeight: 392
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string reportText: ""
    signal closeClicked()

    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"

    Rectangle {
        x: 20; y: 20; width: 544; height: 308
        color: "#ffffff"
        border.color: root.wellBorder
        border.width: 1

        Flickable {
            anchors.fill: parent; anchors.margins: 12
            clip: true
            contentWidth: width
            contentHeight: reportEdit.paintedHeight
            TextEdit {
                id: reportEdit
                width: parent.width
                readOnly: true
                text: root.reportText
                font.family: Theme.uiFont; font.pixelSize: 13
                color: "#1d1d1d"
                wrapMode: TextEdit.Wrap
            }
        }
    }

    Rectangle {
        x: 480; y: 348; width: 84; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Close"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.closeClicked() }
    }
}
