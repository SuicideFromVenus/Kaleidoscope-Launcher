#pragma once

#include <QObject>
#include <QQmlEngine>

// "Keep awake": while active, holds a power-management and a screensaver
// inhibition so the screen does not dim, lock or suspend. The inhibitions are
// tied to this process, so they disappear on their own if Plasma restarts.
class InhibitSource : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool active READ active WRITE setActive NOTIFY activeChanged)

public:
    explicit InhibitSource(QObject *parent = nullptr)
        : QObject(parent)
    {
    }
    ~InhibitSource() override;

    bool active() const { return m_active; }
    void setActive(bool v);

Q_SIGNALS:
    void activeChanged();

private:
    bool acquire();
    void release();

    bool m_active = false;
    bool m_havePm = false;
    bool m_haveSs = false;
    uint m_pmCookie = 0;
    uint m_ssCookie = 0;
};
