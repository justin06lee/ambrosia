import QtQuick
import Ambrosia

// macOS 27.3 AOSUI.framework iCloudFollowUpSuggestion.nib (547x194):
// Account follow-up suggestion sheet with 3-option radio group, Cancel, and Continue.
Item {
    id: root
    implicitWidth: 547
    implicitHeight: 194

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "<DNL>" : "Account Follow-Up Action"
    property string subtitleText: matchNib ? "<DNL>" : "Choose how you would like to update your account settings:"
    property int selectedOption: 0
    property var optionLabels: matchNib
        ? ["<DNL>", "<DNL>", "<DNL>"]
        : ["Update security settings now", "Remind me later", "Ignore this recommendation"]

    signal cancelClicked()
    signal continueClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color radioOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color radioOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 92
        y: 20
        width: 435
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    Text {
        x: 92
        y: 44
        width: 435
        text: root.subtitleText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
    }

    // 3-row radio matrix (x=92, y=68, pitch=23)
    Repeater {
        model: root.optionLabels
        Item {
            x: 92
            y: 68 + index * 23
            width: 430
            height: 16

            Rectangle {
                width: 16
                height: 16
                radius: 8
                color: root.selectedOption === index ? root.radioOnBg : root.radioOffBg
                Rectangle {
                    visible: root.selectedOption === index
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.radioDot
                }
            }

            Text {
                x: 22
                y: 0
                text: modelData
                color: root.textPrimary
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.selectedOption = index
            }
        }
    }

    // Cancel button (x=370.5, y=150, w=66, h=24)
    Rectangle {
        x: 370.5
        y: 150
        width: 66
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // Continue button (x=448.5, y=150, w=78.5, h=24)
    Rectangle {
        x: 448.5
        y: 150
        width: 78.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Continue"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.continueClicked()
        }
    }
}
