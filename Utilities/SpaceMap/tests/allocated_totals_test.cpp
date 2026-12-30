// SPDX-License-Identifier: GPL-3.0-or-later
#include "spacemap_session.h"
#include <cassert>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <string>
#include <sys/stat.h>
#include <unistd.h>
static void dir(const std::string& p){assert(mkdir(p.c_str(),0700)==0);}
static uint64_t allocated(const std::string& p){struct stat s{};assert(lstat(p.c_str(),&s)==0);return uint64_t(s.st_blocks)*512;}
static void file(const std::string& p,size_t bytes){std::ofstream f(p,std::ios::binary);assert(f);for(size_t i=0;i<bytes;i++)f.put(char(i%251));f.close();assert(f);}
static std::string fmt(uint64_t n){char b[64]; if(n>=1073741824)snprintf(b,sizeof(b),"%.1f GIB",double(n)/1073741824);else if(n>=1048576)snprintf(b,sizeof(b),"%.1f MIB",double(n)/1048576);else snprintf(b,sizeof(b),"%.0f KIB",double(n)/1024);return b;}
static std::string frame(spacemap::Session& s,uint8_t cmd){auto b=s.request(cmd);assert(b.size()==2887);uint16_t sum=0;for(size_t i=4;i<b.size()-2;i++)sum=uint16_t(sum+b[i]);assert(sum==(b[b.size()-2]|(b.back()<<8)));return std::string(b.begin()+5,b.end()-2);}
static void assert_value(const std::string& frame,int row,const std::string& expected){for(int view=0;view<3;view++)assert(frame.substr(view*960+row*40,40).find(expected)==0);}
int main(int argc,char** argv){
 assert(argc==2);std::string base=argv[1],root=base+"/root",parent=root+"/Parent";
 dir(root);dir(parent);file(parent+"/loose.bin",131072);
 uint64_t direct=allocated(parent)+allocated(parent+"/loose.bin"),all=direct,first=0,last=0;
 for(unsigned i=0;i<7;i++){
  std::string p=parent+"/Child"+std::to_string(i);dir(p);file(p+"/data.bin",32768*(i+1));
  uint64_t size=allocated(p)+allocated(p+"/data.bin");all+=size;i<6?first+=size:last+=size;
 }
 dir(base+"/outside");file(base+"/outside/unrelated.bin",524288);assert(symlink((base+"/outside").c_str(),(parent+"/Excluded").c_str())==0);
 spacemap::Session s(root);frame(s,0x80);
 auto a=frame(s,0x90);assert_value(a,3,"  FOLDER TOTAL: "+fmt(all));assert_value(a,4,"  OTHER: "+fmt(direct+last));assert(a.find("PAGE 1 / 2")!=std::string::npos);assert(a.find("EXCLUDED")==std::string::npos);
 assert(a.substr(6*40,8*40).find_first_of("YZ01")!=std::string::npos);
 auto b=frame(s,0x83);assert_value(b,3,"  FOLDER TOTAL: "+fmt(all));assert_value(b,4,"  OTHER: "+fmt(direct+first));assert(b.find("PAGE 2 / 2")!=std::string::npos);
 auto leaf=frame(s,0x90);assert_value(leaf,3,"  FOLDER TOTAL: "+fmt(last));assert_value(leaf,4,"  OTHER: "+fmt(last));assert(leaf.substr(6*40,8*40).find_first_of("YZ01")!=std::string::npos);
 std::cout<<"PASS allocated folder totals, loose files, hidden pages, leaf folder and checksum\n";
}
