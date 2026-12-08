# Graph Algorithm Runtimes

Benchmark data on how graph size and density affect the runtime of four common graph algorithms: **BFS, DFS, Dijkstra, and Prim**. It was made for a statistics course project in October 2026.

## What's here

| File | Description |
|---|---|
| `generate_graph_runtimes.R` | Builds the random graphs, times each algorithm, and writes the CSV |
| `graph_runtimes.csv` | The dataset (400 rows) |

## How the data was made

- **Graphs:** random Erdős–Rényi graphs (`igraph::sample_gnp`) with 500 to 5,000 vertices, in steps of 500.
  - **Sparse:** about 5 edges per vertex on average (edge probability 5/n)
  - **Dense:** 5% of all possible edges (edge probability 0.05)
- **Design:** 10 sizes × 2 types × 5 graphs per combination = **100 graphs**. Edge weights are random in [1, 10].
- **Timing:** each graph is timed with all four algorithms, starting from vertex 1. Each algorithm runs 10 times with `microbenchmark`, and the median time is recorded.

## Variables

| Column | Type | Description |
|---|---|---|
| `run_id` | Identifier | One row per run; rows 1–4 are the same graph, rows 5–8 the next, and so on |
| `algorithm` | Categorical | BFS, DFS, Dijkstra, or Prim |
| `graph_type` | Categorical | Sparse or Dense |
| `num_vertices` | Quantitative | Number of vertices |
| `num_edges` | Quantitative | Number of edges |
| `runtime_ms` | Quantitative | Median runtime over 10 repeats, in milliseconds |

## Reproducing

```r
install.packages(c("igraph", "microbenchmark"))
source("generate_graph_runtimes.R")
```

`set.seed(2026)` makes the **graphs** reproducible with the same igraph version. The **runtimes** depend on your hardware and whatever else the machine is running, so your times will differ. The included CSV was generated on an Apple M2 Pro Mac with R and the `igraph` / `microbenchmark` packages.

## License

MIT. See `LICENSE`.
