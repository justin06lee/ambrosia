import QtQuick
import Ambrosia 1.0

// macOS 27.3 Notes.app ICMAttachmentContentInspector.nib (720x669)
// Rich Notes attachment metadata & indexed-content inspector with 7 cards and drawing generator.
Item {
    id: root
    implicitWidth: 720
    implicitHeight: 669
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string attachmentTitle: "HelloHelloHelloHelloHello"
    property string userTitle: "HelloHelloHelloHelloHello"
    property string attachmentId: "Label"
    property string uti: "Label"
    property string attachmentType: "Label"
    property string rectValue: "Label"
    property string orientationValue: "Label"
    property string quadValue: "Label"
    property string subAttachmentSelected: "Item 1"
    property string parentTitle: "Label"
    property string parentId: "Label"
    property string noteTitle: "Label"
    property string noteId: "Label"
    property string summaryText: "fasdfasdfasdf"
    property string handwritingSummary: "fasdfasdfasdf"
    property string imageClassificationSummary: "fasdfasdfasdf"
    property string ocrSummary: "fasdfasdfasdf"
    property string additionalIndexable: "fasdfasdfasdf"
    property string mediaUrl: "HelloHelloHelloHelloHello"

    signal inspectParentClicked()
    signal clearSectionClicked(string section)
    signal copyUrlClicked()
    signal generateDrawingDataClicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textMuted: dark ? "#767575" : "#808080"
    readonly property color sepColor: dark ? "#454343" : "#dedede"
    readonly property color thumbBorder: dark ? "#6f6d6d" : "#e8e8e8"
    readonly property color thumbBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color btnBorder: dark ? "#2f2d2d" : "#f2f2f2"
    readonly property color btnPressed: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Section 1: Attachment
    Text {
        x: 27
        y: 8
        width: 90
        height: 14
        text: "Attachment"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20
        y: 20
        width: 680
        height: 251
        radius: 10
        color: root.cardBg

        // Key-value metadata rows
        Repeater {
            model: [
                { k: "Title:", v: root.attachmentTitle },
                { k: "User Title:", v: root.userTitle },
                { k: "ID:", v: root.attachmentId },
                { k: "UTI:", v: root.uti },
                { k: "Type:", v: root.attachmentType },
                { k: "Rect", v: root.rectValue },
                { k: "Orientation:", v: root.orientationValue },
                { k: "Quad:", v: root.quadValue }
            ]
            delegate: Item {
                required property int index
                required property var modelData
                x: 6
                y: 4 + index * 18
                width: 520
                height: 16

                Text {
                    x: 0
                    y: 0
                    width: 75.5
                    height: 16
                    text: modelData.k
                    color: root.textPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                }

                Text {
                    x: 79.5
                    y: 0
                    width: 440
                    height: 16
                    text: modelData.v
                    color: root.textPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        // Thumbnail preview well (559-20=539, 30-20=10, 136x134) with top/bottom bezel brackets
        Item {
            x: 539
            y: 10
            width: 136
            height: 134

            Rectangle {
                anchors.fill: parent
                radius: 6
                color: root.thumbBg
                border.width: root.dark ? 2 : 0.5
                border.color: root.thumbBorder
            }

            // Mask left/right middle edges to match AppKit _NSImageBezelView open-side recessed bezel
            Rectangle {
                x: 0
                y: 8
                width: parent.width
                height: parent.height - 16
                color: root.cardBg
            }
        }

        // Separator 1 (y=167.5 -> local 147.5)
        Rectangle {
            x: 8
            y: 147.5
            width: 664
            height: 1
            color: root.sepColor
        }

        // Sub attachments row (y=171 -> local 151)
        Text {
            x: 6
            y: 151
            width: 111
            height: 16
            text: "Sub attachments:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 118
            y: 151
            width: 36
            height: 13
            text: root.subAttachmentSelected
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 9
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            id: subChev
            x: 151
            y: 153
            width: 6
            height: 8
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.textPrimary
                ctx.lineWidth = 1.0
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.2, 3.0)
                ctx.lineTo(3.0, 1.2)
                ctx.lineTo(4.8, 3.0)
                ctx.moveTo(1.2, 5.0)
                ctx.lineTo(3.0, 6.8)
                ctx.lineTo(4.8, 5.0)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { subChev.requestPaint() }
            }
        }

        // Separator 2 (y=188.5 -> local 168.5)
        Rectangle {
            x: 8
            y: 168.5
            width: 664
            height: 1
            color: root.sepColor
        }

        // Parent Title row (y=192 -> local 172)
        Text {
            x: 6
            y: 172
            width: 77
            height: 16
            text: "Parent Title:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 83
            y: 172
            width: 37
            height: 16
            text: root.parentTitle
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 122
            y: 172
            width: 49
            height: 18
            text: "Inspect"
            color: root.textMuted
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            MouseArea {
                anchors.fill: parent
                onClicked: root.inspectParentClicked()
            }
        }

        // Parent ID row (y=212 -> local 192)
        Text {
            x: 6
            y: 192
            width: 77
            height: 16
            text: "Parent ID:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 83
            y: 192
            width: 37
            height: 16
            text: root.parentId
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        // Separator 3 (y=229.5 -> local 209.5)
        Rectangle {
            x: 8
            y: 209.5
            width: 664
            height: 1
            color: root.sepColor
        }

        // Note Title / ID rows (y=233, 251 -> local 213, 231)
        Text {
            x: 25
            y: 213
            width: 34.5
            height: 16
            text: "Title:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 59.5
            y: 213
            width: 240
            height: 16
            text: root.noteTitle
            textFormat: Text.PlainText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 25
            y: 231
            width: 34.5
            height: 16
            text: "ID:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 59.5
            y: 231
            width: 240
            height: 16
            text: root.noteId
            textFormat: Text.PlainText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
    }

    // 5 stacked summary cards
    Repeater {
        model: [
            { title: "Summary", yTitle: 279, yCard: 291, hCard: 43, body: root.summaryText, clearable: true },
            { title: "Handwriting Summary", yTitle: 342, yCard: 354, hCard: 43.5, body: root.handwritingSummary, clearable: true },
            { title: "Image Classification Summary", yTitle: 405.5, yCard: 417.5, hCard: 43, body: root.imageClassificationSummary, clearable: true },
            { title: "OCR Summary", yTitle: 468.5, yCard: 480.5, hCard: 43.5, body: root.ocrSummary, clearable: true },
            { title: "Additional Indexable", yTitle: 532, yCard: 544, hCard: 43, body: root.additionalIndexable, clearable: false }
        ]
        delegate: Item {
            required property var modelData
            x: 0
            y: 0
            width: root.width
            height: root.height

            Text {
                x: 27
                y: modelData.yTitle
                width: 220
                height: 14
                text: modelData.title
                color: root.textPrimary
                font.family: Theme.uiFont
                font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                visible: modelData.clearable
                x: 663
                y: modelData.yTitle
                width: 37
                height: 18
                text: "Clear"
                color: root.textMuted
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.clearSectionClicked(modelData.title)
                }
            }

            Rectangle {
                x: 20
                y: modelData.yCard
                width: 680
                height: modelData.hCard
                radius: 10
                color: root.cardBg

                Text {
                    x: 11
                    y: 8
                    width: 658
                    height: parent.height - 14
                    text: modelData.body
                    color: root.textPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                    clip: true
                }
            }
        }
    }

    // Section 7: Media URL
    Text {
        x: 27
        y: 595
        width: 90
        height: 14
        text: "Media URL"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20
        y: 607
        width: 680
        height: 26
        radius: 10
        color: root.cardBg

        Text {
            x: 6
            y: 4
            width: 33.5
            height: 16
            text: "URL:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 43.5
            y: 4
            width: 514
            height: 16
            text: root.mediaUrl
            textFormat: Text.PlainText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideMiddle
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 563.5
            y: 4
            width: 108.5
            height: 18
            text: "Copy To Clipboard"
            color: root.textMuted
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            MouseArea {
                anchors.fill: parent
                onClicked: root.copyUrlClicked()
            }
        }
    }

    // Bottom Generate PKDrawing Data button (273, 641, 174x20, r=5)
    Rectangle {
        x: 273
        y: 641
        width: 174
        height: 20
        radius: 5
        color: genMa.pressed ? root.btnPressed : "transparent"
        border.width: 1
        border.color: root.btnBorder

        Text {
            anchors.centerIn: parent
            text: "Generate PKDrawing Data"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: genMa
            anchors.fill: parent
            onClicked: root.generateDrawingDataClicked()
        }
    }
}
