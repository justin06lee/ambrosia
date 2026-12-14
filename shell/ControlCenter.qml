import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia
import org.ambrosia.glass
import "icons.js" as Icons

// The control center: one capsule module per control, on a grid of
// size.controlCenter.unit cells, floating on a pure blur with no panel.
// Opening and closing follow choreography.controlCenter: the modules fade in
// together and the on-states light up a beat later; closing drops the
// on-states first, then fades the modules.
Item {
    id: cc

    property bool open: false
    // Up while open and while fading out.
    readonly property bool shown: open || fade.running || modules.opacity > 0
    readonly property Region blurArea: Region { item: cc; radius: Theme.radius.controlCenter }

    readonly property int unit: Theme.size.controlCenter.unit
    readonly property int gap: Theme.size.controlCenter.gap
    readonly property int pad: Theme.size.controlCenter.padding
    readonly property int rowCount: Brightness.available ? 6 : 5
    // Lit on-states; off while closing and until a beat after opening.
    property bool lit: false

    width: 4 * unit + 3 * gap + 2 * pad
    height: rowCount * unit + (rowCount - 1) * gap + 2 * pad
    visible: shown

    function cell(column, row) {
        return Qt.point(pad + column * (unit + gap), pad + row * (unit + gap));
    }
    function span(cells) {
        return cells * unit + (cells - 1) * gap;
    }

    onOpenChanged: {
        lit = false;
        if (open) {
            Brightness.refresh();
            lightUp.restart();
        }
    }
    Timer {
        id: lightUp
        interval: Theme.choreography.controlCenter.lightUpDelay
        onTriggered: cc.lit = true
    }

    // Clicks between modules land here, not on the Overlay behind.
    MouseArea {
        anchors.fill: parent
    }

    Item {
        id: modules
        anchors.fill: parent
        opacity: cc.open ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                id: fade
                duration: cc.open ? Theme.choreography.controlCenter.fadeIn : Theme.choreography.controlCenter.fadeOut
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [...Theme.fade.curve, 1, 1]
            }
        }

        // Wi-Fi
        Pill {
            position: cc.cell(0, 0)
            icon: "wifi"
            title: "Wi-Fi"
            on: Networking.wifiEnabled
            readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
            readonly property var network: device?.networks.values.find(n => n.connected) ?? null
            detail: !Networking.wifiEnabled ? "Off" : network ? network.name : "Not Connected"
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            onOpened: {
                Popups.close();
                Session.settings("wifi");
            }
        }

        // Bluetooth
        Pill {
            position: cc.cell(0, 1)
            icon: "bluetooth"
            title: "Bluetooth"
            readonly property var adapter: Bluetooth.defaultAdapter
            readonly property var device: Bluetooth.devices.values.find(d => d.connected) ?? null
            on: adapter?.enabled ?? false
            enabled: adapter !== null
            detail: !adapter ? "Unavailable" : !adapter.enabled ? "Off" : device ? device.name : "On"
            onToggled: adapter.enabled = !adapter.enabled
            onOpened: {
                Popups.close();
                Session.settings("bluetooth");
            }
        }

        // Now Playing
        Module {
            id: nowPlaying
            readonly property point position: cc.cell(2, 0)
            readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
            x: position.x
            y: position.y
            width: cc.span(2)
            height: cc.span(2)
            radius: 26

            // The album art (only shown when a player is active, matching macOS 27.2.1).
            Item {
                id: art
                visible: nowPlaying.player !== null
                x: Theme.space.s4
                y: Theme.space.s4
                width: 36
                height: 36

                Repeater {
                    model: Theme.color.shadow.control.layers

                    RectangularShadow {
                        required property var modelData
                        x: modelData.x
                        y: modelData.y
                        width: art.width
                        height: art.height
                        radius: Theme.radius.control
                        blur: modelData.blur
                        color: Qt.alpha(Theme.color.shadow.control.color, modelData.opacity)
                    }
                }
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: "transparent"
                        fillGradient: LinearGradient {
                            x2: art.width
                            y2: art.height
                            GradientStop { position: 0; color: Theme.color.palette.yellow }
                            GradientStop { position: 0.55; color: Theme.color.palette.orange }
                            GradientStop { position: 1; color: Theme.color.palette.pink }
                        }
                        PathSvg { path: Icons.rect(0, 0, art.width, art.height, Theme.radius.control) }
                    }
                }
                ClippingRectangle {
                    anchors.fill: parent
                    radius: Theme.radius.control
                    color: "transparent"

                    Image {
                        anchors.fill: parent
                        source: nowPlaying.player?.trackArtUrl ?? ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: status === Image.Ready
                    }
                }
            }

            Column {
                anchors { left: parent.left; right: parent.right; bottom: transport.top; margins: Theme.space.s4; bottomMargin: Theme.space.s2 }

                Label {
                    width: parent.width
                    text: nowPlaying.player?.trackTitle || "Not Playing"
                    style: Theme.text.headline
                    elide: Text.ElideRight
                }
                Label {
                    width: parent.width
                    visible: text !== ""
                    text: nowPlaying.player?.trackArtist ?? ""
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    elide: Text.ElideRight
                }
            }

            Row {
                id: transport
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: Theme.space.s4 + Theme.space.s1; bottomMargin: Theme.space.s3 }
                spacing: (width - 20 - 26 - 20) / 2
                enabled: nowPlaying.player !== null

                Transport { icon: "back"; size: 20; enabled: nowPlaying.player?.canGoPrevious ?? false; onClicked: nowPlaying.player.previous() }
                Transport {
                    icon: nowPlaying.player?.isPlaying ? "pause" : "play"
                    size: 26
                    enabled: nowPlaying.player?.canTogglePlaying ?? false
                    onClicked: nowPlaying.player.togglePlaying()
                }
                Transport { icon: "forward"; size: 20; enabled: nowPlaying.player?.canGoNext ?? false; onClicked: nowPlaying.player.next() }
            }
        }

        // Focus: Do Not Disturb holds notification banners back.
        Pill {
            position: cc.cell(0, 2)
            icon: "moon"
            title: "Focus"
            detail: on ? "Do Not Disturb" : ""
            on: Settings.doNotDisturb
            onToggled: Settings.doNotDisturb = !Settings.doNotDisturb
            onOpened: Settings.doNotDisturb = !Settings.doNotDisturb
        }

        Circle {
            position: cc.cell(2, 2)
            icon: "nightlight"
            on: Appearance.nightLight
            onToggled: Appearance.setNightLight(!Appearance.nightLight)
        }

        Circle {
            position: cc.cell(3, 2)
            icon: "contrast"
            on: Settings.dark
            monochromeOn: true
            onToggled: Appearance.setDark(!Settings.dark)
        }

        // Display brightness, when the display can be dimmed.
        Bar {
            visible: Brightness.available
            position: cc.cell(0, 3)
            title: "Display"
            value: Brightness.value
            lowIcon: "sun"
            highIcon: "sun"
            onMoved: value => Brightness.set(value)
        }

        // Sound, and its output at the end.
        Bar {
            id: sound
            readonly property var sink: Pipewire.defaultAudioSink
            position: cc.cell(0, Brightness.available ? 4 : 3)
            title: "Sound"
            enabled: !!sink?.audio
            value: sink?.audio?.muted ? 0 : (sink?.audio?.volume ?? 0)
            lowIcon: sink?.audio?.muted ? "speakerOff" : "speaker"
            endButton: "speakerbox"
            onMoved: value => {
                sink.audio.muted = false;
                sink.audio.volume = value;
            }
            onLowIconClicked: sink.audio.muted = !sink.audio.muted
            onEndClicked: {
                Popups.close();
                Session.settings("sound");
            }

            PwObjectTracker { objects: [sound.sink] }
        }

        // Accent
        Module {
            readonly property point position: cc.cell(0, Brightness.available ? 5 : 4)
            x: position.x
            y: position.y
            width: cc.span(4)
            height: cc.unit

            Column {
                anchors { left: parent.left; right: parent.right; margins: Theme.space.s4; verticalCenter: parent.verticalCenter }
                spacing: Theme.space.s2

                Label {
                    text: "Accent"
                    style: Theme.text.headline
                }

                Row {
                    x: Theme.space.s1
                    width: parent.width - 2 * Theme.space.s1
                    spacing: (width - 8 * 20) / 7

                    Repeater {
                        model: ["blue", "purple", "pink", "red", "orange", "honey", "green", "graphite"]

                        Item {
                            id: swatch
                            required property string modelData
                            readonly property bool chosen: Settings.accent === modelData
                            width: 20
                            height: 20

                            // Chosen: ringed in its color, a little apart.
                            Rectangle {
                                anchors.centerIn: parent
                                visible: swatch.chosen
                                width: 28
                                height: 28
                                radius: 14
                                color: Theme.color.accents[swatch.modelData].bg
                            }
                            Rectangle {
                                anchors.centerIn: parent
                                visible: swatch.chosen
                                width: 24
                                height: 24
                                radius: 12
                                color: Theme.color.bg.elevated
                            }
                            Rectangle {
                                anchors.fill: parent
                                radius: 10
                                color: Theme.color.accents[swatch.modelData].bg
                                border.width: 0.5
                                border.color: Qt.rgba(0, 0, 0, 0.15)
                                scale: swatchArea.containsMouse ? 1.1 : 1
                                Behavior on scale { SpringAnimation { spring: 6; damping: 0.4 } }
                            }
                            MouseArea {
                                id: swatchArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: Appearance.setAccent(swatch.modelData)
                            }
                        }
                    }
                }
            }
        }
    }

    // Soft floating elevation for Control Center modules, passed to Glass.shadow
    // so Glass's hole-cutout keeps the shadow strictly outside the glass pane.
    readonly property QtObject moduleShadow: QtObject {
        readonly property color color: "#000000"
        readonly property var layers: [{ x: 0, y: 4, blur: 18, spread: 0, opacity: Theme.dark ? 0.14 : 0.12 }]
    }

    // A module: a floating Liquid Glass capsule with hole-cutout drop shadow
    // and native compositor specular rim + refraction (no container backdrop).
    component Module: Item {
        id: mod
        property real radius: Theme.radius.module

        Glass {
            anchors.fill: parent
            material: "thin"
            radius: mod.radius
            shadow: cc.moduleShadow
            ring: true
        }
    }

    // A round toggle: on is a solid circle, accent with a white glyph in light
    // mode, white with an accent glyph in dark.
    component Toggle: Rectangle {
        id: toggle
        property string icon
        property bool on
        property real glyph: 18
        signal clicked

        readonly property bool showOn: on && cc.lit
        width: Theme.size.controlCenter.toggle
        height: width
        radius: width / 2
        color: showOn ? (Theme.dark ? Theme.color.label.primary : Theme.accent.bg) : Theme.color.fill.primary
        scale: toggleArea.pressed ? 0.92 : 1
        Behavior on color { ColorAnimation { duration: cc.lit ? Theme.choreography.controlCenter.lightUp : 0 } }
        Behavior on scale { SpringAnimation { spring: 8; damping: 0.5 } }

        Icon {
            anchors.centerIn: parent
            name: toggle.icon
            size: toggle.glyph
            color: toggle.showOn ? (Theme.dark ? Theme.accent.bg : Theme.accent.fg) : Theme.color.label.primary
        }
        MouseArea {
            id: toggleArea
            anchors.fill: parent
            onClicked: toggle.clicked()
        }
    }

    // Toggle, title and detail on a two-cell capsule. The toggle switches it;
    // the rest of the capsule opens its settings.
    component Pill: Module {
        id: pill
        property point position
        property string icon
        property string title
        property string detail
        property bool on
        signal toggled
        signal opened

        x: position.x
        y: position.y
        width: cc.span(2)
        height: cc.unit
        opacity: enabled ? 1 : 0.5

        MouseArea {
            anchors.fill: parent
            onClicked: pill.opened()
        }
        Toggle {
            id: pillToggle
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            icon: pill.icon
            on: pill.on
            onClicked: pill.toggled()
        }
        Column {
            anchors { left: pillToggle.right; right: parent.right; leftMargin: Theme.space.s3; rightMargin: Theme.space.s2; verticalCenter: parent.verticalCenter }

            Label {
                width: parent.width
                text: pill.title
                style: Theme.text.headline
                elide: Text.ElideRight
            }
            Label {
                width: parent.width
                visible: text !== ""
                text: pill.detail
                style: Theme.text.caption
                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.78) : Theme.color.label.secondary
                elide: Text.ElideRight
            }
        }
    }

    // A one-cell round Liquid Glass control: floating thin glass when off,
    // solid white disc with black/accent glyph when on (matching macOS 27.2.1).
    component Circle: Item {
        id: circ
        property point position
        property string icon
        property bool on
        property bool monochromeOn: false
        signal toggled

        readonly property bool showOn: on && cc.lit
        x: position.x
        y: position.y
        width: cc.unit
        height: cc.unit
        scale: circArea.pressed ? 0.92 : 1
        Behavior on scale { SpringAnimation { spring: 8; damping: 0.5 } }

        Glass {
            anchors.fill: parent
            visible: !circ.showOn
            material: "thin"
            radius: circ.width / 2
            shadow: cc.moduleShadow
            ring: true
        }

        RectangularShadow {
            visible: circ.showOn
            x: 0
            y: 4
            width: circ.width
            height: circ.height
            radius: circ.width / 2
            blur: 18
            color: Qt.rgba(0, 0, 0, Theme.dark ? 0.14 : 0.12)
        }

        Rectangle {
            anchors.fill: parent
            visible: circ.showOn
            radius: circ.width / 2
            color: Theme.dark ? "#ffffff" : Theme.accent.bg
        }

        Icon {
            anchors.centerIn: parent
            name: circ.icon
            size: 22
            color: circ.showOn
                ? (Theme.dark ? (circ.monochromeOn ? "#000000" : Theme.accent.bg) : Theme.accent.fg)
                : Theme.color.label.primary
        }
        MouseArea {
            id: circArea
            anchors.fill: parent
            onClicked: circ.toggled()
        }
    }

    component Transport: Item {
        id: transportButton
        property string icon
        property real size
        signal clicked
        width: size
        height: size
        opacity: enabled ? 1 : 0.4
        scale: transportArea.pressed ? 0.9 : 1
        Behavior on scale { SpringAnimation { spring: 8; damping: 0.5 } }

        Icon {
            anchors.centerIn: parent
            name: transportButton.icon
            size: transportButton.size
            color: Theme.color.label.primary
        }
        MouseArea {
            id: transportArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: transportButton.clicked()
        }
    }

    // A titled slider across the grid, the title over it, both centered in
    // the module. Drag or click the track to set it. `endButton` puts a round
    // button at its end, as Sound's output.
    component Bar: Module {
        id: barModule
        property point position
        property string title
        property real value
        property string lowIcon
        property string highIcon
        property string endButton
        signal moved(real value)
        signal lowIconClicked
        signal endClicked

        x: position.x
        y: position.y
        width: cc.span(4)
        height: cc.unit
        opacity: enabled ? 1 : 0.5

        Column {
            anchors { left: parent.left; right: parent.right; margins: Theme.space.s4; verticalCenter: parent.verticalCenter }
            spacing: Theme.space.s2

            Label {
                text: barModule.title
                style: Theme.text.headline
            }

            Row {
                width: parent.width
                spacing: Theme.space.s2

                Icon {
                    id: low
                    anchors.verticalCenter: parent.verticalCenter
                    name: barModule.lowIcon
                    size: barModule.highIcon ? 13 : 16

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
                        onClicked: barModule.lowIconClicked()
                    }
                }

                Item {
                    id: track
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - low.width - parent.spacing
                        - (high.visible ? high.width + parent.spacing : 0)
                        - (end.visible ? end.width + parent.spacing : 0)
                    height: 16

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: Theme.size.controlCenter.track
                        radius: height / 2
                        color: Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.14)

                        Rectangle {
                            width: parent.width * Math.max(0, Math.min(1, barModule.value))
                            height: parent.height
                            radius: Math.min(width, height) / 2
                            color: Theme.dark ? "#ffffff" : Theme.color.label.primary
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        anchors.topMargin: -8
                        anchors.bottomMargin: -8
                        preventStealing: true
                        function set(mouseX) {
                            barModule.moved(Math.max(0, Math.min(1, mouseX / track.width)));
                        }
                        onPressed: mouse => set(mouse.x)
                        onPositionChanged: mouse => set(mouse.x)
                    }
                }

                Icon {
                    id: high
                    visible: barModule.highIcon !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    name: barModule.highIcon
                    size: 19
                }

                Rectangle {
                    id: end
                    visible: barModule.endButton !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: 28
                    height: 28
                    radius: 14
                    color: Theme.color.fill.primary
                    scale: endArea.pressed ? 0.92 : 1
                    Behavior on scale { SpringAnimation { spring: 8; damping: 0.5 } }

                    Icon {
                        anchors.centerIn: parent
                        name: barModule.endButton
                        size: 15
                    }
                    MouseArea {
                        id: endArea
                        anchors.fill: parent
                        onClicked: barModule.endClicked()
                    }
                }
            }
        }
    }
}
