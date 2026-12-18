#set document(title:"Tail aggregation of replacement distances in edge-reweighted cacti",author:"BantMetor")
#set math.equation(numbering: "(1)")
#set page(paper:"a4",margin:(x:25mm,y:23mm),footer:context [#text(8pt,fill:rgb("#516174"))[NOFT / RESEARCH DRAFT 01] #h(1fr) #counter(page).display()])
#set text(font:("Libertinus Serif","Microsoft YaHei"),size:11pt,lang:"en")
#set par(justify:true,leading:0.65em)
#set heading(numbering:"1.1")
#show heading: set text(fill:rgb("#16485b"))
#align(center)[
#text(18pt,weight:"bold")[Tail aggregation of replacement distances#linebreak()in edge-reweighted cacti]
#linebreak()
Noft Tree · BantMetor · Research draft 01
]

*Abstract.* Which single-edge failures force a detour longer than a given budget? On a fixed cactus with positive integer lengths we maintain both the number of such failures and their total finite distance increase. We store one heavy transition per entrance and evaluate the remaining transitions at query time. The index uses $O(n log n)$ words and takes $O(log^2 n)$ worst-case time per operation. Even a chain of triangles encodes weighted dominance sums. We also show counting hardness when the number of simultaneous failures is part of the input.

= Queries
Let $d$ be the distance between the queried vertices in a connected simple undirected cactus. Each edge belongs to at most one simple cycle. Write $d_e$ for the distance after deleting edge $e$ alone. For $T >= 0$ define
$ A(T) = {e : d + T < d_e < infinity}, quad C(T)=abs(A(T)), quad S(T)=sum_(e in A(T)) (d_e - d). $
Return $d$, the number $D$ of disconnecting failures, $C(T)$ and $S(T)$. An update replaces one edge length. Polynomially bounded integer lengths allow constant-word sums with logarithmic word size. With $m>D$ the expected distance under uniform single failure conditional on connectivity is $d+S(0)/(m-D)$. The excess above budget summed over connected outcomes is $S(T)-T C(T)$.

Take a triangle with sides 1, 2 and 7, followed by a bridge of length 5. Travel between the endpoints of the side of length 7 and then cross the bridge. The distance is 8. Either short-arc failure adds 4. The answers at thresholds 3 and 4 are respectively (8,1,2,8) and (8,1,0,0). Shortening the long side to 2 gives (7,1,1,1) at threshold zero.

= Context
#link("https://drops.dagstuhl.de/storage/00lipics/lipics-vol132-icalp2019/LIPIcs.ICALP.2019.12/LIPIcs.ICALP.2019.12.pdf")[Replacement paths and distance sensitivity oracles] address distances avoiding failures. #link("https://www.lamsade.dauphine.fr/~bazgan/Papers/ciac15.pdf")[Most vital edges] concerns extremal damage. We aggregate the tail over physical edges. Related techniques include #link("https://people.scs.carleton.ca/~michiel/cactusgraphs.pdf")[cactus network queries] and #link("https://web.cs.dal.ca/~mhe/publications/isaac14_dynamicpath.pdf")[dynamic tree path counting]. Materializing one key per cycle exit can change linearly many keys on a single update. The next section avoids this cost. Overlap with #link("https://bolinding.github.io/papers/vldb11reachability.pdf")[distance-constrained reachability] and other reliability problems requires further investigation.

= The Noft Tree
*Lemma 1.* Each bridge on the block route contributes its length and one disconnecting event. For a cycle let $x <= y$ be its two port-to-port arc lengths and let $c$ count edges on the shorter arc. Add distance $x$ and, if $x<y$, place mass $c$ at key $g=y-x$.

*Proof.* A simple path cannot leave and reenter the block route without revisiting an articulation vertex. Positive lengths permit a simple shortest path. Arc choices are independent. Only deleting a shorter-arc edge forces the longer arc, and a tie leaves an intact shortest arc. Different blocks have disjoint edge sets. Thus mass and first moment above the threshold give the two finite tail statistics.

*Rooted representation.* Root at vertex zero. Replace each block by a star from its entrance to every other vertex of the block, recording the block identifier on each child. DFS back edges close edge-disjoint tree paths, so listing all cycles and retaining the remaining bridges takes linear time. Store a Fenwick tree of lengths around each cycle, starting at its entrance. Two prefix sums and the port positions recover both lengths and edge counts by subtraction and complementation in $O(log n)$ time.

*Lemma 2.* Cache only the transition to a largest-subtree child of each vertex. A length change affects at most one cached transition. Each root path omits at most $floor(log_2 n)$ transitions.

*Proof.* All exits of a block have one parent and each edge belongs to one block. Every uncached child has at most half its parent’s subtree size.

*Index.* In DFS order add the cached transition at the start of its child subtree and subtract it just past the end. Omit events beyond the last vertex. An outer Fenwick tree stores these signed events. Each bucket holds signed distance and bridge totals and an AVL tree keyed by positive gaps. Store signed mass at each key and subtree totals of mass and first moment. Delete zero masses. Use key comparisons and right-subtree sums for strict suffix queries, since signed masses need not define ranks.

A prefix at vertex $v$ selects exactly the cached transitions covering it. Jump from $v$ to its heavy-chain head, evaluate the incoming light transition directly and continue at its parent until reaching the root chain. Call the resulting tuple $P(v)$. Remove the affected cached record before changing its block and insert the recomputed record afterwards.

