#ifndef SLOTMACHINE_H
#define SLOTMACHINE_H

#include <QObject>
#include <QDebug>
#include <QVariantList>
#include <QVariantMap>

#include <QStandardPaths>
#include <QDir>
#include <QFile>
#include <QSaveFile>
#include <QDataStream>
#include <QDateTime>

#include "wheel.h"

class Machine: public QObject
{
    Q_OBJECT

public:
    enum Image {
        heel = 1,
        bucks,
        glassofwine,
        diamond,
        goldbar,
        luxurycar,
        luckyseven,
        vipcard,
        lion
    };

    explicit Machine(QObject* parent = nullptr);
    ~Machine();

    Q_INVOKABLE void spin();
    Q_INVOKABLE void bet(int);
    Q_INVOKABLE void insertcoin();
    Q_INVOKABLE void insertbill(double);
    void printscreen();

    Q_INVOKABLE int getCredits() {return credits; }
    Q_INVOKABLE int getLastWinnings() {return lastWinnings; }
    Q_INVOKABLE QVariantMap getStatistics();

    Q_INVOKABLE QVariantList getScreen() {
        QVariantList columns;
        for (int col = 0; col < 3; col++){
            QVariantList column;
            for (int row = 0; row < 3; row++){
                column << screen[row][col];
            }
            columns << QVariant(column);
        }
        return columns;
    }

private:
    void loadscreen(int, QVector<int>);
    void checkwinnings();
    int checkline(const int line[3]);
    void resetStats();

    int credits;
    int betAmount;
    int lastWinnings;
    int screen[3][3];

    int totalSpins;
    int winningSpins;
    int losingSpins;
    int currentWinStreak;
    int bestWinStreak;
    int currentLossStreak;
    int worstLossStreak;
    int refillCount;
    qint64 totalBet;
    qint64 totalWon;
    qint64 biggestBet;
    qint64 biggestWin;
    qint64 freeCreditsGranted;

    QString balanceFilePath() const;
    void loadBalance();
    void saveBalance();

    static const int PAIR_PAYOUT = 2;
    static const int LINE_COUNT = 5;
    static const quint32 SAVE_MAGIC = 0x4C55444F;
    static const quint32 SAVE_VERSION = 2;
    static const int START_CREDITS = 1000;

    Wheel *wheels[3];
};


inline Machine::Machine(QObject* parent) : QObject(parent) {
    credits = 0;
    betAmount = 0;
    lastWinnings = 0;
    resetStats();
    loadBalance();

    // Seed the shared RNG once. Previously every Wheel constructor
    // reseeded it with the same millisecond value.
    qsrand(static_cast<uint>(QDateTime::currentMSecsSinceEpoch()));

    wheels[0] = new Wheel();
    wheels[1] = new Wheel();
    wheels[2] = new Wheel();

    for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
            screen[i][j] = 0;
        }
    }
}


inline Machine::~Machine() {
    saveBalance();
    delete(wheels[0]);
    delete(wheels[1]);
    delete(wheels[2]);
}

inline void Machine::spin() {
    if (betAmount > 0) {
        wheels[0]->spin();
        wheels[1]->spin();
        wheels[2]->spin();

        QVector<int> column1 = wheels[0]->read();
        QVector<int> column2 = wheels[1]->read();
        QVector<int> column3 = wheels[2]->read();

        loadscreen(0, column1);
        loadscreen(1, column2);
        loadscreen(2, column3);

        printscreen();
        checkwinnings();

        ++totalSpins;
        totalBet += betAmount;
        totalWon += lastWinnings;

        if (betAmount > biggestBet)
            biggestBet = betAmount;
        if (lastWinnings > biggestWin)
            biggestWin = lastWinnings;

        if (lastWinnings > 0) {
            ++winningSpins;
            ++currentWinStreak;
            currentLossStreak = 0;

            if (currentWinStreak > bestWinStreak)
                bestWinStreak = currentWinStreak;
        } else {
            ++losingSpins;
            ++currentLossStreak;
            currentWinStreak = 0;

            if (currentLossStreak > worstLossStreak)
                worstLossStreak = currentLossStreak;
        }

        betAmount = 0;

        if (credits <= 0) {
            credits = START_CREDITS;
            ++refillCount;
            freeCreditsGranted += START_CREDITS;
            qDebug() << "Balance is empty, adding" << START_CREDITS << "credits.";
        }

        saveBalance();
    }
    else { qDebug() << "Please make a bet before spinning."; }
}


inline void Machine::loadscreen(int col, QVector<int> wheelcolumn) {
        for (int i = 0; i < 3; i++) {
            screen[i][col] = wheelcolumn[i];
    }
}


