import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string volumeName: ""
    property string sizeOption: "5 MB"
    property bool encryptImage: false
    property string saveAsName: ""
    property string saveDirectory: ""
    property string whenDoneOption: "Unmount and return the image file"

    implicitWidth: 550
    implicitHeight: 125
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component PopupBtn: Rectangle {
        property string label: ""
        height: 20
        radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
            elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 8; height: 12
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(1.5, 4.4); ctx.lineTo(4.0, 2.0); ctx.lineTo(6.5, 4.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(1.5, 7.6); ctx.lineTo(4.0, 10.0); ctx.lineTo(6.5, 7.6); ctx.stroke()
            }
        }
    }

    // Row 1: Volume name
    Text {
        x: 8; y: 13; width: 78; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Volume name:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    Rectangle {
        x: 91; y: 9; width: 450; height: 23; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.volumeName
                onTextEdited: root.volumeName = text
                color: root.primaryText
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
                clip: true
            }
        }
    }

    // Row 2: Size + Encrypt
    Text {
        x: 8; y: 38; width: 78; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Size:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    PopupBtn {
        x: 92; y: 39; width: 375
        label: root.sizeOption
    }
    Item {
        x: 475; y: 38; width: 65; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.encryptImage ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: root.encryptImage
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(5.8, 9.8); ctx.lineTo(10.4, 4.3); ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 0; width: 47; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Encrypt"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.encryptImage = !root.encryptImage
        }
    }

    // Row 3: Save as + in:
    Text {
        x: 8; y: 70; width: 78; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Save as:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    Rectangle {
        x: 91; y: 65; width: 213; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.saveAsName
                onTextEdited: root.saveAsName = text
                color: root.primaryText
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
                clip: true
            }
        }
    }
    Text {
        x: 321; y: 70; width: 17; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "in:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    PopupBtn {
        x: 344; y: 67; width: 196
        label: root.saveDirectory
    }

    // Row 4: When done
    Text {
        x: 8; y: 99; width: 78; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "When done:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    PopupBtn {
        x: 92; y: 96; width: 448
        label: root.whenDoneOption
    }
}
