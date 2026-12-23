import QtQuick
import Ambrosia

// Safari Manage Website Data sheet (PrivacyPreferences-win-625x420, 625x420pt).
// Measured against macOS 27.3 Safari PrivacyPreferences in Dark and Light modes.
Item {
    id: root
    implicitWidth: 625
    implicitHeight: 420
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var websites: []
    property int selectedIndex: -1

    signal removeSelected(int index)
    signal removeAll()
    signal done()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color searchFill: dark ? "#181818" : "#ffffff"
    readonly property color searchBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color searchPlaceholder: dark ? "#adadad" : "#8a8a8a"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color emptyText: dark ? "#828282" : "#8c8c8c"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color btnDisabledFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color btnDisabledText: dark ? "#6d6d6d" : "#c3c3c3"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Search field pill
    Rectangle {
        id: searchPill
        x: 449
        y: 19
        width: 157
        height: 26
        radius: 13
        color: root.searchFill
        border.width: 1
        border.color: root.searchBorder

        Canvas {
            id: searchIcon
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
            id: searchInput
            x: 24
            y: 5
            width: 122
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
                visible: searchInput.text.length === 0
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.searchPlaceholder
            }
        }
    }

    Text {
        x: 21
        y: 52
        text: "These websites have stored data that can be used to track your browsing. Removing the data\nmay reduce tracking, but may also log you out of websites or change website behavior."
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.primaryText
    }

    // Bordered website list well
    Rectangle {
        x: 20
        y: 92
        width: 585
        height: 264
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        Text {
            visible: root.websites.length === 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: 122.5
            height: 19
            verticalAlignment: Text.AlignVCenter
            text: "No Saved Website Data"
            font.family: Theme.uiFont
            font.pixelSize: 15
            color: root.emptyText
        }

        ListView {
            visible: root.websites.length > 0
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.websites
            delegate: Rectangle {
                width: ListView.view.width
                height: 24
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.primaryText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    component SheetBtn: Rectangle {
        id: sb
        property string label: ""
        property bool active: true
        signal clicked()

        height: 24
        radius: 6
        color: !sb.active ? root.btnDisabledFill : (sbMa.pressed ? root.btnPress : root.btnFill)

        Text {
            anchors.centerIn: parent
            text: sb.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: sb.active ? root.btnText : root.btnDisabledText
        }

        MouseArea {
            id: sbMa
            anchors.fill: parent
            enabled: sb.active
            onClicked: sb.clicked()
        }
    }

    SheetBtn {
        x: 20
        y: 376
        width: 91
        label: "Remove"
        active: root.selectedIndex >= 0 && root.selectedIndex < root.websites.length
        onClicked: root.removeSelected(root.selectedIndex)
    }

    SheetBtn {
        x: 123
        y: 376
        width: 91
        label: "Remove All"
        active: true
        onClicked: root.removeAll()
    }

    SheetBtn {
        x: 533
        y: 376
        width: 72
        label: "Done"
        active: true
        onClicked: root.done()
    }
}
