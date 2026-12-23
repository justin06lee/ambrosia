import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string saveDirectory: ""
    property string outputFileName: ""
    property bool replaceExisting: false
    property int pageSizingMode: 0
    property string customWidth: ""
    property string customHeight: ""

    implicitWidth: 500
    implicitHeight: 131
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
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"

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
            color: parent.selected ? root.checkOn : root.checkOff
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
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.chosen() }
    }

    Text {
        x: 22; y: 15; width: 97; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Save Output to:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 126; y: 12; width: 214; height: 20; radius: 5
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
        x: 22; y: 36; width: 97; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Output File Name:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 125; y: 31; width: 216; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.outputFileName
                onTextEdited: root.outputFileName = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }
    // Shared 1pt seam where field top rim composites over popup bottom
    Rectangle {
        x: 131; y: 31; width: 204; height: 1
        color: root.dark ? "#484646" : "#c8c8c8"
    }

    Item {
        x: 348; y: 36; width: 140; height: 14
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
            x: 18; y: 0; width: 122; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Replace Existing Files"
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.replaceExisting = !root.replaceExisting }
    }

    Rectangle {
        x: 14; y: 57.5; width: 474; height: 1
        color: root.ruleColor
    }

    RadioRow { x: 12; y: 69;  width: 175; selected: root.pageSizingMode === 0; label: "Size Each Page to Fit";      onChosen: root.pageSizingMode = 0 }
    RadioRow { x: 12; y: 85;  width: 175; selected: root.pageSizingMode === 1; label: "Make All Pages the Same Size"; onChosen: root.pageSizingMode = 1 }
    RadioRow { x: 12; y: 101; width: 175; selected: root.pageSizingMode === 2; label: "Make All Pages this Size:";    onChosen: root.pageSizingMode = 2 }

    Text {
        x: 187; y: 100; width: 34.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "width:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 224.5; y: 95; width: 52; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.customWidth
                onTextEdited: root.customWidth = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    Text {
        x: 280.5; y: 100; width: 38.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "height:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 322; y: 95; width: 52; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.customHeight
                onTextEdited: root.customHeight = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    Text {
        x: 380; y: 100; width: 40; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "points"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
}
