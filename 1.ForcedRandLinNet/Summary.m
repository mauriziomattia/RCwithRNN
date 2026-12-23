%% Second deterministic benchmark of the tutorial (Reports/3.Tutorial):
%  a dissipative random linear network of Ns = 8 units, forced by two
%  sinusoids at incommensurable frequencies (w2/w1 = golden ratio), of
%  which only M = 4 units are observed, replicated by a linear RNN (lRNN)
%  inferred with reservoir computing. In the augmented phase space
%  v = (y, z) (z: forcing oscillators) the observed system is linear and
%  autonomous, dv/dt = L v with Ns+4 poles, and the driven lRNN converges
%  to r = P v, with P solution of a Sylvester equation (sylvesterMap).
%  All the time evolutions are exact (matrix exponentials). Random seeds
%  are fixed (defaultForcedRandLinNet): results are reproducible.

%% 1. The inferred twin recovers all the Ns+4 poles and their residues:
%     ForcedRandLinNet_Twin.mat/.pdf.
ForcedRandLinNetTwin

%% 2. Dependence on the training sample (number of trials K, start of
%     learning Td, amplitude A0 of the transients):
%     SampleDependence.mat/.pdf.
SampleDependence

%% 3. Dependence on the lRNN parameters (N, tau, g, g/g_in):
%     ParameterDependence.mat/.pdf.
ParameterDependence

%% 4. "Seeing the invisible": hidden units and modal coordinates of the
%     observed system reconstructed from the reservoir driven by the
%     observables only: HiddenStateReconstruction.mat/.pdf.
HiddenStateReconstruction

%  Copyright 2026 Maurizio Mattia 
%  Version: 1.1 - Dec. 20, 2026 - Item 4 (HiddenStateReconstruction).
%     Previous version in OldVers/Summary_v0.m.
%  Version: 1.0 - Dec. 20, 2026 - First version.
