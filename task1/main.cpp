#include <iostream>
#include <vector>
#include <algorithm>

// Задача: Дан массив A размерности N. Найти сумму отрицательных элементов,
// расположенных между максимальным и минимальным элементами массива.
// Под "между" понимаются элементы строго между индексами минимума и максимума.
// Если между ними нет элементов — сумма равна 0.

// Функция решения
long long sumNegativesBetweenMinMax(const std::vector<long long>& a) {
    if (a.empty()) return 0;

    // Находим первые вхождения минимума и максимума
    auto itMin = std::min_element(a.begin(), a.end());
    auto itMax = std::max_element(a.begin(), a.end());

    std::size_t idxMin = static_cast<std::size_t>(itMin - a.begin());
    std::size_t idxMax = static_cast<std::size_t>(itMax - a.begin());

    // Определяем границы участка между ними (исключая сами min/max)
    std::size_t left = std::min(idxMin, idxMax) + 1;
    // Осторожно с переполнением при вычитании size_t
    std::size_t right = (std::max(idxMin, idxMax) == 0)
        ? 0
        : std::max(idxMin, idxMax) - 1;

    if (left > right) return 0; // между ними нет элементов

    long long sum = 0;
    for (std::size_t i = left; i <= right; ++i) {
        if (a[i] < 0) sum += a[i];
    }
    return sum;
}

#ifndef UNIT_TEST
int main() {
    std::ios::sync_with_stdio(false);
    std::cin.tie(nullptr);

    // Формат ввода:
    // N
    // a0 a1 a2 ... aN-1
    std::size_t N;
    if (!(std::cin >> N)) {
        return 0;
    }
    std::vector<long long> A(N);
    for (std::size_t i = 0; i < N; ++i) {
        std::cin >> A[i];
    }

    std::cout << sumNegativesBetweenMinMax(A) << '\n';
    return 0;
}
#else
// Небольшие самопроверки: компилируйте с -DUNIT_TEST
#include <cassert>
int main() {
    {
        std::vector<long long> v = { 5, -1, -3, 7, 0, -2, 7, -4 };
        // min = -4 (idx=7), max = 7 (idx=3, первое вхождение)
        // между ними: индексы 4..6 -> [0, -2, 7] -> сумма отрицательных = -2
        assert(sumNegativesBetweenMinMax(v) == -2);
    }
    {
        std::vector<long long> v = { -5, 0, -1, 2, -3, 2 };
        // min=-5 (0), max=2 (3, первое вхождение)
        // между: 1..2 -> [0, -1] -> -1
        assert(sumNegativesBetweenMinMax(v) == -1);
    }
    {
        std::vector<long long> v = { 2, -1, -2, 0, 5, -3 };
        // min=-3 (5), max=5 (4) -> между пусто -> 0
        assert(sumNegativesBetweenMinMax(v) == 0);
    }
    {
        std::vector<long long> v = { 3, 1, -7, -1, -7, 3, -2 };
        // min=-7 (2, первое), max=3 (0, первое)
        // между: 1..1 -> [1] (это +1) -> 0
        assert(sumNegativesBetweenMinMax(v) == 0);
    }
    return 0;
}
#endif
