#include <QApplication>
#include <QCommandLineParser>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QStyleFactory>

#include "CalculatorBackend.h"

namespace {
QString findStyleKey(const QStringList &keys, QStringView wanted)
{
    for (const QString &key : keys) {
        if (key.compare(wanted, Qt::CaseInsensitive) == 0)
            return key;
    }
    return {};
}

QString requestedControlsStyle(const QCommandLineParser &parser)
{
    const QString commandLineStyle = parser.value("style").trimmed();
    if (!commandLineStyle.isEmpty())
        return commandLineStyle;

    const QString appStyle = qEnvironmentVariable("CALCULATOR_QT_STYLE").trimmed();
    if (!appStyle.isEmpty())
        return appStyle;

    if (!qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE"))
        return {};

    return QStringLiteral("org.kde.desktop");
}
} // namespace

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    QApplication::setApplicationName("Calculator");
    QApplication::setApplicationDisplayName("Calculator");
    QApplication::setOrganizationName("Calculator");

    if (qEnvironmentVariableIsEmpty("QT_STYLE_OVERRIDE")) {
        const QString kvantumStyle = findStyleKey(QStyleFactory::keys(), u"kvantum");
        if (!kvantumStyle.isEmpty())
            QApplication::setStyle(kvantumStyle);
    }

    QCommandLineParser parser;
    parser.setApplicationDescription("Qt/QML calculator");
    parser.addHelpOption();
    parser.addOption({"style",
                      "Qt Quick Controls style to load. Defaults to org.kde.desktop for KDE/Kvantum integration. Examples: Basic, Fusion, Imagine, Material, Universal, org.kde.desktop.",
                      "name"});
    parser.process(app);

    const QString controlsStyle = requestedControlsStyle(parser);
    if (!controlsStyle.isEmpty())
        QQuickStyle::setStyle(controlsStyle);

    QQuickStyle::setFallbackStyle("Fusion");

    QQmlApplicationEngine engine;
    CalculatorBackend backend;
    engine.rootContext()->setContextProperty("Backend", &backend);

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, []() { QCoreApplication::exit(-1); },
                     Qt::QueuedConnection);
    engine.loadFromModule("Calculator", "Main");

    return QCoreApplication::exec();
}
