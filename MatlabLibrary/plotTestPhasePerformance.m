function Perf = plotTestPhasePerformance(tTP, OutExpect, OutTP, Options)
%
%  Perf = plotTestPhasePerformance(tTP, OutExpect, OutTP[, Options])
%
%  Expected and reproduced output of the closed-loop (autonomous) linear
%  RNN on the test phase, and related performances, as in the figure
%  'LowDfMRIbyLRNN_Performance' of 3.rsfMRIReconstruction/
%  LowDfMRIReconstrLRNN.m (Di Antonio et al., Adv Sci 2026), on four
%  rectangular axes (figure rules of figureStyle):
%   (1) expected outputs; (2) spread of the error across outputs vs time;
%   (3) reproduced - expected; (4) correlation between expected and
%   reproduced outputs.
%  With more than one output the time courses are color maps (as in the
%  reference); with a single output they are plotted as curves, and the
%  error spread is its absolute value (the std across a single output
%  would be 0).
%
%  tTP: 1 x samples times of the test phase.
%  OutExpect, OutTP: outputs x samples expected and reproduced outputs.
%  Options (all optional):
%   Axes: four axes created by axesCm where to plot, in the order above
%      (e.g. panels of a composed figure); if omitted a new figure is
%      created, with the panels on a 2 x 2 grid ((1) (2) / (3) (4));
%   SavePlots (default false): print the new figure as PDF;
%   FigName (default 'TestPhasePerformance'): name of the saved PDF;
%   RowLabel (default 'LD_n'): label of the outputs.
%
%  Perf.Rho: correlation between expected and reproduced output, one per
%     output; Perf.MeanRho: its mean.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 2.0 - Dec. 20, 2026 - Figure rules of figureStyle (axes of
%     fixed size, fonts, no rescaling at print); optional target axes
%     (Options.Axes). Previous version in OldVers/plotTestPhasePerformance_v0.m.
%  Version: 1.0 - Dec. 19, 2026 - Extracted and generalized from
%     3.rsfMRIReconstruction/LowDfMRIReconstrLRNN.m.
% 

if nargin < 4, Options = struct(); end
if ~isfield(Options,'SavePlots'), Options.SavePlots = false; end
if ~isfield(Options,'FigName'), Options.FigName = 'TestPhasePerformance'; end
if ~isfield(Options,'RowLabel'), Options.RowLabel = 'LD_n'; end

D = size(OutExpect,1);
Err = OutTP - OutExpect;

RTP = corrcoef([OutExpect' OutTP']);
Perf.Rho = diag(RTP(1:D,D+1:2*D))';   % Same as RTP(2*D*D+1:2*D+1:end) in the reference.
Perf.MeanRho = mean(Perf.Rho);

%% Figure and axes, if not given.
NewFigure = ~isfield(Options,'Axes') || isempty(Options.Axes);
if NewFigure
   S = figureStyle();
   W = S.AxRectangular(1);  H = S.AxRectangular(2);
   if D > 1, Room = S.ColorbarRoom; else, Room = 0; end
   x0 = S.MarginLeft;  x1 = x0 + W + Room + S.GapX;
   y0 = S.MarginBottom;  y1 = y0 + H + S.GapY;
   Fig = figureCm(x1 + W + S.MarginRight, y1 + H + S.MarginTop);
   Ax(1) = axesCm(Fig, [x0 y1 W H]);
   Ax(2) = axesCm(Fig, [x1 y1 W H]);
   Ax(3) = axesCm(Fig, [x0 y0 W H]);
   Ax(4) = axesCm(Fig, [x1 y0 W H]);
else
   Ax = Options.Axes;
end
TRange = [tTP(1) tTP(end)];

%% Time courses.
if D > 1
   ZRange = [-1 1]*max(std(OutExpect,[],2));
   CM = gradedColormap([0 0 1],[1 0 0]);
   
   imagesc(Ax(1),tTP,1:D,OutExpect,ZRange)
   colormap(Ax(1),CM);
   colorbarCm(Ax(1));
   axis(Ax(1),[TRange 0.5 D+0.5])
   ylabel(Ax(1),['Original ' Options.RowLabel])
   
   imagesc(Ax(3),tTP,1:D,Err,ZRange)
   colormap(Ax(3),CM);
   colorbarCm(Ax(3));
   axis(Ax(3),[TRange 0.5 D+0.5])
   ylabel(Ax(3),['Repr. - Orig. ' Options.RowLabel])
   
   set(Ax([1 3]),'YTick',1:max(1,ceil(D/5)):D)
   plot(Ax(2),tTP,std(Err,0,1),'k-')
   ylabel(Ax(2),sprintf('St. dev. %s^{(R)} - %s^{(O)}',Options.RowLabel,Options.RowLabel))
else
   h = plot(Ax(1),tTP,OutExpect,'k-',tTP,OutTP,'r--');
   YR = [min(OutExpect) max(OutExpect)];
   ylim(Ax(1),[YR(1) YR(2)+0.6*diff(YR)])
   legendCm(Ax(1),h,{'orig.','repr.'},'north');
   ylabel(Ax(1),['Original ' Options.RowLabel])
   
   plot(Ax(3),tTP,Err,'k-')
   ylabel(Ax(3),['Repr. - Orig. ' Options.RowLabel])
   
   plot(Ax(2),tTP,abs(Err),'k-')
   ylabel(Ax(2),sprintf('|%s^{(R)} - %s^{(O)}|',Options.RowLabel,Options.RowLabel))
end
for k = 1:3
   xlim(Ax(k),TRange)
   xlabel(Ax(k),'Time [s]')
end
grid(Ax(2),'on')

%% Correlations.
stem(Ax(4),1:D,Perf.Rho,'k.')
xlim(Ax(4),[0.5 D+0.5])
ylim(Ax(4),[min([0 Perf.Rho]) 1.05])
set(Ax(4),'XTick',1:max(1,ceil(D/5)):D)
xlabel(Ax(4),Options.RowLabel)
ylabel(Ax(4),'\rho orig.-reco.')
title(Ax(4),sprintf('\\langle\\rho\\rangle = %.6g',Perf.MeanRho))

if NewFigure && Options.SavePlots
   printFigureCm(Fig, Options.FigName)
end

end % Perf = plotTestPhasePerformance(...)
