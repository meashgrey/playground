#include <iostream>
#include <vector>

int main() {
    std::size_t n;
    std::cin >> n;
    std::string instructions = "";
    int current_x = 0, current_y = 0;

    for (std::size_t i = 0; i <= n - 1; ++i) {
        std::string input;
        for (std::size_t j = 0; j <= n - 1; ++j) {
            std::cin >> input;
            if (input == "H") {
                current_x = j;
                current_y = i;
            }
        }
    }

    std::cin >> instructions;
    std::size_t sindex = 0;
    for (const auto &s : instructions) {
        switch (s) {
            case 'w':
                if (current_y - 1 >= 0) current_y--;
                break;
            case 'a':
                if (current_x - 1 >= 0) current_x--;
                break;
            case 's':
                if (static_cast<std::size_t>(current_y + 1) <= n - 1) current_y++;
                break;
            case 'd':
                if (static_cast<std::size_t>(current_x + 1) <= n - 1) current_x++;
                break;
        }
        for (std::size_t i = 0; i <= n - 1; i++) {
            for (std::size_t j = 0; j <= n - 1; j++) {
                if (i == static_cast<std::size_t>(current_y) && j == static_cast<std::size_t>(current_x)) {
                    std::cout << "H";
                } else {
                    std::cout << "_";
                }
                if (j != n - 1) {
                    std::cout << " ";
                }
            }
            std::cout << "\n";
        }
        if (sindex != instructions.size() - 1) {
            std::cout << "\n";
        }
        sindex++;
    }

    return 0;
}
