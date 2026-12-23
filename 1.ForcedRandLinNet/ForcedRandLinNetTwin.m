%% Second deterministic benchmark of the tutorial (Reports/3.Tutorial): a
%  dissipative random linear network of Ns = 8 units forced by two
%  sinusoids at incommensurable frequencies, of which only M = 4 units are
%  observed, is replicated by a linear RNN (lRNN) inferred with reservoir
%  computing. In the augmented phase space v = (y, z) the observed system
%  is linear and autonomous (dv/dt = L v, x = C v) with Ns+4 poles; the
%  driven lRNN state converges to r = P v, with P solution of the
%  Sylvester equation (W - I) P - tau P L = -Win C (sylvesterMap). If the
%  readout satisfies Wout P = C, the closed-loop lRNN has all the Ns+4
%  poles of L. This script shows that the inferred twin recovers them,
%  together with the residues, and produces:
%   ForcedRandLinNet_Twin.mat - system, sample, reservoir and results;
%   ForcedRandLinNet_Twin.pdf - figure (rules of figureStyle).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

% Make the shared library visible to this script.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'MatlabLibrary'));

SaveResults = true;
Def = defaultForcedRandLinNet();

%% Observed system, sample and inferred twin.
rng(Def.SeedSys);
Sys = setForcedRandLinNet(Def.SysOpts);
rng(Def.SeedSample);
Proto = Def.Proto;
Proto.y0 = Def.A0*randn(Sys.Ns, Def.K);
rng(Def.SeedNet);
Res = identifyTwin(Sys, Def.NetOpts, Proto);
Tau = Def.NetOpts.Tau;

