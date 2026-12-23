function Fig = figureCm(Width, Height)
%
%  Fig = figureCm(Width, Height)
%
%  New figure of exactly Width x Height cm, with paper of the same size
%  (no rescaling when printed, see printFigureCm) and the default fonts
%  and line widths of figureStyle. Axes must be created with axesCm.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

S = figureStyle();

Fig = figure('Units','centimeters','Color','w');
Pos = get(Fig,'Position');
set(Fig,'Position',[Pos(1:2) Width Height]);
set(Fig,'PaperUnits','centimeters','PaperSize',[Width Height], ...
   'PaperPositionMode','manual','PaperPosition',[0 0 Width Height], ...
   'InvertHardcopy','off');

% Default style of the objects created in this figure.
set(Fig,'DefaultAxesFontName',S.FontName,'DefaultAxesFontSize',S.FontSize, ...
   'DefaultTextFontName',S.FontName,'DefaultTextFontSize',S.FontSize, ...
   'DefaultAxesLineWidth',S.AxesLineWidth,'DefaultAxesTickDir','out', ...
   'DefaultAxesLabelFontSizeMultiplier',1,'DefaultAxesTitleFontSizeMultiplier',1, ...
   'DefaultAxesTitleFontWeight','normal','DefaultAxesBox','off', ...
   'DefaultLineLineWidth',S.LineWidth,'DefaultLineMarkerSize',S.MarkerSize, ...
   'DefaultLegendFontSize',S.LegendFontSize,'DefaultLegendBox','off');

end % Fig = figureCm(...)
