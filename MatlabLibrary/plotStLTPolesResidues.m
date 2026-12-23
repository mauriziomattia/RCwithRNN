function plotStLTPolesResidues(L, Poles, LTJ, Options)
%
%  plotStLTPolesResidues(L, Poles, LTJ[, Options])
%
%  Shows the residues LTJ of the stLT and the corresponding poles, with
%  the degree of importance of each pole given by the size of its residue
%  (see stLTResidues), as in 3.rsfMRIReconstruction/
%  ResiduesAndPolesLRNN_ClosedLoop.m (Di Antonio et al., Adv Sci 2026).
%  Figure rules of figureStyle (axes of fixed size, fonts, no rescaling).
%
%  Figure 1 (two square axes): (1) residues in the complex plane, with
%  the red circle of radius std(|LTJ|); (2) poles colored by the size of
%  the residue of the inspected output(s), with the red circle mapping
%  the spectrum of the open-loop random synaptic matrix (radius Rho,
%  centered on 0) onto the poles, (Rho*exp(i*phi)-1)/Tau.
%  Figure 2 (two horizontal axes): mean residue size and residue size vs
%  mode index.
%
%  L: eigenvalues of the closed-loop synaptic matrix;
%  Poles: poles of the stLT;
%  LTJ: residues (outputs x modes matrix).
%  Options (all optional):
%   Axes: two axes (created by axesCm) where to draw figure 1 (e.g.
%      panels of a composed figure; a colorbar is added on the right of
%      the second one, see colorbarCm); if given, figure 2 is drawn only
%      if also AxesModes (two axes) is given. If omitted, new figures
%      are created;
%   SavePlots (default false): print the new figure 1 as PDF and FIG,
%      and the new figure 2 as PDF with the suffix '_vsModes';
%   FigName (default 'ResiduesAndPoles'): base name of saved plots;
%   DimToInspect (default 1): output(s) whose residue sizes color the
%      poles (mean over them if more than one);
%   Rho, Tau: radius of the open-loop spectrum (e.g. Options.StdWinter of
%      setLinearRNN) and single-unit decay constant; the circle is drawn
%      only if both are given;
%   Title (default ''): title of the residue panel;
%   RowLabel (default 'LD_n'): label of the outputs in figure 2.
%
%  NOTE: imaginary parts of the poles are shown in Hz, i.e. imag/(2*pi).
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 3.0 - Dec. 20, 2026 - Figure rules of figureStyle (axes of
%     fixed size without imposed aspect ratio, fonts, colorbar outside
%     the axes box, no rescaling at print); optional target axes
%     (Options.Axes, Options.AxesModes). Previous version in
%     OldVers/plotStLTPolesResidues_v1.m.
%  Version: 2.0 - Dec. 19, 2026 - Figures of the published version
%     (3.rsfMRIReconstruction/ResiduesAndPolesLRNN_ClosedLoop.m): residue
%     threshold circle, inspected outputs, open-loop spectrum circle. The
%     optional inputs SavePlots, FigName are now fields of Options.
%     Previous version in OldVers/plotStLTPolesResidues_v0.m.
%  Version: 1.0 - Nov. 17, 2026 - Extracted from the use-case scripts.
% 

%% Options.
%
if nargin < 4, Options = struct(); end
if ~isfield(Options,'SavePlots'), Options.SavePlots = false; end
if ~isfield(Options,'FigName'), Options.FigName = 'ResiduesAndPoles'; end
if ~isfield(Options,'DimToInspect'), Options.DimToInspect = 1; end
if ~isfield(Options,'Rho'), Options.Rho = []; end
if ~isfield(Options,'Tau'), Options.Tau = []; end
if ~isfield(Options,'Title'), Options.Title = ''; end
if ~isfield(Options,'RowLabel'), Options.RowLabel = 'LD_n'; end

N = numel(L);
s = linspace(0,1,100);
CM = flipud(pink());
CM = brighten(CM,-0.75);
S = figureStyle();

%% Figure 1 and its axes, if not given.
NewFigure = ~isfield(Options,'Axes') || isempty(Options.Axes);
if NewFigure
   x1 = S.MarginLeft + S.AxSquare(1) + S.GapX;
   Fig = figureCm(x1 + S.AxSquare(1) + S.ColorbarRoom, ...
                  S.MarginBottom + S.AxSquare(2) + S.MarginTop);
   Ax(1) = axesCm(Fig, [S.MarginLeft S.MarginBottom S.AxSquare]);
   Ax(2) = axesCm(Fig, [x1 S.MarginBottom S.AxSquare]);
