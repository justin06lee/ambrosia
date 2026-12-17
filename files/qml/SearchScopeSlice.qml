import QtQuick
import Ambrosia

// Finder search scope bar, pixel-matched to macOS 26 Finder's
// SearchScopeSlice.nib (334.5×32 pt).
Rectangle {
    id: root

    implicitWidth: 334.5
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string scopeLabel: "Generic Scope Radio Button"
    property bool scopeSelected: false
    property string saveLabel: "Save"

    signal scopeClicked()
    signal saveClicked()
    signal addCriterionClicked()

    readonly property color headingInk: Theme.dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color scopeInk: scopeSelected
        ? (Theme.dark ? "#fafafa" : "#060606")
        : (Theme.dark ? "#9a9a9a" : "#7b7b7b")
    readonly property color pillFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color pillInk: Theme.dark ? "#dfdfdf" : "#232323"

    Text {
        x: 10.5; y: 8.5; height: 15
        text: "Search:"
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 61; y: 6
        width: Math.max(48, Math.min(root.width - 150.5, scopeText.implicitWidth + 12))
        height: 20; radius: 5
        color: root.scopeSelected ? root.pillFill : "transparent"

        Text {
            id: scopeText
            x: 6; anchors.verticalCenter: parent.verticalCenter
            text: root.scopeLabel
            color: root.scopeInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.scopeClicked()
        }
    }

    // "Save" pill button (x=width-89.5 = 245.0, y=6, w=47.5, h=20, r=5)
    Rectangle {
        id: saveBtn
        x: root.width - 89.5; y: 6; width: 47.5; height: 20; radius: 5
        color: root.pillFill

        Text {
            anchors.centerIn: parent
            text: root.saveLabel
            color: root.pillInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.saveClicked()
        }
    }

    // "+" add-criterion pill button flush beside Save (x=width-42.0 = 292.5, y=6, w=32, h=20, r=5)
    Rectangle {
        id: plusBtn
        x: root.width - 42; y: 6; width: 32; height: 20; radius: 5
        color: root.pillFill

        // Crisp 9×9 pt '+' centered at (16, 10) -> window (308.5, 16)
        Rectangle {
            x: 11.5; y: 9.5; width: 9; height: 1
            color: root.pillInk
        }
        Rectangle {
            x: 15.5; y: 5.5; width: 1; height: 9
            color: root.pillInk
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addCriterionClicked()
        }
    }
}
