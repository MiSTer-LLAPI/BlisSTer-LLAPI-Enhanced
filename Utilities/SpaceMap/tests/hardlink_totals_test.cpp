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
 dir(root);dir(parent);file(parent+"/loose.bin",1048576);
 assert(link((parent+"/loose.bin").c_str(),(parent+"/loose2.bin").c_str())==0);
 uint64_t direct=allocated(parent)+allocated(parent+"/loose.bin"),all=direct,first=0,last=0;
 for(unsigned i=0;i<8;i++){
  std::string p=parent+"/Child"+std::to_string(i);dir(p);
  uint64_t size=allocated(p);
  if(i==0){file(p+"/data.bin",2097152);size+=allocated(p+"/data.bin");
   assert(link((p+"/data.bin").c_str(),(p+"/alias.bin").c_str())==0);}
  if(i==7){assert(link((parent+"/Child0/data.bin").c_str(),(p+"/cross-page.bin").c_str())==0);
   assert(link((parent+"/loose.bin").c_str(),(p+"/direct-alias.bin").c_str())==0);}
  all+=size;i<6?first+=size:last+=size;
 }
 dir(base+"/outside");file(base+"/outside/external.bin",524288);
 assert(link((base+"/outside/external.bin").c_str(),(parent+"/external-link.bin").c_str())==0);
 direct+=allocated(parent+"/external-link.bin");all+=allocated(parent+"/external-link.bin");
 spacemap::Session s(root);frame(s,0x80);
 auto a=frame(s,0x90);assert_value(a,3,"  FOLDER TOTAL: "+fmt(all));assert_value(a,4,"  OTHER: "+fmt(direct+last));assert(a.find("PAGE 1 / 2")!=std::string::npos);
 auto b=frame(s,0x83);assert_value(b,3,"  FOLDER TOTAL: "+fmt(all));assert_value(b,4,"  OTHER: "+fmt(direct+first));assert(b.find("PAGE 2 / 2")!=std::string::npos);
 assert(frame(s,0x84)==a);assert(frame(s,0x83)==b);
 auto leaf=frame(s,0x91);auto leaf_total=allocated(parent+"/Child7")+allocated(parent+"/Child7/cross-page.bin")+allocated(parent+"/Child7/direct-alias.bin");
 assert_value(leaf,3,"  FOLDER TOTAL: "+fmt(leaf_total));
 assert(frame(s,0x81)==b);
 std::cout<<"PASS hard links: direct, nested, same-directory, cross-page, external alias, scoped leaf, stable paging, all views and checksums; unique bytes="<<all<<" per-path bytes="<<all+allocated(parent+"/loose.bin")*2+allocated(parent+"/Child0/data.bin")*2<<"\n";
}
