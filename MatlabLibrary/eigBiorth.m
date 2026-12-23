function [L, V, W] = eigBiorth(M)
%
%  [L, V, W] = eigBiorth(M)
%
%  Eigensystem of the square matrix M with right (V) and left (W)
%  eigenvectors normalized to be biorthonormal, i.e., W'*V = I.
%  L is the vector of eigenvalues, i.e., the diagonal of D = V^-1*M*V.
%
%  NOTE: here W denotes the left eigenvectors, not the synaptic matrix
%  Net.CParam.W of the RNN (which is typically the input matrix M).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.1 - Dec. 19, 2026 - Input argument renamed J -> M, since W
%     now names the synaptic matrix of the RNN (unchanged numerics).
%     Previous version in OldVers/eigBiorth_v0.m.
%  Version: 1.0 - Nov. 17, 2026 - Extracted from the use-case scripts.
% 

[V,D,W] = eig(M);
NF = W'*V;
W = W*inv(NF)';             % To make the left (W) and right (V) eigenvector orthonormal.
L = D(1:size(M,1)+1:end);   % Vector of eigenvalues.

end % [L, V, W] = eigBiorth(...)
