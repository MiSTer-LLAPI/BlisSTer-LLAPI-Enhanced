// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <cstdint>
#include <string>
#include <vector>
namespace spacemap {
class Session {
public:
 explicit Session(std::string root);
 std::vector<uint8_t> request(uint8_t command);
private:
 std::string root_;
 std::vector<std::string> path_, visible_;
 size_t page_=0;
};
}
