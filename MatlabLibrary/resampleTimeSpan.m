function tNew = resampleTimeSpan(t0, tf, Dt, nPts)
%
%  tNew = resampleTimeSpan(t0, tf, Dt[, nPts])
%
%  Uniform time grid on [t0 tf], with a random reshuffling of the interior
%  samples of at most Dt/4. Adding this random jitter to the sampling time
%  improves the quality of the pseudoinversion used to learn the readout
%  weights (see fitLinearReadout).
%
%  nPts: number of grid points. Default ceil((tf-t0)/Dt)+1.
%
%  NOTE: callers may pass an nPts computed on a reference span shorter than
%  [t0 tf] (as done in the use-case scripts, where the transient makes the
%  actual span longer than the learning period). This quirk is preserved
%  on purpose, since it sets the effective sampling step of the learning
%  dataset.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Nov. 17, 2026 - Extracted from the use-case scripts.
% 

if nargin < 4
   nPts = ceil((tf-t0)/Dt)+1;
end

tNew = linspace(t0, tf, nPts);
tNew(2:end-1) = tNew(2:end-1) + (rand(1,numel(tNew)-2)-0.5)*Dt/2;

end % tNew = resampleTimeSpan(...)
