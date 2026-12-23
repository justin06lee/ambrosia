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
    property int shuangpinIndex: 0
    property var orientations: ["Horizontal", "Vertical"]
    property int orientationIndex: 0
    property var fontSizes: ["14", "16", "18", "24", "36"]
    property int fontSizeIndex: 4
    property bool predictiveCompletions: true
    property var regionalDialects: ["None", "Cantonese", "Shanghainese", "Sichuanese"]
    property int regionalDialectIndex: 0
    property bool correctSpelling: true
    property bool correctFuzzyPinyin: false
    property bool adjustWordFrequency: true
    property bool useHalfwidthPunctuation: true
    property bool advancedEnabled: true

    signal shuangpinHelpClicked()
    signal fuzzyAdvancedClicked()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#dedddd" : "#272727"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color btnDisFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color btnDisText: dark ? "#5a5959" : "#bdbdbd"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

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
                    if (!ctx) return;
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
                if (!ctx) return;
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
        y: 10; label: "Type using the last used Latin keyboard layout"
        checked: root.useLastLatinLayout
        onToggled: root.useLastLatinLayout = !root.useLastLatinLayout
    }
    Text {
        x: 73; y: 32; width: 315
        text: "When off, the “ABC” keyboard layout will always be used."
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelText
    }

    Text {
        x: 53; y: 67; width: 112.5
        text: "Shuangpin layout:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    PopupBtn {
        x: 169.5; y: 63; width: 118
        currentText: root.shuangpinIndex >= 0 ? (root.shuangpinLayouts[root.shuangpinIndex] || "") : ""
        onClicked: root.shuangpinIndex = (root.shuangpinIndex + 1) % root.shuangpinLayouts.length
    }
    Rectangle {
        x: 295.5; y: 63; width: 24; height: 24; radius: 12; color: root.btnFill
        Text { anchors.centerIn: parent; text: "?"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.shuangpinHelpClicked() }
    }

    Text {
        x: 53; y: 103; width: 130
        text: "Candidate window:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    Text {
        x: 65; y: 131; width: 75.5
        text: "Orientation:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    PopupBtn {
        x: 144.5; y: 127; width: 109.5
        currentText: root.orientations[root.orientationIndex] || "Horizontal"
        onClicked: root.orientationIndex = (root.orientationIndex + 1) % root.orientations.length
    }

    Text {
        x: 65; y: 165; width: 62.5
        text: "Font size:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    PopupBtn {
        x: 144.5; y: 161; width: 109.5
        currentText: root.fontSizeIndex >= 0 ? (root.fontSizes[root.fontSizeIndex] || "") : ""
        onClicked: root.fontSizeIndex = (root.fontSizeIndex + 1) % root.fontSizes.length
    }

    CheckRow {
        y: 197; label: "Show predictive completions"
        checked: root.predictiveCompletions
        onToggled: root.predictiveCompletions = !root.predictiveCompletions
    }

    Text {
        x: 53; y: 258; width: 105.5
        text: "Regional Dialect:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    PopupBtn {
        x: 162.5; y: 254; width: 132.5
        currentText: root.regionalDialects[root.regionalDialectIndex] || "None"
        onClicked: root.regionalDialectIndex = (root.regionalDialectIndex + 1) % root.regionalDialects.length
    }

    CheckRow {
        y: 296; label: "Correct spelling"
        checked: root.correctSpelling
        onToggled: root.correctSpelling = !root.correctSpelling
    }

    CheckRow {
        y: 328; width: 148; label: "Correct fuzzy pinyin"
        checked: root.correctFuzzyPinyin
        onToggled: root.correctFuzzyPinyin = !root.correctFuzzyPinyin
    }
    Rectangle {
        x: 205; y: 326; width: 81; height: 20; radius: 5
        color: root.advancedEnabled ? root.btnFill : root.btnDisFill
        Text {
            anchors.centerIn: parent; text: "Advanced..."
            font.family: Theme.uiFont; font.pixelSize: 12
            color: root.advancedEnabled ? root.btnText : root.btnDisText
        }
        MouseArea {
            anchors.fill: parent; enabled: root.advancedEnabled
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
