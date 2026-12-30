// SPDX-License-Identifier: GPL-3.0-or-later
#include "spacemap_session.h"
#include <cassert>
#include <iostream>
#include <string>
#include <sys/stat.h>
#include <unistd.h>
static void mk(const std::string& p){assert(mkdir(p.c_str(),0700)==0);}
static std::string frame(spacemap::Session& s,uint8_t cmd){
 auto b=s.request(cmd);assert(b.size()==2887&&b[4]==1);
 uint16_t sum=0;for(size_t i=4;i<b.size()-2;i++)sum=uint16_t(sum+b[i]);
 assert(sum==(b[b.size()-2]|(b.back()<<8)));
 return std::string(b.begin()+5,b.end()-2);
}
static bool label(const std::string& f,const std::string& l){return f.substr(80,40).find("  "+l)==0;}
int main(int argc,char** argv){
 assert(argc==2);std::string base=argv[1],root=base+"/root";
 mk(root);mk(root+"/Alpha");mk(root+"/Alpha/Original");
 spacemap::Session s(root);
 auto f=frame(s,0x80);assert(f.find("ALPHA")!=std::string::npos);
 assert(rename((root+"/Alpha").c_str(),(base+"/old").c_str())==0);
 mk(root+"/Alpha");mk(root+"/Alpha/Replacement");
 f=frame(s,0x90);assert(!label(f,"ALPHA"));assert(f.find("FOLDER DISAPPEARED / BACK")!=std::string::npos);
 f=frame(s,0x90);assert(label(f,"ALPHA"));assert(f.find("REPLACEMENT")!=std::string::npos);
 assert(rename((root+"/Alpha").c_str(),(base+"/old2").c_str())==0);
 mk(root+"/Alpha");mk(root+"/Alpha/Third");
 f=frame(s,0x82);assert(!label(f,"ALPHA"));
 f=frame(s,0x90);assert(label(f,"ALPHA"));
 assert(rename(root.c_str(),(base+"/oldroot").c_str())==0);
 mk(root);mk(root+"/Alpha");mk(root+"/Alpha/Fourth");
 f=frame(s,0x90);assert(!label(f,"ALPHA"));assert(f.find("ROOT CHANGED / RESET")!=std::string::npos);
 f=frame(s,0x90);assert(label(f,"ALPHA"));assert(f.find("FOURTH")!=std::string::npos);
 std::cout<<"PASS replaced folder selection, active ancestor and root identity; checksums\n";
}
