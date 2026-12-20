import QtQuick
import Ambrosia

// Simplified Chinese Pinyin Input Source preferences pane (SCIMPinyinPreferencesModule, 406x422).
// Pixel-matched against macOS 27.3 Golden Gate CoreChineseEngine.framework (SCIMPinyinPreferencesModule.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 406
    implicitHeight: 422
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool useLastLatinLayout: true
    property var shuangpinLayouts: ["Default", "Sogou", "Pinyin Jiajia", "Weiruan", "Xiaohe", "Changyong"]
    property int shuangpinIndex: -1
    property var orientations: ["Horizontal", "Vertical"]
    property int orientationIndex: 0
    property var fontSizes: ["14", "16", "18", "24", "36"]
    property int fontSizeIndex: -1
    property bool predictiveCompletions: false
    property var regionalDialects: ["None", "Cantonese", "Shanghainese", "Sichuanese"]
    property int regionalDialectIndex: 0
    property bool correctSpelling: false
    property bool correctFuzzyPinyin: false
    property bool adjustWordFrequency: false
    property bool useHalfwidthPunctuation: false

    signal shuangpinHelpClicked()
    signal fuzzyAdvancedClicked()

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnDisFill: dark ? "#302f2f" : "#f7f7f7"
    readonly property color btnDisText: dark ? "#6f6f6f" : "#a6a6a6"
    readonly property color chkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkOnFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color chkGlyph: dark ? "#e7e7e7" : "#2c2c2c"

    component CheckRow: Item {
        id: cr
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 53; height: 16; width: 320
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: cr.checked ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: crCanvas
                anchors.fill: parent; visible: cr.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: cr.label
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
        }
        MouseArea { anchors.fill: parent; onClicked: cr.toggled() }
    }

    component PopupBtn: Rectangle {
        id: pb
        property string currentText: ""
        signal clicked()
        height: 24; radius: 6; color: root.btnFill
        Text {
            x: 12; width: parent.width - 32; anchors.verticalCenter: parent.verticalCenter
            text: pb.currentText
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText; elide: Text.ElideRight
        }
        Canvas {
            id: pbChev
            x: parent.width - 19; y: 5; width: 14; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.btnText.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(4, 5.5); ctx.lineTo(7, 2.5); ctx.lineTo(10, 5.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(4, 8.5); ctx.lineTo(7, 11.5); ctx.lineTo(10, 8.5); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: pb.clicked() }
    }

    CheckRow {
        y: 18; label: "Type using the last used Latin keyboard layout"
        checked: root.useLastLatinLayout
        onToggled: root.useLastLatinLayout = !root.useLastLatinLayout
    }
    Text {
        x: 73; y: 40; width: 315
        text: "When off, the “ABC” keyboard layout will always be used."
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelText
    }

    Text {
        x: 53; y: 75; width: 112.5
        text: "Shuangpin layout:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    PopupBtn {
        x: 169.5; y: 71; width: 118
        currentText: root.shuangpinIndex >= 0 ? (root.shuangpinLayouts[root.shuangpinIndex] || "") : ""
        onClicked: root.shuangpinIndex = (root.shuangpinIndex + 1) % root.shuangpinLayouts.length
    }
    Rectangle {
        x: 295.5; y: 71; width: 24; height: 24; radius: 12; color: root.btnFill
        Text { anchors.centerIn: parent; text: "?"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.shuangpinHelpClicked() }
    }

    Text {
        x: 53; y: 111; width: 130
        text: "Candidate window:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    Text {
        x: 65; y: 139; width: 75.5
        text: "Orientation:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    PopupBtn {
        x: 144.5; y: 135; width: 109.5
        currentText: root.orientations[root.orientationIndex] || "Horizontal"
        onClicked: root.orientationIndex = (root.orientationIndex + 1) % root.orientations.length
    }

    Text {
        x: 65; y: 173; width: 62.5
        text: "Font size:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    PopupBtn {
        x: 144.5; y: 169; width: 109.5
        currentText: root.fontSizeIndex >= 0 ? (root.fontSizes[root.fontSizeIndex] || "") : ""
        onClicked: root.fontSizeIndex = (root.fontSizeIndex + 1) % root.fontSizes.length
    }

    CheckRow {
        y: 205; label: "Show predictive completions"
        checked: root.predictiveCompletions
        onToggled: root.predictiveCompletions = !root.predictiveCompletions
    }

    Text {
        x: 53; y: 266; width: 105.5
        text: "Regional Dialect:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    PopupBtn {
        x: 162.5; y: 262; width: 132.5
        currentText: root.regionalDialects[root.regionalDialectIndex] || "None"
        onClicked: root.regionalDialectIndex = (root.regionalDialectIndex + 1) % root.regionalDialects.length
    }

    CheckRow {
        y: 304; label: "Correct spelling"
        checked: root.correctSpelling
        onToggled: root.correctSpelling = !root.correctSpelling
    }

    CheckRow {
        y: 332; width: 148; label: "Correct fuzzy pinyin"
        checked: root.correctFuzzyPinyin
        onToggled: root.correctFuzzyPinyin = !root.correctFuzzyPinyin
    }
    Rectangle {
        x: 205; y: 330; width: 81; height: 20; radius: 5
        color: root.correctFuzzyPinyin ? root.btnFill : root.btnDisFill
        Text {
            anchors.centerIn: parent; text: "Advanced…"
            font.family: Theme.uiFont; font.pixelSize: 12
            color: root.correctFuzzyPinyin ? root.btnText : root.btnDisText
        }
        MouseArea {
            anchors.fill: parent; enabled: root.correctFuzzyPinyin
            onClicked: root.fuzzyAdvancedClicked()
        }
    }

    CheckRow {
        y: 360; label: "Adjust word frequency"
        checked: root.adjustWordFrequency
        onToggled: root.adjustWordFrequency = !root.adjustWordFrequency
    }

    CheckRow {
        y: 386; label: "Use halfwidth punctuation"
        checked: root.useHalfwidthPunctuation
        onToggled: root.useHalfwidthPunctuation = !root.useHalfwidthPunctuation
    }
}
