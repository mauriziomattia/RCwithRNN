%% Fourth benchmark of the tutorial (Reports/3.Tutorial): the Lorenz system
%  (Lorenz, J Atmos Sci 1963), observed through its variable x(t) only, is
%  replicated by a nonlinear RNN, tau dr/dt = -r + tanh(W r + Win x + b),
%  inferred with reservoir computing (as in the talk
%  Reports/Mattia_BRANDYschool_Sep2025_ReservComputIntro.pptx). Linear
%  readouts of x (the input) and of y, z (never provided as input) are
%  learnt by linear regression; the loop is closed on the readout of x,
%  and the autonomous twin is tested by:
%   - its forecast of x(t) and of the hidden z(t);
%   - its attractor and the "tent" map (z_k, z_{k+1}) of the successive
%     maxima of its readout zhat(t), compared with the Lorenz system;
%   - the three equations of the Lorenz system, checked on the readouts of
%     the twin: dxhat/dt (ordinate) vs sigma (yhat - xhat) (abscissa),
%     dyhat/dt vs xhat (rho - zhat) - yhat, dzhat/dt vs xhat yhat - beta zhat.
%  A robustness check repeats the identification on NoR random networks.
%  Produces LorenzTwin.mat and LorenzTwin.pdf.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 22, 2026 - First version.
% 

% Make the shared library visible to this script.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'MatlabLibrary'));

SaveResults = true;
Def = defaultLorenzTwin();

%% The Lorenz system: initial state on the attractor and reference tent map.
[~, X] = simulateLorenz(0:Def.Proto.Dt:Def.T0, [1; 1; 1], Def.LorPar);
X0 = X(:,end);
tMap = 0:Def.Proto.Dt:Def.TMap;
[~, XMap] = simulateLorenz(tMap, X0, Def.LorPar);
zMap = lorenzPeaks(tMap, XMap(3,:));
MapTrue = [zMap(1:end-1); zMap(2:end)];

%% The twin.
Proto = Def.Proto;  Proto.X0 = X0;  Proto.LorPar = Def.LorPar;
rng(Def.SeedNet);
Res = identifyLorenzTwin(Def.NetOpts, Proto);
[Lhs, Rhs, EqErr] = lorenzEquationCheck(Res.tTP, Res.XTPhat, Def.LorPar);
[LhsLP, RhsLP, EqErrLP] = lorenzEquationCheck(Res.tLP, Res.XLPhat, Def.LorPar);
zk = lorenzPeaks(Res.tTP, Res.XTPhat(3,:));
MapTwin = [zk(1:end-1); zk(2:end)];
MapDist = min(vecnorm(permute(MapTwin, [1 3 2]) - MapTrue, 2, 1), [], 2);

fprintf('Learning: relative RMSE of the readouts x, y, z: %.2g %%, %.2g %%, %.2g %%\n', Res.NormRMSELP);
fprintf('Twin: forecast of x valid for %.2g time units\n', Res.TValid);
fprintf('Twin: relative error of the Lorenz equations (x, y, z): %.2g, %.2g, %.2g (learning readouts: %.2g, %.2g, %.2g)\n', EqErr, EqErrLP);
fprintf('Twin: %d maxima of zhat; distance of (z_k, z_k+1) from the true map: median %.2g, 90th perc. %.2g\n', ...
   numel(zk), median(MapDist), prctile(MapDist, 90));

%% Robustness: NoR random networks.
Rob.TValid = NaN(Def.NoR, 1);  Rob.EqErr = NaN(Def.NoR, 3);  Rob.MapDist = NaN(Def.NoR, 1);
for nr = 1:Def.NoR
   rng(1000 + nr);
   R = identifyLorenzTwin(Def.NetOpts, Proto);
   [~, ~, Rob.EqErr(nr,:)] = lorenzEquationCheck(R.tTP, R.XTPhat, Def.LorPar);
   z = lorenzPeaks(R.tTP, R.XTPhat(3,:));
   if numel(z) > 3
      M = [z(1:end-1); z(2:end)];
      Rob.MapDist(nr) = median(min(vecnorm(permute(M, [1 3 2]) - MapTrue, 2, 1), [], 2));
   end
   Rob.TValid(nr) = R.TValid;
end
fprintf('Robustness (%d networks): forecast valid %.2g (median), equation errors %.2g, %.2g, %.2g (median), map distance %.2g (median, max %.2g)\n', ...
   Def.NoR, median(Rob.TValid), median(Rob.EqErr), median(Rob.MapDist), max(Rob.MapDist));

