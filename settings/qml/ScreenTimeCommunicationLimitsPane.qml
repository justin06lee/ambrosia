// macOS 27.3 Screen Time Communication Limits pane — pixel-matched to
// ScreenTimeSettingsUI_STScreenTimeCommunicationViewController_NSViewController-dyN-VT-R48-view-433x124
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 433
    implicitHeight: 124
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property int selectedPolicy: 2 // 0 = Contacts Only, 1 = Contacts & Groups, 2 = Everyone

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDotColor: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top horizontal separator (0,0.5 433x1)
    Rectangle {
        x: 0
        y: 0.5
        width: parent.width
        height: 1
        color: root.sepColor
    }

    Text {
        x: 0
        y: 18
        width: 433
        height: 16
        text: "During screen time, allow communication with:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    component PolicyRadio: Item {
        property int policyValue: 0
        property string label: ""
        x: 0
        width: 340
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: root.selectedPolicy === parent.policyValue ? root.radioOnFill : root.radioOffFill

            Rectangle {
                visible: root.selectedPolicy === parent.parent.policyValue
                x: 5.5
                y: 5.5
                width: 5
                height: 5
                radius: 2.5
                color: root.radioDotColor
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.selectedPolicy = parent.policyValue
        }
    }

    PolicyRadio {
        y: 42
        policyValue: 0
        label: "Contacts Only"
    }

    PolicyRadio {
        y: 64
        policyValue: 1
        label: "Contacts & Groups with at Least One Contact"
    }

    PolicyRadio {
        y: 86
        policyValue: 2
        label: "Everyone"
    }
}
