%% "Seeing the invisible": reconstruction of the hidden state of the
%  observed system from the reservoir driven by the observables only
%  (benchmark "forced random linear network", Reports/3.Tutorial).
%  Once the observer error has faded, r = P v (sylvesterMap), and if P has
%  full column rank v = pinv(P)*r: the reservoir encodes the whole
%  augmented state v = (y, z), hidden units and forcing oscillators
%  included. From the observables alone, however, the hidden coordinates
%  are identifiable only up to a change of basis. Two reconstructions are
%  shown, in a new test trial (new initial state, random forcing phases)
%  in which the reservoir is driven by the observables x only:
%   1. hidden units y(M+1:Ns): a readout Whid is learnt on a short
%      recording of them (the first Kcal trials of the training sample),
%      the analogue of Wout P = C being Whid P = Chid (the hidden rows of
%      pinv(P));
%   2. modal coordinates q_k = mu~_k' v of the observed system, with no
%      hidden data: they are the projections of r on the left eigenvectors
%      of the closed-loop twin, qhat_k = w_k' r, up to a constant factor
%      c_k = 1/(w_k' P mu_k) per mode. The forcing oscillators z are a
%      fixed linear combination of the forcing modal coordinates.
%  Produces HiddenStateReconstruction.mat and HiddenStateReconstruction.pdf.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.1 - Dec. 21, 2026 - Forcing phases labeled psi_i (phi_k now
%     denotes the eigenvalues of the observed system in the tutorial);
%     unchanged numerics. Previous version in
%     OldVers/HiddenStateReconstruction_v0.m (with its .pdf, .mat).
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

% Make the shared library visible to this script.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'MatlabLibrary'));

SaveResults = true;
Def = defaultForcedRandLinNet();
Kcal = 4;                                   % Trials with recorded hidden units.
SeedTest = 4;                               % Seed of the test trial.
TTest = 20;                                 % Duration of the test trial [s].

%% Observed system, sample and inferred twin (as in ForcedRandLinNetTwin).
rng(Def.SeedSys);
Sys = setForcedRandLinNet(Def.SysOpts);
rng(Def.SeedSample);
Proto = Def.Proto;
Proto.y0 = Def.A0*randn(Sys.Ns, Def.K);
rng(Def.SeedNet);
Res = identifyTwin(Sys, Def.NetOpts, Proto);
Net = Res.Net;  P = Res.P;
Tau = Def.NetOpts.Tau;
ndxHid = Sys.M+1:Sys.Ns;                    % Hidden units in v.
ndxZ = Sys.Ns+1:Sys.Ns+4;                   % Forcing oscillators in v.
Chid = eye(Sys.Ns+4);  Chid = Chid(ndxHid,:);
IsForcing = abs(real(Sys.Lambda)) < 1e-9;

%% 1. Readout of the hidden units, learnt on Kcal trials.
RC = [];  YC = [];
for k = 1:Kcal
   t = 0:Proto.Dt:(Proto.Td + Proto.TL + Proto.Dt/2);
   [t, V, R] = simulateDrivenReservoir(Sys, Net, [Proto.y0(:,k); Sys.z0], zeros(Net.N,1), t);
   ndx = t >= Proto.Td - Proto.Dt/2;
   RC = [RC R(:,ndx)];                      %#ok<AGROW>
   YC = [YC V(ndxHid,ndx)];                 %#ok<AGROW>
end
rng(Def.SeedNet + 100);                     % Regularization noise.
Whid = fitLinearReadout(YC, RC, Proto.NoiseFrac);
HidReadoutErr = norm(Whid*P - Chid)/norm(Chid);

%% Test trial: new initial state, random forcing phases, r(0) = 0.
rng(SeedTest);
Phi = 2*pi*rand(2,1);
v0 = [Def.A0*randn(Sys.Ns,1); sin(Phi(1)); cos(Phi(1)); sin(Phi(2)); cos(Phi(2))];
tT = 0:Proto.Dt:(TTest + Proto.Dt/2);
[tT, VT, RT] = simulateDrivenReservoir(Sys, Net, v0, zeros(Net.N,1), tT);
YHidHat = Whid*RT;
HidErr = vecnorm(YHidHat - VT(ndxHid,:))./vecnorm(VT(ndxHid,:));
PV = P*VT;
EchoErr = vecnorm(RT - PV)./vecnorm(PV);

%% 2. Modal coordinates from the left eigenvectors of the twin.
[~, Vtw, Wtw] = eigBiorth(Res.WClosed);     % Same eigensystem as stLTResidues.
Wm = Wtw(:,Res.Match);                      % Twin left eigenvectors matched to mu_k.
QHat = Wm'*RT;                              % qhat_k(t) = w_k' r(t).
Q = Sys.Qinv*VT;                            % Exact q_k(t) = mu~_k' v(t).
c = 1./diag(Wm'*P*Sys.Q);                   % Constant factors c_k = 1/(w_k' P mu_k).
ModalErr = abs(c.*QHat - Q)./abs(Q);        % Modes x time.
ZHat = real(Sys.Q(ndxZ,IsForcing)*(c(IsForcing).*QHat(IsForcing,:)));
ZErr = vecnorm(ZHat - VT(ndxZ,:))./vecnorm(VT(ndxZ,:));

