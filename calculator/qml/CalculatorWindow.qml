import QtCore
import QtQuick
import QtQuick.Shapes
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Calculator
import "calc.mjs" as Calc
import "prog.mjs" as Prog
import "history.mjs" as History
import "units.mjs" as Units
import "rpn.mjs" as Rpn
import "mathnotes.mjs" as MathNotes
import "undo.mjs" as Undo

// Calculator: a Mac's, measured from macOS 27's. Basic: the window 230 by
// 408, round keys 47 across and 54 apart, the display's figures 30 high
// on a line 12 from the right edge. Scientific (View ▸ Scientific): 674
// by 408, every key 60 by 48, 66 and 54 apart, six columns of functions
// to the left of the basic four. Programmer (View ▸ Programmer): 488 by
// 582 (505 with the bits hidden), seven columns of keys 61 by 48, the
// bases and the bits between them and the display (ProgrammerPanel.qml);
// its arithmetic is prog.mjs's, whole numbers of 64 bits. Dark in either
// appearance, as a Mac's is. View ▸ Show History puts the sums worked out
// down the left (HistorySidebar.qml, 220 more; not in the Programmer
// view), and two round buttons stand at the top: that sidebar's, and the
// one whose menu changes the view. View ▸ Convert puts a second line
// under the display that says the sum in another unit (ConvertDisplay.qml,
// 53 more in height; the units are chosen in UnitPicker.qml). View ▸ RPN
// Mode makes the Basic and Scientific views work on a stack (rpn.mjs): its
// rows in the display's place, four keys for the stack itself, enter
// where = was (90 more in height in Basic, 62 in Scientific). Frameless: it draws its own corners and lights (KWin draws the
// shadow; App.decorate asks for it), and it can't be resized.
Window {
    id: win

    Binding {
        target: Theme
        property: "dark"
        value: App.dark
        restoreMode: Binding.RestoreNone
    }
    Binding {
        target: Theme
        property: "accentName"
        when: App.accent.valid
        restoreMode: Binding.RestoreNone
        value: {
            const want = App.accent;
            let best = "blue", distance = 1e9;
            for (const name of ["blue", "purple", "pink", "red", "orange", "honey", "green", "graphite"]) {
                const c = Theme.lightColors.accents[name].bg;
                const d = (c.r - want.r) ** 2 + (c.g - want.g) ** 2 + (c.b - want.b) ** 2;
                if (d < distance) { distance = d; best = name; }
            }
            return best;
        }
    }
    Binding {
        target: Theme
        property: "highlightName"
        restoreMode: Binding.RestoreNone
        value: App.highlightColor
    }
    Binding {
        target: Theme
        property: "differentiateWithoutColor"
        restoreMode: Binding.RestoreNone
        value: App.differentiateWithoutColor
    }
    Binding {
        target: Theme
        property: "reduceMotion"
        restoreMode: Binding.RestoreNone
        value: App.reduceMotion
    }
    Binding {
        target: Theme
        property: "increaseContrast"
        restoreMode: Binding.RestoreNone
        value: App.increaseContrast
    }
    Binding {
        target: Theme
        property: "showBorders"
        restoreMode: Binding.RestoreNone
        value: App.showBorders
    }
    Binding {
        target: Theme
        property: "reduceTransparency"
        restoreMode: Binding.RestoreNone
        value: App.reduceTransparency
    }

    readonly property int radius: 16
    readonly property int keySize: 48
    readonly property int keyPitch: 54
    readonly property real keysX: 10
    readonly property real keysY: 133
    readonly property color face: "#272422"

    // "basic", "scientific", "programmer", or "mathnotes": kept, as a Mac's view is
    // (changed by setMode: each has its own kind of sum).
    property string mode: "basic"
    readonly property bool scientific: mode === "scientific"
    readonly property bool programmer: mode === "programmer"
    readonly property bool mathNotes: mode === "mathnotes"
    property string mathNotesText: ""
    // 2nd is down: the keys with a second meaning show and do it.
    property bool second: false
    // The Programmer view's: the base numbers are shown and typed in, the
    // character shown for the value ("none", "ascii", "unicode"), whether
    // the bits show. Kept, as a Mac's are.
    property int base: 16
    property string charMode: "none"
    property bool binaryShown: true
    readonly property int wide: mathNotes ? 440 : scientific ? 674 : programmer ? 488 : 230
    // The sums = has worked out (history.mjs), newest first; which of
    // them is chosen in the sidebar (-1: none); whether the sidebar is
    // asked for, and there (the Programmer view has none).
    property var history: []
    // (Several can be: `chosen` their places in order, the first of them
    // the one the display shows; a run of them began at `anchorEntry` and
    // was last taken to `leadEntry`.)
    property var chosen: []
    property int anchorEntry: -1
    property int leadEntry: -1
    readonly property int chosenEntry: chosen.length > 0 ? chosen[0] : -1
    function chooseOnly(index) {
        chosen = index < 0 ? [] : [index];
        anchorEntry = leadEntry = index;
    }
    property bool historyShown: false
    property bool historySearchOpen: false
    property string historyQuery: ""
    property bool speakButtonPressed: false
    property bool speakResult: false
    readonly property bool sidebar: historyShown && !programmer && !rpn && !mathNotes
    readonly property int side: sidebar ? 220 : 0
    readonly property int across: wide + side
    // How numbers are written (View ▸ Decimal Places and Hide Thousands
    // Separator): figures after the point at most, eight unless told as
    // a Mac's; whether the thousands stand apart. Kept.
    property int places: 8
    property bool grouped: true
    readonly property var look: ({ places: places, grouped: grouped })
    // The sheet that asks before a sum is deleted is up.
    property bool deleting: false
    // Now, for the sidebar's headings: looked at again each minute.
    property double now: Date.now()
    // View ▸ Convert is on (the Programmer view has none): the two
    // lines' units (units.mjs's ids; "" until first switched on) and
    // which line is typed into. Kept, as a Mac's are.
    property bool converting: false
    readonly property bool convert: converting && !programmer && !mathNotes
    property string unitTop: ""
    property string unitBottom: ""
    property bool inputBelow: false
    readonly property var recentUnits: {
        try {
            const parsed = JSON.parse(kept.recentUnitsJson);
            return Array.isArray(parsed) ? parsed : [];
        } catch (_) {
            return [];
        }
    }
    // View ▸ RPN Mode is on (works in Basic, Scientific, Programmer, and with Convert).
    property bool reverse: false
    readonly property bool rpn: reverse && !mathNotes
    readonly property int extra: (convert && rpn) ? (scientific ? 168 : 200)
        : convert ? 53
        : rpn ? (programmer ? 62 : scientific ? 62 : 90)
        : 0
    readonly property int tall: mathNotes ? 480 : (programmer ? ((binaryShown ? 582 : 505) + extra) : (408 + extra))
    // Where the programmer's keys begin.
    readonly property int progKeysY: (binaryShown ? 254 : 177) + extra
    Settings {
        id: kept
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/calculator.conf"
        // (A new key goes last: Settings writes every property as it
        // stands when it meets a key the file hasn't, and those after
        // it are not yet read: put before `mode`, a new key set the
        // view back to Basic once.)
        property alias mode: win.mode
        property alias base: win.base
        property alias charMode: win.charMode
        property alias binaryShown: win.binaryShown
        property alias historyShown: win.historyShown
        // history.mjs's `written`.
        property string history: ""
        property alias places: win.places
        property alias grouped: win.grouped
        property alias converting: win.converting
        property alias unitTop: win.unitTop
        property alias unitBottom: win.unitBottom
        property alias inputBelow: win.inputBelow
        property alias reverse: win.reverse
        property string recentUnitsJson: "[]"
        property alias speakButtonPressed: win.speakButtonPressed
        property alias speakResult: win.speakResult
        property alias mathNotesText: win.mathNotesText
    }
    // The window as large as its view: the limits are moved out of the way
    // first (Qt holds a new size to them) and closed on it after; KWin
    // gives back the size it kept with the window's place, once.
    function fit() {
        minimumWidth = Math.min(minimumWidth, across);
        maximumWidth = Math.max(maximumWidth, across);
        minimumHeight = Math.min(minimumHeight, tall);
        maximumHeight = Math.max(maximumHeight, tall);
        width = across;
        height = tall;
        minimumWidth = across;
        maximumWidth = across;
        minimumHeight = tall;
        maximumHeight = tall;
    }
    onAcrossChanged: fit()
    onTallChanged: fit()
    onWidthChanged: if (width !== across) Qt.callLater(fit)
    onHeightChanged: if (height !== tall) Qt.callLater(fit)
    // Another view: a new sum of its kind (set first: an empty sum is one
    // either arithmetic can show).
    function setMode(to) {
        if (to === mode)
            return;
        second = false;
        chooseOnly(-1);
        deleting = false;
        sum = to === "programmer" ? (reverse ? Prog.rpnStart(base) : Prog.start(base)) : fresh(reverse);
        mode = to;
    }
    // A new sum for the Basic and Scientific views, on a stack or not,
    // with the memory and the angle's unit as they were.
    function fresh(stacked) {
        return Object.assign(stacked ? Rpn.start() : Calc.start(), programmer ? {} : { memory: sum.memory ?? 0, radians: sum.radians ?? false });
    }
    // RPN Mode on or off: works in Basic, Scientific, Programmer, and with Convert.
    function setReverse(on) {
        if (on === reverse)
            return;
        second = false;
        chooseOnly(-1);
        deleting = false;
        sum = programmer ? (on ? Prog.rpnStart(base) : Prog.start(base)) : fresh(on);
        reverse = on;
    }
    // A sum in the sidebar chosen: shown again, to be carried on from.
    // With Command ("toggle") it joins or leaves those chosen, with Shift
    // ("range") all from the one before to it are; the first of them is
    // the one shown.
    function chooseEntry(index, how) {
        if (programmer || rpn || index < 0 || index >= history.length)
            return;
        takeChosen(History.picked({ chosen: chosen, anchor: anchorEntry, lead: leadEntry }, index, how ?? ""));
    }
    function takeChosen(next) {
        chosen = next.chosen;
        anchorEntry = next.anchor;
        leadEntry = next.lead;
        if (chosen.length > 0)
            sum = History.restored(history[chosen[0]], { memory: sum.memory ?? 0, radians: sum.radians ?? false });
    }
    // ↑ and ↓ in History: if nothing is chosen yet, ↓ picks the newest entry
    // and ↑ picks the oldest so keyboard navigation works immediately.
    function stepEntry(by, extend) {
        if (!sidebar || history.length === 0)
            return false;
        if (chosen.length === 0) {
            chooseEntry(by > 0 ? 0 : history.length - 1, "");
            return true;
        }
        takeChosen(History.stepped({ chosen: chosen, anchor: anchorEntry, lead: leadEntry }, by, extend, history.length));
        return true;
    }
    // Edit ▸ Select All: every sum of the list.
    function chooseAll() {
        if (!sidebar || history.length === 0)
            return;
        takeChosen({ chosen: history.map((entry, at) => at), anchor: 0, lead: history.length - 1 });
    }
    // Edit ▸ Delete, and the sidebar's trash: asked first, as a Mac asks.
    function askDelete() {
        if (sidebar && chosenEntry >= 0)
            deleting = true;
    }
    function askClearHistory() {
        if (programmer || rpn || history.length === 0)
            return;
        if (!historyShown)
            historyShown = true;
        chooseAll();
        deleting = true;
    }
    // Undo/Redo stack for deleting History entries (restores kept.history too).
    property var historyUndoState: Undo.createState(30)
    readonly property bool canUndoHistory: !programmer && !rpn && !mathNotes && Undo.canUndo(historyUndoState)
    readonly property bool canRedoHistory: !programmer && !rpn && !mathNotes && Undo.canRedo(historyUndoState)
    readonly property bool hasExpression: !mathNotes && ((sidebar && chosen.length > 0) || rpn || programmer || Boolean(shown.top && String(shown.top).trim() !== ""))

    function applyHistoryUndoEntry(entry, direction) {
        if (!entry || !Array.isArray(entry.removed) || entry.removed.length === 0)
            return "gone";
        history = direction === "undo"
            ? History.restoreRemoved(history, entry.removed)
            : History.dropEntries(history, entry.removed);
        chooseOnly(-1);
        kept.history = History.written(history);
        return "ok";
    }
    function undoHistory() {
        const res = Undo.undo(historyUndoState, applyHistoryUndoEntry);
        historyUndoState = res.state;
        return res.applied;
    }
    function redoHistory() {
        const res = Undo.redo(historyUndoState, applyHistoryUndoEntry);
        historyUndoState = res.state;
        return res.applied;
    }

    function deleteEntry() {
        deleting = false;
        if (chosenEntry < 0)
            return;
        const removed = History.captureRemoved(history, chosen);
        if (removed.length > 0)
            historyUndoState = Undo.push(historyUndoState, { label: qsTr("Delete History"), removed: removed });
        history = History.without(history, chosen);
        chooseOnly(-1);
        kept.history = History.written(history);
    }
    // Convert, on or off: the first time, from the money of where the
    // machine says it is into euros, as a Mac's opens.
    function setConverting(on) {
        if (on && (Units.unitOf(unitTop) === undefined || Units.unitOf(unitBottom) === undefined)) {
            const pair = Units.opening(App.currency);
            unitTop = pair.from;
            unitBottom = pair.to;
            inputBelow = false;
        }
        converting = on;
    }
    // A line's unit chosen in the picker: of another kind of measure,
    // the other line takes its partner (respecting region measurement).
    function setUnit(below, id) {
        const region = { temperature: App.regionTemperature, measurement: App.regionMeasurement };
        const pair = Units.chosen({ from: unitTop, to: unitBottom }, below ? "to" : "from", id, region);
        unitTop = pair.from;
        unitBottom = pair.to;
        kept.recentUnitsJson = JSON.stringify(Units.pushRecentUnit(recentUnits, id, 8));
    }
    function pickUnit(below, item) {
        unitPicker.active = true;
        unitPicker.item.openOver(item, below);
    }
    // Money is being converted: its rates are wanted (fetched when the
    // ones kept are old).
    readonly property bool wantsRates: convert && ((Units.unitOf(unitTop)?.currency ?? false) || (Units.unitOf(unitBottom)?.currency ?? false))
    onWantsRatesChanged: if (wantsRates) App.wantRates()
    function setBase(to) {
        base = to;
        sum = rpn ? Prog.rpnWithBase(sum, to) : Prog.withBase(sum, to);
    }
    function toggleBit(place) {
        sum = rpn ? Prog.rpnToggled(sum, place) : Prog.toggled(sum, place);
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
        { name: "mod", label: "mod", kind: "science" }, { name: "flip8", label: "flip<sub style='font-size:12px'>8</sub>", kind: "science" }, { name: "flip16", label: "flip<sub style='font-size:12px'>16</sub>", kind: "science" },
        { name: "FF", label: "FF", size: 21 }, { name: "0", label: "0" }, { name: "00", label: "00", size: 21 }, { name: "=", label: "=", kind: "operator" },
    ]
    // The scientific keys, six to a row; `also` is what a key is and says
    // while 2nd is down.
    readonly property var functionKeys: [
        { name: "(", label: "(" }, { name: ")", label: ")" }, { name: "mc", label: "mc" }, { name: "m+", label: "m+" }, { name: "m-", label: "m-" }, { name: "mr", label: "mr" },
        { name: "2nd", label: "2<sup style='font-size:13px'>nd</sup>" }, { name: "sq", label: "x<sup style='font-size:12px'>2</sup>" }, { name: "cube", label: "x<sup style='font-size:12px'>3</sup>" }, { name: "^", label: "x<sup style='font-size:12px'>y</sup>" },
        { name: "exp", label: "<i>e</i><sup style='font-size:12px'>x</sup>", also: { name: "ypow", label: "y<sup style='font-size:12px'>x</sup>" } }, { name: "pow10", label: "10<sup style='font-size:12px'>x</sup>", also: { name: "pow2", label: "2<sup style='font-size:12px'>x</sup>" } },
        { name: "inv", label: "<sup style='font-size:14px'>1</sup>⁄<sub style='font-size:14px'>x</sub>" }, { name: "sqrt", label: "²√x", glyph: "root2" }, { name: "cbrt", label: "³√x", glyph: "root3" }, { name: "root", label: "ʸ√x", glyph: "rooty" },
        { name: "ln", label: "ln", also: { name: "logy", label: "log<sub style='font-size:15px'>y</sub>" } }, { name: "log10", label: "log<sub style='font-size:15px'>10</sub>", also: { name: "log2", label: "log<sub style='font-size:15px'>2</sub>" } },
        { name: "fact", label: "x!" }, { name: "sin", label: "sin", also: { name: "asin", label: "sin<sup style='font-size:12px'>-1</sup>" } }, { name: "cos", label: "cos", also: { name: "acos", label: "cos<sup style='font-size:12px'>-1</sup>" } },
        { name: "tan", label: "tan", also: { name: "atan", label: "tan<sup style='font-size:12px'>-1</sup>" } }, { name: "e", label: "<i>e</i>" }, { name: "ee", label: "EE" },
        { name: "rand", label: "Rand" }, { name: "sinh", label: "sinh", also: { name: "asinh", label: "sinh<sup style='font-size:12px'>-1</sup>" } }, { name: "cosh", label: "cosh", also: { name: "acosh", label: "cosh<sup style='font-size:12px'>-1</sup>" } },
        { name: "tanh", label: "tanh", also: { name: "atanh", label: "tanh<sup style='font-size:12px'>-1</sup>" } }, { name: "pi", label: "π" }, { name: "rad", label: "Rad" },
    ]

    // What has been typed (calc.mjs, or prog.mjs in the Programmer view),
    // and what the display says of it.
    property var sum: Calc.start()
    readonly property var shown: rpn ? ({ main: "", top: "" }) : programmer ? Prog.display(sum) : Calc.display(sum, look)
    // In RPN Mode: the stack's rows, the first to the last.
    readonly property var stackRows: rpn ? (programmer ? Prog.rpnRows(sum) : Rpn.rows(sum, look)) : []
    // C while there is a number to take away, AC otherwise.
    readonly property string clearLabel: programmer ? (rpn ? Prog.rpnClearLabel(sum) : Prog.clearLabel(sum)) : rpn ? Rpn.clearLabel(sum) : Calc.clearLabel(sum)
    readonly property var bitList: programmer ? (rpn ? Prog.rpnBits(sum) : Prog.bits(sum)) : []
    // The key last pressed on the keyboard: its button lights for a moment.
    property string flashed: ""

    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml). Yes or no, not a count: a missed word from
    // the bar must not leave the window lit for good.
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active

    function openHistorySearch() {
        if (programmer || rpn)
            return;
        if (!historyShown)
            historyShown = true;
        historySearchOpen = true;
        Qt.callLater(() => historySidebar.focusSearch());
    }
    function closeHistorySearch() {
        historyQuery = "";
        historySearchOpen = false;
        focusKeypad();
    }
    function focusKeypad() {
        frame.forceActiveFocus();
    }
    function spokenKeyName(key) {
        const names = {
            "+": "plus", "−": "minus", "×": "times", "÷": "divided by",
            "=": "equals", "enter": "enter", ".": "point",
            "back": "delete", "pct": "percent", "neg": "plus minus",
            "(": "open parenthesis", ")": "close parenthesis",
            "2nd": "second", "sq": "x squared", "cube": "x cubed",
            "^": "x to the y", "exp": "e to the x", "pow10": "ten to the x",
            "ypow": "y to the x", "pow2": "two to the x",
            "inv": "one over x", "sqrt": "square root", "cbrt": "cube root",
            "root": "y root of x", "ln": "natural log", "log10": "log base ten",
            "logy": "log base y", "log2": "log base two", "fact": "factorial",
            "sin": "sine", "cos": "cosine", "tan": "tangent",
            "asin": "inverse sine", "acos": "inverse cosine", "atan": "inverse tangent",
            "sinh": "hyperbolic sine", "cosh": "hyperbolic cosine", "tanh": "hyperbolic tangent",
            "asinh": "inverse hyperbolic sine", "acosh": "inverse hyperbolic cosine", "atanh": "inverse hyperbolic tangent",
            "pi": "pi", "e": "e", "ee": "exponent", "rand": "random", "rad": "angle mode",
            "mc": "memory clear", "m+": "memory plus", "m-": "memory minus", "mr": "memory recall",
            "swap": "swap x and y", "down": "roll down", "up": "roll up", "drop": "drop",
            "AND": "and", "OR": "or", "XOR": "exclusive or", "NOR": "nor", "NOT": "not",
            "NEG": "two's complement", "<<": "shift left", ">>": "shift right",
            "X<<Y": "shift x left by y", "X>>Y": "shift x right by y",
            "RoL": "rotate left", "RoR": "rotate right", "mod": "modulo",
            "flip8": "flip byte", "flip16": "flip 16 bits"
        };
        if (key === "ac")
            return clearLabel === "C" ? "clear" : "all clear";
        return names[key] ?? String(key);
    }
    function currentSpokenValue() {
        if (rpn)
            return stackRows.length > 0 ? stackRows[stackRows.length - 1] : "0";
        return String(shown.main ?? "0");
    }
    function speakCurrentValue() {
        App.speak(currentSpokenValue());
    }

    function press(key) {
        if (key === "2nd") {
            second = !second;
            if (speakButtonPressed)
                App.speak("second");
            return;
        }
        const isResultKey = (key === "=" || key === "enter");
        if (programmer) {
            sum = rpn ? Prog.rpnPress(sum, key === "=" ? "enter" : key) : Prog.press(sum, key);
            if (isResultKey && speakResult)
                App.speak((speakButtonPressed ? spokenKeyName(key) + " " : "") + currentSpokenValue());
            else if (speakButtonPressed)
                App.speak(spokenKeyName(key));
            return;
        }
        if (rpn) {
            sum = Rpn.press(sum, key === "=" ? "enter" : key);
            const rpnEvaluates = ["+", "−", "×", "÷", "^", "root", "ypow", "logy", "pct", "sq", "cube", "inv", "sqrt", "cbrt", "ln", "log10", "log2", "fact", "sin", "cos", "tan", "asin", "acos", "atan", "sinh", "cosh", "tanh", "asinh", "acosh", "atanh", "enter", "="].includes(key);
            if (rpnEvaluates && speakResult)
                App.speak((speakButtonPressed ? spokenKeyName(key) + " " : "") + currentSpokenValue());
            else if (speakButtonPressed)
                App.speak(spokenKeyName(key));
            return;
        }
        const before = sum;
        sum = Calc.press(sum, key);
        if (sum === before)
            return;
        // A sum worked out is kept, and chosen in the sidebar; anything
        // typed after leaves none chosen.
        if (key === "=" && sum.result !== null && Number.isFinite(sum.result)) {
            // (As written with the thousands apart: the sidebar runs
            // them together itself when told to.)
            const said = Calc.display(sum, { places: places, grouped: true });
            const entry = { asked: said.top, shown: said.main, value: sum.result, at: Date.now() };
            // Converted: what it came to in each line's unit, as a Mac's
            // list has it ("1,235.5 kg" over "2,723.811 lb").
            if (convert) {
                const from = inputBelow ? unitBottom : unitTop, to = inputBelow ? unitTop : unitBottom;
                const other = Units.converted(sum.result, from, to, App.rates);
                if (Number.isFinite(other))
                    Object.assign(entry, { unit: Units.unitOf(from).symbol, other: other, otherUnit: Units.unitOf(to).symbol, money: Units.unitOf(to).currency === true });
            }
            history = History.added(history, entry);
            chooseOnly(0);
            kept.history = History.written(history);
            if (speakResult)
                App.speak((speakButtonPressed ? "equals " : "") + said.main);
            else if (speakButtonPressed)
                App.speak("equals");
        } else {
            chooseOnly(-1);
            if (speakButtonPressed)
                App.speak(spokenKeyName(key));
        }
    }
    function typed(key) {
        flashed = key;
        unflash.restart();
        press(key);
    }
    // (Several sums chosen in the list: what each came to, a line each.)
    function copy() {
        if (sidebar && chosen.length > 1)
            App.copy(chosen.map(at => Calc.plain(history[at].value)).join("\n"));
        else
            App.copy(programmer ? (rpn ? Prog.rpnCopied(sum) : Prog.copied(sum)) : rpn ? Rpn.copied(sum) : Calc.copied(sum));
    }
    function localizeHistoryHeading(h) {
        switch (String(h ?? "")) {
        case "Today": return qsTr("Today");
        case "Yesterday": return qsTr("Yesterday");
        case "Previous 7 Days": return qsTr("Previous 7 Days");
        case "Previous 30 Days": return qsTr("Previous 30 Days");
        case "January": return qsTr("January");
        case "February": return qsTr("February");
        case "March": return qsTr("March");
        case "April": return qsTr("April");
        case "May": return qsTr("May");
        case "June": return qsTr("June");
        case "July": return qsTr("July");
        case "August": return qsTr("August");
        case "September": return qsTr("September");
        case "October": return qsTr("October");
        case "November": return qsTr("November");
        case "December": return qsTr("December");
        default: return String(h ?? "");
        }
    }
    function historyFormatOpts() {
        return {
            places: places,
            grouped: grouped,
            format: Calc.format,
            money: Calc.money,
            ungrouped: Calc.ungrouped,
            title: qsTr("Calculator History"),
            localizeHeading: localizeHistoryHeading,
        };
    }
    function copyExpression() {
        const opts = historyFormatOpts();
        if (sidebar && chosen.length > 0) {
            const lines = chosen.map(at => History.formatEntry(history[at], opts)).filter(s => s !== "");
            if (lines.length > 0) {
                App.copy(lines.join("\n"));
                return;
            }
        }
        if (rpn || programmer) {
            copy();
            return;
        }
        App.copy(shown.top ? (shown.top + " = " + shown.main) : shown.main);
    }
    function copyAllHistory() {
        if (programmer || rpn || history.length === 0)
            return;
        const tape = History.formatTape(history, Date.now(), historyFormatOpts());
        if (tape.length > 0)
            App.copy(tape);
    }
    function saveHistoryAs() {
        if (programmer || rpn || history.length === 0)
            return;
        const tape = History.formatTape(history, Date.now(), historyFormatOpts());
        if (tape.length > 0)
            App.saveText(qsTr("Calculator History") + ".txt", tape);
    }
    function copyMathNotesResults() {
        if (mathNotesText.trim().length === 0)
            return;
        const out = MathNotes.formatNotesExport(mathNotesText, look);
        if (out.length > 0)
            App.copy(out);
    }
    function saveMathNotesAs() {
        if (mathNotesText.trim().length === 0)
            return;
        const out = MathNotes.formatNotesExport(mathNotesText, look);
        if (out.length > 0)
            App.saveText(qsTr("Math Notes") + ".txt", out);
    }
    function printDocument() {
        const isNotes = mathNotes;
        const text = isNotes
            ? MathNotes.formatNotesExport(mathNotesText, look)
            : History.formatTape(history, Date.now(), historyFormatOpts());
        if (!text || text.trim().length === 0)
            return;
        const title = isNotes ? qsTr("Math Notes") : qsTr("Calculator Tape");
        Printing.show({
            title: title,
            make: (file, size) => App.makePrintPdf(title, text, file, size)
        }, win);
    }
    function paste() {
        const next = programmer ? (rpn ? Prog.rpnPasted(sum, App.clipboard()) : Prog.pasted(sum, App.clipboard()))
            : rpn ? Rpn.pasted(sum, App.clipboard()) : Calc.pasted(sum, App.clipboard());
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
        if (mathNotes)
            return;
        // The sheet takes the keys while it asks: Escape/⌘. is Cancel, Return deletes.
        const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        if (deleting) {
            if (event.key === Qt.Key_Escape || (cmd && event.key === Qt.Key_Period))
                deleting = false;
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                deleteEntry();
            event.accepted = true;
            return;
        }
        if (cmd && !(event.modifiers & Qt.AltModifier) && event.key === Qt.Key_Period) {
            event.accepted = true;
            typed("ac");
            return;
        }
        if (cmd)
            return;
        // ↑/↓/Home/End go through the list's sums while one is chosen.
        if ((event.key === Qt.Key_Up || event.key === Qt.Key_Down || event.key === Qt.Key_Home || event.key === Qt.Key_End) && !(event.modifiers & Qt.AltModifier)) {
            const delta = event.key === Qt.Key_Up ? -1 : event.key === Qt.Key_Down ? 1 : (event.key === Qt.Key_Home ? -100000 : 100000);
            event.accepted = stepEntry(delta, !!(event.modifiers & Qt.ShiftModifier));
            return;
        }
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
    title: qsTr("Calculator")
    // It opens where it was last (../kit/placing.h).
    property string frameName: "main"

    onVisibleChanged: if (visible) App.decorate(win, win.radius)
    Component.onCompleted: {
        if (visible)
            App.decorate(win, win.radius);
        history = History.read(kept.history);
        if (converting)
            setConverting(true);
        fit();
        if (programmer)
            sum = reverse ? Prog.rpnStart(base) : Prog.start(base);
        else if (reverse)
            sum = Rpn.start();
        for (const key of App.keys.match(/\[[^\]]+\]|./g) ?? [])
            press(key.startsWith("[") ? key.slice(1, -1) : key);
    }
    onFrameSwapped: App.shown(win)

    Timer {
        id: unflash
        interval: 110
        onTriggered: win.flashed = ""
    }
    Timer {
        interval: 60000
        repeat: true
        running: win.sidebar && win.visible && win.visibility !== Window.Minimized
        onTriggered: win.now = Date.now()
    }
    onSidebarChanged: now = Date.now()
    onVisibilityChanged: (vis) => { if (visible && vis !== Window.Minimized) now = Date.now(); }

    function activeTextField() {
        const f = win.activeFocusItem;
        return (f && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
    }
    function isSecretField(f) {
        return !!(f && (f.echoMode === TextInput.Password || f.echoMode === TextInput.PasswordEchoOnEdit));
    }

    Shortcut { sequences: ["Ctrl+C", "Meta+C"]; enabled: !win.mathNotes && (win.activeFocusItem, win.activeTextField() === null); onActivated: win.act("copy", win.copy); onActivatedAmbiguously: win.act("copy", win.copy) }
    Shortcut { sequences: ["Ctrl+Z", "Meta+Z"]; enabled: (win.activeFocusItem, win.activeTextField() === null) && win.canUndoHistory; onActivated: win.act("undo", win.undoHistory); onActivatedAmbiguously: win.act("undo", win.undoHistory) }
    Shortcut { sequences: ["Ctrl+Shift+Z", "Meta+Shift+Z"]; enabled: (win.activeFocusItem, win.activeTextField() === null) && win.canRedoHistory; onActivated: win.act("redo", win.redoHistory); onActivatedAmbiguously: win.act("redo", win.redoHistory) }
    Shortcut { sequences: ["Ctrl+Shift+C", "Meta+Shift+C"]; enabled: win.hasExpression; onActivated: win.act("copyExpr", win.copyExpression); onActivatedAmbiguously: win.act("copyExpr", win.copyExpression) }
    Shortcut {
        sequences: ["Ctrl+Shift+S", "Meta+Shift+S"]
        enabled: win.mathNotes ? (win.mathNotesText.trim().length > 0) : (!win.programmer && !win.rpn && win.history.length > 0)
        onActivated: win.act("saveHistory", win.mathNotes ? win.saveMathNotesAs : win.saveHistoryAs)
        onActivatedAmbiguously: win.act("saveHistory", win.mathNotes ? win.saveMathNotesAs : win.saveHistoryAs)
    }
    Shortcut {
        sequences: ["Ctrl+P", "Meta+P"]
        enabled: win.mathNotes ? (win.mathNotesText.trim().length > 0) : (!win.programmer && !win.rpn && win.history.length > 0)
        onActivated: win.act("print", win.printDocument)
        onActivatedAmbiguously: win.act("print", win.printDocument)
    }
    Shortcut { sequences: ["Ctrl+V", "Meta+V"]; enabled: !win.mathNotes && (win.activeFocusItem, win.activeTextField() === null); onActivated: win.act("paste", win.paste); onActivatedAmbiguously: win.act("paste", win.paste) }
    Shortcut { sequences: ["Ctrl+F", "Meta+F"]; enabled: !win.programmer && !win.rpn && !win.mathNotes; onActivated: win.act("find", win.openHistorySearch); onActivatedAmbiguously: win.act("find", win.openHistorySearch) }
    Shortcut { sequences: ["Ctrl+A", "Meta+A"]; enabled: !win.mathNotes && (win.activeFocusItem, win.activeTextField() === null) && win.sidebar && win.history.length > 0; onActivated: win.act("all", win.chooseAll); onActivatedAmbiguously: win.act("all", win.chooseAll) }
    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: win.act("close", win.close); onActivatedAmbiguously: win.act("close", win.close) }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.act("minimize", win.showMinimized); onActivatedAmbiguously: win.act("minimize", win.showMinimized) }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; onActivated: win.act("basic", () => win.setMode("basic")); onActivatedAmbiguously: win.act("basic", () => win.setMode("basic")) }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; onActivated: win.act("scientific", () => win.setMode("scientific")); onActivatedAmbiguously: win.act("scientific", () => win.setMode("scientific")) }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; onActivated: win.act("programmer", () => win.setMode("programmer")); onActivatedAmbiguously: win.act("programmer", () => win.setMode("programmer")) }
    Shortcut { sequences: ["Ctrl+4", "Meta+4"]; onActivated: win.act("mathnotes", () => win.setMode("mathnotes")); onActivatedAmbiguously: win.act("mathnotes", () => win.setMode("mathnotes")) }
    Shortcut { sequences: ["Ctrl+R", "Meta+R"]; enabled: !win.mathNotes; onActivated: win.act("rpn", () => win.setReverse(!win.reverse)); onActivatedAmbiguously: win.act("rpn", () => win.setReverse(!win.reverse)) }
    Shortcut { sequences: ["Ctrl+Alt+C", "Meta+Alt+C"]; enabled: !win.programmer && !win.mathNotes; onActivated: win.act("convert", () => win.setConverting(!win.converting)); onActivatedAmbiguously: win.act("convert", () => win.setConverting(!win.converting)) }
    Shortcut { sequences: ["Meta+Ctrl+S"]; enabled: !win.programmer && !win.rpn && !win.mathNotes; onActivated: win.act("history", () => win.historyShown = !win.historyShown); onActivatedAmbiguously: win.act("history", () => win.historyShown = !win.historyShown) }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: Qt.quit(); onActivatedAmbiguously: Qt.quit() }

    Loader {
        sourceComponent: Component { MenuBar { calculator: win } }
    }
    Platform.Menu {
        id: modeMenu
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Basic"); checkable: true; checked: win.mode === "basic"; onTriggered: win.setMode("basic") }
        Platform.MenuItem { text: qsTr("Scientific"); checkable: true; checked: win.mode === "scientific"; onTriggered: win.setMode("scientific") }
        Platform.MenuItem { text: qsTr("Programmer"); checkable: true; checked: win.mode === "programmer"; onTriggered: win.setMode("programmer") }
        Platform.MenuItem { text: qsTr("Math Notes"); checkable: true; checked: win.mode === "mathnotes"; onTriggered: win.setMode("mathnotes") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Convert"); checkable: true; checked: win.convert; enabled: !win.programmer && !win.mathNotes; onTriggered: win.setConverting(!win.converting) }
    }
    Platform.Menu {
        id: displayMenu
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Copy"); onTriggered: win.copy() }
        Platform.MenuItem {
            text: qsTr("Copy Expression")
            visible: !win.programmer && !win.rpn
            enabled: win.hasExpression
            onTriggered: win.copyExpression()
        }
        Platform.MenuItem { text: qsTr("Paste"); onTriggered: win.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Speak Current Value"); onTriggered: win.speakCurrentValue() }
        Platform.MenuItem {
            text: win.clearLabel === "C" ? qsTr("Clear") : qsTr("All Clear")
            onTriggered: win.press("ac")
        }
        Platform.MenuSeparator { visible: !win.programmer }
        Platform.MenuItem {
            text: win.historyShown ? qsTr("Hide History") : qsTr("Show History")
            visible: !win.programmer && !win.rpn
            onTriggered: win.historyShown = !win.historyShown
        }
        Platform.MenuItem {
            text: qsTr("Convert")
            checkable: true
            checked: win.convert
            visible: !win.programmer
            onTriggered: win.setConverting(!win.converting)
        }
    }
    // The units, in a window of their own: made when first asked for.
    Loader {
        id: unitPicker
        active: false
        sourceComponent: Component { UnitPicker { window: win } }
    }

    Rectangle {
        id: frame
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: win.radius
        color: win.face
        border.width: 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? "#9a9a9a" : "#413f3c"
        focus: true
        Keys.onPressed: (event) => win.keyPressed(event)

        // The window moves by anywhere that isn't a key.
        DragHandler {
            target: null
            onActiveChanged: if (active) win.startSystemMove()
        }
        Item {
            width: parent.width
            height: 48
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }
        }

        HistorySidebar {
            id: historySidebar
            visible: win.sidebar
            anchors.left: parent.left
            height: parent.height
            topLeftRadius: frame.LayoutMirroring.enabled ? 0 : win.radius
            bottomLeftRadius: frame.LayoutMirroring.enabled ? 0 : win.radius
            topRightRadius: frame.LayoutMirroring.enabled ? win.radius : 0
            bottomRightRadius: frame.LayoutMirroring.enabled ? win.radius : 0
            window: win
        }

        // Close and minimize; a calculator doesn't zoom.
        // Measured on macOS 26.6.2 Calculator: 14 pt lights at (19, 19), 9 pt gap (23 pt pitch).
        Row {
            id: lights
            anchors.left: parent.left
            anchors.leftMargin: 19
            y: 19
            spacing: 9

            HoverHandler { id: overLights }

            Repeater {
                model: [
                    { top: "#f55d53", bot: "#f46d64", rimTop: "#d45a52", rimBot: "#f7c4bb", glyph: Theme.windowGlyphs.close, glyphColor: Theme.windowControls.closeGlyph, act: () => win.close() },
                    { top: "#fcb60e", bot: "#fcce0a", rimTop: "#d99f18", rimBot: "#f7f66d", glyph: Theme.windowGlyphs.minimize, glyphColor: Theme.windowControls.minimizeGlyph, act: () => win.showMinimized() },
                    { top: "#484745", bot: "#484745", rimTop: "#5e5d5b", rimBot: "#686765", glyph: "", glyphColor: Theme.windowControls.zoomGlyph, off: true, act: () => {} },
                ]

                Item {
                    id: light
                    required property var modelData
                    readonly property bool lit: !modelData.off && (win.looksActive || overLights.hovered)
                    width: 14
                    height: 14

                    Rectangle {
                        anchors.fill: parent
                        radius: 7
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: light.lit ? light.modelData.rimTop : "#5e5d5b" }
                            GradientStop { position: 0.45; color: light.lit ? light.modelData.rimTop : "#52514f" }
                            GradientStop { position: 1.0; color: light.lit ? light.modelData.rimBot : "#686765" }
                        }
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0.75
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: light.lit ? light.modelData.top : "#4a4947" }
                            GradientStop { position: 1.0; color: light.lit ? light.modelData.bot : "#454442" }
                        }
                    }
                    Rectangle {
                        visible: light.lit
                        x: 2.5
                        y: 1.6
                        width: parent.width - 5.0
                        height: 2.8
                        radius: 1.4
                        color: Qt.rgba(1, 1, 1, 0.24)
                    }

                    Shape {
                        anchors.centerIn: parent
                        width: 12
                        height: 12
                        visible: (overLights.hovered || (Theme.differentiateWithoutColor && win.looksActive)) && !light.modelData.off
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: -1
                            fillColor: light.modelData.glyphColor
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

        // The round buttons at the top: the sidebar's (with the trash for
        // the chosen sum beside it while it is open), and the view's.
        RoundButton {
            visible: win.sidebar && win.chosenEntry >= 0
            anchors.left: parent.left
            anchors.leftMargin: 132
            y: 8
            glyph: "trash"
            lit: win.looksActive
            onSidebar: true
            Accessible.name: qsTr("Delete")
            onClicked: win.askDelete()
        }
        RoundButton {
            visible: !win.programmer && !win.rpn && !win.mathNotes
            anchors.left: parent.left
            anchors.leftMargin: win.sidebar ? 176 : 96
            y: 8
            width: 36
            glyph: "sidebar"
            lit: win.looksActive
            onSidebar: win.sidebar
            Accessible.name: win.sidebar ? qsTr("Hide Sidebar") : qsTr("Show Sidebar")
            onClicked: win.historyShown = !win.historyShown
        }
        RoundButton {
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: 8
            glyph: "mode"
            lit: win.looksActive
            Accessible.name: qsTr("Mode")
            onClicked: modeMenu.open(underMode)
            Item { id: underMode; y: 40; width: 1; height: 1 }
        }

        // View ▸ Math Notes (⌘4): live variable & equation scratchpad (0 px when inactive).
        Loader {
            anchors.fill: parent
            active: win.mathNotes
            sourceComponent: Component { MathNotesPanel { window: win } }
        }

        // The display and the keys, beside the sidebar.
        // Keep mathematical keypad and numeric display left-to-right (matching macOS Arabic Calculator),
        // while placing the pane to the physical left of the mirrored right-hand History sidebar in RTL.
        Item {
            id: pane
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            visible: !win.mathNotes
            x: frame.LayoutMirroring.enabled ? 0 : win.side
            width: win.wide
            height: parent.height

            // Right-click context menu over the numeric display (0 px at rest).
            MouseArea {
                x: 0
                y: 48
                width: parent.width
                height: win.convert ? 132 : (win.rpn ? 142 : 84)
                acceptedButtons: Qt.RightButton
                onClicked: displayMenu.open()
            }

            // The sum that gave the result, above it, smaller and gray.
            Text {
                visible: !win.convert && !win.rpn
                x: 10
                width: parent.width - 20
                y: (win.programmer ? 84 : 85.5) - height
                height: 28
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignBottom
                elide: Text.ElideLeft
                text: win.shown.top
                color: "#9e9e9e"
                font.family: Theme.uiFont
                font.pixelSize: win.programmer ? 20 : 22
                font.weight: 500
                font.letterSpacing: -0.75
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 11
                renderType: Text.NativeRendering
            }
            // The character the value is (ASCII or Unicode chosen), on a chip
            // at the display's left.
            Rectangle {
                readonly property string letter: win.programmer ? (win.rpn ? Prog.rpnCharacter(win.sum, win.charMode) : Prog.character(win.sum, win.charMode)) : ""
                visible: letter !== ""
                x: 10
                y: 100
                width: Math.max(11, chip.implicitWidth + 4)
                height: 19
                radius: 3
                color: "#525151"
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
                y: 127 + win.extra - height - 4
                text: "Rad"
                color: "#a6a4a4"
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            // What is being typed, or the result: smaller as it grows longer.
            Text {
                id: figures
                visible: !win.convert && !win.rpn
                x: 10
                width: parent.width - 2 * x
                height: 40
                y: (win.programmer ? 124.5 : 126) - height
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignBottom
                textFormat: Text.StyledText
                text: {
                    const raw = String(win.shown.main ?? "");
                    const shownText = raw === "Not a number" ? qsTr("Not a number") : raw;
                    const esc = shownText.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
                    const open = raw === "Not a number" ? 0 : Units.unclosedParens(raw);
                    return open > 0 ? esc + '<font color="#6d6b69">' + ")".repeat(open) + "</font>" : esc;
                }
                color: "#e8e7e6"
                font.family: Theme.uiFont
                font.pixelSize: 31
                font.weight: 400
                font.letterSpacing: -0.7
                font.variableAxes: ({ "opsz": 31, "wght": 480 })
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 11
                renderType: Text.NativeRendering
            }

            // View ▸ Convert: the two lines in the display's place.
            Loader {
                width: parent.width
                active: win.convert
                sourceComponent: Component { ConvertDisplay { window: win } }
            }

            // RPN Mode: the stack in the display's place, its last rows at
            // the foot (more are scrolled to), a hairline over each; and
            // the stack's own four keys, in a row under it in the Basic
            // view, down its right in the Scientific. A Mac's by measure.
            ListView {
                id: stack
                visible: win.rpn
                x: 10
                y: win.convert ? 184 : 52
                width: parent.width - 20 - ((win.scientific || win.programmer) ? 64 : 0)
                height: win.convert ? 104 : 138
                clip: true
                interactive: contentHeight > height
                verticalLayoutDirection: ListView.BottomToTop
                boundsBehavior: Flickable.StopAtBounds
                model: {
                    if (!win.rpn) return [];
                    const minRows = win.convert ? 3 : 4;
                    const rows = win.stackRows.slice();
                    while (rows.length < minRows) rows.unshift("");
                    return rows.reverse();
                }
                onCountChanged: positionViewAtBeginning()
                delegate: Item {
                    id: stackRow
                    required property string modelData
                    required property int index
                    width: stack.width
                    height: 34.5

                    Rectangle {
                        visible: stackRow.index < stack.count - 1
                        width: parent.width
                        height: 1
                        color: "#4c4a48"
                    }
                    Text {
                        y: 0.5
                        width: parent.width
                        height: parent.height - 2
                        horizontalAlignment: Text.AlignRight
                        verticalAlignment: Text.AlignVCenter
                        text: stackRow.modelData === "Not a number" ? qsTr("Not a number") : stackRow.modelData
                        color: "#ffffff"
                        font.family: Theme.uiFont
                        font.pixelSize: 26
                        font.weight: 500
                        font.variableAxes: ({ "opsz": 26, "wght": 500 })
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 11
                        renderType: Text.NativeRendering
                    }
                }
            }
            Repeater {
                model: win.rpn ? [{ name: "swap", label: "x↔y" }, { name: "down", label: "R↓" }, { name: "up", label: "R↑" }, { name: "drop", label: "drop" }] : []

                Key {
                    required property var modelData
                    required property int index
                    x: (win.scientific || win.programmer) ? (parent.width - 60) : win.keysX + index * win.keyPitch
                    y: (win.scientific || win.programmer) ? ((win.convert ? 186 : 55.5) + index * (win.convert ? 26 : 34.5)) : (win.convert ? 292 : 190)
                    width: (win.scientific || win.programmer) ? 50 : win.keySize
                    height: (win.scientific && win.convert) ? 23 : 28
                    name: modelData.name
                    label: modelData.label
                    kind: "science"
                    textSize: 13
                    lit: win.looksActive
                    onPressed: win.press(modelData.name)
                }
            }

            // The Programmer view: a rule under the display, the bases and the
            // bits, and its own keys.
            Rectangle {
                visible: win.programmer
                x: 10
                y: 132 + win.extra
                width: parent.width - 20
                height: 1
                color: "#413f3c"
            }
            Loader {
                y: 137 + win.extra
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
                    label: modelData.name === "ac" ? win.clearLabel : (modelData.name === "=" && win.rpn ? "enter" : modelData.label ?? "")
                    glyph: modelData.glyph ?? ""
                    kind: modelData.kind ?? "digit"
                    textSize: modelData.name === "=" && win.rpn ? 16 : (modelData.size ?? (modelData.name === "ac" ? 21 : 0))
                    lit: win.looksActive
                    dimmed: win.rpn && (modelData.name === "(" || modelData.name === ")")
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
                    y: win.extra + (win.rpn && !win.convert ? 1 : 0) + (win.scientific ? 133 + Math.floor(index / 4) * 54 : win.keysY + Math.floor(index / 4) * win.keyPitch)
                    width: win.scientific ? 60 : win.keySize
                    height: win.scientific ? 48 : win.keySize
                    name: modelData.name
                    label: modelData.name === "ac" ? win.clearLabel : modelData.name === "=" && win.rpn ? "enter" : modelData.label ?? ""
                    glyph: modelData.glyph ?? ""
                    kind: modelData.kind ?? "digit"
                    textSize: modelData.name === "=" && win.rpn ? (win.scientific ? 19 : 18) : 0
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
                    y: win.extra + (win.rpn && !win.convert ? 1 : 0) + 133 + Math.floor(index / 6) * 54
                    width: 60
                    height: 48
                    name: now.name
                    // The angle key says what it would change to.
                    label: now.name === "rad" ? ((win.sum.radians ?? false) ? "Deg" : "Rad") : now.label
                    glyph: (win.rpn && now.name === "root") ? "rootx" : (now.glyph ?? "")
                    kind: "science"
                    lit: win.looksActive
                    dimmed: win.rpn && (now.name === "(" || now.name === ")")
                    held: now.name === "2nd" && win.second
                    flashed: win.flashed === now.name
                    onPressed: win.press(now.name)
                }
            }
        }

        // Asking before a sum is deleted: a Mac's sheet, in the window's
        // middle, the window dimmed under it.
        Rectangle {
            visible: win.deleting
            anchors.fill: parent
            radius: win.radius
            color: "#20000000"
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true }

            Rectangle {
                anchors.centerIn: parent
                width: 260
                height: 138
                radius: 26
                color: "#464646"
                border.width: 1
                border.color: "#797979"
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 22
                    anchors.right: parent.right
                    anchors.rightMargin: 22
                    horizontalAlignment: Text.AlignLeft
                    y: 20
                    wrapMode: Text.WordWrap
                    text: win.chosen.length > 1 && win.chosen.length >= win.history.length
                        ? qsTr("Are you sure you want to delete all calculations?")
                        : win.chosen.length > 1
                            ? qsTr("Are you sure you want to delete %1 calculations?").arg(win.chosen.length)
                            : qsTr("Are you sure you want to delete this calculation?")
                    color: "#e4e4e4"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 700
                    lineHeight: Theme.hasArabicScript(text) ? 20 : 16
                    lineHeightMode: Text.FixedHeight
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 22
                    anchors.right: parent.right
                    anchors.rightMargin: 22
                    horizontalAlignment: Text.AlignLeft
                    y: 62
                    text: qsTr("This action cannot be undone.")
                    color: "#e4e4e4"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    lineHeight: Theme.hasArabicScript(text) ? 20 : 16
                    lineHeightMode: Text.FixedHeight
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 94
                    spacing: 8
                    Repeater {
                        model: [{ text: qsTr("Cancel"), destructive: false, act: () => win.deleting = false },
                                { text: History.deleteWords(win.chosen.length, win.history.length).button === "Clear History" ? qsTr("Clear History") : qsTr("Delete"), destructive: true, act: () => win.deleteEntry() }]
                        Rectangle {
                            id: answer
                            required property var modelData
                            width: 110
                            height: 28
                            radius: 14
                            color: answerArea.pressed ? "#646464" : "#565656"
                            Accessible.role: Accessible.Button
                            Accessible.name: modelData.text
                            Text {
                                anchors.centerIn: parent
                                text: answer.modelData.text
                                color: answer.modelData.destructive ? "#ff453a" : "white"
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                font.weight: 500
                            }
                            MouseArea {
                                id: answerArea
                                anchors.fill: parent
                                onClicked: answer.modelData.act()
                            }
                        }
                    }
                }
            }
        }
    }
}
