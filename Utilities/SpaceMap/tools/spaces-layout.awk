function row(s){printf "%-40.40s",s; n++}
function fmt(k){if(k>=1048576)return sprintf("%.1f GIB",k/1048576);if(k>=1024)return sprintf("%.1f MIB",k/1024);return sprintf("%.0f KIB",k)}
# Binary rectangular partition: area approximates allocated size on a tile grid.
function tile(lo,hi,x,y,w,h,   i,j,k,s,left,target,cut,best,delta,err){
 if(w<1||h<1||lo>hi)return
 if(lo==hi||w*h==1){for(i=y;i<y+h;i++)for(j=x;j<x+w;j++)grid[i,j]=key[lo];return}
 s=0;for(i=lo;i<=hi;i++)s+=weight[i];left=0;best=s+1;k=lo
 for(i=lo;i<hi;i++){left+=weight[i];err=left-s/2;if(err<0)err=-err;if(err<best){best=err;k=i;target=left/s}}
 if((w>=h&&w>1)||h==1){cut=int(w*target+0.5);if(cut<1)cut=1;if(cut>=w)cut=w-1;tile(lo,k,x,y,cut,h);tile(k+1,hi,x+cut,y,w-cut,h)}
 else {cut=int(h*target+0.5);if(cut<1)cut=1;if(cut>=h)cut=h-1;tile(lo,k,x,y,w,cut);tile(k+1,hi,x,y+cut,w,h-cut)}
}
function add(k,w){if(w>0){m++;key[m]=k;weight[m]=w;}}
NR<=6{split($0,a,"\t");size[NR]=a[1]+0;name[NR]=a[2];sum+=size[NR];num=NR}
END{
 row("");row("  SPACE MAP 0.2 / " toupper(mode));row((folder?"  FOLDER: ":"  VOLUME: ") substr(label,1,30));
 row((folder?"  FOLDER SIZE: ":"  CAPACITY: ") fmt(total));row(folder?"  ALLOCATED SPACE":("  USED: " fmt(used) " / " sprintf("%.0f%%",100*used/total)));row(folder?("  VIEW: " toupper(mode)):("  AVAILABLE: " fmt(free)));
 colors="abcdef"; if(sum>used){overlap=1;sum=0;}
 if(!overlap)for(i=1;i<=num;i++)add(substr(colors,i,1),size[i]);
 add("@",used-sum);add("~",free);add("^",total-used-free);
 if(mode=="list"){
  row("  DIRECTORY LIST / ALLOCATED SIZE"); for(i=1;i<=num;i++)row(sprintf("  %s %-21.21s %12s",overlap?"@":substr(colors,i,1),name[i],fmt(size[i])));
  while(n<14)row("");
 }else if(mode=="radial"){
  pi=atan2(0,-1); all=0;for(i=1;i<=m;i++)all+=weight[i];
  for(y=0;y<8;y++){s="  ";for(x=0;x<36;x++){
   dx=(x-17.5)/13.5;dy=(y-3.5)/3.9;r=dx*dx+dy*dy;k=" ";
   if(r<=1&&r>=0.15){angle=atan2(dx,-dy);if(angle<0)angle+=2*pi;target=all*angle/(2*pi);c=0;for(i=1;i<=m;i++){c+=weight[i];if(target<c){k=key[i];break}}}
   s=s k}row(s)}
 }else{tile(1,m,0,0,36,8);for(y=0;y<8;y++){s="  ";for(x=0;x<36;x++)s=s grid[y,x];row(s)}}
 row("  @ OTHER USED ~ FREE ^ RESERVED");
 if(mode!="list")for(i=1;i<=num;i++)row(sprintf("  %s %-21.21s %12s",overlap?"@":substr(colors,i,1),name[i],fmt(size[i])));
 while(n<21)row("");
 row(overlap?"  OVERLAP / TOTAL ONLY":errors?"  PARTIAL SCAN / CHECK PERMISSIONS":"  ESTIMATED FOLDER SHARES / READ ONLY");
 row("  LEFT/RIGHT VIEW   UP/DOWN FOLDER");row("");
 if(n!=24)exit 2
}
