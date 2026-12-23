import QtQuick
import Ambrosia

// Certificate Assistant Subject Information pane, pixel-matched to macOS 27.3
// Certificate Assistant.app CertInfo.nib (418×325 pt).
Rectangle {
    id: root

    implicitWidth: 418
    implicitHeight: 325
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string emailAddress: ""
    property string countryCode: "US"

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color phInk: dark ? "#9e9e9e" : "#777777"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color pillFill: dark ? "#2c2c2c" : "#e9e9e9"
    readonly property color pillInk: dark ? "#e0e0e0" : "#242424"

    component ComboBoxField: Rectangle {
        id: cb
        property string value: ""
        height: 22
        radius: 6
        color: root.fieldBorder

        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            radius: 5
            color: root.fieldBg

            Text {
                x: 5
                anchors.verticalCenter: parent.verticalCenter
                text: cb.value
                color: root.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
            }

            Rectangle {
                x: parent.width - 22
                y: 3
                width: 19
                height: 14
                radius: 4
                color: root.pillFill

                Canvas {
                    id: cbChev
                    anchors.fill: parent
                    property bool dk: root.dark
                    onDkChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.reset()
                        ctx.strokeStyle = root.pillInk
                        ctx.lineWidth = 1.25
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(6.2, 5.2)
                        ctx.lineTo(9.5, 8.6)
                        ctx.lineTo(12.8, 5.2)
                        ctx.stroke()
                    }
                }
            }
        }
    }

    Text {
        x: 14; y: 11; width: 387; height: 54
        text: "Please specify some personal information below to be used in the certificate:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }

    Text { x: 18; y: 84; width: 130; height: 14; text: "Email Address:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    ComboBoxField { x: 152; y: 80; width: 233; value: root.emailAddress }

    Repeater {
        model: [
            { ly: 110, fy: 106, label: "Name (Common Name):" },
            { ly: 137, fy: 133, label: "Organization:" },
            { ly: 164, fy: 160, label: "Organizational Unit:" },
            { ly: 191, fy: 187, label: "City (Locality):" },
            { ly: 218, fy: 214, label: "State/Province:" }
        ]
        Item {
            x: 0; y: 0; width: root.width; height: root.height
            Text { x: 18; y: modelData.ly; width: 130; height: 14; text: modelData.label; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
            Rectangle {
                x: 152; y: modelData.fy - 1; width: 233; height: 24; radius: 6; color: root.fieldBorder
                Rectangle {
                    x: 1; y: 1; width: 231; height: 22; radius: 5; color: root.fieldBg
                }
            }
        }
    }

    Text { x: 18; y: 245; width: 130; height: 14; text: "Country or Region:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    ComboBoxField { x: 152; y: 241; width: 47; value: root.countryCode }
}
