function PCAData = estimateStateComplexity(Obs, PThreshold)
%
%  PCAData = estimateStateComplexity(Obs, PThreshold)
%
%  Estimate the complexity of the network activity space, i.e. a proxy of
%  the embedding dimension of the reservoir dynamics.
%  Obs: samples x units matrix of network states (e.g. rLP').
%  PThreshold: fraction of explained variance above which a PC is retained
%     for the estimate of the exponential decay of the variance.
%
%  PCAData fields:
%   p: PC explained variance normalized to sum to 1;
%   H: entropy of p, an estimate of the embedding dimension (ED);
%   ED: another estimate of ED, based on the exponential decay of the
%      variance explained (NaN if too few PCs above PThreshold).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.1 - Dec. 19, 2026 - Comment only: NuLP -> rLP (notation of
%     the reports). Previous version in OldVers/estimateStateComplexity_v0.m.
%  Version: 1.0 - Nov. 17, 2026 - Extracted from testSinusReconstrLRNN.m.
% 

[~,~,EVs] = pca(Obs);

p = EVs/sum(EVs);
H = -sum(p.*log(p)); % This an estimate of the embedding dimension (ED).

% Another estimate of ED based on the exponential decay of the variance explained.
ndx = find(p>PThreshold);
ED = nan;
if numel(ndx)>1
   pf = polyfit(ndx,log(p(ndx)),1);
   ED = -1/pf(1);
end

PCAData.p = p;
PCAData.H = H;
PCAData.ED = ED;

end % PCAData = estimateStateComplexity(...)