else
   Ax = Options.Axes;
end

%% Show the residues LTJ and the degree of importance of the 
%  corresponding poles.
%
plot(Ax(1), real(LTJ(:)), imag(LTJ(:)), 'k.')
LTJthr = std(abs(LTJ(:)));
plot(Ax(1), LTJthr*cos(2*pi*s), LTJthr*sin(2*pi*s), 'r')
R = 1.15*max(abs(LTJ(:)));
axis(Ax(1), [-R R -R R])                    % Same scale on both axes.
grid(Ax(1), 'on')
xlabel(Ax(1), 'Re residue')
ylabel(Ax(1), 'Im residue')
title(Ax(1), Options.Title)

Z = abs(LTJ(Options.DimToInspect,:));
if numel(Options.DimToInspect) > 1
   Z = mean(Z,1);
end
ndxC = round(Z/max(abs(LTJ(:)))*(size(CM,1)-1))+1;

% Circle containing the spectrum of the open-loop synaptic matrix.
if ~isempty(Options.Rho) && ~isempty(Options.Tau)
   Rho = Options.Rho;
   plot(Ax(2), (Rho*cos(2*pi*s)-1)/Options.Tau, Rho*sin(2*pi*s)/Options.Tau/(2*pi), 'r')
end
[~,ndxSort] = sort(Z);                      % The most relevant poles on top.
for k = ndxSort
   plot(Ax(2), real(Poles(k)), imag(Poles(k))/(2*pi), 'ko', ...
      'MarkerFaceColor', CM(ndxC(k),:), 'MarkerSize', 4, 'LineWidth', 0.5)
end
colormap(Ax(2), CM);
cb = colorbarCm(Ax(2));
clim(Ax(2), [0 max(abs(LTJ(:)))]);
ylabel(cb, '|residue|', 'FontSize', S.FontSize)

XR = [min(real(Poles)) max([real(Poles(:)); 0])];
if ~isempty(Options.Rho) && ~isempty(Options.Tau)
   XR(1) = min(XR(1), -(Options.Rho+1)/Options.Tau);
end
YR = max(abs(imag(Poles)))/(2*pi);
if ~isempty(Options.Rho) && ~isempty(Options.Tau)
   YR = max(YR, Options.Rho/Options.Tau/(2*pi));
end
xlim(Ax(2), XR + [-1 1]*0.08*diff(XR))
ylim(Ax(2), [-1 1]*1.15*YR)
plot(Ax(2), [0 0], [-1 1]*1.15*YR, 'k:', 'LineWidth', 0.5)
grid(Ax(2), 'on')
xlabel(Ax(2), 'Re \sigma_k [s^{-1}]')
ylabel(Ax(2), 'Im \sigma_k / 2\pi [Hz]')

if NewFigure && Options.SavePlots
   printFigureCm(Fig, Options.FigName)
   savefig(Fig, Options.FigName)
end

%% Figure 2: mean residue size and residue size vs mode index.
%
if NewFigure || (isfield(Options,'AxesModes') && ~isempty(Options.AxesModes))
   if NewFigure
      y1 = S.MarginBottom + S.AxHorizontal(2) + S.GapY;
      Fig2 = figureCm(S.MarginLeft + S.AxHorizontal(1) + S.ColorbarRoom, ...
                      y1 + S.AxHorizontal(2) + S.MarginTop);
      AxM(1) = axesCm(Fig2, [S.MarginLeft y1 S.AxHorizontal]);
      AxM(2) = axesCm(Fig2, [S.MarginLeft S.MarginBottom S.AxHorizontal]);
   else
      AxM = Options.AxesModes;
   end
   
   stem(AxM(1), 1:N, mean(abs(LTJ),1), 'k.', 'MarkerSize', 4)
   xlim(AxM(1), [0.5 N+0.5])
   ylabel(AxM(1), 'Mean |residue|')
   
   imagesc(AxM(2), 1:N, 1:size(LTJ,1), abs(LTJ))
   colormap(AxM(2), CM)
   colorbarCm(AxM(2));
   axis(AxM(2), [0.5 N+0.5 0.5 size(LTJ,1)+0.5])
   set(AxM(2), 'YTick', 1:max(1,ceil(size(LTJ,1)/5)):size(LTJ,1))
   ylabel(AxM(2), Options.RowLabel)
   xlabel(AxM(2), 'Pole/mode k')
   linkaxes(AxM, 'x');
   
   if NewFigure && Options.SavePlots
      printFigureCm(Fig2, [Options.FigName '_vsModes'])
   end
end

end % plotStLTPolesResidues(...)
