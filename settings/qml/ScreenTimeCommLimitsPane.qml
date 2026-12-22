// ScreenTimeCommLimitsPane.qml — macOS 27.3 Screen Time During-Screen-Time Communication Limits pane
// Storyboard: ScreenTimeSettingsUI.framework/STScreenTimeCommunicationViewController.storyboardc:NSViewController-dyN-VT-R48 (433x124)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 433
    implicitHeight: 124
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    // 0 = Contacts Only, 1 = Contacts & Groups, 2 = Everyone
    property int policy: 2
    property string footerNote: "Communication limits apply to Phone, FaceTime, Messages, and iCloud contacts."

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color checkTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"

    color: bgColor

    Rectangle {
        x: 0; y: 0.5; width: parent.width; height: 1
        color: root.ruleColor
    }

    Text {
        x: 0; y: 18; width: 433
        text: "During screen time, allow communication with:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    component RadioRow: Item {
        property int value: 0
        property string label: ""
        x: 0; width: 420; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.policy === parent.value ? root.radioOnFill : root.radioOffFill
            Rectangle {
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                visible: root.policy === parent.parent.value
                color: root.radioDot
            }
        }
        Text {
            x: 22; y: 0
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.policy = parent.value
        }
    }

    RadioRow { y: 42; value: 0; label: "Contacts Only" }
    RadioRow { y: 64; value: 1; label: "Contacts & Groups with at Least One Contact" }
    RadioRow { y: 86; value: 2; label: "Everyone" }

    Text {
        x: 0; y: 110; width: 433
        text: root.matchNib ? "Do Not Localize" : root.footerNote
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        elide: Text.ElideRight
    }
}
