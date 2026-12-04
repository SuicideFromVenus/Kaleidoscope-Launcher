#pragma once

#include <QFileSystemWatcher>
#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QTimer>
#include <QVariantList>

// Lists the installed Plasma colour schemes (*.colors) with a handful of
// preview colours each, and follows the active one by watching kdeglobals.
// Applying a scheme is done by the caller (plasma-apply-colorscheme).
class SchemeSource : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    // Each entry: { id, name, window, view, button, accent, text, dark }
    Q_PROPERTY(QVariantList schemes READ schemes NOTIFY schemesChanged)
    Q_PROPERTY(QString current READ current NOTIFY currentChanged)

public:
    explicit SchemeSource(QObject *parent = nullptr);

    QVariantList schemes() const { return m_schemes; }
    QString current() const { return m_current; }

    Q_INVOKABLE void refresh();

Q_SIGNALS:
    void schemesChanged();
    void currentChanged();

private:
    void readCurrent();
    void onGlobalsChanged();

    QFileSystemWatcher m_watcher;
    QTimer m_debounce;
    QString m_globals;
    QVariantList m_schemes;
    QString m_current;
    int m_retries = 0;
};
