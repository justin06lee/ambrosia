import QtQuick
import QtQuick.Effects
import Ambrosia
import FontBook

// File ▸ Validate Selection & File ▸ Resolve Duplicates… modal sheet.
Item {
    id: sheet

    required property var window
    property bool dark: Look.dark
    // "validate" or "duplicates"
    property string mode: "validate"
    property var report: ({ passed: 0, warnings: 0, errors: 0, results: [] })
    property var duplicates: ({ count: 0, groups: [], removable: [] })

    signal resolveRequested(var files)

    function openValidation(res) {
        mode = "validate";
        report = res || { passed: 0, warnings: 0, errors: 0, results: [] };
        visible = true;
    }
    function openDuplicates(dups) {
        mode = "duplicates";
        duplicates = dups || { count: 0, groups: [], removable: [] };
        visible = true;
    }
    function dismiss() {
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }

    anchors.fill: parent
    visible: false
    z: 65

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#4a000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.dismiss()
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 520
        height: body.implicitHeight + 36
        radius: 14
        color: sheet.dark ? "#282726" : "#f6f6f6"
        border.width: 0.5
        border.color: sheet.dark ? "#464544" : "#d4d4d4"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.5 : 0.24
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 44
        }

        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        Column {
            id: body
            x: 20
            y: 18
            width: parent.width - 40
            spacing: 12

            Row {
                width: parent.width
                spacing: 10
                Label {
                    text: sheet.mode === "validate" ? "Font Validation" : "Resolve Duplicates"
                    font.pixelSize: 14
                    font.weight: 700
                    color: sheet.dark ? "#fbfbfb" : "#050505"
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: sheet.mode === "validate"
                        ? (sheet.report.passed + " passed · " + sheet.report.warnings + " warnings · " + sheet.report.errors + " errors")
                        : (sheet.duplicates.count === 0 ? "No duplicate fonts found" : sheet.duplicates.count + " duplicate styles found")
                    font.pixelSize: 12
                    color: sheet.dark ? "#a8a6a5" : "#666666"
                }
            }

            // Validation results list
            Rectangle {
                visible: sheet.mode === "validate"
                width: parent.width
                height: Math.max(110, Math.min(260, valCol.implicitHeight + 8))
                radius: 8
                color: sheet.dark ? "#1e1e1e" : "#ffffff"
                border.width: 1
                border.color: sheet.dark ? "#3e3e3e" : "#e5e5e5"

                Flickable {
                    anchors.fill: parent
                    anchors.margins: 4
                    contentHeight: valCol.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: valCol
                        width: parent.width
                        spacing: 2
                        Repeater {
                            model: sheet.report.results || []
                            delegate: Rectangle {
                                required property var modelData
                                width: parent.width
                                height: rowCol.implicitHeight + 10
                                radius: 6
                                color: "transparent"
                                Rectangle {
                                    x: 8; y: 9
                                    width: 14; height: 14; radius: 7
                                    color: modelData.status === "pass" ? "#34c759"
                                         : modelData.status === "warning" ? "#ff9500"
                                         : "#ff3b30"
                                    Label {
                                        anchors.centerIn: parent
                                        text: modelData.status === "pass" ? "✓" : modelData.status === "warning" ? "!" : "×"
                                        font.pixelSize: 10
                                        font.weight: 700
                                        color: "#ffffff"
                                    }
                                }
                                Column {
                                    id: rowCol
                                    x: 28; y: 5
                                    width: parent.width - 36
                                    spacing: 2
                                    Label {
                                        width: parent.width
                                        elide: Text.ElideRight
                                        text: modelData.family + (modelData.style ? " — " + modelData.style : "") + "  (" + modelData.name + ")"
                                        font.pixelSize: 12
                                        font.weight: 600
                                        color: sheet.dark ? "#fbfbfb" : "#111111"
                                    }
                                    Label {
                                        width: parent.width
                                        wrapMode: Text.WordWrap
                                        text: (modelData.issues && modelData.issues.length > 0)
                                            ? modelData.issues.join(" ")
                                            : "No problems were found in this font."
                                        font.pixelSize: 11
                                        color: modelData.status === "pass"
                                            ? (sheet.dark ? "#8e8e8e" : "#777777")
                                            : (modelData.status === "warning" ? "#ff9f0a" : "#ff453a")
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Duplicates list
            Rectangle {
                visible: sheet.mode === "duplicates"
                width: parent.width
                height: Math.max(110, Math.min(260, dupCol.implicitHeight + 8))
                radius: 8
                color: sheet.dark ? "#1e1e1e" : "#ffffff"
                border.width: 1
                border.color: sheet.dark ? "#3e3e3e" : "#e5e5e5"

                Label {
                    visible: (sheet.duplicates.groups || []).length === 0
                    anchors.centerIn: parent
                    text: "All installed fonts are unique. No duplicate copies were found."
                    font.pixelSize: 12
                    color: sheet.dark ? "#909090" : "#777777"
                }

                Flickable {
                    visible: (sheet.duplicates.groups || []).length > 0
                    anchors.fill: parent
                    anchors.margins: 4
                    contentHeight: dupCol.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: dupCol
                        width: parent.width
                        spacing: 6
                        Repeater {
                            model: sheet.duplicates.groups || []
                            delegate: Column {
                                required property var modelData
                                width: parent.width
                                spacing: 2
                                Label {
                                    x: 8
                                    text: modelData.family + " — " + modelData.style
                                    font.pixelSize: 12
                                    font.weight: 600
                                    color: sheet.dark ? "#fbfbfb" : "#111111"
                                }
                                Repeater {
                                    model: modelData.copies || []
                                    delegate: Row {
                                        required property var modelData
                                        x: 14
                                        width: parent.width - 20
                                        spacing: 6
                                        Label {
                                            text: modelData.keep ? "Keep" : (modelData.user ? "Trash" : "System")
                                            font.pixelSize: 10
                                            font.weight: 600
                                            color: modelData.keep ? "#34c759" : (modelData.user ? "#ff9500" : "#8e8e93")
                                        }
                                        Label {
                                            width: parent.width - 48
                                            elide: Text.ElideMiddle
                                            text: modelData.file
                                            font.pixelSize: 11
                                            color: sheet.dark ? "#b0aeac" : "#555555"
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Item {
                width: parent.width
                height: 26
                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    PushButton {
                        visible: sheet.mode === "duplicates" && (sheet.duplicates.removable || []).length > 0
                        width: 152; height: 24
                        text: "Resolve Automatically"
                        primary: true
                        onClicked: {
                            const files = sheet.duplicates.removable.slice();
                            sheet.dismiss();
                            sheet.resolveRequested(files);
                        }
                    }
                    PushButton {
                        width: 68; height: 24
                        text: "Done"
                        primary: sheet.mode === "validate" || (sheet.duplicates.removable || []).length === 0
                        onClicked: sheet.dismiss()
                    }
                }
            }
        }
    }
}
