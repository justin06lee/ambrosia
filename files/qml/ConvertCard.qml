import QtQuick
import QtQuick.Effects
import Ambrosia

// Quick Actions > Convert Image: the window dims and a card asks what to
// make of the pictures, as Finder's small Convert Image window does: the
// format, how large (the longer side: Small 320, Medium 640, Large 1280,
// or as it is) and Cancel beside the button that says what it will make.
// A Mac's also offers HEIF and to keep what a camera wrote; nothing here
// is behind either, so they are left out. Set from memory of the Mac's,
// not measured.
Rectangle {
    id: convert

    required property var finder
    property var urls: []
    property string format: "jpeg"
    property int longest: 0
    signal accepted(var urls, string format, int longest)

    readonly property var formats: [{ text: "JPEG", value: "jpeg" }, { text: "PNG", value: "png" }]
    readonly property var sizes: [
        { text: "Small", value: 320 }, { text: "Medium", value: 640 }, { text: "Large", value: 1280 }, { text: "Actual Size", value: 0 },
    ]

    function ask(urls) {
        convert.urls = urls;
        visible = true;
        card.forceActiveFocus();
    }
    function dismiss() {
        visible = false;
        finder.panelFocus();
    }
    function accept() {
        const urls = convert.urls;
        dismiss();
        accepted(urls, format, longest);
    }

    visible: false
    radius: Finder.windowRadius
    color: Theme.dark ? "#66000000" : "#33000000"
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 320
        height: column.height + 36
        radius: 20
        color: Theme.dark ? "#343431" : "#f7f7f7"
        border.width: 0.5
        border.color: Theme.dark ? "#33ffffff" : "#26000000"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }
        Keys.onReturnPressed: convert.accept()
        Keys.onEnterPressed: convert.accept()
        Keys.onEscapePressed: convert.dismiss()

        Column {
            id: column
            x: 18
            y: 18
            width: parent.width - 36
            spacing: 12
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Convert Image"
                style: Theme.text.headline
            }
            // The names end where the choices begin.
            Grid {
                anchors.horizontalCenter: parent.horizontalCenter
                columns: 2
                columnSpacing: 8
                rowSpacing: 8
                verticalItemAlignment: Grid.AlignVCenter
                horizontalItemAlignment: Grid.AlignRight
                Label { text: "Format:" }
                PopupButton {
                    width: 130
                    items: convert.formats
                    current: convert.format
                    onChosen: (value) => convert.format = value
                }
                Label { text: "Image Size:" }
                PopupButton {
                    width: 130
                    items: convert.sizes
                    current: convert.longest
                    onChosen: (value) => convert.longest = value
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                topPadding: 6
                spacing: 10
                PushButton {
                    width: (column.width - 10) / 2
                    text: "Cancel"
                    onClicked: convert.dismiss()
                }
                PushButton {
                    width: (column.width - 10) / 2
                    primary: true
                    text: "Convert to " + (convert.formats.find(each => each.value === convert.format)?.text ?? "")
                    onClicked: convert.accept()
                }
            }
        }
    }
}
