import QtQuick
import Ambrosia

// Setup Assistant How Do You Connect radio options pane (HowDoYouConnectView, 450x128).
// Pixel-matched against macOS 27.3 Setup Assistant.app (HowDoYouConnectView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property int selectedMode: -1  // 0 = Wi-Fi, 1 = Ethernet, 2 = No internet

    readonly property color btnText: dark ? "#e3e3e3" : "#343434"
    readonly property color checkFill: dark ? "#343434" : "#dedede"
    readonly property color checkActiveFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"

    component RadioItem: Item {
        id: r
        property bool checked: false
        property string label: ""
        signal picked()
        x: 0
        width: 310
        height: 16

        Rectangle {
            width: 16; height: 16; radius: 8
            color: r.checked ? root.checkActiveFill : root.checkFill
            Rectangle { visible: r.checked; x: 5; y: 5; width: 6; height: 6; radius: 3; color: root.checkGlyph }
        }
        Text { x: 22; y: 0; text: r.label; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.btnText; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: r.picked() }
    }

    RadioItem { y: 20; checked: root.selectedMode === 0; label: "Wi-Fi network"; onPicked: root.selectedMode = 0 }
    RadioItem { y: 56; checked: root.selectedMode === 1; label: "Local network (Ethernet)"; onPicked: root.selectedMode = 1 }
    RadioItem { y: 92; checked: root.selectedMode === 2; label: "My computer does not connect to the internet"; onPicked: root.selectedMode = 2 }
}
