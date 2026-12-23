function Axes = plotReconstructedOutput(PlotData, Options, SaveFigures, Axes)
%
%  Axes = plotReconstructedOutput(PlotData, Options[, SaveFigures[, Axes]])
%
%  Plot the reconstructed and expected output: learning (reconstruction)
%  and testing (autonomous, closed-loop) phases on the same horizontal
%  axes, plus the phase portrait (x, dx/dt/omega_0) of the autonomous
%  reconstruction on square axes (figure rules of figureStyle).
%  PlotData fields (as set by testSinusReconstrLRNN):
%   tLP, OutOrig, OutReconstr: learning period time/target/reconstruction;
%   tTP, OutTP: testing period time/autonomous readout.
%  Options: Tau (single-unit time constant), SinPeriod (period of the
%     input sinusoid).
%  SaveFigures (default false): print 'TestSinusReconstrLRNN.pdf' (only
%     when the function creates its own figure).
%  Axes (optional): two axes created by axesCm, [horizontal square], where
%     to plot (e.g. panels of a composed figure). If omitted a new figure
%     is created.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 2.0 - Dec. 20, 2026 - Figure rules of figureStyle (axes of
%     fixed size, fonts, no rescaling at print); optional target Axes;
%     titles with metrics removed (now in the figure captions), hence
%     the inputs SimuData, Net and Wout dropped. Previous version in
%     OldVers/plotReconstructedOutput_v2.m.
%  Version: 1.2 - Dec. 19, 2026 - Net.StdJinter -> Net.StdWinter,
%     Options.StdJinput -> StdWin.
%     Previous version in OldVers/plotReconstructedOutput_v1.m.
%  Version: 1.1 - Dec. 19, 2026 - Notation of the reports: JOut -> Wout,
%     Net.P -> Net.N. Previous version in OldVers/plotReconstructedOutput_v0.m.
%  Version: 1.0 - Nov. 17, 2026 - Extracted from testSinusReconstrLRNN.m.
% 

if nargin < 3 || isempty(SaveFigures)
   SaveFigures = false;
end

%% Figure and axes, if not given.
NewFigure = nargin < 4 || isempty(Axes);
if NewFigure
   S = figureStyle();
   Fig = figureCm(S.MarginLeft + S.AxHorizontal(1) + S.GapX + S.AxSquare(1) + S.MarginRight, ...
                  S.MarginBottom + S.AxSquare(2) + S.MarginTop);
   Axes(1) = axesCm(Fig, [S.MarginLeft S.MarginBottom S.AxHorizontal]);
   Axes(2) = axesCm(Fig, [S.MarginLeft+S.AxHorizontal(1)+S.GapX S.MarginBottom S.AxSquare]);
end

%% Reconstructed and expected output vs time.
ax = Axes(1);
h = plot(ax, PlotData.tLP/Options.Tau, PlotData.OutOrig, 'k.', ...
             PlotData.tLP/Options.Tau, PlotData.OutReconstr, 'r-', ...
             PlotData.tTP/Options.Tau, PlotData.OutTP, 'b-');
set(h(1),'MarkerSize',3);
xlim(ax, [PlotData.tLP(1) PlotData.tTP(end)]/Options.Tau)
ylim(ax, [-1.3 1.9])
legendCm(ax, h, {'orig.','reconstr.','autonomous'}, 'north');
xlabel(ax, 'Time, t/\tau')
ylabel(ax, 'Observable, x(t)')

%% Phase portrait of the autonomous reconstruction.
ax = Axes(2);
pp = interp1(PlotData.tTP, PlotData.OutTP, 'pchip', 'pp');
plot(ax, PlotData.OutTP, fnval(fnder(pp),PlotData.tTP)*Options.SinPeriod/(2*pi), 'b-')
xlim(ax, [-1 1]*1.2)
ylim(ax, [-1 1]*1.2)
set(ax, 'XTick', -1:1, 'YTick', -1:1)
grid(ax, 'on')
xlabel(ax, 'x(t)')
ylabel(ax, 'dx/dt / \omega_0')

if NewFigure && SaveFigures
   printFigureCm(Fig, 'TestSinusReconstrLRNN')
end

end % Axes = plotReconstructedOutput(...)
