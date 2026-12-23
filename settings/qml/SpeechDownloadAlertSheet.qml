import QtQuick
import Ambrosia

// macOS 27.3 DictationServices.framework SOExternalClientDownloadAlert.nib (496x145):
// Speech recognition language download confirmation alert with Don't ask again, Cancel, and Download Now.
Item {
    id: root
    implicitWidth: 496
    implicitHeight: 145

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "<<DO NOT LOCALIZE>>" : "Download offline speech recognition data?"
    property string detailText: matchNib
        ? "<<DO NOT LOCALIZE>>"
        : "Additional speech data is required to process dictation requests offline."
    property bool dontAskAgain: true

    signal cancelClicked()
    signal downloadNowClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 110
        y: 20
        width: 340
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    Text {
        x: 110
        y: 44
        width: 340
        text: root.detailText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
    }

    // Don't ask me again checkbox (x=110, y=69)
    Item {
        x: 110
        y: 69
        width: 180
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.dontAskAgain ? root.checkOnBg : root.checkOffBg

            Canvas {
                anchors.fill: parent
                visible: root.dontAskAgain
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Don\u2019t ask me again"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.dontAskAgain = !root.dontAskAgain
        }
    }

    // Cancel button (x=277, y=102.5, w=72, h=24)
    Rectangle {
        x: 277
        y: 102.5
        width: 72
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // Download Now button (x=361, y=102.5, w=115, h=24)
    Rectangle {
        x: 361
        y: 102.5
        width: 115
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Download Now"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.downloadNowClicked()
        }
    }
}
