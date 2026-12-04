#include "inhibitsource.h"

#include <QDBusConnection>
#include <QDBusInterface>
#include <QDBusReply>

namespace
{
constexpr int kTimeoutMs = 800;
const QString kApp = QStringLiteral("Kaleidoscope");
const QString kReason = QStringLiteral("Keep awake was turned on");
}

InhibitSource::~InhibitSource()
{
    release();
}

void InhibitSource::setActive(bool v)
{
    if (v == m_active) {
        return;
    }
    if (v) {
        m_active = acquire();
    } else {
        release();
        m_active = false;
    }
    // Always notify: a failed attempt must flip the switch back in the UI.
    Q_EMIT activeChanged();
}

bool InhibitSource::acquire()
{
    auto bus = QDBusConnection::sessionBus();

    QDBusInterface pm(QStringLiteral("org.freedesktop.PowerManagement"),
                      QStringLiteral("/org/freedesktop/PowerManagement/Inhibit"),
                      QStringLiteral("org.freedesktop.PowerManagement.Inhibit"),
                      bus);
    if (pm.isValid()) {
        pm.setTimeout(kTimeoutMs);
        const QDBusReply<uint> r = pm.call(QStringLiteral("Inhibit"), kApp, kReason);
        if (r.isValid()) {
            m_pmCookie = r.value();
            m_havePm = true;
        }
    }

    QDBusInterface ss(QStringLiteral("org.freedesktop.ScreenSaver"),
                      QStringLiteral("/ScreenSaver"),
                      QStringLiteral("org.freedesktop.ScreenSaver"),
                      bus);
    if (ss.isValid()) {
        ss.setTimeout(kTimeoutMs);
        const QDBusReply<uint> r = ss.call(QStringLiteral("Inhibit"), kApp, kReason);
        if (r.isValid()) {
            m_ssCookie = r.value();
            m_haveSs = true;
        }
    }
    return m_havePm || m_haveSs;
}

void InhibitSource::release()
{
    auto bus = QDBusConnection::sessionBus();
    if (m_havePm) {
        QDBusInterface pm(QStringLiteral("org.freedesktop.PowerManagement"),
                          QStringLiteral("/org/freedesktop/PowerManagement/Inhibit"),
                          QStringLiteral("org.freedesktop.PowerManagement.Inhibit"),
                          bus);
        pm.setTimeout(kTimeoutMs);
        pm.call(QStringLiteral("UnInhibit"), m_pmCookie);
        m_havePm = false;
    }
    if (m_haveSs) {
        QDBusInterface ss(QStringLiteral("org.freedesktop.ScreenSaver"),
                          QStringLiteral("/ScreenSaver"),
                          QStringLiteral("org.freedesktop.ScreenSaver"),
                          bus);
        ss.setTimeout(kTimeoutMs);
        ss.call(QStringLiteral("UnInhibit"), m_ssCookie);
        m_haveSs = false;
    }
}
