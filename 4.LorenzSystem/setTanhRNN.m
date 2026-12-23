function Net = setTanhRNN(Options)
%
%  Net = setTanhRNN(Options)
%
%  Nonlinear RNN with the "typical" gain function of reservoir computing,
%
%     tau dr/dt = -r + tanh(W r + Win x + b),
%
%  built on setLinearRNN (MatlabLibrary: random Gaussian W with spectral
%  radius StdWinter, same random draws) by replacing the gain function
%  Net.Phi with tanh. The constant bias b (std Options.StdBias, default 0)
%  breaks the odd symmetry of tanh: without it, the state of a network
%  driven by x(t) is an odd function of the input history, and even
%  observables (e.g. z of the Lorenz system, invariant under x -> -x,
%  y -> -y) cannot be read out linearly. Since RNNDynamics overwrites
%  Net.MParam.hIn with Win*x when an input is given, the bias is stored in
%  Net.Bias and must be fed as an additional constant input channel (see
%  identifyLorenzTwin); in the autonomous (closed-loop) network it is
%  Net.MParam.hIn.
%
%  Options: those of setLinearRNN (NetSize, Tau, StdWinter, ...) plus
%     StdBias. Random draws: setLinearRNN first, then the bias.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 22, 2026 - First version.
% 

if ~isfield(Options,'StdBias'), Options.StdBias = 0; end
Options.NoiseSD = 0;
Net = setLinearRNN(Options);
Net.Bias = Options.StdBias*randn(Net.N, 1);
Net.Phi = @(r, Net) tanh(Net.CParam.W*r + Net.MParam.hIn);

end % Net = setTanhRNN(...)
