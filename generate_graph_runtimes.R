# ============================================================
# Group Project 1: Generate graph algorithm runtime data
# Each row = one algorithm timed on one random graph
# Output: graph_runtimes.csv
# ============================================================

# install.packages(c("igraph", "microbenchmark"))   # run once if needed
library(igraph)
library(microbenchmark)

set.seed(2026)   # makes the random graphs reproducible

# ---- Experiment design ----
sizes       <- seq(500, 5000, by = 500)   # number of vertices: 10 sizes
graph_types <- c("Sparse", "Dense")
reps        <- 5                          # random graphs per size/type

# Edge probability: Sparse ~ 5 edges per vertex on average, Dense = 5% of all possible edges
edge_prob <- function(type, n) {
  if (type == "Sparse") 5 / n else 0.05
}

# The four algorithms (each takes a graph g and runs from vertex 1)
algorithms <- list(
  BFS      = function(g) bfs(g, root = 1),
  DFS      = function(g) dfs(g, root = 1),
  Dijkstra = function(g) distances(g, v = 1, algorithm = "dijkstra"),
  Prim     = function(g) mst(g, algorithm = "prim")
)

# ---- Run the experiment ----
results <- list()
run_id  <- 1

for (type in graph_types) {
  for (n in sizes) {
    for (r in 1:reps) {
      # Build a random graph and give each edge a random weight (needed for Dijkstra/Prim)
      g <- sample_gnp(n, p = edge_prob(type, n))
      E(g)$weight <- runif(ecount(g), min = 1, max = 10)

      for (alg in names(algorithms)) {
        # Run the algorithm 10 times and keep the median time (single runs are too noisy)
        timing <- microbenchmark(algorithms[[alg]](g), times = 10)
        runtime_ms <- median(timing$time) / 1e6   # nanoseconds -> milliseconds

        results[[run_id]] <- data.frame(
          run_id       = run_id,
          algorithm    = alg,
          graph_type   = type,
          num_vertices = n,
          num_edges    = ecount(g),
          runtime_ms   = runtime_ms
        )
        run_id <- run_id + 1
      }
    }
  }
  cat("Finished", type, "graphs\n")
}

data <- do.call(rbind, results)

# ---- Save and check ----
write.csv(data, "graph_runtimes.csv", row.names = FALSE)

cat("Rows:", nrow(data), "\n")
head(data)
summary(data)

# Record the machine this ran on (put this in your dataset description)
sessionInfo()
