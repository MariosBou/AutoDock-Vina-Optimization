# AutoDock Vina optimization

A course project that profiles [AutoDock Vina](https://github.com/ccsb-scripps/AutoDock-Vina), identifies a performance bottleneck and optimizes it, while keeping the docking scores unchanged.

This is not the official AutoDock Vina repository. It is based on upstream commit `bb64e5e` (`v1.2.7-29-gbb64e5e`).

## Branches

| Branch | Contents |
| --- | --- |
| `main` | Baseline: upstream source code, plus this README and the `.gitignore` |
| `optimization` | The modified source code |

To see the source changes:

```bash
git diff main optimization -- src build
```

## Build (Linux)

Install the dependencies (Ubuntu):

```bash
sudo apt install -y g++ make libboost-system-dev libboost-thread-dev libboost-serialization-dev libboost-filesystem-dev libboost-program-options-dev
```

Compile:

```bash
cd build/linux/release
make -j
```

The executable is `build/linux/release/vina`. Run `make clean` before rebuilding after switching branches.

## Run

The input files are not included in this repository. From the folder that contains them:

```bash
vina --receptor receptor.pdbqt --ligand 1iep_ligand.pdbqt --config receptor.box.txt --seed 125 --exhaustiveness 32
```

## Results

Work in progress.

## License

AutoDock Vina is distributed under the Apache License, Version 2.0 (see [LICENSE](LICENSE)). The original project's README follows.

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
