# Кейс-задача №2 — базовый и производные классы

Программа показывает работу методов базового класса `Shape` и производных
классов `Rectangle` и `Circle`.

В примере используются:

- чисто виртуальный метод `area()`;
- переопределение метода `name()`;
- вызов виртуальных методов через указатель на базовый класс;
- методы, которые есть только у производных классов;
- `dynamic_cast` для получения доступа к таким методам.

## Сборка

GCC/Clang (MinGW-w64 или MSYS2):

```bash
g++ -std=c++17 -O2 -Wall -Wextra -pedantic main.cpp -o task2
```

MSVC (Developer PowerShell for Visual Studio 2022):

```powershell
cl /nologo /std:c++17 /O2 /W4 /EHsc .\main.cpp /Fe:task2.exe
```

## Запуск

```powershell
.\task2.exe
```

Пример результата:

```text
Фигура: Прямоугольник, площадь = 12.000
Фигура: Круг, площадь = 12.566
  -> Детали прямоугольника: 3.000 x 4.000
  -> Детали круга: r = 2.000
```

## Самопроверка

MSVC:

```powershell
cl /nologo /std:c++17 /O2 /W4 /EHsc /DUNIT_TEST .\main.cpp /Fe:tests.exe
.\tests.exe
```

GCC/Clang:

```bash
g++ -std=c++17 -O2 -Wall -Wextra -pedantic -DUNIT_TEST main.cpp -o tests
./tests
```
