#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QVariantList>
#include <memory>

// The search bar's engine: runs the text through KRunner (applications,
// System Settings pages, files, calculator, unit conversion, windows, and
// whatever else the user has enabled in System Settings > Search). Results
// stream in as the runners answer.
//
// Built only when KDE's KRunner library (KF6Runner) is available at compile
// time; otherwise `available` is false and the search bar says so.
class RunnerSource : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool available READ available CONSTANT)
    Q_PROPERTY(QString query READ query WRITE setQuery NOTIFY queryChanged)
    // Each entry: { index, text, subtext, icon, category, relevance }
    Q_PROPERTY(QVariantList results READ results NOTIFY resultsChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)

public:
    explicit RunnerSource(QObject *parent = nullptr);
    ~RunnerSource() override;

    bool available() const;
    QString query() const { return m_query; }
    QVariantList results() const { return m_results; }
    bool busy() const { return m_busy; }

    void setQuery(const QString &q);

    // Runs the result with the given `index` (as listed in results).
    Q_INVOKABLE bool run(int index);
    Q_INVOKABLE void clear();

Q_SIGNALS:
    void queryChanged();
    void resultsChanged();
    void busyChanged();

private:
    void syncBusy();
    struct Private;
    std::unique_ptr<Private> d;

    QString m_query;
    QVariantList m_results;
    bool m_busy = false;
};
