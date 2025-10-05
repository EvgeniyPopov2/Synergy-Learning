#include <iostream>
#include <vector>
#include <memory>
#include <string>
#include <iomanip>
#include <cmath>
#include <cassert>

// ======================= БАЗОВЫЙ КЛАСС =======================
// Идея: показать виртуальные методы, полиморфизм и работу
// невиртуального метода, который внутри вызывает виртуальные.

class Shape {
public:
    explicit Shape(std::string name) : name_(std::move(name)) {}
    virtual ~Shape() = default;                // виртуальный деструктор — обязательно для иерархий

    // Чисто виртуальная площадь — делает класс абстрактным
    virtual double area() const = 0;

    // Виртуальное имя — производные могут переопределить
    virtual std::string name() const { return name_; }

    // НЕвиртуальный метод, который вызывает виртуальные внутри —
    // отличный способ продемонстрировать динамический полиморфизм
    void describe(std::ostream& os) const {
        os << "Фигура: " << name()
            << ", площадь = " << area() << "\n";
    }

protected:
    std::string name_;
};

// ======================= ПРОИЗВОДНЫЕ КЛАССЫ =======================

class Rectangle : public Shape {
public:
    Rectangle(double w, double h)
        : Shape("Прямоугольник"), w_(w), h_(h) {
    }

    double area() const override { return w_ * h_; }
    std::string name() const override { return "Прямоугольник"; } // переопределение

    // Метод, специфичный только для прямоугольника
    double width()  const { return w_; }
    double height() const { return h_; }

private:
    double w_;
    double h_;
};

class Circle : public Shape {
public:
    explicit Circle(double r)
        : Shape("Круг"), r_(r) {
    }

    double area() const override {
        const double PI = std::acos(-1.0);    // точное π без C++20
        return PI * r_ * r_;
    }
    std::string name() const override { return "Круг"; }          // переопределение

    // Метод, специфичный только для круга
    double radius() const { return r_; }

private:
    double r_;
};

// ======================= ДЕМО =======================

#ifndef UNIT_TEST
int main() {
    std::ios::sync_with_stdio(false);
    std::cin.tie(nullptr);

    // Коллекция базовых указателей на разные фигуры — демонстрация полиморфизма.
    std::vector<std::unique_ptr<Shape>> shapes;
    shapes.emplace_back(std::make_unique<Rectangle>(3.0, 4.0));  // площадь 12
    shapes.emplace_back(std::make_unique<Circle>(2.0));          // площадь ~12.566...

    std::cout << std::fixed << std::setprecision(3);

    // Вызовы виртуальных методов через базовый тип:
    for (const auto& s : shapes) {
        s->describe(std::cout); // describe невиртуальный, но вызывает виртуальные name/area
    }

    // Доступ к методам производных через dynamic_cast
    for (const auto& s : shapes) {
        if (auto* r = dynamic_cast<Rectangle*>(s.get())) {
            std::cout << "  -> Детали прямоугольника: "
                << r->width() << " x " << r->height() << "\n";
        }
        else if (auto* c = dynamic_cast<Circle*>(s.get())) {
            std::cout << "  -> Детали круга: r = " << c->radius() << "\n";
        }
    }

    return 0;
}
#else
// Мини-проверки: компилировать с -DUNIT_TEST
int main() {
    {
        Rectangle r(3, 4);
        assert(r.area() == 12.0);
        assert(r.name() == "Прямоугольник");
    }
    {
        Circle c(2);
        const double PI = std::acos(-1.0);
        assert(std::abs(c.area() - (PI * 4.0)) < 1e-9);
        assert(c.name() == "Круг");
    }
    return 0;
}
#endif
