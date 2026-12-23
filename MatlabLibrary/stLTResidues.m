function [L, Poles, LTJ, V, W] = stLTResidues(WClosed, Wout, X0, Tau)
%
%  [L, Poles, LTJ, V, W] = stLTResidues(WClosed, Wout, X0, Tau)
%
%  Elements of the spatiotemporal Laplace Transform (stLT) of the output
%  stream reconstructed by the linear RNN in closed-loop configuration
%  (Di Antonio et al., Adv Sci 2026). The autonomous closed-loop dynamics
%  Tau dr/dt = -r + WClosed*r, started from r(0) = X0, has solution
%
%     r(t) = sum_n V(:,n) * exp(Poles(n)*t) * (W(:,n)'*X0),
%
%  with W'*V = I, so that the readout y(t) = Wout*r(t) is the sum of modes
%
%     y(t) = sum_n LTJ(:,n) * exp(Poles(n)*t),
%     LTJ(:,n) = (Wout*V(:,n)) * (W(:,n)'*X0),
%
%  i.e. LTJ(:,n) is the residue of the Laplace transform of y at the pole
%  Poles(n) (see invStLT for the inverse transform).
%
%  WClosed: closed-loop synaptic matrix, W + Win*Wout.
%  Wout:    learnt readout weights (outputs x units).
%  X0:      units x 1 initial state of the transformed stream (e.g. the
%           network state at the end of the learning period, i.e. at the
%           beginning of the autonomous test). If X0 has several columns
%           and Wout a single row, LTJ has one row per column of X0
%           (residues of the streams starting from each state).
%  Tau:     single-unit decay constant used to map the eigenvalues of
%           WClosed onto the poles of the stLT, Poles = (L-1)/Tau.
%
%  Outputs:
%   L: vector of eigenvalues of WClosed (biorthonormal eigenvectors V, W;
%      here W is the matrix of left eigenvectors, see eigBiorth);
%   Poles: poles of the stLT;
%   LTJ: outputs x modes matrix of residues of the stLT, weighting the
%        contribution of each pole/mode to each output.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 2.0 - Dec. 19, 2026 - Residues computed as in the published
%     decomposition (3.rsfMRIReconstruction/ResiduesAndPolesLRNN_ClosedLoop.m):
%     LTJ = (Wout*V) .* (W'*X0).', i.e. readout projected on the right
%     eigenvectors and initial state on the (conjugate) left ones. The
%     previous version paired them the other way round, (Wout*W).*(X0'*V).
%     Previous version in OldVers/stLTResidues_v1.m.
%  Version: 1.1 - Dec. 19, 2026 - Notation of the reports: JClosed ->
%     WClosed, JOut -> Wout (unchanged numerics). Previous version in
%     OldVers/stLTResidues_v0.m.
%  Version: 1.0 - Nov. 17, 2026 - Extracted from the use-case scripts.
% 

[L, V, W] = eigBiorth(WClosed);
Poles = (L-1)/Tau;

rLTJ = W'*X0;          % Projections of the initial state on the left eigenvectors.
lLTJ = Wout*V;         % Projections of the readout on the right eigenvectors.
LTJ = lLTJ.*rLTJ.';    % Residues. Remember: .' transpose; ' transpose and complex conjugate.

end % [L, Poles, LTJ, V, W] = stLTResidues(...)
