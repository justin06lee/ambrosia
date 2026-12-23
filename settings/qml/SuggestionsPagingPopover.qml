import QtQuick
import Ambrosia

// CoreSuggestions paged event/contact suggestion popover header & container (macOS 27.3 SGSuggestionsPagingPopoverViewController, 481x539).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int currentPage: 1
    property int totalPages: 7

    signal previousClicked()
    signal nextClicked()

    implicitWidth: 481
    implicitHeight: 539
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color btnBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Previous button (x=7, y=11, w=23, h=21)
    Rectangle {
        x: 7
        y: 11
        width: 23
        height: 21
        radius: 5
        color: root.btnBg

        Canvas {
            anchors.fill: parent
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(13.5, 6.5); ctx.lineTo(9.2, 10.5); ctx.lineTo(13.5, 14.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.previousClicked()
        }
    }

    // Next button (x=33, y=11, w=23, h=21)
    Rectangle {
        x: 33
        y: 11
        width: 23
        height: 21
        radius: 5
        color: root.btnBg

        Canvas {
            anchors.fill: parent
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(9.5, 6.5); ctx.lineTo(13.8, 10.5); ctx.lineTo(9.5, 14.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.nextClicked()
        }
    }

    // Page counter (x=432, y=13, w=37, h=17)
    Text {
        x: 432
        y: 13
        width: 37
        height: 17
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: root.currentPage + " of " + root.totalPages
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
