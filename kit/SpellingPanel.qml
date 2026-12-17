import QtQuick
import Ambrosia

// Shared macOS Spelling and Grammar panel (⌘:), pixel-matched to macOS 26
// AppKit.framework NSSpellChecker.nib (431×265 pt).
Rectangle {
    id: root

    implicitWidth: 431
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string word: ""
    property string grammarDetail: ""
    property var guesses: []
    property int selectedGuess: -1
    property string language: "Automatic"
    property bool checkGrammar: false

    signal changeClicked()
    signal findNextClicked()
    signal ignoreClicked()
    signal learnClicked()
    signal defineClicked()
    signal guessClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color boxFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkOnTick: Theme.dark ? "#e1e1e1" : "#202020"

    component SpellBtn: Rectangle {
        property string label: ""
        signal clicked()
        x: 309.5; width: 101.5; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    // Misspelled word text field
    Rectangle {
        x: 19; y: 9; width: 277.5; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8; y: 0; width: parent.width - 16; height: 26
            text: root.word
            onTextChanged: root.word = text
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
        }
    }

    // Grammar detail scroll box
    Rectangle {
        x: 20; y: 42; width: 275.5; height: 60
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        Text {
            anchors.fill: parent
            anchors.margins: 6
            text: root.grammarDetail
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            wrapMode: Text.Wrap
        }
    }

    // Suggestions list box
    Rectangle {
        x: 20; y: 110; width: 275.5; height: 111
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.guesses
            delegate: Rectangle {
                width: ListView.view.width; height: 20
                color: index === root.selectedGuess ? Theme.accent.bg : "transparent"
                Text {
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: index === root.selectedGuess ? "#ffffff" : root.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedGuess = index }
            }
        }
    }

    // Language popup
    Rectangle {
        x: 20; y: 229; width: 275.5; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            x: 10; y: 0; width: parent.width - 26; height: 20
            text: root.language
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: parent.width - 17; y: 3; width: 11; height: 14
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 5.2); ctx.lineTo(5.5, 2.5); ctx.lineTo(8.2, 5.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.8, 8.8); ctx.lineTo(5.5, 11.5); ctx.lineTo(8.2, 8.8)
                ctx.stroke()
            }
        }
    }

    // Right button column
    SpellBtn { y: 13; label: "Change"; onClicked: root.changeClicked() }
    SpellBtn { y: 43; label: "Find Next"; onClicked: root.findNextClicked() }
    SpellBtn { y: 111; label: "Ignore"; onClicked: root.ignoreClicked() }
    SpellBtn { y: 141; label: "Learn"; onClicked: root.learnClicked() }
    SpellBtn { y: 171; label: "Define"; onClicked: root.defineClicked() }
    SpellBtn { y: 201; label: "Guess"; onClicked: root.guessClicked() }

    // Check grammar small checkbox
    Item {
        x: 309.5; y: 232; width: 110; height: 14

        Rectangle {
            width: 14; height: 14; radius: 3.5
            color: root.checkGrammar ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.checkGrammar
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 19; y: 0; height: 14
            text: "Check grammar"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.checkGrammar = !root.checkGrammar }
    }
}
