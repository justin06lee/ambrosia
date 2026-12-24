// macOS 27.3 Directory Utility Active Directory User Experience tab pane (ADSPanel-UserExperience_t0i0-518x192).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 518
    implicitHeight: 192
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property bool matchNib: false
    property bool createMobileAccount: false
    property bool requireConfirmation: false
    property bool forceLocalHome: false
    property bool useUncPath: matchNib
    property var protocols: ["afp:", "smb:"]
    property int protocolIndex: 0
    property bool customDefaultShell: false
    property string defaultUserShell: ""

    signal optionChanged(string key, var value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    component CheckOpt: Item {
        id: co
        property string label: ""
        property bool checked: false
        property bool enabledOpt: true
        signal toggled(bool next)
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: !co.enabledOpt
                   ? (co.checked
                      ? (root.isDark ? "#3a3939" : "#f0f0f0")
                      : (root.isDark ? "#302f2f" : "#f7f7f7"))
                   : (co.checked
                      ? "#017aff"
                      : (root.isDark ? "#403f3f" : "#ebebeb"))

            Canvas {
                id: tickC
                anchors.fill: parent
                visible: co.checked
                property bool dk: root.isDark
                property bool en: co.enabledOpt
                onDkChanged: requestPaint()
                onEnChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = !en
                        ? (dk ? "#6d6d6d" : "#c3c3c3")
                        : "#ffffff"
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
            font.variableAxes: ({ "opsz": 13 })
            color: !co.enabledOpt
                ? (root.isDark ? "#6d6d6d" : "#c3c3c3")
                : (root.isDark ? "#e3e3e3" : "#343434")
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: co.enabledOpt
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
        enabledOpt: !root.matchNib && root.createMobileAccount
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
        enabledOpt: !root.matchNib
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
        font.variableAxes: ({ "opsz": 13 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 224.5
        y: 106
        width: 77.5
        height: 24
        radius: 6
        color: root.matchNib
            ? (root.isDark ? "#302f2f" : "#f7f7f7")
            : (root.isDark ? "#3b3a3a" : "#efefef")

        Text {
            x: 11.5
            anchors.verticalCenter: parent.verticalCenter
            text: root.matchNib ? "" : root.protocols[root.protocolIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.isDark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: protoChev
            width: 8
            height: 12
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            property bool dk: root.isDark
            property bool nib: root.matchNib
            onDkChanged: requestPaint()
            onNibChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = nib
                    ? (dk ? "#6d6d6d" : "#c3c3c3")
                    : (dk ? "#e5e5e5" : "#262626")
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
        enabledOpt: !root.matchNib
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
        radius: 7.5
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.defaultUserShell
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            selectByMouse: true
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: {
                root.defaultUserShell = text
                root.optionChanged("defaultUserShell", text)
            }
        }
    }
}
