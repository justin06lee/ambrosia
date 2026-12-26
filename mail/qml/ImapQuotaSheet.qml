import QtQuick
import QtQuick.Effects
import Ambrosia

// IMAP Account Quota Limits sheet, pixel-matched to macOS 27.3 Mail's
// IMAPQuota.nib (511×356 pt).
Item {
    id: sheet

    implicitWidth: 511
    implicitHeight: 356
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string selectedQuota: "Overall"
    property var quotaOptions: ["Overall", "iCloud", "Work"]
    property string currentlyInUse: ""
    property string totalAvailable: ""
    property string statusText: "Updated just now"
    property var mailboxes: []
    property int selectedRow: -1
    property var onShowMessages: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color tableRow0: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableRow1: dark ? "#2d2d2d" : "#f5f5f5"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerLineSub: dark ? "#323232" : "#e8e8e8"
    readonly property color headerTick: dark ? "#444444" : "#e5e5e5"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color disBtnFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disBtnInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color ctrlPressed: dark ? "#464545" : "#dfdfdf"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(rows, used, avail) {
        mailboxes = rows || [
            { name: "INBOX", count: 142, size: "28.4 MB" },
            { name: "Sent", count: 84, size: "12.1 MB" },
            { name: "Drafts", count: 3, size: "184 KB" },
            { name: "Archive", count: 512, size: "148.6 MB" },
            { name: "Trash", count: 12, size: "1.9 MB" },
        ];
        currentlyInUse = used || "191.2 MB (3.8%)";
        totalAvailable = avail || "5.00 GB";
        statusText = "Quota information is up to date.";
        selectedRow = -1;
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    visible: false
    anchors.fill: parent
    z: 96

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: sheet.dismiss()
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 511
        height: 356
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        MouseArea { anchors.fill: parent; onClicked: {} }

        // "Quota:" label (x=14, y=18.5, w=37, AlignRight)
        Text {
            x: 14
            y: 18.5
            width: 37
            height: 14
            text: "Quota:"
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        // Small popup "Overall" (x=58.5, y=16, w=120, h=20, radius=5)
        Rectangle {
            x: 58.5
            y: 16
            width: 120
            height: 20
            radius: 5
            color: popArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                x: 10
                width: parent.width - 26
                height: parent.height
                text: sheet.selectedQuota
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            Canvas {
                x: parent.width - 14.5
                y: 5.5
                width: 6
                height: 9
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.15;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(0.8, 3.2);
                    c.lineTo(3.0, 0.9);
                    c.lineTo(5.2, 3.2);
                    c.moveTo(0.8, 5.8);
                    c.lineTo(3.0, 8.1);
                    c.lineTo(5.2, 5.8);
                    c.stroke();
                }
            }

            MouseArea {
                id: popArea
                anchors.fill: parent
                onClicked: {
                    const i = sheet.quotaOptions.indexOf(sheet.selectedQuota);
                    sheet.selectedQuota = sheet.quotaOptions[(i + 1) % sheet.quotaOptions.length];
                }
            }
        }

        // "Currently in use:" (x=126, y=90, w=88, AlignRight) + value (x=220.5, y=90)
        Text {
            x: 126
            y: 90
            width: 88
            height: 14
            text: "Currently in use:"
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 220.5
            y: 90
            width: 274
            height: 14
            text: sheet.currentlyInUse
            textFormat: Text.PlainText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // "Total available:" (x=126, y=108, w=88, AlignRight) + value (x=220.5, y=108)
        Text {
            x: 126
            y: 108
            width: 88
            height: 14
            text: "Total available:"
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 220.5
            y: 108
            width: 274
            height: 14
            text: sheet.totalAvailable
            textFormat: Text.PlainText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // 3-column zebra table well (x=17, y=148, w=477, h=166)
        Rectangle {
            x: 17
            y: 148
            width: 477
            height: 166
            color: sheet.tableRow0
            border.width: 1
            border.color: sheet.tableBorder
            clip: true

            // Header band (1..476, 1..29)
            Item {
                x: 1
                y: 1
                width: 475
                height: 28
                z: 2

                Text {
                    x: 10
                    y: 0
                    height: 28
                    text: "Mailbox"
                    color: sheet.dark ? "#e3e3e3" : "#343434"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.variableAxes: ({ opsz: 11 })
                    renderType: Text.NativeRendering
                    verticalAlignment: Text.AlignVCenter
                }
                Rectangle {
                    x: 303
                    y: 6
                    width: 1
                    height: 16
                    color: sheet.headerTick
                }
                Text {
                    x: 308
                    y: 0
                    width: 78
                    height: 28
                    text: "Messages"
                    color: sheet.dark ? "#e3e3e3" : "#343434"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.variableAxes: ({ opsz: 11 })
                    renderType: Text.NativeRendering
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                Rectangle {
                    x: 391.5
                    y: 6
                    width: 1
                    height: 16
                    color: sheet.headerTick
                }
                Text {
                    x: 396
                    y: 0
                    width: 76
                    height: 28
                    text: "Size"
                    color: sheet.dark ? "#e3e3e3" : "#343434"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.variableAxes: ({ opsz: 11 })
                    renderType: Text.NativeRendering
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
                Rectangle {
                    x: 0
                    y: 27
                    width: parent.width
                    height: 1
                    color: sheet.headerLine
                }
                Rectangle {
                    x: 0
                    y: 28
                    width: parent.width
                    height: 0.5
                    color: sheet.headerLineSub
                }
            }

            // Zebra rows (starting at y=29, exact 16pt height)
            Item {
                x: 1
                y: 29
                width: 475
                height: 136
                clip: true

                Repeater {
                    model: Math.max(9, sheet.mailboxes.length)
                    Rectangle {
                        required property int index
                        x: 0
                        y: index * 16
                        width: parent.width
                        height: 16
                        color: sheet.selectedRow === index
                            ? "#017aff"
                            : (index % 2 === 0 ? sheet.tableRow0 : sheet.tableRow1)

                        readonly property var rowData: index < sheet.mailboxes.length ? sheet.mailboxes[index] : null

                        Text {
                            visible: parent.rowData !== null
                            x: 10
                            width: 290
                            height: 16
                            text: parent.rowData ? parent.rowData.name : ""
                            textFormat: Text.PlainText
                            color: sheet.selectedRow === index ? "#ffffff" : sheet.labelInk
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            font.variableAxes: ({ opsz: 11 })
                            renderType: Text.NativeRendering
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }
                        Text {
                            visible: parent.rowData !== null
                            x: 308
                            width: 78
                            height: 16
                            text: parent.rowData ? String(parent.rowData.count) : ""
                            color: sheet.selectedRow === index ? "#ffffff" : sheet.labelInk
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            font.variableAxes: ({ opsz: 11 })
                            renderType: Text.NativeRendering
                            horizontalAlignment: Text.AlignRight
                            verticalAlignment: Text.AlignVCenter
                        }
                        Text {
                            visible: parent.rowData !== null
                            x: 396
                            width: 76
                            height: 16
                            text: parent.rowData ? parent.rowData.size : ""
                            color: sheet.selectedRow === index ? "#ffffff" : sheet.labelInk
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            font.variableAxes: ({ opsz: 11 })
                            renderType: Text.NativeRendering
                            horizontalAlignment: Text.AlignRight
                            verticalAlignment: Text.AlignVCenter
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: if (parent.rowData) sheet.selectedRow = index
                        }
                    }
                }
            }
        }

        // Status text (x=40.5, y=324, w=342, h=14)
        Text {
            x: 40.5
            y: 324
            width: 342
            height: 14
            text: sheet.matchNib ? "progress... <noloc>" : sheet.statusText
            textFormat: Text.PlainText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // "Show Messages" small button (x=389.5, y=322, w=104.5, h=20, radius=5)
        Rectangle {
            readonly property bool enabledBtn: sheet.selectedRow >= 0
            x: 389.5
            y: 322
            width: 104.5
            height: 20
            radius: 5
            color: enabledBtn ? (showArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill) : sheet.disBtnFill

            Text {
                anchors.centerIn: parent
                text: "Show Messages"
                color: parent.enabledBtn ? sheet.btnInk : sheet.disBtnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: showArea
                anchors.fill: parent
                enabled: parent.enabledBtn
                onClicked: {
                    const row = sheet.mailboxes[sheet.selectedRow];
                    const cb = sheet.onShowMessages;
                    sheet.dismiss();
                    if (cb && row)
                        cb(row.name);
                }
            }
        }
    }

    Keys.onEscapePressed: dismiss()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
