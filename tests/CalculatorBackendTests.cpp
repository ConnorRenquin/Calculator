#include "CalculatorBackend.h"

#include <QTest>

class CalculatorBackendTests : public QObject
{
    Q_OBJECT

private slots:
    void evaluatesAccurately_data();
    void evaluatesAccurately();
    void respectsOperationOrder_data();
    void respectsOperationOrder();
    void rejectsInvalidExpressions_data();
    void rejectsInvalidExpressions();
};

void CalculatorBackendTests::evaluatesAccurately_data()
{
    QTest::addColumn<QString>("expression");
    QTest::addColumn<QString>("expected");

    QTest::newRow("addition") << "0.1 + 0.2" << "0.3";
    QTest::newRow("decimal multiplication") << "1.25 * 0.8" << "1";
    QTest::newRow("fraction") << "1 / 8" << "0.125";
    QTest::newRow("square root") << "sqrt(2)^2" << "2";
    QTest::newRow("trigonometry") << "sin(pi / 2)" << "1";
    QTest::newRow("factorial") << "6!" << "720";
    QTest::newRow("percentage") << "25% * 80" << "20";
    const QString displayExpression = QStringLiteral("12 ") + QChar(0x00d7)
        + QStringLiteral(" 3 ") + QChar(0x00f7) + QStringLiteral(" 2");
    QTest::newRow("display operators") << displayExpression << "18";
}

void CalculatorBackendTests::evaluatesAccurately()
{
    QFETCH(QString, expression);
    QFETCH(QString, expected);

    const CalculatorBackend calculator;
    QCOMPARE(calculator.evaluateExpression(expression), expected);
}

void CalculatorBackendTests::respectsOperationOrder_data()
{
    QTest::addColumn<QString>("expression");
    QTest::addColumn<QString>("expected");

    QTest::newRow("multiplication before addition") << "2 + 3 * 4" << "14";
    QTest::newRow("division before subtraction") << "20 - 8 / 2" << "16";
    QTest::newRow("parentheses override precedence") << "(2 + 3) * 4" << "20";
    QTest::newRow("nested parentheses") << "2 * (3 + (4 * 5))" << "46";
    QTest::newRow("same precedence is left associative") << "20 / 5 * 2" << "8";
    QTest::newRow("subtraction is left associative") << "10 - 3 - 2" << "5";
    QTest::newRow("powers are right associative") << "2^3^2" << "512";
    QTest::newRow("power before unary negation") << "-2^2" << "-4";
    QTest::newRow("parenthesized negative base") << "(-2)^2" << "4";
    QTest::newRow("negative exponent") << "2^-2" << "0.25";
    QTest::newRow("factorial before power") << "3!^2" << "36";
}

void CalculatorBackendTests::respectsOperationOrder()
{
    QFETCH(QString, expression);
    QFETCH(QString, expected);

    const CalculatorBackend calculator;
    QCOMPARE(calculator.evaluateExpression(expression), expected);
}

void CalculatorBackendTests::rejectsInvalidExpressions_data()
{
    QTest::addColumn<QString>("expression");

    QTest::newRow("empty") << "";
    QTest::newRow("division by zero") << "1 / 0";
    QTest::newRow("missing operand") << "2 +";
    QTest::newRow("unbalanced parentheses") << "(2 + 3";
    QTest::newRow("unknown function") << "unknown(2)";
    QTest::newRow("negative factorial") << "(-1)!";
    QTest::newRow("fractional factorial") << "2.5!";
}

void CalculatorBackendTests::rejectsInvalidExpressions()
{
    QFETCH(QString, expression);

    const CalculatorBackend calculator;
    QCOMPARE(calculator.evaluateExpression(expression), QStringLiteral("Error"));
}

QTEST_APPLESS_MAIN(CalculatorBackendTests)

#include "CalculatorBackendTests.moc"
