# Кейс-задача №1 — сумма отрицательных между min и max

Условие: Дан одномерный массив A размерности N. Найти сумму отрицательных элементов, расположенных между максимальным и минимальным.

Правила подсчёта:
- Берём первые вхождения минимума и максимума.
- Считаем элементы строго между их индексами.
- Складываем только отрицательные. Если между ними нет элементов — выводим `0`.

## Формат ввода/вывода
Вывод в `stdout` — одно целое число: искомая сумма.

Пример

Ввод:
8
5 -1 -3 7 0 -2 7 -4

Вывод:
-2


## Сборка

### Вариант 1 — GCC/Clang (MinGW-w64 / MSYS2)
## bash
g++ -std=c++17 -O2 -Wall -Wextra -pedantic main.cpp -o task1

### Вариант 2 — MSVC (Developer PowerShell for VS 2022)
## powershell
Set-Location -LiteralPath 'H:\Synergy Learning\task1'
cl /nologo /std:c++17 /O2 /W4 .\main.cpp /Fe:task1.exe
.\task1.exe
# при необходимости перейдите в папку проекта

## Запуск

Ручной ввод

## powershell
.\task1.exe

Затем введите:

8
5 -1 -3 7 0 -2 7 -4

Быстрый прогон (PowerShell, многострочная строка)

@"
8
5 -1 -3 7 0 -2 7 -4
"@ | .\task1.exe


## Мини-тесты

В main.cpp есть небольшой блок самопроверок
## MSVC
cl /nologo /std:c++17 /O2 /W4 /EHsc /DUNIT_TEST .\main.cpp /Fe:tests.exe
.\tests.exe
## GCC/Clang
g++ -std=c++17 -O2 -DUNIT_TEST main.cpp -o tests && ./tests

## Структура репозитория

task1/
 ├─ main.cpp
 └─ README.md








