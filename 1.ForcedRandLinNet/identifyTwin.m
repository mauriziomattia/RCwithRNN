function Res = identifyTwin(Sys, NetOpts, Proto)
%
%  Res = identifyTwin(Sys, NetOpts, Proto)
%
%  Infers a linear RNN (lRNN) replicating the observables x = C v of the
%  observed linear system Sys (see setForcedRandLinNet), with the reservoir
%  computing approach of Part I of the tutorial (Reports/3.Tutorial), and
%  compares the poles and residues of the Laplace transform of the
%  closed-loop lRNN (the digital twin) with the exact ones of the observed
%  system.
%
%  Protocol (the "sample" of the observed dynamics): K trials, each
%  starting at t = 0 with the observed system in v0 = (Proto.y0(:,k), z0)
%  and the reservoir in r = 0. In each trial the first Td seconds are
%  discarded (the reservoir forgets its initial mismatch r - P v, see
%  sylvesterMap) and the samples in [Td, Td+TL] are pooled to learn the
%  readout (fitLinearReadout). The loop is then closed and the twin evolves
%  autonomously for TT, starting from the reservoir state at the end of
%  the learning period of trial 1 (test phase). Time evolutions are exact
%  (simulateDrivenReservoir).
%
%  NetOpts: options of setLinearRNN (NetSize, Tau, StdWinter, ...) plus
%     StdWin, standard deviation of the input weights (Win = StdWin*randn).
%     Random draws use the current state of the generator.
%  Proto fields: y0 (Ns x K initial states of the K trials), Dt (sampling
%     step [s]), Td, TL, TT (start of learning, learning and test
%     durations [s], per trial), NoiseFrac (regularization noise of
%     fitLinearReadout, fraction of std(r)).
%
%  Res fields:
%   Net, Wout, P (Sylvester map, see sylvesterMap);
%   t, X, R, V: time, observables, reservoir and system states of trial 1
%      (learning period);
%   Poles, LTJ: poles and residues of the twin, residues computed from
%      the reservoir state at t0 = Td of trial 1 (beginning of learning);
%   ResTrue: exact residues of x at t0, (C*Q).*(Qinv*v(t0)).';
%   Match: index of the twin pole matched to each exact pole (matchpairs
%      on the distance in the complex plane);
%   PoleErr: |sigma_match - lambda|/|lambda| per exact pole (Inf if
%      unmatched, i.e. if N < Ns+4);
%   ResErr: |LTJ(:,match) - ResTrue|/|ResTrue| per exact pole (2-norm
%      over the observables);
%   ResErrTot: same, Frobenius norm over all the exact poles (finite also
%      if some exact residues vanish, e.g. without transients);
%   tAll, RAll, VAll, XAll: whole trial 1 (from t = 0 to the end of test);
%   EchoErr: max over trials of |r - P v|/|P v| at t = Td;
%   ReadoutErr: |Wout P - C|/|C|;
%   tTP, XTP, XTPhat: test phase time, expected and reproduced
%      observables; NormRMSE: relative RMSE [%] of the forecast.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

%% The linear RNN (reservoir) and its input.
NetOpts.NoiseSD = 0;
Net = setLinearRNN(NetOpts);
Net.CParam.Win = NetOpts.StdWin*randn(Net.N, Sys.M);
Tau = mean(Net.MParam.Tau);
P = sylvesterMap(Sys, Net);
K = size(Proto.y0,2);

