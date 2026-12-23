%% Fourth benchmark of the tutorial (Reports/3.Tutorial): the Lorenz system
%  (sigma = 10, rho = 28, beta = 8/3), observed through x(t) only, is
%  replicated by a nonlinear RNN, tau dr/dt = -r + tanh(W r + Win x + b),
%  inferred with reservoir computing (as in the talk
%  Reports/Mattia_BRANDYschool_Sep2025_ReservComputIntro.pptx). Readouts of
%  x, y, z are learnt by linear regression, the loop is closed on the
%  readout of x, and the autonomous twin is tested on its forecast, its
%  attractor, the tent map of the maxima of zhat and the three Lorenz
%  equations evaluated on its readouts. The constant bias b breaks the odd
%  symmetry of tanh, needed to read out z (setTanhRNN). Random seeds are
%  fixed (defaultLorenzTwin): results are reproducible.

%% 1. The twin and its tests, robustness over 10 networks:
%     LorenzTwin.mat/.pdf (~1.5 min).
LorenzTwin

%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 22, 2026 - First version.
