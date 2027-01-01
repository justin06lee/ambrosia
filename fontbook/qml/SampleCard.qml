import QtQuick
import Ambrosia
import FontBook

// A sample on its card: a name in bold with a line under it, a line of
// text in the font at the size asked, and the style's name at the foot.
// 196 tall with text of 34; taller or shorter with the text.
Rectangle {
    id: card

    required property var window
    property string title
    property string subtitle
    property string footer
    property string sample
    property string family
    property string styleName
    property int size: 34
    property bool locked: false
    property bool disabled: false
    property bool chosen: false
    property bool multiStyle: false
    property bool styleCard: false

    readonly property bool waterfall: Prefs.waterfallSample && !styleCard
    height: waterfall ? 256 : (styleCard ? (134.5 + Math.round(1.3 * (size - 34))) : Math.round(196 + 1.3 * (size - 34)))
    radius: 14
    color: chosen ? (window.looksActive ? (styleCard ? Look.styleSelectedFill : Look.sampleSelectedFill) : Look.chosenInactive) : Look.sampleFill
    border.width: Look.dark ? 1 : (chosen ? 0 : 0.75)
    border.color: chosen ? (window.looksActive ? (styleCard ? Look.styleSelectedRim : Look.sampleSelectedRim) : Look.sampleRim) : Look.sampleRim

    // Soft floating shadow behind Light-mode sample cards (as macOS 26 Font Book).
    Rectangle {
        visible: !Look.dark
        z: -1
        x: -1.5
        y: 1
        width: parent.width + 3
        height: parent.height + 2.5
        radius: parent.radius + 1.5
        color: "#09000000"
    }

    Glyph {
        visible: card.multiStyle
        anchors.left: parent.left
        anchors.leftMargin: 11
        y: 16
        name: "chevronRight"
        size: 10
        color: Look.heading
    }
    Label {
        visible: !card.styleCard && card.title !== ""
        anchors.left: parent.left
        anchors.leftMargin: 25
        y: 13
        width: parent.width - 70
        horizontalAlignment: Text.AlignLeft
        elide: Text.ElideRight
        text: card.disabled ? qsTr("%1 · Off").arg(card.title) : card.title
        font.weight: 700
        color: card.window.looksActive ? Look.text : Look.textInactive
        opacity: card.disabled ? 0.5 : 1.0
    }
    Label {
        anchors.left: parent.left
        anchors.leftMargin: 25
        y: 31
        visible: !card.styleCard && card.subtitle !== ""
        text: card.subtitle
        style: Theme.text.footnote
        font.pixelSize: 12
        color: Look.note
    }
    Glyph {
        visible: !card.styleCard && card.locked
        anchors.right: parent.right
        anchors.rightMargin: 18
        y: 15
        name: "lock"
        size: 12
        color: Look.heading
    }
    Item {
        x: card.styleCard ? 16 : 25
        y: card.styleCard ? 18 : 50
        width: parent.width - (card.styleCard ? 24 : 50)
        height: parent.height - (card.styleCard ? 46 : 90)
        clip: true
        Text {
            visible: !card.waterfall
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: card.styleCard ? 2.5 : 1
            text: card.sample
            font.family: card.family
            font.styleName: card.styleName
            font.pixelSize: card.size
            color: card.window.looksActive ? Look.text : Look.textInactive
            opacity: card.disabled ? 0.38 : 1.0
            renderType: Text.NativeRendering
        }
        Column {
            visible: card.waterfall
            anchors.fill: parent
            spacing: 4
            Repeater {
                model: [10, 12, 14, 18, 24, 32]
                Row {
                    required property int modelData
                    width: parent.width
                    spacing: 8
                    Label {
                        width: 24
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.modelData + "pt"
                        font.pixelSize: 10
                        color: Look.note
                    }
                    Text {
                        width: parent.width - 32
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: card.sample
                        font.family: card.family
                        font.styleName: card.styleName
                        font.pixelSize: parent.modelData
                        color: card.window.looksActive ? Look.text : Look.textInactive
                        opacity: card.disabled ? 0.38 : 1.0
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }
    Rectangle {
        visible: card.chosen && (card.styleCard || card.multiStyle) && card.footer !== ""
        x: card.styleCard ? 11 : 20
        y: card.styleCard ? parent.height - 24.5 : footerLabel.y - 2
        width: footerLabel.implicitWidth + (card.styleCard ? 10 : 10)
        height: card.styleCard ? 15 : footerLabel.implicitHeight + 4
        radius: card.styleCard ? 7.5 : 5
        color: card.styleCard ? Look.stylePill : (Look.dark ? "#333130" : "#ffffff")
    }
    Label {
        id: footerLabel
        x: card.styleCard ? 16 : 25
        y: card.styleCard ? parent.height - 17 - height / 2 : parent.height - 28 - height / 2
        text: card.footer
        style: Theme.text.caption
        color: Look.note
    }
}
