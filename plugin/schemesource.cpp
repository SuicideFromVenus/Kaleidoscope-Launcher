#include "schemesource.h"

#include <QColor>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QSettings>
#include <QStandardPaths>
#include <algorithm>

namespace
{
QColor readRgb(QSettings &s, const QString &key, const QColor &fallback)
{
    QStringList p = s.value(key).toStringList();
    // A value like "49,54,59" comes back as three entries; a bare one as one.
    if (p.size() == 1) {
        p = p.first().split(QLatin1Char(','));
    }
    if (p.size() < 3) {
        return fallback;
    }
    bool ok1 = false, ok2 = false, ok3 = false;
    const int r = p[0].trimmed().toInt(&ok1);
    const int g = p[1].trimmed().toInt(&ok2);
    const int b = p[2].trimmed().toInt(&ok3);
    return (ok1 && ok2 && ok3) ? QColor(qBound(0, r, 255), qBound(0, g, 255), qBound(0, b, 255)) : fallback;
}

double luminance(const QColor &c)
{
    return 0.2126 * c.redF() + 0.7152 * c.greenF() + 0.0722 * c.blueF();
}
}

SchemeSource::SchemeSource(QObject *parent)
    : QObject(parent)
{
    m_globals = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/kdeglobals");

    m_debounce.setSingleShot(true);
    m_debounce.setInterval(200);
    connect(&m_debounce, &QTimer::timeout, this, &SchemeSource::onGlobalsChanged);
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, &m_debounce, qOverload<>(&QTimer::start));

    refresh();
}

void SchemeSource::refresh()
{
    QVariantList list;
    QStringList seen;

    // locateAll lists the user's directory first, so a user copy of a scheme
    // wins over a system one with the same id.
    const QStringList dirs = QStandardPaths::locateAll(QStandardPaths::GenericDataLocation,
                                                       QStringLiteral("color-schemes"),
                                                       QStandardPaths::LocateDirectory);
    for (const QString &dir : dirs) {
        const QFileInfoList files = QDir(dir).entryInfoList({QStringLiteral("*.colors")}, QDir::Files | QDir::Readable);
        for (const QFileInfo &fi : files) {
            const QString id = fi.completeBaseName();
            if (seen.contains(id)) {
                continue;
            }
            seen << id;

            QSettings s(fi.absoluteFilePath(), QSettings::IniFormat);
            const QColor window = readRgb(s, QStringLiteral("Colors:Window/BackgroundNormal"), QColor(0x2a, 0x2e, 0x32));
            const QColor view = readRgb(s, QStringLiteral("Colors:View/BackgroundNormal"), window);
            const QColor button = readRgb(s, QStringLiteral("Colors:Button/BackgroundNormal"), window);
            const QColor accent = readRgb(s, QStringLiteral("Colors:Selection/BackgroundNormal"), QColor(0x3d, 0xae, 0xe9));
            const QColor text = readRgb(s, QStringLiteral("Colors:Window/ForegroundNormal"), QColor(0xee, 0xee, 0xee));
            QString name = s.value(QStringLiteral("Name")).toString();
            if (name.isEmpty()) {
                name = id;
            }

            QVariantMap m;
            m[QStringLiteral("id")] = id;
            m[QStringLiteral("name")] = name;
            m[QStringLiteral("window")] = window.name();
            m[QStringLiteral("view")] = view.name();
            m[QStringLiteral("button")] = button.name();
            m[QStringLiteral("accent")] = accent.name();
            m[QStringLiteral("text")] = text.name();
            m[QStringLiteral("dark")] = luminance(window) < 0.5;
            list << m;
        }
    }

    std::sort(list.begin(), list.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(QStringLiteral("name")).toString().compare(b.toMap().value(QStringLiteral("name")).toString(), Qt::CaseInsensitive) < 0;
    });

    m_schemes = list;
    Q_EMIT schemesChanged();
    readCurrent();
    m_retries = 0;
    onGlobalsChanged();
}

void SchemeSource::readCurrent()
{
    QString cur;
    if (QFile::exists(m_globals)) {
        QSettings s(m_globals, QSettings::IniFormat);
        cur = s.value(QStringLiteral("ColorScheme")).toString();
    }
    if (cur != m_current) {
        m_current = cur;
        Q_EMIT currentChanged();
    }
}

// Note: QSettings maps the INI [General] section to the top level, so keys
// there are read without a "General/" prefix.
// KConfig replaces files atomically, which makes the watcher drop the old
// path. Re-read, then re-add the path (retrying briefly while it is missing).
void SchemeSource::onGlobalsChanged()
{
    readCurrent();
    if (QFile::exists(m_globals)) {
        if (!m_watcher.files().contains(m_globals)) {
            m_watcher.addPath(m_globals);
        }
        m_retries = 0;
    } else if (m_retries++ < 10) {
        m_debounce.start();
    }
}
