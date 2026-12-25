import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 566
    implicitHeight: 278
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool setName: false
    property string trackName: ""
    property bool setArtist: false
    property string artist: ""
    property bool setAlbumArtist: false
    property string albumArtist: ""
    property bool setAlbum: false
    property string album: ""
    property bool setYear: false
    property string year: ""
    property bool setGrouping: false
    property string grouping: ""
    property bool setBpm: false
    property string bpm: ""
    property bool setComposer: false
    property string composer: ""
    property bool setComments: false
    property string comments: ""
    property bool setGenre: false
    property string genre: ""
    property bool setCompilation: false
    property var compilationOptions: ["No", "Yes"]
    property int compilationIndex: 0

    onDarkChanged: {
        genreChv.requestPaint()
        compChv.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    component CheckBoxSmall: Rectangle {
        id: cb
        property bool checked: false
        signal toggled(bool v)
        width: 14
        height: 14
        radius: 4
        color: cb.checked
               ? (root.dark ? "#3e3e3e" : "#d4d4d4")
               : (root.dark ? "#343434" : "#dedede")
        MouseArea {
            anchors.fill: parent
            onClicked: {
                cb.checked = !cb.checked
                cb.toggled(cb.checked)
            }
        }
    }

    component FieldBox: Rectangle {
        id: fb
        property string value: ""
        signal edited(string v)
        height: 24
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: fb.value
            color: root.dk ? "#e1e1e1" : "#212121"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            clip: true
            onTextEdited: {
                fb.value = text
                fb.edited(text)
            }
        }
    }

    // Row 0: Name
    Text { x: 4; width: 73; y: 14; horizontalAlignment: Text.AlignRight; text: "Name:"; color: root.dk ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    CheckBoxSmall { x: 86.5; y: 14; checked: root.setName; onToggled: function(v) { root.setName = v } }
    FieldBox { x: 102.5; y: 9; width: 446; value: root.trackName; onEdited: function(v) { root.trackName = v } }

    // Row 1: Artist
    Text { x: 4; width: 73; y: 44; horizontalAlignment: Text.AlignRight; text: "Artist:"; color: root.dk ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    CheckBoxSmall { x: 86.5; y: 44; checked: root.setArtist; onToggled: function(v) { root.setArtist = v } }
    FieldBox { x: 102.5; y: 39; width: 446; value: root.artist; onEdited: function(v) { root.artist = v } }

    // Row 2: Album Artist
    Text { x: 4; width: 73; y: 74; horizontalAlignment: Text.AlignRight; text: "Album Artist:"; color: root.dk ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    CheckBoxSmall { x: 86.5; y: 74; checked: root.setAlbumArtist; onToggled: function(v) { root.setAlbumArtist = v } }
    FieldBox { x: 102.5; y: 69; width: 446; value: root.albumArtist; onEdited: function(v) { root.albumArtist = v } }

    // Row 3: Album + Year
    Text { x: 4; width: 73; y: 104; horizontalAlignment: Text.AlignRight; text: "Album:"; color: root.dk ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    CheckBoxSmall { x: 86.5; y: 104; checked: root.setAlbum; onToggled: function(v) { root.setAlbum = v } }
    FieldBox { x: 102.5; y: 99; width: 321.5; value: root.album; onEdited: function(v) { root.album = v } }

    Text { x: 428; width: 32.5; y: 104; horizontalAlignment: Text.AlignRight; text: "Year:"; color: root.dk ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    CheckBoxSmall { x: 469.5; y: 104; checked: root.setYear; onToggled: function(v) { root.setYear = v } }
    FieldBox { x: 486.5; y: 99; width: 62; value: root.year; onEdited: function(v) { root.year = v } }

    // Row 4: Grouping + BPM
    Text { x: 4; width: 73; y: 134; horizontalAlignment: Text.AlignRight; text: "Grouping:"; color: root.dk ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    CheckBoxSmall { x: 86.5; y: 134; checked: root.setGrouping; onToggled: function(v) { root.setGrouping = v } }
    FieldBox { x: 102.5; y: 129; width: 321.5; value: root.grouping; onEdited: function(v) { root.grouping = v } }

    Text { x: 428; width: 32.5; y: 134; horizontalAlignment: Text.AlignRight; text: "BPM:"; color: root.dk ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    CheckBoxSmall { x: 469.5; y: 134; checked: root.setBpm; onToggled: function(v) { root.setBpm = v } }
    FieldBox { x: 486.5; y: 129; width: 62; value: root.bpm; onEdited: function(v) { root.bpm = v } }

    // Row 5: Composer
    Text { x: 4; width: 73; y: 164; horizontalAlignment: Text.AlignRight; text: "Composer:"; color: root.dk ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    CheckBoxSmall { x: 86.5; y: 164; checked: root.setComposer; onToggled: function(v) { root.setComposer = v } }
    FieldBox { x: 102.5; y: 159; width: 446; value: root.composer; onEdited: function(v) { root.composer = v } }

    // Row 6: Comments (multi-line)
    Text { x: 4; width: 73; y: 194; horizontalAlignment: Text.AlignRight; text: "Comments:"; color: root.dk ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    CheckBoxSmall { x: 86.5; y: 194; checked: root.setComments; onToggled: function(v) { root.setComments = v } }
    Rectangle {
        x: 102.5
        y: 189
        width: 446
        height: 52
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            wrapMode: TextEdit.Wrap
            text: root.comments
            color: root.dk ? "#e1e1e1" : "#212121"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            clip: true
            onTextChanged: if (text !== root.comments) root.comments = text
        }
    }

    // Row 7: Genre combo + Part of a compilation
    Text { x: 4; width: 73; y: 251; horizontalAlignment: Text.AlignRight; text: "Genre:"; color: root.dk ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    CheckBoxSmall { x: 86.5; y: 251; checked: root.setGenre; onToggled: function(v) { root.setGenre = v } }
    Rectangle {
        x: 102.5
        y: 247
        width: 237
        height: 22
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 28
            verticalAlignment: TextInput.AlignVCenter
            text: root.genre
            color: root.dk ? "#e1e1e1" : "#212121"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            clip: true
            onTextEdited: root.genre = text
        }

        Rectangle {
            x: parent.width - 23.5
            y: 4
            width: 19.5
            height: 14
            radius: 4
            color: root.dark ? "#2c2c2c" : "#e3e3e3"

            Canvas {
                id: genreChv
                anchors.centerIn: parent
                width: 10
                height: 10
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                    ctx.lineWidth = 1.3
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.0, 3.6)
                    ctx.lineTo(5.0, 6.6)
                    ctx.lineTo(8.0, 3.6)
                    ctx.stroke()
                }
            }
        }
    }

    Text { x: 345; width: 116; y: 251; horizontalAlignment: Text.AlignRight; text: "Part of a compilation:"; color: root.dk ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    CheckBoxSmall { x: 470.5; y: 251; checked: root.setCompilation; onToggled: function(v) { root.setCompilation = v } }
    Rectangle {
        x: 487.5
        y: 248
        width: 60
        height: 20
        radius: 5
        color: compArea.pressed
               ? (root.dark ? "#3e3e3e" : "#d4d4d4")
               : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.compilationOptions[root.compilationIndex] || ""
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: compChv
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#232323"
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 4.4)
                ctx.lineTo(5.6, 1.8)
                ctx.lineTo(8.2, 4.4)
                ctx.moveTo(3.0, 7.6)
                ctx.lineTo(5.6, 10.2)
                ctx.lineTo(8.2, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: compArea
            anchors.fill: parent
            onClicked: root.compilationIndex = (root.compilationIndex + 1) % root.compilationOptions.length
        }
    }
}
