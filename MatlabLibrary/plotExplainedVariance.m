function Ax = plotExplainedVariance(p, Ax, Options)
%
%  Ax = plotExplainedVariance(p[, Ax[, Options]])
%
%  Cumulative variance [%] explained by the principal components (PCs)
%  of the network states, vs the PC index (log scale), on square axes
%  (figure rules of figureStyle).
%  p: PC explained variance normalized to sum to 1 (e.g. the field p of
%     estimateStateComplexity).
%  Ax (optional): axes created by axesCm where to plot; if omitted or
%     empty a new figure is created.
%  Options (optional): SavePlots (default false) and FigName (default
%     'StateComplexityPCA') to print the new figure.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - Extracted from testSinusReconstrLRNN.m.
% 

if nargin < 3, Options = struct(); end
if ~isfield(Options,'SavePlots'), Options.SavePlots = false; end
if ~isfield(Options,'FigName'), Options.FigName = 'StateComplexityPCA'; end

NewFigure = nargin < 2 || isempty(Ax);
if NewFigure
   S = figureStyle();
   Fig = figureCm(S.MarginLeft + S.AxSquare(1) + S.MarginRight, ...
                  S.MarginBottom + S.AxSquare(2) + S.MarginTop);
   Ax = axesCm(Fig, [S.MarginLeft S.MarginBottom S.AxSquare]);
end

CumEV = cumsum(p(:))*100;
plot(Ax, 1:numel(CumEV), CumEV, 'k.-')
set(Ax, 'XScale', 'log')
xlim(Ax, [0.8 numel(CumEV)*1.25])
XT = 10.^(0:floor(log10(numel(CumEV))));
set(Ax, 'XTick', XT, 'XTickLabel', arrayfun(@num2str, XT, 'UniformOutput', false))
YMin = floor(CumEV(1)/10)*10;
ylim(Ax, [YMin 100+(100-YMin)*0.05])
xlabel(Ax, 'Principal component')
ylabel(Ax, 'Cumul. expl. variance [%]')

if NewFigure && Options.SavePlots
   printFigureCm(Fig, Options.FigName)
end

end % Ax = plotExplainedVariance(...)
