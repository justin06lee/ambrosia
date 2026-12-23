// macOS 27.3 Golden Gate Keychain Access ▸ Add Certificates panel.
// Pixel-matched against macOS 27.3 AddCertificatePanel-win-535x289 (535×289 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 535
    implicitHeight: 289
    width: implicitWidth
    height: implicitHeight

    property string selectedKeychain: "Default"
    property var keychains: ["Default", "login", "System"]

    signal viewCertificatesRequested()
    signal canceled()
    signal added(string keychain)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 277.5
        y: 206
        text: "Keychain:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Keychain popup (x:342 y:202 w:173 h:24)
    Rectangle {
        x: 342
        y: 202
        width: 173
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedKeychain
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            id: kcChev
            x: parent.width - 20
            y: 4
            width: 14
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.2); ctx.lineTo(7.0, 2.7); ctx.lineTo(10.5, 6.2)
                ctx.moveTo(3.5, 9.8); ctx.lineTo(7.0, 13.3); ctx.lineTo(10.5, 9.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { kcChev.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                var idx = root.keychains.indexOf(root.selectedKeychain)
                root.selectedKeychain = root.keychains[(idx + 1) % root.keychains.length]
            }
        }
    }

    // View Certificates (x:20 y:245 w:127 h:24)
    Rectangle {
        x: 20
        y: 245
        width: 127
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "View Certificates"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.viewCertificatesRequested()
        }
    }

    // Cancel (x:343 y:245 w:80 h:24)
    Rectangle {
        x: 343
        y: 245
        width: 80
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // Add (x:435 y:245 w:80 h:24)
    Rectangle {
        x: 435
        y: 245
        width: 80
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Add"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.added(root.selectedKeychain)
        }
    }
}