%% Exact driven dynamics of the K trials.
XL = [];  RL = [];  EchoErr = 0;
for k = 1:K
   if k == 1                                % Trial 1 also covers the test phase.
      T = Proto.Td + Proto.TL + Proto.TT;
   else
      T = Proto.Td + Proto.TL;
   end
   t = 0:Proto.Dt:(T + Proto.Dt/2);
   v0 = [Proto.y0(:,k); Sys.z0];
   [t, V, R] = simulateDrivenReservoir(Sys, Net, v0, zeros(Net.N,1), t);
   X = Sys.C*V;
   ndxLP = find(t >= Proto.Td - Proto.Dt/2 & t <= Proto.Td + Proto.TL + Proto.Dt/2);
   XL = [XL X(:,ndxLP)];                    %#ok<AGROW>
   RL = [RL R(:,ndxLP)];                    %#ok<AGROW>
   i0 = ndxLP(1);
   EchoErr = max(EchoErr, norm(R(:,i0) - P*V(:,i0))/norm(P*V(:,i0)));
   if k == 1
      t1 = t;  V1 = V;  R1 = R;  X1 = X;  ndxLP1 = ndxLP;
   end
end

%% Learn the readout and close the loop.
Wout = fitLinearReadout(XL, RL, Proto.NoiseFrac);
WClosed = Net.CParam.W + Net.CParam.Win*Wout;

%% Poles and residues of the twin and of the observed system at t0 = Td.
i0 = ndxLP1(1);
[~, Poles, LTJ] = stLTResidues(WClosed, Wout, R1(:,i0), Tau);
Poles = Poles(:);                           % Column vector of poles.
ResTrue = (Sys.C*Sys.Q).*(Sys.Qinv*V1(:,i0)).';

Cost = abs(Sys.Lambda(:) - Poles(:).');     % Exact poles x twin poles.
Pairs = matchpairs(Cost, 1e10);
Match = zeros(numel(Sys.Lambda),1);
Match(Pairs(:,1)) = Pairs(:,2);
PoleErr = Inf(numel(Sys.Lambda),1);         % Inf for unmatched poles (N < Ns+4).
ResErr = Inf(numel(Sys.Lambda),1);
ok = Match > 0;
PoleErr(ok) = abs(Poles(Match(ok)) - Sys.Lambda(ok))./abs(Sys.Lambda(ok));
ResErr(ok) = vecnorm(LTJ(:,Match(ok)) - ResTrue(:,ok), 2, 1)'./vecnorm(ResTrue(:,ok), 2, 1)';
LTJm = zeros(size(ResTrue));
LTJm(:,ok) = LTJ(:,Match(ok));
ResErrTot = norm(LTJm - ResTrue, 'fro')/norm(ResTrue, 'fro');
ReadoutErr = norm(Wout*P - Sys.C)/norm(Sys.C);

%% Test phase: autonomous twin from the state at the end of learning.
ndxTP = ndxLP1(end):numel(t1);
tTP = t1(ndxTP);
Ecl = expm((WClosed - eye(Net.N))/Tau*Proto.Dt);
RTP = zeros(Net.N, numel(ndxTP));
RTP(:,1) = R1(:,ndxTP(1));
for k = 2:numel(ndxTP)
   RTP(:,k) = Ecl*RTP(:,k-1);
end
XTP = X1(:,ndxTP);
XTPhat = Wout*RTP;
NormRMSE = norm(XTPhat(:) - XTP(:))/norm(XTP(:) - mean(XTP(:)))*100;

%% Results.
Res.Net = Net;  Res.Wout = Wout;  Res.P = P;  Res.WClosed = WClosed;
Res.t = t1(ndxLP1);  Res.X = X1(:,ndxLP1);  Res.R = R1(:,ndxLP1);  Res.V = V1(:,ndxLP1);
Res.Poles = Poles;  Res.LTJ = LTJ;  Res.ResTrue = ResTrue;  Res.Match = Match;
Res.PoleErr = PoleErr;  Res.ResErr = ResErr;  Res.ResErrTot = ResErrTot;
Res.tAll = t1;  Res.RAll = R1;  Res.VAll = V1;  Res.XAll = X1;
Res.EchoErr = EchoErr;  Res.ReadoutErr = ReadoutErr;
Res.tTP = tTP;  Res.XTP = XTP;  Res.XTPhat = XTPhat;  Res.NormRMSE = NormRMSE;

end % Res = identifyTwin(...)
