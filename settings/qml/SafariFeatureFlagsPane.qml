import QtQuick
import Ambrosia

// Safari Feature Flags Settings pane (WebFeatureFlagSettings-view-774x512, 774x512pt).
// Measured against macOS 27.3 Safari WebFeatureFlagSettings in Dark and Light modes.
Item {
    id: root
    implicitWidth: 774
    implicitHeight: 512
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var featureFlags: []

    signal resetRequested()
    signal helpRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color searchFill: dark ? "#181818" : "#ffffff"
    readonly property color searchBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color searchPlaceholder: dark ? "#adadad" : "#8a8a8a"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#a3a3a3" : "#8b8b8b"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Search pill
    Rectangle {
        x: 573
        y: 19
        width: 182
        height: 26
        radius: 13
        color: root.searchFill
        border.width: 1
        border.color: root.searchBorder

        Canvas {
            id: flagsSearchIcon
            x: 8
            y: 6
            width: 14
            height: 14
            property color iconColor: root.searchPlaceholder
            onIconColorChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = iconColor;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.arc(5.6, 5.6, 4.1, 0, Math.PI * 2);
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(8.7, 8.7);
                ctx.lineTo(12.2, 12.2);
                ctx.stroke();
            }
        }

        TextInput {
            id: flagsSearchInput
            x: 24
            y: 5
            width: 146
            height: 16
            text: root.searchQuery
            onTextChanged: root.searchQuery = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            verticalAlignment: TextInput.AlignVCenter
            clip: true

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                text: "Search"
                visible: flagsSearchInput.text.length === 0
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.searchPlaceholder
            }
        }
    }

    // Feature flags outline box
    Rectangle {
        x: 20
        y: 60
        width: 734
        height: 396
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.featureFlags
            delegate: Item {
                width: ListView.view.width
                height: 24
                Text {
                    x: 10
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
        x: 574
        y: 468
        width: 144
        height: 24
        radius: 6
        color: resetMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Reset Feature Flags"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: resetMa
            anchors.fill: parent
            onClicked: root.resetRequested()
        }
    }

    Rectangle {
        x: 730
        y: 468
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            color: root.btnText
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }
}
