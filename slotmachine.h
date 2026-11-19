#ifndef SLOTMACHINE_H
#define SLOTMACHINE_H

#include <QObject>
#include <QDebug>
#include <QVariantList>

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
    int checkline(int line[3]);

    int credits;
    int betAmount;
    int lastWinnings;
    int screen[3][3];

    Wheel *wheels[3];
};


inline Machine::Machine(QObject* parent) : QObject(parent) {
    credits = 0;
    betAmount = 0;
    lastWinnings = 0;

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

        betAmount = 0;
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

inline void Machine::bet(int lines) {
    if ((lines < 1) || (lines > 5)) {
        qDebug() << "You may only bet between 1 and 5 lines. Please try again." ;
    }
    else if ((credits - lines) < 0) {
        qDebug() << "You have " << credits << " credits available. Try adding more money.";
    }
    else {
        betAmount = lines;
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
    int lineValues[3];
    int winnings = 0;

    if (betAmount >= 1) {
        for (int i = 0; i < 3; i++) {
            lineValues[i] = screen[1][i];
        }

        winnings += checkline(lineValues);
    }

    if (betAmount >= 2) {
        for (int i = 0; i < 3; i++) {
            lineValues[i] = screen[0][i];
        }

        winnings += checkline(lineValues);
    }

    if (betAmount >= 3) {
        for (int i = 0; i < 3; i++) {
            lineValues[i] = screen[2][i];
        }

        winnings += checkline(lineValues);
    }

    if (betAmount >= 4) {
        for (int i = 0; i < 3; i++) {
            lineValues[i] = screen[i][i];
        }

        winnings += checkline(lineValues);
    }

    if (betAmount >= 5) {
        for (int i = 2; i >= 0; i--) {
            lineValues[i] = screen[i][i];
        }

        winnings += checkline(lineValues);
    }

    lastWinnings = winnings;

    if (winnings > 0) {
        qDebug() << "You won " << winnings << " credits!";
        credits += winnings;
    } else {
        qDebug() << "Sorry, you didn't win anything.";
    }

    qDebug() << "You have " << credits << " credits left." << endl << endl;
}

inline int Machine::checkline(int line[3]) {

    if (line[0] == this->luckyseven && line[1] == this->luckyseven && line[2] == this->luckyseven) {return 777; }
    if (line[0] == this->heel && line[1] == this->heel && line[2] == this->heel) {return 1000; }
    if (line[0] == this->glassofwine && line[1] == this->glassofwine && line[2] == this->glassofwine) {return 500; }
    if (line[0] == this->diamond && line[1] == this->diamond && line[2] == this->diamond) {return 2000; }
    if (line[0] == this->goldbar && line[1] == this->goldbar && line[2] == this->goldbar) {return 1500; }
    if (line[0] == this->luxurycar && line[1] == this->luxurycar && line[2] == this->luxurycar) {return 2500; }
    if (line[0] == this->bucks && line[1] == this->bucks && line[2] == this->bucks) {return 300; }
    if (line[0] == this->vipcard && line[1] == this->vipcard && line[2] == this->vipcard) {return 4000; }
    if (line[0] == this->lion && line[1] == this->lion && line[2] == this->lion) {return 10000; }

    return 0;
}

#endif // SLOTMACHINE_H
