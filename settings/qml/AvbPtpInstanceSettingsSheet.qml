// AvbPtpInstanceSettingsSheet.qml — macOS 27.3 AVB PTP Instance settings sheet
// Nib: AVB Configuration.app/AACManagementPTPInstanceInfoWindowController.nib (462x258)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 462
    implicitHeight: 258
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool instanceEnabled: true
    property bool applyInstanceEnabled: true
    property alias priority1: p1Input.text
    property bool applyPriority1: true
    property alias priority2: p2Input.text
    property bool applyPriority2: true
    property alias domainNumber: domInput.text
    property bool applyDomainNumber: true
    property bool extPortConfigEnabled: true
    property bool applyExtPortConfig: true
    property bool slaveOnly: true
    property bool applySlaveOnly: true

    readonly property bool anyApply: applyInstanceEnabled || applyPriority1 || applyPriority2 || applyDomainNumber || applyExtPortConfig || applySlaveOnly

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: dark ? "#dedddd" : "#272727"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnDisFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color btnDisInk: dark ? "#5a5959" : "#bdbdbd"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    component PtpCheck: Item {
        id: chkItem
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: chkItem.checked ? root.cbOnFill : root.cbOffFill
            Canvas {
                id: chkCv
                anchors.fill: parent
                visible: chkItem.checked
                property bool dk: root.dark
                onDkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: chkItem.label
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            onClicked: { chkItem.toggled() }
        }
    }

    Text {
        x: 20; y: 20; width: 422; height: 16
        text: "Update the settings of the PTP Instance"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    // Row 1: Instance Enabled
    PtpCheck {
        x: 128; y: 44; width: 251
        label: "Instance Enabled"
        checked: root.instanceEnabled
        onToggled: root.instanceEnabled = !root.instanceEnabled
    }
    PtpCheck {
        x: 385; y: 44; width: 57
        label: "Apply"
        checked: root.applyInstanceEnabled
        onToggled: root.applyInstanceEnabled = !root.applyInstanceEnabled
    }

    // Row 2: Priority 1
    Text {
        x: 18; y: 70; width: 106; height: 16
        text: "Priority 1:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 127; y: 65; width: 253; height: 26; radius: 6
        color: root.fieldFill; border.color: root.fieldBorder; border.width: 1
        TextInput {
            id: p1Input
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; clip: true
        }
    }
    PtpCheck {
        x: 385; y: 70; width: 57
        label: "Apply"
        checked: root.applyPriority1
        onToggled: root.applyPriority1 = !root.applyPriority1
    }

    // Row 3: Priority 2
    Text {
        x: 18; y: 100; width: 106; height: 16
        text: "Priority 2:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 127; y: 95; width: 253; height: 26; radius: 6
        color: root.fieldFill; border.color: root.fieldBorder; border.width: 1
        TextInput {
            id: p2Input
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; clip: true
        }
    }
    PtpCheck {
        x: 385; y: 100; width: 57
        label: "Apply"
        checked: root.applyPriority2
        onToggled: root.applyPriority2 = !root.applyPriority2
    }

    // Row 4: Domain Number
    Text {
        x: 18; y: 130; width: 106; height: 16
        text: "Domain Number:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 127; y: 125; width: 253; height: 26; radius: 6
        color: root.fieldFill; border.color: root.fieldBorder; border.width: 1
        TextInput {
            id: domInput
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; clip: true
        }
    }
    PtpCheck {
        x: 385; y: 130; width: 57
        label: "Apply"
        checked: root.applyDomainNumber
        onToggled: root.applyDomainNumber = !root.applyDomainNumber
    }

    // Row 5: External Port Configuration Enabled
    PtpCheck {
        x: 128; y: 156; width: 251
        label: "External Port Configuration Enabled"
        checked: root.extPortConfigEnabled
        onToggled: root.extPortConfigEnabled = !root.extPortConfigEnabled
    }
    PtpCheck {
        x: 385; y: 156; width: 57
        label: "Apply"
        checked: root.applyExtPortConfig
        onToggled: root.applyExtPortConfig = !root.applyExtPortConfig
    }

    // Row 6: Slave Only
    PtpCheck {
        x: 128; y: 178; width: 251
        label: "Slave Only"
        checked: root.slaveOnly
        onToggled: root.slaveOnly = !root.slaveOnly
    }
    PtpCheck {
        x: 385; y: 178; width: 57
        label: "Apply"
        checked: root.applySlaveOnly
        onToggled: root.applySlaveOnly = !root.applySlaveOnly
    }

    // Bottom buttons
    Rectangle {
        x: 323; y: 214; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 401; y: 214; width: 41; height: 24; radius: 6
        color: root.anyApply ? root.btnFill : root.btnDisFill
        Text {
            anchors.centerIn: parent; text: "Ok"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.anyApply ? root.btnInk : root.btnDisInk
        }
        MouseArea {
            anchors.fill: parent; enabled: root.anyApply
            onClicked: root.okClicked()
        }
    }
}
