#include <iostream>
#include <string>
#include <vector>
#include <array>

int main() {
    std::size_t n;
    std::cin >> n;
    std::array<std::vector<std::string>, 1000> days;

    for (std::size_t i = 1; i <= n; i++) {
        std::string name;
        std::size_t m, d;
        std::cin >> name >> m >> d;
        days[40 * m + d].emplace_back(name);
    }

    std::size_t index = 0;
    for (const auto &day : days) {
        if (day.size() > 1) {
            std::cout << index / 40 << " " << index % 40 << " ";
            for (const auto &name : day) {
                std::cout << name << " ";
            }
            std::cout << "\n";
        }
        index++;
    }

    return 0;
}
