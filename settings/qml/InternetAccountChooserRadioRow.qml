// InternetAccountChooserRadioRow.qml — macOS 27.3 Internet Accounts provider chooser radio row
// Nib: InternetAccounts.framework/ChooserRadioRowView.nib (195x42)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 195
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property bool selected: true
    property string label: "iCloud"

    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"

    color: bgColor

    Rectangle {
        x: 2; y: 13; width: 16; height: 16; radius: 8
        color: root.selected ? root.radioOnFill : root.radioOffFill
        Rectangle {
            anchors.centerIn: parent
            width: 6; height: 6; radius: 3
            visible: root.selected
            color: root.radioDot
        }
    }

    Text {
        x: 27; y: 13; width: 164
        text: root.matchNib ? "Label" : root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            root.selected = true
            root.clicked()
        }
    }
}
