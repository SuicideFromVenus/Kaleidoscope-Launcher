/****************************************************************************
** Generated QML type registration code
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include <QtQml/qqml.h>
#include <QtQml/qqmlmoduleregistration.h>

#if __has_include(<batterysource.h>)
#  include <batterysource.h>
#endif
#if __has_include(<cavasource.h>)
#  include <cavasource.h>
#endif
#if __has_include(<commandrunner.h>)
#  include <commandrunner.h>
#endif
#if __has_include(<foldersource.h>)
#  include <foldersource.h>
#endif
#if __has_include(<inhibitsource.h>)
#  include <inhibitsource.h>
#endif
#if __has_include(<mediasource.h>)
#  include <mediasource.h>
#endif
#if __has_include(<runnersource.h>)
#  include <runnersource.h>
#endif
#if __has_include(<schemesource.h>)
#  include <schemesource.h>
#endif
#if __has_include(<wallpapersource.h>)
#  include <wallpapersource.h>
#endif


#if !defined(QT_STATIC)
#define Q_QMLTYPE_EXPORT Q_DECL_EXPORT
#else
#define Q_QMLTYPE_EXPORT
#endif
Q_QMLTYPE_EXPORT void qml_register_types_org_kaleidoscope_audio()
{
    QT_WARNING_PUSH QT_WARNING_DISABLE_DEPRECATED
    qmlRegisterTypesAndRevisions<BatterySource>("org.kaleidoscope.audio", 1);
    qmlRegisterTypesAndRevisions<CavaSource>("org.kaleidoscope.audio", 1);
    qmlRegisterTypesAndRevisions<CommandRunner>("org.kaleidoscope.audio", 1);
    qmlRegisterTypesAndRevisions<FolderSource>("org.kaleidoscope.audio", 1);
    qmlRegisterTypesAndRevisions<InhibitSource>("org.kaleidoscope.audio", 1);
    qmlRegisterTypesAndRevisions<MediaSource>("org.kaleidoscope.audio", 1);
    qmlRegisterTypesAndRevisions<RunnerSource>("org.kaleidoscope.audio", 1);
    qmlRegisterTypesAndRevisions<SchemeSource>("org.kaleidoscope.audio", 1);
    qmlRegisterTypesAndRevisions<WallpaperSource>("org.kaleidoscope.audio", 1);
    QT_WARNING_POP
    qmlRegisterModule("org.kaleidoscope.audio", 1, 0);
}

static const QQmlModuleRegistration orgkaleidoscopeaudioRegistration("org.kaleidoscope.audio", qml_register_types_org_kaleidoscope_audio);
