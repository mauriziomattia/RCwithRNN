%% Dependence of the quality of the inferred poles and residues on the
%  sample y(t) of the observed dynamics used for training (benchmark
%  "forced random linear network", Reports/3.Tutorial). The observed
%  system and the reservoir are fixed (defaults of defaultForcedRandLinNet);
%  the sample is varied by changing, one at a time:
%   - K, the number of trials (independent transients) pooled to learn;
%   - Td, the time from the start of each trial to the beginning of
%     learning (the reservoir forgets its initial mismatch r - P v while
%     the transients of the observed system decay);
%   - A0, the amplitude of the initial states y0 = A0*randn(Ns,K), i.e.
%     of the transients relative to the forced response (amplitude ~1).
%  For each value NoR samples (random initial states) are drawn.
%  Produces SampleDependence.mat and SampleDependence.pdf.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

% Make the shared library visible to this script.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'MatlabLibrary'));

SaveResults = true;
NoR = 10;                                   % Number of samples per value.
Def = defaultForcedRandLinNet();

rng(Def.SeedSys);
Sys = setForcedRandLinNet(Def.SysOpts);
IsForcing = abs(real(Sys.Lambda)) < 1e-9;

Sweep(1).Name = 'K';   Sweep(1).Values = [1 2 4 8 16 32];
Sweep(2).Name = 'Td';  Sweep(2).Values = [0.5 1 2 3 4 6 8];
Sweep(3).Name = 'A0';  Sweep(3).Values = [0 0.1 1 10 100];

for is = 1:numel(Sweep)
   nv = numel(Sweep(is).Values);
   Sweep(is).PoleErrRelax = NaN(NoR, nv);   % Median over the relaxing poles.
   Sweep(is).PoleErrForce = NaN(NoR, nv);   % Median over the forcing poles.
   Sweep(is).ResErr = NaN(NoR, nv);         % Over all the poles (ResErrTot).
   Sweep(is).NormRMSE = NaN(NoR, nv);
   for iv = 1:nv
      for nr = 1:NoR
         Proto = Def.Proto;  K = Def.K;  A0 = Def.A0;
         switch Sweep(is).Name
            case 'K',  K = Sweep(is).Values(iv);
            case 'Td', Proto.Td = Sweep(is).Values(iv);
            case 'A0', A0 = Sweep(is).Values(iv);
         end
         rng(1000*Def.SeedSample + nr);     % Sample nr (same for all values).
         Y0 = randn(Sys.Ns, max(K, 32));
         Proto.y0 = A0*Y0(:,1:K);
         rng(Def.SeedNet);                  % Same reservoir for all samples.
         Res = identifyTwin(Sys, Def.NetOpts, Proto);
         Sweep(is).PoleErrRelax(nr,iv) = median(Res.PoleErr(~IsForcing));
         Sweep(is).PoleErrForce(nr,iv) = median(Res.PoleErr(IsForcing));
         Sweep(is).ResErr(nr,iv) = Res.ResErrTot;
         Sweep(is).NormRMSE(nr,iv) = Res.NormRMSE;
      end
      fprintf('%s = %6.3g: pole err relax %8.2e, forcing %8.2e, residue err %8.2e, RMSE %8.2e %%\n', ...
         Sweep(is).Name, Sweep(is).Values(iv), median(Sweep(is).PoleErrRelax(:,iv)), ...
         median(Sweep(is).PoleErrForce(:,iv)), median(Sweep(is).ResErr(:,iv)), median(Sweep(is).NormRMSE(:,iv)));
   end
end

%% Figure: one square panel per sweep.
S = figureStyle();
Sq = S.AxSquare;
x0 = S.MarginLeft;  y0 = S.MarginBottom;
Fig = figureCm(x0 + 3*Sq(1) + 2*S.GapX + S.MarginRight, y0 + Sq(2) + S.MarginTop);
XLabels = {'Number of trials, K', 'Start of learning, T_d [s]', 'Initial amplitude, A_0'};
for is = 1:numel(Sweep)
   ax = axesCm(Fig, [x0+(is-1)*(Sq(1)+S.GapX) y0 Sq]);
   x = Sweep(is).Values;
   if strcmp(Sweep(is).Name, 'A0')
      x(x == 0) = 0.01;                     % A0 = 0 shown at 0.01 (log axis).
   end
   h = gobjects(1,3);
   h(1) = plotSweepPanel(ax, x, Sweep(is).PoleErrRelax, [0.85 0.1 0.1]);
   h(2) = plotSweepPanel(ax, x, Sweep(is).PoleErrForce, [0 0.45 0.74]);
   h(3) = plotSweepPanel(ax, x, Sweep(is).ResErr, [0.4 0.4 0.4], '--');
   if ~strcmp(Sweep(is).Name, 'Td')
      set(ax, 'XScale', 'log')
   end
   xlim(ax, [min(x) max(x)].*[0.8 1.25])
   ylim(ax, [1e-9 1e2])
   set(ax, 'YTick', 10.^(-9:3:0))
   switch Sweep(is).Name
      case 'K'
         set(ax, 'XTick', Sweep(is).Values, 'XTickLabel', compose('%g', Sweep(is).Values))
      case 'Td'
         xlim(ax, [0 8.5])
      case 'A0'
         set(ax, 'XTick', [0.01 0.1 1 10 100], 'XTickLabel', {'0','0.1','1','10','100'})
   end
   xlabel(ax, XLabels{is})
   if is == 1
      ylabel(ax, 'Relative error')
      legendCm(ax, h, {'relax. poles','forcing poles','residues'}, 'northeast');
   end
   panelLabel(ax, char('a'+is-1));
end

if SaveResults
   printFigureCm(Fig, 'SampleDependence')
   save('SampleDependence.mat', 'Def', 'Sys', 'NoR', 'Sweep');
end
