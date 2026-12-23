# Replicating dynamical systems with recurrent neural networks

Teaching material on reservoir computing with recurrent neural networks
(RNNs) used as data-driven "digital twins" of dynamical systems: a tutorial
(Part I) and the MATLAB code that produces all its results and figures.

Author: Maurizio Mattia (Istituto Superiore di Sanità, Rome), 2026.

## Contents

| Folder | Content |
|---|---|
| `Tutorial/` | The tutorial (`Tutorial_RCwithRNN.pdf`, LaTeX source, bibliography and figures). |
| `MatlabLibrary/` | Shared functions: linear RNN, integration of the dynamics, readout regression, closed loop, Laplace-transform poles and residues, figure layout. |
| `0.HarmonicOscil/` | Sect. 3 of the tutorial: a harmonic oscillator observed through its position, replicated by a linear RNN. |
| `1.ForcedRandLinNet/` | Sect. 4: a partially observed random linear network forced by two sinusoids; Sylvester equation, reservoir as a state observer, hidden-state reconstruction. |
| `4.LorenzSystem/` | Sect. 5: the chaotic Lorenz system observed through x(t) only, replicated by an RNN with tanh units; attractor, tent map and Lorenz equations checked on the twin. |

Each code folder contains its scripts and the figures they produce (`.pdf`).

## Running the code

Requirements: MATLAB (developed with R2026a). `1.ForcedRandLinNet/ForcedRandLinNetTwin.m`
uses `periodogram` and `hann` (Signal Processing Toolbox); in older MATLAB
releases `prctile`, used by some scripts, requires the Statistics and
Machine Learning Toolbox.

Each folder has an entry script `Summary.m`, to be run from the folder
itself, e.g.

```matlab
cd 1.ForcedRandLinNet
Summary
```

The scripts add `../MatlabLibrary` to the MATLAB path by themselves.

- `0.HarmonicOscil/Summary.m` runs the simulation, the analyses and
  `TutorialFigures.m`, which composes the four figures of Sect. 3 from the
  saved workspace `NetStateInputAndParams.mat` (created by the run). No
  random seed is set: numbers change slightly from run to run.
- `1.ForcedRandLinNet/Summary.m` (about 2.5 minutes) and
  `4.LorenzSystem/Summary.m` (about 2.5 minutes) use fixed random seeds:
  their results are reproducible.

The `.mat` result files are not included: they are recreated by the scripts.

## Compiling the tutorial

From `Tutorial/`:

```
pdflatex Tutorial_RCwithRNN
bibtex Tutorial_RCwithRNN
pdflatex Tutorial_RCwithRNN
pdflatex Tutorial_RCwithRNN
```

Figures are printed by MATLAB at their final size and are included without
rescaling. The companion note on the multivariate Ornstein–Uhlenbeck process
mentioned in the outlook of the tutorial is not part of this repository.

## License

This material (code, tutorial and figures) is licensed under the
[Creative Commons Attribution-ShareAlike 4.0 International License](https://creativecommons.org/licenses/by-sa/4.0/)
(CC BY-SA 4.0); see [`LICENSE`](LICENSE). Copyright 2026 Maurizio Mattia.
