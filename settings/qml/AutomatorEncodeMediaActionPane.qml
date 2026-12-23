import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string encodeSetting: "H.264 480p"
    property bool preserveTransparency: true
    property string formatText: "H.264"
    property string resolutionText: "up to 640 x 480"
    property string destinationPath: ""
    property bool sameAsSource: true
    property bool deleteSource: true

    implicitWidth: 670
    implicitHeight: 201
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"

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

    component CheckBoxRow: Item {
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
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
            x: 18; y: 0; width: parent.width - 18; height: 14
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    // Setting
    Text {
        x: 18; y: 15; width: 65; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Setting:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    PopupBtn {
        x: 91; y: 12; width: 129.5
        label: root.encodeSetting
    }
    CheckBoxRow {
        x: 228.5; y: 15; width: 150
        checked: root.preserveTransparency
        label: "Preserve Transparency"
        onToggled: root.preserveTransparency = !root.preserveTransparency
    }

    // Format
    Text {
        x: 18; y: 40; width: 65; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Format:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    Text {
        x: 91; y: 40; width: 120; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.formatText
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    // Resolution
    Text {
        x: 18; y: 62; width: 65; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Resolution:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    Text {
        x: 91; y: 62; width: 180; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.resolutionText
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    // Destination
    Text {
        x: 18; y: 87; width: 65; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Destination:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    PopupBtn {
        x: 91; y: 84; width: 49.5
        label: root.destinationPath
    }
    CheckBoxRow {
        x: 148.5; y: 87; width: 140
        checked: root.sameAsSource
        label: "Same as source file"
        onToggled: root.sameAsSource = !root.sameAsSource
    }

    // Delete source files after processing
    CheckBoxRow {
        x: 91; y: 120; width: 220
        checked: root.deleteSource
        label: "Delete source files after processing"
        onToggled: root.deleteSource = !root.deleteSource
    }
}
