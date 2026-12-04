#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QTimer>

// Reads the system battery from /sys/class/power_supply. Averages every
// internal battery (type "Battery", scope "System"), so peripherals such as
// wireless mice or controllers are ignored. Desktops simply report
// hasBattery = false, which lets the UI hide the gauge.
class BatterySource : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool running READ running WRITE setRunning NOTIFY runningChanged)
    Q_PROPERTY(int interval READ interval WRITE setInterval NOTIFY intervalChanged)
    Q_PROPERTY(bool hasBattery READ hasBattery NOTIFY changed)
    Q_PROPERTY(double percent READ percent NOTIFY changed)
    Q_PROPERTY(bool charging READ charging NOTIFY changed)
    Q_PROPERTY(bool pluggedIn READ pluggedIn NOTIFY changed)
    Q_PROPERTY(QString status READ status NOTIFY changed)

public:
    explicit BatterySource(QObject *parent = nullptr);

    bool running() const { return m_running; }
    int interval() const { return m_timer.interval(); }
    bool hasBattery() const { return m_hasBattery; }
    double percent() const { return m_percent; }
    bool charging() const { return m_charging; }
    bool pluggedIn() const { return m_pluggedIn; }
    QString status() const { return m_status; }

    void setRunning(bool v);
    void setInterval(int ms);

Q_SIGNALS:
    void runningChanged();
    void intervalChanged();
    void changed();

private:
    void poll();

    QTimer m_timer;
    bool m_running = false;
    bool m_hasBattery = false;
    double m_percent = 0;
    bool m_charging = false;
    bool m_pluggedIn = false;
    QString m_status;
};
