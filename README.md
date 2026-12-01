# AutoDock Vina: precomputing the potential table index

A course project that profiles [AutoDock Vina](https://github.com/ccsb-scripps/AutoDock-Vina), identifies avoidable work in its largest hotspot and removes it, while keeping the docking output unchanged.

This is **not** the official AutoDock Vina repository. It is based on upstream commit `bb64e5e` (`v1.2.7-29-gbb64e5e`).

## The problem

In the profile of a docking run, `eval_interacting_pairs_deriv` takes 53% of the CPU cycles. For every pair of atoms within the cutoff, it looks up a table of precomputed potentials, and each lookup computes the position of that table again from the two atom types:

```cpp
sz index_permissive(sz i, sz j) const {
    return m_data.index_permissive(m_type[i], m_type[j]);
}   // (a < b) ? a + b*(b+1)/2 : b + a*(a+1)/2
```

This costs three memory loads, a data-dependent branch and some integer arithmetic. The result never changes for a given pair of atoms.

## Two versions

| Version | Commit | Idea |
| --- | --- | --- |
| Baseline | `bfdc70e` | Upstream source code |
| Version 1 | `0998264` | Precompute an atom-by-atom matrix of table indices |
| Version 2 (final) | `fb855fe` | Store the table index inside each interacting pair |

Version 2 is the code on the `main` branch. To see its source changes:

```bash
git diff bfdc70e main -- src
```

## Results

Docking with seed 125 and exhaustiveness 32 on an AMD Ryzen AI 9 365 (Ubuntu 22.04 on WSL2, g++ 11.4.0, Boost 1.74). Values are means of `perf stat` user-space counts: five runs per version for instructions, branches and cycles, and three for the L1 data cache. Changes are relative to the baseline.

| Metric | Version 1 | Version 2 |
| --- | ---: | ---: |
| Instructions | -2.4% | **-3.7%** |
| Branches | -8.1% | -8.1% |
| Branch misses | +14.6% | +8.1% |
| L1d loads | +1.5% | **-1.4%** |
| L1d load misses | +8.5% | -0.9% |
| Cycles | +0.4% | **-1.9%** |

- **Output:** in all 24 benchmark runs, the output file was byte-for-byte identical to the baseline output (best affinity -0.4175 kcal/mol).
- **Version 1** executed fewer instructions but did not save cycles. Its lookup still needed three loads, and L1 misses increased, probably because of the additional matrix.
- **Version 2** used fewer cycles than the baseline in each of the five rounds (0.6% to 3.8% less).
- **No reliable wall-time improvement was demonstrated.** The clock frequency varied between runs, and the two groups of runs disagree on the sign of the time difference.
- **Open question:** branch misses increased in both versions although fewer branches were executed. The cause was not identified.

The raw `perf stat` outputs are in [benchmarks/results](benchmarks/results). In their file names, `optimized` is Version 1 and `optimized2` is Version 2.

## Build (Linux)

Install the dependencies (Ubuntu):

```bash
sudo apt install -y g++ make libboost-system-dev libboost-thread-dev libboost-serialization-dev libboost-filesystem-dev libboost-program-options-dev
```

Build the three versions, starting from the repository folder with no uncommitted changes. The executables are placed in `../bin`:

```bash
mkdir -p ../bin
for pair in baseline:bfdc70e v1:0998264 v2:fb855fe; do
  git checkout -q ${pair#*:}
  make -C build/linux/release clean
  make -C build/linux/release -j
  cp build/linux/release/vina ../bin/vina_${pair%:*}
done
git checkout -q main
```

## Run and benchmark

The input files are not included in this repository. A single docking run, from the folder that contains them:

```bash
vina --receptor receptor.pdbqt --ligand 1iep_ligand.pdbqt --config receptor.box.txt --seed 125 --exhaustiveness 32 --out out.pdbqt
```

The benchmark needs `perf` (package `linux-tools-generic`) and Python 3. It takes the input folder, a new folder for the results and the executables, with the baseline first. From the repository folder:

```bash
bash benchmarks/benchmark.sh <input_folder> <results_folder> ../bin/vina_baseline ../bin/vina_v1 ../bin/vina_v2
python3 benchmarks/summarize.py <results_folder>
```

It checks every output against a reference produced by the first executable. With three versions it takes about 30 minutes; keep the machine plugged in and idle. To summarize the published measurements:

```bash
python3 benchmarks/summarize.py benchmarks/results
```

## License

AutoDock Vina is distributed under the Apache License, Version 2.0 (see [LICENSE](LICENSE)). Modified source files carry a notice at the top. The original project's README follows.

---

AutoDock Vina: Docking and virtual screening program
----------------------------------------------------

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![PyPI version fury.io](https://img.shields.io/badge/version-1.2.5-green.svg)](https://pypi.python.org/pypi/ansicolortags/)
[![Documentation Status](https://readthedocs.org/projects/autodock-vina/badge/?version=latest)](https://autodock-vina.readthedocs.io/en/latest/?badge=latest)
[![Downloads](https://static.pepy.tech/personalized-badge/vina?period=total&units=international_system&left_color=grey&right_color=green&left_text=Downloads)](https://pepy.tech/project/vina)

**AutoDock Vina** is one of the **fastest** and **most widely used** **open-source** docking engines. It is a turnkey computational docking program that is based on a simple scoring function and rapid gradient-optimization conformational search. It was originally designed and implemented by Dr. Oleg Trott in the Molecular Graphics Lab, and it is now being maintained and develop by the Forli Lab at The Scripps Research Institute.

* AutoDock4.2 and Vina scoring functions
* Support of simultaneous docking of multiple ligands and batch mode for virtual screening
* Support of macrocycle molecules
* Hydrated docking protocol
* Can write and load external AutoDock maps
* Python bindings for Python 3 (Linux and Mac)

AutoDock Vina is distributed under the Apache License, Version 2.0.

## Documentation

The installation instructions, documentation and tutorials can be found on [readthedocs.org](https://autodock-vina.readthedocs.io/en/latest/).

## Citations
* [J. Eberhardt, D. Santos-Martins, A. F. Tillack, and S. Forli. (2021). AutoDock Vina 1.2.0: New Docking Methods, Expanded Force Field, and Python Bindings. Journal of Chemical Information and Modeling.](https://pubs.acs.org/doi/10.1021/acs.jcim.1c00203) 
* [O. Trott and A. J. Olson. (2010). AutoDock Vina: improving the speed and accuracy of docking with a new scoring function, efficient optimization, and multithreading. Journal of computational chemistry, 31(2), 455-461.](https://onlinelibrary.wiley.com/doi/10.1002/jcc.21334)
