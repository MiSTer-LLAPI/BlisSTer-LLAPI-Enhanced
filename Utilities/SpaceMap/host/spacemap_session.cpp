// SPDX-License-Identifier: GPL-3.0-or-later
#include "spacemap_session.h"
#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <dirent.h>
#include <fcntl.h>
#include <limits>
#include <set>
#include <sys/stat.h>
#include <sys/statvfs.h>
#include <unistd.h>
namespace spacemap {
namespace {
struct Fd { int n; explicit Fd(int v=-1):n(v){} ~Fd(){if(n>=0)close(n);} Fd(const Fd&)=delete; Fd& operator=(const Fd&)=delete; void reset(int v){if(n>=0)close(n);n=v;} };
constexpr int flags=O_RDONLY|O_DIRECTORY|O_NOFOLLOW|O_CLOEXEC;
struct Budget {
 std::chrono::steady_clock::time_point deadline=std::chrono::steady_clock::now()+std::chrono::milliseconds(1800);
 size_t remaining=100000;bool partial=false;
 bool next(){if(!remaining||std::chrono::steady_clock::now()>=deadline){partial=true;return false;}--remaining;return true;}
};
uint64_t blocks(const struct stat& st){return st.st_blocks>0?uint64_t(st.st_blocks)*512:0;}
uint64_t add(uint64_t a,uint64_t b){return b>UINT64_MAX-a?UINT64_MAX:a+b;}
// Scoped to one report, not a persistent cache. Count multi-linked regular
// files only once per scan, with device/inode identity.
using Seen = std::set<std::pair<uint64_t,uint64_t>>;
uint64_t file_blocks(const struct stat& st, Seen& seen){
 if(st.st_nlink>1&&!seen.emplace(uint64_t(st.st_dev),uint64_t(st.st_ino)).second)return 0;
 return blocks(st);
}
uint64_t walk(int fd,dev_t dev,Budget& b,unsigned depth,Seen& seen){
 struct stat st{}; if(fstat(fd,&st)||st.st_dev!=dev){b.partial=true;return 0;}
 uint64_t sum=blocks(st);
 if(depth>=64){b.partial=true;return sum;}
 Fd scan(openat(fd,".",flags)); if(scan.n<0){b.partial=true;return sum;}
 DIR* d=fdopendir(scan.n); if(!d){b.partial=true;return sum;} scan.n=-1;
 while(b.next()){
  errno=0; auto* e=readdir(d);if(!e){if(errno)b.partial=true;break;}
  std::string n=e->d_name;if(n=="."||n=="..")continue;
  struct stat s{};if(fstatat(fd,n.c_str(),&s,AT_SYMLINK_NOFOLLOW)){b.partial=true;continue;}
  if(s.st_dev!=dev||S_ISLNK(s.st_mode))continue;
  if(S_ISDIR(s.st_mode)){
   Fd child(openat(fd,n.c_str(),flags));if(child.n<0){b.partial=true;continue;}
   sum=add(sum,walk(child.n,dev,b,depth+1,seen));
  }else if(S_ISREG(s.st_mode))sum=add(sum,file_blocks(s,seen));
 }
 closedir(d);return sum;
}
std::string safe(std::string x){for(char& c:x){unsigned char u=c;if(u>='a'&&u<='z')c=char(u-'a'+'A');else if(u<32||u>126||u=='@'||u=='~'||u=='^')c='?';}return x;}
std::string fmt(uint64_t n){char buf[32];if(n>=uint64_t(1)<<30)snprintf(buf,sizeof(buf),"%.1f GIB",double(n)/(1ull<<30));else if(n>=uint64_t(1)<<20)snprintf(buf,sizeof(buf),"%.1f MIB",double(n)/(1ull<<20));else snprintf(buf,sizeof(buf),"%.0f KIB",double(n)/1024);return buf;}
void row(std::vector<uint8_t>& out,std::string s){s.resize(40,' ');out.insert(out.end(),s.begin(),s.end());}
struct Item{std::string name;uint64_t size=0;};
using Weight=std::pair<char,uint64_t>;
using Map=std::array<std::array<char,36>,8>;
// Split a rectangle by weight, preserving contiguous regions and the list palette.
void partition(Map& map,const std::vector<Weight>& w,size_t lo,size_t hi,int x,int y,int width,int height){
 if(lo>=hi||width<1||height<1)return;
 if(hi-lo==1||width*height==1){for(int j=y;j<y+height;j++)for(int i=x;i<x+width;i++)map[j][i]=w[lo].first;return;}
 double total=0;for(size_t i=lo;i<hi;i++)total+=double(w[i].second);
 double left=0,best=total+1,ratio=0;size_t cut=lo+1;
 for(size_t i=lo;i+1<hi;i++){left+=double(w[i].second);double err=std::abs(left-total/2);if(err<best){best=err;cut=i+1;ratio=left/total;}}
 if((width>=height&&width>1)||height==1){int n=std::max(1,std::min(width-1,int(width*ratio+.5)));partition(map,w,lo,cut,x,y,n,height);partition(map,w,cut,hi,x+n,y,width-n,height);}
 else{int n=std::max(1,std::min(height-1,int(height*ratio+.5)));partition(map,w,lo,cut,x,y,width,n);partition(map,w,cut,hi,x,y+n,width,height-n);}
}
// Printable, backward-safe SPM2 extension within the Blocks chart only.
// 9 colours x 4 border combinations (top/left), encoded A-Z then 0-9.
char tile_code(char color,bool left,bool top){
 const std::string palette="abcdef@~^",codes="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
 auto i=palette.find(color);return i==std::string::npos?' ':codes[i*4+size_t(left)+2*size_t(top)];
}
std::vector<uint8_t> render(const std::string& label,const std::vector<Item>& items,size_t page,size_t pages,bool partial,bool volume,uint64_t total,uint64_t used,uint64_t free,const std::string& error){
 std::vector<uint8_t> out={'S','P','M','2',1};
 uint64_t shown=0;for(auto&i:items)shown=add(shown,i.size);
 // Directories on this page are estimates. If sums overlap, show aggregate only.
 bool overlap=shown>used;std::vector<Weight> weights;
 if(!overlap)for(size_t i=0;i<items.size();i++)if(items[i].size)weights.push_back({char('a'+i),items[i].size});
 if(used>(overlap?0:shown))weights.push_back({'@',used-(overlap?0:shown)});
 if(volume){if(free)weights.push_back({'~',free});if(total>used&&total-used>free)weights.push_back({'^',total-used-free});}
 double denom=0;for(auto&w:weights)denom+=double(w.second);
 auto color=[&](double f){double t=f*denom;for(auto&w:weights){if(t<double(w.second))return w.first;t-=double(w.second);}return ' ';};
 Map map{};for(auto& r:map)r.fill(' ');
 auto ordered=weights;
 std::stable_sort(ordered.begin(),ordered.end(),[](const Weight& a,const Weight& b){return a.second>b.second;});
 if(!ordered.empty())partition(map,ordered,0,ordered.size(),0,0,36,8);
 for(int mode=0;mode<3;mode++){
  row(out,"!");row(out,std::string("  SPACE MAP / ")+(mode==0?"BLOCKS":mode==1?"RADIAL":"LIST"));
  row(out,"  "+safe(label));row(out,volume?"  CAPACITY: "+fmt(total):"  FOLDER TOTAL: "+std::string(partial?"EST ":"")+fmt(used));
  row(out,volume?"  USED: "+fmt(used)+" FREE: "+fmt(free):"  OTHER: "+fmt(used>=shown?used-shown:0));
  std::string page_text="  PAGE "+std::to_string(page+1)+" / "+std::to_string(pages);
  page_text.resize(20,' ');for(int i=0;i<18;i++)page_text+=denom>0?color((i+.5)/18):' ';row(out,page_text);
  for(int y=0;y<8;y++){
   std::string line(40,' ');
   if(mode==0){
    for(int x=0;x<36;x++){char k=map[y][x];line[x+2]=tile_code(k,x==0||map[y][x-1]!=k,y==0||map[y-1][x]!=k);}
   }else if(mode==1){
    // Colour assignments to the 8x8 ring; FPGA clips its outer and inner
    // edges at pixel resolution. Side labels remain regular text.
    for(int x=0;x<8;x++){
     double dx=x-3.5,dy=y-3.5,a=atan2(dx,-dy);if(a<0)a+=2*acos(-1);
     if(denom>0)line[x+16]=color(a/(2*acos(-1)));
    }
    auto put=[&](size_t x,const std::string& t){line.replace(x,std::min(t.size(),40-x),t.substr(0,40-x));};
    if(y==1){put(2,volume?"ALLOCATED":"FOLDER");put(27,volume?"AVAILABLE":"OTHER");}
    if(y==3){put(2,fmt(used));put(27,fmt(volume?free:(used>=shown?used-shown:0)));}
    if(y==5&&volume&&total){put(2,std::to_string(int(100.0*double(used)/double(total)+.5))+"% USED");}
   }else{
    if(y==0){line.replace(2,24,"FOLDER SHARE / ALLOCATED");}
    else if(y>=1&&y<=6&&size_t(y-1)<items.size()){
     size_t i=y-1;line[2]=char('a'+i);
     int n=denom>0?std::max(items[i].size?1:0,std::min(24,int(24*double(items[i].size)/denom+.5))):0;
     for(int x=0;x<n;x++)line[4+x]=char('a'+i);
     auto amount=fmt(items[i].size);line.replace(38-amount.size(),amount.size(),amount);
    }
   }
   row(out,line);
  }
  row(out,volume?"  @ OTHER USED ~ FREE ^ RESERVED":"  @ FILES / UNLISTED FOLDERS");
  for(size_t i=0;i<6;i++){if(i>=items.size()){row(out,"");continue;}char line[64];auto n=safe(items[i].name);snprintf(line,sizeof(line),"  %c %-21.21s %12s",overlap?'@':char('a'+i),n.c_str(),fmt(items[i].size).c_str());row(out,line);}
  row(out,!error.empty()?"  "+error:partial?"  PARTIAL SIZE / SCAN LIMIT":overlap?"  OVERLAP / TOTAL ONLY":"  READ ONLY / ESTIMATED SIZE");
  row(out,"  A OPEN  B BACK  SEL/NEXT START/PREV");row(out,"");
 }
 uint16_t sum=0;for(size_t i=4;i<out.size();i++)sum=uint16_t(sum+out[i]);out.push_back(sum&255);out.push_back(sum>>8);return out;
}
}
Session::Session(std::string root):root_(std::move(root)){}
std::vector<uint8_t> Session::request(uint8_t cmd){
 Fd root(open(root_.c_str(),flags));struct stat rst{};
 if(root.n<0||fstat(root.n,&rst)){visible_.clear();path_.clear();page_=0;root_seen_=false;return render("ROOT UNAVAILABLE",{},0,1,true,false,0,0,0,"ROOT UNAVAILABLE");}
 bool changed=root_seen_&&(root_dev_!=uint64_t(rst.st_dev)||root_ino_!=uint64_t(rst.st_ino));
 root_dev_=uint64_t(rst.st_dev);root_ino_=uint64_t(rst.st_ino);root_seen_=true;
 if(changed){path_.clear();visible_.clear();page_=0;cmd=0x80;}
 if(cmd==0x80){path_.clear();page_=0;}else if(cmd==0x81){if(!path_.empty()){page_=path_.back().parent_page;path_.pop_back();}else page_=0;}else if(cmd==0x83){++page_;}else if(cmd==0x84){if(page_)--page_;}
 else if(cmd>=0x90&&cmd<=0x95){size_t i=cmd-0x90;if(i<visible_.size()){auto folder=visible_[i];folder.parent_page=page_;path_.push_back(folder);page_=0;}}
 Fd current(openat(root.n,".",flags));if(current.n<0){visible_.clear();path_.clear();page_=0;return render("ROOT UNAVAILABLE",{},0,1,true,false,0,0,0,"ROOT UNAVAILABLE");}
 std::string error=changed?"ROOT CHANGED / RESET":"";size_t depth=0;
 for(auto& n:path_){Fd next(openat(current.n,n.name.c_str(),flags));struct stat st{};if(next.n<0||fstat(next.n,&st)||st.st_dev!=rst.st_dev||uint64_t(st.st_dev)!=n.dev||uint64_t(st.st_ino)!=n.ino){error="FOLDER DISAPPEARED / BACK";break;}current.reset(next.n);next.n=-1;++depth;}
 if(depth!=path_.size()){page_=path_[depth].parent_page;path_.resize(depth);}
 Fd scan(openat(current.n,".",flags));DIR* d=scan.n>=0?fdopendir(scan.n):nullptr;std::vector<Folder> names;bool partial=false;
 struct stat here{};uint64_t direct=0;Seen seen;
 if(fstat(current.n,&here)==0)direct=blocks(here);else partial=true;
 if(d){scan.n=-1;Budget listing;while(listing.next()){errno=0;auto* e=readdir(d);if(!e){if(errno)partial=true;break;}std::string n=e->d_name;if(n=="."||n=="..")continue;struct stat st{};if(fstatat(current.n,n.c_str(),&st,AT_SYMLINK_NOFOLLOW)){partial=true;continue;}if(st.st_dev!=rst.st_dev||S_ISLNK(st.st_mode))continue;if(S_ISDIR(st.st_mode))names.push_back({n,uint64_t(st.st_dev),uint64_t(st.st_ino)});else if(S_ISREG(st.st_mode))direct=add(direct,file_blocks(st,seen));}partial|=listing.partial;closedir(d);}else partial=true;
 std::sort(names.begin(),names.end(),[](const Folder& a,const Folder& b){return a.name<b.name;});size_t pages=std::max<size_t>(1,(names.size()+5)/6);if(page_>=pages)page_=pages-1;
 visible_.clear();std::vector<Item> items;Budget budget;
 struct statvfs v{};bool volume=path_.empty()&&!fstatvfs(current.n,&v);uint64_t total=0,used=direct,free=0;
 if(path_.empty()&&!volume)partial=true;
 auto measure=[&](size_t i){
  if(!budget.next())return uint64_t(0);
  Fd child(openat(current.n,names[i].name.c_str(),flags));struct stat st{};
  if(child.n<0||fstat(child.n,&st)||uint64_t(st.st_dev)!=names[i].dev||uint64_t(st.st_ino)!=names[i].ino){budget.partial=true;return uint64_t(0);}
  return walk(child.n,rst.st_dev,budget,0,seen);
 };
 const size_t first=page_*6,last=std::min(first+6,names.size());
 // Fixed alphabetical attribution across pages: direct files first, then
 // each immediate child in sorted order. At volume root only the prefix
 // through the current page is required (overall usage comes from statvfs).
 const size_t scan_end=volume?last:names.size();
 for(size_t i=0;i<scan_end;i++){
  uint64_t size=measure(i);
  if(i>=first&&i<last){visible_.push_back(names[i]);items.push_back({names[i].name,size});}
  if(!volume)used=add(used,size);
 }
 if(volume){total=uint64_t(v.f_blocks)*v.f_frsize;free=uint64_t(v.f_bavail)*v.f_frsize;used=total-uint64_t(v.f_bfree)*v.f_frsize;}
 else total=used;
 std::string label=path_.empty()?root_:path_.back().name;return render(label,items,page_,pages,partial||budget.partial,volume,total,used,free,error);
}
}
