#pragma once

#include <QObject>
#include <QProcess>
#include <QQmlEngine>
#include <QTemporaryFile>
#include <QTimer>
#include <QVariantList>

// Runs `cava` in raw ASCII mode and exposes the newest frame as a list of
// reals in 0..1. Only the latest complete frame is kept, so a slow UI never
// builds up a backlog.
class CavaSource : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(int bars READ bars WRITE setBars NOTIFY barsChanged)
    Q_PROPERTY(int framerate READ framerate WRITE setFramerate NOTIFY framerateChanged)
    Q_PROPERTY(QString cavaPath READ cavaPath WRITE setCavaPath NOTIFY cavaPathChanged)
    Q_PROPERTY(QString inputMethod READ inputMethod WRITE setInputMethod NOTIFY inputMethodChanged)
    Q_PROPERTY(bool running READ running WRITE setRunning NOTIFY runningChanged)
    Q_PROPERTY(QVariantList values READ values NOTIFY valuesChanged)
    Q_PROPERTY(bool available READ available NOTIFY availableChanged)
    Q_PROPERTY(QString error READ error NOTIFY errorChanged)

public:
    explicit CavaSource(QObject *parent = nullptr);
    ~CavaSource() override;

    int bars() const { return m_bars; }
    int framerate() const { return m_framerate; }
    QString cavaPath() const { return m_cavaPath; }
    QString inputMethod() const { return m_inputMethod; }
    bool running() const { return m_running; }
    QVariantList values() const { return m_values; }
    bool available() const { return m_available; }
    QString error() const { return m_error; }

    void setBars(int v);
    void setFramerate(int v);
    void setCavaPath(const QString &v);
    void setInputMethod(const QString &v);
    void setRunning(bool v);

Q_SIGNALS:
    void barsChanged();
    void framerateChanged();
    void cavaPathChanged();
    void inputMethodChanged();
    void runningChanged();
    void valuesChanged();
    void availableChanged();
    void errorChanged();

private:
    void scheduleRestart();
    void start();
    void stop();
    void onReadyRead();
    void setAvailable(bool v);
    void setError(const QString &e);

    QProcess m_proc;
    QTemporaryFile m_config;
    QTimer m_restart;
    QByteArray m_buffer;
    QVariantList m_values;
    int m_bars = 48;
    int m_framerate = 60;
    QString m_cavaPath = QStringLiteral("cava");
    QString m_inputMethod = QStringLiteral("pulse");
    bool m_running = false;
    bool m_available = false;
    QString m_error;
};
