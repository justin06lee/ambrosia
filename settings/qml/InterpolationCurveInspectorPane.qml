import QtQuick
import Ambrosia

// Quartz Composer Interpolation Curve inspector (QCInterpolationUI-view-300x499, 300x499pt).
// Measured against macOS 27.3 Golden Gate QuartzComposer QCInterpolationUI in Dark and Light modes.
Item {
    id: root
    implicitWidth: 300
    implicitHeight: 499
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool customCurve: false
    property string timeValue: ""
    property string valueText: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color primaryText: dark ? "#e5e5e5" : "#242424"
    readonly property color radioText: dark ? "#e5e5e5" : "#242424"
    readonly property color subText: dark ? "#787878" : "#767676"
    readonly property color radioUnchecked: dark ? "#484747" : "#e5e5e5"
    readonly property color radioChecked: dark ? "#525151" : "#dddddd"
    readonly property color radioDot: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color boxBorder: dark ? "#141212" : "#a5a5a5"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Curve mode card
    Rectangle {
        x: 17
        y: 8
        width: 266
        height: 134
        radius: 10
        color: root.cardFill

        // Radio 1: Predefined Interpolation Curve
        Rectangle {
            x: 18
            y: 18
            width: 14
            height: 14
            radius: 7
            color: !root.customCurve ? root.radioChecked : root.radioUnchecked
            Rectangle {
                visible: !root.customCurve
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.radioDot
            }
        }
        Text {
            x: 36
            y: 18
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Predefined Interpolation Curve"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.radioText
        }
        MouseArea {
            x: 18; y: 16; width: 220; height: 20
            onClicked: root.customCurve = false
        }

        Text {
            x: 38
            y: 34
            text: "Use the \"Interpolation\" input of the\npatch to select a curve."
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.subText
        }

        // Radio 2: Customized Interpolation Curve
        Rectangle {
            x: 18
            y: 70
            width: 14
            height: 14
            radius: 7
            color: root.customCurve ? root.radioChecked : root.radioUnchecked
            Rectangle {
                visible: root.customCurve
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.radioDot
            }
        }
        Text {
            x: 36
            y: 70
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Customized Interpolation Curve"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.radioText
        }
        MouseArea {
            x: 18; y: 68; width: 220; height: 20
            onClicked: root.customCurve = true
        }

        Text {
            x: 38
            y: 86
            text: "Create your own curve in the\neditor below."
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.subText
        }
    }

    // Bottom T / V coordinate box
    Rectangle {
        x: 20
        y: 426
        width: 260
        height: 53
        color: "transparent"
        border.width: 1
        border.color: root.boxBorder

        Text {
            x: 24
            y: 21
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "T ="
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }

        Rectangle {
            x: 50
            y: 17
            width: 52
            height: 21
            radius: 5
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.timeValue
                onTextChanged: root.timeValue = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.primaryText
                clip: true
            }
        }

        Text {
            x: 149
            y: 21
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "V ="
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }

        Rectangle {
            x: 175
            y: 17
            width: 52
            height: 21
            radius: 5
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.valueText
                onTextChanged: root.valueText = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.primaryText
                clip: true
            }
        }
    }
}
