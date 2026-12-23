import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate PrintingCocoaPDEs.bundle/PaperFeedPDE.nib (287x116).
Item {
    id: root
    implicitWidth: 287
    implicitHeight: 116
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property bool allPagesSelected: true
    property string allPagesTray: "Auto Select"
    property string firstPageTray: "Item1"
    property string remainingTray: "Item1"
    signal trayPopupClicked(string which)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color radioOff: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOn: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"

    onDarkChanged: {
        chev1.requestPaint()
        chev2.requestPaint()
        chev3.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Row 1: All Pages From radio + popup
    Item {
        x: 20; y: 20; width: 122; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.allPagesSelected ? root.radioOn : root.radioOff
            Rectangle {
                visible: root.allPagesSelected
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioDot
            }
        }
        Text {
            x: 22; y: 0; width: 100; height: 16
            text: "All Pages From:"
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.allPagesSelected = true }
    }

    Rectangle {
        x: 149.5; y: 16; width: 117.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 12; y: 0; width: 84; height: 24
            text: root.allPagesTray; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }
        Canvas {
            id: chev1
            x: 96; y: 4; width: 16; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.btnInk.toString(); ctx.lineWidth = 1.4
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(5.0, 6.2); ctx.lineTo(8.0, 3.3); ctx.lineTo(11.0, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(5.0, 9.8); ctx.lineTo(8.0, 12.7); ctx.lineTo(11.0, 9.8); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.trayPopupClicked("all") }
    }

    // Row 2: First Page From radio + popup
    Item {
        x: 20; y: 48; width: 122; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: !root.allPagesSelected ? root.radioOn : root.radioOff
            Rectangle {
                visible: !root.allPagesSelected
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioDot
            }
        }
        Text {
            x: 22; y: 0; width: 100; height: 16
            text: "First Page From:"
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.allPagesSelected = false }
    }

    Rectangle {
        x: 149.5; y: 44; width: 117.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 12; y: 0; width: 84; height: 24
            text: root.firstPageTray; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }
        Canvas {
            id: chev2
            x: 96; y: 4; width: 16; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.btnInk.toString(); ctx.lineWidth = 1.4
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(5.0, 6.2); ctx.lineTo(8.0, 3.3); ctx.lineTo(11.0, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(5.0, 9.8); ctx.lineTo(8.0, 12.7); ctx.lineTo(11.0, 9.8); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.trayPopupClicked("first") }
    }

    // Row 3: Remaining From label + popup
    Text {
        x: 40; y: 76; width: 104; height: 16
        text: "Remaining From:"
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 149.5; y: 72; width: 117.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 12; y: 0; width: 84; height: 24
            text: root.remainingTray; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }
        Canvas {
            id: chev3
            x: 96; y: 4; width: 16; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.btnInk.toString(); ctx.lineWidth = 1.4
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(5.0, 6.2); ctx.lineTo(8.0, 3.3); ctx.lineTo(11.0, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(5.0, 9.8); ctx.lineTo(8.0, 12.7); ctx.lineTo(11.0, 9.8); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.trayPopupClicked("remaining") }
    }
}
