import QtQuick
import QtQuick.Effects
import Ambrosia

// Inspector Time Zone city picker sheet, pixel-matched to macOS 26 Calendar's
// InspectorTimeZoneView.nib (230×114 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string cityText: "<NO LOC>"
    property string resolvedZone: "<NO LOC>"
    property var cityOptions: [
        "Cupertino, United States",
        "New York, United States",
        "London, United Kingdom",
        "Tokyo, Japan",
        "Seoul, South Korea",
        "Sydney, Australia"
    ]
    property var onAccept: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#c8c8c8"
    readonly property color comboBtnFill: Theme.dark ? "#2b2b2b" : "#e8e8e8"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"
    readonly property color spinnerInk: Theme.dark ? "#5e5e5e" : "#9c9c9c"

    function open(initial, cb) {
        cityText = initial || "";
        resolvedZone = initial || "";
        onAccept = cb || null;
        visible = true;
        cityInput.forceActiveFocus();
        cityInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onAccept = null;
    }

    function submit() {
        const cb = onAccept;
        const val = cityText;
        dismiss();
        if (cb)
            cb(val);
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 230
        height: 114
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Bold 13pt heading "Type a city name:" (20, 8, 170×16)
        Text {
            x: 20
            y: 8
            width: 170
            height: 16
            text: "Type a city name:"
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
        }

        // 16×16 spinner indicator (194, 8)
        Canvas {
            x: 194
            y: 8
            width: 16
            height: 16
            property bool dark: Theme.dark
            onDarkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                c.clearRect(0, 0, width, height);
                c.strokeStyle = sheet.spinnerInk;
                c.lineWidth = 1.5;
                c.lineCap = "round";
                for (let i = 0; i < 8; i++) {
                    const a = (i * Math.PI) / 4;
                    c.beginPath();
                    c.moveTo(8 + Math.cos(a) * 3.5, 8 + Math.sin(a) * 3.5);
                    c.lineTo(8 + Math.cos(a) * 6.8, 8 + Math.sin(a) * 6.8);
                    c.stroke();
                }
            }
        }

        // Small outer-rim ComboBox (19, 31, 192×22, r=6)
        Rectangle {
            x: 19
            y: 31
            width: 192
            height: 22
            radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextInput {
                id: cityInput
                x: 6
                y: 0
                width: parent.width - 32
                height: parent.height
                text: sheet.cityText
                onTextEdited: {
                    sheet.cityText = text;
                    sheet.resolvedZone = text;
                }
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }

            // Inner dropdown pill (width - 23.5, y=3.5, 19.5×15, r=3.5)
            Rectangle {
                x: parent.width - 23.5
                y: 3.5
                width: 19.5
                height: 15
                radius: 3.5
                color: sheet.comboBtnFill

                Canvas {
                    anchors.centerIn: parent
                    width: 10
                    height: 10
                    property bool dark: Theme.dark
                    onDarkChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d");
                        c.clearRect(0, 0, width, height);
                        c.strokeStyle = sheet.btnInk;
                        c.lineWidth = 1.35;
                        c.lineCap = "round";
                        c.lineJoin = "round";
                        c.beginPath();
                        c.moveTo(2.0, 3.5);
                        c.lineTo(5.0, 6.8);
                        c.lineTo(8.0, 3.5);
                        c.stroke();
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        const idx = sheet.cityOptions.indexOf(sheet.cityText);
                        const next = sheet.cityOptions[(idx + 1) % sheet.cityOptions.length];
                        sheet.cityText = next;
                        sheet.resolvedZone = next;
                    }
                }
            }
        }

        // Resolved timezone caption (20, 60, 190×14, 11pt)
        Text {
            x: 20
            y: 60
            width: 190
            height: 14
            text: sheet.resolvedZone
            color: sheet.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Small Cancel button (53, 83, 72×20, r=5)
        Rectangle {
            x: 53
            y: 83
            width: 72
            height: 20
            radius: 5
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Small OK button (133, 83, 72×20, r=5)
        Rectangle {
            x: 133
            y: 83
            width: 72
            height: 20
            radius: 5
            color: okArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "OK"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}
