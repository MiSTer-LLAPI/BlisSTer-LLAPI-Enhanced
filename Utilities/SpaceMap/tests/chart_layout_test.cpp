// SPDX-License-Identifier: GPL-3.0-or-later
#include "spacemap_session.h"
#include <cassert>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
#include <sys/stat.h>
#include <unistd.h>
#include <fcntl.h>
static void dir(const std::string& p){assert(mkdir(p.c_str(),0700)==0);}
static void file(const std::string& p,int bytes){std::ofstream f(p,std::ios::binary);assert(f);for(int i=0;i<bytes;i++)f.put(char(i%251));f.close();assert(f);}
static const std::string codes="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", palette="abcdef@~^";
static std::string line(const std::vector<uint8_t>& b,int v,int r){return std::string(b.begin()+5+v*960+r*40,b.begin()+5+v*960+(r+1)*40);}
static void check(const std::vector<uint8_t>& b){
 assert(b.size()==2887 && std::string(b.begin(),b.begin()+4)=="SPM2" && b[4]==1);
 unsigned sum=0;for(size_t i=4;i<b.size()-2;i++)sum+=b[i];
 assert((sum&65535)==unsigned(b[b.size()-2]|(b.back()<<8)));
 for(size_t i=5;i<b.size()-2;i++)assert(b[i]>=32&&b[i]<=126);
 for(int v=0;v<3;v++){assert(line(b,v,0)=="!"+std::string(39,' '));for(int r:{2,3,4,5,14,15,16,17,18,19,20,21,22,23})assert(line(b,v,r)==line(b,0,r));}
 char colors[8][36]{};
 for(int y=0;y<8;y++)for(int x=0;x<36;x++){
  auto c=line(b,0,6+y)[2+x]; if(c==' '){colors[y][x]=' ';continue;}
  auto n=codes.find(c);assert(n!=std::string::npos);colors[y][x]=palette[n/4];
  assert(bool(n&1)==(x==0||colors[y][x-1]!=colors[y][x]));
  assert(bool(n&2)==(y==0||colors[y-1][x]!=colors[y][x]));
 }
 for(int y=0;y<8;y++)for(int x=16;x<24;x++){char c=line(b,1,6+y)[x];assert(c==' '||palette.find(c)!=std::string::npos);}
 for(int x=20;x<38;x++){char c=line(b,0,5)[x];assert(c==' '||palette.find(c)!=std::string::npos);}
 for(int i=0;i<6;i++){auto r=line(b,2,7+i);assert(r[2]==' '||r[2]==char('a'+i));for(int x=4;x<28;x++)assert(r[x]==' '||r[x]==char('a'+i));}
}
int main(int argc,char**argv){
 assert(argc==2);std::string root=std::string(argv[1])+"/root", parent=root+"/Parent";
 dir(root);dir(parent);dir(parent+"/A empty");dir(parent+"/B sparse");dir(parent+"/C tiny");dir(parent+"/D large");dir(parent+"/E @~^");dir(parent+"/F \xc3\xa9");dir(parent+"/G hidden");
 file(parent+"/C tiny/data",1);file(parent+"/D large/data",1048576);
 int fd=open((parent+"/B sparse/data").c_str(),O_WRONLY|O_CREAT|O_EXCL,0600);assert(fd>=0);assert(ftruncate(fd,off_t(1)<<30)==0);assert(close(fd)==0);
 file(parent+"/loose",8192);assert(symlink((parent+"/D large").c_str(),(parent+"/Escaped").c_str())==0);
 spacemap::Session s(root);
 auto b=s.request(0x80);check(b);b=s.request(0x90);check(b);
 assert(line(b,0,5).find("PAGE 1 / 2")!=std::string::npos);
 assert(line(b,0,19).find("E ???")!=std::string::npos);
 assert(line(b,0,20).find("F ??")!=std::string::npos);
 assert(std::string(b.begin()+5,b.end()-2).find("ESCAPED")==std::string::npos);
 assert(line(b,0,3).find("GIB")==std::string::npos);
 b=s.request(0x83);check(b);assert(line(b,0,5).find("PAGE 2 / 2")!=std::string::npos);
 b=s.request(0x90);check(b);assert(line(b,0,2).find("G HIDDEN")!=std::string::npos);
 b=s.request(0x81);check(b);assert(line(b,0,5).find("PAGE 2 / 2")!=std::string::npos);
 b=s.request(0x84);check(b);b=s.request(0x90);check(b);assert(line(b,0,2).find("A EMPTY")!=std::string::npos);
 std::cout<<"PASS 7 reports, 21 views, 2016 treemap tile checks, sparse allocation, sanitised names and chart fields\n";
}