%% Report.
ndxLate = tT >= Proto.Td;
fprintf('Hidden readout learnt on %d trials: |Whid P - Chid|/|Chid| = %.2g\n', Kcal, HidReadoutErr);
fprintf('Test trial: echo error at t = Td %.2g; hidden-unit error median %.2g (t >= Td), max %.2g\n', ...
   EchoErr(find(ndxLate,1)), median(HidErr(ndxLate)), max(HidErr(ndxLate)));
fprintf('Modal coordinates (t in [Td, Td+6]): median relative error per mode:\n');
ndxM = tT >= Proto.Td & tT <= Proto.Td + 6;
fprintf('%10.5f %+10.5fi: %8.2e\n', [real(Sys.Lambda) imag(Sys.Lambda) median(ModalErr(:,ndxM),2)].');
fprintf('Forcing oscillators from the forcing modal coordinates: error median %.2g (t >= Td)\n', median(ZErr(ndxLate)));

%% Figure.
S = figureStyle();
Sq = S.AxSquare;  Ho = S.AxHorizontal;
x0 = S.MarginLeft;  y0 = S.MarginBottom;
y2 = y0;  y1 = y2 + Sq(2) + S.GapY;
x1 = x0 + Ho(1) + S.GapX;
Fig = figureCm(x1 + Sq(1) + S.MarginRight, y1 + Ho(2) + S.MarginTop);
Ax(1) = axesCm(Fig, [x0 y1 Ho]);
Ax(2) = axesCm(Fig, [x1 y1 Sq]);
Ax(3) = axesCm(Fig, [x0 y2 Ho]);
Ax(4) = axesCm(Fig, [x1 y2 Sq]);
CO = lines(numel(ndxHid));
TShow = 12;

% (a) Hidden units and their reconstruction from the driven reservoir.
ax = Ax(1);
for j = 1:numel(ndxHid)
   plot(ax, tT, VT(ndxHid(j),:), '-', 'Color', CO(j,:))
   plot(ax, tT, YHidHat(j,:), 'k--', 'LineWidth', 0.5)
end
YR = [-1 1]*max(abs(VT(ndxHid,:)), [], 'all')*1.05;
xlim(ax, [0 TShow])
ylim(ax, YR)
xlabel(ax, 'Time [s]')
ylabel(ax, 'Hidden units y_j(t)')

% (b) Errors: observer, hidden units, forcing oscillators.
ax = Ax(2);
h = gobjects(1,3);
h(1) = semilogy(ax, tT, EchoErr, '-', 'Color', [0.6 0.6 0.6]);
h(2) = semilogy(ax, tT, HidErr, 'k-');
h(3) = semilogy(ax, tT, ZErr, '-', 'Color', [0 0.45 0.74]);
set(ax, 'YScale', 'log')
xlim(ax, [0 TShow])
ylim(ax, [1e-12 10])
set(ax, 'YTick', 10.^(-12:4:0))
xlabel(ax, 'Time [s]')
ylabel(ax, 'Relative error')
legendCm(ax, h, {'|r - Pv|', 'hidden y', 'forcing z'}, 'northeast');

% (c) Hidden forcing oscillators and their modal reconstruction.
ax = Ax(3);
CZ = [0 0.45 0.74; 0.85 0.33 0.1];
for j = 1:2
   plot(ax, tT, VT(Sys.Ns+2*j-1,:), '-', 'Color', CZ(j,:))
   plot(ax, tT, ZHat(2*j-1,:), 'k--', 'LineWidth', 0.5)
end
xlim(ax, [0 TShow])
ylim(ax, [-1.6 1.6])
xlabel(ax, 'Time [s]')
ylabel(ax, 'Forcing sin(\omega_i t + \psi_i)')

% (d) Modal coordinates: |c_k qhat_k - q_k|/|q_k| for all the modes.
ax = Ax(4);
for k = find(~IsForcing)'
   hr = semilogy(ax, tT, ModalErr(k,:), '-', 'Color', [0.85 0.1 0.1]);
end
for k = find(IsForcing)'
   hf = semilogy(ax, tT, ModalErr(k,:), '-', 'Color', [0 0.45 0.74]);
end
set(ax, 'YScale', 'log')
xlim(ax, [0 TShow])
ylim(ax, [1e-12 10])
set(ax, 'YTick', 10.^(-12:4:0))
xlabel(ax, 'Time [s]')
ylabel(ax, '|c_k w_k^+r - q_k| / |q_k|')
legendCm(ax, [hr hf], {'relax. modes', 'forcing modes'}, 'northeast');

for k = 1:4
   panelLabel(Ax(k), char('a'+k-1));
end

%% Save.
if SaveResults
   printFigureCm(Fig, 'HiddenStateReconstruction')
   save('HiddenStateReconstruction.mat', 'Def', 'Sys', 'Proto', 'Kcal', 'SeedTest', 'Phi', ...
      'Whid', 'HidReadoutErr', 'tT', 'VT', 'YHidHat', 'HidErr', 'EchoErr', 'c', 'QHat', 'Q', ...
      'ModalErr', 'ZHat', 'ZErr');
end
