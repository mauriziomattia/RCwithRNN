function InvLT = invStLT(LTJ, Poles, t)
%
%  InvLT = invStLT(LTJ, Poles, t)
%
%  Inverse spatiotemporal Laplace transform (stLT) of the output of the
%  closed-loop linear RNN, from its residues LTJ and poles (see
%  stLTResidues):
%
%     InvLT(d,k) = sum_n LTJ(d,n) * exp(Poles(n)*t(k)).
%
%  LTJ:   outputs x modes matrix of residues.
%  Poles: vector of poles (one per mode).
%  t:     vector of times [s] elapsed from the initial state X0 used to
%         compute LTJ.
%  InvLT: outputs x numel(t) complex matrix. Its real part reproduces the
%         autonomous readout; its imaginary part vanishes (up to roundoff)
%         when the complete, conjugate-symmetric spectrum is summed.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 19, 2026 - Extracted (vectorized) from
%     3.rsfMRIReconstruction/SanityCheck.m.
% 

InvLT = LTJ * exp(Poles(:)*t(:).');

end % InvLT = invStLT(...)
