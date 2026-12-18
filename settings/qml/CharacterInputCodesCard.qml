// CharacterInputCodesCard.qml — macOS 26 Character Viewer Chinese input codes readout card
// Nib: CharacterPalette.app/CVWindowView-view-204x68 (204x68)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 204
    implicitHeight: 68
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string pinyin: ""
    property string chaizi: ""
    property string wubiXing: ""
    property string wubiHua: ""

    readonly property color keyInk: Theme.dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color valInk: Theme.dark ? "#fafafa" : "#060606"

    Repeater {
        model: [
            { y: 3,  k: "Pinyin",    v: root.pinyin },
            { y: 20, k: "Chaizi",    v: root.chaizi },
            { y: 37, k: "Wubi Xing", v: root.wubiXing },
            { y: 54, k: "Wubi Hua",  v: root.wubiHua }
        ]
        Item {
            x: 0; y: modelData.y; width: 204; height: 14
            Text {
                x: -2; y: 0; width: 61; height: 14
                text: modelData.k
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
                color: root.keyInk
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 66; y: 0; width: 138; height: 14
                text: modelData.v
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.valInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
