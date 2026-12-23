function Ax = axesCm(Fig, Pos)
%
%  Ax = axesCm(Fig, Pos)
%
%  Axes in the figure Fig (see figureCm) whose box (inner position) is
%  exactly Pos = [left bottom width height] in cm, with the style of
%  figureStyle. The box size is kept fixed: do not use 'axis equal' or
%  DataAspectRatio on these axes (choose the axis limits instead), and
%  add colorbars with colorbarCm.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

S = figureStyle();

Ax = axes('Parent',Fig,'Units','centimeters','Position',Pos, ...
   'FontName',S.FontName,'FontSize',S.FontSize,'LineWidth',S.AxesLineWidth, ...
   'TickDir','out','Box','off','Layer','top', ...
   'LabelFontSizeMultiplier',1,'TitleFontSizeMultiplier',1,'TitleFontWeight','normal');
set(Ax,'PositionConstraint','innerposition');
hold(Ax,'on');

end % Ax = axesCm(...)
