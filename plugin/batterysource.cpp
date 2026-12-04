#include "batterysource.h"

#include <QDir>
#include <QFile>
#include <algorithm>

namespace
{
QString readLine(const QString &path)
{
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly | QIODevice::Text)) {
        return {};
    }
    return QString::fromUtf8(f.readLine()).trimmed();
}
}

BatterySource::BatterySource(QObject *parent)
    : QObject(parent)
{
    m_timer.setInterval(5000);
    connect(&m_timer, &QTimer::timeout, this, &BatterySource::poll);
}

void BatterySource::setRunning(bool v)
{
    if (v == m_running) return;
    m_running = v;
    if (v) {
        poll();
        m_timer.start();
    } else {
        m_timer.stop();
    }
    Q_EMIT runningChanged();
}

void BatterySource::setInterval(int ms)
{
    ms = std::clamp(ms, 1000, 60000);
    if (ms == m_timer.interval()) return;
    m_timer.setInterval(ms);
    Q_EMIT intervalChanged();
}

void BatterySource::poll()
{
    const QDir root(QStringLiteral("/sys/class/power_supply"));
    double sum = 0;
    int count = 0;
    bool charging = false;
    bool discharging = false;
    bool full = false;
    bool ac = false;

    const auto entries = root.entryList(QDir::Dirs | QDir::NoDotAndDotDot);
    for (const QString &name : entries) {
        const QString base = root.filePath(name);
        const QString type = readLine(base + QStringLiteral("/type"));

        if (type == QLatin1String("Mains") || type == QLatin1String("USB")) {
            if (readLine(base + QStringLiteral("/online")) == QLatin1String("1")) ac = true;
            continue;
        }
        if (type != QLatin1String("Battery")) continue;

        // Skip peripherals (mice, controllers, headsets): scope is "Device" for those.
        if (readLine(base + QStringLiteral("/scope")) == QLatin1String("Device")) continue;

        bool ok = false;
        const double cap = readLine(base + QStringLiteral("/capacity")).toDouble(&ok);
        if (!ok) continue;
        sum += cap;
        ++count;

        const QString st = readLine(base + QStringLiteral("/status"));
        if (st == QLatin1String("Charging")) charging = true;
        else if (st == QLatin1String("Discharging")) discharging = true;
        else if (st == QLatin1String("Full")) full = true;
    }

    const bool has = count > 0;
    const double pct = has ? sum / count / 100.0 : 0.0;
    QString status;
    if (!has) status = QStringLiteral("none");
    else if (charging) status = QStringLiteral("charging");
    else if (discharging) status = QStringLiteral("discharging");
    else if (full) status = QStringLiteral("full");
    else status = QStringLiteral("idle");

    const bool plugged = ac || charging || full;
    if (has == m_hasBattery && qFuzzyCompare(pct + 1, m_percent + 1) && charging == m_charging
        && plugged == m_pluggedIn && status == m_status) {
        return;
    }
    m_hasBattery = has;
    m_percent = pct;
    m_charging = charging;
    m_pluggedIn = plugged;
    m_status = status;
    Q_EMIT changed();
}
