#include "CalculatorBackend.h"

#include <QApplication>
#include <QChar>
#include <QClipboard>
#include <QString>
#include <QStringView>

#include <cmath>

namespace {
constexpr double epsilon = 1e-12;

double pi()
{
    return std::acos(-1.0);
}

bool nearlyInteger(double value)
{
    return std::abs(value - std::round(value)) < epsilon;
}

class ExpressionParser
{
public:
    explicit ExpressionParser(QStringView expression)
        : m_expression(expression)
    {
    }

    bool parse(double &result)
    {
        skipWhitespace();
        if (!parseExpression(result))
            return false;

        skipWhitespace();
        return m_position == m_expression.size() && std::isfinite(result);
    }

private:
    bool parseExpression(double &result)
    {
        if (!parseTerm(result))
            return false;

        while (true) {
            skipWhitespace();
            const QChar op = currentOperator();
            if (op != u'+' && op != u'-')
                return true;

            ++m_position;
            double right = 0.0;
            if (!parseTerm(right))
                return false;

            if (op == u'+')
                result += right;
            else
                result -= right;
        }
    }

    bool parseTerm(double &result)
    {
        if (!parsePower(result))
            return false;

        while (true) {
            skipWhitespace();
            const QChar op = currentOperator();
            if (op != u'*' && op != u'/')
                return true;

            ++m_position;
            double right = 0.0;
            if (!parsePower(right))
                return false;

            if (op == u'*') {
                result *= right;
            } else {
                if (std::abs(right) < epsilon)
                    return false;
                result /= right;
            }
        }
    }

    bool parsePower(double &result)
    {
        if (!parseUnary(result))
            return false;

        skipWhitespace();
        if (currentOperator() != u'^')
            return true;

        ++m_position;
        double exponent = 0.0;
        if (!parsePower(exponent))
            return false;

        result = std::pow(result, exponent);
        return std::isfinite(result);
    }

    bool parseUnary(double &result)
    {
        skipWhitespace();

        const QChar op = currentOperator();
        if (op == u'+' || op == u'-') {
            ++m_position;
            if (!parseUnary(result))
                return false;
            if (op == u'-')
                result = -result;
            return true;
        }

        return parsePostfix(result);
    }

    bool parsePostfix(double &result)
    {
        if (!parsePrimary(result))
            return false;

        while (true) {
            skipWhitespace();
            const QChar op = currentOperator();
            if (op == u'!') {
                if (!applyFactorial(result))
                    return false;
                ++m_position;
            } else if (op == u'%') {
                result /= 100.0;
                ++m_position;
            } else {
                return true;
            }
        }
    }

    bool parsePrimary(double &result)
    {
        skipWhitespace();

        if (currentOperator() == u'(') {
            ++m_position;
            if (!parseExpression(result))
                return false;

            skipWhitespace();
            if (currentOperator() != u')')
                return false;
            ++m_position;
            return true;
        }

        if (currentCharacter().isLetter() || currentCharacter() == u'π')
            return parseIdentifierOrFunction(result);

        return parseNumber(result);
    }

    bool parseNumber(double &result)
    {
        skipWhitespace();

        const qsizetype start = m_position;
        bool hasDigit = false;
        bool hasDecimal = false;

        while (m_position < m_expression.size()) {
            const QChar character = m_expression.at(m_position);
            if (character.isDigit()) {
                hasDigit = true;
                ++m_position;
            } else if (character == u'.') {
                if (hasDecimal)
                    return false;
                hasDecimal = true;
                ++m_position;
            } else {
                break;
            }
        }

        if (!hasDigit)
            return false;

        bool ok = false;
        result = m_expression.sliced(start, m_position - start).toString().toDouble(&ok);
        return ok && std::isfinite(result);
    }

    bool parseIdentifierOrFunction(double &result)
    {
        const QString identifier = parseIdentifier().toLower();
        if (identifier.isEmpty())
            return false;

        if (identifier == QStringLiteral("pi") || identifier == QStringLiteral("π")) {
            result = pi();
            return true;
        }
        if (identifier == QStringLiteral("e")) {
            result = std::exp(1.0);
            return true;
        }

        skipWhitespace();
        if (currentOperator() != u'(')
            return false;

        ++m_position;
        double argument = 0.0;
        if (!parseExpression(argument))
            return false;

        skipWhitespace();
        if (currentOperator() != u')')
            return false;
        ++m_position;

        return applyFunction(identifier, argument, result);
    }

    QString parseIdentifier()
    {
        const qsizetype start = m_position;
        while (m_position < m_expression.size()) {
            const QChar character = m_expression.at(m_position);
            if (!character.isLetter() && character != u'π')
                break;
            ++m_position;
        }
        return m_expression.sliced(start, m_position - start).toString();
    }

    bool applyFunction(const QString &name, double argument, double &result) const
    {
        if (name == QStringLiteral("sin"))
            result = std::sin(argument);
        else if (name == QStringLiteral("cos"))
            result = std::cos(argument);
        else if (name == QStringLiteral("tan"))
            result = std::tan(argument);
        else if (name == QStringLiteral("asin"))
            result = std::asin(argument);
        else if (name == QStringLiteral("acos"))
            result = std::acos(argument);
        else if (name == QStringLiteral("atan"))
            result = std::atan(argument);
        else if (name == QStringLiteral("sqrt"))
            result = std::sqrt(argument);
        else if (name == QStringLiteral("ln"))
            result = std::log(argument);
        else if (name == QStringLiteral("log"))
            result = std::log10(argument);
        else if (name == QStringLiteral("exp"))
            result = std::exp(argument);
        else if (name == QStringLiteral("abs"))
            result = std::abs(argument);
        else
            return false;

        return std::isfinite(result);
    }

    bool applyFactorial(double &value) const
    {
        if (value < 0.0 || !nearlyInteger(value) || value > 170.0)
            return false;

        double result = 1.0;
        const int limit = static_cast<int>(std::round(value));
        for (int i = 2; i <= limit; ++i)
            result *= i;

        value = result;
        return std::isfinite(value);
    }

    QChar currentCharacter() const
    {
        if (m_position >= m_expression.size())
            return {};
        return m_expression.at(m_position);
    }

    QChar currentOperator() const
    {
        const QChar character = currentCharacter();
        if (character == u'×')
            return u'*';
        if (character == u'÷')
            return u'/';
        if (character == u'−')
            return u'-';
        return character;
    }

    void skipWhitespace()
    {
        while (m_position < m_expression.size() && m_expression.at(m_position).isSpace())
            ++m_position;
    }

    QStringView m_expression;
    qsizetype m_position = 0;
};

QString formatResult(double value)
{
    if (!std::isfinite(value))
        return QStringLiteral("Error");

    if (nearlyInteger(value))
        return QString::number(static_cast<qint64>(std::round(value)));

    return QString::number(value, 'g', 12);
}
} // namespace

CalculatorBackend::CalculatorBackend(QObject *parent)
    : QObject(parent)
{
}

void CalculatorBackend::copyToClipboard(const QString &text) const
{
    QApplication::clipboard()->setText(text);
}

QString CalculatorBackend::evaluateExpression(const QString &expression) const
{
    double result = 0.0;
    ExpressionParser parser{QStringView(expression)};
    if (!parser.parse(result))
        return QStringLiteral("Error");

    return formatResult(result);
}
