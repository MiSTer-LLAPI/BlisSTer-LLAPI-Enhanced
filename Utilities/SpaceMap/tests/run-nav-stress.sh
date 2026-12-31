#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Deterministic reference-model navigation stress; temporary fixture only.
set -eu
cd "$(dirname "$0")/.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
cat > "$t/stress.cpp" <<'CPP'
#include "spacemap_session.h"
#include <algorithm>
#include <cassert>
#include <cstdio>
#include <iostream>
#include <random>
#include <string>
#include <vector>
#include <sys/stat.h>
#include <unistd.h>
struct Node {
 std::string name;
 std::vector<Node> children;
};
static void mk(const std::string& p) { assert(mkdir(p.c_str(),0700)==0); }
static std::string name(char prefix,unsigned i) {
 char b[16]; std::snprintf(b,sizeof(b),"%c%02u",prefix,i); return b;
}
static Node build(const std::string& p,const std::string& n,unsigned depth,unsigned count) {
 Node r{n,{}}; mk(p);
 for(unsigned i=0;i<count;++i) {
  auto s=name(char('A'+depth),i);
  unsigned next=depth<2?(i%3==0?0:i%3==1?7:13):0;
  r.children.push_back(build(p+"/"+s,s,depth+1,next));
 }
 return r;
}
static std::string row(const std::vector<uint8_t>& b,unsigned view,unsigned line) {
 auto start=b.begin()+5+view*960+line*40;
 return std::string(start,start+40);
}
struct Model {
 const Node* root;
 std::vector<const Node*> path;
 std::vector<size_t> parent_pages;
 size_t page=0;
 unsigned max_depth=0, max_page=0;
 explicit Model(const Node* n):root(n),path{n} {}
 size_t pages() const { return std::max<size_t>(1,(path.back()->children.size()+5)/6); }
 void apply(uint8_t cmd) {
  if(cmd==0x80){path={root};parent_pages.clear();page=0;}
  else if(cmd==0x81){if(path.size()>1){path.pop_back();page=parent_pages.back();parent_pages.pop_back();}else page=0;}
  else if(cmd==0x83){page=std::min(page+1,pages()-1);}
  else if(cmd==0x84){if(page) --page;}
  else if(cmd>=0x90&&cmd<=0x95){
   size_t i=page*6+cmd-0x90;
   if(i<path.back()->children.size()){
    const Node* next=&path.back()->children[i];
    parent_pages.push_back(page);path.push_back(next);page=0;
   }
  }
  max_depth=std::max(max_depth,unsigned(path.size()-1));max_page=std::max(max_page,unsigned(page));
 }
 void verify(const std::vector<uint8_t>& b) const {
  assert(b.size()==2887 && std::string(b.begin(),b.begin()+4)=="SPM2" && b[4]==1);
  uint16_t sum=0;for(size_t i=4;i<b.size()-2;++i)sum=uint16_t(sum+b[i]);
  assert(sum==(b[b.size()-2]|(b.back()<<8)));
  for(unsigned v=0;v<3;++v){
   assert(row(b,v,0)[0]=='!');
   auto label="  PAGE "+std::to_string(page+1)+" / "+std::to_string(pages());
   assert(row(b,v,5).find(label)==0);
   if(path.size()>1)assert(row(b,v,2).find("  "+path.back()->name)==0);
   for(unsigned k=0;k<6;++k){
    auto i=page*6+k;auto line=row(b,v,15+k);
    if(i<path.back()->children.size())assert(line.substr(4,3)==path.back()->children[i].name);
    else assert(line==std::string(40,' '));
   }
   assert(row(b,v,21).find("DISAPPEARED")==std::string::npos);
  }
 }
};
int main(int argc,char** argv){
 assert(argc==2);std::string p=argv[1],root_path=p+"/root";
 const Node root=build(root_path,"ROOT",0,16);
 mk(p+"/outside");assert(symlink((p+"/outside").c_str(),(root_path+"/ESCAPE").c_str())==0);
 spacemap::Session session(root_path);Model model(&root);
 unsigned checked=0;
 auto step=[&](uint8_t c){model.apply(c);model.verify(session.request(c));++checked;};
 // Force deep navigation and a return to the third root page.
 for(uint8_t c:{0x80,0x83,0x83,0x92,0x83,0x91,0x91,0x81,0x81,0x81})step(c);
 std::mt19937 rng(0x5A4D2026u);
 const uint8_t cmds[]={0x80,0x81,0x81,0x82,0x83,0x83,0x84,0x90,0x91,0x92,0x93,0x94,0x95};
 for(unsigned i=0;i<800;++i)step(cmds[rng()%(sizeof(cmds)/sizeof(cmds[0]))]);
 assert(model.max_depth>=3 && model.max_page>=2);
 std::cout<<"PASS "<<checked<<" navigation commands / "<<checked*3<<" SPM2 views, reference model, pages, labels, empty slots, symlink exclusion, checksums; max depth "<<model.max_depth<<"\n";
}
CPP
mkdir "$t/fixture"
${CXX:-c++} -std=c++14 -Wall -Wextra -Werror ${CXXFLAGS:-} -Ihost host/spacemap_session.cpp "$t/stress.cpp" -o "$t/stress"
"$t/stress" "$t/fixture"
