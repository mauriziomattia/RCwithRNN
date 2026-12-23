function NetSelf = setClosedLoopRNN(Net, Wout, RemoveNoise)
%
%  NetSelf = setClosedLoopRNN(Net, Wout[, RemoveNoise])
%
%  Builds the closed-loop network (a.k.a. the "digital twin") by folding
%  the learnt readout into the recurrent matrix:
%     W_closed_loop = W + Win*Wout,
%  while the original open-loop matrix is preserved in WOpen.
%  RemoveNoise (default true): remove the endogenous noise, if any, to
%  test the autonomous dynamics.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.1 - Dec. 19, 2026 - Notation of the reports: J -> W,
%     JExt -> Win, JOut -> Wout, JOpen -> WOpen (unchanged numerics).
%     Previous version in OldVers/setClosedLoopRNN_v0.m.
%  Version: 1.0 - Nov. 17, 2026 - Extracted from the use-case scripts.
% 

if nargin < 3
   RemoveNoise = true;
end

NetSelf = Net;
NetSelf.CParam.WOpen = NetSelf.CParam.W; % Save the open-loop synaptic matrix.
NetSelf.CParam.W = Net.CParam.W + Net.CParam.Win*Wout;

if RemoveNoise
   NetSelf.Noise = []; % Remove endogenous noise, if any.
end

end % NetSelf = setClosedLoopRNN(...)
