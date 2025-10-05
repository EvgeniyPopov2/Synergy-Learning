# Кейс-задача №2 — демонстрация базового и производного классов

Программа демонстрирует:
- Наследование: базовый класс `Shape`, производные `Rectangle` и `Circle`.
- Виртуальные методы и полиморфизм: переопределение `area()` и `name()`, вызовы через `Shape`.
- Невиртуальный метод, который внутри вызывает виртуальные (`describe`), — динамический полиморфизм в действии.
- Методы, специфичные для производных (`width()`/`height()` у прямоугольника, `radius()` у круга) + пример `dynamic_cast`.

## Сборка

### GCC/Clang (MinGW-w64/MSYS2)
g++ -std=c++17 -O2 -Wall -Wextra -pedantic main.cpp -o task2

### MSVC (Developer PowerShell for VS 2022)

cl /nologo /std:c++17 /O2 /W4 /EHsc .\main.cpp /Fe:task2.exe

## Запуск
powershell

.\task2.exe

Пример вывода:

Фигура: Прямоугольник, площадь = 12.000
Фигура: Круг, площадь = 12.566
  -> Детали прямоугольника: 3 x 4
  -> Детали круга: r = 2

## Мини-тесты 
Скомпилировать с определением UNIT_TEST:

# MSVC
cl /nologo /std:c++17 /O2 /W4 /EHsc /DUNIT_TEST .\main.cpp /Fe:tests.exe
.\tests.exe

# GCC/Clang
g++ -std=c++17 -O2 -DUNIT_TEST main.cpp -o tests && ./tests