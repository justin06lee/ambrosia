import QtQuick
import Ambrosia

// HID Input device & element inspector pane (macOS 27.3 QCHIDInputUI, 400x400).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string selectedDevice: "Item1"
    property bool exclusiveAccess: false

    implicitWidth: 400
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlOnBg: root.dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"
    readonly property color wellEven: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellOdd: root.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color boxBg: root.dark ? "#2b2929" : "#f7f7f7"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Device popup (x=17, y=19, w=366, h=22)
    Rectangle {
        x: 17
        y: 19
        width: 366
        height: 22
        radius: 5
        color: root.ctrlBg

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedDevice
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 12
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.6); ctx.lineTo(4.5, 2.2); ctx.lineTo(7.0, 4.6)
                ctx.moveTo(2.0, 7.4); ctx.lineTo(4.5, 9.8); ctx.lineTo(7.0, 7.4)
                ctx.stroke()
            }
        }
    }

    // Bordered striped HID elements table (x=20, y=45, w=360, h=226)
    Item {
        x: 20
        y: 45
        width: 360
        height: 226

        Rectangle {
            anchors.fill: parent
            color: root.wellEven
            border.width: 1
            border.color: root.wellBorder
        }

        Item {
            x: 1
            y: 1
            width: 345
            height: 224
            clip: true

            Repeater {
                model: 14
                delegate: Rectangle {
                    x: 0
                    y: index * 16
                    width: 345
                    height: 16
                    color: (index % 2 === 1) ? root.wellOdd : root.wellEven
                }
            }
        }
    }

    // Exclusive Access checkbox (x=17, y=286)
    Item {
        x: 17
        y: 286
        width: 191
        height: 16

        Canvas {
            x: 0
            y: 1
            width: 14
            height: 14
            property bool cChecked: root.exclusiveAccess
            property bool cDark: root.dark
            onCCheckedChanged: requestPaint()
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.beginPath()
                ctx.roundedRect(0, 0, 14, 14, 3.5, 3.5)
                ctx.fillStyle = cChecked ? root.ctrlOnBg : root.ctrlOffBg
                ctx.fill()
                if (cChecked) {
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.3)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 19
            y: 1
            text: "Exclusive Access"
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.exclusiveAccess = !root.exclusiveAccess
        }
    }

    // Rounded info card (x=17, y=310, w=366, h=74, r=10)
    Rectangle {
        x: 17
        y: 310
        width: 366
        height: 74
        radius: 10
        color: root.boxBg

        Text {
            x: 15
            y: 11
            width: 332
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            text: root.matchNib
                  ? "If enabled and allowed by the selected HID device, this patch has exclusive access to the device and prevents other clients  from using it."
                  : "If enabled and allowed by the selected HID device, this patch has exclusive access to the device and prevents other clients from using it."
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 11
        }
    }
}
