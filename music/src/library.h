#pragma once

#include <QAudioOutput>
#include <QMediaPlayer>
#include <QObject>
#include <QQmlEngine>
#include <QVariantList>
#include <QVariantMap>

class Library : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QVariantList tracks READ tracks NOTIFY libraryChanged)
    Q_PROPERTY(QVariantList albums READ albums NOTIFY libraryChanged)
    Q_PROPERTY(QVariantList artists READ artists NOTIFY libraryChanged)
    Q_PROPERTY(QVariantList playlists READ playlists NOTIFY playlistsChanged)
    Q_PROPERTY(QStringList favorites READ favorites NOTIFY favoritesChanged)

    Q_PROPERTY(QVariantMap currentTrack READ currentTrack NOTIFY playbackChanged)
    Q_PROPERTY(QVariantList queue READ queue NOTIFY playbackChanged)
    Q_PROPERTY(int queueIndex READ queueIndex NOTIFY playbackChanged)
    Q_PROPERTY(bool playing READ playing NOTIFY playbackChanged)
    Q_PROPERTY(qint64 position READ position NOTIFY positionChanged)
    Q_PROPERTY(qint64 duration READ duration NOTIFY playbackChanged)
    Q_PROPERTY(qreal volume READ volume WRITE setVolume NOTIFY volumeChanged)
    Q_PROPERTY(bool muted READ muted WRITE setMuted NOTIFY volumeChanged)
    Q_PROPERTY(bool shuffle READ shuffle WRITE setShuffle NOTIFY playbackChanged)
    Q_PROPERTY(QString repeatMode READ repeatMode WRITE setRepeatMode NOTIFY playbackChanged)

public:
    explicit Library(const QString &root, QObject *parent = nullptr);
    static Library *create(QQmlEngine *, QJSEngine *) {
        QJSEngine::setObjectOwnership(s_instance, QJSEngine::CppOwnership);
        return s_instance;
    }

    QVariantList tracks() const { return m_tracks; }
    QVariantList albums() const { return m_albums; }
    QVariantList artists() const { return m_artists; }
    QVariantList playlists() const { return m_playlists; }
    QStringList favorites() const { return m_favorites; }

    QVariantMap currentTrack() const;
    QVariantList queue() const { return m_queue; }
    int queueIndex() const { return m_queueIndex; }
    bool playing() const;
    qint64 position() const { return m_player->position(); }
    qint64 duration() const;
    qreal volume() const { return m_audio->volume(); }
    bool muted() const { return m_audio->isMuted(); }
    bool shuffle() const { return m_shuffle; }
    QString repeatMode() const { return m_repeatMode; }

    void setVolume(qreal v);
    void setMuted(bool m);
    void setShuffle(bool s);
    void setRepeatMode(const QString &mode);

    Q_INVOKABLE void rescan();
    Q_INVOKABLE void setMediaLocation(const QString &path);
    Q_INVOKABLE void importFiles(const QStringList &paths);
    Q_INVOKABLE void playFromList(const QVariantList &list, int startIndex);
    Q_INVOKABLE void playTrackPath(const QString &path);
    Q_INVOKABLE void playNext(const QString &path);
    Q_INVOKABLE void addToQueue(const QString &path);
    Q_INVOKABLE void removeFromQueue(int index);
    Q_INVOKABLE void clearQueue();
    Q_INVOKABLE void playQueueAt(int index);
    Q_INVOKABLE void togglePlay();
    Q_INVOKABLE void next();
    Q_INVOKABLE void previous();
    Q_INVOKABLE void seek(qint64 ms);
    Q_INVOKABLE void cycleRepeat();

    Q_INVOKABLE QVariantList tracksForAlbum(const QString &albumKey) const;
    Q_INVOKABLE QVariantList tracksForArtist(const QString &artist) const;
    Q_INVOKABLE QVariantList tracksForPlaylist(const QString &playlistId) const;
    Q_INVOKABLE QVariantList searchTracks(const QString &query) const;

    Q_INVOKABLE QString createPlaylist(const QString &name);
    Q_INVOKABLE void renamePlaylist(const QString &id, const QString &name);
    Q_INVOKABLE bool deletePlaylist(const QString &id);
    Q_INVOKABLE bool restorePlaylist(const QString &id, const QString &name, const QStringList &trackPaths, int index);
    Q_INVOKABLE QStringList playlistTrackPaths(const QString &id) const;
    Q_INVOKABLE bool addToPlaylist(const QString &id, const QString &trackPath);
    Q_INVOKABLE bool insertIntoPlaylistAt(const QString &id, const QString &trackPath, int index);
    Q_INVOKABLE bool removeFromPlaylist(const QString &id, const QString &trackPath);
    Q_INVOKABLE bool exportPlaylistM3u(const QString &id, const QString &targetPath) const;
    Q_INVOKABLE QString importPlaylistM3u(const QString &filePath);
    Q_INVOKABLE bool isFavorite(const QString &trackPath) const;
    Q_INVOKABLE bool toggleFavorite(const QString &trackPath);
    Q_INVOKABLE QVariantList favoriteTracks() const;
    Q_INVOKABLE QVariantList lyricsForTrack(const QString &trackPath) const;

Q_SIGNALS:
    void libraryChanged();
    void playlistsChanged();
    void favoritesChanged();
    void playbackChanged();
    void positionChanged();
    void volumeChanged();
    void saveError(const QString &message);

private:
    QVariantMap readTrack(const QString &filePath);
    QString extractArtwork(const QString &filePath, const QString &albumKey);
    void rebuildAggregates();
    void loadPlaylists();
    bool savePlaylists();
    void loadFavorites();
    bool saveFavorites();
    QVariantMap trackByPath(const QString &path) const;
    void loadCurrent();

    static Library *s_instance;
    QString m_root;
    QString m_extraRoot;
    QString m_cacheDir;
    QString m_playlistFile;
    QString m_favoritesFile;
    QVariantList m_tracks;
    QVariantList m_albums;
    QVariantList m_artists;
    QVariantList m_playlists;
    QStringList m_favorites;
    bool m_playlistsCorrupt = false;
    bool m_favoritesCorrupt = false;
    QVariantList m_queue;
    int m_queueIndex = -1;
    bool m_shuffle = false;
    QString m_repeatMode = QStringLiteral("off");
    QMediaPlayer *m_player = nullptr;
    QAudioOutput *m_audio = nullptr;
};
