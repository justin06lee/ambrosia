// PrintColorMatchingPane.qml — macOS 27.3 Print Dialog Color Matching PDE
// Nib: PrintingPrivate.framework/ColorMatchingPDE-view-348x120 (348x120)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 348
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int mode: 0 // 0 = ColorSync, 1 = Vendor Matching
    property string profile: "Automatic"
    property string profileName: "Profile Name"
    property var profiles: ["Automatic", "Other Profiles\u2026"]

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color radioOff: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOn: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"

    component RadioItem: Item {
        property string label: ""
        property bool checked: false
        signal clicked()
        height: 16
        width: 150

        Rectangle {
            id: circle
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.checked ? root.radioOn : root.radioOff
            Rectangle {
                visible: parent.parent.checked
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioDot
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    RadioItem {
        x: 20; y: 20; width: 120
        label: "ColorSync"
        checked: root.mode === 0
        onClicked: root.mode = 0
    }

    RadioItem {
        x: 179.5; y: 20; width: 155
        label: "VENDOR MATCHING"
        checked: root.mode === 1
        onClicked: root.mode = 1
    }

    Text {
        x: 20; y: 52; width: 45; height: 16
        text: "Profile:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        id: profilePop
        x: 71; y: 48; width: 141.5; height: 24; radius: 6
        color: root.btnFill

        Text {
            x: 12; y: 0; width: parent.width - 30; height: parent.height
            text: root.profile
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: popChev
            x: 123; y: 6; width: 10; height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { popChev.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                var idx = (root.profiles.indexOf(root.profile) + 1) % root.profiles.length
                root.profile = root.profiles[idx]
            }
        }
    }

    Text {
        x: 71; y: 84; width: 259; height: 16
        text: root.profileName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
}
