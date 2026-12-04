#include "wallpapersource.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QMap>
#include <QStandardPaths>
#include <QTextStream>
#include <QUrl>

namespace
{
// A wallpaper package keeps its renditions in contents/images; the largest
// file is the best match for any panel or popup size.
QString bestInPackage(const QString &dir)
{
    QDir images(dir + QStringLiteral("/contents/images"));
    if (!images.exists()) {
        return {};
    }
    const auto files = images.entryInfoList({QStringLiteral("*.png"), QStringLiteral("*.jpg"), QStringLiteral("*.jpeg"),
                                             QStringLiteral("*.webp"), QStringLiteral("*.svg")},
                                            QDir::Files, QDir::Size);
    return files.isEmpty() ? QString() : files.first().absoluteFilePath();
}

QString resolve(const QString &raw)
{
    QString path = raw.startsWith(QLatin1String("file:")) ? QUrl(raw).toLocalFile() : raw;
    if (path.isEmpty()) {
        return {};
    }
    QFileInfo fi(path);
    if (fi.isDir()) {
        path = bestInPackage(path);
    } else if (!fi.exists()) {
        return {};
    }
    return path.isEmpty() ? QString() : QUrl::fromLocalFile(path).toString();
}
}

WallpaperSource::WallpaperSource(QObject *parent)
    : QObject(parent)
{
    m_configPath = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation)
        + QStringLiteral("/plasma-org.kde.plasma.desktop-appletsrc");

    m_debounce.setSingleShot(true);
    m_debounce.setInterval(400);
    connect(&m_debounce, &QTimer::timeout, this, [this] {
        refresh();
        rewatch(); // Plasma replaces the file on save, which drops the watch
    });
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, this, [this] { m_debounce.start(); });
}

void WallpaperSource::setRunning(bool v)
{
    if (v == m_running) return;
    m_running = v;
    if (v) {
        refresh();
        rewatch();
    } else {
        m_debounce.stop();
        if (!m_watcher.files().isEmpty()) m_watcher.removePaths(m_watcher.files());
    }
    Q_EMIT runningChanged();
}

void WallpaperSource::rewatch()
{
    if (m_running && !m_watcher.files().contains(m_configPath) && QFile::exists(m_configPath)) {
        m_watcher.addPath(m_configPath);
    }
}

void WallpaperSource::refresh()
{
    QFile f(m_configPath);
    QString found;
    if (f.open(QIODevice::ReadOnly | QIODevice::Text)) {
        // KConfig nests groups as [A][B][C]; QSettings cannot read that, so scan by hand.
        QMap<QString, QString> plugins;  // containment id -> plugin
        QMap<QString, QString> images;   // containment id -> Image value
        QString section;
        QTextStream in(&f);
        while (!in.atEnd()) {
            const QString line = in.readLine().trimmed();
            if (line.startsWith(QLatin1Char('['))) {
                section = line;
                continue;
            }
            const int eq = line.indexOf(QLatin1Char('='));
            if (eq <= 0 || !section.startsWith(QLatin1String("[Containments]["))) continue;
            const QString key = line.left(eq);
            const QString val = line.mid(eq + 1).trimmed();
            const QStringList parts = section.mid(1, section.size() - 2).split(QStringLiteral("]["));
            if (parts.size() < 2) continue;
            const QString id = parts.at(1);
            if (parts.size() == 2 && key == QLatin1String("plugin")) {
                plugins[id] = val;
            } else if (parts.size() == 5 && parts.at(2) == QLatin1String("Wallpaper")
                       && parts.at(3) == QLatin1String("org.kde.image") && parts.at(4) == QLatin1String("General")
                       && key == QLatin1String("Image")) {
                images[id] = val;
            }
        }
        for (auto it = images.cbegin(); it != images.cend(); ++it) {
            if (plugins.value(it.key()) == QLatin1String("org.kde.panel")) continue;
            found = resolve(it.value());
            if (!found.isEmpty()) break;
        }
    }
    if (found != m_source) {
        m_source = found;
        Q_EMIT changed();
    }
}
