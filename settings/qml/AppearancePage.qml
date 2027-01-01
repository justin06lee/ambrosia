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
    readonly property string folderColor: Preferences.all.folderColor ?? "auto"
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

    function folderDotColor() {
        if (folderColor === "auto")
            return Look.accentBlue;
        const hit = highlightItems.find(item => item.value === folderColor);
        return hit ? hit.dot : Look.accentBlue;
    }

    Box {
        Item {
            width: parent.width
            height: 86
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: Look.boxPadding
                text: qsTr("Appearance")
            }
            Row {
                anchors.left: parent.left
                anchors.leftMargin: 220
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: Look.boxPadding
                text: qsTr("Liquid Glass")
            }
            // Scenic preview card showing a miniature Liquid Glass toolbar
            // with real blurred backdrop refraction responding live to glassTint.
            Rectangle {
                id: cardMask
                width: 283; height: 180; radius: 16
                visible: false
                layer.enabled: true
            }
            // Blurred sibling copy of the scene (outside glassPreview so MultiEffect blur
            // never expands glassPreview's layer bounds) for authentic Liquid Glass refraction.
            Item {
                id: blurredScene
                anchors.left: parent.left
                anchors.leftMargin: 182
                y: 10; width: 283; height: 180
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
                anchors.left: parent.left
                anchors.leftMargin: 182
                y: 10
                width: 283
                height: 180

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
                    Item {
                        anchors.fill: parent
                        LayoutMirroring.enabled: false
                        LayoutMirroring.childrenInherit: true
                        Rectangle { anchors.left: parent.left; anchors.leftMargin: 18; y: 18; width: 112; height: 18; radius: 9; color: "#58ffffff" }
                        Rectangle { anchors.left: parent.left; anchors.leftMargin: 52; y: 30; width: 138; height: 14; radius: 7; color: "#44ffffff" }
                        Rectangle { anchors.left: parent.left; anchors.leftMargin: 130; y: 14; width: 92; height: 14; radius: 7; color: "#48ffffff" }
                    }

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
                        anchors.left: parent.left; anchors.right: parent.right
                        y: parent.height - (Look.dark ? 78 : 34); height: Look.dark ? 78 : 34
                        color: Look.dark ? "#14120f" : "#e9e5df"
                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: 14
                            anchors.right: parent.right
                            anchors.rightMargin: 18
                            y: Look.dark ? 15 : 14
                            spacing: Look.dark ? 4 : 2
                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: qsTr("Welcome to Ambrosia")
                                font.family: Theme.uiFont
                                font.pixelSize: Look.dark ? 15 : 14
                                font.weight: 700
                                color: Look.dark ? "#ffffff" : "#1d1d1f"
                                renderType: Text.NativeRendering
                                font.variableAxes: ({ "opsz": 15 })
                            }
                            Text {
                                visible: Look.dark
                                width: parent.width
                                elide: Text.ElideRight
                                text: qsTr("Open-source desktop")
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                color: "#9e9d9b"
                                renderType: Text.NativeRendering
                                font.variableAxes: ({ "opsz": 13 })
                            }
                            Text {
                                visible: Look.dark
                                width: parent.width
                                elide: Text.ElideRight
                                text: qsTr("Built on Arch Linux with Liquid Glass")
                                font.family: Theme.uiFont
                                font.pixelSize: 12
                                color: "#d4d3d1"
                                topPadding: 5
                                renderType: Text.NativeRendering
                                font.variableAxes: ({ "opsz": 12 })
                            }
                        }
                    }

                    // Miniature right-edge scroll bar matching macOS 27.3 preview card
                    Rectangle {
                        anchors.right: parent.right; anchors.rightMargin: 3; y: 52; width: 10; height: Look.dark ? 86 : 112; radius: 5
                        color: Look.dark ? "#28ffffff" : "#1c000000"
                        Rectangle {
                            y: 2; width: parent.width; height: 20; radius: 5
                            color: Look.dark ? "#88ffffff" : "#6c000000"
                        }
                    }
                }

                // Miniature Liquid Glass toolbar pills sampling the live blurred scene
                Row {
                    id: previewToolbar
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    y: 8
                    spacing: 6
                    readonly property real frost: Look.dark ? (0.24 + page.glassTint * 0.40) : (0.34 + page.glassTint * 0.46)
                    readonly property color pillTint: Look.dark
                        ? Qt.rgba(0.32, 0.34, 0.38, frost)
                        : Qt.rgba(0.98, 0.99, 1.0, frost)
                    readonly property color pillRim: Look.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(1, 1, 1, 0.88)
                    readonly property color pillEdge: Look.dark ? Qt.rgba(0, 0, 0, 0.32) : Qt.rgba(0, 0, 0, 0.09)
                    readonly property color pillInk: Look.dark ? "#f5f5f7" : "#1d1d1f"
                    readonly property color searchPlaceholderInk: Look.dark ? Qt.rgba(1, 1, 1, 0.58) : Qt.rgba(0, 0, 0, 0.44)

                    // Share + More glass pill
                    Item {
                        id: sharePill
                        width: 74; height: 36
                        Rectangle { id: shareMask; anchors.fill: parent; radius: 18; visible: false; layer.enabled: true }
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
                            anchors.fill: parent; radius: 18
                            color: previewToolbar.pillTint
                            border.width: 0.85; border.color: previewToolbar.pillRim
                        }
                        Row {
                            anchors.centerIn: parent
                            spacing: 14
                            // Share box-with-up-arrow vector glyph
                            Shape {
                                width: 17; height: 20; anchors.verticalCenter: parent.verticalCenter
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    strokeColor: previewToolbar.pillInk; strokeWidth: 1.75; fillColor: "transparent"
                                    capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                                    startX: 8.5; startY: 11.5
                                    PathLine { x: 8.5; y: 1.5 }
                                    PathMove { x: 4.8; y: 5.2 }
                                    PathLine { x: 8.5; y: 1.5 }
                                    PathLine { x: 12.2; y: 5.2 }
                                    PathMove { x: 4.8; y: 7.5 }
                                    PathLine { x: 2.2; y: 7.5 }
                                    PathLine { x: 2.2; y: 18.2 }
                                    PathLine { x: 14.8; y: 18.2 }
                                    PathLine { x: 14.8; y: 7.5 }
                                    PathLine { x: 12.2; y: 7.5 }
                                }
                            }
                            Row {
                                spacing: 3.5; anchors.verticalCenter: parent.verticalCenter
                                Repeater {
                                    model: 3
                                    Rectangle { width: 3.5; height: 3.5; radius: 1.75; color: previewToolbar.pillInk }
                                }
                            }
                        }
                    }

                    // Tabs glass circle
                    Item {
                        id: tabsPill
                        width: 36; height: 36
                        Rectangle { id: tabsMask; anchors.fill: parent; radius: 18; visible: false; layer.enabled: true }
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
                            anchors.fill: parent; radius: 18
                            color: previewToolbar.pillTint
                            border.width: 0.85; border.color: previewToolbar.pillRim
                        }
                        // Overlapping tabs glyph
                        Item {
                            anchors.centerIn: parent; width: 18; height: 18
                            LayoutMirroring.enabled: false
                            LayoutMirroring.childrenInherit: true
                            Rectangle { anchors.left: parent.left; y: 4.5; width: 13; height: 13; radius: 3; color: "transparent"; border.width: 1.7; border.color: previewToolbar.pillInk }
                            Rectangle { anchors.left: parent.left; anchors.leftMargin: 5; y: 0; width: 13; height: 13; radius: 3; color: "transparent"; border.width: 1.7; border.color: previewToolbar.pillInk; opacity: 0.85 }
                        }
                    }

                    // Search glass pill
                    Item {
                        id: searchPill
                        width: 149; height: 36
                        Rectangle { id: searchMask; anchors.fill: parent; radius: 18; visible: false; layer.enabled: true }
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
                            anchors.fill: parent; radius: 18
                            color: previewToolbar.pillTint
                            border.width: 0.85; border.color: previewToolbar.pillRim
                        }
                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6.5
                            Glyph { name: "search"; size: 16.5; color: previewToolbar.searchPlaceholderInk; anchors.verticalCenter: parent.verticalCenter }
                            Text {
                                text: qsTr("Search")
                                font.family: Theme.uiFont
                                font.pixelSize: 14
                                font.weight: 500
                                color: previewToolbar.searchPlaceholderInk
                                anchors.verticalCenter: parent.verticalCenter
                                renderType: Text.NativeRendering
                                font.variableAxes: ({ "opsz": 14 })
                            }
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
                anchors.left: parent.left
                anchors.leftMargin: 191
                y: 203
                trackWidth: 219
                ticks: 2
                minGlyph: "glassClear"
                maxGlyph: "glassTinted"
                minSize: 18
                maxSize: 18
                lead: 22
                maxGap: 6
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
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: Look.boxPadding
                text: qsTr("Color")
            }
            Row {
                anchors.left: parent.left
                anchors.leftMargin: 144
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
                            anchors.horizontalCenter: swatchDot.horizontalCenter
                            y: 0; width: 32; height: 32; radius: 16
                            color: "transparent"; border.width: 2; border.color: Look.focusRing
                        }

                        // Solid accent swatch (all except Multicolor)
                        Rectangle {
                            id: swatchDot
                            visible: !swatch.isMulti
                            anchors.left: parent.left
                            anchors.leftMargin: 2
                            y: 4
                            width: 24
                            height: 24
                            radius: 12
                            color: swatch.modelData.color
                        }
                        // Multicolor smooth continuous rainbow wheel swatch
                        Item {
                            visible: swatch.isMulti
                            anchors.left: parent.left
                            anchors.leftMargin: 2
                            y: 4
                            width: 24
                            height: 24
                            Canvas {
                                anchors.fill: parent
                                renderStrategy: Canvas.Cooperative
                                onPaint: {
                                    var ctx = getContext("2d");
                                    if (!ctx) return;
                                    ctx.clearRect(0, 0, width, height);
                                    var cx = width / 2, cy = height / 2, r = 11.8;
                                    // Measured macOS 27.3 Multicolor wheel RGB stops every 30° from 0° (3 o'clock) clockwise
                                    var stops = [
                                        [253, 31, 43],   // 0° red
                                        [252, 159, 3],   // 30° orange
                                        [187, 184, 16],  // 60° warm yellow
                                        [130, 185, 57],  // 90° leaf green
                                        [54, 186, 147],  // 120° mint-teal
                                        [3, 185, 214],   // 150° cyan
                                        [24, 151, 221],  // 180° sky blue
                                        [50, 113, 228],  // 210° cobalt blue
                                        [76, 90, 232],   // 240° indigo
                                        [121, 68, 223],  // 270° purple
                                        [169, 50, 211],  // 300° violet
                                        [253, 52, 142]   // 330° pink
                                    ];
                                    var steps = 96;
                                    for (var i = 0; i < steps; i++) {
                                        var a0 = (i / steps) * Math.PI * 2;
                                        var a1 = ((i + 1.5) / steps) * Math.PI * 2;
                                        var pos = (i / steps) * 12;
                                        var i0 = Math.floor(pos) % 12;
                                        var i1 = (i0 + 1) % 12;
                                        var f = pos - Math.floor(pos);
                                        var cr = Math.round(stops[i0][0] + (stops[i1][0] - stops[i0][0]) * f);
                                        var cg = Math.round(stops[i0][1] + (stops[i1][1] - stops[i0][1]) * f);
                                        var cb = Math.round(stops[i0][2] + (stops[i1][2] - stops[i0][2]) * f);
                                        ctx.beginPath();
                                        ctx.moveTo(cx, cy);
                                        ctx.arc(cx, cy, r, a0, a1, false);
                                        ctx.closePath();
                                        ctx.fillStyle = "rgb(" + cr + "," + cg + "," + cb + ")";
                                        ctx.fill();
                                    }
                                    var g = ctx.createRadialGradient(cx, cy, 0, cx, cy, r);
                                    g.addColorStop(0.0, "rgba(6,182,214,0.38)");
                                    g.addColorStop(0.45, "rgba(6,182,214,0.0)");
                                    g.addColorStop(1.0, "rgba(0,0,0,0.06)");
                                    ctx.beginPath();
                                    ctx.arc(cx, cy, r, 0, Math.PI * 2);
                                    ctx.fillStyle = g;
                                    ctx.fill();
                                }
                            }
                        }
                        // Active selection ring
                        Rectangle {
                            visible: swatch.chosen
                            anchors.horizontalCenter: swatchDot.horizontalCenter
                            y: 0.5
                            width: 31
                            height: 31
                            radius: 15.5
                            color: "transparent"
                            border.width: 2.25
                            border.color: swatch.isMulti ? Look.accentBlue : swatch.modelData.color
                        }
                        Label {
                            visible: swatch.chosen
                            anchors.horizontalCenter: swatchDot.horizontalCenter
                            y: 32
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
                    width: 16
                    height: 16
                    radius: 8
                    color: (page.highlightColor === "auto" && page.isMulticolor) ? "transparent" : page.highlightDotColor()
                    gradient: (page.highlightColor === "auto" && page.isMulticolor) ? autoHighlightGrad : null
                    Gradient {
                        id: autoHighlightGrad
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#ac99d6" }
                        GradientStop { position: 0.5; color: "#d69bb8" }
                        GradientStop { position: 1.0; color: "#ffa099" }
                    }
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

    // Separate card for Icon & widget style + Folder color (10 pt below Theme card, as on macOS 27.3)
    Box {
        Item {
            width: parent.width
            height: 88
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: Look.boxPadding
                text: qsTr("Icon & widget style")
            }
            Row {
                anchors.left: parent.left
                anchors.leftMargin: 261.5
                y: 8
                spacing: 3.5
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
                            // Sun disc + layered cumulus cloud silhouette
                            Item {
                                anchors.fill: parent
                                LayoutMirroring.enabled: false
                                LayoutMirroring.childrenInherit: true
                                Rectangle {
                                    anchors.left: parent.left; anchors.leftMargin: 13.5; y: 5.5; width: 10.5; height: 10.5; radius: 5.25
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: Qt.lighter(styleTile.modelData.sun, 1.12) }
                                        GradientStop { position: 1.0; color: Qt.darker(styleTile.modelData.sun, 1.10) }
                                    }
                                }
                                Rectangle {
                                    anchors.left: parent.left; anchors.leftMargin: 8.5; y: 9.5; width: 11; height: 11; radius: 5.5
                                    color: styleTile.modelData.fg
                                    opacity: styleTile.modelData.id === "clear" ? 0.78 : 0.96
                                }
                                Rectangle {
                                    anchors.left: parent.left; anchors.leftMargin: 4.5; y: 12.5; width: 18; height: 9.5; radius: 4.75
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: styleTile.modelData.fg }
                                        GradientStop { position: 1.0; color: Qt.darker(styleTile.modelData.fg, 1.18) }
                                    }
                                    opacity: styleTile.modelData.id === "clear" ? 0.80 : 0.98
                                }
                            }
                        }
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 40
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
        Item {
            width: parent.width
            height: 40
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -2
                text: qsTr("Folder color")
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -2
                spacing: 8
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16
                    height: 16
                    radius: 8
                    color: page.folderDotColor()
                }
                PopUpButton {
                    anchors.verticalCenter: parent.verticalCenter
                    items: page.highlightItems
                    current: page.folderColor
                    onChosen: (value) => Preferences.set("folderColor", value)
                }
            }
        }
    }

    SectionHeading {
        text: qsTr("Windows")
    }
    Box {
        FormRow {
            height: 37.5
            label: qsTr("Sidebar icon size")
            PopUpButton {
                items: [
                    { text: qsTr("Small"), value: "small" },
                    { text: qsTr("Medium"), value: "medium" },
                    { text: qsTr("Large"), value: "large" },
                ]
                current: Preferences.all.sidebarIconSize ?? "medium"
                onChosen: (value) => Preferences.set("sidebarIconSize", value)
            }
        }
        FormRow {
            height: 36.5
            label: qsTr("Tint window background with wallpaper color")
            Switch {
                checked: Preferences.all.wallpaperTint ?? true
                onToggled: Preferences.set("wallpaperTint", !checked)
            }
        }
    }
    Box {
        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Look.boxPadding
            anchors.rightMargin: Look.boxPadding
            topPadding: 10
            bottomPadding: 6
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                height: 21.5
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
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Look.boxPadding
            anchors.rightMargin: Look.boxPadding
            topPadding: 10
            bottomPadding: 7
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                height: 21
                text: qsTr("Click in the scroll bar to")
            }
            RadioRow {
                text: qsTr("Jump to the next page")
                checked: !Preferences.jumpToClick
                onClicked: Preferences.jumpToClick = false
            }
            RadioRow {
                text: qsTr("Jump to the spot that\u2019s clicked")
                checked: Preferences.jumpToClick
                onClicked: Preferences.jumpToClick = true
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 34
        Row {
            anchors.right: parent.right
            y: 10
            spacing: 10
            PushButton {
                onWindow: true
                text: qsTr("More in Accessibility Settings\u2026")
                onClicked: page.settings.choose("accessibility")
            }
            HelpButton {
                topic: "appearance"
            }
        }
    }
}
