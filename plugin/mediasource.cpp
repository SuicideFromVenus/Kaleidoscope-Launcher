#include "mediasource.h"

#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QRegularExpression>

namespace
{
const QString kPrefix = QStringLiteral("org.mpris.MediaPlayer2.");
const QString kPath = QStringLiteral("/org/mpris/MediaPlayer2");
const QString kPlayerIface = QStringLiteral("org.mpris.MediaPlayer2.Player");

QVariantMap asMap(const QVariant &v)
{
    if (v.canConvert<QDBusArgument>()) {
        return qdbus_cast<QVariantMap>(v.value<QDBusArgument>());
    }
    return v.toMap();
}

QString firstString(const QVariant &v)
{
    QStringList l;
    if (v.canConvert<QDBusArgument>()) {
        l = qdbus_cast<QStringList>(v.value<QDBusArgument>());
    } else {
        l = v.toStringList();
    }
    return l.join(QStringLiteral(", "));
}
}

MediaSource::MediaSource(QObject *parent)
    : QObject(parent)
{
    m_timer.setInterval(1000);
    connect(&m_timer, &QTimer::timeout, this, &MediaSource::poll);
}

void MediaSource::setRunning(bool v)
{
    if (v == m_running) {
        return;
    }
    m_running = v;
    if (v) {
        poll();
        m_timer.start();
    } else {
        m_timer.stop();
    }
    Q_EMIT runningChanged();
}

void MediaSource::poll()
{
    auto *bus = QDBusConnection::sessionBus().interface();
    if (m_polling || !bus) {
        return;
    }
    m_polling = true;

    auto *w = new QDBusPendingCallWatcher(bus->asyncCall(QStringLiteral("ListNames")), this);
    connect(w, &QDBusPendingCallWatcher::finished, this, [this](QDBusPendingCallWatcher *watcher) {
        watcher->deleteLater();
        QDBusPendingReply<QStringList> reply = *watcher;
        QStringList players;
        if (reply.isValid()) {
            for (const QString &n : reply.value()) {
                if (n.startsWith(kPrefix)) {
                    players << n;
                }
            }
        }
        if (players.isEmpty()) {
            m_polling = false;
            clear();
            return;
        }

        m_candidates.clear();
        m_pending = players.size();
        for (const QString &name : std::as_const(players)) {
            QDBusMessage msg = QDBusMessage::createMethodCall(name, kPath, QStringLiteral("org.freedesktop.DBus.Properties"), QStringLiteral("GetAll"));
            msg << kPlayerIface;
            auto *pw = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(msg, 500), this);
            connect(pw, &QDBusPendingCallWatcher::finished, this, [this, name](QDBusPendingCallWatcher *propsWatcher) {
                propsWatcher->deleteLater();
                QDBusPendingReply<QVariantMap> r = *propsWatcher;
                if (r.isValid()) {
                    Candidate c;
                    c.service = name;
                    c.props = r.value();
                    c.status = c.props.value(QStringLiteral("PlaybackStatus")).toString();
                    m_candidates << c;
                }
                if (--m_pending == 0) {
                    m_polling = false;
                    choose();
                }
            });
        }
    });
}

void MediaSource::choose()
{
    const Candidate *best = nullptr;
    for (const Candidate &c : std::as_const(m_candidates)) {
        if (c.status == QLatin1String("Playing")) {
            best = &c;
            break;
        }
    }
    if (!best) {
        for (const Candidate &c : std::as_const(m_candidates)) {
            if (c.service == m_service) {
                best = &c;
                break;
            }
        }
    }
    if (!best && !m_candidates.isEmpty()) {
        best = &m_candidates.first();
    }
    if (!best) {
        clear();
        return;
    }

    const QVariantMap md = asMap(best->props.value(QStringLiteral("Metadata")));
    const QString title = md.value(QStringLiteral("xesam:title")).toString();
    const QString artist = firstString(md.value(QStringLiteral("xesam:artist")));
    const QString album = md.value(QStringLiteral("xesam:album")).toString();
    const QString art = md.value(QStringLiteral("mpris:artUrl")).toString();
    const double length = md.value(QStringLiteral("mpris:length")).toLongLong() / 1e6;
    const double pos = best->props.value(QStringLiteral("Position")).toLongLong() / 1e6;
    const bool playing = best->status == QLatin1String("Playing");
    const bool cn = best->props.value(QStringLiteral("CanGoNext")).toBool();
    const bool cp = best->props.value(QStringLiteral("CanGoPrevious")).toBool();
    QString player = best->service.mid(kPrefix.size());
    player.remove(QRegularExpression(QStringLiteral("\\.instance\\d+$")));

    const bool differs = best->service != m_service || title != m_title || artist != m_artist || album != m_album || art != m_artUrl
        || playing != m_playing || cn != m_canNext || cp != m_canPrevious || length != m_length || qAbs(pos - m_position) > 0.01 || player != m_player;
    m_service = best->service;
    m_title = title;
    m_artist = artist;
    m_album = album;
    m_artUrl = art;
    m_length = length;
    m_position = pos;
    m_playing = playing;
    m_canNext = cn;
    m_canPrevious = cp;
    m_player = player;
    if (differs) {
        Q_EMIT changed();
    }
}

void MediaSource::clear()
{
    if (m_service.isEmpty() && m_title.isEmpty()) {
        return;
    }
    m_service.clear();
    m_player.clear();
    m_title.clear();
    m_artist.clear();
    m_album.clear();
    m_artUrl.clear();
    m_playing = false;
    m_canNext = m_canPrevious = false;
    m_position = m_length = 0;
    Q_EMIT changed();
}

void MediaSource::call(const QString &method)
{
    if (m_service.isEmpty()) {
        return;
    }
    QDBusMessage msg = QDBusMessage::createMethodCall(m_service, kPath, kPlayerIface, method);
    QDBusConnection::sessionBus().asyncCall(msg, 500);
    // Refresh soon so the buttons reflect the change without waiting a second.
    QTimer::singleShot(200, this, &MediaSource::poll);
}

void MediaSource::playPause() { call(QStringLiteral("PlayPause")); }
void MediaSource::next() { call(QStringLiteral("Next")); }
void MediaSource::previous() { call(QStringLiteral("Previous")); }
