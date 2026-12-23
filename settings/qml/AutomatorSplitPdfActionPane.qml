import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string saveDirectory: ""
    property int fileNameMode: 0
    property string customFileName: ""
    property bool replaceExisting: false

    implicitWidth: 527
    implicitHeight: 111
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color boxFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color boxRadioOff: root.dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color boxRadioOn: root.dark ? "#484646" : "#d5d5d5"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color boxFieldRim: root.dark ? "#3f3d3d" : "#d2d2d2"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component RadioRow: Item {
        property bool selected: false
        property string label: ""
        signal chosen()
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: parent.selected ? root.boxRadioOn : root.boxRadioOff
            Rectangle {
                anchors.centerIn: parent
                width: 5; height: 5; radius: 2.5
                visible: parent.parent.selected
                color: root.checkTick
            }
        }
        Text {
            x: 18; y: 0; width: parent.width - 18; height: 14
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.chosen() }
    }

    Text {
        x: 10; y: 15; width: 86; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Save Output to:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    Rectangle {
        x: 99; y: 12; width: 259; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: root.saveDirectory
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering; elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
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

    Text {
        x: 18; y: 42; width: 99.4; height: 14
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "Output File Name"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    Rectangle {
        x: 11; y: 54; width: 352; height: 47; radius: 12
        color: root.boxFill
    }

    RadioRow {
        x: 25; y: 64; width: 128
        selected: root.fileNameMode === 0
        label: "Same as Input Name"
        onChosen: root.fileNameMode = 0
    }
    RadioRow {
        x: 25; y: 80; width: 128
        selected: root.fileNameMode === 1
        label: "Custom Name"
        onChosen: root.fileNameMode = 1
    }

    Rectangle {
        x: 155; y: 71; width: 202; height: 24; radius: 7
        color: root.boxFieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.customFileName
                onTextEdited: root.customFileName = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    Item {
        x: 372; y: 70.5; width: 145; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.replaceExisting ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: root.replaceExisting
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
            x: 18; y: 0; width: 127; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Replace Existing Files"
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.replaceExisting = !root.replaceExisting }
    }
}
