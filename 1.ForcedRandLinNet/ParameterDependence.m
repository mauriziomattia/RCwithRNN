%% Dependence of the quality of the inferred poles and residues on the
%  parameters of the linear RNN (benchmark "forced random linear network",
%  Reports/3.Tutorial): number of units N, unit time constant tau, spectral
%  radius g of the random synaptic matrix and ratio g/g_in with the input
%  scale g_in. The observed system and the training sample are fixed
%  (defaults of defaultForcedRandLinNet); for each parameter value NoR
%  reservoirs (random W, Win) are drawn, the other parameters being at
%  their default values.
%  Also computed: cond(P) of the Sylvester map (sylvesterMap), which sets
%  how much the readout errors are amplified on the poles.
%  Produces ParameterDependence.mat and ParameterDependence.pdf.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

% Make the shared library visible to this script.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'MatlabLibrary'));

SaveResults = true;
NoR = 10;                                   % Number of reservoirs per value.
Def = defaultForcedRandLinNet();

rng(Def.SeedSys);
Sys = setForcedRandLinNet(Def.SysOpts);
rng(Def.SeedSample);
Proto = Def.Proto;
Proto.y0 = Def.A0*randn(Sys.Ns, Def.K);

Sweep(1).Name = 'NetSize';    Sweep(1).Values = [15 25 50 100 200 400];
Sweep(2).Name = 'Tau';        Sweep(2).Values = [0.005 0.01 0.02 0.03 0.05 0.1 0.2];
Sweep(3).Name = 'StdWinter';  Sweep(3).Values = [0.2 0.4 0.6 0.8 0.9 0.95];
Sweep(4).Name = 'gRatio';     Sweep(4).Values = [0.08 0.8 8 80 800];  % g/g_in, g = 0.8.

for is = 1:numel(Sweep)
   nv = numel(Sweep(is).Values);
   Sweep(is).PoleErr = NaN(NoR, nv);        % Median over all the poles.
   Sweep(is).ResErr = NaN(NoR, nv);         % ResErrTot.
   Sweep(is).NormRMSE = NaN(NoR, nv);
   Sweep(is).CondP = NaN(NoR, nv);
   for iv = 1:nv
      for nr = 1:NoR
         NetOpts = Def.NetOpts;
         if strcmp(Sweep(is).Name, 'gRatio')
            NetOpts.StdWin = NetOpts.StdWinter/Sweep(is).Values(iv);
         else
            NetOpts.(Sweep(is).Name) = Sweep(is).Values(iv);
         end
         rng(1000*Def.SeedNet + nr);        % Reservoir nr.
         Res = identifyTwin(Sys, NetOpts, Proto);
         sv = svd(Res.P);
         Sweep(is).PoleErr(nr,iv) = median(Res.PoleErr);
         Sweep(is).ResErr(nr,iv) = Res.ResErrTot;
         Sweep(is).NormRMSE(nr,iv) = Res.NormRMSE;
         Sweep(is).CondP(nr,iv) = sv(1)/sv(end);
      end
      fprintf('%s = %6.3g: pole err %8.2e, residue err %8.2e, RMSE %8.2e %%, cond(P) %8.2e\n', ...
         Sweep(is).Name, Sweep(is).Values(iv), median(Sweep(is).PoleErr(:,iv)), ...
         median(Sweep(is).ResErr(:,iv)), median(Sweep(is).NormRMSE(:,iv)), median(Sweep(is).CondP(:,iv)));
   end
end

%% Figure: 2 x 2 square panels.
S = figureStyle();
Sq = S.AxSquare;
x0 = S.MarginLeft;  y0 = S.MarginBottom;
x1 = x0 + Sq(1) + S.GapX;  y1 = y0 + Sq(2) + S.GapY;
Fig = figureCm(x1 + Sq(1) + S.MarginRight, y1 + Sq(2) + S.MarginTop);
Pos = [x0 y1; x1 y1; x0 y0; x1 y0];
XLabels = {'Number of units, N', 'Unit time constant, \tau [s]', ...
           'Spectral radius, g', 'g / g_{in}'};
for is = 1:numel(Sweep)
   ax = axesCm(Fig, [Pos(is,:) Sq]);
   x = Sweep(is).Values;
   h = gobjects(1,2);
   h(1) = plotSweepPanel(ax, x, Sweep(is).PoleErr, [0 0 0]);
   h(2) = plotSweepPanel(ax, x, Sweep(is).ResErr, [0.85 0.33 0.1], '--');
   if ~strcmp(Sweep(is).Name, 'StdWinter')
      set(ax, 'XScale', 'log')
      xlim(ax, [min(x) max(x)].*[0.8 1.25])
   else
      xlim(ax, [0.1 1])
   end
   switch Sweep(is).Name
      case 'NetSize', XT = [15 50 100 200 400];
      case 'Tau',     XT = [0.01 0.03 0.1];
      case 'gRatio',  XT = [0.1 10 1000];
      otherwise,      XT = 0.2:0.2:1;
   end
   set(ax, 'XTick', XT, 'XTickLabel', compose('%g', XT), 'XTickLabelRotation', 0)
   ylim(ax, [1e-9 1e2])
   set(ax, 'YTick', 10.^(-9:3:0))
   xlabel(ax, XLabels{is})
   if mod(is,2) == 1
      ylabel(ax, 'Relative error')
   end
   if is == 1
      legendCm(ax, h, {'poles','residues'}, 'northeast');
   end
   panelLabel(ax, char('a'+is-1));
end

if SaveResults
   printFigureCm(Fig, 'ParameterDependence')
   save('ParameterDependence.mat', 'Def', 'Sys', 'Proto', 'NoR', 'Sweep');
end
