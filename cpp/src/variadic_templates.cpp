#include <print>
namespace playground {
  template <typename ...Args>
  // 'typename ...Args': template parameter pack
  auto print_variadic_templates(Args... _) -> void {
  // 'Args... _': function parameter pack
    std::println("Size of template typenames: {}", sizeof...(Args));
  }

  auto test_print() -> void {
    print_variadic_templates(1, 2, 3);
    print_variadic_templates("A", "B");
    print_variadic_templates();
    // Size of template typenames: 3
    // Size of template typenames: 2
    // Size of template typenames: 0
  }
}

auto main() -> int {
  playground::test_print();
  return 0;
}