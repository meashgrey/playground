#include <iostream>
#include <fstream>
#include <string>

int main() {
    const std::string input_path = "input.txt";
    std::ifstream input(input_path);
    if (!input.is_open()) {
        throw std::runtime_error("Cannot open for reading: " + input_path);
    }

    std::string a, b;
    std::getline(input, a);
    std::getline(input, b);

    int index = -1;

    for (std::size_t i = 0; i < a.size(); i++) {
        if (a[i] == b[0]) {
            std::size_t j = 1;
            for (; j < b.size(); j++) {
                if (a[i + j] != b[j]) {
                    break;
                }
            }
            if (j == b.size()) {
                index = i;
                goto output;
            }
        }
    }

    output:
    const std::string output_path = "output.txt";
    std::ofstream output(output_path);
    output << index;
    output.close();
    return 0;
}

