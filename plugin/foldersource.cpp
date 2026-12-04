#include "foldersource.h"

#include <QDir>
#include <QFileInfo>
#include <QStandardPaths>
#include <QUrl>
#include <algorithm>

namespace
{
constexpr int kMaxImages = 400;
constexpr int kMaxSubfolderDepth = 2;

bool isImage(const QString &suffix)
{
    static const QStringList ok = {QStringLiteral("jpg"), QStringLiteral("jpeg"), QStringLiteral("png"), QStringLiteral("webp"),
                                   QStringLiteral("bmp"), QStringLiteral("gif"), QStringLiteral("avif"), QStringLiteral("jxl")};
    return ok.contains(suffix.toLower());
}

void scan(const QDir &dir, int depth, int maxDepth, QVariantList &out)
{
    const QFileInfoList files = dir.entryInfoList(QDir::Files | QDir::Readable, QDir::Name | QDir::IgnoreCase);
    for (const QFileInfo &fi : files) {
        if (out.size() >= kMaxImages) {
            return;
        }
        if (!isImage(fi.suffix())) {
            continue;
        }
        QVariantMap m;
        m[QStringLiteral("path")] = fi.absoluteFilePath();
        m[QStringLiteral("url")] = QUrl::fromLocalFile(fi.absoluteFilePath()).toString();
        m[QStringLiteral("name")] = fi.completeBaseName();
        out << m;
    }
    if (depth >= maxDepth) {
        return;
    }
    const QFileInfoList subs = dir.entryInfoList(QDir::Dirs | QDir::NoDotAndDotDot | QDir::Readable, QDir::Name | QDir::IgnoreCase);
    for (const QFileInfo &sub : subs) {
        if (out.size() >= kMaxImages) {
            return;
        }
        scan(QDir(sub.absoluteFilePath()), depth + 1, maxDepth, out);
    }
}
}

void FolderSource::setFolder(const QString &f)
{
    if (f == m_folder) {
        return;
    }
    m_folder = f;
    refresh();
}

void FolderSource::setRecursive(bool v)
{
    if (v == m_recursive) {
        return;
    }
    m_recursive = v;
    Q_EMIT recursiveChanged();
    refresh();
}

void FolderSource::refresh()
{
    QString path = m_folder.trimmed();
    if (path.startsWith(QStringLiteral("file://"))) {
        path = QUrl(path).toLocalFile();
    }
    if (path.startsWith(QLatin1Char('~'))) {
        path = QDir::homePath() + path.mid(1);
    }
    if (path.isEmpty()) {
        const QString pics = QStandardPaths::writableLocation(QStandardPaths::PicturesLocation);
        path = QDir(pics + QStringLiteral("/Wallpapers")).exists() ? pics + QStringLiteral("/Wallpapers") : pics;
    }

    m_effective = path;
    QVariantList list;
    const QDir dir(path);
    if (dir.exists()) {
        scan(dir, 0, m_recursive ? kMaxSubfolderDepth : 0, list);
    }
    m_images = list;
    Q_EMIT folderChanged();
    Q_EMIT imagesChanged();
}
