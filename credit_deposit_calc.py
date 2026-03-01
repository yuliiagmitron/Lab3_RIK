import sys
import os
from datetime import datetime
from pathlib import Path

from PyQt5.QtCore import QObject, pyqtProperty, pyqtSlot, pyqtSignal, QUrl
from PyQt5.QtGui import QGuiApplication
from PyQt5.QtQml import QQmlApplicationEngine


# ==================== Розрахунки ====================

def calc_credit(amount, annual_rate, months):
    monthly_rate = annual_rate / 100 / 12
    if monthly_rate == 0:
        monthly_payment = amount / months
    else:
        monthly_payment = amount * (monthly_rate * (1 + monthly_rate) ** months) / \
                          ((1 + monthly_rate) ** months - 1)
    total = monthly_payment * months
    overpayment = total - amount
    return monthly_payment, total, overpayment


def calc_deposit(amount, annual_rate, months):
    monthly_rate = annual_rate / 100 / 12
    total_amount = amount + amount * monthly_rate * months
    interest = total_amount - amount
    return interest, total_amount


# ==================== Бекенд для QML ====================

class Backend(QObject):
    creditResultChanged = pyqtSignal()
    depositResultChanged = pyqtSignal()

    def __init__(self):
        super().__init__()
        self._credit_result = ""
        self._deposit_result = ""

    @pyqtProperty(str, notify=creditResultChanged)
    def creditResult(self):
        return self._credit_result

    @pyqtProperty(str, notify=depositResultChanged)
    def depositResult(self):
        return self._deposit_result

    @pyqtSlot(int, float, int)
    def calculateCredit(self, amount, rate, months):
        payment, total, overpay = calc_credit(amount, rate, months)

        self._credit_result = (
            f"=== Розрахунок кредиту ===\n"
            f"Сума кредиту: {amount:.2f} грн\n"
            f"Річна ставка: {rate:.2f} %\n"
            f"Термін: {months} міс.\n\n"
            f"Щомісячний платіж: {payment:.2f} грн\n"
            f"Загальна сума виплат: {total:.2f} грн\n"
            f"Переплата: {overpay:.2f} грн"
        )
        self.creditResultChanged.emit()

    @pyqtSlot(int, float, int)
    def calculateDeposit(self, amount, rate, months):
        interest, total = calc_deposit(amount, rate, months)

        self._deposit_result = (
            f"=== Розрахунок депозиту ===\n"
            f"Сума депозиту: {amount:.2f} грн\n"
            f"Річна ставка: {rate:.2f} %\n"
            f"Термін: {months} міс.\n\n"
            f"Нараховані відсотки: {interest:.2f} грн\n"
            f"Загальна сума: {total:.2f} грн"
        )
        self.depositResultChanged.emit()

    @pyqtSlot(str, str)
    def saveToFile(self, file_url, result_type):
        path = QUrl(file_url).toLocalFile()
        if not path:
            return

        if not path.endswith(".txt"):
            path += ".txt"

        content = self._credit_result if result_type == "credit" else self._deposit_result
        if not content:
            return

        try:
            with open(path, "w", encoding="utf-8") as f:
                f.write(content)
                f.write(f"\n\nДата: {datetime.now().strftime('%d.%m.%Y %H:%M:%S')}\n")
        except OSError:
            pass


# ==================== Запуск ====================

if __name__ == "__main__":
    os.environ["QT_QUICK_CONTROLS_STYLE"] = "Material"

    app = QGuiApplication(sys.argv)
    app.setApplicationName("Калькулятор кредиту та депозиту")

    engine = QQmlApplicationEngine()

    backend = Backend()
    engine.rootContext().setContextProperty("backend", backend)

    qml_path = Path(__file__).parent / "main.qml"
    engine.load(QUrl.fromLocalFile(str(qml_path)))

    if not engine.rootObjects():
        sys.exit(-1)

    sys.exit(app.exec())
