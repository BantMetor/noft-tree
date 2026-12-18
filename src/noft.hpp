#pragma once
#include <algorithm>
#include <iostream>
#include <stdexcept>
#include <tuple>
#include <vector>
namespace noft {
using namespace std;
using I=long long;
struct Stat{
 I distance=0,cut=0,count=0,sum=0;
 Stat operator+(Stat b)const{return {distance+b.distance,cut+b.cut,count+b.count,sum+b.sum};}
 Stat operator-()const{return {-distance,-cut,-count,-sum};}
};
// Signed multiplicities at Euler boundaries. Zero entries are physically removed.
struct AVL{
 struct Node{I key,mass,total,loss; int l=0,r=0,h=1;};
 vector<Node> a{{0,0,0,0,0,0,0}};
 vector<int> spare;
 int make(I k,I v){
  int x;
  if(spare.empty()){x=a.size();a.push_back({});}
  else{x=spare.back();spare.pop_back();}
  a[x]={k,v,v,k*v}; return x;
 }
 int pull(int x){
  auto &p=a[x];auto &l=a[p.l],&r=a[p.r];
  p.h=max(l.h,r.h)+1;p.total=l.total+r.total+p.mass;
  p.loss=l.loss+r.loss+p.key*p.mass;return x;
 }
 int left(int x){int y=a[x].r;a[x].r=a[y].l;a[y].l=pull(x);return pull(y);}
 int right(int x){int y=a[x].l;a[x].l=a[y].r;a[y].r=pull(x);return pull(y);}
 int bal(int x){
  pull(x);int l=a[x].l,r=a[x].r;
  if(a[l].h>a[r].h+1){
   if(a[a[l].r].h>a[a[l].l].h)a[x].l=left(l);
   return right(x);
  }
  if(a[r].h>a[l].h+1){
   if(a[a[r].l].h>a[a[r].r].h)a[x].r=right(r);
   return left(x);
  }
  return x;
 }
 int add(int x,I k,I v){
  if(!x)return make(k,v);
  if(k<a[x].key)a[x].l=add(a[x].l,k,v);
  else if(k>a[x].key)a[x].r=add(a[x].r,k,v);
  else if(!(a[x].mass+=v)){
   if(!a[x].l||!a[x].r){spare.push_back(x);return a[x].l+a[x].r;}
   int y=a[x].r;while(a[y].l)y=a[y].l;
   a[x].key=a[y].key;a[x].mass=a[y].mass;
   a[x].r=add(a[x].r,a[y].key,-a[y].mass);
  }
  return bal(x);
 }
 Stat above(int x,I t)const{
  Stat s;
  while(x){
   auto &p=a[x];
   if(p.key<=t)x=p.r;
   else{auto &r=a[p.r];s.count+=p.mass+r.total;s.sum+=p.mass*p.key+r.loss;x=p.l;}
  }return s;
 }
};
struct Block{
 vector<I> bit; I total=0;int heavy=-1;
 void change(int i,I d){
  total+=d;for(++i;i<(int)bit.size();i+=i&-i)bit[i]+=d;
 }
 I pref(int i)const{I s=0;for(;i;i-=i&-i)s+=bit[i];return s;}
 Stat arc(int i,int j,I t)const{
  if(bit.size()==2)return {total,1};
  I x=abs(pref(i)-pref(j)),y=total-x,c=abs(i-j);
  if(x>y){swap(x,y);c=I(bit.size())-1-c;}
  return y-x>t?Stat{x,0,c,c*(y-x)}:Stat{x};
 }
};
struct Noft{
 int n;
 vector<I>w;
 vector<int> owner,slot,parent,dep,block,pos,sz,h,head,in,roots;
 vector<Block>b;
 vector<Stat> base;
 AVL av;
 Noft(int n,vector<tuple<int,int,I>> const& edges):n(n),w(edges.size()),owner(w.size(),-1),slot(w.size()),parent(n,-1),dep(n),block(n,-1),pos(n),sz(n,1),h(n,-1),head(n),in(n),roots(n+1),base(n+1){
  vector<vector<pair<int,int>>> g(n);
  for(int e=0;e<(int)w.size();e++){
   auto [u,v,c]=edges[e];g.at(u).push_back({v,e});g.at(v).push_back({u,e});w[e]=c;
   if(u==v||c<=0)throw invalid_argument("invalid edge");
  }
  vector<vector<int>> child(n);
  vector<int> par(n,-1),pe(n,-1),it(n),st{0},ord;
  par[0]=0;
  auto install=[&](int p,vector<pair<int,int>> path,int back){
   int id=b.size();b.emplace_back();b.back().bit.resize(path.size()+1+(back>=0));
   int i=0;
   auto put=[&](int e){
    if(owner[e]!=-1)throw invalid_argument("overlapping cycles");
    owner[e]=id;slot[e]=i;b.back().change(i++,w[e]);
   };
   for(auto [v,e]:path){put(e);parent[v]=p;child[p].push_back(v);block[v]=id;pos[v]=i;}
   if(back>=0)put(back);
  };
  // An active ancestor closes a cycle. Its tree edges become a star.
  vector<bool> done(n);
  while(!st.empty()){
   int u=st.back();
   if(it[u]==(int)g[u].size()){done[u]=true;st.pop_back();continue;}
   auto [v,e]=g[u][it[u]++];
   if(e==pe[u]||done[v])continue;
   if(par[v]==-1){par[v]=u;pe[v]=e;st.push_back(v);}
   else{
    vector<pair<int,int>> path;
    for(int z=u;z!=v;z=par[z])path.push_back({z,pe[z]});
    reverse(path.begin(),path.end());install(v,path,e);
   }
  }
  for(int v=1;v<n;v++){
   if(pe[v]<0)throw invalid_argument("disconnected");
   if(owner[pe[v]]<0)install(par[v],{{v,pe[v]}},-1);
  }
  st={0};
  while(!st.empty()){
   int u=st.back();st.pop_back();ord.push_back(u);in[u]=ord.size();
   for(int v:child[u]){dep[v]=dep[u]+1;st.push_back(v);}
  }
  for(int i=n-1;i;i--){
   int v=ord[i],p=parent[v];sz[p]+=sz[v];
   if(h[p]<0||sz[h[p]]<sz[v])h[p]=v;
  }
  // Bound live keys even when signed cancellations disappear after an update.
  size_t cap=1;
  for(int v:h)if(v>=0 && b[block[v]].bit.size()>2)
   for(int start:{in[v],in[v]+sz[v]})
    for(int i=start;i<=n;i+=i&-i)++cap;
  av.a.reserve(cap);av.spare.reserve(cap);
  for(int v:ord)if(v){
   int p=parent[v];head[v]=v;
   if(h[p]==v){head[v]=head[p];b[block[v]].heavy=v;record(v,1);}
  }
 }
 Stat local(int v,I t)const{return b[block[v]].arc(0,pos[v],t);}
 void record(int v,int sign){
  Stat s=local(v,0);
  auto event=[&](int i,int d){
   for(;i<=n;i+=i&-i){
    base[i].distance+=s.distance*d;base[i].cut+=s.cut*d;
    if(s.count)roots[i]=av.add(roots[i],s.sum/s.count,d*s.count);
   }
  };
  event(in[v],sign);event(in[v]+sz[v],-sign);
 }
 void update(int e,I value){
  auto &c=b.at(owner.at(e));if(value<=0)throw invalid_argument("weight");
  if(c.heavy>=0)record(c.heavy,-1);
  c.change(slot[e],value-w[e]);w[e]=value;
  if(c.heavy>=0)record(c.heavy,1);
 }
 Stat prefix(int v,I t)const{
  Stat s;
  for(int i=in[v];i;i-=i&-i)s=s+base[i]+av.above(roots[i],t);
  while(head[v]){s=s+local(head[v],t);v=parent[head[v]];}
  return s;
 }
 Stat query(int u,int v,I t)const{
  if(t<0)throw invalid_argument("threshold");
  int x=u,y=v,l=-1,r=-1;
  while(head[x]!=head[y]){
   if(dep[head[x]]>=dep[head[y]]){l=head[x];x=parent[l];}
   else{r=head[y];y=parent[r];}
  }
  int p=dep[x]<dep[y]?x:y;
  if(x!=p)l=h[p];
  if(y!=p)r=h[p];
  Stat a=prefix(p,t),s=prefix(u,t)+prefix(v,t)+(-a)+(-a);
  if(u!=p&&v!=p&&block[l]==block[r])
   s=s+(-local(l,t))+(-local(r,t))+b[block[l]].arc(pos[l],pos[r],t);
  return s;
 }
};
} // namespace noft
