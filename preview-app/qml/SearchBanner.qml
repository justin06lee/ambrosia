import QtQuick
import Ambrosia

// Search results banner, pixel-matched to macOS 26 Preview's
// PVSearchBanner.nib (761×28 pt).
Rectangle {
    id: banner

    property bool activeControls: true
    property bool matchNib: false
    // 0 = Search Rank, 1 = Page Order
    property int sortMode: 0
    property string matchSummary: ""
    signal prevMatch()
    signal nextMatch()
    signal doneClicked()

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color scopeOnFill: Theme.dark ? "#3a3a3a" : "#cecece"
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color sortInk: Theme.dark ? "#acacac" : "#6a6a6a"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"
    readonly property color segDiv: Theme.dark ? "#646464" : "#a5a5a5"

    width: 761
    height: 28
    color: ground

    // "Sort By:" (x=7+2=9, y=6, w=52.5, h=16, 13pt)
    Text {
        x: 9
        y: 6
        width: 52.5
        height: 16
        text: "Sort By:"
        color: banner.sortInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // "Search Rank" recessed scope button (65.5, 5, 98×20, r=5)
    Rectangle {
        x: 65.5
        y: 5
        width: 98
        height: 20
        radius: 5
        color: (banner.matchNib || banner.sortMode === 0)
            ? banner.scopeOnFill
            : (rankArea.containsMouse ? banner.ctrlFill : "transparent")

        Text {
            anchors.centerIn: parent
            text: "Search Rank"
            color: banner.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
        }

        MouseArea {
            id: rankArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: banner.sortMode = 0
        }
    }

    // "Page Order" recessed scope button (171.5, 5, 98×20, r=5)
    Rectangle {
        x: 171.5
        y: 5
        width: 98
        height: 20
        radius: 5
        color: (banner.matchNib || banner.sortMode === 1)
            ? banner.scopeOnFill
            : (orderArea.containsMouse ? banner.ctrlFill : "transparent")

        Text {
            anchors.centerIn: parent
            text: "Page Order"
            color: banner.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
        }

        MouseArea {
            id: orderArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: banner.sortMode = 1
        }
    }

    // Match summary right-aligned (299.5 .. width-115.5)
    Text {
        x: 299.5
        y: 7
        width: Math.max(0, banner.width - 415)
        height: 14
        text: banner.matchSummary
        color: banner.sortInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Prev/Next segmented control (width - 109.5, y=1, 38×24, r=6)
    Rectangle {
        x: banner.width - 109.5
        y: 1
        width: 38
        height: 24
        radius: 6
        color: banner.ctrlFill

        // Center divider
        Rectangle {
            x: 18.5
            y: 4
            width: 1
            height: 16
            color: banner.segDiv
        }

        // Left chevron (<)
        Item {
            x: 0
            y: 0
            width: 19
            height: 24

            Canvas {
                anchors.centerIn: parent
                width: 12
                height: 12
                property bool dark: Theme.dark
                onDarkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = banner.btnInk;
                    c.lineWidth = 1.45;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(7.5, 2.0);
                    c.lineTo(3.5, 6.0);
                    c.lineTo(7.5, 10.0);
                    c.stroke();
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: banner.prevMatch()
            }
        }

        // Right chevron (>)
        Item {
            x: 19
            y: 0
            width: 19
            height: 24

            Canvas {
                anchors.centerIn: parent
                width: 12
                height: 12
                property bool dark: Theme.dark
                onDarkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = banner.btnInk;
                    c.lineWidth = 1.45;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.5, 2.0);
                    c.lineTo(8.5, 6.0);
                    c.lineTo(4.5, 10.0);
                    c.stroke();
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: banner.nextMatch()
            }
        }
    }

    // Done button (width - 63.5, y=1, 55.5×24, r=6)
    Rectangle {
        x: banner.width - 63.5
        y: 1
        width: 55.5
        height: 24
        radius: 6
        color: doneArea.pressed ? banner.ctrlPressed : banner.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            color: banner.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
        }

        MouseArea {
            id: doneArea
            anchors.fill: parent
            onClicked: banner.doneClicked()
        }
    }
}
