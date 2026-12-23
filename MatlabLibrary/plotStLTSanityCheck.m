function Check = plotStLTSanityCheck(tTP, OutTP, rTP, LTJ, Poles, V, W, Options)
%
%  Check = plotStLTSanityCheck(tTP, OutTP, rTP, LTJ, Poles, V, W[, Options])
%
%  Sanity check of the spatiotemporal Laplace transform (stLT) of the
%  closed-loop linear RNN (see stLTResidues), against the simulated
%  autonomous dynamics of the test phase, as in
%  3.rsfMRIReconstruction/SanityCheck.m (Di Antonio et al., Adv Sci 2026).
%  The residues LTJ must be computed from the initial state of the test
%  phase, X0 = rTP(:,1). Figure rules of figureStyle.
%
%  Panel 1 (horizontal axes): simulated readout OutTP (black) vs real
%     (red dashed) and imaginary (blue dashed) part of the inverse stLT
%     (invStLT).
%  Panel 2 (square axes): unit activities r_n(t) at the time tTP(nt),
%     simulated vs obtained from the inverse stLT,
%     r(t) = V*diag(exp(Poles*t))*W'*X0.
%  Panel 3 (horizontal axes): time course of the projections
%     a(t) = W'*r(t) of the simulated activity on the left eigenvectors
%     (red: real, blue: imaginary part) vs the expected
%     a_n(0)*exp(Poles(n)*t) (black dotted).
%
%  tTP:   1 x samples times of the test (autonomous) phase.
%  OutTP: outputs x samples simulated readout, Wout*rTP.
%  rTP:   units x samples simulated activity of the closed-loop RNN.
%  LTJ, Poles, V, W: residues, poles, right and left eigenvectors (see
%     stLTResidues).
%  Options (all optional):
%   Axes: three axes (created by axesCm) where to draw the panels above
%      (e.g. panels of a composed figure); if omitted, three new figures
%      are created;
%   DimsToInspect (default 1:min(4,outputs)): outputs shown in panel 1;
%   nt (default 100): sample of tTP used in panel 2;
%   ModesToInspect (default: the 4 modes with the largest mean |LTJ|):
%      modes shown in panel 3;
%   SavePlots (default false): print the three new figures as PDF;
%   FigNames (default {'InvLTvsSimulOutput','InvLTvsSimulUnits',
%      'ModeProjections'}): names of the saved PDFs.
%
%  Check fields (diagnostics printed and returned):
%   InvLT: inverse stLT on tTP;
%   OutRelErr: max |real(InvLT)-OutTP| / max |OutTP|;
%   InvLTImagRel: max |imag(InvLT)| / max |OutTP|;
%   UnitsCorr: correlation of simulated vs stLT unit activities at tTP(nt).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 2.0 - Dec. 20, 2026 - Figure rules of figureStyle (axes of
%     fixed size, fonts, no rescaling at print); optional target axes
%     (Options.Axes); diagnostics moved from the titles to the captions.
%     Previous version in OldVers/plotStLTSanityCheck_v0.m.
%  Version: 1.0 - Dec. 19, 2026 - Extracted and generalized from
%     3.rsfMRIReconstruction/SanityCheck.m.
% 

%% Options.
%
D = size(OutTP,1);
if nargin < 8, Options = struct(); end
if ~isfield(Options,'DimsToInspect'), Options.DimsToInspect = 1:min(4,D); end
if ~isfield(Options,'nt'), Options.nt = 100; end
if ~isfield(Options,'ModesToInspect')
   [~,ndx] = sort(mean(abs(LTJ),1),'descend');
   Options.ModesToInspect = ndx(1:min(4,numel(ndx)));
end
if ~isfield(Options,'SavePlots'), Options.SavePlots = false; end
if ~isfield(Options,'FigNames')
   Options.FigNames = {'InvLTvsSimulOutput','InvLTvsSimulUnits','ModeProjections'};
end
nt = min(Options.nt, numel(tTP));
S = figureStyle();

