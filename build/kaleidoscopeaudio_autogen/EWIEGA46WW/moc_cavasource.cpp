/****************************************************************************
** Meta object code from reading C++ file 'cavasource.h'
**
** Created by: The Qt Meta Object Compiler version 69 (Qt 6.11.2)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "../../../plugin/cavasource.h"
#include <QtCore/qmetatype.h>

#include <QtCore/qtmochelpers.h>

#include <memory>


#include <QtCore/qxptype_traits.h>
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'cavasource.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 69
#error "This file was generated using the moc from 6.11.2. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

#ifndef Q_CONSTINIT
#define Q_CONSTINIT
#endif

QT_WARNING_PUSH
QT_WARNING_DISABLE_DEPRECATED
QT_WARNING_DISABLE_GCC("-Wuseless-cast")
namespace {
struct qt_meta_tag_ZN10CavaSourceE_t {};
} // unnamed namespace

template <> constexpr inline auto CavaSource::qt_create_metaobjectdata<qt_meta_tag_ZN10CavaSourceE_t>()
{
    namespace QMC = QtMocConstants;
    QtMocHelpers::StringRefStorage qt_stringData {
        "CavaSource",
        "QML.Element",
        "auto",
        "barsChanged",
        "",
        "framerateChanged",
        "cavaPathChanged",
        "inputMethodChanged",
        "runningChanged",
        "valuesChanged",
        "availableChanged",
        "errorChanged",
        "bars",
        "framerate",
        "cavaPath",
        "inputMethod",
        "running",
        "values",
        "QVariantList",
        "available",
        "error"
    };

    QtMocHelpers::UintData qt_methods {
        // Signal 'barsChanged'
        QtMocHelpers::SignalData<void()>(3, 4, QMC::AccessPublic, QMetaType::Void),
        // Signal 'framerateChanged'
        QtMocHelpers::SignalData<void()>(5, 4, QMC::AccessPublic, QMetaType::Void),
        // Signal 'cavaPathChanged'
        QtMocHelpers::SignalData<void()>(6, 4, QMC::AccessPublic, QMetaType::Void),
        // Signal 'inputMethodChanged'
        QtMocHelpers::SignalData<void()>(7, 4, QMC::AccessPublic, QMetaType::Void),
        // Signal 'runningChanged'
        QtMocHelpers::SignalData<void()>(8, 4, QMC::AccessPublic, QMetaType::Void),
        // Signal 'valuesChanged'
        QtMocHelpers::SignalData<void()>(9, 4, QMC::AccessPublic, QMetaType::Void),
        // Signal 'availableChanged'
        QtMocHelpers::SignalData<void()>(10, 4, QMC::AccessPublic, QMetaType::Void),
        // Signal 'errorChanged'
        QtMocHelpers::SignalData<void()>(11, 4, QMC::AccessPublic, QMetaType::Void),
    };
    QtMocHelpers::UintData qt_properties {
        // property 'bars'
        QtMocHelpers::PropertyData<int>(12, QMetaType::Int, QMC::DefaultPropertyFlags | QMC::Writable | QMC::StdCppSet, 0),
        // property 'framerate'
        QtMocHelpers::PropertyData<int>(13, QMetaType::Int, QMC::DefaultPropertyFlags | QMC::Writable | QMC::StdCppSet, 1),
        // property 'cavaPath'
        QtMocHelpers::PropertyData<QString>(14, QMetaType::QString, QMC::DefaultPropertyFlags | QMC::Writable | QMC::StdCppSet, 2),
        // property 'inputMethod'
        QtMocHelpers::PropertyData<QString>(15, QMetaType::QString, QMC::DefaultPropertyFlags | QMC::Writable | QMC::StdCppSet, 3),
        // property 'running'
        QtMocHelpers::PropertyData<bool>(16, QMetaType::Bool, QMC::DefaultPropertyFlags | QMC::Writable | QMC::StdCppSet, 4),
        // property 'values'
        QtMocHelpers::PropertyData<QVariantList>(17, 0x80000000 | 18, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 5),
        // property 'available'
        QtMocHelpers::PropertyData<bool>(19, QMetaType::Bool, QMC::DefaultPropertyFlags, 6),
        // property 'error'
        QtMocHelpers::PropertyData<QString>(20, QMetaType::QString, QMC::DefaultPropertyFlags, 7),
    };
    QtMocHelpers::UintData qt_enums {
    };
    QtMocHelpers::UintData qt_constructors {};
    QtMocHelpers::ClassInfos qt_classinfo({
            {    1,    2 },
    });
    return QtMocHelpers::metaObjectData<CavaSource, void>(QMC::MetaObjectFlag{}, qt_stringData,
            qt_methods, qt_properties, qt_enums, qt_constructors, qt_classinfo);
}
Q_CONSTINIT const QMetaObject CavaSource::staticMetaObject = { {
    QMetaObject::SuperData::link<QObject::staticMetaObject>(),
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN10CavaSourceE_t>.stringdata,
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN10CavaSourceE_t>.data,
    qt_static_metacall,
    nullptr,
    qt_staticMetaObjectRelocatingContent<qt_meta_tag_ZN10CavaSourceE_t>.metaTypes,
    nullptr
} };

void CavaSource::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    auto *_t = static_cast<CavaSource *>(_o);
    if (_c == QMetaObject::InvokeMetaMethod) {
        switch (_id) {
        case 0: _t->barsChanged(); break;
        case 1: _t->framerateChanged(); break;
        case 2: _t->cavaPathChanged(); break;
        case 3: _t->inputMethodChanged(); break;
        case 4: _t->runningChanged(); break;
        case 5: _t->valuesChanged(); break;
        case 6: _t->availableChanged(); break;
        case 7: _t->errorChanged(); break;
        default: ;
        }
    }
    if (_c == QMetaObject::IndexOfMethod) {
        if (QtMocHelpers::indexOfMethod<void (CavaSource::*)()>(_a, &CavaSource::barsChanged, 0))
            return;
        if (QtMocHelpers::indexOfMethod<void (CavaSource::*)()>(_a, &CavaSource::framerateChanged, 1))
            return;
        if (QtMocHelpers::indexOfMethod<void (CavaSource::*)()>(_a, &CavaSource::cavaPathChanged, 2))
            return;
        if (QtMocHelpers::indexOfMethod<void (CavaSource::*)()>(_a, &CavaSource::inputMethodChanged, 3))
            return;
        if (QtMocHelpers::indexOfMethod<void (CavaSource::*)()>(_a, &CavaSource::runningChanged, 4))
            return;
        if (QtMocHelpers::indexOfMethod<void (CavaSource::*)()>(_a, &CavaSource::valuesChanged, 5))
            return;
        if (QtMocHelpers::indexOfMethod<void (CavaSource::*)()>(_a, &CavaSource::availableChanged, 6))
            return;
        if (QtMocHelpers::indexOfMethod<void (CavaSource::*)()>(_a, &CavaSource::errorChanged, 7))
            return;
    }
    if (_c == QMetaObject::ReadProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 0: *reinterpret_cast<int*>(_v) = _t->bars(); break;
        case 1: *reinterpret_cast<int*>(_v) = _t->framerate(); break;
        case 2: *reinterpret_cast<QString*>(_v) = _t->cavaPath(); break;
        case 3: *reinterpret_cast<QString*>(_v) = _t->inputMethod(); break;
        case 4: *reinterpret_cast<bool*>(_v) = _t->running(); break;
        case 5: *reinterpret_cast<QVariantList*>(_v) = _t->values(); break;
        case 6: *reinterpret_cast<bool*>(_v) = _t->available(); break;
        case 7: *reinterpret_cast<QString*>(_v) = _t->error(); break;
        default: break;
        }
    }
    if (_c == QMetaObject::WriteProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 0: _t->setBars(*reinterpret_cast<int*>(_v)); break;
        case 1: _t->setFramerate(*reinterpret_cast<int*>(_v)); break;
        case 2: _t->setCavaPath(*reinterpret_cast<QString*>(_v)); break;
        case 3: _t->setInputMethod(*reinterpret_cast<QString*>(_v)); break;
        case 4: _t->setRunning(*reinterpret_cast<bool*>(_v)); break;
        default: break;
        }
    }
}

const QMetaObject *CavaSource::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->dynamicMetaObject() : &staticMetaObject;
}

void *CavaSource::qt_metacast(const char *_clname)
{
    if (!_clname) return nullptr;
    if (!strcmp(_clname, qt_staticMetaObjectStaticContent<qt_meta_tag_ZN10CavaSourceE_t>.strings))
        return static_cast<void*>(this);
    return QObject::qt_metacast(_clname);
}

int CavaSource::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 8)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 8;
    }
    if (_c == QMetaObject::RegisterMethodArgumentMetaType) {
        if (_id < 8)
            *reinterpret_cast<QMetaType *>(_a[0]) = QMetaType();
        _id -= 8;
    }
    if (_c == QMetaObject::ReadProperty || _c == QMetaObject::WriteProperty
            || _c == QMetaObject::ResetProperty || _c == QMetaObject::BindableProperty
            || _c == QMetaObject::RegisterPropertyMetaType) {
        qt_static_metacall(this, _c, _id, _a);
        _id -= 8;
    }
    return _id;
}

// SIGNAL 0
void CavaSource::barsChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 0, nullptr);
}

// SIGNAL 1
void CavaSource::framerateChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 1, nullptr);
}

// SIGNAL 2
void CavaSource::cavaPathChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 2, nullptr);
}

// SIGNAL 3
void CavaSource::inputMethodChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 3, nullptr);
}

// SIGNAL 4
void CavaSource::runningChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 4, nullptr);
}

// SIGNAL 5
void CavaSource::valuesChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 5, nullptr);
}

// SIGNAL 6
void CavaSource::availableChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 6, nullptr);
}

// SIGNAL 7
void CavaSource::errorChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 7, nullptr);
}
QT_WARNING_POP
