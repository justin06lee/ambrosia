import QtQuick
import Ambrosia 1.0

// macOS 27.3 CoreAudioKit.framework GenericPannerView.nib (824x435)
// Spatial Audio Unit spherical panner & attenuation configuration inspector.
Item {
    id: root
    implicitWidth: 824
    implicitHeight: 435
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string pannerUnitLabel: "Panner Unit: AUSoundFieldPanner"
    property string manufacturerLabel: "Manufacturer: Apple"
    property string azimuth: "0.0"
    property string distance: "1.0"
    property string elevation: "0.0"
    property string gain: "1.0"
    property string referenceDistance: "1.0"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color boxBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 6
        y: 1
        width: 240
        height: 14
        text: root.pannerUnitLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 660
        y: 1
        width: 141
        height: 14
        text: root.manufacturerLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Spherical Panner section title + borderless card (9, 35, 359x229, r=10)
    Text {
        x: 16
        y: 23
        width: 110
        height: 14
        text: "Spherical Panner"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 9
        y: 35
        width: 359
        height: 229
        radius: 10
        color: root.boxBg

        // Azimuth row (nib coords offset by -9, -35)
        Text {
            x: 223
            y: 87
            width: 53
            height: 13
            text: "Azimuth:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 10
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 278
            y: 81
            width: 50
            height: 24
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.azimuth
                color: root.textPrimary
                font.family: Theme.uiFont
                font.pixelSize: 11
                clip: true
                onTextChanged: root.azimuth = text
            }
        }

        Text {
            x: 329
            y: 87
            width: 12
            height: 13
            text: "\u00b0"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 10
            verticalAlignment: Text.AlignVCenter
        }

        // Distance row
        Text {
            x: 224
            y: 117
            width: 52
            height: 13
            text: "Distance:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 10
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 278
            y: 111
            width: 50
            height: 23
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.distance
                color: root.textPrimary
                font.family: Theme.uiFont
                font.pixelSize: 11
                clip: true
                onTextChanged: root.distance = text
            }
        }

        Text {
            x: 329
            y: 117
            width: 15
            height: 13
            text: "m"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 10
            verticalAlignment: Text.AlignVCenter
        }

        // Elevation row (clipped compactly matching nib height 15/7)
        Text {
            x: 223
            y: 146
            width: 53
            height: 7
            text: "Elevation:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 10
            horizontalAlignment: Text.AlignRight
            clip: true
        }

        Rectangle {
            x: 278
            y: 140
            width: 50
            height: 17
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldBorder
            clip: true

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.elevation
                color: root.textPrimary
                font.family: Theme.uiFont
                font.pixelSize: 11
                clip: true
                onTextChanged: root.elevation = text
            }
        }

        Text {
            x: 329
            y: 140
            width: 12
            height: 13
            text: "\u00b0"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 10
            verticalAlignment: Text.AlignVCenter
        }
    }

    // Attenuation section title + borderless card (9, 276, 359x149, r=10)
    Text {
        x: 16
        y: 264
        width: 80
        height: 14
        text: "Attenuation"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 9
        y: 276
        width: 359
        height: 149
        radius: 10
        color: root.boxBg

        // Gain + Reference Distance controls (offset by -9, -276)
        Text {
            x: 52
            y: 125
            width: 29
            height: 13
            text: "Gain:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 10
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 84
            y: 119
            width: 48
            height: 24
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.gain
                color: root.textPrimary
                font.family: Theme.uiFont
                font.pixelSize: 11
                clip: true
                onTextChanged: root.gain = text
            }
        }

        Text {
            x: 139
            y: 125
            width: 101
            height: 13
            text: "Reference Distance:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 10
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 243
            y: 119
            width: 48
            height: 24
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.referenceDistance
                color: root.textPrimary
                font.family: Theme.uiFont
                font.pixelSize: 11
                clip: true
                onTextChanged: root.referenceDistance = text
            }
        }

        Text {
            x: 294
            y: 125
            width: 15
            height: 13
            text: "m"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 10
            verticalAlignment: Text.AlignVCenter
        }
    }
}
