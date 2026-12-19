// macOS 26 Directory Utility Active Directory User Experience tab pane (ADSPanel-UserExperience_t0i0-518x192).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 518
    implicitHeight: 192

    property bool isDark: Theme.dark
    property bool createMobileAccount: false
    property bool requireConfirmation: false
    property bool forceLocalHome: false
    property bool useUncPath: false
    property var protocols: ["afp:", "smb:"]
    property int protocolIndex: 0
    property bool customDefaultShell: false
    property string defaultUserShell: ""

    signal optionChanged(string key, var value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    component CheckOpt: Item {
        id: co
        property string label: ""
        property bool checked: false
        signal toggled(bool next)
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: co.checked
                   ? (root.isDark ? "#484848" : "#e2e2e2")
                   : (root.isDark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: tickC
                anchors.fill: parent
                visible: co.checked
                property bool dk: root.isDark
                onDkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = dk ? "#efefef" : "#222222"
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0.5
            text: co.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fbfbfb" : "#000000"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: co.toggled(!co.checked)
        }
    }

    CheckOpt {
        x: 20; y: 10; width: 220
        label: "Create mobile account at login"
        checked: root.createMobileAccount
        onToggled: function(next) {
            root.createMobileAccount = next
            root.optionChanged("createMobileAccount", next)
        }
    }

    CheckOpt {
        x: 40; y: 34; width: 370
        label: "Require confirmation before creating a mobile account"
        checked: root.requireConfirmation
        onToggled: function(next) {
            root.requireConfirmation = next
            root.optionChanged("requireConfirmation", next)
        }
    }

    CheckOpt {
        x: 20; y: 58; width: 300
        label: "Force local home directory on startup disk"
        checked: root.forceLocalHome
        onToggled: function(next) {
            root.forceLocalHome = next
            root.optionChanged("forceLocalHome", next)
        }
    }

    CheckOpt {
        x: 20; y: 82; width: 450
        label: "Use UNC path from Active Directory to derive network home location"
        checked: root.useUncPath
        onToggled: function(next) {
            root.useUncPath = next
            root.optionChanged("useUncPath", next)
        }
    }

    Text {
        x: 40.5
        y: 110
        text: "Network protocol to be used:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 224.5
        y: 106
        width: 77.5
        height: 24
        radius: 6
        color: root.isDark ? "#363636" : "#efefef"

        Text {
            x: 11.5
            anchors.verticalCenter: parent.verticalCenter
            text: root.protocols[root.protocolIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        Canvas {
            id: protoChev
            width: 8
            height: 12
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = dk ? "#e6e6e6" : "#1f1f1f"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5); ctx.lineTo(4, 2); ctx.lineTo(6.5, 4.5)
                ctx.moveTo(1.5, 7.5); ctx.lineTo(4, 10); ctx.lineTo(6.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.protocolIndex = (root.protocolIndex + 1) % root.protocols.length
                root.optionChanged("protocolIndex", root.protocolIndex)
            }
        }
    }

    CheckOpt {
        x: 20; y: 140; width: 136
        label: "Default user shell:"
        checked: root.customDefaultShell
        onToggled: function(next) {
            root.customDefaultShell = next
            root.optionChanged("customDefaultShell", next)
        }
    }

    Rectangle {
        x: 158.5
        y: 135
        width: 144.5
        height: 26
        radius: 6
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.defaultUserShell
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fbfbfb" : "#000000"
            selectByMouse: true
            clip: true
            renderType: Text.QtRendering
            onTextEdited: {
                root.defaultUserShell = text
                root.optionChanged("defaultUserShell", text)
            }
        }
    }
}
