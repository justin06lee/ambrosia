import QtQuick
import Ambrosia

// Search results banner, pixel-matched to macOS 27.3 Preview's
// PVSearchBanner.nib (761×28 pt).
Rectangle {
    id: banner

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    // 0 = Search Rank, 1 = Page Order
    property int sortMode: 0
    property string matchSummary: ""
    signal prevMatch()
    signal nextMatch()
    signal doneClicked()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color scopeOnFill: dark ? "#474646" : "#e5e5e5"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color sortInk: dark ? "#dadada" : "#515151"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"

    width: 761
    height: 28
    color: ground

    // "Sort By:" (x=7+2=9, y=6, w=52.5, h=16, 13pt)
    Text {
        id: sortByLbl
        anchors.left: parent.left
        anchors.leftMargin: 9
        y: 6.5
        width: Math.max(52.5, implicitWidth)
        height: 16
        text: qsTr("Sort By:")
        color: banner.sortInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: Theme.axesFor(13, banner.dark)
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // "Search Rank" recessed scope button (65.5, 5, 98×20, r=5)
    Rectangle {
        id: rankBtn
        objectName: "rankBtn"
        anchors.left: sortByLbl.right
        anchors.leftMargin: 6
        y: 5
        width: 98
        height: 20
        radius: 5
        color: (banner.matchNib || banner.sortMode === 0)
            ? banner.scopeOnFill
            : (rankArea.containsMouse ? banner.ctrlFill : "transparent")

        Text {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: 0.5
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Search Rank")
            color: banner.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
            font.letterSpacing: Theme.trackingFor(12, text)
            font.variableAxes: Theme.axesFor(12, banner.dark, 700)
            renderType: Text.NativeRendering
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
        id: orderBtn
        objectName: "orderBtn"
        anchors.left: rankBtn.right
        anchors.leftMargin: 8
        y: 5
        width: 98
        height: 20
        radius: 5
        color: (banner.matchNib || banner.sortMode === 1)
            ? banner.scopeOnFill
            : (orderArea.containsMouse ? banner.ctrlFill : "transparent")

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Page Order")
            color: banner.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
            font.letterSpacing: Theme.trackingFor(12, text)
            font.variableAxes: Theme.axesFor(12, banner.dark, 700)
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: orderArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: banner.sortMode = 1
        }
    }

    // Match summary trailing-aligned between Page Order and Prev/Next
    Text {
        anchors.left: orderBtn.right
        anchors.leftMargin: 12
        anchors.right: navPill.left
        anchors.rightMargin: 6
        y: 7
        height: 14
        text: banner.matchSummary
        color: banner.sortInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.letterSpacing: Theme.trackingFor(11, text)
        font.variableAxes: Theme.axesFor(11, banner.dark)
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Prev/Next segmented control (width - 109.5, y=1, 38×24, r=7)
    Rectangle {
        id: navPill
        anchors.right: parent.right
        anchors.rightMargin: 71.5
        y: 1
        width: 38
        height: 24
        radius: 7
        color: banner.ctrlFill

        // Center divider
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 5
            width: 1
            height: 14
            color: banner.segDiv
        }

        // Previous chevron (< in LTR, > in RTL)
        Item {
            objectName: "prevMatchBtn"
            anchors.left: parent.left
            y: 0
            width: 19
            height: 24

            Canvas {
                anchors.centerIn: parent
                width: 12
                height: 12
                transform: Scale { origin.x: 6; xScale: Theme.isRtl ? -1 : 1 }
                property color ink: banner.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.75;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(7.0, 1.5);
                    c.lineTo(2.8, 6.0);
                    c.lineTo(7.0, 10.5);
                    c.stroke();
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: banner.prevMatch()
            }
        }

        // Next chevron (> in LTR, < in RTL)
        Item {
            objectName: "nextMatchBtn"
            anchors.right: parent.right
            y: 0
            width: 19
            height: 24

            Canvas {
                anchors.centerIn: parent
                width: 12
                height: 12
                transform: Scale { origin.x: 6; xScale: Theme.isRtl ? -1 : 1 }
                property color ink: banner.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.75;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.5, 1.5);
                    c.lineTo(8.7, 6.0);
                    c.lineTo(4.5, 10.5);
                    c.stroke();
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: banner.nextMatch()
            }
        }
    }

    // Done button (width - 63.5, y=1, 55.5×24, r=7)
    Rectangle {
        objectName: "doneBtn"
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: 1
        width: 55.5
        height: 24
        radius: 7
        color: doneArea.pressed ? banner.ctrlPressed : banner.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 1
            text: qsTr("Done")
            color: banner.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
            font.letterSpacing: Theme.trackingFor(12, text)
            font.variableAxes: Theme.axesFor(12, banner.dark, 700)
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: doneArea
            anchors.fill: parent
            onClicked: banner.doneClicked()
        }
    }
}
