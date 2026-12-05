#include <playground/move_semantics.hpp>

#include <print>

namespace playground {

auto test_without_move() -> void {
  using namespace move_semantics;
  Tensor__without_move a__wm(1'000'000);
  Tensor__without_move b__wm = a__wm;

  std::println(
    "Address of 'a' without move constructor function: {}",
    static_cast<const void*>(a__wm.data)
    // std::println cannot accept float* address, we need to convert it to void*
  );
  std::println(
    "Address of 'b' without move constructor function: {}",
    static_cast<const void*>(b__wm.data)
  );
}

auto test_copy() -> void {
  using namespace move_semantics;
  Tensor__use_copy a__cp(1'000'000);
  Tensor__use_copy b__cp = a__cp;

  std::println(
    "Address of 'a' with copy constructor function: {}",
    static_cast<const void*>(a__cp.data)
  );
  std::println(
    "Address of 'b' with copy constructor function: {}",
    static_cast<const void*>(b__cp.data)
  );
}

auto test_move() -> void {
  using namespace move_semantics;
  Tensor__use_move a__mv(1'000'000);

  std::println("Before move:");
  std::println(
    "Address of 'a' with move constructor function: {}",
    static_cast<const void*>(a__mv.data)
  );

  Tensor__use_move b__mv = std::move(a__mv);

  // std::move itself won't move the data or transfer any resource, it only converts category of
  // value, make expressions into xvalue:
  //
  //     a__mv (lvalue) ----> std::move(a__mv) (into xvalue) ----> overload resolution
  //                    ----> Tensor__use_move(Tensor__use_move&& other)
  //                    ----> resource transfer

  std::println("After move: ");
  std::println(
    "Address of 'a' with move constructor function: {}",
    static_cast<const void*>(a__mv.data)
  );
  std::println(
    "Address of 'b' with move constructor function: {}",
    static_cast<const void*>(b__mv.data)
  );
}

auto test_vector() -> void {
  using namespace move_semantics;
  Tensor__rule_zero a__rz(1'000'000);
  Tensor__rule_zero b__rz = a__rz;

  std::println(
    "Address of 'a' with std::vector storage: {}",
    static_cast<const void*>(a__rz.data())
  );
  std::println(
    "Address of 'b' with std::vector storage: {}",
    static_cast<const void*>(b__rz.data())
  );

  Tensor__rule_zero c__rz = std::move(a__rz);
  std::println(
    "Address of 'a' with std::vector storage: {}",
    static_cast<const void*>(a__rz.data())
  );
  std::println(
    "Address of move target 'c' with std::vector storage: {}",
    static_cast<const void*>(c__rz.data())
  );
}

auto create_tensor_a() -> move_semantics::Tensor__use_move {
  using namespace move_semantics;
  Tensor__use_move tensor(1'000);
  std::println("Address of NRVO local variable: {}", static_cast<const void*>(tensor.data));
  return tensor;
  // C++17 has NRVO (named return value optimization)
}

auto create_tensor_b() -> move_semantics::Tensor__use_move {
  using namespace move_semantics;
  Tensor__use_move tensor(1'000);
  std::println("Address of non-NRVO local variable: {}", static_cast<const void*>(tensor.data));
  return std::move(tensor);
  // It's not necessary to use std::move in returning value. It avoids NRVO
}

auto test_nrvo() -> void {
  auto a = create_tensor_a();
  auto b = create_tensor_b();
  std::println("Address of NRVO target variable: {}", static_cast<const void*>(a.data));
  std::println("Address of non-NRVO target variable: {}", static_cast<const void*>(b.data));
}

} // namespace playground

auto main() -> int {
  bool test_wm = false;
  bool test_cp = true;
  bool test_mv = true;
  bool test_rz = true;
  bool test_nrvo = true;
  if (test_wm) { playground::test_without_move(); }
  if (test_cp) { playground::test_copy(); }
  // Address of 'a' with copy constructor function: 0x7ffff742f010
  // Address of 'b' with copy constructor function: 0x7ffff705e010
  if (test_mv) { playground::test_move(); }
  // Before move:
  // Address of 'a' with move constructor function: 0x555555597430
  // After move: 
  // Address of 'a' with move constructor function: 0x0
  // Address of 'b' with move constructor function: 0x555555597430
  if (test_rz) { playground::test_vector(); }
  // Address of 'a' with std::vector storage: 0x555555598430
  // Address of 'b' with std::vector storage: 0x555555d39650
  // Address of 'a' with std::vector storage: 0x0
  // Address of move target 'c' with std::vector storage: 0x555555599430
  if (test_nrvo) { playground::test_nrvo(); }
  // Address of NRVO local variable: 0x555555599430
  // Address of non-NRVO local variable: 0x55555559a3e0
  // "Move constructor function" called by 'Tensor__use_move'
  // Address of NRVO target variable: 0x555555599430
  // Address of non-NRVO target variable: 0x55555559a3e0
  return 0;
}
