function Sys = setForcedRandLinNet(Options)
%
%  Sys = setForcedRandLinNet(Options)
%
%  Observed system of the second deterministic benchmark: a dissipative
%  linear network of Ns units with random couplings, driven by two
%  sinusoids at incommensurable frequencies,
%
%     TauS dy/dt = -y + J y + u1 a sin(w1 t) + u2 a sin(w2 t),
%
%  with J_ij ~ N(0, gS^2/Ns) and u1, u2 with i.i.d. N(0,1) entries. Only
%  the first M units are observed, x = y(1:M).
%  The system is written as an autonomous linear system in the augmented
%  phase space v = (y, z), with z = (sin w1 t, cos w1 t, sin w2 t,
%  cos w2 t) the state of the forcing oscillators:
%
%     dv/dt = L v,   L = [(J-I)/TauS  B; 0  Om],   x = C v,
%
%  with B = a*[u1 0 u2 0]/TauS and Om = blkdiag([0 w1; -w1 0], [0 w2; -w2 0]).
%  Its Ns+4 eigenvalues (poles of the Laplace transform of x) are those of
%  (J-I)/TauS (negative real parts for gS < 1) and +/- i w1, +/- i w2.
%
%  Options fields (all optional):
%   Ns (default 8): number of units of the observed network;
%   M (default 4): number of observed units (x = y(1:M));
%   TauS (default 1) [s]: time constant of the units;
%   gS (default 0.8): spectral radius of J (gS < 1, single stable fixed
%      point y = 0 without forcing);
%   w1 (default 0.5) [rad/s]: first forcing frequency;
%   w2 (default w1*(1+sqrt(5))/2) [rad/s]: second forcing frequency (golden
%      ratio, incommensurable with w1);
%   a (default 1): forcing amplitude (redundant with the input scale g_in
%      of the reservoir, hence fixed to 1).
%  Random draws (J, u1, u2) use the current state of the generator: set
%  rng before calling for reproducibility.
%
%  Sys fields: the options above, plus J, U = [u1 u2], L, C, Lambda
%  (eigenvalues of L), Q (right eigenvectors), Qinv (left eigenvectors, as
%  rows: Qinv*Q = I), z0 = [0 1 0 1]' (oscillators at phase 0).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

if nargin < 1, Options = struct(); end
if ~isfield(Options,'Ns'), Options.Ns = 8; end
if ~isfield(Options,'M'), Options.M = 4; end
if ~isfield(Options,'TauS'), Options.TauS = 1; end
if ~isfield(Options,'gS'), Options.gS = 0.8; end
if ~isfield(Options,'w1'), Options.w1 = 0.5; end
if ~isfield(Options,'w2'), Options.w2 = Options.w1*(1+sqrt(5))/2; end
if ~isfield(Options,'a'), Options.a = 1; end

Sys = Options;
Ns = Sys.Ns;

%% Random network and input vectors.
Sys.J = randn(Ns,Ns)*Sys.gS/sqrt(Ns);
Sys.U = randn(Ns,2);                        % u1, u2 with i.i.d. N(0,1) entries.

%% Augmented autonomous linear system v = (y, z).
B = Sys.a*[Sys.U(:,1) zeros(Ns,1) Sys.U(:,2) zeros(Ns,1)]/Sys.TauS;
Om = blkdiag([0 Sys.w1; -Sys.w1 0], [0 Sys.w2; -Sys.w2 0]);
Sys.L = [(Sys.J - eye(Ns))/Sys.TauS  B; zeros(4,Ns)  Om];
Sys.C = [eye(Sys.M) zeros(Sys.M, Ns-Sys.M+4)];
Sys.z0 = [0; 1; 0; 1];                      % z = (sin, cos, sin, cos) at t = 0.

%% Spectrum of the observed system.
[Sys.Lambda, Sys.Q, W] = eigBiorth(Sys.L);
Sys.Lambda = Sys.Lambda(:);
Sys.Qinv = W';                              % Rows: left eigenvectors.

end % Sys = setForcedRandLinNet(...)
