import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 393
    implicitHeight: 543
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool richText: true
    property bool wrapToPage: false
    property string windowWidthChars: ""
    property string windowHeightLines: ""
    property string plainFontName: "Font name"
    property string richFontName: "Font name"
    property string author: ""
    property string organization: ""
    property string copyrightText: ""

    property bool checkSpelling: false
    property bool checkGrammar: false
    property bool correctSpelling: false
    property bool showRuler: false
    property bool dataDetectors: false
    property bool smartCopyPaste: false
    property bool smartQuotes: false
    property bool smartDashes: false
    property bool smartLinks: false
    property bool textReplacement: false
    property bool smartQuotesRichOnly: false
    property bool checkSpellingRichOnly: false

    signal changePlainFontRequested()
    signal changeRichFontRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    // Format section
    Text {
        x: 20
        y: 6
        text: "Format"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 25
        text: "Use the Format menu to choose settings for an open document."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // Rich text radio
    Item {
        x: 20
        y: 43
        width: 82
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 7
            color: root.richText
                   ? (root.dk ? "#434141" : "#dbdbdb")
                   : (root.dk ? "#393838" : "#e6e6e6")

            Rectangle {
                visible: root.richText
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.dk ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 19
            y: 0
            text: "Rich text"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#dedddd" : "#272727"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.richText = true
        }
    }

    // Wrap to page checkbox
    Item {
        x: 187
        y: 43
        width: 100
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 4
            color: root.wrapToPage
                   ? (root.dk ? "#434141" : "#dbdbdb")
                   : (root.dk ? "#393838" : "#e6e6e6")
        }

        Text {
            x: 19
            y: 0
            text: "Wrap to page"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#dedddd" : "#272727"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.wrapToPage = !root.wrapToPage
        }
    }

    // Plain text radio
    Item {
        x: 20
        y: 61
        width: 82
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 7
            color: !root.richText
                   ? (root.dk ? "#434141" : "#dbdbdb")
                   : (root.dk ? "#393838" : "#e6e6e6")

            Rectangle {
                visible: !root.richText
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.dk ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 19
            y: 0
            text: "Plain text"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#dedddd" : "#272727"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.richText = false
        }
    }

    // Window Size section
    Text {
        x: 20
        y: 88
        text: "Window Size"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 110
        text: "Width:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 65.5
        y: 105
        width: 41
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.windowWidthChars
            onTextChanged: root.windowWidthChars = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 113
        y: 110
        text: "characters"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 138
        text: "Height:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 65.5
        y: 133
        width: 41
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.windowHeightLines
            onTextChanged: root.windowHeightLines = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 113
        y: 138
        text: "lines"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // Font section
    Text {
        x: 20
        y: 166
        text: "Font"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 187
        text: "Plain text font:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 104
        y: 184
        width: 70.5
        height: 20
        radius: 5
        color: root.dk ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "Change..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.changePlainFontRequested()
        }
    }

    Text {
        x: 184
        y: 187
        text: root.plainFontName
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 211
        text: "Rich text font:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 104
        y: 208
        width: 70.5
        height: 20
        radius: 5
        color: root.dk ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "Change..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.changeRichFontRequested()
        }
    }

    Text {
        x: 184
        y: 211
        text: root.richFontName
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // Properties section
    Text {
        x: 20
        y: 236
        text: "Properties"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 253
        width: 338
        text: "Document properties are saved only with rich text files. Choose File > Show Properties to change the properties for an open document."
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 302
        text: "Author:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 97.5
        y: 297
        width: 276.5
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.author
            onTextChanged: root.author = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 20
        y: 327
        text: "Organization:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 97.5
        y: 322
        width: 276.5
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.organization
            onTextChanged: root.organization = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 20
        y: 352
        text: "Copyright:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 97.5
        y: 347
        width: 276.5
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.copyrightText
            onTextChanged: root.copyrightText = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.NativeRendering
        }
    }

    // Options section
    Text {
        x: 20
        y: 380
        text: "Options"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { x: 20,  y: 400, label: "Check spelling as you type", key: "checkSpelling" },
            { x: 263, y: 400, label: "Smart copy/paste", key: "smartCopyPaste" },
            { x: 20,  y: 420, label: "Check grammar with spelling", key: "checkGrammar" },
            { x: 263, y: 420, label: "Smart quotes", key: "smartQuotes" },
            { x: 20,  y: 440, label: "Correct spelling automatically", key: "correctSpelling" },
            { x: 263, y: 440, label: "Smart dashes", key: "smartDashes" },
            { x: 20,  y: 460, label: "Show ruler", key: "showRuler" },
            { x: 263, y: 460, label: "Smart links", key: "smartLinks" },
            { x: 20,  y: 480, label: "Data detectors", key: "dataDetectors" },
            { x: 263, y: 480, label: "Text replacement", key: "textReplacement" },
            { x: 20,  y: 500, label: "Smart quotes and dashes in rich text documents only", key: "smartQuotesRichOnly" },
            { x: 20,  y: 520, label: "Check and correct spelling in rich text documents only", key: "checkSpellingRichOnly" }
        ]

        Item {
            required property var modelData
            x: modelData.x
            y: modelData.y
            width: modelData.x > 100 ? 120 : 350
            height: 14

            Rectangle {
                width: 14
                height: 14
                radius: 4
                color: root[modelData.key]
                       ? (root.dk ? "#434141" : "#dbdbdb")
                       : (root.dk ? "#393838" : "#e6e6e6")
            }

            Text {
                x: 19
                y: 0
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.dk ? "#dedddd" : "#272727"
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root[modelData.key] = !root[modelData.key]
            }
        }
    }
}
