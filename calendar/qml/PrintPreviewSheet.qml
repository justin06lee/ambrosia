import QtQuick
import Ambrosia

// Calendar Print Preview sheet, pixel-matched to macOS 27.3
// Calendar's PrintPanel.nib (797×510 pt).
Rectangle {
    id: root

    implicitWidth: 797
    implicitHeight: 510
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property string viewLabel: "Day"
    property string paperLabel: "US Letter"
    property string summaryText: "1 day will be printed"
    property real zoom: 0.0
    property var calendars: []
    property color listFill: "#ffffff"

    signal cancelled()
    signal continued()

    readonly property color labelInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color dividerColor: Theme.dark ? "#474646" : "#eaeaea"
    readonly property color boxBorder: Theme.dark ? "#3e3e3e" : "#eaeaea"
    readonly property color trackFill: Theme.dark ? "#403f3f" : "#e8e8e8"
    readonly property color accentBlue: "#017aff"

    component SmallPopup: Rectangle {
        property string label: ""
        signal clicked()
        width: 152; height: 20; radius: 5
        color: root.ctrlFill

        Text {
            x: 10; y: 0; width: parent.width - 26; height: 20
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 17; y: 3; width: 11; height: 14
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 5.2); ctx.lineTo(5.5, 2.5); ctx.lineTo(8.2, 5.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.8, 8.8); ctx.lineTo(5.5, 11.5); ctx.lineTo(8.2, 8.8)
                ctx.stroke()
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    component SmallPush: Rectangle {
        property string label: ""
        property bool primary: false
        signal clicked()
        height: 20; radius: 5
        color: primary ? root.accentBlue : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: parent.label
            color: parent.primary ? "#ffffff" : root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    // Left preview area + Zoom slider
    Item {
        id: previewHost
        x: 20; y: 20; width: 457; height: 446
    }

    Text {
        x: 334.5; y: 475; width: 37.5; height: 14
        text: "Zoom:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        id: zoomSlider
        x: 378; y: 475; width: 99; height: 14

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 4; radius: 2
            color: root.trackFill
        }

        Rectangle {
            x: root.zoom * (parent.width - width)
            y: 0; width: 18; height: 14; radius: 7
            color: "#ffffff"
            border.width: Theme.dark ? 0 : 0.5
            border.color: Theme.dark ? "transparent" : "#d5d5d5"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setAt(mx) {
                root.zoom = Math.max(0, Math.min(1, (mx - 9) / (parent.width - 18)))
            }
            onPressed: function(e) { setAt(e.x) }
            onPositionChanged: function(e) { if (pressed) setAt(e.x) }
        }
    }

    // Vertical divider
    Rectangle { x: 495.5; y: 12; width: 1; height: 486; color: root.dividerColor }

    // Right inspector column
    Text { x: 512; y: 20; width: 40.5; height: 14; text: "View:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    SmallPopup { x: 558.5; y: 17; label: root.viewLabel }

    Text { x: 512; y: 47; width: 40.5; height: 14; text: "Paper:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    SmallPopup { x: 558.5; y: 44; label: root.paperLabel }

    Text { x: 512; y: 78; width: 66.5; height: 14; text: "Time range"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 583.5; y: 87.5; width: 193.5; height: 1; color: root.dividerColor }

    Text { x: 512; y: 155; width: 267; height: 14; text: root.summaryText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Text { x: 512; y: 179; width: 61; height: 14; text: "Calendars"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 577; y: 188.5; width: 200; height: 1; color: root.dividerColor }

    Rectangle {
        x: 514; y: 199; width: 263; height: 219
        color: root.listFill
        border.width: 0.5
        border.color: root.boxBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            color: "transparent"
            border.width: 0.5
            border.color: Theme.dark ? "#3a3a3a" : "#ededed"
        }

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.calendars
            delegate: Item {
                width: ListView.view.width; height: 20
                Text {
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || ""
                    color: "#060606"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                }
            }
        }
    }

    SmallPush { x: 645.5; y: 472; width: 56; label: "Cancel"; onClicked: root.cancelled() }
    SmallPush { x: 709.5; y: 472; width: 67.5; label: "Continue"; primary: true; onClicked: root.continued() }
}
