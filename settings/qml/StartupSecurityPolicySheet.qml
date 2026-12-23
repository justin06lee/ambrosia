// StartupSecurityPolicySheet.qml — macOS 27.3 Startup Disk Security Policy sheet
// Nib: StartupDisk.appex/SDSecurityPolicyViewController.nib (567x370)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 567
    implicitHeight: 370
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property int selectedPolicy: matchNib ? -1 : 0
    property bool reducedKextUser: true
    property bool reducedKextRemote: true
    property bool permissiveKextUser: true
    property bool permissiveKextRemote: true

    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color checkTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color markColor: dark ? "#e7e7e7" : "#2c2c2c"

    color: bgColor

    component RadioRow: Item {
        id: rr
        property string label: ""
        property bool checked: false
        signal clicked()
        width: 527; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: rr.checked ? root.radioOnFill : root.radioOffFill
            Rectangle {
                visible: rr.checked
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.markColor
            }
        }
        Text {
            x: 22; y: 0
            text: rr.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: rr.clicked()
        }
    }

    component CheckRow: Item {
        id: cr
        property string label: ""
        property bool checked: true
        signal toggled()
        width: 507; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: cr.checked ? root.chkOnFill : root.chkOffFill
            Canvas {
                anchors.fill: parent
                visible: cr.checked
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.markColor
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0
            text: cr.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: cr.toggled()
        }
    }

    // Header
    Text {
        x: 18; y: 20
        text: root.matchNib ? "<< do not localize >>" : "Security Policy"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
    }

    // Full Security
    RadioRow {
        x: 20; y: 44
        label: "Full Security"
        checked: root.selectedPolicy === 0
        onClicked: root.selectedPolicy = 0
    }
    Text {
        x: 38; y: 68; width: 511
        text: root.matchNib
              ? "Ensures that only your current OS, or signed operating system software currently trusted by Apple, can run. This mode requires a network connection at software installation time."
              : "Ensures that only your current OS, or signed operating system software currently trusted, can run. This mode requires a network connection at software installation time."
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    // Reduced Security
    RadioRow {
        x: 20; y: 115
        label: "Reduced Security"
        checked: root.selectedPolicy === 1
        onClicked: root.selectedPolicy = 1
    }
    Text {
        x: 38; y: 139; width: 511
        text: root.matchNib
              ? "Allows any version of signed operating system software ever trusted by Apple to run."
              : "Allows any version of signed operating system software ever trusted to run."
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        color: root.labelColor
    }
    CheckRow {
        x: 40; y: 161
        label: "Allow user management of kernel extensions from identified developers"
        checked: root.reducedKextUser
        onToggled: root.reducedKextUser = !root.reducedKextUser
    }
    CheckRow {
        x: 40; y: 185
        label: "Allow remote management of kernel extensions and automatic software updates"
        checked: root.reducedKextRemote
        onToggled: root.reducedKextRemote = !root.reducedKextRemote
    }

    // Permissive Security
    RadioRow {
        x: 20; y: 220
        label: "Permissive Security"
        checked: root.selectedPolicy === 2
        onClicked: root.selectedPolicy = 2
    }
    Text {
        x: 38; y: 244; width: 511
        text: "Does not enforce any requirements on the bootable OS."
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        color: root.labelColor
    }
    CheckRow {
        x: 40; y: 266
        label: "Allow user management of kernel extensions from identified developers"
        checked: root.permissiveKextUser
        onToggled: root.permissiveKextUser = !root.permissiveKextUser
    }
    CheckRow {
        x: 40; y: 290
        label: "Allow remote management of kernel extensions and automatic software updates"
        checked: root.permissiveKextRemote
        onToggled: root.permissiveKextRemote = !root.permissiveKextRemote
    }

    // Bottom buttons
    Rectangle {
        x: 399; y: 326; width: 66; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 477; y: 326; width: 70; height: 24; radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
