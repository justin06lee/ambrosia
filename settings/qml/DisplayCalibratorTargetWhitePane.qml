// macOS 27.3 Display Calibrator Assistant target white point step — pixel-matched to
// TargetWhitePane-view-420x333 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 420
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property int selectedIndex: 0

    readonly property var options: [
        { code: "D50", desc: "Warm yellowish white -\nstandard for graphic arts work." },
        { code: "D65", desc: "Neutral white - equivalent to\nmidday sunlight." },
        { code: "9300", desc: "Cool blueish white - standard for\nmost displays and televisions." },
        { code: "Native", desc: "Use native white point of\nthis display." }
    ]

    signal whitePointSelected(int index, string code)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 21
        width: 392
        text: "Select the white point setting you want for your display.  This will adjust\nthe overall color tint of the display.  In most cases it is best to use the\ndisplay\u2019s native white point or a standard white point such as D50 or\nD65."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Repeater {
        model: root.options
        delegate: Item {
            required property int index
            required property var modelData
            x: 18
            y: 123.5 + index * 36
            width: 360
            height: 32

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.selectedIndex === index
                    ? (root.dk ? "#434141" : "#dbdbdb")
                    : (root.dk ? "#393838" : "#e6e6e6")

                Rectangle {
                    visible: root.selectedIndex === index
                    anchors.centerIn: parent
                    width: 5
                    height: 5
                    radius: 2.5
                    color: root.dk ? "#e3e2e2" : "#212121"
                }
            }

            Text {
                x: 22.5
                y: 2
                text: modelData.code
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Bold
                color: root.dk ? "#e0e0e0" : "#242424"
                renderType: Text.QtRendering
            }

            Text {
                x: 61
                y: 2
                width: 260
                text: modelData.desc
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.DemiBold
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                color: root.dk ? "#fbfbfb" : "#050505"
                renderType: Text.QtRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.selectedIndex = index
                    root.whitePointSelected(index, modelData.code)
                }
            }
        }
    }

    Text {
        x: 20
        y: 300
        width: 380
        horizontalAlignment: Text.AlignRight
        text: "After you have done this step, click the Continue button."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }
}
