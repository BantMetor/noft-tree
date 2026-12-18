# Noft Tree · 诺夫特树

[English paper](papers/en.pdf) · [中文论文](papers/zh.pdf) · [中文说明](README.zh-CN.md) · [C++17 implementation](src/noft.hpp)

How many single-edge failures force a detour longer than a given budget? The **Noft Tree** maintains a cactus under edge-length updates. For any two vertices it returns the original distance, the number of disconnecting failures, the number of finite detours above budget and their total distance increase.

Take a triangle with sides 1, 2 and 7 followed by a bridge of length 5. The shortest route costs 8. Either short-arc failure adds 4, while losing the bridge disconnects the terminals. At budget 3 the query returns **8 1 2 8**. At budget 4 it returns **8 1 0 0**.

## Paper

**Tail aggregation of replacement distances in edge-reweighted cacti**

*Heavy transitions, weighted dominance and simultaneous failures*

| Language | Read | Typst source |
|---|---|---|
| English | [PDF](papers/en.pdf) | [en.typ](papers/en.typ) |
| 中文 | [PDF](papers/zh.pdf) | [zh.typ](papers/zh.typ) |

This research draft has not been peer reviewed. The [prior-work notes in Chinese](docs/prior-art.zh.md) describe related problems and the limits of the novelty search.

- **Dynamic index.** Cache one heavy transition per entrance. Construction takes $O(n\log^2 n)$ time and $O(n\log n)$ words. Updates and queries take $O(\log^2 n)$ worst-case time.
- **Lower bound.** Weighted dominance reduces to tail sums on a triangle chain. With logarithmic words and worst-case polylogarithmic updates, deterministic cell-probe queries require $\Omega((\log n/\log\log n)^2)$ worst-case probes. The reduction uses the sum.
- **Multiple failures.** Counting connected outcomes within budget for a specified number of simultaneous failures is #P-complete under polynomial-time Turing reductions for binary lengths and variable failure count. The code implements single failures.

## Related data structures

[Chtholly Tree](https://www.luogu.com/article/34x2fonu) maintains equal-value runs. [Nephren Tree](https://www.luogu.com.cn/article/0p9p9meu) and [Ithea Tree](https://github.com/BantMetor/ithea-tree) address modular towers. [Rhantolk Tree](https://github.com/BantMetor/rhantolk-tree) counts distinct-symbol windows. Noft studies distances on a fixed graph.

## Run the example

~~~sh
g++ -std=c++17 -O2 src/noft.cpp -o noft
./noft < tests/example.in
~~~

Each case starts with n m q, followed by m edges u v w and q operations. Use zero-based vertex and input edge IDs. Supply a connected simple cactus with positive integer lengths. U e w replaces one length. Q s t T uses a nonnegative threshold and a strict comparison. Each hypothetical deletion starts from the current intact graph. See [expected output](tests/example.out). Keep intermediate sums within signed 64-bit range.

## Reproduce the results

Python 3.10+ and GCC suffice for tests and benchmarks. PDF builds use the Python package typst and Microsoft YaHei.

~~~sh
python reproduce.py
python reproduce.py --bench
python reproduce.py --pdf
~~~

Outputs go to the ignored build directory. Papers use the archived [table](papers/table.typ).

| Location | Contents |
|---|---|
| [src](src) | Header and command-line driver |
| [tests](tests) | Example, repeated Dijkstra comparisons and reduction checks |
| [benchmarks](benchmarks) | Four graph families with three runs each |
| [results](results) | [Differential checks](results/fullcheck.txt), [reductions](results/theory.txt) and [timings](results/stress.txt) |

On one machine, median elapsed time ranged from 0.204 to 1.241 seconds for 100,001 vertices and 50,000 operations including construction and I/O. Large runs check output length only. No speed comparison against other indexes is claimed.
