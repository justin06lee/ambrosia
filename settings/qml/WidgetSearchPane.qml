import QtQuick
import Ambrosia

// Notification Center Widget Search pane (NCWidgetSearchViewController, 320x265pt).
// Measured against macOS 27.3 Golden Gate NotificationCenter NCWidgetSearchViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 320
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string descriptionText: "Description"
    property string searchQuery: ""
    property var results: []

    signal resultPicked(int index)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color descText: dark ? "#e0e0e0" : "#242424"
    readonly property color searchFill: dark ? "#181818" : "#ffffff"
    readonly property color searchBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color searchPlaceholder: dark ? "#9e9e9e" : "#767676"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 34
        y: 11
        width: 254
        text: root.descriptionText
        visible: root.descriptionText.length > 0
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.descText
    }

    Rectangle {
        x: 33
        y: 31
        width: 254
        height: 26
        radius: 13
        color: root.searchFill
        border.width: 1
        border.color: root.searchBorder

        Canvas {
            id: widgetSearchIcon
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
            id: widgetSearchInput
            x: 24
            y: 5
            width: 220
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
                visible: widgetSearchInput.text.length === 0
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.searchPlaceholder
            }
        }
    }

    Rectangle {
        x: 34
        y: 67.5
        width: 286
        height: 1
        color: root.sepColor
    }

    ListView {
        x: 0
        y: 69
        width: 320
        height: 180
        clip: true
        model: root.results
        delegate: Item {
            width: ListView.view.width
            height: 28
            Text {
                x: 34
                anchors.verticalCenter: parent.verticalCenter
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.primaryText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.resultPicked(index)
            }
        }
    }
}
