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
 struct Folder { std::string name; uint64_t dev, ino; size_t parent_page=0; };
 std::vector<Folder> path_, visible_;
 uint64_t root_dev_=0, root_ino_=0;
 bool root_seen_=false;
 size_t page_=0;
};
}