NewFigure = ~isfield(Options,'Axes') || isempty(Options.Axes);
if NewFigure
   AxSizes = {S.AxHorizontal, S.AxSquare, S.AxHorizontal};
   for k = 1:3
      Fig(k) = figureCm(S.MarginLeft + AxSizes{k}(1) + S.MarginRight, ...
                        S.MarginBottom + AxSizes{k}(2) + S.MarginTop);
      Ax(k) = axesCm(Fig(k), [S.MarginLeft S.MarginBottom AxSizes{k}]);
   end
else
   Ax = Options.Axes;
end

%% Inverted Laplace transform vs simulated autonomous lRNN.
%
tLT = tTP - tTP(1);
InvLT = invStLT(LTJ, Poles, tLT);
Check.InvLT = InvLT;
Check.OutRelErr = max(max(abs(real(InvLT(Options.DimsToInspect,:)) - OutTP(Options.DimsToInspect,:)))) ...
                  / max(max(abs(OutTP(Options.DimsToInspect,:))));
Check.InvLTImagRel = max(max(abs(imag(InvLT)))) / max(abs(OutTP(:)));

for nd = Options.DimsToInspect
   h = plot(Ax(1), tTP, OutTP(nd,:),'k-', tTP, real(InvLT(nd,:)),'r--', tTP, imag(InvLT(nd,:)),'b--');
end
YR = [min(min(OutTP(Options.DimsToInspect,:))) max(max(OutTP(Options.DimsToInspect,:)))];
axis(Ax(1), [tTP(1) tTP(end) YR(1)-0.1*diff(YR) YR(2)+0.6*diff(YR)])
legendCm(Ax(1), h, {'simulated','Re inv. LT','Im inv. LT'}, 'north');
xlabel(Ax(1), 'Time [s]')
ylabel(Ax(1), 'Observable, x(t)')

%% Correlation between the unit activities of the autonomous lRNN simulated 
%  and computed from the inverse Laplace Transform.
%
t = tTP(nt) - tTP(1);
a0 = W'*rTP(:,1);
rLT = real(V*diag(exp(Poles*t))*a0);
R = corrcoef(rTP(:,nt), rLT);
Check.UnitsCorr = R(1,2);

XR = [min([rTP(:,nt); rLT]) max([rTP(:,nt); rLT])];
XR = XR + [-1 1]*0.08*diff(XR);
plot(Ax(2), XR, XR, 'k:', 'LineWidth', 0.5)
plot(Ax(2), rTP(:,nt), rLT, 'r.')
axis(Ax(2), [XR XR])
xlabel(Ax(2), 'Simulated r_i(t)')
ylabel(Ax(2), 'r_i(t) from inv. LT')

%% Time evolution of the projection coefficients directly estimated from
%  the autonomous lRNN dynamics.
%
a = W'*rTP;
AMax = 0;
for n = Options.ModesToInspect
   aTh = a0(n)*exp(Poles(n)*tLT);
   plot(Ax(3), tTP, real(a(n,:)), 'r-', tTP, imag(a(n,:)), 'b-')
   plot(Ax(3), tTP, real(aTh), 'k:', tTP, imag(aTh), 'k:', 'LineWidth', 0.5)
   AMax = max([AMax abs(a(n,:))]);
end
axis(Ax(3), [tTP(1) tTP(end) [-1 1]*1.1*max(AMax,eps)])
xlabel(Ax(3), 'Time [s]')
ylabel(Ax(3), 'Re v_k(t), Im v_k(t)')

if NewFigure && Options.SavePlots
   for k = 1:3
      printFigureCm(Fig(k), Options.FigNames{k})
   end
end

fprintf('stLT sanity check: max rel. error of the output = %.3g, max |Im InvLT| (rel.) = %.3g, corr. of units at t = %g s: %.5f\n', ...
   Check.OutRelErr, Check.InvLTImagRel, tTP(nt), Check.UnitsCorr);

end % Check = plotStLTSanityCheck(...)
