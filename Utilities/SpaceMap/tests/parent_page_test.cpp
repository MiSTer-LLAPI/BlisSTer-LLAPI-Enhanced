// SPDX-License-Identifier: GPL-3.0-or-later
#include "spacemap_session.h"
#include <cassert>
#include <iostream>
#include <string>
#include <sys/stat.h>
#include <unistd.h>
static void mk(const std::string& p){assert(mkdir(p.c_str(),0700)==0);}
static std::string frame(spacemap::Session& s,uint8_t cmd){
 auto b=s.request(cmd);assert(b.size()==2887 && b[4]==1);
 uint16_t sum=0;for(size_t i=4;i<b.size()-2;i++)sum=uint16_t(sum+b[i]);
 assert(sum==(b[b.size()-2]|(b.back()<<8)));
 return std::string(b.begin()+5,b.end()-2);
}
static void page(const std::string& f,unsigned n,unsigned total){
 const auto expected="  PAGE "+std::to_string(n)+" / "+std::to_string(total);
 for(int v=0;v<3;v++)assert(f.substr(v*960+5*40,40).find(expected)==0);
}
int main(int argc,char** argv){
 assert(argc==2);std::string base=argv[1],root=base+"/root";
 mk(root);
 for(int i=0;i<8;i++)mk(root+"/A"+std::to_string(i));
 auto parent=root+"/A6";for(int i=0;i<8;i++)mk(parent+"/B"+std::to_string(i));
 spacemap::Session s(root);
 page(frame(s,0x80),1,2);page(frame(s,0x83),2,2);
 page(frame(s,0x90),1,2);page(frame(s,0x83),2,2);
 page(frame(s,0x90),1,1);
 page(frame(s,0x81),2,2);page(frame(s,0x81),2,2);
 page(frame(s,0x90),1,2);page(frame(s,0x83),2,2);page(frame(s,0x90),1,1);
 // An active nested directory disappearing should restore its parent's page.
 assert(rename((parent+"/B6").c_str(),(base+"/old").c_str())==0);
 auto f=frame(s,0x82);page(f,2,2);assert(f.find("FOLDER DISAPPEARED / BACK")!=std::string::npos);
 // Removing enough siblings clamps the restored page to the last valid page.
 assert(rename(parent.c_str(),(base+"/oldparent").c_str())==0);
 assert(rmdir((root+"/A7").c_str())==0);
 f=frame(s,0x82);page(f,1,1);assert(f.find("FOLDER DISAPPEARED / BACK")!=std::string::npos);
 std::cout<<"PASS parent pagination, nested back, recovery, page clamp and checksums\n";
}
