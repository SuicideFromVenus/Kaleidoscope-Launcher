#include "cavasource.h"

#include <QTextStream>
#include <algorithm>

CavaSource::CavaSource(QObject *parent)
    : QObject(parent)
{
    m_restart.setSingleShot(true);
    m_restart.setInterval(200);
    connect(&m_restart, &QTimer::timeout, this, [this] {
        stop();
        if (m_running) {
            start();
        }
    });

    connect(&m_proc, &QProcess::readyReadStandardOutput, this, &CavaSource::onReadyRead);
    connect(&m_proc, &QProcess::started, this, [this] {
        setAvailable(true);
        setError({});
    });
    connect(&m_proc, &QProcess::errorOccurred, this, [this](QProcess::ProcessError e) {
        if (e == QProcess::FailedToStart) {
            setAvailable(false);
            setError(QStringLiteral("Could not start '%1'. Is cava installed?").arg(m_cavaPath));
        }
    });
    connect(&m_proc, &QProcess::finished, this, [this](int, QProcess::ExitStatus) {
        setAvailable(false);
    });
}

CavaSource::~CavaSource()
{
    stop();
}

void CavaSource::setBars(int v)
{
    v = std::clamp(v, 4, 256);
    if (v == m_bars) return;
    m_bars = v;
    Q_EMIT barsChanged();
    scheduleRestart();
}

void CavaSource::setFramerate(int v)
{
    v = std::clamp(v, 10, 144);
    if (v == m_framerate) return;
    m_framerate = v;
    Q_EMIT framerateChanged();
    scheduleRestart();
}

void CavaSource::setCavaPath(const QString &v)
{
    if (v == m_cavaPath) return;
    m_cavaPath = v;
    Q_EMIT cavaPathChanged();
    scheduleRestart();
}

void CavaSource::setInputMethod(const QString &v)
{
    if (v == m_inputMethod) return;
    m_inputMethod = v;
    Q_EMIT inputMethodChanged();
    scheduleRestart();
}

void CavaSource::setRunning(bool v)
{
    if (v == m_running) return;
    m_running = v;
    Q_EMIT runningChanged();
    scheduleRestart();
}

void CavaSource::scheduleRestart()
{
    m_restart.start();
}

void CavaSource::start()
{
    if (m_config.isOpen()) {
        m_config.close();
    }
    if (!m_config.open()) {
        setError(QStringLiteral("Could not create a temporary cava config."));
        return;
    }

    QTextStream out(&m_config);
    out << "[general]\n"
        << "bars = " << m_bars << "\n"
        << "framerate = " << m_framerate << "\n"
        << "autosens = 1\n"
        << "[input]\n"
        << "method = " << m_inputMethod << "\n"
        << "source = auto\n"
        << "[output]\n"
        << "method = raw\n"
        << "raw_target = /dev/stdout\n"
        << "data_format = ascii\n"
        << "ascii_max_range = 1000\n"
        << "bar_delimiter = 59\n"
        << "frame_delimiter = 10\n"
        << "channels = mono\n"
        << "[smoothing]\n"
        << "noise_reduction = 60\n";
    out.flush();
    m_config.flush();

    m_buffer.clear();
    m_proc.setProcessChannelMode(QProcess::SeparateChannels);
    m_proc.start(m_cavaPath, {QStringLiteral("-p"), m_config.fileName()});
}

void CavaSource::stop()
{
    if (m_proc.state() != QProcess::NotRunning) {
        m_proc.terminate();
        if (!m_proc.waitForFinished(500)) {
            m_proc.kill();
            m_proc.waitForFinished(500);
        }
    }
    setAvailable(false);
    if (!m_values.isEmpty()) {
        m_values.clear();
        Q_EMIT valuesChanged();
    }
}

void CavaSource::onReadyRead()
{
    m_buffer += m_proc.readAllStandardOutput();

    // keep only the newest complete line
    const int last = m_buffer.lastIndexOf('\n');
    if (last < 0) return;
    const int prev = m_buffer.lastIndexOf('\n', last - 1);
    const QByteArray line = m_buffer.mid(prev + 1, last - prev - 1);
    m_buffer.remove(0, last + 1);

    QVariantList list;
    list.reserve(m_bars);
    const auto parts = line.split(';');
    for (const QByteArray &p : parts) {
        if (p.isEmpty()) continue;
        list.append(std::clamp(p.toDouble() / 1000.0, 0.0, 1.0));
    }
    if (list.isEmpty()) return;
    m_values = list;
    Q_EMIT valuesChanged();
}

void CavaSource::setAvailable(bool v)
{
    if (v == m_available) return;
    m_available = v;
    Q_EMIT availableChanged();
}

void CavaSource::setError(const QString &e)
{
    if (e == m_error) return;
    m_error = e;
    Q_EMIT errorChanged();
}
