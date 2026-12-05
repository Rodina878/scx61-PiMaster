# scx61-pimaster-montecarlo
# Pi Masters — Distributed Monte Carlo Estimation of π with Dynamic Load Balancing

## Team
* Rahma Mosaad Ibrahim (Team Leader) — `Rahma236`
* Rodina Abd El-Ghaffar Mohamed Soliman — ``Rodina878``
* Omnia Ali Mohamed Mahmoud Shaqran — `@oaly967-hue`
* Omnia Magdy Taha Mohamed — `omnia-magdy`
* Heba Mahmoud Ahmed Mohamed — `TBD`
* Rawda Ahmed Mohamed Saber — `Rawda-Ahmed2`
* **Course:** SCx61 Distributed Computing, BFCAI Benha University, Fall 2026

## The Problem
Estimating pi and multi-dimensional integrals via Monte Carlo simulation requires generating and evaluating millions of random points. Running on a single process takes longer as sample size grows, and static work splitting across cluster nodes suffers from **stragglers**—where one slow node forces faster nodes to wait.

## Our Extension
**Dynamic Load Balancing using Master-Worker (`MPI.ANY_SOURCE`) to Handle Stragglers:**
Rank 0 acts as a Master that sends small sample batches dynamically to whichever worker finishes first using `Send` and `Recv` with `MPI.ANY_SOURCE`, instead of static equal division. We will intentionally slow down one node and compare total runtime and batch counts per node between static and dynamic scheduling.

## Quick Start (Baseline)
docker compose up -d
python3 src/serial/pi_serial.py
