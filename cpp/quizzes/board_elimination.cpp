#include <iostream>
#include <vector>

int main() {
    std::size_t n, m;
    std::cin >> n >> m;
    std::vector<std::vector<int>> board, flag;

    for (std::size_t i = 1; i <= n; ++i) {
        std::vector<int> line;
        for (std::size_t j = 1; j <= m; ++j) {
            int temp;
            std::cin >> temp;
            line.emplace_back(temp);
        }
        board.emplace_back(line);
    }

    for (std::size_t i = 1; i <= n; ++i) {
        std::vector<int> line;
        for (std::size_t j = 1; j <= m; ++j) {
            line.emplace_back(0);
        }
        flag.emplace_back(line);
    }

    for (std::size_t i = 0; i < n; ++i) {
        std::size_t pa = 0, pb = 1;
        while (pb <= m - 1) {
            while (pb <= m - 1 && board[i][pb] == board[i][pa]) {
                pb++;
            }
            if (pb == m) pb--;
            if (pb - pa >= 3 && board[i][pb] != board[i][pa]) {
                for (std::size_t pp = pa; pp <= pb - 1; pp++) {
                    flag[i][pp] = 1;
                }
            }
            if (pb - pa + 1 >= 3 && board[i][pb] == board[i][pa]) {
                for (std::size_t pp = pa; pp <= pb; pp++) {
                    flag[i][pp] = 1;
                }
            }
            pa = pb;
            pb++;
        }
    }

    for (std::size_t i = 0; i < m; ++i) {
        std::size_t pa = 0, pb = 1;
        while (pb <= n - 1) {
            while (pb <= n - 1 && board[pb][i] == board[pa][i]) {
                pb++;
            }
            if (pb == n) pb--;
            if (pb - pa >= 3 && board[pb][i] != board[pa][i]) {
                for (std::size_t pp = pa; pp <= pb - 1; pp++) {
                    flag[pp][i] = 1;
                }
            }
            if (pb - pa + 1 >= 3 && board[pb][i] == board[pa][i]) {
                for (std::size_t pp = pa; pp <= pb; pp++) {
                    flag[pp][i] = 1;
                }
            }
            pa = pb;
            pb++;
        }
    }

    for (std::size_t i = 0; i < n; ++i) {
        for (std::size_t j = 0; j < m; ++j) {
            if (flag[i][j] == 1) {
                board[i][j] = 0;
            }
        }
    }

    for (std::size_t i = 0; i < n; ++i) {
        for (std::size_t j = 0; j < m; ++j) {
            if (j != m - 1) {
                std::cout << board[i][j] << " ";
            } else {
                std::cout << board[i][j];
            }
        }
        std::cout << "\n";
    }

    return 0;
}
