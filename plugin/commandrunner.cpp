#include "commandrunner.h"

#include <QProcess>
#include <QTimer>

int CommandRunner::run(const QString &program, const QStringList &args, int timeoutMs)
{
    const int id = m_next++;
    if (program.isEmpty()) {
        QTimer::singleShot(0, this, [this, id] { Q_EMIT finished(id, -2, {}, QStringLiteral("empty command")); });
        return id;
    }

    auto *proc = new QProcess(this);
    auto *timeout = new QTimer(proc);
    timeout->setSingleShot(true);
    connect(timeout, &QTimer::timeout, proc, [proc] { proc->kill(); });

    connect(proc, &QProcess::finished, this, [this, id, proc](int code, QProcess::ExitStatus st) {
        Q_EMIT finished(id,
                        st == QProcess::NormalExit ? code : -1,
                        QString::fromUtf8(proc->readAllStandardOutput()),
                        QString::fromUtf8(proc->readAllStandardError()));
        proc->deleteLater();
    });
    // A program that is not installed never reaches finished(). Report it
    // on the next event-loop turn so callers can register their callback first.
    connect(proc, &QProcess::errorOccurred, this, [this, id, proc](QProcess::ProcessError e) {
        if (e != QProcess::FailedToStart) {
            return;
        }
        const QString msg = proc->errorString();
        QTimer::singleShot(0, this, [this, id, msg] { Q_EMIT finished(id, -2, {}, msg); });
        proc->deleteLater();
    });

    proc->start(program, args);
    timeout->start(qMax(500, timeoutMs));
    return id;
}

bool CommandRunner::startDetached(const QString &program, const QStringList &args)
{
    return !program.isEmpty() && QProcess::startDetached(program, args);
}
