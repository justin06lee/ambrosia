import QtCore
import QtQuick
import QtQuick.Shapes
import QtQuick.Window
import Ambrosia
import Calculator
import "calc.mjs" as Calc

// Calculator: a Mac's, measured from macOS 27's. Basic: the window 230 by
// 408, round keys 47 across and 54 apart, the display's figures 30 high
// on a line 12 from the right edge. Scientific (View ▸ Scientific): 674
// by 408, every key 60 by 48, 66 and 54 apart, six columns of functions
// to the left of the basic four. Dark in either appearance, as a Mac's
// is. Frameless: it draws its own corners and lights (KWin draws the
// shadow; App.decorate asks for it), and it can't be resized.
Window {
    id: win

    readonly property int radius: 15
    readonly property int keySize: 47
    readonly property int keyPitch: 54
    readonly property real keysX: 10.5
    readonly property real keysY: 133.5
    readonly property color face: "#212020"

    // "basic" or "scientific": kept, as a Mac's view is.
    property string mode: "basic"
    readonly property bool scientific: mode === "scientific"
    // 2nd is down: the keys with a second meaning show and do it.
    property bool second: false
    readonly property int wide: scientific ? 674 : 230
    Settings {
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/calculator.conf"
        property alias mode: win.mode
    }
    // The window as wide as its view: the limits are moved out of the way
    // first (Qt holds a new width to them) and closed on it after; KWin
    // gives back the width it kept with the window's place, once.
    function fit() {
        minimumWidth = Math.min(minimumWidth, wide);
        maximumWidth = Math.max(maximumWidth, wide);
        width = wide;
        minimumWidth = wide;
        maximumWidth = wide;
    }
    onWideChanged: fit()
    onWidthChanged: if (width !== wide) Qt.callLater(fit)
    // The scientific keys, six to a row; `also` is what a key is and says
    // while 2nd is down.
    readonly property var functionKeys: [
        { name: "(", label: "(" }, { name: ")", label: ")" }, { name: "mc", label: "mc" }, { name: "m+", label: "m+" }, { name: "m-", label: "m-" }, { name: "mr", label: "mr" },
        { name: "2nd", label: "2<sup>nd</sup>" }, { name: "sq", label: "x<sup>2</sup>" }, { name: "cube", label: "x<sup>3</sup>" }, { name: "^", label: "x<sup>y</sup>" },
        { name: "exp", label: "<i>e</i><sup>x</sup>", also: { name: "ypow", label: "y<sup>x</sup>" } }, { name: "pow10", label: "10<sup>x</sup>", also: { name: "pow2", label: "2<sup>x</sup>" } },
        { name: "inv", label: "<sup>1</sup>⁄<sub>x</sub>" }, { name: "sqrt", label: "<sup>2</sup>√x" }, { name: "cbrt", label: "<sup>3</sup>√x" }, { name: "root", label: "<sup>y</sup>√x" },
        { name: "ln", label: "ln", also: { name: "logy", label: "log<sub>y</sub>" } }, { name: "log10", label: "log<sub>10</sub>", also: { name: "log2", label: "log<sub>2</sub>" } },
        { name: "fact", label: "x!" }, { name: "sin", label: "sin", also: { name: "asin", label: "sin<sup>-1</sup>" } }, { name: "cos", label: "cos", also: { name: "acos", label: "cos<sup>-1</sup>" } },
        { name: "tan", label: "tan", also: { name: "atan", label: "tan<sup>-1</sup>" } }, { name: "e", label: "<i>e</i>" }, { name: "ee", label: "EE" },
        { name: "rand", label: "Rand" }, { name: "sinh", label: "sinh", also: { name: "asinh", label: "sinh<sup>-1</sup>" } }, { name: "cosh", label: "cosh", also: { name: "acosh", label: "cosh<sup>-1</sup>" } },
        { name: "tanh", label: "tanh", also: { name: "atanh", label: "tanh<sup>-1</sup>" } }, { name: "pi", label: "π" }, { name: "rad", label: "Rad" },
    ]

    // What has been typed (calc.mjs), and what the display says of it.
    property var sum: Calc.start()
    readonly property var shown: Calc.display(sum)
    // The key last pressed on the keyboard: its button lights for a moment.
    property string flashed: ""

    property int menusOpen: 0
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml). Yes or no, not a count: a missed word from
    // the bar must not leave the window lit for good.
    property bool shellOpen: false
    readonly property bool looksActive: active || menusOpen > 0 || shellOpen || App.active

    function press(key) {
        if (key === "2nd")
            second = !second;
        else
            sum = Calc.press(sum, key);
    }
    function typed(key) {
        flashed = key;
        unflash.restart();
        press(key);
    }
    function copy() {
        App.copy(Calc.copied(sum));
    }
    function paste() {
        const next = Calc.pasted(sum, App.clipboard());
        if (next)
            sum = next;
    }
    // A key that is also a menu item's shortcut is handed to one of the two
    // in turn, the window's own marked ambiguous: either way it runs, once.
    property var lastAct: ({ name: "", at: 0 })
    function act(name, run) {
        const now = Date.now();
        if (lastAct.name === name && now - lastAct.at < 150)
            return;
        lastAct = { name: name, at: now };
        run();
    }
    function keyPressed(event) {
        if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))
            return;
        const text = event.text;
        let key = "";
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || text === "=")
            key = "=";
        else if (event.key === Qt.Key_Escape || text === "c" || text === "C")
            key = "ac";
        else if (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete)
            key = "back";
        else if ((event.modifiers & Qt.AltModifier) && event.key === Qt.Key_Minus)
            key = "neg"; // ⌥−, as on a Mac
        else if (/^[0-9]$/.test(text))
            key = text;
        else if (text === "." || text === ",")
            key = ".";
        else if (text === "+")
            key = "+";
        else if (text === "-")
            key = "−";
        else if (text === "*" || text === "x" || text === "X")
            key = "×";
        else if (text === "/")
            key = "÷";
        else if (text === "%")
            key = "pct";
        else if (scientific && (text === "(" || text === ")" || text === "^"))
            key = text;
        else if (scientific && text === "!")
            key = "fact";
        if (key === "")
            return;
        event.accepted = true;
        typed(key);
    }

    width: 230
    height: 408
    minimumWidth: 230
    maximumWidth: 230
    minimumHeight: height
    maximumHeight: height
    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: "Calculator"
    // It opens where it was last (../kit/placing.h).
    property string frameName: "main"

    onVisibleChanged: if (visible) App.decorate(win, win.radius)
    Component.onCompleted: {
        if (visible)
            App.decorate(win, win.radius);
        fit();
        for (const key of App.keys.match(/\[[^\]]+\]|./g) ?? [])
            press(key.startsWith("[") ? key.slice(1, -1) : key);
    }
    onFrameSwapped: App.shown(win)

    Timer {
        id: unflash
        interval: 110
        onTriggered: win.flashed = ""
    }

    Shortcut { sequences: ["Ctrl+C", "Meta+C"]; onActivated: win.act("copy", win.copy); onActivatedAmbiguously: win.act("copy", win.copy) }
    Shortcut { sequences: ["Ctrl+V", "Meta+V"]; onActivated: win.act("paste", win.paste); onActivatedAmbiguously: win.act("paste", win.paste) }
    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: win.act("close", win.close); onActivatedAmbiguously: win.act("close", win.close) }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.act("minimize", win.showMinimized); onActivatedAmbiguously: win.act("minimize", win.showMinimized) }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; onActivated: win.act("basic", () => win.mode = "basic"); onActivatedAmbiguously: win.act("basic", () => win.mode = "basic") }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; onActivated: win.act("scientific", () => win.mode = "scientific"); onActivatedAmbiguously: win.act("scientific", () => win.mode = "scientific") }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: Qt.quit(); onActivatedAmbiguously: Qt.quit() }

    Loader {
        sourceComponent: Component { MenuBar { calculator: win } }
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: win.radius
        color: win.face
        border.width: 0.5
        border.color: "#33ffffff"
        focus: true
        Keys.onPressed: (event) => win.keyPressed(event)

        // The window moves by anywhere that isn't a key.
        DragHandler {
            target: null
            onActiveChanged: if (active) win.startSystemMove()
        }

        // Close and minimize; a calculator doesn't zoom.
        Row {
            id: lights
            x: 19
            y: 20
            spacing: Theme.size.windowControls.gap

            HoverHandler { id: overLights }

            Repeater {
                model: [
                    { color: Theme.windowControls.close, rim: Theme.windowControls.closeRim, glyph: Theme.windowGlyphs.close, act: () => win.close() },
                    { color: Theme.windowControls.minimize, rim: Theme.windowControls.minimizeRim, glyph: Theme.windowGlyphs.minimize, act: () => win.showMinimized() },
                    { color: Theme.windowControls.zoom, rim: Theme.windowControls.zoomRim, glyph: "", off: true, act: () => {} },
                ]

                Rectangle {
                    id: light
                    required property var modelData
                    readonly property bool lit: !modelData.off && (win.looksActive || overLights.hovered)
                    width: Theme.size.windowControls.diameter
                    height: width
                    radius: width / 2
                    color: lit ? modelData.color : "#4a4a46"
                    border.width: 0.5
                    border.color: lit ? modelData.rim : "#40000000"

                    Shape {
                        anchors.fill: parent
                        visible: overLights.hovered && !light.modelData.off
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: -1
                            fillColor: Qt.rgba(0, 0, 0, Theme.windowGlyphs.opacity)
                            PathSvg { path: light.modelData.glyph }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !light.modelData.off
                        onClicked: light.modelData.act()
                    }
                }
            }
        }

        // The sum that gave the result, small, above it.
        Text {
            x: 12
            width: parent.width - 24
            y: 96 - height
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideLeft
            text: win.shown.top
            color: "#9c9a9a"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        // Angles are in radians: said at the display's foot, as a Mac's.
        Text {
            visible: win.scientific && (win.sum.radians ?? false)
            x: 16
            y: 127 - height - 4
            text: "Rad"
            color: "#9c9a9a"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        // What is being typed, or the result: smaller as it grows longer.
        Text {
            id: figures
            x: 12
            width: parent.width - 24
            height: 40
            y: 127 - height
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignBottom
            text: win.shown.main
            color: "white"
            font.family: Theme.uiFont
            font.pixelSize: 30
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 11
        }

        Repeater {
            model: [
                { name: "back", glyph: "back", kind: "function" }, { name: "ac", label: "AC", kind: "function" },
                { name: "pct", label: "%", kind: "function" }, { name: "÷", label: "÷", kind: "operator" },
                { name: "7", label: "7" }, { name: "8", label: "8" }, { name: "9", label: "9" }, { name: "×", label: "×", kind: "operator" },
                { name: "4", label: "4" }, { name: "5", label: "5" }, { name: "6", label: "6" }, { name: "−", label: "−", kind: "operator" },
                { name: "1", label: "1" }, { name: "2", label: "2" }, { name: "3", label: "3" }, { name: "+", label: "+", kind: "operator" },
                { name: "neg", glyph: "sign" }, { name: "0", label: "0" }, { name: ".", label: "." }, { name: "=", label: "=", kind: "operator" },
            ]

            Key {
                required property var modelData
                required property int index
                x: win.scientific ? 10 + (6 + index % 4) * 66 : win.keysX + (index % 4) * win.keyPitch
                y: win.scientific ? 133 + Math.floor(index / 4) * 54 : win.keysY + Math.floor(index / 4) * win.keyPitch
                width: win.scientific ? 60 : win.keySize
                height: win.scientific ? 48 : win.keySize
                name: modelData.name
                label: modelData.label ?? ""
                glyph: modelData.glyph ?? ""
                kind: modelData.kind ?? "digit"
                lit: win.looksActive
                flashed: win.flashed === modelData.name
                onPressed: win.press(modelData.name)
            }
        }
        Repeater {
            model: win.scientific ? win.functionKeys : []

            Key {
                required property var modelData
                required property int index
                readonly property var now: win.second && modelData.also ? modelData.also : modelData
                x: 10 + (index % 6) * 66
                y: 133 + Math.floor(index / 6) * 54
                width: 60
                height: 48
                name: now.name
                // The angle key says what it would change to.
                label: now.name === "rad" ? ((win.sum.radians ?? false) ? "Deg" : "Rad") : now.label
                kind: "science"
                lit: win.looksActive
                held: now.name === "2nd" && win.second
                flashed: win.flashed === now.name
                onPressed: win.press(now.name)
            }
        }
    }
}
