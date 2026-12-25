// macOS 27 Automator Ask for Servers action options pane — pixel-matched to
// AskforServers main-view-552x100 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 552
    implicitHeight: 100
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property bool allowUrlEntry: false
    property bool directoryServices: false
    property bool fileServers: false
    property bool ftpServers: false
    property bool mediaServers: false
    property bool newsServers: false
    property bool remoteApplications: false
    property bool telnetHosts: false
    property bool webServers: false

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    // Top checkbox: Allow the user to enter a URL in dialog
    Item {
        x: 10
        y: 10
        width: 240
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4.5
            color: root.allowUrlEntry ? (root.dk ? "#434141" : "#dbdbdb") : (root.dk ? "#393838" : "#e6e6e6")
            Canvas {
                id: topTick
                anchors.fill: parent
                visible: root.allowUrlEntry
                property bool dkMode: root.dk
                onDkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2); ctx.lineTo(5.9, 9.7); ctx.lineTo(10.6, 4.3)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onAllowUrlEntryChanged() { topTick.requestPaint() }
                }
            }
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: "Allow the user to enter a URL in dialog"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#dedddd" : "#272727"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.allowUrlEntry = !root.allowUrlEntry
        }
    }

    // Section heading
    Text {
        x: 10
        y: 33
        text: "Show the selected servers in the dialog:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // 4x2 server type checkboxes
    Repeater {
        model: [
            { key: "directoryServices", label: "Directory Services", x: 10, y: 54 },
            { key: "fileServers", label: "File Servers", x: 144, y: 54 },
            { key: "ftpServers", label: "FTP Servers", x: 278, y: 54 },
            { key: "mediaServers", label: "Media Servers", x: 412, y: 54 },
            { key: "newsServers", label: "News Servers", x: 10, y: 76 },
            { key: "remoteApplications", label: "Remote Applications", x: 144, y: 76 },
            { key: "telnetHosts", label: "Telnet Hosts", x: 278, y: 76 },
            { key: "webServers", label: "Web Servers", x: 412, y: 76 }
        ]
        delegate: Item {
            required property var modelData
            x: modelData.x
            y: modelData.y
            width: 130
            height: 14

            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 4.5
                color: root[modelData.key] ? (root.dk ? "#434141" : "#dbdbdb") : (root.dk ? "#393838" : "#e6e6e6")
            }

            Text {
                x: 18.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.dk ? "#dedddd" : "#272727"
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root[modelData.key] = !root[modelData.key]
            }
        }
    }
}
