import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool useTitle: false
    property bool useAuthor: false
    property bool useSubject: false
    property bool useCreator: false
    property bool useKeywords: false

    signal addKeywordClicked()

    implicitWidth: 638
    implicitHeight: 219
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color cbOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e2e1e1" : "#212121"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: root.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color plusFill: root.dark ? "#434141" : "#f9f9f9"
    readonly property color plusBorder: root.dark ? "#5b5959" : "#b4b4b4"
    readonly property color plusInk: root.dark ? "#dedede" : "#222222"
    readonly property color minusFill: root.dark ? "#333232" : "#fcfcfc"
    readonly property color minusBorder: root.dark ? "#474646" : "#d2d2d2"
    readonly property color minusInk: root.dark ? "#6d6c6c" : "#b8b8b8"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component CheckBox14: Rectangle {
        property bool checked: false
        signal toggled()
        width: 14; height: 14; radius: 4
        color: checked ? root.cbOnFill : root.cbOffFill
        Canvas {
            anchors.fill: parent
            visible: parent.checked
            property color ink: root.checkInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.8, 7.3); ctx.lineTo(6.1, 9.7); ctx.lineTo(10.3, 4.4)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    component MetaRow: Item {
        property string title: ""
        property bool checked: false
        signal toggled()
        x: 0; width: 344; height: 42

        Text {
            x: 42; y: 0; width: 300; height: 14
            verticalAlignment: Text.AlignVCenter
            text: parent.title
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        CheckBox14 {
            x: 20; y: 21
            checked: parent.checked
            onToggled: parent.toggled()
        }
        Rectangle {
            x: 41; y: 16; width: 302; height: 24; radius: 6
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder
        }
    }

    MetaRow { y: 7; title: "Title"; checked: root.useTitle; onToggled: root.useTitle = !root.useTitle }
    MetaRow { y: 49; title: "Author"; checked: root.useAuthor; onToggled: root.useAuthor = !root.useAuthor }
    MetaRow { y: 91; title: "Subject"; checked: root.useSubject; onToggled: root.useSubject = !root.useSubject }
    MetaRow { y: 133; title: "Content Creator"; checked: root.useCreator; onToggled: root.useCreator = !root.useCreator }

    // Right column: Keywords
    Text {
        x: 376; y: 7; width: 80; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Keywords"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    CheckBox14 { x: 356; y: 28; checked: root.useKeywords; onToggled: root.useKeywords = !root.useKeywords }

    // Keywords bordered zebra well (scroller gutter on right 13pt)
    Rectangle {
        x: 376; y: 24; width: 242; height: 148
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        Rectangle { x: 1; y: 18; width: 227; height: 17; color: root.wellAlt }
        Rectangle { x: 1; y: 52; width: 227; height: 17; color: root.wellAlt }
        Rectangle { x: 1; y: 86; width: 227; height: 17; color: root.wellAlt }
        Rectangle { x: 1; y: 120; width: 227; height: 17; color: root.wellAlt }
    }

    // SmallSquare + and disabled -
    Rectangle {
        x: 376; y: 176; width: 23; height: 23
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.dark ? "#444242" : "#f9f9f9" }
            GradientStop { position: 1.0; color: root.dark ? "#403f3f" : "#f7f7f7" }
        }
        border.width: 1
        border.color: root.plusBorder
        Canvas {
            anchors.fill: parent
            property color ink: root.plusInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.beginPath()
                ctx.moveTo(11.5, 6.0); ctx.lineTo(11.5, 17.0)
                ctx.moveTo(6.0, 11.5); ctx.lineTo(17.0, 11.5)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.addKeywordClicked() }
    }

    Rectangle {
        x: 399; y: 176; width: 23; height: 23
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.dark ? "#343232" : "#fcfcfc" }
            GradientStop { position: 1.0; color: root.dark ? "#333131" : "#fbfbfb" }
        }
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#d9d9d9"
        Canvas {
            anchors.fill: parent
            property color ink: root.minusInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.moveTo(6.5, 11.5); ctx.lineTo(16.5, 11.5)
                ctx.stroke()
            }
        }
    }
}
