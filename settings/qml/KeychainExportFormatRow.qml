// KeychainExportFormatRow — macOS 27.3 Golden Gate MasterView-view-545x56
// Keychain Access export accessory bar with File Format popup ("Certificate (.cer)").
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 545
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var formats: ["Certificate (.cer)", "Privacy Enhanced Mail (.pem)", "Personal Information Exchange (.p12)"]
    property int currentIndex: 0
    signal formatChanged(int index, string name)

    onDarkChanged: expChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 70; y: 20
        text: "File Format:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#e5e5e5" : "#242424"
    }

    Rectangle {
        x: 147.5; y: 16; width: 292; height: 24; radius: 6
        color: popArea.pressed
            ? (root.dark ? "#4a4949" : "#dfdfdf")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.formats[root.currentIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#303030"
        }

        Canvas {
            id: expChev
            x: parent.width - 17; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e5e5e5" : "#303030"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.5); ctx.lineTo(5.5, 1.5); ctx.lineTo(8.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.5, 7.5); ctx.lineTo(5.5, 10.5); ctx.lineTo(8.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.formats.length
                root.formatChanged(root.currentIndex, root.formats[root.currentIndex])
            }
        }
    }
}
