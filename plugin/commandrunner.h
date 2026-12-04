#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QStringList>

// Runs a program with an explicit argument list (never through a shell, so
// nothing a user types or a file name contains can be interpreted as a
// command). Results come back through finished(); the id returned by run()
// lets the caller match a result to its request.
class CommandRunner : public QObject
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit CommandRunner(QObject *parent = nullptr)
        : QObject(parent)
    {
    }

    Q_INVOKABLE int run(const QString &program, const QStringList &args = {}, int timeoutMs = 8000);
    Q_INVOKABLE bool startDetached(const QString &program, const QStringList &args = {});

Q_SIGNALS:
    // exitCode: the process exit code, -1 if it crashed or timed out,
    // -2 if it could not be started (not installed).
    void finished(int id, int exitCode, const QString &out, const QString &err);

private:
    int m_next = 1;
};