*Lemma 3.* For $p="LCA"(s,t)$ start with $P(s)+P(t)-2P(p)$. If neither endpoint equals $p$ and the first children $a,b$ toward the endpoints share a block, replace both entrance transitions by the single transition from $a$ to $b$ around that cycle.

*Proof.* Common prefixes cancel. Below the fork only the first two transitions can share a block, since each block has one entrance. In that case the actual route crosses the block once between the two exits. The repaired expression follows from Lemma 1. Chain-head jumps identify the last light child on each side. A remaining step on the same chain uses the heavy child.

*Theorem 1.* Construction takes $O(n log^2 n)$ time and $O(n log n)$ words. Updates and queries take $O(log^2 n)$ worst-case time.

Each cached transition creates at most two events in logarithmically many buckets each. Each bucket operation costs logarithmic time. Lemma 2 bounds direct light evaluations, and the fork repair uses constantly many arc queries. Preallocate one AVL slot per possible cycle-event copy and recycle deleted slots. Removing old events before inserting new ones respects this bound even when signed cancellations disappear.

= A lower bound for the tail sum
*Theorem 2.* With deterministic cell probes, logarithmic word size and worst-case polylogarithmic update time, querying $S(T)$ alone requires $Omega((log N / log log N)^2)$ worst-case probes on an $N$-vertex triangle chain. The source is fixed and each variable edge increases at most once.

*Proof.* Apply #link("https://cs.au.dk/~larsen/papers/cell_dyn_range.pdf")[Larsen’s dynamic weighted dominance bound, Section 4]. For $h$ insertions use coordinates from zero to $h-1$, nonnegative weights $w<=W$ with polynomial $W>=1$, and $B=h W+1$. Arrange $h$ groups of $h$ triangles in series. Insertion $i$ of $(x,y,w)$ uses slot $i$ in group $x$. Initially the direct edge has length 2 and the bypass consists of two unit edges. Increase the second bypass length to $1+B(h-y)+w$. Only the direct edge now contributes a positive gap, namely $B(h-y)+w$.

For a dominance query $(a,b)$ stop at the end of group $a$ and set $T=B(h-1-b)+W$. Points with $y>b$ contribute at most this gap and are excluded. For $y<=b$ the gap is at least $B(h-b)>T$. Taking the answer modulo $B$ recovers the requested weight sum without wraparound. The graph has $N=2h^2+1$ vertices, so logarithms change only by a constant factor. Fixed initial contents can be XORed away by address in the cell-probe model. Local arithmetic is free. This proves the claim. Padding the chain beyond the queried prefix accommodates other sizes.

The reduction uses the first moment. It gives no matching lower bound for counts alone. The upper and lower bounds still differ by a squared iterated logarithm.

= Simultaneous failures
Let $F(k,T)$ count sets of exactly $k$ failed edges keeping the terminals connected with increase at most $T$. Set it to zero for negative thresholds.

*Theorem 3.* For binary positive integer lengths and variable $k$, computing $F$ is #raw("#P")-complete under polynomial-time Turing reductions even on triangle chains.

*Proof.* Guess the failure vector and verify cardinality and distance. For positive counting Subset Sum with entries $a_i$ and target $t$, discard trivial out-of-range targets. Set $L=1+sum_i a_i$. Use a direct edge of length 2 and bypass lengths 1 and $1+L+a_i$ in triangle $i$. For connected outcomes with failed direct edges indexed by $J$, the increase is $abs(J)L+sum_(i in J) a_i$. The low part is below $L$. An increase of $k L+t$ forces exactly $k$ direct failures, exhausting the budget. Thus summing
$ F(k,k L+t)-F(k,k L+t-1) $
over all cardinalities recovers the number of solutions.

For completeness, reduce counting 3-SAT to this starting problem with one decimal digit per variable and clause. Each variable has two numbers, one per assignment, with a 1 in its variable digit and counts of satisfied literal occurrences in the clause digits. Add two slack numbers per clause with digits 1 and 2 there. Target variable digits are 1 and clause digits 4. No carries occur. Each satisfied clause has a unique completion and unsatisfied clauses have none.

For a cycle with arc edge counts $c,r$ in increasing length order and gap $g$, the connected generating factor is
$ (1+z)^r + ((1+z)^c - 1) q^g . $
The first term keeps the shorter arc intact. The second breaks it while preserving the other. Ties use a fixed order. Route bridges must survive and each off-route edge contributes $1+z$. Multiplying and truncating at degrees $k,T$ gives a pseudopolynomial algorithm. Fixed cardinality also permits polynomial enumeration.

= Validation
On 400 shuffled cacti of up to 26 vertices, 8,964 updates and 17,036 queries agreed with repeated Dijkstra runs deleting each edge separately. We checked 10,164 dominance queries and enumerated failure sets on chains of up to six triangles.

With MinGW GCC 16.2 at #raw("-O2") on an Intel i5-1035G1, each input had 100,001 vertices and 50,000 operations including 16,667 updates. Medians cover three processes including construction and I/O, excluding input generation.
#include "table.typ"

Large runs check output line counts only. No optimized baseline or peak memory comparison was made. This draft has not been peer reviewed.