%% Figure.
S = figureStyle();
Sq = S.AxSquare;  Ho = S.AxHorizontal;
x0 = S.MarginLeft;  y0 = S.MarginBottom;
y3 = y0;  y2 = y3 + Sq(2) + S.GapY;  y1 = y2 + Sq(2) + S.GapY;
W = 3*Sq(1) + 2*S.GapX;
Fig = figureCm(x0 + W + S.MarginRight, y1 + Ho(2) + S.MarginTop);
xr = x0 + W - Sq(1);                        % Right column of rows 1-2.
Ax(1) = axesCm(Fig, [x0 y1 W-Sq(1)-S.GapX Ho(2)]);
Ax(2) = axesCm(Fig, [xr y1 Sq]);
Ax(3) = axesCm(Fig, [x0 y2 W-Sq(1)-S.GapX Ho(2)]);
Ax(4) = axesCm(Fig, [xr y2 Sq]);
for k = 1:3
   Ax(4+k) = axesCm(Fig, [x0+(k-1)*(Sq(1)+S.GapX) y3 Sq]);
end
CL = [0.85 0.1 0.1];  CT = [0 0.45 0.74];  CG = [0.7 0.7 0.7];
TWin = [Proto.TL-5 Proto.TL+10];            % Time window of panels a, c.

% (a, c) x(t) and the hidden z(t): learning readouts and twin forecast.
for ia = [1 3]
   ax = Ax(ia);  iv = 1 + (ia == 3)*2;
   ndx = Res.tLP >= TWin(1);
   plot(ax, Res.tLP(ndx), Res.XLP(iv,ndx), '-', 'Color', CG, 'LineWidth', 2)
   h1 = plot(ax, Res.tLP(ndx), Res.XLPhat(iv,ndx), '-', 'Color', CL);
   ndx = Res.tTP <= TWin(2);
   h0 = plot(ax, Res.tTP(ndx), Res.XTP(iv,ndx), '-', 'Color', CG, 'LineWidth', 2);
   h2 = plot(ax, Res.tTP(ndx), Res.XTPhat(iv,ndx), '-', 'Color', CT);
   YL = ylim(ax);
   if ia == 1, YL = [-20 35]; end           % Room for the legend.
   plot(ax, [1 1]*Proto.TL, YL, 'k:', 'LineWidth', 0.5)
   xlim(ax, TWin)
   ylim(ax, YL)
   if ia == 1
      ylabel(ax, 'x(t)')
      legendCm(ax, [h0 h1 h2], {'Lorenz', 'readout (learning)', 'twin'}, 'northwest');
   else
      ylabel(ax, 'z(t) (not an input)')
      xlabel(ax, 'Time')
   end
end

% (b) Attractor: Lorenz (gray) and twin (black), plane (x, z).
ax = Ax(2);
ndx = 1:min(numel(tMap), round(100/Proto.Dt));
plot(ax, XMap(1,ndx), XMap(3,ndx), '-', 'Color', CG, 'LineWidth', 0.5)
ndx = Res.tTP <= Res.tTP(1) + 30;           % First 30 time units of the twin.
plot(ax, Res.XTPhat(1,ndx), Res.XTPhat(3,ndx), 'k-', 'LineWidth', 0.25)
xlim(ax, [-22 22]);  ylim(ax, [0 50])
xlabel(ax, 'x')
ylabel(ax, 'z')

% (d) Tent map of the maxima of z.
ax = Ax(4);
h = gobjects(1,2);
h(1) = plot(ax, MapTrue(1,:), MapTrue(2,:), '.', 'Color', CG, 'MarkerSize', 3);
h(2) = plot(ax, MapTwin(1,:), MapTwin(2,:), '.', 'Color', CT, 'MarkerSize', 4);
xlim(ax, [28 50]);  ylim(ax, [28 50])
xlabel(ax, 'z_k')
ylabel(ax, 'z_{k+1}')
legendCm(ax, h, {'Lorenz', 'twin'}, 'northwest');

% (e-g) Equations of the Lorenz system on the readouts of the twin.
RhsLab = {'\sigma (y - x)', 'x (\rho - z) - y', 'x y - \beta z'};
LhsLab = {'dx/dt', 'dy/dt', 'dz/dt'};
sub = 1:5:numel(Res.tTP);
for k = 1:3
   ax = Ax(4+k);
   LR = [min([Lhs(k,:) Rhs(k,:)]) max([Lhs(k,:) Rhs(k,:)])];
   plot(ax, LR, LR, '--', 'Color', CL, 'LineWidth', 0.5)
   plot(ax, Rhs(k,sub), Lhs(k,sub), 'k.', 'MarkerSize', 2)
   xlim(ax, LR);  ylim(ax, LR)
   xlabel(ax, [RhsLab{k} ' (twin)'])
   ylabel(ax, [LhsLab{k} ' (twin)'])
   title(ax, sprintf('rel. error %.1f %%', 100*EqErr(k)), 'FontWeight', 'normal')
end

for k = 1:7
   panelLabel(Ax(k), char('a'+k-1));
end

%% Save.
if SaveResults
   printFigureCm(Fig, 'LorenzTwin')
   ResSave = rmfield(Res, {'Net', 'NetSelf', 'rTP'});
   save('LorenzTwin.mat', 'Def', 'X0', 'MapTrue', 'ResSave', 'EqErr', 'EqErrLP', 'MapTwin', 'MapDist', 'Rob');
end
