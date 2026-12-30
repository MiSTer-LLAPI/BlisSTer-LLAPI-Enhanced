// SPDX-License-Identifier: GPL-3.0-or-later
#include "../host/spacemap_session.h"
#include <cassert>
#include <iostream>
#include <string>
#include <vector>
static std::string check(const std::vector<uint8_t>& b){
 assert(b.size()==2887&&b[0]=='S'&&b[1]=='P'&&b[2]=='M'&&b[3]=='2'&&b[4]==1);
 uint16_t s=0;for(size_t i=4;i<b.size()-2;i++)s=uint16_t(s+b[i]);
 assert(s==(b[b.size()-2]|(b.back()<<8)));
 return std::string(b.begin()+5,b.end()-2);
}
int main(int argc,char** argv){
 assert(argc==2);spacemap::Session session(argv[1]);
 auto root=check(session.request(0x80));assert(root.find("A00")!=std::string::npos);assert(root.find("ESCAPE")==std::string::npos);
 auto page=check(session.request(0x83));assert(page.find("Z99")!=std::string::npos);
 auto previous=check(session.request(0x84));assert(previous.find("A00")!=std::string::npos);
 auto child=check(session.request(0x90));assert(child.find("NESTED")!=std::string::npos);
 auto deep=check(session.request(0x90));assert(deep.find("DEEPER")!=std::string::npos);
 auto back=check(session.request(0x81));assert(back.find("NESTED")!=std::string::npos);
 check(session.request(0x81));check(session.request(0x81));
 std::cout<<"PASS SPM2 live nested navigation, pagination, symlink exclusion and checksum\n";
}
