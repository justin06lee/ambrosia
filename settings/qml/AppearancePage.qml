import QtQuick
import QtQuick.Effects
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
            // with real blurred backdrop refraction responding live to glassTint.
            Rectangle {
                id: cardMask
                width: 280; height: 179; radius: 16
                visible: false
                layer.enabled: true
            }
            // Blurred sibling copy of the scene (outside glassPreview so MultiEffect blur
            // never expands glassPreview's layer bounds) for authentic Liquid Glass refraction.
            Item {
                id: blurredScene
                x: 182; y: 10; width: 280; height: 179
                visible: false
                layer.enabled: true
                MultiEffect {
                    anchors.fill: parent
                    source: previewScene
                    blurEnabled: true
                    blur: 0.72
                    blurMax: 24
                    autoPaddingEnabled: false
                    saturation: 0.25
                }
            }
            Item {
                id: glassPreview
                x: 182
                y: 10
                width: 280
                height: 179

                // Original sunlit courtyard & curved-glass pavilion scene
                Item {
                    id: previewScene
                    anchors.fill: parent
                    layer.enabled: true

                    // Sunlit sky with wispy horizon clouds
                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            GradientStop { position: 0.00; color: "#5e9ee2" }
                            GradientStop { position: 0.34; color: "#9bc6ee" }
                            GradientStop { position: 0.56; color: "#d6e8f8" }
                            GradientStop { position: 0.60; color: "#4e7531" }
                            GradientStop { position: 0.84; color: "#2d481e" }
                            GradientStop { position: 1.00; color: "#1c2a14" }
                        }
                    }

                    // Soft cirrus cloud band
                    Rectangle { x: 18; y: 18; width: 112; height: 18; radius: 9; color: "#58ffffff" }
                    Rectangle { x: 52; y: 30; width: 138; height: 14; radius: 7; color: "#44ffffff" }
                    Rectangle { x: 130; y: 14; width: 92; height: 14; radius: 7; color: "#48ffffff" }

                    // Distant sunlit ridge silhouette
                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: 0
                            fillColor: "#6f966a"
                            startX: 0; startY: 112
                            PathQuad { x: 100; y: 92; controlX: 52; controlY: 88 }
                            PathQuad { x: 205; y: 100; controlX: 152; controlY: 96 }
                            PathLine { x: 280; y: 96 }
                            PathLine { x: 280; y: 145 }
                            PathLine { x: 0; y: 145 }
                        }
                    }

                    // Curved glass architectural pavilion on the right with metallic canopies
                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        // Upper facade curve
                        ShapePath {
                            strokeWidth: 0
                            fillGradient: LinearGradient {
                                x1: 148; y1: 16; x2: 280; y2: 140
                                GradientStop { position: 0.0; color: "#eef3f8" }
                                GradientStop { position: 0.45; color: "#c9d4df" }
                                GradientStop { position: 1.0; color: "#8e9ba8" }
                            }
                            startX: 168; startY: 42
                            PathQuad { x: 280; y: 16; controlX: 218; controlY: 20 }
                            PathLine { x: 280; y: 134 }
                            PathLine { x: 152; y: 134 }
                            PathQuad { x: 168; y: 42; controlX: 150; controlY: 78 }
                        }
                        // Dark sky-reflecting glass floor ribbons
                        ShapePath {
                            strokeWidth: 0; fillColor: "#46586b"
                            startX: 160; startY: 58
                            PathQuad { x: 280; y: 38; controlX: 218; controlY: 42 }
                            PathLine { x: 280; y: 54 }
                            PathQuad { x: 158; y: 72; controlX: 218; controlY: 57 }
                        }
                        ShapePath {
                            strokeWidth: 0; fillColor: "#3a4b5d"
                            startX: 156; startY: 84
                            PathQuad { x: 280; y: 66; controlX: 218; controlY: 70 }
                            PathLine { x: 280; y: 82 }
                            PathQuad { x: 155; y: 98; controlX: 218; controlY: 85 }
                        }
                        ShapePath {
                            strokeWidth: 0; fillColor: "#2d3c4c"
                            startX: 154; startY: 108
                            PathQuad { x: 280; y: 94; controlX: 218; controlY: 97 }
                            PathLine { x: 280; y: 112 }
                            PathQuad { x: 154; y: 124; controlX: 218; controlY: 113 }
                        }
                    }

                    // Sunlit walkway curving into the trees
                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: 0
                            fillGradient: LinearGradient {
                                x1: 120; y1: 130; x2: 195; y2: 155
                                GradientStop { position: 0.0; color: "#c9c5b8" }
                                GradientStop { position: 1.0; color: "#8e8b7e" }
                            }
                            startX: 130; startY: 132
                            PathQuad { x: 196; y: 155; controlX: 156; controlY: 142 }
                            PathLine { x: 126; y: 155 }
                            PathQuad { x: 122; y: 132; controlX: 118; controlY: 142 }
                        }
                    }

                    // Organic layered sunlit grove on the left (canopy shadows + warm leaf highlights)
                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: 0
                            fillGradient: LinearGradient {
                                x1: 0; y1: 56; x2: 140; y2: 155
                                GradientStop { position: 0.0; color: "#4e7c2d" }
                                GradientStop { position: 0.55; color: "#2d521b" }
                                GradientStop { position: 1.0; color: "#192d10" }
                            }
                            startX: 0; startY: 66
                            PathQuad { x: 46; y: 58; controlX: 22; controlY: 48 }
                            PathQuad { x: 88; y: 74; controlX: 70; controlY: 56 }
                            PathQuad { x: 126; y: 92; controlX: 110; controlY: 74 }
                            PathQuad { x: 148; y: 124; controlX: 144; controlY: 102 }
                            PathLine { x: 148; y: 156 }
                            PathLine { x: 0; y: 156 }
                        }
                        ShapePath {
                            strokeWidth: 0; fillColor: "#689a38"
                            startX: 14; startY: 76
                            PathQuad { x: 64; y: 74; controlX: 40; controlY: 58 }
                            PathQuad { x: 92; y: 96; controlX: 84; controlY: 76 }
                            PathQuad { x: 42; y: 106; controlX: 68; controlY: 108 }
                            PathQuad { x: 14; y: 76; controlX: 16; controlY: 94 }
                        }
                        ShapePath {
                            strokeWidth: 0; fillColor: "#7bb042"
                            startX: 62; startY: 96
                            PathQuad { x: 114; y: 102; controlX: 90; controlY: 82 }
                            PathQuad { x: 122; y: 128; controlX: 126; controlY: 114 }
                            PathQuad { x: 74; y: 128; controlX: 98; controlY: 134 }
                            PathQuad { x: 62; y: 96; controlX: 60; controlY: 114 }
                        }
                    }

                    // Bottom caption bar (matches macOS 27.3 Light/Dark Liquid Glass card footer)
                    Rectangle {
                        x: 0; y: parent.height - (Look.dark ? 48 : 30); width: parent.width; height: Look.dark ? 48 : 30
                        color: Look.dark ? "#181716" : "#eceae7"
                        Column {
                            x: 14
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Label {
                                text: qsTr("Welcome to Ambrosia")
                                font.pixelSize: 13
                                font.weight: 600
                                color: Look.dark ? "#ffffff" : "#1d1d1f"
                            }
                            Label {
                                visible: Look.dark
                                text: qsTr("Open-source desktop")
                                font.pixelSize: 11
                                color: "#a09f9d"
                            }
                        }
                    }

                    // Miniature right-edge scroll bar matching macOS 27.3 preview card
                    Rectangle {
                        x: parent.width - 10; y: 48; width: 5; height: Look.dark ? 78 : 96; radius: 2.5
                        color: Look.dark ? "#20ffffff" : "#18000000"
                        Rectangle {
                            width: parent.width; height: 22; radius: 2.5
                            color: Look.dark ? "#78ffffff" : "#66000000"
                        }
                    }
                }

                // Miniature Liquid Glass toolbar pills sampling the live blurred scene
                Row {
                    id: previewToolbar
                    x: 10
                    y: 10
                    spacing: 8
                    readonly property real frost: Look.dark ? (0.28 + page.glassTint * 0.44) : (0.34 + page.glassTint * 0.48)
                    readonly property color pillTint: Look.dark
                        ? Qt.rgba(0.14, 0.14, 0.16, frost)
                        : Qt.rgba(0.98, 0.99, 1.0, frost)
                    readonly property color pillRim: Look.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(1, 1, 1, 0.84)
                    readonly property color pillEdge: Look.dark ? Qt.rgba(0, 0, 0, 0.36) : Qt.rgba(0, 0, 0, 0.10)
                    readonly property color pillInk: Look.dark ? "#f5f5f7" : "#1d1d1f"

                    // Share + More glass pill
                    Item {
                        id: sharePill
                        width: 68; height: 32
                        Rectangle { id: shareMask; anchors.fill: parent; radius: 16; visible: false; layer.enabled: true }
                        ShaderEffectSource {
                            anchors.fill: parent
                            sourceItem: blurredScene
                            sourceRect: Qt.rect(previewToolbar.x + sharePill.x, previewToolbar.y, width, height)
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                maskEnabled: true
                                maskSource: shareMask
                            }
                        }
                        Rectangle {
                            anchors.fill: parent; radius: 16
                            color: previewToolbar.pillTint
                            border.width: 0.75; border.color: previewToolbar.pillEdge
                            Rectangle {
                                anchors.fill: parent; anchors.margins: 0.75; radius: 15.25
                                color: "transparent"; border.width: 0.75; border.color: previewToolbar.pillRim
                            }
                        }
                        Row {
                            anchors.centerIn: parent
                            spacing: 16
                            // Share box-with-up-arrow vector glyph
                            Shape {
                                width: 12; height: 14; anchors.verticalCenter: parent.verticalCenter
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    strokeColor: previewToolbar.pillInk; strokeWidth: 1.35; fillColor: "transparent"
                                    capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                                    startX: 6; startY: 8.5
                                    PathLine { x: 6; y: 1.5 }
                                    PathMove { x: 3.5; y: 4 }
                                    PathLine { x: 6; y: 1.5 }
                                    PathLine { x: 8.5; y: 4 }
                                    PathMove { x: 3.5; y: 5.5 }
                                    PathLine { x: 2; y: 5.5 }
                                    PathLine { x: 2; y: 12.5 }
                                    PathLine { x: 10; y: 12.5 }
                                    PathLine { x: 10; y: 5.5 }
                                    PathLine { x: 8.5; y: 5.5 }
                                }
                            }
                            Row {
                                spacing: 2.5; anchors.verticalCenter: parent.verticalCenter
                                Repeater {
                                    model: 3
                                    Rectangle { width: 2.5; height: 2.5; radius: 1.25; color: previewToolbar.pillInk }
                                }
                            }
                        }
                    }

                    // Tabs glass circle
                    Item {
                        id: tabsPill
                        width: 32; height: 32
                        Rectangle { id: tabsMask; anchors.fill: parent; radius: 16; visible: false; layer.enabled: true }
                        ShaderEffectSource {
                            anchors.fill: parent
                            sourceItem: blurredScene
                            sourceRect: Qt.rect(previewToolbar.x + tabsPill.x, previewToolbar.y, width, height)
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                maskEnabled: true
                                maskSource: tabsMask
                            }
                        }
                        Rectangle {
                            anchors.fill: parent; radius: 16
                            color: previewToolbar.pillTint
                            border.width: 0.75; border.color: previewToolbar.pillEdge
                            Rectangle {
                                anchors.fill: parent; anchors.margins: 0.75; radius: 15.25
                                color: "transparent"; border.width: 0.75; border.color: previewToolbar.pillRim
                            }
                        }
                        // Overlapping tabs glyph
                        Item {
                            anchors.centerIn: parent; width: 13; height: 13
                            Rectangle { x: 0; y: 3; width: 9; height: 9; radius: 2; color: "transparent"; border.width: 1.35; border.color: previewToolbar.pillInk }
                            Rectangle { x: 4; y: 0; width: 9; height: 9; radius: 2; color: "transparent"; border.width: 1.35; border.color: previewToolbar.pillInk; opacity: 0.78 }
                        }
                    }

                    // Search glass pill
                    Item {
                        id: searchPill
                        width: 140; height: 32
                        Rectangle { id: searchMask; anchors.fill: parent; radius: 16; visible: false; layer.enabled: true }
                        ShaderEffectSource {
                            anchors.fill: parent
                            sourceItem: blurredScene
                            sourceRect: Qt.rect(previewToolbar.x + searchPill.x, previewToolbar.y, width, height)
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                maskEnabled: true
                                maskSource: searchMask
                            }
                        }
                        Rectangle {
                            anchors.fill: parent; radius: 16
                            color: previewToolbar.pillTint
                            border.width: 0.75; border.color: previewToolbar.pillEdge
                            Rectangle {
                                anchors.fill: parent; anchors.margins: 0.75; radius: 15.25
                                color: "transparent"; border.width: 0.75; border.color: previewToolbar.pillRim
                            }
                        }
                        Row {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6
                            Glyph { name: "search"; size: 12; color: previewToolbar.pillInk; anchors.verticalCenter: parent.verticalCenter }
                            Label { text: qsTr("Search"); font.pixelSize: 13; color: previewToolbar.pillInk; opacity: 0.76; anchors.verticalCenter: parent.verticalCenter }
                        }
                    }
                }

                // Round the whole preview card cleanly via MultiEffect mask + subtle outer rim
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: cardMask
                    autoPaddingEnabled: false
                }
                Rectangle {
                    anchors.fill: parent
                    radius: 16
                    color: "transparent"
                    border.width: 0.5
                    border.color: Look.dark ? "#34ffffff" : "#22000000"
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
