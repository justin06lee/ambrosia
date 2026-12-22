import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool drawUnderPdf: false

    signal addClicked()
    signal removeClicked()

    implicitWidth: 519
    implicitHeight: 443
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color placeholderText: root.dark ? "#8e8e8e" : "#787878"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: root.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color wellTopEdge: root.dark ? "#222222" : "#fbfbfb"
    readonly property color hdrRule: root.dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSubRule: root.dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color hdrTick: root.dark ? "#424242" : "#dcdcdc"
    readonly property color radOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color radOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color dotInk: root.dark ? "#e2e1e1" : "#212121"
    readonly property color sliderTrack: root.dark ? "#393838" : "#e6e6e6"
    readonly property color sliderFill: root.dark ? "#565454" : "#c5c5c5"
    readonly property color tickColor: root.dark ? "#6b6969" : "#a8a8a8"
    readonly property color dialFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color dialTick: root.dark ? "#eaeaea" : "#242424"
    readonly property color knobBorder: root.dark ? "#393838" : "#e2e2e2"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component Label11: Text {
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    component NumField: Rectangle {
        property string placeholder: "0"
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        Text {
            x: 7; anchors.verticalCenter: parent.verticalCenter
            text: parent.placeholder
            color: root.placeholderText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
    }

    component TickSlider5: Item {
        width: 112; height: 18
        Rectangle { x: 0.5; y: 7; width: 111; height: 4; radius: 2; color: root.sliderTrack }
        Rectangle { x: 0.5; y: 7; width: 55.5; height: 4; radius: 2; color: root.sliderFill }
        Rectangle {
            x: 51; y: 0.5; width: 10; height: 17; radius: 5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: root.knobBorder
        }
        Repeater {
            model: 5
            Rectangle {
                x: Math.round((4.5 + index * 25.5) * 2) / 2
                y: 14.5
                width: 1.5; height: 1.5; radius: 0.75
                color: root.tickColor
                visible: index !== 2
            }
        }
    }

    // Top: Watermarks table
    Label11 { x: 20; y: 20; width: 80; height: 14; verticalAlignment: Text.AlignVCenter; text: "Watermarks:" }

    Item {
        x: 20; y: 42; width: 409; height: 134

        Rectangle { x: 1; y: 1; width: 407; height: 132; color: root.wellFill }
        // 18pt zebra rows (width 390 inside scroller gutter)
        Rectangle { x: 1; y: 47; width: 390; height: 18; color: root.wellAlt }
        Rectangle { x: 1; y: 83; width: 390; height: 18; color: root.wellAlt }
        Rectangle { x: 1; y: 119; width: 390; height: 14; color: root.wellAlt }

        // Column header titles & vertical divider ticks
        Rectangle { x: 26; y: 7; width: 1; height: 15; color: root.hdrTick }
        Label11 { x: 32; y: 8; width: 150; height: 14; verticalAlignment: Text.AlignVCenter; text: "Name" }
        Rectangle { x: 194; y: 7; width: 1; height: 15; color: root.hdrTick }
        Label11 { x: 200; y: 8; width: 180; height: 14; verticalAlignment: Text.AlignVCenter; text: "Path" }
        Rectangle { x: 390; y: 7; width: 1; height: 15; color: root.hdrTick }
        Rectangle { x: 407; y: 7; width: 1; height: 15; color: root.hdrTick }

        Rectangle { x: 1; y: 28; width: 407; height: 1; color: root.hdrRule }
        Rectangle { x: 1; y: 29; width: 407; height: 0.5; color: root.hdrSubRule }

        Rectangle { x: 0; y: 0; width: 409; height: 1; color: root.wellBorder }
        Rectangle { x: 0; y: 1; width: 1; height: 132; color: root.wellBorder }
        Rectangle { x: 408; y: 1; width: 1; height: 132; color: root.wellBorder }
        Rectangle { x: 0; y: 133; width: 409; height: 1; color: root.wellBorder }
    }

    // Add... / Remove buttons
    Rectangle {
        x: 437; y: 62; width: 62; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Add…"
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.addClicked() }
    }
    Rectangle {
        x: 437; y: 92; width: 62; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Remove"
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.removeClicked() }
    }

    // Layer radios
    Label11 { x: 230; y: 184; height: 14; verticalAlignment: Text.AlignVCenter; text: "Layer:" }
    Item {
        x: 232; y: 202; width: 162; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: !root.drawUnderPdf ? root.radOnFill : root.radOffFill
            Rectangle { anchors.centerIn: parent; width: 5.5; height: 5.5; radius: 2.75; color: root.dotInk; visible: !root.drawUnderPdf }
        }
        Label11 { x: 18; y: 0; height: 14; verticalAlignment: Text.AlignVCenter; text: "Draw watermark over PDF" }
        MouseArea { anchors.fill: parent; onClicked: root.drawUnderPdf = false }
    }
    Item {
        x: 232; y: 218; width: 162; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: root.drawUnderPdf ? root.radOnFill : root.radOffFill
            Rectangle { anchors.centerIn: parent; width: 5.5; height: 5.5; radius: 2.75; color: root.dotInk; visible: root.drawUnderPdf }
        }
        Label11 { x: 18; y: 0; height: 14; verticalAlignment: Text.AlignVCenter; text: "Draw watermark under PDF" }
        MouseArea { anchors.fill: parent; onClicked: root.drawUnderPdf = true }
    }

    // Offset
    Label11 { x: 230; y: 240; height: 14; verticalAlignment: Text.AlignVCenter; text: "Offset:" }
    Label11 { x: 232; y: 262; height: 14; verticalAlignment: Text.AlignVCenter; text: "x:" }
    NumField { x: 244.5; y: 257; width: 118 }
    Label11 { x: 369.5; y: 262; height: 14; verticalAlignment: Text.AlignVCenter; text: "y:" }
    NumField { x: 382; y: 257; width: 118 }

    // Scale
    Label11 { x: 230; y: 288; height: 14; verticalAlignment: Text.AlignVCenter; text: "Scale:" }
    TickSlider5 { x: 232; y: 309 }
    NumField { x: 351; y: 306; width: 149 }

    // Angle rotary dial
    Label11 { x: 230; y: 335; height: 14; verticalAlignment: Text.AlignVCenter; text: "Angle:" }
    Rectangle {
        x: 276; y: 354; width: 24; height: 24; radius: 12
        color: root.dialFill
        Rectangle {
            x: 11.25; y: 2.5; width: 1.5; height: 5.5; radius: 0.75
            color: root.dialTick
        }
    }
    NumField { x: 351; y: 354; width: 149 }

    // Opacity
    Label11 { x: 230; y: 386; height: 14; verticalAlignment: Text.AlignVCenter; text: "Opacity:" }
    TickSlider5 { x: 232; y: 405 }
    NumField { x: 351; y: 402; width: 149 }
}
