cmake_minimum_required(VERSION 3.20)
project(kaleidoscope_audio LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.4 REQUIRED COMPONENTS Core Gui Qml DBus)
qt_standard_project_setup()

# KRunner powers the search bar. It is optional at build time: without it the
# plugin still builds and the search bar reports that KRunner is missing.
find_package(KF6Runner CONFIG QUIET)

qt_add_qml_module(kaleidoscopeaudio
    URI org.kaleidoscope.audio
    PLUGIN_TARGET kaleidoscopeaudio
    VERSION 1.0
    OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/org/kaleidoscope/audio
    SOURCES
        cavasource.h cavasource.cpp
        batterysource.h batterysource.cpp
        wallpapersource.h wallpapersource.cpp
        commandrunner.h commandrunner.cpp
        schemesource.h schemesource.cpp
        foldersource.h foldersource.cpp
        mediasource.h mediasource.cpp
        inhibitsource.h inhibitsource.cpp
        runnersource.h runnersource.cpp
)
target_link_libraries(kaleidoscopeaudio PRIVATE Qt6::Core Qt6::Gui Qt6::Qml Qt6::DBus)

if(KF6Runner_FOUND)
    message(STATUS "KRunner found: search bar enabled (KF6Runner ${KF6Runner_VERSION})")
    target_link_libraries(kaleidoscopeaudio PRIVATE KF6::Runner)
    target_compile_definitions(kaleidoscopeaudio PRIVATE HAVE_KRUNNER)
else()
    message(WARNING "KF6Runner not found: the search bar will be disabled. Install the KRunner development package and rebuild.")
endif()
