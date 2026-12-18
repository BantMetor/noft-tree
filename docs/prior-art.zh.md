# 相关工作与查新边界


[Replacement paths 和距离敏感性预言机](https://drops.dagstuhl.de/storage/00lipics/lipics-vol132-icalp2019/LIPIcs.ICALP.2019.12/LIPIcs.ICALP.2019.12.pdf)研究避开故障后的距离。[Most Vital Edges](https://www.lamsade.dauphine.fr/~bazgan/Papers/ciac15.pdf)研究破坏效果最大化。本问题对所有单边故障按增量阈值聚合。[仙人掌网络最远点查询](https://people.scs.carleton.ca/~michiel/cactusgraphs.pdf)也利用了环的局部结构。[He、Munro、Zhou](https://web.cs.dal.ca/~mhe/publications/isaac14_dynamicpath.pdf)研究带权树上动态路径计数。直接把每个环出口都变成带键树节点，会使一次改权触发线性多个键的变动。第 3 节处理这个障碍。

相关的可靠性问题见 [Distance-Constraint Reachability](https://bolinding.github.io/papers/vldb11reachability.pdf)。第 5 节讨论二进制长度、固定故障基数和三角形链这一组合。已有研究可能覆盖部分或全部结论，尤其要继续核查随机最短路分布、受限网络可靠性和有界树宽动态图上的聚合查询。未作首创声明。



|名称与检索来源|研究对象|
|---|---|
|[珂朵莉树](https://www.luogu.com/article/34x2fonu)|序列等值段的切分、区间赋值和遍历|
|[奈芙莲树](https://www.luogu.com.cn/article/0p9p9meu)|按 P3934 笔记的用法，差分树状数组和扩展欧拉定理求区间幂塔|
|[艾瑟雅树](https://github.com/BantMetor/ithea-tree)|动态模幂塔的精确截断和尾部判别|
|[兰朵露可树](https://github.com/BantMetor/rhantolk-tree)|区间重标号后的互异字符窗口计数|
|诺夫特树|动态图距离与单边失效的绕行分布|


下界使用 [Larsen 的动态二维加权计数结果](https://cs.au.dk/~larsen/papers/cell_dyn_range.pdf)。归约依赖增量和，不能直接用于只返回边数的接口。
