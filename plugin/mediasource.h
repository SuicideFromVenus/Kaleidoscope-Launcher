#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QTimer>
#include <QVariantMap>

// Talks to whichever MPRIS media player is active on the session bus
// (Spotify, Firefox, VLC, mpv, Elisa...). While running it polls once a second
// without blocking the UI. Prefers a player that is playing, then the one it
// showed last.
class MediaSource : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool running READ running WRITE setRunning NOTIFY runningChanged)
    Q_PROPERTY(bool available READ available NOTIFY changed)
    Q_PROPERTY(bool playing READ playing NOTIFY changed)
    Q_PROPERTY(QString title READ title NOTIFY changed)
    Q_PROPERTY(QString artist READ artist NOTIFY changed)
    Q_PROPERTY(QString album READ album NOTIFY changed)
    Q_PROPERTY(QString artUrl READ artUrl NOTIFY changed)
    Q_PROPERTY(QString player READ player NOTIFY changed)
    Q_PROPERTY(bool canNext READ canNext NOTIFY changed)
    Q_PROPERTY(bool canPrevious READ canPrevious NOTIFY changed)
    Q_PROPERTY(double position READ position NOTIFY changed) // seconds
    Q_PROPERTY(double length READ length NOTIFY changed)     // seconds, 0 if unknown

public:
    explicit MediaSource(QObject *parent = nullptr);

    bool running() const { return m_running; }
    bool available() const { return !m_service.isEmpty(); }
    bool playing() const { return m_playing; }
    QString title() const { return m_title; }
    QString artist() const { return m_artist; }
    QString album() const { return m_album; }
    QString artUrl() const { return m_artUrl; }
    QString player() const { return m_player; }
    bool canNext() const { return m_canNext; }
    bool canPrevious() const { return m_canPrevious; }
    double position() const { return m_position; }
    double length() const { return m_length; }

    void setRunning(bool v);

    Q_INVOKABLE void playPause();
    Q_INVOKABLE void next();
    Q_INVOKABLE void previous();

Q_SIGNALS:
    void runningChanged();
    void changed();

private:
    struct Candidate {
        QString service;
        QString status;
        QVariantMap props;
    };

    void poll();
    void call(const QString &method);
    void choose();
    void clear();

    QTimer m_timer;
    bool m_running = false;
    bool m_polling = false;
    int m_pending = 0;
    QList<Candidate> m_candidates;

    QString m_service;
    QString m_player;
    bool m_playing = false;
    QString m_title, m_artist, m_album, m_artUrl;
    bool m_canNext = false, m_canPrevious = false;
    double m_position = 0, m_length = 0;
};
