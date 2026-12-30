// SPDX-License-Identifier: GPL-3.0-or-later
#include "spacemap_session.h"
#include <fstream>
#include <cassert>
int main(int argc,char**argv){
 assert(argc==3);spacemap::Session s(argv[1]);s.request(0x80);
 auto b=s.request(0x90);assert(b.size()==2887&&b[5]=='!');
 std::ofstream out(argv[2],std::ios::binary);out.write(reinterpret_cast<const char*>(b.data()),b.size());assert(out);
}
