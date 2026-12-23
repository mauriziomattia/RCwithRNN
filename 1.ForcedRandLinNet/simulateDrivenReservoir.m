function [t, V, R] = simulateDrivenReservoir(Sys, Net, v0, r0, t)
%
%  [t, V, R] = simulateDrivenReservoir(Sys, Net, v0, r0, t)
%
%  Exact time evolution of the observed linear system dv/dt = L v (see
%  setForcedRandLinNet) and of the linear RNN (reservoir) driven by its
%  observables x = C v,
%
%     tau dr/dt = -r + W r + Win x,
%
%  sampled on the uniform time grid t. Since the joint system (v, r) is
%  linear and autonomous, it is propagated with the matrix exponential of
%  its generator (no integration error: the poles of the continuous-time
%  dynamics are not biased by the numerical scheme).
%
%  Sys: observed system (setForcedRandLinNet); Net: linear RNN
%  (setLinearRNN, with Net.CParam.Win set); v0, r0: initial states at
%  t(1); t: uniform time grid [s].
%  V: (Ns+4) x numel(t) states of the observed system; R: N x numel(t)
%  states of the reservoir.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

Tau = mean(Net.MParam.Tau);
D = size(Sys.L,1);
N = Net.N;
A = [Sys.L  zeros(D,N); Net.CParam.Win*Sys.C/Tau  (Net.CParam.W - eye(N))/Tau];
dt = t(2) - t(1);
E = expm(A*dt);                             % Exact one-step propagator.

S = zeros(D+N, numel(t));
S(:,1) = [v0(:); r0(:)];
for k = 2:numel(t)
   S(:,k) = E*S(:,k-1);
end
V = S(1:D,:);
R = S(D+1:end,:);

end % [t, V, R] = simulateDrivenReservoir(...)
