#pragma once

#include <QObject>
#include <QString>

class CalculatorBackend : public QObject
{
    Q_OBJECT

public:
    explicit CalculatorBackend(QObject *parent = nullptr);

    Q_INVOKABLE void copyToClipboard(const QString &text) const;
    Q_INVOKABLE QString evaluateExpression(const QString &expression) const;
};
