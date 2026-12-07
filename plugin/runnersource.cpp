#include "runnersource.h"

#include <QHash>
#include <QTimer>
#include <algorithm>
#include <numeric>

#ifdef HAVE_KRUNNER
#include <KRunner/QueryMatch>
#include <KRunner/RunnerManager>
#endif

namespace
{
constexpr int kMaxResults = 40;
}

struct RunnerSource::Private {
    QTimer *watchdog = nullptr;   // clears `busy` if a runner never reports back
#ifdef HAVE_KRUNNER
    KRunner::RunnerManager *manager = nullptr;
    QList<KRunner::QueryMatch> matches;
#endif
};

RunnerSource::RunnerSource(QObject *parent)
    : QObject(parent)
    , d(new Private)
{
    d->watchdog = new QTimer(this);
    d->watchdog->setSingleShot(true);
    d->watchdog->setInterval(4000);
    connect(d->watchdog, &QTimer::timeout, this, [this] {
        if (m_busy) {
            m_busy = false;
            Q_EMIT busyChanged();
        }
    });
#ifdef HAVE_KRUNNER
    d->manager = new KRunner::RunnerManager(this);

    connect(d->manager, &KRunner::RunnerManager::matchesChanged, this, [this](const QList<KRunner::QueryMatch> &matches) {
        // A late answer to a query the user has already cleared.
        if (m_query.isEmpty()) {
            return;
        }
        d->matches = matches;

        // Group by category, best category first, best match first within it.
        QHash<QString, qreal> bestOf;
        auto categoryOf = [](const KRunner::QueryMatch &m) {
            const QString c = m.matchCategory();
            return c.isEmpty() ? QStringLiteral("Results") : c;
        };
        for (const KRunner::QueryMatch &m : matches) {
            const QString c = categoryOf(m);
            bestOf[c] = std::max(bestOf.value(c, 0.0), m.relevance());
        }
        QList<int> order(matches.size());
        std::iota(order.begin(), order.end(), 0);
        std::stable_sort(order.begin(), order.end(), [&](int a, int b) {
            const QString ca = categoryOf(matches[a]);
            const QString cb = categoryOf(matches[b]);
            if (ca != cb) {
                const qreal ba = bestOf.value(ca), bb = bestOf.value(cb);
                return ba != bb ? ba > bb : ca < cb;
            }
            return matches[a].relevance() > matches[b].relevance();
        });

        QVariantList out;
        for (int i : std::as_const(order)) {
            if (out.size() >= kMaxResults) {
                break;
            }
            const KRunner::QueryMatch &m = matches[i];
            QVariantMap r;
            r[QStringLiteral("index")] = i;
            r[QStringLiteral("text")] = m.text();
            r[QStringLiteral("subtext")] = m.subtext();
            r[QStringLiteral("icon")] = m.iconName().isEmpty() ? QStringLiteral("system-run") : m.iconName();
            r[QStringLiteral("category")] = categoryOf(m);
            r[QStringLiteral("relevance")] = m.relevance();
            out << r;
        }
        m_results = out;
        Q_EMIT resultsChanged();
    });

    // `busy` follows KRunner's own `querying` state. It only turns false once
    // every runner has finished the *current* query. (queryFinished is not
    // usable for this: starting a new query emits it for the old, cancelled
    // one, which made `busy` drop while the new query had only just started.)
    connect(d->manager, &KRunner::RunnerManager::queryingChanged, this, [this] {
        syncBusy();
    });
#endif
}

RunnerSource::~RunnerSource() = default;

bool RunnerSource::available() const
{
#ifdef HAVE_KRUNNER
    return true;
#else
    return false;
#endif
}

void RunnerSource::syncBusy()
{
#ifdef HAVE_KRUNNER
    const bool now = !m_query.isEmpty() && d->manager->querying();
    if (now) {
        if (!d->watchdog->isActive()) {
            d->watchdog->start();
        }
    } else {
        d->watchdog->stop();
    }
    if (m_busy != now) {
        m_busy = now;
        Q_EMIT busyChanged();
    }
#endif
}

void RunnerSource::setQuery(const QString &q)
{
    const QString t = q.trimmed();
    if (t == m_query) {
        return;
    }
    m_query = t;
    Q_EMIT queryChanged();

    if (t.isEmpty()) {
        clear();
        return;
    }
#ifdef HAVE_KRUNNER
    d->watchdog->start();
    d->manager->launchQuery(t);
    // launchQuery flips `querying` synchronously, but if the previous query
    // was still running it stays true and emits nothing, so read it directly.
    syncBusy();
#endif
}

void RunnerSource::clear()
{
    m_query.clear();
#ifdef HAVE_KRUNNER
    d->matches.clear();
#endif
    if (!m_results.isEmpty()) {
        m_results.clear();
        Q_EMIT resultsChanged();
    }
    if (m_busy) {
        m_busy = false;
        Q_EMIT busyChanged();
    }
    Q_EMIT queryChanged();
}

bool RunnerSource::run(int index)
{
#ifdef HAVE_KRUNNER
    if (index < 0 || index >= d->matches.size()) {
        return false;
    }
    d->manager->run(d->matches.at(index));
    return true;
#else
    Q_UNUSED(index)
    return false;
#endif
}
