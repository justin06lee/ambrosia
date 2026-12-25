import QtQuick
import Ambrosia

// AppKit Spelling and Grammar Panel (AppKit.framework/NSSpellChecker.nib, 431x265).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 431
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string wordText: ""
    property string grammarDetail: ""
    property string selectedLanguage: "Automatic by Language"
    property bool checkGrammar: false

    signal changeClicked()
    signal findNextClicked()
    signal ignoreClicked()
    signal learnClicked()
    signal defineClicked()
    signal guessClicked()
    signal languageClicked()

    readonly property color bgColor: dk ? "#242323" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e6e5e5" : "#242424"
    readonly property color disabledFill: dk ? "#2e2d2d" : "#f6f6f6"
    readonly property color disabledInk: dk ? "#6e6c6c" : "#c3c3c3"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color wellBorder: dk ? "#353535" : "#e5e5e5"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: dk ? "#383737" : "#efefef"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dk ? "#434141" : "#dbdbdb"
    readonly property color chevronColor: dk ? "#d6d6d6" : "#2b2b2b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Misspelled word text field (20, 10, 275.5x24 with 1pt rim)
    Rectangle {
        x: 19
        y: 9
        width: 277.5
        height: 26
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                text: root.wordText
                onTextEdited: root.wordText = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                color: root.textPrimary
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    // Grammar detail text view well (shown only when a grammar issue is active)
    Rectangle {
        visible: root.grammarDetail.length > 0
        x: 20
        y: 42
        width: 275.5
        height: 60
        color: root.wellBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: root.wellFill
        }
    }

    // Suggestions table view well (20, 110, 275.5x111)
    Rectangle {
        x: 20
        y: 110
        width: 275.5
        height: 111
        color: root.wellBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: root.wellFill
        }
    }

    // Language popup button (20, 229, 275.5x20)
    Rectangle {
        x: 20
        y: 229
        width: 275.5
        height: 20
        radius: 5
        color: langMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 9
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedLanguage
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: root.dk ? 500 : 400
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 10
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 3.8)
                ctx.lineTo(4.5, 1.5)
                ctx.lineTo(7.0, 3.8)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 6.2)
                ctx.lineTo(4.5, 8.5)
                ctx.lineTo(7.0, 6.2)
                ctx.stroke()
            }
        }

        MouseArea {
            id: langMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.languageClicked()
        }
    }

    component ActionButton: Rectangle {
        property string label: ""
        property bool active: true
        signal triggered()
        x: 309.5
        width: 101.5
        height: 20
        radius: 5
        color: !active ? root.disabledFill : (ma.pressed ? root.ctrlPressed : root.ctrlFill)

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: root.dk ? 500 : 400
            font.variableAxes: ({ "opsz": 11 })
            color: parent.active ? root.textControl : root.disabledInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            enabled: parent.active
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: parent.triggered()
        }
    }

    readonly property bool hasWord: root.wordText.trim().length > 0
    ActionButton { y: 13; label: "Change"; onTriggered: root.changeClicked() }
    ActionButton { y: 43; label: "Find Next"; onTriggered: root.findNextClicked() }
    ActionButton { y: 111; label: "Ignore"; active: root.hasWord; onTriggered: root.ignoreClicked() }
    ActionButton { y: 141; label: "Learn"; active: root.hasWord; onTriggered: root.learnClicked() }
    ActionButton { y: 171; label: "Define"; active: root.hasWord; onTriggered: root.defineClicked() }
    ActionButton { y: 201; label: "Guess"; active: root.hasWord; onTriggered: root.guessClicked() }

    // Check grammar checkbox (309.5, 232)
    Item {
        x: 309.5
        y: 232
        width: 101.5
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.checkGrammar ? root.cbOn : root.cbOff

            Canvas {
                visible: root.checkGrammar
                property color ink: root.textControl
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18
            y: 0
            height: 14
            text: "Check grammar"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: root.dk ? 500 : 400
            font.variableAxes: ({ "opsz": 11 })
            color: root.dk ? "#e3e3e3" : "#343434"
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.checkGrammar = !root.checkGrammar
        }
    }
}
