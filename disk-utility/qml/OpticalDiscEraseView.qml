import QtQuick
import Ambrosia 1.0

// macOS 27.3 DiscRecordingUI.framework EraseSetupView.nib (376x122)
// Compact optical disc erase mode selector view (Quickly / Completely).
Item {
    id: root
    implicitWidth: 376
    implicitHeight: 122
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string statusText: "Status Text - \nDo not localize"
    property string eraseLabel: "Erase data on disc:"
    property int eraseMode: 0 // 0 = Quickly, 1 = Completely
    property bool ejectEnabled: false
    property string ejectText: "Eject"
    property string eraseText: "Erase"

    signal ejectRequested()
    signal eraseRequested(int mode)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color radioOff: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOn: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color radioText: dark ? "#e3e3e3" : "#343434"
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color buttonDisabledFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color buttonDisabledText: dark ? "#6d6d6d" : "#c3c3c3"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 18
        y: 20
        width: 340
        height: 28
        text: root.statusText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
    }

    Text {
        x: 36
        y: 57
        width: 104
        height: 14
        text: root.eraseLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Quickly radio (x=143, y=56, 14x14)
    Item {
        x: 143
        y: 56
        width: 76
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 7
            color: root.eraseMode === 0 ? root.radioOn : root.radioOff

            Rectangle {
                visible: root.eraseMode === 0
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.radioDot
            }
        }

        Text {
            x: 18
            y: 0
            height: 14
            text: "Quickly"
            color: root.radioText
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.eraseMode = 0
        }
    }

    // Completely radio (x=225, y=56, 14x14)
    Item {
        x: 225
        y: 56
        width: 96
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 7
            color: root.eraseMode === 1 ? root.radioOn : root.radioOff

            Rectangle {
                visible: root.eraseMode === 1
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.radioDot
            }
        }

        Text {
            x: 18
            y: 0
            height: 14
            text: "Completely"
            color: root.radioText
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.eraseMode = 1
        }
    }

    // Eject small button (20, 82, 70x20, r=5)
    Rectangle {
        x: 20
        y: 82
        width: 70
        height: 20
        radius: 5
        color: root.ejectEnabled ? (ejectMa.pressed ? root.buttonPressed : root.buttonFill) : root.buttonDisabledFill

        Text {
            anchors.centerIn: parent
            text: root.ejectText
            color: root.ejectEnabled ? root.buttonText : root.buttonDisabledText
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: ejectMa
            anchors.fill: parent
            enabled: root.ejectEnabled
            onClicked: root.ejectRequested()
        }
    }

    // Erase small button (286, 82, 70x20, r=5)
    Rectangle {
        x: 286
        y: 82
        width: 70
        height: 20
        radius: 5
        color: eraseMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.eraseText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: eraseMa
            anchors.fill: parent
            onClicked: root.eraseRequested(root.eraseMode)
        }
    }
}
