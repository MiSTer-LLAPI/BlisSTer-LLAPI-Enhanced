#include "spacemap_session.h"
#include <cassert>
#include <fstream>
#include <iostream>
#include <string>
#include <sys/stat.h>
#include <unistd.h>
static std::string read_frame(spacemap::Session& s, uint8_t cmd) {
 auto b=s.request(cmd); assert(b.size()==2887 && b[0]=='S' && b[1]=='P' && b[2]=='M' && b[3]=='2' && b[4]==1);
 uint16_t sum=0; for(size_t i=4;i<b.size()-2;++i) sum=uint16_t(sum+b[i]);
 assert(sum==(b[b.size()-2]|(b.back()<<8)));
 return std::string(b.begin()+5,b.end()-2);
}
static bool label_is(const std::string& f,const std::string& label) {
 return f.substr(80,40).find("  "+label)==0;
}
int main(int argc,char**argv){
 assert(argc==2); std::string base=argv[1],root=base+"/root";
 mkdir(root.c_str(),0700);mkdir((root+"/Alpha").c_str(),0700);mkdir((root+"/Alpha/Nested").c_str(),0700);
 mkdir((root+"/Beta").c_str(),0700);mkdir((base+"/outside").c_str(),0700);
 assert(symlink((base+"/outside").c_str(),(root+"/Escape").c_str())==0);
 spacemap::Session s(root);
 auto f=read_frame(s,0x80);assert(f.find("ALPHA")!=std::string::npos && f.find("ESCAPE")==std::string::npos);
 f=read_frame(s,0x90);assert(label_is(f,"ALPHA"));
 assert(rename((root+"/Alpha").c_str(),(root+"/Renamed").c_str())==0);
 f=read_frame(s,0x82); assert(f.find("FOLDER DISAPPEARED / BACK")!=std::string::npos);
 assert(f.find("RENAMED")!=std::string::npos);
 std::cout<<"PASS renamed directory recovery and checksum"<<std::endl;
 f=read_frame(s,0x80);assert(f.find("BETA")!=std::string::npos);
 assert(rename(root.c_str(),(base+"/offline").c_str())==0);
 f=read_frame(s,0x82);assert(f.find("ROOT UNAVAILABLE")!=std::string::npos);
 assert(rename((base+"/offline").c_str(),root.c_str())==0);
 f=read_frame(s,0x90);
 if(label_is(f,"BETA")){std::cout<<"FAIL stale folder selection after root unavailable"<<std::endl;return 3;}
 assert(f.find("BETA")!=std::string::npos);
 std::cout<<"PASS no stale selection after root recovery"<<std::endl;
}
