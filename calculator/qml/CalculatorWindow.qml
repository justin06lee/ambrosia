import QtCore
import QtQuick
import QtQuick.Shapes
import QtQuick.Window
import Ambrosia
import Calculator
import "calc.mjs" as Calc
import "prog.mjs" as Prog

// Calculator: a Mac's, measured from macOS 27's. Basic: the window 230 by
// 408, round keys 47 across and 54 apart, the display's figures 30 high
// on a line 12 from the right edge. Scientific (View ▸ Scientific): 674
// by 408, every key 60 by 48, 66 and 54 apart, six columns of functions
// to the left of the basic four. Programmer (View ▸ Programmer): 488 by
// 582 (505 with the bits hidden), seven columns of keys 61 by 48, the
// bases and the bits between them and the display (ProgrammerPanel.qml);
// its arithmetic is prog.mjs's, whole numbers of 64 bits. Dark in either
// appearance, as a Mac's is. Frameless: it draws its own corners and lights (KWin draws the
// shadow; App.decorate asks for it), and it can't be resized.
Window {
    id: win

    readonly property int radius: 15
    readonly property int keySize: 47
    readonly property int keyPitch: 54
    readonly property real keysX: 10.5
    readonly property real keysY: 133.5
    readonly property color face: "#212020"

    // "basic", "scientific" or "programmer": kept, as a Mac's view is
    // (changed by setMode: each has its own kind of sum).
    property string mode: "basic"
    readonly property bool scientific: mode === "scientific"
    readonly property bool programmer: mode === "programmer"
    // 2nd is down: the keys with a second meaning show and do it.
    property bool second: false
    // The Programmer view's: the base numbers are shown and typed in, the
    // character shown for the value ("none", "ascii", "unicode"), whether
    // the bits show. Kept, as a Mac's are.
    property int base: 16
    property string charMode: "none"
    property bool binaryShown: true
    readonly property int wide: scientific ? 674 : programmer ? 488 : 230
    readonly property int tall: programmer ? (binaryShown ? 582 : 505) : 408
    // Where the programmer's keys begin.
    readonly property int progKeysY: binaryShown ? 254 : 177
    Settings {
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/calculator.conf"
        property alias mode: win.mode
        property alias base: win.base
        property alias charMode: win.charMode
        property alias binaryShown: win.binaryShown
    }
    // The window as large as its view: the limits are moved out of the way
    // first (Qt holds a new size to them) and closed on it after; KWin
    // gives back the size it kept with the window's place, once.
    function fit() {
        minimumWidth = Math.min(minimumWidth, wide);
        maximumWidth = Math.max(maximumWidth, wide);
        minimumHeight = Math.min(minimumHeight, tall);
        maximumHeight = Math.max(maximumHeight, tall);
        width = wide;
        height = tall;
        minimumWidth = wide;
        maximumWidth = wide;
        minimumHeight = tall;
        maximumHeight = tall;
    }
    onWideChanged: fit()
    onTallChanged: fit()
    onWidthChanged: if (width !== wide) Qt.callLater(fit)
    onHeightChanged: if (height !== tall) Qt.callLater(fit)
    // Another view: a new sum of its kind (set first: an empty sum is one
    // either arithmetic can show).
    function setMode(to) {
        if (to === mode)
            return;
        second = false;
        sum = to === "programmer" ? Prog.start(base) : Calc.start();
        mode = to;
    }
    function setBase(to) {
        base = to;
        sum = Prog.withBase(sum, to);
    }
    function toggleBit(place) {
        sum = Prog.toggled(sum, place);
    }
    // The programmer's keys, seven to a row.
    readonly property var programmerKeys: [
        { name: "back", glyph: "back", kind: "science" }, { name: "(", label: "(", kind: "science" }, { name: ")", label: ")", kind: "science" },
        { name: "D", label: "D" }, { name: "E", label: "E" }, { name: "F", label: "F" }, { name: "ac", label: "AC", kind: "function" },
        { name: "AND", label: "AND", kind: "science" }, { name: "OR", label: "OR", kind: "science" }, { name: "XOR", label: "XOR", kind: "science" },
        { name: "A", label: "A" }, { name: "B", label: "B" }, { name: "C", label: "C" }, { name: "÷", label: "÷", kind: "operator" },
        { name: "NOR", label: "NOR", kind: "science" }, { name: "<<", label: "&lt;&lt;", kind: "science" }, { name: ">>", label: "&gt;&gt;", kind: "science" },
        { name: "7", label: "7" }, { name: "8", label: "8" }, { name: "9", label: "9" }, { name: "×", label: "×", kind: "operator" },
        { name: "NOT", label: "NOT", kind: "science" }, { name: "X<<Y", label: "X&lt;&lt;Y", kind: "science" }, { name: "X>>Y", label: "X&gt;&gt;Y", kind: "science" },
        { name: "4", label: "4" }, { name: "5", label: "5" }, { name: "6", label: "6" }, { name: "−", label: "−", kind: "operator" },
        { name: "NEG", label: "NEG", kind: "science" }, { name: "RoL", label: "RoL", kind: "science" }, { name: "RoR", label: "RoR", kind: "science" },
        { name: "1", label: "1" }, { name: "2", label: "2" }, { name: "3", label: "3" }, { name: "+", label: "+", kind: "operator" },
        { name: "mod", label: "mod", kind: "science" }, { name: "flip8", label: "flip<sub>8</sub>", kind: "science" }, { name: "flip16", label: "flip<sub>16</sub>", kind: "science" },
        { name: "FF", label: "FF", size: 21 }, { name: "0", label: "0" }, { name: "00", label: "00", size: 21 }, { name: "=", label: "=", kind: "operator" },
    ]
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

    // What has been typed (calc.mjs, or prog.mjs in the Programmer view),
    // and what the display says of it.
    property var sum: Calc.start()
    readonly property var shown: programmer ? Prog.display(sum) : Calc.display(sum)
    // C while there is a number to take away, AC otherwise.
    readonly property string clearLabel: programmer ? Prog.clearLabel(sum) : Calc.clearLabel(sum)
    readonly property var bitList: programmer ? Prog.bits(sum) : []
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
            sum = programmer ? Prog.press(sum, key) : Calc.press(sum, key);
    }
    function typed(key) {
        flashed = key;
        unflash.restart();
        press(key);
    }
    function copy() {
        App.copy(programmer ? Prog.copied(sum) : Calc.copied(sum));
    }
    function paste() {
        const next = programmer ? Prog.pasted(sum, App.clipboard()) : Calc.pasted(sum, App.clipboard());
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
        if (programmer && /^[a-fA-F]$/.test(text) && base === 16)
            key = text.toUpperCase(); // a digit there, C too
        else if (programmer && "&|^~<>".includes(text) && text !== "")
            key = { "&": "AND", "|": "OR", "^": "XOR", "~": "NOT", "<": "<<", ">": ">>" }[text];
        else if (programmer && text === "%")
            key = "mod";
        else if (programmer && (text === "(" || text === ")"))
            key = text;
        else if (programmer && (text === "." || text === ","))
            return;
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || text === "=")
            key = "=";
        else if (event.key === Qt.Key_Escape || text === "c" || text === "C")
            key = "ac";
        else if (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete)
            key = "back";
        else if ((event.modifiers & Qt.AltModifier) && event.key === Qt.Key_Minus)
            key = programmer ? "NEG" : "neg"; // ⌥−, as on a Mac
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
        if (key === "" || (programmer && !Prog.allowed(base, key)))
            return;
        event.accepted = true;
        typed(key);
    }

    width: 230
    height: 408
    minimumWidth: 230
    maximumWidth: 230
    minimumHeight: 408
    maximumHeight: 408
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
        if (programmer)
            sum = Prog.start(base);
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
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; onActivated: win.act("basic", () => win.setMode("basic")); onActivatedAmbiguously: win.act("basic", () => win.setMode("basic")) }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; onActivated: win.act("scientific", () => win.setMode("scientific")); onActivatedAmbiguously: win.act("scientific", () => win.setMode("scientific")) }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; onActivated: win.act("programmer", () => win.setMode("programmer")); onActivatedAmbiguously: win.act("programmer", () => win.setMode("programmer")) }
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

        // The sum that gave the result, small, above it (larger in the
        // Programmer view, as a Mac's was seen there).
        Text {
            x: 12
            width: parent.width - 24
            y: (win.programmer ? 84 : 96) - height
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideLeft
            text: win.shown.top
            color: "#9c9a9a"
            font.family: Theme.uiFont
            font.pixelSize: win.programmer ? 20 : 13
            renderType: Text.NativeRendering
        }
        // The character the value is (ASCII or Unicode chosen), on a chip
        // at the display's left.
        Rectangle {
            readonly property string letter: win.programmer ? Prog.character(win.sum, win.charMode) : ""
            visible: letter !== ""
            x: 10
            y: 100
            width: Math.max(11, chip.implicitWidth + 4)
            height: 19
            radius: 3
            color: "#484747"
            Text {
                id: chip
                anchors.centerIn: parent
                text: parent.letter
                color: "white"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 700
            }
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
            x: win.programmer ? 10 : 12
            width: parent.width - 2 * x
            height: 40
            y: (win.programmer ? 126 : 127) - height
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignBottom
            text: win.shown.main
            color: "white"
            font.family: Theme.uiFont
            font.pixelSize: 30
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 11
        }

        // The Programmer view: a rule under the display, the bases and the
        // bits, and its own keys.
        Rectangle {
            visible: win.programmer
            x: 10
            y: 132
            width: parent.width - 20
            height: 1
            color: "#363535"
        }
        Loader {
            y: 137
            active: win.programmer
            sourceComponent: Component { ProgrammerPanel { window: win } }
        }
        Repeater {
            model: win.programmer ? win.programmerKeys : []

            Key {
                required property var modelData
                required property int index
                x: 10 + (index % 7) * 67.67
                y: win.progKeysY + Math.floor(index / 7) * 54
                width: 61
                height: 48
                name: modelData.name
                label: modelData.name === "ac" ? win.clearLabel : modelData.label ?? ""
                glyph: modelData.glyph ?? ""
                kind: modelData.kind ?? "digit"
                textSize: modelData.size ?? (modelData.name === "ac" ? 21 : 0)
                lit: win.looksActive
                usable: Prog.allowed(win.base, modelData.name)
                flashed: win.flashed === modelData.name
                onPressed: win.press(modelData.name)
            }
        }

        Repeater {
            model: win.programmer ? [] : [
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
                label: modelData.name === "ac" ? win.clearLabel : modelData.label ?? ""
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
