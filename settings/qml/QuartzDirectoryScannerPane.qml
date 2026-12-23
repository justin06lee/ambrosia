// QuartzDirectoryScannerPane.qml — Quartz Composer Directory Scanner inspector pane
// Nib: QuartzComposer.framework/QCDirectoryScannerUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int scanTypeIndex: 0
    property bool scanRecursively: false

    readonly property var scanTypes: ["Images", "Movies", "Compositions"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color winPopupBg: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 17; y: 22
        text: "Scan Directory For:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Item {
        x: 130; y: 20; width: 126; height: 20
        Rectangle { anchors.fill: parent; radius: 5; color: root.winPopupBg }
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: root.scanTypes[root.scanTypeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        Canvas {
            id: dirChev
            width: 10; height: 14
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            Connections {
                target: root
                function onDarkChanged() { dirChev.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronInk
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 5.4); ctx.lineTo(5.0, 2.8); ctx.lineTo(7.6, 5.4)
                ctx.moveTo(2.4, 8.6); ctx.lineTo(5.0, 11.2); ctx.lineTo(7.6, 8.6)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.scanTypeIndex = (root.scanTypeIndex + 1) % root.scanTypes.length
        }
    }

    Item {
        x: 17; y: 53; width: 178; height: 16
        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: root.scanRecursively ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: recChk
                anchors.fill: parent
                visible: root.scanRecursively
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { recChk.requestPaint() }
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
            text: "Scan Directory Recursively"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.scanRecursively = !root.scanRecursively
        }
    }
}
