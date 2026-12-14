#include <iostream>
#include <sstream>
#include <vector>

int main() {
    std::size_t n;
    std::vector<int> arr;

    std::cin >> n;

    for (std::size_t i = 1; i <= n; ++i) {
        int temp;
        std::cin >> temp;
        arr.emplace_back(temp);
    }

    std::string _;
    std::getline(std::cin, _);
    std::string line;

    while(std::getline(std::cin, line)) {
        std::stringstream ss(line);
        std::size_t s, d, k;
        ss >> s >> d >> k;

        if (s + k > n || d + k > n || k == 0){
            continue;
        } else {
            std::vector<int> arr_copy;
            for (const auto &r : arr) {
                arr_copy.emplace_back(r);
            }
            for (std::size_t i = 0; i <= k - 1; ++i) {
                arr_copy[d + i] = arr[s + i];
            }
            for (std::size_t i = 0; i < arr_copy.size(); ++i) {
                arr[i] = arr_copy[i];
            }
        }
    }

    for (std::size_t i = 0; i < arr.size(); ++i) {
        if (i != arr.size() - 1) {
            std::cout << arr[i] << " ";
        } else {
            std::cout << arr[i];
        }
    }

    return 0;
}
