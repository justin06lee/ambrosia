import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: "iPad"
    property string warrantyTitle: root.deviceName + " Warranty Information"
    property string warrantySubtitle: "Review and accept the terms of the " + root.deviceName + " Warranty Information before using your new " + root.deviceName + "."
    property string warrantyBody: ""
    property bool agreed: true

    signal cancelClicked()
    signal saveClicked()
    signal continueClicked()

    implicitWidth: 470
    implicitHeight: 475
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color wellColor: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color sepColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component ActionButton: Rectangle {
        property string label: ""
        signal clicked()
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.clicked() }
    }

    Text {
        x: 38; y: 24; width: 394; height: 28
        verticalAlignment: Text.AlignVCenter
        text: root.warrantyTitle
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 24
        renderType: Text.NativeRendering
    }

    Text {
        x: 38; y: 64; width: 392; height: 38
        wrapMode: Text.WordWrap
        text: root.warrantySubtitle
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 15
        renderType: Text.NativeRendering
    }

    Rectangle { x: 20; y: 131.5; width: 430; height: 1; color: root.sepColor }

    Rectangle {
        x: 50; y: 133; width: 370; height: 232.5
        color: root.wellColor
        clip: true
        Text {
            anchors.fill: parent
            anchors.margins: 12
            visible: !root.matchNib && root.warrantyBody.length > 0
            text: root.warrantyBody
            wrapMode: Text.WordWrap
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 12
            renderType: Text.NativeRendering
        }
    }

    Rectangle { x: 20; y: 365.5; width: 430; height: 1; color: root.sepColor }
    Rectangle { visible: root.dark; x: 50; y: 365.5; width: 370; height: 0.5; color: "#393939" }

    Item {
        x: 48; y: 387; width: 356; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.agreed ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: root.agreed
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.7, 11.2)
                    ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; width: parent.width - 22; height: 16
            verticalAlignment: Text.AlignVCenter
            text: "I have read and agree to the " + root.deviceName + " Warranty Information."
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.agreed = !root.agreed }
    }

    Rectangle { x: 40; y: 409.5; width: 390; height: 1; color: root.sepColor }

    ActionButton { x: 40; y: 431; width: 66; label: "Cancel"; onClicked: root.cancelClicked() }
    ActionButton { x: 114; y: 431; width: 66; label: "Save"; onClicked: root.saveClicked() }
    ActionButton { x: 351.5; y: 431; width: 78.5; label: "Continue"; onClicked: root.continueClicked() }
}
