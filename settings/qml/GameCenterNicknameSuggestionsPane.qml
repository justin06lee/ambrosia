import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKNicknameSuggestionViewMac.nib (300x158).
Item {
    id: root
    implicitWidth: 300
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string nicknameText: ""
    property string placeholderText: "Required"
    property string helperLines: "Do not localize\nDo not localize\nDo not localize"
    property string suggestionsLabel: "Suggestions:"
    property var suggestions: ["Do not localize", "Do not localize", "Do not localize"]
    signal suggestionPicked(string name)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color inkPlaceholder: dark ? "#9e9e9e" : "#777777"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 19; y: 14; width: 262; height: 26; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 8; y: 0; width: parent.width - 16; height: parent.height
            visible: root.nicknameText.length === 0
            text: root.placeholderText
            color: root.inkPlaceholder
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.nicknameText
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            visible: !root.matchNib || text.length > 0
            onTextEdited: root.nicknameText = text
        }
    }

    Text {
        x: 20; y: 47; width: 260; height: 42
        text: root.helperLines
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 11
        lineHeightMode: Text.FixedHeight; lineHeight: 14
    }

    Text {
        x: 20; y: 99; width: 100; height: 14
        text: root.suggestionsLabel
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    // Three suggestion pills (x=20 w=45, x=69 w=103.5, x=176.5 w=103.5)
    Rectangle {
        x: 20; y: 119; width: 45; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 6; y: 0; width: 33; height: 24
            text: root.suggestions.length > 0 ? root.suggestions[0] : ""
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 12
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: if (root.suggestions.length > 0) { root.nicknameText = root.suggestions[0]; root.suggestionPicked(root.suggestions[0]) }
        }
    }

    Rectangle {
        x: 69; y: 119; width: 103.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 6; y: 0; width: 91.5; height: 24
            text: root.suggestions.length > 1 ? root.suggestions[1] : ""
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 12
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: if (root.suggestions.length > 1) { root.nicknameText = root.suggestions[1]; root.suggestionPicked(root.suggestions[1]) }
        }
    }

    Rectangle {
        x: 176.5; y: 119; width: 103.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 6; y: 0; width: 91.5; height: 24
            text: root.suggestions.length > 2 ? root.suggestions[2] : ""
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 12
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: if (root.suggestions.length > 2) { root.nicknameText = root.suggestions[2]; root.suggestionPicked(root.suggestions[2]) }
        }
    }
}
