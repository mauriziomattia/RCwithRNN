function cb = colorbarCm(Ax)
%
%  cb = colorbarCm(Ax)
%
%  Colorbar on the right of the axes Ax (created by axesCm), placed
%  without shrinking the axes box (figureStyle: ColorbarGap,
%  ColorbarWidth), with the style of figureStyle.
%
%  Copyright 2026 Maurizio Mattia 
%  Version: 1.0 - Dec. 20, 2026 - First version.
% 

S = figureStyle();
Pos = Ax.Position;
cb = colorbar(Ax);
set(Ax,'Position',Pos);                     % Restore the axes box.
set(cb,'Units','centimeters', ...
   'Position',[Pos(1)+Pos(3)+S.ColorbarGap Pos(2) S.ColorbarWidth Pos(4)], ...
   'FontName',S.FontName,'FontSize',S.FontSize,'LineWidth',S.AxesLineWidth, ...
   'TickDirection','out','Box','off');

end % cb = colorbarCm(...)
