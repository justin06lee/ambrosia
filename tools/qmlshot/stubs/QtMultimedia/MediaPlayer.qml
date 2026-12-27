import QtQuick

QtObject {
    enum PlaybackState { StoppedState = 0, PlayingState = 1, PausedState = 2 }
    enum MediaStatus { NoMedia = 0, LoadingMedia = 1, LoadedMedia = 2, StalledMedia = 3, BufferingMedia = 4, BufferedMedia = 5, EndOfMedia = 6, InvalidMedia = 7 }
    enum Loops { Infinite = -1 }

    property url source: ""
    property int loops: 1
    property int playbackState: 0
    property int mediaStatus: 0
    property int position: 0
    property int duration: 0
    property real playbackRate: 1.0
    property var audioOutput: null
    property var videoOutput: null
    property string errorString: ""
    property bool hasVideo: false
    property bool hasAudio: false
    property bool seekable: false

    function play() { playbackState = 1; }
    function pause() { playbackState = 2; }
    function stop() { playbackState = 0; position = 0; }
}
