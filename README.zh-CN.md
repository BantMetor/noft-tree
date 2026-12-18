# Noft Tree · 诺夫特树

[中文论文](papers/zh.pdf) · [English paper](papers/en.pdf) · [English README](README.md) · [C++17 实现](src/noft.hpp)

如果逐条尝试删除一条边，哪些故障会让路程增加超过预算？诺夫特树支持仙人掌图上的单边改权和任意两点查询，返回原距离、断路边数、增量严格超过阈值的有限绕行边数及其增量和。

三角形的边长为 1、2、7，后接长度 5 的桥。经过两条短边再过桥，原距离为 8。失去任一短边都会多走 4，失去桥会断路。阈值为 3 时答案为 **8 1 2 8**，阈值为 4 时答案为 **8 1 0 0**。

## 论文

**动态仙人掌图上的单边故障尾部统计**

*重转移缓存、加权支配计数与同时失效*

| 语言 | 阅读 | Typst 源码 |
|---|---|---|
| 中文 | [PDF](papers/zh.pdf) | [zh.typ](papers/zh.typ) |
| English | [PDF](papers/en.pdf) | [en.typ](papers/en.typ) |

研究草稿尚未经过同行评审。参见[相关工作与查新边界](docs/prior-art.zh.md)。

- **动态索引**。每个入口只缓存一条重转移。预处理时间为 $O(n\log^2 n)$，空间为 $O(n\log n)$ 字，改权与查询的最坏时间均为 $O(\log^2 n)$。
- **查询下界**。在确定性 cell-probe 模型、对数位字长和最坏多对数更新时间下，尾部增量和查询需要 $\Omega((\log n/\log\log n)^2)$ 次最坏探测。该归约依赖增量和。
- **多边故障**。二进制长度、故障数量作为输入时，精确统计连通且增量在预算内的固定基数故障集为 #P 完全问题，采用多项式时间图灵归约。程序实现单故障版本。

## 相关数据结构
|名称与检索来源|研究对象|
|---|---|
|[珂朵莉树](https://www.luogu.com/article/34x2fonu)|序列等值段的切分、区间赋值和遍历|
|[奈芙莲树](https://www.luogu.com.cn/article/0p9p9meu)|按 P3934 笔记的用法，差分树状数组和扩展欧拉定理求区间幂塔|
|[艾瑟雅树](https://github.com/BantMetor/ithea-tree)|动态模幂塔的精确截断和尾部判别|
|[兰朵露可树](https://github.com/BantMetor/rhantolk-tree)|区间重标号后的互异字符窗口计数|
|诺夫特树|动态图距离与单边失效的绕行分布|



## 运行样例

~~~sh
g++ -std=c++17 -O2 src/noft.cpp -o noft
./noft < tests/example.in
~~~

每组首行 n m q，接着 m 行 u v w，最后 q 行操作，允许多组直到 EOF。点和边从 0 编号，边号按输入顺序。图须为连通简单仙人掌，边长为正整数。U e w 将边 e 的长度设为 w。Q s t T 查询两点与非负阈值。假想故障不会保留。各项中间和应在有符号 64 位范围内。参见[样例输出](tests/example.out)。

## 复现实验

测试和基准需要 Python 3.10+ 与 GCC。重建论文另需 Python 包 typst 和微软雅黑字体。

~~~sh
python reproduce.py
python reproduce.py --bench
python reproduce.py --pdf
~~~

输出写入 build 目录。论文使用[归档表格](papers/table.typ)，复跑不会覆盖归档数据。

| 目录 | 内容 |
|---|---|
| [src](src) | 头文件和命令行程序 |
| [tests](tests) | 样例、逐边删除最短路对拍与归约验证 |
| [benchmarks](benchmarks) | 四种图族，各运行三次 |
| [results](results) | [对拍](results/fullcheck.txt)、[归约](results/theory.txt)与[原始耗时](results/stress.txt) |

本机 100,001 个点、50,000 次操作的各图族耗时中位数在 0.204 至 1.241 秒之间，包含建树和读写。大图只核对输出行数，尚未与其他索引比较性能。
