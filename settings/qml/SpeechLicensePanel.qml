import QtQuick
import Ambrosia

// macOS 27.3 DictationServices.framework SOUserLicensePanel.nib (599x453):
// Speech & dictation software license viewer panel with top segment pill, scrollable license well, and Done button.
Item {
    id: root
    implicitWidth: 599
    implicitHeight: 453

    property bool dark: Theme.dark
    property bool matchNib: false

    property string licenseText: ""

    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color segBg: dark ? "#303030" : "#ebebeb"
    readonly property color scrollBorder: dark ? "#3a3939" : "#e5e5e5"
    readonly property color wellBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color scrollerBg: dark ? "#242222" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered license ScrollView well (x=20, y=30, w=559, h=359)
    Rectangle {
        x: 20
        y: 30
        width: 559
        height: 359
        color: root.wellBg
        border.width: 1
        border.color: root.scrollBorder

        Rectangle {
            x: 541
            y: 1
            width: 17
            height: 357
            color: root.scrollerBg
        }

        Text {
            visible: root.licenseText.length > 0
            x: 8
            y: 18
            width: 526
            height: 332
            clip: true
            text: root.licenseText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }

    // Top centered NSSegmentedControl pill (x=269.5, y=20, w=60, h=24, r=6)
    Canvas {
        x: 269.5
        y: 20
        width: 60
        height: 24
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()
            ctx.beginPath()
            ctx.roundedRect(0, 0, 60, 24, 6, 6)
            ctx.clip()
            ctx.fillStyle = isDark ? "#353333" : "#ebebeb"
            ctx.fillRect(0, 0, 60, 10)
            ctx.fillStyle = isDark ? "#303030" : "#ebebeb"
            ctx.fillRect(0, 10, 60, 14)
            ctx.restore()
        }
    }

    // Done button (x=495, y=409, w=84, h=24)
    Rectangle {
        x: 495
        y: 409
        width: 84
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
