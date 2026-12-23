function Def = defaultForcedRandLinNet()
%
%  Def = defaultForcedRandLinNet()
%
%  Default settings of the benchmark "forced random linear network"
%  (second deterministic benchmark of Reports/3.Tutorial), shared by
%  ForcedRandLinNetTwin, SampleDependence and ParameterDependence.
%
%  Def fields:
%   SysOpts: options of setForcedRandLinNet (observed system);
%   NetOpts: options of the linear RNN (setLinearRNN) plus StdWin;
%   Proto: protocol of identifyTwin (without the sample y0);
%   K, A0: number of trials and std of the initial states of the sample,
%      y0 = A0*randn(Ns,K) (the forced response has amplitude ~1);
%   SeedSys, SeedNet, SeedSample: seeds of the random generator for the
%      observed system, the reservoir and the sample.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

Def.SysOpts = struct('Ns', 8, 'M', 4, 'TauS', 1, 'gS', 0.8, 'w1', 0.5, 'a', 1);
Def.NetOpts = struct('NetSize', 200, 'Tau', 0.03, 'StdWinter', 0.8, 'StdWin', 0.1);
Def.Proto = struct('Dt', 0.01, 'Td', 4, 'TL', 6, 'TT', 20, 'NoiseFrac', 1e-12);
Def.K = 16;
Def.A0 = 10;
Def.SeedSys = 1;
Def.SeedNet = 2;
Def.SeedSample = 3;

end % Def = defaultForcedRandLinNet()
