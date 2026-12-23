%% Compose the figures of the tutorial (Reports/3.Tutorial, Part I) on the
%  harmonic oscillator benchmark, from the results saved by
%  testSinusReconstrLRNN in 'NetStateInputAndParams.mat', with the figure
%  rules of figureStyle: axes of fixed size (square 3x3 cm, horizontal
%  6x3 cm, rectangular 4x3 cm), text 7 pt, legends 6 pt, panel labels
%  a, b, ... bold 10 pt, figures printed at their final size (to be
%  included in LaTeX without any rescaling).
%
%  Produces:
%   TutorialFig1_StateSpace.pdf    - a: PCA of the driven reservoir;
%                                    b: units, simulated vs inverse LT;
%   TutorialFig2_Forecast.pdf      - a: learning and autonomous phases;
%                                    b: phase portrait; c-f: test-phase
%                                    performance;
%   TutorialFig3_PolesResidues.pdf - a: residues; b: poles;
%   TutorialFig4_SanityCheck.pdf   - a: output vs inverse LT;
%                                    b: projections on the modes.
%
%  As it only loads the saved results (no simulation), the figures refer
%  to the same run as the numbers quoted in the tutorial.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

% Make the shared refactored library visible to this script.
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'MatlabLibrary'));

clear Fig
D = load('NetStateInputAndParams.mat');
Tau = mean(D.Net.MParam.Tau);
if isfield(D,'Options')
   Opt = D.Options;
else                                       % Files saved before v3.1 of testSinusReconstrLRNN.
   Opt.Tau = Tau;
   Opt.SinPeriod = 20*Tau;                 % As set in testSinusReconstrLRNN.
   Opt.StdWinter = D.Net.StdWinter;
   warning('Options not found in NetStateInputAndParams.mat: SinPeriod = 20*Tau assumed')
end

S = figureStyle();
Sq = S.AxSquare;  Ho = S.AxHorizontal;  Re = S.AxRectangular;
x0 = S.MarginLeft;  y0 = S.MarginBottom;

%% stLT decomposition of the closed-loop network (as in
%  ResiduesAndPolesLRNN_ClosedLoop): X0 is the state at the end of the
%  learning period, i.e. the initial state of the test phase.
X0 = D.rLP(:,end);
plW = D.Net.CParam.W + D.Net.CParam.Win*D.Wout;
[L, Poles, LTJ, V, W] = stLTResidues(plW, D.Wout, X0, Tau);

%% Figure 1: geometry of the driven reservoir and units from the inverse LT.
x1 = x0 + Sq(1) + S.GapX;
Fig(1) = figureCm(x1 + Sq(1) + S.MarginRight, y0 + Sq(2) + S.MarginTop);
Ax1(1) = axesCm(Fig(1), [x0 y0 Sq]);
Ax1(2) = axesCm(Fig(1), [x1 y0 Sq]);
plotExplainedVariance(D.SimuData.PCA.p, Ax1(1));

% Unit activities: panel 2 of plotStLTSanityCheck (the other two panels
% are drawn in Figure 4, on scratch axes here).
FigTmp = figureCm(20, 20);
AxTmp = [axesCm(FigTmp,[1 1 Ho]) axesCm(FigTmp,[1 5 Ho])];
CheckOpts.DimsToInspect = 1;
CheckOpts.nt = 100;
CheckOpts.Axes = [AxTmp(1) Ax1(2) AxTmp(2)];
plotStLTSanityCheck(D.tTP, D.OutTP, D.rTP, LTJ, Poles, V, W, CheckOpts);
close(FigTmp)
panelLabel(Ax1(1), 'a');
panelLabel(Ax1(2), 'b');
printFigureCm(Fig(1), 'TutorialFig1_StateSpace')

%% Figure 2: learning, forecast and test-phase performances.
xa = x0;  xb = x0 + Ho(1) + S.GapX;                 % Top row.
xc = x0;  xd = x0 + Re(1) + S.GapX;                 % 2 x 2 grid below.
ye = y0;  yc = ye + Re(2) + S.GapY;  ya = yc + Re(2) + S.GapY;
Fig(2) = figureCm(max(xb + Sq(1), xd + Re(1)) + S.MarginRight, ya + Ho(2) + S.MarginTop);
Ax2(1) = axesCm(Fig(2), [xa ya Ho]);
Ax2(2) = axesCm(Fig(2), [xb ya Sq]);
Ax2(3) = axesCm(Fig(2), [xc yc Re]);
Ax2(4) = axesCm(Fig(2), [xd yc Re]);
Ax2(5) = axesCm(Fig(2), [xc ye Re]);
Ax2(6) = axesCm(Fig(2), [xd ye Re]);
PlotData.tLP = D.tLP;  PlotData.OutOrig = D.OutOrig;  PlotData.OutReconstr = D.OutReconstr;
PlotData.tTP = D.tTP;  PlotData.OutTP = D.OutTP;
plotReconstructedOutput(PlotData, Opt, false, Ax2(1:2));
PerfOpts.Axes = Ax2(3:6);
PerfOpts.RowLabel = 'x';
plotTestPhasePerformance(D.tTP, D.OutExpect, D.OutTP, PerfOpts);
for k = 1:6
   panelLabel(Ax2(k), char('a'+k-1));
end
printFigureCm(Fig(2), 'TutorialFig2_Forecast')

%% Figure 3: poles and residues of the twin.
x1 = x0 + Sq(1) + S.GapX;
Fig(3) = figureCm(x1 + Sq(1) + S.ColorbarRoom, y0 + Sq(2) + S.MarginTop);
Ax3(1) = axesCm(Fig(3), [x0 y0 Sq]);
Ax3(2) = axesCm(Fig(3), [x1 y0 Sq]);
PlotOpts.Axes = Ax3;
PlotOpts.DimToInspect = 1;
PlotOpts.Rho = Opt.StdWinter;
PlotOpts.Tau = Tau;
PlotOpts.RowLabel = 'x';
plotStLTPolesResidues(L, Poles, LTJ, PlotOpts);
panelLabel(Ax3(1), 'a');
panelLabel(Ax3(2), 'b');
printFigureCm(Fig(3), 'TutorialFig3_PolesResidues')

%% Figure 4: inverse LT vs simulated output, and mode projections.
x1 = x0 + Ho(1) + S.GapX;
Fig(4) = figureCm(x1 + Ho(1) + S.MarginRight, y0 + Ho(2) + S.MarginTop);
Ax4(1) = axesCm(Fig(4), [x0 y0 Ho]);
Ax4(2) = axesCm(Fig(4), [x1 y0 Ho]);
FigTmp = figureCm(10, 10);
AxTmp = axesCm(FigTmp, [1 1 Sq]);
CheckOpts.Axes = [Ax4(1) AxTmp Ax4(2)];
StLTCheck = plotStLTSanityCheck(D.tTP, D.OutTP, D.rTP, LTJ, Poles, V, W, CheckOpts);
close(FigTmp)
panelLabel(Ax4(1), 'a');
panelLabel(Ax4(2), 'b');
printFigureCm(Fig(4), 'TutorialFig4_SanityCheck')

fprintf('Tutorial figures (width x height, cm):\n')
for k = 1:numel(Fig)
   fprintf('   Fig. %d: %.2f x %.2f\n', k, Fig(k).PaperSize);
end
