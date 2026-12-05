#include <print>
#include <string>
#include <type_traits>
#include <typeinfo>

namespace playground {
  using type__A = int&;
  using type__B = int&&;
  
  using type__C = type__A&;     // int&
  using type__D = type__A&&;    // int&
  using type__E = type__B&;     // int&
  using type__F = type__B&&;    // int&&

  // Only two rvalue references combine together, the evaluated type is rvalue reference

  template <typename T>
  auto forward_ref(T&& value) -> void {
    // A forwarding reference infers T from the argument's value category:
    // an rvalue gives T = int, an lvalue gives T = int&.
    if constexpr (std::is_lvalue_reference_v<T>) {
      std::println("forward_ref(lvalue): value = {}", value);
    } else {
      std::println("forward_ref(rvalue): value = {}", value);
    }
  }
  // T is inferred from template parameters, T&& has a special name called "forwarding
  // reference". It can infer different types according to value category of input
  // expression

  auto test_forward_ref() -> void {
    auto x = 3;
    auto const y = 3;
    forward_ref(3);             // T = int
    forward_ref(x);             // T = int&
    forward_ref(y);             // T = const int&
    forward_ref(std::move(y));
  }

  class Widget {
  public:
    Widget(const std::string& name) {
      std::println("Copy-like construction, input: {}", name);
    }
    Widget(std::string&& name) {
      std::println("Move-like construction, input: {}", name);
    }
  };

  template <typename T>
  auto perfect_forwarding_factory(T&& value) -> void {
    Widget widget(std::forward<T>(value));
    // It will determine whether to convert the value to xvalue according to
    // its type.
  }

  auto test_perfect_forwarding() -> void {
    perfect_forwarding_factory("It's a test");
    auto s__string = std::string("auto");
    auto s__char_pointer = "auto";
    // The type of 's__char_pointer' is const char *, when it's transferred into
    // 'perfrect_forwarding_factory', it's converted to std::string implicitly and
    // that will create a new temporary std::string object and that's a prvalue so
    // overload resolution will call move-like construction.
    perfect_forwarding_factory(s__string);
    perfect_forwarding_factory(s__char_pointer);
    // Move-like construction, input: It's a test
    // Copy-like construction, input: auto
    // Move-like construction, input: auto
  }
} // namespace playground

auto main() -> int {
  playground::test_forward_ref();;
  playground::test_perfect_forwarding();
  return 0;
}