%% Exact readout from the Sylvester map, for comparison.
WoutP = Sys.C*pinv(Res.P);
SigP = (eig(Res.Net.CParam.W + Res.Net.CParam.Win*WoutP) - 1)/Tau;
PrP = matchpairs(abs(Sys.Lambda - SigP.'), 1e10);
PoleErrP = abs(SigP(PrP(:,2)) - Sys.Lambda(PrP(:,1)))./abs(Sys.Lambda(PrP(:,1)));
sv = svd(Res.P);

IsForcing = abs(real(Sys.Lambda)) < 1e-9;
fprintf('Observed system: %d poles (%d relaxing, %d forcing)\n', numel(Sys.Lambda), sum(~IsForcing), sum(IsForcing));
fprintf('Sylvester map P: %d x %d, cond(P) = %.3g\n', size(Res.P), sv(1)/sv(end));
fprintf('Echo error |r - Pv|/|Pv| at t = Td: %.2g; readout error |Wout P - C|/|C|: %.2g\n', Res.EchoErr, Res.ReadoutErr);
fprintf('Relative pole error: median %.2g, max %.2g (exact readout C*pinv(P): max %.2g)\n', ...
   median(Res.PoleErr), max(Res.PoleErr), max(PoleErrP));
fprintf('Relative residue error: median %.2g, max %.2g; forecast relative RMSE: %.2g %%\n', ...
   median(Res.ResErr), max(Res.ResErr), Res.NormRMSE);
fprintf('%22s %22s %10s %10s\n', 'exact pole', 'twin pole', 'pole err', 'res err');
for k = 1:numel(Sys.Lambda)
   fprintf('%10.5f %+10.5fi %10.5f %+10.5fi %10.2e %10.2e\n', real(Sys.Lambda(k)), imag(Sys.Lambda(k)), ...
      real(Res.Poles(Res.Match(k))), imag(Res.Poles(Res.Match(k))), Res.PoleErr(k), Res.ResErr(k));
end

%% Power spectral density of an observed unit (long exact simulation).
TPSD = 400;  DtPSD = 0.05;
tPSD = 0:DtPSD:TPSD;
EL = expm(Sys.L*DtPSD);
VPSD = zeros(size(Sys.L,1), numel(tPSD));
VPSD(:,1) = [Proto.y0(:,1); Sys.z0];
for k = 2:numel(tPSD)
   VPSD(:,k) = EL*VPSD(:,k-1);
end
x1 = VPSD(1,:) - mean(VPSD(1,:));
[PSD, fPSD] = periodogram(x1, hann(numel(x1)), 2^nextpow2(4*numel(x1)), 1/DtPSD);

%% Figure.
S = figureStyle();
Sq = S.AxSquare;  Ho = S.AxHorizontal;
x0 = S.MarginLeft;  y0 = S.MarginBottom;
y3 = y0;  y2 = y3 + Sq(2) + S.GapY;  y1 = y2 + Sq(2) + S.GapY;
Fig = figureCm(x0 + Ho(1) + S.GapX + Sq(1) + S.MarginRight, y1 + Ho(2) + S.MarginTop);
Ax(1) = axesCm(Fig, [x0 y1 Ho]);
Ax(2) = axesCm(Fig, [x0+Ho(1)+S.GapX y1 Sq]);
Ax(3) = axesCm(Fig, [x0 y2 Sq]);
Ax(4) = axesCm(Fig, [x0+Sq(1)+S.GapX y2 Sq]);
Ax(5) = axesCm(Fig, [x0 y3 Sq]);
Ax(6) = axesCm(Fig, [x0+Sq(1)+S.GapX y3 Ho]);
CO = lines(Sys.M);

% (a) Observables: learning period and autonomous forecast of trial 1.
ax = Ax(1);
for j = 1:Sys.M
   plot(ax, Res.tAll, Res.XAll(j,:), '-', 'Color', CO(j,:))
   plot(ax, Res.tTP, Res.XTPhat(j,:), 'k--', 'LineWidth', 0.5)
end
YR = [min(Res.XAll(:)) max(Res.XAll(:))];
plot(ax, [1 1]*Proto.Td, YR, 'k:', 'LineWidth', 0.5)
plot(ax, [1 1]*(Proto.Td+Proto.TL), YR, 'k:', 'LineWidth', 0.5)
xlim(ax, [0 Res.tAll(end)])
ylim(ax, YR)
xlabel(ax, 'Time [s]')
ylabel(ax, 'Observables x_j(t)')

% (b) Power spectral density of x_1.
ax = Ax(2);
semilogy(ax, fPSD, PSD, 'k-')
FR = [0 0.4];
ndx = fPSD <= FR(2);
YR = [min(PSD(ndx)) max(PSD(ndx))].*[0.5 5];
plot(ax, [1 1]*Sys.w1/(2*pi), YR, 'r:', [1 1]*Sys.w2/(2*pi), YR, 'r:', 'LineWidth', 0.5)
set(ax, 'YScale', 'log')
xlim(ax, FR)
ylim(ax, YR)
xlabel(ax, 'Frequency [Hz]')
ylabel(ax, 'PSD of x_1')

% (c, d) Poles: twin (colored by residue size) vs exact (open circles).
CM = brighten(flipud(pink()), -0.75);
Z = mean(abs(Res.LTJ), 1);
ndxC = round(Z/max(Z)*(size(CM,1)-1)) + 1;
[~, ndxSort] = sort(Z);
for ia = 3:4
   ax = Ax(ia);
   if ia == 3
      s = linspace(0, 1, 100);  g = Def.NetOpts.StdWinter;
      plot(ax, (g*cos(2*pi*s)-1)/Tau, g*sin(2*pi*s)/Tau/(2*pi), 'r', 'LineWidth', 0.5)
   end
   for k = ndxSort
      plot(ax, real(Res.Poles(k)), imag(Res.Poles(k))/(2*pi), 'ko', ...
         'MarkerFaceColor', CM(ndxC(k),:), 'MarkerSize', 3, 'LineWidth', 0.5)
   end
   plot(ax, real(Sys.Lambda), imag(Sys.Lambda)/(2*pi), 'o', 'Color', [0 0.45 0.74], ...
      'MarkerSize', 7, 'LineWidth', 0.75)
   xlabel(ax, 'Re \sigma_k [s^{-1}]')
   ylabel(ax, 'Im \sigma_k / 2\pi [Hz]')
end
xlim(Ax(3), [-(1+g)/Tau-5 5])
ylim(Ax(3), [-1 1]*(g/Tau/(2*pi)+1))
plot(Ax(3), [0 0], [-1 1]*(g/Tau/(2*pi)+1), 'k:', 'LineWidth', 0.5)
xlim(Ax(4), [-1.6 0.1])
ylim(Ax(4), [-0.17 0.17])
plot(Ax(4), [0 0], [-0.17 0.17], 'k:', 'LineWidth', 0.5)
colormap(Ax(4), CM);
cb = colorbarCm(Ax(4));
clim(Ax(4), [0 max(Z)]);
ylabel(cb, 'Mean |residue|', 'FontSize', S.FontSize)

% (e) Residues: twin vs exact (real and imaginary parts, all observables).
ax = Ax(5);
RT = Res.ResTrue;  RI = Res.LTJ(:,Res.Match);
RR = max(abs([RT(:); RI(:)]))*[-1.1 1.1];
plot(ax, RR, RR, 'k:', 'LineWidth', 0.5)
h = plot(ax, real(RT(:)), real(RI(:)), 'r.', imag(RT(:)), imag(RI(:)), 'b.');
axis(ax, [RR RR])
legendCm(ax, h, {'Re','Im'}, 'northwest');
xlabel(ax, 'Exact residue')
ylabel(ax, 'Twin residue')

% (f) Echo: convergence of the reservoir state to the Sylvester map.
ax = Ax(6);
PV = Res.P*Res.VAll;
semilogy(ax, Res.tAll, vecnorm(Res.RAll - PV)./vecnorm(PV), 'k-')
set(ax, 'YScale', 'log')
YR = [1e-16 10];
plot(ax, [1 1]*Proto.Td, YR, 'k:', 'LineWidth', 0.5)
xlim(ax, [0 Proto.Td + Proto.TL])
ylim(ax, YR)
set(ax, 'YTick', 10.^(-15:5:0))
xlabel(ax, 'Time [s]')
ylabel(ax, '|r - Pv| / |Pv|')

for k = 1:6
   panelLabel(Ax(k), char('a'+k-1));
end

%% Save.
if SaveResults
   printFigureCm(Fig, 'ForcedRandLinNet_Twin')
   ResSave = rmfield(Res, {'RAll','R'});    % Reservoir trajectories not saved (size).
   save('ForcedRandLinNet_Twin.mat', 'Def', 'Sys', 'Proto', 'ResSave', 'PoleErrP', 'sv', 'fPSD', 'PSD');
end
