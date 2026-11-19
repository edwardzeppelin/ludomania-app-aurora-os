#ifndef WHEEL_H
#define WHEEL_H

//#include <QObject>
#include <QTime>
#include <QtGlobal>
#include <QVector>

class Wheel { //: public QObject {
    //Q_OBJECT
public:
    Wheel();
    void spin();
    QVector<int> read();
private:
    int wheelslots[9];
    int internalPtr;
};

inline Wheel::Wheel() {
    qsrand(QTime::currentTime().msec());
    //QTime currTime = QTime::currentTime();
    //srand((int)time(currTime));

    internalPtr = (qrand() % 9);

    for (int i = 0; i < 9; i++) {
        wheelslots[i] = i + 1;
    }
}

inline void Wheel::spin() {
    int spins = (qrand() % 50) + 10;
    for (int i = 0; i < spins; i++) {
        internalPtr++;
        if (internalPtr > 8) { internalPtr = 0; }
    }
}

inline QVector<int> Wheel::read() {
    int prev = internalPtr - 1;
    int next = internalPtr + 1;

    if (prev < 0) { prev = 8; }
    if (next > 8) { next = 0; }

    QVector<int> values(3);
    //int* values = new int[3];

    values[0] = wheelslots[prev];
    values[1] = wheelslots[internalPtr];
    values[2] = wheelslots[next];

    return values;
}

#endif // WHEEL_H
