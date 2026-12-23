// macOS 27.3 Golden Gate Mail Blocked Senders preferences pane — pixel-matched to
// Mail.app PreferencesWindow.storyboardc BlockedList (529x411) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 529
    implicitHeight: 411
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool filteringEnabled: true
    property int blockedAction: 0 // 0 = leave in Inbox, 1 = move to Trash

    signal manageBlockedContacts()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color disabledLabel: dark ? "#616060" : "#b8b8b8"
    readonly property color cbFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbCheckedFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbCheckColor: dark ? "#e3e2e2" : "#212121"
    readonly property color radioDisOnFill: dark ? "#323131" : "#eeeeee"
    readonly property color radioDisOffFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color radioDisDot: dark ? "#616060" : "#b8b8b8"
    readonly property color radioEnOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioEnOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioEnDot: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Enable blocked mail filtering checkbox (20,20 192.5x16)
    Item {
        x: 20
        y: 20
        width: 240
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: root.filteringEnabled ? root.cbCheckedFill : root.cbFill

            Canvas {
                id: blkCbMark
                anchors.fill: parent
                visible: root.filteringEnabled
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbCheckColor
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.3)
                    ctx.lineTo(6.9, 11.0)
                    ctx.lineTo(11.9, 5.0)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { blkCbMark.requestPaint() }
                    function onFilteringEnabledChanged() { blkCbMark.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Enable blocked mail filtering"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.filteringEnabled = !root.filteringEnabled
        }
    }

    Text {
        x: 20
        y: 56
        width: 280
        height: 16
        text: "When email from blocked address arrives:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Radio 0: Mark as blocked mail, but leave it in my Inbox (32,80 295.5x16)
    Item {
        x: 32
        y: 80
        width: 310
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: {
                if (root.blockedAction === 0)
                    return root.filteringEnabled ? root.radioEnOnFill : root.radioDisOnFill
                return root.filteringEnabled ? root.radioEnOffFill : root.radioDisOffFill
            }

            Rectangle {
                visible: root.blockedAction === 0
                x: 5.5
                y: 5.5
                width: 5
                height: 5
                radius: 2.5
                color: root.filteringEnabled ? root.radioEnDot : root.radioDisDot
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Mark as blocked mail, but leave it in my Inbox"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.filteringEnabled ? root.labelColor : root.disabledLabel
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.filteringEnabled
            onClicked: root.blockedAction = 0
        }
    }

    // Radio 1: Move it to the Trash (32,102 142.5x16)
    Item {
        x: 32
        y: 102
        width: 200
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: {
                if (root.blockedAction === 1)
                    return root.filteringEnabled ? root.radioEnOnFill : root.radioDisOnFill
                return root.filteringEnabled ? root.radioEnOffFill : root.radioDisOffFill
            }

            Rectangle {
                visible: root.blockedAction === 1
                x: 5.5
                y: 5.5
                width: 5
                height: 5
                radius: 2.5
                color: root.filteringEnabled ? root.radioEnDot : root.radioDisDot
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Move it to the Trash"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.filteringEnabled ? root.labelColor : root.disabledLabel
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.filteringEnabled
            onClicked: root.blockedAction = 1
        }
    }

    // Manage Blocked Contacts button (20,138 182.5x24, r: 6)
    Rectangle {
        x: 20
        y: 138
        width: 182.5
        height: 24
        radius: 6
        color: mgrMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Manage Blocked Contacts"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: mgrMa
            anchors.fill: parent
            onClicked: root.manageBlockedContacts()
        }
    }

    // Help ? circular button (485,371 24x24, r: 12)
    Rectangle {
        x: 485
        y: 371
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            color: root.btnText
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }
}
