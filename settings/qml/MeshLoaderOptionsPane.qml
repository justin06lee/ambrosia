import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 471
    implicitHeight: 376
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property bool scaleToUnitCube: false
    property bool extractAllMeshes: false
    property string rootSegment: matchNib ? "4~CdCmugBr-WBxc_2pj5nk9c3-PEY7DtTuWhCWf48" : "Ambrosia"
    property string midSegment: matchNib ? "path" : "Models"
    property string leafSegment: matchNib ? "to" : "Scene.dae"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color boxBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color chkOffBg: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOnBg: dark ? "#4c4b4b" : "#d4d4d4"
    readonly property color chkGlyph: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color pathText: dark ? "#9a9a9a" : "#707070"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Group box title (27, 0, 80.6, 14)
    Text {
        x: 27
        y: 0
        width: 100
        height: 14
        text: "Mesh Options"
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    // Grouped card (20, 12, 431, 61)
    Rectangle {
        x: 20
        y: 12
        width: 431
        height: 61
        radius: 10
        color: root.boxBg
    }

    component MeshCheckRow: Item {
        id: mrow
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 37
        width: 160
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: mrow.checked ? root.chkOnBg : root.chkOffBg

            Canvas {
                id: mChk
                anchors.fill: parent
                visible: mrow.checked
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.chkGlyph
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { mChk.requestPaint() }
                }
                Component.onCompleted: requestPaint()
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            text: mrow.label
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: mrow.toggled()
        }
    }

    MeshCheckRow {
        y: 23
        checked: root.scaleToUnitCube
        label: "Scale to Unit Cube"
        onToggled: root.scaleToUnitCube = !root.scaleToUnitCube
    }

    MeshCheckRow {
        y: 45
        checked: root.extractAllMeshes
        label: "Extract All Meshes"
        onToggled: root.extractAllMeshes = !root.extractAllMeshes
    }

    // Path breadcrumb bar (20, 336, 407, 20)
    Row {
        x: 26
        y: 339
        spacing: 5

        // Original Ambrosia tiny workstation badge (13x13)
        Canvas {
            id: hostIcon
            width: 13
            height: 13
            anchors.verticalCenter: parent.verticalCenter
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = "#b8bcc0"
                ctx.beginPath()
                ctx.roundedRect(1.5, 1.0, 10.0, 11.0, 1.5, 1.5)
                ctx.fill()
                ctx.fillStyle = "#484c50"
                ctx.fillRect(3.0, 2.5, 7.0, 5.0)
            }
            Component.onCompleted: requestPaint()
        }

        Text {
            text: root.rootSegment
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.pathText
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: "›"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.pathText
            anchors.verticalCenter: parent.verticalCenter
        }

        // Original Ambrosia tiny document icon
        Canvas {
            width: 11; height: 13
            anchors.verticalCenter: parent.verticalCenter
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = "#e8e8e8"
                ctx.beginPath()
                ctx.moveTo(1, 1); ctx.lineTo(7, 1); ctx.lineTo(10, 4); ctx.lineTo(10, 12); ctx.lineTo(1, 12); ctx.closePath()
                ctx.fill()
                ctx.fillStyle = "#b8b8b8"
                ctx.beginPath()
                ctx.moveTo(7, 1); ctx.lineTo(7, 4); ctx.lineTo(10, 4); ctx.closePath()
                ctx.fill()
            }
            Component.onCompleted: requestPaint()
        }

        Text {
            text: root.midSegment
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.pathText
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: "›"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.pathText
            anchors.verticalCenter: parent.verticalCenter
        }

        Canvas {
            width: 11; height: 13
            anchors.verticalCenter: parent.verticalCenter
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = "#e8e8e8"
                ctx.beginPath()
                ctx.moveTo(1, 1); ctx.lineTo(7, 1); ctx.lineTo(10, 4); ctx.lineTo(10, 12); ctx.lineTo(1, 12); ctx.closePath()
                ctx.fill()
                ctx.fillStyle = "#b8b8b8"
                ctx.beginPath()
                ctx.moveTo(7, 1); ctx.lineTo(7, 4); ctx.lineTo(10, 4); ctx.closePath()
                ctx.fill()
            }
            Component.onCompleted: requestPaint()
        }

        Text {
            text: root.leafSegment
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.pathText
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
