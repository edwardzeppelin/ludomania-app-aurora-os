#include <QtQuick>
#include <QQmlContext>
#include <auroraapp.h>

#include "slotmachine.h"

int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> application(Aurora::Application::application(argc, argv));
    application->setOrganizationName(QStringLiteral("ru.ludomania.app"));
    application->setApplicationName(QStringLiteral("LudomaniaApp"));

    Machine machine;

    QScopedPointer<QQuickView> view(Aurora::Application::createView());

    view->rootContext()->setContextProperty(QStringLiteral("slotMachine"), &machine);

    view->setSource(Aurora::Application::pathTo(QStringLiteral("qml/LudomaniaApp.qml")));
    view->show();

    return application->exec();
}
