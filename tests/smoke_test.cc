// SPDX-License-Identifier: Apache-2.0

#include <iostream>
#include <string>

#include "absl/strings/str_cat.h"

int main() {
  const std::string message = absl::StrCat("Ink ", "CMake ", "smoke test");
  // .starts_with is C++20 only
  if (!message.starts_with("Ink ")) {
    std::cerr << "Unexpected message: " << message << '\n';
    return 1;
  }
  std::cout << message << '\n';
  return 0;
}