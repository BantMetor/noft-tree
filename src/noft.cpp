#include "noft.hpp"
using namespace noft;
int main(){
 ios::sync_with_stdio(false);cin.tie(nullptr);
 int n,m,q;
 while(cin>>n>>m>>q){
  vector<tuple<int,int,I>> edges(m);
  for(auto &[u,v,w]:edges)cin>>u>>v>>w;
  Noft tree(n,edges);
  while(q--){
   char op;int x,y;I z;cin>>op>>x;
   if(op=='U'){cin>>z;tree.update(x,z);}
   else{cin>>y>>z;auto s=tree.query(x,y,z);
    cout<<s.distance<<' '<<s.cut<<' '<<s.count<<' '<<s.sum<<'\n';}
  }
 }
}
