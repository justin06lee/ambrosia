import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate PrintingUI.bundle/PMPrintPanel.nib (533x800).
Item {
    id: root
    implicitWidth: 533
    implicitHeight: 800
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property bool pdfEnabled: false
    property bool printEnabled: false
    property string pdfText: "PDF"
    property string cancelText: "Cancel"
    property string printText: "Print"
    signal helpClicked()
    signal pdfClicked()
    signal pdfMenuClicked()
    signal cancelClicked()
    signal printClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disBtnFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disBtnInk: dark ? "#616060" : "#b6b6b6"
    readonly property color disPdfInk: dark ? "#676666" : "#aeaeae"
    readonly property color comboDiv: dark ? "#646363" : "#b4b4b4"

    onDarkChanged: pdfChevron.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Footer bar (y=736..800)
    Rectangle {
        x: 20; y: 756; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "?"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    // Split PDF combo button (x=56, y=756, w=66, h=24)
    Rectangle {
        x: 56; y: 756; width: 66; height: 24; radius: 6
        color: root.btnFill

        Text {
            x: 0; y: 0; width: 49; height: 24
            text: root.pdfText
            color: root.pdfEnabled ? root.btnInk : root.disPdfInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 49; y: 4; width: 1; height: 16
            color: root.comboDiv
        }

        Canvas {
            id: pdfChevron
            x: 50; y: 0; width: 16; height: 24
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.btnInk.toString()
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.2, 10.2)
                ctx.lineTo(7.8, 13.8)
                ctx.lineTo(11.4, 10.2)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0; y: 0; width: 49; height: 24
            cursorShape: root.pdfEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: if (root.pdfEnabled) root.pdfClicked()
        }
        MouseArea {
            x: 49; y: 0; width: 17; height: 24
            cursorShape: Qt.PointingHandCursor
            onClicked: root.pdfMenuClicked()
        }
    }

    Rectangle {
        x: 361; y: 756; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.cancelText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 443; y: 756; width: 70; height: 24; radius: 6
        color: root.printEnabled ? root.btnFill : root.disBtnFill
        Text {
            anchors.fill: parent; text: root.printText
            color: root.printEnabled ? root.btnInk : root.disBtnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: root.printEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: if (root.printEnabled) root.printClicked()
        }
    }
}
