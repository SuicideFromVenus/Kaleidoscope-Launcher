#pragma once

#include <QFileSystemWatcher>
#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QTimer>

// Finds the image behind the active desktop wallpaper by reading Plasma's own
// containment config (plasma-org.kde.plasma.desktop-appletsrc) and follows it
// when the wallpaper changes. Handles plain image files and wallpaper packages
// (a folder with contents/images/<size>.<ext>). Slideshows and plugin
// wallpapers have no single image, so they report available = false and the
// UI falls back to the logo.
class WallpaperSource : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool running READ running WRITE setRunning NOTIFY runningChanged)
    Q_PROPERTY(bool available READ available NOTIFY changed)
    Q_PROPERTY(QString source READ source NOTIFY changed) // file:// URL

public:
    explicit WallpaperSource(QObject *parent = nullptr);

    bool running() const { return m_running; }
    bool available() const { return !m_source.isEmpty(); }
    QString source() const { return m_source; }

    void setRunning(bool v);

Q_SIGNALS:
    void runningChanged();
    void changed();

private:
    void refresh();
    void rewatch();

    QFileSystemWatcher m_watcher;
    QTimer m_debounce;
    QString m_configPath;
    QString m_source;
    bool m_running = false;
};
