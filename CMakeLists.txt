cmake_minimum_required(VERSION 3.16)

project(Calculator VERSION 0.1 LANGUAGES CXX)

include(CTest)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 Widgets)

if(BUILD_TESTING)
    find_package(Qt6 REQUIRED COMPONENTS Test)
endif()

qt_standard_project_setup(REQUIRES 6.10)

qt_add_executable(Calculator
    main.cpp
    CalculatorBackend.cpp
    CalculatorBackend.h
)

set_target_properties(Calculator PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
)

qt_add_qml_module(Calculator
    URI Calculator
    QML_FILES
        Main.qml
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(Calculator PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.Calculator
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(Calculator
    PRIVATE
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::Widgets
)

if(BUILD_TESTING)
    qt_add_executable(CalculatorBackendTests
        tests/CalculatorBackendTests.cpp
        CalculatorBackend.cpp
        CalculatorBackend.h
    )

    target_include_directories(CalculatorBackendTests PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}"
    )

    target_link_libraries(CalculatorBackendTests
        PRIVATE
            Qt6::Test
            Qt6::Widgets
    )

    add_test(NAME CalculatorBackendTests COMMAND CalculatorBackendTests)
endif()

install(TARGETS Calculator
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
