function Res = identifyLorenzTwin(NetOpts, Proto)
%
%  Res = identifyLorenzTwin(NetOpts, Proto)
%
%  Reservoir computing with a nonlinear RNN (setTanhRNN),
%
%     tau dr/dt = -r + tanh(W r + Win x + b),
%
%  driven by the variable x(t) only of the Lorenz system (simulateLorenz).
%  Protocol: the network starts from r = 0 at t = -Ttr (transient,
%  discarded) and is driven up to the end of the learning period [0, TL];
%  three linear readouts are learnt on the learning samples
%  (fitLinearReadout): Wout(1,:) for x, the input variable, and Wout(2:3,:)
%  for y and z, which are never provided as input (reservoir observer,
%  Lu et al., Chaos 2017). The loop is then closed on the readout of x
%  only, W -> W + Win*Wout(1,:) (setClosedLoopRNN), and the autonomous
%  network (the digital twin) evolves for TT from the state at the end of
%  learning; its readouts xhat, yhat, zhat are compared with the Lorenz
%  system. Integration: ode45 (RNNDynamics) with RelTol 1e-6, AbsTol 1e-9;
%  the input x(t) is interpolated by cubic splines on a fine grid.
%
%  NetOpts: options of setTanhRNN (NetSize, Tau, StdWinter, StdBias) plus
%     StdWin, std of the input weights (Win = StdWin*randn(N,1)).
%  Proto fields: Dt (sampling step), Ttr, TL, TT (transient, learning and
%     test durations), NoiseFrac (regularization noise of
%     fitLinearReadout), X0 (initial state of the Lorenz system, on the
%     attractor), LorPar (parameters of simulateLorenz, optional),
%     NoiseFracYZ (optional: regularization of the readouts of y, z, fitted
%     separately from that of x), CenterTargets (default false: if true the readouts are learnt on
%     X - <X>, <X> being added back), DrivenTest (default false: if true
%     the driven network is also continued over the test phase, giving
%     Res.XTPdrvhat, readout errors only).
%  Random draws (W, b, Win, regularization noise) use the current state
%  of the generator.
%
%  Res fields:
%   Net (open-loop RNN, Win = input weights), NetSelf (twin), Wout (3 x N),
%      XMean (means added to the readouts, zero if not CenterTargets);
%   tLP, XLP, XLPhat: learning samples, Lorenz states and readouts;
%   NormRMSELP: relative RMSE [%] of the three readouts on learning;
%   tTP, XTP, XTPhat, rTP: test phase time, Lorenz states (same initial
%      state), twin readouts and states;
%   TValid: time from the end of learning at which the twin forecast of x
%      deviates from x by more than 40% of std(x).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 22, 2026 - First version.
% 

if ~isfield(Proto,'LorPar'), Proto.LorPar = struct(); end
if ~isfield(Proto,'CenterTargets'), Proto.CenterTargets = false; end
if ~isfield(Proto,'DrivenTest'), Proto.DrivenTest = false; end
Dt = Proto.Dt;
opts = odeset('RelTol', 1e-6, 'AbsTol', 1e-9);

%% The Lorenz system, sampled finely for the spline interpolation of x(t).
DtFine = Dt/10;
tL = 0:DtFine:(Proto.Ttr + Proto.TL + Proto.TT + 2*Dt);
[tL, XL] = simulateLorenz(tL, Proto.X0, Proto.LorPar);
tL = tL - Proto.Ttr;                        % t = 0: beginning of learning.
xSpline = griddedInterpolant(tL, XL(1,:), 'spline');

%% The nonlinear RNN, driven by x(t) and by the constant bias channel.
Net = setTanhRNN(NetOpts);
Win = NetOpts.StdWin*randn(Net.N, 1);
NetDrv = Net;
NetDrv.CParam.Win = [Win Net.Bias];         % Bias as a constant input.
xIn = {@(t) xSpline(t), @(t) 1};
NetDrv.t = -Proto.Ttr;
NetDrv.r = zeros(Net.N, 1);
[t, r, NetDrv] = RNNDynamics(NetDrv, -Proto.Ttr:Dt:(Proto.TL + Dt/2), xIn, opts);

%% Learning: readouts of x, y, z.
ndxLP = find(t >= -Dt/2);
tLP = t(ndxLP);
rLP = r(:,ndxLP);
XLP = interp1(tL, XL', tLP, 'spline')';
if Proto.CenterTargets                      % Read out X - <X>, then add <X> back.
   XMean = mean(XLP, 2);
else
   XMean = zeros(3, 1);
end
if isfield(Proto,'NoiseFracYZ')             % Own regularization for the hidden y, z.
   Wout = [fitLinearReadout(XLP(1,:) - XMean(1), rLP, Proto.NoiseFrac); ...
           fitLinearReadout(XLP(2:3,:) - XMean(2:3), rLP, Proto.NoiseFracYZ)];
else
   Wout = fitLinearReadout(XLP - XMean, rLP, Proto.NoiseFrac);
end
XLPhat = Wout*rLP + XMean;
NormRMSELP = zeros(3,1);
for k = 1:3
   P = reconstrPerformance(XLP(k,:), XLPhat(k,:));
   NormRMSELP(k) = P.NormRMSE;
end

%% Closing the loop on the readout of x: the digital twin.
Net.CParam.Win = Win;
NetSelf = setClosedLoopRNN(Net, Wout(1,:));
NetSelf.MParam.hIn = Net.Bias + Win*XMean(1);  % Autonomous network: bias (and <x>) as hIn.
NetSelf.t = NetDrv.t;
NetSelf.r = NetDrv.r;
[tTP, rTP] = RNNDynamics(NetSelf, NetSelf.t + (0:Dt:Proto.TT), [], opts);
XTPhat = Wout*rTP + XMean;
XTP = interp1(tL, XL', tTP, 'spline')';
ErrX = abs(XTPhat(1,:) - XTP(1,:))/std(XLP(1,:));
iFail = find(ErrX > 0.4, 1);
if isempty(iFail)
   TValid = Proto.TT;
else
   TValid = tTP(iFail) - tTP(1);
end

%% Optional: driven (open-loop) continuation over the test phase, to
%  separate the readout errors from those of the closed-loop dynamics.
if Proto.DrivenTest
   [~, rDrv] = RNNDynamics(NetDrv, NetDrv.t + (0:Dt:Proto.TT), xIn, opts);
   Res.XTPdrvhat = Wout*rDrv + XMean;
end

%% Results.
Res.Net = Net;  Res.NetSelf = NetSelf;  Res.Wout = Wout;  Res.XMean = XMean;
Res.tLP = tLP;  Res.XLP = XLP;  Res.XLPhat = XLPhat;  Res.NormRMSELP = NormRMSELP;
Res.tTP = tTP;  Res.XTP = XTP;  Res.XTPhat = XTPhat;  Res.rTP = rTP;
Res.TValid = TValid;

end % Res = identifyLorenzTwin(...)
