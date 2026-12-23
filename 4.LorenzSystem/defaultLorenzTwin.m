function Def = defaultLorenzTwin()
%
%  Def = defaultLorenzTwin()
%
%  Default settings of the benchmark "Lorenz system replicated by a
%  nonlinear RNN driven by x(t) only" (4.LorenzSystem).
%
%  Def fields:
%   NetOpts: options of setTanhRNN (NetSize, Tau, StdWinter, StdBias) and
%      StdWin (input weights), see identifyLorenzTwin;
%   Proto: protocol of identifyLorenzTwin (Dt, Ttr, TL, TT, NoiseFrac;
%      X0 is set by the caller on the attractor);
%   LorPar: parameters of the Lorenz system (simulateLorenz);
%   T0: duration of the initial transient of the Lorenz system from
%      (1, 1, 1), after which its state X0 is on the attractor;
%   TMap: duration of the long simulation giving the reference tent map;
%   SeedNet: seed of the random generator for the network; NoR: number of
%      random networks of the robustness check.
%  The parameters were chosen among those giving a faithful twin (tent
%  map and equations of the Lorenz system) in 10 out of 10 random
%  networks, see LorenzTwin. The long learning period (150 time units,
%  about 200 oscillations) is needed for the readout of z to generalize:
%  with TL = 15 it overfits (error ~7% outside the learning period).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 22, 2026 - First version.
% 

Def.NetOpts = struct('NetSize', 300, 'Tau', 0.1, 'StdWinter', 0.9, 'StdBias', 0.3, 'StdWin', 0.03);
Def.Proto = struct('Dt', 0.01, 'Ttr', 4, 'TL', 150, 'TT', 100, 'NoiseFrac', 1e-3);
Def.LorPar = struct('sigma', 10, 'rho', 28, 'beta', 8/3);
Def.T0 = 50;
Def.TMap = 2000;
Def.SeedNet = 1;
Def.NoR = 10;

end % Def = defaultLorenzTwin()