inline void Machine::printscreen(){
    for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
            qDebug() << screen[i][j] << " ";
        }
        qDebug() << endl;
    }
}

inline void Machine::bet(int amount) {
    if (amount < 1) {
        qDebug() << "You may only bet 1 credit or more. Please try again.";
    }
    else if (amount > credits) {
        qDebug() << "You have " << credits << " credits available. Try adding more money.";
    }
    else {
        betAmount = amount;
        credits -= betAmount;
    }
}

inline void Machine::insertcoin() {
    credits++;

    qDebug() << "You now have " << credits << " credits.";
}

inline void Machine::insertbill(double billAmount) {
    if ((billAmount >= 1.00) && (billAmount <= 20.00)) {
        int newcredits = (int)(billAmount / .25);
        credits += newcredits;

        qDebug() << "You know have " << credits << " credits.";
    }
}


inline void Machine::checkwinnings() {
    if (betAmount <= 0) {
        lastWinnings = 0;
        return;
    }

    int units = 0;

    // Пять линий: три ряда и две диагонали.
    for (int row = 0; row < 3; ++row) {
        int lineValues[3];
        for (int col = 0; col < 3; ++col)
            lineValues[col] = screen[row][col];
        units += checkline(lineValues);
    }

    int mainDiagonal[3] = { screen[0][0], screen[1][1], screen[2][2] };
    units += checkline(mainDiagonal);

    int antiDiagonal[3] = { screen[2][0], screen[1][1], screen[0][2] };
    units += checkline(antiDiagonal);

    // Ставка делится между пятью линиями, поэтому выплата
    // за линию считается в единицах betAmount / 5.
    const int winnings = units * betAmount / LINE_COUNT;

    lastWinnings = winnings;

    if (winnings > 0) {
        qDebug() << "You won " << winnings << " credits!";
        credits += winnings;
    } else {
        qDebug() << "Sorry, you didn't win anything.";
    }

    qDebug() << "You have " << credits << " credits left." << endl << endl;
}

inline int Machine::checkline(const int line[3]) {
    // Любые два одинаковых символа дают 2/5 ставки.
    // Три одинаковых оплачиваются по таблице ниже.
    // Точный RTP: (216 * PAIR_PAYOUT + 252) / 729 = 93.83%.
    if (line[0] == line[1] && line[1] == line[2]) {
        switch (line[0]) {
        case glassofwine: return 5;
        case luckyseven: return 7;
        case heel: return 10;
        case goldbar: return 15;
        case diamond: return 20;
        case luxurycar: return 25;
        case bucks: return 30;
        case vipcard: return 40;
        case lion: return 100;
        default: return 0;
        }
    }

    if (line[0] == line[1] || line[1] == line[2] || line[0] == line[2])
        return PAIR_PAYOUT;

    return 0;
}

inline QVariantMap Machine::getStatistics() {
    QVariantMap stats;

    stats.insert(QStringLiteral("balance"), credits);
    stats.insert(QStringLiteral("spins"), totalSpins);
    stats.insert(QStringLiteral("wins"), winningSpins);
    stats.insert(QStringLiteral("losses"), losingSpins);
    stats.insert(QStringLiteral("totalBet"), totalBet);
    stats.insert(QStringLiteral("totalWon"), totalWon);
    stats.insert(QStringLiteral("biggestBet"), biggestBet);
    stats.insert(QStringLiteral("biggestWin"), biggestWin);
    stats.insert(QStringLiteral("currentWinStreak"), currentWinStreak);
    stats.insert(QStringLiteral("bestWinStreak"), bestWinStreak);
    stats.insert(QStringLiteral("currentLossStreak"), currentLossStreak);
    stats.insert(QStringLiteral("worstLossStreak"), worstLossStreak);
    stats.insert(QStringLiteral("refills"), refillCount);
    stats.insert(QStringLiteral("freeCredits"), freeCreditsGranted);

    return stats;
}

inline void Machine::resetStats() {
    totalSpins = 0;
    winningSpins = 0;
    losingSpins = 0;
    currentWinStreak = 0;
    bestWinStreak = 0;
    currentLossStreak = 0;
    worstLossStreak = 0;
    refillCount = 0;
    totalBet = 0;
    totalWon = 0;
    biggestBet = 0;
    biggestWin = 0;
    freeCreditsGranted = 0;
}

inline QString Machine::balanceFilePath() const {
    const QString dir = QStandardPaths::writableLocation(
        QStandardPaths::AppDataLocation);

    if (dir.isEmpty())
        return QString();

    QDir().mkpath(dir);
    return dir + QStringLiteral("/balance.bin");
}

