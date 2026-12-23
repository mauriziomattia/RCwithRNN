function h = panelLabel(Ax, Label)
%
%  h = panelLabel(Ax, Label)
%
%  Panel label (e.g. 'a', 'b', ...) in Nature Communications style:
%  lowercase, boldface, 10 pt, placed at the top-left of the axes Ax
%  (created by axesCm), at the offset figureStyle().PanelLabelOffset [cm]
%  from the top-left corner of the axes box.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

S = figureStyle();
h = text(Ax, S.PanelLabelOffset(1), Ax.Position(4) + S.PanelLabelOffset(2), Label, ...
   'Units','centimeters','FontName',S.FontName,'FontSize',S.PanelLabelFontSize, ...
   'FontWeight','bold','HorizontalAlignment','left','VerticalAlignment','bottom', ...
   'Clipping','off');

end % h = panelLabel(...)
