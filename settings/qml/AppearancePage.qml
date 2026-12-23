import QtQuick
import QtQuick.Shapes
import Ambrosia
import Settings

// Appearance, as macOS 26 System Settings lays it out: Light/Dark/Auto, Liquid
// Glass preview & clear-to-tinted slider, Theme (Multicolor + 8 accent colors,
// Text highlight color, Icon & widget style), and Windows scroll bar behavior.
Page {
    id: page

    readonly property bool isMulticolor: (Preferences.all.accentMode ?? "multicolor") === "multicolor"
    readonly property real glassTint: Preferences.all.glassTint ?? 0.5
    readonly property string highlightColor: Preferences.all.highlightColor ?? "auto"
    readonly property string iconStyle: Preferences.all.iconStyle ?? "default"

    readonly property var accentSwatches: [
        { id: "multicolor", name: qsTr("Multicolor"), color: "#007aff" },
        { id: "blue", name: qsTr("Blue"), color: "#007aff" },
        { id: "purple", name: qsTr("Purple"), color: Look.dark ? "#a550a7" : "#953d96" },
        { id: "pink", name: qsTr("Pink"), color: "#f74f9e" },
        { id: "red", name: qsTr("Red"), color: Look.dark ? "#ff5257" : "#e0383e" },
        { id: "orange", name: qsTr("Orange"), color: "#f7821a" },
        { id: "honey", name: qsTr("Yellow"), color: Look.dark ? "#ffc600" : "#ffc726" },
        { id: "green", name: qsTr("Green"), color: "#62ba45" },
        { id: "graphite", name: qsTr("Graphite"), color: Look.dark ? "#8c8c8c" : "#989898" },
    ]

    readonly property var highlightItems: [
        { text: qsTr("Automatic"), value: "auto", dot: "#da99b4" },
        { text: qsTr("Blue"), value: "blue", dot: "#007aff" },
        { text: qsTr("Purple"), value: "purple", dot: Look.dark ? "#a550a7" : "#953d96" },
        { text: qsTr("Pink"), value: "pink", dot: "#f74f9e" },
        { text: qsTr("Red"), value: "red", dot: Look.dark ? "#ff5257" : "#e0383e" },
        { text: qsTr("Orange"), value: "orange", dot: "#f7821a" },
        { text: qsTr("Yellow"), value: "honey", dot: Look.dark ? "#ffc600" : "#ffc726" },
        { text: qsTr("Green"), value: "green", dot: "#62ba45" },
        { text: qsTr("Graphite"), value: "graphite", dot: Look.dark ? "#8c8c8c" : "#989898" },
    ]

    function highlightDotColor() {
        if (highlightColor === "auto")
            return page.isMulticolor ? "#da99b4" : Theme.accent.bg;
        const hit = highlightItems.find(item => item.value === highlightColor);
        return hit ? hit.dot : "#da99b4";
    }

    Box {
        Item {
            width: parent.width
            height: 86
            Label {
                x: Look.boxPadding
                y: Look.boxPadding
                text: qsTr("Appearance")
            }
            Row {
                x: 220
                y: 10
                spacing: 8
                Repeater {
                    model: [
                        { mode: "light", text: qsTr("Light") },
                        { mode: "dark", text: qsTr("Dark") },
                        { mode: "auto", text: qsTr("Auto") },
                    ]
                    AppearanceTile {
                        required property var modelData
                        mode: modelData.mode
                        text: modelData.text
                        chosen: Preferences.appearance === modelData.mode
                        onClicked: Preferences.appearance = modelData.mode
                    }
                }
            }
        }
        Item {
            width: parent.width
            height: 232
            Label {
                x: Look.boxPadding
                y: Look.boxPadding
                text: qsTr("Liquid Glass")
            }
            // Scenic preview card showing a miniature Liquid Glass toolbar
            // whose translucency responds live to the clear-to-tinted slider.
            Rectangle {
                id: glassPreview
                x: 182
                y: 10
                width: 280
                height: 179
                radius: 16
                clip: true
                color: Look.dark ? "#1e2a38" : "#c9dff5"
                border.width: 0.5
                border.color: Look.dark ? "#30ffffff" : "#22000000"

                // Sky & sunlit horizon backdrop
                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#76aee8" }
                        GradientStop { position: 0.48; color: "#bad9f5" }
                        GradientStop { position: 0.65; color: "#507a32" }
                        GradientStop { position: 1.0; color: "#223318" }
                    }
                }
                // Architectural curved pavilion accent on right
                Rectangle {
                    x: 158; y: 12; width: 152; height: 120; radius: 44
                    color: "#dde6ef"
                    opacity: 0.92
                    Rectangle { x: 10; y: 30; width: 130; height: 14; radius: 7; color: "#5e6a78"; opacity: 0.55 }
                    Rectangle { x: 14; y: 54; width: 126; height: 14; radius: 7; color: "#4e5b68"; opacity: 0.50 }
                    Rectangle { x: 18; y: 78; width: 120; height: 14; radius: 7; color: "#3d4a58"; opacity: 0.45 }
                }
                // Foliage depth silhouette on left
                Rectangle { x: -16; y: 58; width: 126; height: 112; radius: 56; color: "#2d511c"; opacity: 0.85 }
                Rectangle { x: 46; y: 74; width: 108; height: 94; radius: 48; color: "#3d6b24"; opacity: 0.80 }

                // Miniature Liquid Glass toolbar pills (opacity tracks glassTint)
                Row {
                    x: 10
                    y: 10
                    spacing: 8
                    readonly property real frost: 0.34 + page.glassTint * 0.42
                    readonly property color pillBg: Look.dark
                        ? Qt.rgba(0.22, 0.22, 0.24, frost)
                        : Qt.rgba(0.97, 0.98, 1.0, frost)
                    readonly property color pillRim: Look.dark ? "#55ffffff" : "#88ffffff"
                    readonly property color pillInk: Look.dark ? "#f5f5f7" : "#1d1d1f"

                    // Share + More pill
                    Rectangle {
                        width: 68; height: 32; radius: 16
                        color: parent.pillBg
                        border.width: 1; border.color: parent.pillRim
                        Row {
                            anchors.centerIn: parent
                            spacing: 16
                            Label { text: "↑"; font.pixelSize: 13; font.weight: 600; color: parent.parent.parent.pillInk }
                            Label { text: "•••"; font.pixelSize: 10; font.weight: 700; color: parent.parent.parent.pillInk; anchors.verticalCenter: parent.verticalCenter }
                        }
                    }
                    // Tabs circle
                    Rectangle {
                        width: 32; height: 32; radius: 16
                        color: parent.pillBg
                        border.width: 1; border.color: parent.pillRim
                        Rectangle {
                            anchors.centerIn: parent
                            width: 11; height: 11; radius: 2.5
                            color: "transparent"
                            border.width: 1.5; border.color: parent.parent.pillInk
                        }
                    }
                    // Search pill
                    Rectangle {
                        width: 140; height: 32; radius: 16
                        color: parent.pillBg
                        border.width: 1; border.color: parent.pillRim
                        Row {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6
                            Glyph { name: "search"; size: 12; color: parent.parent.parent.pillInk; anchors.verticalCenter: parent.verticalCenter }
                            Label { text: qsTr("Search"); font.pixelSize: 13; color: parent.parent.parent.pillInk; anchors.verticalCenter: parent.verticalCenter }
                        }
                    }
                }

                // Bottom caption bar (darkened in Dark, translucent white in Light)
                Rectangle {
                    x: 0; y: parent.height - 24; width: parent.width; height: 24
                    color: Look.dark ? "#d818181a" : "#e8f8f8fa"
                    Label {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Welcome to Ambrosia")
                        font.pixelSize: 13
                        font.weight: 600
                        color: Look.dark ? "#ffffff" : "#1d1d1f"
                    }
                }
            }

            // Clear-to-Tinted Liquid Glass slider
            Slider {
                x: 186
                y: 202
                trackWidth: 234
                ticks: 2
                minGlyph: "glassClear"
                maxGlyph: "glassTinted"
                minSize: 14
                maxSize: 14
                lead: 20
                maxGap: 8
                value: page.glassTint
                onMoved: (v) => Preferences.set("glassTint", Math.round(v * 100) / 100)
            }
        }
    }

    SectionHeading { text: qsTr("Theme") }
    Box {
        Item {
            width: parent.width
            height: 61.5
            Label {
                x: Look.boxPadding
                y: Look.boxPadding
                text: qsTr("Color")
            }
            Row {
                x: 144
                y: 6
                Repeater {
                    model: page.accentSwatches
                    Item {
                        id: swatch
                        required property var modelData
                        readonly property bool isMulti: modelData.id === "multicolor"
                        readonly property bool chosen: isMulti
                            ? page.isMulticolor
                            : (!page.isMulticolor && Preferences.accent === modelData.id)
                        readonly property color face: isMulti
                            ? Look.accentBlue
                            : (Theme.color.accents[modelData.id]?.bg ?? modelData.color)
                        width: 36
                        height: 32
                        activeFocusOnTab: true
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: modelData.name
                        Accessible.checked: chosen
                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                if (swatch.isMulti) {
                                    Preferences.set("accentMode", "multicolor");
                                    Preferences.accent = "blue";
                                } else {
                                    Preferences.set("accentMode", "color");
                                    Preferences.accent = swatch.modelData.id;
                                }
                                event.accepted = true;
                            }
                        }
                        Rectangle {
                            visible: swatch.activeFocus && swatch.focusReason === Qt.TabFocusReason
                            x: -2; y: 0; width: 32; height: 32; radius: 16
                            color: "transparent"; border.width: 2; border.color: Look.focusRing
                        }

                        // Solid accent swatch (all except Multicolor)
                        Rectangle {
                            visible: !swatch.isMulti
                            x: 2
                            y: 4
                            width: 24
                            height: 24
                            radius: 12
                            color: swatch.modelData.color
                        }
                        // Multicolor rainbow wheel swatch
                        Item {
                            visible: swatch.isMulti
                            x: 2
                            y: 4
                            width: 24
                            height: 24
                            Shape {
                                anchors.fill: parent
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath { strokeWidth: -1; fillColor: "#007aff"; startX: 12; startY: 12; PathAngleArc { centerX: 12; centerY: 12; radiusX: 11.5; radiusY: 11.5; startAngle: -90; sweepAngle: 54 } PathLine { x: 12; y: 12 } }
                                ShapePath { strokeWidth: -1; fillColor: "#a550a7"; startX: 12; startY: 12; PathAngleArc { centerX: 12; centerY: 12; radiusX: 11.5; radiusY: 11.5; startAngle: -38; sweepAngle: 54 } PathLine { x: 12; y: 12 } }
                                ShapePath { strokeWidth: -1; fillColor: "#f74f9e"; startX: 12; startY: 12; PathAngleArc { centerX: 12; centerY: 12; radiusX: 11.5; radiusY: 11.5; startAngle: 14; sweepAngle: 54 } PathLine { x: 12; y: 12 } }
                                ShapePath { strokeWidth: -1; fillColor: "#ff5257"; startX: 12; startY: 12; PathAngleArc { centerX: 12; centerY: 12; radiusX: 11.5; radiusY: 11.5; startAngle: 66; sweepAngle: 54 } PathLine { x: 12; y: 12 } }
                                ShapePath { strokeWidth: -1; fillColor: "#f7821a"; startX: 12; startY: 12; PathAngleArc { centerX: 12; centerY: 12; radiusX: 11.5; radiusY: 11.5; startAngle: 118; sweepAngle: 54 } PathLine { x: 12; y: 12 } }
                                ShapePath { strokeWidth: -1; fillColor: "#ffc600"; startX: 12; startY: 12; PathAngleArc { centerX: 12; centerY: 12; radiusX: 11.5; radiusY: 11.5; startAngle: 170; sweepAngle: 54 } PathLine { x: 12; y: 12 } }
                                ShapePath { strokeWidth: -1; fillColor: "#62ba45"; startX: 12; startY: 12; PathAngleArc { centerX: 12; centerY: 12; radiusX: 11.5; radiusY: 11.5; startAngle: 222; sweepAngle: 52 } PathLine { x: 12; y: 12 } }
                            }
                            Rectangle {
                                anchors.centerIn: parent
                                width: 24; height: 24; radius: 12
                                color: "transparent"
                                border.width: 2
                                border.color: Look.box
                            }
                        }
                        // Active selection ring
                        Rectangle {
                            visible: swatch.chosen
                            x: -1
                            y: 1
                            width: 30
                            height: 30
                            radius: 15
                            color: "transparent"
                            border.width: 2
                            border.color: swatch.isMulti ? Look.accentBlue : swatch.modelData.color
                        }
                        Label {
                            visible: swatch.chosen
                            x: 14 - width / 2
                            y: 31
                            text: swatch.modelData.name
                            style: Theme.text.caption
                            color: Theme.color.label.secondary
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if (swatch.isMulti) {
                                    Preferences.set("accentMode", "multicolor");
                                    Preferences.accent = "blue";
                                } else {
                                    Preferences.set("accentMode", "color");
                                    Preferences.accent = swatch.modelData.id;
                                }
                            }
                        }
                    }
                }
            }
        }
        FormRow {
            label: qsTr("Text highlight color")
            Row {
                spacing: 8
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 14
                    radius: 7
                    color: page.highlightDotColor()
                }
                PopUpButton {
                    anchors.verticalCenter: parent.verticalCenter
                    items: page.highlightItems
                    current: page.highlightColor
                    onChosen: (value) => Preferences.set("highlightColor", value)
                }
            }
        }
    }

    // Separate card for Icon & widget style (10 pt below Theme card, as on macOS 26)
    Box {
        Item {
            width: parent.width
            height: 76
            Label {
                x: Look.boxPadding
                y: Look.boxPadding
                text: qsTr("Icon & widget style")
            }
            Row {
                x: 263
                y: 5
                spacing: 4
                Repeater {
                    model: [
                        { id: "default", name: qsTr("Default"), bg1: "#3c8cf4", bg2: "#1862d6", fg: "#ffffff", sun: "#ffd12e" },
                        { id: "dark", name: qsTr("Dark"), bg1: "#2a2b2f", bg2: "#1a1b1f", fg: "#d8dbe0", sun: "#f5be2e" },
                        { id: "clear", name: qsTr("Clear"), bg1: "#8d8f93", bg2: "#6b6d72", fg: "#f2f3f5", sun: "#e8eaed" },
                        { id: "tinted", name: qsTr("Tinted"),
                          bg1: Theme.accentName === "blue" ? "#2187f5" : Qt.lighter(Theme.accent.bg, 1.15),
                          bg2: Theme.accentName === "blue" ? "#0a68d8" : Qt.darker(Theme.accent.bg, 1.15),
                          fg: Theme.accentName === "blue" ? "#d4ebff" : Qt.lighter(Theme.accent.bg, 1.75),
                          sun: Theme.accentName === "blue" ? "#8fd0ff" : Qt.lighter(Theme.accent.bg, 1.45) },
                    ]
                    Item {
                        id: styleTile
                        required property var modelData
                        readonly property bool chosen: page.iconStyle === modelData.id
                        width: 48
                        height: 60
                        activeFocusOnTab: true
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: modelData.name
                        Accessible.checked: chosen
                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                Preferences.set("iconStyle", styleTile.modelData.id);
                                event.accepted = true;
                            }
                        }
                        Rectangle {
                            visible: styleTile.activeFocus && styleTile.focusReason === Qt.TabFocusReason
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 0; width: 39; height: 39; radius: 11
                            color: "transparent"; border.width: 2; border.color: Look.focusRing
                        }

                        // Blue focus ring around chosen icon
                        Rectangle {
                            visible: styleTile.chosen
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 1
                            width: 37
                            height: 37
                            radius: 10
                            color: "transparent"
                            border.width: 2.5
                            border.color: Look.accentBlue
                        }
                        // Miniature Weather-style app icon tile
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 5
                            width: 29
                            height: 29
                            radius: 7.5
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: styleTile.modelData.bg1 }
                                GradientStop { position: 1.0; color: styleTile.modelData.bg2 }
                            }
                            border.width: 0.5
                            border.color: styleTile.modelData.id === "clear" ? "#66ffffff" : "#22ffffff"
                            // Sun disc + cloud silhouette
                            Rectangle {
                                x: 11; y: 5; width: 11; height: 11; radius: 5.5
                                color: styleTile.modelData.sun
                            }
                            Rectangle {
                                x: 5; y: 12; width: 16; height: 10; radius: 5
                                color: styleTile.modelData.fg
                                opacity: styleTile.modelData.id === "clear" ? 0.78 : 0.96
                            }
                        }
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 41.5
                            text: styleTile.modelData.name
                            style: Theme.text.caption
                            font.weight: styleTile.chosen ? 600 : 400
                            color: styleTile.chosen ? Theme.color.label.primary : Theme.color.label.secondary
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: Preferences.set("iconStyle", styleTile.modelData.id)
                        }
                    }
                }
            }
        }
    }

    SectionHeading { text: qsTr("Windows") }
    Box {
        Column {
            x: Look.boxPadding
            width: parent.width - 2 * Look.boxPadding
            topPadding: Look.boxPadding
            bottomPadding: 8
            Label {
                height: 22
                text: qsTr("Show scroll bars")
            }
            RadioRow {
                text: qsTr("Automatically based on mouse or trackpad")
                checked: Preferences.scrollBarVisibility === "auto"
                onClicked: Preferences.scrollBarVisibility = "auto"
            }
            RadioRow {
                text: qsTr("When scrolling")
                checked: Preferences.scrollBarVisibility === "whenScrolling"
                onClicked: Preferences.scrollBarVisibility = "whenScrolling"
            }
            RadioRow {
                text: qsTr("Always")
                checked: Preferences.scrollBarVisibility === "always"
                onClicked: Preferences.scrollBarVisibility = "always"
            }
        }
        Column {
            x: Look.boxPadding
            width: parent.width - 2 * Look.boxPadding
            topPadding: Look.boxPadding
            bottomPadding: 8
            Label {
                height: 22
                text: qsTr("Click in the scroll bar to")
            }
            RadioRow {
                text: qsTr("Jump to the next page")
                checked: !Preferences.jumpToClick
                onClicked: Preferences.jumpToClick = false
            }
            RadioRow {
                text: qsTr("Jump to the spot that's clicked")
                checked: Preferences.jumpToClick
                onClicked: Preferences.jumpToClick = true
            }
        }
    }
}
