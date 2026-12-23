function Perf = reconstrPerformance(y, yHat)
%
%  Perf = reconstrPerformance(y, yHat)
%
%  Performance of a reconstruction yHat w.r.t. the target stream y.
%  Perf.RMSE:     root-mean-square error, norm(y-yHat)/sqrt(numel(y));
%  Perf.NormRMSE: RMSE as a percentage of std(y).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Nov. 17, 2026 - Extracted from the use-case scripts.
% 

Perf.RMSE = norm(y-yHat)/sqrt(numel(y));
Perf.NormRMSE = Perf.RMSE/std(y)*100.;

end % Perf = reconstrPerformance(...)
