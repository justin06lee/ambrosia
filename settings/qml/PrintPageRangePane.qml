import QtQuick
import Ambrosia

// Print Dialog Pages Range selector pane (PMPageRange, 498x148).
// Pixel-matched against macOS 27.3 PrintingPrivate.framework (PMPageRange.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 498
    implicitHeight: 148
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int selectedMode: -1 // 0=All, 1=Selection in Application, 2=Range, 3=Selection
    property string rangeFrom: "1"
    property string rangeTo: "1"

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color subtitleText: dark ? "#d4d4d4" : "#424242"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    component RadioRow: Item {
        id: rr
        property bool checked: false
        property string label: ""
        signal clicked()
        x: 12
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: rr.checked ? root.radioOnFill : root.radioOffFill
            Rectangle {
                visible: rr.checked
                anchors.centerIn: parent
                width: 5; height: 5; radius: 2.5
                color: root.radioDot
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: rr.label
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
        }
        MouseArea { anchors.fill: parent; onClicked: rr.clicked() }
    }

    Text {
        x: 12; y: 4; width: 50
        text: "Pages"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    RadioRow { y: 28; width: 60; checked: root.selectedMode === 0; label: "All"; onClicked: root.selectedMode = 0 }
    RadioRow { y: 56; width: 180; checked: root.selectedMode === 1; label: "Selection in Application"; onClicked: root.selectedMode = 1 }
    RadioRow { y: 84; width: 96; checked: root.selectedMode === 2; label: "Range from"; onClicked: root.selectedMode = 2 }

    // From field (112, 80, 60x24 -> bezel 111, 79, 62x26)
    Rectangle {
        x: 111; y: 79; width: 62; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: root.rangeFrom
            onTextEdited: { root.rangeFrom = text; root.selectedMode = 2; }
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true
        }
    }

    Text {
        x: 178; y: 84; width: 18
        text: "to"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    // To field (200.5, 80, 60x24 -> bezel 199.5, 79, 62x26)
    Rectangle {
        x: 199.5; y: 79; width: 62; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: root.rangeTo
            onTextEdited: { root.rangeTo = text; root.selectedMode = 2; }
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true
        }
    }

    RadioRow { y: 112; width: 96; checked: root.selectedMode === 3; label: "Selection"; onClicked: root.selectedMode = 3 }

    Text {
        x: 32; y: 130; width: 180
        text: "Select pages from the sidebar"
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.subtitleText
    }
}
