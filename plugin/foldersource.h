#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QVariantList>

// Lists the images in a wallpaper folder so the UI can show a picker. Only the
// folder itself is read unless `recursive` is on (then two levels of sub-folders,
// capped). An empty folder setting falls back to ~/Pictures/Wallpapers,
// then ~/Pictures.
class FolderSource : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString folder READ folder WRITE setFolder NOTIFY folderChanged)
    Q_PROPERTY(QString effectiveFolder READ effectiveFolder NOTIFY folderChanged)
    Q_PROPERTY(bool recursive READ recursive WRITE setRecursive NOTIFY recursiveChanged)
    // Each entry: { path, url, name }
    Q_PROPERTY(QVariantList images READ images NOTIFY imagesChanged)

public:
    explicit FolderSource(QObject *parent = nullptr)
        : QObject(parent)
    {
    }

    QString folder() const { return m_folder; }
    QString effectiveFolder() const { return m_effective; }
    QVariantList images() const { return m_images; }

    bool recursive() const { return m_recursive; }

    void setFolder(const QString &f);
    void setRecursive(bool v);
    Q_INVOKABLE void refresh();

Q_SIGNALS:
    void folderChanged();
    void recursiveChanged();
    void imagesChanged();

private:
    QString m_folder;
    QString m_effective;
    bool m_recursive = false;
    QVariantList m_images;
};
