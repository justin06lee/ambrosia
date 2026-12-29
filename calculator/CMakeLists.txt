cmake_minimum_required(VERSION 3.25)
project(ambrosia-calculator VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo)
endif()

# DBus: the wait for the menu bar at login (kit/menubar.h). Network: the
# currencies' rates for View > Convert (src/app.cpp).
# AMBROSIA_MAC_DEPS: Linux keeps all KF6/CUPS/Pdf deps strictly REQUIRED; macOS uses SDK libcups and optional Qt6Pdf/KF6.
if(APPLE)
    find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Network)
    find_package(Qt6 QUIET COMPONENTS Pdf)
    find_package(KF6WindowSystem QUIET)
    find_library(CUPS_LIBRARY cups REQUIRED)
    add_library(PkgConfig::CUPS INTERFACE IMPORTED)
    set_target_properties(PkgConfig::CUPS PROPERTIES INTERFACE_LINK_LIBRARIES "${CUPS_LIBRARY}")
else()
    find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Network Pdf)
    find_package(KF6WindowSystem REQUIRED)
    find_package(PkgConfig REQUIRED)
    include("${CMAKE_CURRENT_SOURCE_DIR}/../kit/cups.cmake")
endif()
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(ambrosia-calculator
    src/main.cpp
    src/shadow.cpp src/shadow.h
)
target_compile_definitions(ambrosia-calculator PRIVATE CALCULATOR_VERSION="${PROJECT_VERSION}")
# The About panel every app of ours shows, from one source (../kit).
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PrefRadio.qml PROPERTIES QT_RESOURCE_ALIAS PrefRadio.qml)
set_source_files_properties(../kit/PrintPanel.qml PROPERTIES QT_RESOURCE_ALIAS PrintPanel.qml)
set_source_files_properties(../kit/Printing.qml PROPERTIES QT_RESOURCE_ALIAS Printing.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/undo.mjs PROPERTIES QT_RESOURCE_ALIAS qml/undo.mjs)
qt_add_qml_module(ambrosia-calculator
    URI Calculator
    VERSION 1.0
    SOURCES
        src/app.h src/app.cpp
        ../kit/printing.h ../kit/printing.cpp
    QML_FILES
        ../kit/AboutWindow.qml
        ../kit/About.qml
        ../kit/PrefRadio.qml
        ../kit/PrintPanel.qml
        ../kit/Printing.qml
        ../kit/undo.mjs
        qml/CalculatorWindow.qml
        qml/Key.qml
        qml/MenuBar.qml
        qml/calc.mjs
        qml/prog.mjs
        qml/ProgrammerPanel.qml
        qml/mathnotes.mjs
        qml/MathNotesPanel.qml
        qml/history.mjs
        qml/HistorySidebar.qml
        qml/RoundButton.qml
        qml/units.mjs
        qml/rpn.mjs
        qml/ConvertDisplay.qml
        qml/UnitPicker.qml
        qml/GraphLineStylePane.qml
        qml/GraphSurfaceDisplayPane.qml
        qml/GraphCurveDisplayPane.qml
        qml/GraphGradientDisplayPane.qml
        qml/GraphParameterTablePane.qml
        qml/GraphArrowPane.qml
        qml/GraphIncrementorPane.qml
        qml/GraphActionProgressSheet.qml
        qml/GraphCoordinates3DPane.qml
        qml/GraphCoordinates2DPane.qml
        qml/GraphInterpolatorBar.qml
        qml/GraphInterpolatorParamsPane.qml
        qml/GraphIntegratorOptionsPane.qml
        qml/GraphIntegratorModeBar.qml
        qml/GraphRootDisplayPane.qml
        qml/GraphViewAnglesPanel.qml
        qml/GraphNavigationPrefsPane.qml
        qml/GraphExportPrefsPane.qml
        qml/GraphGeneralPrefsPane.qml
        qml/GraphEquationsPrefsPane.qml
        qml/GraphNumbersPrefsPane.qml
        qml/GraphAdvancedPrefsPane.qml
        qml/GraphDefinitionTemplateSheet.qml
        qml/GraphInspectorBoundingBoxPane.qml
        qml/GraphInspectorAxisLabelPane.qml
        qml/GraphInspectorVectorFieldPane.qml
        qml/GraphInspectorTicksPane.qml
        qml/GraphInspectorShadowPane.qml
        qml/GraphInspectorNumberingPane.qml
        qml/GraphInspectorContoursPane.qml
        qml/GraphInspectorTubePane.qml
        qml/GraphInspectorMarks2DPane.qml
        qml/GraphInspectorCurveResolutionPane.qml
        qml/GraphInspectorAxisTicksTogglePane.qml
        qml/GraphInspectorSurfaceResolutionPane.qml
        qml/GraphInspectorMarks3DPane.qml
        qml/GraphInspectorColorRangePane.qml
        qml/GraphInspectorOdeIntegratorPane.qml
        qml/GraphInspectorValueBoundsPane.qml
        qml/GraphInspectorUnitVectorPane.qml
        qml/GraphInspectorVectorMarkPane.qml
        qml/GraphInspectorShadowProjectionsPane.qml
        qml/GraphInspectorSurfaceOrientationPane.qml
        qml/GraphNumberFormatSheet.qml
        qml/GraphDefinitionInfoSheet.qml
        qml/GraphColorListSheet.qml
        qml/GraphConditionCountSheet.qml
        qml/GraphIntersectionDisplayPane.qml
        qml/GraphEquationPaletteSheet.qml
        qml/GraphEvaluatorInput3DPane.qml
        qml/GraphEvaluatorOutputPane.qml
        qml/GraphEvaluatorVectorDisplayPane.qml
        qml/GraphIntersectionInitialValuesPane.qml
        qml/GraphEvaluatorTangentPlanePane.qml
        qml/GraphEvaluatorInput2DPane.qml
        qml/GraphIntersectionOkBar.qml
        qml/GraphFrameLimitRangePane.qml
        qml/GraphFrameLimitNoEditorPane.qml
)

target_include_directories(ambrosia-calculator PRIVATE src ../kit)

target_link_libraries(ambrosia-calculator PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus Qt6::Network PkgConfig::CUPS
)
if(TARGET Qt6::Pdf)
    target_link_libraries(ambrosia-calculator PRIVATE Qt6::Pdf)
endif()
if(TARGET KF6::WindowSystem)
    target_link_libraries(ambrosia-calculator PRIVATE KF6::WindowSystem)
endif()
# A window's place is kept by a private part of Qt (../kit/placing.h):
# without its headers the app builds the same and windows open anywhere.
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-calculator PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-calculator RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.calculator.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
