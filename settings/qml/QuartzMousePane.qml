// QuartzMousePane.qml — Quartz Composer Mouse inspector pane
// Nib: QuartzComposer.framework/QCMouseUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool integrateScrolling: true
    property bool exposeMultitouch: true
    property bool integrateRotation: true
    property bool integrateMagnification: true

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color cardCbOffBg: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color cardCbOnBg: dark ? "#484646" : "#d5d5d5"
    readonly property color cardCbDisBg: dark ? "#333232" : "#ededed"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color disLabelText: dark ? "#6b6a6a" : "#b0b0b0"

    component CheckRow: Item {
        id: chk
        property string label: ""
        property bool checked: false
        property bool onCard: false
        property bool active: true
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: !chk.active ? root.cardCbDisBg
                 : (chk.checked ? (chk.onCard ? root.cardCbOnBg : root.cbOnBg) : (chk.onCard ? root.cardCbOffBg : root.cbOffBg))
            Canvas {
                id: tickCanvas
                anchors.fill: parent
                visible: chk.checked
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { tickCanvas.requestPaint() }
                }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2)
                    ctx.lineTo(5.9, 9.9)
                    ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 1
            text: chk.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: chk.active ? root.labelText : root.disLabelText
        }
        MouseArea {
            anchors.fill: parent
            enabled: chk.active
            onClicked: chk.toggled()
        }
    }

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Integrate scrolling + Card 1 (17, 42, 253x153)
    CheckRow {
        x: 17; y: 18; width: 119
        label: "Integrate scrolling"
        checked: root.integrateScrolling
        onToggled: root.integrateScrolling = !root.integrateScrolling
    }
    Rectangle {
        x: 17; y: 42; width: 253; height: 153; radius: 10
        color: root.cardBg
        Text {
            x: 13; y: 11; width: 223
            text: "The mouse patch can output the raw speed received from the input device or the net distance. Choosing Integrate also adds an input to reset the distance in each direction and an input to control the scaling factor.\n\nNote that the Z Scroll output is typically zero."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }

    // Expose Multitouch Gestures + Card 2 (17, 240, 254x106)
    CheckRow {
        x: 17; y: 214; width: 171
        label: "Expose Multitouch Gestures"
        checked: root.exposeMultitouch
        onToggled: root.exposeMultitouch = !root.exposeMultitouch
    }
    Rectangle {
        x: 17; y: 240; width: 254; height: 106; radius: 10
        color: root.cardBg
        Text {
            x: 13; y: 11; width: 223
            text: "Multitouch gestures are only available on supported hardware."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
        CheckRow {
            x: 13; y: 51; width: 171
            onCard: true
            active: root.exposeMultitouch
            label: "Integrate Rotation"
            checked: root.integrateRotation
            onToggled: root.integrateRotation = !root.integrateRotation
        }
        CheckRow {
            x: 13; y: 73; width: 171
            onCard: true
            active: root.exposeMultitouch
            label: "Integrate Magnification"
            checked: root.integrateMagnification
            onToggled: root.integrateMagnification = !root.integrateMagnification
        }
    }
}
