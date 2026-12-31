#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Exercise bounded recursive measurement and deep navigation separately.
set -eu
cd "$(dirname "$0")/.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
cat > "$t/deep.cpp" <<'CPP'
#include "spacemap_session.h"
#include <cassert>
#include <cstdio>
#include <iostream>
#include <string>
#include <sys/stat.h>
#include <vector>
static std::string name(unsigned n) {
 char b[16]; std::snprintf(b,sizeof(b),"L%02u",n); return b;
}
static std::string row(const std::vector<uint8_t>& b,unsigned view,unsigned line) {
 auto p=b.begin()+5+view*960+line*40;return std::string(p,p+40);
}
static void verify(const std::vector<uint8_t>& b,const std::string& label,bool partial,bool leaf) {
 assert(b.size()==2887 && std::string(b.begin(),b.begin()+4)=="SPM2" && b[4]==1);
 uint16_t s=0;for(size_t i=4;i<b.size()-2;++i)s=uint16_t(s+b[i]);
 assert(s==(b[b.size()-2]|(b.back()<<8)));
 for(unsigned v=0;v<3;++v){
  assert(row(b,v,0)[0]=='!');
  if(!label.empty()) assert(row(b,v,2).find("  "+label)==0);
  assert((row(b,v,21).find("PARTIAL SIZE / SCAN LIMIT")!=std::string::npos)==partial);
  assert(row(b,v,5).find("  PAGE 1 / 1")==0);
  if(leaf)assert(row(b,v,15)==std::string(40,' '));
 }
}
int main(int argc,char** argv){
 assert(argc==2);std::string root=std::string(argv[1])+"/root",p=root;
 assert(mkdir(p.c_str(),0700)==0);
 for(unsigned i=0;i<72;++i){p+="/"+name(i);assert(mkdir(p.c_str(),0700)==0);}
 spacemap::Session session(root);
 verify(session.request(0x80),"",true,false);
 unsigned n=1;
 for(unsigned i=0;i<72;++i){verify(session.request(0x90),name(i),i<7,i==71);++n;}
 // The leaf must not open a stale selection.
 verify(session.request(0x95),name(71),false,true);++n;
 for(int i=70;i>=0;--i){verify(session.request(0x81),name(unsigned(i)),i<7,false);++n;}
 verify(session.request(0x81),"",true,false);++n;
 std::cout<<"PASS "<<n<<" commands / "<<n*3<<" SPM2 views, 72 levels, scan limit, leaf selection, return to root\n";
}
CPP
mkdir "$t/fixture"
${CXX:-c++} -std=c++14 -Wall -Wextra -Werror ${CXXFLAGS:-} -Ihost host/spacemap_session.cpp "$t/deep.cpp" -o "$t/deep"
"$t/deep" "$t/fixture"