inline void Machine::loadBalance() {
    const QString path = balanceFilePath();

    if (path.isEmpty()) {
        credits = START_CREDITS;
        resetStats();
        return;
    }

    QFile file(path);
    if (!file.open(QIODevice::ReadOnly)) {
        credits = START_CREDITS;
        resetStats();
        saveBalance();
        return;
    }

    QDataStream in(&file);
    quint32 magic = 0;
    quint32 version = 0;
    in >> magic >> version;

    if (in.status() != QDataStream::Ok || magic != SAVE_MAGIC) {
        credits = START_CREDITS;
        resetStats();
        saveBalance();
        return;
    }

    // Старый формат: хранил только баланс. Кредиты сохраняем,
    // статистику начинаем с нуля и сразу пишем новый формат.
    if (version == 1) {
        qint32 savedCredits = 0;
        in >> savedCredits;

        if (in.status() != QDataStream::Ok || savedCredits <= 0)
            credits = START_CREDITS;
        else
            credits = savedCredits;

        resetStats();
        saveBalance();
        return;
    }

    if (version != SAVE_VERSION) {
        credits = START_CREDITS;
        resetStats();
        saveBalance();
        return;
    }

    qint32 savedCredits = 0;
    qint32 savedTotalSpins = 0;
    qint32 savedWinningSpins = 0;
    qint32 savedLosingSpins = 0;
    qint32 savedCurrentWinStreak = 0;
    qint32 savedBestWinStreak = 0;
    qint32 savedCurrentLossStreak = 0;
    qint32 savedWorstLossStreak = 0;
    qint32 savedRefillCount = 0;
    qint64 savedTotalBet = 0;
    qint64 savedTotalWon = 0;
    qint64 savedBiggestBet = 0;
    qint64 savedBiggestWin = 0;
    qint64 savedFreeCreditsGranted = 0;

    in >> savedCredits
       >> savedTotalSpins
       >> savedWinningSpins
       >> savedLosingSpins
       >> savedCurrentWinStreak
       >> savedBestWinStreak
       >> savedCurrentLossStreak
       >> savedWorstLossStreak
       >> savedRefillCount
       >> savedTotalBet
       >> savedTotalWon
       >> savedBiggestBet
       >> savedBiggestWin
       >> savedFreeCreditsGranted;

    if (in.status() != QDataStream::Ok
        || savedCredits <= 0
        || savedTotalSpins < 0
        || savedWinningSpins < 0
        || savedLosingSpins < 0
        || savedCurrentWinStreak < 0
        || savedBestWinStreak < 0
        || savedCurrentLossStreak < 0
        || savedWorstLossStreak < 0
        || savedRefillCount < 0
        || savedTotalBet < 0
        || savedTotalWon < 0
        || savedBiggestBet < 0
        || savedBiggestWin < 0
        || savedFreeCreditsGranted < 0) {
        credits = START_CREDITS;
        resetStats();
        saveBalance();
        return;
    }

    credits = savedCredits;
    totalSpins = savedTotalSpins;
    winningSpins = savedWinningSpins;
    losingSpins = savedLosingSpins;
    currentWinStreak = savedCurrentWinStreak;
    bestWinStreak = savedBestWinStreak;
    currentLossStreak = savedCurrentLossStreak;
    worstLossStreak = savedWorstLossStreak;
    refillCount = savedRefillCount;
    totalBet = savedTotalBet;
    totalWon = savedTotalWon;
    biggestBet = savedBiggestBet;
    biggestWin = savedBiggestWin;
    freeCreditsGranted = savedFreeCreditsGranted;
}

inline void Machine::saveBalance() {
    const QString path = balanceFilePath();

    if (path.isEmpty())
        return;

    QSaveFile file(path);
    if (!file.open(QIODevice::WriteOnly)) {
        qDebug() << "Cannot open save file" << path;
        return;
    }

    QDataStream out(&file);
    out << SAVE_MAGIC << SAVE_VERSION
        << static_cast<qint32>(credits)
        << static_cast<qint32>(totalSpins)
        << static_cast<qint32>(winningSpins)
        << static_cast<qint32>(losingSpins)
        << static_cast<qint32>(currentWinStreak)
        << static_cast<qint32>(bestWinStreak)
        << static_cast<qint32>(currentLossStreak)
        << static_cast<qint32>(worstLossStreak)
        << static_cast<qint32>(refillCount)
        << static_cast<qint64>(totalBet)
        << static_cast<qint64>(totalWon)
        << static_cast<qint64>(biggestBet)
        << static_cast<qint64>(biggestWin)
        << static_cast<qint64>(freeCreditsGranted);

    if (!file.commit())
        qDebug() << "Cannot save balance to" << path;
}

#endif // SLOTMACHINE_H
