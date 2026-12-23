function Wout = fitLinearReadout(y, r, NoiseFrac)
%
%  Wout = fitLinearReadout(y, r[, NoiseFrac])
%
%  Least-squares fit of the linear readout Wout such that y ~= Wout*r.
%  r: units x samples matrix of network states (regressors).
%  y:  1 x samples vector of the target observable.
%  NoiseFrac: optional fraction of std(r(:)) of Gaussian noise added to
%     the regressors, to make the autonomous (closed-loop) dynamics more
%     robust (attractive). Default 0 (plain pseudoinversion).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.1 - Dec. 19, 2026 - Notation of the reports: JOut -> Wout,
%     Nu -> r (unchanged numerics). Previous version in
%     OldVers/fitLinearReadout_v0.m.
%  Version: 1.0 - Nov. 17, 2026 - Extracted from the use-case scripts.
% 

if nargin < 3
   NoiseFrac = 0;
end

if NoiseFrac > 0
   AddedNoise = NoiseFrac*std(r(:))*randn(size(r));
   Wout = y*pinv(r'+AddedNoise')';
else
   Wout = y*pinv(r')';
end

end % Wout = fitLinearReadout(...)
