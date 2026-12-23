function P = sylvesterMap(Sys, Net)
%
%  P = sylvesterMap(Sys, Net)
%
%  Linear map r = P v from the state v of the observed linear system
%  (dv/dt = L v, observables x = C v, see setForcedRandLinNet) to the
%  state r of the linear RNN driven by x (tau dr/dt = -r + W r + Win x),
%  invariant under the joint dynamics. Requiring d(P v)/dt = dr/dt for
%  all v gives the Sylvester equation
%
%     (W - I) P - tau P L = - Win C,
%
%  which has a unique solution if the spectra of (W-I)/tau and L are
%  disjoint. The deviation r - P v obeys tau d(r-Pv)/dt = (W-I)(r-Pv),
%  i.e. it fades with the reservoir modes (echo state property).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

Tau = mean(Net.MParam.Tau);
% MATLAB sylvester(A,B,C) solves A*X + X*B = C.
P = sylvester(Net.CParam.W - eye(Net.N), -Tau*Sys.L, -Net.CParam.Win*Sys.C);

end % P = sylvesterMap(...)
