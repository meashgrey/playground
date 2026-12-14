#include <iostream>
#include <vector>
#include <utility>
#include <cmath>
#include <algorithm>

struct Point {
    public:
    float distance;
    int x;
    int y;
    std::size_t index;

    Point(float distance_, int x_, int y_, std::size_t index_)
        : distance(distance_), x(x_), y(y_), index(index_) {}
};

int main() {
    std::size_t n, x, y;
    std::cin >> n >> x >> y;
    std::vector<std::pair<int, int>> points;
    std::vector<Point> distances;

    for (std::size_t i = 1; i <= n; ++i) {
        int nx, ny;
        std::cin >> nx >> ny;
        points.emplace_back(std::make_pair(nx, ny));
    }

    for (std::size_t i = 0; i <= n - 1; ++i) {
        auto nx = points[i].first;
        auto ny = points[i].second;
        distances.emplace_back(
            Point(
                std::sqrt((nx - x) * (nx - x) + (ny - y) * (ny - y)),
                nx,
                ny,
                i + 1
            )
        );
    }

    std::sort(
        distances.begin(),
        distances.end(),
        [] (const Point& a, const Point& b) -> bool {
            if (a.distance != b.distance) {
                return a.distance < b.distance;
            } else {
                return a.index < b.index;
            }
        }
    );

    for (std::size_t i = 0; i <= 2; ++i) {
        std::cout << distances[i].index << "\n";
    }

    return 0;
}